extends Node
## Camcorder state: raised or lowered, and the battery.
## Autoload as CameraState. See ideas/camera-pov.md.

const ProximityRulesRef = preload("res://scripts/proximity_rules.gd")
const ConfigMgrRef = preload("res://scripts/config_mgr.gd")

signal raised_changed(raised: bool)
signal battery_changed(value: float)
## hit is true when the photo captured a new anomaly.
signal photo_taken(hit: bool)
## A line of text for the HUD message (found notes, evidence, pickups).
signal note(text: String)
## Closed-caption audio cue line for accessibility HUD.
signal caption(text: String)
## Camera shake request, 0..1. Small for routine events, large for being caught.
signal sound(id: String)
signal impact(amount: float)

const BATTERY_MAX := 100.0
## Battery lost per second while the camcorder is raised. Tune in playtests.
const DRAIN_PER_SEC := 2.0

var raised := false
var battery := BATTERY_MAX
## true: press to raise, press again to lower. false: hold to raise.
var toggle_mode := true
## Sound effects and ambience on or off (pause menu).
var sound_on := true
var reduce_shake := false
## 0..1 closeness of the nearest threat. Set by the stage, see ProximityRules.
var proximity := 0.0
## 0..1 optical zoom level (W -> T).
var zoom_level := 0.0
## 0..1 cold spot strength for diegetic thermometer.
var cold_level := 0.0
## True when an uncaptured anomaly is inside PhotoRules.FRAME_RADIUS.
var target_locked := false
## Captured Polaroid thumbnails [{tex: ImageTexture, stage: int, label: String}]
var photo_album: Array = []


func set_raised(value: bool) -> void:
	if value and battery <= 0.0:
		return
	if value == raised:
		return
	raised = value
	raised_changed.emit(raised)


func add_battery(amount: float) -> void:
	battery = clampf(battery + amount, 0.0, BATTERY_MAX)
	battery_changed.emit(battery)
	if amount > 0.0:
		impact.emit(0.12)


func reset(start_battery: float = BATTERY_MAX) -> void:
	proximity = 0.0
	zoom_level = 0.0
	cold_level = 0.0
	target_locked = false
	set_raised(false)
	battery = clampf(start_battery, 0.0, BATTERY_MAX)
	battery_changed.emit(battery)


func _process(delta: float) -> void:
	if not raised:
		return
	var diff_drain: float = float(ConfigMgrRef.difficulty_mult().get("drain", 1.0))
	battery = maxf(0.0, battery - DRAIN_PER_SEC * diff_drain * ProximityRulesRef.drain_multiplier(proximity) * delta)
	battery_changed.emit(battery)
	if battery <= 0.0:
		sound.emit("static")
		caption.emit("[CAMCORDER BATTERY DEPLETED — TAPE EJECT]")
		set_raised(false)


func _unhandled_input(event: InputEvent) -> void:
	var main := get_node_or_null("/root/Main")
	if main != null:
		var m = main.get("mode")
		if m == main.Mode.TITLE or m == main.Mode.ENDING:
			return
	if event.is_action_pressed("camera_raise"):
		if toggle_mode:
			set_raised(not raised)
		else:
			set_raised(true)
	elif event.is_action_released("camera_raise") and not toggle_mode:
		set_raised(false)
