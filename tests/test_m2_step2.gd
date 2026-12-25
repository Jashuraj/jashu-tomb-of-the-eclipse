extends Node
## Automated verification suite for Milestone 2, Step 2 (Level 2: Hall of Erased Faces + Nour).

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
	_assert(np_tex != null and np_tex.get_width() == 128 and np_tex.get_height() == 128, "nour_portrait must be 128x128")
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

	# 2. Level 1 -> Level 2 handoff
	_assert(GameManager.LEVEL_SCENES.get(2, "") == "res://scenes/levels/s1_l02_cairo_museum.tscn", "LEVEL_SCENES[2] not wired")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 1, "title": "Rain on Pier Nine", "time_sec": 300.0, "gold": 250, "shards": 0, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "A"})
	_assert(lc.next_btn.visible, "L1 LevelComplete must show Next Level button pointing to L2")
	lc.queue_free()
	await tree.process_frame

	# 3. Instantiate Level 2 and check materials, statues, lights, NPCs, music
	var lvl: LevelCairoMuseum = (load("res://scenes/levels/s1_l02_cairo_museum.tscn") as PackedScene).instantiate() as LevelCairoMuseum
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L2_EXPLORE, "L2 explore BGM did not start")
	for node_name: String in ["GalleryFloor", "BackWallZ1", "WallRunM2_Wall", "DisplayCaseA"]:
		var mat: StandardMaterial3D = ((lvl.world_root.get_node(node_name).get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
		_assert(mat != null and mat.albedo_texture != null, node_name + " missing museum texture")
	for i: int in 3:
		_assert(lvl.world_root.has_node("ErasedStatue_%d" % i), "Missing ErasedStatue_%d" % i)

	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L2: %d" % active_lights)

	var nour: AnimatedSprite3D = lvl.world_root.get_node("Nour") as AnimatedSprite3D
	var tariq: AnimatedSprite3D = lvl.world_root.get_node("DrTariq") as AnimatedSprite3D
	_assert(nour != null and nour.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Nour sprite missing or wrong alpha_cut")
	_assert(nour.sprite_frames.get_frame_count(&"idle") == 4 and nour.sprite_frames.get_frame_count(&"talk") == 2, "Nour frame counts mismatch")
	_assert(is_equal_approx(nour.sprite_frames.get_animation_speed(&"idle"), 4.5), "Nour idle must be 4.5 FPS")
	_assert(is_equal_approx(nour.sprite_frames.get_animation_speed(&"talk"), 5.5), "Nour talk must be 5.5 FPS")
	_assert(nour.flip_h and tariq.flip_h, "Nour and Tariq must initially face Jashu")

	DialogueManager.show_line("Nour", "Line test.")
	_assert(nour.animation == &"talk" and tariq.animation == &"idle", "Only Nour should play talk")
	DialogueManager.show_line("Dr. Tariq", "Reply test.")
	_assert(tariq.animation == &"talk" and nour.animation == &"idle", "Only Tariq should play talk")
	DialogueManager.hide_line()

	# 4. Zone 2 Stone Recall prompt -> Mind Room #1 -> theme_mind_room -> Shatter Mind Lie -> Unlock VaultGate
	lvl.player.global_position = Vector3(64.0, 0.2, 0.0)
	lvl._update_tutorials_and_beacon()
	_assert(lvl.hud.get_active_tutorial_id() == &"l2_stone_recall", "L2 Stone Recall tutorial missing")
	_assert(lvl.hud.tutorial_label.text.contains("STONE RECALL"), "L2 Stone Recall prompt wording mismatch")

	var rz: StoneRecallZone = lvl.interactables_root.get_node("VaultRecallZone") as StoneRecallZone
	lvl.player.global_position = rz.global_position + Vector3(0.0, 0.2, 0.0)
	lvl.player.register_stone_recall_zone(rz)
	lvl.player.trigger_power_action()
	await tree.create_timer(0.36, true, false, true).timeout

	var mr: MindRoomOverlay = lvl._active_mind_room
	_assert(mr != null, "L2 Mind Room #1 failed to open")
	_assert(AudioManager.current_music_path == AudioManager.MUSIC_MIND_ROOM, "Mind Room did not switch to theme_mind_room.ogg")
	var pre_gold: int = lvl.player.gold
	var pre_luc: int = lvl.player.lucidity
	mr.set_step(1)
	mr.select_clue(&"clue_inside_hinges_lie")
	_assert(mr.attempt_shatter_selected(), "Mind Room #1 lie must shatter")
	_assert(lvl._secret_unlocked and lvl._vault_gate.collision_layer == 0, "VaultGate must unlock after shattering lie")
	_assert(lvl.player.gold == pre_gold + 200, "Secret relic case must grant +200 Gold")
	_assert(lvl.player.lucidity == mini(lvl.player.max_lucidity, pre_luc + 12), "Shattering lie must restore +12 Lucidity")
	_assert(GameManager.current_mind_lies_broken == 1, "mind_lies_broken must be 1")

	mr.close()
	await tree.process_frame
	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L2_EXPLORE, "Closing Mind Room must restore l2_museum_explore.ogg")

	# 5. Wing 3 sniper beacon + 2-shot kill guarantee
	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_M2_1") as IronWingRifle
	lvl.player.global_position = Vector3(rw.global_position.x - 6.0, 0.2, 0.0)
	lvl.player.facing = 1
	lvl.player._aim_snap_target = null
	lvl.player._fire_cooldown = 0.0
	lvl._update_tutorials_and_beacon()
	_assert(lvl.hud.get_active_tutorial_id() == &"l2_bg_sniper", "L2 sniper tutorial missing")
	var expected_hp: Array[int] = [48, 28, 8, 0]
	var shot_hps: Array[int] = []
	for si: int in 4:
		lvl.player._fire_cooldown = 0.0
		lvl.player.request_shoot()
		shot_hps.append(rw.hp)
		_assert(rw.hp == expected_hp[si], "Sniper HP after body shot %d mismatch (got %d, expected %d)" % [si + 1, rw.hp, expected_hp[si]])
	print("M2 SNIPER BODY SHOTS: 68 -> %s (pistol_damage_body=%d)" % [" -> ".join(shot_hps.map(func(v: int) -> String: return str(v))), lvl.player.tuning.pistol_damage_body])
	_assert(rw.is_dead, "Four body shots must kill 68-HP Wing 3 sniper")

	# 6. Level Complete stats & unlock L3
	var sum: Dictionary = GameManager.prepare_level_complete(1, 2, "Hall of Erased Faces", 280.0, 420, 0, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	_assert(int(sum.get("mind_lies_broken", 0)) == 1 and int(sum.get("mind_lies_total", 0)) == 1, "L2 mind lie stats mismatch")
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
