extends Node
## Integration test on the real scene. Run:
##   godot --headless --path . res://tests/photo_integration.tscn
## Exits with code 1 if any check fails. Needs the autoloads, so it runs as a scene.

var _failures := 0


func _check(name: String, cond: bool) -> void:
	if cond:
		print("  ok   ", name)
	else:
		print("  FAIL ", name)
		_failures += 1


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var player: Node2D = main.get_node("Player")
	var photographer: Node = main.get_node("Player/Photographer")
	var courtyard: Node2D = main.get_node("CourtyardAnomaly")
	var dark: Node2D = main.get_node("DarkRoomAnomaly")

	print("Photo integration")
	_check("anomaly hidden in normal view", not courtyard.visible)
	_check("no photo while lowered", photographer.take_photo() == false)

	CameraState.reset()
	CameraState.set_raised(true)
	_check("anomaly visible while raised", courtyard.visible)

	player.global_position = courtyard.global_position + Vector2(500, 0)
	_check("photo with nothing in frame misses", photographer.take_photo() == false)
	_check("no evidence from a miss", Evidence.count() == 0)

	player.global_position = courtyard.global_position + Vector2(30, 0)
	_check("photo in frame captures", photographer.take_photo() == true)
	_check("evidence collected", Evidence.has_item("crew_photo") and Evidence.count() == 1)
	_check("anomaly marked captured", courtyard.captured)
	_check("same anomaly cannot be captured twice", photographer.take_photo() == false)
	_check("no duplicate evidence", Evidence.count() == 1)

	player.global_position = dark.global_position + Vector2(20, 0)
	_check("second anomaly captures", photographer.take_photo() == true)
	_check("two evidence items", Evidence.count() == 2 and Evidence.has_item("capsule"))

	CameraState.set_raised(false)
	_check("anomaly hidden again when lowered", not courtyard.visible and not dark.visible)

	print("\n%s" % ("all passed" if _failures == 0 else "%d failed" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)
