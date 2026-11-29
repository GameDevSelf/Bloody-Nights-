extends CanvasLayer
## Persona 3 Reload / Silent Hill multi-slot Save and Load Screen.
## Features 4 distinct save slots with Location, Objective, Playtime, Timestamp, and Battery info.

const SaveMgrRef = preload("res://scripts/save_mgr.gd")

signal closed
signal loaded(slot_data: Dictionary)

enum Mode { SAVE, LOAD }

var _mode: Mode = Mode.SAVE
var _slot_buttons: Array[Button] = []
var _slot_labels: Array[Label] = []
var _title_label: Label
var _confirm_dialog: ConfirmationDialog


func _ready() -> void:
	layer = 115
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	visible = false


func _setup_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.04, 0.07, 0.95)
	add_child(bg)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_title_label = Label.new()
	_title_label.text = "SYSTEM // SAVE DATA"
	_title_label.position = Vector2(60, 40)
	_title_label.add_theme_font_size_override("font_size", 28)
	_title_label.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95))
	root.add_child(_title_label)

	var subtitle := Label.new()
	subtitle.text = "SELECT AN ARCHIVE FILE TO RECORD OR RESTORE INVESTIGATION TIMELINE"
	subtitle.position = Vector2(62, 76)
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.60, 0.65, 0.70))
	root.add_child(subtitle)

	# 4 Slots Container
	var slot_container := VBoxContainer.new()
	slot_container.position = Vector2(60, 115)
	slot_container.size = Vector2(840, 360)
	slot_container.add_theme_constant_override("separation", 14)
	root.add_child(slot_container)

	for i in SaveMgrRef.SLOTS:
		var slot_card := PanelContainer.new()
		slot_card.custom_minimum_size = Vector2(840, 72)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.09, 0.14, 0.9)
		sb.border_width_left = 6
		sb.border_color = Color(0.20, 0.65, 0.95)
		slot_card.add_theme_stylebox_override("panel", sb)

		var hbox := HBoxContainer.new()
		hbox.offset_left = 18
		hbox.offset_right = -18
		slot_card.add_child(hbox)

		var slot_num := Label.new()
		slot_num.text = "FILE %02d" % (i + 1)
		slot_num.custom_minimum_size = Vector2(100, 0)
		slot_num.add_theme_font_size_override("font_size", 20)
		slot_num.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
		hbox.add_child(slot_num)

		var detail_lbl := Label.new()
		detail_lbl.name = "Detail"
		detail_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail_lbl.add_theme_font_size_override("font_size", 13)
		detail_lbl.add_theme_color_override("font_color", Color(0.65, 0.70, 0.75))
		hbox.add_child(detail_lbl)
		_slot_labels.append(detail_lbl)

		var btn := Button.new()
		btn.text = "SELECT"
		btn.custom_minimum_size = Vector2(120, 44)
		var btn_sb := StyleBoxFlat.new()
		btn_sb.bg_color = Color(0.12, 0.16, 0.22)
		btn_sb.border_width_left = 2
		btn_sb.border_color = Color(0.72, 0.16, 0.14)
		btn.add_theme_stylebox_override("normal", btn_sb)
		var slot_idx := i + 1
		btn.pressed.connect(func(): _on_slot_selected(slot_idx))
		hbox.add_child(btn)
		_slot_buttons.append(btn)

		slot_container.add_child(slot_card)

	# Footer Back Button
	var back_btn := Button.new()
	back_btn.text = "[ ESC / B ]  RETURN"
	back_btn.position = Vector2(60, 490)
	back_btn.custom_minimum_size = Vector2(180, 36)
	var back_sb := StyleBoxFlat.new()
	back_sb.bg_color = Color(0.72, 0.16, 0.14)
	back_btn.add_theme_stylebox_override("normal", back_sb)
	back_btn.pressed.connect(_on_back_pressed)
	root.add_child(back_btn)


func open_save_screen() -> void:
	_mode = Mode.SAVE
	_title_label.text = "SYSTEM // SAVE ARCHIVE"
	_title_label.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95))
	_refresh_slots()
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_slot_buttons[0].grab_focus()


func open_load_screen() -> void:
	_mode = Mode.LOAD
	_title_label.text = "SYSTEM // LOAD ARCHIVE"
	_title_label.add_theme_color_override("font_color", Color(0.78, 0.20, 0.22))
	_refresh_slots()
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_slot_buttons[0].grab_focus()


func _refresh_slots() -> void:
	for i in SaveMgrRef.SLOTS:
		var slot_idx := i + 1
		var info := SaveMgrRef.slot_info(slot_idx)
		if info.get("exists", false):
			_slot_labels[i].text = "%s  |  STAGE %d  |  PLAYTIME: %s\nDATE: %s  |  EVIDENCE: %d/9  |  BATTERY: %d%%" % [
				info.get("location", "Unknown"),
				info.get("stage", 1),
				info.get("playtime", "00:00:00"),
				info.get("date", "---"),
				info.get("evidence_count", 0),
				int(info.get("battery", 100))
			]
			_slot_buttons[i].disabled = false
		else:
			_slot_labels[i].text = "NO INVESTIGATION DATA RECORDED IN THIS SECTOR"
			if _mode == Mode.LOAD:
				_slot_buttons[i].disabled = true
			else:
				_slot_buttons[i].disabled = false


func _on_slot_selected(slot_idx: int) -> void:
	if _mode == Mode.SAVE:
		# Save current player/game state
		var main := get_parent()
		var stage_idx: int = main.stage_number if main and "stage_number" in main and main.stage_number > 0 else 1
		var stats: Dictionary = main.stats if main and "stats" in main else RankRules.new_stats()
		var bat: float = CameraState.battery
		var success := SaveMgrRef.save_game(slot_idx, stage_idx, stats, bat)
		if success:
			_refresh_slots()
			_on_back_pressed()
	else:
		var data := SaveMgrRef.load_game(slot_idx)
		if not data.is_empty():
			loaded.emit(data)
			_on_back_pressed()


func _on_back_pressed() -> void:
	visible = false
	get_tree().paused = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
