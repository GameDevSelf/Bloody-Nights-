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
var _target_pos: Vector2 = Vector2.ZERO
var _current_target_name := "INIT"
var _action_cooldown := 0.0
var _photo_wait := 0.0
var _is_fleeing := false
var _corridor_step := 0.0


func _ready() -> void:
	_setup_hud()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout

	player = main.get_node("Player") as CharacterBody2D
	photographer = main.get_node("Player/Photographer")

	_status_label.text = "[AUTONOMOUS AGENT ONLINE] Initiating Investigation..."
	_action_label.text = "Bypassing Menu -> Starting Game"

	# Launch new game
	main.start_new_game()
	await get_tree().create_timer(0.8).timeout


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

	# Handle Corridor mode (between stages)
	if main.mode == main.Mode.CORRIDOR:
		_process_corridor(delta)
		return

	# Handle Dialogue or screens blocking
	if main.dialogue and main.dialogue.open:
		main.dialogue.advance()
		return

	if main.mode != main.Mode.PLAYING or main.stage == null:
		return

	_status_label.text = "[AI AUTOPILOT] Stage %d // Evidence: %d / 9 // Bat: %d%%" % [
		main.stage_number, Evidence.count(), int(CameraState.battery)
	]

	# 1. Threat Evasion: Check nearby threats
	var threats: Array = main.stage.threats
	var near_threat: Node2D = null
	for t in threats:
		if is_instance_valid(t) and not t.harmless:
			var d: float = player.global_position.distance_to(t.global_position)
			if d < 180.0:
				near_threat = t
				break

	if near_threat:
		_handle_threat_evasion(near_threat, delta)
		return
	elif player.is_hiding:
		player.toggle_hide()

	# 2. Evidence Gathering: Find next capturable anomaly
	var target_anomaly: Node2D = null
	for a in main.stage.anomalies:
		if is_instance_valid(a) and a.can_capture():
			target_anomaly = a
			break

	if target_anomaly:
		_handle_anomaly_hunt(target_anomaly, delta)
		return

	# 3. Battery Pickups if low
	if CameraState.battery < 40.0 and not main.stage._pickups.is_empty():
		var p_pos: Vector2 = main.stage._pickups[0]
		_action_label.text = "Target: Low Battery -> Moving to Battery Pickup"
		_steer_towards(p_pos, true, delta)
		return

	# 4. Puzzle solve if present
	if main.stage.data.has("puzzle") and not main.stage.puzzle_done:
		_action_label.text = "Target: Stage Puzzle -> Solving photo sequence"
		# Photograph puzzle anomaly
		for a in main.stage.anomalies:
			if a.kind == "puzzle":
				_handle_anomaly_hunt(a, delta)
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

	# If hiding spot nearby, hide!
	var spots := get_tree().get_nodes_in_group("hiding_spot")
	for s in spots:
		var s_pos: Vector2 = (s as Node2D).global_position
		if player.global_position.distance_to(s_pos) < 60.0 and not player.is_hiding:
			_steer_towards(s_pos, true, delta)
			if player.global_position.distance_to(s_pos) < 25.0:
				player.toggle_hide()
				_action_label.text = "HIDING IN LOCKER // Waiting for threat to pass..."
				return

	# Otherwise run away from threat
	if CameraState.raised:
		CameraState.set_raised(false)
	var away_dir := (player.global_position - threat.global_position).normalized()
	var flee_target := player.global_position + away_dir * 100.0
	_steer_towards(flee_target, true, delta)


func _handle_anomaly_hunt(anomaly: Node2D, delta: float) -> void:
	var dist: float = player.global_position.distance_to(anomaly.global_position)

	if dist > 110.0:
		_action_label.text = "Tracking Anomaly '%s' (Dist: %d) -> Approaching" % [anomaly.evidence_id, int(dist)]
		if CameraState.raised and dist > 160.0:
			CameraState.set_raised(false)
		_steer_towards(anomaly.global_position, true, delta)
		_photo_wait = 0.0
	else:
		# In photo range!
		_action_label.text = "In Photo Range -> Engaging Camcorder Night Vision"
		if not CameraState.raised:
			CameraState.set_raised(true)
			_photo_wait = 0.0

		_photo_wait += delta
		# Small adjustment to face anomaly directly
		var aim_target := anomaly.global_position
		_steer_towards(aim_target, false, delta)

		# Wait a fraction of a second for camera focus
		if _photo_wait >= 0.45:
			_action_label.text = "SNAPPING PHOTO OF ANOMALY -> [EVIDENCE CAPTURED]"
			if photographer and photographer.has_method("take_photo"):
				photographer.take_photo()
			_photo_wait = 0.0
			CameraState.set_raised(false)


func _steer_towards(target: Vector2, run: bool, delta: float) -> void:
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
				# Steer perpendicularly around wall
				var normal := (player.global_position - wr.get_center()).normalized()
				desired_dir = (desired_dir + normal * 1.5).normalized()
				break

	var spd := Movement.speed(run, CameraState.raised)
	player.velocity = desired_dir * spd
	player.move_and_slide()


func _process_corridor(delta: float) -> void:
	_status_label.text = "[AI AUTOPILOT] Haunted Palace Corridor Transition"
	_action_label.text = "Navigating royal hallway past weeping portraits..."

	# Synthesize forward movement key for corridor
	Input.action_press("move_right")
	_corridor_step += delta
	if _corridor_step > 5.0:
		_corridor_step = 0.0
