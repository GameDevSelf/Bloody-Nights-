extends Node2D
## Placeholder room: a floor, walls and a label. Replace with painted art later.

@export var size := Vector2(480, 320)
@export var floor_color := Color(0.16, 0.2, 0.22)
@export var title := "ROOM"


func _ready() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	for r in [
		Rect2(0, -8, size.x, 8), Rect2(0, size.y, size.x, 8),
		Rect2(-8, 0, 8, size.y), Rect2(size.x, 0, 8, size.y),
	]:
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = r.size
		cs.shape = rs
		cs.position = r.position + r.size / 2.0
		body.add_child(cs)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), floor_color)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.45, 0.1, 0.1), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(10, 22), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8, 0.8, 0.8))
