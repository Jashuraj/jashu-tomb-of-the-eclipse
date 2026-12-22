extends Node
## Automated verification suite for Milestone 1, Step 2G (Batch 4 UI, Textures, BGM, Temp SFX).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _check_no_neon_green(png_path: String) -> int:
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path(png_path))
	if img == null or img.is_empty():
		return -1
	var leaks: int = 0
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y: int in h:
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5:
				var g: float = c.g * 255.0
				var max_rb: float = maxf(c.r, c.b) * 255.0
				if g >= 140.0 and (g - max_rb) >= 45.0:
					leaks += 1
	return leaks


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
	_scan_dir_for_spoiler("res://ui")
	_scan_dir_for_spoiler("res://scenes")

	# 1. Green-screen UI assets & zero neon-green leaks
	var painted_specs: Array = [
		["res://assets/sprites/ui/title_logo.png", -1, -1],
		["res://assets/sprites/ui/icon_gold_coin.png", 128, 128],
		["res://assets/sprites/ui/icon_scarab_shard.png", 128, 128],
		["res://assets/sprites/ui/icon_lucidity.png", 128, 128],
		["res://assets/sprites/ui/icon_mind_power.png", 256, 256],
	]
	for spec: Array in painted_specs:
		var path: String = str(spec[0])
		var ew: int = int(spec[1])
		var eh: int = int(spec[2])
		_assert(ResourceLoader.exists(path), "Missing UI PNG: " + path)
		var tex: Texture2D = load(path) as Texture2D
		_assert(tex != null, "Failed to load UI texture: " + path)
		if tex != null:
			if ew < 0:
				_assert(tex.get_width() <= 1024 and tex.get_width() > 300, "title_logo width invalid: %d" % tex.get_width())
			else:
				_assert(tex.get_width() == ew and tex.get_height() == eh, "Wrong size for %s: %dx%d" % [path, tex.get_width(), tex.get_height()])
		var leaks: int = _check_no_neon_green(path)
		_assert(leaks == 0, "Neon-green leak count %d in %s" % [leaks, path])

	# 2. 8 white touch & menu icons
	var touch_names: Array[String] = [
		"icon_jump.png", "icon_shoot.png", "icon_sword.png", "icon_dodge.png",
		"icon_craft.png", "icon_pause.png", "icon_settings.png", "icon_map.png",
	]
	for nm: String in touch_names:
		var p: String = "res://assets/sprites/ui/" + nm
		_assert(ResourceLoader.exists(p), "Missing touch icon: " + p)
		var t: Texture2D = load(p) as Texture2D
		_assert(t != null and t.get_width() == 128 and t.get_height() == 128, "Touch icon bad size: " + p)

	# 3. 5 Pier Nine 512x512 textures
	var tex_names: Array[String] = [
		"tex_dock_concrete.png", "tex_warehouse_brick.png", "tex_container_rust.png",
		"tex_barge_wood.png", "tex_ancient_crate.png",
	]
	for tn: String in tex_names:
		var tp: String = "res://assets/textures/pier_nine/" + tn
		_assert(ResourceLoader.exists(tp), "Missing texture: " + tp)
		var tt: Texture2D = load(tp) as Texture2D
		_assert(tt != null and tt.get_width() == 512 and tt.get_height() == 512, "Texture not 512x512: " + tp)

	# 4. 3 OGG music tracks
	for mp: String in [AudioManager.MUSIC_TITLE, AudioManager.MUSIC_L1_EXPLORE, AudioManager.MUSIC_L1_COMBAT]:
		_assert(ResourceLoader.exists(mp), "Missing music OGG: " + mp)
		var ms: AudioStream = load(mp) as AudioStream
		_assert(ms is AudioStreamOggVorbis, "Music is not OggVorbis: " + mp)

	# 5. Procedural SFX files (14 M1 base WAV + Season 1 OGG/WAV additions)
	_assert(AudioManager.SFX_PATHS.size() >= 14, "Expected at least 14 SFX entries")
	for k: Variant in AudioManager.SFX_PATHS.keys():
		var sp: String = str(AudioManager.SFX_PATHS[k])
		_assert(ResourceLoader.exists(sp), "Missing SFX: " + sp)
		var ws: AudioStream = load(sp) as AudioStream
		_assert(ws is AudioStreamWAV or ws is AudioStreamOggVorbis, "SFX is not WAV/OGG: " + sp)

	# 6. Audio buses
	_assert(AudioServer.get_bus_index(&"Master") >= 0, "Master bus missing")
	_assert(AudioServer.get_bus_index(&"Music") >= 0, "Music bus missing")
	_assert(AudioServer.get_bus_index(&"SFX") >= 0, "SFX bus missing")

	# 7. Title screen logo + title music
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame
	_assert(title.title_logo.visible and title.title_logo.texture != null, "Title logo not wired")
	_assert(not title.title_label.visible, "Plain TitleLabel should be hidden when logo is present")
	_assert(AudioManager.current_music_path == AudioManager.MUSIC_TITLE, "Title music not started")
	title.queue_free()
	await tree.process_frame

	# 8. HUD icons & SafeArea mouse filter
	var hud: HudMain = (load("res://ui/hud_main.tscn") as PackedScene).instantiate() as HudMain
	tree.root.add_child(hud)
	await tree.process_frame
	_assert(hud.gold_icon.texture != null, "gold_icon missing texture")
	_assert(hud.shards_icon.texture != null, "shards_icon missing texture")
	_assert(hud.lucidity_icon.texture != null, "lucidity_icon missing texture")
	_assert(hud.settings_btn.icon != null and hud.pause_btn.icon != null and hud.map_btn.icon != null, "Top-right icons missing")
	for tb: TouchActionButton in [hud.btn_jump, hud.btn_shoot, hud.btn_sword, hud.btn_dodge, hud.btn_craft, hud.btn_power]:
		_assert(tb.icon_texture != null, "Touch button missing icon: " + tb.name)
	_assert(hud.btn_power.size.is_equal_approx(Vector2(76.0, 76.0)), "BtnPower must be 76x76 dp, got %s" % str(hud.btn_power.size))
	_assert(hud.gold_icon.mouse_filter == Control.MOUSE_FILTER_IGNORE, "gold_icon must ignore mouse")
	_assert(hud.lucidity_icon.mouse_filter == Control.MOUSE_FILTER_IGNORE, "lucidity_icon must ignore mouse")
	_assert(hud.shards_icon.mouse_filter == Control.MOUSE_FILTER_IGNORE, "shards_icon must ignore mouse")
	hud.queue_free()
	await tree.process_frame

	# 9. Level 1 textures, music crossfade, alarm, and light budget <= 4
	var lvl: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(lvl)
	await tree.process_frame
	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L1_EXPLORE, "L1 explore music not started")
	var pier_mat: StandardMaterial3D = ((lvl.world_root.get_node("PierStart").get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(pier_mat != null and pier_mat.albedo_texture != null, "PierStart missing concrete texture")
	var wall_mat: StandardMaterial3D = ((lvl.world_root.get_node("WallRunZ2_Wall").get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(wall_mat != null and wall_mat.albedo_texture != null, "WallRunZ2_Wall missing brick texture")
	var box_mat: StandardMaterial3D = ((lvl.world_root.get_node("ShippingCrates").get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(box_mat != null and box_mat.albedo_texture != null, "ShippingCrates missing container texture")
	var barge_mat: StandardMaterial3D = ((lvl.world_root.get_node("BargeDeck").get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(barge_mat != null and barge_mat.albedo_texture != null, "BargeDeck missing wood texture")
	var crate_mat: StandardMaterial3D = ((lvl.interactables_root.get_node("BargeCrateTrigger").get_child(1)) as MeshInstance3D).material_override as StandardMaterial3D
	_assert(crate_mat != null and crate_mat.albedo_texture != null, "BargeCrateTrigger missing ancient crate texture")

	var active_lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree():
			active_lights += 1
	_assert(active_lights <= 4, "Exceeded 4 active lights in L1: %d" % active_lights)

	lvl.start_escape_alarm()
	await tree.process_frame
	_assert(AudioManager.current_music_path == AudioManager.MUSIC_L1_COMBAT, "Alarm did not crossfade to combat BGM")
	lvl.queue_free()
	await tree.process_frame

	# 10. Step 2G-Polish: NPC torso alignment, FPS, speaker-only talk, 0.6 m deadzone
	var npc_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/npcs/tariq_khaled_sheet.png"))
	for row_i: int in 2:
		var cxs: Array[float] = []
		for col_i: int in 6:
			var ox: int = col_i * 256
			var oy: int = row_i * 256
			var min_y: int = 256
			var max_y: int = -1
			for py: int in 256:
				for px: int in 256:
					if npc_img.get_pixel(ox + px, oy + py).a > 0.5:
						if py < min_y: min_y = py
						if py > max_y: max_y = py
			var hh: int = max_y - min_y + 1
			var y_lo: int = min_y + int(float(hh) * 0.15)
			var y_hi: int = min_y + int(float(hh) * 0.50)
			var sum_x: float = 0.0
			var cnt_x: int = 0
			for py: int in range(y_lo, y_hi):
				for px: int in 256:
					if npc_img.get_pixel(ox + px, oy + py).a > 0.5:
						sum_x += float(px)
						cnt_x += 1
			cxs.append(sum_x / maxf(1.0, float(cnt_x)))
		var lo_x: float = cxs.min()
		var hi_x: float = cxs.max()
		_assert((hi_x - lo_x) <= 3.0, "NPC row %d torso X spread too wide: %.2f" % [row_i, hi_x - lo_x])

	# 11. Fresh Level 1: NPC talk exclusivity, deadzone, ControlsPanel, and 5 tutorials
	var l_pol: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l_pol)
	await tree.physics_frame
	var tariq: AnimatedSprite3D = l_pol.get_node("Geometry/DrTariq") as AnimatedSprite3D
	var khaled: AnimatedSprite3D = l_pol.get_node("Geometry/OldKhaled") as AnimatedSprite3D
	_assert(is_equal_approx(tariq.sprite_frames.get_animation_speed(&"idle"), 4.5), "Tariq idle FPS must be 4.5")
	_assert(is_equal_approx(tariq.sprite_frames.get_animation_speed(&"talk"), 5.5), "Tariq talk FPS must be 5.5")
	_assert(is_equal_approx(khaled.sprite_frames.get_animation_speed(&"idle"), 4.5), "Khaled idle FPS must be 4.5")
	_assert(is_equal_approx(khaled.sprite_frames.get_animation_speed(&"talk"), 5.5), "Khaled talk FPS must be 5.5")
	_assert(tariq.flip_h and khaled.flip_h, "NPCs must initially face Jashu at spawn")

	DialogueManager.show_line("Old Khaled", "Drink it.")
	_assert(khaled.animation == &"talk" and tariq.animation == &"idle", "Only Khaled should play talk")
	DialogueManager.show_line("Dr. Tariq", "Ignore him.")
	_assert(tariq.animation == &"talk" and khaled.animation == &"idle", "Only Tariq should play talk")
	DialogueManager.show_line("Jashu", "Easy job.")
	_assert(tariq.animation == &"idle" and khaled.animation == &"idle", "Both NPCs must stay idle when Jashu speaks")

	# 0.6 m horizontal deadzone check around Tariq at X = 6.0
	l_pol.player.global_position = Vector3(6.35, 0.5, 0.0)
	l_pol._update_npc_facing()
	_assert(tariq.flip_h, "Tariq must NOT flip within 0.6 m deadzone")
	l_pol.player.global_position = Vector3(7.0, 0.5, 0.0)
	l_pol._update_npc_facing()
	_assert(not tariq.flip_h, "Tariq must flip right past +0.6 m")
	l_pol.player.global_position = Vector3(5.6, 0.5, 0.0)
	l_pol._update_npc_facing()
	_assert(not tariq.flip_h, "Tariq must NOT flip back within -0.6 m deadzone")
	l_pol.player.global_position = Vector3(5.0, 0.5, 0.0)
	l_pol._update_npc_facing()
	_assert(tariq.flip_h, "Tariq must flip left past -0.6 m")

	# Tutorial 1: Move & Jump after intro dialogue ends + live F4 PC/Touch swap
	l_pol.player.global_position = Vector3(2.0, 0.0, 0.0)
	DialogueManager.hide_line()
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_move_jump", "Tut 1 must appear after intro dialogue closes")
	_assert(l_pol.hud.tutorial_banner.visible and l_pol.hud.tutorial_label.text.contains("[A / D]"), "Tut 1 PC text missing")
	_assert(l_pol.hud.tutorial_banner.mouse_filter == Control.MOUSE_FILTER_IGNORE, "TutorialPromptBanner must ignore mouse")
	GameManager.touch_hud_forced = true
	GameManager.touch_hud_override_changed.emit(true)
	_assert(l_pol.hud.tutorial_label.text.contains("LEFT / RIGHT"), "Tut 1 must live-swap to Touch text on F4")
	GameManager.touch_hud_forced = false
	GameManager.touch_hud_override_changed.emit(false)
	_assert(l_pol.hud.tutorial_label.text.contains("[A / D]"), "Tut 1 must swap back to PC text")
	# Move only -> must stay visible
	l_pol.player.global_position = Vector3(4.5, 0.0, 0.0)
	l_pol.player.velocity = Vector3.ZERO
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_move_jump", "Tut 1 must stay visible until player jumps too")
	# Jump -> dismisses cleanly
	l_pol.player.velocity.y = 6.0
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"", "Tut 1 must dismiss once player moves and jumps")

	# Tutorial 2: Wall-Run stays until real wall-run completes
	l_pol.player.global_position = Vector3(42.0, 0.5, 0.0)
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_wall_run", "Tut 2 must trigger at Zone 2 approach")
	l_pol._on_player_wall_run_changed(true)
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_wall_run", "Tut 2 must remain during wall-run")
	l_pol._on_player_wall_run_changed(false)
	_assert(l_pol.hud.get_active_tutorial_id() == &"", "Tut 2 must dismiss after completing wall-run")

	# Tutorial 3: First Smuggler stays until Smuggler_Z3_1 dies
	l_pol.player.global_position = Vector3(88.0, 0.5, 0.0)
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_melee_fight", "Tut 3 must trigger at Zone 3 first smuggler")
	var sm1: SmugglerMelee = l_pol.get_node("Enemies/Smuggler_Z3_1") as SmugglerMelee
	sm1.take_melee_hit(999, 0)
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"", "Tut 3 must dismiss when Smuggler_Z3_1 dies")

	# Tutorial 4: Red-Flash Gun Parry callout + slow-mo + dismiss on gun_parry_fired
	var sm2: SmugglerMelee = l_pol.get_node("Enemies/Smuggler_Z3_2") as SmugglerMelee
	l_pol._on_smuggler_telegraph(true, sm2)
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_red_gun_parry", "Tut 4 must trigger on red telegraph")
	_assert(Engine.time_scale < 0.5, "Tut 4 must trigger slow-mo")
	l_pol._on_player_gun_parry_fired(sm2.name)
	_assert(l_pol.hud.get_active_tutorial_id() == &"", "Tut 4 must dismiss on gun_parry_fired")
	GameManager.cancel_time_scale_effects()

	# Tutorial 5: Background sniper beacon + banner until Rifle_Z3_1 dies
	l_pol.player.global_position = Vector3(112.0, 0.5, 0.0)
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"tut_bg_sniper", "Tut 5 must trigger at Zone 3 sniper")
	var rw1: IronWingRifle = l_pol.get_node("Enemies/Rifle_Z3_1") as IronWingRifle
	rw1.take_bullet_hit(999, true)
	l_pol._update_level_tutorials()
	_assert(l_pol.hud.get_active_tutorial_id() == &"", "Tut 5 must dismiss when Rifle_Z3_1 dies")

	# Controls panel via HudMain (F1) and PauseMenu
	l_pol.hud.toggle_controls_overlay()
	await tree.process_frame
	_assert(l_pol.hud._controls_overlay != null, "F1 toggle must open ControlsPanel")
	_assert(l_pol.hud._controls_overlay.close_btn.mouse_filter == Control.MOUSE_FILTER_STOP, "Controls CloseBtn must accept input")
	l_pol.hud.toggle_controls_overlay()
	await tree.process_frame
	_assert(l_pol.hud._controls_overlay == null, "Second F1 toggle must close ControlsPanel")

	var pm: PauseMenu = (load("res://ui/pause_menu.tscn") as PackedScene).instantiate() as PauseMenu
	tree.root.add_child(pm)
	await tree.process_frame
	_assert(pm.controls_btn != null and pm.controls_btn.text == "CONTROLS", "PauseMenu must expose CONTROLS button")
	pm.queue_free()
	await tree.process_frame

	l_pol.queue_free()
	await tree.process_frame
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()

	if _failures.is_empty():
		print("ALL STEP 2G TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
