extends Node
## Automated verification suite for Milestone 2, Step 3 (Level 3: Viaduct Chase + Shield Enforcer).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _measure_alpha_height(img: Image, col: int, row: int) -> int:
	var min_y: int = 256
	var max_y: int = -1
	var ox: int = col * 256
	var oy: int = row * 256
	for y: int in 256:
		for x: int in 256:
			if img.get_pixel(ox + x, oy + y).a > 0.5:
				if y < min_y: min_y = y
				if y > max_y: max_y = y
	return 0 if max_y < min_y else (max_y - min_y + 1)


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

	# 1. Verify Shield 25f atlas, height (~222 px), glass slit opaque, zero vivid green leaks
	var sh_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/enemies/ironwing_shield_sheet.png"))
	_assert(sh_img != null and sh_img.get_width() == 2048 and sh_img.get_height() == 2048, "Shield sheet must be 2048x2048")
	var idle_h: int = _measure_alpha_height(sh_img, 0, 0)
	var flat_h: int = _measure_alpha_height(sh_img, 5, 4)
	_assert(idle_h >= 216 and idle_h <= 228, "Shield idle height expected ~222 px, got %d" % idle_h)
	_assert(flat_h < int(float(idle_h) * 0.50), "Shield flat death looks stretched: %d vs %d" % [flat_h, idle_h])
	var green_leaks: int = 0
	for y: int in range(0, sh_img.get_height(), 2):
		for x: int in range(0, sh_img.get_width(), 2):
			var c: Color = sh_img.get_pixel(x, y)
			if c.a > 0.5 and c.g >= 0.65 and (c.g - maxf(c.r, c.b)) >= 0.25:
				green_leaks += 1
	_assert(green_leaks == 0, "Vivid neon-green leaks in ironwing_shield_sheet.png: %d" % green_leaks)

	for tn: String in ["tex_metro_concrete.png", "tex_metro_pillar.png", "tex_metro_train.png"]:
		var tp: String = "res://assets/textures/viaduct/" + tn
		_assert(ResourceLoader.exists(tp), "Missing viaduct texture: " + tp)
		var tt: Texture2D = load(tp) as Texture2D
		_assert(tt != null and tt.get_width() == 512 and tt.get_height() == 512, "Viaduct texture not 512x512: " + tp)

	for vo_name: String in ["l3_nour_cuff_plant.wav", "l3_jashu_cuff_reply.wav", "l3_nour_train_warn.wav", "l3_shield_bark.wav", "l3_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L3 VO: " + vp)

	# 2. Level 2 -> Level 3 handoff & Title Level Select L3 button
	_assert(GameManager.LEVEL_SCENES.get(3, "") == "res://scenes/levels/s1_l03_viaduct_chase.tscn", "LEVEL_SCENES[3] not wired")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 2, "title": "Hall of Erased Faces", "time_sec": 300.0, "gold": 300, "shards": 0, "mind_lies_broken": 1, "mind_lies_total": 1, "rank": "S"})
	_assert(lc.next_btn.visible, "L2 LevelComplete must show Next Level button pointing to L3")
	lc.queue_free()
	await tree.process_frame

	# 3. Instantiate Level 3 Viaduct Chase
	var lvl: LevelViaductChase = (load("res://scenes/levels/s1_l03_viaduct_chase.tscn") as PackedScene).instantiate() as LevelViaductChase
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	var expected_l3_music: String = AudioManager.MUSIC_L3_CHASE if ResourceLoader.exists(AudioManager.MUSIC_L3_CHASE) else AudioManager.MUSIC_L1_COMBAT
	_assert(AudioManager.current_music_path == expected_l3_music, "L3 driving music must play")
	for node_name: String in ["ViaductDeckA", "WallRunV1_Wall"]:
		var mat: StandardMaterial3D = ((lvl.world_root.get_node(node_name).get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
		_assert(mat != null and mat.albedo_texture != null, node_name + " missing viaduct texture")
	var train: Node3D = lvl.world_root.get_node("MetroTrain") as Node3D
	_assert(train != null and train.position.z < -4.0, "MetroTrain must stay safely on background track")

	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L3: %d" % active_lights)

	# 4. Shield Enforcer frame counts, frontal block, flank, parry, and Gun-Parry break
	var sh: IronWingShield = lvl.enemies_root.get_node("Shield_V3_1") as IronWingShield
	var sf: SpriteFrames = (sh.get_node("AnimatedSprite3D") as AnimatedSprite3D).sprite_frames
	_assert(sf.get_frame_count(&"idle") == 4 and sf.get_frame_count(&"walk") == 6, "Shield idle/walk frame counts wrong")
	_assert(sf.get_frame_count(&"baton_attack") == 5 and sf.get_frame_count(&"shield_bash_red") == 4, "Shield attack/bash counts wrong")
	_assert(sf.get_frame_count(&"stagger") == 2 and sf.get_frame_count(&"death") == 4, "Shield stagger/death counts wrong")

	var sh_bars: EnemyBars = sh.get_node("OverheadBars") as EnemyBars
	_assert(sh_bars != null and not sh_bars.visible, "Full-HP out-of-aggro Shield bars must start hidden")

	# Place Jashu directly in FRONT of Shield (_facing = -1 -> front is left X < sh.x)
	sh._facing = -1
	lvl.player.global_position = Vector3(sh.global_position.x - 1.4, 0.2, 0.0)
	sh._sync_bars()
	_assert(sh_bars.visible, "Shield bars must show inside aggro range")
	var blocked_flags: Dictionary = {"bullet": false, "melee": false}
	sh.shield_blocked.connect(func(is_b: bool) -> void:
		if is_b:
			blocked_flags["bullet"] = true
		else:
			blocked_flags["melee"] = true
	)
	var hp0: int = sh.hp
	sh.take_bullet_hit(22, false)
	_assert(bool(blocked_flags["bullet"]) and sh.hp == hp0 and sh.posture == 5, "Frontal bullet must be blocked with +5 posture")
	sh.take_melee_hit(18, 15)
	_assert(bool(blocked_flags["melee"]) and sh.hp == hp0 - 2, "Frontal slash must be blocked with 2 chip dmg")

	# Flank BEHIND Shield (X > sh.x while _facing = -1) -> full damage!
	lvl.player.global_position = Vector3(sh.global_position.x + 1.4, 0.2, 0.0)
	var hp_pre_flank: int = sh.hp
	sh.take_melee_hit(20, 15)
	_assert(sh.hp <= hp_pre_flank - 20, "Flanking behind shield must deal full damage")

	# Gun-Parry during red-flash shield_bash_red -> instant guard-break stagger + lethal kill
	sh.force_start_attack(true)
	_assert(sh.is_red_unblockable_active(), "shield_bash_red must open red unblockable window")
	sh.apply_gun_parry(2.0)
	_assert(sh._state == &"stagger" and sh.posture == sh.max_posture, "Gun-Parry must break shield guard")
	sh.take_melee_hit(999, 0)
	_assert(sh.is_dead and sh_bars.is_hiding_or_dead(), "Staggered finisher must kill Shield and fade out bars")

	# Tutorial check: appears at X=104 when alive, clears when Shield_V3_1 dies
	lvl._tut_shield_done = false
	lvl.player.global_position = Vector3(104.0, 0.2, 0.0)
	lvl._update_tutorials()
	_assert(lvl.hud.get_active_tutorial_id() == &"", "Shield tutorial must clear once Shield_V3_1 dies")

	var sum: Dictionary = GameManager.prepare_level_complete(1, 3, "Viaduct Chase", 260.0, 340, 0, 0, 0, [])
	_assert(int(sum.get("level", 0)) == 3 and SaveManager.is_level_unlocked(4), "Completing L3 must unlock Level 4")

	lvl.queue_free()
	await tree.process_frame
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()

	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("ALL M2 STEP 3 TESTS PASSED (shield=%d/%d)" % [idle_h, flat_h])
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
