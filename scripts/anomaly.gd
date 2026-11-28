extends Node2D
## Something only the camcorder can see. Hidden in normal view, shown while raised.
## kind: figure (a presence), note (readable text), object (key evidence), frame (puzzle photo).

## Emitted by puzzle frames when photographed. The stage tracks the order.
signal picked(index: int)

## Key evidence id from Evidence.KEY_ITEMS. Empty means no key item.
@export var evidence_id := ""
## Harmless anomalies are fake-outs. They can be photographed but give no evidence.
@export var harmless := false

var kind := "figure"
var note := ""
var label := ""
var puzzle_index := -1
## Evidence needed in the case file before this can be captured (the recreated original photo).
var req := 0
var captured := false


func _ready() -> void:
	add_to_group("anomaly")
	visible = CameraState.raised
	CameraState.raised_changed.connect(_on_raised)
	queue_redraw()


func _on_raised(r: bool) -> void:
	visible = r


## Applies one anomaly entry from StageData.
func configure(d: Dictionary) -> void:
	evidence_id = d.id
	harmless = d.harmless
	kind = d.kind
	note = d.note
	label = d.label
	puzzle_index = d.puzzle
	req = d.req
	captured = evidence_id != "" and Evidence.has_item(evidence_id)


func can_capture() -> bool:
	return kind == "frame" or not captured


## Returns true if this photo captured something.
func capture() -> bool:
	if kind == "frame":
		picked.emit(puzzle_index)
		return true
	if captured:
		return false
	if req > 0 and Evidence.count() < req:
		CameraState.note.emit("THE PHOTOGRAPH CANNOT BE RECREATED YET. SOMETHING IS STILL MISSING.")
		return false
	captured = true
	if evidence_id != "" and not harmless and Evidence.collect(evidence_id):
		CameraState.impact.emit(0.35)
		CameraState.note.emit("EVIDENCE: %s\n%s" % [Evidence.NAMES[evidence_id], note])
	elif note != "":
		CameraState.note.emit(note)
	queue_redraw()
	return true


func _draw() -> void:
	var col := Color(0.55, 0.9, 0.7, 0.9) if not captured else Color(0.4, 0.5, 0.45, 0.5)
	match kind:
		"note":
			draw_rect(Rect2(-8, -10, 16, 20), col)
			for y in [-5.0, 0.0, 5.0]:
				draw_line(Vector2(-5, y), Vector2(5, y), Color(0, 0, 0, 0.7), 1.0)
		"object":
			draw_rect(Rect2(-9, -7, 18, 14), col)
			draw_rect(Rect2(-9, -7, 18, 14), Color(0, 0, 0, 0.7), false, 1.0)
			draw_circle(Vector2.ZERO, 3.0, Color(0.95, 0.2, 0.2, 0.9 if not captured else 0.3))
		"frame":
			draw_rect(Rect2(-16, -20, 32, 40), col, false, 3.0)
			draw_rect(Rect2(-12, -16, 24, 32), Color(0.1, 0.2, 0.15, 0.6))
			draw_string(ThemeDB.fallback_font, Vector2(-12, 6), label, HORIZONTAL_ALIGNMENT_CENTER, 24, 14, col)
		_:
			draw_rect(Rect2(-7, -16, 14, 32), col)
			draw_circle(Vector2(0, -20), 7.0, col)
			draw_circle(Vector2(-2.5, -21), 1.6, Color(0, 0, 0, 1))
			draw_circle(Vector2(2.5, -21), 1.6, Color(0, 0, 0, 1))
