extends CanvasLayer
## First-person 3D viewport & tactical HUD controller for Bloody Nights.
## Mounts the native Godot 4 Node3D stage renderer (SubViewport + Camera3D + .glb assets)
## when running with a GPU display, and keeps a lightweight 2D HUD layer on top:
## fog-of-war minimap, locker louver peephole slats, breath-hold & sprint stamina,
## view-cone photo lock indicator, optical zoom (W--T), Z/C corner lean,
## Stage 1 onboarding beats, and Stage 6 cornerstone framing stencil.

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")
const World3DScript = preload("res://scripts/world_3d_view.gd")

const FOV := 1.15
const MAX_DEPTH := 480.0
const HIDE_RANGE := 28.0
const KEY_TURN_SPEED := 2.2

var active := false
var stage: Node2D
var player: CharacterBody2D

var view_angle: float = 0.0
var target_view_angle: float = 0.0
var head_bob: float = 0.0
var mouse_sensitivity: float = 0.0028
var smooth_turn_speed: float = 22.0
var lean_x: float = 0.0
var breath_stamina: float = 1.0
var sprint_stamina: float = 1.0

var _vp_container: SubViewportContainer
var _viewport: SubViewport
var _world3d: Node3D
var _control: Control
var _walls: Array[Rect2] = []
var _active_walls: Array[Rect2] = []
var _bounds: Rect2
var _revealed: Dictionary = {} # Vector2i(cell_x, cell_y) -> true (fog-of-war minimap)
var _stage_num := 1
var _onboard_stage1_done := {"cam": false, "photo": false, "hide": false}


func _ready() -> void:
	layer = 2
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() != "headless":
		_vp_container = SubViewportContainer.new()
		_vp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		_vp_container.stretch = true
		_vp_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_vp_container)

		_viewport = SubViewport.new()
		_viewport.own_world_3d = true
		_viewport.handle_input_locally = false
		_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		_viewport.size = Vector2i(1280, 720)
		_vp_container.add_child(_viewport)

		_world3d = World3DScript.new()
		_viewport.add_child(_world3d)

	_control = Control.new()
	_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_control.draw.connect(_draw_hud_overlay)
	add_child(_control)
	visible = false


func setup_stage(s: Node2D, p: CharacterBody2D) -> void:
	stage = s
	player = p
	_walls.clear()
	_revealed.clear()
	lean_x = 0.0
	breath_stamina = 1.0
	sprint_stamina = 1.0
	CameraState.zoom_level = 0.0
	var par := get_parent()
	_stage_num = par.get("stage_number") if par and "stage_number" in par else 1
	if stage and "data" in stage:
		var d: Dictionary = stage.data
		_bounds = d.get("bounds", Rect2(0, 0, 960, 540))
		_walls.append_array(d.get("walls", []))
		_walls.append(Rect2(_bounds.position.x, _bounds.position.y - 16, _bounds.size.x, 16))
		_walls.append(Rect2(_bounds.position.x, _bounds.end.y, _bounds.size.x, 16))
		_walls.append(Rect2(_bounds.position.x - 16, _bounds.position.y, 16, _bounds.size.y))
		_walls.append(Rect2(_bounds.end.x, _bounds.position.y, 16, _bounds.size.y))
	active = true
	visible = true
	view_angle = 0.0
	target_view_angle = 0.0
	if _world3d:
		_apply_render_scale()
		_world3d.setup_stage(stage, player, _stage_num)
		_world3d.sync_frame(0.0, view_angle, head_bob, lean_x, CameraState.zoom_level)
	capture_mouse()
	if player:
		player.view_angle = view_angle


func _apply_render_scale() -> void:
	if _vp_container == null:
		return
	var pct: float = clampf(float(ConfigMgrRef.get_val("graphics", "rendering_scale", 100)), 50.0, 150.0)
	_vp_container.stretch_shrink = 2 if pct <= 70.0 else 1


func capture_mouse() -> void:
	if DisplayServer.get_name() != "headless" and not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	UITheme.track_input(event)
	if not active or not visible or get_tree().paused:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				capture_mouse()
				get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and CameraState.raised:
			CameraState.zoom_level = clampf(CameraState.zoom_level + 0.14, 0.0, 1.0)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and CameraState.raised:
			CameraState.zoom_level = clampf(CameraState.zoom_level - 0.14, 0.0, 1.0)
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and CameraState.raised:
		if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
			CameraState.zoom_level = clampf(CameraState.zoom_level + 0.14, 0.0, 1.0)
		elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
			CameraState.zoom_level = clampf(CameraState.zoom_level - 0.14, 0.0, 1.0)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = ConfigMgrRef.get_val("system", "mouse_sensitivity", 1.0) * mouse_sensitivity
		var zoom_damp := lerpf(1.0, 0.45, CameraState.zoom_level if CameraState.raised else 0.0)
		target_view_angle += event.relative.x * sens * zoom_damp


func _process(dt: float) -> void:
	if not active or not visible or stage == null or player == null:
		return
	if not get_tree().paused:
		var turn := _key_turn()
		if turn != 0.0:
			var spd: float = ConfigMgrRef.get_val("system", "camera_speed", 1.0)
			target_view_angle += turn * KEY_TURN_SPEED * spd * dt
		# Z / C corner peek lean
		var target_lean := 0.0
		if not player.is_hiding:
			if Input.is_key_pressed(KEY_Z):
				target_lean = -0.34
			elif Input.is_key_pressed(KEY_C):
				target_lean = 0.34
		lean_x = lerpf(lean_x, target_lean, clampf(dt * 10.0, 0.0, 1.0))

		# Breath-hold stamina while hiding (Shift) & sprint breathing stamina
		var holding_shift := Input.is_action_pressed("run")
		if player.is_hiding and holding_shift:
			breath_stamina = maxf(0.0, breath_stamina - dt * 0.28)
		else:
			breath_stamina = minf(1.0, breath_stamina + dt * 0.22)
		var sprinting: bool = (not player.is_hiding) and (not CameraState.raised) and holding_shift and player.velocity.length() > 130.0
		if sprinting:
			sprint_stamina = maxf(0.0, sprint_stamina - dt * 0.22)
		else:
			sprint_stamina = minf(1.0, sprint_stamina + dt * 0.28)

		# Stage 1 onboarding progress flags
		if CameraState.raised:
			_onboard_stage1_done.cam = true
		if player.is_hiding:
			_onboard_stage1_done.hide = true

		# Fog-of-war minimap cell discovery
		var pc := Vector2i(int(player.global_position.x / 64.0), int(player.global_position.y / 64.0))
		for ox in range(-3, 4):
			for oy in range(-3, 4):
				if ox * ox + oy * oy <= 10:
					_revealed[pc + Vector2i(ox, oy)] = true

	view_angle = lerp_angle(view_angle, target_view_angle, clampf(smooth_turn_speed * dt, 0.0, 1.0))
	player.view_angle = view_angle

	var moving: bool = player.velocity.length() > 5.0
	if moving:
		head_bob += dt * (11.5 if player.velocity.length() > 140.0 else 8.0)
	else:
		head_bob = lerpf(head_bob, 0.0, dt * 5.0)

	# Update viewfinder autofocus target lock state
	var locked := false
	if CameraState.raised:
		var pos: Vector2 = player.global_position
		for a in stage.anomalies:
			if is_instance_valid(a) and a.can_capture() and (a as Node2D).global_position.distance_to(pos) <= PhotoRules.FRAME_RADIUS:
				locked = true
				break
	CameraState.target_locked = locked

	if _world3d:
		_apply_render_scale()
		_world3d.sync_frame(dt, view_angle, head_bob, lean_x, CameraState.zoom_level if CameraState.raised else 0.0)
	_control.queue_redraw()


func _key_turn() -> float:
	var t := 0.0
	if Input.is_key_pressed(KEY_J):
		t -= 1.0
	if Input.is_key_pressed(KEY_L):
		t += 1.0
	var pad_rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	if absf(pad_rx) > 0.2:
		t += pad_rx
	return t


func _draw_hud_overlay() -> void:
	if not active or player == null or stage == null:
		return
	var vp_size := _control.get_viewport_rect().size
	var pos: Vector2 = player.global_position

	# Refresh nearby walls for fog-of-war minimap
	_active_walls.clear()
	var cull_rect := Rect2(pos.x - MAX_DEPTH, pos.y - MAX_DEPTH, MAX_DEPTH * 2.0, MAX_DEPTH * 2.0)
	for w in _walls:
		if cull_rect.intersects(w):
			_active_walls.append(w)

	# 1. Locker interior rusted louver peephole overlay when hiding
	if player.is_hiding:
		_draw_locker_peephole(vp_size)

	# 2. Subtle grime vignette & sprint exhaustion peripheral breathing vignette
	var grime := Assets.get_tex("overlay_sh_grime")
	if grime:
		_control.draw_texture_rect(grime, Rect2(Vector2.ZERO, vp_size), false, Color(1.0, 1.0, 1.0, 0.20))
	if sprint_stamina < 0.85:
		var exh := (1.0 - sprint_stamina) * 0.42
		_control.draw_rect(Rect2(0, 0, vp_size.x, 36.0), Color(0.05, 0.02, 0.02, exh))
		_control.draw_rect(Rect2(0, vp_size.y - 36.0, vp_size.x, 36.0), Color(0.05, 0.02, 0.02, exh))

	# 3. Tactical Fog-of-War Minimap Radar
	_draw_minimap(vp_size)

	# 4. Stage 6 cornerstone alignment stencil when near original_photo
	if _stage_num == 6 and CameraState.raised:
		_draw_finale_stencil(vp_size, pos)

	# 5. Center reticle, view-cone lock ticks, and contextual prompt
	var c := vp_size * 0.5
	var pal_col := UITheme.hud_color(str(ConfigMgrRef.get_val("system", "hud_palette", "GREEN")))
	_control.draw_circle(c, 2.2, pal_col if CameraState.raised else Color(0.85, 0.92, 0.88, 0.65))
	var font := UITheme.font("mono")
	var prompt := ""
	var prompt_col := Color(0.88, 0.96, 0.90, 0.88)

	if player.is_hiding:
		var breath_pct := int(round(breath_stamina * 100.0))
		prompt = "[%s] LEAVE LOCKER   |   [SHIFT] HOLD BREATH (%d%%)" % [UITheme.glyph("E", "A"), breath_pct]
	else:
		for h in stage.hiding_spots():
			if (h as Node2D).global_position.distance_to(pos) <= HIDE_RANGE:
				prompt = "[%s] HIDE IN LOCKER" % UITheme.glyph("E", "A")
				break

	if prompt == "" and CameraState.raised:
		if CameraState.target_locked:
			# View-cone alignment confirmation ticks
			var tick_col := Color(1.0, 0.92, 0.45, 0.95)
			_control.draw_line(c + Vector2(-24, 0), c + Vector2(-12, 0), tick_col, 2.0)
			_control.draw_line(c + Vector2(12, 0), c + Vector2(24, 0), tick_col, 2.0)
			prompt = "[%s] SUBJECT IN FRAME — SNAP" % UITheme.glyph("SPACE / LMB", "RT")
			prompt_col = tick_col
		else:
			prompt = "[%s] PHOTO" % UITheme.glyph("SPACE", "RT")

	if prompt != "":
		var w := font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		var ppos := Vector2((vp_size.x - w) * 0.5, vp_size.y * 0.5 + 58.0)
		_control.draw_string(font, ppos + Vector2(1, 1), prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0, 0, 0, 0.8))
		_control.draw_string(font, ppos, prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, prompt_col)

	# 6. Lowered-camcorder compass, Stage 1 micro-tutorial beat & controls legend
	if not CameraState.raised:
		if "data" in stage and stage.data.has("exit"):
			var exit_pos: Vector2 = (stage.data.exit as Rect2).get_center()
			var rel := wrapf((exit_pos - pos).angle() - view_angle, -PI, PI)
			var exit_lbl := str(stage.data.get("exit_label", "EXIT"))
			var compass := ("<  " + exit_lbl) if rel < -0.35 else ((exit_lbl + "  >") if rel > 0.35 else ("^  " + exit_lbl + "  ^"))
			var cw := font.get_string_size(compass, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var cpos := Vector2((vp_size.x - cw) * 0.5, 22.0)
			_control.draw_string(font, cpos + Vector2(1, 1), compass, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.75))
			_control.draw_string(font, cpos, compass, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.84, 0.44, 0.90))

		if _stage_num == 1 and not _onboard_stage1_done.cam:
			var tip := "TIP: Press [%s] to raise Camcorder Night-Vision and reveal hidden anomalies." % UITheme.glyph("Q / RMB", "LT")
			var tw := font.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var tpos := Vector2((vp_size.x - tw) * 0.5, vp_size.y - 46.0)
			_control.draw_string(font, tpos + Vector2(1, 1), tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.8))
			_control.draw_string(font, tpos, tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.45, 0.96, 0.72, 0.92))

		var legend := "%s Move | %s Run | %s Camcorder | Z/C Lean | %s Hide | %s Case | Esc Pause" % [
			UITheme.glyph("WASD", "LS"),
			UITheme.glyph("Shift", "L3"),
			UITheme.glyph("Q/RMB", "LT"),
			UITheme.glyph("E", "A"),
			UITheme.glyph("Tab", "Back")
		]
		var leg_w := font.get_string_size(legend, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var leg_pos := Vector2((vp_size.x - leg_w) * 0.5, vp_size.y - 18.0)
		_control.draw_string(font, leg_pos + Vector2(1, 1), legend, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0, 0, 0, 0.8))
		_control.draw_string(font, leg_pos, legend, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.76, 0.84, 0.80, 0.82))


func _draw_locker_peephole(vp_size: Vector2) -> void:
	# Rusted dark locker steel framing with narrow horizontal louver viewing slits
	var slat_col := Color(0.03, 0.035, 0.04, 0.95)
	_control.draw_rect(Rect2(0, 0, vp_size.x, vp_size.y * 0.24), slat_col)
	_control.draw_rect(Rect2(0, vp_size.y * 0.74, vp_size.x, vp_size.y * 0.26), slat_col)
	_control.draw_rect(Rect2(0, 0, vp_size.x * 0.14, vp_size.y), slat_col)
	_control.draw_rect(Rect2(vp_size.x * 0.86, 0, vp_size.x * 0.14, vp_size.y), slat_col)
	for i in 4:
		var sy := vp_size.y * (0.29 + float(i) * 0.115)
		_control.draw_rect(Rect2(vp_size.x * 0.14, sy, vp_size.x * 0.72, 26.0), slat_col)
		_control.draw_line(Vector2(vp_size.x * 0.14, sy), Vector2(vp_size.x * 0.86, sy), Color(0.24, 0.14, 0.10, 0.65), 2.0)


func _draw_finale_stencil(vp_size: Vector2, pos: Vector2) -> void:
	for a in stage.anomalies:
		if is_instance_valid(a) and a.evidence_id == "original_photo" and not a.captured:
			if (a as Node2D).global_position.distance_to(pos) <= 220.0:
				var c := vp_size * 0.5
				var col := Color(1.0, 0.86, 0.42, 0.55) if Evidence.count() >= 8 else Color(0.85, 0.30, 0.28, 0.45)
				_control.draw_rect(Rect2(c - Vector2(140, 105), Vector2(280, 210)), col, false, 2.0)
				_control.draw_line(c + Vector2(-140, 0), c + Vector2(140, 0), Color(col.r, col.g, col.b, 0.28), 1.0)
				_control.draw_line(c + Vector2(0, -105), c + Vector2(0, 105), Color(col.r, col.g, col.b, 0.28), 1.0)
				break


func _draw_minimap(vp_size: Vector2) -> void:
	var map_rect := Rect2(20.0, 68.0, 148.0, 108.0)
	var pal_col := UITheme.hud_color(str(ConfigMgrRef.get_val("system", "hud_palette", "GREEN")))
	var bg_col := Color(0.015, 0.045, 0.04, 0.76) if CameraState.raised else Color(0.02, 0.04, 0.09, 0.76)
	var border_col := pal_col if CameraState.raised else Color(0.32, 0.74, 0.96, 0.78)
	_control.draw_rect(map_rect, bg_col)
	_control.draw_rect(map_rect, border_col, false, 1.5)

	var center := map_rect.get_center()
	var pos: Vector2 = player.global_position
	var world_radius := 360.0
	var sc := minf((map_rect.size.x * 0.48) / world_radius, (map_rect.size.y * 0.48) / world_radius)

	# Fog-of-war explored floor tiles
	var floor_tint := Color(pal_col.r, pal_col.g, pal_col.b, 0.10) if CameraState.raised else Color(0.22, 0.35, 0.52, 0.14)
	var cell_px := 64.0 * sc
	for cell in _revealed:
		var cw_pos := Vector2(float(cell.x) * 64.0, float(cell.y) * 64.0)
		var mr := Rect2(center + (cw_pos - pos) * sc, Vector2(cell_px, cell_px)).intersection(map_rect.grow(-2.0))
		if mr.size.x > 0.5 and mr.size.y > 0.5:
			_control.draw_rect(mr, floor_tint)

	# Discovered nearby walls
	var wall_col := Color(pal_col.r, pal_col.g, pal_col.b, 0.70) if CameraState.raised else Color(0.62, 0.38, 0.34, 0.80)
	for w in _active_walls:
		var wc := Vector2i(int(w.get_center().x / 64.0), int(w.get_center().y / 64.0))
		if not _revealed.has(wc) and w.get_center().distance_to(pos) > 220.0:
			continue
		var rx := center.x + (w.position.x - pos.x) * sc
		var ry := center.y + (w.position.y - pos.y) * sc
		var wr := Rect2(rx, ry, maxf(w.size.x * sc, 2.0), maxf(w.size.y * sc, 2.0)).intersection(map_rect.grow(-2.0))
		if wr.size.x > 0.5 and wr.size.y > 0.5:
			_control.draw_rect(wr, wall_col)

	# Hiding lockers (within explored area)
	for h in stage.hiding_spots():
		var hpos: Vector2 = (h as Node2D).global_position
		var hc := Vector2i(int(hpos.x / 64.0), int(hpos.y / 64.0))
		if not _revealed.has(hc):
			continue
		var hp := center + (hpos - pos) * sc
		if map_rect.grow(-4.0).has_point(hp):
			_control.draw_rect(Rect2(hp - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), Color(0.35, 0.88, 1.0, 0.9))

	# Exit beacon clamped to radar border
	if "data" in stage and stage.data.has("exit"):
		var ep: Vector2 = (stage.data.exit as Rect2).get_center()
		var ep_local := (ep - pos) * sc
		var max_r := Vector2(map_rect.size.x * 0.45, map_rect.size.y * 0.45)
		ep_local.x = clampf(ep_local.x, -max_r.x, max_r.x)
		ep_local.y = clampf(ep_local.y, -max_r.y, max_r.y)
		_control.draw_circle(center + ep_local, 3.5, Color(1.0, 0.84, 0.34, 0.95))

	# Player FOV cone & position dot
	var fov_len := 24.0
	var half_f := lerpf(FOV * 0.5, 0.25, CameraState.zoom_level if CameraState.raised else 0.0)
	var left_dir := Vector2(cos(view_angle - half_f), sin(view_angle - half_f)) * fov_len
	var right_dir := Vector2(cos(view_angle + half_f), sin(view_angle + half_f)) * fov_len
	var cone_col := Color(pal_col.r, pal_col.g, pal_col.b, 0.50) if CameraState.raised else Color(0.75, 0.92, 1.0, 0.50)
	_control.draw_line(center, center + left_dir, cone_col, 1.3)
	_control.draw_line(center, center + right_dir, cone_col, 1.3)
	_control.draw_circle(center, 3.0, Color(1.0, 1.0, 1.0, 0.95))
