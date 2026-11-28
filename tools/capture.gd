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
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if stage_n > 0:
		main.start_new_game()
		main.load_stage(stage_n)
		await get_tree().create_timer(0.3).timeout
		if raised:
			CameraState.set_raised(true)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()
