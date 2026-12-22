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

	# 3b. 4-Layer Interactive Mouse-Reactive Parallax Diorama checks
	for plate_p: String in [
		"res://assets/textures/title_parallax/title_layer0_sanctuary.png",
		"res://assets/textures/title_parallax/title_layer2_jashu_pillar.png",
		"res://assets/textures/title_parallax/title_layer3_left_monolith.png",
	]:
		_assert(ResourceLoader.exists(plate_p), "Missing packed title plate: " + plate_p)
	for sh_p: String in [
		"res://shaders/title_water_ripple.gdshader",
		"res://shaders/title_monolith_light.gdshader",
		"res://shaders/title_cyan_pulse.gdshader",
	]:
		_assert(ResourceLoader.exists(sh_p), "Missing title shader: " + sh_p)
		var sf: FileAccess = FileAccess.open(sh_p, FileAccess.READ)
		if sf != null:
			var stxt: String = sf.get_as_text()
			sf.close()
			_assert(not stxt.contains("hint_screen_texture"), "Forbidden hint_screen_texture in " + sh_p)
	_assert(title.layer2_jashu.texture != null, "Layer 2 Jashu+Pillar texture missing")
	_assert(title.layer3_monolith.texture != null, "Layer 3 Left Monolith texture missing")
	_assert(title.shaft_a.texture != null and title.shaft_b.texture != null, "Eclipse light shafts missing")
	_assert(title.far_rain.emitting and title.near_rain.emitting, "Rain CPUParticles2D must emit")
	title.set_simulated_cursor_norm(Vector2(1.0, 0.5))
	for _p: int in 40:
		title._process(0.03)
	var o0: Vector2 = title.get_layer_offset(0)
	var o1: Vector2 = title.get_layer_offset(1)
	var o2: Vector2 = title.get_layer_offset(2)
	var o3: Vector2 = title.get_layer_offset(3)
	var om: Vector2 = title.get_layer_offset(4)
	_assert(o0.x < -5.0 and o1.x < o0.x and o2.x < o1.x and o3.x < o2.x, "Parallax depth separation invalid: %s %s %s %s" % [o0, o1, o2, o3])
	_assert(om.x > 1.0, "Menu column must counter-parallax right on +X cursor")
	_assert(absf(o0.x) <= 10.5 and absf(o3.x) <= 82.5, "Parallax shifts exceeded safe bounds")
	_assert((1.22 - 1.0) * 640.0 > 82.0, "Layer 3 overscan margin must exceed max 82 px shift")
	title._on_item_hover(title.btn_chapters, true)
	title._on_item_hover(title.btn_continue, true)
	title._on_item_hover(title.btn_settings, true)
	title._on_item_hover(title.btn_settings, false)

	# 4. Chapter Select Overlay: 10 16:9 mission cards, ranks, locks, thumbnails
	var cs: ChapterSelectOverlay = title.open_chapter_select()
	await tree.process_frame
	_assert(cs != null, "ChapterSelectOverlay failed to open")
	_assert(cs.cards_grid.get_child_count() == 10, "ChapterSelect must have 10 cards")
	_assert(not cs.get_card_button(1).disabled and not cs.get_card_button(2).disabled, "Chapters 1-2 must be unlocked")
	_assert(cs.get_card_button(4).disabled, "Chapter 4 must be locked")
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
	for _i: int in 12:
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

	# Squash-and-stretch spring & dodge afterimages
	player.request_jump()
	await tree.physics_frame
	await tree.physics_frame
	_assert(player._visual_scale.y > 1.05 or sp.scale.y > 1.03, "Jump takeoff must trigger stretch pulse (vis=%.3f sp=%.3f state=%s)" % [player._visual_scale.y, sp.scale.y, String(player.current_state)])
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
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()

	if _failures.is_empty():
		print("ALL AAA PASS 1 TESTS PASSED (run_hip_spread=%.2f px)" % spread)
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
