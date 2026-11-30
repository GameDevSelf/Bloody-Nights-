class_name Assets
extends RefCounted
## Procedural 2D Texture generator for Bloody Nights.
## Generates crisp, stylized 2.5D pseudo-3D pixel & cel-shaded textures
## matching Persona 3 (clean cel-shading), Silent Hill (decay/grime),
## and TOEM (detailed black-and-white / high-contrast graphic style).
## Generates ImageTextures cached in memory at startup.

const FILE_ASSETS := {
	"art_char_player": "res://assets/art/characters/char_protagonist_photographer.png",
	"art_char_official": "res://assets/art/characters/threat_the_official.png",
	"art_char_worker": "res://assets/art/characters/threat_foundation_worker.png",
	"art_char_night": "res://assets/art/characters/threat_night_worker.png",
	"art_char_voices": "res://assets/art/characters/threat_tunnel_voices.png",
	"art_char_ghost": "res://assets/art/characters/entity_corridor_phantom.png",
	"art_char_caretaker": "res://assets/art/characters/char_caretaker.png",
	"wall_brick_clean": "res://assets/art/textures/tex_wall_bloody_brick.png",
	"wall_brick_bloody": "res://assets/art/textures/tex_wall_bloody_brick.png",
	"floor_hall": "res://assets/art/textures/tex_floor_veranda_marble.png",
	"floor_courtyard": "res://assets/art/textures/tex_floor_veranda_marble.png",
	"title_backdrop": "res://assets/art/key_art/title_backdrop.png",
	"title_logo": "res://assets/art/key_art/title_logo.png",
	"game_cover": "res://assets/art/key_art/game_cover.png",
	"cutscene_intro": "res://assets/art/architecture/menara_sultan_abdul_samad_exterior.png",
	"cutscene_hall": "res://assets/art/architecture/arched_veranda_corridor.png",
	"cutscene_exhibition": "res://assets/art/architecture/exhibition_hall.png",
	"cutscene_clock": "res://assets/art/architecture/menara_clock_tower_interior.png",
	"cutscene_tunnel": "res://assets/art/architecture/underground_tunnel_cells.png",
	"cutscene_sealed": "res://assets/art/architecture/foundation_sealed_chamber.png",
	"ending_break_cycle": "res://assets/art/cutscenes/ending_break_the_cycle.png",
	"ending_sealed": "res://assets/art/cutscenes/ending_sealed.png",
	"ending_official_record": "res://assets/art/cutscenes/ending_official_record.png",
	"sheet_foundation": "res://assets/art/items/evidence_sheet_foundation.png",
	"sheet_clock_tower": "res://assets/art/items/evidence_sheet_clock_tower.png",
	"sheet_tunnel_cells": "res://assets/art/items/evidence_sheet_tunnel_cells.png",
	"sheet_props": "res://assets/art/items/props_and_camcorder.png",
	"tex_sh_rusted_grating": "res://assets/art/textures/tex_sh_rusted_grating.png",
	"tex_sh_corroded_concrete": "res://assets/art/textures/tex_sh_corroded_concrete.png",
	"tex_sh_tatami_shoji": "res://assets/art/textures/tex_sh_tatami_shoji.png",
	"overlay_sh_grime": "res://assets/art/textures/overlay_sh_grime_vignette.png",
	"overlay_sh_frost": "res://assets/art/textures/overlay_sh_cold_spot_frost.png",
	"corridor_bg_rusted": "res://assets/art/silent_hill/sh_otherworld_rusted_corridor.png",
	"corridor_bg_japanese": "res://assets/art/silent_hill/sh_japanese_corridor_scare.png",
	"prop_scroll_cursed": "res://assets/art/silent_hill/sh_wall_scroll_cursed.png",
	"jumpscare_armour": "res://assets/art/silent_hill/sh_armour_lunge_jumpscare.png",
	"camcorder_hud_normal": "res://assets/art/outlast/outlast_camcorder_hud_normal.png",
	"camcorder_hud_lowbatt": "res://assets/art/outlast/outlast_camcorder_hud_lowbatt.png",
	"wall_brick_bloody_n": "res://assets/art/textures/tex_wall_bloody_brick_n.png",
	"floor_hall_n": "res://assets/art/textures/tex_floor_veranda_marble_n.png",
	"tex_sh_rusted_grating_n": "res://assets/art/textures/tex_sh_rusted_grating_n.png",
	"tex_sh_corroded_concrete_n": "res://assets/art/textures/tex_sh_corroded_concrete_n.png",
	"tex_sh_tatami_shoji_n": "res://assets/art/textures/tex_sh_tatami_shoji_n.png",
	"strip_official": "res://assets/art/sprites/strip_official.png",
	"strip_worker": "res://assets/art/sprites/strip_worker.png",
	"strip_night": "res://assets/art/sprites/strip_night.png",
	"strip_voices": "res://assets/art/sprites/strip_voices.png",
	"strip_ghost": "res://assets/art/sprites/strip_ghost.png",
	"crop_crew_photo": "res://assets/art/items/crops/crew_photo.png",
	"crop_crew_photo_back": "res://assets/art/items/crops/crew_photo_back.png",
	"crop_capsule": "res://assets/art/items/crops/capsule.png",
	"crop_capsule_back": "res://assets/art/items/crops/capsule_back.png",
	"crop_original_photo": "res://assets/art/items/crops/original_photo.png",
	"crop_original_photo_back": "res://assets/art/items/crops/original_photo_back.png",
	"crop_torn_log": "res://assets/art/items/crops/torn_log.png",
	"crop_torn_log_back": "res://assets/art/items/crops/torn_log_back.png",
	"crop_clock_mechanism": "res://assets/art/items/crops/clock_mechanism.png",
	"crop_clock_mechanism_back": "res://assets/art/items/crops/clock_mechanism_back.png",
	"crop_night_worker_belongings": "res://assets/art/items/crops/night_worker_belongings.png",
	"crop_night_worker_belongings_back": "res://assets/art/items/crops/night_worker_belongings_back.png",
	"crop_verdict_recording": "res://assets/art/items/crops/verdict_recording.png",
	"crop_verdict_recording_back": "res://assets/art/items/crops/verdict_recording_back.png",
	"crop_cell_register": "res://assets/art/items/crops/cell_register.png",
	"crop_cell_register_back": "res://assets/art/items/crops/cell_register_back.png",
	"crop_official_signature": "res://assets/art/items/crops/official_signature.png",
	"crop_official_signature_back": "res://assets/art/items/crops/official_signature_back.png",
	"crop_comb": "res://assets/art/items/crops/comb.png",
	"crop_comb_back": "res://assets/art/items/crops/comb_back.png",
	"crop_toolkit": "res://assets/art/items/crops/toolkit.png",
	"crop_toolkit_back": "res://assets/art/items/crops/toolkit_back.png",
	"crop_omamori": "res://assets/art/items/crops/omamori.png",
	"crop_omamori_back": "res://assets/art/items/crops/omamori_back.png"
}

const MODEL_ASSETS := {
	"menara_arch": "res://assets/models/menara_arch.glb",
	"locker_cabinet": "res://assets/models/locker_cabinet.glb",
	"exit_double_door": "res://assets/models/exit_double_door.glb",
	"clock_gear_assembly": "res://assets/models/clock_gear_assembly.glb",
	"camcorder_viewmodel": "res://assets/models/camcorder_viewmodel.glb",
	"exhibition_vitrine": "res://assets/models/exhibition_vitrine.glb",
	"cafe_furniture": "res://assets/models/cafe_furniture.glb",
	"tunnel_cell_bars": "res://assets/models/tunnel_cell_bars.glb",
	"foundation_formwork": "res://assets/models/foundation_formwork.glb",
	"battery_pack": "res://assets/models/battery_pack.glb",
	"ceiling_lantern": "res://assets/models/ceiling_lantern.glb",
	"evidence_props": "res://assets/models/evidence_props.glb"
}

static var _cache := {}
static var _model_cache := {}
static var _frame_cache := {}


static func get_model(id: String) -> PackedScene:
	if _model_cache.has(id):
		return _model_cache[id]
	if MODEL_ASSETS.has(id):
		var p: String = MODEL_ASSETS[id]
		if ResourceLoader.exists(p):
			var scn := load(p) as PackedScene
			if scn != null:
				_model_cache[id] = scn
				return scn
	return null


static func get_threat_frame(kind: String, frame_idx: int) -> Texture2D:
	var f := posmod(frame_idx, 4)
	var key := "%s_%d" % [kind, f]
	if _frame_cache.has(key):
		return _frame_cache[key]
	var strip := get_tex("strip_" + kind)
	if strip != null and strip.get_width() >= 384:
		var fw := int(strip.get_width() / 4)
		var fh := strip.get_height()
		var at := AtlasTexture.new()
		at.atlas = strip
		at.region = Rect2(f * fw, 0, fw, fh)
		_frame_cache[key] = at
		return at
	var fallback := get_tex("char_" + kind)
	_frame_cache[key] = fallback
	return fallback


static func get_tex(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]

	# Prioritize loading authored PNG art from assets/art if available
	if FILE_ASSETS.has(id):
		var res_path: String = FILE_ASSETS[id]
		if ResourceLoader.exists(res_path):
			var loaded_tex := load(res_path) as Texture2D
			if loaded_tex != null:
				_cache[id] = loaded_tex
				return loaded_tex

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
		"prop_exit_door": img = _gen_exit_door_sprite()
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
		"item_comb": img = _gen_comb_art()
		"item_toolkit": img = _gen_toolkit_art()
		"item_pipe": img = _gen_pipe_art()
		"item_omamori": img = _gen_omamori_art()
		"item_capsule": img = _gen_capsule_art()
		"item_mechanism": img = _gen_mechanism_art()
		"item_recording": img = _gen_recording_art()
		"item_photo": img = _gen_photo_art()
		"item_signature": img = _gen_signature_art()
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
	var w := 96
	var h := 156
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var suit := Color(0.58, 0.08, 0.09)
	var suit_dark := Color(0.24, 0.03, 0.04)
	var coat_edge := Color(0.08, 0.02, 0.03)
	var gold := Color(0.92, 0.76, 0.24)
	var mask := Color(0.88, 0.89, 0.86)
	var mask_shade := Color(0.64, 0.65, 0.63)
	var cx := 48.0
	for y in h:
		for x in w:
			var dx := float(x) - cx
			var adx := absf(dx)
			var c := Color(0, 0, 0, 0)
			# Soft elliptical floor shadow
			var sd := Vector2(dx / 30.0, (float(y) - 146.0) / 8.0).length()
			if sd < 1.0:
				c = Color(0.0, 0.0, 0.0, (1.0 - sd) * 0.55)
			# Boots & trousers
			if y >= 106 and y < 146:
				var leg_l := absf(dx + 10.5)
				var leg_r := absf(dx - 10.5)
				var leg_w := 6.5 if y < 138 else 8.5
				if leg_l < leg_w or leg_r < leg_w:
					c = Color(0.09, 0.03, 0.04, 1.0) if dx > 0 else Color(0.05, 0.02, 0.02, 1.0)
			# Tailcoat & colonial torso
			if y >= 42 and y < 118:
				var half_w := 26.0 - maxf(0.0, float(y - 42) - 16.0) * 0.14
				if y > 96:
					half_w += float(y - 96) * 0.25 # flared coattails
				if y > 98 and adx < 4.0:
					pass # split tailcoat hem
				elif adx <= half_w:
					var side_l := dx >= -2.0
					c = suit if side_l else suit_dark
					var n := (_noise(x, y, 311) - 0.5) * 0.07
					c = Color(clampf(c.r + n, 0, 1), clampf(c.g + n * 0.4, 0, 1), clampf(c.b + n * 0.4, 0, 1), 1.0)
					# Arms silhouette seam
					if y > 54 and y < 104 and adx > half_w - 7.0:
						c = c.darkened(0.22)
					# High standing collar & crisp lapels
					if y < 68 and adx < (12.0 - float(y - 42) * 0.35):
						c = Color(0.10, 0.08, 0.10, 1.0)
						if adx < 2.2:
							c = Color(0.75, 0.12, 0.12, 1.0) # crimson cravat
					# Diagonal gold ceremonial sash
					var sash_d := absf((float(y) - 48.0) - (dx + 18.0) * 0.95)
					if y >= 46 and y <= 94 and sash_d < 4.5:
						c = gold if sash_d < 3.0 else gold.darkened(0.35)
					# Brass coat buttons
					if y in [64, 76, 88] and (absf(dx - 6.0) < 1.8 or absf(dx + 6.0) < 1.8):
						c = gold
					# Ink outline
					if adx >= half_w - 1.5:
						c = coat_edge
			# Porcelain oval mask & dark colonial cap
			var mdx := dx / 14.5
			var mdy := (float(y) - 27.0) / 18.5
			var mr := mdx * mdx + mdy * mdy
			if mr <= 1.0:
				c = mask if dx >= -2.0 else mask_shade
				# Cracked porcelain fissure from brow
				if y > 11 and y < 27 and absf(dx - (float(y - 11) * 0.35 - 5.0)) < 0.9:
					c = Color(0.18, 0.08, 0.08, 1.0)
				# Hollow sunken eye sockets
				var el := Vector2((dx + 5.2) / 3.4, (float(y) - 25.0) / 2.6).length()
				var er := Vector2((dx - 5.2) / 3.4, (float(y) - 25.0) / 2.6).length()
				if el < 1.0 or er < 1.0:
					c = Color(0.02, 0.01, 0.01, 1.0)
					if (el < 0.35 or er < 0.35):
						c = Color(0.95, 0.18, 0.14, 1.0) # pinpoint crimson glare
				# Nose ridge shadow & thin unnerving smile slit
				elif absf(dx) < 1.4 and y >= 27 and y <= 33:
					c = mask_shade.darkened(0.25)
				elif y >= 36 and y <= 39 and adx < 6.5 and absf(float(y) - (37.5 - adx * adx * 0.035)) < 1.1:
					c = Color(0.05, 0.02, 0.02, 1.0)
				elif mr > 0.86:
					c = Color(0.08, 0.07, 0.07, 1.0)
			# Dark peaked colonial officer cap
			if y >= 5 and y < 17 and adx < (16.0 - float(16 - y) * 0.35):
				c = Color(0.08, 0.06, 0.08, 1.0)
				if y in [14, 15]:
					c = gold if adx < 14.0 else Color(0.04, 0.03, 0.04, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_worker_sprite() -> Image:
	var w := 96
	var h := 148
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cloth := Color(0.42, 0.34, 0.26)
	var shadow := Color(0.20, 0.16, 0.13)
	var concrete := Color(0.66, 0.63, 0.56)
	var cx := 48.0
	for y in h:
		for x in w:
			var dx := float(x) - cx
			var adx := absf(dx)
			var c := Color(0, 0, 0, 0)
			var sd := Vector2(dx / 28.0, (float(y) - 139.0) / 7.5).length()
			if sd < 1.0:
				c = Color(0.0, 0.0, 0.0, (1.0 - sd) * 0.52)
			# Heavy boots & concrete-caked trousers
			if y >= 96 and y < 140:
				if absf(dx + 11.0) < 8.0 or absf(dx - 11.0) < 8.0:
					c = shadow if dx < 0 else cloth.darkened(0.2)
					if _noise(x, y, 412) > 0.72:
						c = concrete.darkened(0.2)
			# Hunched labourer torso & overalls
			if y >= 38 and y < 102:
				var hunch_x := dx + sin(float(y) * 0.05) * 3.0
				var half_w := 27.0 - absf(float(y) - 60.0) * 0.18
				if absf(hunch_x) <= half_w:
					c = cloth if hunch_x >= 0 else shadow
					var n := _noise(x, y, 413)
					if n > 0.68:
						c = concrete
					elif n < 0.15:
						c = Color(0.32, 0.12, 0.09, 1.0) # rust / dried blood
					# Overall straps
					if (absf(hunch_x - 9.0) < 2.5 or absf(hunch_x + 9.0) < 2.5) and y < 78:
						c = shadow.darkened(0.3)
					if absf(hunch_x) >= half_w - 1.6:
						c = Color(0.06, 0.05, 0.05, 1.0)
			# Rebar / iron pipe slung at side
			if y >= 62 and y < 126 and absf(dx - (22.0 + float(y - 62) * 0.12)) < 2.6:
				c = Color(0.45, 0.30, 0.24, 1.0)
			# Bandaged / concrete-crusted head & helmet
			var hd := Vector2((dx + 2.0) / 14.0, (float(y) - 27.0) / 15.0).length()
			if hd < 1.0:
				c = concrete if dx >= -2.0 else concrete.darkened(0.28)
				if y < 20:
					c = Color(0.55, 0.42, 0.18, 1.0) # rusted construction cap
				elif (Vector2((dx + 6.5) / 3.0, (float(y) - 27.0) / 2.2).length() < 1.0 or Vector2((dx - 2.5) / 3.0, (float(y) - 27.0) / 2.2).length() < 1.0):
					c = Color(0.95, 0.22, 0.12, 1.0) # glowing ember eyes
				elif hd > 0.86:
					c = Color(0.08, 0.07, 0.06, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_night_sprite() -> Image:
	var w := 96
	var h := 160
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cloak := Color(0.11, 0.09, 0.16)
	var cloak_hi := Color(0.20, 0.17, 0.28)
	var lantern_core := Color(1.0, 0.90, 0.42)
	var cx := 44.0
	for y in h:
		for x in w:
			var dx := float(x) - cx
			var adx := absf(dx)
			var c := Color(0, 0, 0, 0)
			var sd := Vector2(dx / 30.0, (float(y) - 150.0) / 7.5).length()
			if sd < 1.0:
				c = Color(0.0, 0.0, 0.0, (1.0 - sd) * 0.55)
			# Tall tattered watchman cloak
			if y >= 32 and y < 148:
				var half_w := 17.0 + float(y - 32) * 0.13
				var tatter := sin(float(x) * 0.45) * 6.0
				if adx <= half_w and float(y) < 144.0 + tatter:
					var fold := sin(dx * 0.35)
					c = cloak_hi if fold > 0.25 else cloak
					if adx >= half_w - 1.8:
						c = Color(0.03, 0.02, 0.04, 1.0)
			# Deep pointed cowl & spectral pale eyes
			var hd := Vector2(dx / 15.0, (float(y) - 22.0) / 17.0).length()
			if hd < 1.0:
				c = Color(0.05, 0.04, 0.08, 1.0)
				if Vector2((dx + 4.5) / 2.2, (float(y) - 22.0) / 1.6).length() < 1.0 or Vector2((dx - 4.5) / 2.2, (float(y) - 22.0) / 1.6).length() < 1.0:
					c = Color(0.82, 0.95, 1.0, 1.0)
				elif hd > 0.85:
					c = cloak_hi
			# Outstretched brass lantern with soft warm glow halo
			var lx := float(x) - 74.0
			var ly := float(y) - 86.0
			var lr := sqrt(lx * lx + ly * ly)
			if lr < 20.0:
				var halo_a := pow(1.0 - lr / 20.0, 2.0) * 0.55
				if c.a == 0.0:
					c = Color(1.0, 0.80, 0.30, halo_a)
				else:
					c = c.lerp(lantern_core, halo_a * 0.8)
			if absf(lx) < 7.0 and absf(ly) < 10.0:
				if absf(lx) > 5.0 or absf(ly) > 7.5:
					c = Color(0.32, 0.24, 0.12, 1.0) # brass cage
				else:
					c = lantern_core
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_voices_sprite() -> Image:
	var w := 96
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in w:
			var dx := float(x) - 48.0
			var dy := float(y) - 56.0
			var d := sqrt(dx * dx + dy * dy)
			var c := Color(0, 0, 0, 0)
			# Concentric acoustic distortion waves
			var wave := sin(d * 0.55 - sin(float(y) * 0.12) * 1.4)
			if d < 42.0 and wave > 0.62:
				var a := (1.0 - d / 44.0) * 0.72
				c = Color(0.68, 0.90, 1.0, a)
			# Central spectral screaming silhouette
			var fd := Vector2(dx / 15.0, (float(y) - 54.0) / 22.0).length()
			if fd < 1.0:
				var fa := (1.0 - fd) * 0.75
				c = Color(0.82, 0.95, 1.0, maxf(c.a, fa))
				if Vector2((dx + 5.0) / 3.0, (float(y) - 48.0) / 3.5).length() < 1.0 or Vector2((dx - 5.0) / 3.0, (float(y) - 48.0) / 3.5).length() < 1.0:
					c = Color(0.04, 0.08, 0.12, 0.9)
				elif Vector2(dx / 4.5, (float(y) - 62.0) / 7.5).length() < 1.0:
					c = Color(0.03, 0.05, 0.09, 0.95)
			if c.a > 0.02:
				img.set_pixel(x, y, c)
	return img


static func _gen_ghost_sprite() -> Image:
	var w := 96
	var h := 156
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var shroud := Color(0.88, 0.95, 0.96, 0.88)
	var shroud_shade := Color(0.58, 0.72, 0.76, 0.75)
	var hair := Color(0.03, 0.03, 0.05, 0.96)
	var cx := 48.0
	for y in h:
		for x in w:
			var dx := float(x) - cx
			var adx := absf(dx)
			var c := Color(0, 0, 0, 0)
			# Flowing burial kebaya/shroud fading to mist at bottom
			if y >= 42 and y < 150:
				var half_w := 14.0 + float(y - 42) * 0.18 + sin(float(y) * 0.14) * 2.5
				if adx <= half_w:
					var fade_bot := clampf(1.0 - maxf(0.0, float(y - 118)) / 32.0, 0.0, 1.0)
					var fold := sin(dx * 0.35 + float(y) * 0.04)
					c = shroud if fold > 0.0 else shroud_shade
					c.a *= fade_bot
			# Long draped black hair framing pale face
			if y >= 10 and y < 86:
				var hw := 14.0 + maxf(0.0, float(y - 26)) * 0.12
				var strand := sin(float(x) * 0.9) * 8.0
				if adx <= hw and float(y) < 78.0 + strand:
					var face_d := Vector2(dx / 9.5, (float(y) - 31.0) / 13.0).length()
					if face_d < 1.0 and adx < 8.0:
						c = Color(0.94, 0.97, 0.98, 0.92)
						if (absf(dx + 3.5) < 1.8 or absf(dx - 3.5) < 1.8) and y >= 29 and y <= 37:
							c = Color(0.65, 0.06, 0.08, 0.95) # crimson tear trails
					else:
						c = hair
			if c.a > 0.02:
				img.set_pixel(x, y, c)
	return img


# --- 4. Props & Objects (Lockers, Doors, Vases, Batteries, Anomalies) ---

static func _gen_locker_sprite() -> Image:
	var w := 88
	var h := 144
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var metal := Color(0.24, 0.29, 0.31)
	var shadow := Color(0.13, 0.16, 0.18)
	var rust := Color(0.46, 0.17, 0.10)
	for y in h:
		for x in w:
			var c := Color(0, 0, 0, 0)
			if y >= 134 and x >= 8 and x < 80:
				c = Color(0, 0, 0, 0.50)
			if x >= 10 and x < 78 and y >= 6 and y < 136:
				c = metal if x >= 44 else shadow
				var n := _noise(x, y, 501)
				if n > 0.80 or (y > 112 and n > 0.55):
					c = rust.lerp(c, 0.35)
				# Recessed ventilation louver slits (top & bottom)
				if ((y in [20, 26, 32, 38, 44]) or (y in [104, 110, 116])) and x >= 22 and x < 66:
					c = Color(0.04, 0.05, 0.06, 1.0)
				# Vertical center door seam
				if x in [43, 44]:
					c = Color(0.06, 0.07, 0.08, 1.0)
				# Metallic handle & padlock plate
				if x >= 60 and x < 69 and y >= 66 and y < 82:
					c = Color(0.75, 0.78, 0.82, 1.0) if x < 66 else Color(0.28, 0.30, 0.34, 1.0)
				# Bevel & dark outer frame
				if x <= 12 or y <= 8:
					c = c.lightened(0.22)
				elif x >= 75 or y >= 133:
					c = Color(0.05, 0.06, 0.07, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_exit_door_sprite() -> Image:
	var w := 96
	var h := 144
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var frame := Color(0.26, 0.16, 0.11)
	var wood := Color(0.36, 0.21, 0.13)
	var glow := Color(1.0, 0.85, 0.45)
	var cx := 48.0
	for y in h:
		for x in w:
			var dx := float(x) - cx
			var adx := absf(dx)
			var c := Color(0, 0, 0, 0)
			# Moorish pointed horseshoe arch top + heavy timber double doors
			var in_arch := false
			if y >= 40 and y < 140 and adx <= 36.0:
				in_arch = true
			elif y >= 8 and y < 40:
				var r := Vector2(dx / 36.0, (float(y) - 40.0) / 32.0).length()
				in_arch = r <= 1.0
			if in_arch:
				var border := (adx >= 30.0) or (y < 40 and Vector2(dx / 30.0, (float(y) - 40.0) / 26.0).length() > 1.0) or (y >= 136)
				if border:
					c = frame if dx >= 0 else frame.darkened(0.25)
				else:
					c = wood if dx >= 0 else wood.darkened(0.2)
					# Carved panel insets
					if (y >= 50 and y < 90 or y >= 98 and y < 128) and adx >= 6.0 and adx <= 24.0:
						if adx <= 8.0 or adx >= 22.0 or y in [50, 51, 88, 89, 98, 99, 126, 127]:
							c = frame.darkened(0.3)
					# Glowing light seeping through the center door seam & top transom
					if adx < 3.0 or (y < 40 and Vector2(dx / 22.0, (float(y) - 40.0) / 18.0).length() < 0.9):
						c = glow
					# Brass ring handles
					elif y >= 86 and y < 94 and (absf(adx - 8.5) < 2.5):
						c = glow.darkened(0.15)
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
	var w := 56
	var h := 56
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in w:
			var c := Color(0, 0, 0, 0)
			if y >= 48 and x >= 12 and x < 44:
				c = Color(0, 0, 0, 0.45)
			if x >= 14 and x < 42 and y >= 14 and y < 50:
				var top_band := y < 30
				c = Color(0.95, 0.78, 0.20, 1.0) if top_band else Color(0.16, 0.19, 0.22, 1.0)
				if x < 26:
					c = c.darkened(0.18)
				elif x in [34, 35]:
					c = c.lightened(0.22) # cylindrical specular stripe
				# Plus sign & charge bar
				if top_band and ((absf(x - 28) < 2 and y >= 18 and y <= 26) or (absf(y - 22) < 2 and x >= 24 and x <= 32)):
					c = Color(0.12, 0.10, 0.06, 1.0)
				if x in [14, 41] or y in [14, 49]:
					c = Color(0.05, 0.05, 0.06, 1.0)
			elif x >= 22 and x < 34 and y >= 8 and y < 14:
				c = Color(0.84, 0.86, 0.90, 1.0) if x >= 27 else Color(0.58, 0.60, 0.64, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_note_sprite() -> Image:
	var w := 64
	var h := 80
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in w:
			var c := Color(0, 0, 0, 0)
			if y >= 72 and x >= 8 and x < 56:
				c = Color(0, 0, 0, 0.4)
			if x >= 10 and x < 54 and y >= 6 and y < 74:
				var corner := (x - 42) + (18 - y) > 0 and x >= 42 and y <= 18
				if not corner:
					var n := (_noise(x, y, 601) - 0.5) * 0.08
					c = Color(0.91 + n, 0.87 + n, 0.76 + n, 1.0)
					# Crimson wax pin at top
					if Vector2(float(x) - 32.0, float(y) - 13.0).length() < 4.0:
						c = Color(0.76, 0.12, 0.12, 1.0)
					# Handwritten ink lines
					elif y in [24, 32, 40, 48, 56, 62] and x >= 16 and x < 48 and _noise(x / 3, y, 602) > 0.22:
						c = Color(0.16, 0.14, 0.15, 1.0)
					# Page edge border
					if x in [10, 53] or y in [6, 73]:
						c = Color(0.32, 0.28, 0.22, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_object_sprite() -> Image:
	var w := 64
	var h := 64
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in w:
			var dx := float(x) - 32.0
			var dy := float(y) - 30.0
			var d := sqrt(dx * dx + dy * dy)
			var c := Color(0, 0, 0, 0)
			if y >= 54 and absf(dx) < 22.0:
				c = Color(0, 0, 0, 0.42)
			# Soft spectral evidence halo
			if d < 28.0 and d >= 20.0:
				c = Color(1.0, 0.80, 0.35, (1.0 - (d - 20.0) / 8.0) * 0.35)
			# Crimson imperial wax seal with brass rim
			if d < 20.0:
				c = Color(0.84, 0.18, 0.15, 1.0) if dx >= 0 else Color(0.58, 0.10, 0.09, 1.0)
				if d >= 16.5:
					c = Color(0.95, 0.80, 0.32, 1.0)
				elif d < 12.0 and d > 8.5:
					c = Color(0.96, 0.86, 0.40, 1.0)
				elif d <= 5.0:
					c = Color(0.14, 0.06, 0.06, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_frame_sprite() -> Image:
	var w := 80
	var h := 104
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var wood := Color(0.38, 0.22, 0.12)
	var gold := Color(0.88, 0.72, 0.30)
	for y in h:
		for x in w:
			var c := Color(0, 0, 0, 0)
			if y >= 96 and x >= 6 and x < 74:
				c = Color(0, 0, 0, 0.45)
			if x >= 6 and x < 74 and y >= 6 and y < 98:
				var outer := x < 14 or x >= 66 or y < 14 or y >= 90
				var trim := (x in [14, 15, 64, 65] or y in [14, 15, 88, 89])
				if outer:
					c = wood if x >= 40 else wood.darkened(0.22)
					if x in [6, 73] or y in [6, 97]:
						c = Color(0.12, 0.07, 0.04, 1.0)
				elif trim:
					c = gold
				else:
					# Sepia archival portrait inside gilded frame
					var n := (_noise(x, y, 709) - 0.5) * 0.08
					c = Color(0.76 + n, 0.74 + n, 0.66 + n, 1.0)
					var dx := float(x) - 40.0
					if Vector2(dx / 9.5, (float(y) - 38.0) / 11.5).length() < 1.0 or (y >= 49 and y < 86 and absf(dx) < 10.0 + float(y - 49) * 0.28):
						c = Color(0.14, 0.13, 0.14, 1.0)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


# --- 5. Silent Hill High-Res Item Inspection Art (64x64) ---

static func _gen_comb_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var lacquer := Color(0.72, 0.12, 0.14)
	var gold := Color(0.85, 0.72, 0.35)
	for y in 64:
		for x in 64:
			var dx: float = (x - 32) / 24.0
			var dy: float = (y - 32) / 18.0
			var c := Color(0, 0, 0, 0)
			# Semi-circular crest of traditional comb
			if (dx * dx + dy * dy) <= 1.0 and y <= 32:
				c = lacquer
				if y < 22 and (x % 6 == 0 or y % 4 == 0):
					c = gold # Inlaid cherry blossom or crest
				elif absf(dx) > 0.75 or y == 32:
					c = lacquer.darkened(0.3)
			# Comb teeth extending down
			elif y > 32 and y < 52 and absf(x - 32) < 22:
				if x % 3 != 0:
					c = Color(0.22, 0.18, 0.14) # Tortoiseshell / wood teeth
					if y > 48:
						c = c.lightened(0.2)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_toolkit_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var steel := Color(0.35, 0.38, 0.42)
	var rust := Color(0.55, 0.28, 0.18)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			# Box body
			if x in range(12, 52) and y in range(24, 52):
				var n := _noise(x, y, 712) * 0.25
				c = steel if n > 0.1 else rust
				if x in [12, 51] or y in [24, 51]:
					c = Color(0.12, 0.12, 0.14)
				elif y in [34, 35]: # Latch divide
					c = Color(0.8, 0.75, 0.3) if absf(x - 32) < 4 else Color(0.1, 0.1, 0.1)
			# Top Handle
			elif y in range(16, 24) and absf(x - 32) < 10 and absf(x - 32) > 6:
				c = Color(0.2, 0.22, 0.24)
			elif y in range(16, 19) and absf(x - 32) <= 7:
				c = Color(0.2, 0.22, 0.24)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_pipe_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var iron := Color(0.42, 0.44, 0.46)
	var blood_rust := Color(0.60, 0.18, 0.12)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			# Diagonal heavy pipe
			var dist: float = absf((x - 12) - (52 - y))
			if dist < 6.0 and x in range(10, 54) and y in range(10, 54):
				var n := _noise(x, y, 888) * 0.3
				c = iron if n > 0.12 else blood_rust
				if dist > 4.5:
					c = c.darkened(0.4)
				elif dist < 1.5:
					c = c.lightened(0.2)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_omamori_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var silk := Color(0.20, 0.35, 0.65) # Navy blue amulet silk
	var gold_knot := Color(0.90, 0.78, 0.30)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			# Hexagonal amulet bag
			if y in range(20, 52) and absf(x - 32) < 16:
				if y < 28 and absf(x - 32) > (y - 20) * 1.8:
					pass # Slanted top shoulders
				else:
					c = silk
					if absf(x - 32) < 2 and y in range(30, 46):
						c = gold_knot # Embroidered talisman kanji
					elif absf(x - 32) < 6 and y in [34, 42]:
						c = gold_knot
			# Cord and knot at neck
			elif y in range(14, 22) and absf(x - 32) < 5:
				c = Color(0.85, 0.15, 0.15) # Red hanging cord
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_capsule_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var brass := Color(0.75, 0.62, 0.28)
	var patina := Color(0.25, 0.55, 0.45) # Green verdigris
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			# Rounded cylinder container
			if x in range(20, 44) and y in range(16, 50):
				var n := _noise(x, y, 999) * 0.35
				c = patina if n < 0.1 else brass
				# Beveled edges and seal bolt
				if x in [20, 43] or y in [16, 49]:
					c = Color(0.2, 0.18, 0.10)
				elif y in [24, 42]: # Sealing bands
					c = Color(0.9, 0.85, 0.4)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_mechanism_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var bronze := Color(0.68, 0.52, 0.32)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			var dx: float = x - 32
			var dy: float = y - 32
			var r: float = sqrt(dx * dx + dy * dy)
			# Clock gear with teeth
			if r <= 22.0:
				var angle: float = atan2(dy, dx)
				var tooth: float = sin(angle * 12.0)
				if r >= 17.0 and tooth > 0.2:
					c = bronze.lightened(0.1)
				elif r < 18.0 and r > 8.0:
					c = bronze if tooth > -0.5 else Color(0.1, 0.08, 0.06)
				elif r <= 8.0:
					c = Color(0.3, 0.25, 0.2)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_recording_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var plastic := Color(0.18, 0.18, 0.20)
	var magnetic_tape := Color(0.32, 0.22, 0.14)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			# Cassette tape body
			if x in range(12, 52) and y in range(20, 46):
				c = plastic
				# White sticker label
				if x in range(18, 46) and y in range(24, 42):
					c = Color(0.85, 0.82, 0.78)
					# Twin tape reels
					if (absf(x - 24) < 4 and absf(y - 33) < 4) or (absf(x - 40) < 4 and absf(y - 33) < 4):
						c = Color(0.95, 0.95, 0.95)
					elif absf(x - 32) < 5 and absf(y - 33) < 3:
						c = magnetic_tape
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_photo_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var paper := Color(0.92, 0.90, 0.85)
	var ink := Color(0.18, 0.16, 0.18)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			if x in range(14, 50) and y in range(12, 54):
				c = paper
				# Inner dark photographic area
				if x in range(18, 46) and y in range(16, 44):
					var n := _noise(x, y, 444) * 0.15
					c = Color(0.3 + n, 0.32 + n, 0.34 + n)
					# Ghostly shadow figure
					if absf(x - 32) < (44 - y) * 0.4 and y > 24:
						c = ink
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


static func _gen_signature_art() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var parchment := Color(0.86, 0.82, 0.72)
	var blood_seal := Color(0.78, 0.15, 0.12)
	for y in 64:
		for x in 64:
			var c := Color(0, 0, 0, 0)
			if x in range(14, 50) and y in range(12, 52):
				c = parchment
				# Official vermilion wax / inkan stamp
				if absf(x - 40) < 5 and absf(y - 42) < 5:
					c = blood_seal
				# Black ink calligraphic lines
				elif y in [22, 28, 34] and x in range(18, 38) and x % 3 != 0:
					c = Color(0.12, 0.10, 0.10)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img

