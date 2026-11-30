class_name Records
extends RefCounted
## Best score, saved between sessions. The path can be changed so tests do not touch real saves.

static var path := "user://records.cfg"


static func best() -> int:
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return 0
	return int(cf.get_value("score", "best", 0))


## Stores the score if it beats the saved best. Returns true when it did.
static func submit(points: int) -> bool:
	if points <= best():
		return false
	var cf := ConfigFile.new()
	cf.load(path)
	cf.set_value("score", "best", points)
	return cf.save(path) == OK


static func mark_cleared() -> void:
	var cf := ConfigFile.new()
	cf.load(path)
	cf.set_value("progress", "cleared", true)
	cf.save(path)


static func is_cleared() -> bool:
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return false
	return bool(cf.get_value("progress", "cleared", false))
