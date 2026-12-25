extends Node
## Automated contract tests for Milestone 1, Step 2A (Menus, Intro, Settings, Spoiler-Free UI).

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
				_assert(not txt.contains("substitute"), "SPOILER WORD found in UI file: " + full)
		name = dir.get_next()
	dir.list_dir_end()


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	# Isolate save writes away from real user save slot.
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)
	var had_default_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var default_raw_backup: String = ""
	if had_default_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			default_raw_backup = bf.get_as_text()
			bf.close()
	var temp_slot: String = "user://_test_step2a_save.json"
	if FileAccess.file_exists(temp_slot):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_slot))

	# 1. Main scene & public branding invariants
	_assert(ProjectSettings.get_setting("application/run/main_scene") == "res://ui/title_screen.tscn", "main_scene must be title_screen.tscn")
	_assert(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc") == true, "import_etc2_astc must stay true")
	_assert(GameManager.GAME_TITLE == "JASHU: TOMB OF THE ECLIPSE", "wrong game title")
	_assert(GameManager.get_season_public_title(1) == "The Second Crown", "wrong S1 title")
	_assert(GameManager.get_season_public_title(2) == "Forty-Seven Days", "wrong S2 title")
	_assert(GameManager.get_season_public_title(3) == "Twelve Hours of Silence", "wrong S3 title")
	for s_idx: int in [1, 2, 3]:
		_assert(not GameManager.get_season_public_title(s_idx).to_lower().contains("substitute"), "spoiler in season %d title" % s_idx)
	_scan_dir_for_spoiler("res://ui")

	# 2. Title Screen checks (Continue hidden with no campaign progress)
	SaveManager.current_data = SaveManager.create_default_save_data()
	var title_scene: PackedScene = load("res://ui/title_screen.tscn")
	_assert(title_scene != null, "title_screen.tscn missing")
	var title: TitleScreen = title_scene.instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame
	_assert(not title.btn_continue.visible, "Continue must be hidden when no campaign save exists")
	_assert(title.btn_exit.visible == GameManager.should_show_exit_button(), "Exit visibility mismatch")
	var cs: ChapterSelectOverlay = title.open_chapter_select()
	await tree.process_frame
	var c1: Button = cs.get_card_button(1)
	var c2: Button = cs.get_card_button(2)
	_assert(c1 != null and not c1.disabled and c2 != null and c2.disabled, "Only L1 should be unlocked by default")
	SaveManager.current_data["campaign_started"] = true
	title.refresh_buttons()
	_assert(title.btn_continue.visible, "Continue must appear when campaign_started is true")
	title.queue_free()
	await tree.process_frame

	# 3. Intro / 8-Scene Prologue Comic checks
	var intro_scene: PackedScene = load("res://ui/intro_sequence.tscn")
	_assert(intro_scene != null, "intro_sequence.tscn missing")
	var intro: IntroSequence = intro_scene.instantiate() as IntroSequence
	tree.root.add_child(intro)
	await tree.process_frame
	_assert(intro.get_scene_count() == 8, "Prologue must have 8 illustrated scenes")
	_assert(intro.slide_rect.texture != null, "Prologue panel 1 texture failed to load")
	_assert(intro.subtitle_label.text.contains("Three thousand years ago"), "Scene 1 subtitle mismatch")
	for panel_i: int in range(1, 9):
		_assert(ResourceLoader.exists("res://assets/comics/season_1/prologue/panel_%02d.webp" % panel_i), "Missing prologue panel_%02d.webp" % panel_i)
		_assert(ResourceLoader.exists("res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_%03d.ogg" % panel_i), "Missing prologue VO %03d" % panel_i)
	intro.queue_free()
	await tree.process_frame

	# 4. Settings Menu + Persistence + Live HUD settings update
	var settings_scene: PackedScene = load("res://ui/settings_menu.tscn")
	var sm: SettingsMenu = settings_scene.instantiate() as SettingsMenu
	tree.root.add_child(sm)
	await tree.process_frame
	sm.master_slider.value = 0.65
	sm.graphics_opt.selected = 0
	sm.touch_opacity_slider.value = 0.50
	sm.touch_scale_slider.value = 1.20
	sm.subtitle_opt.selected = 1
	var collected: Dictionary = sm.collect_settings()
	_assert(SaveManager.update_settings(collected, temp_slot) == OK, "update_settings failed")
	var reloaded: Dictionary = SaveManager.load_game(temp_slot)
	var rs: Dictionary = reloaded.get("settings", {})
	_assert(is_equal_approx(float(rs.get("touch_opacity", 0.0)), 0.50), "touch_opacity did not persist")
	_assert(is_equal_approx(float(rs.get("touch_scale", 0.0)), 1.20), "touch_scale did not persist")
	_assert(str(rs.get("graphics_preset", "")) == "low", "graphics_preset did not persist")
	_assert(str(rs.get("subtitle_size", "")) == "large", "subtitle_size did not persist")
	sm.queue_free()
	await tree.process_frame

	var hud_scene: PackedScene = load("res://ui/hud_main.tscn")
	var hud: HudMain = hud_scene.instantiate() as HudMain
	tree.root.add_child(hud)
	await tree.process_frame
	_assert(is_equal_approx(hud.touch_root.modulate.a, 0.50), "HUD did not apply touch_opacity")
	_assert(is_equal_approx(hud.action_arc.offset_transform_scale.x, 1.20), "HUD did not apply touch_scale")
	hud.queue_free()
	await tree.process_frame

	# 5. Pause Menu freezes and resumes cleanly
	var pause_scene: PackedScene = load("res://ui/pause_menu.tscn")
	var pm: PauseMenu = pause_scene.instantiate() as PauseMenu
	tree.root.add_child(pm)
	await tree.process_frame
	_assert(tree.paused, "PauseMenu must pause the SceneTree")
	pm.queue_free()
	await tree.process_frame
	_assert(not tree.paused, "Removing PauseMenu must restore unpaused state")

	# 6. Death Screen 1.2 s slow-mo restores Engine.time_scale using ignore_time_scale
	var death_scene: PackedScene = load("res://ui/death_screen.tscn")
	var ds: DeathScreen = death_scene.instantiate() as DeathScreen
	tree.root.add_child(ds)
	await tree.process_frame
	_assert(Engine.time_scale < 0.5, "DeathScreen did not slow time_scale")
	await tree.create_timer(1.35, true, false, true).timeout
	_assert(is_equal_approx(Engine.time_scale, 1.0), "DeathScreen left Engine.time_scale stuck at %f" % Engine.time_scale)
	ds.queue_free()
	await tree.process_frame

	# 7. Level Complete auto-save & rank calculation
	var summary: Dictionary = GameManager.prepare_level_complete(1, 1, "Rain on Pier Nine", 300.0, 350, 1, 0, 0)
	_assert(str(summary.get("rank", "")) == "S", "Expected Rank S for fast high-gold L1 clear")
	var lc_scene: PackedScene = load("res://ui/level_complete.tscn")
	var lc: LevelCompleteScreen = lc_scene.instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	await tree.process_frame
	_assert(lc.gold_label.text == "350", "LevelComplete gold mismatch")
	_assert(lc.rank_label.text == "RANK: S", "LevelComplete rank mismatch")
	_assert(SaveManager.is_level_unlocked(2), "Completing L1 must unlock L2")
	lc.queue_free()
	await tree.process_frame

	# Clean up temp test save & restore original state + default user save cleanup if created
	if FileAccess.file_exists(temp_slot):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_slot))
	if had_default_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(default_raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data
	AudioManager.apply_volume_settings(1.0, 0.8, 1.0)
	Engine.time_scale = 1.0
	tree.paused = false

	if _failures.is_empty():
		print("ALL STEP 2A TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
