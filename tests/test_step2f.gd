extends Node
## Automated verification suite for Milestone 1, Step 2F playtest fixes.

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var l1: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l1)
	await tree.physics_frame
	await tree.physics_frame

	var p: JashuPlayer = l1.player
	var sp: AnimatedSprite3D = p.get_node("AnimatedSprite3D")

	# 1. Verify slash combo overlapping 4-frame 16 FPS + run 13 FPS + buffering
	_assert(is_equal_approx(sp.sprite_frames.get_animation_speed(&"run"), 13.0), "run must be 13 FPS")
	for s_name: StringName in [&"slash_1", &"slash_2", &"slash_3"]:
		_assert(sp.sprite_frames.get_frame_count(s_name) == 4, "%s must have 4 overlapping frames" % s_name)
		_assert(is_equal_approx(sp.sprite_frames.get_animation_speed(s_name), 16.0), "%s must be 16 FPS" % s_name)

	# 2. Verify point-blank melee kills overlapping Smuggler cleanly (even in attack/red_attack state)
	var sm1: SmugglerMelee = l1.get_node("Enemies/Smuggler_Z3_1") as SmugglerMelee
	var sm1_bars: EnemyBars = sm1.get_node("OverheadBars") as EnemyBars
	_assert(sm1_bars != null and not sm1_bars.visible, "Full-HP out-of-aggro Smuggler bars must start hidden")
	p.global_position = Vector3(sm1.global_position.x - 0.15, 0.2, 0.0)
	p.facing = 1
	p._slash_timer = 0.0
	await tree.physics_frame
	_assert(sm1_bars.visible, "Smuggler bars must show once player enters aggro range")
	sm1.force_start_attack(false)
	p.request_slash()
	_assert(sm1.hp < sm1.max_hp, "Point-blank melee slash MUST hit overlapping Smuggler (hp=%d)" % sm1.hp)
	# Kill completely from red_attack state via repeated point-blank slashes
	sm1.force_start_attack(true)
	for _i: int in 8:
		if sm1.is_dead:
			break
		p._slash_timer = 0.0
		p.request_slash()
	_assert(sm1.is_dead and sm1.hp == 0 and sm1_bars.is_hiding_or_dead(), "Point-blank slashes must kill Smuggler and fade out bars")

	# 3. Verify point-blank pistol shot & Gun Parry hit overlapping Smuggler
	var sm2: SmugglerMelee = l1.get_node("Enemies/Smuggler_Z3_2") as SmugglerMelee
	p.global_position = Vector3(sm2.global_position.x - 0.35, 0.2, 0.0)
	p.facing = 1
	p._fire_cooldown = 0.0
	await tree.physics_frame
	sm2.force_start_attack(true)
	p.request_shoot()
	_assert(not sm2.is_red_unblockable_active(), "Point-blank pistol shot must Gun-Parry red attack")
	for _si: int in 5:
		p._fire_cooldown = 0.0
		p.request_shoot()
	_assert(sm2.is_dead and sm2.hp == 0, "Point-blank pistol shots must kill Smuggler cleanly (hp=%d)" % sm2.hp)

	# 4. Verify quick-tap Shoot auto-targets Layer 2 Rifleman cleanly & kills it
	var rw: IronWingRifle = l1.get_node("Enemies/Rifle_Z3_1") as IronWingRifle
	var rw_bars: EnemyBars = rw.get_node("OverheadBars") as EnemyBars
	_assert(rw_bars != null, "Rifleman must own overhead EnemyBars")
	# Move Jashu in front of Zone 3 sniper (facing right, clear Layer 1 lane)
	p.global_position = Vector3(rw.global_position.x - 6.0, 0.2, 0.0)
	p.facing = 1
	p._aim_snap_target = null
	p.ammo_mag = p.tuning.pistol_mag_size
	p._is_reloading = false
	p._fire_cooldown = 0.0
	p.request_shoot()
	_assert(rw.hp < rw.max_hp and rw_bars.visible, "Quick-tap Shoot must hit facing Layer 2 Rifleman and show bars (hp=%d)" % rw.hp)
	for _si: int in 3:
		p._fire_cooldown = 0.0
		p.request_shoot()
	_assert(rw.is_dead and rw.hp == 0 and rw_bars.is_hiding_or_dead(), "Follow-up pistol shots must kill Layer 2 Rifleman and fade out bars")

	# 5. Verify Zone 3 sniper hint wording
	l1._tut_bg_shown = false
	l1._on_rifle_laser_locked(rw)
	_assert(
		p._context_prompt == "AIM AT BACKGROUND SNIPER & TAP [SHOOT] (F / RIGHT-HAND BUTTON)",
		"Unexpected sniper tutorial prompt: " + p._context_prompt
	)

	# 6. Verify WallRunZone exists at Z2/Z5A/Z5B and triggers wall_run automatically when airborne + moving
	for zname: String in ["WallRunZ2", "WallRunZ5A", "WallRunZ5B"]:
		_assert(l1.has_node("Interactables/" + zname), "Missing WallRunZone: " + zname)
	var wr_z2: WallRunZone = l1.get_node("Interactables/WallRunZ2") as WallRunZone
	p.global_position = Vector3(53.0, 2.2, 0.0)
	p.velocity = Vector3(5.0, 1.0, 0.0)
	p.register_wall_run_zone(wr_z2)
	p._wall_run_surface_available = p._detect_wall_run_panel()
	p._wall_run_cooldown = 0.0
	p._process_horizontal_and_wall_run(0.016, 1.0)
	_assert(p._is_wall_running, "Airborne horizontal move inside WallRunZone must trigger wall_run")
	_assert(is_equal_approx(p.velocity.x, 8.0), "Wall-run speed must lock to 8.0 m/s (got %f)" % p.velocity.x)
	p._refresh_context_prompt()
	_assert(p._context_prompt == "WALL-RUNNING • TAP [JUMP] TO LEAP", "Unexpected wall-run prompt: " + p._context_prompt)

	# 7. Verify slash input buffering chains cleanly
	p._end_wall_run()
	p.unregister_wall_run_zone(wr_z2)
	p.global_position = Vector3(10.0, 0.5, 0.0)
	p._combo_step = 0
	p._combo_reset_timer = 0.0
	p._slash_timer = 0.0
	p.request_slash()
	_assert(p._combo_step == 1, "First slash should be combo step 1")
	p.request_slash()
	_assert(p._slash_buffer_timer > 0.0, "Mid-swing slash must buffer next hit")

	l1.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("ALL STEP 2F TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
