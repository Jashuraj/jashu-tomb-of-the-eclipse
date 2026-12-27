class_name GlyphPuzzleOverlay
extends CanvasLayer
## Interactive player-input symbol sequence overlay for PuzzleComponentKit (zero auto-solve bypass).
## Mouse, touch (>=48 px buttons), and keyboard [1..N] / [Esc] supported.

signal closed()
signal wrong_input(symbol_id: String)
signal solved(puzzle_id: String)

var _kit: PuzzleComponentKit = null
var _choices: Array[String] = []
var _hint_text: String = ""
var _title_text: String = "MECHANISM LOCK"
var _slot_labels: Array[Label] = []
var _status_label: Label = null
var _card: PanelContainer = null
var _buttons: Dictionary = {}
var _prev_paused: bool = false
var _closing: bool = false


func setup(kit: PuzzleComponentKit, title_txt: String, hint_txt: String, display_choices: Array[String]) -> void:
	_kit = kit
	_title_text = title_txt
	_hint_text = hint_txt
	_choices = display_choices.duplicate()


func _ready() -> void:
	layer = 42
	process_mode = Node.PROCESS_MODE_ALWAYS
	_prev_paused = get_tree().paused
	get_tree().paused = true
	_build_ui()
	if _kit != null:
		_kit.step_accepted.connect(_on_step_accepted)
		_kit.step_rejected.connect(_on_step_rejected)
		_kit.puzzle_solved.connect(_on_puzzle_solved)
	_refresh_slots()


func _exit_tree() -> void:
	if _kit != null and is_instance_valid(_kit):
		if _kit.step_accepted.is_connected(_on_step_accepted):
			_kit.step_accepted.disconnect(_on_step_accepted)
		if _kit.step_rejected.is_connected(_on_step_rejected):
			_kit.step_rejected.disconnect(_on_step_rejected)
		if _kit.puzzle_solved.is_connected(_on_puzzle_solved):
			_kit.puzzle_solved.disconnect(_on_puzzle_solved)
	if not _prev_paused and is_inside_tree():
		get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if _closing:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE:
				close()
				get_viewport().set_input_as_handled()
			elif ke.keycode >= KEY_1 and ke.keycode <= KEY_9:
				var idx: int = int(ke.keycode - KEY_1)
				if idx >= 0 and idx < _choices.size():
					submit_symbol(_choices[idx])
					get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.015, 0.011, 0.008, 0.84)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var embers := EgyptianTempleUI.TempleEmbers.new()
	embers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(embers)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "GlyphPuzzleCard"
	card.custom_minimum_size = Vector2(660.0, 392.0)
	card.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(card)
	_card = card

	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 40)
	pad.add_theme_constant_override("margin_right", 40)
	pad.add_theme_constant_override("margin_top", 28)
	pad.add_theme_constant_override("margin_bottom", 28)
	card.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 13)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(vb, _title_text.to_upper(), _hint_text, 34.0)

	var slots_row := HBoxContainer.new()
	slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_row.add_theme_constant_override("separation", 12)
	vb.add_child(slots_row)
	var total: int = _kit.required_sequence.size() if _kit != null else 0
	for si: int in total:
		var pill := PanelContainer.new()
		pill.custom_minimum_size = Vector2(138.0, 42.0)
		pill.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.075, 0.056, 0.036, 0.94), EgyptianTempleUI.GOLD_DIM, 1))
		var lbl := Label.new()
		lbl.text = "%d. —" % (si + 1)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
		pill.add_child(lbl)
		slots_row.add_child(pill)
		_slot_labels.append(lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	vb.add_child(btn_row)
	for ci: int in _choices.size():
		var sym: String = _choices[ci]
		var b := Button.new()
		b.name = "GlyphBtn_" + sym
		b.custom_minimum_size = Vector2(146.0, 118.0)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		EgyptianTempleUI.style_temple_btn(b, 12)
		var b_vb := VBoxContainer.new()
		b_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		b_vb.add_theme_constant_override("separation", 6)
		b_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dial_p: String = "res://assets/sprites/props/puzzle_dials/prop_dial_%s.png" % sym
		if ResourceLoader.exists(dial_p):
			var tex_r := TextureRect.new()
			tex_r.texture = load(dial_p) as Texture2D
			tex_r.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex_r.custom_minimum_size = Vector2(62.0, 62.0)
			tex_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b_vb.add_child(tex_r)
		var b_lbl := Label.new()
		b_lbl.text = "[%d] %s" % [ci + 1, sym.to_upper()]
		b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
		b_lbl.add_theme_font_size_override("font_size", 12)
		b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b_vb.add_child(b_lbl)
		b.add_child(b_vb)
		b.pressed.connect(func() -> void: submit_symbol(sym))
		btn_row.add_child(b)
		_buttons[sym] = b

	_status_label = Label.new()
	_status_label.name = "StatusLabel"
	_status_label.text = "Select the medallions in order."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color(0.76, 0.90, 0.96))
	vb.add_child(_status_label)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 14)
	vb.add_child(foot)

	var reset_btn := Button.new()
	reset_btn.name = "ResetBtn"
	reset_btn.text = "RESET"
	reset_btn.custom_minimum_size = Vector2(130.0, 44.0)
	EgyptianTempleUI.style_temple_btn(reset_btn)
	reset_btn.pressed.connect(func() -> void:
		if _kit != null:
			_kit.reset_puzzle()
		_status_label.text = "Sequence cleared."
		_status_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
		_refresh_slots()
	)
	foot.add_child(reset_btn)

	var close_btn := Button.new()
	close_btn.name = "CloseBtn"
	close_btn.text = "CLOSE [ESC]"
	close_btn.custom_minimum_size = Vector2(148.0, 44.0)
	EgyptianTempleUI.style_temple_btn(close_btn)
	close_btn.pressed.connect(close)
	foot.add_child(close_btn)

	EgyptianTempleUI.attach_panel_ornament(card, EgyptianTempleUI.GOLD_BORDER)


func submit_symbol(sym_id: String) -> bool:
	if _kit == null or _closing:
		return false
	return _kit.submit_step(sym_id)


func _refresh_slots() -> void:
	if _kit == null:
		return
	for i: int in _slot_labels.size():
		if i < _kit.entered_steps.size():
			_slot_labels[i].text = "%d. %s" % [i + 1, _kit.entered_steps[i].to_upper()]
			_slot_labels[i].add_theme_color_override("font_color", Color(0.45, 0.95, 0.82))
		else:
			_slot_labels[i].text = "%d. —" % (i + 1)
			_slot_labels[i].add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)


func _on_step_accepted(_pid: String, step_idx: int, total_steps: int) -> void:
	_refresh_slots()
	if _status_label != null:
		_status_label.text = "Accepted (%d / %d)." % [step_idx, total_steps]
		_status_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.82))


func _on_step_rejected(_pid: String, supplied_id: String) -> void:
	_refresh_slots()
	if _status_label != null:
		_status_label.text = "WRONG SYMBOL (%s) — SEQUENCE RESET!" % supplied_id.to_upper()
		_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
	if _card != null:
		var tw: Tween = create_tween()
		tw.set_ignore_time_scale(true)
		var base_x: float = _card.position.x
		tw.tween_property(_card, "position:x", base_x + 12.0, 0.04)
		tw.tween_property(_card, "position:x", base_x - 12.0, 0.04)
		tw.tween_property(_card, "position:x", base_x, 0.04)
	wrong_input.emit(supplied_id)


func _on_puzzle_solved(pid: String) -> void:
	_refresh_slots()
	if _status_label != null:
		_status_label.text = "MECHANISM UNLOCKED!"
		_status_label.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
	solved.emit(pid)
	close()


func close() -> void:
	if _closing:
		return
	_closing = true
	closed.emit()
	if is_inside_tree():
		get_tree().paused = _prev_paused
	queue_free()
