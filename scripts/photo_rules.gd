class_name PhotoRules
extends RefCounted
## Which subject a photo captures. Pure functions, no nodes, so they can be tested headless.

## How far from the player (in world pixels) a subject can be and still be in the viewfinder.
const FRAME_RADIUS := 140.0


static func in_frame(subject_pos: Vector2, player_pos: Vector2, radius: float = FRAME_RADIUS) -> bool:
	return subject_pos.distance_to(player_pos) <= radius


## Index of the nearest position inside the frame, or -1 if there is none.
static func nearest_in_frame(player_pos: Vector2, positions: Array, radius: float = FRAME_RADIUS) -> int:
	var best := -1
	var best_dist := INF
	for i in positions.size():
		var d: float = (positions[i] as Vector2).distance_to(player_pos)
		if d <= radius and d < best_dist:
			best = i
			best_dist = d
	return best
