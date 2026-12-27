extends Node
## Automated verification suite for Milestone 3, Step 1:
## Level 5 (Fifty-Four Degrees), Weight Shift power, touch CYCLE button, and Boss 1 (The Sand Warden).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _scan_dir_for_spoiler(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while not name.is_empty():
		var full: String = dir_path.path_join(name)
		if dir.current_is_dir() and not name.begins_with("."):
			_scan_dir_for_spoiler(full)
		elif name.ends_with(".gd") or name.ends_with(".tscn") or name.ends_with(".gdshader"):
			var f: FileAccess = FileAccess.open(full, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text().to_lower()
				f.close()
				_assert(not txt.contains("substitute"), "SPOILER WORD in: " + full)
		name = dir.get_next()
	dir.list_dir_end()


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)
	var had_default_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var default_raw_backup: String = ""
	if had_default_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			default_raw_backup = bf.get_as_text()
			bf.close()

	for folder: String in ["res://ui", "res://scenes", "res://systems", "res://shaders"]:
		_scan_dir_for_spoiler(folder)

	# 1. Verify Level 5 registration & L4 -> L5 Next Level handoff
	_assert(GameManager.LEVEL_SCENES.get(5, "") == "res://scenes/levels/s1_l05_bent_pyramid.tscn", "LEVEL_SCENES[5] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 4, "title": "The Auction Ship", "time_sec": 280.0, "gold": 300, "shards": 1, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "S"})
	_assert(lc.next_btn.visible, "L4 LevelComplete must show Next Level button pointing to L5")
	lc.queue_free()
	await tree.process_frame

	# 2. Verify L5 spoken VO WAV files exist and load cleanly
	for vo_name: String in ["l5_jashu_brief.wav", "l5_nour_brief.wav", "l5_nour_weight_hint.wav", "l5_warden_roar.wav", "l5_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L5 VO: " + vp)

	# 3. Load Level 5 & verify spawn, light cap, desert backdrop, touch controls (CYCLE + zero stick)
	var lvl: LevelBentPyramid = (load("res://scenes/levels/s1_l05_bent_pyramid.tscn") as PackedScene).instantiate() as LevelBentPyramid
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L5 must spawn at Zone 1 (X=2.0)")
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L5: %d" % active_lights)
	_assert(lvl.has_node("BackdropLayer/BackdropPlane"), "L5 missing desert BackdropPlane")
	_assert(lvl.hud.find_children("*", "VirtualJoystick", true, false).is_empty(), "VirtualJoystick must not exist")
	_assert(lvl.hud.btn_cycle_power != null and lvl.hud.btn_cycle_power.size.x >= 56.0, "BtnCyclePower missing or <56 dp")

	# 4. Verify Weight Shift cycling, stamina drain/regen, active-only bar, and 4.5s duration boost
	GameManager.set_active_power(&"stone_recall")
	lvl.hud.btn_cycle_power.action_pressed.emit()
	_assert(GameManager.active_power == &"weight_shift", "BtnCyclePower must cycle to weight_shift")
	_assert(not lvl.hud.weight_stamina_bar.visible, "WeightStaminaBar must start hidden")
	lvl.player.trigger_power_action()
	_assert(lvl.player.is_weight_shift_active() and lvl.hud.weight_stamina_bar.visible, "Weight Shift must activate and show stamina bar")
	var start_stam: float = lvl.player.weight_stamina
	lvl.player._tick_timers(2.0)
	_assert(lvl.player.weight_stamina < start_stam - 40.0, "Weight Shift must drain ~22/s stamina (got %.1f)" % lvl.player.weight_stamina)
	_assert(is_equal_approx(lvl.player.tuning.wall_run_duration_weight_shift, 4.5) and is_equal_approx(lvl.player.tuning.wall_run_duration_base, 1.8), "Wall-run durations must be 4.5s vs 1.8s")
	# Activate wall-run inside WallRunCasing54 and verify 4.5s timer boost
	lvl.player._is_wall_running = true
	lvl.player._wall_run_timer = 1.0
	lvl.player.set_weight_shift_active(true)
	_assert(lvl.player._wall_run_timer >= 4.4, "Activating Weight Shift mid wall-run must extend duration to 4.5s")
	lvl.player._is_wall_running = false
	lvl.player.set_weight_shift_active(false)
	_assert(not lvl.hud.weight_stamina_bar.visible, "WeightStaminaBar must hide when inactive")
	var low_stam: float = lvl.player.weight_stamina
	lvl.player._tick_timers(1.0)
	_assert(lvl.player.weight_stamina > low_stam + 25.0, "Weight Shift stamina must regen ~30/s when off (%.1f -> %.1f)" % [low_stam, lvl.player.weight_stamina])

	# 5. Zone 2 Weight Shift tutorial banner triggers & clears
	lvl.player.global_position = Vector3(40.0, 0.5, 0.0)
	lvl._update_zone_triggers()
	_assert(lvl.hud.get_active_tutorial_id() == &"l5_weight_shift", "Zone 2 Weight Shift tutorial must appear")
	lvl.player.set_weight_shift_active(true)
	_assert(lvl.hud.get_active_tutorial_id() == &"", "Weight Shift tutorial must clear when activated")
	lvl.player.set_weight_shift_active(false)

	# 6. Boss 1: Engage, Boss Bar, Phase 1 Red Gun-Parry, Phase 2 transition + sand waves + P2 add, Phase 3, Defeat
	var boss: BossSandWarden = lvl.enemies_root.get_node("BossSandWarden") as BossSandWarden
	var expected_hp: int = DifficultyConfig.scale_int(int(roundf(240.0 * 1.65)), DifficultyConfig.get_enemy_hp_mult(SaveManager.get_difficulty()))
	_assert(boss != null and absi(boss.max_hp - expected_hp) <= 2 and boss.max_posture >= 200, "BossSandWarden difficulty tuning mismatch (hp=%d expected=%d p=%d)" % [boss.max_hp if boss else -1, expected_hp, boss.max_posture if boss else -1])
	var p2_add: Node3D = lvl.enemies_root.get_node_or_null("Flanker_L5_Arena") as Node3D
	_assert(p2_add != null and not p2_add.visible, "wave_boss_p2 add must start hidden before Phase 2")
	lvl.player.global_position = Vector3(102.0, 0.2, 0.0)
	lvl._update_zone_triggers()
	_assert(boss.is_engaged and lvl.hud.boss_bar_panel.visible, "Boss engage must show Boss Bar")
	_assert(lvl._arena_door_back.visible and lvl._arena_door_back.collision_layer == 1, "Back arena door must seal on engage")

	boss.force_attack(true)
	_assert(boss.is_red_unblockable_active(), "Red sand slam must open Gun-Parry window")
	boss.apply_gun_parry(2.2)
	_assert(boss.posture == boss.max_posture and boss._state == &"stagger", "Gun-Parry must break Boss posture into stagger")

	boss.take_melee_hit(int(boss.max_hp * 0.28), 0) # Drops Boss ~55% HP (<= 60% with stagger mult) -> Phase 2 roar + sand waves + P2 add
	_assert(boss.phase == 2 and boss._hazards.size() >= 3, "Boss <=60% HP must transition to Phase 2 and spawn >=3 sand waves")
	_assert(p2_add != null and p2_add.visible, "wave_boss_p2 add must activate cleanly on Phase 2")
	boss.take_melee_hit(int(boss.max_hp * 0.35), 0) # Drops Boss ~20% HP (<= 25%) -> Phase 3 enrage
	_assert(boss.phase == 3, "Boss <=25%% HP must escalate to Phase 3 (hp=%d/%d phase=%d)" % [boss.hp, boss.max_hp, boss.phase])

	boss.take_melee_hit(999, 0)
	_assert(boss.is_dead and not lvl.hud.boss_bar_panel.visible, "Defeating Boss must hide Boss Bar")
	_assert(not lvl._chamber_door_front.visible and lvl._chamber_door_front.collision_layer == 0, "Defeating Boss must open ChamberDoorFront")

	# 7. Level 5 completion unlocks Level 6
	var sum: Dictionary = GameManager.prepare_level_complete(1, 5, "Fifty-Four Degrees", 260.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("level", 0)) == 5 and SaveManager.is_level_unlocked(6), "Completing L5 must unlock Level 6")

	# 8. Retry reset verifies Boss HP, phase, arena doors, and Zone 1 spawn reset cleanly
	GameManager.set_checkpoint(GameManager.LEVEL_5_SCENE_PATH, Vector3(110.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelBentPyramid = (load("res://scenes/levels/s1_l05_bent_pyramid.tscn") as PackedScene).instantiate() as LevelBentPyramid
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	var rboss: BossSandWarden = retry_lvl.enemies_root.get_node("BossSandWarden") as BossSandWarden
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "Retry must respawn Jashu at Zone 1 (X=2.0)")
	_assert(rboss.hp == rboss.max_hp and rboss.phase == 1 and not rboss.is_engaged, "Retry must reset Boss HP/phase/engage")
	_assert(not retry_lvl._arena_door_back.visible and retry_lvl._chamber_door_front.visible, "Retry must reset arena doors")
	retry_lvl.queue_free()
	await tree.process_frame

	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	GameManager.clear_level_run_state()

	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("ALL M3 STEP 1 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
