extends CanvasLayer
## Silent Hill / Persona 3 Item Inspection Modal with:
## - Single cropped 256x256 archival plates + [F] FLIP DOCUMENT reverse-side notes
## - Live interactive 3D .glb prop inspection SubViewport (auto-rotate + mouse-drag orbit + scroll zoom)

signal closed

var _panel: Panel
var _item_texture: TextureRect
var _vp3d_box: SubViewportContainer
var _vp3d: SubViewport
var _prop_pivot: Node3D
var _title_label: Label
var _lore_label: Label
var _flip_btn: Button
var _confirm_btn: Button
var _pulse_tween: Tween

var _current_id := ""
var _flipped := false
var _zoom := 1.0
var _dragging := false

const LORE_DATABASE := {
	"crew_photo": {
		"title": "FOUNDATION CREW PHOTOGRAPH",
		"lore": "An official 1974 photograph of the ground-breaking ceremony.\nEight men stand beside the cornerstone. Under closer inspection, the negative reveals a ninth silhouette buried behind the foundation forms.",
		"back": "REVERSE STAMP [ARCHIVE 1974-10-13]:\n'Retouch print before public exhibition. Remove figure standing behind pillar #4 — by order of the Superintendent.'",
		"crop": "crop_crew_photo", "prop": "PropPhoto"
	},
	"capsule": {
		"title": "SEALED TIME CAPSULE",
		"lore": "A bronze memorial capsule meant to be opened fifty years later.\nThe lead seal has been warped and scratched from the inside out.",
		"back": "ENGRAVED INSIDE LID:\n'WE ARE STILL DOWN HERE. THE CONCRETE HAS NOT SET. DO NOT LET THEM SIGN THE LEDGER.'",
		"crop": "crop_capsule", "prop": "PropCapsule"
	},
	"original_photo": {
		"title": "RECREATED ORIGINAL PHOTOGRAPH",
		"lore": "Re-photographed at the exact historic azimuth.\nThe spectral figure aligns precisely with the cornerstone records.",
		"back": "DEVELOPER MARGIN NOTE:\n'Exposure 10:13 PM. Every erased name now sits in the frame where it belongs. The cycle can end.'",
		"crop": "crop_original_photo", "prop": "PropPhoto"
	},
	"torn_log": {
		"title": "TORN CLOCK TOWER LOG",
		"lore": "A maintenance ledger from October 13th.\nThe bottom half of the log sheet was violently sheared off with industrial shears.",
		"back": "BLEED-THROUGH CARBON IMPRINT:\n'22:12 — Gate locked from outside. Night shift worker reported hearing knocking inside sub-level shaft.'",
		"crop": "crop_torn_log", "prop": "PropSeal"
	},
	"clock_mechanism": {
		"title": "STOPPED CLOCK MECHANISM",
		"lore": "A heavy bronze escapement gear jammed with carbonized hair and cloth.\nIt ceased ticking at precisely 10:13 PM.",
		"back": "FOUNDRY MARKING:\n'Gillett & Johnston, Croydon. Balance wheel forcibly wedged during the 10:13 PM chime.'",
		"crop": "crop_clock_mechanism", "prop": "PropGear"
	},
	"night_worker_belongings": {
		"title": "NIGHT WORKER'S BELONGINGS",
		"lore": "A worker's ID badge, an unlit kerosene lamp, and a steel pipe.\nThe shift records claim this man never clocked in.",
		"back": "SCRATCHED ON LUNCH TIN BASE:\n'Shift #13 — Clock Tower Watch. If I do not return by dawn, check the foundation holding cells.'",
		"crop": "crop_night_worker_belongings", "prop": "PropCapsule"
	},
	"verdict_recording": {
		"title": "TUNNEL VERDICT RECORDING",
		"lore": "A magnetic cassette tape recovered from the basement holding tunnel.\nWhispering voices plead against an impending concrete pour.",
		"back": "CASSETTE SPINE LABEL:\n'EVIDENCE TAPE B-04 — DO NOT TRANSCRIBE. SEALED UNDER PUBLIC WORKS DIRECTIVE 13.'",
		"crop": "crop_verdict_recording", "prop": "PropTape"
	},
	"cell_register": {
		"title": "HOLDING CELL REGISTER",
		"lore": "Names and registry numbers have been systematically redacted using heavy industrial ink.\nOnly date markers remain.",
		"back": "UNREDACTED MARGIN INITIALS:\n'Two detainees transferred to East Foundation Pour — 13 OCT, 22:13. No release order issued.'",
		"crop": "crop_cell_register", "prop": "PropSeal"
	},
	"official_signature": {
		"title": "OFFICIAL'S VERMILION SEAL",
		"lore": "The government authorization order bearing the superintendent's crimson inkan seal.\nIt authorized the sealing of the lower foundation levels.",
		"back": "COUNTER-SIGNATURE (PENCIL):\n'Approved immediately. No inquiry will be opened. Close the hall and archive the photographs.'",
		"crop": "crop_official_signature", "prop": "PropSeal"
	},
	"comb": {
		"title": "CRIMSON CEREMONIAL COMB",
		"lore": "A traditional tortoiseshell comb lacquered in deep vermilion.\nIt smells faintly of river mud and incense.",
		"back": "INSCRIPTION: 'Kuala Lumpur — 1897.'",
		"crop": "crop_comb", "prop": "PropSeal"
	},
	"toolkit": {
		"title": "MAINTENANCE TOOLKIT",
		"lore": "An oxidized steel toolbox containing heavy wrenches, pliers, and a rusted latch key.",
		"back": "STAMPED ON LID: 'PWD MAINTENANCE — TOWER WING.'",
		"crop": "crop_toolkit", "prop": "PropGear"
	},
	"omamori": {
		"title": "PROTECTIVE OMAMORI TALISMAN",
		"lore": "A worn fabric amulet dedicated to warding off curses and restless spirits.\nThe interior talisman paper is burnt to ash.",
		"back": "CHARRED SLIP: 'May the bell ring past ten-thirteen.'",
		"crop": "crop_omamori", "prop": "PropSeal"
	}
}


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	visible = false


func _setup_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.02, 0.04, 0.90)
	add_child(bg)

	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.theme = UITheme.get_theme()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -390.0
	_panel.offset_right = 390.0
	_panel.offset_top = -255.0
	_panel.offset_bottom = 255.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.09, 0.97)
	sb.set_border_width_all(3)
	sb.border_color = Color(0.75, 0.16, 0.14, 0.95)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 26
	vbox.offset_top = 20
	vbox.offset_right = -26
	vbox.offset_bottom = -20
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	_panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_override("font", UITheme.font("header"))
	_title_label.add_theme_font_size_override("font_size", 22)
	_title_label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.86))
	vbox.add_child(_title_label)

	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(0.72, 0.18, 0.14, 0.75)
	vbox.add_child(sep)

	# Dual presentation row: Cropped Archival Plate + Interactive 3D Rotating .glb Prop
	var visual_row := HBoxContainer.new()
	visual_row.alignment = BoxContainer.ALIGNMENT_CENTER
	visual_row.add_theme_constant_override("separation", 24)
	vbox.add_child(visual_row)

	var plate_frame := PanelContainer.new()
	plate_frame.custom_minimum_size = Vector2(210, 210)
	visual_row.add_child(plate_frame)
	_item_texture = TextureRect.new()
	_item_texture.custom_minimum_size = Vector2(188, 188)
	_item_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_item_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	plate_frame.add_child(_item_texture)

	if DisplayServer.get_name() != "headless":
		var vp_panel := PanelContainer.new()
		vp_panel.custom_minimum_size = Vector2(230, 210)
		visual_row.add_child(vp_panel)
		_vp3d_box = SubViewportContainer.new()
		_vp3d_box.custom_minimum_size = Vector2(210, 190)
		_vp3d_box.stretch = true
		vp_panel.add_child(_vp3d_box)

		_vp3d = SubViewport.new()
		_vp3d.own_world_3d = true
		_vp3d.transparent_bg = false
		_vp3d.size = Vector2i(210, 190)
		_vp3d_box.add_child(_vp3d)

		var root3 := Node3D.new()
		_vp3d.add_child(root3)
		var env := WorldEnvironment.new()
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Color(0.03, 0.04, 0.06)
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Color(0.45, 0.48, 0.54)
		e.ambient_light_energy = 0.85
		env.environment = e
		root3.add_child(env)
		var key_l := DirectionalLight3D.new()
		key_l.light_color = Color(1.0, 0.90, 0.76)
		key_l.light_energy = 1.6
		key_l.rotation_degrees = Vector3(-35, 35, 0)
		root3.add_child(key_l)
		var cam := Camera3D.new()
		cam.position = Vector3(0.0, 0.15, 1.55)
		cam.fov = 45.0
		root3.add_child(cam)
		_prop_pivot = Node3D.new()
		root3.add_child(_prop_pivot)
		var pscn := Assets.get_model("evidence_props")
		if pscn:
			var pinst := pscn.instantiate()
			_prop_pivot.add_child(pinst)

	_lore_label = Label.new()
	_lore_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lore_label.add_theme_font_override("font", UITheme.font("serif"))
	_lore_label.add_theme_font_size_override("font_size", 15)
	_lore_label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.90))
	vbox.add_child(_lore_label)

	var hint_lbl := Label.new()
	hint_lbl.text = "DRAG 3D MODEL TO ROTATE   |   SCROLL TO ZOOM   |   [F] FLIP ARCHIVE REVERSE"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_override("font", UITheme.font("mono"))
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.45, 0.88, 0.72, 0.85))
	vbox.add_child(hint_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 18)
	vbox.add_child(btn_row)

	_flip_btn = Button.new()
	_flip_btn.text = "[ F ]  FLIP REVERSE"
	_flip_btn.custom_minimum_size = Vector2(200, 40)
	_flip_btn.pressed.connect(_toggle_flip)
	btn_row.add_child(_flip_btn)

	_confirm_btn = Button.new()
	_confirm_btn.text = "[ ENTER / SPACE ]  DOCUMENT"
	_confirm_btn.custom_minimum_size = Vector2(250, 40)
	_confirm_btn.pressed.connect(_on_confirm_pressed)
	btn_row.add_child(_confirm_btn)


func _process(delta: float) -> void:
	if not visible or _prop_pivot == null:
		return
	if not _dragging:
		_prop_pivot.rotation.y += delta * 0.75


func _show_3d_prop(prop_name: String) -> void:
	if _prop_pivot == null:
		return
	for root_inst in _prop_pivot.get_children():
		for child in root_inst.get_children():
			if child is Node3D:
				child.visible = (child.name == prop_name)


func inspect_item(item_id: String) -> void:
	_current_id = item_id
	_flipped = false
	_zoom = 1.0
	_dragging = false
	_refresh_view()
	visible = true
	get_tree().paused = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_confirm_btn.grab_focus()


func _refresh_view() -> void:
	var info: Dictionary = LORE_DATABASE.get(_current_id, {
		"title": "UNKNOWN EVIDENCE OBJECT",
		"lore": "An artifact tied to the building's historical trauma.",
		"back": "REVERSE MARKING UNREADABLE.",
		"crop": "anomaly_object", "prop": "PropCapsule"
	})
	_title_label.text = info["title"] + ("  [REVERSE SIDE]" if _flipped else "")
	_lore_label.text = info["back"] if _flipped else info["lore"]
	var tex_key: String = (info["crop"] + "_back") if _flipped else info["crop"]
	var tex := Assets.get_tex(tex_key)
	_item_texture.texture = tex if tex else Assets.get_tex("anomaly_object")
	_item_texture.scale = Vector2(_zoom, _zoom)
	_show_3d_prop(info.get("prop", "PropCapsule"))


func _toggle_flip() -> void:
	_flipped = not _flipped
	CameraState.sound.emit("blip")
	_refresh_view()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom = clampf(_zoom + 0.12, 0.8, 1.7)
			if _prop_pivot:
				_prop_pivot.scale = Vector3(_zoom, _zoom, _zoom)
			_item_texture.scale = Vector2(_zoom, _zoom)
			get_viewport().set_input_as_handled()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = clampf(_zoom - 0.12, 0.8, 1.7)
			if _prop_pivot:
				_prop_pivot.scale = Vector3(_zoom, _zoom, _zoom)
			_item_texture.scale = Vector2(_zoom, _zoom)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging and _prop_pivot:
		_prop_pivot.rotation.y += event.relative.x * 0.014
		_prop_pivot.rotation.x = clampf(_prop_pivot.rotation.x + event.relative.y * 0.012, -1.1, 1.1)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F:
		get_viewport().set_input_as_handled()
		_toggle_flip()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_E)):
		get_viewport().set_input_as_handled()
		_on_confirm_pressed()


func _on_confirm_pressed() -> void:
	if _pulse_tween:
		_pulse_tween.kill()
	_item_texture.scale = Vector2.ONE
	if _prop_pivot:
		_prop_pivot.scale = Vector3.ONE
	visible = false
	get_tree().paused = false
	var main := get_parent()
	if main and main.get("fp_view") and main.get("mode") == main.Mode.PLAYING:
		main.fp_view.capture_mouse()
	closed.emit()
