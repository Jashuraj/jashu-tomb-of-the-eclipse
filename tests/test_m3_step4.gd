extends Node
## Automated verification suite for Milestone 3, Step 4:
## Level 8 (Red Dust Workbench): Cold-Weld crafting unlock, Air-Dart + Sky-Iron Bayonet fusion,
## camp supplies, Khaled & Nour speaker sync ("stiff fingers" Plant), Retry reset, and Level 9 unlock.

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

	# 1. Verify VO clips, LEVEL_SCENES[8], and L7 -> L8 Next Level handoff
	for vo_name: String in ["l8_nour_camp.wav", "l8_khaled_tea.wav", "l8_jashu_iron.wav", "l8_khaled_refuse.wav", "l8_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L8 VO: " + vp)
	_assert(GameManager.LEVEL_SCENES.get(8, "") == "res://scenes/levels/s1_l08_red_dust_workbench.tscn", "LEVEL_SCENES[8] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 7, "title": "The Angle Breaks", "time_sec": 240.0, "gold": 250, "shards": 1, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "S"})
	_assert(lc.next_btn.visible, "L7 LevelComplete must show Next Level button pointing to L8")
	lc.queue_free()
	await tree.process_frame

	# 2. Load Level 8 & verify spawn, light cap, camp gold, speaker sync
	var lvl: LevelRedDustWorkbench = (load("res://scenes/levels/s1_l08_red_dust_workbench.tscn") as PackedScene).instantiate() as LevelRedDustWorkbench
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L8 must spawn at Zone 1 (X=2.0)")
	_assert(lvl.player.gold == 280, "L8 camp salvage gold must start at 280 (got %d)" % lvl.player.gold)
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L8: %d" % active_lights)

	DialogueManager.show_line("Old Khaled", "Stiff fingers cannot touch old metal.")
	_assert(lvl._khaled_sprite.animation == &"talk" and lvl._nour_sprite.animation == &"idle", "Only Khaled should play talk")
	DialogueManager.show_line("Nour", "Test the bench.")
	_assert(lvl._nour_sprite.animation == &"talk" and lvl._khaled_sprite.animation == &"idle", "Only Nour should play talk")
	DialogueManager.hide_line()

	# 3. Cold-Weld Workbench crafting (Air-Dart Core + Sky-Iron Bayonet) + idempotency
	lvl.open_workbench()
	await tree.process_frame
	_assert(lvl._workbench_overlay != null, "ColdWeldWorkbench failed to open")
	_assert(CraftingDB.weld_part(&"air_dart_core", lvl.player), "Must weld Air-Dart Core (100g)")
	_assert(CraftingDB.weld_part(&"sky_iron_bayonet", lvl.player), "Must weld Sky-Iron Bayonet (150g)")
	_assert(not CraftingDB.weld_part(&"air_dart_core", lvl.player), "Already welded part must be idempotent")
	_assert(lvl.player.gold == 30, "Gold after welding both must be 30 (got %d)" % lvl.player.gold)
	_assert(CraftingDB.get_weapon_display_name() == "AIR-DART + SKY-IRON BAYONET", "Hybrid weapon name mismatch: " + CraftingDB.get_weapon_display_name())
	# Camp supply check (30g < 50g ammo cost)
	_assert(not CraftingDB.buy_camp_supply(&"ammo", lvl.player), "Cannot buy ammo with 30g")
	lvl.player.add_gold(50)
	var pre_res: int = lvl.player.ammo_reserve
	_assert(CraftingDB.buy_camp_supply(&"ammo", lvl.player) and lvl.player.ammo_reserve == pre_res, "Ammo clamps at max reserve after purchase")
	lvl._workbench_overlay.close()
	await tree.process_frame

	# 4. Complete Level 8 -> unlocks Level 9
	var sum: Dictionary = GameManager.prepare_level_complete(1, 8, "Red Dust Workbench", 180.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("level", 0)) == 8 and SaveManager.is_level_unlocked(9), "Completing L8 must unlock Level 9")

	# 5. Retry reset -> Zone 1 spawn & fresh camp state
	GameManager.set_checkpoint(GameManager.LEVEL_8_SCENE_PATH, Vector3(60.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelRedDustWorkbench = (load("res://scenes/levels/s1_l08_red_dust_workbench.tscn") as PackedScene).instantiate() as LevelRedDustWorkbench
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "L8 retry must respawn at Zone 1 (X=2.0)")
	_assert(CraftingDB.cold_welded_bonds.is_empty() and retry_lvl.player.gold == 280, "L8 retry must reset cold-weld state & salvage gold")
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
		print("ALL M3 STEP 4 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
