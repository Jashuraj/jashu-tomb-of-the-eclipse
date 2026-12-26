extends Node
## Automated verification suite for AAA Overhaul Pass 1:
## Unified Studio UI Theme, TransitionManager, Cinematic Title Screen,
## Chapter Select Overlay, and Jashu 60 FPS Animation & Movement Feel.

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
	var nm: String = dir.get_next()
	while not nm.is_empty():
		var full: String = dir_path.path_join(nm)
		if dir.current_is_dir() and not nm.begins_with("."):
			_scan_dir_for_spoiler(full)
		elif nm.ends_with(".gd") or nm.ends_with(".tscn"):
			var f: FileAccess = FileAccess.open(full, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text().to_lower()
				f.close()
				_assert(not txt.contains("substitute"), "SPOILER WORD in: " + full)
		nm = dir.get_next()
	dir.list_dir_end()


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	_scan_dir_for_spoiler("res://ui")

	# 1. Studio Theme resource & zero default grey panels/buttons
	_assert(ResourceLoader.exists(EclipseAAATheme.THEME_RES_PATH), "Missing eclipse_aaa_theme.tres")
	var theme: Theme = EclipseAAATheme.get_theme()
	_assert(theme != null, "EclipseAAATheme.get_theme() returned null")
	_assert(theme.has_stylebox("panel", "PanelContainer"), "Theme missing PanelContainer stylebox")
	_assert(theme.has_stylebox("normal", "Button"), "Theme missing Button normal stylebox")
	_assert(theme.has_stylebox("hover", "Button"), "Theme missing Button hover stylebox")
	_assert(theme.has_stylebox("slider", "HSlider"), "Theme missing HSlider stylebox")

	# 2. TransitionManager autoload & eclipse ring fade pulse
	var tm: Node = tree.root.get_node_or_null("TransitionManager")
	_assert(tm != null, "TransitionManager autoload missing")
	if tm != null:
		tm.call(&"pulse_fade_in", 0.16)
		await tree.process_frame
		_assert(float(tm.call(&"get_fade_alpha")) > 0.2, "TransitionManager fade overlay did not activate")
		_assert(float(tm.call(&"get_ring_alpha")) > 0.2, "TransitionManager eclipse ring did not activate")
		var waited: float = 0.0
		while float(tm.call(&"get_fade_alpha")) >= 0.05 and waited < 1.2:
			await tree.process_frame
			waited += 0.016
		_assert(float(tm.call(&"get_fade_alpha")) < 0.05, "TransitionManager fade overlay did not return to 0 (got %.3f)" % float(tm.call(&"get_fade_alpha")))

	# 3. Rebuilt Title Screen (NO Level1Btn..Level10Btn, 5 sleek items, scrim, particles, footer)
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["current_level"] = 2
	SaveManager.current_data["unlocked_levels"] = [1, 2, 3]
	SaveManager.current_data["best_ranks"] = {"1": "S", "2": "A"}

	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame
	for lvl_i: int in range(1, 11):
		_assert(title.find_child("Level%dBtn" % lvl_i, true, false) == null, "Legacy Level%dBtn must be removed from TitleScreen" % lvl_i)
	_assert(title.menu_list.get_child_count() == 5, "Title menu stack must have exactly 5 items")
	_assert(title.btn_continue.visible, "Continue must show when save exists")
	var sub_lbl: Label = title.btn_continue.find_child("ContinueSub", true, false) as Label
	_assert(sub_lbl != null and sub_lbl.text.contains("LEVEL 02"), "Continue sub-label missing LEVEL 02")
	_assert(title.scrim_rect.texture != null, "Title scrim gradient texture missing")
	_assert(title.vignette_rect.texture != null, "Title vignette texture missing")
	_assert(title.dust_particles.emitting, "Title dust CPUParticles2D must emit")
	_assert(title.footer_label.text.contains("COMPATIBILITY BUILD"), "Studio footer missing")
	_assert(title.bg_art.offset_transform_scale.x >= 1.0599, "Title backdrop scale must be >= 1.06")

	# 3b. Solar Eclipse 5-Plane Parallax Title Screen checks (Jashu, Mummy & Foreground Ruins)
	for plate_p: String in [
		"res://assets/textures/title_menu/eclipse_menu_bg.png",
		"res://assets/textures/title_menu/eclipse_menu_mummy.png",
		"res://assets/textures/title_menu/eclipse_menu_jashu.png",
		"res://assets/textures/title_menu/eclipse_fg_left.png",
		"res://assets/textures/title_menu/eclipse_fg_right.png",
		"res://assets/textures/title_menu/eclipse_title_logo.png",
	]:
		_assert(ResourceLoader.exists(plate_p), "Missing eclipse menu plate: " + plate_p)
	for sh_p: String in [
		"res://shaders/title_eclipse_character.gdshader",
		"res://shaders/title_monolith_light.gdshader",
	]:
		_assert(ResourceLoader.exists(sh_p), "Missing shader: " + sh_p)
		var sf: FileAccess = FileAccess.open(sh_p, FileAccess.READ)
		if sf != null:
			var stxt: String = sf.get_as_text()
			sf.close()
			for rline: String in stxt.split("\n"):
				_assert(not rline.split("//")[0].contains("hint_screen_texture"), "Forbidden hint_screen_texture in " + sh_p)
	_assert(title.layer2_jashu.visible and title.layer2_jashu.texture != null, "Jashu midground layer must be visible with texture")
	_assert(title.mummy_titan.visible and title.mummy_titan.texture != null, "Mummy Titan layer must be visible with texture")
	_assert(title.shaft_a.texture != null and title.shaft_b.texture != null, "Eclipse light shafts missing")
	_assert(title.far_rain.emitting and title.near_rain.emitting, "Atmospheric ash/ember CPUParticles2D must emit")
	title.set_simulated_cursor_norm(Vector2(1.0, 0.5))
	for _p: int in 40:
		title._process(0.03)
	var o0: Vector2 = title.get_layer_offset(0)
	var o1: Vector2 = title.get_layer_offset(1)
	var o2: Vector2 = title.get_layer_offset(2)
	var o3: Vector2 = title.get_layer_offset(3)
	var om: Vector2 = title.get_layer_offset(4)
	_assert(o0.x < -4.0 and o1.x < o0.x and o2.x < o1.x and o3.x < o2.x, "Eclipse parallax depth order invalid: L0=%s L1=%s L2=%s L3=%s" % [o0, o1, o2, o3])
	_assert(om.x > 1.0, "Menu column must counter-parallax right on +X cursor")
	_assert(EclipseAAATheme.format_tracked("NEW GAME").contains("    "), "Wide-tracked word spacing must separate words cleanly")
	_assert(EclipseAAATheme.format_tracked("LEVEL COMPLETE").contains("    "), "Level Complete header must keep clear word gaps")
	for btn_h: Button in [title.btn_continue, title.btn_new_game, title.btn_chapters, title.btn_settings, title.btn_exit]:
		title._on_item_hover(btn_h, true)
		title._on_item_hover(btn_h, false)

	# 4. Chapter Select Overlay: 10 16:9 mission cards, ranks, locks, thumbnails
	var cs: ChapterSelectOverlay = title.open_chapter_select()
	await tree.process_frame
	_assert(cs != null, "ChapterSelectOverlay failed to open")
	_assert(cs.cards_grid.get_child_count() == 16, "ChapterSelect must have 16 Reboot Season I cards")
	_assert(not cs.get_card_button(1).disabled and not cs.get_card_button(2).disabled, "Chapters 1-2 must be unlocked")
	_assert(cs.get_card_button(4).disabled, "Chapter 4 must be locked")
	_assert(str(GameManager.REBOOT_LEVEL_SCENES.get(1, "")).ends_with("s1r_l01_pier_nine.tscn"), "Reboot L01 path mismatch")
	_assert(str(GameManager.REBOOT_LEVEL_SCENES.get(2, "")).ends_with("s1r_l02_hall_of_erased_faces.tscn"), "Reboot L02 path mismatch")
	_assert(str(GameManager.REBOOT_LEVEL_SCENES.get(3, "")).ends_with("s1r_l03_the_night_viaduct.tscn"), "Reboot L03 path mismatch")
	_assert(str(GameManager.REBOOT_LEVEL_SCENES.get(16, "")).ends_with("s1r_l16_the_oath_stone.tscn"), "Reboot L16 path mismatch")
	_assert(str(GameManager.LEVEL_SCENES.get(2, "")).ends_with("s1_l02_cairo_museum.tscn"), "Legacy LEVEL_SCENES[2] must stay intact")
	var card1: Node = cs.cards_grid.get_child(0)
	var rank_found: bool = false
	for l: Node in card1.find_children("*", "Label", true, false):
		if (l as Label).text.contains("RANK S"):
			rank_found = true
	_assert(rank_found, "Chapter 1 card must display RANK S badge")
	title.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup_data

	# 5. Theme applied to Pause, Settings, Controls, Level Complete, Death screens
	for sc_path: String in [
		"res://ui/pause_menu.tscn",
		"res://ui/settings_menu.tscn",
		"res://ui/components/controls_panel.tscn",
		"res://ui/level_complete.tscn",
		"res://ui/death_screen.tscn",
	]:
		var ctrl: Control = (load(sc_path) as PackedScene).instantiate() as Control
		tree.root.add_child(ctrl)
		await tree.process_frame
		_assert(ctrl.theme == theme, "Scene does not apply EclipseAAATheme: " + sc_path)
		ctrl.queue_free()
		await tree.process_frame
	GameManager.cancel_time_scale_effects()
	tree.paused = false

	# 6. Jashu 60 FPS Animation & Movement Overhaul
	var room: Node = (load("res://scenes/levels/test_room.tscn") as PackedScene).instantiate()
	tree.root.add_child(room)
	# Let Jashu settle from spawn Y=0.5 onto floor cleanly into idle state.
	for _s: int in 30:
		await tree.physics_frame
	await tree.process_frame
	var player: JashuPlayer = room.get_node("Jashu") as JashuPlayer
	var sp: AnimatedSprite3D = player.get_node("AnimatedSprite3D") as AnimatedSprite3D
	_assert(is_equal_approx(player.tuning.ground_accel, 58.0), "ground_accel must be 58.0")
	_assert(is_equal_approx(player.tuning.ground_decel, 68.0), "ground_decel must be 68.0")
	_assert(is_equal_approx(player.tuning.air_accel, 40.0), "air_accel must be 40.0")
	_assert(is_equal_approx(player.tuning.coyote_time, 0.11), "coyote_time must be 0.11")
	_assert(is_equal_approx(player.tuning.jump_buffer, 0.12), "jump_buffer must be 0.12")
	_assert(is_equal_approx(player.tuning.camera_look_ahead_x, 1.5), "camera_look_ahead_x must be 1.5")

	# Idle locked on frame 0 + procedural breathing scale moves smoothly
	_assert(player.current_state == &"idle", "Player must settle into idle state (got %s)" % String(player.current_state))
	_assert(sp.frame == 0 and (is_equal_approx(sp.speed_scale, 0.0) or not sp.is_playing()), "Idle must lock frame 0 without morph flicker")
	var sy0: float = sp.scale.y
	for _i: int in 18:
		player._process(0.05)
	_assert(sp.frame == 0, "Idle frame must remain locked at 0 after breathing ticks")
	_assert(absf(sp.scale.y - sy0) > 0.002, "Procedural breathing did not animate scale.y (%.4f -> %.4f)" % [sy0, sp.scale.y])

	# Contact shadow exists and hugs ground
	var cshadow: MeshInstance3D = player.get_node_or_null("ContactShadow") as MeshInstance3D
	_assert(cshadow != null and cshadow.visible, "ContactShadow must exist and show above ground")
	var ground_shadow_scale: float = cshadow.scale.x
	player.global_position.y += 3.0
	player._update_contact_shadow()
	_assert(cshadow.scale.x < ground_shadow_scale, "ContactShadow must shrink when airborne")
	player.global_position.y -= 3.0

	# Normalized character scale stays consistent across jump takeoff (no giant stretch pop) & dodge afterimages
	player.request_jump()
	await tree.physics_frame
	await tree.physics_frame
	var j_norm: float = player.get_visual_norm_scale(player.current_state)
	_assert(absf(sp.scale.y - j_norm) <= 0.03 and absf(sp.scale.x - j_norm) <= 0.03, "Jump takeoff scale must match normalized baseline (sp=(%.3f,%.3f) norm=%.3f state=%s)" % [sp.scale.x, sp.scale.y, j_norm, String(player.current_state)])
	player.request_dodge()
	await tree.process_frame
	_assert(player._afterimages.size() == 3, "Dodge afterimage pool must have 3 snapshots")
	_assert(player._afterimages[0].visible, "Dodge must spawn first afterimage immediately")

	# Slash buffering during dodge
	player.request_slash()
	_assert(is_equal_approx(player._slash_buffer_timer, 0.12), "Slash during dodge must buffer 0.12 s")

	# Packed run hip alignment spread check
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/player/jashu_sheet.png"))
	var mf: FileAccess = FileAccess.open("res://assets/sprites/player/jashu_sheet_meta.json", FileAccess.READ)
	var meta: Dictionary = JSON.parse_string(mf.get_as_text())
	mf.close()
	var hip_cxs: Array[float] = []
	for pair: Variant in meta["animations"]["run"]["frames"]:
		var ox: int = int(pair[0]) * 256
		var oy: int = int(pair[1]) * 256
		var min_y: int = 256
		var max_y: int = -1
		for py: int in 256:
			for px: int in 256:
				if img.get_pixel(ox + px, oy + py).a > 0.5:
					if py < min_y: min_y = py
					if py > max_y: max_y = py
		var hh: int = max_y - min_y + 1
		var y0: int = min_y + int(float(hh) * 0.45)
		var y1: int = min_y + int(float(hh) * 0.62)
		var sx: float = 0.0
		var cnt: int = 0
		for py: int in range(y0, y1):
			for px: int in 256:
				if img.get_pixel(ox + px, oy + py).a > 0.5:
					sx += float(px)
					cnt += 1
		hip_cxs.append(sx / maxf(1.0, float(cnt)))
	var spread: float = hip_cxs.max() - hip_cxs.min()
	_assert(spread <= 1.5, "Run hip_cx spread too wide: %.2f px" % spread)

	room.queue_free()
	await tree.process_frame

	# 7. Pass 1.5 Grounding, aim-line hidden, and Level Complete backdrop debrief checks
	var l1: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l1)
	await tree.physics_frame
	await tree.physics_frame
	_assert(not l1.player.aim_line.visible, "Permanent orange aim_line must stay hidden when idle")
	var r1: IronWingRifle = l1.get_node("Enemies/Rifle_Z3_1") as IronWingRifle
	_assert(absf((r1.global_position.y + 0.064) - 2.4) <= 0.05, "Rifle_Z3_1 boots must stand flush on CatwalkL2 top 2.4 (got %.3f)" % (r1.global_position.y + 0.064))
	var locker: LootChest = l1.get_node("Interactables/HiddenRoofLocker") as LootChest
	_assert(absf((locker.global_position.y - 0.35) - 3.35) <= 0.05, "HiddenRoofLocker bottom must sit flush on SkylightLedge top 3.35 (got %.3f)" % (locker.global_position.y - 0.35))
	var chest3: LootChest = l1.get_node("Interactables/SupplyChestZ3") as LootChest
	_assert(absf(chest3.global_position.y - 0.35) <= 0.05, "SupplyChestZ3 bottom must sit flush on CraneYard top 0.0 (got %.3f)" % chest3.global_position.y)
	var b_crate: Area3D = l1.get_node("Interactables/BargeCrateTrigger") as Area3D
	_assert(absf((b_crate.global_position.y - 0.55) - 0.10) <= 0.05, "BargeCrateTrigger bottom must sit flush on BargeDeck top 0.10 (got %.3f)" % (b_crate.global_position.y - 0.55))
	var b_mat: StandardMaterial3D = (b_crate.get_child(1) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(b_mat.emission.b < 0.5, "BargeCrateTrigger must not glow bright cyan")
	_assert(l1.world_root.has_node("SkylightSupportContainer"), "SkylightLedge must be grounded by support container")
	_assert(l1.world_root.has_node("DockProps"), "Pier Nine must contain grounded DockProps")
	var l1_env: WorldEnvironment = l1.get_node("WorldEnvironment") as WorldEnvironment
	_assert(l1_env.environment.background_color.b > 0.11, "L1 background_color must be misty harbor #0f1722, never pitch black")
	var l1_plane: MeshInstance3D = l1.get_node("BackdropLayer/BackdropPlane") as MeshInstance3D
	var l1_h: float = (l1_plane.mesh as QuadMesh).size.y
	_assert((l1_plane.mesh as QuadMesh).size.x >= 119.0 and l1_h >= 67.0, "L1 BackdropPlane must fill full frustum (120x68)")
	_assert((l1_plane.position.y - l1_h * 0.5) <= -18.0, "L1 BackdropPlane bottom must reach <= -18.0 m (got %.2f)" % (l1_plane.position.y - l1_h * 0.5))
	var l1_water: MeshInstance3D = l1.get_node_or_null("BackdropLayer/HarborWaterPlane") as MeshInstance3D
	_assert(l1_water != null and l1_water.material_override is ShaderMaterial, "L1 HarborWaterPlane must use harbor_water.gdshader")
	# Off-camera sniper must refuse to lock/fire when player/camera is far away (> 13.5 m).
	l1.player.global_position = Vector3(10.0, 0.2, 0.0)
	if l1.player.camera != null:
		l1.player.camera.global_position = Vector3(10.0, 2.5, 11.0)
	r1._cooldown_timer = 0.0
	r1._physics_process(0.016)
	_assert(not r1.is_laser_locking() and not r1.laser_beam.visible, "Off-camera sniper must NOT lock on or show laser")
	# Lore note auto-dismiss on > 4.5 m player movement
	l1.player.global_position = Vector3(10.0, 0.2, 0.0)
	DialogueManager.show_line("DOCK MANIFEST", "Crate #09 test note")
	_assert(l1.dialogue.panel.visible, "Dialogue panel must show lore note")
	l1.player.global_position = Vector3(16.0, 0.2, 0.0)
	l1.dialogue._process(0.1)
	_assert(not l1.dialogue.panel.visible, "Lore manifest note must auto-dismiss after player moves > 4.5 m")
	l1.queue_free()
	await tree.process_frame

	# 8. Pass 1.6 Level 3 Viaduct: full backdrop, grounded piers, zero neon cyan stripes, real Metro train, hidden aim ray
	var l3: LevelViaductChase = (load("res://scenes/levels/s1_l03_viaduct_chase.tscn") as PackedScene).instantiate() as LevelViaductChase
	tree.root.add_child(l3)
	await tree.physics_frame
	await tree.physics_frame
	_assert(not l3.player.aim_line.visible, "Level 3 aim_line must stay hidden when idle")
	var l3_plane: MeshInstance3D = l3.get_node("BackdropLayer/BackdropPlane") as MeshInstance3D
	_assert((l3_plane.mesh as QuadMesh).size.x >= 119.0 and (l3_plane.mesh as QuadMesh).size.y >= 67.0, "L3 BackdropPlane must fill full frustum (120x68)")
	var l3_wall: StaticBody3D = l3.world_root.get_node("WallRunV1_Wall") as StaticBody3D
	var neon_found: bool = false
	for ch: Node in l3_wall.get_children():
		if ch is MeshInstance3D:
			var mm: StandardMaterial3D = (ch as MeshInstance3D).material_override as StandardMaterial3D
			if mm != null and mm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and mm.albedo_color.b > 0.85 and mm.albedo_color.r < 0.35:
				neon_found = true
	_assert(not neon_found, "Level 3 WallRunV1_Wall must NOT contain neon-cyan laser bars")
	var train: Node3D = l3.world_root.get_node_or_null("MetroTrain") as Node3D
	_assert(train != null and train.has_node("TrainHeadlightCone") and train.has_node("TrainRailSparks"), "Level 3 MetroTrain must have headlight cone and rail sparks")
	_assert(train.has_node("MetroCar_0") or train.has_node("MetroWindow_0_0"), "Level 3 MetroTrain missing real sprite or illuminated windows")
	_assert(l3.world_root.has_node("ViaductSupportPier_0"), "Level 3 missing engineered viaduct support piers")
	l3.queue_free()
	await tree.process_frame

	# 8b. Pass 1.7 Boss 1 Facing, Zero Red Box, and Level 5 Low Parapet + Dialogue Dismiss
	var l5: LevelBentPyramid = (load("res://scenes/levels/s1_l05_bent_pyramid.tscn") as PackedScene).instantiate() as LevelBentPyramid
	tree.root.add_child(l5)
	await tree.physics_frame
	await tree.physics_frame
	_assert(l5.world_root.has_node("BossArenaParapet") and not l5.world_root.has_node("BossArenaBackWall"), "L5 must use low parapet instead of tall BossArenaBackWall")
	_assert(l5.world_root.has_node("DesertProps"), "L5 must include grounded DesertProps")
	var boss: BossSandWarden = l5.enemies_root.get_node("BossSandWarden") as BossSandWarden
	_assert(boss.find_child("RedTelegraphAura", true, false) == null, "Giant RedTelegraphAura square box must be deleted")
	_assert(boss.find_child("SlamDangerZoneFloor", true, false) != null and boss.find_child("MaulTipFlare", true, false) != null, "Boss 1 must have floor danger zone and maul tip flare")
	l5.player.global_position = Vector3(boss.global_position.x - 2.0, 0.2, 0.0)
	l5._update_zone_triggers()
	_assert(not l5.dialogue.panel.visible, "Dialogue must auto-dismiss immediately on Boss Arena entry")
	boss._physics_process(0.016)
	_assert(boss._facing == -1 and boss.sprite.flip_h, "Boss 1 must face LEFT (flip_h=true) when Jashu is on left")
	var hp_before: int = l5.player.hp
	boss.force_attack(false)
	boss._physics_process(0.6)
	_assert(l5.player.hp < hp_before, "Boss 1 left-facing strike must hit player on his left")
	l5.queue_free()
	await tree.process_frame

	var lc_backup: Dictionary = SaveManager.current_data.duplicate(true)
	var lc_had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var lc_raw_bak: String = ""
	if lc_had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			lc_raw_bak = bf.get_as_text()
			bf.close()
	GameManager.prepare_level_complete(1, 1, "Rain on Pier Nine", 180.0, 250, 0, 0, 0)
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	await tree.process_frame
	_assert(lc.backdrop_tex.texture != null, "LevelComplete debrief must display level backdrop texture")
	_assert(lc.dust_particles.emitting, "LevelComplete dust particles must emit")
	_assert(lc.rank_letter.text == str(GameManager.pending_level_summary["rank"]), "LevelComplete Rank Medallion letter mismatch")
	_assert(lc.header_label.text.contains("    "), "LevelComplete header must keep wide word spacing")
	lc.queue_free()
	await tree.process_frame
	if lc_had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(lc_raw_bak)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = lc_backup

	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()

	if _failures.is_empty():
		print("ALL AAA PASS 1 TESTS PASSED (run_hip_spread=%.2f px)" % spread)
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
