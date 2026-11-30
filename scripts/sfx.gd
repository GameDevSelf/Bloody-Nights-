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
var _bgm_alt: AudioStreamPlayer
var _bgm_tween: Tween
var _sample_cache := {}

const ConfigMgrRef = preload("res://scripts/config_mgr.gd")
const SAMPLE_PATHS := SoundSynth.SAMPLE_PATHS


func _bgm_offset_db() -> float:
	var pct: float = float(ConfigMgrRef.get_val("sound", "bgm_volume", 80))
	if pct <= 0.0:
		return -60.0
	return linear_to_db(maxf(pct / 100.0, 0.0001))


func _se_offset_db() -> float:
	var pct: float = float(ConfigMgrRef.get_val("sound", "se_volume", 90))
	if pct <= 0.0:
		return -60.0
	return linear_to_db(maxf(pct / 100.0, 0.0001))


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
	_bgm_alt = AudioStreamPlayer.new()
	_bgm_alt.volume_db = -80.0
	add_child(_bgm_alt)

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
	p.volume_db = db + _se_offset_db()
	p.play()


func play_sample(sample_id: String, db: float = 0.0) -> void:
	if not CameraState.sound_on:
		return
	var stream := _load_sample(sample_id)
	if stream:
		var p: AudioStreamPlayer = _players[_next]
		_next = (_next + 1) % POOL
		p.stream = stream
		p.volume_db = db + _se_offset_db()
		p.play()


func _crossfade_bgm(stream: AudioStream, target_db: float) -> void:
	if stream == null or _bgm.stream == stream:
		return
	if _bgm_tween:
		_bgm_tween.kill()
	# Swap active player into _bgm_alt so we smoothly crossfade over 0.8s
	var old_p := _bgm
	_bgm = _bgm_alt
	_bgm_alt = old_p
	_bgm.stream = stream
	_bgm.volume_db = -50.0
	_bgm.play()
	_bgm_tween = create_tween()
	_bgm_tween.set_parallel(true)
	_bgm_tween.tween_property(_bgm, "volume_db", target_db, 0.8)
	_bgm_tween.tween_property(_bgm_alt, "volume_db", -55.0, 0.8)
	_bgm_tween.chain().tween_callback(func() -> void: _bgm_alt.stop())


func play_chime(step_idx: int) -> void:
	if not CameraState.sound_on:
		return
	var freqs := [523.25, 659.25, 783.99, 1046.5]
	var hz: float = freqs[clampi(step_idx, 0, freqs.size() - 1)]
	var bytes := SoundSynth.blip(hz, 0.22)
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % POOL
	p.stream = SoundSynth.stream(bytes)
	p.volume_db = -6.0 + _se_offset_db()
	p.play()


func _on_sound(id: String) -> void:
	match id:
		"chase_on":
			CameraState.caption.emit("[ENTITY SPOTTED YOU — HEARTBEAT RISING]")
			if CameraState.sound_on:
				_heart.volume_db = -8.0 + _se_offset_db()
				_heart.play()
				_crossfade_bgm(_load_sample("sp_horroraction"), -12.0 + _bgm_offset_db())
		"chase_off":
			_heart.stop()
			if CameraState.sound_on:
				_crossfade_bgm(_load_sample("sp_lost"), -16.0 + _bgm_offset_db())
		"stinger":
			CameraState.caption.emit("[DISTANT GROWL / STINGER]")
			play("stinger", 0.0)
			play_sample("monster_growl", -4.0)
		"glass":
			CameraState.caption.emit("[PORCELAIN SHATTERS]")
			play("glass", -2.0)
		"creak":
			CameraState.caption.emit("[HEAVY CREAKING NEARBY]")
			play("creak", -8.0)
			play_sample("creaking_door", -6.0)
		"door":
			CameraState.caption.emit("[TIMBER DOOR OPENS]")
			play("door", -4.0)
			play_sample("creaking_door", -8.0)
		"bell":
			CameraState.caption.emit("[CLOCK TOWER BELL TOLLS — 10:13 PM]")
			play("bell", -4.0)
		"static":
			play("static", -12.0)
		_:
			play(id, -6.0)


func _on_noise(origin: Vector2, radius: float) -> void:
	if radius == NoiseRules.RADIUS_PHOTO:
		return
	var vol_db := lerpf(-24.0, -10.0, clampf(radius / NoiseRules.RADIUS_RUN, 0.0, 1.0))
	var main := get_node_or_null("/root/Main")
	var dir_tag := ""
	if main and main.get("player") and origin != main.player.global_position:
		var rel := wrapf((origin - main.player.global_position).angle() - float(main.player.get("view_angle")), -PI, PI)
		dir_tag = " — LEFT" if rel < -0.35 else (" — RIGHT" if rel > 0.35 else " — AHEAD")
		if radius >= NoiseRules.RADIUS_WALK:
			CameraState.caption.emit("[FOOTSTEPS%s]" % dir_tag)
	play("footstep", vol_db)
	if radius >= NoiseRules.RADIUS_RUN:
		play_sample("footstep_concrete", vol_db - 4.0)


## Mute and live volume sync used by the pause menu and ConfigMgr.
func apply_mute() -> void:
	var bgm_off := _bgm_offset_db()
	_drone.volume_db = -22.0 + bgm_off
	_bgm.volume_db = -16.0 + bgm_off
	_heart.volume_db = -8.0 + _se_offset_db()
	if CameraState.sound_on:
		if not _drone.playing:
			_drone.play()
		if not _bgm.playing and _bgm.stream != null:
			_bgm.play()
	else:
		_drone.stop()
		_heart.stop()
		_bgm.stop()
