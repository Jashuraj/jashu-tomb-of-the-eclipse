extends Node
## Automated verification suite for Milestone 3, Step 3:
## Level 7 (The Angle Breaks): Weight Shift load-flip column, "count to forty-seven" whisper,
## dry torn linen clue, light budget <=4, Retry reset, L6->L7 handoff, and Level 8 unlock.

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

	# 1. Verify VO clips, LEVEL_SCENES[7], and L6 -> L7 Next Level handoff
	for vo_name: String in ["l7_jashu_brief.wav", "l7_stone_whisper.wav", "l7_jashu_linen.wav", "l7_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L7 VO: " + vp)
	_assert(GameManager.LEVEL_SCENES.get(7, "") == "res://scenes/levels/s1_l07_the_angle_breaks.tscn", "LEVEL_SCENES[7] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 6, "title": "Two Doors, One Grave", "time_sec": 240.0, "gold": 250, "shards": 1, "mind_lies_broken": 1, "mind_lies_total": 1, "rank": "S"})
	_assert(lc.next_btn.visible, "L6 LevelComplete must show Next Level button pointing to L7")
	lc.queue_free()
	await tree.process_frame

	# 2. Load Level 7 & verify spawn, light cap, stone whisper, load-flip column puzzle
	var lvl: LevelTheAngleBreaks = (load("res://scenes/levels/s1_l07_the_angle_breaks.tscn") as PackedScene).instantiate() as LevelTheAngleBreaks
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L7 must spawn at Zone 1 (X=2.0)")
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L7: %d" % active_lights)

	lvl.player.global_position = Vector3(30.0, 0.2, 0.0)
	lvl._update_zone_triggers_and_beacon()
	_assert(lvl._whisper_played and DialogueManager.current_speaker.to_upper() == "STONE WHISPER", "Stone whisper must trigger at X>=28")

	var col: StressedColumn = lvl._stressed_col
	_assert(col != null and not col.in_tension and not col.is_snapped, "StressedColumn must start under crushing load")
	col.take_bullet_hit(22, false)
	_assert(not col.is_snapped, "Crushing-load column must resist bullets before Weight Shift")

	lvl.player.global_position = Vector3(64.0, 0.2, 0.0)
	lvl.player.set_weight_shift_active(true)
	_assert(col.in_tension, "Weight Shift near cracked column must flip it to tension")
	col.take_bullet_hit(22, false)
	_assert(col.is_snapped and lvl._seal_opened and not lvl._shaft_seal_gate.visible, "One shot on tensioned column must blast open ShaftSealGate")
	lvl.player.set_weight_shift_active(false)

	# Dry torn linen clue
	lvl.inspect_dry_linen()
	_assert(lvl._linen_inspected, "Dry linen clue must mark inspected")

	# Complete Level 7 -> unlocks Level 8
	var sum: Dictionary = GameManager.prepare_level_complete(1, 7, "The Angle Breaks", 250.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("level", 0)) == 7 and SaveManager.is_level_unlocked(8), "Completing L7 must unlock Level 8")

	# Retry reset check -> Zone 1 spawn & pillar/gate reset
	GameManager.set_checkpoint(GameManager.LEVEL_7_SCENE_PATH, Vector3(116.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelTheAngleBreaks = (load("res://scenes/levels/s1_l07_the_angle_breaks.tscn") as PackedScene).instantiate() as LevelTheAngleBreaks
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "L7 retry must respawn at Zone 1 (X=2.0)")
	_assert(not retry_lvl._stressed_col.is_snapped and retry_lvl._shaft_seal_gate.visible, "L7 retry must reset cracked column and seal gate")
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
		print("ALL M3 STEP 3 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
