class_name ThreatBrain
extends RefCounted
## Four-state threat AI with no nodes, so it runs in the headless tests.
## PATROL walks waypoints, INVESTIGATE goes to a noise, SEARCH waits and looks around,
## CHASE follows the player. The player can only hide or run, never fight back.

enum State { PATROL, INVESTIGATE, SEARCH, CHASE }

const SIGHT_RANGE := 130.0
const CATCH_RANGE := 12.0
## A hidden player is found if the threat is searching this close to the hiding spot.
const SEARCH_FIND_RANGE := 24.0
const ARRIVE_RANGE := 6.0
## How long the threat keeps chasing the last known position after losing sight.
const LOSE_TIME := 2.0
const SEARCH_TIME := 4.0

const SPEED_PATROL := 50.0
const SPEED_INVESTIGATE := 75.0
const SPEED_CHASE := 130.0

var state: State = State.PATROL
## Per-threat sight, set by the stage. Defaults to SIGHT_RANGE.
var sight_range := SIGHT_RANGE
## Multiplier on sight, raised while the camcorder glows (look-to-survive).
var sight_scale := 1.0
## Where the threat wants to go right now.
var target := Vector2.ZERO
var waypoints: Array[Vector2] = []
var _wp_index := 0
var _timer := 0.0


func reset() -> void:
	state = State.PATROL
	_wp_index = 0
	_timer = 0.0


func speed() -> float:
	match state:
		State.PATROL:
			return SPEED_PATROL
		State.INVESTIGATE:
			return SPEED_INVESTIGATE
		State.CHASE:
			return SPEED_CHASE
	return 0.0


## A noise at origin that carries radius pixels. Ignored while chasing.
func hear(origin: Vector2, radius: float, pos: Vector2) -> void:
	if state == State.CHASE:
		return
	if pos.distance_to(origin) <= radius:
		state = State.INVESTIGATE
		target = origin


## Advances the AI. Returns true if the player was caught this step.
func update(delta: float, pos: Vector2, player_pos: Vector2, player_hidden: bool) -> bool:
	var dist := pos.distance_to(player_pos)
	var sees := not player_hidden and dist <= sight_range * sight_scale
	if sees:
		state = State.CHASE
		target = player_pos
		_timer = LOSE_TIME

	match state:
		State.CHASE:
			if not sees:
				_timer -= delta
				if _timer <= 0.0:
					_start_search()
			return sees and dist <= CATCH_RANGE
		State.INVESTIGATE:
			if pos.distance_to(target) <= ARRIVE_RANGE:
				_start_search()
		State.SEARCH:
			if player_hidden and dist <= SEARCH_FIND_RANGE:
				return true
			_timer -= delta
			if _timer <= 0.0:
				state = State.PATROL
		State.PATROL:
			if not waypoints.is_empty():
				target = waypoints[_wp_index]
				if pos.distance_to(target) <= ARRIVE_RANGE:
					_wp_index = (_wp_index + 1) % waypoints.size()
					target = waypoints[_wp_index]
	return false


func _start_search() -> void:
	state = State.SEARCH
	_timer = SEARCH_TIME
