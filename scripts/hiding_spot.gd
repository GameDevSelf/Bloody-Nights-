extends Node2D
## A locker or alcove. The player hides here with the interact key.

func _ready() -> void:
	add_to_group("hiding_spot")
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-9, -14, 18, 28), Color(0.12, 0.14, 0.15))
	draw_rect(Rect2(-9, -14, 18, 28), Color(0.3, 0.33, 0.35), false, 1.0)
	draw_line(Vector2(0, -12), Vector2(0, 12), Color(0.05, 0.05, 0.06), 1.0)
