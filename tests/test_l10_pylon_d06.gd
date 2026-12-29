extends Node
## Focused D06 regression suite:
## - L10 contains zero quarry turrets and a grounded, interactive ArenaPylon_1.
## - Both PC [E] and touch HUD prompt/button paths disable ArenaPylon_1 via l10_power_lever.
## - Disabling ArenaPylon_1 dims the pylon visuals, removes Gunship pylon boost,
##   widens the red-missile parry window, keeps all 3 boss phases & HP intact, and persists across reload.
## - L09 retains its quarry turret mechanics and working l09_turret_ctrl lever.

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: %s" % msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var tree: SceneTree = get_tree()
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.save_game(SaveManager.current_data)
	CheckpointManager.clear_runtime_cache()
	GameManager.clear_level_run_state()

	# --- L09 regression: quarry turrets MUST remain intact ---
	var l09_ps: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn") as PackedScene
	_assert(l09_ps != null, "L09 reboot scene must load")
	var l09: S1RebootLevelBase = l09_ps.instantiate() as S1RebootLevelBase
	tree.root.add_child(l09)
	await tree.process_frame
	await tree.physics_frame
	if l09._comic_active:
		l09.skip_active_comic()
		await tree.process_frame
	_assert(l09._turrets.size() >= 2, "L09 must retain >= 2 quarry turrets per D06 (got %d)" % l09._turrets.size())
	_assert(not bool(l09._turrets[0]["disabled"]), "L09 quarry turret 0 must start armed")
	l09.player.global_position = Vector3(28.0, 0.5, 0.0)
	l09._refresh_contextual_prompt()
	l09.trigger_active_interaction()
	_assert(bool(l09._turrets[0]["disabled"]), "L09 l09_turret_ctrl lever must disable L09 quarry turrets")
	l09.queue_free()
	await tree.process_frame

	# --- L10 D06 verification: zero turrets, grounded pylon, PC + touch + boss boost ---
	var l10_ps: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn") as PackedScene
	_assert(l10_ps != null, "L10 reboot scene must load")
	var l10: S1RebootLevelBase = l10_ps.instantiate() as S1RebootLevelBase
	tree.root.add_child(l10)
	await tree.process_frame
	await tree.physics_frame
	if l10._comic_active:
		l10.skip_active_comic()
		await tree.process_frame

	_assert(l10._turrets.is_empty(), "L10 must have zero quarry turrets (D06)")
	var trap_types: Array = []
	for tr_raw: Variant in (l10.level_data.get("traps", []) as Array):
		trap_types.append(str((tr_raw as Dictionary).get("type", "")))
	_assert(not trap_types.has("turret"), "L10 traps data must not contain turret type (D06)")
	_assert(l10._pylons.has("ArenaPylon_1"), "L10 must build ArenaPylon_1")
	var py_rec: Dictionary = l10._pylons.get("ArenaPylon_1", {}) as Dictionary
	var py_root: Node3D = py_rec.get("root", null) as Node3D
	_assert(py_root != null, "ArenaPylon_1 root node must exist")
	if py_root != null:
		_assert(absf(py_root.position.y - 0.0) <= 0.05, "ArenaPylon_1 must be grounded on deck y=0 (got %.3f)" % py_root.position.y)
		var mast: Sprite3D = py_rec.get("sprite", null) as Sprite3D
		_assert(mast != null and mast.texture != null, "ArenaPylon_1 must use authored relay texture, not placeholder cube")
		_assert(py_root.find_child("ArenaPylon_1_RelayBeam", true, false) != null, "ArenaPylon_1 must expose relay beam node")
		_assert((py_rec.get("beam", null) as MeshInstance3D).visible, "ArenaPylon_1 relay beam must start visible")
		_assert(py_root.find_child("ArenaPylon_1_OfflineDot", true, false) == null, "ArenaPylon_1 must not show hard offline dot sphere")
		_assert(l10.find_child("IgnitionCue", true, false) == null, "Checkpoints must not show floating IgnitionCue circle")
		var start_halos: Array = py_rec.get("halos", []) as Array
		_assert(start_halos.size() == 2 and (start_halos[0] as MeshInstance3D).visible, "ArenaPylon_1 soft lantern halos must start visible")
	_assert(not bool(py_rec.get("disabled", true)), "ArenaPylon_1 must start powered")

	# Confirm Gunship Rig boss starts alive with full HP, 3-phase ratios, and pylon support active.
	var boss: BossGunshipRig = l10._boss_node as BossGunshipRig
	_assert(boss != null, "L10 BossGunshipRig must exist")
	var init_hp: int = boss.hp
	_assert(not boss.is_dead and boss.pylon_support_active, "Gunship must start alive with pylon_support_active=true")
	boss.force_red_missile_telegraph()
	var powered_parry_s: float = boss._state_timer
	_assert(is_equal_approx(powered_parry_s, 1.25), "Powered Gunship red-missile window should be 1.25s (got %.2f)" % powered_parry_s)
	boss.reset_boss(Vector3(300.0, 4.2, -4.0))

	# Verify PC prompt label and direct touch prompt prefix.
	l10.player.global_position = Vector3(20.5, 0.5, 0.0)
	l10._refresh_contextual_prompt()
	_assert(l10.interact_btn.visible, "L10 interact button must show at l10_power_lever")
	_assert(l10.interact_btn.text.contains("[E] CUT PYLON POWER"), "PC prompt must read '[E] CUT PYLON POWER' (got '%s')" % l10.interact_btn.text)
	var prev_touch: bool = GameManager.touch_hud_forced
	GameManager.touch_hud_forced = true
	GameManager.touch_hud_override_changed.emit(true)
	l10._refresh_contextual_prompt()
	_assert(l10.interact_btn.text.begins_with("TAP — "), "Touch prompt must use TAP prefix (got '%s')" % l10.interact_btn.text)
	# Trigger via the same button.pressed path a touch tap uses.
	l10.interact_btn.pressed.emit()
	GameManager.touch_hud_forced = prev_touch
	GameManager.touch_hud_override_changed.emit(prev_touch)

	# Post-disable checks.
	_assert(bool((l10._pylons["ArenaPylon_1"] as Dictionary)["disabled"]), "Pulling l10_power_lever must disable ArenaPylon_1")
	_assert(not (py_rec.get("beam", null) as MeshInstance3D).visible, "Disabled pylon relay beam must turn off")
	var off_halos: Array = py_rec.get("halos", []) as Array
	_assert(off_halos.size() == 2 and not (off_halos[0] as MeshInstance3D).visible, "Disabled pylon lantern halos must turn off")
	_assert((py_rec.get("sprite", null) as Sprite3D).modulate.r < 0.6, "Disabled pylon sprite must dim visibly")
	var tag: Label3D = py_rec.get("tag", null) as Label3D
	_assert(tag != null and tag.text == "PYLON OFFLINE", "Disabled pylon label must read PYLON OFFLINE")
	_assert(not boss.is_dead and boss.hp == init_hp, "Disabling pylon must NOT damage or kill Gunship Rig")
	_assert(not boss.pylon_support_active, "Disabling pylon must clear boss.pylon_support_active")
	boss.force_red_missile_telegraph()
	_assert(boss.is_red_unblockable_active(), "Disabling pylon must preserve red-missile Gun-Parry mechanic")
	_assert(boss._state_timer > powered_parry_s, "Disabling pylon must widen red-missile parry window (%.2f > %.2f)" % [boss._state_timer, powered_parry_s])
	_assert(not l10.escape_sequence_active, "Collapsing escape must still wait for Gunship defeat")
	_assert(l10.spawned_chain_count >= 1 and l10.spawned_ledge_count >= 1 and l10.spawned_wall_run_count >= 1, "L10 chain/ledge/wall-run must stay intact")
	_assert(l10.spawned_unstable_count >= 5, "L10 must keep >= 5 collapsing gantry slabs")

	# Verify 3-phase progression remains intact (phase 2 <= 50%, phase 3 <= 25%).
	boss.reset_boss(Vector3(300.0, 4.2, -4.0))
	boss.take_bullet_hit(int(ceilf(float(boss.max_hp) * 0.46)))
	_assert(boss.phase == 2, "Gunship must enter Phase 2 around 50%% HP (hp=%d/%d, phase=%d)" % [boss.hp, boss.max_hp, boss.phase])
	boss.take_bullet_hit(int(ceilf(float(boss.max_hp) * 0.25)))
	_assert(boss.phase == 3, "Gunship must enter Phase 3 around 25%% HP (hp=%d/%d, phase=%d)" % [boss.hp, boss.max_hp, boss.phase])

	# Verify persistence across level reload.
	l10.queue_free()
	await tree.process_frame
	var l10_b: S1RebootLevelBase = l10_ps.instantiate() as S1RebootLevelBase
	tree.root.add_child(l10_b)
	await tree.process_frame
	await tree.physics_frame
	if l10_b._comic_active:
		l10_b.skip_active_comic()
	_assert(bool((l10_b._pylons["ArenaPylon_1"] as Dictionary)["disabled"]), "ArenaPylon_1 disabled state must persist across reload")
	_assert(not bool((l10_b._boss_node as BossGunshipRig).pylon_support_active), "Gunship must spawn with pylon_support_active=false after reload")
	l10_b.queue_free()
	await tree.process_frame

	CheckpointManager.clear_runtime_cache()
	GameManager.clear_level_run_state()
	SaveManager.current_data = backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	print("L10_PYLON_D06_RESULTS passed=%d failed=%d" % [_passed, _failed])
	tree.quit(0 if _failed == 0 else 1)
