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

	print("Noise rules")
	_check("running is loudest", NoiseRules.footstep(true, false) > NoiseRules.footstep(false, false))
	_check("raised camera is quietest", NoiseRules.footstep(true, true) < NoiseRules.footstep(false, false))

	print("Threat brain")
	var b := ThreatBrain.new()
	b.waypoints = [Vector2(0, 0), Vector2(100, 0)] as Array[Vector2]
	var far := Vector2(2000, 2000)
	b.update(0.1, Vector2(0, 0), far, false)
	_check("starts patrolling", b.state == ThreatBrain.State.PATROL)
	_check("heads to waypoint 2 after reaching 1", b.target == Vector2(100, 0))
	b.hear(Vector2(50, 50), 100.0, Vector2(0, 0))
	_check("noise in range starts investigating", b.state == ThreatBrain.State.INVESTIGATE and b.target == Vector2(50, 50))
	var b2 := ThreatBrain.new()
	b2.hear(Vector2(500, 500), 100.0, Vector2(0, 0))
	_check("noise out of range is ignored", b2.state == ThreatBrain.State.PATROL)
	b.update(0.1, Vector2(50, 50), far, false)
	_check("arriving at noise starts search", b.state == ThreatBrain.State.SEARCH)
	b.update(ThreatBrain.SEARCH_TIME + 0.1, Vector2(50, 50), far, false)
	_check("search ends back to patrol", b.state == ThreatBrain.State.PATROL)
	var c := ThreatBrain.new()
	_check("sighting starts chase", not c.update(0.1, Vector2(0, 0), Vector2(100, 0), false) and c.state == ThreatBrain.State.CHASE)
	c.hear(Vector2(0, 0), 999.0, Vector2(0, 0))
	_check("noise does not interrupt chase", c.state == ThreatBrain.State.CHASE)
	_check("catch within range", c.update(0.1, Vector2(0, 0), Vector2(5, 0), false))
	var d := ThreatBrain.new()
	d.update(0.1, Vector2(0, 0), Vector2(100, 0), false)
	d.update(0.1, Vector2(0, 0), Vector2(100, 0), true)
	_check("hiding keeps chase for a moment", d.state == ThreatBrain.State.CHASE)
	d.update(ThreatBrain.LOSE_TIME + 0.1, Vector2(0, 0), Vector2(100, 0), true)
	_check("lost player becomes search", d.state == ThreatBrain.State.SEARCH)
	_check("hidden player not caught from far", not d.update(0.1, Vector2(0, 0), Vector2(100, 0), true))
	_check("searching next to hiding spot finds player", d.update(0.1, Vector2(0, 0), Vector2(10, 0), true))
	var e := ThreatBrain.new()
	_check("hidden player is not seen", not e.update(0.1, Vector2(0, 0), Vector2(20, 0), true) and e.state == ThreatBrain.State.PATROL)
	_check("speeds rise with alert", e.speed() < ThreatBrain.SPEED_INVESTIGATE and ThreatBrain.SPEED_INVESTIGATE < ThreatBrain.SPEED_CHASE)

	print("Case file slots")
	ev.reset()
	var sl: Array = ev.slots()
	_check("nine slots", sl.size() == 9)
	_check("all slots start missing with hints", sl.all(func(s): return not s.found and s.text == ev.KEY_ITEMS[s.id]))
	ev.collect("capsule")
	sl = ev.slots()
	var cap = sl.filter(func(s): return s.id == "capsule")[0]
	_check("found slot shows the item name", cap.found and cap.text == ev.NAMES["capsule"])
	_check("other slots stay missing", sl.filter(func(s): return s.found).size() == 1)
	_check("every key item has a name", ev.NAMES.size() == ev.KEY_ITEMS.size())

	cs.free()
	ev.free()
	print("\n%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
