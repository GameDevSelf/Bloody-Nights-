extends Node2D
## Builds and runs one stage from StageData: floors, walls, dark zones, evidence, threats,
## hiding spots, battery pickups, the photo puzzle and the exit.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")
const ColdRulesRef = preload("res://scripts/cold_rules.gd")

signal exit_reached
signal caught

const PICKUP_AMOUNT := 35.0
const PICKUP_RANGE := 16.0

var data: Dictionary
var player: Node2D
var threats: Array = []
var anomalies: Array = []
var puzzle_progress := 0
var puzzle_done := false
var _pickups: Array = []
var _finished := false
var _exit_warned := false
var _cold_rect: ColorRect
var _frost: TextureRect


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


## A cool blue tint over the whole screen, below the camcorder layer. Its alpha follows the cold spots.
func _build_cold_layer() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	_cold_rect = ColorRect.new()
	_cold_rect.color = Color(0.45, 0.7, 1.0, 0.0)
	_cold_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cold_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_cold_rect)
	_frost = TextureRect.new()
	_frost.texture = Assets.get_tex("overlay_sh_frost")
	_frost.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frost.stretch_mode = TextureRect.STRETCH_SCALE
	_frost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frost.modulate.a = 0.0
	layer.add_child(_frost)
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
		Sfx.play_chime(3)
		Evidence.collect(data.puzzle.reward)
		CameraState.note.emit("THE PHOTOGRAPHS ALIGN. A SEALED CAPSULE APPEARS IN THE FRAME.\nEVIDENCE: %s" % Evidence.NAMES[data.puzzle.reward])
	elif r.reset:
		CameraState.sound.emit("static")
		CameraState.note.emit("WRONG ORDER. THE PHOTOGRAPHS FADE. START AGAIN.")
	else:
		Sfx.play_chime(puzzle_progress - 1)
		CameraState.note.emit("PHOTOGRAPH RECORDED (%d / %d)" % [puzzle_progress, order.size()])


func _physics_process(delta: float) -> void:
	if _finished or player == null:
		return
	var spots: Array = []
	for t in threats:
		spots.append(t.global_position)
	CameraState.proximity = ProximityRulesRef.value(ProximityRulesRef.nearest(player.global_position, spots))
	var cold: float = ColdRulesRef.strongest(player.global_position, data.get("cold", []))
	CameraState.cold_level = cold
	_cold_rect.color.a = ColdRulesRef.tint_alpha(cold)
	_frost.modulate.a = cold

	for pos in _pickups.duplicate():
		if player.global_position.distance_to(pos) <= PICKUP_RANGE:
			_pickups.erase(pos)
			CameraState.add_battery(PICKUP_AMOUNT)
			CameraState.sound.emit("pickup")
			CameraState.note.emit("BATTERY +%d%%" % int(PICKUP_AMOUNT))
	var exit_rect: Rect2 = data.exit
	if not _exit_warned and player.global_position.distance_to(exit_rect.get_center()) <= 95.0:
		var missing_here := 0
		for a in anomalies:
			if is_instance_valid(a) and a.evidence_id != "" and not Evidence.has_item(a.evidence_id):
				missing_here += 1
		if data.has("puzzle") and not puzzle_done:
			missing_here += 1
		if missing_here > 0:
			_exit_warned = true
			CameraState.note.emit("NOTICE: %d UNDOCUMENTED EVIDENCE ITEM(S) REMAIN IN THIS WING." % missing_here)
	if exit_rect.has_point(player.global_position):
		_finished = true
		exit_reached.emit()


## Darkness at a world position: 0 lit, 1 faintly dark, 2 pitch black.
func dark_level_at(pos: Vector2) -> int:
	return StageData.dark_level_in_zones(pos, data.zones)


func pickups() -> Array:
	return _pickups


func hiding_spots() -> Array:
	return get_tree().get_nodes_in_group("hiding_spot")
