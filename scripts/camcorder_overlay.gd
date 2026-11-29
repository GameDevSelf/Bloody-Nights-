extends CanvasLayer
## Camcorder view: night-vision shader plus the recording HUD. Shown only while raised.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")

@onready var _filter: ColorRect = $Filter
@onready var _hud: Control = $Hud
@onready var _rec: Label = $Hud/Rec
@onready var _battery: Label = $Hud/Battery
@onready var _evidence: Label = $Hud/Evidence
@onready var _flash: ColorRect = $PhotoFlash
@onready var _message: Label = $Message

var _msg_tween: Tween
var _album := 0
var _card: PanelContainer
var _card_title: Label
var _card_body: Label
var _counter: Label
var _task: Label

const LOW_BATTERY := 15.0

var _timecode := 0.0
var _mat: ShaderMaterial


func _ready() -> void:
	# Load high-grade VHS/Outlast post-process shader
	var vhs_shader := load("res://shaders/vhs_outlast.gdshader") as Shader
	if vhs_shader:
		var sm := ShaderMaterial.new()
		sm.shader = vhs_shader
		_filter.material = sm
	_mat = _filter.material as ShaderMaterial
	CameraState.raised_changed.connect(_on_raised_changed)
	CameraState.battery_changed.connect(_on_battery_changed)
	CameraState.photo_taken.connect(_on_photo_taken)
	CameraState.note.connect(_on_note)
	Evidence.changed.connect(_on_evidence_changed)
	_build_viewfinder()
	_build_album_ui()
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
	# The drawn battery icon replaces the text label.
	_battery.visible = false


## TOEM-style photo loop: a Polaroid card slides in after each snap, an album counter
## sits beside the HUD, and a found photo pops a TASK FOUND banner.
func _build_album_ui() -> void:
	_counter = Label.new()
	_counter.text = "[CAM] 0/%d" % Evidence.total()
	_counter.add_theme_font_size_override("font_size", 22)
	_counter.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_counter.offset_left = -200.0
	_counter.offset_top = -92.0
	_counter.offset_right = -28.0
	_counter.offset_bottom = -64.0
	_counter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud.add_child(_counter)
	_card = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.92, 0.92, 0.9)
	style.set_content_margin_all(10)
	style.content_margin_bottom = 26
	_card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	_card.add_child(box)
	var pic := ColorRect.new()
	pic.color = Color(0.12, 0.2, 0.17)
	pic.custom_minimum_size = Vector2(150, 100)
	box.add_child(pic)
	_card_title = Label.new()
	_card_title.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_card_title.add_theme_font_size_override("font_size", 18)
	box.add_child(_card_title)
	_card_body = Label.new()
	_card_body.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	_card_body.add_theme_font_size_override("font_size", 14)
	box.add_child(_card_body)
	_card.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_left = -190.0
	_card.offset_right = -28.0
	_card.offset_top = -330.0
	_card.offset_bottom = -110.0
	_card.modulate.a = 0.0
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	_task = Label.new()
	_task.text = "TASK FOUND!"
	_task.add_theme_font_size_override("font_size", 40)
	_task.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_task.add_theme_constant_override("outline_size", 8)
	_task.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_task.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_task.offset_top = 90.0
	_task.modulate.a = 0.0
	_task.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_task)


func _process(delta: float) -> void:
	if not CameraState.raised:
		return
	_timecode += delta
	var g := ProximityRulesRef.glitch(CameraState.proximity)
	if _mat:
		_mat.set_shader_parameter("proximity_glitch", g)
		_mat.set_shader_parameter("battery_ratio", clampf(CameraState.battery / CameraState.BATTERY_MAX, 0.0, 1.0))
		_mat.set_shader_parameter("night_vision_active", 1.0 if CameraState.raised else 0.0)
	# Near a threat the timecode jumps.
	if g > 0.0 and randf() < g * delta * 2.0:
		_timecode += randf_range(-30.0, 90.0)
		_timecode = maxf(_timecode, 0.0)
	# Low battery: the picture flickers.
	_filter.modulate.a = 1.0 if CameraState.battery >= LOW_BATTERY else 0.7 + 0.3 * absf(sin(_timecode * 23.0))
	var m := int(_timecode / 60.0)
	var s := int(_timecode) % 60
	var f := int((_timecode - floorf(_timecode)) * 100.0)
	_rec.text = "REC  %02d:%02d:%02d" % [m, s, f]


func _on_raised_changed(raised: bool) -> void:
	_filter.visible = raised
	_hud.visible = raised


func _on_battery_changed(value: float) -> void:
	_battery.text = "BAT %d%%" % int(round(value))
	# The lit circle shrinks as the battery runs low.
	var t := clampf(value / CameraState.BATTERY_MAX, 0.0, 1.0)
	_mat.set_shader_parameter("vignette_radius", lerpf(0.4, 0.75, t))


func _on_evidence_changed(found: int, total: int) -> void:
	_evidence.text = "EVIDENCE %d / %d" % [found, total]
	if _counter:
		_counter.text = "[CAM] %d/%d" % [found, total]


func _on_photo_taken(hit: bool) -> void:
	_show_card(hit)
	# Short white flash for the freeze-frame feel, then fade.
	_flash.modulate.a = 0.85
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.25)


func _on_note(text: String) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	# A small eased pop so a new message reads as an event.
	_message.pivot_offset = _message.size / 2.0
	_message.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(_message, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _msg_tween:
		_msg_tween.kill()
	_msg_tween = create_tween()
	_msg_tween.tween_property(_message, "modulate:a", 0.0, 1.0).set_delay(3.5)


func _show_card(hit: bool) -> void:
	if hit:
		_album += 1
	_counter.text = "[CAM] %d/%d" % [Evidence.count(), Evidence.total()]
	_card_title.text = "PHOTO %03d" % (_album if hit else 0)
	_card_body.text = "SAVED TO ALBUM" if hit else "NOTHING THERE"
	_card.rotation = deg_to_rad(4.0)
	_card.pivot_offset = _card.size
	_card.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 0.0, 0.5).set_delay(1.6)
	if hit:
		_task.modulate.a = 1.0
		_task.pivot_offset = _task.size / 2.0
		_task.scale = Vector2(1.4, 1.4)
		create_tween().tween_property(_task, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(_task, "modulate:a", 0.0, 0.5).set_delay(1.4)
