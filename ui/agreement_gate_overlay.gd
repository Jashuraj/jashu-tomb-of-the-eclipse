class_name AgreementGateOverlay
extends Control
## Mandatory first-run EXPLORER AGREEMENT gate shown BEFORE Title Menu, Registration, or Gameplay.
## Separate Terms acceptance, Privacy Notice acknowledgement, age eligibility, and optional
## public leaderboard opt-in (default OFF). Back/Escape/outside-tap NEVER count as acceptance.

signal agreement_accepted(public_opt_in: bool, age_choice: String)
signal agreement_declined()

const TERMS_DOC_PATH: String = "res://legal/TERMS_OF_USE_DRAFT.md"
const PRIVACY_DOC_PATH: String = "res://legal/PRIVACY_NOTICE_DRAFT.md"

var _terms_text: String = ""
var _privacy_text: String = ""
var _active_doc: String = "terms" # terms | privacy
var _age_choice: String = "" # "" | 18_plus | under_18 | unknown

var _safe: MarginContainer = null
var _panel: PanelContainer = null
var _doc_view: RichTextLabel = null
var _btn_doc_terms: Button = null
var _btn_doc_privacy: Button = null
var _chk_terms: CheckBox = null
var _chk_privacy: CheckBox = null
var _chk_public_opt_in: CheckBox = null
var _age_opt: OptionButton = null
var _age_note: Label = null
var _status_lbl: Label = null
var _btn_continue: Button = null
var _btn_decline: Button = null
var _link_btn: Button = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_terms_text = _load_doc(TERMS_DOC_PATH, "Terms of Use draft unavailable.")
	_privacy_text = _load_doc(PRIVACY_DOC_PATH, "Privacy Notice draft unavailable.")
	_build_ui()
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	OnlineLeaderboardService.set_pause_reason("agreement_gate", true)
	_switch_doc("terms")
	_refresh_gate_state()


func _exit_tree() -> void:
	OnlineLeaderboardService.set_pause_reason("agreement_gate", false)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _unhandled_input(event: InputEvent) -> void:
	# Back, Escape, or ui_cancel MUST NEVER count as acceptance. Consume event cleanly.
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
		_status_lbl.text = "Please review and choose Accept or Decline & Exit."
		get_viewport().set_input_as_handled()


func _load_doc(path: String, fallback: String) -> String:
	if FileAccess.file_exists(path):
		return FileAccess.get_file_as_string(path)
	return fallback


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.010, 0.008, 0.006, 0.96)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	EgyptianTempleUI.add_temple_embers_behind(self, dim)

	_safe = MarginContainer.new()
	_safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(960.0, 620.0)
	_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(_panel)

	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_right", 26)
	pad.add_theme_constant_override("margin_top", 16)
	pad.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(
		vb,
		"EXPLORER AGREEMENT",
		"DRAFT LEGAL FOUNDATION  •  Review Terms, Privacy Notice & Age Eligibility",
		28.0
	)

	var doc_tabs := HBoxContainer.new()
	doc_tabs.add_theme_constant_override("separation", 8)
	vb.add_child(doc_tabs)

	_btn_doc_terms = Button.new()
	_btn_doc_terms.name = "TabTermsBtn"
	_btn_doc_terms.text = "TERMS OF USE / EULA"
	_btn_doc_terms.custom_minimum_size = Vector2(180.0, 32.0)
	_btn_doc_terms.pressed.connect(func() -> void: _switch_doc("terms"))
	doc_tabs.add_child(_btn_doc_terms)

	_btn_doc_privacy = Button.new()
	_btn_doc_privacy.name = "TabPrivacyBtn"
	_btn_doc_privacy.text = "PRIVACY NOTICE"
	_btn_doc_privacy.custom_minimum_size = Vector2(150.0, 32.0)
	_btn_doc_privacy.pressed.connect(func() -> void: _switch_doc("privacy"))
	doc_tabs.add_child(_btn_doc_privacy)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_tabs.add_child(sp)

	_link_btn = Button.new()
	_link_btn.text = "WEB POLICY"
	_link_btn.custom_minimum_size = Vector2(110.0, 32.0)
	EgyptianTempleUI.style_temple_btn(_link_btn, 10)
	_link_btn.pressed.connect(func() -> void:
		if not OnlineLeaderboardService.policy_base_url.is_empty():
			OS.shell_open(OnlineLeaderboardService.policy_base_url + "/privacy")
		else:
			_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
			_status_lbl.text = "Public web policy URL awaits creator domain [CREATOR/COUNSEL TO COMPLETE]."
	)
	doc_tabs.add_child(_link_btn)

	var doc_frame := PanelContainer.new()
	doc_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_frame.custom_minimum_size = Vector2(0.0, 175.0)
	doc_frame.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.032, 0.024, 0.018, 0.96), Color(0.76, 0.56, 0.24, 0.50), 1))
	vb.add_child(doc_frame)

	_doc_view = RichTextLabel.new()
	_doc_view.name = "AgreementDocView"
	_doc_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_doc_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_doc_view.scroll_active = true
	_doc_view.bbcode_enabled = false
	_doc_view.add_theme_font_size_override("normal_font_size", 12)
	_doc_view.add_theme_color_override("default_color", EclipseAAATheme.PARCHMENT)
	doc_frame.add_child(_doc_view)

	# Plain-language online leaderboard disclosure box (separate from required Terms!)
	var disc_box := PanelContainer.new()
	disc_box.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.06, 0.046, 0.030, 0.90), Color(0.76, 0.56, 0.24, 0.42), 1))
	vb.add_child(disc_box)
	var disc_lbl := Label.new()
	disc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	disc_lbl.add_theme_font_size_override("font_size", 11)
	disc_lbl.add_theme_color_override("font_color", Color(0.88, 0.80, 0.66, 0.96))
	disc_lbl.text = "If you enable the online leaderboard, your explorer nickname, a random player identifier, campaign and level completion results, completion times, ranking, difficulty and related timestamps are sent to our game server so your profile and rankings can be synchronized and displayed to other players. The hosting provider processes data and standard network/IP metadata for HTTPS delivery and rate limiting. Turn this off or request deletion anytime in Privacy & Data Settings. Offline play stays available."
	disc_box.add_child(disc_lbl)

	# Age eligibility row
	var age_row := HBoxContainer.new()
	age_row.add_theme_constant_override("separation", 10)
	vb.add_child(age_row)
	var age_lbl := Label.new()
	age_lbl.text = "AGE ELIGIBILITY (REQUIRED):"
	age_lbl.add_theme_font_size_override("font_size", 11)
	age_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
	age_row.add_child(age_lbl)

	_age_opt = OptionButton.new()
	_age_opt.name = "AgeEligibilityOption"
	_age_opt.custom_minimum_size = Vector2(230.0, 32.0)
	_age_opt.add_item("Select age eligibility...", 0)
	_age_opt.add_item("18 or older", 1)
	_age_opt.add_item("Under 18 (Offline Only)", 2)
	_age_opt.add_item("Prefer not to say / Unknown (Offline Only)", 3)
	_age_opt.item_selected.connect(_on_age_selected)
	age_row.add_child(_age_opt)

	_age_note = Label.new()
	_age_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_age_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_age_note.add_theme_font_size_override("font_size", 10)
	_age_note.add_theme_color_override("font_color", Color(0.84, 0.72, 0.56, 0.90))
	_age_note.text = "No birth date stored. Self-attestation is NOT verified parental consent."
	age_row.add_child(_age_note)

	# Separate checkboxes — NEVER bundled into one "I agree to everything"!
	_chk_terms = CheckBox.new()
	_chk_terms.name = "ChkTerms"
	_chk_terms.text = "[REQUIRED] I have read and accept the Terms of Use / EULA (v%s)." % OnlineLeaderboardService.current_terms_version
	_chk_terms.add_theme_font_size_override("font_size", 11)
	_chk_terms.toggled.connect(func(_v: bool) -> void: _refresh_gate_state())
	vb.add_child(_chk_terms)

	_chk_privacy = CheckBox.new()
	_chk_privacy.name = "ChkPrivacy"
	_chk_privacy.text = "[REQUIRED] I acknowledge the Privacy Notice (v%s)." % OnlineLeaderboardService.current_privacy_version
	_chk_privacy.add_theme_font_size_override("font_size", 11)
	_chk_privacy.toggled.connect(func(_v: bool) -> void: _refresh_gate_state())
	vb.add_child(_chk_privacy)

	_chk_public_opt_in = CheckBox.new()
	_chk_public_opt_in.name = "ChkPublicLeaderboard"
	_chk_public_opt_in.button_pressed = false # MUST default OFF!
	_chk_public_opt_in.text = "[OPTIONAL — 18+ ONLY] Enable Online Leaderboard & public display of my nickname and stats. (Default OFF; zero telemetry if unchecked.)"
	_chk_public_opt_in.add_theme_font_size_override("font_size", 11)
	_chk_public_opt_in.toggled.connect(func(_v: bool) -> void: _refresh_gate_state())
	vb.add_child(_chk_public_opt_in)

	_status_lbl = Label.new()
	_status_lbl.name = "GateStatusLabel"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	vb.add_child(btn_row)

	_btn_decline = Button.new()
	_btn_decline.name = "DeclineExitBtn"
	_btn_decline.text = "DECLINE & EXIT"
	_btn_decline.custom_minimum_size = Vector2(180.0, 40.0)
	EgyptianTempleUI.style_danger_btn(_btn_decline, 12)
	_btn_decline.pressed.connect(_on_decline)
	btn_row.add_child(_btn_decline)

	_btn_continue = Button.new()
	_btn_continue.name = "AcceptContinueBtn"
	_btn_continue.text = "ACCEPT & ENTER"
	_btn_continue.custom_minimum_size = Vector2(220.0, 40.0)
	EgyptianTempleUI.style_gold_cta(_btn_continue, 13)
	_btn_continue.pressed.connect(_on_accept)
	btn_row.add_child(_btn_continue)

	EgyptianTempleUI.attach_panel_ornament(_panel, EgyptianTempleUI.GOLD_BORDER)


func _apply_safe() -> void:
	if _safe == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	SafeAreaHelper.apply_margins(_safe, get_viewport(), 16.0, 10.0, 16.0, 10.0)
	if _panel != null:
		_panel.custom_minimum_size = Vector2(clampf(vp.x - 40.0, 320.0, 1020.0), clampf(vp.y - 28.0, 320.0, 668.0))


func _switch_doc(which: String) -> void:
	_active_doc = which
	if which == "terms":
		_doc_view.text = _terms_text
		EgyptianTempleUI.style_gold_cta(_btn_doc_terms, 10)
		EgyptianTempleUI.style_temple_btn(_btn_doc_privacy, 10)
	else:
		_doc_view.text = _privacy_text
		EgyptianTempleUI.style_temple_btn(_btn_doc_terms, 10)
		EgyptianTempleUI.style_gold_cta(_btn_doc_privacy, 10)
	_doc_view.scroll_to_line(0)


func _on_age_selected(idx: int) -> void:
	match idx:
		1:
			_age_choice = "18_plus"
			_chk_public_opt_in.disabled = false
			_age_note.text = "18+ selected. Online leaderboard remains optional and OFF until you check it."
		2:
			_age_choice = "under_18"
			_chk_public_opt_in.button_pressed = false
			_chk_public_opt_in.disabled = true
			_age_note.text = "Under 18: Offline play only. Zero online profile or telemetry transmitted."
		3:
			_age_choice = "unknown"
			_chk_public_opt_in.button_pressed = false
			_chk_public_opt_in.disabled = true
			_age_note.text = "Age unknown: Offline play only. Zero online profile or telemetry transmitted."
		_:
			_age_choice = ""
			_chk_public_opt_in.button_pressed = false
			_chk_public_opt_in.disabled = true
			_age_note.text = "No birth date stored. Self-attestation is NOT verified parental consent."
	_refresh_gate_state()


func _refresh_gate_state() -> void:
	var ready_ok: bool = _chk_terms.button_pressed and _chk_privacy.button_pressed and not _age_choice.is_empty()
	_btn_continue.disabled = not ready_ok
	if _age_choice.is_empty():
		_chk_public_opt_in.disabled = true
	if ready_ok:
		var online_txt: String = "Online leaderboard OPTED IN." if (_chk_public_opt_in.button_pressed and _age_choice == "18_plus") else "Offline mode only (zero online telemetry)."
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT)
		_status_lbl.text = "Ready. " + online_txt
	else:
		_status_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
		_status_lbl.text = "Accept required Terms, acknowledge Privacy Notice, and select age eligibility to continue."


func _on_accept() -> void:
	var saved: bool = OnlineLeaderboardService.record_agreement_decision(
		_chk_terms.button_pressed,
		_chk_privacy.button_pressed,
		_age_choice,
		_chk_public_opt_in.button_pressed and _age_choice == "18_plus",
		"agreement_gate"
	)
	if not saved:
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
		_status_lbl.text = "Required decisions incomplete."
		return
	agreement_accepted.emit(_chk_public_opt_in.button_pressed and _age_choice == "18_plus", _age_choice)
	queue_free()


func _on_decline() -> void:
	agreement_declined.emit()
	if OS.has_feature("web"):
		_btn_continue.disabled = true
		_btn_decline.disabled = true
		_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
		_status_lbl.text = "Terms declined. Close this browser tab to exit the game."
	elif DisplayServer.get_name() != "headless":
		get_tree().quit(0)
