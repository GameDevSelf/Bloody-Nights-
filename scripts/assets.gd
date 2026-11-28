class_name Assets
extends RefCounted
## Procedural 2D Texture generator for Bloody Nights.
## Generates crisp, stylized 2.5D pseudo-3D pixel & cel-shaded textures
## matching Persona 3 (clean cel-shading), Silent Hill (decay/grime),
## and TOEM (detailed black-and-white / high-contrast graphic style).
## Generates ImageTextures cached in memory at startup.

static var _cache := {}


static func get_tex(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var img: Image = null
	match id:
		"floor_courtyard": img = _gen_courtyard_tiles()
		"floor_hall": img = _gen_hall_tiles()
		"floor_wood": img = _gen_wood_planks()
		"floor_tatami": img = _gen_tatami_tiles()
		"floor_grime": img = _gen_grime_concrete()
		"wall_brick_clean": img = _gen_brick_wall(false)
		"wall_brick_bloody": img = _gen_brick_wall(true)
		"wall_wood_shoji": img = _gen_shoji_wall()
		"prop_vase": img = _gen_vase_sprite()
		"prop_armour": img = _gen_armour_sprite()
		"prop_locker": img = _gen_locker_sprite()
		"prop_battery": img = _gen_battery_sprite()
		"char_player": img = _gen_player_sprite()
		"char_official": img = _gen_official_sprite()
		"char_worker": img = _gen_worker_sprite()
		"char_night": img = _gen_night_sprite()
		"char_voices": img = _gen_voices_sprite()
		"char_ghost": img = _gen_ghost_sprite()
		"anomaly_note": img = _gen_note_sprite()
		"anomaly_object": img = _gen_object_sprite()
		"anomaly_frame": img = _gen_frame_sprite()
		_:
			img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
			img.fill(Color(1, 0, 1, 1))
	var tex := ImageTexture.create_from_image(img)
	_cache[id] = tex
	return tex


static func _noise(x: int, y: int, seed_val: int = 1337) -> float:
	var n: int = (x * 374761393 + y * 668265263 + seed_val * 999999937) ^ 0x5bf03635
	n = (n ^ (n >> 13)) * 1274126177
	return float(n & 0x7fffffff) / float(0x7fffffff)


# --- 1. Architectural Floors ---

static func _gen_courtyard_tiles() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var base := Color(0.18, 0.20, 0.22)
	for y in 64:
		for x in 64:
			var n := _noise(x, y, 101) * 0.08
			var c := Color(base.r + n, base.g + n, base.b + n, 1.0)
			# Cobblestone tile border
			if x % 32 == 0 or y % 32 == 0 or x % 32 == 31 or y % 32 == 31:
				c = Color(0.10, 0.11, 0.12, 1.0)
			elif x % 32 == 1 or y % 32 == 1:
				c = c.lightened(0.15)
			img.set_pixel(x, y, c)
	return img


static func _gen_hall_tiles() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var col_a := Color(0.24, 0.22, 0.20)
	var col_b := Color(0.14, 0.13, 0.12)
	for y in 64:
		for x in 64:
			var checker := ((x / 32) + (y / 32)) % 2 == 0
			var base: Color = col_a if checker else col_b
			var n := _noise(x, y, 202) * 0.05
			var c := Color(base.r + n, base.g + n, base.b + n, 1.0)
			# Tile specular / bevel
			if x % 32 == 0 or y % 32 == 0:
				c = Color(0.06, 0.05, 0.05, 1.0)
			elif (x % 32 == 1 or y % 32 == 1) and checker:
				c = c.lightened(0.18)
			img.set_pixel(x, y, c)
	return img


static func _gen_wood_planks() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var wood := Color(0.28, 0.18, 0.12)
	for y in 64:
		for x in 64:
			var plank_idx := y / 16
			var shift := (plank_idx % 2) * 24
			var n := _noise((x + shift) * 2, y, 303) * 0.1
			var c := Color(wood.r + n, wood.g + n, wood.b + n, 1.0)
			# Plank grooves
			if y % 16 == 0 or (x + shift) % 48 == 0:
				c = Color(0.08, 0.05, 0.03, 1.0)
			elif y % 16 == 1:
				c = c.lightened(0.12)
			img.set_pixel(x, y, c)
	return img


static func _gen_tatami_tiles() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var tatami := Color(0.38, 0.35, 0.23)
	for y in 64:
		for x in 64:
			var n := _noise(x, y * 3, 404) * 0.06
			var c := Color(tatami.r + n, tatami.g + n, tatami.b + n, 1.0)
			# Black fabric borders
			if x < 4 or x >= 60:
				c = Color(0.08, 0.08, 0.06, 1.0)
			elif x == 4 or x == 59:
				c = Color(0.16, 0.16, 0.12, 1.0)
			img.set_pixel(x, y, c)
	return img


static func _gen_grime_concrete() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var base := Color(0.15, 0.14, 0.15)
	for y in 64:
		for x in 64:
			var n := _noise(x, y, 505) * 0.14
			var rust := _noise(x * 2, y * 2, 909)
			var c := Color(base.r + n, base.g + n, base.b + n, 1.0)
			if rust > 0.72:
				c = Color(0.38 + n * 0.5, 0.12, 0.08, 1.0) # Blood / rust stains
			img.set_pixel(x, y, c)
	return img


# --- 2. Walls (Pseudo-3D isometric & beveled blocks) ---

static func _gen_brick_wall(bloody: bool) -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var plaster := Color(0.72, 0.68, 0.65)
	var brick := Color(0.50, 0.14, 0.12)
	var mortar := Color(0.18, 0.16, 0.15)
	for y in 64:
		for x in 64:
			var row := y / 12
			var offset := (row % 2) * 16
			var bx := (x + offset) % 32
			var by := y % 12
			var is_mortar := (bx == 0 or by == 0)
			var n := _noise(x, y, 606) * 0.08
			var peel := _noise(x * 2, y * 2, 777) > (0.4 if bloody else 0.85)
			var c: Color = Color.BLACK
			if is_mortar:
				c = mortar
			elif peel:
				c = Color(brick.r + n, brick.g + n, brick.b + n, 1.0)
			else:
				c = Color(plaster.r + n, plaster.g + n, plaster.b + n, 1.0)
			# Top bevel 3D edge
			if y < 6:
				c = c.lightened(0.28)
			elif y > 58:
				c = c.darkened(0.4)
			img.set_pixel(x, y, c)
	return img


static func _gen_shoji_wall() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var paper := Color(0.82, 0.78, 0.68)
	var wood := Color(0.20, 0.12, 0.08)
	for y in 64:
		for x in 64:
			var frame := (x % 16 == 0 or y % 16 == 0 or x < 3 or x >= 61 or y < 3 or y >= 61)
			var c := wood if frame else paper
			var n := _noise(x, y, 808) * 0.05
			c = Color(c.r + n, c.g + n, c.b + n, 1.0)
			if y < 4 and not frame:
				c = c.lightened(0.2)
			img.set_pixel(x, y, c)
	return img


# --- 3. Characters & Threats (Stylized 2.5D Cel-Shaded Billboard Sprites) ---

static func _gen_player_sprite() -> Image:
	var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Freelance photographer: Trenchcoat/jacket, camcorder, high contrast Persona-style
	var skin := Color(0.92, 0.82, 0.75)
	var coat := Color(0.18, 0.26, 0.32) # Dark teal blue
	var coat_shadow := Color(0.08, 0.12, 0.16)
	var strap := Color(0.55, 0.12, 0.10) # Red accent
	var cam := Color(0.12, 0.14, 0.15)
	var lens := Color(0.2, 0.85, 0.7)
	for y in 48:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			# Shadow puddle at feet
			if y >= 42 and absf(x - 16) < 11:
				c = Color(0, 0, 0, 0.45)
			# Legs / trousers
			elif y in range(32, 42) and (absf(x - 12) < 3 or absf(x - 20) < 3):
				c = Color(0.1, 0.1, 0.12)
			# Trenchcoat torso
			elif y in range(16, 34) and absf(x - 16) < 8:
				c = coat if x >= 15 else coat_shadow
				if x == 16:
					c = coat_shadow # center fold
				if absf(x - 16) == 7 or y == 33:
					c = Color(0.02, 0.02, 0.03) # Outlines
				if (x - 10) == (y - 18):
					c = strap # Camera diagonal strap
			# Head & Hair
			elif y in range(6, 16) and absf(x - 16) < 6:
				if y < 10 or absf(x - 16) >= 5:
					c = Color(0.12, 0.10, 0.12) # Dark Hair
				else:
					c = skin if x >= 16 else skin.darkened(0.2)
					# Eyes/glasses
					if y == 11 and (x == 14 or x == 18):
						c = Color(0.05, 0.05, 0.06)
			# Camcorder held in hands
			elif y in range(22, 28) and x in range(18, 28):
				c = cam
				if x == 27 and y in [24, 25]:
					c = lens # glowing viewfinder lens
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_official_sprite() -> Image:
	var img := Image.create(32, 54, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var suit := Color(0.65, 0.08, 0.08) # Stark blood crimson suit
	var shadow := Color(0.25, 0.02, 0.02)
	var mask := Color(0.88, 0.90, 0.92) # Pale porcelain mask
	for y in 54:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			# Floor shadow
			if y >= 48 and absf(x - 16) < 12:
				c = Color(0, 0, 0, 0.5)
			# Legs
			elif y in range(36, 48) and (absf(x - 12) < 3 or absf(x - 20) < 3):
				c = Color(0.15, 0.02, 0.02)
			# Crimson Tailcoat & sash
			elif y in range(16, 38) and absf(x - 16) < (9 if y < 32 else 7):
				c = suit if x >= 16 else shadow
				if y in [24, 25]:
					c = Color(0.95, 0.8, 0.2) # Gold medal sash
			# Mask / Face
			elif y in range(4, 16) and absf(x - 16) < 6:
				c = mask
				# Hollow black eyes & grinning slits
				if (y == 8 and (x == 14 or x == 18)) or (y == 12 and absf(x - 16) < 3):
					c = Color(0.02, 0.0, 0.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_worker_sprite() -> Image:
	var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cloth := Color(0.45, 0.35, 0.25)
	var shadow := Color(0.25, 0.18, 0.12)
	var dust := Color(0.70, 0.65, 0.55)
	for y in 48:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			if y >= 42 and absf(x - 16) < 10:
				c = Color(0, 0, 0, 0.45)
			elif y in range(30, 42) and absf(x - 16) < 6:
				c = shadow
			elif y in range(14, 32) and absf(x - 16) < 9:
				c = cloth if x >= 15 else shadow
				if (x + y) % 7 == 0:
					c = dust # Concrete dust smears
			elif y in range(4, 16) and absf(x - 16) < 7:
				c = dust
				if y == 9 and (x == 13 or x == 19):
					c = Color(0.9, 0.1, 0.05) # Glowing embers
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_night_sprite() -> Image:
	var img := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cloak := Color(0.12, 0.08, 0.18)
	var lantern_glow := Color(1.0, 0.85, 0.3)
	for y in 56:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			if y >= 50 and absf(x - 16) < 12:
				c = Color(0, 0, 0, 0.5)
			# Tall spindly cloak
			elif y in range(12, 50) and absf(x - 16) < (8 if y < 44 else 11):
				c = cloak
				if absf(x - 16) == 7 or absf(x - 16) == 10:
					c = Color(0.02, 0.01, 0.03)
			# Hood & Eyes
			elif y in range(2, 14) and absf(x - 16) < 6:
				c = Color(0.04, 0.02, 0.06)
				if y == 7 and (x == 14 or x == 18):
					c = Color(0.8, 0.9, 1.0)
			# Held brass lantern
			elif y in range(28, 38) and x in range(22, 30):
				var lx := x - 26
				var ly := y - 33
				if lx * lx + ly * ly < 14:
					c = lantern_glow
				else:
					c = Color(0.3, 0.22, 0.1)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_voices_sprite() -> Image:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 32:
		for x in 32:
			var d := Vector2(x - 16, y - 16).length()
			var ring1 := absf(d - 6.0) < 1.2
			var ring2 := absf(d - 11.0) < 1.2
			var ring3 := absf(d - 15.0) < 1.0
			if ring1 or ring2 or ring3:
				var alpha := 0.6 - d * 0.025
				img.set_pixel(x, y, Color(0.7, 0.85, 1.0, alpha))
	return img


static func _gen_ghost_sprite() -> Image:
	var img := Image.create(32, 54, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var white_kimono := Color(0.90, 0.96, 0.98, 0.85)
	var black_hair := Color(0.02, 0.02, 0.03, 0.95)
	for y in 54:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			# Trailing ethereal hem
			if y in range(24, 52) and absf(x - 16) < (8 + (y - 24) * 0.2):
				c = white_kimono
			# Black draped hair
			elif y in range(4, 30) and absf(x - 16) < 6:
				if absf(x - 16) < 4 and y in range(12, 20):
					c = Color(0.95, 0.98, 1.0, 0.9) # Pale face glimpsed through hair
					if y == 15 and (x == 15 or x == 17):
						c = Color(0.6, 0.05, 0.05) # Bleeding eyes
				else:
					c = black_hair
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


# --- 4. Props & Objects (Lockers, Vases, Batteries, Anomalies) ---

static func _gen_locker_sprite() -> Image:
	var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	var metal := Color(0.24, 0.28, 0.30)
	var shadow := Color(0.12, 0.14, 0.16)
	var rust := Color(0.45, 0.16, 0.10)
	for y in 48:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			# Outer cabinet
			if x in range(4, 28) and y in range(2, 46):
				c = metal if x >= 16 else shadow
				if (x + y * 2) % 17 == 0:
					c = rust
				# Locker vents
				if y in [8, 11, 14, 17] and absf(x - 16) < 6:
					c = Color(0.05, 0.06, 0.07)
				# Handle / lock
				if y in [24, 25] and x in [22, 23]:
					c = Color(0.85, 0.85, 0.9)
				# 3D borders
				if x == 4 or y == 2:
					c = c.lightened(0.2)
				elif x == 27 or y == 45:
					c = Color(0.05, 0.05, 0.06)
			elif y >= 45 and x in range(3, 29):
				c = Color(0, 0, 0, 0.5) # Ground shadow
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_vase_sprite() -> Image:
	var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	var porcelain := Color(0.85, 0.88, 0.94)
	var cobalt := Color(0.12, 0.22, 0.55)
	for y in 40:
		for x in 32:
			var c := Color(0, 0, 0, 0)
			var dx: float = absf(x - 16)
			var w := 0.0
			if y in range(4, 8): w = 5.0 # Rim
			elif y in range(8, 14): w = 3.5 # Neck
			elif y in range(14, 28): w = 9.0 # Bulbous body
			elif y in range(28, 36): w = 6.0 # Base
			if dx <= w:
				c = porcelain if x >= 16 else porcelain.darkened(0.2)
				if y in [18, 19, 24, 25] or (y in range(19, 24) and dx > w - 2.5):
					c = cobalt # Traditional blue dragon motif
				if dx == w:
					c = Color(0.1, 0.12, 0.18)
			elif y >= 35 and dx < 8:
				c = Color(0, 0, 0, 0.4)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_armour_sprite() -> Image:
	var img := Image.create(40, 56, false, Image.FORMAT_RGBA8)
	var steel := Color(0.38, 0.42, 0.46)
	var lacquer := Color(0.55, 0.10, 0.08)
	var gold := Color(0.95, 0.82, 0.25)
	for y in 56:
		for x in 40:
			var c := Color(0, 0, 0, 0)
			# Pedestal shadow
			if y >= 50 and absf(x - 20) < 14:
				c = Color(0, 0, 0, 0.5)
			# Kabuto helmet & crescent crest
			elif y in range(4, 18) and absf(x - 20) < 8:
				c = steel if x >= 20 else steel.darkened(0.3)
				if y in [4, 5] and absf(x - 20) < 12:
					c = gold # Golden crescent
				if y == 12 and (x == 17 or x == 23):
					c = Color(1.0, 0.1, 0.05) # Glowing demonic eyes
			# Do (Cuirass) & Sode (Shoulder guards)
			elif y in range(18, 38) and absf(x - 20) < 13:
				c = lacquer if (y % 4 in [0, 1]) else steel
				if x < 20:
					c = c.darkened(0.25)
			# Kusazuri (Tassets / skirt)
			elif y in range(38, 50) and absf(x - 20) < 10:
				c = lacquer if x % 5 != 0 else Color(0.08, 0.08, 0.1)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_battery_sprite() -> Image:
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 24:
			var c := Color(0, 0, 0, 0)
			# Cell body
			if x in range(5, 19) and y in range(6, 20):
				c = Color(0.92, 0.78, 0.18) if y < 14 else Color(0.18, 0.20, 0.22)
				# 3D highlight
				if x == 5 or y == 6:
					c = c.lightened(0.3)
				elif x == 18 or y == 19:
					c = Color(0.05, 0.05, 0.05)
			# Positive terminal knob
			elif x in range(9, 15) and y in range(3, 6):
				c = Color(0.85, 0.85, 0.90)
			elif y >= 20 and x in range(4, 20):
				c = Color(0, 0, 0, 0.4)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_note_sprite() -> Image:
	var img := Image.create(24, 30, false, Image.FORMAT_RGBA8)
	for y in 30:
		for x in 24:
			var c := Color(0, 0, 0, 0)
			if x in range(3, 21) and y in range(2, 26):
				c = Color(0.92, 0.90, 0.82)
				# Folded corner
				if x > 16 and y < 7:
					c = Color(0.72, 0.70, 0.62)
				# Written text lines
				elif y in [8, 12, 16, 20] and x in range(6, 18):
					c = Color(0.18, 0.16, 0.18)
			elif y >= 25 and x in range(2, 22):
				c = Color(0, 0, 0, 0.35)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_object_sprite() -> Image:
	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	for y in 28:
		for x in 28:
			var c := Color(0, 0, 0, 0)
			var d := Vector2(x - 14, y - 14).length()
			if d < 10.0:
				c = Color(0.88, 0.22, 0.18) # Red evidence seal
				if d < 7.0:
					c = Color(0.96, 0.88, 0.35) # Gold cornerstone center
				if d < 3.0:
					c = Color(0.12, 0.08, 0.06)
			elif y >= 22 and absf(x - 14) < 10:
				c = Color(0, 0, 0, 0.4)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_frame_sprite() -> Image:
	var img := Image.create(36, 46, false, Image.FORMAT_RGBA8)
	var wood := Color(0.35, 0.20, 0.12)
	var photo := Color(0.80, 0.82, 0.78)
	for y in 46:
		for x in 36:
			var c := Color(0, 0, 0, 0)
			if x in range(2, 34) and y in range(2, 42):
				if x < 6 or x >= 30 or y < 6 or y >= 38:
					c = wood if x >= 18 else wood.darkened(0.2) # Gilded/wood frame
				else:
					c = photo
					# Silhouette figure in photograph
					if y in range(16, 32) and absf(x - 18) < (y - 14) * 0.4:
						c = Color(0.15, 0.16, 0.18)
			elif y >= 41 and x in range(1, 35):
				c = Color(0, 0, 0, 0.4)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img
