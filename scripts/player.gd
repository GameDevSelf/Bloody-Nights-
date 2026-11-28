extends CharacterBody2D
## Top-down player. Walk and run while the camcorder is lowered, walk only while raised.

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := Movement.speed(Input.is_action_pressed("run"), CameraState.raised)
	velocity = dir * speed
	move_and_slide()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.85, 0.85, 0.9))
	draw_circle(Vector2(0, -3), 3.0, Color(0.1, 0.1, 0.12))


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	add_child(shape)
	queue_redraw()
