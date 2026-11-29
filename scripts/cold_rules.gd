class_name ColdRules
extends RefCounted
## Cold spots: the screen cools and the player's breath shows before something appears.
## Pure maths so it is unit tested. Stage data lists spots as {"pos": Vector2, "radius": float}.

## Strongest tint alpha at the centre of a spot.
const MAX_TINT := 0.35


## 0 outside the spot, 1 at its centre, linear in between.
static func strength(player_pos: Vector2, spot: Dictionary) -> float:
	var r: float = spot.radius
	if r <= 0.0:
		return 0.0
	return clampf(1.0 - player_pos.distance_to(spot.pos) / r, 0.0, 1.0)


## The strongest cold from any spot.
static func strongest(player_pos: Vector2, spots: Array) -> float:
	var best := 0.0
	for s in spots:
		best = maxf(best, strength(player_pos, s))
	return best


static func tint_alpha(cold: float) -> float:
	return clampf(cold, 0.0, 1.0) * MAX_TINT
