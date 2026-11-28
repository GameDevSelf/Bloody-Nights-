extends Node
## Autoload. Plays the synthesized sounds. Gameplay only emits signals (CameraState.sound,
## CameraState.impact, CameraState.photo_taken, NoiseBus.made); this node turns them into audio.

const POOL := 8

var _cache := {}
var _players: Array = []
var _next := 0
var _drone: AudioStreamPlayer
var _heart: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_drone = _looper("drone", -22.0)
	_heart = _looper("heartbeat", -8.0)
	CameraState.sound.connect(_on_sound)
	CameraState.photo_taken.connect(func(_h: bool) -> void: play("shutter", -4.0))
	CameraState.impact.connect(func(a: float) -> void:
		if a >= 0.3:
			play("thump", lerpf(-12.0, 0.0, a), a))
	CameraState.raised_changed.connect(func(_r: bool) -> void: play("blip", -14.0))
	NoiseBus.made.connect(_on_noise)
	_drone.play()


func _looper(id: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = SoundSynth.stream(SoundSynth.drone() if id == "drone" else SoundSynth.heartbeat(), true)
	p.volume_db = db
	add_child(p)
	return p


func _bytes(id: String, arg: float) -> PackedByteArray:
	match id:
		"shutter": return SoundSynth.shutter()
		"thump": return SoundSynth.thump(arg)
		"footstep": return SoundSynth.footstep()
		"blip": return SoundSynth.blip()
		"pickup": return SoundSynth.pickup()
		"glass": return SoundSynth.glass()
		"creak": return SoundSynth.creak()
		"stinger": return SoundSynth.stinger()
		"door": return SoundSynth.door()
		"bell": return SoundSynth.bell()
		"static": return SoundSynth.radio_static()
		"type": return SoundSynth.blip(1320.0, 0.02)
	return PackedByteArray()


func play(id: String, db: float = 0.0, arg: float = 1.0) -> void:
	if not CameraState.sound_on:
		return
	var key := "%s_%d" % [id, int(arg * 4.0)]
	if not _cache.has(key):
		var b := _bytes(id, arg)
		if b.is_empty():
			return
		_cache[key] = SoundSynth.stream(b)
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % POOL
	p.stream = _cache[key]
	p.volume_db = db
	p.play()


func _on_sound(id: String) -> void:
	match id:
		"chase_on":
			if CameraState.sound_on:
				_heart.play()
		"chase_off":
			_heart.stop()
		"stinger":
			play("stinger", 0.0)
		"glass":
			play("glass", -2.0)
		"creak":
			play("creak", -8.0)
		"static":
			play("static", -12.0)
		_:
			play(id, -6.0)


func _on_noise(_origin: Vector2, radius: float) -> void:
	if radius == NoiseRules.RADIUS_PHOTO:
		return
	play("footstep", lerpf(-24.0, -10.0, clampf(radius / NoiseRules.RADIUS_RUN, 0.0, 1.0)))


## Mute toggle used by the pause menu.
func apply_mute() -> void:
	if CameraState.sound_on:
		if not _drone.playing:
			_drone.play()
	else:
		_drone.stop()
		_heart.stop()
