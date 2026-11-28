extends Node2D
## Stage 1 test scene: a lit courtyard with one threat and hiding spots, and one pitch-black room.
## Getting caught is a checkpoint: back to the start, the threat resets, evidence is kept.
## T collects the next missing evidence item (test only).

signal player_caught

@onready var _player: Node2D = $Player
@onready var _threat = $Threat
@onready var _checkpoint: Vector2 = _player.global_position


func _ready() -> void:
	_threat.caught.connect(_on_caught)


func _on_caught() -> void:
	_player.global_position = _checkpoint
	_player.set_hidden(false)
	_threat.reset()
	player_caught.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		var missing := Evidence.missing_ids()
		if missing.size() > 0:
			Evidence.collect(missing[0])
