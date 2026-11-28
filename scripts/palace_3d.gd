class_name Palace3D
extends Node3D
## First-person 3D palace interior inside Menara Sultan Abdul Samad.
## Renders authentic 3D textured architecture, royal portraits on walls,
## moving armour, shattering blood vases, and the Phantom Official threat.

signal anomaly_photographed(id: String)
signal player_caught

const HALL_WIDTH := 6.0
const HALL_HEIGHT := 5.5
const HALL_LENGTH := 48.0
const WALK_SPEED := 4.2
const RUN_SPEED := 7.0

@export var stage_id := 1

var player_body: CharacterBody3D
var player_camera: Camera3D
var cam_pivot: Node3D
var flashlight: SpotLight3D

# Props tracking
var armour_nodes: Array[Node3D] = []
var vase_nodes: Array[Node3D] = []
var phantom_node: Node3D

var _clock := 0.0
var _head_bob := 0.0
var _mouse_motion := Vector2.ZERO
var _photo_cooldown := 0.0


func _ready() -> void:
	_setup_environment()
	_build_hall_geometry()
	_populate_props()
	_setup_player()


func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.025)

	# Volumetric-style realistic fog
	env.fog_enabled = true
	env.fog_light_color = Color(0.12, 0.18, 0.22)
	env.fog_density = 0.035
	env.fog_aerial_perspective = 0.4

	# Tonemap and glow for Outlast/Silent Hill aesthetic
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.2

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	# Ambient moonlight through distant clock tower windows
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.3, 0.55, 0.7)
	moon.light_energy = 0.35
	moon.rotation_degrees = Vector3(-35, 140, 0)
	moon.shadow_enabled = true
	add_child(moon)


func _build_hall_geometry() -> void:
	var wall_tex := load("res://assets/3d/wall_brick.png") as Texture2D
	var floor_tex := load("res://assets/3d/floor_marble.png") as Texture2D

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_texture = wall_tex
	wall_mat.uv1_scale = Vector3(HALL_LENGTH / 4.0, HALL_HEIGHT / 4.0, 1.0)
	wall_mat.roughness = 0.85

	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_texture = floor_tex
	floor_mat.uv1_scale = Vector3(HALL_WIDTH / 3.0, HALL_LENGTH / 3.0, 1.0)
	floor_mat.roughness = 0.4

	var ceil_mat := StandardMaterial3D.new()
	ceil_mat.albedo_color = Color(0.08, 0.05, 0.04)
	ceil_mat.roughness = 0.95

	# Floor
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(HALL_WIDTH, HALL_LENGTH)
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.material_override = floor_mat
	floor_node.position = Vector3(0, 0, -HALL_LENGTH / 2.0)
	add_child(floor_node)

	# Floor collision
	var static_body := StaticBody3D.new()
	var col_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HALL_WIDTH, 0.2, HALL_LENGTH)
	col_shape.shape = box
	col_shape.position = Vector3(0, -0.1, -HALL_LENGTH / 2.0)
	static_body.add_child(col_shape)
	add_child(static_body)

	# Ceiling
	var ceil_node := MeshInstance3D.new()
	ceil_node.mesh = floor_mesh
	ceil_node.material_override = ceil_mat
	ceil_node.rotation_degrees.x = 180
	ceil_node.position = Vector3(0, HALL_HEIGHT, -HALL_LENGTH / 2.0)
	add_child(ceil_node)

	# Left Wall
	_build_wall_plane(Vector3(-HALL_WIDTH / 2.0, HALL_HEIGHT / 2.0, -HALL_LENGTH / 2.0), Vector3(0, 90, 0), wall_mat)
	# Right Wall
	_build_wall_plane(Vector3(HALL_WIDTH / 2.0, HALL_HEIGHT / 2.0, -HALL_LENGTH / 2.0), Vector3(0, -90, 0), wall_mat)
	# Far End Wall (at the end of corridor)
	_build_wall_plane(Vector3(0, HALL_HEIGHT / 2.0, -HALL_LENGTH), Vector3(0, 0, 0), wall_mat, Vector2(HALL_WIDTH, HALL_HEIGHT))
	# Back Wall (behind start)
	_build_wall_plane(Vector3(0, HALL_HEIGHT / 2.0, 0), Vector3(0, 180, 0), wall_mat, Vector2(HALL_WIDTH, HALL_HEIGHT))

	# Wall Portraits (Kings & Queens) along both sides
	var king_tex := load("res://assets/portrait_king.png") as Texture2D
	var queen_tex := load("res://assets/portrait_queen.png") as Texture2D

	var z_step := 7.0
	var z_pos := -5.0
	var toggle := 0
	while z_pos > -HALL_LENGTH + 4.0:
		var tex := king_tex if toggle % 2 == 0 else queen_tex
		_build_portrait_3d(Vector3(-HALL_WIDTH / 2.0 + 0.04, 2.5, z_pos), Vector3(0, 90, 0), tex, "portrait_king" if toggle % 2 == 0 else "portrait_queen")
		_build_portrait_3d(Vector3(HALL_WIDTH / 2.0 - 0.04, 2.5, z_pos), Vector3(0, -90, 0), tex, "portrait_queen" if toggle % 2 == 0 else "portrait_king")

		# Atmospheric wall sconce lights
		var sconce := OmniLight3D.new()
		sconce.light_color = Color(0.95, 0.45, 0.18)
		sconce.light_energy = 0.65
		sconce.omni_range = 6.0
		sconce.position = Vector3(-HALL_WIDTH / 2.0 + 0.3, 2.9, z_pos)
		add_child(sconce)

		z_pos -= z_step
		toggle += 1


func _build_wall_plane(pos: Vector3, rot_deg: Vector3, mat: Material, size: Vector2 = Vector2(HALL_LENGTH, HALL_HEIGHT)) -> void:
	var m := QuadMesh.new()
	m.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	add_child(mi)

	# Wall collision
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(size.x, size.y, 0.2)
	cs.shape = b
	sb.position = pos
	sb.rotation_degrees = rot_deg
	sb.add_child(cs)
	add_child(sb)


func _build_portrait_3d(pos: Vector3, rot_deg: Vector3, tex: Texture2D, evidence_id: String) -> void:
	var node := Node3D.new()
	node.position = pos
	node.rotation_degrees = rot_deg
	node.set_meta("evidence_id", evidence_id)
	node.add_to_group("photo_target")

	# Canvas mesh
	var qm := QuadMesh.new()
	qm.size = Vector2(1.6, 2.2)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.65

	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.material_override = mat
	node.add_child(mi)

	# Ornate Dark Wood Frame
	var frame_m := BoxMesh.new()
	frame_m.size = Vector3(1.75, 2.35, 0.06)
	var f_mat := StandardMaterial3D.new()
	f_mat.albedo_color = Color(0.2, 0.12, 0.08)
	var f_mi := MeshInstance3D.new()
	f_mi.mesh = frame_m
	f_mi.material_override = f_mat
	f_mi.position.z = -0.04
	node.add_child(f_mi)

	# Menacing faint glowing eye points in 3D
	var eye_light := OmniLight3D.new()
	eye_light.light_color = Color(1.0, 0.1, 0.05)
	eye_light.light_energy = 0.35
	eye_light.omni_range = 1.2
	eye_light.position = Vector3(0, 0.3, 0.1)
	node.add_child(eye_light)

	add_child(node)


func _populate_props() -> void:
	var chroma_shader := load("res://shaders/chroma_key_3d.gdshader") as Shader

	# 1. Traditional Armour (Moving scare piece)
	var armour_tex := load("res://assets/3d/armour_green.png") as Texture2D
	var armour_mat := ShaderMaterial.new()
	armour_mat.shader = chroma_shader
	armour_mat.set_shader_parameter("texture_albedo", armour_tex)
	armour_mat.set_shader_parameter("key_color", Color(0.48, 0.77, 0.32))
	armour_mat.set_shader_parameter("similarity", 0.36)
	armour_mat.set_shader_parameter("smoothness", 0.1)
	armour_mat.set_shader_parameter("emission_strength", 1.8)

	var armour_positions := [Vector3(-2.1, 1.4, -12.0), Vector3(2.1, 1.4, -22.0), Vector3(-2.1, 1.4, -34.0)]
	for p in armour_positions:
		var qm := QuadMesh.new()
		qm.size = Vector2(2.1, 2.8)
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.material_override = armour_mat
		mi.position = p
		mi.set_meta("base_pos", p)
		mi.set_meta("scared", false)
		mi.set_meta("evidence_id", "armour_guardian")
		mi.add_to_group("photo_target")
		add_child(mi)
		armour_nodes.append(mi)

	# 2. Moving Blood Porcelain Vases (Shatter / slide)
	var vase_tex := load("res://assets/3d/vase_green.png") as Texture2D
	var vase_mat := ShaderMaterial.new()
	vase_mat.shader = chroma_shader
	vase_mat.set_shader_parameter("texture_albedo", vase_tex)
	vase_mat.set_shader_parameter("key_color", Color(0.48, 0.77, 0.32))
	vase_mat.set_shader_parameter("similarity", 0.38)
	vase_mat.set_shader_parameter("smoothness", 0.1)

	var vase_positions := [Vector3(2.2, 0.9, -8.0), Vector3(-2.2, 0.9, -18.0), Vector3(2.2, 0.9, -28.0)]
	for p in vase_positions:
		var qm := QuadMesh.new()
		qm.size = Vector2(1.3, 1.8)
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.material_override = vase_mat
		mi.position = p
		mi.set_meta("base_pos", p)
		mi.set_meta("broken", false)
		mi.set_meta("evidence_id", "blood_vase")
		mi.add_to_group("photo_target")
		add_child(mi)
		vase_nodes.append(mi)

	# 3. Phantom Official Apparition (Silent Hill / Outlast Chaser Threat)
	var phantom_tex := load("res://assets/3d/phantom_green.png") as Texture2D
	var phantom_mat := ShaderMaterial.new()
	phantom_mat.shader = chroma_shader
	phantom_mat.set_shader_parameter("texture_albedo", phantom_tex)
	phantom_mat.set_shader_parameter("key_color", Color(0.48, 0.77, 0.32))
	phantom_mat.set_shader_parameter("similarity", 0.36)
	phantom_mat.set_shader_parameter("smoothness", 0.12)
	phantom_mat.set_shader_parameter("emission_strength", 2.2)

	var pqm := QuadMesh.new()
	pqm.size = Vector2(2.0, 2.7)
	phantom_node = MeshInstance3D.new()
	phantom_node.mesh = pqm
	phantom_node.material_override = phantom_mat
	phantom_node.position = Vector3(0, 1.4, -40.0)
	phantom_node.set_meta("evidence_id", "phantom_official")
	phantom_node.add_to_group("photo_target")
	add_child(phantom_node)


func _setup_player() -> void:
	player_body = CharacterBody3D.new()
	player_body.position = Vector3(0, 0.9, -1.5)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.75
	col.shape = cap
	player_body.add_child(col)

	cam_pivot = Node3D.new()
	cam_pivot.position = Vector3(0, 0.7, 0)
	player_body.add_child(cam_pivot)

	player_camera = Camera3D.new()
	player_camera.current = true
	player_camera.fov = 75.0
	cam_pivot.add_child(player_camera)

	# Outlast Camcorder Spot / Flashlight attached to camera
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color(0.85, 0.95, 1.0)
	flashlight.light_energy = 1.6
	flashlight.spot_range = 18.0
	flashlight.spot_angle = 38.0
	flashlight.shadow_enabled = true
	player_camera.add_child(flashlight)

	add_child(player_body)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := 0.0028
		player_body.rotate_y(-event.relative.x * sens)
		cam_pivot.rotate_x(-event.relative.y * sens)
		cam_pivot.rotation.x = clampf(cam_pivot.rotation.x, -deg_to_rad(80), deg_to_rad(80))
	elif event.is_action_pressed("camera_raise"):
		CameraState.set_raised(not CameraState.raised)
	elif event.is_action_pressed("photo"):
		_take_photo_3d()
	elif event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	_clock += delta
	_photo_cooldown = maxf(0.0, _photo_cooldown - delta)

	if player_body == null:
		return

	# 3D First Person Movement
	var input_dir := Vector3.ZERO
	if Input.is_action_pressed("move_left"): input_dir.x -= 1.0
	if Input.is_action_pressed("move_right"): input_dir.x += 1.0
	if Input.is_action_pressed("move_up"): input_dir.z -= 1.0
	if Input.is_action_pressed("move_down"): input_dir.z += 1.0

	var is_running: bool = Input.is_action_pressed("run") and not CameraState.raised
	var speed: float = RUN_SPEED if is_running else WALK_SPEED
	if CameraState.raised:
		speed = WALK_SPEED * 0.75

	var basis := player_body.global_transform.basis
	var move_vec := (basis.x * input_dir.x + basis.z * input_dir.z).normalized() * speed

	player_body.velocity.x = move_vec.x
	player_body.velocity.z = move_vec.z
	player_body.move_and_slide()

	# Head Bobbing (Outlast / Silent Hill realistic camera sway)
	if move_vec.length() > 0.1:
		_head_bob += delta * (14.0 if is_running else 9.0)
		cam_pivot.position.y = 0.7 + sin(_head_bob) * 0.05
		cam_pivot.position.x = cos(_head_bob * 0.5) * 0.03
		if int(_head_bob) % 3 == 0 and randf() < 0.06:
			CameraState.sound.emit("footstep")
	else:
		cam_pivot.position = cam_pivot.position.lerp(Vector3(0, 0.7, 0), delta * 5.0)

	_update_horror_events(delta)


func _update_horror_events(delta: float) -> void:
	var p_pos := player_body.global_position

	# 1. Armour moves & turns to face player when approached
	for a in armour_nodes:
		var dist := p_pos.distance_to(a.global_position)
		if dist < 6.5 and not a.get_meta("scared"):
			a.set_meta("scared", true)
			CameraState.sound.emit("creak")
			CameraState.impact.emit(0.25)
			CameraState.note.emit("THE ARMOUR'S HEAD JERKED TOWARDS YOU.")
			# Step off the wall slightly
			var tw := create_tween()
			tw.tween_property(a, "position:x", lerpf(a.position.x, 0.0, 0.35), 0.4)
		if a.get_meta("scared"):
			a.look_at(Vector3(p_pos.x, a.position.y, p_pos.z), Vector3.UP)
			a.rotate_y(PI) # face camera quad

	# 2. Vases slide and shatter when walked past
	for v in vase_nodes:
		var dist := p_pos.distance_to(v.global_position)
		if dist < 3.2 and not v.get_meta("broken"):
			v.set_meta("broken", true)
			CameraState.sound.emit("glass")
			CameraState.impact.emit(0.4)
			CameraState.note.emit("A BLOOD-STAINED VASE SHATTERED ON THE MARBLE.")
			# Slide & topple
			var tw := create_tween()
			tw.tween_property(v, "position:y", 0.2, 0.25).set_trans(Tween.TRANS_BOUNCE)
			tw.parallel().tween_property(v, "rotation:z", deg_to_rad(85), 0.2)

	# 3. Phantom Official Stalker AI in 3D
	if phantom_node:
		var p_dist := p_pos.distance_to(phantom_node.global_position)
		CameraState.proximity = ProximityRules.value(p_dist * 12.0)

		# Always face player
		phantom_node.look_at(Vector3(p_pos.x, phantom_node.position.y, p_pos.z), Vector3.UP)
		phantom_node.rotate_y(PI)

		# Move towards player if within range
		if p_dist < 22.0:
			var dir := (p_pos - phantom_node.global_position).normalized()
			phantom_node.global_position += dir * delta * 2.8

			if p_dist < 1.8:
				CameraState.sound.emit("stinger")
				CameraState.impact.emit(1.0)
				player_caught.emit()


func _take_photo_3d() -> void:
	if _photo_cooldown > 0.0:
		return
	_photo_cooldown = 0.6

	# Raycast forward from camera
	var space := get_world_3d().direct_space_state
	var from := player_camera.global_position
	var to := from - player_camera.global_transform.basis.z * 16.0

	var hit_target := false
	var found_id := ""

	# Check targets in front of camera
	for t in get_tree().get_nodes_in_group("photo_target"):
		var t_pos: Vector3 = t.global_position
		var to_t := (t_pos - from).normalized()
		var forward := -player_camera.global_transform.basis.z
		var dot := forward.dot(to_t)
		var dist := from.distance_to(t_pos)

		# In frame if facing mostly forward and within reasonable distance
		if dot > 0.85 and dist < 14.0:
			hit_target = true
			found_id = t.get_meta("evidence_id")
			break

	CameraState.photo_taken.emit(hit_target)
	CameraState.impact.emit(0.25 if hit_target else 0.1)

	if hit_target and found_id != "":
		Evidence.collect(found_id)
		anomaly_photographed.emit(found_id)
		CameraState.note.emit("DOCUMENTED INTO ALBUM: %s" % found_id.to_upper())
	else:
		CameraState.note.emit("NOTHING SIGNIFICANT IN FRAME.")
