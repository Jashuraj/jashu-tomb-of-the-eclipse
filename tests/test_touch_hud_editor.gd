extends Node

var _fails: Array[String] = []
var _checks: int = 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails.append(msg)
		push_error("FAIL: " + msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var orig_settings: Dictionary = SaveManager.get_settings()

	# 1) SaveManager sanitize clamps invalid values safely.
	var clean: Dictionary = SaveManager.sanitize_touch_layout({
		"dpad": {"nx": -0.5, "ny": 2.0, "scale": 5.0, "opacity": 0.01},
		"btn_jump": {"nx": 0.8, "ny": 0.6, "scale": 1.2, "opacity": 0.9},
		"bad_entry": "not_a_dict",
	})
	_check(clean.has("dpad") and clean.has("btn_jump") and not clean.has("bad_entry"), "sanitize keeps dict entries only")
	_check(is_equal_approx(float(clean["dpad"]["nx"]), 0.05), "nx clamped low")
	_check(is_equal_approx(float(clean["dpad"]["ny"]), 0.95), "ny clamped high")
	_check(is_equal_approx(float(clean["dpad"]["scale"]), 1.60), "scale clamped high")
	_check(is_equal_approx(float(clean["dpad"]["opacity"]), 0.25), "opacity clamped low")

	# 2) TouchHudEditor opens, edits DPAD + Jump, saves to SaveManager.
	var editor := TouchHudEditor.new()
	add_child(editor)
	await get_tree().process_frame
	await get_tree().process_frame
	var wl: Dictionary = editor.get_working_layout()
	_check(wl.size() == 11, "editor tracks all 11 controls (dpad + 8 actions + 2 target)")
	_check(wl.has("dpad") and wl.has("btn_jump") and wl.has("btn_power") and wl.has("btn_tgt_prev"), "expected IDs present")
	editor.set_control_entry_for_test("dpad", 0.16, 0.78, 1.25, 0.92)
	editor.set_control_entry_for_test("btn_jump", 0.82, 0.54, 1.35, 0.65)
	await get_tree().process_frame

	# Capture editor visual proof when not headless.
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null and not img.is_empty():
			img.save_png("res://AI_BRIDGE/VISUAL_REVIEW/touch_hud_editor_preview.png")

	editor._on_save_pressed()
	await get_tree().process_frame
	var after_save: Dictionary = SaveManager.get_settings()
	var tl: Dictionary = after_save.get("touch_layout", {})
	_check(tl.has("dpad") and is_equal_approx(float(tl["dpad"]["nx"]), 0.16), "dpad nx persisted")
	_check(is_equal_approx(float(tl["btn_jump"]["scale"]), 1.35), "btn_jump scale persisted")
	_check(is_equal_approx(float(tl["btn_jump"]["opacity"]), 0.65), "btn_jump opacity persisted")

	# 3) SettingsMenu preserves touch_layout on Save & exposes EditTouchBtn.
	var settings_scn: PackedScene = load("res://ui/settings_menu.tscn") as PackedScene
	var sm := settings_scn.instantiate() as SettingsMenu
	add_child(sm)
	await get_tree().process_frame
	_check(sm.edit_touch_btn != null, "SettingsMenu has EditTouchBtn")
	sm._on_save_pressed()
	await get_tree().process_frame
	var after_sm: Dictionary = SaveManager.get_settings().get("touch_layout", {})
	_check(after_sm.has("dpad") and is_equal_approx(float(after_sm["dpad"]["nx"]), 0.16), "SettingsMenu save preserves touch_layout")

	# 4) PauseMenu exposes EditTouchBtn.
	var pause_scn: PackedScene = load("res://ui/pause_menu.tscn") as PackedScene
	var pm := pause_scn.instantiate() as PauseMenu
	add_child(pm)
	await get_tree().process_frame
	_check(pm.edit_touch_btn != null, "PauseMenu has EditTouchBtn")
	pm.queue_free()
	await get_tree().process_frame

	# 5) HudMain applies custom DPAD + Jump positions and resets cleanly.
	var hud_scn: PackedScene = load("res://ui/hud_main.tscn") as PackedScene
	var hud := hud_scn.instantiate() as HudMain
	add_child(hud)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var dpad_center: Vector2 = hud.dpad_anchor.global_position + hud.dpad_anchor.size * 0.5
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	_check(absf(dpad_center.x - 0.16 * vp_sz.x) <= 6.0, "HudMain moved dpad X (got %.1f expected %.1f)" % [dpad_center.x, 0.16 * vp_sz.x])
	_check(is_equal_approx(hud.btn_jump.scale.x, 1.35), "HudMain scaled btn_jump to 1.35")
	_check(is_equal_approx(hud.btn_jump.modulate.a, 0.65), "HudMain set btn_jump opacity to 0.65")
	hud.queue_free()
	await get_tree().process_frame

	# 6) CultistBrute loads new 4-frame warhammer windup strip cleanly.
	var brute_scn: PackedScene = load("res://scenes/enemies/cultist_brute.tscn") as PackedScene
	if brute_scn != null:
		var brute := brute_scn.instantiate() as CultistBrute
		add_child(brute)
		await get_tree().process_frame
		_check(brute.sprite.sprite_frames.has_animation(&"slam_windup"), "CultistBrute has slam_windup")
		_check(brute.sprite.sprite_frames.get_frame_count(&"slam_windup") == 4, "CultistBrute slam_windup uses 4-frame warhammer strip")
		brute.queue_free()

	# Restore user settings cleanly.
	SaveManager.update_settings(orig_settings)
	await get_tree().process_frame

	if _fails.is_empty():
		print("PASS: test_touch_hud_editor (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("FAIL: test_touch_hud_editor (%d/%d failed): %s" % [_fails.size(), _checks, str(_fails)])
		get_tree().quit(1)
