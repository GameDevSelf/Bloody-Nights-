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
	_check("smooth acceleration advances toward target", Movement.smooth_velocity(Vector2.ZERO, Vector2(100, 0), 0.1).x > 0.0)
	_check("smooth friction settles to zero", Movement.smooth_velocity(Vector2(50, 0), Vector2.ZERO, 0.1).x < 50.0)
	var forward_facing := Movement.view_relative_dir(Vector2(0, -1), 0.0)
	_check("view relative forward at angle 0 moves positive X", is_equal_approx(forward_facing.x, 1.0) and is_equal_approx(forward_facing.y, 0.0))
	var forward_facing_90 := Movement.view_relative_dir(Vector2(0, -1), PI * 0.5)
	_check("view relative forward at angle PI/2 moves positive Y", is_equal_approx(forward_facing_90.y, 1.0) and absf(forward_facing_90.x) < 0.001)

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

	print("Endings")
	_check("caught in finale is Sealed", EndingRules.decide(true, true) == EndingRules.Ending.SEALED)
	_check("caught beats missing evidence", EndingRules.decide(true, false) == EndingRules.Ending.SEALED)
	_check("complete evidence breaks the cycle", EndingRules.decide(false, true) == EndingRules.Ending.BREAK_THE_CYCLE)
	_check("missing evidence is the official record", EndingRules.decide(false, false) == EndingRules.Ending.OFFICIAL_RECORD)
	_check("every ending has title and body", [0, 1, 2].all(func(i): return EndingRules.text(i).title != "" and EndingRules.text(i).body != ""))
	_check("retry battery is positive and not full", EndingRules.RETRY_BATTERY > 0.0 and EndingRules.RETRY_BATTERY < 100.0)

	print("Puzzle rules")
	var order := [2, 0, 1]
	var r := PuzzleRules.submit(order, 0, 2)
	_check("right first pick progresses", r.progress == 1 and not r.solved and not r.reset)
	r = PuzzleRules.submit(order, 1, 0)
	r = PuzzleRules.submit(order, r.progress, 1)
	_check("full order solves", r.solved and r.progress == 3)
	r = PuzzleRules.submit(order, 1, 1)
	_check("wrong pick resets", r.reset and r.progress == 0 and not r.solved)
	r = PuzzleRules.submit(order, 2, 2)
	_check("wrong pick that is the first frame restarts at one", r.reset and r.progress == 1)

	print("Stage data")
	var all_ids := {}
	for n in range(1, StageData.COUNT + 1):
		var sd := StageData.get_stage(n)
		_check("stage %d has data" % n, sd.has("bounds") and sd.has("exit") and sd.has("start"))
		var bnd: Rect2 = sd.bounds
		_check("stage %d start inside bounds and not in a wall" % n, bnd.has_point(sd.start) and sd.walls.all(func(w): return not w.grow(10).has_point(sd.start)))
		_check("stage %d exit inside bounds" % n, bnd.encloses(sd.exit))
		var inside := true
		for a in sd.anomalies:
			inside = inside and bnd.has_point(a.pos) and sd.walls.all(func(w): return not w.has_point(a.pos))
		for h in sd.hiding:
			inside = inside and bnd.has_point(h) and sd.walls.all(func(w): return not w.has_point(h))
		for p in sd.pickups:
			inside = inside and bnd.has_point(p) and sd.walls.all(func(w): return not w.has_point(p))
		_check("stage %d placements inside bounds and clear of walls" % n, inside)
		for id in StageData.evidence_ids(n):
			_check("evidence id %s is a real key item" % id, ev.KEY_ITEMS.has(id))
			_check("evidence id %s appears once" % id, not all_ids.has(id))
			all_ids[id] = n
	print("Reachability")
	for n in range(1, StageData.COUNT + 1):
		var rd := StageData.get_stage(n)
		var reach := Reach.reachable(rd)
		_check("stage %d exit reachable" % n, Reach.can_reach(reach, (rd.exit as Rect2).get_center()))
		var all_ok := true
		for a in rd.anomalies:
			all_ok = all_ok and Reach.can_reach(reach, a.pos)
		for h in rd.hiding:
			all_ok = all_ok and Reach.can_reach(reach, h)
		for p in rd.pickups:
			all_ok = all_ok and Reach.can_reach(reach, p)
		_check("stage %d every anomaly, hiding spot and pickup reachable" % n, all_ok)
		var patrol_ok := true
		for t in rd.threats:
			for wp in t.patrol:
				patrol_ok = patrol_ok and Reach.can_reach(reach, wp)
		_check("stage %d threat patrols are on walkable ground" % n, patrol_ok)

	_check("all nine key items are obtainable", all_ids.size() == 9)
	_check("the finale is the last stage only", StageData.get_stage(6).finale and not StageData.get_stage(5).finale)
	_check("stage 3 puzzle has three frames", StageData.get_stage(3).anomalies.filter(func(a): return a.kind == "frame").size() == 3)
	_check("stage 6 gate needs the other eight items", StageData.get_stage(6).anomalies.any(func(a): return a.id == "original_photo" and a.req == 8))

	print("Screen shake")
	_check("trauma adds and clamps at 1", Trauma.add(0.8, 0.5) == 1.0 and is_equal_approx(Trauma.add(0.2, 0.3), 0.5))
	_check("trauma decays to zero and not below", Trauma.step(0.01, 1.0) == 0.0)
	_check("strength is quadratic", is_equal_approx(Trauma.strength(0.5), 0.25))
	_check("no trauma, no offset", Trauma.offset(0.0, 3.0) == Vector2.ZERO)
	_check("offset stays inside the max", absf(Trauma.offset(1.0, 5.3).x) <= Trauma.MAX_OFFSET.x and absf(Trauma.offset(1.0, 5.3).y) <= Trauma.MAX_OFFSET.y)
	_check("small hits move less than big ones", Trauma.strength(0.2) < Trauma.strength(0.9) * 0.1)

	print("Corridor")
	_check("corridors after stages 2, 4, 5 only", CorridorRules.has_corridor(2) and CorridorRules.has_corridor(4) and CorridorRules.has_corridor(5) and not CorridorRules.has_corridor(1) and not CorridorRules.has_corridor(6))
	for st in CorridorRules.STAGES:
		var lay := CorridorRules.layout(st)
		var ok := lay.size() >= 7
		var last := 0.0
		for pr in lay:
			ok = ok and pr.z > last and pr.z < CorridorRules.LOCK_Z and absf(pr.side) == 1.0
			last = pr.z
		_check("stage %d layout is ordered and inside the hall" % st, ok)
	_check("stage 2 has armour, vase, lantern and scroll", ["armour", "vase", "lantern", "scroll"].all(func(k): return CorridorRules.layout(2).any(func(pr): return pr.kind == k)))
	var pr0: Dictionary = CorridorRules.layout(2)[0]
	_check("prop asleep when far", CorridorRules.activation(pr0, 0.0) == 0.0)
	_check("prop fully awake when close", CorridorRules.activation(pr0, pr0.z - 1.0) == 1.0)
	_check("prop wakes gradually", CorridorRules.activation(pr0, pr0.z - pr0.trig + 0.75) > 0.0 and CorridorRules.activation(pr0, pr0.z - pr0.trig + 0.75) < 1.0)
	_check("walking stops at the lock point", CorridorRules.advance(28.9, 5.0) == CorridorRules.LOCK_Z)
	_check("lunger closes in", CorridorRules.lunger_depth(0.0) > CorridorRules.lunger_depth(CorridorRules.LUNGE_TIME) and is_equal_approx(CorridorRules.lunger_depth(99.0), CorridorRules.LUNGER_CLOSE))
	_check("stalled armour creeps closer", CorridorRules.stall_depth(0.0) > CorridorRules.stall_depth(CorridorRules.STALL_TIME))

	print("Ranking")
	var st0 := RankRules.new_stats()
	_check("rank D at zero", RankRules.rank(0) == "D")
	_check("rank thresholds", RankRules.rank(300) == "C" and RankRules.rank(600) == "B" and RankRules.rank(900) == "A" and RankRules.rank(1200) == "S" and RankRules.rank(1199) == "A")
	_check("full evidence, good ending, fast is S", RankRules.rank(RankRules.score({"hits": 12, "misses": 0, "caught": 0, "ghosts": 3, "seconds": 300.0}, 9, 0)) == "S")
	_check("official record with no evidence is D", RankRules.rank(RankRules.score(st0, 0, 2)) == "D")
	var caught_stats := {"hits": 5, "misses": 0, "caught": 4, "ghosts": 0, "seconds": 600.0}
	var clean_stats := {"hits": 5, "misses": 0, "caught": 0, "ghosts": 0, "seconds": 600.0}
	_check("being caught lowers the score", RankRules.score(caught_stats, 5, 0) < RankRules.score(clean_stats, 5, 0))
	_check("score never goes negative", RankRules.score({"hits": 0, "misses": 99, "caught": 9, "ghosts": 0, "seconds": 9999.0}, 0, 1) == 0)
	_check("time bonus shrinks with time", RankRules.time_bonus(0.0) == RankRules.TIME_BONUS_MAX and RankRules.time_bonus(RankRules.TIME_PAR) == 0 and RankRules.time_bonus(99999.0) == 0)
	_check("clock format", RankRules.clock(125.0) == "02:05")
	_check("summary names rank and new best", RankRules.summary(clean_stats, 9, 9, 0, 0).contains("NEW BEST") and not RankRules.summary(clean_stats, 9, 9, 0, 99999).contains("NEW BEST"))
	Records.path = "user://unit_test_records.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Records.path))
	_check("no saved best at first", Records.best() == 0)
	_check("first score is saved", Records.submit(500) and Records.best() == 500)
	_check("lower score does not replace best", not Records.submit(400) and Records.best() == 500)
	_check("higher score replaces best", Records.submit(700) and Records.best() == 700)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Records.path))

	print("Sound")
	var sounds := {"shutter": SoundSynth.shutter(), "footstep": SoundSynth.footstep(), "pickup": SoundSynth.pickup(), "glass": SoundSynth.glass(), "creak": SoundSynth.creak(), "stinger": SoundSynth.stinger(), "door": SoundSynth.door(), "heartbeat": SoundSynth.heartbeat(), "drone": SoundSynth.drone(), "bell": SoundSynth.bell(), "static": SoundSynth.radio_static()}
	for fn in sounds:
		var bytes: PackedByteArray = sounds[fn]
		_check("%s makes audible sound" % fn, bytes.size() > 100 and SoundSynth.peak(bytes) > 2000)
	_check("thump scales with power", SoundSynth.peak(SoundSynth.thump(1.0)) > SoundSynth.peak(SoundSynth.thump(0.3)))
	_check("sound never clips", SoundSynth.peak(SoundSynth.stinger()) <= 30000 and SoundSynth.peak(SoundSynth.glass()) <= 30000)
	var loop := SoundSynth.stream(SoundSynth.heartbeat(), true)
	_check("loop stream loops the whole clip", loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end == SoundSynth.heartbeat().size() / 2)
	_check("one shot stream does not loop", SoundSynth.stream(SoundSynth.shutter()).loop_mode == AudioStreamWAV.LOOP_DISABLED)

	print("Story")
	for n in range(1, 7):
		_check("stage %d has an intro" % n, StoryRules.has_intro(n))
	var lines_ok := true
	for n in range(1, 7):
		for l in StoryRules.intro(n) + StoryRules.after_corridor(n):
			lines_ok = lines_ok and l.size() == 2 and l[0] != "" and l[1] != ""
	_check("every line has a speaker and text", lines_ok)
	_check("corridor stages have an aftermath", CorridorRules.STAGES.all(func(n): return not StoryRules.after_corridor(n).is_empty()))
	_check("stages without a corridor have no aftermath", StoryRules.after_corridor(1).is_empty() and StoryRules.after_corridor(3).is_empty())

	print("Assets & 3D Integration")
	var key_assets := [
		"char_player", "char_official", "char_worker", "char_night", "char_voices", "char_ghost",
		"art_char_player", "art_char_official", "art_char_worker", "art_char_caretaker",
		"title_backdrop", "cutscene_intro", "sheet_foundation", "sheet_clock_tower", "sheet_tunnel_cells"
	]
	var assets_ok := true
	for aid in key_assets:
		var tex = Assets.get_tex(aid)
		if tex == null:
			assets_ok = false
	_check("all authored key art and sprites load", assets_ok)

	print("Regression: audio, sprites, darkness")
	var missing_samples: Array = []
	for sid in SoundSynth.SAMPLE_PATHS:
		if not ResourceLoader.exists(SoundSynth.SAMPLE_PATHS[sid]):
			missing_samples.append(sid)
	_check("every audio sample path exists %s" % [missing_samples], missing_samples.is_empty())
	_check("in-world sprite is small and transparent", Assets.get_tex("char_official").get_width() <= 256)
	_check("concept art sheet keeps full size", Assets.get_tex("art_char_official").get_width() >= 1000)
	var s2 := StageData.get_stage(2)
	var pitch_ok := false
	for zn in s2.zones:
		if zn.level == 2:
			pitch_ok = StageData.dark_level_in_zones((zn.rect as Rect2).get_center(), s2.zones) == 2
	_check("pitch zone reports level 2", pitch_ok)
	_check("start of stage 2 is lit", StageData.dark_level_in_zones(s2.start, s2.zones) == 0)

	print("Config & Performance")
	var config_mgr_cls = load("res://scripts/config_mgr.gd")
	var cfg = config_mgr_cls.load_config()
	_check("config loads graphics defaults", cfg.has("graphics") and cfg["graphics"].get("fps_limit", 0) == 60)
	_check("engine max_fps applied", Engine.max_fps == 60)
	print("Proximity")
	_check("no threat means zero", ProximityRules.value(-1.0) == 0.0)
	_check("far threat means zero", ProximityRules.value(ProximityRules.RANGE + 50.0) == 0.0)
	_check("on top of you means one", ProximityRules.value(0.0) == 1.0)
	_check("closer is higher", ProximityRules.value(100.0) > ProximityRules.value(200.0))
	_check("no drain bonus when safe", ProximityRules.drain_multiplier(0.0) == 1.0)
	_check("drain doubles at full proximity", is_equal_approx(ProximityRules.drain_multiplier(1.0), 1.0 + ProximityRules.DRAIN_BONUS))
	_check("clean camera below threshold", ProximityRules.glitch(ProximityRules.GLITCH_START - 0.01) == 0.0)
	_check("full glitch at full proximity", is_equal_approx(ProximityRules.glitch(1.0), 1.0))
	_check("raised camera is seen from farther", ProximityRules.sight_scale(true) > ProximityRules.sight_scale(false))
	_check("nearest picks the closest", is_equal_approx(ProximityRules.nearest(Vector2.ZERO, [Vector2(50, 0), Vector2(10, 0)]), 10.0))
	_check("nearest of nothing is -1", ProximityRules.nearest(Vector2.ZERO, []) == -1.0)
	var tb := ThreatBrain.new()
	tb.sight_range = 100.0
	tb.update(0.1, Vector2.ZERO, Vector2(110, 0), false)
	_check("not seen at 110 with sight 100", tb.state != ThreatBrain.State.CHASE)
	tb.sight_scale = ProximityRules.sight_scale(true)
	tb.update(0.1, Vector2.ZERO, Vector2(110, 0), false)
	_check("seen at 110 once the camcorder glows", tb.state == ThreatBrain.State.CHASE)

	print("Cold spots")
	var spot := {"pos": Vector2(100, 100), "radius": 50.0}
	_check("centre is fully cold", ColdRules.strength(Vector2(100, 100), spot) == 1.0)
	_check("outside is not cold", ColdRules.strength(Vector2(300, 100), spot) == 0.0)
	_check("halfway is half", is_equal_approx(ColdRules.strength(Vector2(125, 100), spot), 0.5))
	_check("zero radius never cold", ColdRules.strength(Vector2(100, 100), {"pos": Vector2(100, 100), "radius": 0.0}) == 0.0)
	_check("strongest of several", ColdRules.strongest(Vector2(100, 100), [spot, {"pos": Vector2(900, 900), "radius": 10.0}]) == 1.0)
	_check("no spots is warm", ColdRules.strongest(Vector2.ZERO, []) == 0.0)
	_check("tint stays under the max", ColdRules.tint_alpha(5.0) == ColdRules.MAX_TINT)
	for n in range(1, StageData.COUNT + 1):
		for cold_spot in StageData.get_stage(n).get("cold", []):
			_check("stage %d cold spot is inside the stage" % n, (StageData.get_stage(n).bounds as Rect2).has_point(cold_spot.pos) and cold_spot.radius > 0.0)

	print("100-Improvement Pipeline: 3D Models, Fonts, Theme, Normal Maps & Saves")
	for role in ["header", "body", "mono", "serif"]:
		_check("font role %s loads" % role, UITheme.font(role) != null)
	_check("unified UITheme builds", UITheme.get_theme() != null)
	var models_ok := true
	var mesh_count_ok := true
	for mid in Assets.MODEL_ASSETS:
		var mscn := Assets.get_model(mid)
		if mscn == null:
			models_ok = false
			continue
		var inst := mscn.instantiate()
		var has_mesh := false
		var stack := [inst]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D:
				has_mesh = true
				break
			for ch in cur.get_children():
				stack.append(ch)
		if not has_mesh:
			mesh_count_ok = false
		inst.free()
	_check("all 12 Blender .glb 3D models load", models_ok)
	_check("every .glb model contains valid MeshInstance3D geometry", mesh_count_ok)
	var normals_ok := true
	for nid in ["wall_brick_bloody_n", "floor_hall_n", "tex_sh_rusted_grating_n", "tex_sh_corroded_concrete_n", "tex_sh_tatami_shoji_n"]:
		if Assets.get_tex(nid) == null:
			normals_ok = false
	_check("all 5 Sobel normal maps load", normals_ok)
	_check("cropped evidence front plate loads", Assets.get_tex("crop_capsule") != null)
	_check("cropped evidence reverse plate loads", Assets.get_tex("crop_capsule_back") != null)
	var anim_ok := true
	for f_i in 4:
		var ft := Assets.get_threat_frame("official", f_i)
		if ft == null or ft.get_width() > 256:
			anim_ok = false
	_check("4-frame animated threat sprite frames load (<= 256px)", anim_ok)
	var prev_diff: String = str(config_mgr_cls.get_val("system", "difficulty", "NORMAL"))
	config_mgr_cls._data["system"]["difficulty"] = "STORY"
	var d_story: float = config_mgr_cls.difficulty_mult().drain
	config_mgr_cls._data["system"]["difficulty"] = "NORMAL"
	var d_norm: float = config_mgr_cls.difficulty_mult().drain
	config_mgr_cls._data["system"]["difficulty"] = "NIGHTMARE"
	var d_night: float = config_mgr_cls.difficulty_mult().drain
	config_mgr_cls._data["system"]["difficulty"] = prev_diff
	_check("difficulty drain scales STORY < NORMAL < NIGHTMARE", d_story < d_norm and d_norm < d_night)
	var save_mgr_cls = load("res://scripts/save_mgr.gd")
	var old_tpl: String = save_mgr_cls.path_template
	save_mgr_cls.path_template = "user://test_autosave_%d.cfg"
	var saved_auto: bool = save_mgr_cls.save_game(save_mgr_cls.AUTOSAVE_SLOT, 4, RankRules.new_stats(), 77.0)
	var loaded_auto: Dictionary = save_mgr_cls.load_game(save_mgr_cls.AUTOSAVE_SLOT)
	_check("autosave slot 0 round-trips cleanly", saved_auto and int(loaded_auto.get("stage", 0)) == 4 and is_equal_approx(float(loaded_auto.get("battery", 0.0)), 77.0))
	save_mgr_cls.delete_slot(save_mgr_cls.AUTOSAVE_SLOT)
	save_mgr_cls.path_template = old_tpl

	cs.free()
	ev.free()
	print("\n%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
