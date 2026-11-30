extends CanvasLayer
## Camcorder view: upgraded VHS/Outlast night-vision shader, recording HUD,
## real viewport-cropped TOEM Polaroid snap cards, 2-slot non-blocking FIFO toast queue,
## 90ms shutter negative freeze, and closed-caption accessibility bar.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")
const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

@onready var _filter: ColorRect = $Filter
@onready var _hud: Control = $Hud
@onready var _rec: Label = $Hud/Rec
@onready var _battery: Label = $Hud/Battery
@onready var _evidence: Label = $Hud/Evidence
@onready var _flash: ColorRect = $PhotoFlash
@onready var _message: Label = $Message

var _msg_tween: Tween
var _msg_secondary: Label
var _msg_sec_tween: Tween
var _caption_lbl: Label
var _caption_tween: Tween
var _album := 0
var _card: PanelContainer
var _card_thumb: TextureRect
var _card_title: Label
var _card_body: Label
var _counter: Label
var _task: Label

const LOW_BATTERY := 20.0

var _timecode := 0.0
var _mat: ShaderMaterial
var _freeze_t := 0.0


func _ready() -> void:
	var vhs_shader := load("res://shaders/vhs_outlast.gdshader") as Shader
	if vhs_shader:
		var sm := ShaderMaterial.new()
		sm.shader = vhs_shader
		_filter.material = sm
	_mat = _filter.material as ShaderMaterial
	_rec.add_theme_font_override("font", UITheme.font("mono"))
	_evidence.add_theme_font_override("font", UITheme.font("mono"))
	_message.add_theme_font_override("font", UITheme.font("serif"))
	CameraState.raised_changed.connect(_on_raised_changed)
	CameraState.battery_changed.connect(_on_battery_changed)
	CameraState.photo_taken.connect(_on_photo_taken)
	CameraState.note.connect(_on_note)
	CameraState.caption.connect(_on_caption)
	Evidence.changed.connect(_on_evidence_changed)
	_build_viewfinder()
	_build_album_ui()
	_build_toast_and_caption_ui()
	_on_raised_changed(CameraState.raised)
	_on_battery_changed(CameraState.battery)
	_on_evidence_changed(Evidence.count(), Evidence.total())


func _build_viewfinder() -> void:
	var vf := Control.new()
	vf.set_script(load("res://scripts/viewfinder.gd"))
	vf.set_anchors_preset(Control.PRESET_FULL_RECT)
	vf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(vf)
	_hud.move_child(vf, 0)
	_battery.visible = false


func _build_toast_and_caption_ui() -> void:
	# Second FIFO toast slot directly above _message so simultaneous notes never stomp each other
	_msg_secondary = Label.new()
	_msg_secondary.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_msg_secondary.offset_left = -420.0
	_msg_secondary.offset_right = 420.0
	_msg_secondary.offset_top = -205.0
	_msg_secondary.offset_bottom = -155.0
	_msg_secondary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_secondary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg_secondary.add_theme_font_override("font", UITheme.font("serif"))
	_msg_secondary.add_theme_font_size_override("font_size", 17)
	_msg_secondary.add_theme_color_override("font_color", Color(0.86, 0.90, 0.88))
	_msg_secondary.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	_msg_secondary.add_theme_constant_override("outline_size", 4)
	_msg_secondary.modulate.a = 0.0
	_msg_secondary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_msg_secondary)

	# Accessibility closed-caption subtitle bar
	_caption_lbl = Label.new()
	_caption_lbl.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_caption_lbl.offset_left = -360.0
	_caption_lbl.offset_right = 360.0
	_caption_lbl.offset_top = -88.0
	_caption_lbl.offset_bottom = -58.0
	_caption_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_lbl.add_theme_font_override("font", UITheme.font("mono"))
	_caption_lbl.add_theme_font_size_override("font_size", 14)
	_caption_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58))
	var cap_sb := StyleBoxFlat.new()
	cap_sb.bg_color = Color(0.02, 0.02, 0.04, 0.78)
	cap_sb.set_content_margin_all(4)
	_caption_lbl.add_theme_stylebox_override("normal", cap_sb)
	_caption_lbl.modulate.a = 0.0
	_caption_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption_lbl)


func _build_album_ui() -> void:
	_counter = Label.new()
	_counter.text = "[CAM] 0/%d" % Evidence.total()
	_counter.add_theme_font_override("font", UITheme.font("mono"))
	_counter.add_theme_font_size_override("font_size", 20)
	_counter.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_counter.offset_left = -220.0
	_counter.offset_top = -92.0
	_counter.offset_right = -28.0
	_counter.offset_bottom = -64.0
	_counter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud.add_child(_counter)

	_card = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.93, 0.92, 0.89)
	style.set_content_margin_all(10)
	style.content_margin_bottom = 22
	_card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	_card.add_child(box)

	# Real captured viewport Polaroid thumbnail
	_card_thumb = TextureRect.new()
	_card_thumb.custom_minimum_size = Vector2(160, 106)
	_card_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	box.add_child(_card_thumb)

	_card_title = Label.new()
	_card_title.add_theme_font_override("font", UITheme.font("mono"))
	_card_title.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_card_title.add_theme_font_size_override("font_size", 16)
	box.add_child(_card_title)

	_card_body = Label.new()
	_card_body.add_theme_font_override("font", UITheme.font("header"))
	_card_body.add_theme_color_override("font_color", Color(0.55, 0.08, 0.08))
	_card_body.add_theme_font_size_override("font_size", 13)
	box.add_child(_card_body)

	_card.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_left = -205.0
	_card.offset_right = -28.0
	_card.offset_top = -330.0
	_card.offset_bottom = -110.0
	_card.modulate.a = 0.0
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)

	_task = Label.new()
	_task.text = "SUBJECT CAPTURED!"
	_task.add_theme_font_override("font", UITheme.font("header"))
	_task.add_theme_font_size_override("font_size", 36)
	_task.add_theme_color_override("font_color", Color(0.95, 1.0, 0.55))
	_task.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_task.add_theme_constant_override("outline_size", 8)
	_task.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_task.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_task.offset_top = 86.0
	_task.modulate.a = 0.0
	_task.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_task)


func _process(delta: float) -> void:
	if _freeze_t > 0.0:
		_freeze_t = maxf(0.0, _freeze_t - delta)
	var pal_name: String = str(ConfigMgrRef.get_val("system", "hud_palette", "GREEN"))
	var main := get_parent()
	var chasing: bool = main != null and main.get("_chasing") == true
	var pulse := (0.5 + 0.5 * sin(_timecode * 8.5)) if chasing else 0.0

	if _mat:
		_mat.set_shader_parameter("hud_palette", UITheme.palette_index(pal_name))
		_mat.set_shader_parameter("shutter_freeze", clampf(_freeze_t / 0.09, 0.0, 1.0))
		_mat.set_shader_parameter("heartbeat_pulse", pulse)

	if not CameraState.raised:
		return
	_timecode += delta
	var g := ProximityRulesRef.glitch(CameraState.proximity)
	if _mat:
		_mat.set_shader_parameter("proximity_glitch", g)
		_mat.set_shader_parameter("battery_ratio", clampf(CameraState.battery / CameraState.BATTERY_MAX, 0.0, 1.0))
		_mat.set_shader_parameter("night_vision_active", 1.0)
		_mat.set_shader_parameter("vhs_tape_noise", float(ConfigMgrRef.get_val("graphics", "grain_intensity", 1.0)) * 0.25)
	if g > 0.0 and randf() < g * delta * 2.0:
		_timecode += randf_range(-30.0, 90.0)
		_timecode = maxf(_timecode, 0.0)
	_filter.modulate.a = 1.0 if CameraState.battery >= LOW_BATTERY else 0.72 + 0.28 * absf(sin(_timecode * 23.0))
	var m := int(_timecode / 60.0)
	var s := int(_timecode) % 60
	var f := int((_timecode - floorf(_timecode)) * 100.0)
	_rec.text = "REC  %02d:%02d:%02d" % [m, s, f]
	var hud_c := UITheme.hud_color(pal_name)
	_evidence.add_theme_color_override("font_color", hud_c)
	_counter.add_theme_color_override("font_color", hud_c)


func _on_raised_changed(raised: bool) -> void:
	_filter.visible = raised
	_hud.visible = raised


func _on_battery_changed(value: float) -> void:
	_battery.text = "BAT %d%%" % int(round(value))
	var t := clampf(value / CameraState.BATTERY_MAX, 0.0, 1.0)
	if _mat:
		_mat.set_shader_parameter("battery_ratio", t)


func _on_evidence_changed(found: int, total: int) -> void:
	_evidence.text = "EVIDENCE %d / %d" % [found, total]
	if _counter:
		_counter.text = "[CAM] %d/%d" % [found, total]


func _capture_polaroid_thumb() -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return Assets.get_tex("item_photo")
	var vp := get_viewport()
	if vp == null or vp.get_texture() == null:
		return Assets.get_tex("item_photo")
	var img := vp.get_texture().get_image()
	if img == null or img.is_empty():
		return Assets.get_tex("item_photo")
	var w := img.get_width()
	var h := img.get_height()
	var cw := int(w * 0.55)
	var ch := int(h * 0.55)
	var crop := img.get_region(Rect2i((w - cw) / 2, (h - ch) / 2, cw, ch))
	crop.resize(160, 106, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(crop)


func _on_photo_taken(hit: bool) -> void:
	_freeze_t = 0.09 # 90ms shutter negative freeze-frame
	_show_card(hit)
	_flash.modulate.a = 0.85
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.25)


func _on_note(text: String) -> void:
	# Shift current active primary toast up into secondary FIFO slot so notes are never lost
	if _message.modulate.a > 0.25 and _message.text != "" and _message.text != text:
		_msg_secondary.text = _message.text
		_msg_secondary.modulate.a = 0.85
		if _msg_sec_tween:
			_msg_sec_tween.kill()
		_msg_sec_tween = create_tween()
		_msg_sec_tween.tween_property(_msg_secondary, "modulate:a", 0.0, 0.8).set_delay(2.2)

	_message.text = text
	_message.modulate.a = 1.0
	_message.pivot_offset = _message.size / 2.0
	_message.scale = Vector2(1.06, 1.06)
	create_tween().tween_property(_message, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _msg_tween:
		_msg_tween.kill()
	_msg_tween = create_tween()
	_msg_tween.tween_property(_message, "modulate:a", 0.0, 1.0).set_delay(3.6)


func _on_caption(text: String) -> void:
	if not bool(ConfigMgrRef.get_val("system", "captions", true)):
		return
	_caption_lbl.text = "  " + text + "  "
	_caption_lbl.modulate.a = 1.0
	if _caption_tween:
		_caption_tween.kill()
	_caption_tween = create_tween()
	_caption_tween.tween_property(_caption_lbl, "modulate:a", 0.0, 0.6).set_delay(2.0)


func _show_card(hit: bool) -> void:
	var thumb := _capture_polaroid_thumb()
	_card_thumb.texture = thumb
	if hit:
		_album += 1
		var par := get_parent()
		var snum: int = par.get("stage_number") if par and "stage_number" in par else 1
		CameraState.photo_album.append({
			"tex": thumb,
			"stage": snum,
			"label": "PHOTO %03d — STG %d" % [_album, snum],
		})
	_counter.text = "[CAM] %d/%d" % [Evidence.count(), Evidence.total()]
	_card_title.text = "PHOTO %03d" % (_album if hit else 0)
	_card_body.text = "SAVED TO ALBUM" if hit else "NOTHING THERE"
	_card.rotation = deg_to_rad(4.0)
	_card.pivot_offset = _card.size
	_card.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 0.0, 0.5).set_delay(1.8)
	if hit:
		_task.modulate.a = 1.0
		_task.pivot_offset = _task.size / 2.0
		_task.scale = Vector2(1.35, 1.35)
		create_tween().tween_property(_task, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(_task, "modulate:a", 0.0, 0.5).set_delay(1.4)
