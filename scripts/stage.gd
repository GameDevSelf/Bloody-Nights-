extends Node2D
## Builds and runs one stage from StageData: floors, walls, dark zones, evidence, threats,
## hiding spots, battery pickups, the photo puzzle and the exit.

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
	queue_redraw()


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


func _physics_process(_delta: float) -> void:
	if _finished or player == null:
		return
	for pos in _pickups.duplicate():
		if player.global_position.distance_to(pos) <= PICKUP_RANGE:
			_pickups.erase(pos)
			CameraState.add_battery(PICKUP_AMOUNT)
			CameraState.sound.emit("pickup")
			CameraState.note.emit("BATTERY +%d%%" % int(PICKUP_AMOUNT))
			queue_redraw()
	if (data.exit as Rect2).has_point(player.global_position):
		_finished = true
		exit_reached.emit()


func _draw() -> void:
	for z in data.zones:
		# Textured 2.5D floors based on zone name and environment
		var tex_id := "floor_courtyard"
		var label_str: String = z.label.to_upper()
		if "HALL" in label_str or "EXHIBITION" in label_str:
			tex_id = "floor_hall"
		elif "CAFE" in label_str or "CORRIDOR" in label_str:
			tex_id = "floor_wood"
		elif "TOWER" in label_str or "CELL" in label_str or "TUNNEL" in label_str:
			tex_id = "floor_grime"
		elif "SEALED" in label_str or "FOUNDATION" in label_str:
			tex_id = "floor_tatami"
		var floor_tex: Texture2D = Assets.get_tex(tex_id)
		draw_texture_rect(floor_tex, z.rect, true, z.color.lightened(0.1))
		draw_string(ThemeDB.fallback_font, z.rect.position + Vector2(10, 22), z.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.85, 0.88, 0.90, 0.7))

	# Textured 3D beveled peeling walls
	var wall_tex: Texture2D = Assets.get_tex("wall_brick_bloody")
	for w in data.walls:
		draw_texture_rect(wall_tex, w, true)
		# 3D shadow cast at bottom
		draw_rect(Rect2(w.position.x, w.end.y - 4, w.size.x, 4), Color(0, 0, 0, 0.5))
		# Top bevel rim
		draw_rect(Rect2(w.position.x, w.position.y, w.size.x, 2), Color(0.8, 0.4, 0.4, 0.6))

	draw_rect(data.bounds, Color(0.65, 0.15, 0.15), false, 3.0)
	var e: Rect2 = data.exit
	draw_rect(e, Color(0.7, 0.1, 0.1, 0.35))
	draw_rect(e, Color(0.9, 0.2, 0.2), false, 2.0)
	draw_string(ThemeDB.fallback_font, e.position + Vector2(-4, -6), data.exit_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.6, 0.6))
	for h in data.hints:
		draw_string(ThemeDB.fallback_font, h.pos, h.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.85, 0.85, 0.88, 0.9))

	# Pickups rendered with procedural 2.5D battery sprite
	var bat_tex: Texture2D = Assets.get_tex("prop_battery")
	for pos in _pickups:
		draw_texture(bat_tex, pos - Vector2(12, 12))
