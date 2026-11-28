extends CharacterBody2D
## The Official. Exists only in camcorder view. Patrols, hears noise, chases on sight.

signal caught

@export var patrol: PackedVector2Array = PackedVector2Array()

var brain := ThreatBrain.new()
var _start := Vector2.ZERO


func _ready() -> void:
	_start = global_position
	for p in patrol:
		brain.waypoints.append(p)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	add_child(shape)
	collision_layer = 0
	collision_mask = 1
	visible = CameraState.raised
	CameraState.raised_changed.connect(func(r: bool) -> void: visible = r)
	NoiseBus.made.connect(func(origin: Vector2, radius: float) -> void:
		brain.hear(origin, radius, global_position))
	queue_redraw()


func reset() -> void:
	global_position = _start
	velocity = Vector2.ZERO
	brain.reset()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var hidden: bool = player.get("is_hiding")
	if brain.update(delta, global_position, player.global_position, hidden):
		caught.emit()
		return
	var to_target := brain.target - global_position
	var spd := brain.speed()
	if spd > 0.0 and to_target.length() > ThreatBrain.ARRIVE_RANGE:
		velocity = to_target.normalized() * spd
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func _draw() -> void:
	draw_rect(Rect2(-8, -16, 16, 32), Color(0.7, 0.05, 0.05, 0.9))
	draw_circle(Vector2(0, -20), 7.0, Color(0.85, 0.1, 0.1, 0.9))
