extends Node3D
## Native Godot 4 Node3D renderer for Bloody Nights stages (GL Compatibility).
## Translates StageData 2D layouts (40 px = 1.0 m) into PBR normal-mapped walls,
## floors, coffered ceilings, OccluderInstance3D culling, MultiMesh pilasters/beams,
## Blender .glb Menara colonial hero assets, dynamic IR SpotLight3D, animated
## 4-frame Sprite3D entities, volumetric depth fog, and stage particles.

const SCALE := 0.025 # 40 world pixels = 1.0 meter
const WALL_H := 3.4
const EYE_H := 1.62

var stage: Node2D
var player: CharacterBody2D
var stage_num := 1

var camera: Camera3D
var ir_light: SpotLight3D
var camcorder_rig: Node3D
var world_env: WorldEnvironment
var _env: Environment
var _wall_mat: StandardMaterial3D
var _wall_base_albedo := Color(0.88, 0.84, 0.80)
var _stage_root: Node3D

var _threat_nodes: Dictionary = {} # threat instance_id -> {sprite, light, glint}
var _anomaly_nodes: Dictionary = {} # anomaly instance_id -> {sprite, label}
var _locker_nodes: Array = [] # [{pos2d, root, door}]
var _pickup_nodes: Dictionary = {} # Vector2 -> Node3D
var _lantern_nodes: Array = [] # [{root, light, phase, base_energy}]
var _clock_gears: Array = [] # [{main, sub}]
var _cam_raise_t := 0.0
var _time := 0.0


func _ready() -> void:
	_build_camera_rig()
	_build_environment()
	_stage_root = Node3D.new()
	_stage_root.name = "StageGeometry"
	add_child(_stage_root)


func _build_camera_rig() -> void:
	camera = Camera3D.new()
	camera.name = "PlayerCamera3D"
	camera.fov = 72.0
	camera.near = 0.08
	camera.far = 42.0
	camera.current = true
	add_child(camera)

	# Real SpotLight3D IR Illuminator attached to Camera3D (active when camcorder raised)
	ir_light = SpotLight3D.new()
	ir_light.name = "CamcorderIRSpot"
	ir_light.light_color = Color(0.68, 1.0, 0.82)
	ir_light.light_energy = 4.2
	ir_light.spot_range = 16.5
	ir_light.spot_angle = 40.0
	ir_light.spot_attenuation = 1.15
	ir_light.shadow_enabled = false
	ir_light.visible = false
	camera.add_child(ir_light)

	# Low-poly vintage MiniDV camcorder 3D viewmodel attached in lower-right corner
	camcorder_rig = Node3D.new()
	camcorder_rig.name = "CamcorderRig"
	camcorder_rig.position = Vector3(0.28, -0.26, -0.44)
	camera.add_child(camcorder_rig)
	var cam_scn := Assets.get_model("camcorder_viewmodel")
	if cam_scn:
		var inst := cam_scn.instantiate()
		inst.scale = Vector3(1.15, 1.15, 1.15)
		camcorder_rig.add_child(inst)


func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.015, 0.018, 0.025)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.18, 0.20, 0.24)
	_env.ambient_light_energy = 0.45
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	_env.fog_light_color = Color(0.04, 0.045, 0.06)
	_env.fog_density = 0.08
	world_env.environment = _env
	add_child(world_env)

	var moon := DirectionalLight3D.new()
	moon.name = "MoonLight"
	moon.light_color = Color(0.68, 0.74, 0.88)
	moon.light_energy = 0.35
	moon.rotation_degrees = Vector3(-55.0, 32.0, 0.0)
	add_child(moon)


func _clear_stage_geometry() -> void:
	_threat_nodes.clear()
	_anomaly_nodes.clear()
	_locker_nodes.clear()
	_pickup_nodes.clear()
	_lantern_nodes.clear()
	_clock_gears.clear()
	if _stage_root:
		for c in _stage_root.get_children():
			_stage_root.remove_child(c)
			c.queue_free()


func _stage_palette(n: int) -> Dictionary:
	match n:
		1:
			return {
				"wall": "wall_brick_bloody", "wall_n": "wall_brick_bloody_n",
				"floor": "floor_hall", "floor_n": "floor_hall_n",
				"bg": Color(0.025, 0.032, 0.055), "fog": Color(0.05, 0.06, 0.095),
				"amb": Color(0.28, 0.32, 0.44), "amb_e": 0.65, "lamp": Color(1.0, 0.78, 0.48),
				"wet": true, "particle": "rain"
			}
		2:
			return {
				"wall": "wall_brick_bloody", "wall_n": "wall_brick_bloody_n",
				"floor": "floor_hall", "floor_n": "floor_hall_n",
				"bg": Color(0.02, 0.03, 0.032), "fog": Color(0.045, 0.058, 0.055),
				"amb": Color(0.24, 0.28, 0.26), "amb_e": 0.52, "lamp": Color(0.95, 0.84, 0.55),
				"wet": false, "particle": "dust"
			}
		3:
			return {
				"wall": "tex_sh_tatami_shoji", "wall_n": "tex_sh_tatami_shoji_n",
				"floor": "floor_hall", "floor_n": "floor_hall_n",
				"bg": Color(0.032, 0.024, 0.020), "fog": Color(0.06, 0.045, 0.035),
				"amb": Color(0.32, 0.26, 0.22), "amb_e": 0.54, "lamp": Color(1.0, 0.82, 0.52),
				"wet": false, "particle": "dust"
			}
		4:
			return {
				"wall": "tex_sh_rusted_grating", "wall_n": "tex_sh_rusted_grating_n",
				"floor": "tex_sh_corroded_concrete", "floor_n": "tex_sh_corroded_concrete_n",
				"bg": Color(0.024, 0.020, 0.026), "fog": Color(0.05, 0.04, 0.055),
				"amb": Color(0.28, 0.24, 0.22), "amb_e": 0.48, "lamp": Color(1.0, 0.65, 0.36),
				"wet": false, "particle": "dust"
			}
		5:
			return {
				"wall": "tex_sh_corroded_concrete", "wall_n": "tex_sh_corroded_concrete_n",
				"floor": "tex_sh_corroded_concrete", "floor_n": "tex_sh_corroded_concrete_n",
				"bg": Color(0.018, 0.022, 0.024), "fog": Color(0.04, 0.048, 0.045),
				"amb": Color(0.20, 0.24, 0.22), "amb_e": 0.42, "lamp": Color(0.92, 0.80, 0.38),
				"wet": true, "particle": "dust"
			}
		_:
			return {
				"wall": "tex_sh_corroded_concrete", "wall_n": "tex_sh_corroded_concrete_n",
				"floor": "tex_sh_rusted_grating", "floor_n": "tex_sh_rusted_grating_n",
				"bg": Color(0.030, 0.014, 0.014), "fog": Color(0.065, 0.022, 0.022),
				"amb": Color(0.32, 0.16, 0.15), "amb_e": 0.45, "lamp": Color(1.0, 0.42, 0.28),
				"wet": false, "particle": "ash"
			}


func setup_stage(s: Node2D, p: CharacterBody2D, snum: int) -> void:
	stage = s
	player = p
	stage_num = snum
	_clear_stage_geometry()
	if stage == null or not ("data" in stage):
		return
	var d: Dictionary = stage.data
	var pal := _stage_palette(snum)
	_env.background_color = pal.bg
	_env.fog_light_color = pal.fog
	_env.ambient_light_color = pal.amb
	_env.ambient_light_energy = pal.amb_e

	var bounds: Rect2 = d.get("bounds", Rect2(0, 0, 1000, 600))
	_build_floor_and_ceiling(bounds, pal)
	_build_walls_and_occluders(bounds, d.get("walls", []), pal)
	_build_multimesh_architecture(bounds)
	_build_stage_props(bounds, d, pal)
	_build_particles(bounds, pal.particle)
	_build_dynamic_entities()


func _build_floor_and_ceiling(bounds: Rect2, pal: Dictionary) -> void:
	var w_m := bounds.size.x * SCALE
	var d_m := bounds.size.y * SCALE
	var cx := (bounds.position.x + bounds.size.x * 0.5) * SCALE
	var cz := (bounds.position.y + bounds.size.y * 0.5) * SCALE

	# Normal-mapped architectural floor
	var floor_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(w_m, d_m)
	floor_mesh.mesh = pm
	floor_mesh.position = Vector3(cx, 0.0, cz)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = Assets.get_tex(pal.floor)
	var fn := Assets.get_tex(pal.floor_n)
	if fn:
		fmat.normal_enabled = true
		fmat.normal_texture = fn
		fmat.normal_scale = 0.85
	fmat.roughness = 0.25 if pal.wet else 0.78
	fmat.metallic = 0.15 if pal.wet else 0.0
	fmat.uv1_scale = Vector3(w_m * 0.45, d_m * 0.45, 1.0)
	fmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	floor_mesh.material_override = fmat
	_stage_root.add_child(floor_mesh)

	# Wet reflective sheen puddle layer for monsoon Courtyard (Stage 1) & flooded Tunnel (Stage 5)
	if pal.wet:
		var wet_mesh := MeshInstance3D.new()
		var wpm := PlaneMesh.new()
		wpm.size = Vector2(w_m * 0.96, d_m * 0.96)
		wet_mesh.mesh = wpm
		wet_mesh.position = Vector3(cx, 0.006, cz)
		var wmat := StandardMaterial3D.new()
		wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wmat.albedo_color = Color(0.18, 0.26, 0.34, 0.16)
		wmat.roughness = 0.08
		wmat.metallic = 0.65
		wet_mesh.material_override = wmat
		_stage_root.add_child(wet_mesh)

	# Coffered dark timber/stone ceiling
	var ceil_mesh := MeshInstance3D.new()
	var cpm := PlaneMesh.new()
	cpm.size = Vector2(w_m, d_m)
	ceil_mesh.mesh = cpm
	ceil_mesh.position = Vector3(cx, WALL_H, cz)
	ceil_mesh.rotation_degrees.x = 180.0
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.14, 0.11, 0.10)
	cmat.roughness = 0.92
	ceil_mesh.material_override = cmat
	_stage_root.add_child(ceil_mesh)


func _build_walls_and_occluders(bounds: Rect2, walls: Array, pal: Dictionary) -> void:
	_wall_mat = StandardMaterial3D.new()
	_wall_mat.albedo_texture = Assets.get_tex(pal.wall)
	_wall_base_albedo = Color(0.92, 0.88, 0.85)
	_wall_mat.albedo_color = _wall_base_albedo
	var wn := Assets.get_tex(pal.wall_n)
	if wn:
		_wall_mat.normal_enabled = true
		_wall_mat.normal_texture = wn
		_wall_mat.normal_scale = 1.15
	_wall_mat.roughness = 0.84
	_wall_mat.uv1_triplanar = true
	_wall_mat.uv1_scale = Vector3(0.32, 0.32, 0.32)
	_wall_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	var all_rects: Array = [
		Rect2(bounds.position.x, bounds.position.y - 16, bounds.size.x, 16),
		Rect2(bounds.position.x, bounds.end.y, bounds.size.x, 16),
		Rect2(bounds.position.x - 16, bounds.position.y, 16, bounds.size.y),
		Rect2(bounds.end.x, bounds.position.y, 16, bounds.size.y),
	]
	all_rects.append_array(walls)

	for r in all_rects:
		var rect: Rect2 = r
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(maxf(rect.size.x * SCALE, 0.2), WALL_H, maxf(rect.size.y * SCALE, 0.2))
		mi.mesh = bm
		mi.material_override = _wall_mat
		var wx := (rect.position.x + rect.size.x * 0.5) * SCALE
		var wz := (rect.position.y + rect.size.y * 0.5) * SCALE
		mi.position = Vector3(wx, WALL_H * 0.5, wz)
		_stage_root.add_child(mi)

		# OccluderInstance3D portal culling for interior partition walls
		if rect.size.x < bounds.size.x * 0.9 and rect.size.y < bounds.size.y * 0.9:
			var occ := OccluderInstance3D.new()
			var bocc := BoxOccluder3D.new()
			bocc.size = bm.size * 0.95
			occ.occluder = bocc
			occ.position = mi.position
			_stage_root.add_child(occ)


func _build_multimesh_architecture(bounds: Rect2) -> void:
	# Overhead colonial timber ceiling beams batched in a single MultiMeshInstance3D draw call
	var w_m := bounds.size.x * SCALE
	var d_m := bounds.size.y * SCALE
	var beam_count := maxi(int(w_m / 4.2), 3)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.24, 0.28, d_m)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.16, 0.10, 0.08)
	bmat.roughness = 0.88
	bmesh.material = bmat
	mm.mesh = bmesh
	mm.instance_count = beam_count
	var cz := (bounds.position.y + bounds.size.y * 0.5) * SCALE
	for i in beam_count:
		var bx := (bounds.position.x * SCALE) + (float(i) + 0.5) * (w_m / float(beam_count))
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(bx, WALL_H - 0.14, cz)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	_stage_root.add_child(mmi)

	# Archival blood/stencil wall decal quads along perimeter walls
	var decal_mat := StandardMaterial3D.new()
	decal_mat.albedo_color = Color(0.42, 0.05, 0.05, 0.55)
	decal_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	decal_mat.roughness = 0.35
	for i in range(1, mini(beam_count, 5)):
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.4, 1.1)
		q.mesh = qm
		q.material_override = decal_mat
		var dx := (bounds.position.x * SCALE) + float(i) * (w_m / 5.0)
		q.position = Vector3(dx, 1.35, bounds.position.y * SCALE + 0.04)
		_stage_root.add_child(q)


func _place_glb(model_id: String, pos3: Vector3, rot_y: float = 0.0, scl: float = 1.0) -> Node3D:
	var scn := Assets.get_model(model_id)
	if scn == null:
		return null
	var inst := scn.instantiate() as Node3D
	if inst == null:
		return null
	inst.position = pos3
	inst.rotation.y = rot_y
	inst.scale = Vector3(scl, scl, scl)
	_stage_root.add_child(inst)
	return inst


func _build_stage_props(bounds: Rect2, d: Dictionary, pal: Dictionary) -> void:
	var w_m := bounds.size.x * SCALE
	var d_m := bounds.size.y * SCALE
	var cz := (bounds.position.y + bounds.size.y * 0.5) * SCALE

	# Swaying wrought-iron ceiling lanterns + flickering OmniLight3D lamps
	var lamp_count := clampi(int(w_m / 6.5), 2, 5)
	for i in lamp_count:
		var lx := (bounds.position.x * SCALE) + (float(i) + 0.5) * (w_m / float(lamp_count))
		var lz := cz + (0.0 if i % 2 == 0 else (d_m * 0.16 if i % 4 == 1 else -d_m * 0.16))
		var l_root := _place_glb("ceiling_lantern", Vector3(lx, WALL_H, lz), 0.0, 0.95)
		var omni := OmniLight3D.new()
		omni.position = Vector3(lx, WALL_H - 1.15, lz)
		omni.light_color = pal.lamp
		omni.light_energy = 1.45
		omni.omni_range = 9.5
		omni.omni_attenuation = 1.35
		_stage_root.add_child(omni)
		_lantern_nodes.append({"root": l_root, "light": omni, "phase": float(i) * 1.7, "base_energy": 1.45})

	# Stage-specific Blender hero architectural landmarks (placed near walls clear of spawn/patrols)
	match stage_num:
		1:
			_place_glb("menara_arch", Vector3(bounds.position.x * SCALE + 5.5, 0.0, bounds.position.y * SCALE + 0.55), 0.0, 1.0)
			_place_glb("menara_arch", Vector3(bounds.position.x * SCALE + 15.0, 0.0, bounds.end.y * SCALE - 0.55), PI, 1.0)
		2:
			_place_glb("menara_arch", Vector3(bounds.position.x * SCALE + 4.5, 0.0, bounds.position.y * SCALE + 0.55), 0.0, 0.95)
			_place_glb("cafe_furniture", Vector3(bounds.end.x * SCALE - 6.0, 0.0, bounds.position.y * SCALE + 2.2), 0.4, 1.0)
			_place_glb("cafe_furniture", Vector3(bounds.end.x * SCALE - 3.5, 0.0, bounds.end.y * SCALE - 2.2), -0.8, 1.0)
		3:
			_place_glb("exhibition_vitrine", Vector3(500.0 * SCALE, 0.0, 190.0 * SCALE), 0.0, 1.0)
			_place_glb("exhibition_vitrine", Vector3(640.0 * SCALE, 0.0, 190.0 * SCALE), 0.0, 1.0)
			_place_glb("exhibition_vitrine", Vector3(780.0 * SCALE, 0.0, 190.0 * SCALE), 0.0, 1.0)
		4:
			var cg := _place_glb("clock_gear_assembly", Vector3(bounds.end.x * SCALE - 3.2, 0.0, bounds.position.y * SCALE + 3.0), -PI * 0.5, 1.25)
			if cg:
				_clock_gears.append({
					"main": cg.find_child("GearMain", true, false),
					"sub": cg.find_child("GearSub", true, false),
				})
			var cg2 := _place_glb("clock_gear_assembly", Vector3(bounds.position.x * SCALE + 4.5, 0.0, bounds.position.y * SCALE + 1.2), 0.0, 1.0)
			if cg2:
				_clock_gears.append({
					"main": cg2.find_child("GearMain", true, false),
					"sub": cg2.find_child("GearSub", true, false),
				})
		5:
			_place_glb("tunnel_cell_bars", Vector3(180.0 * SCALE, 0.0, bounds.position.y * SCALE + 0.5), 0.0, 1.0)
			_place_glb("tunnel_cell_bars", Vector3(440.0 * SCALE, 0.0, bounds.end.y * SCALE - 0.5), PI, 1.0)
			_place_glb("tunnel_cell_bars", Vector3(950.0 * SCALE, 0.0, bounds.position.y * SCALE + 0.5), 0.0, 1.0)
		6:
			_place_glb("foundation_formwork", Vector3(560.0 * SCALE, 0.0, 60.0 * SCALE), 0.0, 1.1)
			_place_glb("foundation_formwork", Vector3(980.0 * SCALE, 0.0, bounds.end.y * SCALE - 1.2), PI, 1.1)

	# Hiding lockers (locker_cabinet.glb with animated Door child)
	for h in stage.hiding_spots():
		var hp: Vector2 = (h as Node2D).global_position
		var linst := _place_glb("locker_cabinet", Vector3(hp.x * SCALE, 0.0, hp.y * SCALE), 0.0, 0.92)
		if linst:
			var door := linst.find_child("Door", true, false) as Node3D
			_locker_nodes.append({"pos2d": hp, "root": linst, "door": door, "open_t": 0.0})

	# Battery pickups (battery_pack.glb)
	for pu in stage.pickups():
		var pv: Vector2 = pu
		var binst := _place_glb("battery_pack", Vector3(pv.x * SCALE, 0.14, pv.y * SCALE), 0.0, 1.25)
		if binst:
			_pickup_nodes[pv] = binst

	# Exit arched colonial double door + warm threshold beacon + floating Label3D
	if d.has("exit"):
		var ep: Vector2 = (d.exit as Rect2).get_center()
		var epos := Vector3(ep.x * SCALE, 0.0, ep.y * SCALE)
		_place_glb("exit_double_door", epos, -PI * 0.5, 1.0)
		var elight := OmniLight3D.new()
		elight.position = epos + Vector3(-0.6, 1.8, 0.0)
		elight.light_color = Color(1.0, 0.82, 0.42)
		elight.light_energy = 2.2
		elight.omni_range = 7.5
		_stage_root.add_child(elight)
		var lbl := Label3D.new()
		lbl.text = "EXIT: " + str(d.get("exit_label", "NEXT"))
		lbl.position = epos + Vector3(0.0, 2.95, 0.0)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.font_size = 42
		lbl.modulate = Color(1.0, 0.88, 0.48)
		lbl.outline_size = 8
		lbl.pixel_size = 0.0055
		_stage_root.add_child(lbl)


func _build_particles(bounds: Rect2, kind: String) -> void:
	var p := CPUParticles3D.new()
	p.position = Vector3((bounds.position.x + bounds.size.x * 0.5) * SCALE, WALL_H * 0.72, (bounds.position.y + bounds.size.y * 0.5) * SCALE)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(bounds.size.x * SCALE * 0.48, WALL_H * 0.35, bounds.size.y * SCALE * 0.48)
	p.amount = 64 if kind == "rain" else 42
	p.lifetime = 1.4 if kind == "rain" else 4.5
	var qm := QuadMesh.new()
	var mat := StandardMaterial3D.new()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == "rain":
		qm.size = Vector2(0.015, 0.28)
		mat.albedo_color = Color(0.65, 0.78, 0.92, 0.38)
		p.gravity = Vector3(0.0, -9.5, 0.0)
	elif kind == "ash":
		qm.size = Vector2(0.045, 0.045)
		mat.albedo_color = Color(0.88, 0.42, 0.34, 0.45)
		p.gravity = Vector3(0.08, -0.25, 0.05)
	else:
		qm.size = Vector2(0.035, 0.035)
		mat.albedo_color = Color(0.75, 0.80, 0.78, 0.32)
		p.gravity = Vector3(0.03, -0.08, 0.02)
	qm.material = mat
	p.mesh = qm
	_stage_root.add_child(p)


func _build_dynamic_entities() -> void:
	for t in stage.threats:
		if not is_instance_valid(t):
			continue
		var sp := Sprite3D.new()
		sp.texture = Assets.get_threat_frame(t.kind, 0)
		sp.pixel_size = 0.0155
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = true
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.position = Vector3(t.global_position.x * SCALE, 1.24, t.global_position.y * SCALE)
		sp.visible = CameraState.raised
		_stage_root.add_child(sp)
		var t_light: OmniLight3D = null
		if t.kind == "night":
			t_light = OmniLight3D.new()
			t_light.light_color = Color(1.0, 0.80, 0.34)
			t_light.light_energy = 2.4
			t_light.omni_range = 6.0
			t_light.position = Vector3(0.28, 0.15, 0.0)
			sp.add_child(t_light)
		_threat_nodes[t.get_instance_id()] = {"sprite": sp, "light": t_light, "was_chasing": false, "glint_t": 0.0}

	for a in stage.anomalies:
		if not is_instance_valid(a):
			continue
		var sp := Sprite3D.new()
		var tex_id := "char_ghost"
		match a.kind:
			"note": tex_id = "anomaly_note"
			"object": tex_id = "anomaly_object"
			"frame": tex_id = "anomaly_frame"
		sp.texture = Assets.get_tex(tex_id)
		sp.pixel_size = 0.0145 if a.kind != "figure" else 0.014
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.position = Vector3(a.global_position.x * SCALE, 1.12, a.global_position.y * SCALE)
		sp.visible = CameraState.raised
		_stage_root.add_child(sp)
		var lbl: Label3D = null
		if a.label != "":
			lbl = Label3D.new()
			lbl.text = a.label
			lbl.position = Vector3(0.0, 0.92, 0.0)
			lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lbl.font_size = 56
			lbl.modulate = Color(1.0, 0.92, 0.52)
			lbl.outline_size = 10
			lbl.pixel_size = 0.0055
			sp.add_child(lbl)
		_anomaly_nodes[a.get_instance_id()] = {"sprite": sp, "label": lbl}


func sync_frame(dt: float, view_angle: float, head_bob: float, lean_x: float, zoom_level: float) -> void:
	if stage == null or player == null or camera == null:
		return
	_time += dt

	# 1. Sync Camera3D position, look yaw, lean roll, head bob & optical zoom FOV
	var base_fov: float = clampf(float(ConfigMgr.get_val("system", "fov", 72)), 58.0, 95.0)
	var bob_scale: float = clampf(float(ConfigMgr.get_val("system", "head_bob", 100)) / 100.0, 0.0, 1.5)
	camera.fov = lerpf(base_fov, 36.0, clampf(zoom_level, 0.0, 1.0))

	var right_v := Vector3(-sin(view_angle), 0.0, cos(view_angle))
	var bob_y := sin(head_bob) * 0.045 * bob_scale
	var cam_pos := Vector3(player.global_position.x * SCALE, EYE_H + bob_y, player.global_position.y * SCALE) + right_v * lean_x
	camera.position = cam_pos
	camera.rotation = Vector3(0.0, -view_angle - PI * 0.5, -lean_x * 0.18)

	# 2. Smooth 0.18s Camcorder raise/lower viewmodel lift + IR SpotLight3D
	var target_raise := 1.0 if CameraState.raised else 0.0
	_cam_raise_t = move_toward(_cam_raise_t, target_raise, dt / 0.18)
	if camcorder_rig:
		camcorder_rig.position = Vector3(
			lerpf(0.26, 0.08, _cam_raise_t),
			lerpf(-0.26, -0.14, _cam_raise_t) + bob_y * 0.25,
			lerpf(-0.42, -0.22, _cam_raise_t)
		)
		camcorder_rig.visible = _cam_raise_t < 0.92 # hides once raised fully to eye
	if ir_light:
		ir_light.visible = CameraState.raised
		var bat_f := clampf(CameraState.battery / CameraState.BATTERY_MAX, 0.0, 1.0)
		ir_light.light_energy = lerpf(1.8, 4.8, bat_f)
		ir_light.light_color = UITheme.hud_color(str(ConfigMgr.get_val("system", "hud_palette", "GREEN")))

	# 3. Zone darkness volumetric exponential fog + Otherworld wall rust shift
	var d_lvl: int = stage.dark_level_at(player.global_position)
	var target_fog := 0.055
	if not CameraState.raised:
		target_fog = 0.065 if d_lvl == 0 else (0.17 if d_lvl == 1 else 0.42)
	_env.fog_density = lerpf(_env.fog_density, target_fog, minf(dt * 5.0, 1.0))
	if _wall_mat:
		var decay := clampf(CameraState.proximity, 0.0, 1.0)
		_wall_mat.albedo_color = _wall_base_albedo.lerp(Color(0.76, 0.28, 0.24), decay * 0.65)

	# 4. Animate ceiling lanterns, flickering lamps & Stage 4 clock gears
	for l in _lantern_nodes:
		if l.root:
			l.root.rotation.z = sin(_time * 1.4 + l.phase) * 0.065
		if l.light:
			var flick := 1.0
			if stage_num in [2, 5] and sin(_time * 17.0 + l.phase * 3.1) > 0.93:
				flick = 0.28
			l.light.light_energy = l.base_energy * flick
	for g in _clock_gears:
		if g.main:
			g.main.rotation.y += dt * 0.35
		if g.sub:
			g.sub.rotation.y -= dt * 0.55

	# 5. Animate hiding locker hinged doors & pickup battery spins
	for lk in _locker_nodes:
		var near_hide: bool = player.is_hiding and player.global_position.distance_to(lk.pos2d) <= 32.0
		lk.open_t = move_toward(lk.open_t, 1.0 if near_hide else 0.0, dt * 4.5)
		if lk.door:
			lk.door.rotation.y = lerpf(0.0, -1.25, lk.open_t)
	var active_pickups: Array = stage.pickups()
	for pv in _pickup_nodes.keys():
		var pnode: Node3D = _pickup_nodes[pv]
		if not active_pickups.has(pv):
			pnode.visible = false
		else:
			pnode.visible = true
			pnode.rotation.y += dt * 1.6
			pnode.position.y = 0.16 + sin(_time * 3.2) * 0.04

	# 6. Sync animated 4-frame Sprite3D threats & anomalies
	for t in stage.threats:
		if not is_instance_valid(t):
			continue
		var tid: int = (t as Object).get_instance_id()
		if not _threat_nodes.has(tid):
			continue
		var rec: Dictionary = _threat_nodes[tid]
		var sp: Sprite3D = rec.sprite
		sp.position = Vector3(t.global_position.x * SCALE, 1.24 + sin(_time * 5.0) * 0.04, t.global_position.y * SCALE)
		sp.visible = CameraState.raised
		var chasing: bool = t.is_chasing()
		if chasing and not rec.was_chasing:
			rec.glint_t = 0.45
		rec.was_chasing = chasing
		rec.glint_t = maxf(0.0, rec.glint_t - dt)
		var f_idx: int = 3 if chasing else (int(_time * (6.0 if t.velocity.length() > 10.0 else 2.0)) % 3)
		sp.texture = Assets.get_threat_frame(t.kind, f_idx)
		sp.modulate = Color(1.4, 0.55, 0.55, 1.0) if rec.glint_t > 0.0 else Color(1.0, 1.0, 1.0, 1.0)

	for a in stage.anomalies:
		if not is_instance_valid(a):
			continue
		var aid: int = (a as Object).get_instance_id()
		if not _anomaly_nodes.has(aid):
			continue
		var sp: Sprite3D = _anomaly_nodes[aid].sprite
		sp.visible = CameraState.raised and a.visible
		sp.modulate = Color(0.55, 0.65, 0.60, 0.45) if a.captured else Color(0.95, 1.0, 0.95, 1.0)
