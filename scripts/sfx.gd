extends Node
## Autoload. Plays synthesized sound effects with layered audio pack samples.
## Gameplay emits signals (CameraState.sound, CameraState.impact, CameraState.photo_taken, NoiseBus.made);
## this node turns them into immersive horror audio.

const POOL := 8

var _cache := {}
var _players: Array = []
var _next := 0
var _drone: AudioStreamPlayer
var _heart: AudioStreamPlayer
var _bgm: AudioStreamPlayer
var _sample_cache := {}

const SAMPLE_PATHS := {
	"ambient_wind": "res://assets/audio/horror_sfx_vol_1/ambient_wind.ogg",
	"monster_growl": "res://assets/audio/horror_sfx_vol_1/monster_growl.ogg",
	"creaking_door": "res://assets/audio/horror_sfx_vol_1/creaking_door.ogg",
	"footstep_concrete": "res://assets/audio/horror_sfx_vol_1/concrete_footsteps.ogg",
	"footstep_carpet": "res://assets/audio/horror_sfx_vol_1/carpet_footstep.ogg",
	"footstep_metal": "res://assets/audio/horror_sfx_vol_1/metal_footsteps.ogg",
	"footstep_wood": "res://assets/audio/horror_sfx_vol_2/wooden_footsteps.ogg",
	"footstep_gravel": "res://assets/audio/horror_sfx_vol_2/gravel_footsteps.ogg",
	"sp_lost": "res://assets/audio/horrorsp/sp-lost.ogg",
	"sp_room": "res://assets/audio/horrorsp/sp-theroom.ogg",
	"sp_conjuring": "res://assets/audio/horrorsp/sp-conjuring.ogg",
	"sp_horroraction": "res://assets/audio/horrorsp/sp-horroraction.ogg",
	"sp_typewriter": "res://assets/audio/horrorsp/sp-typewriter.ogg",
	"sp_dontlookback": "res://assets/audio/horrorsp/sp-dontlookback.ogg"
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_drone = _looper("drone", -22.0)
	_heart = _looper("heartbeat", -8.0)
	_bgm = AudioStreamPlayer.new()
	_bgm.volume_db = -16.0
	add_child(_bgm)

	CameraState.sound.connect(_on_sound)
	CameraState.photo_taken.connect(func(_h: bool) -> void: play("shutter", -4.0))
	CameraState.impact.connect(func(a: float) -> void:
		if a >= 0.3:
			play("thump", lerpf(-12.0, 0.0, a), a))
	CameraState.raised_changed.connect(func(_r: bool) -> void: play("blip", -14.0))
	NoiseBus.made.connect(_on_noise)
	_drone.play()
	_play_stage_ambience()


func _play_stage_ambience() -> void:
	var amb: AudioStream = _load_sample("sp_lost")
	if amb and CameraState.sound_on:
		_bgm.stream = amb
		_bgm.play()


func _load_sample(id: String) -> AudioStream:
	if _sample_cache.has(id):
		return _sample_cache[id]
	if SAMPLE_PATHS.has(id):
		var res_path: String = SAMPLE_PATHS[id]
		if ResourceLoader.exists(res_path):
			var stream = load(res_path)
			_sample_cache[id] = stream
			return stream
	return null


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


func play_sample(sample_id: String, db: float = 0.0) -> void:
	if not CameraState.sound_on:
		return
	var stream := _load_sample(sample_id)
	if stream:
		var p: AudioStreamPlayer = _players[_next]
		_next = (_next + 1) % POOL
		p.stream = stream
		p.volume_db = db
		p.play()


func _on_sound(id: String) -> void:
	match id:
		"chase_on":
			if CameraState.sound_on:
				_heart.play()
				var chase_stem := _load_sample("sp_horroraction")
				if chase_stem and not _bgm.playing:
					_bgm.stream = chase_stem
					_bgm.volume_db = -12.0
					_bgm.play()
		"chase_off":
			_heart.stop()
			if _bgm.playing:
				var amb := _load_sample("sp_lost")
				if amb:
					_bgm.stream = amb
					_bgm.volume_db = -16.0
					_bgm.play()
		"stinger":
			play("stinger", 0.0)
			play_sample("monster_growl", -4.0)
		"glass":
			play("glass", -2.0)
		"creak":
			play("creak", -8.0)
			play_sample("creaking_door", -6.0)
		"door":
			play("door", -4.0)
			play_sample("creaking_door", -8.0)
		"static":
			play("static", -12.0)
		_:
			play(id, -6.0)


func _on_noise(_origin: Vector2, radius: float) -> void:
	if radius == NoiseRules.RADIUS_PHOTO:
		return
	var vol_db := lerpf(-24.0, -10.0, clampf(radius / NoiseRules.RADIUS_RUN, 0.0, 1.0))
	play("footstep", vol_db)
	if radius >= NoiseRules.RADIUS_RUN:
		play_sample("footstep_concrete", vol_db - 4.0)


## Mute toggle used by the pause menu.
func apply_mute() -> void:
	if CameraState.sound_on:
		if not _drone.playing:
			_drone.play()
		if not _bgm.playing:
			_bgm.play()
	else:
		_drone.stop()
		_heart.stop()
		_bgm.stop()
