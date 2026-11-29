extends Node2D
## Builds and runs one stage from StageData: floors, walls, dark zones, evidence, threats,
## hiding spots, battery pickups, the photo puzzle and the exit.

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
	CameraState.proximity = ProximityRules.value(ProximityRules.nearest(player.global_position, spots))
	_cold_rect.color.a = ColdRules.tint_alpha(ColdRules.strongest(player.global_position, data.get("cold", [])))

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
