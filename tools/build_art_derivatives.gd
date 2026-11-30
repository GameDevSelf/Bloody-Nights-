extends SceneTree
## Generates art derivatives for Bloody Nights:
## 1. Sobel normal maps (*_n.png) for all 5 PBR architectural wall/floor textures
## 2. Single-item 256x256 cropped evidence front plates + archival reverse-side note plates
## 3. 4-frame animated walk/idle horizontal sprite strips (384x160 = 4x 96x160) for all 5 entities
## Run: godot --headless --path . --script res://tools/build_art_derivatives.gd

const AssetsRef = preload("res://scripts/assets.gd")


func _init() -> void:
	_build_normal_maps()
	_build_evidence_crops()
	_build_animated_strips()
	print("Art derivatives build complete.")
	quit(0)


func _build_normal_maps() -> void:
	var textures := [
		"res://assets/art/textures/tex_wall_bloody_brick.png",
		"res://assets/art/textures/tex_floor_veranda_marble.png",
		"res://assets/art/textures/tex_sh_rusted_grating.png",
		"res://assets/art/textures/tex_sh_corroded_concrete.png",
		"res://assets/art/textures/tex_sh_tatami_shoji.png",
	]
	for path in textures:
		var abs_in := ProjectSettings.globalize_path(path)
		var src := Image.new()
		if src.load(abs_in) != OK:
			push_warning("Could not load " + abs_in)
			continue
		src.resize(256, 256, Image.INTERPOLATE_BILINEAR)
		var out := Image.create(256, 256, false, Image.FORMAT_RGB8)
		var strength := 2.6
		for y in 256:
			var ym := (y + 255) % 256
			var yp := (y + 1) % 256
			for x in 256:
				var xm := (x + 255) % 256
				var xp := (x + 1) % 256
				var tl := src.get_pixel(xm, ym).get_luminance()
				var l := src.get_pixel(xm, y).get_luminance()
				var bl := src.get_pixel(xm, yp).get_luminance()
				var t := src.get_pixel(x, ym).get_luminance()
				var b := src.get_pixel(x, yp).get_luminance()
				var tr := src.get_pixel(xp, ym).get_luminance()
				var r := src.get_pixel(xp, y).get_luminance()
				var br := src.get_pixel(xp, yp).get_luminance()
				var dx := (tr + 2.0 * r + br) - (tl + 2.0 * l + bl)
				var dy := (bl + 2.0 * b + br) - (tl + 2.0 * t + tr)
				var n := Vector3(-dx * strength, -dy * strength, 1.0).normalized()
				out.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
		var out_path := abs_in.replace(".png", "_n.png")
		out.save_png(out_path)
		print("Normal map:", out_path)


func _build_evidence_crops() -> void:
	# Grid quadrant crops (2x2 or 3-col regions) from authored multi-item sheets
	var specs := {
		"crew_photo": ["res://assets/art/items/evidence_sheet_foundation.png", Vector2(0.02, 0.05), Vector2(0.46, 0.45)],
		"capsule": ["res://assets/art/items/evidence_sheet_foundation.png", Vector2(0.52, 0.05), Vector2(0.46, 0.45)],
		"original_photo": ["res://assets/art/items/evidence_sheet_foundation.png", Vector2(0.25, 0.50), Vector2(0.50, 0.46)],
		"torn_log": ["res://assets/art/items/evidence_sheet_clock_tower.png", Vector2(0.02, 0.05), Vector2(0.46, 0.45)],
		"clock_mechanism": ["res://assets/art/items/evidence_sheet_clock_tower.png", Vector2(0.52, 0.05), Vector2(0.46, 0.45)],
		"night_worker_belongings": ["res://assets/art/items/evidence_sheet_clock_tower.png", Vector2(0.24, 0.50), Vector2(0.52, 0.46)],
		"verdict_recording": ["res://assets/art/items/evidence_sheet_tunnel_cells.png", Vector2(0.02, 0.05), Vector2(0.46, 0.45)],
		"cell_register": ["res://assets/art/items/evidence_sheet_tunnel_cells.png", Vector2(0.52, 0.05), Vector2(0.46, 0.45)],
		"official_signature": ["res://assets/art/items/evidence_sheet_tunnel_cells.png", Vector2(0.24, 0.50), Vector2(0.52, 0.46)],
		"comb": ["res://assets/art/items/props_and_camcorder.png", Vector2(0.02, 0.05), Vector2(0.46, 0.45)],
		"toolkit": ["res://assets/art/items/props_and_camcorder.png", Vector2(0.52, 0.05), Vector2(0.46, 0.45)],
		"omamori": ["res://assets/art/items/props_and_camcorder.png", Vector2(0.24, 0.50), Vector2(0.52, 0.46)],
	}
	var out_dir := ProjectSettings.globalize_path("res://assets/art/items/crops")
	DirAccess.make_dir_recursive_absolute(out_dir)

	var sheet_cache := {}
	for id in specs:
		var s: Array = specs[id]
		var spath: String = ProjectSettings.globalize_path(s[0])
		if not sheet_cache.has(spath):
			var img := Image.new()
			if img.load(spath) == OK:
				sheet_cache[spath] = img
		if not sheet_cache.has(spath):
			continue
		var src: Image = sheet_cache[spath]
		var sw := src.get_width()
		var sh := src.get_height()
		var rx := int(s[1].x * sw)
		var ry := int(s[1].y * sh)
		var rw := clampi(int(s[2].x * sw), 64, sw - rx)
		var rh := clampi(int(s[2].y * sh), 64, sh - ry)
		var crop := src.get_region(Rect2i(rx, ry, rw, rh))
		crop.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		crop.save_png(out_dir.path_join(id + ".png"))

		# Reverse-side archival plate with aged parchment, redaction bars & crimson seal
		var back := Image.create(256, 256, false, Image.FORMAT_RGBA8)
		for y in 256:
			for x in 256:
				var edge := minf(minf(float(x), float(255 - x)), minf(float(y), float(255 - y)))
				var vig := clampf(edge / 26.0, 0.45, 1.0)
				var c := Color(0.84 * vig, 0.78 * vig, 0.66 * vig, 1.0)
				# Ruled archival ledger lines & redacted ink blocks
				if y % 26 == 18 and x > 22 and x < 234:
					c = Color(0.32, 0.28, 0.24, 1.0)
				elif (y in range(52, 64) or y in range(104, 116) or y in range(156, 168)) and x > 32 and x < 190:
					c = Color(0.09, 0.08, 0.09, 1.0)
				# Crimson official "REDACTED / 10:13" wax stamp in bottom-right
				var d := Vector2(float(x) - 196.0, float(y) - 196.0).length()
				if d < 28.0 and (d > 22.0 or d < 14.0):
					c = Color(0.76, 0.14, 0.12, 1.0)
				back.set_pixel(x, y, c)
		back.save_png(out_dir.path_join(id + "_back.png"))
	print("Evidence front+back crops saved:", specs.size())


func _build_animated_strips() -> void:
	var out_dir := ProjectSettings.globalize_path("res://assets/art/sprites")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var kinds := {
		"official": "char_official",
		"worker": "char_worker",
		"night": "char_night",
		"voices": "char_voices",
		"ghost": "char_ghost",
	}
	for k in kinds:
		var base_tex := AssetsRef.get_tex(kinds[k])
		var base_img := base_tex.get_image()
		var fw := 96
		var fh := 160
		var strip := Image.create(fw * 4, fh, false, Image.FORMAT_RGBA8)
		strip.fill(Color(0, 0, 0, 0))
		# Build 4 animation frames: idle, stride-left, stride-right, lunge-forward
		var y_shifts := [0, -3, 0, -5]
		var x_leans := [0, -2, 2, 0]
		var leg_swings := [0, 3, -3, 2]
		for f in 4:
			var ox := f * fw
			var bw := base_img.get_width()
			var bh := base_img.get_height()
			var pad_x := (fw - bw) / 2
			var pad_y := fh - bh
			for y in bh:
				var leg_zone := float(y) / float(bh) > 0.65
				var head_zone := float(y) / float(bh) < 0.28
				for x in bw:
					var px_col := base_img.get_pixel(x, y)
					if px_col.a <= 0.01:
						continue
					var dx: int = int(x_leans[f])
					if leg_zone:
						dx += int(leg_swings[f]) * (1 if x >= bw / 2 else -1)
					elif head_zone and f == 3:
						px_col = px_col.lightened(0.12) # intense lunge eye/mask highlight
					var dy: int = int(y_shifts[f])
					var tx := clampi(ox + pad_x + x + dx, ox, ox + fw - 1)
					var ty := clampi(pad_y + y + dy, 0, fh - 1)
					strip.set_pixel(tx, ty, px_col)
		strip.save_png(out_dir.path_join("strip_" + k + ".png"))
	print("4-frame animated strips saved:", kinds.size())
