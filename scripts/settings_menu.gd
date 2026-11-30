extends CanvasLayer
## Persona 3 Reload / Silent Hill 5-category Configuration Menu:
## GAME SYSTEM, SOUND, GRAPHICS, DISPLAY, CONTROLS (live keybind remapping).

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

signal closed

var _current_tab := 0
var _categories := ["GAME SYSTEM", "SOUND", "GRAPHICS", "DISPLAY", "CONTROLS"]
var _tab_buttons: Array[Button] = []
var _content_panels: Array[Control] = []

var _cam_speed_slider: HSlider
var _cam_speed_val: Label
var _mouse_sens_slider: HSlider
var _mouse_sens_val: Label
var _fov_slider: HSlider
var _fov_val: Label
var _bob_slider: HSlider
var _bob_val: Label
var _diff_option: OptionButton
var _palette_option: OptionButton
var _toggle_cam_check: CheckBox
var _reduce_shake_check: CheckBox
var _captions_check: CheckBox
var _auto_inspect_check: CheckBox

var _master_vol_slider: HSlider
var _master_vol_val: Label
var _bgm_vol_slider: HSlider
var _bgm_vol_val: Label
var _se_vol_slider: HSlider
var _se_vol_val: Label
var _mute_check: CheckBox

var _render_scale_slider: HSlider
var _render_scale_val: Label
var _grain_slider: HSlider
var _grain_val: Label
var _fps_option: OptionButton

var _display_mode_option: OptionButton
var _vsync_check: CheckBox

var _rebind_action := ""
var _rebind_buttons: Dictionary = {}


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	_load_values_into_ui()
	visible = false


func _make_val_label() -> Label:
	var vl := Label.new()
	vl.custom_minimum_size = Vector2(58, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.add_theme_font_override("font", UITheme.font("mono"))
	vl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.72))
	return vl


func _setup_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.04, 0.08, 0.95)
	add_child(bg)

	var root := Control.new()
	root.theme = UITheme.get_theme()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.offset_left = -480.0
	root.offset_right = 480.0
	root.offset_top = -290.0
	root.offset_bottom = 290.0
	add_child(root)

	var header := Label.new()
	header.text = "CONFIG // SYSTEM SETTINGS"
	header.position = Vector2(20, 8)
	header.add_theme_font_override("font", UITheme.font("header"))
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95))
	root.add_child(header)

	var sub_header := Label.new()
	sub_header.text = "DIFFICULTY, ACCESSIBILITY, AUDIO BUSSES, 3D RENDERING & KEYBINDS"
	sub_header.position = Vector2(22, 44)
	sub_header.add_theme_font_override("font", UITheme.font("mono"))
	sub_header.add_theme_font_size_override("font_size", 12)
	sub_header.add_theme_color_override("font_color", Color(0.60, 0.65, 0.72))
	root.add_child(sub_header)

	var tab_col := VBoxContainer.new()
	tab_col.position = Vector2(20, 86)
	tab_col.custom_minimum_size = Vector2(210, 340)
	tab_col.add_theme_constant_override("separation", 10)
	root.add_child(tab_col)

	for i in _categories.size():
		var cat_btn := Button.new()
		cat_btn.text = "  > " + _categories[i]
		cat_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cat_btn.custom_minimum_size = Vector2(210, 44)
		var idx := i
		cat_btn.pressed.connect(func(): _select_tab(idx))
		tab_col.add_child(cat_btn)
		_tab_buttons.append(cat_btn)

	var content_area := Panel.new()
	content_area.position = Vector2(252, 86)
	content_area.size = Vector2(688, 424)
	var content_sb := StyleBoxFlat.new()
	content_sb.bg_color = Color(0.05, 0.07, 0.12, 0.90)
	content_sb.border_width_top = 2
	content_sb.border_color = Color(0.20, 0.65, 0.95)
	content_area.add_theme_stylebox_override("panel", content_sb)
	root.add_child(content_area)

	for panel in [_build_system_panel(), _build_sound_panel(), _build_graphics_panel(), _build_display_panel(), _build_controls_panel()]:
		content_area.add_child(panel)
		_content_panels.append(panel)

	var back_btn := Button.new()
	back_btn.text = "[ ESC ]  SAVE & RETURN"
	back_btn.position = Vector2(20, 526)
	back_btn.custom_minimum_size = Vector2(210, 38)
	back_btn.pressed.connect(_on_back_pressed)
	root.add_child(back_btn)

	_select_tab(0)


func _build_system_panel() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 18
	scroll.offset_right = -24
	scroll.offset_bottom = -18
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_theme_constant_override("separation", 12)
	scroll.add_child(c)

	# Difficulty
	var r_diff := HBoxContainer.new()
	var l_diff := Label.new()
	l_diff.text = "Difficulty Mode:"
	l_diff.custom_minimum_size = Vector2(210, 0)
	r_diff.add_child(l_diff)
	_diff_option = OptionButton.new()
	_diff_option.add_item("STORY (Low Drain / Generous Sight)")
	_diff_option.add_item("NORMAL (Intended Survival)")
	_diff_option.add_item("NIGHTMARE (High Drain / Sharp AI)")
	_diff_option.item_selected.connect(func(idx):
		var names := ["STORY", "NORMAL", "NIGHTMARE"]
		ConfigMgrRef.set_val("system", "difficulty", names[clampi(idx, 0, 2)])
	)
	r_diff.add_child(_diff_option)
	c.add_child(r_diff)

	# HUD Colorblind Palette
	var r_pal := HBoxContainer.new()
	var l_pal := Label.new()
	l_pal.text = "Night-Vision / HUD Palette:"
	l_pal.custom_minimum_size = Vector2(210, 0)
	r_pal.add_child(l_pal)
	_palette_option = OptionButton.new()
	_palette_option.add_item("Classic Phosphor Green")
	_palette_option.add_item("MIL-SPEC White Phosphor")
	_palette_option.add_item("High-Contrast Amber")
	_palette_option.item_selected.connect(func(idx):
		var pals := ["GREEN", "WHITE", "AMBER"]
		ConfigMgrRef.set_val("system", "hud_palette", pals[clampi(idx, 0, 2)])
	)
	r_pal.add_child(_palette_option)
	c.add_child(r_pal)

	# Camera turn speed
	var row1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "Keyboard Turn Speed:"
	l1.custom_minimum_size = Vector2(210, 0)
	row1.add_child(l1)
	_cam_speed_slider = HSlider.new()
	_cam_speed_slider.min_value = 0.5
	_cam_speed_slider.max_value = 2.5
	_cam_speed_slider.step = 0.1
	_cam_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_speed_val = _make_val_label()
	_cam_speed_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("system", "camera_speed", val)
		_cam_speed_val.text = "%.1fx" % val
	)
	row1.add_child(_cam_speed_slider)
	row1.add_child(_cam_speed_val)
	c.add_child(row1)

	# Mouse sensitivity
	var row2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = "Mouse Look Sensitivity:"
	l2.custom_minimum_size = Vector2(210, 0)
	row2.add_child(l2)
	_mouse_sens_slider = HSlider.new()
	_mouse_sens_slider.min_value = 0.5
	_mouse_sens_slider.max_value = 3.0
	_mouse_sens_slider.step = 0.1
	_mouse_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mouse_sens_val = _make_val_label()
	_mouse_sens_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("system", "mouse_sensitivity", val)
		_mouse_sens_val.text = "%.1fx" % val
	)
	row2.add_child(_mouse_sens_slider)
	row2.add_child(_mouse_sens_val)
	c.add_child(row2)

	# FOV
	var row_fov := HBoxContainer.new()
	var l_fov := Label.new()
	l_fov.text = "Field of View (FOV):"
	l_fov.custom_minimum_size = Vector2(210, 0)
	row_fov.add_child(l_fov)
	_fov_slider = HSlider.new()
	_fov_slider.min_value = 60
	_fov_slider.max_value = 90
	_fov_slider.step = 2
	_fov_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fov_val = _make_val_label()
	_fov_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("system", "fov", int(val))
		_fov_val.text = "%d deg" % int(val)
	)
	row_fov.add_child(_fov_slider)
	row_fov.add_child(_fov_val)
	c.add_child(row_fov)

	# Head Bob
	var row_bob := HBoxContainer.new()
	var l_bob := Label.new()
	l_bob.text = "Head Bob Intensity:"
	l_bob.custom_minimum_size = Vector2(210, 0)
	row_bob.add_child(l_bob)
	_bob_slider = HSlider.new()
	_bob_slider.min_value = 0
	_bob_slider.max_value = 150
	_bob_slider.step = 10
	_bob_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bob_val = _make_val_label()
	_bob_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("system", "head_bob", int(val))
		_bob_val.text = "%d%%" % int(val)
	)
	row_bob.add_child(_bob_slider)
	row_bob.add_child(_bob_val)
	c.add_child(row_bob)

	_toggle_cam_check = CheckBox.new()
	_toggle_cam_check.text = "Camcorder Raise: Toggle Mode (Checked) / Hold Mode"
	_toggle_cam_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "toggle_mode", b))
	c.add_child(_toggle_cam_check)

	_reduce_shake_check = CheckBox.new()
	_reduce_shake_check.text = "Reduce Screen Shake / Motion FX (Accessibility)"
	_reduce_shake_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "reduce_shake", b))
	c.add_child(_reduce_shake_check)

	_captions_check = CheckBox.new()
	_captions_check.text = "Audio Closed Captions (Footsteps, Bells, Stingers)"
	_captions_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "captions", b))
	c.add_child(_captions_check)

	_auto_inspect_check = CheckBox.new()
	_auto_inspect_check.text = "Auto-Open 3D Evidence Inspection On First Discovery"
	_auto_inspect_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "auto_inspect", b))
	c.add_child(_auto_inspect_check)

	return scroll


func _build_sound_panel() -> Control:
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 30
	c.offset_top = 24
	c.offset_right = -30
	c.offset_bottom = -24
	c.add_theme_constant_override("separation", 16)

	var r1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "Master Volume:"
	l1.custom_minimum_size = Vector2(200, 0)
	r1.add_child(l1)
	_master_vol_slider = HSlider.new()
	_master_vol_slider.min_value = 0
	_master_vol_slider.max_value = 100
	_master_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_master_vol_val = _make_val_label()
	_master_vol_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("sound", "master_volume", int(val))
		_master_vol_val.text = "%d%%" % int(val)
	)
	r1.add_child(_master_vol_slider)
	r1.add_child(_master_vol_val)
	c.add_child(r1)

	var r2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = "BGM Volume:"
	l2.custom_minimum_size = Vector2(200, 0)
	r2.add_child(l2)
	_bgm_vol_slider = HSlider.new()
	_bgm_vol_slider.min_value = 0
	_bgm_vol_slider.max_value = 100
	_bgm_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bgm_vol_val = _make_val_label()
	_bgm_vol_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("sound", "bgm_volume", int(val))
		_bgm_vol_val.text = "%d%%" % int(val)
	)
	r2.add_child(_bgm_vol_slider)
	r2.add_child(_bgm_vol_val)
	c.add_child(r2)

	var r3 := HBoxContainer.new()
	var l3 := Label.new()
	l3.text = "SE & Static Volume:"
	l3.custom_minimum_size = Vector2(200, 0)
	r3.add_child(l3)
	_se_vol_slider = HSlider.new()
	_se_vol_slider.min_value = 0
	_se_vol_slider.max_value = 100
	_se_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_se_vol_val = _make_val_label()
	_se_vol_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("sound", "se_volume", int(val))
		_se_vol_val.text = "%d%%" % int(val)
	)
	r3.add_child(_se_vol_slider)
	r3.add_child(_se_vol_val)
	c.add_child(r3)

	_mute_check = CheckBox.new()
	_mute_check.text = "Mute All Sound Output"
	_mute_check.toggled.connect(func(b): ConfigMgrRef.set_val("sound", "mute", b))
	c.add_child(_mute_check)
	return c


func _build_graphics_panel() -> Control:
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 30
	c.offset_top = 24
	c.offset_right = -30
	c.offset_bottom = -24
	c.add_theme_constant_override("separation", 16)

	var r1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "3D Render Scale:"
	l1.custom_minimum_size = Vector2(220, 0)
	r1.add_child(l1)
	_render_scale_slider = HSlider.new()
	_render_scale_slider.min_value = 50
	_render_scale_slider.max_value = 150
	_render_scale_slider.step = 10
	_render_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render_scale_val = _make_val_label()
	_render_scale_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("graphics", "rendering_scale", int(val))
		_render_scale_val.text = "%d%%" % int(val)
	)
	r1.add_child(_render_scale_slider)
	r1.add_child(_render_scale_val)
	c.add_child(r1)

	var r2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = "VHS & Camcorder Grain:"
	l2.custom_minimum_size = Vector2(220, 0)
	r2.add_child(l2)
	_grain_slider = HSlider.new()
	_grain_slider.min_value = 0.0
	_grain_slider.max_value = 2.0
	_grain_slider.step = 0.1
	_grain_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grain_val = _make_val_label()
	_grain_slider.value_changed.connect(func(val):
		ConfigMgrRef.set_val("graphics", "grain_intensity", val)
		_grain_val.text = "%.1fx" % val
	)
	r2.add_child(_grain_slider)
	r2.add_child(_grain_val)
	c.add_child(r2)

	var r3 := HBoxContainer.new()
	var l3 := Label.new()
	l3.text = "Frame Rate Target:"
	l3.custom_minimum_size = Vector2(220, 0)
	r3.add_child(l3)
	_fps_option = OptionButton.new()
	_fps_option.add_item("30 FPS (Retro Film)")
	_fps_option.add_item("60 FPS (Standard)")
	_fps_option.add_item("120 FPS (High Refresh)")
	_fps_option.item_selected.connect(func(idx):
		var target := 60 if idx == 1 else (30 if idx == 0 else 120)
		ConfigMgrRef.set_val("graphics", "fps_limit", target)
		Engine.max_fps = target
	)
	r3.add_child(_fps_option)
	c.add_child(r3)
	return c


func _build_display_panel() -> Control:
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 30
	c.offset_top = 24
	c.offset_right = -30
	c.offset_bottom = -24
	c.add_theme_constant_override("separation", 16)

	var r1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "Display Mode:"
	l1.custom_minimum_size = Vector2(200, 0)
	r1.add_child(l1)
	_display_mode_option = OptionButton.new()
	_display_mode_option.add_item("Windowed")
	_display_mode_option.add_item("Borderless Window")
	_display_mode_option.add_item("Fullscreen")
	_display_mode_option.item_selected.connect(func(idx):
		match idx:
			0:
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				ConfigMgrRef.set_val("display", "mode", "Windowed")
			1:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
				ConfigMgrRef.set_val("display", "mode", "Borderless")
			2:
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				ConfigMgrRef.set_val("display", "mode", "Fullscreen")
	)
	r1.add_child(_display_mode_option)
	c.add_child(r1)

	_vsync_check = CheckBox.new()
	_vsync_check.text = "Vertical Sync (VSync)"
	_vsync_check.toggled.connect(func(b):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if b else DisplayServer.VSYNC_DISABLED)
		ConfigMgrRef.set_val("display", "vsync", b)
	)
	c.add_child(_vsync_check)
	return c


func _build_controls_panel() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 18
	scroll.offset_right = -24
	scroll.offset_bottom = -18
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_theme_constant_override("separation", 10)
	scroll.add_child(c)

	var hint := Label.new()
	hint.text = "Click an action below, then press any key to rebind (Esc cancels)."
	hint.add_theme_font_override("font", UITheme.font("mono"))
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.60, 0.85, 0.92))
	c.add_child(hint)

	var actions := [
		["move_up", "Move Forward"],
		["move_down", "Move Backward"],
		["move_left", "Strafe Left"],
		["move_right", "Strafe Right"],
		["camera_raise", "Raise / Lower Camcorder"],
		["photo", "Take Photograph"],
		["interact", "Hide / Interact"],
		["case_file", "Open Case File"],
	]
	for item in actions:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = item[1]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(180, 34)
		var act_id: String = item[0]
		btn.pressed.connect(func():
			_rebind_action = act_id
			btn.text = "[ PRESS ANY KEY ]"
		)
		row.add_child(btn)
		_rebind_buttons[act_id] = btn
		c.add_child(row)
	return scroll


func _refresh_keybind_labels() -> void:
	for act in _rebind_buttons:
		var txt := "---"
		if InputMap.has_action(act):
			for ev in InputMap.action_get_events(act):
				if ev is InputEventKey:
					var kc: Key = ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
					txt = OS.get_keycode_string(kc)
					break
		(_rebind_buttons[act] as Button).text = "[ %s ]" % txt


func _load_values_into_ui() -> void:
	ConfigMgrRef.load_config()
	var diff: String = str(ConfigMgrRef.get_val("system", "difficulty", "NORMAL")).to_upper()
	_diff_option.selected = 0 if diff == "STORY" else (2 if diff == "NIGHTMARE" else 1)
	var pal: String = str(ConfigMgrRef.get_val("system", "hud_palette", "GREEN")).to_upper()
	_palette_option.selected = 1 if pal == "WHITE" else (2 if pal == "AMBER" else 0)

	_cam_speed_slider.value = ConfigMgrRef.get_val("system", "camera_speed", 1.0)
	_cam_speed_val.text = "%.1fx" % _cam_speed_slider.value
	_mouse_sens_slider.value = ConfigMgrRef.get_val("system", "mouse_sensitivity", 1.0)
	_mouse_sens_val.text = "%.1fx" % _mouse_sens_slider.value
	_fov_slider.value = ConfigMgrRef.get_val("system", "fov", 72)
	_fov_val.text = "%d deg" % int(_fov_slider.value)
	_bob_slider.value = ConfigMgrRef.get_val("system", "head_bob", 100)
	_bob_val.text = "%d%%" % int(_bob_slider.value)
	_toggle_cam_check.button_pressed = ConfigMgrRef.get_val("system", "toggle_mode", true)
	_reduce_shake_check.button_pressed = ConfigMgrRef.get_val("system", "reduce_shake", false)
	_captions_check.button_pressed = ConfigMgrRef.get_val("system", "captions", true)
	_auto_inspect_check.button_pressed = ConfigMgrRef.get_val("system", "auto_inspect", true)

	_master_vol_slider.value = ConfigMgrRef.get_val("sound", "master_volume", 100)
	_master_vol_val.text = "%d%%" % int(_master_vol_slider.value)
	_bgm_vol_slider.value = ConfigMgrRef.get_val("sound", "bgm_volume", 80)
	_bgm_vol_val.text = "%d%%" % int(_bgm_vol_slider.value)
	_se_vol_slider.value = ConfigMgrRef.get_val("sound", "se_volume", 90)
	_se_vol_val.text = "%d%%" % int(_se_vol_slider.value)
	_mute_check.button_pressed = ConfigMgrRef.get_val("sound", "mute", false)

	_render_scale_slider.value = ConfigMgrRef.get_val("graphics", "rendering_scale", 100)
	_render_scale_val.text = "%d%%" % int(_render_scale_slider.value)
	_grain_slider.value = ConfigMgrRef.get_val("graphics", "grain_intensity", 1.0)
	_grain_val.text = "%.1fx" % _grain_slider.value
	var fps: int = ConfigMgrRef.get_val("graphics", "fps_limit", 60)
	_fps_option.selected = 1 if fps == 60 else (0 if fps == 30 else 2)

	_vsync_check.button_pressed = ConfigMgrRef.get_val("display", "vsync", true)
	var mode_name: String = ConfigMgrRef.get_val("display", "mode", "Windowed")
	_display_mode_option.selected = 1 if mode_name == "Borderless" else (2 if mode_name == "Fullscreen" else 0)
	_refresh_keybind_labels()


func _select_tab(idx: int) -> void:
	_current_tab = idx
	_rebind_action = ""
	for i in _tab_buttons.size():
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.22, 0.35, 0.92) if i == idx else Color(0.08, 0.12, 0.18, 0.8)
		sb.border_width_left = 6 if i == idx else 2
		sb.border_color = Color(0.20, 0.65, 0.95) if i == idx else Color(0.3, 0.35, 0.4)
		_tab_buttons[i].add_theme_stylebox_override("normal", sb)
		_content_panels[i].visible = (i == idx)


func open_menu() -> void:
	_rebind_action = ""
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_load_values_into_ui()
	_tab_buttons[0].grab_focus()


func _on_back_pressed() -> void:
	_rebind_action = ""
	ConfigMgrRef.save_config()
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
	if _rebind_action != "" and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.keycode != KEY_ESCAPE:
			var kc: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
			ConfigMgrRef.rebind_key(_rebind_action, kc)
		_rebind_action = ""
		_refresh_keybind_labels()
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
