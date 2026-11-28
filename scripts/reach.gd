class_name Reach
extends RefCounted
## Flood fill over a stage layout: which points can a player of a given radius reach from the start.

const CELL := 8.0


static func reachable(sd: Dictionary, radius: float = 8.0) -> Dictionary:
	var b: Rect2 = sd.bounds
	var cols := int(b.size.x / CELL)
	var rows := int(b.size.y / CELL)
	var blocked := {}
	for w in sd.walls:
		var g: Rect2 = (w as Rect2).grow(radius)
		var x0 := int(floor((g.position.x - b.position.x) / CELL))
		var x1 := int(ceil((g.end.x - b.position.x) / CELL))
		var y0 := int(floor((g.position.y - b.position.y) / CELL))
		var y1 := int(ceil((g.end.y - b.position.y) / CELL))
		for x in range(x0, x1):
			for y in range(y0, y1):
				blocked[Vector2i(x, y)] = true
	var start := Vector2i(int((sd.start.x - b.position.x) / CELL), int((sd.start.y - b.position.y) / CELL))
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + dir
			if n.x < 0 or n.y < 0 or n.x >= cols or n.y >= rows or seen.has(n) or blocked.has(n):
				continue
			seen[n] = true
			queue.append(n)
	return {"seen": seen, "origin": b.position}


static func can_reach(r: Dictionary, p: Vector2) -> bool:
	var c := Vector2i(int((p.x - r.origin.x) / CELL), int((p.y - r.origin.y) / CELL))
	return r.seen.has(c)
