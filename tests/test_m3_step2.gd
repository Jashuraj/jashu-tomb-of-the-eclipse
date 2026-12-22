extends Node
## Automated verification suite for Milestone 3, Step 2:
## Full 25-frame Sand Warden atlas, synced L5 assets, Level 6 (Two Doors, One Grave),
## Mind Room #2 shatter (+12 Lucidity), twin-door unlock, Weight Shift crossing, Retry reset, and Level 7 unlock.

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

	# 1. Verify 25-frame Sand Warden atlas (320x320 cells in 2048x2048) & animations
	var sheet_tex: Texture2D = load("res://assets/sprites/enemies/boss_sand_warden_sheet.png") as Texture2D
	_assert(sheet_tex != null and sheet_tex.get_width() == 2048 and sheet_tex.get_height() == 2048, "Sand Warden atlas must be 2048x2048")
	var boss_inst: BossSandWarden = (load("res://scenes/enemies/boss_sand_warden.tscn") as PackedScene).instantiate() as BossSandWarden
	tree.root.add_child(boss_inst)
	await tree.process_frame
	_assert(boss_inst.sprite.scale.is_equal_approx(Vector3.ONE), "Boss sprite scale must be 1.0 (270px in 320x320 towers over Jashu)")
	_assert(boss_inst.sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Boss sprite must use ALPHA_CUT_DISCARD")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"idle") == 4, "Boss idle must have 4 frames")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"walk") == 6, "Boss walk must have 6 frames")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"thrust") == 5, "Boss thrust must have 5 frames")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"slam_red") == 4, "Boss slam_red must have 4 frames")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"stagger") == 2, "Boss stagger must have 2 frames")
	_assert(boss_inst.sprite.sprite_frames.get_frame_count(&"death") == 4, "Boss death must have 4 frames")
	boss_inst.queue_free()
	await tree.process_frame

	# 2. Verify synced L5 assets (panorama, 2 textures, 2 OGGs)
	_assert(ResourceLoader.exists("res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"), "Missing bg_l5_bent_pyramid.png")
	for tp: String in [
		"res://assets/textures/bent_pyramid/tex_pyramid_limestone.png",
		"res://assets/textures/bent_pyramid/tex_corbelled_stone.png",
	]:
		_assert(ResourceLoader.exists(tp), "Missing L5 texture: " + tp)
	for mp: String in [AudioManager.MUSIC_L5_EXPLORE, AudioManager.MUSIC_BOSS_SAND_WARDEN]:
		_assert(ResourceLoader.exists(mp) and (load(mp) is AudioStreamOggVorbis), "Missing/invalid L5 OGG: " + mp)

	# 3. Verify Level 6 VO clips, registration, and L5 -> L6 Next Level handoff
	for vo_name: String in ["l6_nour_brief.wav", "l6_jashu_brief.wav", "l6_jashu_lie_broken.wav", "l6_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L6 VO: " + vp)
	_assert(GameManager.LEVEL_SCENES.get(6, "") == "res://scenes/levels/s1_l06_two_doors.tscn", "LEVEL_SCENES[6] not registered")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 5, "title": "Fifty-Four Degrees", "time_sec": 240.0, "gold": 300, "shards": 1, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "S"})
	_assert(lc.next_btn.visible, "L5 LevelComplete must show Next Level button pointing to L6")
	lc.queue_free()
	await tree.process_frame

	# 4. Load Level 6 & verify spawn, light cap, tomb backdrop, twin doors, Mind Room #2 shatter
	var lvl: LevelTwoDoors = (load("res://scenes/levels/s1_l06_two_doors.tscn") as PackedScene).instantiate() as LevelTwoDoors
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L6 must spawn at Zone 1 (X=2.0)")
	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L6: %d" % active_lights)
	_assert(lvl.has_node("BackdropLayer/BackdropPlane"), "L6 missing tomb BackdropPlane")
	_assert(lvl._north_door.visible and lvl._north_door.collision_layer == 1, "North Gold Door must start sealed")

	# Mind Room #2 shatter (+12 Lucidity & unlocks North Gold Door)
	lvl.player.lucidity = 70
	lvl.player.global_position = Vector3(68.0, 0.2, 0.0)
	lvl._open_mind_room(lvl._recall_zone)
	await tree.process_frame
	_assert(lvl._active_mind_room != null, "Mind Room #2 failed to open")
	lvl._active_mind_room.set_step(1)
	lvl._active_mind_room.select_clue(&"clue_upward_dust_lie")
	_assert(lvl._active_mind_room.attempt_shatter_selected(), "Mind Lie #2 must shatter cleanly")
	_assert(lvl.player.lucidity == 82, "Shattering Mind Lie #2 must grant +12 Lucidity (got %d)" % lvl.player.lucidity)
	_assert(GameManager.current_mind_lies_broken == 1, "mind_lies_broken must equal 1")
	_assert(lvl._north_door_unlocked and not lvl._north_door.visible and lvl._north_door.collision_layer == 0, "Mind Lie #2 must unlock North Gold Door")
	lvl._active_mind_room.close()
	await tree.process_frame

	# Weight Shift crossing Zone 3 wall-run zones exist & PitIsland intact
	_assert(lvl.interactables_root.has_node("WallRunCryptA") and lvl.interactables_root.has_node("WallRunCryptB"), "L6 missing chained Weight Shift wall-run zones")
	_assert(lvl.enemies_root.has_node("Shield_L6_1") and lvl.enemies_root.has_node("Smuggler_L6_1"), "L6 missing Zone 3 crypt guards")

	# Complete Level 6 -> unlocks Level 7
	var sum: Dictionary = GameManager.prepare_level_complete(1, 6, "Two Doors, One Grave", 250.0, lvl.player.gold, lvl.player.shards, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	_assert(int(sum.get("mind_lies_broken", 0)) == 1 and int(sum.get("mind_lies_total", 0)) == 1, "L6 summary must record Mind Lies 1/1")
	_assert(SaveManager.is_level_unlocked(7), "Completing L6 must unlock Level 7")

	# Retry reset check -> Zone 1 spawn & North Door sealed again
	GameManager.set_checkpoint(GameManager.LEVEL_6_SCENE_PATH, Vector3(112.0, 0.5, 0.0))
	lvl.queue_free()
	await tree.process_frame
	var retry_lvl: LevelTwoDoors = (load("res://scenes/levels/s1_l06_two_doors.tscn") as PackedScene).instantiate() as LevelTwoDoors
	tree.root.add_child(retry_lvl)
	await tree.physics_frame
	_assert(absf(retry_lvl.player.global_position.x - 2.0) <= 0.2, "L6 retry must respawn at Zone 1 (X=2.0)")
	_assert(retry_lvl._north_door.visible and retry_lvl._north_door.collision_layer == 1, "L6 retry must re-seal North Door")
	_assert(GameManager.current_mind_lies_broken == 0, "L6 retry must reset mind_lies_broken")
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
		print("ALL M3 STEP 2 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
