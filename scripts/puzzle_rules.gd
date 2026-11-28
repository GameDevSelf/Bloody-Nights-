class_name PuzzleRules
extends RefCounted
## Photo-matching puzzle: photograph the frames in the order the plaque gives.

## Returns {progress, solved, reset}. A wrong pick resets progress to 0, unless the pick
## happens to be the first frame of the order, which starts the sequence again.
static func submit(order: Array, progress: int, pick: int) -> Dictionary:
	if progress < order.size() and pick == order[progress]:
		var next := progress + 1
		return {"progress": next, "solved": next == order.size(), "reset": false}
	var restart := 1 if (order.size() > 0 and pick == order[0]) else 0
	return {"progress": restart, "solved": false, "reset": true}
