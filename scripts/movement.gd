class_name Movement
extends RefCounted
## Movement rules, kept free of nodes and autoloads so they can be tested headless.

const WALK_SPEED := 110.0
const RUN_SPEED := 210.0
const ACCELERATION := 680.0
const FRICTION := 760.0


## Walk only while the camcorder is raised. Run only when lowered and the run key is held.
static func speed(is_running: bool, camera_raised: bool) -> float:
	if camera_raised or not is_running:
		return WALK_SPEED
	return RUN_SPEED


## Smoothly accelerates or decelerates current velocity toward the target velocity.
static func smooth_velocity(current_velocity: Vector2, target_velocity: Vector2, delta: float) -> Vector2:
	var rate := ACCELERATION if target_velocity.length_squared() > 0.0 else FRICTION
	return current_velocity.move_toward(target_velocity, rate * delta)


## Transforms screen input vector into 3D view-relative directional vector.
## W moves in the direction the camera is facing (view_angle).
## S moves backward. D moves right. A moves left.
static func view_relative_dir(input_vector: Vector2, view_angle: float) -> Vector2:
	if input_vector == Vector2.ZERO:
		return Vector2.ZERO
	# Forward in 2D space given view_angle yaw
	var forward := Vector2(cos(view_angle), sin(view_angle))
	# Perpendicular right vector (90 degrees clockwise)
	var right := Vector2(-sin(view_angle), cos(view_angle))
	# In Godot input_vector.y is -1 for UP (W) and +1 for DOWN (S)
	var dir := (forward * -input_vector.y + right * input_vector.x)
	return dir.normalized()

