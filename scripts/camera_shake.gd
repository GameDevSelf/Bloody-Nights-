extends Camera2D
## Shakes the camera offset (never the player body) from CameraState.impact events.

var trauma := 0.0
var _t := 0.0


func _ready() -> void:
	CameraState.impact.connect(_on_impact)


func _on_impact(amount: float) -> void:
	if CameraState.reduce_shake:
		return
	trauma = Trauma.add(trauma, amount)


func _process(dt: float) -> void:
	if trauma <= 0.0:
		offset = Vector2.ZERO
		return
	trauma = Trauma.step(trauma, dt)
	_t += dt * 30.0
	offset = Trauma.offset(trauma, _t)
