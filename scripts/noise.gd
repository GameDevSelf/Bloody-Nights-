extends Node
## Autoload. Anything that makes a sound calls make(); threats listen.

signal made(origin: Vector2, radius: float)


func make(origin: Vector2, radius: float) -> void:
	made.emit(origin, radius)
