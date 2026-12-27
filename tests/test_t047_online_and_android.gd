extends Node
## T-047 regression suite: Registration, persistence, offline queue, active timer exclusion,
## UI entry points, 5 source defect fixes, Android touch multi-finger/stuck-button/lifecycle checks.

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
	var had_default_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var default_raw_backup: String = ""
	if had_default_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			default_raw_backup = bf.get_as_text()
			bf.close()

	# 1. Fresh agreement + registration & nickname validation
	OnlineLeaderboardService.set_api_base_url("", false)
	OnlineLeaderboardService.set_offline_mode_forced(true)
	OnlineLeaderboardService.recover_corrupted_profile()
	_check(OnlineLeaderboardService.needs_agreement_gate(), "fresh profile needs EXPLORER AGREEMENT gate")
	_check(OnlineLeaderboardService.record_agreement_decision(true, true, "18_plus", true, "test_t047"), "agreement recorded")
	_check(OnlineLeaderboardService.needs_first_launch_registration(), "fresh eligible profile needs first-launch registration")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("ab")["ok"]), "reject <3 chars")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("a_very_long_name_123")["ok"]), "reject >16 chars")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("<b>bad</b>")["ok"]), "reject HTML")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("admin")["ok"]), "reject reserved name")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("bad_fuck")["ok"]), "reject profanity")
	_check(not bool(OnlineLeaderboardService.validate_nickname_local("J\u0430shu")["ok"]), "reject deceptive Unicode")
	_check(bool(OnlineLeaderboardService.validate_nickname_local("Cairo_Scout1")["ok"]), "accept valid nickname")

	# 2. Offline registration -> PENDING SYNC persistence + survives New Game reset
	OnlineLeaderboardService.register_player("Cairo_Scout1", true)
	_check(not OnlineLeaderboardService.needs_first_launch_registration(), "one-time registration hides prompt after save")
	_check(OnlineLeaderboardService.get_display_name() == "Cairo_Scout1", "display_name saved")
	_check(OnlineLeaderboardService.get_registration_status() == "PENDING SYNC", "offline registration marked PENDING SYNC")

	SaveManager.reset_for_new_game()
	_check(OnlineLeaderboardService.get_display_name() == "Cairo_Scout1", "player identity preserved across New Game")
	_check(str(OnlineLeaderboardService.get_profile().get("active_run_id", "")) == "", "active_run_id cleared for new campaign")

	# 3. Corrupted profile recovery
	SaveManager.current_data["online_profile"] = "corrupted_string_payload"
	var rec: Dictionary = OnlineLeaderboardService.get_profile()
	_check(rec.has("local_levels") and str(rec["registration_status"]) == "UNREGISTERED", "corrupted online_profile recovers cleanly")

	# 4. Active timer strictly excludes paused/menu/leaderboard intervals
	OnlineLeaderboardService.register_player("Timer_Hero", true)
	OnlineLeaderboardService.notify_level_started(1, false)
	_check(OnlineLeaderboardService.is_active_gameplay_ticking(), "timer ticks during active gameplay")
	OnlineLeaderboardService._process(1.0)
	var t1: float = OnlineLeaderboardService.get_active_level_elapsed_sec()
	_check(t1 >= 0.2, "active timer advances (%.2f)" % t1)
	OnlineLeaderboardService.set_pause_reason("pause_menu", true)
	_check(not OnlineLeaderboardService.is_active_gameplay_ticking(), "timer halts on pause menu")
	OnlineLeaderboardService._process(0.25)
	_check(is_equal_approx(OnlineLeaderboardService.get_active_level_elapsed_sec(), t1), "elapsed unchanged while paused")
	OnlineLeaderboardService.set_pause_reason("pause_menu", false)
	OnlineLeaderboardService.set_pause_reason("leaderboard", true)
	_check(not OnlineLeaderboardService.is_active_gameplay_ticking(), "timer halts while browsing leaderboard")
	OnlineLeaderboardService.set_pause_reason("leaderboard", false)
	OnlineLeaderboardService.notify_player_death(1)
	OnlineLeaderboardService.notify_shard_collected(4)
	OnlineLeaderboardService.notify_level_completed(1, false)
	var ls: Dictionary = OnlineLeaderboardService.build_local_stats_payload()
	_check(str(ls.get("source", "")) == "OFFLINE", "local stats honestly tagged OFFLINE")
	_check((ls["stats"]["levels"] as Array).size() == 16, "local stats cover all 16 levels")
	_check(int(ls["stats"]["total_deaths"]) >= 1, "death recorded in stats")

	# 5. UI entry points instantiate cleanly & zero fabricated players
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame
	_check(title.find_child("ProfileBadgeBtn", true, false) != null, "TitleScreen has ProfileBadgeBtn")
	_check(title.find_child("GlobalLeaderboardBtn", true, false) != null, "TitleScreen has GlobalLeaderboardBtn")
	var reg_ov: RegistrationOverlay = title.open_registration()
	await tree.process_frame
	_check(reg_ov != null and reg_ov.find_child("NicknameInput", true, false) != null, "RegistrationOverlay opens with NicknameInput")
	reg_ov.queue_free()
	var lb_ov: LeaderboardOverlay = title.open_leaderboard()
	await tree.process_frame
	_check(lb_ov != null and lb_ov.find_child("SearchInput", true, false) != null, "LeaderboardOverlay opens with SearchInput")
	_check(lb_ov._rows_box.get_child_count() == 0, "LeaderboardOverlay shows zero fabricated players when offline")
	lb_ov.queue_free()
	var st_ov: PlayerStatsOverlay = title.open_player_stats()
	await tree.process_frame
	_check(st_ov != null and st_ov._table_rows.get_child_count() == 16, "PlayerStatsOverlay renders L01-L16 rows")
	st_ov.queue_free()
	title.queue_free()
	await tree.process_frame

	var pause_ov: PauseMenu = (load("res://ui/pause_menu.tscn") as PackedScene).instantiate() as PauseMenu
	tree.root.add_child(pause_ov)
	await tree.process_frame
	_check(pause_ov.find_child("LeaderboardBtn", true, false) != null and pause_ov.find_child("PlayerStatsBtn", true, false) != null, "PauseMenu exposes Leaderboard & My Stats")
	pause_ov.queue_free()
	tree.paused = false
	await tree.process_frame

	var lc_ov: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc_ov)
	await tree.process_frame
	_check(lc_ov.find_child("LeaderboardBtn", true, false) != null, "LevelComplete exposes Leaderboard")
	lc_ov.queue_free()
	await tree.process_frame

	# 6. Five named source defects verification
	var f14 := JSON.parse_string(FileAccess.get_file_as_string("res://data/season_1_reboot/levels/s1r_l14.json")) as Dictionary
	var shard3_x: float = float((f14["pickups"]["shards"][0] as Dictionary)["x"])
	for en: Dictionary in f14["enemies"]:
		if str(en.get("archetype", "")) in ["linen_husk", "tomb_crawler", "khopesh_guardian"]:
			_check(float(en["x"]) > shard3_x + 2.0, "L14 mummy '%s' (x=%.1f) strictly after Shard 3 (x=%.1f)" % [str(en["id"]), float(en["x"]), shard3_x])
	var f16 := JSON.parse_string(FileAccess.get_file_as_string("res://data/season_1_reboot/levels/s1r_l16.json")) as Dictionary
	var c16: Dictionary = f16["meta"]["canon_locks"] as Dictionary
	_check(int(c16.get("crate_09_knock_count_this_level", -1)) == 0, "L16 crate_09_knock_count_this_level == 0")
	_check(int(c16.get("oath_stone_knock_count_this_level", -1)) == 3, "L16 oath_stone_knock_count_this_level == 3")
	var f13 := JSON.parse_string(FileAccess.get_file_as_string("res://data/season_1_reboot/levels/s1r_l13.json")) as Dictionary
	_check((f13["puzzles"] as Array).is_empty(), "L13 unapproved l13_cup_cipher removed")
	var sh_txt: String = FileAccess.get_file_as_string("res://shaders/harbor_water.gdshader")
	_check(sh_txt.contains("1.0 - smoothstep(0.0, 2.2, dist_x)"), "harbor_water.gdshader shimmer smoothstep fixed")
	_check(not sh_txt.contains("smoothstep(2.2, 0.0"), "no reversed shimmer smoothstep remains")
	_check(not sh_txt.contains("smoothstep(0.04, 0.0"), "no reversed ring smoothstep remains")
	_check(not sh_txt.contains("smoothstep(-10.0, -25.8"), "no reversed mist smoothstep remains")

	# 7. Export config checks: Android internet=true, backend excluded
	var cfg_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_check(cfg_txt.contains("permissions/internet=true"), "Android permissions/internet=true enabled")
	_check(not cfg_txt.contains("permissions/internet=false"), "No preset keeps permissions/internet=false")
	_check(cfg_txt.count("backend/*") >= 3, "backend/* excluded from all 3 export presets")

	# 8. Android touch multi-finger, release-outside, modal release, zero < TGT / TGT >
	var hud: HudMain = (load("res://ui/hud_main.tscn") as PackedScene).instantiate() as HudMain
	tree.root.add_child(hud)
	await tree.process_frame
	hud.touch_root.visible = true
	await tree.process_frame
	_check(hud.find_child("BtnTargetPrev", true, false) == null and hud.find_child("BtnTargetNext", true, false) == null, "obsolete < TGT / TGT > absent")
	var dpad: TouchDirectionPad = hud.direction_pad
	var jump_btn: TouchActionButton = hud.btn_jump
	var d_rect: Rect2 = dpad.get_global_rect()
	var j_rect: Rect2 = jump_btn.get_global_rect()
	var ev_d_dn := InputEventScreenTouch.new()
	ev_d_dn.index = 0
	ev_d_dn.pressed = true
	ev_d_dn.position = d_rect.position + Vector2(d_rect.size.x * 0.80, d_rect.size.y * 0.5)
	dpad._input(ev_d_dn)
	var ev_j_dn := InputEventScreenTouch.new()
	ev_j_dn.index = 1
	ev_j_dn.pressed = true
	ev_j_dn.position = j_rect.position + j_rect.size * 0.5
	jump_btn._input(ev_j_dn)
	_check(dpad.get_active_direction() == 1 and Input.is_action_pressed(&"move_right") and jump_btn._pressed, "simultaneous multi-touch move_right + jump works")
	# Release jump far outside button bounds
	var ev_j_up := InputEventScreenTouch.new()
	ev_j_up.index = 1
	ev_j_up.pressed = false
	ev_j_up.position = Vector2(20.0, 20.0)
	jump_btn._input(ev_j_up)
	_check(not jump_btn._pressed, "finger release outside button releases cleanly")
	# Modal overlay releases stuck direction pad
	hud.set_modal_overlay_active(true)
	_check(dpad.get_active_direction() == 0 and not Input.is_action_pressed(&"move_right"), "modal overlay releases stuck touch inputs")
	hud.queue_free()
	await tree.process_frame

	# Restore save & online service state cleanly
	OnlineLeaderboardService.set_api_base_url(prev_url, false)
	OnlineLeaderboardService.set_offline_mode_forced(prev_offline)
	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("T-047 ONLINE & ANDROID SUITE PASSED: %d checks" % _passed)
		tree.quit(0)
	else:
		print("T-047 FAILURES: %d" % _failures.size())
		tree.quit(1)
