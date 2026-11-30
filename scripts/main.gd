extends Node2D
## Game flow: title, six stages, three endings, retry from the finale.
## Debug builds only: F2 skips to the next stage, F3 grants all evidence.

signal stage_loaded(n: int)
signal ending_shown(id: int)

enum Mode { TITLE, PLAYING, ENDING, CORRIDOR }

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var screens = $Screens

var mode: Mode = Mode.TITLE
var stage_number := 0
var stage: Node2D
var ending_id := -1
var corridor: CanvasLayer
var dialogue: CanvasLayer
## Tests turn the story scenes off because they pause the game.
var story_enabled := true
var stats := RankRules.new_stats()
var last_summary := ""
var _chasing := false
var _suppress_inspect := false
var _checkpoint := Vector2.ZERO

const SettingsMenuScript = preload("res://scripts/settings_menu.gd")
const SaveScreenScript = preload("res://scripts/save_screen.gd")
const CutsceneManagerScript = preload("res://scripts/cutscene.gd")
const ItemInspectionScript = preload("res://scripts/item_inspection.gd")
const FirstPersonViewScript = preload("res://scripts/first_person_view.gd")
const ConfigMgrScript = preload("res://scripts/config_mgr.gd")
const SaveMgrScript = preload("res://scripts/save_mgr.gd")

var settings_menu: CanvasLayer
var save_screen: CanvasLayer
var cutscene_mgr: CanvasLayer
var item_inspection: CanvasLayer
var fp_view: CanvasLayer
var _fx_layer: CanvasLayer
var _fx_rect: ColorRect


func _ready() -> void:
	player.set_physics_process(false)
	player.visible = false
	Evidence.reset()
	CameraState.reset()
	ConfigMgrScript.load_config()
	dialogue = load("res://scripts/dialogue.gd").new()
	add_child(dialogue)
	_setup_subsystems()
	CameraState.photo_taken.connect(_on_photo_stat)
	screens.start_requested.connect(_on_start_requested)
	screens.load_requested.connect(func() -> void: save_screen.open_load_screen())
	screens.config_requested.connect(func() -> void: settings_menu.open_menu())
	if screens.has_signal("chapter_requested"):
		screens.chapter_requested.connect(_on_chapter_selected)
	screens.show_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if DisplayServer.get_name() != "headless" and (mode == Mode.PLAYING or mode == Mode.CORRIDOR):
			var pm := get_node_or_null("PauseMenu")
			if pm and not pm.visible and pm._can_open():
				pm.open()


func _setup_subsystems() -> void:
	settings_menu = SettingsMenuScript.new()
	add_child(settings_menu)

	save_screen = SaveScreenScript.new()
	save_screen.loaded.connect(_on_save_loaded)
	add_child(save_screen)

	cutscene_mgr = CutsceneManagerScript.new()
	cutscene_mgr.cutscene_completed.connect(_on_cutscene_done)
	add_child(cutscene_mgr)

	item_inspection = ItemInspectionScript.new()
	add_child(item_inspection)
	Evidence.changed.connect(_on_evidence_item_collected)

	fp_view = FirstPersonViewScript.new()
	add_child(fp_view)

	_fx_layer = CanvasLayer.new()
	_fx_layer.layer = 105
	_fx_rect = ColorRect.new()
	_fx_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_rect.color = Color(0, 0, 0, 0)
	_fx_layer.add_child(_fx_rect)
	add_child(_fx_layer)


func _flash_transition(col: Color, duration: float) -> void:
	if _fx_rect == null:
		return
	_fx_rect.color = col
	create_tween().tween_property(_fx_rect, "color:a", 0.0, duration)


func _on_chapter_selected(stage_idx: int) -> void:
	_close_overlays()
	Evidence.reset()
	CameraState.reset()
	CameraState.photo_album.clear()
	stats = RankRules.new_stats()
	load_stage(clampi(stage_idx, 1, StageData.COUNT))


func _on_start_requested() -> void:
	if story_enabled:
		screens.play_prologue(func() -> void: start_new_game())
	else:
		start_new_game()


func _close_overlays() -> void:
	var pm := get_node_or_null("PauseMenu")
	if pm and pm.visible:
		pm.close()
	for layer in [settings_menu, save_screen, item_inspection, cutscene_mgr]:
		if layer:
			layer.visible = false
	get_tree().paused = false


func _on_save_loaded(data: Dictionary) -> void:
	_close_overlays()
	_suppress_inspect = true
	Evidence.reset()
	for item_id in data.get("evidence_list", []):
		Evidence.collect(item_id)
	_suppress_inspect = false
	CameraState.reset(data.get("battery", 100.0))
	stats = data.get("stats", RankRules.new_stats())
	var stage_to_load: int = data.get("stage", 1)
	if corridor:
		remove_child(corridor)
		corridor.queue_free()
		corridor = null
		player.get_node("Photographer").set_process_unhandled_input(true)
	load_stage(stage_to_load)


func _on_cutscene_done(seq_name: String) -> void:
	# Ending cutscenes sit on top of the rank screen. Hiding them reveals it.
	if seq_name == "intro":
		start_new_game()


func _on_evidence_item_collected(_found: int, _total: int) -> void:
	if _suppress_inspect or not story_enabled or mode != Mode.PLAYING:
		return
	if not bool(ConfigMgrScript.get_val("system", "auto_inspect", true)):
		return
	var items: Array = Evidence.collected_ids()
	if not items.is_empty() and item_inspection:
		item_inspection.inspect_item(items[-1])


func _on_photo_stat(hit: bool) -> void:
	if mode == Mode.PLAYING or mode == Mode.CORRIDOR:
		stats.hits += 1 if hit else 0
		stats.misses += 0 if hit else 1


func _process(delta: float) -> void:
	if mode == Mode.PLAYING or mode == Mode.CORRIDOR:
		stats.seconds += delta
	var chasing: bool = mode == Mode.PLAYING and stage != null and stage.any_chasing()
	if chasing != _chasing:
		_chasing = chasing
		CameraState.sound.emit("chase_on" if chasing else "chase_off")


func _tell(scene: Array) -> void:
	if story_enabled and not scene.is_empty():
		dialogue.play(scene)


func _unhandled_input(event: InputEvent) -> void:
	if mode == Mode.TITLE:
		return
	if event.is_action_pressed("ui_accept"):
		_on_accept()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F4:
		CameraState.reduce_shake = not CameraState.reduce_shake
		CameraState.note.emit("SCREEN SHAKE: %s" % ("OFF" if CameraState.reduce_shake else "ON"))
	elif OS.is_debug_build() and mode == Mode.PLAYING and event is InputEventKey and event.pressed:
		if event.keycode == KEY_F2:
			_next_stage()
		elif event.keycode == KEY_F3:
			for id in Evidence.missing_ids():
				Evidence.collect(id)


func _on_accept() -> void:
	match mode:
		Mode.ENDING:
			if ending_id == EndingRules.Ending.SEALED:
				retry_finale()
			else:
				_to_title()


func start_new_game() -> void:
	_close_overlays()
	Evidence.reset()
	CameraState.reset()
	CameraState.photo_album.clear()
	stats = RankRules.new_stats()
	load_stage(1)
	_tell(StoryRules.intro(1))


## After the Sealed ending: stage 6 again, evidence kept, battery and threats reset.
func retry_finale() -> void:
	CameraState.reset(EndingRules.RETRY_BATTERY)
	load_stage(StageData.COUNT)


func quit_to_title() -> void:
	_to_title()


func _to_title() -> void:
	_clear_stage()
	if corridor:
		remove_child(corridor)
		corridor.queue_free()
		corridor = null
		player.get_node("Photographer").set_process_unhandled_input(true)
	mode = Mode.TITLE
	player.set_physics_process(false)
	player.visible = false
	Evidence.reset()
	CameraState.reset()
	_close_overlays()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	screens.show_title()


func _clear_stage() -> void:
	if fp_view:
		fp_view.active = false
		fp_view.visible = false
	if stage:
		remove_child(stage)
		stage.queue_free()
		stage = null


func load_stage(n: int) -> void:
	_clear_stage()
	stage_number = n
	var d := StageData.get_stage(n)
	stage = Node2D.new()
	stage.set_script(load("res://scripts/stage.gd"))
	add_child(stage)
	stage.setup(d, player)
	stage.exit_reached.connect(_next_stage)
	stage.caught.connect(_on_caught)
	_checkpoint = d.start
	player.global_position = d.start
	player.set_hidden(false)
	player.visible = true
	player.set_physics_process(true)
	var b: Rect2 = d.bounds
	camera.limit_left = int(b.position.x) - 40
	camera.limit_top = int(b.position.y) - 40
	camera.limit_right = int(b.end.x) + 40
	camera.limit_bottom = int(b.end.y) + 40
	camera.reset_smoothing()
	if fp_view:
		fp_view.setup_stage(stage, player)
	mode = Mode.PLAYING
	screens.hide_all()
	screens.stage_card(d.title, d.subtitle)
	_flash_transition(Color(0.0, 0.0, 0.0, 0.92), 0.38)
	if DisplayServer.get_name() != "headless":
		SaveMgrScript.save_game(SaveMgrScript.AUTOSAVE_SLOT, n, stats, CameraState.battery)
	stage_loaded.emit(n)


func _next_stage() -> void:
	if mode != Mode.PLAYING:
		return
	CameraState.sound.emit("door")
	if CorridorRules.has_corridor(stage_number):
		_start_corridor(stage_number)
	elif stage_number < StageData.COUNT:
		load_stage(stage_number + 1)
	else:
		show_ending(EndingRules.decide(false, Evidence.is_complete()))


## First-person corridor between stages. The 2D stage is cleared so nothing hunts you.
func _start_corridor(from_stage: int) -> void:
	_clear_stage()
	mode = Mode.CORRIDOR
	player.set_physics_process(false)
	player.visible = false
	player.get_node("Photographer").set_process_unhandled_input(false)
	var c := CanvasLayer.new()
	c.set_script(load("res://scripts/corridor.gd"))
	c.setup(from_stage)
	add_child(c)
	corridor = c
	c.finished.connect(_end_corridor.bind(from_stage), CONNECT_ONE_SHOT)
	screens.stage_card("THE CORRIDOR", "Walk. Do not stop to look at the walls.")


func _end_corridor(from_stage: int) -> void:
	if corridor:
		if corridor.ghost_photographed:
			stats.ghosts += 1
		remove_child(corridor)
		corridor.queue_free()
		corridor = null
	player.get_node("Photographer").set_process_unhandled_input(true)
	load_stage(from_stage + 1)
	_tell(StoryRules.after_corridor(from_stage) + StoryRules.intro(from_stage + 1))


func _on_caught() -> void:
	if mode != Mode.PLAYING:
		return
	stats.caught += 1
	CameraState.sound.emit("stinger")
	if StageData.get_stage(stage_number).finale:
		CameraState.impact.emit(1.0)
		show_ending(EndingRules.Ending.SEALED)
		return
	# Before the finale being caught is only a checkpoint.
	CameraState.impact.emit(0.9)
	_flash_transition(Color(0.72, 0.04, 0.05, 0.88), 0.65)
	player.global_position = _checkpoint
	player.set_hidden(false)
	stage.reset_threats()
	CameraState.note.emit("YOU WERE CAUGHT. TAPE REWOUND TO AREA START.")


func show_ending(id: int) -> void:
	ending_id = id
	mode = Mode.ENDING
	player.set_physics_process(false)
	CameraState.set_raised(false)
	CameraState.sound.emit("chase_off")
	CameraState.sound.emit("stinger")
	var t := EndingRules.text(id)
	var extra := "\n\nEvidence: %d / %d" % [Evidence.count(), Evidence.total()]
	if id == EndingRules.Ending.OFFICIAL_RECORD:
		extra += "\n" + "\n".join(PackedStringArray(Evidence.missing_hints()))
	last_summary = RankRules.summary(stats, Evidence.count(), Evidence.total(), id, Records.best())
	Records.submit(RankRules.score(stats, Evidence.count(), id))
	Records.mark_cleared()
	extra += "\n\n" + last_summary
	var prompt := "Press Enter to retry from the foundation level" if id == EndingRules.Ending.SEALED else "Press Enter to return to the title"
	_clear_stage()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	screens.show_text(t.title, t.body + extra, prompt)
	ending_shown.emit(id)
	if story_enabled and cutscene_mgr:
		match id:
			EndingRules.Ending.BREAK_THE_CYCLE:
				cutscene_mgr.play_ending_break_cycle()
			EndingRules.Ending.SEALED:
				cutscene_mgr.play_ending_sealed()
			EndingRules.Ending.OFFICIAL_RECORD:
				cutscene_mgr.play_ending_official_record()
