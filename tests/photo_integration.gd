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

	print("Hiding and threat")
	var threat = main.get_node("Threat")
	var spot: Node2D = main.get_node("HidingSpotA")
	player.global_position = Vector2(300, 300)
	_check("cannot hide far from a spot", player.toggle_hide() == false and not player.is_hiding)
	player.global_position = spot.global_position + Vector2(10, 0)
	_check("hides near a spot", player.toggle_hide() == true and player.is_hiding)
	_check("hidden player is invisible", not player.visible)
	_check("player snaps into the spot", player.global_position == spot.global_position)
	_check("comes out again", player.toggle_hide() == true and not player.is_hiding and player.visible)

	var caught := [0]
	main.player_caught.connect(func() -> void: caught[0] += 1)
	player.global_position = Vector2(200, 200)
	threat.global_position = Vector2(205, 200)
	threat.brain.state = ThreatBrain.State.CHASE
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("being caught emits player_caught", caught[0] >= 1)
	_check("caught respawns at checkpoint", player.global_position == Vector2(240, 160))
	_check("evidence kept after being caught", Evidence.count() == 2)
	_check("threat reset after catch", threat.brain.state == ThreatBrain.State.PATROL)

	var heard := [false]
	NoiseBus.made.connect(func(_o: Vector2, _r: float) -> void: heard[0] = true)
	NoiseBus.make(Vector2.ZERO, 10.0)
	_check("noise autoload emits", heard[0])

	print("Case file UI")
	var cf = main.get_node("CaseFile")
	_check("case file starts closed", not cf.visible)
	_check("case file shows nine rows", cf.row_count() == 9)
	var before: int = Evidence.count()
	Evidence.collect("torn_log")
	await get_tree().process_frame
	_check("case file refreshes on new evidence", Evidence.count() == before + 1 and cf._title.text.begins_with("CASE FILE   %d / 9" % Evidence.count()))
	var ev_input := InputEventAction.new()
	ev_input.action = "case_file"
	ev_input.pressed = true
	Input.parse_input_event(ev_input)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("case_file action opens it", cf.visible)

	print("\n%s" % ("all passed" if _failures == 0 else "%d failed" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)
