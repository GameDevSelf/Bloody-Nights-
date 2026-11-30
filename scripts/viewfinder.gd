extends Control
## Outlast-style diegetic camcorder HUD chrome:
## contracting autofocus lock brackets, REC dot, battery bar with low-power warning
## & proximity drain pulse, live W----T zoom slider, 6-bar EMF proximity meter,
## cold-spot °C thermometer, and colorblind HUD palette support.

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

const RED := Color(0.95, 0.14, 0.14)
const AMBER := Color(1.0, 0.78, 0.25)
const LOW_BATTERY := 20.0

var _t := 0.0
var _lock_anim := 0.0
var _was_locked := false


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	var target_l := 1.0 if CameraState.target_locked else 0.0
	if CameraState.target_locked and not _was_locked:
		CameraState.sound.emit("blip") # autofocus servo chirp
	_was_locked = CameraState.target_locked
	_lock_anim = lerpf(_lock_anim, target_l, clampf(delta * 14.0, 0.0, 1.0))
	queue_redraw()


func _draw() -> void:
	var font := UITheme.font("mono")
	var pal_name: String = str(ConfigMgrRef.get_val("system", "hud_palette", "GREEN"))
	var hud_col := UITheme.hud_color(pal_name)
	var s := size
	var blink := fmod(_t, 1.0) < 0.6

	# 1. Contracting autofocus brackets in the centre
	var c := s / 2.0
	var half := Vector2(lerpf(112.0, 74.0, _lock_anim), lerpf(72.0, 48.0, _lock_anim))
	var arm := lerpf(26.0, 20.0, _lock_anim)
	var brk_col := hud_col.lerp(AMBER, _lock_anim * 0.85)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var corner := c + Vector2(half.x * sx, half.y * sy)
			draw_line(corner, corner - Vector2(arm * sx, 0), brk_col, 2.2)
			draw_line(corner, corner - Vector2(0, arm * sy), brk_col, 2.2)
	if _lock_anim > 0.55:
		var af_lbl := "AF LOCK"
		var af_w := font.get_string_size(af_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(font, Vector2(c.x - af_w * 0.5, c.y - half.y - 8.0), af_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, AMBER)

	# 2. REC dot, top-left, blinking
	if blink:
		draw_circle(Vector2(40, 36), 9, RED)

	# 3. Battery icon top-right + proximity drain pulse + LOW BATTERY banner below 20%
	var low := CameraState.battery < LOW_BATTERY
	var drain_pulse := CameraState.proximity > 0.25 and fmod(_t * 4.5, 1.0) < 0.5
	var bc := RED if low else (AMBER if drain_pulse else hud_col)
	var bx := s.x - 114.0
	draw_rect(Rect2(bx, 22, 62, 26), bc, false, 2.2)
	draw_rect(Rect2(bx + 62, 29, 5, 12), bc)
	var frac := clampf(CameraState.battery / CameraState.BATTERY_MAX, 0.0, 1.0)
	if not low or blink:
		for i in 4:
			if frac > float(i) / 4.0:
				draw_rect(Rect2(bx + 4 + i * 14, 26, 11, 18), bc)
	if low and blink:
		var warn := "LOW BATTERY — REPLACE CELL"
		var ww := font.get_string_size(warn, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_rect(Rect2(s.x - ww - 44.0, 56.0, ww + 20.0, 24.0), Color(0.35, 0.04, 0.04, 0.85))
		draw_string(font, Vector2(s.x - ww - 34.0, 73.0), warn, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, AMBER)

	# 4. Left side telemetry stack + 6-bar EMF / Proximity decibel meter + Cold Thermometer
	var y := c.y - 36.0
	for line in ["HD 1080p", "IR AUTO", "F2.4"]:
		draw_string(font, Vector2(28, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hud_col)
		y += 22.0
	# Diegetic ambient thermometer (°C drops sharply inside Stage 2/4 cold spots)
	var temp_c := lerpf(27.4, 3.8, clampf(CameraState.cold_level, 0.0, 1.0))
	var temp_col := Color(0.55, 0.88, 1.0, 0.95) if CameraState.cold_level > 0.25 else hud_col
	draw_string(font, Vector2(28, y + 6.0), "%.1f C" % temp_c, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, temp_col)

	# 6-bar EMF / Threat Proximity vertical meter
	var emf_x := 28.0
	var emf_y := y + 26.0
	draw_string(font, Vector2(emf_x, emf_y), "EMF", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, hud_col)
	var active_bars := int(ceil(CameraState.proximity * 6.0))
	for b in 6:
		var by := emf_y + 8.0 + float(5 - b) * 9.0
		var on := b < active_bars
		var bar_c := RED if b >= 4 else (AMBER if b >= 2 else hud_col)
		draw_rect(Rect2(emf_x, by, 26.0, 6.0), bar_c if on else Color(hud_col.r, hud_col.g, hud_col.b, 0.18))

	# 5. Aperture bottom-left above evidence label
	draw_string(font, Vector2(28, s.y - 72), "F2.8", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, hud_col)

	# 6. Dynamic Optical Zoom slider W----T, bottom-centre
	var zx := c.x - 90.0
	var zy := s.y - 44.0
	draw_string(font, Vector2(zx - 22, zy + 6), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hud_col)
	draw_line(Vector2(zx, zy), Vector2(zx + 180, zy), hud_col, 2.0)
	var knob_x := zx + clampf(CameraState.zoom_level, 0.0, 1.0) * 172.0
	draw_rect(Rect2(knob_x, zy - 7, 8, 14), hud_col)
	draw_string(font, Vector2(zx + 190, zy + 6), "T", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hud_col)

	# 7. Spec text, bottom-right
	var zoom_x := lerpf(1.0, 3.2, clampf(CameraState.zoom_level, 0.0, 1.0))
	var spec := "50Mbps  %.1fx  1920x1080" % zoom_x
	var w := font.get_string_size(spec, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string(font, Vector2(s.x - w - 28, s.y - 38), spec, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hud_col)
