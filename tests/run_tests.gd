extends SceneTree
## Headless test runner. Run: godot --headless --path . --script res://tests/run_tests.gd
## Exits with code 1 if any check fails.

var _failures := 0
var _checks := 0


func _check(name: String, cond: bool) -> void:
	_checks += 1
	if cond:
		print("  ok   ", name)
	else:
		print("  FAIL ", name)
		_failures += 1


func _init() -> void:
	var cs: Node = load("res://scripts/camera_state.gd").new()
	var ev: Node = load("res://scripts/evidence.gd").new()

	print("Evidence")
	_check("nine key items", ev.total() == 9)
	_check("starts empty", ev.count() == 0 and not ev.is_complete())
	_check("collect new item", ev.collect("crew_photo") == true)
	_check("repeat ignored", ev.collect("crew_photo") == false and ev.count() == 1)
	_check("unknown id ignored", ev.collect("nope") == false and ev.count() == 1)
	_check("hint per missing item", ev.missing_hints().size() == 8)
	for id in ev.missing_ids():
		ev.collect(id)
	_check("complete at nine", ev.is_complete() and ev.missing_hints().is_empty())
	ev.reset()
	_check("reset clears", ev.count() == 0)

	print("Camera state")
	_check("starts lowered, full battery", not cs.raised and cs.battery == cs.BATTERY_MAX)
	cs.set_raised(true)
	_check("raise works", cs.raised)
	cs._process(10.0)
	_check("battery drains while raised", is_equal_approx(cs.battery, cs.BATTERY_MAX - 10.0 * cs.DRAIN_PER_SEC))
	cs.set_raised(false)
	var before: float = cs.battery
	cs._process(10.0)
	_check("no drain while lowered", cs.battery == before)
	cs.battery = 0.0
	cs.set_raised(true)
	_check("cannot raise with empty battery", not cs.raised)
	cs.battery = 1.0
	cs.set_raised(true)
	cs._process(5.0)
	_check("forced down at zero", not cs.raised and cs.battery == 0.0)
	cs.reset(40.0)
	_check("reset sets fixed battery", cs.battery == 40.0 and not cs.raised)
	cs.add_battery(1000.0)
	_check("battery clamped to max", cs.battery == cs.BATTERY_MAX)

	print("Player speed")
	_check("walk when not running", Movement.speed(false, false) == Movement.WALK_SPEED)
	_check("run when lowered", Movement.speed(true, false) == Movement.RUN_SPEED)
	_check("no run while raised", Movement.speed(true, true) == Movement.WALK_SPEED)

	print("Photo rules")
	var origin := Vector2(100, 100)
	_check("in frame inside radius", PhotoRules.in_frame(Vector2(150, 100), origin))
	_check("out of frame beyond radius", not PhotoRules.in_frame(Vector2(100 + PhotoRules.FRAME_RADIUS + 1.0, 100), origin))
	_check("edge counts as in frame", PhotoRules.in_frame(Vector2(100 + PhotoRules.FRAME_RADIUS, 100), origin))
	_check("none in frame returns -1", PhotoRules.nearest_in_frame(origin, [Vector2(900, 900)]) == -1)
	_check("empty list returns -1", PhotoRules.nearest_in_frame(origin, []) == -1)
	_check("picks the nearest", PhotoRules.nearest_in_frame(origin, [Vector2(200, 100), Vector2(130, 100), Vector2(160, 100)]) == 1)
	_check("skips far, picks near", PhotoRules.nearest_in_frame(origin, [Vector2(900, 900), Vector2(150, 100)]) == 1)

	cs.free()
	ev.free()
	print("\n%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
