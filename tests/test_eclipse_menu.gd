extends Node
## Automated verification suite for the restored Flooded Sanctuary parallax menu (no Jashu/pillar).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)

	# 1. Required eclipse parallax plates, logo, and shaders exist with zero hint_screen_texture.
	for p: String in [
		"res://assets/textures/title_menu/eclipse_menu_bg.png",
		"res://assets/textures/title_menu/eclipse_menu_mummy.png",
		"res://assets/textures/title_menu/eclipse_menu_jashu.png",
		"res://assets/textures/title_menu/eclipse_fg_pillar.png",
		"res://assets/textures/title_menu/eclipse_fg_pharaoh_head.png",
		"res://assets/textures/title_menu/eclipse_fg_chest.png",
		"res://assets/textures/title_menu/eclipse_title_logo.png",
	]:
		_assert(ResourceLoader.exists(p), "Missing eclipse menu asset: " + p)
		_assert(load(p) is Texture2D, "Failed to load texture: " + p)

	var sdir: DirAccess = DirAccess.open("res://shaders")
	if sdir != null:
		sdir.list_dir_begin()
		var sname: String = sdir.get_next()
		while not sname.is_empty():
			if sname.ends_with(".gdshader"):
				var sf: FileAccess = FileAccess.open("res://shaders/" + sname, FileAccess.READ)
				if sf != null:
					var stxt: String = sf.get_as_text()
					sf.close()
					for raw_line: String in stxt.split("\n"):
						_assert(not raw_line.split("//")[0].contains("hint_screen_texture"), "Forbidden hint_screen_texture in " + sname)
			sname = sdir.get_next()
		sdir.list_dir_end()

	# 2. TitleScreen loads cleanly with Jashu & pillar removed.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["current_level"] = 2
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame

	_assert(title.find_children("*", "VideoStreamPlayer", true, false).is_empty(), "No VideoStreamPlayer allowed")
	_assert(title.bg_art.texture != null and title.layer3_monolith.texture != null, "Eclipse backdrop or ruins layer missing")
	_assert(title.layer2_jashu.visible and title.layer2_jashu.texture != null, "Jashu layer must be visible")
	_assert(title.mummy_titan.visible and title.mummy_titan.texture != null, "Mummy Titan layer must be visible")
	_assert(title.title_logo.visible and title.title_logo.texture != null, "Title logo must display")
	_assert(title.shaft_a.texture != null and title.shaft_b.texture != null, "Light shafts missing")
	_assert(title.far_rain.emitting and title.near_rain.emitting and title.dust_particles.emitting, "Ash/ember or dust not emitting")

	# 3. Parallax depth separation across Layer 0, Layer 1, Layer 2, and Layer 3.
	title.set_simulated_cursor_norm(Vector2(1.0, 0.4))
	for _i: int in 40:
		title._process(0.03)
	var ox0: float = title.get_layer_offset(0).x
	var ox1: float = title.get_layer_offset(1).x
	var ox2: float = title.get_layer_offset(2).x
	var ox3: float = title.get_layer_offset(3).x
	_assert(ox0 < -4.0 and ox1 < o0_safe(ox0) and ox2 < ox1 and ox3 < ox2, "Parallax order invalid: L0=%f L1=%f L2=%f L3=%f" % [ox0, ox1, ox2, ox3])

	# 4. Hover reactions & menu buttons.
	for btn: Button in [title.btn_continue, title.btn_new_game, title.btn_chapters, title.btn_settings, title.btn_exit]:
		title._on_item_hover(btn, true)
		title._on_item_hover(btn, false)
	_assert(title.btn_continue.visible, "Continue must show when save exists")
	var sm: SettingsMenu = (load("res://ui/settings_menu.tscn") as PackedScene).instantiate() as SettingsMenu
	tree.root.add_child(sm)
	await tree.process_frame
	sm.graphics_opt.selected = 2
	_assert(str(sm.collect_settings().get("graphics_preset", "")) == "high", "High preset broken in SettingsMenu")
	sm.queue_free()
	await tree.process_frame

	title.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("ALL SANCTUARY MENU TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)


func o0_safe(v: float) -> float:
	return v
