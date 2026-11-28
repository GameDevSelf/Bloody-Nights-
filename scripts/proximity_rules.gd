class_name ProximityRules
extends RefCounted
## One shared "how close is danger" value (0 far, 1 on top of you). It drives radio static,
## camera glitches, the cold tint and extra battery drain. See ideas/horror-systems.md.

## Distance in pixels at which a threat starts to register.
const RANGE := 320.0
## Extra battery drain at full proximity (1.0 means double).
const DRAIN_BONUS := 1.0
## Below this value the camera stays clean.
const GLITCH_START := 0.35
## A raised camcorder glows. Threats notice it from this much farther away.
const RAISED_SIGHT_SCALE := 1.25


static func value(nearest_distance: float) -> float:
	if nearest_distance < 0.0:
		return 0.0
	return clampf(1.0 - nearest_distance / RANGE, 0.0, 1.0)


static func drain_multiplier(p: float) -> float:
	return 1.0 + DRAIN_BONUS * clampf(p, 0.0, 1.0)


## 0 below GLITCH_START, rising to 1 at full proximity.
static func glitch(p: float) -> float:
	return clampf((p - GLITCH_START) / (1.0 - GLITCH_START), 0.0, 1.0)


static func sight_scale(camera_raised: bool) -> float:
	return RAISED_SIGHT_SCALE if camera_raised else 1.0


## Nearest distance from pos to any point in the list, or -1 if the list is empty.
static func nearest(pos: Vector2, points: Array) -> float:
	var best := -1.0
	for p in points:
		var d := pos.distance_to(p)
		if best < 0.0 or d < best:
			best = d
	return best
