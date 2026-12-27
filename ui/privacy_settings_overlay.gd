class_name PrivacySettingsOverlay
extends Control
## Privacy & Data Settings centre (T-048): accepted versions, online opt-in/out, withdrawal,
## recovery code display, data export, nickname correction, 2-step deletion, blocked players,
## moderation report, policy reader, and contact/grievance placeholders.

signal closed()

var _safe: MarginContainer = null
var _panel: PanelContainer = null
var _info_lbl: Label = null
var _status_lbl: Label = null
var _chk_public: CheckBox = null
var _corr_input: LineEdit = null
var _report_target: LineEdit = null
var _report_reason: OptionButton = null
var _del_req_id: String = ""
var _del_confirm_tok: String = ""
var _btn_del_confirm: Button = null
var _export_box: TextEdit = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	OnlineLeaderboardService.export_completed.connect(_on_export_done)
	OnlineLeaderboardService.deletion_status_changed.connect(_on_deletion_stage)
	OnlineLeaderboardService.correction_finished.connect(_on_correction_done)
	OnlineLeaderboardService.moderation_finished.connect(_on_mod_done)
	OnlineLeaderboardService.set_pause_reason("privacy_settings", true)
	_refresh_info()


func _exit_tree() -> void:
	OnlineLeaderboardService.set_pause_reason("privacy_settings", false)
	if OnlineLeaderboardService.export_completed.is_connected(_on_export_done):
		OnlineLeaderboardService.export_completed.disconnect(_on_export_done)
	if OnlineLeaderboardService.deletion_status_changed.is_connected(_on_deletion_stage):
		OnlineLeaderboardService.deletion_status_changed.disconnect(_on_deletion_stage)
	if OnlineLeaderboardService.correction_finished.is_connected(_on_correction_done):
		OnlineLeaderboardService.correction_finished.disconnect(_on_correction_done)
	if OnlineLeaderboardService.moderation_finished.is_connected(_on_mod_done):
		OnlineLeaderboardService.moderation_finished.disconnect(_on_mod_done)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		_on_close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.014, 0.010, 0.008, 0.88)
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
	_panel.custom_minimum_size = Vector2(920.0, 580.0)
	_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(_panel)

	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_right", 26)
	pad.add_theme_constant_override("margin_top", 18)
	pad.add_theme_constant_override("margin_bottom", 18)
	_panel.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(vb, "PRIVACY & DATA SETTINGS", "Consent, Rights, Data Export, Deletion & Moderation", 28.0)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)

	_info_lbl = Label.new()
	_info_lbl.name = "PrivacyInfoLabel"
	_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_lbl.add_theme_font_size_override("font_size", 12)
	_info_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	body.add_child(_info_lbl)

	var rec_code: String = OnlineLeaderboardService.take_pending_recovery_code()
	if not rec_code.is_empty():
		var rc_box := PanelContainer.new()
		rc_box.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.14, 0.09, 0.02, 0.96), EgyptianTempleUI.GOLD_BRIGHT, 2))
		var rc_lbl := Label.new()
		rc_lbl.text = "ONE-TIME RECOVERY CODE (save safely — shown once):  %s" % rec_code
		rc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rc_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
		rc_box.add_child(rc_lbl)
		body.add_child(rc_box)

	_chk_public = CheckBox.new()
	_chk_public.name = "TogglePublicLeaderboard"
	_chk_public.text = "Public Leaderboard Opt-In (18+ only; turning OFF hides your public rows immediately)"
	_chk_public.toggled.connect(func(v: bool) -> void:
		if not OnlineLeaderboardService.is_age_eligible_for_online() and v:
			_chk_public.set_pressed_no_signal(false)
			_status_lbl.text = "Age eligibility restricts online features to 18+."
			return
		OnlineLeaderboardService.update_server_consent(v, "privacy_settings")
		_refresh_info()
		_status_lbl.text = "Public leaderboard enabled." if v else "Public leaderboard disabled and rows hidden."
	)
	body.add_child(_chk_public)

	var row_actions := HBoxContainer.new()
	row_actions.add_theme_constant_override("separation", 8)
	body.add_child(row_actions)

	var btn_withdraw := Button.new()
	btn_withdraw.text = "WITHDRAW CONSENT"
	EgyptianTempleUI.style_temple_btn(btn_withdraw, 11)
	btn_withdraw.pressed.connect(func() -> void:
		OnlineLeaderboardService.opt_out_public_leaderboard()
		_chk_public.set_pressed_no_signal(false)
		_refresh_info()
		_status_lbl.text = "Optional online consent withdrawn. Public rows hidden."
	)
	row_actions.add_child(btn_withdraw)

	var btn_export := Button.new()
	btn_export.name = "ExportDataBtn"
	btn_export.text = "EXPORT MY DATA"
	EgyptianTempleUI.style_gold_cta(btn_export, 11)
	btn_export.pressed.connect(func() -> void:
		_status_lbl.text = "Preparing account data export..."
		OnlineLeaderboardService.request_account_export()
	)
	row_actions.add_child(btn_export)

	# Nickname correction row
	var corr_row := HBoxContainer.new()
	corr_row.add_theme_constant_override("separation", 8)
	body.add_child(corr_row)
	_corr_input = LineEdit.new()
	_corr_input.placeholder_text = "New nickname (3-16 chars)..."
	_corr_input.max_length = 16
	_corr_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corr_row.add_child(_corr_input)
	var btn_corr := Button.new()
	btn_corr.text = "CORRECT NICKNAME"
	EgyptianTempleUI.style_temple_btn(btn_corr, 11)
	btn_corr.pressed.connect(func() -> void:
		OnlineLeaderboardService.request_profile_correction(_corr_input.text)
	)
	corr_row.add_child(btn_corr)

	# Report nickname row
	var rep_row := HBoxContainer.new()
	rep_row.add_theme_constant_override("separation", 8)
	body.add_child(rep_row)
	_report_target = LineEdit.new()
	_report_target.placeholder_text = "Report nickname..."
	_report_target.max_length = 16
	_report_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rep_row.add_child(_report_target)
	_report_reason = OptionButton.new()
	_report_reason.add_item("impersonation", 0)
	_report_reason.add_item("slur_harassment", 1)
	_report_reason.add_item("personal_info", 2)
	_report_reason.add_item("other", 3)
	rep_row.add_child(_report_reason)
	var btn_rep := Button.new()
	btn_rep.name = "SubmitReportBtn"
	btn_rep.text = "REPORT"
	EgyptianTempleUI.style_temple_btn(btn_rep, 11)
	btn_rep.pressed.connect(func() -> void:
		var r_txt: String = _report_reason.get_item_text(_report_reason.selected)
		OnlineLeaderboardService.submit_moderation_report(_report_target.text, r_txt)
	)
	rep_row.add_child(btn_rep)

	# Account Deletion (2-step authenticated confirm)
	var del_row := HBoxContainer.new()
	del_row.add_theme_constant_override("separation", 8)
	body.add_child(del_row)
	var btn_del_req := Button.new()
	btn_del_req.name = "RequestDeleteBtn"
	btn_del_req.text = "DELETE ONLINE ACCOUNT"
	EgyptianTempleUI.style_danger_btn(btn_del_req, 11)
	btn_del_req.pressed.connect(func() -> void:
		OnlineLeaderboardService.request_account_deletion("user_privacy_center")
	)
	del_row.add_child(btn_del_req)

	_btn_del_confirm = Button.new()
	_btn_del_confirm.name = "ConfirmDeleteBtn"
	_btn_del_confirm.text = "CONFIRM PERMANENT DELETE"
	_btn_del_confirm.visible = false
	EgyptianTempleUI.style_danger_btn(_btn_del_confirm, 11)
	_btn_del_confirm.pressed.connect(func() -> void:
		if not _del_req_id.is_empty() and not _del_confirm_tok.is_empty():
			OnlineLeaderboardService.confirm_account_deletion(_del_req_id, _del_confirm_tok)
	)
	del_row.add_child(_btn_del_confirm)

	_export_box = TextEdit.new()
	_export_box.name = "ExportOutput"
	_export_box.editable = false
	_export_box.visible = false
	_export_box.custom_minimum_size = Vector2(0.0, 120.0)
	_export_box.add_theme_font_size_override("font_size", 10)
	body.add_child(_export_box)

	var contact_lbl := Label.new()
	contact_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contact_lbl.add_theme_font_size_override("font_size", 11)
	contact_lbl.add_theme_color_override("font_color", Color(0.82, 0.74, 0.58, 0.85))
	contact_lbl.text = "Grievance / Privacy Contact: [CREATOR/COUNSEL TO COMPLETE]  •  External Deletion URL (post-uninstall): [CREATOR/COUNSEL TO COMPLETE]/delete-account  •  Blocked Nicknames: " + str(OnlineLeaderboardService.get_blocked_nicknames())
	body.add_child(contact_lbl)

	_status_lbl = Label.new()
	_status_lbl.name = "PrivacyStatusLabel"
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT)
	vb.add_child(_status_lbl)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(120.0, 36.0)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	EgyptianTempleUI.style_temple_btn(close_btn, 12)
	close_btn.pressed.connect(_on_close)
	vb.add_child(close_btn)

	EgyptianTempleUI.attach_panel_ornament(_panel, EgyptianTempleUI.GOLD_BORDER)


func _apply_safe() -> void:
	if _safe == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	SafeAreaHelper.apply_margins(_safe, get_viewport(), 18.0, 12.0, 18.0, 12.0)
	if _panel != null:
		_panel.custom_minimum_size = Vector2(clampf(vp.x - 46.0, 320.0, 980.0), clampf(vp.y - 36.0, 320.0, 640.0))


func _refresh_info() -> void:
	var c: Dictionary = OnlineLeaderboardService.get_consent()
	var api_state: String = "NOT DEPLOYED" if OnlineLeaderboardService.api_base_url.is_empty() else OnlineLeaderboardService.api_base_url
	_info_lbl.text = (
		"Nickname: %s   |   Status: %s   |   Age: %s\n" % [
			OnlineLeaderboardService.get_display_name() if not OnlineLeaderboardService.get_display_name().is_empty() else "NONE",
			OnlineLeaderboardService.get_registration_status(),
			str(c.get("age_eligibility", "unset")),
		] +
		"Terms: v%s   |   Privacy Notice: v%s   |   Accepted UTC: %s\n" % [
			str(c.get("terms_version", "none")),
			str(c.get("privacy_notice_version", "none")),
			str(c.get("consented_at_utc", "--")),
		] +
		"Token Storage: %s   |   Server: %s   |   Queued Events: %d" % [
			OnlineLeaderboardService.get_secure_storage_mode(),
			api_state,
			OnlineLeaderboardService.get_pending_queue_size(),
		]
	)
	_chk_public.set_pressed_no_signal(bool(c.get("public_leaderboard_opt_in", false)))
	_chk_public.disabled = not OnlineLeaderboardService.is_age_eligible_for_online()


func _on_export_done(ok: bool, payload: Dictionary, message: String) -> void:
	_status_lbl.text = message
	if ok:
		_export_box.text = JSON.stringify(payload, "  ")
		_export_box.visible = true


func _on_deletion_stage(ok: bool, stage: String, payload: Dictionary, message: String) -> void:
	_status_lbl.text = message
	if ok and stage == "confirm_ready":
		_del_req_id = str(payload.get("request_id", ""))
		_del_confirm_tok = str(payload.get("confirm_token", ""))
		_btn_del_confirm.visible = true
	elif ok and stage == "completed":
		_btn_del_confirm.visible = false
		_refresh_info()


func _on_correction_done(_ok: bool, message: String) -> void:
	_status_lbl.text = message
	_refresh_info()


func _on_mod_done(_ok: bool, _action: String, message: String) -> void:
	_status_lbl.text = message


func _on_close() -> void:
	closed.emit()
	queue_free()
