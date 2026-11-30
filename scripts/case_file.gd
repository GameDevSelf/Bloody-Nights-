extends CanvasLayer
## Tabbed Case File Dossier:
## Tab 1: Evidence Corkboard (9 slots + red-string investigative relationship graph)
## Tab 2: TOEM Photo Contact Sheet (thumbnails captured during investigation)
## Tab toggles it; 1/2 switches tabs; Esc closes cleanly.

var _list: VBoxContainer
var _title: Label
var _tab := 0
var _btn_board: Button
var _btn_album: Button
var _board_view: HBoxContainer
var _graph_canvas: Control
var _album_scroll: ScrollContainer
var _album_grid: GridContainer
var _album_empty: Label


func _ready() -> void:
	layer = 20
	visible = false
	var panel := PanelContainer.new()
	panel.theme = UITheme.get_theme()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(920, 540)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.05, 0.10, 0.96)
	style.border_color = Color(0.32, 0.88, 0.62)
	style.set_border_width_all(2)
	style.skew = Vector2(-0.03, 0.0)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 14)
	box.add_child(hdr_row)

	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.add_theme_font_override("font", UITheme.font("header"))
	_title.add_theme_font_size_override("font_size", 22)
	_title.add_theme_color_override("font_color", Color(0.35, 1.0, 0.65))
	hdr_row.add_child(_title)

	_btn_board = Button.new()
	_btn_board.text = "[1] EVIDENCE BOARD"
	_btn_board.pressed.connect(func() -> void: _set_tab(0))
	hdr_row.add_child(_btn_board)

	_btn_album = Button.new()
	_btn_album.text = "[2] PHOTO CONTACT SHEET"
	_btn_album.pressed.connect(func() -> void: _set_tab(1))
	hdr_row.add_child(_btn_album)

	box.add_child(HSeparator.new())

	# Tab 0: Evidence list (9 rows preserved for row_count()) + Red-String Corkboard Graph
	_board_view = HBoxContainer.new()
	_board_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board_view.add_theme_constant_override("separation", 18)
	box.add_child(_board_view)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	_board_view.add_child(_list)

	_graph_canvas = Control.new()
	_graph_canvas.custom_minimum_size = Vector2(310, 360)
	_graph_canvas.draw.connect(_draw_corkboard_graph)
	_board_view.add_child(_graph_canvas)

	# Tab 1: Captured Polaroid Contact Sheet
	_album_scroll = ScrollContainer.new()
	_album_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_album_scroll.visible = false
	box.add_child(_album_scroll)

	var album_vb := VBoxContainer.new()
	album_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_album_scroll.add_child(album_vb)

	_album_empty = Label.new()
	_album_empty.text = "No photographs developed yet. Raise the camcorder [Q / RMB] and press [SPACE / LMB] near an anomaly."
	_album_empty.add_theme_font_override("font", UITheme.font("serif"))
	_album_empty.add_theme_color_override("font_color", Color(0.65, 0.72, 0.78))
	_album_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	album_vb.add_child(_album_empty)

	_album_grid = GridContainer.new()
	_album_grid.columns = 4
	_album_grid.add_theme_constant_override("h_separation", 14)
	_album_grid.add_theme_constant_override("v_separation", 14)
	album_vb.add_child(_album_grid)

	var footer := Label.new()
	footer.text = "[1 / 2] SWITCH TAB     |     [TAB / ESC] CLOSE CASE FILE"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_theme_font_override("font", UITheme.font("mono"))
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color(0.55, 0.78, 0.88, 0.85))
	box.add_child(footer)

	Evidence.changed.connect(func(_f: int, _t: int) -> void: refresh())
	CameraState.photo_taken.connect(func(_h: bool) -> void:
		if visible:
			refresh()
	)
	refresh()
	_set_tab(0)


func _set_tab(idx: int) -> void:
	_tab = idx
	_board_view.visible = (idx == 0)
	_album_scroll.visible = (idx == 1)
	if idx == 1:
		_refresh_album()
	else:
		_graph_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("ui_cancel"):
			visible = false
			get_viewport().set_input_as_handled()
			return
		elif event is InputEventKey and event.pressed:
			if event.keycode == KEY_1:
				_set_tab(0)
				get_viewport().set_input_as_handled()
				return
			elif event.keycode == KEY_2:
				_set_tab(1)
				get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed("case_file"):
		var main := get_parent()
		if not visible and main and main.get("mode") != main.Mode.PLAYING:
			return
		visible = not visible
		if visible:
			refresh()
			_refresh_album()
			if DisplayServer.get_name() != "headless":
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif main and main.get("fp_view") and main.get("mode") == main.Mode.PLAYING:
			main.fp_view.capture_mouse()
		get_viewport().set_input_as_handled()


func refresh() -> void:
	_title.text = "CASE FILE   %d / %d" % [Evidence.count(), Evidence.total()]
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	for slot in Evidence.slots():
		var l := Label.new()
		l.add_theme_font_override("font", UITheme.font("serif") if slot.found else UITheme.font("mono"))
		l.add_theme_font_size_override("font_size", 15)
		if slot.found:
			l.text = "[x] " + slot.text
			l.add_theme_color_override("font_color", Color(0.92, 0.96, 0.94))
		else:
			l.text = "[ ] ???  " + slot.text
			l.add_theme_color_override("font_color", Color(0.45, 0.50, 0.56))
		_list.add_child(l)
	if _graph_canvas:
		_graph_canvas.queue_redraw()


func _refresh_album() -> void:
	for c in _album_grid.get_children():
		_album_grid.remove_child(c)
		c.queue_free()
	var items: Array = CameraState.photo_album
	_album_empty.visible = items.is_empty()
	for entry in items:
		var card := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.92, 0.91, 0.87)
		st.set_content_margin_all(8)
		st.content_margin_bottom = 14
		card.add_theme_stylebox_override("panel", st)
		var vb := VBoxContainer.new()
		card.add_child(vb)
		var tr := TextureRect.new()
		tr.texture = entry.get("tex", Assets.get_tex("item_photo"))
		tr.custom_minimum_size = Vector2(180, 118)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		vb.add_child(tr)
		var lbl := Label.new()
		lbl.text = str(entry.get("label", "PHOTO"))
		lbl.add_theme_font_override("font", UITheme.font("mono"))
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14))
		vb.add_child(lbl)
		_album_grid.add_child(card)


func _draw_corkboard_graph() -> void:
	# Corkboard background & red-string evidence connection map
	var sz := _graph_canvas.size
	_graph_canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.06, 0.05, 0.92))
	_graph_canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.45, 0.18, 0.14, 0.8), false, 2.0)
	var font := UITheme.font("mono")
	_graph_canvas.draw_string(font, Vector2(12, 22), "INVESTIGATION LINKS", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.92, 0.35, 0.32))

	var nodes := {
		"official": {"pos": Vector2(sz.x * 0.50, 72.0), "lbl": "THE OFFICIAL", "lit": Evidence.has_item("official_signature") or Evidence.has_item("verdict_recording")},
		"worker1": {"pos": Vector2(sz.x * 0.24, 185.0), "lbl": "FOUNDATION\nWORKER", "lit": Evidence.has_item("crew_photo") or Evidence.has_item("capsule")},
		"worker2": {"pos": Vector2(sz.x * 0.76, 185.0), "lbl": "NIGHT\nWORKER", "lit": Evidence.has_item("torn_log") or Evidence.has_item("clock_mechanism") or Evidence.has_item("night_worker_belongings")},
		"truth": {"pos": Vector2(sz.x * 0.50, 305.0), "lbl": "10:13 PM\nORIGINAL PHOTO", "lit": Evidence.has_item("original_photo")},
	}
	var edges := [
		["official", "worker1"],
		["official", "worker2"],
		["worker1", "truth"],
		["worker2", "truth"],
		["official", "truth"],
	]
	for e in edges:
		var a: Dictionary = nodes[e[0]]
		var b: Dictionary = nodes[e[1]]
		var active := bool(a.lit) or bool(b.lit)
		var col := Color(0.88, 0.14, 0.12, 0.92) if active else Color(0.45, 0.22, 0.20, 0.35)
		_graph_canvas.draw_line(a.pos, b.pos, col, 2.2 if active else 1.2)

	for k in nodes:
		var n: Dictionary = nodes[k]
		var p: Vector2 = n.pos
		var r := Rect2(p - Vector2(62, 24), Vector2(124, 48))
		var bg := Color(0.14, 0.16, 0.20, 0.95) if n.lit else Color(0.06, 0.07, 0.09, 0.85)
		var bd := Color(0.35, 0.95, 0.62) if n.lit else Color(0.42, 0.34, 0.32)
		_graph_canvas.draw_rect(r, bg)
		_graph_canvas.draw_rect(r, bd, false, 1.5)
		_graph_canvas.draw_circle(p - Vector2(0, 22), 4.0, Color(0.92, 0.16, 0.14)) # red pushpin
		var lines: PackedStringArray = str(n.lbl).split("\n")
		for li in lines.size():
			var lw := font.get_string_size(lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			_graph_canvas.draw_string(font, Vector2(p.x - lw * 0.5, p.y - 2.0 + float(li) * 14.0), lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.92, 0.95, 0.96) if n.lit else Color(0.55, 0.58, 0.62))


## Number of slot rows currently shown (for tests).
func row_count() -> int:
	return _list.get_child_count()
