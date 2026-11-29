extends CanvasLayer
## Silent Hill / Persona style 3D Item Inspection Modal.
## Displays close-up procedural item rendering, title, lore, and "OK / Confirm" prompt.

signal closed

var _panel: Panel
var _item_texture: TextureRect
var _title_label: Label
var _lore_label: Label
var _confirm_btn: Button

const LORE_DATABASE := {
	"crew_photo": {
		"title": "FOUNDATION CREW PHOTOGRAPH",
		"lore": "An official 1974 photograph of the ground-breaking ceremony.\nEight men stand beside the cornerstone. Under closer inspection, the negative reveals a ninth silhouette buried behind the foundation forms.",
		"tex": "sheet_foundation"
	},
	"capsule": {
		"title": "SEALED TIME CAPSULE",
		"lore": "A bronze memorial capsule meant to be opened fifty years later.\nThe lead seal has been warped and scratched from the inside out.",
		"tex": "sheet_foundation"
	},
	"original_photo": {
		"title": "RECREATED ORIGINAL PHOTOGRAPH",
		"lore": "Re-photographed at the exact historic azimuth.\nThe spectral figure aligns precisely with the cornerstone records.",
		"tex": "sheet_foundation"
	},
	"torn_log": {
		"title": "TORN CLOCK TOWER LOG",
		"lore": "A maintenance ledger from October 13th.\nThe bottom half of the log sheet was violently sheared off with industrial shears.",
		"tex": "sheet_clock_tower"
	},
	"clock_mechanism": {
		"title": "STOPPED CLOCK MECHANISM",
		"lore": "A heavy bronze escapement gear jammed with carbonized hair and cloth.\nIt ceased ticking at precisely 10:13 PM.",
		"tex": "sheet_clock_tower"
	},
	"night_worker_belongings": {
		"title": "NIGHT WORKER'S BELONGINGS",
		"lore": "A worker's ID badge, an unlit kerosene lamp, and a steel pipe.\nThe shift records claim this man never clocked in.",
		"tex": "sheet_clock_tower"
	},
	"verdict_recording": {
		"title": "TUNNEL VERDICT RECORDING",
		"lore": "A magnetic cassette tape recovered from the basement holding tunnel.\nWhispering voices plead against an impending concrete pour.",
		"tex": "sheet_tunnel_cells"
	},
	"cell_register": {
		"title": "HOLDING CELL REGISTER",
		"lore": "Names and registry numbers have been systematically redacted using heavy industrial ink.\nOnly date markers remain.",
		"tex": "sheet_tunnel_cells"
	},
	"official_signature": {
		"title": "OFFICIAL'S VERMILION SEAL",
		"lore": "The government authorization order bearing the superintendent's crimson inkan seal.\nIt authorized the sealing of the lower foundation levels.",
		"tex": "sheet_tunnel_cells"
	},
	"comb": {
		"title": "CRIMSON CEREMONIAL COMB",
		"lore": "A traditional tortoiseshell comb lacquered in deep vermilion.\nIt smells faintly of river mud and incense.",
		"tex": "sheet_props"
	},
	"toolkit": {
		"title": "MAINTENANCE TOOLKIT",
		"lore": "An oxidized steel toolbox containing heavy wrenches, pliers, and a rusted latch key.",
		"tex": "sheet_props"
	},
	"omamori": {
		"title": "PROTECTIVE OMAMORI TALISMAN",
		"lore": "A worn fabric amulet dedicated to warding off curses and restless spirits.\nThe interior talisman paper is burnt to ash.",
		"tex": "item_omamori"
	}
}


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	visible = false


func _setup_ui() -> void:
	# Root dark overlay
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.02, 0.04, 0.88)
	add_child(bg)

	# Silent Hill style inspection frame
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.size = Vector2(560, 380)
	_panel.position = (Vector2(960, 540) - _panel.size) * 0.5
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.09, 0.96)
	sb.border_width_left = 3
	sb.border_width_top = 3
	sb.border_width_right = 3
	sb.border_width_bottom = 3
	sb.border_color = Color(0.72, 0.16, 0.14, 0.9) # Crimson accent
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 24
	vbox.offset_top = 20
	vbox.offset_right = -24
	vbox.offset_bottom = -20
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	_panel.add_child(vbox)

	# Item Header
	_title_label = Label.new()
	_title_label.name = "TitleLabel"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 20)
	_title_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88))
	vbox.add_child(_title_label)

	# Decorative separator
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(0.68, 0.18, 0.14, 0.7)
	vbox.add_child(sep)

	# Center Item Presentation (Large 3D inspection render)
	var center := CenterContainer.new()
	center.name = "ItemCenter"
	center.custom_minimum_size = Vector2(0, 140)
	vbox.add_child(center)

	_item_texture = TextureRect.new()
	_item_texture.name = "ItemTexture"
	_item_texture.custom_minimum_size = Vector2(128, 128)
	_item_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_item_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	center.add_child(_item_texture)

	# Lore description text
	_lore_label = Label.new()
	_lore_label.name = "LoreLabel"
	_lore_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lore_label.add_theme_font_size_override("font_size", 14)
	_lore_label.add_theme_color_override("font_color", Color(0.82, 0.84, 0.86))
	vbox.add_child(_lore_label)

	# Confirm Action Button
	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmBtn"
	_confirm_btn.text = "[ ENTER / SPACE ]  TAKE AND DOCUMENT"
	_confirm_btn.custom_minimum_size = Vector2(260, 42)
	_confirm_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.14, 0.16, 0.20)
	btn_sb.border_width_left = 2
	btn_sb.border_width_top = 2
	btn_sb.border_width_right = 2
	btn_sb.border_width_bottom = 2
	btn_sb.border_color = Color(0.72, 0.16, 0.14)
	_confirm_btn.add_theme_stylebox_override("normal", btn_sb)
	_confirm_btn.pressed.connect(_on_confirm_pressed)
	vbox.add_child(_confirm_btn)


func inspect_item(item_id: String) -> void:
	var info: Dictionary = LORE_DATABASE.get(item_id, {
		"title": "UNKNOWN EVIDENCE OBJECT",
		"lore": "An artifact tied to the building's historical trauma.",
		"tex": "anomaly_object"
	})
	_title_label.text = info["title"]
	_lore_label.text = info["lore"]
	_item_texture.texture = Assets.get_tex(info["tex"])

	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_confirm_btn.grab_focus()

	# Gentle breathing scale pulse for the inspected item
	var tw := create_tween().set_loops()
	tw.tween_property(_item_texture, "scale", Vector2(1.08, 1.08), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_item_texture, "scale", Vector2(1.0, 1.0), 1.2).set_trans(Tween.TRANS_SINE)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_E)):
		get_viewport().set_input_as_handled()
		_on_confirm_pressed()


func _on_confirm_pressed() -> void:
	visible = false
	get_tree().paused = false
	closed.emit()
