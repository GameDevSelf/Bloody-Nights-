extends CanvasLayer
## Persona 3 style dialogue: a skewed blue box at the bottom, a name tag, text that types out.
## Enter or click advances; Escape skips the whole scene. The game waits while it is open.

signal closed

const CHARS_PER_SEC := 55.0

var lines: Array = []
var index := 0
var _shown := 0.0
var _box: PanelContainer
var _portrait: TextureRect
var _name: Label
var _text: Label
var _hint: Label
var _band: ColorRect
var _p3_date: Label
var _p3_moon: Label
var open := false


func _ready() -> void:
	layer = 22
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_band = ColorRect.new()
	_band.color = Color(0.0, 0.02, 0.08, 0.55)
	_band.set_anchors_preset(Control.PRESET_FULL_RECT)
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_band)

	# Persona 3 Dark Hour calendar / moon HUD element
	var p3_hud := PanelContainer.new()
	p3_hud.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p3_hud.offset_left = -260.0
	p3_hud.offset_top = 28.0
	p3_hud.offset_right = -28.0
	p3_hud.offset_bottom = 90.0
	var p3_st := StyleBoxFlat.new()
	p3_st.bg_color = Color(0.02, 0.08, 0.22, 0.92)
	p3_st.border_color = Color(0.2, 0.95, 0.45)
	p3_st.set_border_width_all(2)
	p3_st.skew = Vector2(-0.12, 0.0)
	p3_st.set_content_margin_all(8)
	p3_hud.add_theme_stylebox_override("panel", p3_st)
	add_child(p3_hud)

	var p3_vbox := VBoxContainer.new()
	p3_hud.add_child(p3_vbox)

	_p3_date = Label.new()
	_p3_date.text = "10/13 [DARK HOUR]"
	_p3_date.add_theme_font_size_override("font_size", 16)
	_p3_date.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55))
	p3_vbox.add_child(_p3_date)

	_p3_moon = Label.new()
	_p3_moon.text = "FULL MOON  22:13 PM"
	_p3_moon.add_theme_font_size_override("font_size", 13)
	_p3_moon.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	p3_vbox.add_child(_p3_moon)

	_box = PanelContainer.new()
	_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_box.offset_left = 80.0
	_box.offset_right = -80.0
	_box.offset_top = -190.0
	_box.offset_bottom = -40.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.03, 0.12, 0.45, 0.94)
	st.border_color = Color(0.45, 0.85, 1.0)
	st.set_border_width_all(3)
	st.skew = Vector2(-0.08, 0.0)
	st.set_content_margin_all(22)
	_box.add_theme_stylebox_override("panel", st)
	add_child(_box)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	_box.add_child(hbox)

	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(104, 112)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hbox.add_child(_portrait)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(v)
	_name = Label.new()
	_name.add_theme_font_override("font", UITheme.font("header"))
	_name.add_theme_font_size_override("font_size", 20)
	_name.add_theme_color_override("font_color", Color(0.6, 0.95, 1.0))
	v.add_child(_name)
	_text = Label.new()
	_text.add_theme_font_override("font", UITheme.font("serif"))
	_text.add_theme_font_size_override("font_size", 20)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_text)
	_hint = Label.new()
	_hint.text = "Enter / Click: Next     Esc: Skip"
	_hint.add_theme_font_override("font", UITheme.font("mono"))
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0, 0.85))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_hint)


## Starts a scene. An empty scene opens nothing and never emits `closed`.
func play(scene: Array) -> void:
	if scene.is_empty():
		return
	lines = scene
	index = 0
	open = true
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_line()


func _show_line() -> void:
	var l: Array = lines[index]
	_name.text = l[0]
	_text.text = l[1]
	_text.visible_characters = 0
	_shown = 0.0
	var tint := Color(0.6, 0.95, 1.0)
	var port_key := "art_char_caretaker"
	if l[0] == StoryRules.VOICE or l[0] == StoryRules.OFFICIAL:
		tint = Color(1.0, 0.45, 0.45)
		port_key = "art_char_official"
	elif l[0] == StoryRules.YOU:
		tint = Color(0.95, 0.95, 0.7)
		port_key = "art_char_player"
	_name.add_theme_color_override("font_color", tint)
	if _portrait:
		_portrait.texture = Assets.get_tex(port_key)
		_portrait.modulate = Color(1, 1, 1, 0)
		create_tween().tween_property(_portrait, "modulate:a", 1.0, 0.22)


func _process(dt: float) -> void:
	if not open:
		return
	var before := int(_shown)
	_shown += dt * CHARS_PER_SEC
	_text.visible_characters = int(_shown)
	if int(_shown) > before and int(_shown) % 3 == 0 and _text.visible_characters < _text.text.length():
		Sfx.play("type", -22.0)


func _unhandled_input(event: InputEvent) -> void:
	if not open:
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		advance()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		finish()
		get_viewport().set_input_as_handled()


## First press completes the line, the next moves on. Returns true if the scene ended.
func advance() -> bool:
	if _text.visible_characters < _text.text.length():
		_text.visible_characters = _text.text.length()
		_shown = float(_text.text.length())
		return false
	index += 1
	if index >= lines.size():
		finish()
		return true
	_show_line()
	return false


func finish() -> void:
	open = false
	visible = false
	get_tree().paused = false
	var main := get_parent()
	if main and main.get("mode") == main.Mode.PLAYING and main.get("fp_view"):
		main.fp_view.capture_mouse()
	closed.emit()
