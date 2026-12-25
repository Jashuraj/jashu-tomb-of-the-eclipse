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
	bg.color = Color(0.02, 0.025, 0.04, 0.72)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "GlyphPuzzleCard"
	card.custom_minimum_size = Vector2(560.0, 290.0)
	card.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD, 2, 26.0, 22.0, Color(0.04, 0.05, 0.07, 0.96)))
	center.add_child(card)
	_card = card

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(vb)

	var title := Label.new()
	title.text = _title_text.to_upper()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	EclipseAAATheme.style_header(title, 20, EclipseAAATheme.GOLD_BRIGHT)
	vb.add_child(title)

	var hint := Label.new()
	hint.name = "HintLabel"
	hint.text = _hint_text
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	vb.add_child(hint)

	var slots_row := HBoxContainer.new()
	slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_row.add_theme_constant_override("separation", 12)
	vb.add_child(slots_row)
	var total: int = _kit.required_sequence.size() if _kit != null else 0
	for si: int in total:
		var pill := PanelContainer.new()
		pill.custom_minimum_size = Vector2(126.0, 40.0)
		pill.add_theme_stylebox_override("panel", EclipseAAATheme.make_button_style(Color(0.07, 0.08, 0.11, 0.92), EclipseAAATheme.GOLD_MUTED, 1, 8.0, 4.0))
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
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)
	for ci: int in _choices.size():
		var sym: String = _choices[ci]
		var b := Button.new()
		b.name = "GlyphBtn_" + sym
		b.text = "[%d] %s" % [ci + 1, sym.to_upper()]
		b.custom_minimum_size = Vector2(138.0, 48.0)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		EclipseAAATheme.style_primary_button(b)
		b.pressed.connect(func() -> void: submit_symbol(sym))
		btn_row.add_child(b)
		_buttons[sym] = b

	_status_label = Label.new()
	_status_label.name = "StatusLabel"
	_status_label.text = "Select the symbols in order."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color(0.68, 0.88, 0.96))
	vb.add_child(_status_label)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn := Button.new()
	reset_btn.name = "ResetBtn"
	reset_btn.text = "RESET"
	reset_btn.custom_minimum_size = Vector2(120.0, 44.0)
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
	close_btn.custom_minimum_size = Vector2(136.0, 44.0)
	close_btn.pressed.connect(close)
	foot.add_child(close_btn)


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
