extends Node2D
## Stage 1 test scene: a lit courtyard and one pitch-black room, plus the camcorder.
## Collect a test evidence item with the E key to try the case file counter.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		var missing := Evidence.missing_ids()
		if missing.size() > 0:
			Evidence.collect(missing[0])
