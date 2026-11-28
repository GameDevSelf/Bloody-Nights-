extends CanvasLayer
## Case file screen. Tab toggles it. Nine slots: found items by name, missing ones
## greyed out with a vague hint. Refreshes whenever evidence changes.

var _list: VBoxContainer
var _title: Label


func _ready() -> void:
	layer = 20
	visible = false
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(560, 0)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.06, 0.07, 0.95)
	style.border_color = Color(0.55, 0.08, 0.08)
	style.set_border_width_all(2)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	_title = Label.new()
	_title.add_theme_color_override("font_color", Color(0.75, 0.12, 0.12))
	box.add_child(_title)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 4)
	box.add_child(_list)
	Evidence.changed.connect(func(_f: int, _t: int) -> void: refresh())
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("case_file"):
		visible = not visible


func refresh() -> void:
	_title.text = "CASE FILE   %d / %d" % [Evidence.count(), Evidence.total()]
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	for slot in Evidence.slots():
		var l := Label.new()
		if slot.found:
			l.text = "[x] " + slot.text
			l.add_theme_color_override("font_color", Color(0.85, 0.85, 0.88))
		else:
			l.text = "[ ] ???  " + slot.text
			l.add_theme_color_override("font_color", Color(0.38, 0.4, 0.42))
		_list.add_child(l)


## Number of slot rows currently shown (for tests).
func row_count() -> int:
	return _list.get_child_count()
