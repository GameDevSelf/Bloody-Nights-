class_name CorridorRules
extends RefCounted
## The first-person corridor scare. No nodes here so the layout and timing are testable.
## Distances are in corridor units (a person is about 1.8 units tall).

const END_Z := 34.0
## The player stops here: lights die, then the armour in front lunges.
const LOCK_Z := 29.0
const WALK_SPEED := 1.8
const STALL_TIME := 1.4
const LUNGE_TIME := 0.35
const HIT_TIME := 1.1
const LUNGER_DISTANCE := 2.6
const LUNGER_CLOSE := 0.3
const GHOST_Z := 21.0

## Stages that end with a corridor, before the next stage loads.
const STAGES := [2, 4, 5]


static func has_corridor(stage: int) -> bool:
	return stage in STAGES


static func _p(kind: String, side: float, z: float, trig: float) -> Dictionary:
	return {"kind": kind, "side": side, "z": z, "trig": trig, "fired": false, "broke": -1.0}


## Props along the corridor, nearest first. A prop wakes up when the player gets within
## `trig` units of it: armour turns its head and steps onto the path, a vase slides and
## then shatters as you pass, lanterns go out, scroll faces open their eyes.
static func layout(stage: int) -> Array:
	match stage:
		2:
			return [
				_p("armour", -1.0, 6.0, 4.0), _p("armour", 1.0, 10.0, 4.0),
				_p("vase", -1.0, 13.5, 5.0), _p("lantern", 1.0, 16.0, 4.0),
				_p("armour", -1.0, 18.5, 5.0), _p("vase", 1.0, 24.0, 6.0),
				_p("scroll", -1.0, 26.0, 5.0),
			]
		4:
			return [
				_p("lantern", -1.0, 5.0, 3.0), _p("scroll", 1.0, 8.0, 5.0),
				_p("vase", -1.0, 11.0, 6.0), _p("lantern", 1.0, 14.0, 3.0),
				_p("vase", 1.0, 17.0, 6.0), _p("scroll", -1.0, 20.0, 5.0),
				_p("armour", 1.0, 24.0, 6.0), _p("lantern", -1.0, 27.0, 3.0),
			]
		5:
			return [
				_p("armour", -1.0, 5.0, 5.0), _p("armour", 1.0, 7.0, 5.0),
				_p("armour", -1.0, 10.0, 6.0), _p("armour", 1.0, 13.0, 6.0),
				_p("vase", -1.0, 16.0, 6.0), _p("armour", 1.0, 19.0, 6.0),
				_p("scroll", -1.0, 22.0, 5.0), _p("armour", -1.0, 25.0, 7.0),
				_p("vase", 1.0, 27.0, 5.0),
			]
		_:
			return []


## 0..1: how far the prop's scare has played, from the player's position.
static func activation(prop: Dictionary, z: float) -> float:
	var gap: float = prop.z - z
	return clampf((prop.trig - gap) / 1.5, 0.0, 1.0)


## Walks forward and never past the lock point.
static func advance(z: float, dt: float) -> float:
	return minf(z + WALK_SPEED * dt, LOCK_Z)


## Distance from the player to the lunging armour, 0..1 progress in.
static func lunger_depth(t: float) -> float:
	var k := clampf(t / LUNGE_TIME, 0.0, 1.0)
	return lerpf(LUNGER_DISTANCE, LUNGER_CLOSE, k * k)


## While the lights are out the armour creeps closer in short steps, seen only in flickers.
static func stall_depth(t: float) -> float:
	var k := clampf(t / STALL_TIME, 0.0, 1.0)
	return lerpf(6.0, LUNGER_DISTANCE + 0.2, floorf(k * 5.0) / 5.0)
