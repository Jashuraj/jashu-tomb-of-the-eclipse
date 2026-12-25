extends Node
## Batch 2 regression tests: centralized DifficultyConfig (EASY/MEDIUM/HARD),
## zero compounding, UI selector + Pause/Settings display, save/load persistence,
## AimReticle modal suppression on DeathScreen, and trap proximity/novel audio gating.

var _failures: Array[String] = []
var _passed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()
	var mem_backup: Dictionary = SaveManager.current_data.duplicate(true)

	# 1. Default save uses "medium".
	SaveManager.current_data = SaveManager.create_default_save_data()
	_assert(SaveManager.get_difficulty() == "medium", "Default difficulty must be medium")
	_assert(DifficultyConfig.get_enemy_hp_mult("easy") == 0.75, "EASY HP mult mismatch")
	_assert(DifficultyConfig.get_enemy_damage_mult("easy") == 0.70, "EASY dmg mult mismatch")
	_assert(DifficultyConfig.get_detection_mult("easy") == 0.85, "EASY detection mult mismatch")
	_assert(DifficultyConfig.get_attack_recovery_mult("easy") == 1.25, "EASY recovery mult mismatch")
	_assert(DifficultyConfig.get_resource_drop_mult("easy") == 1.25, "EASY drop mult mismatch")
	_assert(DifficultyConfig.get_enemy_hp_mult("hard") == 1.25, "HARD HP mult mismatch")
	_assert(DifficultyConfig.get_enemy_damage_mult("hard") == 1.35, "HARD dmg mult mismatch")
	_assert(DifficultyConfig.get_detection_mult("hard") == 1.15, "HARD detection mult mismatch")
	_assert(DifficultyConfig.get_attack_recovery_mult("hard") == 0.85, "HARD recovery mult mismatch")
	_assert(DifficultyConfig.get_resource_drop_mult("hard") == 0.80, "HARD drop mult mismatch")
	_assert(DifficultyConfig.normalize_id("invalid") == "medium", "Invalid difficulty must normalize to medium")

	# 2. Title New Game opens DifficultySelectOverlay with MEDIUM default; Back preserves existing save.
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["expedition_coins"] = 777
	SaveManager.current_data["current_level"] = 4
	SaveManager.save_game(SaveManager.current_data)
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	for _i: int in 4:
		await tree.process_frame
	var ov: DifficultySelectOverlay = title.open_difficulty_select()
	await tree.process_frame
	_assert(ov != null and ov.get_selected_difficulty() == "medium", "Difficulty selector must default to medium")
	ov.select_difficulty("hard")
	_assert(ov.get_selected_difficulty() == "hard", "Difficulty selector could not select hard")
	ov.select_difficulty("easy")
	_assert(ov.get_selected_difficulty() == "easy", "Difficulty selector could not select easy")
	ov.back_btn.pressed.emit()
	await tree.process_frame
	_assert(SaveManager.get_coins() == 777 and int(SaveManager.current_data.get("current_level", 0)) == 4, "Cancelling difficulty picker must preserve save")
	_assert(SaveManager.get_difficulty() == "medium", "Cancelling difficulty picker must not change saved difficulty")
	title.queue_free()
	await tree.process_frame

	# 3. Verify exact scaling across SmugglerMelee, IronWingRifle, BossDuelist (non-lethal preserved), and LootChest.
	var smuggler_sc: PackedScene = load("res://scenes/enemies/smuggler_melee.tscn") as PackedScene
	var rifle_sc: PackedScene = load("res://scenes/enemies/ironwing_rifle.tscn") as PackedScene
	var boss_sc: PackedScene = load("res://scenes/enemies/boss_duelist.tscn") as PackedScene

	SaveManager.set_difficulty("easy")
	var sm_e: SmugglerMelee = smuggler_sc.instantiate() as SmugglerMelee
	sm_e.max_hp = 100
	sm_e.attack_damage = 20
	sm_e.aggro_range = 10.0
	sm_e.gold_drop = 40
	sm_e.ammo_drop = 4
	tree.root.add_child(sm_e)
	await tree.process_frame
	_assert(sm_e.max_hp == 75 and sm_e.hp == 75, "EASY Smuggler HP expected 75 (got %d/%d)" % [sm_e.hp, sm_e.max_hp])
	_assert(sm_e.attack_damage == 14, "EASY Smuggler dmg expected 14 (got %d)" % sm_e.attack_damage)
	_assert(absf(sm_e.aggro_range - 8.5) < 0.02, "EASY Smuggler aggro expected 8.5 (got %.2f)" % sm_e.aggro_range)
	_assert(sm_e.gold_drop == 50 and sm_e.ammo_drop == 5, "EASY Smuggler drops expected 50/5 (got %d/%d)" % [sm_e.gold_drop, sm_e.ammo_drop])
	_assert(absf(DifficultyConfig.scale_recovery(sm_e, 1.0) - 1.25) < 0.01, "EASY recovery scale mismatch")
	# Repeated apply must NOT compound!
	DifficultyConfig.apply_to_enemy(sm_e)
	DifficultyConfig.apply_to_enemy(sm_e, "easy")
	_assert(sm_e.max_hp == 75 and sm_e.attack_damage == 14 and sm_e.gold_drop == 50, "EASY repeated apply compounded stats!")
	sm_e.queue_free()

	SaveManager.set_difficulty("hard")
	var rf_h: IronWingRifle = rifle_sc.instantiate() as IronWingRifle
	rf_h.max_hp = 80
	rf_h.aggro_range = 20.0
	rf_h.fire_cooldown_sec = 2.0
	rf_h.gold_drop = 50
	rf_h.ammo_drop = 5
	tree.root.add_child(rf_h)
	await tree.process_frame
	_assert(rf_h.max_hp == 100 and rf_h.hp == 100, "HARD Rifle HP expected 100 (got %d)" % rf_h.max_hp)
	_assert(absf(rf_h.aggro_range - 23.0) < 0.02, "HARD Rifle aggro expected 23.0 (got %.2f)" % rf_h.aggro_range)
	_assert(absf(rf_h.fire_cooldown_sec - 1.70) < 0.02, "HARD Rifle cooldown expected 1.70 (got %.2f)" % rf_h.fire_cooldown_sec)
	_assert(rf_h.gold_drop == 40 and rf_h.ammo_drop == 4, "HARD Rifle drops expected 40/4 (got %d/%d)" % [rf_h.gold_drop, rf_h.ammo_drop])
	# Switching back to medium restores exact 1.0x base stats without compounding!
	DifficultyConfig.apply_to_enemy(rf_h, "medium")
	_assert(rf_h.max_hp == 80 and absf(rf_h.fire_cooldown_sec - 2.0) < 0.02 and rf_h.gold_drop == 50, "Switching HARD->MEDIUM did not restore base stats!")
	rf_h.queue_free()

	# Boss non-lethal canon preserved under HARD.
	var rashid: BossDuelist = boss_sc.instantiate() as BossDuelist
	rashid.unit_id = &"rashid"
	rashid.boss_title = "CAPTAIN RASHID"
	tree.root.add_child(rashid)
	await tree.process_frame
	_assert(rashid.non_lethal_defeat, "HARD difficulty must preserve Rashid non-lethal canon")
	_assert(float(rashid.max_hp) > float(rashid._base_max_hp), "HARD Rashid HP should exceed base")
	rashid.queue_free()

	# LootChest scales rewards cleanly without double-scaling.
	SaveManager.set_difficulty("easy")
	var chest := LootChest.new()
	chest.gold_reward = 40
	chest.ammo_reward = 8
	tree.root.add_child(chest)
	await tree.process_frame
	_assert(chest.gold_reward == 50 and chest.ammo_reward == 10, "EASY LootChest expected 50/10 (got %d/%d)" % [chest.gold_reward, chest.ammo_reward])
	DifficultyConfig.apply_to_chest(chest)
	_assert(chest.gold_reward == 50 and chest.ammo_reward == 10, "LootChest repeated apply compounded!")
	chest.queue_free()
	await tree.process_frame

	# 4. Save/load round-trip preserves selected difficulty.
	SaveManager.set_difficulty("hard")
	var loaded: Dictionary = SaveManager.load_game(SaveManager.DEFAULT_SLOT_PATH)
	_assert(str((loaded.get("settings", {}) as Dictionary).get("difficulty", "")) == "hard", "Save/load did not preserve hard difficulty")

	# 5. PauseMenu & SettingsMenu display/persist difficulty.
	var pm: PauseMenu = (load("res://ui/pause_menu.tscn") as PackedScene).instantiate() as PauseMenu
	tree.root.add_child(pm)
	await tree.process_frame
	_assert(pm.difficulty_badge != null and pm.difficulty_badge.text == "DIFFICULTY: HARD", "PauseMenu badge mismatch: %s" % (pm.difficulty_badge.text if pm.difficulty_badge != null else "null"))
	pm.queue_free()
	await tree.process_frame

	var sm_ui: SettingsMenu = (load("res://ui/settings_menu.tscn") as PackedScene).instantiate() as SettingsMenu
	tree.root.add_child(sm_ui)
	await tree.process_frame
	_assert(sm_ui.difficulty_opt != null and sm_ui.difficulty_opt.selected == 2, "SettingsMenu did not load hard (idx 2)")
	sm_ui.difficulty_opt.selected = 0
	_assert(str(sm_ui.collect_settings().get("difficulty", "")) == "easy", "SettingsMenu collect_settings did not return easy")
	sm_ui.queue_free()
	await tree.process_frame

	# 6. Persistence across death/respawn, Restart Level, L01->L02 progression, + AimReticle DeathScreen suppression + Trap audio gating.
	SaveManager.set_difficulty("hard")
	var l01: S1RebootL01PierNine = (load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn") as PackedScene).instantiate() as S1RebootL01PierNine
	tree.root.add_child(l01)
	for _i: int in 4:
		await tree.process_frame
	l01.skip_opening_comic()
	await tree.process_frame

	# Verify L01 chief scaled for HARD (180 * 1.25 = 225) and not double-scaled.
	_assert(l01._chief_enemy != null and l01._chief_enemy.max_hp == 225, "L01 HARD chief HP expected 225 (got %d)" % (l01._chief_enemy.max_hp if l01._chief_enemy != null else -1))

	# AimReticle must hide on DeathScreen and restore after closing DeathScreen.
	l01.hud._on_reticle_updated(Vector2(640.0, 360.0), true, true, false, false)
	_assert(l01.hud._aim_reticle.visible, "AimReticle should be visible during active gameplay")
	l01.player.apply_damage(9999, "Reticle test hit")
	await tree.process_frame
	_assert(not l01.hud._aim_reticle.visible, "AimReticle must hide while DeathScreen is open")
	l01.hud._on_reticle_updated(Vector2(640.0, 360.0), true, true, false, true)
	l01.hud.set_sniper_beacon(Vector2(640.0, 300.0), true)
	_assert(not l01.hud._aim_reticle.visible, "AimReticle/beacon must stay hidden while DeathScreen modal is open")
	var ds: DeathScreen = l01.get_child(l01.get_child_count() - 1) as DeathScreen
	_assert(ds != null and ds.retry_btn.mouse_filter == Control.MOUSE_FILTER_STOP and ds.camp_btn.mouse_filter == Control.MOUSE_FILTER_STOP, "DeathScreen buttons must be clickable")
	if ds != null:
		ds.retry_btn.pressed.emit()
	await tree.process_frame
	_assert(l01.hud._aim_reticle.visible, "AimReticle must restore cleanly when DeathScreen closes")
	_assert(SaveManager.get_difficulty() == "hard", "Difficulty changed after death/respawn")

	# Trap audio proximity & comic/dialogue suppression.
	AudioManager.last_sfx_id = &""
	AudioManager.play_sfx_near(l01.player.global_position + Vector3(40.0, 0.0, 0.0), &"sfx_trap_spike_snap", 14.0, 0.0, -4.0)
	_assert(AudioManager.last_sfx_id == &"", "Far trap (>14m) must NOT play sound")
	DialogueManager.is_showing = true
	AudioManager.play_sfx_near(l01.player.global_position + Vector3(2.0, 0.0, 0.0), &"sfx_trap_spike_snap", 14.0, 0.0, -4.0)
	_assert(AudioManager.last_sfx_id == &"", "Trap must NOT play sound during dialogue/novel")
	DialogueManager.is_showing = false
	l01.player.set_physics_process(false)
	AudioManager.play_sfx_near(l01.player.global_position + Vector3(2.0, 0.0, 0.0), &"sfx_trap_spike_snap", 14.0, 0.0, -4.0)
	_assert(AudioManager.last_sfx_id == &"", "Trap must NOT play sound while comic disables player physics")
	l01.player.set_physics_process(true)
	AudioManager.play_sfx_near(l01.player.global_position + Vector3(2.0, 0.0, 0.0), &"sfx_trap_spike_snap", 14.0, 0.0, -4.0)
	_assert(AudioManager.last_sfx_id == &"sfx_trap_spike_snap", "Nearby trap during active gameplay MUST play sound")

	# Restart Level keeps selected difficulty.
	l01.queue_free()
	await tree.process_frame
	tree.current_scene = null
	GameManager.checkpoint_scene_path = "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"
	GameManager.restart_level()
	for _i: int in 6:
		await tree.process_frame
	_assert(SaveManager.get_difficulty() == "hard", "Restart Level changed difficulty")
	if tree.current_scene != null and tree.current_scene != self:
		var old_s: Node = tree.current_scene
		tree.current_scene = null
		old_s.queue_free()
		await tree.process_frame

	# Progressing to Level 02 retains difficulty.
	tree.current_scene = null
	GameManager.start_reboot_level(2)
	for _i: int in 6:
		await tree.process_frame
	_assert(SaveManager.get_difficulty() == "hard", "Progressing to L02 changed difficulty")
	if tree.current_scene != null and tree.current_scene != self:
		var old_s2: Node = tree.current_scene
		tree.current_scene = null
		old_s2.queue_free()
		await tree.process_frame

	# Restore save slot & cleanup.
	SaveManager.current_data = mem_backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	CheckpointManager.clear_runtime_cache()

	if _failures.is_empty():
		print("PASS: test_batch2_difficulty (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAIL: test_batch2_difficulty (%d passed, %d failed)" % [_passed, _failures.size()])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
