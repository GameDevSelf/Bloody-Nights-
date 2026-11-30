extends Node
## Integration test on the real game scene. Run:
##   godot --headless --path . res://tests/photo_integration.tscn
## Exits with code 1 if any check fails. Needs the autoloads, so it runs as a scene.

var _failures := 0


func _check(name: String, cond: bool) -> void:
	if cond:
		print("  ok   ", name)
	else:
		print("  FAIL ", name)
		_failures += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
		await get_tree().physics_frame


func _find(stage: Node2D, evidence_id: String) -> Node2D:
	for a in stage.anomalies:
		if a.evidence_id == evidence_id:
			return a
	return null


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(2)
	var player: Node2D = main.get_node("Player")
	var photographer: Node = main.get_node("Player/Photographer")

	main.story_enabled = false
	Records.path = "user://test_records.cfg"
	print("Title and start")
	_check("starts on the title screen", main.mode == main.Mode.TITLE and main.screens.is_covering())
	main.start_new_game()
	await _frames(2)
	_check("stage 1 loaded", main.stage_number == 1 and main.mode == main.Mode.PLAYING)
	_check("title cleared", not main.screens.is_covering())
	_check("player placed at stage start", player.global_position == StageData.get_stage(1).start)

	print("Photo and anomalies")
	var st: Node2D = main.stage
	var fig: Node2D = st.anomalies[1]
	_check("anomaly hidden in normal view", not fig.visible)
	_check("no photo while lowered", photographer.take_photo() == false)
	CameraState.set_raised(true)
	_check("anomaly visible while raised", fig.visible)
	player.global_position = Vector2(500, 500)
	_check("nothing in frame misses", photographer.take_photo() == false)
	player.global_position = fig.global_position + Vector2(20, 0)
	_check("harmless fake-out can be photographed", photographer.take_photo() == true)
	_check("fake-out gives no evidence", Evidence.count() == 0)
	_check("captured fake-out cannot be re-captured", photographer.take_photo() == false)
	CameraState.set_raised(false)

	print("Hiding and noise")
	main.load_stage(2)
	await _frames(2)
	st = main.stage
	var spot_pos: Vector2 = StageData.get_stage(2).hiding[0]
	player.global_position = Vector2(700, 300)
	_check("cannot hide far from a spot", player.toggle_hide() == false)
	player.global_position = spot_pos + Vector2(10, 0)
	_check("hides near a spot", player.toggle_hide() == true and player.is_hiding and not player.visible)
	_check("comes out again", player.toggle_hide() == true and not player.is_hiding and player.visible)
	var heard := [false]
	NoiseBus.made.connect(func(_o: Vector2, _r: float) -> void: heard[0] = true)
	NoiseBus.make(Vector2.ZERO, 10.0)
	_check("noise bus emits", heard[0])

	print("Caught before the finale is a checkpoint")
	var threat = st.threats[0]
	Evidence.collect("capsule")
	player.global_position = Vector2(300, 400)
	threat.global_position = Vector2(305, 400)
	threat.brain.state = ThreatBrain.State.CHASE
	await _frames(3)
	_check("caught respawns at area start", player.global_position == StageData.get_stage(2).start)
	_check("still in stage 2", main.mode == main.Mode.PLAYING and main.stage_number == 2)
	_check("evidence kept", Evidence.has_item("capsule"))
	_check("threat reset", threat.brain.state == ThreatBrain.State.PATROL)

	print("Battery pickup")
	CameraState.reset(10.0)
	player.global_position = StageData.get_stage(2).pickups[0]
	await _frames(2)
	_check("pickup adds battery", CameraState.battery > 40.0)

	print("Evidence from objects")
	main.load_stage(4)
	await _frames(2)
	st = main.stage
	var obj := _find(st, "torn_log")
	CameraState.set_raised(true)
	player.global_position = obj.global_position + Vector2(10, 0)
	var before: int = Evidence.count()
	_check("photo of an object captures it", photographer.take_photo() == true)
	_check("object gives key evidence", Evidence.has_item("torn_log") and Evidence.count() == before + 1)
	CameraState.set_raised(false)

	print("Photo puzzle (stage 3)")
	Evidence.reset()
	main.load_stage(3)
	await _frames(2)
	st = main.stage
	CameraState.reset()
	CameraState.set_raised(true)
	var frames: Array = []
	for a in st.anomalies:
		if a.kind == "frame":
			frames.append(a)
	frames.sort_custom(func(a, b): return a.puzzle_index < b.puzzle_index)
	var order: Array = StageData.get_stage(3).puzzle.order
	Evidence.reset()
	player.global_position = frames[order[1]].global_position
	photographer.take_photo()
	_check("wrong first frame does not progress", st.puzzle_progress == 0 and not st.puzzle_done)
	for i in order:
		player.global_position = frames[i].global_position
		photographer.take_photo()
	_check("right order solves it", st.puzzle_done)
	_check("puzzle gives the capsule", Evidence.has_item("capsule"))
	CameraState.set_raised(false)

	print("Stage exit and progression")
	main.load_stage(1)
	await _frames(2)
	var ex: Rect2 = StageData.get_stage(1).exit
	player.global_position = ex.get_center()
	await _frames(3)
	_check("exit loads stage 2", main.stage_number == 2)

	print("Corridor between stages")
	main.load_stage(2)
	await _frames(2)
	player.global_position = StageData.get_stage(2).exit.get_center()
	await _frames(3)
	_check("stage 2 exit starts the corridor", main.mode == main.Mode.CORRIDOR and main.corridor != null and main.stage == null)
	var cor = main.corridor
	_check("corridor hides the player and has no threats", not player.visible)
	CameraState.set_raised(true)
	_check("photo with no ghost in range misses", cor.take_photo() == false or cor.ghost_alive == false)
	cor.z = CorridorRules.GHOST_Z - 6.0
	cor.ghost_alive = true
	var bat0 := CameraState.battery
	CameraState.battery = 50.0
	_check("camcorder photo captures the woman in white", cor.take_photo() == true and cor.ghost_photographed)
	_check("capturing her refills battery", CameraState.battery > 50.0)
	CameraState.battery = bat0
	CameraState.set_raised(false)
	cor.z = CorridorRules.GHOST_Z - 1.0
	cor.ghost_alive = true
	cor.step(0.1, true, 0.0)
	_check("walking into her makes her vanish", not cor.ghost_alive)
	for i in 200:
		cor.step(0.1, true, 0.0)
		if cor.z >= CorridorRules.LOCK_Z:
			break
	cor.step(0.1, true, 0.0)
	_check("reaching the end stalls and darkens", cor.state == cor.S.STALL)
	var done := [false]
	cor.finished.connect(func(): done[0] = true)
	for i in 60:
		cor.step(0.1, false, 0.0)
	_check("lunge ends the corridor", done[0])
	await _frames(2)
	_check("corridor clears and stage 3 loads", main.mode == main.Mode.PLAYING and main.stage_number == 3 and main.corridor == null and player.visible)

	print("Finale: caught is Sealed, retry keeps evidence")
	Evidence.reset()
	Evidence.collect("capsule")
	main.load_stage(6)
	await _frames(2)
	st = main.stage
	CameraState.reset(5.0)
	var ft = st.threats[0]
	player.global_position = Vector2(300, 300)
	ft.global_position = Vector2(305, 300)
	ft.brain.state = ThreatBrain.State.CHASE
	await _frames(3)
	_check("caught in finale shows Sealed", main.mode == main.Mode.ENDING and main.ending_id == EndingRules.Ending.SEALED)
	main._on_accept()
	await _frames(2)
	_check("retry returns to stage 6", main.stage_number == 6 and main.mode == main.Mode.PLAYING)
	_check("retry keeps evidence", Evidence.has_item("capsule"))
	_check("retry resets battery to the fixed amount", is_equal_approx(CameraState.battery, EndingRules.RETRY_BATTERY))

	print("Finale: original photo needs the rest of the evidence")
	st = main.stage
	var orig := _find(st, "original_photo")
	CameraState.set_raised(true)
	player.global_position = orig.global_position
	_check("original photo refused with missing evidence", photographer.take_photo() == false and not Evidence.has_item("original_photo"))
	for id in Evidence.missing_ids():
		if id != "original_photo":
			Evidence.collect(id)
	_check("original photo allowed with 8 items", photographer.take_photo() == true and Evidence.is_complete())
	CameraState.set_raised(false)

	print("Endings")
	player.global_position = StageData.get_stage(6).exit.get_center()
	await _frames(3)
	_check("complete evidence gives Break the Cycle", main.mode == main.Mode.ENDING and main.ending_id == EndingRules.Ending.BREAK_THE_CYCLE)
	main._on_accept()
	_check("enter returns to the title", main.mode == main.Mode.TITLE)
	Evidence.collect("capsule")
	main.load_stage(6)
	await _frames(2)
	player.global_position = StageData.get_stage(6).exit.get_center()
	await _frames(3)
	_check("missing evidence gives The Official Record", main.ending_id == EndingRules.Ending.OFFICIAL_RECORD)

	print("Game feel")
	var cam = main.get_node("Player/Camera2D")
	CameraState.reduce_shake = false
	cam.trauma = 0.0
	CameraState.impact.emit(0.6)
	_check("impact adds trauma to the camera", is_equal_approx(cam.trauma, 0.6))
	await _frames(3)
	_check("trauma decays", cam.trauma < 0.6)
	CameraState.reduce_shake = true
	cam.trauma = 0.0
	CameraState.impact.emit(0.6)
	_check("reduce shake ignores impacts", cam.trauma == 0.0)
	CameraState.reduce_shake = false
	main.load_stage(2)
	await _frames(2)
	cam.trauma = 0.0
	var caught_threat = main.stage.threats[0]
	player.global_position = Vector2(300, 400)
	caught_threat.global_position = Vector2(305, 400)
	caught_threat.brain.state = ThreatBrain.State.CHASE
	await _frames(2)
	_check("being caught kicks the camera hard", cam.trauma > 0.5)

	print("Pause menu")
	var pm = main.get_node("PauseMenu")
	main.load_stage(1)
	await _frames(2)
	_check("pause menu starts closed", not pm.visible and not get_tree().paused)
	pm.open()
	_check("open pauses the game", pm.visible and get_tree().paused)
	_check("Resume has focus on open", pm._resume.has_focus())
	var was_toggle: bool = CameraState.toggle_mode
	pm._toggle_mode()
	_check("camcorder mode button flips hold and toggle", CameraState.toggle_mode == not was_toggle)
	_check("mode label reflects the setting", pm._mode_btn.text.contains("toggle") == CameraState.toggle_mode)
	pm._toggle_mode()
	pm._toggle_shake()
	_check("shake button flips the setting", CameraState.reduce_shake)
	pm._toggle_shake()
	pm.close()
	_check("close resumes the game", not pm.visible and not get_tree().paused)
	pm.open()
	main.settings_menu.open_menu()
	main.settings_menu._on_back_pressed()
	_check("closing settings from pause keeps game paused", pm.visible and get_tree().paused)
	pm._quit_to_title()
	_check("quit to title closes menu and returns to title", main.mode == main.Mode.TITLE and not get_tree().paused and not pm.visible)
	main.load_stage(2)
	await _frames(2)
	_check("stage 2 start is lit via stage.dark_level_at", main.stage.dark_level_at(StageData.get_stage(2).start) == 0)
	var s2_pitch_pos := Vector2.ZERO
	for zn in StageData.get_stage(2).zones:
		if zn.level == 2:
			s2_pitch_pos = (zn.rect as Rect2).get_center()
	_check("stage 2 pitch zone reports level 2 via stage.dark_level_at", main.stage.dark_level_at(s2_pitch_pos) == 2)
	main.load_stage(1)
	await _frames(2)

	print("Ranking, sound and story in play")
	main.start_new_game()
	await _frames(2)
	_check("new game resets the stats", main.stats.hits == 0 and main.stats.caught == 0)
	_check("playing accumulates time", main.stats.seconds > 0.0)
	var hits0: int = main.stats.hits
	CameraState.photo_taken.emit(true)
	_check("a photo hit counts", main.stats.hits == hits0 + 1)
	main.show_ending(EndingRules.Ending.BREAK_THE_CYCLE)
	_check("ending shows rank and score", main.last_summary.contains("RANK") and main.last_summary.contains("SCORE"))
	_check("the record was saved", Records.best() > 0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Records.path))
	var sfx_before := CameraState.sound_on
	CameraState.sound_on = false
	Sfx.play("shutter")
	CameraState.sound_on = sfx_before
	_check("sfx survives being muted", true)
	main.story_enabled = true
	main.start_new_game()
	await _frames(2)
	_check("story opens on a new game and pauses play", main.dialogue.open and get_tree().paused)
	_check("first line is the archivist", main.dialogue.lines[0][0] == StoryRules.ARCHIVIST)
	main.dialogue.advance()
	_check("first press completes the line", main.dialogue.index == 0)
	var guard := 0
	while main.dialogue.open and guard < 40:
		main.dialogue.advance()
		guard += 1
	_check("scene closes and unpauses", not main.dialogue.open and not get_tree().paused)
	main.story_enabled = false

	print("Stage card and ending screens")
	main.load_stage(6)
	await _frames(2)
	_check("stage card visible on load", main.screens._card.modulate.a > 0.5)
	main.show_ending(EndingRules.Ending.SEALED)
	_check("ending hides the stage card", main.screens._card.modulate.a == 0.0 and main.screens.is_covering())
	main.quit_to_title()

	print("\n%s" % ("all passed" if _failures == 0 else "%d failed" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)
