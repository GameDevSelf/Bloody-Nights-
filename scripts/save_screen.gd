extends CanvasLayer
## Persona 3 Reload / Silent Hill multi-slot Save & Load Screen:
## - Dedicated AUTOSAVE slot (0) + 4 manual save slots (1..4)
## - Stage architectural thumbnail previews
## - Styled custom overwrite / delete confirmation modal

const SaveMgrRef = preload("res://scripts/save_mgr.gd")

signal closed
signal loaded(slot_data: Dictionary)

enum Mode { SAVE, LOAD }

const STAGE_THUMBS := {
	1: "cutscene_intro",
	2: "cutscene_hall",
	3: "cutscene_exhibition",
	4: "cutscene_clock",
	5: "cutscene_tunnel",
	6: "cutscene_sealed",
}

var _mode: Mode = Mode.SAVE
var _slot_indices: Array[int] = [0, 1, 2, 3, 4]
var _slot_buttons: Array[Button] = []
var _delete_buttons: Array[Button] = []
var _slot_labels: Array[Label] = []
var _slot_thumbs: Array[TextureRect] = []
var _title_label: Label
var _confirm_modal: PanelContainer
var _confirm_label: Label
var _pending_action: Callable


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
	root.theme = UITheme.get_theme()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.offset_left = -480.0
	root.offset_right = 480.0
	root.offset_top = -300.0
	root.offset_bottom = 300.0
	add_child(root)

	_title_label = Label.new()
	_title_label.text = "SYSTEM // SAVE DATA"
	_title_label.position = Vector2(20, 8)
	_title_label.add_theme_font_override("font", UITheme.font("header"))
	_title_label.add_theme_font_size_override("font_size", 28)
	_title_label.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95))
	root.add_child(_title_label)

	var subtitle := Label.new()
	subtitle.text = "SELECT AN ARCHIVE FILE TO RECORD OR RESTORE INVESTIGATION TIMELINE"
	subtitle.position = Vector2(22, 44)
	subtitle.add_theme_font_override("font", UITheme.font("mono"))
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.60, 0.65, 0.72))
	root.add_child(subtitle)

	var slot_container := VBoxContainer.new()
	slot_container.position = Vector2(20, 74)
	slot_container.size = Vector2(920, 450)
	slot_container.add_theme_constant_override("separation", 10)
	root.add_child(slot_container)

	for slot_idx in _slot_indices:
		var slot_card := PanelContainer.new()
		slot_card.custom_minimum_size = Vector2(920, 76)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.06, 0.08, 0.13, 0.92) if slot_idx > 0 else Color(0.05, 0.11, 0.10, 0.94)
		sb.border_width_left = 6
		sb.border_color = Color(0.20, 0.65, 0.95) if slot_idx > 0 else Color(0.32, 0.95, 0.62)
		sb.set_content_margin_all(8)
		slot_card.add_theme_stylebox_override("panel", sb)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 14)
		slot_card.add_child(hbox)

		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(92, 56)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		hbox.add_child(thumb)
		_slot_thumbs.append(thumb)

		var slot_num := Label.new()
		slot_num.text = "AUTO" if slot_idx == 0 else ("FILE %02d" % slot_idx)
		slot_num.custom_minimum_size = Vector2(88, 0)
		slot_num.add_theme_font_override("font", UITheme.font("header"))
		slot_num.add_theme_font_size_override("font_size", 18)
		slot_num.add_theme_color_override("font_color", Color(0.40, 1.0, 0.65) if slot_idx == 0 else Color(0.88, 0.92, 0.96))
		hbox.add_child(slot_num)

		var detail_lbl := Label.new()
		detail_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail_lbl.add_theme_font_override("font", UITheme.font("mono"))
		detail_lbl.add_theme_font_size_override("font_size", 13)
		detail_lbl.add_theme_color_override("font_color", Color(0.72, 0.78, 0.84))
		hbox.add_child(detail_lbl)
		_slot_labels.append(detail_lbl)

		var sidx := slot_idx
		var btn := Button.new()
		btn.text = "SELECT"
		btn.custom_minimum_size = Vector2(110, 42)
		btn.pressed.connect(func(): _on_slot_selected(sidx))
		hbox.add_child(btn)
		_slot_buttons.append(btn)

		var del_btn := Button.new()
		del_btn.text = "DEL"
		del_btn.custom_minimum_size = Vector2(64, 42)
		del_btn.pressed.connect(func(): _ask_confirm("Delete archive slot %s?" % ("AUTO" if sidx == 0 else ("FILE %02d" % sidx)), func():
			SaveMgrRef.delete_slot(sidx)
			_refresh_slots()
		))
		hbox.add_child(del_btn)
		_delete_buttons.append(del_btn)

		slot_container.add_child(slot_card)

	var back_btn := Button.new()
	back_btn.text = "[ ESC ]  RETURN"
	back_btn.position = Vector2(20, 540)
	back_btn.custom_minimum_size = Vector2(190, 38)
	back_btn.pressed.connect(_on_back_pressed)
	root.add_child(back_btn)

	# Custom styled confirmation modal for overwrite / delete
	_confirm_modal = PanelContainer.new()
	_confirm_modal.set_anchors_preset(Control.PRESET_CENTER)
	_confirm_modal.custom_minimum_size = Vector2(440, 170)
	_confirm_modal.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_confirm_modal.grow_vertical = Control.GROW_DIRECTION_BOTH
	_confirm_modal.visible = false
	var cm_sb := StyleBoxFlat.new()
	cm_sb.bg_color = Color(0.04, 0.05, 0.08, 0.98)
	cm_sb.border_color = Color(0.85, 0.18, 0.16)
	cm_sb.set_border_width_all(3)
	cm_sb.set_content_margin_all(22)
	_confirm_modal.add_theme_stylebox_override("panel", cm_sb)
	add_child(_confirm_modal)

	var cm_vb := VBoxContainer.new()
	cm_vb.add_theme_constant_override("separation", 18)
	_confirm_modal.add_child(cm_vb)
	_confirm_label = Label.new()
	_confirm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_label.add_theme_font_override("font", UITheme.font("header"))
	cm_vb.add_child(_confirm_label)
	var cm_btns := HBoxContainer.new()
	cm_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	cm_btns.add_theme_constant_override("separation", 20)
	cm_vb.add_child(cm_btns)
	var ok_b := Button.new()
	ok_b.text = "CONFIRM"
	ok_b.custom_minimum_size = Vector2(140, 38)
	ok_b.pressed.connect(func():
		_confirm_modal.visible = false
		if _pending_action.is_valid():
			_pending_action.call()
	)
	cm_btns.add_child(ok_b)
	var no_b := Button.new()
	no_b.text = "CANCEL"
	no_b.custom_minimum_size = Vector2(140, 38)
	no_b.pressed.connect(func(): _confirm_modal.visible = false)
	cm_btns.add_child(no_b)


func _ask_confirm(msg: String, cb: Callable) -> void:
	_confirm_label.text = msg
	_pending_action = cb
	_confirm_modal.visible = true


func open_save_screen() -> void:
	_mode = Mode.SAVE
	_title_label.text = "SYSTEM // SAVE ARCHIVE"
	_title_label.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95))
	_confirm_modal.visible = false
	_refresh_slots()
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_slot_buttons[1].grab_focus()


func open_load_screen() -> void:
	_mode = Mode.LOAD
	_title_label.text = "SYSTEM // LOAD ARCHIVE"
	_title_label.add_theme_color_override("font_color", Color(0.78, 0.20, 0.22))
	_confirm_modal.visible = false
	_refresh_slots()
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_slot_buttons[0].grab_focus()


func _refresh_slots() -> void:
	for i in _slot_indices.size():
		var slot_idx := _slot_indices[i]
		var info := SaveMgrRef.slot_info(slot_idx)
		var exists := bool(info.get("exists", false))
		_delete_buttons[i].disabled = not exists
		if exists:
			var stg: int = int(info.get("stage", 1))
			_slot_thumbs[i].texture = Assets.get_tex(STAGE_THUMBS.get(stg, "cutscene_intro"))
			_slot_thumbs[i].modulate = Color(1, 1, 1, 1)
			_slot_labels[i].text = "%s  |  STAGE %d  |  TIME: %s\n%s  |  EVIDENCE: %d/9  |  BAT: %d%%" % [
				info.get("location", "Unknown"), stg, info.get("playtime", "00:00"),
				info.get("date", "---"), int(info.get("evidence_count", 0)), int(info.get("battery", 100))
			]
			_slot_buttons[i].disabled = (_mode == Mode.SAVE and slot_idx == 0)
			_slot_buttons[i].text = "AUTO" if (_mode == Mode.SAVE and slot_idx == 0) else ("SAVE" if _mode == Mode.SAVE else "LOAD")
		else:
			_slot_thumbs[i].texture = Assets.get_tex("title_backdrop")
			_slot_thumbs[i].modulate = Color(0.25, 0.28, 0.32, 0.5)
			_slot_labels[i].text = "NO INVESTIGATION DATA RECORDED IN THIS SECTOR"
			_slot_buttons[i].disabled = (_mode == Mode.LOAD or slot_idx == 0)
			_slot_buttons[i].text = "AUTO" if slot_idx == 0 else ("SAVE" if _mode == Mode.SAVE else "EMPTY")


func _do_save(slot_idx: int) -> void:
	var main := get_parent()
	var stage_idx: int = main.stage_number if main and "stage_number" in main and main.stage_number > 0 else 1
	var stats: Dictionary = main.stats if main and "stats" in main else RankRules.new_stats()
	var bat: float = CameraState.battery
	if SaveMgrRef.save_game(slot_idx, stage_idx, stats, bat):
		_refresh_slots()
		_on_back_pressed()


func _on_slot_selected(slot_idx: int) -> void:
	if _mode == Mode.SAVE:
		if slot_idx == 0:
			return
		var info := SaveMgrRef.slot_info(slot_idx)
		if info.get("exists", false):
			_ask_confirm("Overwrite existing data in FILE %02d?" % slot_idx, func(): _do_save(slot_idx))
		else:
			_do_save(slot_idx)
	else:
		var data := SaveMgrRef.load_game(slot_idx)
		if not data.is_empty():
			loaded.emit(data)
			_on_back_pressed()


func _on_back_pressed() -> void:
	_confirm_modal.visible = false
	visible = false
	var par := get_parent()
	var pm := par.get_node_or_null("PauseMenu") if par else null
	if pm != null and pm.visible:
		pm._resume.grab_focus()
	else:
		get_tree().paused = false
		if par and par.get("screens") and not par.screens._menu_buttons.is_empty():
			par.screens._menu_buttons[par.screens._selected_index].grab_focus()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		if _confirm_modal.visible:
			_confirm_modal.visible = false
		else:
			_on_back_pressed()
