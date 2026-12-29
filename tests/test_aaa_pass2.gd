extends Node
## Automated verification suite for AAA Overhaul Pass 2:
## Smart CombatDirector slots/separation/tokens, amber & crimson 4-point glints,
## two-stage sniper laser, hit-stop/hit-flash/finishers, and ForegroundParallaxLayer.

const D08Guard := preload("res://tests/_d08_guard.gd")

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	CombatDirector.reset()

	# 1. Verify Level 1 mounts ForegroundParallaxLayer + ambient particles + smart CombatDirector
	var l1: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l1)
	await tree.physics_frame
	await tree.physics_frame

	var fg1: ForegroundParallaxLayer = l1.get_node_or_null("BackdropLayer/ForegroundParallaxLayer") as ForegroundParallaxLayer
	_assert(fg1 != null and fg1.has_node("BiomeAmbientParticles") and fg1.has_node("RainSplashTicks"), "L1 missing ForegroundParallaxLayer or rain splash ticks")

	# CombatDirector slot assignment & separation (>= 0.90 m push)
	var sm1: SmugglerMelee = l1.get_node("Enemies/Smuggler_Z3_1") as SmugglerMelee
	var sm2: SmugglerMelee = l1.get_node("Enemies/Smuggler_Z3_2") as SmugglerMelee
	l1.player.global_position = Vector3(102.0, 0.2, 0.0)
	sm1.global_position = Vector3(100.2, 0.2, 0.0)
	sm2.global_position = Vector3(103.8, 0.2, 0.0)
	var slot1: float = CombatDirector.get_assigned_slot_x(sm1, 102.0)
	var slot2: float = CombatDirector.get_assigned_slot_x(sm2, 102.0)
	_assert(absf(slot1 - slot2) >= 3.2, "Melee slots must separate Left/Right around player (got %.2f vs %.2f)" % [slot1, slot2])

	# Overlap separation force push
	sm2.global_position = Vector3(sm1.global_position.x + 0.30, 0.2, 0.0)
	var push1: float = CombatDirector.get_separation_push(sm1)
	var push2: float = CombatDirector.get_separation_push(sm2)
	_assert(push1 < -0.5 and push2 > 0.5, "Overlapping enemies must receive opposing separation pushes (%.2f, %.2f)" % [push1, push2])

	# Staggered attack tokens (max 2 concurrent + 0.45 s launch offset between attackers)
	CombatDirector.release_attack_token(sm1)
	CombatDirector.release_attack_token(sm2)
	CombatDirector._token_cooldown_timer = 0.0
	_assert(CombatDirector.request_attack_token(sm1), "First enemy must acquire attack token")
	_assert(CombatDirector._token_cooldown_timer >= 0.44, "Acquiring token must trigger 0.45 s launch stagger")
	_assert(not CombatDirector.request_attack_token(sm2), "Second enemy must wait during 0.45 s launch offset")
	CombatDirector._physics_process(0.50)
	_assert(CombatDirector.request_attack_token(sm2), "Second enemy may acquire concurrent token after 0.45 s stagger")
	_assert(CombatDirector.get_active_token_count() == 2, "CombatDirector must allow 2 simultaneous attackers")
	CombatDirector.release_attack_token(sm1)
	CombatDirector.release_attack_token(sm2)

	# 2. Verify zero red box telegraph meshes, crisp 4-point glints & hit-flash
	_assert(sm1.find_child("RedTelegraphAura", true, false) == null, "Smuggler must not have RedTelegraphAura box")
	_assert(sm1.find_child("AmberParryGlint", true, false) != null and sm1.find_child("CrimsonRedGlint", true, false) != null, "Smuggler missing 4-point parry/red glint stars")
	sm1.force_start_attack(false)
	sm1._physics_process(0.20) # Drops timer <= 0.28 s -> reveals amber glint!
	_assert((sm1.get_node("AmberParryGlint") as Node3D).visible, "Amber parry glint must show <= 0.28 s before strike")

	# 3. Verify Perfect Parry breaks posture -> chunk finisher (~55% HP) -> +5 HP & +4 Lucidity, lethal at <=40% HP
	l1.player.hp = 70
	l1.player.lucidity = 80
	l1.player.global_position = Vector3(sm1.global_position.x - 1.2, 0.2, 0.0)
	sm1._deflect_window_open = true
	_assert(sm1.try_sword_deflect(), "Sword parry must deflect open melee attack")
	_assert(sm1.is_staggered_executable(), "Parried enemy must enter executable STAGGERED window")
	sm1._physics_process(0.016)
	_assert((sm1.get_node("ExecutePrompt") as Label3D).visible, "ExecutePrompt indicator must display when staggered")
	_assert(l1.player.try_execute_finisher(), "try_execute_finisher must strike adjacent staggered enemy")
	_assert(not sm1.is_dead and sm1.hp < sm1.max_hp and sm1.hp >= 35, "First finisher on full-HP Smuggler must deal chunk damage (~55%), got hp=%d/%d" % [sm1.hp, sm1.max_hp])
	_assert(l1.player.hp == 75 and l1.player.lucidity == 84, "Finisher must restore +5 HP and +4 Lucidity (got hp=%d luc=%d)" % [l1.player.hp, l1.player.lucidity])
	_assert(l1.player._camera_punch_z < -1.0, "Finisher must punch camera inward")
	sm1.hp = int(sm1.max_hp * 0.38)
	sm1._state = &"stagger"
	sm1.posture = sm1.max_posture
	_assert(l1.player.try_execute_finisher() and sm1.is_dead, "Finisher at <=40% HP must execute lethally")

	# 4. Verify Gun-Parry & white hit-flash + hit-stop clean resolution
	sm2.global_position = Vector3(l1.player.global_position.x + 1.4, 0.2, 0.0)
	sm2.force_start_attack(true)
	_assert((sm2.get_node("CrimsonRedGlint") as Node3D).visible, "Red attack must show 4-point CrimsonRedGlint")
	sm2.apply_gun_parry(2.4)
	_assert(sm2.is_staggered_executable(), "Gun-Parry must open executable STAGGERED window")
	sm2._physics_process(0.016)
	_assert(sm2.sprite.modulate.r > 1.5, "Struck enemy must flash crisp white for 0.08 s")

	await tree.create_timer(0.14, true, false, true).timeout
	_assert(is_equal_approx(Engine.time_scale, 1.0), "Hit-stop must cleanly restore Engine.time_scale to 1.0")

	# 5. Verify two-stage Sniper laser (0.75 amber sweep -> 0.30 crimson lock) & off-screen gate
	var rw: IronWingRifle = l1.get_node("Enemies/Rifle_Z3_1") as IronWingRifle
	l1.player.global_position = Vector3(10.0, 0.2, 0.0)
	l1.player.camera.global_position = Vector3(10.0, 2.5, 11.0)
	rw._cooldown_timer = 0.0
	rw._physics_process(0.016)
	_assert(not rw.is_laser_locking(), "Off-camera sniper must NOT start laser lock")
	# Move camera onto sniper to verify two-stage amber -> crimson progression
	l1.player.global_position = Vector3(rw.global_position.x - 4.0, 0.2, 0.0)
	l1.player.camera.global_position = Vector3(rw.global_position.x - 2.0, 2.5, 11.0)
	await tree.physics_frame
	rw._cooldown_timer = 0.0
	rw._physics_process(0.016)
	_assert(rw.is_laser_locking() and rw._laser_mat.albedo_color.g > 0.5, "Sniper phase 1 laser must sweep amber (got %s)" % rw._laser_mat.albedo_color)
	rw._physics_process(0.80)
	_assert(rw.is_laser_locking() and rw._laser_mat.albedo_color.g < 0.2, "Sniper phase 2 laser must lock bright crimson (got %s)" % rw._laser_mat.albedo_color)
	l1.queue_free()
	await tree.process_frame

	# 6. Verify Boss 1 & Boss 2 have zero red boxes + proper glints, and L2/L3/L5 mount ForegroundParallaxLayer
	var l2_path: String = D08Guard.SAFE_REBOOT_L02_SCENE
	_assert(D08Guard.assert_safe_path(l2_path), "D08 blocked path in AAA pass 2: " + l2_path)
	var l2: Node = (load(l2_path) as PackedScene).instantiate()
	tree.root.add_child(l2)
	await tree.physics_frame
	_assert(l2.has_node("BackdropLayer/ForegroundParallaxLayer/BiomeAmbientParticles"), "L2 missing museum ForegroundParallax dust motes")
	l2.queue_free()
	await tree.process_frame

	var l3: Node = (load("res://scenes/levels/s1_l03_viaduct_chase.tscn") as PackedScene).instantiate()
	tree.root.add_child(l3)
	await tree.physics_frame
	_assert(l3.has_node("BackdropLayer/ForegroundParallaxLayer/BiomeAmbientParticles"), "L3 missing viaduct ForegroundParallax particles")
	l3.queue_free()
	await tree.process_frame

	var l5: LevelBentPyramid = (load("res://scenes/levels/s1_l05_bent_pyramid.tscn") as PackedScene).instantiate() as LevelBentPyramid
	tree.root.add_child(l5)
	await tree.physics_frame
	_assert(l5.has_node("BackdropLayer/ForegroundParallaxLayer/SparseWarmEmbers"), "L5 missing desert ForegroundParallax warm embers")
	var boss1: BossSandWarden = l5.enemies_root.get_node("BossSandWarden") as BossSandWarden
	_assert(boss1.find_child("RedTelegraphAura", true, false) == null and boss1.find_child("AmberParryGlint", true, false) != null, "Boss 1 glint/no-red-box check failed")
	l5.queue_free()
	await tree.process_frame

	var l10: Node = (load("res://scenes/levels/s1_l10_aswan_quarry.tscn") as PackedScene).instantiate()
	tree.root.add_child(l10)
	await tree.physics_frame
	var boss2: Node = l10.get_node("Enemies/BossGunshipRig")
	_assert(boss2.find_child("RedTelegraphAura", true, false) == null and boss2.find_child("MissileRedGlint", true, false) != null, "Boss 2 glint/no-red-box check failed")
	l10.queue_free()
	await tree.process_frame

	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	GameManager.clear_level_run_state()

	if _failures.is_empty():
		print("ALL AAA PASS 2 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
