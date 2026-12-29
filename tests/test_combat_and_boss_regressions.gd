extends Node
## Regression suite for Iteration 4 combat, boss phases, Z-lane checks, and player state guards.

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

	# 1. Sand Warden Phase 3 sand waves stay active and suppress during stagger.
	var l06: Node = (load("res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn") as PackedScene).instantiate()
	tree.root.add_child(l06)
	for _i: int in 4:
		await tree.process_frame
	if l06.has_method(&"skip_active_comic"):
		l06.call(&"skip_active_comic")
	var warden: BossSandWarden = l06.get("_boss_node") as BossSandWarden
	var p6: JashuPlayer = l06.get("player") as JashuPlayer
	_assert(warden != null and p6 != null, "L06 Sand Warden and player must exist")
	if warden != null and p6 != null:
		warden.engage()
		warden.hp = int(warden.max_hp * 0.25)
		warden._check_phase_or_death()
		_assert(warden.phase == 3, "Burst damage from Phase 1 must jump straight to Phase 3 (got %d)" % warden.phase)
		warden._clear_hazards()
		warden._state = &"stagger"
		warden._state_timer = 1.5
		warden._sand_wave_cooldown = 0.0
		warden._physics_process(0.05)
		_assert(warden._hazards.is_empty(), "Sand Warden must NOT spawn sand waves while staggered")
		warden._state = &"idle"
		warden._sand_wave_cooldown = 0.0
		warden._physics_process(0.05)
		_assert(not warden._hazards.is_empty(), "Sand Warden must continue spawning sand waves in Phase 3")
	l06.queue_free()
	await tree.process_frame

	# 2. Gunship Rig burst damage ratio + smooth drop on gun-parry + Z/Y safety.
	var l10: Node = (load("res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn") as PackedScene).instantiate()
	tree.root.add_child(l10)
	for _i: int in 4:
		await tree.process_frame
	if l10.has_method(&"skip_active_comic"):
		l10.call(&"skip_active_comic")
	var rig: BossGunshipRig = l10.get("_boss_node") as BossGunshipRig
	var p10: JashuPlayer = l10.get("player") as JashuPlayer
	_assert(rig != null and p10 != null, "L10 Gunship Rig and player must exist")
	if rig != null and p10 != null:
		rig.engage()
		var hover_y0: float = rig.global_position.y
		var hover_z0: float = rig.global_position.z
		rig.apply_gun_parry(2.0)
		_assert(rig.global_position.y > BossGunshipRig.STUNNED_Y + 0.5 or rig.global_position.z < BossGunshipRig.STUNNED_Z - 0.5, "Gunship gun-parry must drop smoothly instead of snapping instantly (y=%.2f z=%.2f vs hover %.2f/%.2f)" % [rig.global_position.y, rig.global_position.z, hover_y0, hover_z0])
		rig._state = &"hover"
		rig.phase = 1
		rig.global_position = Vector3(300.0, 4.2, -4.0)
		p10.global_position = Vector3(300.0, 0.2, -4.0)
		var hp_pre: int = p10.hp
		rig._attack_cooldown = 0.0
		rig._physics_process(0.02)
		_assert(p10.hp == hp_pre, "Gunship Phase 1 burst must NOT hit player on Layer 2 (Z=-4.0)")
	l10.queue_free()
	await tree.process_frame

	# 3. Duelist Z-lane safety + Jashu dead-state & mind-room guards.
	var l12: Node = (load("res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn") as PackedScene).instantiate()
	tree.root.add_child(l12)
	for _i: int in 4:
		await tree.process_frame
	if l12.has_method(&"skip_active_comic"):
		l12.call(&"skip_active_comic")
	var rashid: BossDuelist = l12.get("_boss_node") as BossDuelist
	var p12: JashuPlayer = l12.get("player") as JashuPlayer
	_assert(rashid != null and p12 != null, "L12 Rashid and player must exist")
	if rashid != null and p12 != null:
		rashid.engage()
		rashid.global_position = Vector3(p12.global_position.x + 1.0, 0.2, 0.0)
		p12.active_lane = 1
		p12.global_position.z = -4.0
		var hp_before: int = p12.hp
		rashid._state = &"windup"
		rashid._state_timer = 0.0
		rashid._has_dealt_hit = false
		rashid._physics_process(0.05)
		_assert(p12.hp == hp_before, "Duelist strike must NOT hit Layer 2 player (Z=-4.0)")

		# Dead-state action guards on Jashu.
		p12._is_dead = true
		p12.ammo_mag = 6
		p12._fire_cooldown = 0.0
		p12._is_reloading = true
		p12._reload_timer = 0.01
		p12.request_shoot()
		p12.request_dodge()
		p12.request_parry()
		p12._tick_timers(0.05)
		_assert(p12.ammo_mag == 6, "Dead Jashu must not fire ammo")
		_assert(p12._dodge_timer <= 0.0 and p12._parry_timer <= 0.0, "Dead Jashu must not dodge or parry")
		_assert(p12._is_reloading, "Reload timer must not complete while Jashu is dead")
		p12._is_dead = false
		p12._is_reloading = false
		p12._in_mind_room = true
		p12.request_shoot()
		_assert(p12.ammo_mag == 6, "Jashu must not shoot while inside Mind Room")
	l12.queue_free()
	await tree.process_frame

	# 4. Iteration 6: wired animation strips, ledge cap region crop, exit prop grounding, L02 sign/touch checks.
	var kf: KnifeFlanker = (load("res://scenes/enemies/knife_flanker.tscn") as PackedScene).instantiate() as KnifeFlanker
	tree.root.add_child(kf)
	await tree.process_frame
	_assert(kf.sprite.sprite_frames.has_animation(&"windup") and kf.sprite.sprite_frames.get_frame_count(&"windup") == 4, "KnifeFlanker windup must use 4-frame windup strip")
	kf.queue_free()

	var sg: SaboteurGrenadier = (load("res://scenes/enemies/saboteur_grenadier.tscn") as PackedScene).instantiate() as SaboteurGrenadier
	tree.root.add_child(sg)
	await tree.process_frame
	_assert(sg.sprite.sprite_frames.has_animation(&"throw_windup") and sg.sprite.sprite_frames.get_frame_count(&"throw_windup") == 4, "SaboteurGrenadier throw_windup must use 4-frame windup strip")
	sg.queue_free()

	var l16: Node = (load("res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn") as PackedScene).instantiate()
	tree.root.add_child(l16)
	for _i: int in 4:
		await tree.process_frame
	if l16.has_method(&"skip_active_comic"):
		l16.call(&"skip_active_comic")
	var kareem_boss: BossDuelist = l16.get("_boss_node") as BossDuelist
	if kareem_boss != null:
		_assert(kareem_boss.sprite.sprite_frames.has_animation(&"walk") and kareem_boss.sprite.sprite_frames.get_frame_count(&"walk") == 4, "Boss Kareem walk must use 4-frame walk strip")
	var l16_balc: Sprite3D = l16.find_child("*_BalconySprite", true, false) as Sprite3D
	_assert(l16_balc != null and l16_balc.region_enabled and l16_balc.region_rect.position.y > 100.0, "Ancient ledge balcony sprite must crop transparent top padding")
	l16.queue_free()
	await tree.process_frame

	var l07: Node = (load("res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn") as PackedScene).instantiate()
	tree.root.add_child(l07)
	for _i: int in 4:
		await tree.process_frame
	var exit_arch: Node3D = l07.find_child("LevelExitArch", true, false) as Node3D
	_assert(exit_arch != null and absf(exit_arch.global_position.y - 1.45) < 0.05, "L07 escape van must rest on 0.35m deck (got %.2f)" % (exit_arch.global_position.y if exit_arch != null else -1.0))
	var khaled_n: Node = l07.find_child("NPC_Khaled_*", true, false)
	var khaled_sp: AnimatedSprite3D = khaled_n.find_children("*", "AnimatedSprite3D", true, false)[0] as AnimatedSprite3D if khaled_n != null else null
	_assert(khaled_sp != null and khaled_sp.sprite_frames.get_frame_count(&"idle") == 4, "L07 Khaled idle must use 4-frame tea strip")
	l07.queue_free()
	await tree.process_frame

	var l02: Node = (load("res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn") as PackedScene).instantiate()
	tree.root.add_child(l02)
	for _i: int in 4:
		await tree.process_frame
	var l02_balc: Sprite3D = l02.find_child("GalleryHighShelfBalcony", true, false) as Sprite3D
	_assert(l02_balc != null and l02_balc.region_enabled and l02_balc.region_rect.position.y > 100.0, "L02 GalleryHighShelfBalcony must crop transparent top padding")
	var crate_sign: Node3D = l02.find_child("CrateSign", true, false) as Node3D
	var final_sign: Node3D = l02.find_child("FinalScanSign", true, false) as Node3D
	_assert(crate_sign != null and crate_sign.global_position.y >= 2.10, "L02 CrateSign must sit above Jashu's head")
	_assert(final_sign != null and final_sign.global_position.y >= 2.20, "L02 FinalScanSign must sit above Jashu's head")
	l02.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("TEST_COMBAT_AND_BOSS_REGRESSIONS PASS (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("TEST_COMBAT_AND_BOSS_REGRESSIONS FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
