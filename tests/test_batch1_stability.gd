extends Node
## Batch 1 regression tests: checkpoint vs restart lifecycle, idempotent enemy counts,
## persistent gates, 3-life system, Game Over, HUD LivesBadge, and L16 Oath Stone guard.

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


func _find_first_gate_with_enemies(lvl: Node) -> String:
	var req_map: Dictionary = lvl.get("_gate_required_enemy_ids") as Dictionary
	for gid_v: Variant in req_map.keys():
		var arr: Array = req_map[gid_v] as Array
		if arr.size() >= 2:
			return str(gid_v)
	return ""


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

	# 0. Seed stale persisted checkpoints on disk before loading L01.
	SaveManager.current_data = SaveManager.create_default_save_data()
	CheckpointManager.activate_checkpoint(1, "stale_cp", Vector3(244.0, 0.6, 0.0), 1, "STALE", true)
	CheckpointManager.activate_checkpoint(2, "stale_cp2", Vector3(118.0, 0.6, 0.0), 1, "STALE2", true)
	CheckpointManager.activate_checkpoint(3, "stale_cp3", Vector3(95.0, 0.6, 0.0), 1, "STALE3", true)

	# 1. Fresh L01 load MUST ignore stale persisted checkpoint and start at DEFAULT_SPAWN with 3 lives.
	var l01_sc: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn")
	var l01: S1RebootL01PierNine = l01_sc.instantiate() as S1RebootL01PierNine
	tree.root.add_child(l01)
	for _i: int in 4:
		await tree.process_frame
	l01.skip_opening_comic()
	await tree.process_frame

	_assert(absf(l01.player.global_position.x - l01.DEFAULT_SPAWN.x) < 0.2, "L01 fresh start used stale checkpoint X=%.2f" % l01.player.global_position.x)
	_assert(SaveManager.get_active_checkpoint_id(1).is_empty(), "L01 fresh start did not clear persisted checkpoint")
	_assert(GameManager.lives == 3, "L01 fresh start should have 3 lives")
	var l01_badge: Label = l01.hud.find_child("LivesLabel", true, false) as Label
	_assert(l01_badge != null and l01_badge.text.contains("3/3"), "HUD LivesLabel did not show 3/3 on L01 boot")

	# 2. L01 idempotent enemy counter: kill 1 -> 3 left; duplicate kill -> still 3; final 3 -> 0 & gate opens.
	var deck_gate: StaticBody3D = l01.find_child("BargeDeckGate", true, false) as StaticBody3D
	_assert(deck_gate != null and deck_gate.collision_layer != 0, "L01 BargeDeckGate should start closed")
	l01.register_combat1_enemy_down("L01_Guard_Barge1")
	_assert(l01.combat1_remaining == 3, "L01 killing 1 guard must leave 3 (got %d)" % l01.combat1_remaining)
	l01.register_combat1_enemy_down("L01_Guard_Barge1")
	_assert(l01.combat1_remaining == 3, "L01 duplicate kill must not decrement count (got %d)" % l01.combat1_remaining)
	l01.register_combat1_enemy_down("L01_Flanker_Barge1")
	l01.register_combat1_enemy_down("L01_Guard_Barge2")
	l01.register_combat1_enemy_down("L01_Sniper_Barge1")
	_assert(l01.combat1_remaining == 0 and l01.combat1_cleared, "L01 killing final guard must clear encounter")
	_assert(deck_gate.collision_layer == 0 and GameManager.is_gate_opened("deck_combat_gate"), "L01 gate must open and persist")

	# 3. L01 Checkpoint A -> die (3->2) -> respawn at A keeping gate open & defeated enemy dead.
	var cp_a := Vector3(86.0, 0.6, 0.0)
	CheckpointManager.activate_checkpoint(1, "l01_cp_a", cp_a, 1, "CP A", true)
	l01.player.global_position = Vector3(110.0, 0.6, 0.0)
	l01.player.apply_damage(9999, "Test hit A")
	await tree.process_frame
	_assert(GameManager.lives == 2, "First death must leave 2 lives (got %d)" % GameManager.lives)
	_assert(l01_badge != null and l01_badge.text.contains("2/3"), "HUD LivesLabel did not update to 2/3")
	var ds1: DeathScreen = l01.get_child(l01.get_child_count() - 1) as DeathScreen
	_assert(ds1 != null and not ds1.is_game_over, "DeathScreen with 2 lives must be respawn mode")
	# Duplicate death while DeathScreen active must NOT consume another life.
	l01.call("_on_player_died", "Duplicate hit")
	_assert(GameManager.lives == 2, "Duplicate death consumed extra life")
	if ds1 != null:
		ds1.retry_btn.pressed.emit()
	await tree.process_frame
	_assert(absf(l01.player.global_position.x - cp_a.x) < 0.25, "Respawn A did not spawn at Checkpoint A (got %.2f)" % l01.player.global_position.x)
	_assert(l01.player.hp == l01.player.max_hp, "Respawn A did not restore full HP")
	_assert(deck_gate.collision_layer == 0, "Respawn A closed already-opened gate")
	_assert(GameManager.is_enemy_defeated("L01_Guard_Barge1"), "Respawn A forgot defeated enemy")

	# 4. L01 Checkpoint B -> verify respawn i-frames block immediate hit, then die (2->1) -> respawn at B (newest!).
	var cp_b := Vector3(182.0, 0.6, 0.0)
	CheckpointManager.activate_checkpoint(1, "l01_cp_b", cp_b, 1, "CP B", true)
	l01.player.apply_damage(9999, "Blocked by respawn i-frames")
	_assert(GameManager.lives == 2, "Respawn i-frames should block immediate hit")
	l01.player._iframe_timer = 0.0
	l01.player.apply_damage(9999, "Test hit B")
	await tree.process_frame
	_assert(GameManager.lives == 1, "Second death must leave 1 life (got %d)" % GameManager.lives)
	var ds2: DeathScreen = l01.get_child(l01.get_child_count() - 1) as DeathScreen
	_assert(ds2 != null and not ds2.is_game_over, "DeathScreen with 1 life must be respawn mode")
	if ds2 != null:
		ds2.retry_btn.pressed.emit()
	await tree.process_frame
	_assert(absf(l01.player.global_position.x - cp_b.x) < 0.25, "Respawn B did not use newest Checkpoint B (got %.2f)" % l01.player.global_position.x)
	_assert(l01_badge != null and l01_badge.text.contains("1/3"), "HUD LivesLabel did not update to 1/3")

	# 5. Final death (1->0) -> Game Over mode shown.
	l01.player._iframe_timer = 0.0
	l01.player.apply_damage(9999, "Test final hit")
	await tree.process_frame
	_assert(GameManager.lives == 0, "Third death must leave 0 lives (got %d)" % GameManager.lives)
	var ds3: DeathScreen = l01.get_child(l01.get_child_count() - 1) as DeathScreen
	_assert(ds3 != null and ds3.is_game_over, "DeathScreen with 0 lives must be GAME OVER")
	_assert(l01_badge != null and l01_badge.text.contains("0/3"), "HUD LivesLabel did not update to 0/3")
	if ds3 != null:
		ds3.queue_free()
	l01.queue_free()
	await tree.process_frame

	# 6. Restart Level clears checkpoint, lives=3, defeated enemies, and gates, and reloads at DEFAULT_SPAWN.
	# Detach test runner from current_scene slot so change_scene_to_file replaces the level, not the test node.
	tree.current_scene = null
	GameManager.checkpoint_scene_path = "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"
	var err_r: Error = GameManager.restart_level()
	_assert(err_r == OK, "GameManager.restart_level() returned error %d" % err_r)
	for _i: int in 6:
		await tree.process_frame
	var cur_l01: S1RebootL01PierNine = tree.current_scene as S1RebootL01PierNine
	_assert(cur_l01 != null, "Restart Level did not reload L01")
	if cur_l01 != null:
		cur_l01.skip_opening_comic()
		await tree.process_frame
		_assert(absf(cur_l01.player.global_position.x - cur_l01.DEFAULT_SPAWN.x) < 0.2, "Restart Level spawned at old checkpoint X=%.2f" % cur_l01.player.global_position.x)
		_assert(GameManager.lives == 3, "Restart Level did not reset lives to 3")
		_assert(GameManager.defeated_enemy_ids.is_empty(), "Restart Level kept old defeated enemy IDs")
		_assert(GameManager.opened_gate_ids.is_empty(), "Restart Level kept old opened gate IDs")
		_assert(SaveManager.get_active_checkpoint_id(1).is_empty(), "Restart Level left persisted checkpoint active")
		var rgate: StaticBody3D = cur_l01.find_child("BargeDeckGate", true, false) as StaticBody3D
		_assert(rgate != null and rgate.collision_layer != 0, "Restart Level did not re-close gate")
		tree.current_scene = null
		cur_l01.queue_free()
		await tree.process_frame

	# 7. L02 fresh start ignores stale cp & intruder death count is idempotent.
	var l02_sc: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn")
	var l02: Node = l02_sc.instantiate()
	tree.root.add_child(l02)
	for _i: int in 4:
		await tree.process_frame
	l02.call("skip_active_comic")
	await tree.process_frame
	_assert(absf(l02.get("player").global_position.x - 3.0) < 0.3, "L02 fresh start used stale checkpoint (got %.2f)" % l02.get("player").global_position.x)
	_assert(SaveManager.get_active_checkpoint_id(2).is_empty(), "L02 fresh start did not clear persisted checkpoint")
	l02.call("_on_intruder_down", "L02_Intruder_Melee_1")
	l02.call("_on_intruder_down", "L02_Intruder_Melee_1")
	_assert(int(l02.get("encounter_remaining")) == 2, "L02 duplicate intruder death decremented count twice")
	l02.queue_free()
	await tree.process_frame

	# 8. L03 base-level gate/enemy persistence & revisit + L16 Oath Stone guard.
	var l03_sc: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn")
	var l03: S1RebootLevelBase = l03_sc.instantiate() as S1RebootLevelBase
	tree.root.add_child(l03)
	for _i: int in 4:
		await tree.process_frame
	l03.skip_active_comic()
	await tree.process_frame
	_assert(SaveManager.get_active_checkpoint_id(3).is_empty(), "L03 fresh start did not clear persisted checkpoint")
	var gid: String = _find_first_gate_with_enemies(l03)
	_assert(not gid.is_empty(), "Expected at least one multi-enemy gate in L03")
	if not gid.is_empty():
		var eids: Array = (l03._gate_required_enemy_ids[gid] as Array).duplicate()
		var gate_node: StaticBody3D = l03._gates[gid] as StaticBody3D
		var start_cnt: int = l03.get_gate_remaining_enemy_count(gid)
		l03.register_enemy_defeated(str(eids[0]), gid)
		_assert(l03.get_gate_remaining_enemy_count(gid) == start_cnt - 1, "Base kill 1 did not reduce count by 1")
		l03.register_enemy_defeated(str(eids[0]), gid)
		_assert(l03.get_gate_remaining_enemy_count(gid) == start_cnt - 1, "Base duplicate kill changed count")
		for idx: int in range(1, eids.size()):
			l03.register_enemy_defeated(str(eids[idx]), gid)
		_assert(l03.get_gate_remaining_enemy_count(gid) == 0, "Base final kill did not reach 0")
		_assert(gate_node != null and gate_node.collision_layer == 0, "Base gate did not open at 0 enemies")
		# Revisit check: calling open_gate or respawning keeps gate open.
		l03.open_gate(gid)
		l03.respawn_at_active_checkpoint()
		_assert(gate_node != null and gate_node.collision_layer == 0, "Revisit/respawn re-closed cleared gate")
	# L03 must NOT trigger Oath Stone knocks (guarded to L16 only).
	l03.trigger_oath_stone_echo()
	_assert(l03._oath_knock_count == 0, "Non-L16 level triggered Oath Stone knocks")
	l03.queue_free()
	await tree.process_frame

	# 9. L16 Oath Stone 3 knocks still intact.
	var l16_sc: PackedScene = load("res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn")
	var l16: S1RebootLevelBase = l16_sc.instantiate() as S1RebootLevelBase
	tree.root.add_child(l16)
	for _i: int in 4:
		await tree.process_frame
	l16.skip_active_comic()
	await tree.process_frame
	l16.trigger_oath_stone_echo()
	_assert(l16._oath_knock_count == 3, "L16 Oath Stone did not play 3 knocks")
	l16.queue_free()
	await tree.process_frame

	# 10. New Game clears ALL stale checkpoints across levels & resets lives to 3.
	tree.current_scene = null
	CheckpointManager.activate_checkpoint(1, "ng_cp1", Vector3(50.0, 0.6, 0.0), 1, "NG1", true)
	CheckpointManager.activate_checkpoint(2, "ng_cp2", Vector3(60.0, 0.6, 0.0), 1, "NG2", true)
	GameManager.lives = 1
	var err_ng: Error = GameManager.start_new_game()
	_assert(err_ng == OK, "start_new_game() failed (err=%d)" % err_ng)
	await tree.process_frame
	_assert(SaveManager.get_active_checkpoint_id(1).is_empty(), "New Game did not clear L01 checkpoint")
	_assert(SaveManager.get_active_checkpoint_id(2).is_empty(), "New Game did not clear L02 checkpoint")
	_assert(GameManager.lives == 3, "New Game did not reset lives to 3")
	if tree.current_scene != null and tree.current_scene != self:
		var old_s: Node = tree.current_scene
		tree.current_scene = null
		old_s.queue_free()
		await tree.process_frame

	# Restore save slot & cleanup.
	SaveManager.current_data = mem_backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	CheckpointManager.clear_runtime_cache()

	if _failures.is_empty():
		print("PASS: test_batch1_stability (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAIL: test_batch1_stability (%d passed, %d failed)" % [_passed, _failures.size()])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
