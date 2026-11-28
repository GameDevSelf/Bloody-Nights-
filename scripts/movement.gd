class_name Movement
extends RefCounted
## Movement rules, kept free of nodes and autoloads so they can be tested headless.

const WALK_SPEED := 110.0
const RUN_SPEED := 210.0


## Walk only while the camcorder is raised. Run only when lowered and the run key is held.
static func speed(is_running: bool, camera_raised: bool) -> float:
	if camera_raised or not is_running:
		return WALK_SPEED
	return RUN_SPEED
