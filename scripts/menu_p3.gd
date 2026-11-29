extends CanvasLayer
## Persona 3 Reload / Silent Hill f stylized interactive main menu.
## Angled blue-cyan geometry, ink splatters, glowing red accents, gamepad/keyboard navigation.

signal new_game_requested
signal load_game_requested
signal config_requested
signal exit_requested

var _buttons: Array[Button] = []
var _selected_idx := 0
var _menu_box: VBoxContainer


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	visible = false


func _setup_ui() -> void:
	# Deep navy backdrop with subtle fog vignette
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.03, 0.06, 0.98)
	add_child(bg)

	# Key Art Title Backdrop (Menara clock tower stopped at 10:13)
	var title_art := TextureRect.new()
	title_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_art.texture = Assets.get_tex("title_backdrop")
	title_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	title_art.modulate = Color(0.85, 0.88, 0.92, 0.75)
	add_child(title_art)

	# Stylized angled geometric accent (Persona 3 cyan banner gradient overlay)
	var accent_bar := ColorRect.new()
	accent_bar.position = Vector2(0, 0)
	accent_bar.size = Vector2(400, 540)
	accent_bar.color = Color(0.03, 0.08, 0.16, 0.88)
	add_child(accent_bar)

	# Silent Hill f style distressed title crest
	var title_lbl := Label.new()
	title_lbl.text = "BLOODY NIGHTS"
	title_lbl.position = Vector2(80, 80)
	title_lbl.add_theme_font_size_override("font_size", 44)
	title_lbl.add_theme_color_override("font_color", Color(0.85, 0.15, 0.14)) # Distressed blood red
	title_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title_lbl.add_theme_constant_override("shadow_offset_x", 3)
	title_lbl.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "10:13 PM  //  THE ERASED ARCHIVE  //  KUZUNODAI FOUNDATION"
	sub_lbl.position = Vector2(84, 136)
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", Color(0.25, 0.70, 0.95))
	add_child(sub_lbl)

	# Menu Items Container (Persona 3 Reload skewed list)
	_menu_box = VBoxContainer.new()
	_menu_box.position = Vector2(80, 200)
	_menu_box.custom_minimum_size = Vector2(280, 240)
	_menu_box.add_theme_constant_override("separation", 14)
	add_child(_menu_box)

	var items := [
		{"text": "NEW INVESTIGATION", "sig": new_game_requested},
		{"text": "LOAD ARCHIVE", "sig": load_game_requested},
		{"text": "SYSTEM CONFIG", "sig": config_requested},
		{"text": "SHUTDOWN", "sig": exit_requested}
	]

	for i in items.size():
		var btn := Button.new()
		btn.text = "  //  " + items[i]["text"]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(280, 44)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.14, 0.22, 0.8)
		sb.border_width_left = 6
		sb.border_color = Color(0.25, 0.70, 0.95) if i == 0 else Color(0.2, 0.25, 0.3)
		btn.add_theme_stylebox_override("normal", sb)

		var sig: Signal = items[i]["sig"]
		btn.pressed.connect(func(): sig.emit())
		_menu_box.add_child(btn)
		_buttons.append(btn)

	# Best Rank / High score stamp (Persona 3 Card style)
	var score_box := PanelContainer.new()
	score_box.position = Vector2(620, 200)
	score_box.size = Vector2(260, 160)
	var sc_sb := StyleBoxFlat.new()
	sc_sb.bg_color = Color(0.05, 0.08, 0.12, 0.85)
	sc_sb.border_width_left = 2
	sc_sb.border_width_top = 2
	sc_sb.border_width_right = 2
	sc_sb.border_width_bottom = 2
	sc_sb.border_color = Color(0.72, 0.16, 0.14)
	score_box.add_theme_stylebox_override("panel", sc_sb)
	add_child(score_box)

	var sc_lbl := Label.new()
	var best_score: int = Records.best()
	var best_rank: String = RankRules.rank(best_score)
	sc_lbl.text = "MUNICIPAL RECORD\n\nHIGHEST CLEARANCE:\nRANK: %s\nSCORE: %d PTS\n\nSTATUS: ACTIVE" % [best_rank, best_score]
	sc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sc_lbl.add_theme_font_size_override("font_size", 13)
	sc_lbl.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
	score_box.add_child(sc_lbl)

	# Footer controls prompt
	var footer := Label.new()
	footer.text = "[ W / S / ARROWS ] SELECT    [ ENTER / SPACE ] CONFIRM"
	footer.position = Vector2(80, 485)
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color(0.55, 0.60, 0.65))
	add_child(footer)


func show_menu() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_buttons[0].grab_focus()


func hide_menu() -> void:
	visible = false
	get_tree().paused = false
