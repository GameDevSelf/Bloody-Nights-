class_name StageData
extends RefCounted
## Layout of the six stages. Pure data so the layouts can be validated in headless tests.
## Zone level: 0 lit, 1 faintly dark, 2 pitch black.

const COUNT := 6

const OFFICIAL := "official"
const WORKER := "worker"
const VOICES := "voices"
const NIGHT := "night"


static func _z(r: Rect2, level: int, col: Color, label: String) -> Dictionary:
	return {"rect": r, "level": level, "color": col, "label": label}


static func _a(pos: Vector2, kind: String, extra: Dictionary = {}) -> Dictionary:
	var d := {"pos": pos, "kind": kind, "id": "", "note": "", "harmless": false, "label": "", "puzzle": -1, "req": 0}
	d.merge(extra, true)
	return d


static func _t(kind: String, patrol: Array, extra: Dictionary = {}) -> Dictionary:
	var d := {"kind": kind, "pos": patrol[0], "patrol": patrol, "speed": 1.0, "sight": 0.0, "hear": 1.0}
	d.merge(extra, true)
	return d


static func get_stage(n: int) -> Dictionary:
	match n:
		1:
			return {
				"title": "STAGE 1: COURTYARD", "subtitle": "Dusk. You were hired to photograph the building.",
				"bounds": Rect2(0, 0, 1000, 600), "start": Vector2(80, 300), "finale": false,
				"zones": [_z(Rect2(0, 0, 1000, 600), 0, Color(0.16, 0.19, 0.2), "COURTYARD")],
				"walls": [Rect2(430, 250, 140, 100)],
				"exit": Rect2(930, 250, 60, 100), "exit_label": "MAIN HALL",
				"hints": [
					{"pos": Vector2(40, 400), "text": "WASD move   Shift run (camcorder lowered)"},
					{"pos": Vector2(40, 425), "text": "Q camcorder   Space photo   E hide   Tab case file   Esc pause"},
					{"pos": Vector2(40, 450), "text": "Some things exist only on the camcorder."},
				],
				"anomalies": [
					_a(Vector2(250, 120), "note", {"note": "SECURITY LOG: Closing at nine. Do not stay past ten. The clock tower is not to be entered after dark. - Caretaker"}),
					_a(Vector2(700, 150), "figure", {"harmless": true, "note": "Nobody is standing there. The frame says otherwise."}),
				],
				"hiding": [Vector2(80, 540)],
				"pickups": [Vector2(300, 480)],
				"threats": [],
			}
		2:
			return {
				"title": "STAGE 2: CORRIDORS AND CAFE", "subtitle": "Footsteps. A door that closes by itself.",
				"bounds": Rect2(0, 0, 1400, 500), "start": Vector2(50, 200), "finale": false,
				"zones": [
					_z(Rect2(0, 0, 460, 500), 0, Color(0.15, 0.18, 0.19), "ARCHED CORRIDOR"),
					_z(Rect2(460, 0, 480, 500), 1, Color(0.14, 0.16, 0.17), "CORRIDOR"),
					_z(Rect2(940, 0, 460, 500), 2, Color(0.16, 0.13, 0.12), "CAFE (closed)"),
				],
				"walls": [Rect2(230, 0, 40, 300), Rect2(700, 150, 40, 200), Rect2(1100, 0, 40, 300)],
				"exit": Rect2(1340, 330, 50, 120), "exit_label": "EXHIBITION",
				"hints": [],
				"anomalies": [
					_a(Vector2(150, 200), "note", {"note": "It is cold in here. The door behind you closed. You did not close it."}),
					_a(Vector2(850, 300), "figure", {"harmless": true, "note": "A cold spot. Something stood here and left."}),
					_a(Vector2(1250, 250), "note", {"note": "CAFE MENU, torn: 'Closed after 10:00. Staff must leave by the east door.'"}),
				],
				"cold": [{"pos": Vector2(850, 300), "radius": 140.0}, {"pos": Vector2(150, 200), "radius": 90.0}],
				"hiding": [Vector2(200, 470), Vector2(660, 40), Vector2(1250, 40)],
				"pickups": [Vector2(500, 250), Vector2(1200, 420)],
				"threats": [_t(OFFICIAL, [Vector2(600, 80), Vector2(1000, 80), Vector2(1000, 420), Vector2(100, 420), Vector2(600, 420)], {"sight": 110.0})],
			}
		3:
			return {
				"title": "STAGE 3: EXHIBITION HALLS", "subtitle": "The old photographs do not match the room.",
				"bounds": Rect2(0, 0, 1300, 600), "start": Vector2(50, 100), "finale": false,
				"zones": [
					_z(Rect2(0, 0, 430, 600), 0, Color(0.17, 0.18, 0.19), "HALL ONE"),
					_z(Rect2(430, 0, 430, 600), 1, Color(0.15, 0.16, 0.17), "HALL TWO"),
					_z(Rect2(860, 0, 440, 600), 2, Color(0.14, 0.14, 0.15), "HALL THREE"),
				],
				"walls": [Rect2(420, 0, 30, 250), Rect2(420, 350, 30, 250), Rect2(850, 0, 30, 250), Rect2(850, 350, 30, 250)],
				"exit": Rect2(1240, 20, 50, 100), "exit_label": "CLOCK TOWER",
				"hints": [],
				"anomalies": [
					_a(Vector2(330, 150), "note", {"note": "PLAQUE: 'Commemorative photographs, to be viewed in this order: III, I, II.'"}),
					_a(Vector2(500, 80), "frame", {"label": "I", "puzzle": 0}),
					_a(Vector2(640, 80), "frame", {"label": "II", "puzzle": 1}),
					_a(Vector2(780, 80), "frame", {"label": "III", "puzzle": 2}),
					_a(Vector2(1100, 300), "object", {"id": "crew_photo", "note": "The construction crew. There is one man too many."}),
				],
				"puzzle": {"order": [2, 0, 1], "reward": "capsule"},
				"hiding": [Vector2(60, 560), Vector2(480, 560), Vector2(900, 300)],
				"pickups": [Vector2(300, 540), Vector2(950, 540)],
				"threats": [
					_t(OFFICIAL, [Vector2(150, 300), Vector2(700, 300)], {"sight": 110.0}),
					_t(WORKER, [Vector2(900, 100), Vector2(1250, 500)], {"speed": 1.1}),
				],
			}
		4:
			return {
				"title": "STAGE 4: CLOCK TOWER", "subtitle": "10:13 PM. The clock stopped here.",
				"bounds": Rect2(0, 0, 1000, 700), "start": Vector2(60, 350), "finale": false,
				"zones": [
					_z(Rect2(0, 0, 300, 700), 1, Color(0.15, 0.15, 0.16), "TOWER BASE"),
					_z(Rect2(300, 0, 700, 700), 2, Color(0.13, 0.12, 0.12), "TOWER"),
				],
				"walls": [Rect2(300, 0, 30, 300), Rect2(300, 400, 30, 300), Rect2(550, 150, 30, 300), Rect2(750, 300, 30, 350)],
				"exit": Rect2(940, 640, 50, 50), "exit_label": "BELOW",
				"hints": [],
				"anomalies": [
					_a(Vector2(200, 550), "note", {"note": "LOG, 10:13 PM: the entry has been torn out. Only the date remains."}),
					_a(Vector2(450, 550), "object", {"id": "torn_log", "note": "The torn page. A night worker's name was never written down."}),
					_a(Vector2(650, 100), "object", {"id": "night_worker_belongings", "note": "A lunch tin, a coat, a key. Left in a hurry, or not at all."}),
					_a(Vector2(900, 100), "object", {"id": "clock_mechanism", "note": "The mechanism is jammed with something that is not rust."}),
				],
				"cold": [{"pos": Vector2(450, 550), "radius": 120.0}, {"pos": Vector2(650, 120), "radius": 100.0}],
				"hiding": [Vector2(350, 60), Vector2(700, 650), Vector2(950, 350)],
				"pickups": [Vector2(150, 350), Vector2(850, 600)],
				"threats": [_t(NIGHT, [Vector2(400, 80), Vector2(400, 620)], {"speed": 1.25, "sight": 130.0})],
			}
		5:
			return {
				"title": "STAGE 5: THE BUILDING CHANGES", "subtitle": "Holding cells. A tunnel that is not on any plan.",
				"bounds": Rect2(0, 0, 1600, 500), "start": Vector2(40, 250), "finale": false,
				"zones": [
					_z(Rect2(0, 0, 500, 500), 1, Color(0.13, 0.14, 0.15), "HOLDING CELLS"),
					_z(Rect2(500, 0, 1100, 500), 2, Color(0.12, 0.12, 0.13), "TUNNEL"),
				],
				"walls": [Rect2(250, 0, 30, 180), Rect2(250, 320, 30, 180), Rect2(800, 0, 40, 300), Rect2(1100, 200, 40, 300)],
				"exit": Rect2(1540, 380, 50, 100), "exit_label": "FOUNDATION",
				"hints": [],
				"anomalies": [
					_a(Vector2(100, 100), "object", {"id": "cell_register", "note": "The register: names scratched out, one date left on each page."}),
					_a(Vector2(420, 250), "note", {"note": "Voices behind the walls. They are not talking to you."}),
					_a(Vector2(900, 430), "object", {"id": "verdict_recording", "note": "A recording of a verdict. Nobody was in the room."}),
					_a(Vector2(1500, 60), "object", {"id": "official_signature", "note": "The signature on the foundation record. It is the Official's."}),
				],
				"hiding": [Vector2(600, 40), Vector2(1000, 460), Vector2(1250, 40)],
				"pickups": [Vector2(120, 450), Vector2(700, 100), Vector2(1400, 250)],
				"threats": [
					_t(VOICES, [Vector2(600, 250), Vector2(1000, 400)], {"sight": 60.0, "hear": 2.2}),
					_t(OFFICIAL, [Vector2(1300, 100), Vector2(1300, 420)], {"sight": 120.0, "speed": 1.1}),
				],
			}
		6:
			return {
				"title": "STAGE 6: BREAK THE CYCLE", "subtitle": "The foundation level. Recreate the original photograph.",
				"bounds": Rect2(0, 0, 1200, 700), "start": Vector2(60, 350), "finale": true,
				"zones": [
					_z(Rect2(0, 0, 200, 700), 1, Color(0.13, 0.13, 0.14), "FOUNDATION"),
					_z(Rect2(200, 0, 1000, 700), 2, Color(0.12, 0.11, 0.11), "SEALED PLACE"),
				],
				"walls": [Rect2(400, 0, 40, 450), Rect2(800, 250, 40, 450)],
				"exit": Rect2(1120, 40, 60, 100), "exit_label": "THE CLOCK",
				"hints": [],
				"anomalies": [
					_a(Vector2(100, 300), "note", {"note": "Everything you found points here. Frame the original photograph as it was, then reach the clock."}),
					_a(Vector2(600, 100), "object", {"id": "original_photo", "req": 8, "note": "The original photograph, recreated. Every figure is where it should be."}),
				],
				"hiding": [Vector2(60, 650), Vector2(600, 300), Vector2(950, 350)],
				"pickups": [Vector2(120, 100), Vector2(700, 650)],
				"threats": [
					_t(OFFICIAL, [Vector2(480, 500), Vector2(480, 100)], {"sight": 120.0, "speed": 1.3}),
					_t(WORKER, [Vector2(880, 100), Vector2(880, 600)], {"sight": 120.0, "speed": 1.3}),
				],
			}
	return {}


## Every key evidence id a stage can give: anomalies plus the puzzle reward.
static func evidence_ids(n: int) -> Array:
	var out: Array = []
	var d := get_stage(n)
	for a in d.get("anomalies", []):
		if a.id != "":
			out.append(a.id)
	if d.has("puzzle"):
		out.append(d.puzzle.reward)
	return out


## Highest darkness level among zones containing pos: 0 lit, 1 faintly dark, 2 pitch black.
static func dark_level_in_zones(pos: Vector2, zones: Array) -> int:
	var level := 0
	for z in zones:
		if (z.rect as Rect2).has_point(pos):
			level = maxi(level, int(z.level))
	return level
