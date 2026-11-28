extends CharacterBody2D
## 2.5D Pseudo-3D billboard player. Walk and run while camcorder lowered, walk only while raised.
## Can hide in a locker/alcove (interact key). Footsteps make noise that threats hear.

const NOISE_INTERVAL := 0.4
const HIDE_RANGE := 28.0

var is_hiding := false
var _noise_timer := 0.0
var _sprite: Sprite2D
var _facing := 1.0


func _ready() -> void:
	add_to_group("player")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	add_child(shape)
	_build_sprite()


func _build_sprite() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = Assets.get_tex("char_player")
	_sprite.offset = Vector2(0, -18)
	add_child(_sprite)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		toggle_hide()


func toggle_hide() -> bool:
	if is_hiding:
		set_hidden(false)
		return true
	var spots := get_tree().get_nodes_in_group("hiding_spot")
	var positions: Array = []
	for s in spots:
		positions.append((s as Node2D).global_position)
	var idx := PhotoRules.nearest_in_frame(global_position, positions, HIDE_RANGE)
	if idx < 0:
		return false
	global_position = positions[idx]
	set_hidden(true)
	return true


func set_hidden(value: bool) -> void:
	is_hiding = value
	visible = not value
	velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if is_hiding:
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var running := Input.is_action_pressed("run")
	velocity = dir * Movement.speed(running, CameraState.raised)
	move_and_slide()
	if dir.x != 0.0:
		_facing = signf(dir.x)
		if _sprite:
			_sprite.scale.x = _facing
	if dir != Vector2.ZERO:
		_noise_timer -= delta
		if _noise_timer <= 0.0:
			_noise_timer = NOISE_INTERVAL
			NoiseBus.make(global_position, NoiseRules.footstep(running, CameraState.raised))
		if _sprite:
			_sprite.offset.y = -18 + sin(Time.get_ticks_msec() * 0.015) * 2.0
	elif _sprite:
		_sprite.offset.y = -18.0
