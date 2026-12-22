extends Node
## Automated verification suite for Project Eclipse Cinematic Main Menu integration.

const MANIFEST_PATH: String = "res://assets/menu/eclipse/eclipse_asset_manifest.json"
const REQUIRED_IDS: Array[String] = [
	"eclipse_sky", "storm_clouds", "tomb_dust", "sand_gust",
	"ground_fog", "torch_flame", "floating_embers", "stone_collapse",
	"hieroglyph_glow", "scarab_energy", "sand_vortex", "guardian_eyes",
	"treasure_glow", "relic_sparkle", "temple_door", "eclipse_wipe",
]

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

	# 1. Manifest & 16 WebP atlas assets exist and load cleanly.
	_assert(FileAccess.file_exists(MANIFEST_PATH), "Missing eclipse_asset_manifest.json")
	var mf_file: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	var mf_raw: String = mf_file.get_as_text() if mf_file != null else ""
	if mf_file != null:
		mf_file.close()
	var mf: Dictionary = JSON.parse_string(mf_raw) as Dictionary
	var assets: Array = mf.get("assets", []) as Array
	_assert(assets.size() == 16, "Expected 16 manifest assets, got %d" % assets.size())
	_assert(float(mf.get("total_size_mb", 99.0)) < 8.0, "Eclipse menu atlases exceeded 8 MB budget")
	for id_req: String in REQUIRED_IDS:
		var found: bool = false
		for a_v: Variant in assets:
			var a: Dictionary = a_v as Dictionary
			if str(a.get("id", "")) == id_req:
				found = true
				var p: String = str(a.get("output_path", ""))
				_assert(ResourceLoader.exists(p), "Missing atlas resource: " + p)
				_assert(load(p) is Texture2D, "Atlas failed to load as Texture2D: " + p)
		_assert(found, "Manifest missing id: " + id_req)

	# 2. Zero hint_screen_texture anywhere under res://shaders/.
	var sdir: DirAccess = DirAccess.open("res://shaders")
	_assert(sdir != null, "Missing res://shaders directory")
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
						var code_line: String = raw_line.split("//")[0]
						_assert(not code_line.contains("hint_screen_texture"), "Forbidden hint_screen_texture in " + sname)
			sname = sdir.get_next()
		sdir.list_dir_end()

	# 3. TitleScreen loads cleanly with EclipseFxController + all 16 flipbooks registered.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["current_level"] = 3
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame

	var fx: EclipseFxController = title.get_eclipse_fx()
	_assert(fx != null, "EclipseFxController missing")
	_assert(fx.get_registered_ids().size() == 16, "Expected 16 registered FX nodes, got %d" % fx.get_registered_ids().size())
	_assert(fx.get_effect_node("torch_flame") != null, "Missing torch_flame node")
	_assert(title.mid_temple_slot.find_child("Fx_torch_flame_R", true, false) != null, "Missing second doorway torch flame")

	# 4. Individual effect toggle API & HIGH / MEDIUM / LOW quality profiles.
	fx.enable_effect("tomb_dust", false)
	_assert(not fx.is_effect_enabled("tomb_dust") and not fx.get_effect_node("tomb_dust").visible, "enable_effect(false) failed")
	fx.enable_effect("tomb_dust", true)
	_assert(fx.is_effect_enabled("tomb_dust") and fx.get_effect_node("tomb_dust").visible, "enable_effect(true) failed")

	fx.apply_quality_profile("low")
	_assert(fx.get_quality_profile() == "low", "Low profile did not apply")
	_assert(not fx.is_effect_enabled("stone_collapse") and not fx.is_effect_enabled("ground_fog"), "Low profile should disable heavy effects")
	_assert(fx.is_effect_enabled("eclipse_sky") and fx.is_effect_enabled("torch_flame"), "Low profile should keep core eclipse + torch")

	fx.apply_quality_profile("high")
	_assert(fx.get_quality_profile() == "high", "High profile did not apply")
	_assert(fx.is_effect_enabled("stone_collapse") and fx.is_effect_enabled("sand_vortex"), "High profile should enable all event layers")

	fx.apply_quality_profile("medium")
	_assert(fx.get_quality_profile() == "medium", "Medium profile did not apply")

	# 5. Parallax depth order includes eclipse sky (0.08x) < ruins (0.20x) < fog (0.48x) < mummy (0.65x) < hunter (0.90x) < arch (1.40x).
	title.set_simulated_cursor_norm(Vector2(1.0, 0.25))
	for _i: int in 40:
		title._process(0.03)
	var ox_sky: float = title.sky_slot.offset_transform_position.x
	var ox_bg: float = title.bg_art.offset_transform_position.x
	var ox_mid: float = title.mid_temple_slot.offset_transform_position.x
	var ox_fog: float = title.fog_slot.offset_transform_position.x
	var ox_mum: float = title.mummy_clip.offset_transform_position.x
	var ox_hun: float = title.hunter_sprite.offset_transform_position.x
	var ox_arch: float = title.layer3_monolith.offset_transform_position.x
	_assert(ox_sky < 0.0 and ox_bg < ox_sky and absf(ox_mid - ox_bg) < 0.01, "Eclipse sky/temple lock invalid")
	_assert(ox_fog < ox_bg and ox_mum < ox_fog and ox_hun < ox_mum and ox_arch < ox_hun, "Parallax depth order invalid")

	# 6. Intro sequence runs & skips cleanly without locking UI.
	var intro: EclipseIntroController = title.get_intro_controller()
	intro.begin(true)
	_assert(intro.active, "Intro failed to begin")
	var mid_st: Dictionary = intro.step(1.2)
	_assert(float(mid_st["veil_alpha"]) > 0.0 and float(mid_st["veil_alpha"]) < 1.0, "Intro veil interpolation invalid")
	intro.skip()
	_assert(not intro.active and intro.completed, "Intro skip failed")

	# 7. NEW GAME shows overwrite confirmation dialog when campaign save exists.
	title._on_new_game_pressed()
	await tree.process_frame
	_assert(title.is_new_game_confirm_visible(), "NEW GAME must show overwrite confirm dialog when save exists")
	_assert(SaveManager.has_campaign_progress(), "Opening confirm dialog must NOT wipe save")
	title.dismiss_new_game_confirm()
	await tree.process_frame
	_assert(not title.is_new_game_confirm_visible(), "Cancel must hide confirm dialog")
	_assert(SaveManager.has_campaign_progress(), "Canceling confirm dialog must preserve save")

	# 8. High/Medium/Low graphics preset round-trips cleanly in SettingsMenu.
	var sm: SettingsMenu = (load("res://ui/settings_menu.tscn") as PackedScene).instantiate() as SettingsMenu
	tree.root.add_child(sm)
	await tree.process_frame
	sm.graphics_opt.selected = 2
	var cs: Dictionary = sm.collect_settings()
	_assert(str(cs.get("graphics_preset", "")) == "high", "SettingsMenu must return high preset for index 2")
	sm.queue_free()
	await tree.process_frame

	title.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup_data

	if _failures.is_empty():
		print("ALL ECLIPSE MENU TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
