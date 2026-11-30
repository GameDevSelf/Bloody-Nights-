extends Node
## Dev tool: loads the game, jumps to a stage, saves the game's own viewport as a PNG.
## Needs a real window (not --headless). Run:
##   godot --path . res://tools/capture.tscn -- <stage 0-6> <raised 0|1> <out.png>
## Stage 0 captures the title screen.

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var stage_n := int(args[0]) if args.size() > 0 else 1
	var raised := args.size() > 1 and args[1] == "1"
	var out := args[2] if args.size() > 2 else "/tmp/bn_capture.png"
	var extra := args[3] if args.size() > 3 else ""
	Records.path = "user://capture_records.cfg"
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if stage_n > 0:
		main.story_enabled = false
		main.start_new_game()
		main.load_stage(stage_n)
		await get_tree().create_timer(0.3).timeout
		if raised:
			CameraState.set_raised(true)
	var player: Node2D = main.get_node("Player")
	match extra:
		"case":
			Evidence.collect("capsule")
			Evidence.collect("torn_log")
			main.get_node("CaseFile").refresh()
			main.get_node("CaseFile").visible = true
		"inspect":
			main.item_inspection.inspect_item("capsule")
		"pause":
			main.get_node("PauseMenu").open()
		"end0", "end1", "end2":
			main.show_ending(int(extra.substr(3)))
		"threat":
			# Put the player at clear chase range in front of the threat, aim the 3D view at it, and raise the camcorder.
			var t = main.stage.threats[0]
			player.global_position = t.global_position + Vector2(-150, 0)
			var ang: float = (t.global_position - player.global_position).angle()
			if main.get("fp_view"):
				main.fp_view.view_angle = ang
				main.fp_view.target_view_angle = ang
			CameraState.set_raised(true)
		"corr0", "corr1", "corr2", "corr3":
			main._start_corridor(2)
			var c = main.corridor
			c.z = [10.5, 12.5, 20.0, 29.0][int(extra.substr(4))]
			c.ghost_alive = true
			CameraState.set_raised(int(extra.substr(4)) == 2)
			if extra == "corr3":
				c.state = c.S.LUNGE
				c.t = 0.3
				c.light = 0.06
			c.step(0.01, false, 0.0)
		"talk":
			main.dialogue.play(StoryRules.intro(4))
			main.dialogue.advance()
			main.dialogue._text.visible_characters = 999
		"prologue":
			main.screens.play_prologue(func() -> void: pass)
			main.screens._advance_prologue_step()
			main.screens._advance_prologue_step()
		"puzzle":
			player.global_position = Vector2(560, 120)
			if main.get("fp_view") and not main.stage.anomalies.is_empty():
				var a0: Node2D = main.stage.anomalies[0]
				var pang: float = (a0.global_position - player.global_position).angle()
				main.fp_view.view_angle = pang
				main.fp_view.target_view_angle = pang
			CameraState.set_raised(true)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()
