extends Node
## Regression test for P0 Jashu sprite scale consistency across all animations
## and integration verification for creator-supplied Season 1 assets.

var _passed: int = 0
var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var tree: SceneTree = get_tree()
	# 1. Locked atlas dimensions check
	var sheet_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/player/jashu_sheet.png"))
	_assert(sheet_img != null and sheet_img.get_width() == 2048 and sheet_img.get_height() == 2048, "Locked jashu_sheet.png must stay 2048x2048")

	# 2. Load L05 scene to test Jashu scale with real camera & wall-run geometry
	var lvl: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(lvl)
	for _i: int in 4:
		await tree.process_frame
	lvl.skip_active_comic()
	for _i: int in 3:
		await tree.physics_frame

	var p: JashuPlayer = lvl.player
	var sp: AnimatedSprite3D = p.sprite
	_assert(p.tuning.camera_z_offset == p.tuning.camera_wall_run_z_offset, "Camera z offset must match during wall-run (%.2f vs %.2f)" % [p.tuning.camera_z_offset, p.tuning.camera_wall_run_z_offset])

	# 3. Check EVERY animation state scale stays locked to normalized reference within +/-0.025
	var states: Array[StringName] = [
		&"idle", &"walk", &"run", &"jump", &"fall", &"lane_hop",
		&"wall_run", &"dodge", &"slash_1", &"slash_2", &"slash_3",
		&"shoot_aim", &"parry", &"hurt", &"death",
		&"stone_recall_kneel", &"mind_cast",
		&"ledge_grab", &"ledge_hang", &"ledge_shimmy_left",
		&"ledge_shimmy_right", &"ledge_pull_up", &"ledge_drop", &"ledge_corner_transfer",
	]
	for st: StringName in states:
		_assert(sp.sprite_frames.has_animation(st), "Missing Jashu animation: %s" % String(st))
		p.current_state = st
		p._is_dead = (st == &"death")
		p._visual_scale = Vector2.ONE
		p._visual_scale_vel = Vector2.ZERO
		p._update_visual_juice(0.016)
		var norm: float = p.get_visual_norm_scale(st)
		_assert(absf(sp.scale.x - norm) <= 0.025 and absf(sp.scale.y - norm) <= 0.025,
			"State %s scale mismatch: got (%.3f, %.3f) expected %.3f" % [String(st), sp.scale.x, sp.scale.y, norm])
	p._is_dead = false

	# 4. Pulse squash must never inflate Jashu beyond +/-2%
	p._pulse_squash(Vector2(0.88, 1.14))
	_assert(p._visual_scale.y <= 1.02 and p._visual_scale.x >= 0.98, "Jump stretch pulse must stay clamped within +/-2%% (got %s)" % str(p._visual_scale))
	p._pulse_squash(Vector2(1.15, 0.85))
	_assert(p._visual_scale.x <= 1.02 and p._visual_scale.y >= 0.98, "Land squash pulse must stay clamped within +/-2%% (got %s)" % str(p._visual_scale))

	# 5. Wall-run mechanic check inside L05
	p.current_state = &"idle"
	p.global_position = Vector3(38.0, 1.4, 0.0)
	p.velocity = Vector3(7.0, 0.0, 0.0)
	var wr_ok: bool = p._detect_wall_run_panel()
	_assert(wr_ok, "Wall-run panel detection must remain intact at L05 BentSteepWall")

	# 6. Integrated creator assets exist and load
	var required_assets: Array[String] = [
		"res://assets/comics/season_1/level_09/opening_02.webp",
		"res://assets/textures/backgrounds/bg_l11_nile_barge_day.png",
		"res://assets/sprites/props/prop_museum_statue_erased.png",
		"res://assets/sprites/props/prop_mine_timber_post.png",
		"res://assets/sprites/props/prop_claw_marks_wall_decal.png",
		"res://assets/sprites/props/prop_wrapped_figure_mural.png",
		"res://assets/sprites/props/prop_desert_camp_tent.png",
		"res://assets/sprites/props/prop_vision_golden_cup.png",
		"res://assets/sprites/enemies/boss_kareem_walk_strip.png",
		"res://assets/sprites/enemies/boss_sand_warden_roar_strip.png",
		"res://assets/sprites/npcs/nour_walk_strip.png",
		"res://assets/sprites/npcs/khaled_tea_strip.png",
	]
	for ap: String in required_assets:
		_assert(ResourceLoader.exists(ap), "Missing integrated creator asset: %s" % ap)

	# 7. Sand Warden roar strip + Kareem ally walk strip wired cleanly
	var sw: BossSandWarden = (load("res://scenes/enemies/boss_sand_warden.tscn") as PackedScene).instantiate() as BossSandWarden
	tree.root.add_child(sw)
	await tree.process_frame
	_assert(sw.sprite.sprite_frames.has_animation(&"roar") and sw.sprite.sprite_frames.get_frame_count(&"roar") == 4, "Sand Warden must load 4-frame roar strip")
	sw.queue_free()

	var l15: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l15)
	await tree.process_frame
	var kareem_has_walk: bool = false
	for a: Dictionary in l15._allies:
		var ksp: AnimatedSprite3D = a["sprite"] as AnimatedSprite3D
		if ksp != null and ksp.sprite_frames.has_animation(&"walk") and ksp.sprite_frames.get_frame_count(&"walk") == 4:
			kareem_has_walk = true
	_assert(kareem_has_walk, "L15 Kareem ally must load 4-frame walk strip")
	l15.queue_free()
	lvl.queue_free()

	if _failures.is_empty():
		print("PASS: test_jashu_scale_consistency (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAIL: test_jashu_scale_consistency (%d passed, %d failed)" % [_passed, _failures.size()])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
