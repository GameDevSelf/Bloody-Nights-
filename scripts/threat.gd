extends CharacterBody2D
## A threat. Exists only in camcorder view. Patrols, hears noise, chases on sight.
## kind: official, worker, voices, night. They differ in speed, sight, hearing and look.

signal caught

@export var patrol: PackedVector2Array = PackedVector2Array()

var kind := "official"
var speed_mult := 1.0
## 0 means use the default sight range.
var sight := 0.0
var hear_mult := 1.0
var brain := ThreatBrain.new()
var _start := Vector2.ZERO
var _was_chasing := false
## A thump when a threat close by spots you. Farther ones do not rattle the camera.
const SPOT_SHAKE_RANGE := 260.0


func _ready() -> void:
	_start = global_position
	for p in patrol:
		brain.waypoints.append(p)
	if sight > 0.0:
		brain.sight_range = sight
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	add_child(shape)
	collision_layer = 0
	collision_mask = 1
	visible = CameraState.raised
	CameraState.raised_changed.connect(_on_raised)
	NoiseBus.made.connect(_on_noise)
	queue_redraw()


func _on_raised(r: bool) -> void:
	visible = r


func _on_noise(origin: Vector2, radius: float) -> void:
	brain.hear(origin, radius * hear_mult, global_position)


func reset() -> void:
	global_position = _start
	velocity = Vector2.ZERO
	_was_chasing = false
	brain.reset()


func is_chasing() -> bool:
	return brain.state == ThreatBrain.State.CHASE


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	brain.sight_scale = ProximityRules.sight_scale(CameraState.raised)
	var hidden: bool = player.get("is_hiding")
	if brain.update(delta, global_position, player.global_position, hidden):
		caught.emit()
		return
	var chasing := is_chasing()
	if chasing and not _was_chasing and global_position.distance_to(player.global_position) <= SPOT_SHAKE_RANGE:
		CameraState.impact.emit(0.45)
	_was_chasing = chasing
	var to_target := brain.target - global_position
	var spd := brain.speed() * speed_mult
	if spd > 0.0 and to_target.length() > ThreatBrain.ARRIVE_RANGE:
		velocity = to_target.normalized() * spd
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func _draw() -> void:
	match kind:
		"worker":
			# Hunched, dusty, a head too large.
			draw_rect(Rect2(-9, -12, 18, 26), Color(0.55, 0.4, 0.25, 0.9))
			draw_circle(Vector2(0, -17), 8.0, Color(0.7, 0.55, 0.4, 0.9))
		"voices":
			# Barely there: three pale rings.
			for r in [6.0, 11.0, 16.0]:
				draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(0.7, 0.8, 0.9, 0.35), 1.5)
		"night":
			# Tall, dark, with a lantern glow.
			draw_rect(Rect2(-7, -20, 14, 40), Color(0.25, 0.1, 0.35, 0.95))
			draw_circle(Vector2(0, -24), 7.0, Color(0.35, 0.15, 0.45, 0.95))
			draw_circle(Vector2(10, 4), 4.0, Color(0.95, 0.8, 0.3, 0.9))
		_:
			draw_rect(Rect2(-8, -16, 16, 32), Color(0.7, 0.05, 0.05, 0.9))
			draw_circle(Vector2(0, -20), 7.0, Color(0.85, 0.1, 0.1, 0.9))
