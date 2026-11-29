extends Node2D
## A 2.5D pseudo-3D locker or alcove. The player hides here with the interact key.

var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("hiding_spot")
	_sprite = Sprite2D.new()
	_sprite.texture = Assets.get_tex("prop_locker")
	_sprite.offset = Vector2(0, -18)
	add_child(_sprite)
