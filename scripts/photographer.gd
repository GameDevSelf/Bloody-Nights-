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
	var anomalies := get_tree().get_nodes_in_group("anomaly")
	var positions: Array = []
	for a in anomalies:
		positions.append((a as Node2D).global_position)
	var idx := PhotoRules.nearest_in_frame(player.global_position, positions)
	var hit := false
	if idx >= 0:
		hit = (anomalies[idx] as Node).capture()
	CameraState.photo_taken.emit(hit)
	return hit
