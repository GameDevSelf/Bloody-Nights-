extends CanvasLayer
## Pause menu: Resume, camcorder raise mode, screen shake, back to title.
## Esc opens it while playing. Keyboard and mouse both work; Resume is focused on open.

var _panel: PanelContainer
var _resume: Button
var _mode_btn: Button
var _sound_btn: Button
var _shake_btn: Button
var _title_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 25
	visible = false
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.custom_minimum_size = Vector2(420, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.05, 0.06, 0.96)
	style.border_color = Color(0.55, 0.08, 0.08)
	style.set_border_width_all(2)
	style.set_content_margin_all(24)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_panel.add_child(box)
	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.75, 0.12, 0.12))
	box.add_child(title)
	_resume = _button(box, "Resume", close)
	_button(box, "Save Game", _open_save)
	_button(box, "Load Game", _open_load)
	_button(box, "System Config", _open_config)
	_mode_btn = _button(box, "", _toggle_mode)
	_shake_btn = _button(box, "", _toggle_shake)
	_sound_btn = _button(box, "", _toggle_sound)
	_title_btn = _button(box, "Quit to title", _quit_to_title)
	_refresh()


func _open_save() -> void:
	var main := get_parent()
	if main and main.get("save_screen"):
		main.save_screen.open_save_screen()


func _open_load() -> void:
	var main := get_parent()
	if main and main.get("save_screen"):
		main.save_screen.open_load_screen()


func _open_config() -> void:
	var main := get_parent()
	if main and main.get("settings_menu"):
		main.settings_menu.open_menu()


func _button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 20)
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if visible:
		close()
	elif _can_open():
		open()
	else:
		return
	get_viewport().set_input_as_handled()


func _can_open() -> bool:
	var main := get_parent()
	if main == null:
		return false
	var m = main.get("mode")
	if m != main.Mode.PLAYING and m != main.Mode.CORRIDOR:
		return false
	if main.get("dialogue") and main.dialogue.open:
		return false
	var cf := main.get_node_or_null("CaseFile")
	if cf and cf.visible:
		return false
	for sub in ["settings_menu", "save_screen", "item_inspection"]:
		var node = main.get(sub)
		if node and node.visible:
			return false
	return true


func open() -> void:
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh()
	_resume.grab_focus()


func close() -> void:
	visible = false
	get_tree().paused = false
	var main := get_parent()
	if main and main.get("fp_view") and main.get("mode") == main.Mode.PLAYING:
		main.fp_view.capture_mouse()


func _toggle_mode() -> void:
	CameraState.toggle_mode = not CameraState.toggle_mode
	ConfigMgr.set_val("system", "toggle_mode", CameraState.toggle_mode)
	_refresh()


func _toggle_shake() -> void:
	CameraState.reduce_shake = not CameraState.reduce_shake
	ConfigMgr.set_val("system", "reduce_shake", CameraState.reduce_shake)
	_refresh()


func _toggle_sound() -> void:
	CameraState.sound_on = not CameraState.sound_on
	ConfigMgr.set_val("sound", "mute", not CameraState.sound_on)
	Sfx.apply_mute()
	_refresh()


func _quit_to_title() -> void:
	close()
	get_parent().quit_to_title()


func _refresh() -> void:
	_mode_btn.text = "Camcorder: %s" % ("press to toggle" if CameraState.toggle_mode else "hold to raise")
	_sound_btn.text = "Sound: %s" % ("on" if CameraState.sound_on else "off")
	_shake_btn.text = "Screen shake: %s" % ("off" if CameraState.reduce_shake else "on")
