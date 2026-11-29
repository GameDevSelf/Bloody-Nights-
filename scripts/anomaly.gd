extends Node2D
## Something only the camcorder can see. Hidden in normal view, shown while raised.
## kind: figure (a presence), note (readable text), object (key evidence), frame (puzzle photo).

signal picked(index: int)

@export var evidence_id := ""
@export var harmless := false

var kind := "figure"
var note := ""
var label := ""
var puzzle_index := -1
var req := 0
var captured := false
var _sprite: Sprite2D
var _label_node: Label


func _ready() -> void:
	add_to_group("anomaly")
	visible = CameraState.raised
	CameraState.raised_changed.connect(_on_raised)
	_build_sprite()


func _on_raised(r: bool) -> void:
	visible = r


func configure(d: Dictionary) -> void:
	evidence_id = d.id
	harmless = d.harmless
	kind = d.kind
	note = d.note
	label = d.label
	puzzle_index = d.puzzle
	req = d.req
	captured = evidence_id != "" and Evidence.has_item(evidence_id)
	_update_appearance()


func _build_sprite() -> void:
	_sprite = Sprite2D.new()
	var tex_id := "char_ghost"
	match kind:
		"note": tex_id = "anomaly_note"
		"object": tex_id = "anomaly_object"
		"frame": tex_id = "anomaly_frame"
		_: tex_id = "char_ghost"
	_sprite.texture = Assets.get_tex(tex_id)
	_sprite.offset = Vector2(0, -12)
	add_child(_sprite)
	if kind == "frame" and label != "":
		_label_node = Label.new()
		_label_node.text = label
		_label_node.add_theme_font_size_override("font_size", 14)
		_label_node.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
		_label_node.set_anchors_preset(Control.PRESET_CENTER)
		_label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label_node.offset_left = -12
		_label_node.offset_top = -6
		add_child(_label_node)
	_update_appearance()


func _update_appearance() -> void:
	if _sprite == null:
		return
	if captured:
		_sprite.modulate = Color(0.5, 0.6, 0.55, 0.45)
	else:
		_sprite.modulate = Color(0.75, 1.0, 0.85, 0.95)


func can_capture() -> bool:
	return kind == "frame" or not captured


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
	_update_appearance()
	if evidence_id != "" and not harmless and Evidence.collect(evidence_id):
		CameraState.impact.emit(0.35)
		CameraState.note.emit("EVIDENCE: %s\n%s" % [Evidence.NAMES[evidence_id], note])
	elif note != "":
		CameraState.note.emit(note)
	return true
