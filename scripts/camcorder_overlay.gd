extends CanvasLayer
## Camcorder view: night-vision shader plus the recording HUD. Shown only while raised.

@onready var _filter: ColorRect = $Filter
@onready var _hud: Control = $Hud
@onready var _rec: Label = $Hud/Rec
@onready var _battery: Label = $Hud/Battery
@onready var _evidence: Label = $Hud/Evidence
@onready var _flash: ColorRect = $PhotoFlash
@onready var _message: Label = $Message

var _msg_tween: Tween

const LOW_BATTERY := 15.0

var _timecode := 0.0
var _mat: ShaderMaterial


func _ready() -> void:
	_mat = _filter.material as ShaderMaterial
	CameraState.raised_changed.connect(_on_raised_changed)
	CameraState.battery_changed.connect(_on_battery_changed)
	CameraState.photo_taken.connect(_on_photo_taken)
	CameraState.note.connect(_on_note)
	Evidence.changed.connect(_on_evidence_changed)
	_on_raised_changed(CameraState.raised)
	_on_battery_changed(CameraState.battery)
	_on_evidence_changed(Evidence.count(), Evidence.total())


func _process(delta: float) -> void:
	if not CameraState.raised:
		return
	_timecode += delta
	# Low battery: the picture flickers.
	_filter.modulate.a = 1.0 if CameraState.battery >= LOW_BATTERY else 0.7 + 0.3 * absf(sin(_timecode * 23.0))
	var m := int(_timecode / 60.0)
	var s := int(_timecode) % 60
	var f := int((_timecode - floorf(_timecode)) * 100.0)
	_rec.text = "REC  %02d:%02d:%02d" % [m, s, f]


func _on_raised_changed(raised: bool) -> void:
	_filter.visible = raised
	_hud.visible = raised


func _on_battery_changed(value: float) -> void:
	_battery.text = "BAT %d%%" % int(round(value))
	# The lit circle shrinks as the battery runs low.
	var t := clampf(value / CameraState.BATTERY_MAX, 0.0, 1.0)
	_mat.set_shader_parameter("vignette_radius", lerpf(0.4, 0.75, t))


func _on_evidence_changed(found: int, total: int) -> void:
	_evidence.text = "EVIDENCE %d / %d" % [found, total]


func _on_photo_taken(_hit: bool) -> void:
	# Short white flash for the freeze-frame feel, then fade.
	_flash.modulate.a = 0.85
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.25)


func _on_note(text: String) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	# A small eased pop so a new message reads as an event.
	_message.pivot_offset = _message.size / 2.0
	_message.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(_message, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _msg_tween:
		_msg_tween.kill()
	_msg_tween = create_tween()
	_msg_tween.tween_property(_message, "modulate:a", 0.0, 1.0).set_delay(3.5)
