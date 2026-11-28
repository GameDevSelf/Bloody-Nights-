class_name NoiseRules
extends RefCounted
## How far a sound carries, in pixels. Threats within the radius come to investigate.

const RADIUS_RUN := 180.0
const RADIUS_WALK := 60.0
const RADIUS_WALK_RAISED := 40.0
## The photo flash draws threats (see ideas/camera-pov.md).
const RADIUS_PHOTO := 120.0


static func footstep(is_running: bool, camera_raised: bool) -> float:
	if camera_raised:
		return RADIUS_WALK_RAISED
	return RADIUS_RUN if is_running else RADIUS_WALK
