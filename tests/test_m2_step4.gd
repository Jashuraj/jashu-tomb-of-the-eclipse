extends Node
## Automated verification suite for Milestone 2, Step 4 (Level 4: The Auction Ship),
## Urgent Fix 1 (Retry always resets to Zone 1 start), and Urgent Fix 2 (L1-L4 backdrops).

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

	# 1. Verify Batch 6/7 Kareem portrait, ship textures, 3 OGG tracks, 5 L4 VO WAVs
	_assert(ResourceLoader.exists("res://assets/sprites/ui/kareem_portrait.png"), "Missing kareem_portrait.png")
	var kp: Texture2D = DialogueManager.get_portrait_for_speaker("Kareem")
	_assert(kp != null and kp.get_width() == 256 and kp.get_height() == 256, "Kareem portrait lookup failed")

	for tn: String in ["tex_ship_steel_deck.png", "tex_ship_hull_panel.png", "tex_auction_carpet.png"]:
		var tp: String = "res://assets/textures/auction_ship/" + tn
		_assert(ResourceLoader.exists(tp), "Missing ship texture: " + tp)
		var tt: Texture2D = load(tp) as Texture2D
		_assert(tt != null and tt.get_width() == 512 and tt.get_height() == 512, "Ship texture not 512x512: " + tp)

	for mp: String in [AudioManager.MUSIC_L3_CHASE, AudioManager.MUSIC_L4_EXPLORE, AudioManager.MUSIC_L4_COMBAT]:
		_assert(ResourceLoader.exists(mp) and (load(mp) is AudioStreamOggVorbis), "Missing/invalid OGG: " + mp)

	for vo_name: String in ["l4_jashu_brief.wav", "l4_nour_brief.wav", "l4_kareem_pa.wav", "l4_jashu_shard.wav", "l4_nour_exit.wav"]:
		var vp: String = "res://assets/audio/vo/" + vo_name
		_assert(ResourceLoader.exists(vp) and (load(vp) is AudioStreamWAV), "Missing/invalid L4 VO: " + vp)

	# 2. Urgent Fix 1: Retry/Restart ALWAYS clears state & spawns strictly at Zone 1 SpawnPoint
	GameManager.set_checkpoint(GameManager.LEVEL_1_SCENE_PATH, Vector3(82.0, 1.2, 0.0))
	GameManager.current_zone_index = 3
	GameManager.defeated_enemy_ids.append("Smuggler_Z3_1")
	GameManager.triggered_flags["tut1"] = true
	var l1_retry: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l1_retry)
	await tree.physics_frame
	_assert(absf(l1_retry.player.global_position.x - 2.0) <= 0.2, "Retry MUST spawn at Zone 1 start (X=2.0), got %.2f" % l1_retry.player.global_position.x)
	_assert(not GameManager.has_active_checkpoint and GameManager.defeated_enemy_ids.is_empty(), "clear_level_run_state failed to reset flags")
	_assert(l1_retry.player.hp == 100 and l1_retry.player.lucidity == 100 and l1_retry.player.ammo_mag == 8, "Retry must restore full HP, Lucidity, and Ammo")

	# 3. Urgent Fix 2: Level 1-3 painted parallax BackdropPlanes (zero box silhouettes behind panoramas)
	var l1_bg: BackdropLayer = l1_retry.get_node_or_null("BackdropLayer") as BackdropLayer
	_assert(l1_bg != null and l1_bg.has_node("BackdropPlane") and l1_bg._has_panorama and not l1_bg.has_node("HarborSkyline") and l1_bg.has_node("HarborWaterPlane"), "L1 missing painted harbor backdrop")
	l1_retry.queue_free()
	await tree.process_frame

	var l2_path: String = D08Guard.SAFE_REBOOT_L02_SCENE
	_assert(D08Guard.assert_safe_path(l2_path), "D08 blocked path in M2 Step 4: " + l2_path)
	var l2_bg_chk: Node = (load(l2_path) as PackedScene).instantiate()
	tree.root.add_child(l2_bg_chk)
	await tree.process_frame
	var l2_bg: BackdropLayer = l2_bg_chk.get_node_or_null("BackdropLayer") as BackdropLayer
	_assert(l2_bg != null and l2_bg.has_node("BackdropPlane") and l2_bg._has_panorama and not l2_bg.has_node("MuseumArches"), "L2 missing painted museum backdrop")
	l2_bg_chk.queue_free()
	await tree.process_frame

	var l3_bg_chk: Node = (load("res://scenes/levels/s1_l03_viaduct_chase.tscn") as PackedScene).instantiate()
	tree.root.add_child(l3_bg_chk)
	await tree.process_frame
	var l3_bg: BackdropLayer = l3_bg_chk.get_node_or_null("BackdropLayer") as BackdropLayer
	_assert(l3_bg != null and l3_bg.has_node("BackdropPlane") and l3_bg._has_panorama and not l3_bg.has_node("CairoSkyline"), "L3 missing painted viaduct backdrop")
	l3_bg_chk.queue_free()
	await tree.process_frame

	# 4. Level 3 -> Level 4 handoff
	_assert(GameManager.LEVEL_SCENES.get(4, "") == "res://scenes/levels/s1_l04_auction_ship.tscn", "LEVEL_SCENES[4] not wired")
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	lc.apply_summary({"season": 1, "level": 3, "title": "Viaduct Chase", "time_sec": 240.0, "gold": 250, "shards": 0, "mind_lies_broken": 0, "mind_lies_total": 0, "rank": "A"})
	_assert(lc.next_btn.visible, "L3 LevelComplete must show Next Level button pointing to L4")
	lc.queue_free()
	await tree.process_frame

	# 5. Level 4 The Auction Ship checks
	var lvl: LevelAuctionShip = (load("res://scenes/levels/s1_l04_auction_ship.tscn") as PackedScene).instantiate() as LevelAuctionShip
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame

	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L4_EXPLORE, "L4 explore BGM must play")
	_assert(lvl.has_node("BackdropLayer/BackdropPlane") and (lvl.get_node("BackdropLayer") as BackdropLayer)._has_panorama and lvl.has_node("BackdropLayer/HarborWaterPlane"), "L4 missing painted Nile backdrop layers")
	for node_name: String in ["BoardingDeck", "HullBackZ1", "AuctionCarpetFloor"]:
		var mat: StandardMaterial3D = ((lvl.world_root.get_node(node_name).get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
		_assert(mat != null and mat.albedo_texture != null, node_name + " missing ship texture")

	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L4: %d" % active_lights)

	# Kareem intercom PA cameo
	lvl.player.global_position = Vector3(112.0, 0.2, 0.0)
	lvl._update_zone_triggers_and_beacon()
	_assert(lvl._kareem_pa_played and DialogueManager.current_speaker == "Kareem", "Kareem intercom PA did not trigger")

	# VaultCaptain Shield + Sniper combat
	var cap: IronWingShield = lvl.enemies_root.get_node("VaultCaptain") as IronWingShield
	_assert(cap != null and cap.max_hp == 90, "VaultCaptain missing or wrong HP")
	cap.force_start_attack(true)
	cap.apply_gun_parry(2.0)
	cap.take_melee_hit(999, 0)
	_assert(cap.is_dead, "VaultCaptain must die from staggered finisher")

	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_L4_1") as IronWingRifle
	lvl.player.global_position = Vector3(rw.global_position.x - 6.0, 0.2, 0.0)
	lvl.player.facing = 1
	lvl.player._aim_snap_target = null
	lvl.player._fire_cooldown = 0.0
	for _si: int in 4:
		lvl.player._fire_cooldown = 0.0
		lvl.player.request_shoot()
	_assert(rw.is_dead, "Four body shots must kill 68-HP L4 sniper")

	# Heart Scarab Shard #1 pickup (1/4) & idempotency + clay curse clue
	lvl.collect_shard_1()
	_assert(lvl.player.shards == 1 and lvl.hud.shards_label.text == "SHARDS: 1/4", "Shard #1 must update HUD to 1/4")
	lvl.collect_shard_1()
	_assert(lvl.player.shards == 1, "Shard #1 must be idempotent")

	lvl.inspect_clay_clue()
	_assert(lvl._clay_clue_inspected, "Clay curse clue must mark inspected")

	var sum: Dictionary = GameManager.prepare_level_complete(1, 4, "The Auction Ship", 300.0, lvl.player.gold, lvl.player.shards, 0, 0, [])
	_assert(int(sum.get("shards", 0)) == 1 and SaveManager.is_level_unlocked(5), "Completing L4 must save shard and unlock Level 5")

	lvl.queue_free()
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
		print("ALL M2 STEP 4 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
