extends CharacterBody2D
## A 2.5D pseudo-3D billboard threat. Exists only in camcorder view.
## Patrols, hears noise, chases on sight.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")
const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

signal caught

@export var patrol: PackedVector2Array = PackedVector2Array()

var kind := "official"
var speed_mult := 1.0
var sight := 0.0
var hear_mult := 1.0
var brain := ThreatBrain.new()
var _start := Vector2.ZERO
var _was_chasing := false
var _sprite: Sprite2D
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
	_build_sprite()
	visible = CameraState.raised
	CameraState.raised_changed.connect(_on_raised)
	NoiseBus.made.connect(_on_noise)


func _build_sprite() -> void:
	_sprite = Sprite2D.new()
	var tex_id := "char_official"
	match kind:
		"worker": tex_id = "char_worker"
		"voices": tex_id = "char_voices"
		"night": tex_id = "char_night"
		_: tex_id = "char_official"
	_sprite.texture = Assets.get_tex(tex_id)
	_sprite.offset = Vector2(0, -20)
	add_child(_sprite)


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
	brain.sight_scale = ProximityRulesRef.sight_scale(CameraState.raised) * float(ConfigMgrRef.difficulty_mult().get("sight", 1.0))
	var hidden: bool = player.get("is_hiding")
	if brain.update(delta, global_position, player.global_position, hidden):
		caught.emit()
		return
	var chasing := is_chasing()
	if chasing and not _was_chasing and global_position.distance_to(player.global_position) <= SPOT_SHAKE_RANGE:
		CameraState.impact.emit(0.45)
		CameraState.sound.emit("stinger")
	_was_chasing = chasing
	var to_target := brain.target - global_position
	var spd := brain.speed() * speed_mult
	if spd > 0.0 and to_target.length() > ThreatBrain.ARRIVE_RANGE:
		velocity = to_target.normalized() * spd
		if _sprite and velocity.x != 0.0:
			_sprite.scale.x = signf(velocity.x)
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if _sprite:
		# Spectral bob / float
		_sprite.offset.y = -20 + sin(Time.get_ticks_msec() * 0.008) * (3.0 if kind == "voices" else 1.5)
