extends CanvasLayer
## Narrative cinematic cutscene controller for Bloody Nights.
## Handles intro prologue (legends of the Kuzunodai facility, assignment)
## and 3 distinct cinematic endings: True ("Break the Cycle"), Bad ("Sealed"), Normal ("Official Record").

signal cutscene_completed(sequence_name: String)

var _bg: ColorRect
var _art_rect: TextureRect
var _subtitle_label: Label
var _prompt_label: Label

var _current_sequence: Array = []
var _step_idx := 0
var _busy := false


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_ui()
	visible = false


func _setup_ui() -> void:
	_bg = ColorRect.new()
	_bg.name = "Bg"
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(0.02, 0.02, 0.03, 1.0)
	add_child(_bg)

	_art_rect = TextureRect.new()
	_art_rect.name = "ArtRect"
	_art_rect.set_anchors_preset(Control.PRESET_CENTER)
	_art_rect.offset_left = -430.0
	_art_rect.offset_right = 430.0
	_art_rect.offset_top = -275.0
	_art_rect.offset_bottom = 185.0
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_art_rect)

	_subtitle_label = Label.new()
	_subtitle_label.name = "SubtitleLabel"
	_subtitle_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_subtitle_label.offset_left = 80
	_subtitle_label.offset_right = -80
	_subtitle_label.offset_top = -140
	_subtitle_label.offset_bottom = -60
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", 16)
	_subtitle_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96))
	add_child(_subtitle_label)

	_prompt_label = Label.new()
	_prompt_label.name = "PromptLabel"
	_prompt_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_prompt_label.offset_top = -50
	_prompt_label.offset_bottom = -20
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.text = "[ SPACE / ENTER ]  CONTINUE"
	_prompt_label.add_theme_font_size_override("font_size", 12)
	_prompt_label.add_theme_color_override("font_color", Color(0.55, 0.58, 0.62))
	add_child(_prompt_label)


func play_intro() -> void:
	_current_sequence = [
		{
			"tex": "cutscene_intro",
			"text": "OCTOBER 1974. The Kuzunodai Government Facility was erected atop an ancient riverbed cemetery.\nThe official charter promised progress, order, and modernization."
		},
		{
			"tex": "art_char_worker",
			"text": "Beneath the celebrations, rumors whispered of workers disappearing during the midnight concrete pours.\nOfficial maintenance records for October 13th were systematically redacted."
		},
		{
			"tex": "art_char_official",
			"text": "Superintendent Moriyama signed the sealing decrees behind closed doors.\nNo graves. No names. Only a clean facade of white plaster over blood-red brick."
		},
		{
			"tex": "cutscene_hall",
			"text": "NOVEMBER 2026. The municipal department condemned the complex for demolition.\nYou were hired as an anonymous freelance photographer to produce an architectural survey before dawn."
		},
		{
			"tex": "art_char_player",
			"text": "The caretaker locked the outer gates behind you.\nAt precisely 10:13 PM, the corridors began to bleed, replaying the erased hours."
		}
	]
	_start_sequence("intro")


func play_ending_break_cycle() -> void:
	_current_sequence = [
		{
			"tex": "ending_break_cycle",
			"text": "THE TENTH SECOND: 10:13:00 PM.\nYou replace the seized clock escapement and reconstruct the original foundation photograph."
		},
		{
			"tex": "item_photo",
			"text": "All nine suppressed testimonies illuminate the archive chamber.\nThe lost souls of the foundation workers are acknowledged and set free."
		},
		{
			"tex": "cutscene_clock",
			"text": "The sirens fade. Morning sunlight pierces the dust of the clock tower.\nThe cycle is broken. The truth is permanently etched into the negative."
		}
	]
	_start_sequence("break_the_cycle")


func play_ending_sealed() -> void:
	_current_sequence = [
		{
			"tex": "ending_sealed",
			"text": "The heavy steel bulkhead crashes down into the sub-foundation grooves.\nHeavy footsteps echo behind the fresh mortar."
		},
		{
			"tex": "art_char_worker",
			"text": "Your camcorder battery flashes red at 0%.\nIn the pitch-black basement, cold hands guide you into the hollow behind the cornerstone."
		},
		{
			"tex": "cutscene_sealed",
			"text": "Another layer of wet concrete seals the gap.\nYou have become part of the erased archive. Another photographer arrives at dusk."
		}
	]
	_start_sequence("sealed")


func play_ending_official_record() -> void:
	_current_sequence = [
		{
			"tex": "ending_official_record",
			"text": "You hand over the sanitized roll of architectural film to the courier at dawn.\nThe payment clears without scrutiny."
		},
		{
			"tex": "art_char_official",
			"text": "The facility is demolished three days later, burying all subterranean chambers.\nThe official report praises your professional discretion."
		},
		{
			"tex": "item_signature",
			"text": "Yet when your portfolio is published, faint spectral silhouettes appear in the shadows of every corridor.\nWatching. Remembering."
		}
	]
	_start_sequence("official_record")


var _seq_name := ""

func _start_sequence(name_str: String) -> void:
	_seq_name = name_str
	_step_idx = 0
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_present_step()


func _present_step() -> void:
	if _step_idx >= _current_sequence.size():
		_finish_sequence()
		return

	var data: Dictionary = _current_sequence[_step_idx]
	_subtitle_label.text = data["text"]
	_art_rect.texture = Assets.get_tex(data["tex"])

	# Atmospheric fade-in + slow Ken Burns zoom pan
	_art_rect.modulate.a = 0.0
	_art_rect.pivot_offset = _art_rect.size * 0.5
	_art_rect.scale = Vector2(1.0, 1.0)
	_subtitle_label.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_art_rect, "modulate:a", 1.0, 0.45)
	tw.tween_property(_art_rect, "scale", Vector2(1.07, 1.07), 5.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_subtitle_label, "modulate:a", 1.0, 0.45)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish_sequence()
	elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)):
		get_viewport().set_input_as_handled()
		_step_idx += 1
		_present_step()


func _finish_sequence() -> void:
	visible = false
	get_tree().paused = false
	cutscene_completed.emit(_seq_name)
