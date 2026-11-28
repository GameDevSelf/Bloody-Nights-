extends Node2D
## Something only the camcorder can see. Hidden in normal view, shown while raised.
## Photographing it collects its evidence item (if it has one).

## Key evidence id from Evidence.KEY_ITEMS. Empty means a plain anomaly with no key item.
@export var evidence_id := ""
## Harmless anomalies are fake-outs (phase 3). They can be photographed but give no evidence.
@export var harmless := false

var captured := false


func _ready() -> void:
	add_to_group("anomaly")
	visible = CameraState.raised
	CameraState.raised_changed.connect(func(r: bool) -> void: visible = r)


## Returns true if this photo captured the anomaly for the first time.
func capture() -> bool:
	if captured:
		return false
	captured = true
	if evidence_id != "" and not harmless:
		Evidence.collect(evidence_id)
	queue_redraw()
	return true


func _draw() -> void:
	var col := Color(0.55, 0.9, 0.7, 0.9) if not captured else Color(0.4, 0.5, 0.45, 0.5)
	# Placeholder figure: a tall pale shape with dark eye holes (see ideas/art-references.md).
	draw_rect(Rect2(-7, -16, 14, 32), col)
	draw_circle(Vector2(0, -20), 7.0, col)
	draw_circle(Vector2(-2.5, -21), 1.6, Color(0, 0, 0, 1))
	draw_circle(Vector2(2.5, -21), 1.6, Color(0, 0, 0, 1))
