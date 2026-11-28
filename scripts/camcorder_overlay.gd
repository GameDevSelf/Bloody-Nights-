extends CanvasLayer
## Camcorder view: night-vision shader plus the recording HUD. Shown only while raised.

@onready var _filter: ColorRect = $Filter
@onready var _hud: Control = $Hud
@onready var _rec: Label = $Hud/Rec
@onready var _battery: Label = $Hud/Battery
@onready var _evidence: Label = $Hud/Evidence
@onready var _flash: ColorRect = $PhotoFlash
@onready var _message: Label = $Hud/Message

var _timecode := 0.0
var _mat: ShaderMaterial


func _ready() -> void:
	_mat = _filter.material as ShaderMaterial
	CameraState.raised_changed.connect(_on_raised_changed)
	CameraState.battery_changed.connect(_on_battery_changed)
	CameraState.photo_taken.connect(_on_photo_taken)
	Evidence.changed.connect(_on_evidence_changed)
	_on_raised_changed(CameraState.raised)
	_on_battery_changed(CameraState.battery)
	_on_evidence_changed(Evidence.count(), Evidence.total())


func _process(delta: float) -> void:
	if not CameraState.raised:
		return
	_timecode += delta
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


func _on_photo_taken(hit: bool) -> void:
	# Short white flash for the freeze-frame feel, then fade.
	_flash.modulate.a = 0.85
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.25)
	_message.text = "SUBJECT CAPTURED" if hit else "NOTHING IN FRAME"
	_message.modulate.a = 1.0
	create_tween().tween_property(_message, "modulate:a", 0.0, 1.2).set_delay(0.6)
