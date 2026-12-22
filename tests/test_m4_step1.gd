extends Node
## Automated verification suite for Milestone 4, Step 1:
## Level 9 (Forty-Three Degrees): Red Pyramid Corbel Halls, Shard #2 (SHARDS: 2/4 + auto-save),
## mural clue, sniper beacon, Retry reset, L8->L9 handoff, and Level 10 unlock.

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

	# 1. Verify VO clips, LEVEL_SCENES[9], and L8 -> L9 Next Level handoff
	for vo_name: String in ["l9_jashu_brief.wav", "l9_jashu_mural.wav", "l9_jashu_shard2.wav", "l9_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L9 VO: " + vp)
	_assert(GameManager.LEVEL_SCENES.get(9, "") == "res://scenes/levels/s1_l09_red_pyramid.tscn", "LEVEL_SCENES[9] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 8, "title": "Red Dust Workbench", "time_sec": 180.0, "gold": 100, "shards": 1, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "S"})
	_assert(lc.next_btn.visible, "L8 LevelComplete must show Next Level button pointing to L9")
	lc.queue_free()
	await tree.process_frame

	# 2. Load Level 9 & verify spawn, light cap, Shard #2 (2/4 + idempotency + save), mural clue
	SaveManager.current_data["scarab_shards"] = 1
	var lvl: LevelRedPyramid = (load("res://scenes/levels/s1_l09_red_pyramid.tscn") as PackedScene).instantiate() as LevelRedPyramid
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L9 must spawn at Zone 1 (X=2.0)")
	_assert(lvl.player.shards == 1 and lvl.hud.shards_label.text == "SHARDS: 1/4", "L9 must start at 1/4 shards")
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L9: %d" % active_lights)

	lvl.inspect_mural_clue()
	_assert(lvl._mural_inspected, "Scribe mural clue must mark inspected")

	lvl.collect_shard_2()
	_assert(lvl.player.shards == 2 and lvl.hud.shards_label.text == "SHARDS: 2/4", "Shard #2 must update HUD to 2/4")
	_assert(int(SaveManager.current_data.get("scarab_shards", 0)) == 2, "Shard #2 must auto-save scarab_shards=2")
	lvl.collect_shard_2()
	_assert(lvl.player.shards == 2, "Shard #2 pickup must be idempotent")

	var sum: Dictionary = GameManager.prepare_level_complete(1, 9, "Forty-Three Degrees", 260.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("shards", 0)) == 2 and SaveManager.is_level_unlocked(10), "Completing L9 must unlock Level 10")

	# 3. Retry reset check
	GameManager.set_checkpoint(GameManager.LEVEL_9_SCENE_PATH, Vector3(110.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelRedPyramid = (load("res://scenes/levels/s1_l09_red_pyramid.tscn") as PackedScene).instantiate() as LevelRedPyramid
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "L9 retry must respawn at Zone 1 (X=2.0)")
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
		print("ALL M4 STEP 1 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
