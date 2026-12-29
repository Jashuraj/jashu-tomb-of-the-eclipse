extends Node
## Automated verification suite for Milestone 2, Step 2 (Level 2: Hall of Erased Faces + Nour).

const D08Guard := preload("res://tests/_d08_guard.gd")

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

	for folder: String in ["res://ui", "res://scenes", "res://systems"]:
		_scan_dir_for_spoiler(folder)

	# 1. Verify Batch 5 Nour portrait, 6f sprite sheet, 4 museum textures, 3 OGG tracks, 7 VO WAVs
	_assert(ResourceLoader.exists("res://assets/sprites/ui/nour_portrait.png"), "Missing nour_portrait.png")
	var np_tex: Texture2D = load("res://assets/sprites/ui/nour_portrait.png") as Texture2D
	_assert(np_tex != null and np_tex.get_width() == 256 and np_tex.get_height() == 256, "nour_portrait must be 256x256")
	var nour_dlg_tex: Texture2D = DialogueManager.get_portrait_for_speaker("Nour")
	_assert(nour_dlg_tex != null and nour_dlg_tex.resource_path.ends_with("nour_portrait.png"), "DialogueManager Nour portrait lookup failed")

	var n_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/npcs/nour_sheet.png"))
	_assert(n_img != null and n_img.get_width() == 2048 and n_img.get_height() == 256, "nour_sheet must be 2048x256")
	var green_leaks: int = 0
	for y: int in range(0, n_img.get_height(), 2):
		for x: int in range(0, n_img.get_width(), 2):
			var c: Color = n_img.get_pixel(x, y)
			if c.a > 0.5 and c.g >= 0.55 and (c.g - maxf(c.r, c.b)) >= 0.18:
				green_leaks += 1
	_assert(green_leaks == 0, "Neon-green leaks in nour_sheet.png: %d" % green_leaks)

	for tn: String in ["tex_museum_marble.png", "tex_museum_wall.png", "tex_museum_pillar.png", "tex_museum_wood_case.png"]:
		var tp: String = "res://assets/textures/cairo_museum/" + tn
		_assert(ResourceLoader.exists(tp), "Missing museum texture: " + tp)
		var tt: Texture2D = load(tp) as Texture2D
		_assert(tt != null and tt.get_width() == 512 and tt.get_height() == 512, "Museum texture not 512x512: " + tp)

	for mp: String in [AudioManager.MUSIC_MIND_ROOM, AudioManager.MUSIC_L2_EXPLORE, AudioManager.MUSIC_L2_COMBAT]:
		_assert(ResourceLoader.exists(mp) and (load(mp) is AudioStreamOggVorbis), "Missing/invalid OGG: " + mp)

	for vo_name: String in ["l2_tariq_brief.wav", "l2_nour_intro.wav", "l2_jashu_statues.wav", "l2_nour_scan.wav", "l2_jashu_recall.wav", "l2_mind_reveal.wav", "l2_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid VO WAV: " + vp)

	# 2. Level 1 -> Level 2 handoff (inert string metadata check on legacy map; reboot scene instantiated below per D08)
	_assert(GameManager.LEVEL_SCENES.get(2, "") == "res://scenes/levels/s1_l02_cairo_museum.tscn", "LEVEL_SCENES[2] metadata not wired")
	_assert(GameManager.REBOOT_LEVEL_SCENES.get(2, "") == D08Guard.SAFE_REBOOT_L02_SCENE, "REBOOT_LEVEL_SCENES[2] not wired")
	_assert(D08Guard.assert_safe_path(D08Guard.SAFE_REBOOT_L02_SCENE), "D08 guard rejected reboot L02")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 1, "title": "Rain on Pier Nine", "time_sec": 300.0, "gold": 250, "shards": 0, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "A"})
	_assert(lc.next_btn.visible, "L1 LevelComplete must show Next Level button pointing to L2")
	lc.queue_free()
	await tree.process_frame

	# 3. Instantiate active Reboot Level 02 (Hall of Erased Faces) and check materials, statues, lights, Nour, mechanics, music
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.save_game(SaveManager.current_data)
	CheckpointManager.clear_runtime_cache()
	var lvl: S1RebootL02HallOfErasedFaces = (load(D08Guard.SAFE_REBOOT_L02_SCENE) as PackedScene).instantiate() as S1RebootL02HallOfErasedFaces
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	if lvl._comic_active:
		lvl.skip_active_comic()
		await tree.physics_frame
		await tree.physics_frame

	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L2_EXPLORE, "L2 explore BGM did not start")
	for node_name: String in ["StorageFloor", "GalleryFloorA", "GalleryWallRun", "Crate09Pallet"]:
		var n_obj: Node = lvl.world_root.get_node_or_null(node_name)
		var mat: StandardMaterial3D = null
		if n_obj != null:
			for ch: Node in n_obj.get_children():
				if ch is MeshInstance3D:
					mat = (ch as MeshInstance3D).material_override as StandardMaterial3D
					break
		_assert(mat != null and mat.albedo_texture != null, node_name + " missing museum texture")
	for i: int in [1, 2]:
		_assert(lvl.world_root.has_node("ErasedStatue_%d" % i), "Missing ErasedStatue_%d" % i)

	var active_omni: int = 0
	var active_dir: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			if l is OmniLight3D:
				active_omni += 1
			elif l is DirectionalLight3D:
				active_dir += 1
	_assert(active_omni <= 4, "Exceeded 4 active OmniLight3D in L2: %d" % active_omni)
	_assert(active_dir <= 1, "Exceeded 1 active DirectionalLight3D in L2: %d" % active_dir)

	var nour: AnimatedSprite3D = lvl._nour_storage
	_assert(nour != null and nour.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Nour sprite missing or wrong alpha_cut")
	if nour != null and nour.sprite_frames != null:
		_assert(nour.sprite_frames.get_frame_count(&"nour_idle") == 4 and nour.sprite_frames.get_frame_count(&"nour_talk") == 2, "Nour frame counts mismatch")
		_assert(is_equal_approx(nour.sprite_frames.get_animation_speed(&"nour_idle"), 4.0), "Nour idle speed mismatch")
		_assert(is_equal_approx(nour.sprite_frames.get_animation_speed(&"nour_talk"), 4.0), "Nour talk speed mismatch")

	# 4. Lift, Royal Relief Stone Recall unlock, 3-symbol puzzle gate, and Keeper Flame checkpoint (reboot L02 equivalents)
	lvl.move_obstructing_frame()
	lvl._lift_lever.pull()
	await tree.physics_frame
	_assert(lvl.lift_powered and lvl._archive_service_gate.collision_layer == 0, "L2 reboot lift lever failed to unlock ArchiveServiceGate")

	lvl.player.global_position = Vector3(90.5, 0.2, 0.0)
	await tree.physics_frame
	lvl.trigger_active_interaction()
	await tree.physics_frame
	_assert(lvl.stone_recall_unlocked, "L2 reboot Stone Recall did not unlock at Royal Relief")
	if lvl._comic_active:
		lvl.skip_active_comic()
		await tree.physics_frame

	_assert(lvl._sealed_puzzle_wall.collision_layer == 1, "Sealed puzzle wall must start closed")
	_assert(lvl.submit_symbol_control("crown") and lvl.submit_symbol_control("chisel") and lvl.submit_symbol_control("empty_face"), "L2 reboot 3-symbol puzzle failed")
	_assert(lvl._puzzle_kit.is_solved and lvl._sealed_puzzle_wall.collision_layer == 0, "L2 reboot puzzle did not open sealed wall")

	var cp_statue: KeeperFlameStatue = lvl._keeper_statue
	_assert(cp_statue != null and not cp_statue.is_lit, "Keeper Flame must start unlit")
	lvl.player.global_position = Vector3(114.5, 0.2, 0.0)
	await tree.physics_frame
	var chest_tgt: Node = cp_statue.find_child("ChestIgnitionTarget", true, false)
	if chest_tgt != null:
		chest_tgt.call(&"take_bullet_hit", 20, false)
	_assert(cp_statue.is_lit, "Keeper Flame chest shot failed to ignite")

	# 5. Human intruder encounter (3 intruders, zero mummies) opens return door
	lvl.player.global_position = Vector3(193.0, 0.2, 0.0)
	await tree.physics_frame
	await tree.physics_frame
	var intruder_nodes: Array[Node] = lvl.enemies_root.get_children()
	_assert(intruder_nodes.size() == 3, "Expected 3 human intruders in reboot L02 (got %d)" % intruder_nodes.size())
	for en: Node in intruder_nodes:
		var nm: String = en.name.to_lower()
		_assert(not nm.contains("mummy") and not nm.contains("husk") and not nm.contains("khopesh"), "Supernatural enemy found in L02: %s" % en.name)
		en.call(&"take_melee_hit", 500, 0)
	await tree.physics_frame
	await tree.physics_frame
	_assert(lvl.encounter_cleared and lvl._intruder_return_door.collision_layer == 0, "Defeating intruders did not open return door")

	# 6. Level Complete stats & unlock L3
	var sum: Dictionary = GameManager.prepare_level_complete(1, 2, "Hall of Erased Faces", 280.0, 420, 0, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	_assert(int(sum.get("mind_lies_total", 0)) == 1, "L2 mind lie stats mismatch")
	_assert(SaveManager.is_level_unlocked(3), "Completing L2 must unlock Level 3")

	lvl.queue_free()
	await tree.process_frame
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	GameManager.reset_level_mind_lies()

	# Restore user save cleanly
	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("ALL M2 STEP 2 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
