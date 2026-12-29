extends Node
## Regression suite for Iteration 2 traversal, touch HUD, camera bounds, and L01/L02 fixes.

var _passed: int = 0
var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()

	# 1. Layer 7 physics label exists for climbable_ledge.
	_assert(str(ProjectSettings.get_setting("layer_names/3d_physics/layer_7", "")) == "climbable_ledge", "project.godot layer_7 must be named climbable_ledge")

	# 2. Load L01 reboot and test carry-item ledge block, touch drop, camera clamp, and prompt method.
	var l01: Node = (load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn") as PackedScene).instantiate()
	tree.root.add_child(l01)
	for _i: int in 4:
		await tree.process_frame
	if l01.has_method(&"skip_opening_comic"):
		l01.call(&"skip_opening_comic")
	await tree.physics_frame

	var p: JashuPlayer = l01.get("player") as JashuPlayer
	var hud: HudMain = l01.get("hud") as HudMain
	_assert(p != null and hud != null, "L01 player and hud must exist")
	_assert(hud.has_method(&"is_touch_hud_active"), "HudMain must expose is_touch_hud_active()")
	_assert(is_equal_approx(p.camera_min_x, 5.5) and p.camera_max_x > 200.0, "L01 must configure camera bounds")

	# 3. Camera bounds prevent negative void exposure.
	p.global_position = Vector3(-5.0, 0.5, 0.0)
	p.facing = -1
	for _k: int in 40:
		p._update_camera(0.05)
	_assert(p.camera_rig.global_position.x >= 5.4, "Camera must clamp above camera_min_x (got %.2f)" % p.camera_rig.global_position.x)

	# 4. Touch 56x56 dp minimum sizing floor on top-right buttons and custom scale editor.
	var orig_settings: Dictionary = SaveManager.get_settings().duplicate(true)
	var test_settings: Dictionary = orig_settings.duplicate(true)
	test_settings["touch_scale"] = 0.75
	test_settings["hud_style"] = "egyptian"
	test_settings["touch_layout"] = {
		"jump": {"nx": 0.85, "ny": 0.8, "scale": 0.60, "opacity": 0.9},
	}
	hud._apply_hud_settings(test_settings)
	await tree.process_frame
	_assert(hud.settings_btn.custom_minimum_size.x >= 56.0 and hud.settings_btn.custom_minimum_size.y >= 56.0, "settings_btn must be >= 56x56")
	_assert(hud.pause_btn.custom_minimum_size.x >= 56.0 and hud.map_btn.custom_minimum_size.x >= 56.0, "pause/map buttons must be >= 56x56")
	_assert(hud.btn_jump.scale.x >= 0.96, "Custom touch scale 0.60 must clamp up to keep >= 56dp (got %.2f)" % hud.btn_jump.scale.x)
	_assert(hud.btn_jump.size.x * hud.btn_jump.scale.x >= 56.0, "Effective btn_jump width must be >= 56px")
	SaveManager.update_settings(orig_settings)

	# 5. Fallback ledge_corner_transfer animation exists on Jashu.
	_assert(p.sprite.sprite_frames != null and p.sprite.sprite_frames.has_animation(&"ledge_corner_transfer"), "Jashu must have ledge_corner_transfer animation")

	# 6. Ledge hang + touch dodge drop + active_lane sync on back-lane ledge.
	var lg := ClimbableLedge.new()
	lg.ledge_id = "test_back_ledge"
	lg.position = Vector3(12.0, 2.5, -4.0)
	lg.width_m = 4.0
	lg.safe_stand_z = -4.0
	lg.allow_drop = true
	l01.add_child(lg)
	await tree.physics_frame
	_assert(p.attach_to_ledge(lg, 12.0), "attach_to_ledge must succeed on test back ledge")
	_assert(p.active_lane == 1, "attach_to_ledge must sync active_lane to safe_stand_z (got %d)" % p.active_lane)
	# Advance one physics frame past grab frame guard so dodge can drop.
	await tree.physics_frame
	p.request_dodge()
	_assert(not p._is_ledge_hanging, "request_dodge while hanging must trigger controlled drop")
	_assert(p._ledge_regrab_cooldown > 0.0, "Controlled drop must arm regrab cooldown")

	# 7. Carrying an item blocks _try_catch_ledge().
	var dummy_crate := Node3D.new()
	l01.add_child(dummy_crate)
	p.attach_carry_item(dummy_crate)
	p._overlapping_ledges.append(lg)
	p._ledge_regrab_cooldown = 0.0
	_assert(not p._try_catch_ledge(), "_try_catch_ledge must fail while carrying an item")
	p.detach_carry_item()
	dummy_crate.queue_free()

	# 8. Ledge corner transfer interpolates instead of teleporting instantaneously.
	var lg_r := ClimbableLedge.new()
	lg_r.ledge_id = "test_right_ledge"
	lg_r.position = Vector3(17.0, 2.5, 0.0)
	lg_r.width_m = 4.0
	lg_r.safe_stand_z = 0.0
	l01.add_child(lg_r)
	lg.safe_stand_z = 0.0
	lg.position.z = 0.0
	lg.connected_ledge_right = lg_r
	p.attach_to_ledge(lg, 13.7)
	p._transfer_to_connected_ledge(lg_r, 15.25)
	_assert(p._ledge_transfer_active, "Corner transfer must interpolate smoothly, not teleport on frame 0")
	p._process_ledge_hang(0.07)
	_assert(p._ledge_transfer_active and p.global_position.x > 13.7 and p.global_position.x < 15.25, "Mid-transfer X must lie between ledges (got %.2f)" % p.global_position.x)
	p._process_ledge_hang(0.10)
	_assert(not p._ledge_transfer_active and p.get_active_ledge() == lg_r, "Transfer must land cleanly on target ledge")

	# 9. _update_visual_juice must preserve _ledge_visual_y_offset during hang.
	p._ledge_visual_y_offset = -0.35
	p._update_visual_juice(0.016)
	var base_expected: float = JashuPlayer.BOOT_BASELINE_OFFSET_Y + JashuPlayer.BASE_SPRITE_Y * p.sprite.scale.y
	_assert(p.sprite.position.y < base_expected - 0.2, "_update_visual_juice must preserve _ledge_visual_y_offset (got %.3f vs base %.3f)" % [p.sprite.position.y, base_expected])

	# 10. L01 gate visual snap on respawn.
	l01.set("combat1_cleared", true)
	l01.call(&"respawn_at_active_checkpoint")
	var g1: StaticBody3D = l01.get("_deck_combat_gate") as StaticBody3D
	_assert(g1 != null and g1.collision_layer == 0 and g1.position.y >= 6.0, "L01 respawn must snap opened gate Y to 6.2")

	l01.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("TEST_TRAVERSAL_AND_TOUCH_REGRESSIONS PASS (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("TEST_TRAVERSAL_AND_TOUCH_REGRESSIONS FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
