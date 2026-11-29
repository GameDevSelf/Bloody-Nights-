extends CanvasLayer
## Outlast / Silent Hill First-Person 3D Ray-projected POV.
## Renders current stage geometry (walls, floors, threats, evidence, anomalies)
## in full first-person 3D with WASD walking, mouse-look turning, head bob,
## and camcorder night-vision integration.

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

signal exit_reached
signal caught

const FOV := 1.15 # ~66 degrees field of view
const NUM_RAYS := 160
const MAX_DEPTH := 480.0
const WALL_HEIGHT := 260.0

var active := false
var stage: Node2D
var player: CharacterBody2D

var view_angle: float = 0.0 # Current rendering yaw angle
var target_view_angle: float = 0.0 # Target angle from input
var head_bob: float = 0.0
var mouse_sensitivity: float = 0.0028
var smooth_turn_speed: float = 22.0

var _control: Control
var _walls: Array[Rect2] = []
var _active_walls: Array[Rect2] = []
var _bounds: Rect2


func _ready() -> void:
	layer = 8
	process_mode = Node.PROCESS_MODE_ALWAYS
	_control = Control.new()
	_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_control.draw.connect(_draw_3d_scene)
	add_child(_control)
	visible = false


func setup_stage(s: Node2D, p: CharacterBody2D) -> void:
	stage = s
	player = p
	_walls.clear()
	if stage and "data" in stage:
		var d: Dictionary = stage.data
		_bounds = d.get("bounds", Rect2(0, 0, 960, 540))
		_walls.append_array(d.get("walls", []))
		# Stage border walls
		_walls.append(Rect2(_bounds.position.x, _bounds.position.y - 16, _bounds.size.x, 16))
		_walls.append(Rect2(_bounds.position.x, _bounds.end.y, _bounds.size.x, 16))
		_walls.append(Rect2(_bounds.position.x - 16, _bounds.position.y, 16, _bounds.size.y))
		_walls.append(Rect2(_bounds.end.x, _bounds.position.y, 16, _bounds.size.y))
	active = true
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if player:
		player.view_angle = view_angle


func _unhandled_input(event: InputEvent) -> void:
	if not active or not visible or get_tree().paused:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion:
		var sens: float = ConfigMgrRef.get_val("system", "mouse_sensitivity", 1.0) * mouse_sensitivity
		target_view_angle += event.relative.x * sens
	elif event is InputEventKey:
		# Keyboard turning support (Arrow keys or turning keys)
		var spd: float = ConfigMgrRef.get_val("system", "camera_speed", 1.0) * 0.04
		if Input.is_key_pressed(KEY_LEFT):
			target_view_angle -= spd
		elif Input.is_key_pressed(KEY_RIGHT):
			target_view_angle += spd


func _process(dt: float) -> void:
	if not active or not visible or stage == null or player == null:
		return
	# Smooth view angle interpolation (critically dampening micro-stutters)
	view_angle = lerp_angle(view_angle, target_view_angle, clampf(smooth_turn_speed * dt, 0.0, 1.0))
	player.view_angle = view_angle

	var moving: bool = player.velocity.length() > 5.0
	if moving:
		head_bob += dt * 8.0
	else:
		head_bob = lerpf(head_bob, 0.0, dt * 5.0)
	_control.queue_redraw()


func _draw_3d_scene() -> void:
	if not active or player == null:
		return

	var vp_size := _control.get_viewport_rect().size
	var half_h := vp_size.y * 0.5
	var bob_offset := sin(head_bob) * 6.0

	# 1. Ceilings & Floors (Silent Hill rusted / fogged atmosphere)
	var ceil_col := Color(0.04, 0.04, 0.05) if not CameraState.raised else Color(0.02, 0.06, 0.03)
	var floor_col := Color(0.10, 0.09, 0.08) if not CameraState.raised else Color(0.05, 0.14, 0.08)
	_control.draw_rect(Rect2(0, 0, vp_size.x, half_h + bob_offset), ceil_col)
	_control.draw_rect(Rect2(0, half_h + bob_offset, vp_size.x, half_h - bob_offset), floor_col)

	var pos: Vector2 = player.global_position
	var strip_w := vp_size.x / float(NUM_RAYS)

	# Pre-cull walls outside of MAX_DEPTH radius to eliminate redundant intersection tests
	_active_walls.clear()
	var cull_rect := Rect2(pos.x - MAX_DEPTH, pos.y - MAX_DEPTH, MAX_DEPTH * 2.0, MAX_DEPTH * 2.0)
	for w in _walls:
		if cull_rect.intersects(w):
			_active_walls.append(w)

	# 2. 3D Raycasting Walls
	var ray_distances: Array[float] = []
	for i in NUM_RAYS:
		var ray_offset: float = -FOV * 0.5 + (float(i) / float(NUM_RAYS)) * FOV
		var ray_angle: float = view_angle + ray_offset
		var ray_dir := Vector2(cos(ray_angle), sin(ray_angle))

		var dist: float = _cast_ray(pos, ray_dir)
		# Correct fish-eye distortion
		var corrected_dist: float = dist * cos(ray_offset)
		ray_distances.append(corrected_dist)

		var slice_h: float = (WALL_HEIGHT / maxf(corrected_dist, 8.0)) * (vp_size.y * 0.5)
		var top_y := half_h + bob_offset - slice_h * 0.5
		var bottom_y := half_h + bob_offset + slice_h * 0.5

		# Depth shading (Outlast green night vision tint or Silent Hill decay)
		var fog_factor := clampf(corrected_dist / MAX_DEPTH, 0.0, 1.0)
		var wall_base := Color(0.48, 0.22, 0.18) if not CameraState.raised else Color(0.20, 0.70, 0.35)
		var wall_col := wall_base.lerp(Color(0.02, 0.02, 0.02), fog_factor * 0.9)

		_control.draw_rect(Rect2(i * strip_w, top_y, strip_w + 1.0, slice_h), wall_col)
		# Bevel border lines for brick texture feel
		if int(top_y) % 18 == 0:
			_control.draw_line(Vector2(i * strip_w, top_y), Vector2((i + 1) * strip_w, top_y), Color(0.05, 0.05, 0.05, 0.7))

	# 3. 3D Billboard Entities (Threats, Anomalies, Pickups, Exit)
	_draw_billboards(vp_size, half_h, bob_offset, ray_distances)


func _draw_billboards(vp_size: Vector2, half_h: float, bob_offset: float, ray_distances: Array[float]) -> void:
	var pos: Vector2 = player.global_position
	var entities: Array[Dictionary] = []

	if stage:
		# Threats
		for t in stage.threats:
			if is_instance_valid(t):
				var threat_tex_id := "char_official"
				match t.kind:
					"worker": threat_tex_id = "char_worker"
					"night": threat_tex_id = "char_night"
					"voices": threat_tex_id = "char_voices"
					_: threat_tex_id = "char_official"
				entities.append({"pos": t.global_position, "tex": Assets.get_tex(threat_tex_id), "scale": 1.25})
		# Anomalies
		for a in stage.anomalies:
			if is_instance_valid(a):
				entities.append({"pos": a.global_position, "tex": Assets.get_tex("anomaly_object"), "scale": 0.8})
		# Exit
		if "data" in stage and stage.data.has("exit"):
			entities.append({"pos": stage.data.exit.get_center(), "tex": Assets.get_tex("anomaly_note"), "scale": 1.0})

	# Sort far to near
	entities.sort_custom(func(a, b): return a.pos.distance_squared_to(pos) > b.pos.distance_squared_to(pos))

	for ent in entities:
		var delta_pos: Vector2 = ent.pos - pos
		var dist := delta_pos.length()
		if dist < 12.0 or dist > MAX_DEPTH:
			continue

		var angle_to_ent := delta_pos.angle() - view_angle
		# Wrap angle to [-PI, PI]
		while angle_to_ent > PI: angle_to_ent -= TAU
		while angle_to_ent < -PI: angle_to_ent += TAU

		if absf(angle_to_ent) > FOV * 0.6:
			continue # Outside camera view cone

		var screen_x: float = (0.5 + angle_to_ent / FOV) * vp_size.x
		var sprite_h: float = (WALL_HEIGHT / dist) * (vp_size.y * 0.45) * ent.get("scale", 1.0)
		var sprite_w: float = sprite_h * 0.7
		var sprite_y: float = half_h + bob_offset - sprite_h * 0.5

		# Raycast occlusion check
		var ray_idx: int = int((screen_x / vp_size.x) * NUM_RAYS)
		if ray_idx >= 0 and ray_idx < ray_distances.size():
			if ray_distances[ray_idx] < dist:
				continue # Hidden behind wall

		var tex: Texture2D = ent["tex"]
		if tex:
			var rect := Rect2(screen_x - sprite_w * 0.5, sprite_y, sprite_w, sprite_h)
			_control.draw_texture_rect(tex, rect, false)


func _cast_ray(origin: Vector2, dir: Vector2) -> float:
	var closest := MAX_DEPTH
	for w in _active_walls:
		var hit := _intersect_rect(origin, dir, w)
		if hit > 0.0 and hit < closest:
			closest = hit
	return closest


func _intersect_rect(origin: Vector2, dir: Vector2, rect: Rect2) -> float:
	# Ray-AABB intersection algorithm
	var tmin := 0.0
	var tmax := MAX_DEPTH

	if absf(dir.x) > 0.00001:
		var tx1 := (rect.position.x - origin.x) / dir.x
		var tx2 := (rect.end.x - origin.x) / dir.x
		tmin = maxf(tmin, minf(tx1, tx2))
		tmax = minf(tmax, maxf(tx1, tx2))
	elif origin.x < rect.position.x or origin.x > rect.end.x:
		return -1.0

	if absf(dir.y) > 0.00001:
		var ty1 := (rect.position.y - origin.y) / dir.y
		var ty2 := (rect.end.y - origin.y) / dir.y
		tmin = maxf(tmin, minf(ty1, ty2))
		tmax = minf(tmax, maxf(ty1, ty2))
	elif origin.y < rect.position.y or origin.y > rect.end.y:
		return -1.0

	if tmax >= tmin and tmin > 0.0:
		return tmin
	return -1.0
