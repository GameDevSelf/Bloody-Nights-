class_name Trauma
extends RefCounted
## Screen-shake math with no nodes. Trauma is 0..1; the shake strength is trauma squared,
## so small events barely move the camera and big ones punch.

const DECAY_PER_SEC := 1.4
const MAX_OFFSET := Vector2(10.0, 7.0)


static func add(value: float, amount: float) -> float:
	return clampf(value + amount, 0.0, 1.0)


static func step(value: float, dt: float) -> float:
	return maxf(value - DECAY_PER_SEC * dt, 0.0)


static func strength(value: float) -> float:
	return value * value


## Smooth offset from sines (not a random value each frame, which buzzes).
static func offset(value: float, t: float) -> Vector2:
	var s := strength(value)
	return Vector2(MAX_OFFSET.x * s * sin(t * 1.7), MAX_OFFSET.y * s * sin(t * 2.3))
