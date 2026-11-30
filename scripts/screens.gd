extends CanvasLayer
## Game dashboard menu, opening story animation, stage cards and ending screens.
## Designed with Persona 3 angular UI layout and Outlast camcorder HUD aesthetic.

signal start_requested
signal prologue_requested
signal load_requested
signal config_requested
signal chapter_requested(stage_num: int)

enum MenuState { DASHBOARD, DOSSIER, RECORDS, CONTROLS, PROLOGUE, ENDING, CHAPTERS }

var state: MenuState = MenuState.DASHBOARD

# Root containers
var _bg: ColorRect
var _dashboard_ui: Control
var _title_fx: Control
var _dossier_ui: Control
var _records_ui: Control
var _controls_ui: Control
var _chapters_ui: Control
var _prologue_ui: Control
var _ending_ui: Control
var _ending_rank_stamp: Label
var _last_hover_ms := 0

# Legacy / test compatibility fields
var _card: Label
var _card_tween: Tween
var _title: Label
var _body: Label
var _prompt: Label

# Dashboard interactive elements
var _menu_buttons: Array[Button] = []
var _menu_subs: Array[String] = []
var _selected_index := 0
var _timecode := 0.0
var _rec_label: Label
var _rec_dot: ColorRect
var _vhs_timer := 0.0
var _stat_ev_label: Label
var _menu_desc_label: Label

# Prologue animation state
var _prologue_step := 0
var _prologue_timer := 0.0
var _prologue_active := false
var _prologue_callback: Callable
var _prologue_text: Label
var _prologue_sub: Label
var _prologue_art: TextureRect
var _prologue_flash: ColorRect


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bg = ColorRect.new()
	_bg.color = Color(0.015, 0.02, 0.03, 1.0)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	_build_dashboard_ui()
	_build_dossier_ui()
	_build_records_ui()
	_build_controls_ui()
	_build_chapters_ui()
	_build_prologue_ui()
	_build_ending_ui()
	_build_stage_card()

	show_title()


func is_covering() -> bool:
	return _bg.visible


func hide_all() -> void:
	_bg.visible = false
	_prologue_active = false
	_hide_submenus()


func _hide_submenus() -> void:
	_dashboard_ui.visible = false
	_dossier_ui.visible = false
	_records_ui.visible = false
	_controls_ui.visible = false
	if _chapters_ui:
		_chapters_ui.visible = false
	_prologue_ui.visible = false
	_ending_ui.visible = false


# ---------------- Dashboard Menu (Persona 3 + Outlast) ----------------

func _build_dashboard_ui() -> void:
	_dashboard_ui = Control.new()
	_dashboard_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.add_child(_dashboard_ui)

	# 1. Authored Menara Sultan Abdul Samad backdrop (fallback to palace hall)
	var hall_tex: Texture2D = Assets.get_tex("title_backdrop")
	if hall_tex == null and ResourceLoader.exists("res://assets/palace_hall.png"):
		hall_tex = load("res://assets/palace_hall.png") as Texture2D
	if hall_tex:
		var bg_pic := TextureRect.new()
		bg_pic.texture = hall_tex
		bg_pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_pic.modulate = Color(0.55, 0.58, 0.65, 0.62)
		_dashboard_ui.add_child(bg_pic)

	# Animated monsoon rain & trembling 10:13 clock watermark behind dashboard UI
	_title_fx = Control.new()
	_title_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_fx.draw.connect(_draw_title_fx)
	_dashboard_ui.add_child(_title_fx)

	# 2. Top Outlast Camcorder Bar
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 56.0
	var bar_st := StyleBoxFlat.new()
	bar_st.bg_color = Color(0.01, 0.02, 0.04, 0.88)
	bar_st.border_color = Color(0.15, 0.45, 0.35, 0.8)
	bar_st.set_border_width_all(1)
	bar_st.set_content_margin_all(12)
	top_bar.add_theme_stylebox_override("panel", bar_st)
	_dashboard_ui.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_bar.add_child(top_hbox)

	var rec_box := HBoxContainer.new()
	rec_box.add_theme_constant_override("separation", 8)
	top_hbox.add_child(rec_box)

	_rec_dot = ColorRect.new()
	_rec_dot.color = Color(0.9, 0.1, 0.1)
	_rec_dot.custom_minimum_size = Vector2(14, 14)
	rec_box.add_child(_rec_dot)

	_rec_label = Label.new()
	_rec_label.text = "REC  10:13:00 PM  [HD 1080p]"
	_rec_label.add_theme_font_size_override("font_size", 16)
	_rec_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	rec_box.add_child(_rec_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(spacer)

	var loc_label := Label.new()
	loc_label.text = "SULTAN ABDUL SAMAD ARCHIVE // 25TH HOUR"
	loc_label.add_theme_font_size_override("font_size", 15)
	loc_label.add_theme_color_override("font_color", Color(0.3, 0.95, 0.65))
	top_hbox.add_child(loc_label)

	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(spacer2)

	var bat_label := Label.new()
	bat_label.text = "BAT 100% [SP AUTO F2.4]"
	bat_label.add_theme_font_size_override("font_size", 15)
	bat_label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	top_hbox.add_child(bat_label)

	# 3. Left Persona 3 Angular Menu Options (proportional anchors + authored title logo)
	var left_box := VBoxContainer.new()
	left_box.theme = UITheme.get_theme()
	left_box.anchor_left = 0.06
	left_box.anchor_top = 0.12
	left_box.anchor_right = 0.44
	left_box.anchor_bottom = 0.94
	left_box.add_theme_constant_override("separation", 9)
	_dashboard_ui.add_child(left_box)

	var logo_tex := Assets.get_tex("title_logo")
	if logo_tex:
		var logo_rect := TextureRect.new()
		logo_rect.texture = logo_tex
		logo_rect.custom_minimum_size = Vector2(380, 92)
		logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		left_box.add_child(logo_rect)
	else:
		var title_lbl := Label.new()
		title_lbl.text = "BLOODY NIGHTS"
		title_lbl.add_theme_font_override("font", UITheme.font("header"))
		title_lbl.add_theme_font_size_override("font_size", 46)
		title_lbl.add_theme_color_override("font_color", Color(0.92, 0.12, 0.12))
		left_box.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "MENARA SULTAN ABDUL SAMAD // THE 25TH HOUR"
	sub_lbl.add_theme_font_override("font", UITheme.font("mono"))
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", Color(0.42, 0.88, 1.0))
	left_box.add_child(sub_lbl)

	var separator := HSeparator.new()
	separator.custom_minimum_size = Vector2(0, 6)
	left_box.add_child(separator)

	# Persona 3 Skewed Buttons
	var buttons_data := [
		{"id": "play", "text": "ENTER THE PALACE", "sub": "Begin the investigation at 10:13 PM"},
		{"id": "prologue", "text": "OPENING PROLOGUE", "sub": "Replay the clock tower transformation"},
		{"id": "chapters", "text": "CHAPTER ARCHIVE", "sub": "Replay individual wings (unlocked on first clear)"},
		{"id": "dossier", "text": "CASE DOSSIER", "sub": "Official records vs photographed evidence"},
		{"id": "records", "text": "RANKINGS & STATS", "sub": "Best score, investigation rank and times"},
		{"id": "controls", "text": "HOW TO PLAY & CONTROLS", "sub": "Camera POV, hiding spots, and keybinds"},
		{"id": "load", "text": "LOAD ARCHIVE", "sub": "Restore a saved investigation"},
		{"id": "config", "text": "SYSTEM CONFIG", "sub": "Difficulty, palette, audio, 3D & keybinds"},
	]

	_menu_buttons.clear()
	_menu_subs.clear()
	for i in buttons_data.size():
		var b_data: Dictionary = buttons_data[i]
		_menu_subs.append(b_data.sub)
		var btn := _create_p3_button(b_data.text, b_data.sub, i)
		left_box.add_child(btn)
		_menu_buttons.append(btn)

	# 4. Right Side Investigation Status Dossier Panel
	var right_panel := PanelContainer.new()
	right_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_panel.offset_left = -440.0
	right_panel.offset_top = 110.0
	right_panel.offset_right = -60.0
	right_panel.offset_bottom = 580.0
	var rp_st := StyleBoxFlat.new()
	rp_st.bg_color = Color(0.02, 0.05, 0.12, 0.92)
	rp_st.border_color = Color(0.2, 0.85, 0.5)
	rp_st.set_border_width_all(2)
	rp_st.skew = Vector2(-0.06, 0.0)
	rp_st.set_content_margin_all(18)
	right_panel.add_theme_stylebox_override("panel", rp_st)
	_dashboard_ui.add_child(right_panel)

	var rp_vbox := VBoxContainer.new()
	rp_vbox.add_theme_constant_override("separation", 12)
	right_panel.add_child(rp_vbox)

	var dossier_hdr := Label.new()
	dossier_hdr.text = "INVESTIGATION DOSSIER"
	dossier_hdr.add_theme_font_size_override("font_size", 20)
	dossier_hdr.add_theme_color_override("font_color", Color(0.35, 1.0, 0.6))
	rp_vbox.add_child(dossier_hdr)

	_stat_ev_label = Label.new()
	_stat_ev_label.add_theme_font_size_override("font_size", 15)
	_stat_ev_label.add_theme_color_override("font_color", Color(0.85, 0.92, 0.96))
	rp_vbox.add_child(_stat_ev_label)
	_refresh_dashboard_stats()

	var separator2 := HSeparator.new()
	rp_vbox.add_child(separator2)

	var notice_lbl := Label.new()
	notice_lbl.text = "RULE OF SURVIVAL:\nThe entities inside only manifest on camcorder night-vision. You cannot fight. Look to document. Hide or run."
	notice_lbl.add_theme_font_size_override("font_size", 14)
	notice_lbl.add_theme_color_override("font_color", Color(0.95, 0.45, 0.45))
	notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rp_vbox.add_child(notice_lbl)

	var separator3 := HSeparator.new()
	rp_vbox.add_child(separator3)

	_menu_desc_label = Label.new()
	_menu_desc_label.text = "> " + (_menu_subs[0] if not _menu_subs.is_empty() else "")
	_menu_desc_label.add_theme_font_size_override("font_size", 14)
	_menu_desc_label.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0))
	_menu_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rp_vbox.add_child(_menu_desc_label)


func _create_p3_button(text: String, sub: String, index: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(440, 44)
	btn.add_theme_font_override("font", UITheme.font("header"))
	btn.add_theme_font_size_override("font_size", 16)

	var normal_st := StyleBoxFlat.new()
	normal_st.bg_color = Color(0.03, 0.08, 0.22, 0.92)
	normal_st.border_color = Color(0.2, 0.65, 0.85)
	normal_st.set_border_width_all(2)
	normal_st.skew = Vector2(-0.12, 0.0)
	normal_st.set_content_margin_all(8)
	normal_st.content_margin_left = 22

	var hover_st := StyleBoxFlat.new()
	hover_st.bg_color = Color(0.45, 0.08, 0.08, 0.96)
	hover_st.border_color = Color(0.35, 1.0, 0.6)
	hover_st.set_border_width_all(3)
	hover_st.skew = Vector2(-0.12, 0.0)
	hover_st.set_content_margin_all(8)
	hover_st.content_margin_left = 32

	btn.add_theme_stylebox_override("normal", normal_st)
	btn.add_theme_stylebox_override("hover", hover_st)
	btn.add_theme_stylebox_override("focus", hover_st)
	btn.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.45))

	btn.mouse_entered.connect(func() -> void:
		_selected_index = index
		if _menu_desc_label:
			_menu_desc_label.text = "> " + sub
		var now := Time.get_ticks_msec()
		if now - _last_hover_ms >= 40:
			_last_hover_ms = now
			CameraState.sound.emit("blip")
	)
	btn.focus_entered.connect(func() -> void:
		_selected_index = index
		if _menu_desc_label:
			_menu_desc_label.text = "> " + sub
	)
	btn.pressed.connect(func() -> void: _on_menu_item_selected(index))
	return btn


func _on_menu_item_selected(index: int) -> void:
	CameraState.sound.emit("shutter")
	match index:
		0: # Enter the palace
			start_requested.emit()
		1: # Prologue animation
			play_prologue(func() -> void: show_title())
		2: # Chapter archive replay
			_show_chapters()
		3: # Dossier
			_show_dossier()
		4: # Records
			_show_records()
		5: # Controls
			_show_controls()
		6: # Load archive
			load_requested.emit()
		7: # System config
			config_requested.emit()


func _draw_title_fx() -> void:
	var sz := _title_fx.size
	# Subtle drifting monsoon rain streaks
	for i in 36:
		var rx := fmod(float(i) * 41.0 + _timecode * 95.0, sz.x)
		var ry := fmod(float(i) * 73.0 + _timecode * 420.0, sz.y)
		_title_fx.draw_line(Vector2(rx, ry), Vector2(rx - 4.0, ry + 26.0), Color(0.55, 0.72, 0.88, 0.14), 1.0)
	# Trembling 10:13 PM Dark Hour clock watermark in lower right
	var jitter := Vector2(sin(_timecode * 29.0) * 1.5, cos(_timecode * 37.0) * 1.0)
	var f := UITheme.font("mono")
	_title_fx.draw_string(f, Vector2(sz.x - 245.0, sz.y - 26.0) + jitter, "CLOCK JAMMED // 22:13:00", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.95, 0.25, 0.22, 0.65))


func _build_chapters_ui() -> void:
	_chapters_ui = Control.new()
	_chapters_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapters_ui.visible = false
	_bg.add_child(_chapters_ui)

	var p := PanelContainer.new()
	p.theme = UITheme.get_theme()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(720, 480)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	_chapters_ui.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)

	var h := Label.new()
	h.text = "CHAPTER ARCHIVE — WING SELECT"
	h.add_theme_font_override("font", UITheme.font("header"))
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", Color(0.35, 1.0, 0.65))
	vb.add_child(h)

	var note := Label.new()
	note.name = "ChapterNote"
	note.add_theme_font_override("font", UITheme.font("mono"))
	note.add_theme_font_size_override("font_size", 13)
	vb.add_child(note)

	for s_i in range(1, StageData.COUNT + 1):
		var sd := StageData.get_stage(s_i)
		var b := Button.new()
		b.name = "StageBtn_%d" % s_i
		b.text = "%s — %s" % [sd.title, sd.subtitle]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 42)
		var sn := s_i
		b.pressed.connect(func(): chapter_requested.emit(sn))
		vb.add_child(b)

	var back_b := Button.new()
	back_b.text = "BACK TO DASHBOARD (Esc)"
	back_b.pressed.connect(func(): show_title())
	vb.add_child(back_b)


func _show_chapters() -> void:
	state = MenuState.CHAPTERS
	_hide_submenus()
	_chapters_ui.visible = true
	var unlocked := Records.is_cleared()
	var nlbl: Label = _chapters_ui.find_child("ChapterNote", true, false)
	if nlbl:
		nlbl.text = "ALL 6 WINGS UNLOCKED FOR EVIDENCE HUNTING" if unlocked else "STAGE 1 AVAILABLE — COMPLETE ANY ENDING TO UNLOCK ALL 6 WINGS"
		nlbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if unlocked else Color(0.95, 0.55, 0.45))
	for s_i in range(1, StageData.COUNT + 1):
		var b: Button = _chapters_ui.find_child("StageBtn_%d" % s_i, true, false)
		if b:
			b.disabled = (not unlocked and s_i > 1)


# ---------------- Dossier Sub-Menu ----------------

func _build_dossier_ui() -> void:
	_dossier_ui = Control.new()
	_dossier_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dossier_ui.visible = false
	_bg.add_child(_dossier_ui)

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(860, 560)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.02, 0.04, 0.1, 0.96)
	st.border_color = Color(0.3, 0.9, 0.6)
	st.set_border_width_all(2)
	st.set_content_margin_all(24)
	p.add_theme_stylebox_override("panel", st)
	_dossier_ui.add_child(p)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	p.add_child(vbox)

	var h := Label.new()
	h.text = "OFFICIAL RECORD VS. PHOTOGRAPHIC EVIDENCE (9 SLOTS)"
	h.add_theme_font_size_override("font_size", 22)
	h.add_theme_color_override("font_color", Color(0.35, 1.0, 0.6))
	vbox.add_child(h)

	var desc := Label.new()
	desc.text = "The official record erased two workers sealed in the building. Reconstruct the truth by photographing anomalies in camcorder view."
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.75, 0.8, 0.85))
	vbox.add_child(desc)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 380)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var list := VBoxContainer.new()
	list.name = "List"
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	var back_btn := Button.new()
	back_btn.text = "BACK TO DASHBOARD (Esc / Enter)"
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.pressed.connect(func() -> void: show_title())
	vbox.add_child(back_btn)


func _show_dossier() -> void:
	state = MenuState.DOSSIER
	_hide_submenus()
	_dossier_ui.visible = true

	var list: VBoxContainer = _dossier_ui.find_child("List", true, false)
	for child in list.get_children():
		child.queue_free()

	for id in Evidence.KEY_ITEMS:
		var has: bool = Evidence.has_item(id)
		var item_box := HBoxContainer.new()
		var badge := Label.new()
		badge.text = "[ FOUND ]" if has else "[ ERASED ]"
		badge.add_theme_color_override("font_color", Color(0.3, 1.0, 0.5) if has else Color(0.8, 0.3, 0.3))
		badge.custom_minimum_size = Vector2(100, 0)
		item_box.add_child(badge)

		var info := Label.new()
		info.text = "%s — %s" % [Evidence.NAMES[id], "Documented in archive." if has else Evidence.HINTS[id]]
		info.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0) if has else Color(0.6, 0.65, 0.7))
		item_box.add_child(info)
		list.add_child(item_box)


# ---------------- Records Sub-Menu ----------------

func _build_records_ui() -> void:
	_records_ui = Control.new()
	_records_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_records_ui.visible = false
	_bg.add_child(_records_ui)

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(700, 480)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.02, 0.05, 0.12, 0.96)
	st.border_color = Color(0.35, 0.7, 1.0)
	st.set_border_width_all(2)
	st.set_content_margin_all(26)
	p.add_theme_stylebox_override("panel", st)
	_records_ui.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 18)
	p.add_child(vb)

	var h := Label.new()
	h.text = "INVESTIGATION ARCHIVE & RANKINGS"
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	vb.add_child(h)

	var stats_lbl := Label.new()
	stats_lbl.name = "StatsLabel"
	stats_lbl.add_theme_font_size_override("font_size", 16)
	stats_lbl.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
	vb.add_child(stats_lbl)

	var back_btn := Button.new()
	back_btn.text = "BACK TO DASHBOARD (Esc / Enter)"
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.pressed.connect(func() -> void: show_title())
	vb.add_child(back_btn)


func _show_records() -> void:
	state = MenuState.RECORDS
	_hide_submenus()
	_records_ui.visible = true

	var best := Records.best()
	var rank := RankRules.rank(best) if best > 0 else "D"
	var lbl: Label = _records_ui.find_child("StatsLabel", true, false)
	lbl.text = "HISTORIC PERFORMANCE:\n\n- Best Score: %d points\n- Attained Rank: [ RANK %s ]\n\nRANK CRITERIA:\n- S Rank: 850+ pts (Break The Cycle, All 9 Evidence items, rapid completion)\n- A Rank: 650+ pts\n- B Rank: 450+ pts\n- C Rank: 250+ pts\n- D Rank: Below 250 pts\n\nNOTE: Escaping without evidence triggers the Sealed or Official Record endings." % [best, rank]


# ---------------- Controls Sub-Menu ----------------

func _build_controls_ui() -> void:
	_controls_ui = Control.new()
	_controls_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_controls_ui.visible = false
	_bg.add_child(_controls_ui)

	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(740, 520)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.02, 0.04, 0.1, 0.96)
	st.border_color = Color(0.3, 0.85, 0.6)
	st.set_border_width_all(2)
	st.set_content_margin_all(26)
	p.add_theme_stylebox_override("panel", st)
	_controls_ui.add_child(p)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	p.add_child(vb)

	var h := Label.new()
	h.text = "FIELD OPERATIONS & CONTROLS"
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", Color(0.35, 1.0, 0.6))
	vb.add_child(h)

	var c_lbl := Label.new()
	c_lbl.text = "- W, A, S, D / Arrow Keys : Move through the palace halls\n- Shift (Hold) : Sprint (only when camcorder is lowered)\n- Q / Right Mouse : Raise / Lower Camcorder (toggles night-vision)\n- Space / Left Mouse : Snap Evidence Photograph (when camcorder is raised)\n- E : Hide inside lockers / under desks (breaks line of sight)\n- Tab : View Case File Album & Missing Clues\n- Esc : Pause Menu (sound / accessibility settings)\n- F4 : Toggle Camera Shake Reduction\n\nSURVIVAL TIP:\nRunning creates loud footsteps that alert nearby entities. Walking with the camcorder raised is silent, but your glowing viewfinder increases their sighting range."
	c_lbl.add_theme_font_size_override("font_size", 15)
	c_lbl.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
	c_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(c_lbl)

	var back_btn := Button.new()
	back_btn.text = "BACK TO DASHBOARD (Esc / Enter)"
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.pressed.connect(func() -> void: show_title())
	vb.add_child(back_btn)


func _show_controls() -> void:
	state = MenuState.CONTROLS
	_hide_submenus()
	_controls_ui.visible = true


# ---------------- Opening Story Animation (Cinematic Prologue) ----------------

func _build_prologue_ui() -> void:
	_prologue_ui = Control.new()
	_prologue_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_ui.visible = false
	_bg.add_child(_prologue_ui)

	# Fullscreen atmospheric background
	_prologue_art = TextureRect.new()
	_prologue_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prologue_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_prologue_art.modulate = Color(1, 1, 1, 1)
	_prologue_ui.add_child(_prologue_art)

	# Scanline / vignette overlay
	var vig := ColorRect.new()
	vig.color = Color(0, 0, 0, 0.45)
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_ui.add_child(vig)

	# Narrative Text Box (Persona 3 skewed style at bottom)
	var txt_box := PanelContainer.new()
	txt_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	txt_box.offset_left = 60.0
	txt_box.offset_right = -60.0
	txt_box.offset_top = -220.0
	txt_box.offset_bottom = -30.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.015, 0.05, 0.16, 0.95)
	st.border_color = Color(0.3, 0.9, 0.6)
	st.set_border_width_all(2)
	st.skew = Vector2(-0.08, 0.0)
	st.set_content_margin_all(18)
	txt_box.add_theme_stylebox_override("panel", st)
	_prologue_ui.add_child(txt_box)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	txt_box.add_child(vb)

	_prologue_sub = Label.new()
	_prologue_sub.add_theme_font_size_override("font_size", 16)
	_prologue_sub.add_theme_color_override("font_color", Color(0.35, 1.0, 0.6))
	vb.add_child(_prologue_sub)

	_prologue_text = Label.new()
	_prologue_text.add_theme_font_size_override("font_size", 20)
	_prologue_text.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	_prologue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prologue_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_prologue_text)

	var skip_lbl := Label.new()
	skip_lbl.text = "Enter / Click: Next     Esc: Skip Prologue"
	skip_lbl.add_theme_font_size_override("font_size", 13)
	skip_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8, 0.8))
	skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(skip_lbl)

	# Fullscreen flash rect for shock transitions
	_prologue_flash = ColorRect.new()
	_prologue_flash.color = Color(1, 1, 1, 0)
	_prologue_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_ui.add_child(_prologue_flash)


## Plays the 4-phase opening story animation detailing the 10:13 PM anomaly.
func play_prologue(on_finish: Callable) -> void:
	state = MenuState.PROLOGUE
	_hide_submenus()
	_prologue_ui.visible = true
	_bg.visible = true
	_prologue_active = true
	_prologue_callback = on_finish
	_prologue_step = 0
	_prologue_timer = 0.0
	_advance_prologue_step()


func _advance_prologue_step() -> void:
	_prologue_step += 1
	_prologue_timer = 0.0
	if _prologue_art:
		_prologue_art.pivot_offset = _prologue_art.size * 0.5
		_prologue_art.scale = Vector2(1.0, 1.0)
		create_tween().tween_property(_prologue_art, "scale", Vector2(1.06, 1.06), 5.2).set_trans(Tween.TRANS_SINE)

	match _prologue_step:
		1: # Scene 1: Arrival at Sultan Abdul Samad Building (22:11 PM)
			_prologue_art.texture = Assets.get_tex("cutscene_intro")
			_prologue_art.modulate = Color(0.82, 0.86, 0.95, 0.95)
			_prologue_sub.text = "OCTOBER 13 — 22:11 PM // MENARA SULTAN ABDUL SAMAD"
			_prologue_text.text = "You were hired as a freelance documentation photographer. The historic Sultan Abdul Samad Building is scheduled for government archive closure.\n\nYour task: document every corridor before midnight."
			CameraState.sound.emit("blip")
		2: # Scene 2: The Locked Gates (22:12 PM)
			_prologue_art.texture = Assets.get_tex("cutscene_hall")
			_prologue_art.modulate = Color(0.75, 0.72, 0.80, 0.95)
			_prologue_sub.text = "22:12 PM // THE LOCKED PERIMETER"
			_prologue_text.text = "The caretaker handed you the master key, pale and trembling.\n\n'Do not stay past ten,' he whispered. 'And whatever you do, never enter the clock tower.'\n\nHe chained the iron gates behind you from the outside. You are locked in."
			CameraState.sound.emit("door")
		3: # Scene 3: 10:13 PM - The Hidden Hour Strikes
			_prologue_art.texture = Assets.get_tex("cutscene_clock")
			_prologue_art.modulate = Color(0.95, 0.55, 0.55, 0.98)
			_prologue_sub.text = "22:13:00 PM // ANOMALY DETECTED — THE 25TH HOUR"
			_prologue_text.text = "A deep bell tolls from the clock tower. The mechanism freezes.\n\nModern time ceases. Plaster cracks away, exposing century-old blood-stained brick. The 25th Hour has begun."
			CameraState.sound.emit("bell")
			CameraState.sound.emit("static")
			CameraState.impact.emit(0.85)
			_flash_screen(Color(0.8, 0.1, 0.1, 0.85))
		4: # Scene 4: The Palace Reshapes
			_prologue_art.texture = Assets.get_tex("cutscene_tunnel")
			_prologue_art.modulate = Color(0.88, 0.82, 0.84, 0.96)
			_prologue_sub.text = "INSIDE THE TOWER // THE FORBIDDEN RECORD"
			_prologue_text.text = "Ancient Malay royal portraits bleed down the walls. Two workers buried alive during construction replay their final moments.\n\nThe official record erased them. Only your camcorder can reveal the truth."
			CameraState.sound.emit("creak")
			CameraState.sound.emit("stinger")
			CameraState.impact.emit(0.6)
			_flash_screen(Color(1, 1, 1, 0.7))
		5: # Scene 5: Power on night vision & begin
			_prologue_art.texture = Assets.get_tex("cutscene_sealed")
			_prologue_art.modulate = Color(0.55, 1.0, 0.72, 0.96)
			_prologue_sub.text = "CAMCORDER ONLINE // NIGHT VISION ACTIVE"
			_prologue_text.text = "Turn on the viewfinder. Photograph the evidence. Escape the cycle.\n\nBEGIN INVESTIGATION."
			CameraState.sound.emit("shutter")
			_flash_screen(Color(0.3, 1.0, 0.5, 0.6))
		_:
			_finish_prologue()


func _flash_screen(col: Color) -> void:
	_prologue_flash.color = col
	var tw := create_tween()
	tw.tween_property(_prologue_flash, "color:a", 0.0, 0.45)


func _finish_prologue() -> void:
	_prologue_active = false
	_hide_submenus()
	if _prologue_callback.is_valid():
		var cb := _prologue_callback
		_prologue_callback = Callable()
		cb.call()


# ---------------- Endings & Legacy Screens Compatibility ----------------

func _build_ending_ui() -> void:
	_ending_ui = Control.new()
	_ending_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ending_ui.visible = false
	_bg.add_child(_ending_ui)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(800, 0)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 22)
	_ending_ui.add_child(box)

	_title = Label.new()
	_title.add_theme_font_override("font", UITheme.font("header"))
	_title.add_theme_font_size_override("font_size", 42)
	_title.add_theme_color_override("font_color", Color(0.9, 0.15, 0.15))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)

	_ending_rank_stamp = Label.new()
	_ending_rank_stamp.add_theme_font_override("font", UITheme.font("header"))
	_ending_rank_stamp.add_theme_font_size_override("font_size", 26)
	_ending_rank_stamp.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_ending_rank_stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_ending_rank_stamp)

	_body = Label.new()
	_body.add_theme_font_override("font", UITheme.font("serif"))
	_body.add_theme_font_size_override("font_size", 18)
	_body.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)

	_prompt = Label.new()
	_prompt.add_theme_font_override("font", UITheme.font("mono"))
	_prompt.add_theme_font_size_override("font_size", 16)
	_prompt.add_theme_color_override("font_color", Color(0.4, 0.9, 0.6))
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_prompt)


func _build_stage_card() -> void:
	_card = Label.new()
	_card.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.position.y = 42
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.add_theme_font_override("font", UITheme.font("header"))
	_card.add_theme_font_size_override("font_size", 20)
	_card.add_theme_color_override("font_color", Color(0.94, 0.92, 0.90))
	_card.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	_card.add_theme_constant_override("outline_size", 5)
	var ban := StyleBoxFlat.new()
	ban.bg_color = Color(0.02, 0.03, 0.06, 0.78)
	ban.border_color = Color(0.75, 0.14, 0.14, 0.9)
	ban.border_width_top = 2
	ban.border_width_bottom = 2
	ban.content_margin_left = 28
	ban.content_margin_right = 28
	ban.content_margin_top = 8
	ban.content_margin_bottom = 8
	_card.add_theme_stylebox_override("normal", ban)
	_card.modulate.a = 0.0
	add_child(_card)


func _refresh_dashboard_stats() -> void:
	if _stat_ev_label == null:
		return
	var best_score := Records.best()
	var best_rank := RankRules.rank(best_score) if best_score > 0 else "—"
	_stat_ev_label.text = "ARCHIVE STATUS:\n- Target: Menara Sultan Abdul Samad\n- Clock Tower: Jammed at 10:13 PM\n- Evidence Discovered: %d / %d\n- High Score: %d pts\n- Current Rank: [ %s ]" % [
		Evidence.count(), Evidence.total(), best_score, best_rank
	]


func show_title() -> void:
	state = MenuState.DASHBOARD
	_bg.visible = true
	_hide_submenus()
	_dashboard_ui.visible = true
	_refresh_dashboard_stats()
	# Staggered Persona 3 kinetic button entrance
	for i in _menu_buttons.size():
		var b := _menu_buttons[i]
		b.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(b, "modulate:a", 1.0, 0.18).set_delay(float(i) * 0.035).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if _card_tween:
		_card_tween.kill()
	_card.modulate.a = 0.0


func show_text(title: String, body: String, prompt: String) -> void:
	state = MenuState.ENDING
	_title.text = title
	_body.text = body
	_prompt.text = prompt
	if _ending_rank_stamp:
		var best_r := RankRules.rank(Records.best()) if Records.best() > 0 else "D"
		_ending_rank_stamp.text = "[ ARCHIVE EVALUATION // RANK %s ]" % best_r
		_ending_rank_stamp.pivot_offset = Vector2(200, 18)
		_ending_rank_stamp.scale = Vector2(2.0, 2.0)
		_ending_rank_stamp.modulate.a = 0.0
		var stw := create_tween()
		stw.set_parallel(true)
		stw.tween_property(_ending_rank_stamp, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		stw.tween_property(_ending_rank_stamp, "modulate:a", 1.0, 0.25)
	_bg.visible = true
	_hide_submenus()
	_ending_ui.visible = true
	if _card_tween:
		_card_tween.kill()
	_card.modulate.a = 0.0


func stage_card(title: String, subtitle: String) -> void:
	_card.text = "%s\n%s" % [title, subtitle]
	_card.modulate.a = 1.0
	if _card_tween:
		_card_tween.kill()
	_card_tween = create_tween()
	_card_tween.tween_property(_card, "modulate:a", 0.0, 1.5).set_delay(2.5)


func _process(delta: float) -> void:
	if not _bg.visible:
		return

	_timecode += delta
	if _title_fx and _dashboard_ui.visible:
		_title_fx.queue_redraw()
	# Blinking red recording indicator
	if _rec_dot:
		_rec_dot.modulate.a = 1.0 if fmod(_timecode, 1.0) < 0.65 else 0.15

	# Prologue progression
	if _prologue_active:
		_prologue_timer += delta
		# Each scene displays for ~5.5 seconds before auto-advancing
		if _prologue_timer >= 5.5:
			_advance_prologue_step()


func _unhandled_input(event: InputEvent) -> void:
	if not _bg.visible or get_tree().paused:
		return

	# Handle Prologue skip / advance
	if _prologue_active:
		if event.is_action_pressed("ui_cancel"):
			_finish_prologue()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or event.is_action_pressed("photo") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			_advance_prologue_step()
			get_viewport().set_input_as_handled()
		return

	# Handle Sub-menu back buttons with Esc / ui_cancel
	if state in [MenuState.DOSSIER, MenuState.RECORDS, MenuState.CONTROLS, MenuState.CHAPTERS]:
		if event.is_action_pressed("ui_cancel") or (state != MenuState.CHAPTERS and event.is_action_pressed("ui_accept")):
			show_title()
			get_viewport().set_input_as_handled()
		return

	# Handle Dashboard keyboard navigation (W / S / Up / Down / Enter)
	if state == MenuState.DASHBOARD:
		if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
			_selected_index = (_selected_index - 1 + _menu_buttons.size()) % _menu_buttons.size()
			_menu_buttons[_selected_index].grab_focus()
			CameraState.sound.emit("blip")
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
			_selected_index = (_selected_index + 1) % _menu_buttons.size()
			_menu_buttons[_selected_index].grab_focus()
			CameraState.sound.emit("blip")
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept"):
			_on_menu_item_selected(_selected_index)
			get_viewport().set_input_as_handled()
