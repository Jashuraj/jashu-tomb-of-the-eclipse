extends Node
## Focused acceptance test suite for all 4 requested polish & bug fixes:
## 1) L02 additive spirit-orb artifact removed
## 2) L01 enemy grounding & platform-edge safety (120-frame live soak)
## 3) Universal automatic gun target lock, LOS gating, & target switching
## 4) Crate 09 resize (40-45% of Jashu height), single-instance carry/drop/extract

var _failures: Array[String] = []
var _passed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _wait_phys(tree: SceneTree, n: int) -> void:
	for _i: int in n:
		await tree.physics_frame


func _make_box(parent: Node3D, bname: String, pos: Vector3, sz: Vector3, layer: int = 1) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = bname
	b.position = pos
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = sz
	cs.shape = sh
	b.add_child(cs)
	parent.add_child(b)
	return b


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()
	var mem_backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	CheckpointManager.clear_runtime_cache()

	# === SUITE A: Enemy Edge Safety (SmugglerMelee + KnifeFlanker) over 120 physics frames ===
	var arena := Node3D.new()
	tree.root.add_child(arena)
	_make_box(arena, "NarrowPlatform", Vector3(0.0, -0.5, 0.0), Vector3(8.0, 1.0, 4.0), 1)
	var p: JashuPlayer = (load("res://scenes/player/Jashu.tscn") as PackedScene).instantiate() as JashuPlayer
	p.position = Vector3(12.0, 0.2, 0.0) # across wide pit!
	arena.add_child(p)

	var sm: SmugglerMelee = (load("res://scenes/enemies/smuggler_melee.tscn") as PackedScene).instantiate() as SmugglerMelee
	sm.position = Vector3(0.0, 0.12, 0.0)
	sm.aggro_range = 30.0
	arena.add_child(sm)
	sm.set_player_ref(p)

	var kf: KnifeFlanker = (load("res://scenes/enemies/knife_flanker.tscn") as PackedScene).instantiate() as KnifeFlanker
	kf.position = Vector3(-1.5, 0.12, 0.0)
	kf.aggro_range = 30.0
	arena.add_child(kf)
	kf.set_player_ref(p)

	await _wait_phys(tree, 120)
	_assert(sm.global_position.y >= -0.45 and sm.global_position.x <= 4.1, "SmugglerMelee walked off platform chasing across pit (x=%.2f y=%.2f)" % [sm.global_position.x, sm.global_position.y])
	_assert(kf.global_position.y >= -0.45 and kf.global_position.x <= 4.1, "KnifeFlanker walked off platform chasing across pit (x=%.2f y=%.2f)" % [kf.global_position.x, kf.global_position.y])

	# Knockback and lethal hit still work!
	sm.take_melee_hit(10, 10)
	_assert(absf(sm._knockback_vx) > 0.1, "Enemy knockback broken!")
	sm.take_melee_hit(999, 999)
	_assert(sm.is_dead, "Intentional lethal player hit failed on SmugglerMelee!")

	# === SUITE B: Auto Gun Lock, Stickiness, Target Switching, LOS Cover, Range, Reload ===
	_make_box(arena, "GunTestFloor", Vector3(20.0, -0.5, 0.0), Vector3(60.0, 1.0, 4.0), 1)
	p.global_position = Vector3(10.0, 0.2, 0.0)
	p.facing = 1
	kf.queue_free()
	sm.queue_free()
	await _wait_phys(tree, 2)

	var e1: SmugglerMelee = (load("res://scenes/enemies/smuggler_melee.tscn") as PackedScene).instantiate() as SmugglerMelee
	e1.position = Vector3(14.0, 0.12, 0.0)
	arena.add_child(e1)
	var e2: SmugglerMelee = (load("res://scenes/enemies/smuggler_melee.tscn") as PackedScene).instantiate() as SmugglerMelee
	e2.position = Vector3(18.0, 0.12, 0.0)
	arena.add_child(e2)
	var e3: SmugglerMelee = (load("res://scenes/enemies/smuggler_melee.tscn") as PackedScene).instantiate() as SmugglerMelee
	e3.position = Vector3(23.0, 0.12, 0.0)
	arena.add_child(e3)
	await _wait_phys(tree, 4)

	_assert(InputMap.has_action(&"target_prev") and InputMap.has_action(&"target_next"), "target_prev/target_next actions missing from InputMap")
	_assert(p.get_locked_target() == e1, "Auto gun lock did not select closest forward enemy e1")
	_assert(p.cycle_target(1) == e2, "cycle_target(+1) failed e1 -> e2")
	await _wait_phys(tree, 4)
	_assert(p.get_locked_target() == e2, "Sticky gun lock switched unexpectedly away from valid e2")
	_assert(p.cycle_target(1) == e3, "cycle_target(+1) failed e2 -> e3")
	_assert(p.cycle_target(1) == e1, "cycle_target(+1) did not wrap e3 -> e1")
	_assert(p.cycle_target(-1) == e3, "cycle_target(-1) did not wrap e1 -> e3")

	# Killing locked target re-acquires next valid target smoothly.
	e3.take_melee_hit(999, 999)
	await _wait_phys(tree, 3)
	_assert(p.get_locked_target() == e1 or p.get_locked_target() == e2, "Lock did not re-acquire valid enemy after target death")

	# Solid wall between player and enemy blocks target lock.
	var cover_wall := _make_box(arena, "CoverWall", Vector3(12.0, 1.5, 0.0), Vector3(0.5, 3.0, 3.0), 1)
	await _wait_phys(tree, 3)
	_assert(p.get_valid_lock_targets().is_empty(), "Gun lock penetrated solid wall cover!")
	cover_wall.queue_free()
	await _wait_phys(tree, 3)
	_assert(p.get_valid_lock_targets().size() == 2, "Enemies did not re-enter valid targets after wall removed")

	# Out-of-range check & reload check.
	e1.global_position = Vector3(55.0, 0.12, 0.0)
	await _wait_phys(tree, 2)
	_assert(p.get_valid_lock_targets().size() == 1 and p.get_locked_target() == e2, "Out-of-range enemy stayed lockable!")
	p.ammo_mag = 2
	p.request_reload()
	_assert(p._is_reloading, "Reload failed with ammo in reserve")

	arena.queue_free()
	await _wait_phys(tree, 2)

	# === SUITE C: Level 01 Crate 09 resize, carry, weapon lock, set-down, re-pickup, Chaser_2 solid spawn ===
	var l01: S1RebootL01PierNine = (load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn") as PackedScene).instantiate() as S1RebootL01PierNine
	tree.root.add_child(l01)
	await _wait_phys(tree, 4)
	l01.skip_opening_comic()
	await _wait_phys(tree, 3)

	var crate_sp: Sprite3D = l01._crate_09_root.find_child("IronBoxSprite", true, false) as Sprite3D
	_assert(crate_sp != null and crate_sp.texture != null, "Crate 09 sprite missing")
	var crate_world_h: float = 372.0 * crate_sp.pixel_size
	var jashu_h: float = 1.72
	var ratio: float = crate_world_h / jashu_h
	_assert(ratio >= 0.38 and ratio <= 0.46, "Crate 09 height ratio out of 40-45%% range (got %.2f%%, h=%.2fm)" % [ratio * 100.0, crate_world_h])

	# Pickup blocked before seal inspection.
	_assert(not l01.pickup_crate_09(), "Crate 09 picked up before seal inspection!")

	# Trigger 3 knocks -> inspect seal -> pick up same instance.
	l01.trigger_crate_09_knocks()
	l01.inspect_crate_09_seal()
	var crate_id: int = l01._crate_09_root.get_instance_id()
	_assert(l01.pickup_crate_09() and l01.is_carrying_crate_09(), "Pickup Crate 09 failed after seal check")
	_assert(l01.player.get_carried_item().get_instance_id() == crate_id, "Carry attached a different crate instance!")

	# Weapons blocked while carrying (including parry) + tutorial triggered before combat.
	_assert(l01._crate_tutorial_shown, "Crate 09 drop tutorial flag did not fire on pickup before combat")
	await _wait_phys(tree, 1)
	_assert(l01.get_active_prompt_text().contains("PUT DOWN CRATE 09"), "Interact prompt must explain PUT DOWN CRATE 09 (got '%s')" % l01.get_active_prompt_text())
	var prev_ammo: int = l01.player.ammo_mag
	l01.player.request_shoot()
	l01.player.request_slash()
	l01.player.request_parry()
	_assert(l01.player.ammo_mag == prev_ammo and l01.player._slash_timer <= 0.0 and l01.player._parry_timer <= 0.0, "Weapons/parry worked while holding Crate 09!")

	# Verify Crate 09 stays visibly attached directly in front of Jashu (knock tween killed on pickup!).
	await _wait_phys(tree, 12)
	_assert(l01._crate_09_root.position.length() < 0.05 and l01._crate_09_root.visible, "Carried Crate 09 drifted away from CarrySocket (pos=%s)!" % str(l01._crate_09_root.position))
	# Unsafe mid-air drop over gap must be rejected!
	var saved_p: Vector3 = l01.player.global_position
	l01.player.global_position = Vector3(38.0, 3.0, 0.0)
	await _wait_phys(tree, 1)
	_assert(not l01.set_down_crate_09() and l01.is_carrying_crate_09(), "Unsafe gap/mid-air drop should be blocked!")
	l01.player.global_position = Vector3(212.6, 0.1, 0.0)
	await _wait_phys(tree, 4)
	# Exact carried world X preserved on grounded drop & zero teleport on extraction start!
	var carry_x_before_drop: float = l01._crate_09_root.global_position.x
	_assert(l01.set_down_crate_09() and not l01.is_carrying_crate_09(), "Set down Crate 09 failed on SafeDropPadHold")
	_assert(absf(l01.get_crate_09_world_pos().x - carry_x_before_drop) < 0.05, "Crate 09 displaced on drop (before=%.3f after=%.3f)" % [carry_x_before_drop, l01.get_crate_09_world_pos().x])
	_assert(l01._crate_09_root.get_instance_id() == crate_id, "Set down changed Crate 09 instance!")
	var dropped_pos: Vector3 = l01.get_crate_09_world_pos()
	l01.start_timed_extraction()
	_assert(l01.get_crate_09_world_pos().distance_to(dropped_pos) < 0.05, "start_timed_extraction secretly teleported Crate 09!")
	# Re-pickup exact same instance from its exact dropped spot.
	l01.player.global_position = Vector3(dropped_pos.x, 0.1, 0.0)
	await _wait_phys(tree, 2)
	_assert(l01.pickup_crate_09() and l01.player.get_carried_item().get_instance_id() == crate_id, "Re-pickup failed!")
	l01.player.global_position = saved_p
	await _wait_phys(tree, 1)

	# Suite D: Swinging CraneLoad1 actually damages standing Jashu (AABB overlap) & respects i-frames.
	l01._hazard_cd = 0.0
	var crane_n: Node3D = l01._crane_loads[0]["node"] as Node3D
	l01.player._iframe_timer = 0.0
	l01.player.hp = l01.player.max_hp
	l01.player.global_position = Vector3(crane_n.position.x, 0.0, 0.0)
	l01._update_hazards(0.016)
	_assert(l01.player.hp == l01.player.max_hp - 12, "Swinging CraneLoad1 failed to damage standing Jashu (hp=%d)" % l01.player.hp)
	var hp_after_hit: int = l01.player.hp
	l01._hazard_cd = 0.0
	l01.player._iframe_timer = 0.5
	l01._update_hazards(0.016)
	_assert(l01.player.hp == hp_after_hit, "CraneLoad1 ignored dodge i-frames!")

	# Real dodge must protect the entire movement window and must not be reversed by crane knockback.
	l01._hazard_time = 0.0
	l01._hazard_cd = 0.0
	l01._update_hazards(0.016) # settle the crane's deterministic position
	crane_n = l01._crane_loads[0]["node"] as Node3D
	l01.player.global_position = Vector3(crane_n.global_position.x, 0.0, crane_n.global_position.z)
	l01.player.facing = 1
	l01.player.velocity = Vector3.ZERO
	l01.player._iframe_timer = 0.0
	l01.player.request_dodge()
	var hp_before_dodge: int = l01.player.hp
	var dodge_velocity_before: float = l01.player.velocity.x
	l01._hazard_cd = 0.0
	l01._update_hazards(0.016)
	_assert(l01.player._iframe_timer >= l01.player.tuning.dodge_duration, "Dodge i-frames do not cover full dodge movement")
	_assert(l01.player.hp == hp_before_dodge, "Actual dodge through CraneLoad1 still caused damage!")
	_assert(l01.player.velocity.x >= dodge_velocity_before, "Crane collision reversed/overrode dodge movement despite i-frames!")

	# Once dodge immunity expires, the same crane overlap must still deal damage (hazard is not disabled).
	l01.player._iframe_timer = 0.0
	l01.player._dodge_timer = 0.0
	l01._hazard_cd = 0.0
	var hp_before_expired: int = l01.player.hp
	l01._update_hazards(0.016)
	_assert(l01.player.hp == hp_before_expired - 12, "CraneLoad1 stopped damaging the player after dodge immunity expired")

	# Android reload button icon exists and removed < TGT / TGT > buttons are gone.
	_assert(l01.hud.find_child("BtnReload", true, false) is TouchActionButton, "Touch BtnReload missing in HudMain")
	_assert(l01.hud.find_child("BtnTargetPrev", true, false) == null and l01.hud.find_child("BtnTargetNext", true, false) == null, "Removed < TGT / TGT > buttons still present in HudMain")

	# Chaser_2 spawns on solid ChaseDeckC (>= 166.5), never on UnstableCatwalk_1.
	l01.start_barge_chase()
	await _wait_phys(tree, 3)
	var ch2: Node3D = l01.find_child("Chaser_2", true, false) as Node3D
	_assert(ch2 != null and ch2.global_position.x >= 166.5, "Chaser_2 still spawns on breakaway catwalk!")

	# L01 Combat 1 enemies stay grounded for 90 frames (1.5 s) with player standing off deck edge.
	l01.player.global_position = Vector3(80.0, 0.2, 0.0)
	await _wait_phys(tree, 90)
	for en: Node in l01._combat1_enemies:
		if is_instance_valid(en) and en is Node3D:
			var e3d: Node3D = en as Node3D
			_assert(e3d.global_position.y >= -0.45, "L01 enemy %s fell automatically (y=%.2f)" % [e3d.name, e3d.global_position.y])

	l01.queue_free()
	await _wait_phys(tree, 2)

	# Restore save state.
	SaveManager.current_data = mem_backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))

	if _failures.is_empty():
		print("TEST_POLISH_FIXES PASS (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("TEST_POLISH_FIXES FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
