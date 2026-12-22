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

	# 5. 14 procedural temp WAV SFX files
	_assert(AudioManager.SFX_PATHS.size() == 14, "Expected 14 SFX entries")
	for k: Variant in AudioManager.SFX_PATHS.keys():
		var sp: String = str(AudioManager.SFX_PATHS[k])
		_assert(ResourceLoader.exists(sp), "Missing SFX WAV: " + sp)
		var ws: AudioStream = load(sp) as AudioStream
		_assert(ws is AudioStreamWAV, "SFX is not WAV: " + sp)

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
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()

	if _failures.is_empty():
		print("ALL STEP 2G TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
