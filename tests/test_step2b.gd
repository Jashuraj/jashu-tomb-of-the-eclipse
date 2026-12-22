extends Node
## Automated contract tests for Milestone 1, Step 2B (Enemies, Level 1 Pier Nine, Spoiler Scan).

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
		elif name.ends_with(".gd") or name.ends_with(".tscn"):
			var f: FileAccess = FileAccess.open(full, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text().to_lower()
				f.close()
				_assert(not txt.contains("substitute"), "SPOILER WORD found in: " + full)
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

	# 1. Spoiler-free scan across ui/ and scenes/
	_scan_dir_for_spoiler("res://ui")
	_scan_dir_for_spoiler("res://scenes")

	# 2. Verify Uploads/.gdignore exists
	_assert(FileAccess.file_exists("res://Uploads/.gdignore"), "Uploads/.gdignore must exist")

	# 3. Verify SmugglerMelee invariants (ALPHA_CUT_DISCARD, deflect, Red-Flash Gun Parry)
	var sm_scene: PackedScene = load("res://scenes/enemies/smuggler_melee.tscn")
	var sm: SmugglerMelee = sm_scene.instantiate() as SmugglerMelee
	tree.root.add_child(sm)
	await tree.process_frame
	var sm_sp: AnimatedSprite3D = sm.get_node("AnimatedSprite3D")
	_assert(sm_sp.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Smuggler must use ALPHA_CUT_DISCARD")
	_assert(sm_sp.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "Smuggler must cast shadow")
	_assert(is_equal_approx(sm_sp.pixel_size, 0.008), "Smuggler pixel_size must be 0.008")
	sm.force_start_attack(false)
	_assert(sm.try_sword_deflect(), "Smuggler non-red attack must be deflectable")
	sm.force_start_attack(true)
	_assert(sm.is_red_unblockable_active(), "Smuggler red attack must open Gun Parry window")
	sm.apply_gun_parry(1.8)
	_assert(not sm.is_red_unblockable_active(), "Gun Parry must cancel Red Unblockable window")
	sm.queue_free()
	await tree.process_frame

	# 4. Verify IronWingRifle invariants (Layer 2, ALPHA_CUT_DISCARD, 0.6 s laser telegraph)
	var rw_scene: PackedScene = load("res://scenes/enemies/ironwing_rifle.tscn")
	var rw: IronWingRifle = rw_scene.instantiate() as IronWingRifle
	tree.root.add_child(rw)
	await tree.process_frame
	var rw_sp: AnimatedSprite3D = rw.get_node("AnimatedSprite3D")
	_assert(rw.collision_layer == 8, "IronWingRifle must sit on Layer 2 collision mask 8")
	_assert(rw_sp.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "IronWingRifle must use ALPHA_CUT_DISCARD")
	_assert(is_equal_approx(rw.get_lock_duration(), 1.05), "IronWingRifle laser lock must be 1.05 s (0.75 amber + 0.30 crimson)")
	rw.take_bullet_hit(26, true)
	_assert(not rw.is_dead, "IronWingRifle (68 HP) must survive a single 26 dmg headshot")
	rw.take_bullet_hit(42, false)
	_assert(rw.is_dead, "IronWingRifle should die once HP reaches 0")
	rw.queue_free()
	await tree.process_frame

	# 5. Load full Level 1 Pier Nine and verify Zones 1-5 invariants
	var l1_scene: PackedScene = load("res://scenes/levels/s1_l01_pier_nine.tscn")
	_assert(l1_scene != null, "s1_l01_pier_nine.tscn failed to load")
	var l1: LevelPierNine = l1_scene.instantiate() as LevelPierNine
	tree.root.add_child(l1)
	await tree.process_frame
	await tree.physics_frame

	var visible_omnis: int = 0
	for child: Node in l1.get_children():
		if child is OmniLight3D and (child as OmniLight3D).visible:
			visible_omnis += 1
	_assert(visible_omnis <= 3, "Level 1 must keep <=3 active OmniLights (+1 Dir <=4 total), got %d" % visible_omnis)

	# Hidden locker loot (+150 Gold)
	var locker: LootChest = l1.get_node("Interactables/HiddenRoofLocker")
	locker.collect(l1.player)
	_assert(l1.player.gold == 150, "Hidden roof locker must grant 150 Gold, got %d" % l1.player.gold)

	# Zone 4 flashback: Sky-Iron Dagger unlock + Lucidity 100 -> 78 + clues -> alarm
	l1.trigger_barge_flashback()
	_assert(l1.player.has_sky_iron_dagger, "Flashback must unlock Sky-Iron Dagger")
	_assert(l1.player.lucidity == 78, "Flashback must drop Lucidity 100 -> 78, got %d" % l1.player.lucidity)
	_assert(l1._clue_nodes.size() == 2, "Flashback must spawn 2 clue points")
	l1.inspect_clue(l1._clue_nodes[0], "seal")
	l1.inspect_clue(l1._clue_nodes[1], "shard")
	_assert(l1._alarm_active, "Inspecting both clues must trigger Zone 5 harbor alarm")

	# Level Complete transition & L2 unlock
	l1.player.add_gold(200)
	var summary: Dictionary = GameManager.prepare_level_complete(1, 1, "Rain on Pier Nine", 240.0, l1.player.gold, l1.player.shards, 0, 0)
	_assert(str(summary.get("rank", "")) == "S", "Expected Rank S for 350 Gold / 240 s")
	_assert(SaveManager.is_level_unlocked(2), "Completing Level 1 must unlock Level 2")

	# Respawn check: 100 HP / 70 Lucidity
	l1.player.respawn_at(Vector3(82.0, 1.0, 0.0), 100, 70)
	_assert(l1.player.hp == 100 and l1.player.lucidity == 70, "Checkpoint respawn must restore 100 HP / 70 Lucidity")

	l1.queue_free()
	await tree.process_frame

	# Clean up save changes
	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data
	Engine.time_scale = 1.0
	tree.paused = false

	if _failures.is_empty():
		print("ALL STEP 2B TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
