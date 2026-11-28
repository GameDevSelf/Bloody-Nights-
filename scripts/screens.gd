extends CanvasLayer
## Title, ending and stage-card screens. Built in code so there is no scene to keep in sync.

var _bg: ColorRect
var _title: Label
var _body: Label
var _prompt: Label
var _card: Label
var _card_tween: Tween


func _ready() -> void:
	layer = 30
	_bg = ColorRect.new()
	_bg.color = Color(0.02, 0.02, 0.03, 1.0)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(760, 0)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 22)
	_bg.add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 40)
	_title.add_theme_color_override("font_color", Color(0.75, 0.1, 0.1))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)
	_body = Label.new()
	_body.add_theme_font_size_override("font_size", 17)
	_body.add_theme_color_override("font_color", Color(0.75, 0.78, 0.8))
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)
	_prompt = Label.new()
	_prompt.add_theme_color_override("font_color", Color(0.55, 0.6, 0.62))
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_prompt)
	_card = Label.new()
	_card.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.position.y = 28
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.add_theme_font_size_override("font_size", 22)
	_card.add_theme_color_override("font_color", Color(0.85, 0.8, 0.8))
	_card.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	_card.add_theme_constant_override("outline_size", 6)
	_card.modulate.a = 0.0
	add_child(_card)


func is_covering() -> bool:
	return _bg.visible


func show_text(title: String, body: String, prompt: String) -> void:
	_title.text = title
	_body.text = body
	_prompt.text = prompt
	_bg.visible = true
	# A stage card still fading must not sit on top of a full screen.
	if _card_tween:
		_card_tween.kill()
	_card.modulate.a = 0.0


func show_title() -> void:
	show_text("BLOODY NIGHTS",
		"You are a freelance photographer, hired to document an old building.\n\nThe official record and the photographs disagree. At 10:13 PM the building replays a night someone erased.\n\nThe camcorder shows what the eye cannot. Look, photograph, collect evidence. You cannot fight what lives here. Hide or run.\n\nWASD move   Shift run   Q camcorder   Space photo   E hide   Tab case file   Esc pause",
		"Press Enter to begin" + ("     Best score: %d (rank %s)" % [Records.best(), RankRules.rank(Records.best())] if Records.best() > 0 else ""))


func hide_all() -> void:
	_bg.visible = false


## A short title card at the start of a stage. Fades by itself.
func stage_card(title: String, subtitle: String) -> void:
	_card.text = "%s\n%s" % [title, subtitle]
	_card.modulate.a = 1.0
	if _card_tween:
		_card_tween.kill()
	_card_tween = create_tween()
	_card_tween.tween_property(_card, "modulate:a", 0.0, 1.5).set_delay(2.5)
