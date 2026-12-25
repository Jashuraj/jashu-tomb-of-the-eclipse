extends Node
## End-to-end automated verification for redesigned 7-zone Level 01 Pilot + Dynamic Loader.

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
	var save_backup: Dictionary = SaveManager.current_data.duplicate(true)
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()

	# 1. Dynamic TransitionManager loading animation actually advances over time.
	TransitionManager.pulse_fade_in(1.5)
	await tree.process_frame
	_assert(TransitionManager.get_ring_alpha() > 0.2, "Loader ring alpha did not appear")
	var a0: float = TransitionManager.get_loader_angle()
	for _i: int in 6:
		await tree.process_frame
	var a1: float = TransitionManager.get_loader_angle()
	_assert(a1 > a0 + 0.05, "Dynamic loader angle did not animate (%.3f -> %.3f)" % [a0, a1])

	# Reset test save cleanly so coins/relay start uncollected inside test run.
	SaveManager.current_data = SaveManager.create_default_save_data()
	CheckpointManager.clear_runtime_cache()

	# 2. Load redesigned Level 01 scene cleanly + verify opening 4-panel graphic-novel comic.
	var lvl_scene: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn")
	_assert(lvl_scene != null, "s1r_l01_pier_nine.tscn failed to load")
	var lvl: S1RebootL01PierNine = lvl_scene.instantiate() as S1RebootL01PierNine
	tree.root.add_child(lvl)
	for _i: int in 6:
		await tree.process_frame

	_assert(lvl.is_opening_comic_active(), "L01 opening comic did not launch on boot")
	lvl.skip_opening_comic()
	for _i: int in 4:
		await tree.process_frame
	_assert(not lvl.is_opening_comic_active(), "Skipping L01 opening comic did not return control")
	_assert(lvl.hud.use_coins_label, "L01 HUD should display COINS mode")
	_assert(lvl.unstable_catwalk_count == 3, "L01 should have 3 steel unstable catwalk segments")
	_assert(lvl.find_child("PortSafetyRelay", true, false) is KeeperFlameStatue, "PortSafetyRelay checkpoint missing")
	var main_coin: CoinPickup = lvl.find_child("CoinMain_01", true, false) as CoinPickup
	_assert(main_coin != null and main_coin.collect(lvl.player), "Main route CoinPickup failed")
	_assert(SaveManager.get_coins() == 10, "EXPEDITION COINS balance did not update to 10")
	_assert(not main_coin.collect(lvl.player), "CoinPickup duplicated on second collect")
	_assert(lvl.find_child("CoinRisk_01", true, false) is CoinPickup, "Optional risky coin route missing")

	_assert(lvl.player != null and lvl.hud != null and lvl.dialogue != null, "Core player/HUD/dialogue missing")
	_assert(lvl.timer_pill != null and lvl.timer_label != null, "Timer UI refs missing")
	_assert(ResourceLoader.exists("res://assets/sprites/props/prop_crate_09.png"), "prop_crate_09.png missing")
	_assert(GameManager.current_objective.contains("BARGE"), "Initial contract objective missing barge goal")

	# 3. Zone 2: Dock timer start, crane loads oscillate, padlock gate opens, WallRunZone exists.
	var crane1: Node3D = lvl.find_child("CraneLoad1", true, false) as Node3D
	_assert(crane1 != null, "CraneLoad1 missing")
	var cx0: float = crane1.position.x if crane1 != null else 0.0
	lvl.player.global_position = Vector3(10.0, 0.5, 0.0)
	for _i: int in 10:
		await tree.physics_frame
	_assert(lvl.active_timer_mode == &"dock" and lvl.timer_pill.visible, "Dock 2:30 timer did not start")
	_assert(lvl.dock_time_remaining < 150.0, "Dock timer did not tick down")
	var cx1: float = crane1.position.x if crane1 != null else 0.0
	_assert(absf(cx1 - cx0) > 0.05, "CraneLoad1 did not move (%.3f -> %.3f)" % [cx0, cx1])

	var padlock: BreakableLock = lvl.find_child("PierGatePadlock", true, false) as BreakableLock
	var pier_gate: StaticBody3D = lvl.find_child("PierGate", true, false) as StaticBody3D
	_assert(padlock != null and pier_gate != null, "PierGate/Padlock missing")
	padlock.take_melee_hit(10, 10)
	_assert(pier_gate.collision_layer == 0, "BreakableLock did not open PierGate")
	_assert(lvl.find_child("WallRunPierZone", true, false) is WallRunZone, "WallRunPierZone missing")

	# Dock timer fail resets cleanly to X=3.0 and restores 150.0 s.
	lvl.dock_time_remaining = 0.02
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.timer_failures == 1, "Dock timer fail did not increment timer_failures")
	_assert(absf(lvl.player.global_position.x - 3.0) < 0.5, "Dock timer fail did not reset spawn X")
	_assert(lvl.dock_time_remaining > 140.0, "Dock timer fail did not restore 2:30 countdown")

	# Boarding barge clears dock timer & sets checkpoint.
	lvl.player.global_position = Vector3(86.0, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.dock_cleared and lvl.active_timer_mode == &"", "Dock timer did not clear on boarding barge")
	_assert(GameManager.has_active_checkpoint, "Barge checkpoint did not activate")

	# 4. Zone 3: Combat 1 has 4 real human guards + grounded Layer 2 sniper catwalk; killing all 4 opens BargeDeckGate.
	var deck_gate: StaticBody3D = lvl.find_child("BargeDeckGate", true, false) as StaticBody3D
	var g1: SmugglerMelee = lvl.find_child("Guard_Barge1", true, false) as SmugglerMelee
	var f1: KnifeFlanker = lvl.find_child("Flanker_Barge1", true, false) as KnifeFlanker
	var g2: SmugglerMelee = lvl.find_child("Guard_Barge2", true, false) as SmugglerMelee
	var s1: IronWingRifle = lvl.find_child("Sniper_Barge1", true, false) as IronWingRifle
	_assert(g1 != null and f1 != null and g2 != null and s1 != null and deck_gate != null, "Combat 1 guards or gate missing")
	_assert(lvl.find_child("SniperCatwalk", true, false) != null, "SniperCatwalk missing")
	_assert(deck_gate.collision_layer != 0, "BargeDeckGate should start locked")
	g1.take_melee_hit(999, 999)
	f1.take_melee_hit(999, 999)
	g2.take_melee_hit(999, 999)
	s1.take_bullet_hit(999, true)
	await tree.physics_frame
	await tree.physics_frame
	_assert(lvl.combat1_cleared and lvl.combat1_remaining == 0, "Combat 1 did not clear after 4 kills")
	_assert(deck_gate.collision_layer == 0, "BargeDeckGate did not unlock after Combat 1")

	# 5. Zone 4: Alarm pursuit spawns 2 chasers; steam vents exist; entering Cargo Hold drops blast shutter & clears alarm.
	lvl.player.global_position = Vector3(132.5, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.chase_started, "Barge alarm chase did not start")
	_assert(lvl.find_child("Chaser_1", true, false) != null and lvl.find_child("Chaser_2", true, false) != null, "Chase pursuers did not spawn")
	_assert(lvl.find_child("SteamVent1_Steam", true, false) != null and lvl.find_child("SteamVent2_Steam", true, false) != null, "Steam vents missing")
	lvl.player.global_position = Vector3(182.0, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.chase_cleared, "Chase did not clear on entering Cargo Hold")
	var rain_on: bool = false
	for ch: Node in lvl.get_children():
		if ch is CPUParticles3D:
			rain_on = rain_on or (ch as CPUParticles3D).visible
	_assert(not rain_on, "Rain stayed visible inside dry Cargo Hold")

	# 6. Zone 5: Hold Worker + ONE-TIME 3 knocks + CHECK SEAL (never OPEN) + HoldExitGate opens on inspect.
	var hold_gate: StaticBody3D = lvl.find_child("HoldExitGate", true, false) as StaticBody3D
	_assert(hold_gate != null and hold_gate.collision_layer != 0, "HoldExitGate should stay closed before seal inspection")
	lvl.player.global_position = Vector3(187.5, 0.6, 0.0)
	await tree.physics_frame
	_assert(lvl.get_active_prompt_text().contains("HOLD WORKER"), "Hold Worker prompt missing")
	lvl.trigger_active_interaction()
	_assert(lvl.hold_worker_spoken, "Hold Worker dialogue did not trigger")

	lvl.player.global_position = Vector3(199.5, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.knocks_triggered and lvl.knock_count_played == 3, "Three-knock beat did not trigger once")
	var seal_prompt: String = lvl.get_active_prompt_text()
	_assert(seal_prompt.contains("CHECK") and not seal_prompt.to_upper().contains("OPEN"), "Crate 09 must never offer OPEN (got '%s')" % seal_prompt)

	# Walk away & return -> MUST NOT re-trigger knocks.
	lvl.player.global_position = Vector3(185.0, 0.6, 0.0)
	await tree.physics_frame
	lvl.player.global_position = Vector3(199.5, 0.6, 0.0)
	await tree.physics_frame
	_assert(lvl.knock_count_played == 3, "Knocks re-triggered unexpectedly")

	lvl.trigger_active_interaction()
	_assert(lvl.seal_inspected and hold_gate.collision_layer == 0, "Seal check did not unlock HoldExitGate")

	# 7. Zone 6: Final combat shows BARGE SECURITY CHIEF boss bar (180 HP / 95 posture) & starts extraction on clear.
	var chief: IronWingShield = lvl.find_child("BargeSecurityChief", true, false) as IronWingShield
	var escort: KnifeFlanker = lvl.find_child("ChiefEscortFlanker", true, false) as KnifeFlanker
	var ext_gate: StaticBody3D = lvl.find_child("ExtractionGate", true, false) as StaticBody3D
	_assert(chief != null and escort != null and ext_gate != null, "Final combat enemies or gate missing")
	_assert(chief.max_hp == 180 and chief.max_posture == 95 and chief.attack_damage == 18, "Chief stats mismatch")
	lvl.player.global_position = Vector3(220.0, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.final_combat_started and lvl.hud.boss_bar_panel.visible, "Boss bar did not appear for Security Chief")
	_assert(lvl.hud.boss_name_label.text.contains("SECURITY CHIEF"), "Boss bar label mismatch")
	var hp_before: int = chief.hp
	chief.take_melee_hit(999, 999)
	_assert(chief.hp == hp_before - 2, "Chief frontal shield should block melee to 2 chip damage")
	# Flank behind chief immediately (before next frame turn) so shield does not block.
	lvl.player.global_position = Vector3(chief.global_position.x - float(chief._facing) * 2.0, 0.6, 0.0)
	chief.take_melee_hit(999, 999)
	escort.take_melee_hit(999, 999)
	_assert(chief.is_dead and escort.is_dead, "Chief or escort did not die on flanked lethal hit")
	await tree.physics_frame
	await tree.physics_frame
	_assert(lvl.final_combat_cleared and lvl.extraction_started, "Extraction did not start after final combat")
	_assert(ext_gate.collision_layer == 0, "ExtractionGate did not open")
	_assert(not lvl.hud.boss_bar_panel.visible, "Boss bar stayed visible after chief defeated")

	# 8. Zone 7: Single sealed Crate 09 staged for extraction carry, grounded ExtractSniper catwalk, timer fail reset, Van load & ending.
	_assert(lvl._crate_09_root != null and lvl._crate_09_root.visible, "Single Crate 09 instance missing/hidden during extraction")
	_assert(lvl.pickup_crate_09() and lvl.is_carrying_crate_09(), "Failed to pick up Crate 09 for extraction carry")
	_assert(lvl.find_child("ExtractGuard", true, false) != null and lvl.find_child("ExtractSniper", true, false) != null, "Extraction interceptors missing")
	_assert(lvl.find_child("ExtractSniperCatwalk", true, false) != null, "ExtractSniperCatwalk missing")

	lvl.extract_time_remaining = 0.02
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.timer_failures == 2, "Extraction timer fail did not increment timer_failures")
	_assert(absf(lvl.player.global_position.x - 244.0) < 0.5, "Extraction timer fail did not reset to stern checkpoint")
	_assert(lvl.is_carrying_crate_09(), "Crate 09 lost on timer fail retry!")
	_assert(lvl.extract_time_remaining > 125.0, "Extraction timer fail did not restore 2:15 countdown")

	# 8b. B-004 / T-021 mandatory regression: early van entry without Crate 09 MUST NOT latch trigger.
	var van: LevelExitVan = lvl.find_child("RecoveryVan", true, false) as LevelExitVan
	_assert(van != null, "RecoveryVan node missing")
	for _sf: int in 15:
		if lvl.player.is_on_floor():
			break
		await tree.physics_frame
	var drop_ok: bool = lvl.set_down_crate_09()
	_assert(drop_ok and not lvl.is_carrying_crate_09(), "Failed to drop Crate 09 before early van entry test")
	lvl._crate_09_root.global_position = Vector3(260.0, 0.45, 0.0) # > 6 m from van (277.5)
	lvl.player.global_position = Vector3(277.5, 0.8, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(not lvl.level_completed and not lvl.crate_09_loaded_in_van, "Early van entry (>6m crate) must NOT complete Level 01")
	_assert(not van.is_completed(), "RecoveryVan must NOT latch _done when rejected")
	# Duplicate entry event while still missing crate must remain uncompleted and retryable.
	van._on_body_entered(lvl.player)
	for _i: int in 2:
		await tree.physics_frame
	_assert(not lvl.level_completed and not van.is_completed(), "Repeated rejected van entry must remain unlatched")
	# Bring Crate 09 within 6 m while player stays INSIDE van overlap (no leave/re-enter required).
	lvl._crate_09_root.global_position = Vector3(273.5, 0.45, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(lvl.crate_09_loaded_in_van and lvl.level_completed, "Van must complete once Crate 09 enters 6m range while player overlaps")
	_assert(van.is_completed(), "RecoveryVan must latch _done after valid completion")
	_assert(str(SaveManager.current_data.get("reboot_resume_scene", "")) == "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn", "reboot_resume_scene must point to reboot L02")
	# Verify duplicate body_entered after completion cannot double-fire.
	van._on_body_entered(lvl.player)
	_assert(lvl.level_completed and van.is_completed(), "Post-completion van entry must stay latched")
	var q_lbl: Label = lvl.find_child("FinalQuestionLabel", true, false) as Label
	var next_btn: Button = lvl.find_child("NextLevelBtn", true, false) as Button
	_assert(q_lbl != null and q_lbl.text == "Why is something knocking inside the box?", "Ending question mismatch")
	_assert(next_btn != null and next_btn.visible and not next_btn.disabled, "Level 02 Continue button must be visible and enabled")
	_assert(SaveManager.is_level_unlocked(2) and not SaveManager.is_level_unlocked(3), "Only Levels 1-2 should be unlocked after L01")
	_assert(lvl.find_child("UpgradeBenchBtn", true, false) is Button, "UPGRADES bench button missing on ending card")

	# Restore real user save.
	lvl.queue_free()
	await tree.process_frame
	CheckpointManager.clear_runtime_cache()
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = save_backup

	if _failures.is_empty():
		print("ALL L01 REDESIGN TESTS PASSED (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		tree.quit(1)
