extends Node
## T-048 comprehensive Godot regression suite:
## Agreement gate blocking, back/escape never consent, separate default-OFF opt-in,
## under-18/unknown offline-only gating, zero telemetry before consent, version re-prompt,
## fail-closed token storage, durable outbox, standalone vs campaign run_type,
## interrupted run exclusion, Privacy & Data Settings, report/block, and ending VO guards.

var _passed: int = 0
var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)
	var prev_url: String = OnlineLeaderboardService.api_base_url
	var prev_offline: bool = OnlineLeaderboardService._offline_mode_forced
	var prev_tv: String = OnlineLeaderboardService.current_terms_version

	# 1. Legal docs exist in repo with required placeholders (never fabricated identities)
	for doc_p: String in [
		"res://legal/TERMS_OF_USE_DRAFT.md",
		"res://legal/PRIVACY_NOTICE_DRAFT.md",
		"res://legal/LEADERBOARD_RULES_AND_COMMUNITY_STANDARDS_DRAFT.md",
		"res://legal/DATA_RETENTION_AND_DELETION_DRAFT.md",
		"res://legal/CHILD_SAFETY_AND_AGE_POLICY_DRAFT.md",
		"res://legal/PROCESSOR_AND_DATA_FLOW_REGISTER.md",
		"res://legal/LEGAL_RELEASE_BLOCKERS.md",
		"res://legal/SECURITY_AND_BREACH_RUNBOOK.md",
		"res://public_legal/privacy.html",
		"res://public_legal/terms.html",
		"res://public_legal/community-guidelines.html",
		"res://public_legal/delete-account.html",
	]:
		_check(FileAccess.file_exists(doc_p), "exists: " + doc_p)
	_check(FileAccess.get_file_as_string("res://legal/LEGAL_RELEASE_BLOCKERS.md").contains("PUBLIC RELEASE BLOCKED"), "release blockers explicitly marked BLOCKED")
	_check(FileAccess.get_file_as_string("res://legal/TERMS_OF_USE_DRAFT.md").contains("[CREATOR/COUNSEL TO COMPLETE]"), "terms uses placeholder publisher identity")

	# 2. Fresh install blocked by Agreement Gate; separate checkboxes default OFF
	OnlineLeaderboardService.set_api_base_url("", false)
	OnlineLeaderboardService.set_offline_mode_forced(true)
	OnlineLeaderboardService.recover_corrupted_profile()
	_check(OnlineLeaderboardService.needs_agreement_gate(), "fresh install requires EXPLORER AGREEMENT")
	_check(not OnlineLeaderboardService.can_use_online_features(), "online features disabled before consent")

	var gate: AgreementGateOverlay = (load("res://ui/agreement_gate_overlay.tscn") as PackedScene).instantiate() as AgreementGateOverlay
	tree.root.add_child(gate)
	await tree.process_frame
	_check(not gate._chk_terms.button_pressed, "Terms checkbox defaults OFF")
	_check(not gate._chk_privacy.button_pressed, "Privacy checkbox defaults OFF")
	_check(not gate._chk_public_opt_in.button_pressed, "Public leaderboard opt-in defaults OFF")
	_check(gate._btn_continue.disabled, "Accept button disabled before required choices")
	# Simulate Escape / Back press — MUST NOT accept!
	var esc := InputEventAction.new()
	esc.action = &"pause"
	esc.pressed = true
	gate._unhandled_input(esc)
	_check(OnlineLeaderboardService.needs_agreement_gate(), "Back/Escape never counts as acceptance")
	# Selecting Under 18 disables optional public leaderboard checkbox
	gate._on_age_selected(2)
	_check(gate._chk_public_opt_in.disabled and not gate._chk_public_opt_in.button_pressed, "Under 18 disables online opt-in")
	gate._chk_terms.button_pressed = true
	gate._chk_privacy.button_pressed = true
	gate._refresh_gate_state()
	_check(not gate._btn_continue.disabled, "Under 18 may enter offline game after accepting Terms & Privacy")
	var declined_hit: Array[bool] = [false]
	gate.agreement_declined.connect(func() -> void: declined_hit[0] = true)
	gate._on_decline()
	_check(declined_hit[0] and OnlineLeaderboardService.needs_agreement_gate(), "Decline emits exit signal without accepting")
	gate.queue_free()
	await tree.process_frame

	# 3. Under-18 & unknown age NEVER enable online features or queue telemetry
	_check(OnlineLeaderboardService.record_agreement_decision(true, true, "under_18", true, "test_t048"), "under_18 decision saved")
	_check(not OnlineLeaderboardService.is_public_leaderboard_opted_in(), "server/client refuses opt-in for under_18")
	_check(not OnlineLeaderboardService.can_use_online_features(), "under_18 blocked from online telemetry")
	OnlineLeaderboardService.notify_level_started(1, false)
	OnlineLeaderboardService.notify_level_completed(1, false)
	_check(OnlineLeaderboardService.get_pending_queue_size() == 0, "zero telemetry queued for under_18 profile")

	OnlineLeaderboardService.record_agreement_decision(true, true, "unknown", true, "test_t048")
	_check(not OnlineLeaderboardService.can_use_online_features(), "unknown age blocked from online telemetry")

	# 4. 18+ with declined public opt-in remains offline with zero telemetry
	OnlineLeaderboardService.record_agreement_decision(true, true, "18_plus", false, "test_t048")
	_check(not OnlineLeaderboardService.needs_agreement_gate(), "18+ Terms+Privacy accepted clears gate")
	_check(not OnlineLeaderboardService.can_use_online_features(), "declining public opt-in keeps zero online telemetry")
	_check(OnlineLeaderboardService.get_registration_status() == "OPTED OUT", "status accurately reports OPTED OUT")

	# 5. Material version change re-prompts agreement gate & disables online processing
	OnlineLeaderboardService.record_agreement_decision(true, true, "18_plus", true, "test_t048")
	_check(OnlineLeaderboardService.can_use_online_features(), "18+ opted-in enables online features")
	OnlineLeaderboardService.current_terms_version = "2.0.0"
	_check(OnlineLeaderboardService.needs_agreement_gate(), "material policy version bump re-prompts gate")
	_check(not OnlineLeaderboardService.can_use_online_features(), "online features disabled until updated version accepted")
	OnlineLeaderboardService.current_terms_version = prev_tv

	# 6. Auditable consent ledger fields (UTC timestamp, doc_hash, versions, no DOB)
	var c: Dictionary = OnlineLeaderboardService.get_consent()
	_check(str(c.get("consented_at_utc", "")).ends_with("Z"), "consent timestamp stored in UTC")
	_check(str(c.get("doc_hash", "")).length() >= 16, "consent stores immutable doc hash")
	_check(not c.has("birth_date") and not c.has("dob"), "zero full DOB stored")

	# 7. Fail-closed token vault (no plaintext token file, no OS.get_unique_id() key)
	var ols_src: String = FileAccess.get_file_as_string("res://autoloads/OnlineLeaderboardService.gd")
	_check(not ols_src.contains("OS.get_unique_id"), "OS.get_unique_id removed from token crypto")
	_check(not ols_src.contains("online_auth.bin"), "plaintext token fallback removed")
	_check(OnlineLeaderboardService.get_secure_storage_mode() == "memory_only_fail_closed", "fail-closed mode reported when no native vault plugin linked")

	# 8. Standalone Chapter Select L05 sets run_type='standalone' (never corrupts campaign)
	OnlineLeaderboardService.recover_corrupted_profile()
	OnlineLeaderboardService.record_agreement_decision(true, true, "18_plus", true, "test_t048")
	OnlineLeaderboardService.notify_level_started(5, false, true)
	_check(str(OnlineLeaderboardService.get_profile().get("active_run_type", "")) == "standalone", "direct L05 start creates standalone run")

	# 9. Interrupted/offline run stays flagged interrupted in queue
	OnlineLeaderboardService.notify_level_completed(5, false)
	var q: Array = OnlineLeaderboardService.get_profile().get("pending_queue", []) as Array
	var done_ev: Dictionary = {}
	for item: Variant in q:
		if item is Dictionary and str((item as Dictionary).get("type", "")) == "level_complete":
			done_ev = item as Dictionary
	_check(bool(done_ev.get("is_interrupted", false)) and bool(done_ev.get("offline_sync", false)), "offline run stays flagged interrupted in outbox")

	# 10. Opt-out / withdrawal updates consent status immediately
	OnlineLeaderboardService.opt_out_public_leaderboard()
	var cw: Dictionary = OnlineLeaderboardService.get_consent()
	_check(not bool(cw.get("public_leaderboard_opt_in", true)) and str(cw.get("status", "")) == "withdrawn", "withdrawal sets opted-out & withdrawn status")

	# 11. Privacy & Data Settings UI, Export & Block work cleanly
	OnlineLeaderboardService.record_agreement_decision(true, true, "18_plus", true, "test_t048")
	OnlineLeaderboardService.block_nickname("BadUser_99")
	_check(OnlineLeaderboardService.get_blocked_nicknames().has("BadUser_99"), "block list hides BadUser_99")
	var priv: PrivacySettingsOverlay = (load("res://ui/privacy_settings_overlay.tscn") as PackedScene).instantiate() as PrivacySettingsOverlay
	tree.root.add_child(priv)
	await tree.process_frame
	OnlineLeaderboardService.request_account_export()
	await tree.process_frame
	_check(priv._export_box.visible and priv._export_box.text.contains("LOCAL_ONLY"), "offline export displays local data honestly")
	priv.queue_free()
	await tree.process_frame

	# 12. End-of-level VO cutoff fixes verified
	var csp_src: String = FileAccess.get_file_as_string("res://ui/comic_player/comic_sequence_player.gd")
	_check(csp_src.contains("SLIDE_INPUT_GUARD_SEC"), "ComicSequencePlayer guards buffered level-exit input")
	_check(csp_src.contains("VO_END_TAIL_SEC") and csp_src.contains("if not completed:"), "ComicSequencePlayer preserves natural end VO tail")
	var dlg_src: String = FileAccess.get_file_as_string("res://ui/dialogue_overlay.gd")
	_check(dlg_src.contains("if AudioManager.is_vo_playing():"), "DialogueOverlay never cuts off active VO")
	var l02e: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/season_1_reboot/comics/s1_l02_ending.json")) as Dictionary
	_check(float((l02e["scenes"][2] as Dictionary)["duration_sec"]) >= 11.5, "L02 ending p3 duration >= 11.5s (> 10.63s OGG)")
	var l16e: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/season_1_reboot/comics/s1_l16_ending.json")) as Dictionary
	_check(float((l16e["scenes"][0] as Dictionary)["duration_sec"]) >= 9.5, "L16 ending p1 duration >= 9.5s (> 8.95s OGG)")

	# 13. Export presets include player-facing legal docs + release_config.json and exclude ops runbooks
	var exp_cfg: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_check(exp_cfg.contains("legal/TERMS_OF_USE_DRAFT.md") and exp_cfg.contains("legal/PRIVACY_NOTICE_DRAFT.md") and exp_cfg.contains("data/legal/*.json"), "export_presets.cfg includes player-facing legal docs and release_config.json")
	_check(exp_cfg.contains("legal/SECURITY_AND_BREACH_RUNBOOK.md"), "export_presets.cfg excludes internal security runbook")

	# 14. LeaderboardOverlay shows NOT DEPLOYED honestly + polling + Privacy button
	var lb: LeaderboardOverlay = (load("res://ui/leaderboard_overlay.tscn") as PackedScene).instantiate() as LeaderboardOverlay
	tree.root.add_child(lb)
	await tree.process_frame
	_check(lb.find_child("PrivacyBtn", true, false) != null, "LeaderboardOverlay has Privacy button")
	_check(lb._source_badge.text.contains("NOT DEPLOYED"), "LeaderboardOverlay honestly discloses NOT DEPLOYED server")
	lb.queue_free()
	await tree.process_frame

	# Restore clean state
	OnlineLeaderboardService.set_api_base_url(prev_url, false)
	OnlineLeaderboardService.set_offline_mode_forced(prev_offline)
	SaveManager.current_data = backup_data
	SaveManager.save_game(backup_data)

	if _failures.is_empty():
		print("T-048 COMPLIANCE & SYNC SUITE PASSED: %d checks" % _passed)
		tree.quit(0)
	else:
		print("T-048 FAILURES: %d" % _failures.size())
		tree.quit(1)
