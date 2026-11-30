extends CanvasLayer
## First-person corridor scare between stages (Silent Hill style fear, Japanese hall).
## Drawn in code as a pseudo-3D view. Hold W to walk, A/D to sidestep, Q for the camcorder.
## Props wake as you pass: armour steps onto the path, vases slide and shatter, lanterns
## die, hanging scrolls open their eyes. The camcorder shows a woman in white; a photo of
## her refills a little battery. At the end the lights die and the armour lunges.

signal finished

enum S { WALK, STALL, LUNGE, HIT, DONE }

const CAM_H := 1.6
const HALF_W := 1.4
const CEIL := 3.0
const NEAR := 0.2
const VIEW := 15
const FOG := Color(0.03, 0.04, 0.05)
const GHOST_PHOTO_REWARD := 20.0

var state := S.WALK
var z := 0.0
var px := 0.0
var t := 0.0
var light := 1.0
var shock := 0.0
var ghost_alive := true
var ghost_photographed := false
var dodged_clean := true
var props: Array = []
var stage_for := 0

var _view: Control
var _bob := 0.0
var _clock := 0.0
var _trauma := 0.0
var _vignette: GradientTexture2D
## Royal portraits on the dark-wood wall slabs. Index 0 king, 1 queen.
var _portraits: Array = []
var _tex_wall: Texture2D
var _tex_floor: Texture2D
var _tex_armour: Texture2D
var _tex_vase: Texture2D
var _tex_palace_end: Texture2D


func setup(stage: int) -> void:
	stage_for = stage
	props = CorridorRules.layout(stage)
	layer = 9


func _ready() -> void:
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	add_child(_view)
	for path in ["res://assets/portrait_king_s.png", "res://assets/portrait_queen_s.png"]:
		_portraits.append(load(path))
	_tex_wall = load("res://assets/3d/wall_brick.png")
	_tex_floor = load("res://assets/3d/floor_marble.png")
	_tex_armour = load("res://assets/armour_s_trans.png")
	_tex_vase = load("res://assets/vase_s_trans.png")
	_tex_palace_end = load("res://assets/palace_hall.png")
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.35, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.92)])
	_vignette = GradientTexture2D.new()
	_vignette.gradient = g
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(0.5, 0.5)
	_vignette.fill_to = Vector2(1.0, 0.5)
	_vignette.width = 256
	_vignette.height = 256
	CameraState.impact.connect(_on_impact)


func _on_impact(amount: float) -> void:
	if not CameraState.reduce_shake:
		_trauma = Trauma.add(_trauma, amount)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo"):
		take_photo()
	elif OS.is_debug_build() and event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		state = S.DONE
		finished.emit()


func _process(dt: float) -> void:
	_clock += dt
	_trauma = Trauma.step(_trauma, dt)
	var walking := Input.is_action_pressed("move_up")
	var strafe := Input.get_axis("move_left", "move_right")
	step(dt, walking, strafe)
	_view.queue_redraw()


## One simulation step. Public so tests can drive the corridor without input.
func step(dt: float, walking: bool, strafe: float) -> void:
	match state:
		S.WALK:
			if walking:
				z = CorridorRules.advance(z, dt)
				_bob += dt * CorridorRules.WALK_SPEED
			px = clampf(px + strafe * dt * 1.0, -0.8, 0.8)
			_update_props()
			if z >= CorridorRules.LOCK_Z:
				state = S.STALL
				t = 0.0
				CameraState.impact.emit(0.2)
		S.STALL:
			t += dt
			light = lerpf(light, 0.06, minf(dt * 5.0, 1.0))
			if t >= CorridorRules.STALL_TIME:
				state = S.LUNGE
				t = 0.0
		S.LUNGE:
			t += dt
			if t >= CorridorRules.LUNGE_TIME:
				state = S.HIT
				t = 0.0
				shock = 1.0
				CameraState.sound.emit("stinger")
				CameraState.impact.emit(1.0)
				CameraState.note.emit("SOMETHING IN THE ARMOUR WAS LOOKING AT YOU THE WHOLE TIME.")
		S.HIT:
			t += dt
			shock = maxf(1.0 - t / CorridorRules.HIT_TIME, 0.0)
			if t >= CorridorRules.HIT_TIME:
				state = S.DONE
				finished.emit()


func _update_props() -> void:
	var lit_lost := 0
	for p in props:
		var a := CorridorRules.activation(p, z)
		if a >= 1.0 and not p.fired:
			p.fired = true
			match p.kind:
				"armour":
					CameraState.impact.emit(0.15)
					CameraState.sound.emit("creak")
				"lantern":
					CameraState.impact.emit(0.08)
				"scroll":
					CameraState.impact.emit(0.1)
		if p.kind == "vase" and a >= 1.0 and p.broke < 0.0 and p.z - z < 0.6:
			p.broke = _clock
			if absf(px - float(p.side) * 0.25) < 0.30:
				dodged_clean = false
			CameraState.sound.emit("glass")
			CameraState.impact.emit(0.3)
		if p.kind == "lantern" and p.fired:
			lit_lost += 1
	light = maxf(1.0 - 0.12 * lit_lost, 0.5)
	# The woman in the corridor: gone when you reach her, whether or not you saw her.
	if ghost_alive and CorridorRules.GHOST_Z - z < 1.2:
		ghost_alive = false
		CameraState.impact.emit(0.35)
		CameraState.note.emit("SOMETHING PASSED THROUGH YOU.")


## Photograph the woman in white. Only the camcorder can see her.
func take_photo() -> bool:
	if not CameraState.raised or state != S.WALK:
		return false
	var gap := CorridorRules.GHOST_Z - z
	var hit := ghost_alive and gap >= 2.0 and gap <= 11.0 and absf(px) < 0.9
	if hit:
		ghost_alive = false
		ghost_photographed = true
		CameraState.add_battery(GHOST_PHOTO_REWARD)
		CameraState.note.emit("SHE WAS NOT THERE. SHE IS IN THE PHOTOGRAPH NOW.")
	else:
		CameraState.note.emit("NOTHING IN FRAME")
	CameraState.impact.emit(0.3 if hit else 0.12)
	CameraState.photo_taken.emit(hit)
	return hit


# ---------- drawing ----------

func _shade(c: Color, d: float, extra: float = 1.0) -> Color:
	var fog := clampf(d / float(VIEW), 0.0, 1.0)
	var b := light * extra * (1.0 - 0.85 * fog)
	return Color(c.r * b, c.g * b, c.b * b, c.a)


func _glow_at(wz: float) -> float:
	var e := 1.0
	for p in props:
		if p.kind == "lantern" and not p.fired:
			e += maxf(1.0 - absf(wz - p.z) / 4.5, 0.0) * 0.9
	return e


func _draw_view() -> void:
	var sz := _view.size
	var f := sz.y * 0.9
	var off := Vector2.ZERO
	if _trauma > 0.0:
		off = Trauma.offset(_trauma, _clock * 30.0) * 2.0
	var cx := sz.x * 0.5 + off.x
	var hy := sz.y * 0.52 + off.y + sin(_bob * 6.0) * sz.y * 0.006
	var pj := func(X: float, Y: float, d: float) -> Vector2:
		var dd := maxf(d, 0.1)
		return Vector2(cx + (X - px) * f / dd, hy + (CAM_H - Y) * f / dd)
	_view.draw_rect(Rect2(Vector2.ZERO, sz), Color.BLACK)
	_draw_hall(pj)
	# Props and figures, far to near.
	var items: Array = []
	for p in props:
		items.append({"d": p.z - z, "p": p})
	if ghost_alive and CameraState.raised and state == S.WALK:
		items.append({"d": CorridorRules.GHOST_Z - z, "ghost": true})
	items.sort_custom(func(a, b): return a.d > b.d)
	for it in items:
		if it.d < NEAR or it.d > VIEW:
			continue
		if it.has("ghost"):
			_draw_ghost(pj, f, it.d)
		else:
			var p: Dictionary = it.p
			match p.kind:
				"armour":
					var a := CorridorRules.activation(p, z)
					_draw_armour(pj, f, lerpf(p.side * 1.0, p.side * 0.45, a), it.d, a, -p.side * 0.25 * a)
				"vase":
					_draw_vase(pj, f, p, it.d)
				"lantern":
					_draw_lantern(pj, f, p, it.d)
				"scroll":
					_draw_scroll(pj, f, p, it.d)
	_draw_end(pj, f)
	# The lunger.
	if state == S.STALL:
		var flick := sin(t * 38.0) > 0.35
		if flick:
			_draw_armour(pj, f, 0.0, CorridorRules.stall_depth(t), 1.0, 0.0, 0.4)
	elif state == S.LUNGE or state == S.HIT:
		var d := CorridorRules.lunger_depth(t if state == S.LUNGE else CorridorRules.LUNGE_TIME)
		_draw_armour(pj, f, 0.0, d, 1.0, 0.0, 0.5)
		var lunge_tex: Texture2D = Assets.get_tex("jumpscare_armour")
		if lunge_tex and state == S.LUNGE:
			var lf := clampf(t / CorridorRules.LUNGE_TIME, 0.0, 1.0)
			var grow := lerpf(0.0, 65.0, lf)
			_view.draw_texture_rect(lunge_tex, Rect2(-grow, -grow, sz.x + grow * 2.0, sz.y + grow * 2.0), false, Color(1.0, 0.9, 0.9, lf * 0.65))
	# Dual-layer drifting Silent Hill ground mist
	var mist_y := sz.y * 0.68
	for m_i in 3:
		var mx := fmod(_clock * (18.0 + float(m_i) * 11.0), sz.x) - sz.x * 0.5
		_view.draw_rect(Rect2(mx, mist_y + float(m_i) * 28.0, sz.x * 0.85, 36.0), Color(0.18, 0.22, 0.24, 0.09))
	# Flashlight vignette, flicker and shock.
	_view.draw_texture_rect(_vignette, Rect2(Vector2.ZERO, sz), false)
	if shock > 0.0:
		_view.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.8, 0.0, 0.0, shock * 0.6))
		if shock > 0.85:
			_view.draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, (shock - 0.85) * 5.0))
		var scare_tex: Texture2D = Assets.get_tex("jumpscare_armour")
		if scare_tex:
			var pop := (1.0 - shock) * 40.0
			_view.draw_texture_rect(scare_tex, Rect2(-pop, -pop, sz.x + pop * 2.0, sz.y + pop * 2.0), false, Color(1, 1, 1, shock * 0.92))
	if state == S.WALK and z < 2.0:
		var font := UITheme.font("mono")
		var msg := "HOLD W TO WALK     A / D SIDESTEP     Q CAMCORDER"
		var w := font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		_view.draw_string(font, Vector2((sz.x - w) / 2.0, sz.y - 120.0), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.85, 0.90, 0.88, 0.88))


func _quad(pj: Callable, pts: Array, col: Color) -> void:
	var poly := PackedVector2Array()
	for q in pts:
		poly.append(pj.call(q.x, q.y, q.z))
	_view.draw_colored_polygon(poly, col)


func _draw_hall(pj: Callable) -> void:
	var k0 := int(floor(z))
	var kmax := mini(k0 + VIEW, int(CorridorRules.END_Z) - 1)
	for k in range(kmax, k0 - 1, -1):
		var d0 := float(k) - z
		var d1 := float(k + 1) - z
		if d1 <= NEAR:
			continue
		d0 = maxf(d0, NEAR)
		var e := _glow_at(float(k) + 0.5)
		var dm := (d0 + d1) / 2.0

		# Photorealistic blood-splattered marble floor
		var floor_col := _shade(Color(1.0, 1.0, 1.0), dm, e)
		var floor_poly := PackedVector2Array([
			pj.call(-HALF_W, 0, d0), pj.call(HALF_W, 0, d0),
			pj.call(HALF_W, 0, d1), pj.call(-HALF_W, 0, d1)
		])
		var floor_uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		if _tex_floor:
			_view.draw_polygon(floor_poly, PackedColorArray([floor_col, floor_col, floor_col, floor_col]), floor_uvs, _tex_floor)
		else:
			_view.draw_colored_polygon(floor_poly, _shade(Color(0.35, 0.35, 0.35), dm, e))

		# Dark grand colonial palace vaulted ceiling
		_quad(pj, [Vector3(-HALF_W, CEIL, d0), Vector3(HALF_W, CEIL, d0), Vector3(HALF_W, CEIL, d1), Vector3(-HALF_W, CEIL, d1)], _shade(Color(0.08, 0.05, 0.04), dm, e))

		# Left and Right Peeling Plaster & Red-Brick Palace Walls
		for side in [-1.0, 1.0]:
			var X: float = side * HALF_W
			var wall_col := _shade(Color(1.0, 1.0, 1.0), dm, e)
			var wall_poly := PackedVector2Array([
				pj.call(X, 0, d0), pj.call(X, CEIL, d0),
				pj.call(X, CEIL, d1), pj.call(X, 0, d1)
			])
			var wall_uvs := PackedVector2Array([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)])
			if _tex_wall:
				_view.draw_polygon(wall_poly, PackedColorArray([wall_col, wall_col, wall_col, wall_col]), wall_uvs, _tex_wall)
			else:
				_quad(pj, [Vector3(X, 0, d0), Vector3(X, CEIL, d0), Vector3(X, CEIL, d1), Vector3(X, 0, d1)], _shade(Color(0.24, 0.15, 0.1), dm, e))

		# Posts, beams, and Moorish arch spandrels every 3rd slab
		var bc := _shade(Color(0.12, 0.08, 0.05), dm, e)
		_view.draw_line(pj.call(-HALF_W, 0, d0), pj.call(-HALF_W, CEIL, d0), bc, 4.0)
		_view.draw_line(pj.call(HALF_W, 0, d0), pj.call(HALF_W, CEIL, d0), bc, 4.0)
		_view.draw_line(pj.call(-HALF_W, CEIL, d0), pj.call(HALF_W, CEIL, d0), bc, 4.0)
		if k % 3 == 0:
			_quad(pj, [Vector3(-HALF_W, CEIL, d0), Vector3(-HALF_W + 0.55, CEIL, d0), Vector3(-HALF_W, CEIL - 0.65, d0)], bc)
			_quad(pj, [Vector3(HALF_W, CEIL, d0), Vector3(HALF_W - 0.55, CEIL, d0), Vector3(HALF_W, CEIL - 0.65, d0)], bc)

		# Kings and queens watch from the dark walls, one wall at a time.
		if k % 2 == 1:
			var side := -1.0 if (k / 2) % 2 == 0 else 1.0
			_draw_portrait(pj, k, side, d0, d1, dm, e)


## A framed portrait flat on a side wall. Alternates king and queen. Blood runs from the frame,
## and the closer you get the more the eyes seem to glow.
func _draw_portrait(pj: Callable, k: int, side: float, d0: float, d1: float, dm: float, e: float) -> void:
	if _portraits.is_empty():
		return
	var tex: Texture2D = _portraits[(k / 2) % 2]
	var X: float = side * (HALF_W - 0.01)
	var pad := 0.12
	var a := d0 + pad
	var b := d1 - pad
	if b - a < 0.05:
		return
	var y0 := 0.85
	var y1 := 2.15
	var quad := func(ya: float, yb: float, da: float, db: float) -> PackedVector2Array:
		return PackedVector2Array([pj.call(X, yb, da), pj.call(X, yb, db), pj.call(X, ya, db), pj.call(X, ya, da)])
	# Wooden frame slightly larger than the canvas.
	_view.draw_colored_polygon(quad.call(y0 - 0.06, y1 + 0.06, a - 0.05, b + 0.05), _shade(Color(0.32, 0.22, 0.1), dm, e))
	# Near edge is screen-left on the left wall, far edge is screen-left on the right wall.
	var u0 := 0.0 if side < 0.0 else 1.0
	var u1 := 1.0 - u0
	var uvs := PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)])
	var pts: PackedVector2Array = quad.call(y0, y1, a, b)
	var col := _shade(Color(1.1, 1.0, 0.95), dm, e)
	_view.draw_polygon(pts, PackedColorArray([col, col, col, col]), uvs, tex)
	# Animated crimson blood streaks running down from the frame
	var drip := _shade(Color(0.48, 0.02, 0.02), dm, e)
	for i in 3:
		var dd := lerpf(a, b, 0.2 + 0.3 * i)
		var creep := fmod(_clock * (0.09 + 0.03 * float(i)) + float(k) * 0.2, 0.35)
		_view.draw_line(pj.call(X, y0 - 0.06, dd), pj.call(X, y0 - 0.06 - 0.22 - creep - 0.12 * float(i % 2), dd), drip, 3.0)
	# Red eyes wake and subtly track player horizontal position px
	var near := clampf(1.0 - absf(dm) / 5.0, 0.0, 1.0)
	if near > 0.2 and dm > 0.4:
		var eye := Color(1.0, 0.1, 0.05, near * (0.5 + 0.5 * sin(_clock * 6.0 + float(k))))
		var mid := (a + b) * 0.5 + clampf(px * 0.05, -0.05, 0.05)
		var r := maxf(_view.size.y * 0.9 / maxf(dm, 0.1) * 0.012, 1.5)
		_view.draw_circle(pj.call(X, 1.62, mid - 0.11), r, eye)
		_view.draw_circle(pj.call(X, 1.62, mid + 0.11), r, eye)


func _draw_end(pj: Callable, f: float) -> void:
	var d := CorridorRules.END_Z - z
	if d < NEAR or d > VIEW + 1:
		return

	# End wall with deep Sultan Abdul Samad grand clock tower perspective
	var pts := PackedVector2Array([
		pj.call(-HALF_W, CEIL, d), pj.call(HALF_W, CEIL, d),
		pj.call(HALF_W, 0, d), pj.call(-HALF_W, 0, d)
	])
	var uvs := PackedVector2Array([Vector2(0.2, 0.1), Vector2(0.8, 0.1), Vector2(0.8, 0.9), Vector2(0.2, 0.9)])
	var end_col := _shade(Color(0.85, 0.85, 0.9), d)
	if _tex_palace_end:
		_view.draw_polygon(pts, PackedColorArray([end_col, end_col, end_col, end_col]), uvs, _tex_palace_end)
	else:
		_quad(pj, [Vector3(-HALF_W, 0, d), Vector3(-HALF_W, CEIL, d), Vector3(HALF_W, CEIL, d), Vector3(HALF_W, 0, d)], _shade(Color(0.2, 0.05, 0.05), d))
	var c: Vector2 = pj.call(0.0, 1.5, d)
	_view.draw_line(c - Vector2(0, f / d * 1.5), c + Vector2(0, f / d * 1.5), _shade(Color(0.05, 0.02, 0.02), d), 3.0)


func _draw_armour(pj: Callable, f: float, xx: float, d: float, a: float, lean: float, override: float = -1.0) -> void:
	if _tex_armour:
		var w := 0.95
		var h := 2.05
		var x0 := xx - w / 2.0 + lean * 0.2
		var x1 := xx + w / 2.0 + lean * 0.2
		var pts := PackedVector2Array([
			pj.call(x0, h, d), pj.call(x1, h, d),
			pj.call(x1, 0.0, d), pj.call(x0, 0.0, d)
		])
		var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		var col := _shade(Color(1.1, 1.05, 1.0), d, 1.0)
		if override >= 0.0:
			col = Color(1.1, 1.05, 1.0) * override
			col.a = 1.0
		_view.draw_polygon(pts, PackedColorArray([col, col, col, col]), uvs, _tex_armour)

		# Menacing glowing eyes that burn bright when alerted
		var eye_col := Color(1.0, 0.1, 0.05, clampf(0.4 + a * 0.6, 0.0, 1.0))
		var eye_y := 1.72
		var eye_r := maxf(f / d * 0.024, 2.0)
		_view.draw_circle(pj.call(xx - 0.055 + lean * 0.1, eye_y, d), eye_r, eye_col)
		_view.draw_circle(pj.call(xx + 0.055 + lean * 0.1, eye_y, d), eye_r, eye_col)
		return

	var steel := _shade(Color(0.38, 0.4, 0.44), d)
	var trim := _shade(Color(0.45, 0.08, 0.06), d)
	if override >= 0.0:
		steel = Color(0.38, 0.4, 0.44) * override
		trim = Color(0.45, 0.08, 0.06) * override
		steel.a = 1.0
		trim.a = 1.0
	var sh := func(X: float, Y: float) -> Vector3:
		return Vector3(xx + X + lean * Y * 0.5, Y, d)
	var rc := func(x0: float, y0: float, x1: float, y1: float, col: Color) -> void:
		_quad(pj, [sh.call(x0, y0), sh.call(x1, y0), sh.call(x1, y1), sh.call(x0, y1)], col)
	rc.call(-0.2, 0.0, -0.04, 0.85, steel)
	rc.call(0.04, 0.0, 0.2, 0.85, steel)
	rc.call(-0.26, 0.85, 0.26, 1.5, steel)
	rc.call(-0.26, 0.85, 0.26, 0.95, trim)
	rc.call(-0.42, 1.4, 0.42, 1.62, trim)
	rc.call(-0.17, 1.62, 0.17, 1.95, steel)
	# Crest horns.
	var hc := trim
	_view.draw_line(pj.call(xx + lean * 1.95 * 0.5 - 0.14, 1.95, d), pj.call(xx - 0.42 + lean * 2.3 * 0.5, 2.3, d), hc, maxf(f / d * 0.03, 2.0))
	_view.draw_line(pj.call(xx + lean * 1.95 * 0.5 + 0.14, 1.95, d), pj.call(xx + 0.42 + lean * 2.3 * 0.5, 2.3, d), hc, maxf(f / d * 0.03, 2.0))
	# Spear.
	var sp := _shade(Color(0.25, 0.17, 0.1), d, 1.0)
	_view.draw_line(pj.call(xx + 0.5, 0.0, d), pj.call(xx + 0.5 + lean, 2.7, d), sp, maxf(f / d * 0.025, 2.0))
	# Eyes wake as the armour does.
	if a > 0.35:
		var eye := Color(1.0, 0.1, 0.05, clampf(a, 0.0, 1.0))
		var r := maxf(f / d * 0.035, 2.0)
		var y := 1.78
		_view.draw_circle(pj.call(xx - 0.07 + lean * y * 0.5, y, d), r, eye)
		_view.draw_circle(pj.call(xx + 0.07 + lean * y * 0.5, y, d), r, eye)


func _draw_vase(pj: Callable, f: float, p: Dictionary, d: float) -> void:
	var a := CorridorRules.activation(p, z)
	var xx: float = p.side * 1.0 - p.side * a * 0.75
	if p.broke >= 0.0:
		var age: float = _clock - p.broke
		for i in 7:
			var ang := float(i) * 0.9
			var X := xx + cos(ang) * minf(age * 1.2, 0.5) * (0.5 + 0.1 * i)
			var dd := d + sin(ang) * minf(age * 0.8, 0.4)
			var q: Vector2 = pj.call(X, 0.03, dd)
			var s := f / maxf(dd, 0.1) * 0.05
			_view.draw_colored_polygon(PackedVector2Array([q, q + Vector2(s, -s * 0.6), q + Vector2(s * 0.3, s * 0.4)]), _shade(Color(0.75, 0.8, 0.88), dd))
		return

	if _tex_vase:
		if a > 0.0 and a < 1.0:
			xx += sin(_clock * 22.0) * 0.03
		var vw := 0.65
		var vh := 1.2
		var pts := PackedVector2Array([
			pj.call(xx - vw / 2.0, vh, d), pj.call(xx + vw / 2.0, vh, d),
			pj.call(xx + vw / 2.0, 0.0, d), pj.call(xx - vw / 2.0, 0.0, d)
		])
		var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		var vcol := _shade(Color(1.0, 1.0, 1.0), d, 1.0)
		_view.draw_polygon(pts, PackedColorArray([vcol, vcol, vcol, vcol]), uvs, _tex_vase)
		return

	if a > 0.0 and a < 1.0:
		xx += sin(_clock * 22.0) * 0.03
	var prof := [[0.0, 0.12], [0.12, 0.2], [0.4, 0.27], [0.65, 0.2], [0.82, 0.1], [0.9, 0.12], [0.95, 0.13]]
	var pts := PackedVector2Array()
	for e in prof:
		pts.append(pj.call(xx - e[1], e[0], d))
	for i in range(prof.size() - 1, -1, -1):
		pts.append(pj.call(xx + prof[i][1], prof[i][0], d))
	_view.draw_colored_polygon(pts, _shade(Color(0.72, 0.77, 0.85), d))
	_view.draw_line(pj.call(xx - 0.27, 0.4, d), pj.call(xx + 0.27, 0.4, d), _shade(Color(0.15, 0.25, 0.55), d), maxf(f / d * 0.05, 2.0))


func _draw_lantern(pj: Callable, f: float, p: Dictionary, d: float) -> void:
	var a := CorridorRules.activation(p, z)
	var X: float = p.side * 1.0
	var glow := 1.0
	if a > 0.5 and a < 1.0:
		glow = 0.4 + 0.6 * absf(sin(_clock * 31.0))
	elif a >= 1.0:
		glow = 0.12
	_view.draw_line(pj.call(X, CEIL, d), pj.call(X, 2.3, d), _shade(Color(0.1, 0.07, 0.05), d), 2.0)
	var body := Color(1.0, 0.62, 0.3) * glow
	body.a = 1.0
	_quad(pj, [Vector3(X - 0.17, 1.85, d), Vector3(X + 0.17, 1.85, d), Vector3(X + 0.2, 2.3, d), Vector3(X - 0.2, 2.3, d)], _shade(body, d, 1.0 / maxf(light, 0.01)))
	if glow > 0.3:
		var c: Vector2 = pj.call(X, 2.07, d)
		_view.draw_circle(c, f / d * 0.8, Color(1.0, 0.6, 0.25, 0.1 * glow))


func _draw_scroll(pj: Callable, f: float, p: Dictionary, d: float) -> void:
	var a := CorridorRules.activation(p, z)
	var X: float = p.side * (HALF_W - 0.02)
	var e := _glow_at(p.z)
	_quad(pj, [Vector3(X, 0.8, d - 0.38), Vector3(X, 2.4, d - 0.38), Vector3(X, 2.4, d + 0.38), Vector3(X, 0.8, d + 0.38)], _shade(Color(0.85, 0.8, 0.65), d, e))
	var c: Vector2 = pj.call(X, 1.75, d)
	var r := f / maxf(d, 0.1) * 0.2
	var ink := _shade(Color(0.05, 0.04, 0.04), d, 1.0)
	_view.draw_circle(c, r, ink if a > 0.05 else _shade(Color(0.2, 0.18, 0.15), d, 1.0))
	if a > 0.3:
		var eye := Color(0.95, 0.9, 0.8) if a < 1.0 else Color(1.0, 0.15, 0.1)
		_view.draw_circle(c + Vector2(-r * 0.4, -r * 0.2), r * 0.18, eye)
		_view.draw_circle(c + Vector2(r * 0.4, -r * 0.2), r * 0.18, eye)
	if a >= 1.0:
		var mouth := Rect2(c + Vector2(-r * 0.25, r * 0.15), Vector2(r * 0.5, r * 0.6))
		_view.draw_rect(mouth, Color(0.35, 0.0, 0.0))


func _draw_ghost(pj: Callable, f: float, d: float) -> void:
	var al := 0.55 + 0.35 * sin(_clock * 9.0)
	var skin := Color(0.82, 1.0, 0.92, al)
	var hair := Color(0.02, 0.03, 0.03, al)
	_quad(pj, [Vector3(-0.3, 0.1, d), Vector3(0.3, 0.1, d), Vector3(0.34, 1.75, d), Vector3(-0.34, 1.75, d)], hair)
	_quad(pj, [Vector3(-0.22, 0.0, d), Vector3(0.22, 0.0, d), Vector3(0.18, 1.35, d), Vector3(-0.18, 1.35, d)], skin)
	var head: Vector2 = pj.call(0.0, 1.55, d)
	_view.draw_circle(head, f / d * 0.14, skin)
	_view.draw_circle(head + Vector2(-f / d * 0.05, 0), f / d * 0.025, hair)
	_view.draw_circle(head + Vector2(f / d * 0.05, 0), f / d * 0.025, hair)
