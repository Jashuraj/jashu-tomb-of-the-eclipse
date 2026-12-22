extends Node
## Headless contract verification test suite for Milestone 1, Step 1.

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	# 1. Project settings invariants
	_assert(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "gl_compatibility", "renderer must be gl_compatibility")
	_assert(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc") == true, "import_etc2_astc must be true")
	_assert(ProjectSettings.get_setting("display/window/size/viewport_width") == 1280, "viewport_width must be 1280")
	_assert(ProjectSettings.get_setting("display/window/size/viewport_height") == 720, "viewport_height must be 720")
	_assert(ProjectSettings.get_setting("display/window/stretch/mode") == "canvas_items", "stretch mode must be canvas_items")
	_assert(ProjectSettings.get_setting("display/window/stretch/aspect") == "expand", "stretch aspect must be expand")
	_assert(ProjectSettings.get_setting("display/window/handheld/orientation") == DisplayServer.SCREEN_SENSOR_LANDSCAPE, "orientation must be sensor_landscape")

	# 2. Public spoiler-free branding check
	_assert(GameManager.GAME_TITLE == "JASHU: TOMB OF THE ECLIPSE", "wrong GAME_TITLE")
	_assert(GameManager.get_season_public_title(1) == "The Second Crown", "wrong S1 title")
	_assert(GameManager.get_season_public_title(2) == "Forty-Seven Days", "wrong S2 public title")
	_assert(GameManager.get_season_public_title(3) == "Twelve Hours of Silence", "wrong S3 title")

	# 3. TuningConfig resource values
	var cfg: TuningConfig = load("res://resources/tuning_config.tres")
	_assert(cfg != null, "tuning_config.tres failed to load")
	_assert(is_equal_approx(cfg.coyote_time, 0.10), "coyote_time != 0.10")
	_assert(is_equal_approx(cfg.jump_buffer, 0.10), "jump_buffer != 0.10")
	_assert(is_equal_approx(cfg.parry_window, 0.20), "parry_window != 0.20")
	_assert(cfg.pistol_mag_size == 12 and cfg.pistol_max_reserve == 36, "ammo constants mismatch")

	# 4. Instantiate full test_room.tscn
	var room_scene: PackedScene = load("res://scenes/levels/test_room.tscn")
	_assert(room_scene != null, "test_room.tscn failed to load")
	var room: Node = room_scene.instantiate()
	tree.root.add_child(room)
	await tree.process_frame
	await tree.physics_frame

	var player: JashuPlayer = room.get_node("Jashu")
	var hud: HudMain = room.get_node("HudMain")
	var sprite: AnimatedSprite3D = player.get_node("AnimatedSprite3D")
	var cam: Camera3D = player.get_node("CameraRig/Camera3D")

	# 5. Sprite3D & Camera3D invariants
	_assert(sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Sprite3D alpha_cut must be ALPHA_CUT_DISCARD")
	_assert(sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "Sprite3D must cast shadow")
	_assert(is_equal_approx(sprite.pixel_size, 0.008), "Sprite3D pixel_size must be 0.008")
	_assert(is_equal_approx(cam.fov, 42.0), "Camera3D FOV must be 42.0")
	_assert(is_equal_approx(player.global_position.z, 0.0), "Player must start on Z=0.0 lane")

	# 6. HUD non-interactive MOUSE_FILTER_IGNORE & F4 toggle & >=56dp non-overlapping buttons
	var safe_hud: MarginContainer = hud.get_node("SafeAreaHUD")
	_assert(safe_hud.mouse_filter == Control.MOUSE_FILTER_IGNORE, "SafeAreaHUD must use MOUSE_FILTER_IGNORE")
	for path: String in [
		"RootVBox", "RootVBox/TopRow", "RootVBox/TopRow/TopLeft", "RootVBox/TopRow/SpacerLeft",
		"RootVBox/TopRow/TopCenterBanner", "RootVBox/TopRow/SpacerRight", "RootVBox/TopRow/TopRight",
		"RootVBox/MidSpacer", "RootVBox/BottomArea", "RootVBox/BottomArea/TouchControls",
		"RootVBox/BottomArea/TouchControls/ActionArc",
	]:
		var n: Control = safe_hud.get_node(path)
		_assert(n.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s must use MOUSE_FILTER_IGNORE" % path)

	var touch_root: Control = safe_hud.get_node("RootVBox/BottomArea/TouchControls")
	_assert(not touch_root.visible, "TouchControls should start hidden on PC")
	GameManager.toggle_touch_hud_override()
	await tree.process_frame
	_assert(touch_root.visible, "F4 override must show TouchControls on PC")
	var action_arc: Control = safe_hud.get_node("RootVBox/BottomArea/TouchControls/ActionArc")
	_assert(hud.find_children("*", "VirtualJoystick", true, false).is_empty(), "VirtualJoystick must be completely removed")
	_assert(hud.get_node_or_null("SafeAreaHUD/RootVBox/BottomArea/TouchControls/JoystickAnchor") == null, "JoystickAnchor must be removed")
	var dpad_anchor: Control = safe_hud.get_node("RootVBox/BottomArea/TouchControls/DirectionPadAnchor")
	var dpad: TouchDirectionPad = dpad_anchor.get_node("DirectionPad") as TouchDirectionPad
	var btn_left: Control = dpad.get_node("BtnLeft") as Control
	var btn_right: Control = dpad.get_node("BtnRight") as Control
	_assert(dpad_anchor.mouse_filter == Control.MOUSE_FILTER_IGNORE, "DirectionPadAnchor must ignore mouse")
	_assert(dpad.mouse_filter == Control.MOUSE_FILTER_STOP, "DirectionPad must stop mouse")
	_assert(btn_left.size.x >= 84.0 and btn_left.size.y >= 84.0, "BtnLeft must be >=84x84 dp")
	_assert(btn_right.size.x >= 84.0 and btn_right.size.y >= 84.0, "BtnRight must be >=84x84 dp")
	_assert(not Rect2(btn_left.position, btn_left.size).intersects(Rect2(btn_right.position, btn_right.size)), "BtnLeft and BtnRight must not overlap")
	_assert(action_arc.get_node_or_null("BtnParry") != null, "BtnParry must exist in ActionArc")

	# Direct-action digital press & seamless thumb-slide LEFT -> RIGHT -> release
	var dpad_rect: Rect2 = dpad.get_global_rect()
	var left_pt := Vector2(dpad_rect.position.x + 28.0, dpad_rect.position.y + 42.0)
	var right_pt := Vector2(dpad_rect.position.x + dpad_rect.size.x - 28.0, dpad_rect.position.y + 42.0)
	var ev_down := InputEventScreenTouch.new()
	ev_down.index = 7
	ev_down.pressed = true
	ev_down.position = left_pt
	dpad._input(ev_down)
	_assert(is_equal_approx(Input.get_axis(&"move_left", &"move_right"), -1.0), "LEFT button must drive -1.0 digital input")
	var ev_drag := InputEventScreenDrag.new()
	ev_drag.index = 7
	ev_drag.position = right_pt
	dpad._input(ev_drag)
	_assert(is_equal_approx(Input.get_axis(&"move_left", &"move_right"), 1.0), "Thumb-slide to RIGHT must switch instantaneously to +1.0")
	var ev_up := InputEventScreenTouch.new()
	ev_up.index = 7
	ev_up.pressed = false
	ev_up.position = right_pt
	dpad._input(ev_up)
	_assert(is_equal_approx(Input.get_axis(&"move_left", &"move_right"), 0.0), "Lifting thumb must stop horizontal input")

	var btn_rects: Array[Rect2] = []
	for child: Node in action_arc.get_children():
		var c: Control = child as Control
		_assert(c.size.x >= 56.0 and c.size.y >= 56.0, "%s must be >=56x56 dp" % c.name)
		var r := Rect2(c.position, c.size)
		for prev: Rect2 in btn_rects:
			_assert(not r.intersects(prev), "Touch buttons overlap: %s (%s vs %s)" % [c.name, str(r), str(prev)])
		btn_rects.append(r)
	GameManager.toggle_touch_hud_override()
	await tree.process_frame
	_assert(not touch_root.visible, "Second F4 toggle must hide TouchControls")

	# 7. Signals update HUD without polling
	var pre_gold: int = player.gold
	player.add_gold(125)
	player.apply_damage(20)
	player.adjust_lucidity(-15)
	await tree.process_frame
	var gold_lbl: Label = safe_hud.get_node("RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/GoldGroup/GoldLabel")
	var hp_bar: ProgressBar = safe_hud.get_node("RootVBox/TopRow/TopLeft/HBox/BarsVBox/HealthBar")
	var luc_bar: ProgressBar = safe_hud.get_node("RootVBox/TopRow/TopLeft/HBox/BarsVBox/LucidityRow/LucidityBar")
	var ammo_lbl: Label = safe_hud.get_node("RootVBox/TopRow/TopRight/RightVBox/AmmoLabel")
	_assert(gold_lbl.text == "GOLD: %d" % (pre_gold + 125), "GoldLabel mismatch: " + gold_lbl.text)
	player.request_shoot()
	await tree.process_frame
	_assert(is_equal_approx(hp_bar.value, 80.0), "HealthBar mismatch: %f" % hp_bar.value)
	_assert(is_equal_approx(luc_bar.value, 85.0), "LucidityBar mismatch: %f" % luc_bar.value)
	_assert(ammo_lbl.text.begins_with("11/36"), "AmmoLabel mismatch: " + ammo_lbl.text)

	# 8. Hit-stop resets Engine.time_scale using ignore_time_scale = true
	GameManager.trigger_hit_stop(0.05, 0.05)
	_assert(Engine.time_scale < 0.2, "Hit-stop did not lower Engine.time_scale")
	await tree.create_timer(0.18, true, false, true).timeout
	_assert(is_equal_approx(Engine.time_scale, 1.0), "Hit-stop left Engine.time_scale stuck at %f" % Engine.time_scale)

	# 9. Verify SaveManager round-trip using a temporary path
	var test_save: String = "user://_test_step1_save.json"
	var sd: Dictionary = SaveManager.create_default_save_data()
	sd["gold_banked"] = 350
	_assert(SaveManager.save_game(sd, test_save) == OK, "SaveManager.save_game failed")
	var loaded: Dictionary = SaveManager.load_game(test_save)
	_assert(int(loaded.get("gold_banked", 0)) == 350, "SaveManager round-trip failed")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save))

	room.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("ALL STEP 1 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
