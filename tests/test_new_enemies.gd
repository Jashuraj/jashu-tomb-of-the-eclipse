extends Node
## Automated verification suite for the 5 new Season 1 regular enemy archetypes:
## KnifeFlanker, BreacherShotgun, CultistBrute, SaboteurGrenadier, ScarabSwarm.

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _check_sprite_rules(en: Node3D, label: String) -> void:
	var sp: AnimatedSprite3D = en.get_node("AnimatedSprite3D") as AnimatedSprite3D
	_assert(sp != null, label + " missing AnimatedSprite3D")
	if sp == null:
		return
	_assert(sp.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, label + " must use ALPHA_CUT_DISCARD")
	_assert(sp.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, label + " must cast shadow")
	_assert(is_equal_approx(sp.pixel_size, 0.008), label + " pixel_size must be 0.008")
	_assert(en.is_in_group(&"enemy"), label + " must be in enemy group")


func _check_atlas_and_meta(unit_name: String, expected_cell: int) -> void:
	var png_path: String = "res://assets/sprites/enemies/%s_sheet.png" % unit_name
	var meta_path: String = "res://assets/sprites/enemies/%s_sheet_meta.json" % unit_name
	_assert(ResourceLoader.exists(png_path), "Missing atlas: " + png_path)
	_assert(FileAccess.file_exists(meta_path), "Missing meta: " + meta_path)
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path(png_path))
	_assert(img != null and img.get_width() == 2048 and img.get_height() == 1024, unit_name + " atlas must be 2048x1024")
	var mf: FileAccess = FileAccess.open(meta_path, FileAccess.READ)
	if mf != null:
		var parsed: Variant = JSON.parse_string(mf.get_as_text())
		mf.close()
		_assert(typeof(parsed) == TYPE_DICTIONARY and int(parsed.get("frame_size", 0)) == expected_cell, unit_name + " frame_size mismatch")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	# 1. Verify all 5 packed atlases & metadata
	_check_atlas_and_meta("knife_flanker", 256)
	_check_atlas_and_meta("breacher_shotgun", 256)
	_check_atlas_and_meta("cultist_brute", 320)
	_check_atlas_and_meta("saboteur_grenadier", 256)
	_check_atlas_and_meta("scarab_swarm", 256)

	# 2. Spawn minimal ground + dummy Jashu player (no camera -> off-frustum gate check!)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = 1
	var fcs := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(80.0, 1.0, 6.0)
	fcs.shape = fbs
	floor_body.add_child(fcs)
	floor_body.position = Vector3(0.0, -0.5, 0.0)
	tree.root.add_child(floor_body)

	var p: JashuPlayer = (load("res://scenes/player/Jashu.tscn") as PackedScene).instantiate() as JashuPlayer
	p.position = Vector3(0.0, 0.1, 0.0)
	tree.root.add_child(p)
	p.camera.current = false
	await tree.physics_frame

	# 3. KnifeFlanker: flank AI facing, deflect, chunk finisher, lethal <= 40%
	var kf: KnifeFlanker = (load("res://scenes/enemies/knife_flanker.tscn") as PackedScene).instantiate() as KnifeFlanker
	kf.position = Vector3(4.0, 0.1, 0.0)
	tree.root.add_child(kf)
	await tree.physics_frame
	_check_sprite_rules(kf, "KnifeFlanker")
	_assert(kf.max_hp == 75 and kf.max_posture == 55, "KnifeFlanker stats mismatch")
	kf.set_player_ref(p)
	kf._physics_process(0.016)
	_assert(kf._facing == -1 and kf.sprite.flip_h, "KnifeFlanker must face left when player is left")
	kf.global_position.x = -4.0
	kf._physics_process(0.016)
	_assert(kf._facing == 1 and not kf.sprite.flip_h, "KnifeFlanker must face right when player is right")
	kf.force_start_attack(false)
	_assert(kf.try_sword_deflect() and kf._state == &"stagger", "KnifeFlanker slash must be deflectable")
	_assert(kf.execute_finisher() and not kf.is_dead and kf.hp > 0, "Full-HP KnifeFlanker finisher must deal chunk damage")
	kf.hp = 20
	kf._state = &"stagger"
	kf.posture = kf.max_posture
	_assert(kf.execute_finisher() and kf.is_dead, "Low-HP KnifeFlanker finisher must execute")
	kf.queue_free()

	# 4. BreacherShotgun: off-camera gate, telegraph, 2-shot reload, Gun-Parry, chunk finisher
	var bs: BreacherShotgun = (load("res://scenes/enemies/breacher_shotgun.tscn") as PackedScene).instantiate() as BreacherShotgun
	bs.position = Vector3(6.0, 0.1, 0.0)
	tree.root.add_child(bs)
	await tree.physics_frame
	_check_sprite_rules(bs, "BreacherShotgun")
	_assert(bs.max_hp == 105 and bs.max_posture == 75, "BreacherShotgun stats mismatch")
	bs.set_player_ref(p)
	bs._attack_cooldown = 0.0
	bs._physics_process(0.016)
	_assert(bs._state != &"telegraph", "BreacherShotgun must not telegraph off-camera")
	bs._facing = -1
	bs.force_start_telegraph()
	_assert(bs.is_red_unblockable_active(), "BreacherShotgun telegraph must open Gun-Parry window")
	bs._fire_buckshot()
	bs._fire_buckshot()
	bs._state = &"fire_recover"
	bs._state_timer = 0.01
	bs._physics_process(0.05)
	_assert(bs._state == &"reload", "BreacherShotgun must pause to reload after 2 shots")
	bs.apply_gun_parry(2.4)
	_assert(bs.execute_finisher() and not bs.is_dead and bs.hp > 0, "Full-HP Breacher finisher must deal chunk damage")
	bs.take_bullet_hit(999, false)
	_assert(bs.is_dead, "BreacherShotgun must die cleanly")
	bs.queue_free()

	# 5. CultistBrute: light-stagger resistance, red slam line (no box), Gun-Parry, chunk finisher
	var cb: CultistBrute = (load("res://scenes/enemies/cultist_brute.tscn") as PackedScene).instantiate() as CultistBrute
	cb.position = Vector3(5.0, 0.1, 0.0)
	tree.root.add_child(cb)
	await tree.physics_frame
	_check_sprite_rules(cb, "CultistBrute")
	_assert(cb.max_hp == 155 and cb.max_posture == 100, "CultistBrute stats mismatch")
	cb.set_player_ref(p)
	cb.take_melee_hit(10, 40)
	_assert(cb.posture == 20, "CultistBrute must resist light stagger (expected 20, got %d)" % cb.posture)
	cb.force_start_attack(true)
	_assert(cb.is_red_unblockable_active() and cb.has_node("SlamFloorLine") and cb.find_child("RedTelegraphAura", true, false) == null, "CultistBrute red slam must show floor line with zero box aura")
	cb.apply_gun_parry(2.6)
	_assert(cb.execute_finisher() and not cb.is_dead and cb.hp > 0, "Full-HP CultistBrute finisher must deal chunk damage")
	cb.take_melee_hit(999, 0)
	_assert(cb.is_dead, "CultistBrute must die cleanly")
	cb.queue_free()

	# 6. SaboteurGrenadier: off-camera gate, mid-throw bullet drops canister at own feet
	var sg: SaboteurGrenadier = (load("res://scenes/enemies/saboteur_grenadier.tscn") as PackedScene).instantiate() as SaboteurGrenadier
	sg.position = Vector3(7.5, 0.1, 0.0)
	tree.root.add_child(sg)
	await tree.physics_frame
	_check_sprite_rules(sg, "SaboteurGrenadier")
	_assert(sg.max_hp == 80 and sg.max_posture == 50, "SaboteurGrenadier stats mismatch")
	sg.set_player_ref(p)
	sg._attack_cooldown = 0.0
	sg._physics_process(0.016)
	_assert(sg._state != &"throw_windup", "SaboteurGrenadier must not throw off-camera")
	var drop_info: Array = [false, 0.0]
	sg.canister_thrown.connect(func(tx: float, self_drop: bool) -> void:
		drop_info[0] = self_drop
		drop_info[1] = tx
	)
	sg.force_start_throw()
	_assert(sg.is_red_unblockable_active(), "Saboteur mid-throw must expose interrupt window")
	sg.take_bullet_hit(20, false)
	_assert(bool(drop_info[0]) and absf(float(drop_info[1]) - sg.global_position.x) <= 0.1, "Shooting Saboteur mid-throw must drop canister at his feet")
	sg.apply_gun_parry(2.4)
	_assert(sg.execute_finisher() and not sg.is_dead and sg.hp > 0, "Full-HP Saboteur finisher must deal chunk damage")
	sg.take_bullet_hit(999, false)
	_assert(sg.is_dead, "SaboteurGrenadier must die cleanly")
	sg.queue_free()

	# 7. ScarabSwarm: 45 HP, no posture bar, ignores deflect, dies cleanly
	var ss: ScarabSwarm = (load("res://scenes/enemies/scarab_swarm.tscn") as PackedScene).instantiate() as ScarabSwarm
	ss.position = Vector3(3.0, 0.1, 0.0)
	tree.root.add_child(ss)
	await tree.physics_frame
	_check_sprite_rules(ss, "ScarabSwarm")
	_assert(ss.max_hp == 45 and ss.max_posture == 0, "ScarabSwarm stats mismatch")
	_assert(ss._bars != null and ss._bars._posture_hidden, "ScarabSwarm must hide posture bar")
	_assert(not ss.try_sword_deflect(), "ScarabSwarm must ignore blocks/deflects")
	ss.set_player_ref(p)
	ss._physics_process(0.016)
	_assert(ss._facing == -1 and ss.sprite.flip_h, "ScarabSwarm must turn toward Jashu")
	ss.take_melee_hit(45, 0)
	_assert(ss.is_dead, "ScarabSwarm must scatter and die cleanly at 0 HP")
	ss.queue_free()

	# 8. Mummy archetypes: distinct combat cadence, reach, movement and emergence.
	var mummy_specs: Array[Dictionary] = [
		{"variant": &"linen_husk", "windup": 0.44, "speed": 6.5, "vertical": 0.0},
		{"variant": &"tomb_crawler", "windup": 0.30, "speed": 8.6, "vertical": 5.0},
		{"variant": &"khopesh_guardian", "windup": 0.58, "speed": 5.2, "vertical": 0.0},
	]
	for spec: Dictionary in mummy_specs:
		var mummy: MummyEnemy = (load("res://scenes/enemies/mummy_enemy.tscn") as PackedScene).instantiate() as MummyEnemy
		mummy.variant = spec["variant"]
		mummy.position = Vector3(3.0, 0.1, 0.0)
		tree.root.add_child(mummy)
		await tree.physics_frame
		_check_sprite_rules(mummy, "Mummy " + str(spec["variant"]))
		_assert(is_equal_approx(mummy._attack_windup_duration(false), float(spec["windup"])), "Mummy windup mismatch: " + str(spec["variant"]))
		_assert(is_equal_approx(mummy._attack_lunge_speed(), float(spec["speed"])), "Mummy lunge speed mismatch: " + str(spec["variant"]))
		_assert(is_equal_approx(mummy._attack_vertical_impulse(), float(spec["vertical"])), "Mummy movement impulse mismatch: " + str(spec["variant"]))
		mummy._attack_count = 1 if spec["variant"] == &"linen_husk" else (2 if spec["variant"] == &"tomb_crawler" else 3)
		_assert(mummy._should_use_red_attack(), "Mummy unblockable cadence mismatch: " + str(spec["variant"]))
		mummy._attack_count = 0
		mummy.set_player_ref(p)
		mummy.begin_emergence(0.20)
		_assert(mummy._state == &"wake" and mummy.collision_layer == 0, "Mummy emergence must temporarily disable collision")
		await tree.create_timer(0.28).timeout
		_assert(mummy._state == &"idle" and mummy.collision_layer != 0, "Mummy emergence must restore collision and AI")
		mummy.force_start_attack(false)
		_assert(mummy._state == &"windup", "Mummy must enter a readable windup state")
		_assert(mummy.try_sword_deflect() and mummy._state == &"stagger", "Mummy normal attack must remain parryable")
		mummy.queue_free()

	p.queue_free()
	floor_body.queue_free()
	await tree.process_frame
	await tree.process_frame
	CombatDirector.reset()
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if _failures.is_empty():
		print("PASS NEW ENEMIES + MUMMY ARCHETYPES (8/8)")
		tree.quit(0)
	else:
		print("FAIL NEW ENEMIES COUNT=%d" % _failures.size())
		tree.quit(1)
