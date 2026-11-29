extends CanvasLayer
## Persona 3 Reload / Silent Hill multi-category Configuration Menu.
## Tabs: GAME SYSTEM, SOUND, GRAPHICS, DISPLAY.
## Interacts directly with ConfigMgrRef to serialize settings to user://config.cfg.

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

signal closed

var _current_tab := 0
var _categories := ["GAME SYSTEM", "SOUND", "GRAPHICS", "DISPLAY"]
var _tab_buttons: Array[Button] = []
var _content_panels: Array[Control] = []

# Controls cache for value sync
var _cam_speed_slider: HSlider
var _mouse_sens_slider: HSlider
var _toggle_cam_check: CheckBox
var _reduce_shake_check: CheckBox

var _master_vol_slider: HSlider
var _bgm_vol_slider: HSlider
var _se_vol_slider: HSlider
var _mute_check: CheckBox

var _render_scale_slider: HSlider
var _grain_slider: HSlider
var _fps_option: OptionButton

var _display_mode_option: OptionButton
var _vsync_check: CheckBox


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	_load_values_into_ui()
	visible = false


func _setup_ui() -> void:
	# Full screen backdrop (Persona 3 dark navy & angled cyan/crimson motif)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.05, 0.08, 0.94)
	add_child(bg)

	# Main container
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	# Header: P3 Reload Stylized Skewed Title
	var header := Label.new()
	header.text = "CONFIG // SYSTEM SETTINGS"
	header.position = Vector2(60, 40)
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", Color(0.20, 0.65, 0.95)) # P3 Reload Cyan
	root.add_child(header)

	var sub_header := Label.new()
	sub_header.text = "CUSTOMIZE CONTROLS, AUDIO BUSSES, AND FIRST-PERSON 3D RENDERING"
	sub_header.position = Vector2(62, 76)
	sub_header.add_theme_font_size_override("font_size", 12)
	sub_header.add_theme_color_override("font_color", Color(0.60, 0.65, 0.70))
	root.add_child(sub_header)

	# Category Tabs (Left Column)
	var tab_col := VBoxContainer.new()
	tab_col.position = Vector2(60, 130)
	tab_col.custom_minimum_size = Vector2(200, 300)
	tab_col.add_theme_constant_override("separation", 12)
	root.add_child(tab_col)

	for i in _categories.size():
		var cat_btn := Button.new()
		cat_btn.text = "  > " + _categories[i]
		cat_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cat_btn.custom_minimum_size = Vector2(200, 44)
		var btn_sb := StyleBoxFlat.new()
		btn_sb.bg_color = Color(0.08, 0.12, 0.18, 0.8)
		btn_sb.border_width_left = 4
		btn_sb.border_color = Color(0.20, 0.65, 0.95) if i == 0 else Color(0.3, 0.35, 0.4)
		cat_btn.add_theme_stylebox_override("normal", btn_sb)
		var idx := i
		cat_btn.pressed.connect(func(): _select_tab(idx))
		tab_col.add_child(cat_btn)
		_tab_buttons.append(cat_btn)

	# Content Area (Right Panel)
	var content_area := Panel.new()
	content_area.position = Vector2(290, 130)
	content_area.size = Vector2(610, 340)
	var content_sb := StyleBoxFlat.new()
	content_sb.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	content_sb.border_width_top = 2
	content_sb.border_color = Color(0.20, 0.65, 0.95)
	content_area.add_theme_stylebox_override("panel", content_sb)
	root.add_child(content_area)

	# Tab 0: Game System
	var p_sys := _build_system_panel()
	content_area.add_child(p_sys)
	_content_panels.append(p_sys)

	# Tab 1: Sound
	var p_snd := _build_sound_panel()
	content_area.add_child(p_snd)
	_content_panels.append(p_snd)

	# Tab 2: Graphics
	var p_gfx := _build_graphics_panel()
	content_area.add_child(p_gfx)
	_content_panels.append(p_gfx)

	# Tab 3: Display
	var p_disp := _build_display_panel()
	content_area.add_child(p_disp)
	_content_panels.append(p_disp)

	# Bottom Navigation Footer
	var back_btn := Button.new()
	back_btn.text = "[ ESC / B ]  SAVE & RETURN"
	back_btn.position = Vector2(60, 485)
	back_btn.custom_minimum_size = Vector2(200, 38)
	var back_sb := StyleBoxFlat.new()
	back_sb.bg_color = Color(0.72, 0.16, 0.14) # Crimson accent
	back_btn.add_theme_stylebox_override("normal", back_sb)
	back_btn.pressed.connect(_on_back_pressed)
	root.add_child(back_btn)

	_select_tab(0)


func _build_system_panel() -> Control:
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 30
	c.offset_top = 24
	c.offset_right = -30
	c.offset_bottom = -24
	c.add_theme_constant_override("separation", 16)

	# Camera speed
	var row1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "Camera Turn Sensitivity:"
	l1.custom_minimum_size = Vector2(220, 0)
	row1.add_child(l1)
	_cam_speed_slider = HSlider.new()
	_cam_speed_slider.min_value = 0.5
	_cam_speed_slider.max_value = 2.5
	_cam_speed_slider.step = 0.1
	_cam_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_speed_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("system", "camera_speed", val))
	row1.add_child(_cam_speed_slider)
	c.add_child(row1)

	# Mouse sensitivity
	var row2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = "Mouse Look Sensitivity:"
	l2.custom_minimum_size = Vector2(220, 0)
	row2.add_child(l2)
	_mouse_sens_slider = HSlider.new()
	_mouse_sens_slider.min_value = 0.5
	_mouse_sens_slider.max_value = 3.0
	_mouse_sens_slider.step = 0.1
	_mouse_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mouse_sens_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("system", "mouse_sensitivity", val))
	row2.add_child(_mouse_sens_slider)
	c.add_child(row2)

	# Camcorder mode (Hold vs Toggle)
	_toggle_cam_check = CheckBox.new()
	_toggle_cam_check.text = "Camcorder Raise: Toggle Mode (Enabled) / Hold Mode (Disabled)"
	_toggle_cam_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "toggle_mode", b))
	c.add_child(_toggle_cam_check)

	# Reduce screen shake
	_reduce_shake_check = CheckBox.new()
	_reduce_shake_check.text = "Reduce Screen Shake / Motion FX (Accessibility)"
	_reduce_shake_check.toggled.connect(func(b): ConfigMgrRef.set_val("system", "reduce_shake", b))
	c.add_child(_reduce_shake_check)

	return c


func _build_sound_panel() -> Control:
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 30
	c.offset_top = 24
	c.offset_right = -30
	c.offset_bottom = -24
	c.add_theme_constant_override("separation", 16)

	# Master
	var r1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "Master Volume (0 - 100):"
	l1.custom_minimum_size = Vector2(200, 0)
	r1.add_child(l1)
	_master_vol_slider = HSlider.new()
	_master_vol_slider.min_value = 0
	_master_vol_slider.max_value = 100
	_master_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_master_vol_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("sound", "master_volume", int(val)))
	r1.add_child(_master_vol_slider)
	c.add_child(r1)

	# BGM
	var r2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = "BGM Volume (0 - 100):"
	l2.custom_minimum_size = Vector2(200, 0)
	r2.add_child(l2)
	_bgm_vol_slider = HSlider.new()
	_bgm_vol_slider.min_value = 0
	_bgm_vol_slider.max_value = 100
	_bgm_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bgm_vol_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("sound", "bgm_volume", int(val)))
	r2.add_child(_bgm_vol_slider)
	c.add_child(r2)

	# Sound Effects (SE)
	var r3 := HBoxContainer.new()
	var l3 := Label.new()
	l3.text = "SE & Static Volume:"
	l3.custom_minimum_size = Vector2(200, 0)
	r3.add_child(l3)
	_se_vol_slider = HSlider.new()
	_se_vol_slider.min_value = 0
	_se_vol_slider.max_value = 100
	_se_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_se_vol_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("sound", "se_volume", int(val)))
	r3.add_child(_se_vol_slider)
	c.add_child(r3)

	# Mute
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

	# Render scale
	var r1 := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = "3D Render Scale (50% - 150%):"
	l1.custom_minimum_size = Vector2(220, 0)
	r1.add_child(l1)
	_render_scale_slider = HSlider.new()
	_render_scale_slider.min_value = 50
	_render_scale_slider.max_value = 150
	_render_scale_slider.step = 10
	_render_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render_scale_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("graphics", "rendering_scale", int(val)))
	r1.add_child(_render_scale_slider)
	c.add_child(r1)

	# Film Grain Intensity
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
	_grain_slider.value_changed.connect(func(val): ConfigMgrRef.set_val("graphics", "grain_intensity", val))
	r2.add_child(_grain_slider)
	c.add_child(r2)

	# FPS limit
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
		var target := 60
		match idx:
			0: target = 30
			1: target = 60
			2: target = 120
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
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				ConfigMgrRef.set_val("display", "mode", "Windowed")
			1:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
				ConfigMgrRef.set_val("display", "mode", "Borderless")
			2:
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


func _load_values_into_ui() -> void:
	ConfigMgrRef.load_config()
	_cam_speed_slider.value = ConfigMgrRef.get_val("system", "camera_speed", 1.0)
	_mouse_sens_slider.value = ConfigMgrRef.get_val("system", "mouse_sensitivity", 1.0)
	_toggle_cam_check.button_pressed = ConfigMgrRef.get_val("system", "toggle_mode", true)
	_reduce_shake_check.button_pressed = ConfigMgrRef.get_val("system", "reduce_shake", false)

	_master_vol_slider.value = ConfigMgrRef.get_val("sound", "master_volume", 100)
	_bgm_vol_slider.value = ConfigMgrRef.get_val("sound", "bgm_volume", 80)
	_se_vol_slider.value = ConfigMgrRef.get_val("sound", "se_volume", 90)
	_mute_check.button_pressed = ConfigMgrRef.get_val("sound", "mute", false)

	_render_scale_slider.value = ConfigMgrRef.get_val("graphics", "rendering_scale", 100)
	_grain_slider.value = ConfigMgrRef.get_val("graphics", "grain_intensity", 1.0)
	var fps: int = ConfigMgrRef.get_val("graphics", "fps_limit", 60)
	_fps_option.selected = 1 if fps == 60 else (0 if fps == 30 else 2)

	_vsync_check.button_pressed = ConfigMgrRef.get_val("display", "vsync", true)


func _select_tab(idx: int) -> void:
	_current_tab = idx
	for i in _tab_buttons.size():
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.22, 0.35, 0.9) if i == idx else Color(0.08, 0.12, 0.18, 0.8)
		sb.border_width_left = 6 if i == idx else 2
		sb.border_color = Color(0.20, 0.65, 0.95) if i == idx else Color(0.3, 0.35, 0.4)
		_tab_buttons[i].add_theme_stylebox_override("normal", sb)
		_content_panels[i].visible = (i == idx)


func open_menu() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_load_values_into_ui()
	_tab_buttons[0].grab_focus()


func _on_back_pressed() -> void:
	ConfigMgrRef.save_config()
	visible = false
	get_tree().paused = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
