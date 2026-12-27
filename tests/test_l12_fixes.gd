extends Node
## Regression checks for L12 combat fixes, fair boss tuning, grounded sniper perches,
## boss bar distance hiding, spike trap neon bar removal, shield hint, and L13 trap separation.

var _failures: Array[String] = []
var _passed: int = 0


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
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.set_difficulty("medium")

	var l12: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l12)
	for _i: int in 4:
		await tree.process_frame
	l12.skip_active_comic()
	await tree.process_frame

	# 1. Rashid fair HP (260 * 1.65 = 429 on Medium), non-lethal intact, hits land reliably.
	var rashid: BossDuelist = l12.find_child("BossRashid", true, false) as BossDuelist
	_assert(rashid != null, "BossRashid missing in L12")
	if rashid != null:
		_assert(rashid.non_lethal_defeat, "Rashid must remain non-lethal (D04)")
		_assert(rashid.max_hp == 429, "Rashid Medium HP expected 429 (got %d)" % rashid.max_hp)
		_assert(rashid._counter_parry_chance <= 0.20, "Rashid counter parry chance too punishing (%.2f)" % rashid._counter_parry_chance)
		# Move player into arena to engage boss bar (Rashid now fights in final arena).
		l12.player.global_position = Vector3(rashid.global_position.x - 4.0, 0.5, 0.0)
		rashid.engage()
		for _i: int in 4:
			await tree.physics_frame
		_assert(l12.hud.boss_bar_panel.visible, "Boss bar should be visible inside Rashid arena")
		# Moving out to W2 (> 34m away) must hide Rashid boss bar automatically!
		l12.player.global_position = Vector3(134.0, 0.5, 0.0)
		for _i: int in 4:
			await tree.physics_frame
		_assert(not l12.hud.boss_bar_panel.visible, "Rashid boss bar must hide when player is in W2 (>34m away)")
		# Verify melee hit lands and cooldown stays >= 0.
		l12.player.global_position = Vector3(rashid.global_position.x - 1.8, 0.5, 0.0)
		var hp0: int = rashid.hp
		var dmg_landed: bool = false
		for _k: int in 3:
			rashid.take_melee_hit(20, 14)
			if rashid.hp < hp0:
				dmg_landed = true
				break
		_assert(dmg_landed, "Melee hits against Rashid failed to deal damage")
		for _f: int in 60:
			await tree.physics_frame
		_assert(rashid._attack_cooldown >= 0.0, "Rashid _attack_cooldown drifted negative (%.3f)" % rashid._attack_cooldown)

	# 2. Shield enforcer shows clear frontal-block prompt hint.
	var sh: IronWingShield = l12.find_child("w2_l12_e1", true, false) as IronWingShield
	_assert(sh != null, "L12 w2_l12_e1 shield guard missing")
	if sh != null:
		l12.player.global_position = Vector3(sh.global_position.x + float(sh._facing) * 1.5, 0.5, 0.0)
		sh._player = l12.player
		sh.take_melee_hit(20, 10)
		_assert(l12.hud.context_label.text.to_upper().contains("SHIELD") or l12.player._external_prompt.to_upper().contains("SHIELD"), "Shield frontal block did not show flank/parry hint")

	# 3. Elevated sniper perch post extends well below deck_y (no floating stub).
	var post: Node3D = l12.find_child("w2_l12_e3_PerchPost", true, false) as Node3D
	_assert(post != null, "L12 sniper perch post missing")
	if post != null:
		var bottom_y: float = post.global_position.y
		for ch: Node in post.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is BoxMesh:
				bottom_y = post.global_position.y - ((ch as MeshInstance3D).mesh as BoxMesh).size.y * 0.5
		_assert(bottom_y <= -1.0, "Sniper perch post bottom too high (%.2f)" % bottom_y)

	# 4. FloorSpikeTrap has NO neon yellow warn_bar box child.
	var spk: FloorSpikeTrap = l12.find_child("W2_L12_SpikesA", true, false) as FloorSpikeTrap
	_assert(spk != null, "L12 spike trap missing")
	if spk != null:
		var bar_boxes: int = 0
		for ch: Node in spk._spike_rig.get_children():
			if ch is MeshInstance3D:
				bar_boxes += 1
		_assert(bar_boxes == 0, "Spike trap should not have unshaded warn_bar BoxMesh over sprite (got %d)" % bar_boxes)

	# 5. L12 rifle JSON z aligned to -4.0 & L13 grenadier clear of SinaiBlade_1.
	var l12_data: Dictionary = l12.level_data
	for e_raw: Variant in l12_data.get("enemies", []):
		var e: Dictionary = e_raw as Dictionary
		if str(e.get("archetype", "")) == "ironwing_rifle":
			_assert(absf(float(e.get("z", 0.0)) - (-4.0)) < 0.01, "L12 rifle z not aligned to -4.0 (%s)" % str(e.get("id", "")))
	l12.queue_free()
	await tree.process_frame

	var l13_f: FileAccess = FileAccess.open("res://data/season_1_reboot/levels/s1r_l13.json", FileAccess.READ)
	if l13_f != null:
		var l13_d: Dictionary = JSON.parse_string(l13_f.get_as_text()) as Dictionary
		l13_f.close()
		var gx: float = 0.0
		var tx: float = 0.0
		for e_raw: Variant in l13_d.get("enemies", []):
			if str((e_raw as Dictionary).get("id", "")) == "l13_gren_1":
				gx = float((e_raw as Dictionary).get("x", 0.0))
		for t_raw: Variant in l13_d.get("traps", []):
			if str((t_raw as Dictionary).get("id", "")) == "SinaiBlade_1":
				tx = float((t_raw as Dictionary).get("x", 0.0))
		_assert(absf(gx - tx) >= 3.0, "L13 grenadier still overlaps SinaiBlade_1 (%.1f vs %.1f)" % [gx, tx])

	# 6. L04 Shard 1 amber recolor check (R > B strongly on non-transparent center pixels).
	var sh1: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/props/prop_shard_1.png"))
	var sh2: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/props/prop_shard_2.png"))
	_assert(sh1 != null and sh2 != null, "Shard 1 or Shard 2 PNG failed to load")
	if sh1 != null and sh2 != null:
		var s1_warm: int = 0
		var s2_cyan: int = 0
		for y: int in range(0, sh1.get_height(), 4):
			for x: int in range(0, sh1.get_width(), 4):
				var c1: Color = sh1.get_pixel(x, y)
				if c1.a > 0.5 and c1.r > c1.b + 0.25:
					s1_warm += 1
		for y2: int in range(0, sh2.get_height(), 4):
			for x2: int in range(0, sh2.get_width(), 4):
				var c2: Color = sh2.get_pixel(x2, y2)
				if c2.a > 0.5 and c2.b > c2.r + 0.20 and c2.g > c2.r + 0.20:
					s2_cyan += 1
		_assert(s1_warm > 50, "Shard 1 must be amber (warm_px=%d)" % s1_warm)
		_assert(s2_cyan > 50, "Shard 2 must remain cyan (cyan_px=%d)" % s2_cyan)

	SaveManager.current_data = backup
	if _failures.is_empty():
		print("PASS: test_l12_fixes (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAIL: test_l12_fixes (%d passed, %d failed)" % [_passed, _failures.size()])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
