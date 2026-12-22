extends Node
## Automated verification suite for Milestone 4, Step 2:
## Level 10 (The Unfinished Giant) & Boss 2 (Iron Wing Gunship Rig):
## weak-point damage, Phase 1->2 transition + reinforcements, red missile Gun-Parry stun,
## Boss defeat opening QuarryGateFront, Retry reset, L9->L10 handoff, and Level 11 unlock flag.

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

	# 1. Verify VO clips, LEVEL_SCENES[10], and L9 -> L10 Next Level handoff
	for vo_name: String in ["l10_jashu_brief.wav", "l10_nour_gunship.wav", "l10_jashu_down.wav", "l10_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L10 VO: " + vp)
	_assert(GameManager.LEVEL_SCENES.get(10, "") == "res://scenes/levels/s1_l10_aswan_quarry.tscn", "LEVEL_SCENES[10] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 9, "title": "Forty-Three Degrees", "time_sec": 260.0, "gold": 300, "shards": 2, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "S"})
	_assert(lc.next_btn.visible, "L9 LevelComplete must show Next Level button pointing to L10")
	lc.queue_free()
	await tree.process_frame

	# 2. Load Level 10 & verify spawn, light cap, Boss 2 combat loop
	var lvl: LevelAswanQuarry = (load("res://scenes/levels/s1_l10_aswan_quarry.tscn") as PackedScene).instantiate() as LevelAswanQuarry
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L10 must spawn at Zone 1 (X=2.0)")
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L10: %d" % active_lights)

	var boss: BossGunshipRig = lvl.enemies_root.get_node("BossGunshipRig") as BossGunshipRig
	_assert(boss != null and boss.max_hp >= 280, "BossGunshipRig missing or wrong HP (%d)" % (boss.max_hp if boss else -1))
	lvl.player.global_position = Vector3(106.0, 0.2, 0.0)
	lvl._update_triggers_and_beacon()
	_assert(boss.is_engaged and lvl.hud.boss_bar_panel.visible, "Boss 2 engage must show Boss Bar")
	_assert(lvl._gate_back.visible and lvl._gate_back.collision_layer == 1, "QuarryGateBack must seal on engage")

	# Weak-point bullet damage + Phase 1->2 transition + reinforcements
	var pre_hp: int = boss.hp
	boss.take_bullet_hit(44, true)
	_assert(boss.hp < pre_hp - 44, "Gunship weak point must amplify bullet hits")
	boss.take_bullet_hit(int(boss.max_hp * 0.55) + 1, true) # Drops <= 50% HP -> Phase 2 + reinforcements
	await tree.process_frame
	_assert(boss.phase == 2 and lvl._reinforcements_spawned and lvl._reinforcement_nodes.size() == 2, "Phase 2 must spawn 2 reinforcements")

	# Red missile Gun-Parry stun drops rig low for melee punish
	boss.force_red_missile_telegraph()
	_assert(boss.is_red_unblockable_active(), "Red missile must open Gun-Parry window")
	boss.apply_gun_parry(2.6)
	_assert(boss._state == &"stunned" and boss.global_position.y <= 1.6, "Gun-Parry must stun Gunship low")

	# Defeat opens QuarryGateFront and hides Boss Bar
	boss.take_melee_hit(999, 0)
	_assert(boss.is_dead and not lvl.hud.boss_bar_panel.visible, "Boss 2 defeat must hide Boss Bar")
	_assert(not lvl._gate_front.visible and lvl._gate_front.collision_layer == 0, "Boss 2 defeat must open QuarryGateFront")

	# Completing Level 10 unlocks Level 11 flag
	var sum: Dictionary = GameManager.prepare_level_complete(1, 10, "The Unfinished Giant", 290.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("level", 0)) == 10 and SaveManager.is_level_unlocked(11), "Completing L10 must unlock Level 11")

	# Retry reset check -> Boss HP=280, phase=1, zero reinforcements, Zone 1 spawn
	GameManager.set_checkpoint(GameManager.LEVEL_10_SCENE_PATH, Vector3(120.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelAswanQuarry = (load("res://scenes/levels/s1_l10_aswan_quarry.tscn") as PackedScene).instantiate() as LevelAswanQuarry
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	var rboss: BossGunshipRig = retry_lvl.enemies_root.get_node("BossGunshipRig") as BossGunshipRig
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "L10 retry must respawn at Zone 1 (X=2.0)")
	_assert(rboss.hp == rboss.max_hp and rboss.phase == 1 and not rboss.is_engaged, "L10 retry must reset Boss 2 HP/phase/engage")
	_assert(retry_lvl._reinforcement_nodes.is_empty() and retry_lvl._gate_front.visible, "L10 retry must clear reinforcements and re-seal front gate")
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
		print("ALL M4 STEP 2 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
