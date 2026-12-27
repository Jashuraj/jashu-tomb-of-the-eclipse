class_name RegistrationOverlay
extends Control
## Premium Egyptian-themed first-launch player registration overlay.
## Collects ONLY a pseudonymous 3-16 character explorer nickname. Zero PII requested.

signal registration_completed(display_name: String, status_code: String)

var _dim: ColorRect = null
var _safe: MarginContainer = null
var _panel: PanelContainer = null
var _nick_input: LineEdit = null
var _confirm_btn: Button = null
var _offline_btn: Button = null
var _status_lbl: Label = null
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	OnlineLeaderboardService.registration_finished.connect(_on_registration_finished)
	OnlineLeaderboardService.set_pause_reason("registration", true)
	if DisplayServer.get_name() != "headless":
		_nick_input.call_deferred("grab_focus")


func _exit_tree() -> void:
	OnlineLeaderboardService.set_pause_reason("registration", false)
	if OnlineLeaderboardService.registration_finished.is_connected(_on_registration_finished):
		OnlineLeaderboardService.registration_finished.disconnect(_on_registration_finished)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0.014, 0.010, 0.008, 0.88)
	add_child(_dim)
	EgyptianTempleUI.add_temple_embers_behind(self, _dim)

	_safe = MarginContainer.new()
	_safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(540.0, 340.0)
	_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(_panel)

	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 26)
	pad.add_theme_constant_override("margin_bottom", 26)
	_panel.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(
		vb,
		"WELCOME, EXPLORER",
		"Choose your name for the global adventure leaderboard.",
		38.0
	)

	var rules_lbl := Label.new()
	rules_lbl.text = "3-16 characters  •  Letters, numbers, underscores  •  No personal info required"
	rules_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rules_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_lbl.add_theme_font_size_override("font_size", 11)
	rules_lbl.add_theme_color_override("font_color", Color(0.80, 0.72, 0.56, 0.85))
	vb.add_child(rules_lbl)

	_nick_input = LineEdit.new()
	_nick_input.name = "NicknameInput"
	_nick_input.placeholder_text = "Enter explorer name..."
	_nick_input.max_length = 16
	_nick_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nick_input.virtual_keyboard_enabled = true
	_nick_input.custom_minimum_size = Vector2(0.0, 44.0)
	_nick_input.add_theme_stylebox_override("normal", EgyptianTempleUI.make_btn_style(Color(0.06, 0.048, 0.036, 0.98), EgyptianTempleUI.GOLD_BORDER, 2))
	_nick_input.add_theme_stylebox_override("focus", EgyptianTempleUI.make_btn_style(Color(0.09, 0.072, 0.050, 1.0), EgyptianTempleUI.GOLD_BRIGHT, 2, 0.20))
	_nick_input.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86, 1.0))
	_nick_input.add_theme_color_override("font_placeholder_color", Color(0.68, 0.60, 0.46, 0.70))
	_nick_input.add_theme_font_size_override("font_size", 18)
	_nick_input.text_changed.connect(_on_text_changed)
	_nick_input.text_submitted.connect(func(_t: String) -> void: _on_confirm_pressed(false))
	vb.add_child(_nick_input)

	_status_lbl = Label.new()
	_status_lbl.name = "StatusLabel"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.custom_minimum_size = Vector2(0.0, 28.0)
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62, 0.88))
	_status_lbl.text = ""
	vb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmBtn"
	_confirm_btn.text = "CONFIRM"
	_confirm_btn.custom_minimum_size = Vector2(190.0, 44.0)
	EgyptianTempleUI.style_gold_cta(_confirm_btn, 14)
	_confirm_btn.pressed.connect(func() -> void: _on_confirm_pressed(false))
	btn_row.add_child(_confirm_btn)

	_offline_btn = Button.new()
	_offline_btn.name = "OfflineBtn"
	_offline_btn.text = "SAVE OFFLINE"
	_offline_btn.custom_minimum_size = Vector2(150.0, 44.0)
	EgyptianTempleUI.style_temple_btn(_offline_btn, 12)
	_offline_btn.pressed.connect(func() -> void: _on_confirm_pressed(true))
	btn_row.add_child(_offline_btn)

	EgyptianTempleUI.attach_panel_ornament(_panel, EgyptianTempleUI.GOLD_BORDER)


func _apply_safe() -> void:
	if _safe == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	SafeAreaHelper.apply_margins(_safe, get_viewport(), 20.0, 16.0, 20.0, 16.0)
	if _panel != null:
		_panel.custom_minimum_size.x = clampf(vp.x - 64.0, 300.0, 560.0)


func _on_text_changed(new_text: String) -> void:
	if new_text.strip_edges().is_empty():
		_status_lbl.text = ""
		return
	var res: Dictionary = OnlineLeaderboardService.validate_nickname_local(new_text)
	if bool(res["ok"]):
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT)
		_status_lbl.text = "Name format looks good."
	else:
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
		_status_lbl.text = str(res["message"])


func _on_confirm_pressed(force_offline: bool) -> void:
	if _busy:
		return
	var txt: String = _nick_input.text
	var check: Dictionary = OnlineLeaderboardService.validate_nickname_local(txt)
	if not bool(check["ok"]):
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
		_status_lbl.text = str(check["message"])
		return
	_busy = true
	_confirm_btn.disabled = true
	_offline_btn.disabled = true
	_nick_input.editable = false
	_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
	_status_lbl.text = "Saving offline..." if force_offline else "Registering explorer..."
	OnlineLeaderboardService.register_player(txt, force_offline)


func _on_registration_finished(ok: bool, status_code: String, message: String) -> void:
	_busy = false
	_confirm_btn.disabled = false
	_offline_btn.disabled = false
	_nick_input.editable = true
	if ok:
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT if status_code == "VERIFIED" else EgyptianTempleUI.GOLD_BRIGHT)
		_status_lbl.text = message
		registration_completed.emit(OnlineLeaderboardService.get_display_name(), status_code)
		if DisplayServer.get_name() == "headless":
			queue_free()
		else:
			var tw: Tween = create_tween()
			tw.set_ignore_time_scale(true)
			tw.tween_interval(0.35)
			tw.tween_callback(queue_free)
	else:
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
		_status_lbl.text = message
