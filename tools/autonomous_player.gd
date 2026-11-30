extends Node
## Autonomous AI player that plays Bloody Nights in real-time on your screen.
## Drives locomotion, camcorder night vision, evidence photography,
## threat evasion, hiding spots, and stage progression.

var main: Node
var player: CharacterBody2D
var photographer: Node

var _hud_layer: CanvasLayer
var _status_label: Label
var _action_label: Label
var _photo_wait := 0.0
var _corridor_walking := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_hud()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout

	player = main.get_node("Player") as CharacterBody2D
	photographer = main.get_node("Player/Photographer")

	_status_label.text = "[AUTONOMOUS AGENT ONLINE] Initiating Investigation..."
	_action_label.text = "Bypassing Menu -> Starting Game"

	main.start_new_game()
	await get_tree().create_timer(0.4).timeout


func _setup_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 120
	add_child(_hud_layer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = 30.0
	panel.offset_top = 70.0
	panel.offset_right = 480.0
	panel.offset_bottom = 150.0

	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.02, 0.05, 0.08, 0.88)
	st.border_color = Color(0.2, 0.9, 0.6, 0.9)
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", st)
	_hud_layer.add_child(panel)

	var vbox := VBoxContainer.new()
	panel.add_child(vbox)

	_status_label = Label.new()
	_status_label.text = "[AUTONOMOUS AGENT ONLINE]"
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.6))
	vbox.add_child(_status_label)

	_action_label = Label.new()
	_action_label.text = "Initializing AI Autopilot..."
	_action_label.add_theme_font_size_override("font_size", 14)
	_action_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	vbox.add_child(_action_label)


func _physics_process(delta: float) -> void:
	if main == null or player == null:
		return

	# Release synthesized corridor walk key once we leave corridor mode
	if main.mode != main.Mode.CORRIDOR and _corridor_walking:
		Input.action_release("move_up")
		_corridor_walking = false

	# Dismiss blocking modals (cutscenes, item inspection, dialogue, endings)
	if main.get("cutscene_mgr") and main.cutscene_mgr.visible:
		main.cutscene_mgr._step_idx += 1
		main.cutscene_mgr._present_step()
		return
	if main.get("item_inspection") and main.item_inspection.visible:
		main.item_inspection._on_confirm_pressed()
		return
	if main.dialogue and main.dialogue.open:
		main.dialogue.advance()
		return
	if main.mode == main.Mode.ENDING:
		main._on_accept()
		return

	# Handle Corridor mode (between stages)
	if main.mode == main.Mode.CORRIDOR:
		_process_corridor(delta)
		return

	if main.mode != main.Mode.PLAYING or main.stage == null:
		return

	_status_label.text = "[AI AUTOPILOT] Stage %d // Evidence: %d / 9 // Bat: %d%%" % [
		main.stage_number, Evidence.count(), int(CameraState.battery)
	]

	# 1. Threat Evasion: Check nearby threats (all stage.threats are hostile)
	var threats: Array = main.stage.threats
	var near_threat: Node2D = null
	var nearest_dist := 180.0
	for t in threats:
		if is_instance_valid(t):
			var d: float = player.global_position.distance_to(t.global_position)
			if d < nearest_dist:
				nearest_dist = d
				near_threat = t

	if near_threat:
		_handle_threat_evasion(near_threat, delta)
		return
	elif player.is_hiding:
		player.toggle_hide()

	# 2. Battery Pickups if low
	var pickups: Array = main.stage.pickups()
	if CameraState.battery < 40.0 and not pickups.is_empty():
		var p_pos: Vector2 = pickups[0]
		_action_label.text = "Target: Low Battery -> Moving to Battery Pickup"
		_steer_towards(p_pos, true, delta)
		return

	# 3. Solve Stage 3 photo puzzle in exact required order
	if main.stage.data.has("puzzle") and not main.stage.puzzle_done:
		var order: Array = main.stage.data.puzzle.order
		if main.stage.puzzle_progress < order.size():
			var needed_idx: int = order[main.stage.puzzle_progress]
			for a in main.stage.anomalies:
				if is_instance_valid(a) and a.kind == "frame" and a.puzzle_index == needed_idx:
					_action_label.text = "Target: Puzzle Frame %d (%d/%d)" % [needed_idx, main.stage.puzzle_progress + 1, order.size()]
					_handle_anomaly_hunt(a, delta)
					return

	# 4. Evidence Gathering: Find nearest capturable non-frame anomaly whose requirements are met
	var target_anomaly: Node2D = null
	var best_anom_dist := INF
	for a in main.stage.anomalies:
		if is_instance_valid(a) and a.kind != "frame" and a.can_capture() and (a.req <= 0 or Evidence.count() >= a.req):
			var d: float = player.global_position.distance_to(a.global_position)
			if d < best_anom_dist:
				best_anom_dist = d
				target_anomaly = a

	if target_anomaly:
		_handle_anomaly_hunt(target_anomaly, delta)
		return

	# 5. Move to Stage Exit
	var exit_rect: Rect2 = main.stage.data.exit
	var exit_center: Vector2 = exit_rect.get_center()
	_action_label.text = "Target: Stage Complete -> Navigating to Exit Door"
	if CameraState.raised:
		CameraState.set_raised(false)
	_steer_towards(exit_center, true, delta)


func _handle_threat_evasion(threat: Node2D, delta: float) -> void:
	var dist: float = player.global_position.distance_to(threat.global_position)
	_action_label.text = "DANGER! Threat detected (Dist: %d) -> EVADING" % int(dist)

	var spots := get_tree().get_nodes_in_group("hiding_spot")
	for s in spots:
		var s_pos: Vector2 = (s as Node2D).global_position
		if player.global_position.distance_to(s_pos) < 60.0 and not player.is_hiding:
			_steer_towards(s_pos, true, delta)
			if player.global_position.distance_to(s_pos) < 25.0:
				player.toggle_hide()
				_action_label.text = "HIDING IN LOCKER // Waiting for threat to pass..."
				return

	if CameraState.raised:
		CameraState.set_raised(false)
	var away_dir := (player.global_position - threat.global_position).normalized()
	var flee_target := player.global_position + away_dir * 100.0
	_steer_towards(flee_target, true, delta)


func _handle_anomaly_hunt(anomaly: Node2D, delta: float) -> void:
	var dist: float = player.global_position.distance_to(anomaly.global_position)

	if dist > 110.0:
		_action_label.text = "Tracking Anomaly '%s' (Dist: %d) -> Approaching" % [anomaly.evidence_id if anomaly.evidence_id != "" else anomaly.kind, int(dist)]
		if CameraState.raised and dist > 160.0:
			CameraState.set_raised(false)
		_steer_towards(anomaly.global_position, true, delta)
		_photo_wait = 0.0
	else:
		_action_label.text = "In Photo Range -> Engaging Camcorder Night Vision"
		if not CameraState.raised:
			CameraState.set_raised(true)
			_photo_wait = 0.0

		_photo_wait += delta
		_steer_towards(anomaly.global_position, false, delta)

		if _photo_wait >= 0.45:
			_action_label.text = "SNAPPING PHOTO OF ANOMALY -> [EVIDENCE CAPTURED]"
			if photographer and photographer.has_method("take_photo"):
				photographer.take_photo()
			_photo_wait = 0.0
			CameraState.set_raised(false)


func _steer_towards(target: Vector2, run: bool, _delta: float) -> void:
	var diff := target - player.global_position
	if diff.length() < 6.0:
		player.velocity = Vector2.ZERO
		return

	var desired_dir := diff.normalized()

	# Basic wall avoidance
	var test_pos := player.global_position + desired_dir * 20.0
	if main.stage and main.stage.data:
		for w in main.stage.data.walls:
			var wr: Rect2 = w as Rect2
			if wr.grow(16.0).has_point(test_pos):
				var normal := (player.global_position - wr.get_center()).normalized()
				desired_dir = (desired_dir + normal * 1.5).normalized()
				break

	if main.get("fp_view") and main.fp_view.active:
		main.fp_view.target_view_angle = desired_dir.angle()

	var spd := Movement.speed(run, CameraState.raised)
	player.velocity = desired_dir * spd
	player.move_and_slide()


func _process_corridor(_delta: float) -> void:
	_status_label.text = "[AI AUTOPILOT] Haunted Palace Corridor Transition"
	_action_label.text = "Walking forward down the corridor..."

	if not _corridor_walking:
		Input.action_press("move_up")
		_corridor_walking = true

	if main.corridor and main.corridor.ghost_alive:
		var gap: float = CorridorRules.GHOST_Z - main.corridor.z
		if gap >= 2.5 and gap <= 9.0:
			CameraState.set_raised(true)
			main.corridor.take_photo()
			CameraState.set_raised(false)
