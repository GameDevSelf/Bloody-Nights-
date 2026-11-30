class_name SoundSynth
extends RefCounted
## All game sound is generated here: 16-bit mono PCM, no audio files. Each function returns
## raw bytes; `stream()` wraps them for playback. Pure maths, so it is unit tested.

const RATE := 22050

const SAMPLE_PATHS := {
	"ambient_wind": "res://assets/audio/horror_sfx_vol_1/Ambient Wind/Ambient Wind (1).mp3",
	"monster_growl": "res://assets/audio/horror_sfx_vol_1/Monster Growl/Monster Growl (1).mp3",
	"creaking_door": "res://assets/audio/horror_sfx_vol_1/Creaking Door/Creaking Door (1).mp3",
	"footstep_concrete": "res://assets/audio/horror_sfx_vol_1/Concrete Footsteps/Concrete Footsteps (1).mp3",
	"footstep_carpet": "res://assets/audio/horror_sfx_vol_1/Carpet Footstep/Carpet Footstep (1).mp3",
	"footstep_metal": "res://assets/audio/horror_sfx_vol_1/Metal Footsteps/Metal Footsteps (1).mp3",
	"footstep_wood": "res://assets/audio/horror_sfx_vol_2/Wooden Foosteps/Wooden Foosteps (1).mp3",
	"footstep_gravel": "res://assets/audio/horror_sfx_vol_2/Gravel Footsteps/Gravel Footsteps (1).mp3",
	"sp_lost": "res://assets/audio/horrorsp/sp-lost.ogg",
	"sp_room": "res://assets/audio/horrorsp/sp-theroom.ogg",
	"sp_conjuring": "res://assets/audio/horrorsp/sp-conjuring.ogg",
	"sp_horroraction": "res://assets/audio/horrorsp/sp-horroraction.ogg",
	"sp_typewriter": "res://assets/audio/horrorsp/sp-typewriter.ogg",
	"sp_dontlookback": "res://assets/audio/horrorsp/sp-dontlookback.ogg"
}


static func _samples(seconds: float) -> int:
	return int(seconds * RATE)


static func _pack(buf: Array) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(buf.size() * 2)
	for i in buf.size():
		out.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 30000.0))
	return out


## Noise that does not repeat per call.
static func _noise(rng: RandomNumberGenerator) -> float:
	return rng.randf() * 2.0 - 1.0


static func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 1013
	return r


static func shutter() -> PackedByteArray:
	var r := _rng()
	var buf := []
	for i in _samples(0.18):
		var t := float(i) / RATE
		var click := _noise(r) * exp(-t * 90.0)
		var second := _noise(r) * exp(-(t - 0.09) * 110.0) if t > 0.09 else 0.0
		buf.append((click + second) * 0.6)
	return _pack(buf)


static func thump(power: float = 1.0) -> PackedByteArray:
	var buf := []
	for i in _samples(0.5):
		var t := float(i) / RATE
		var f := 70.0 - 40.0 * t
		buf.append(sin(TAU * f * t) * exp(-t * 7.0) * clampf(power, 0.2, 1.0))
	return _pack(buf)


static func footstep() -> PackedByteArray:
	var r := _rng()
	var buf := []
	var lp := 0.0
	for i in _samples(0.12):
		var t := float(i) / RATE
		lp += (_noise(r) - lp) * 0.18
		buf.append(lp * exp(-t * 34.0) * 1.4)
	return _pack(buf)


static func blip(freq: float = 880.0, seconds: float = 0.05) -> PackedByteArray:
	var buf := []
	for i in _samples(seconds):
		var t := float(i) / RATE
		buf.append(sin(TAU * freq * t) * (1.0 - t / seconds) * 0.35)
	return _pack(buf)


static func pickup() -> PackedByteArray:
	var buf := []
	for i in _samples(0.3):
		var t := float(i) / RATE
		var f := 660.0 if t < 0.12 else 990.0
		buf.append(sin(TAU * f * t) * exp(-fmod(t, 0.12) * 14.0) * 0.4)
	return _pack(buf)


static func glass() -> PackedByteArray:
	var r := _rng()
	var buf := []
	for i in _samples(0.7):
		var t := float(i) / RATE
		var shards := _noise(r) * exp(-t * 9.0)
		var ring := sin(TAU * 3100.0 * t) * exp(-t * 14.0) * 0.4
		buf.append((shards + ring) * 0.55)
	return _pack(buf)


static func creak() -> PackedByteArray:
	var buf := []
	var phase := 0.0
	for i in _samples(0.9):
		var t := float(i) / RATE
		phase += TAU * (90.0 + 60.0 * sin(t * 5.0) + 30.0 * t) / RATE
		var saw := fmod(phase / TAU, 1.0) * 2.0 - 1.0
		buf.append(saw * sin(PI * t / 0.9) * 0.3)
	return _pack(buf)


static func stinger() -> PackedByteArray:
	var r := _rng()
	var buf := []
	for i in _samples(1.1):
		var t := float(i) / RATE
		var s := (sin(TAU * 311.0 * t) + sin(TAU * 329.6 * t) + sin(TAU * 466.0 * t)) / 3.0
		var n := _noise(r) * 0.6
		buf.append((s * 0.7 + n) * exp(-t * 3.2))
	return _pack(buf)


static func door() -> PackedByteArray:
	var buf := []
	for i in _samples(0.6):
		var t := float(i) / RATE
		buf.append(sin(TAU * (110.0 - 60.0 * t) * t) * exp(-t * 5.0) * 0.8)
	return _pack(buf)


## Clock tower bell chime (10:13 PM anomaly toll)
static func bell() -> PackedByteArray:
	var buf := []
	for i in _samples(2.0):
		var t := float(i) / RATE
		var s := sin(TAU * 130.8 * t) * exp(-t * 1.5) * 0.55 \
			+ sin(TAU * 261.6 * t) * exp(-t * 2.2) * 0.3 \
			+ sin(TAU * 392.0 * t) * exp(-t * 3.5) * 0.15 \
			+ sin(TAU * 523.2 * t) * exp(-t * 4.8) * 0.08
		buf.append(s * 0.75)
	return _pack(buf)


## One second, loopable: two thumps. Frequencies give whole cycles so the loop has no click.
static func heartbeat() -> PackedByteArray:
	var buf := []
	for i in _samples(1.0):
		var t := float(i) / RATE
		var a := sin(TAU * 50.0 * t) * exp(-t * 18.0)
		var u := t - 0.28
		var b := sin(TAU * 50.0 * t) * exp(-u * 20.0) * 0.8 if u > 0.0 else 0.0
		buf.append((a + b) * 0.9)
	return _pack(buf)


## Radio static hiss: Silent Hill proximity alert.
static func radio_static(seconds: float = 0.5) -> PackedByteArray:
	var r := _rng()
	var buf := []
	for i in _samples(seconds):
		var t := float(i) / RATE
		var n := _noise(r) * (0.6 + 0.4 * sin(TAU * 12.0 * t))
		buf.append(n * 0.4)
	return _pack(buf)


## Four seconds, loopable. 55 Hz and 82.5 Hz both fit a whole number of cycles in 4 s.
static func drone() -> PackedByteArray:
	var buf := []
	for i in _samples(4.0):
		var t := float(i) / RATE
		var s := sin(TAU * 55.0 * t) * 0.55 + sin(TAU * 82.5 * t) * 0.3 + sin(TAU * 0.5 * t) * 0.1
		buf.append(s * 0.5)
	return _pack(buf)


static func stream(bytes: PackedByteArray, loop: bool = false) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = bytes.size() / 2
	return w


static func peak(bytes: PackedByteArray) -> int:
	var m := 0
	for i in range(0, bytes.size() - 1, 2):
		m = maxi(m, absi(bytes.decode_s16(i)))
	return m
