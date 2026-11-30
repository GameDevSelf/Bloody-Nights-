class_name UITheme
extends RefCounted
## Unified Persona 3 Reload / Silent Hill / Outlast UI theme, font roles,
## HUD colorblind palette helpers, and keyboard/gamepad prompt auto-swapping.

const FONT_HEADER := "res://assets/fonts/header_sans.ttf"
const FONT_BODY := "res://assets/fonts/body_sans.ttf"
const FONT_MONO := "res://assets/fonts/hud_mono.ttf"
const FONT_SERIF := "res://assets/fonts/archive_serif.ttf"

static var _font_cache := {}
static var _theme_cache: Theme
static var last_gamepad := false


static func font(role: String = "body") -> Font:
	if _font_cache.has(role):
		return _font_cache[role]
	var path := FONT_BODY
	match role:
		"header": path = FONT_HEADER
		"mono": path = FONT_MONO
		"serif": path = FONT_SERIF
		_: path = FONT_BODY
	var f: Font = null
	if ResourceLoader.exists(path):
		f = load(path) as Font
	if f == null:
		f = ThemeDB.fallback_font
	_font_cache[role] = f
	return f


static func track_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.35):
		last_gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		last_gamepad = false


static func glyph(kb: String, pad: String) -> String:
	return pad if last_gamepad else kb


static func palette_index(name: String) -> int:
	match name:
		"WHITE": return 1
		"AMBER": return 2
		_: return 0


static func hud_color(palette_name: String = "GREEN") -> Color:
	match palette_name:
		"WHITE":
			return Color(0.86, 0.94, 0.98, 0.94)
		"AMBER":
			return Color(1.0, 0.78, 0.32, 0.94)
		_:
			return Color(0.55, 1.0, 0.80, 0.92)


static func get_theme() -> Theme:
	if _theme_cache != null:
		return _theme_cache
	var t := Theme.new()
	t.default_font = font("body")
	t.default_font_size = 16

	var btn_norm := StyleBoxFlat.new()
	btn_norm.bg_color = Color(0.05, 0.09, 0.18, 0.92)
	btn_norm.border_color = Color(0.22, 0.68, 0.92, 0.9)
	btn_norm.set_border_width_all(2)
	btn_norm.skew = Vector2(-0.08, 0.0)
	btn_norm.set_content_margin_all(10)

	var btn_hover := StyleBoxFlat.new()
	btn_hover.bg_color = Color(0.46, 0.09, 0.10, 0.96)
	btn_hover.border_color = Color(0.38, 1.0, 0.65, 1.0)
	btn_hover.set_border_width_all(3)
	btn_hover.skew = Vector2(-0.08, 0.0)
	btn_hover.set_content_margin_all(10)

	var btn_dis := StyleBoxFlat.new()
	btn_dis.bg_color = Color(0.05, 0.06, 0.08, 0.6)
	btn_dis.border_color = Color(0.22, 0.24, 0.28, 0.5)
	btn_dis.set_border_width_all(1)
	btn_dis.set_content_margin_all(10)

	t.set_stylebox("normal", "Button", btn_norm)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_hover)
	t.set_stylebox("disabled", "Button", btn_dis)
	t.set_color("font_color", "Button", Color(0.88, 0.95, 1.0))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.95, 0.48))
	t.set_color("font_focus_color", "Button", Color(1.0, 0.95, 0.48))
	t.set_font("font", "Button", font("header"))

	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.03, 0.05, 0.11, 0.95)
	panel_sb.border_color = Color(0.25, 0.85, 0.60, 0.85)
	panel_sb.set_border_width_all(2)
	panel_sb.set_content_margin_all(18)
	t.set_stylebox("panel", "PanelContainer", panel_sb)

	_theme_cache = t
	return t
