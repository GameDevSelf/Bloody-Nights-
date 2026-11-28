extends Control
## Outlast-style camcorder chrome: focus brackets, REC/STBY state, battery icon,
## aperture, zoom slider and spec text. Drawn in code so it scales with the window.

const RED := Color(0.9, 0.1, 0.1)
const GREEN := Color(0.55, 1.0, 0.8, 0.9)
const LOW_BATTERY := 15.0

var _t := 0.0


func _process(delta: float) -> void:
	if visible:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var s := size
	var blink := fmod(_t, 1.0) < 0.6
	# Focus brackets in the centre.
	var c := s / 2.0
	var half := Vector2(110, 70)
	var arm := 26.0
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var corner := c + Vector2(half.x * sx, half.y * sy)
			draw_line(corner, corner - Vector2(arm * sx, 0), GREEN, 2.0)
			draw_line(corner, corner - Vector2(0, arm * sy), GREEN, 2.0)
	# REC dot, top-left, blinking.
	if blink:
		draw_circle(Vector2(40, 36), 9, RED)
	# Battery icon, top-right; red and blinking when low.
	var low := CameraState.battery < LOW_BATTERY
	var bc := RED if low else GREEN
	var bx := s.x - 110.0
	draw_rect(Rect2(bx, 22, 60, 26), bc, false, 2.0)
	draw_rect(Rect2(bx + 60, 29, 5, 12), bc)
	var frac := clampf(CameraState.battery / CameraState.BATTERY_MAX, 0.0, 1.0)
	if not low or blink:
		for i in 4:
			if frac > float(i) / 4.0:
				draw_rect(Rect2(bx + 4 + i * 14, 26, 11, 18), bc)
	# Mini stack, left side.
	var y := c.y - 30.0
	for line in ["HD", "AUTO", "F2.4"]:
		draw_string(font, Vector2(28, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GREEN)
		y += 22.0
	# Aperture bottom-left above the evidence label.
	draw_string(font, Vector2(28, s.y - 70), "F2.8", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GREEN)
	# Zoom slider W----T, bottom-centre.
	var zx := c.x - 90.0
	var zy := s.y - 44.0
	draw_string(font, Vector2(zx - 22, zy + 6), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GREEN)
	draw_line(Vector2(zx, zy), Vector2(zx + 180, zy), GREEN, 2.0)
	draw_rect(Rect2(zx + 40, zy - 7, 6, 14), GREEN)
	draw_string(font, Vector2(zx + 190, zy + 6), "T", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GREEN)
	# Spec text, bottom-right.
	var spec := "50Mbps 1920x1080"
	var w := font.get_string_size(spec, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string(font, Vector2(s.x - w - 28, s.y - 38), spec, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GREEN)
