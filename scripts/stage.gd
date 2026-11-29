extends Node2D
## Builds and runs one stage from StageData: floors, walls, dark zones, evidence, threats,
## hiding spots, battery pickups, the photo puzzle and the exit.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")
const ColdRulesRef = preload("res://scripts/cold_rules.gd")

signal exit_reached
signal caught

const PICKUP_AMOUNT := 35.0
const PICKUP_RANGE := 16.0

# First-person 3D perspective constants
const CAM_H := 1.6
const HALF_W := 1.4
const CEIL := 3.0
const NEAR := 0.2
const VIEW := 15
const HALL_Z := 28.0

var data: Dictionary
var player: Node2D
var threats: Array = []
var anomalies: Array = []
var puzzle_progress := 0
var puzzle_done := false
var _pickups: Array = []
var _finished := false
var _cold_rect: ColorRect

# First-person view nodes and textures
var _view_layer: CanvasLayer
var _view: Control
var _bob := 0.0
var _clock := 0.0
var _trauma := 0.0
var _vignette: GradientTexture2D
var _portraits: Array = []
var _tex_wall: Texture2D
var _tex_floor: Texture2D
var _tex_armour: Texture2D
var _tex_vase: Texture2D
var _tex_palace_end: Texture2D
var _props: Array = []


func setup(d: Dictionary, p: Node2D) -> void:
	data = d
	player = p
	z_index = -10
	_build_walls()
	for z in d.zones:
		_build_zone(z)
	for a in d.anomalies:
		_build_anomaly(a)
	for pos in d.hiding:
		var h := Node2D.new()
		h.set_script(load("res://scripts/hiding_spot.gd"))
		h.position = pos
		add_child(h)
	_pickups = d.pickups.duplicate()
	for t in d.threats:
		_build_threat(t)
	if d.has("puzzle"):
		puzzle_done = Evidence.has_item(d.puzzle.reward)
	_build_cold_layer()
	_setup_first_person_view()


func _setup_first_person_view() -> void:
	_view_layer = CanvasLayer.new()
	_view_layer.layer = 1
	add_child(_view_layer)

	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_first_person_view)
	_view_layer.add_child(_view)

	for path in ["res://assets/portrait_king_s.png", "res://assets/portrait_queen_s.png"]:
		_portraits.append(load(path))
	_tex_wall = load("res://assets/3d/wall_brick.png")
	_tex_floor = load("res://assets/3d/floor_marble.png")
	_tex_armour = load("res://assets/armour_s_trans.png")
	_tex_vase = load("res://assets/vase_s_trans.png")
	_tex_palace_end = load("res://assets/palace_hall.png")

	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.35, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.92)])
	_vignette = GradientTexture2D.new()
	_vignette.gradient = g
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(0.5, 0.5)
	_vignette.fill_to = Vector2(1.0, 0.5)
	_vignette.width = 256
	_vignette.height = 256

	# Props along this stage's palace hall
	_props = [
		{"kind": "armour", "side": -1.0, "z": 6.0, "trig": 4.5, "fired": false, "broke": -1.0},
		{"kind": "vase", "side": 1.0, "z": 10.0, "trig": 5.0, "fired": false, "broke": -1.0},
		{"kind": "lantern", "side": -1.0, "z": 13.5, "trig": 4.0, "fired": false, "broke": -1.0},
		{"kind": "armour", "side": 1.0, "z": 18.0, "trig": 5.0, "fired": false, "broke": -1.0},
		{"kind": "vase", "side": -1.0, "z": 22.0, "trig": 5.0, "fired": false, "broke": -1.0},
		{"kind": "lantern", "side": 1.0, "z": 25.5, "trig": 3.0, "fired": false, "broke": -1.0},
	]


## A cool blue tint over the whole screen, below the camcorder layer. Its alpha follows the cold spots.
func _build_cold_layer() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	_cold_rect = ColorRect.new()
	_cold_rect.color = Color(0.45, 0.7, 1.0, 0.0)
	_cold_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cold_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_cold_rect)
	add_child(layer)


func reset_threats() -> void:
	for t in threats:
		t.reset()


func any_chasing() -> bool:
	for t in threats:
		if t.is_chasing():
			return true
	return false


func _build_walls() -> void:
	var b: Rect2 = data.bounds
	var rects: Array = [
		Rect2(b.position.x, b.position.y - 16, b.size.x, 16), Rect2(b.position.x, b.end.y, b.size.x, 16),
		Rect2(b.position.x - 16, b.position.y, 16, b.size.y), Rect2(b.end.x, b.position.y, 16, b.size.y),
	]
	rects.append_array(data.walls)
	var body := StaticBody2D.new()
	add_child(body)
	for r in rects:
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = r.size
		cs.shape = rs
		cs.position = r.position + r.size / 2.0
		body.add_child(cs)


func _build_zone(z: Dictionary) -> void:
	if z.level <= 0:
		return
	var zr := ColorRect.new()
	zr.position = z.rect.position
	zr.size = z.rect.size
	zr.color = Color.WHITE
	zr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/dark_zone.gdshader")
	m.set_shader_parameter("reveal_radius", 44.0)
	zr.material = m
	zr.set_script(load("res://scripts/dark_zone.gd"))
	zr.set("level", z.level - 1)
	zr.set("player_node", player)
	# Above the player and everything else in the world, below the camcorder layer.
	zr.z_as_relative = false
	zr.z_index = 5
	add_child(zr)


func _build_anomaly(d: Dictionary) -> void:
	var a := Node2D.new()
	a.set_script(load("res://scripts/anomaly.gd"))
	a.position = d.pos
	a.configure(d)
	if d.kind == "frame":
		a.picked.connect(_on_pick)
	add_child(a)
	anomalies.append(a)


func _build_threat(d: Dictionary) -> void:
	var t := CharacterBody2D.new()
	t.set_script(load("res://scripts/threat.gd"))
	t.position = d.pos
	t.kind = d.kind
	t.speed_mult = d.speed
	t.sight = d.sight
	t.hear_mult = d.hear
	t.patrol = PackedVector2Array(d.patrol)
	t.caught.connect(func() -> void: caught.emit())
	add_child(t)
	threats.append(t)


func _on_pick(index: int) -> void:
	if puzzle_done:
		CameraState.note.emit("ALREADY RECORDED.")
		return
	var order: Array = data.puzzle.order
	var r := PuzzleRules.submit(order, puzzle_progress, index)
	puzzle_progress = r.progress
	if r.solved:
		puzzle_done = true
		Evidence.collect(data.puzzle.reward)
		CameraState.note.emit("THE PHOTOGRAPHS ALIGN. A SEALED CAPSULE APPEARS IN THE FRAME.\nEVIDENCE: %s" % Evidence.NAMES[data.puzzle.reward])
	elif r.reset:
		CameraState.note.emit("WRONG ORDER. THE PHOTOGRAPHS FADE. START AGAIN.")
	else:
		CameraState.note.emit("PHOTOGRAPH RECORDED (%d / %d)" % [puzzle_progress, order.size()])


func _physics_process(delta: float) -> void:
	if _finished or player == null:
		return
	_clock += delta
	var spots: Array = []
	for t in threats:
		spots.append(t.global_position)
	CameraState.proximity = ProximityRulesRef.value(ProximityRulesRef.nearest(player.global_position, spots))
	_cold_rect.color.a = ColdRulesRef.tint_alpha(ColdRulesRef.strongest(player.global_position, data.get("cold", [])))

	# First-person camera bob and prop scare triggers
	var speed: float = (player.get("velocity") as Vector2).length() if player.get("velocity") != null else 0.0
	if speed > 10.0:
		_bob += delta * 6.5
	if _view:
		_view.queue_redraw()

	for pos in _pickups.duplicate():
		if player.global_position.distance_to(pos) <= PICKUP_RANGE:
			_pickups.erase(pos)
			CameraState.add_battery(PICKUP_AMOUNT)
			CameraState.sound.emit("pickup")
			CameraState.note.emit("BATTERY +%d%%" % int(PICKUP_AMOUNT))
	if (data.exit as Rect2).has_point(player.global_position):
		_finished = true
		exit_reached.emit()


func _draw() -> void:
	# 2D top-down view is disabled: the stage renders exclusively in first-person 3D
	pass


# ---------------- First-Person 3D Palace Renderer ----------------

func _shade(c: Color, d: float, extra: float = 1.0) -> Color:
	var fog := clampf(d / float(VIEW), 0.0, 1.0)
	var b := extra * (1.0 - 0.85 * fog)
	return Color(c.r * b, c.g * b, c.b * b, c.a)


func _draw_first_person_view() -> void:
	if _view == null or player == null:
		return
	var sz := _view.size
	if sz.x <= 0 or sz.y <= 0:
		return
	var f := sz.y * 0.9

	# Map player position inside the stage bounds to forward corridor distance z and horizontal px
	var b: Rect2 = data.bounds
	var rel_x := clampf((player.global_position.x - b.position.x) / maxf(b.size.x, 1.0), 0.0, 1.0)
	var rel_y := clampf((player.global_position.y - b.position.y) / maxf(b.size.y, 1.0), 0.0, 1.0)
	var z := rel_x * HALL_Z
	var px := (rel_y - 0.5) * 1.5

	var cx := sz.x * 0.5
	var hy := sz.y * 0.52 + sin(_bob * 4.0) * sz.y * 0.005

	var pj := func(X: float, Y: float, d: float) -> Vector2:
		var dd := maxf(d, 0.1)
		return Vector2(cx + (X - px) * f / dd, hy + (CAM_H - Y) * f / dd)

	# 1. Pitch black backdrop
	_view.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.015, 0.02, 0.025))

	# 2. Render 3D Hallway (Floor, Ceiling, Peeling Plaster & Red Brick Walls, Royal Portraits)
	var k0 := int(floor(z))
	var kmax := mini(k0 + VIEW, int(HALL_Z) + 2)
	for k in range(kmax, k0 - 1, -1):
		var d0 := float(k) - z
		var d1 := float(k + 1) - z
		if d1 <= NEAR:
			continue
		d0 = maxf(d0, NEAR)
		var dm := (d0 + d1) / 2.0
		var e := 1.0

		# Photorealistic blood-splattered marble floor
		var floor_poly := PackedVector2Array([
			pj.call(-HALF_W, 0, d0), pj.call(HALF_W, 0, d0),
			pj.call(HALF_W, 0, d1), pj.call(-HALF_W, 0, d1)
		])
		var floor_uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		var floor_col := _shade(Color(1.0, 1.0, 1.0), dm, e)
		if _tex_floor:
			_view.draw_polygon(floor_poly, PackedColorArray([floor_col, floor_col, floor_col, floor_col]), floor_uvs, _tex_floor)
		else:
			_view.draw_colored_polygon(floor_poly, _shade(Color(0.3, 0.3, 0.32), dm, e))

		# Vaulted ceiling
		_view.draw_colored_polygon(PackedVector2Array([
			pj.call(-HALF_W, CEIL, d0), pj.call(HALF_W, CEIL, d0),
			pj.call(HALF_W, CEIL, d1), pj.call(-HALF_W, CEIL, d1)
		]), _shade(Color(0.08, 0.05, 0.04), dm, e))

		# Peeling White Plaster & Red-Brick Palace Walls
		for side in [-1.0, 1.0]:
			var X: float = side * HALF_W
			var wall_poly := PackedVector2Array([
				pj.call(X, 0, d0), pj.call(X, CEIL, d0),
				pj.call(X, CEIL, d1), pj.call(X, 0, d1)
			])
			var wall_uvs := PackedVector2Array([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)])
			var wall_col := _shade(Color(1.0, 1.0, 1.0), dm, e)
			if _tex_wall:
				_view.draw_polygon(wall_poly, PackedColorArray([wall_col, wall_col, wall_col, wall_col]), wall_uvs, _tex_wall)

		# Wooden posts and arch framing
		var bc := _shade(Color(0.12, 0.08, 0.05), dm, e)
		_view.draw_line(pj.call(-HALF_W, 0, d0), pj.call(-HALF_W, CEIL, d0), bc, 3.0)
		_view.draw_line(pj.call(HALF_W, 0, d0), pj.call(HALF_W, CEIL, d0), bc, 3.0)
		_view.draw_line(pj.call(-HALF_W, CEIL, d0), pj.call(HALF_W, CEIL, d0), bc, 3.0)

		# Side Wall Royal Portraits of Kings and Queens
		if k % 2 == 1 and not _portraits.is_empty():
			var side := -1.0 if (k / 2) % 2 == 0 else 1.0
			_draw_stage_portrait(pj, k, side, d0, d1, dm, e)

	# 3. Horror props along hall (Armour, Vases, Ghost figures)
	for p in _props:
		var d: float = p.z - z
		if d < NEAR or d > VIEW:
			continue
		var a := clampf(1.0 - (d - 1.0) / p.trig, 0.0, 1.0)
		if a >= 1.0 and not p.fired:
			p.fired = true
			if p.kind == "armour":
				CameraState.impact.emit(0.2)
				CameraState.sound.emit("creak")
			elif p.kind == "vase":
				p.broke = _clock
				CameraState.impact.emit(0.35)
				CameraState.sound.emit("glass")
		if p.kind == "armour" and _tex_armour:
			_draw_stage_armour(pj, f, p.side * 0.9, d, a)
		elif p.kind == "vase" and _tex_vase:
			_draw_stage_vase(pj, f, p, d, a)

	# 4. Far end wall (Grand Clock Tower / Exit Door)
	var end_d := HALL_Z - z
	if end_d >= NEAR and end_d <= VIEW + 2 and _tex_palace_end:
		var end_pts := PackedVector2Array([
			pj.call(-HALF_W, CEIL, end_d), pj.call(HALF_W, CEIL, end_d),
			pj.call(HALF_W, 0, end_d), pj.call(-HALF_W, 0, end_d)
		])
		var end_uvs := PackedVector2Array([Vector2(0.2, 0.1), Vector2(0.8, 0.1), Vector2(0.8, 0.9), Vector2(0.2, 0.9)])
		_view.draw_polygon(end_pts, PackedColorArray([Color(0.8, 0.8, 0.85), Color(0.8, 0.8, 0.85), Color(0.8, 0.8, 0.85), Color(0.8, 0.8, 0.85)]), end_uvs, _tex_palace_end)

	# 5. Flashlight / Silent Hill Vignette
	if _vignette:
		_view.draw_texture_rect(_vignette, Rect2(Vector2.ZERO, sz), false)


func _draw_stage_portrait(pj: Callable, k: int, side: float, d0: float, d1: float, dm: float, e: float) -> void:
	var tex: Texture2D = _portraits[(k / 2) % 2]
	var X: float = side * (HALF_W - 0.01)
	var a := d0 + 0.12
	var b := d1 - 0.12
	if b - a < 0.05:
		return
	var y0 := 0.85
	var y1 := 2.15
	var quad := func(ya: float, yb: float, da: float, db: float) -> PackedVector2Array:
		return PackedVector2Array([pj.call(X, yb, da), pj.call(X, yb, db), pj.call(X, ya, db), pj.call(X, ya, da)])

	# Ornate Dark Wood Frame
	_view.draw_colored_polygon(quad.call(y0 - 0.06, y1 + 0.06, a - 0.05, b + 0.05), _shade(Color(0.25, 0.15, 0.08), dm, e))

	# Canvas with King / Queen portrait
	var u0 := 0.0 if side < 0.0 else 1.0
	var u1 := 1.0 - u0
	var uvs := PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)])
	var pts: PackedVector2Array = quad.call(y0, y1, a, b)
	var col := _shade(Color(1.1, 1.0, 0.95), dm, e)
	_view.draw_polygon(pts, PackedColorArray([col, col, col, col]), uvs, tex)

	# Blood dripping down the wall from the frame bottom
	var drip := _shade(Color(0.5, 0.02, 0.02), dm, e)
	for i in 3:
		var dd := lerpf(a, b, 0.2 + 0.3 * i)
		_view.draw_line(pj.call(X, y0 - 0.06, dd), pj.call(X, y0 - 0.06 - 0.3 - 0.15 * float(i % 2), dd), drip, 3.0)

	# Glowing red eyes waking as player approaches
	var near := clampf(1.0 - absf(dm) / 5.0, 0.0, 1.0)
	if near > 0.2 and dm > 0.4:
		var eye := Color(1.0, 0.1, 0.05, near * (0.6 + 0.4 * sin(_clock * 6.0 + float(k))))
		var mid := (a + b) * 0.5
		var r := maxf(_view.size.y * 0.9 / maxf(dm, 0.1) * 0.012, 1.5)
		_view.draw_circle(pj.call(X, 1.62, mid - 0.11), r, eye)
		_view.draw_circle(pj.call(X, 1.62, mid + 0.11), r, eye)


func _draw_stage_armour(pj: Callable, f: float, xx: float, d: float, a: float) -> void:
	var w := 0.95
	var h := 2.05
	var pts := PackedVector2Array([
		pj.call(xx - w / 2.0, h, d), pj.call(xx + w / 2.0, h, d),
		pj.call(xx + w / 2.0, 0.0, d), pj.call(xx - w / 2.0, 0.0, d)
	])
	var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	var col := _shade(Color(1.05, 1.0, 0.95), d, 1.0)
	_view.draw_polygon(pts, PackedColorArray([col, col, col, col]), uvs, _tex_armour)

	# Glowing red eyes in the helmet
	var eye_col := Color(1.0, 0.1, 0.05, clampf(0.4 + a * 0.6, 0.0, 1.0))
	var eye_r := maxf(f / d * 0.024, 2.0)
	_view.draw_circle(pj.call(xx - 0.055, 1.72, d), eye_r, eye_col)
	_view.draw_circle(pj.call(xx + 0.055, 1.72, d), eye_r, eye_col)


func _draw_stage_vase(pj: Callable, f: float, p: Dictionary, d: float, a: float) -> void:
	var xx: float = p.side * 0.9
	if p.broke >= 0.0:
		var age: float = _clock - p.broke
		for i in 6:
			var ang := float(i) * 1.0
			var X := xx + cos(ang) * minf(age * 1.2, 0.5)
			var dd := d + sin(ang) * minf(age * 0.8, 0.4)
			var q: Vector2 = pj.call(X, 0.03, dd)
			var s := f / maxf(dd, 0.1) * 0.05
			_view.draw_colored_polygon(PackedVector2Array([q, q + Vector2(s, -s * 0.6), q + Vector2(s * 0.3, s * 0.4)]), _shade(Color(0.75, 0.8, 0.88), dd))
		return

	if a > 0.0 and a < 1.0:
		xx += sin(_clock * 22.0) * 0.025
	var vw := 0.65
	var vh := 1.2
	var pts := PackedVector2Array([
		pj.call(xx - vw / 2.0, vh, d), pj.call(xx + vw / 2.0, vh, d),
		pj.call(xx + vw / 2.0, 0.0, d), pj.call(xx - vw / 2.0, 0.0, d)
	])
	var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	var vcol := _shade(Color(1.0, 1.0, 1.0), d, 1.0)
	_view.draw_polygon(pts, PackedColorArray([vcol, vcol, vcol, vcol]), uvs, _tex_vase)
