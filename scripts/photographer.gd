extends Node
## Takes photos with the camcorder. Only works while the camera is raised.

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo"):
		take_photo()


## Photographs the nearest anomaly in frame. Returns true if one was captured.
func take_photo() -> bool:
	if not CameraState.raised:
		return false
	var player := get_parent() as Node2D
	NoiseBus.make(player.global_position, NoiseRules.RADIUS_PHOTO)
	var capturable: Array = []
	var positions: Array = []
	for a in get_tree().get_nodes_in_group("anomaly"):
		if a.can_capture():
			capturable.append(a)
			positions.append((a as Node2D).global_position)
	var anomalies := capturable
	var idx := PhotoRules.nearest_in_frame(player.global_position, positions)
	var hit := false
	if idx >= 0:
		hit = (anomalies[idx] as Node).capture()
	CameraState.impact.emit(0.3 if hit else 0.12)
	if idx < 0:
		CameraState.note.emit("NOTHING IN FRAME")
	CameraState.photo_taken.emit(hit)
	return hit
