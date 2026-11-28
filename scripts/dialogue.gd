extends CanvasLayer
## Persona 3 style dialogue: a skewed blue box at the bottom, a name tag, text that types out.
## Enter or click advances; Escape skips the whole scene. The game waits while it is open.

signal closed

const CHARS_PER_SEC := 55.0

var lines: Array = []
var index := 0
var _shown := 0.0
var _box: PanelContainer
var _name: Label
var _text: Label
var _hint: Label
var _band: ColorRect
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
	var v := VBoxContainer.new()
	_box.add_child(v)
	_name = Label.new()
	_name.add_theme_font_size_override("font_size", 20)
	_name.add_theme_color_override("font_color", Color(0.6, 0.95, 1.0))
	v.add_child(_name)
	_text = Label.new()
	_text.add_theme_font_size_override("font_size", 22)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_text)
	_hint = Label.new()
	_hint.text = "Enter  next     Esc  skip"
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0, 0.8))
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
	_show_line()


func _show_line() -> void:
	var l: Array = lines[index]
	_name.text = l[0]
	_text.text = l[1]
	_text.visible_characters = 0
	_shown = 0.0
	var tint := Color(0.6, 0.95, 1.0)
	if l[0] == StoryRules.VOICE or l[0] == StoryRules.OFFICIAL:
		tint = Color(1.0, 0.45, 0.45)
	elif l[0] == StoryRules.YOU:
		tint = Color(0.95, 0.95, 0.7)
	_name.add_theme_color_override("font_color", tint)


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
	closed.emit()
