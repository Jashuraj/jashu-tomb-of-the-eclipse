extends Node
## Comprehensive unit & integration verification for Blueprint v2.0 shared systems (D11-D16).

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
	var save_backup: Dictionary = SaveManager.current_data.duplicate(true)
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()

	# 1. D11 SaveManager v1 -> v2 migration with ZERO duplicate balances.
	var v1_dict: Dictionary = {
		"version": 1,
		"campaign_started": true,
		"gold_banked": 250,
		"gold_carried": 50,
		"unlocked_levels": [1, 2],
		"scarab_shards": 1,
	}
	var migrated: Dictionary = SaveManager._merge_defaults(SaveManager.create_default_save_data(), v1_dict)
	_assert(int(migrated.get("version", 0)) == 2, "Save schema did not migrate to v2")
	_assert(int(migrated.get("expedition_coins", -1)) == 300, "v1 gold_banked+gold_carried did not migrate to 300")
	_assert(not migrated.has("gold_banked") and not migrated.has("gold_carried"), "Legacy duplicate balance keys lingered in v2")
	_assert(int(migrated.get("scarab_shards", 0)) == 1 and (migrated.get("unlocked_levels", []) as Array).has(2), "Migration lost campaign progress")

	# Reset isolated in-memory test state.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["expedition_coins"] = 500
	CheckpointManager.clear_runtime_cache()

	# Test arena root + Jashu instance.
	var arena := Node3D.new()
	tree.root.add_child(arena)
	var floor_b := StaticBody3D.new()
	floor_b.collision_layer = 1
	var fcs := CollisionShape3D.new()
	var fsh := BoxShape3D.new()
	fsh.size = Vector3(80.0, 1.0, 6.0)
	fcs.shape = fsh
	fcs.position = Vector3(0.0, -0.5, 0.0)
	floor_b.add_child(fcs)
	arena.add_child(floor_b)
	var jashu: JashuPlayer = (load("res://scenes/player/Jashu.tscn") as PackedScene).instantiate() as JashuPlayer
	jashu.position = Vector3(0.0, 0.5, 0.0)
	arena.add_child(jashu)
	await tree.physics_frame
	await tree.physics_frame

	# 2. D12 Upgrade tracks apply cleanly to duplicate TuningConfig (never mutates base .tres).
	var base_res: TuningConfig = load("res://resources/tuning_config.tres") as TuningConfig
	var orig_hp: int = base_res.max_hp
	_assert(CraftingDB.purchase_upgrade("vitality", jashu), "Vitality T1 purchase failed")
	_assert(jashu.max_hp == 115, "Vitality T1 did not raise max_hp to 115 (got %d)" % jashu.max_hp)
	_assert(base_res.max_hp == orig_hp, "Base tuning_config.tres was mutated!")
	_assert(CraftingDB.purchase_upgrade("explorers_grip", jashu), "Explorer's Grip T1 purchase failed")
	_assert(CraftingDB.get_grip_grab_multiplier() > 1.1, "Explorer's Grip multiplier did not increase")
	_assert(SaveManager.get_coins() == 300, "Coins did not deduct cleanly (500 - 110 - 90 = 300, got %d)" % SaveManager.get_coins())

	# 3. CoinPickup anti-duplication.
	var c1 := CoinPickup.new()
	c1.pickup_id = "test_coin_unique_1"
	c1.coin_value = 25
	c1.position = Vector3(2.0, 0.8, 0.0)
	arena.add_child(c1)
	await tree.physics_frame
	_assert(c1.collect(jashu), "First coin pickup failed")
	_assert(SaveManager.get_coins() == 325, "Coin balance mismatch after pickup")
	_assert(not c1.collect(jashu), "Same coin collected twice!")
	var c2 := CoinPickup.new()
	c2.pickup_id = "test_coin_unique_1"
	c2.coin_value = 25
	arena.add_child(c2)
	await tree.physics_frame
	_assert(not c2.visible, "Reloaded duplicate coin should start hidden")

	# 4. D14 KeeperFlameStatue: ranged chest shot + melee bowl hit + stray guard + persistence.
	var st1 := KeeperFlameStatue.new()
	st1.level_id = 99
	st1.checkpoint_id = "cp_ranged"
	st1.skin = KeeperFlameStatue.CheckpointSkin.ANCIENT_STATUE
	st1.position = Vector3(3.0, 0.0, 0.0)
	arena.add_child(st1)
	await tree.physics_frame
	# Stray far shot guard.
	jashu.global_position = Vector3(-30.0, 0.5, 0.0)
	_assert(not st1.activate_by_player(&"ranged"), "Stray far shot should be ignored")
	# Valid close shot ignites both bowls.
	jashu.global_position = Vector3(0.0, 0.5, 0.0)
	_assert(st1.activate_by_player(&"ranged") and st1.is_lit, "Close ranged shot did not ignite Keeper Statue")
	_assert(not st1.activate_by_player(&"melee"), "Already-lit statue re-activated unexpectedly")
	_assert(CheckpointManager.is_checkpoint_lit(99, "cp_ranged"), "CheckpointManager did not persist statue lit")
	for fl: CPUParticles3D in st1._flames:
		_assert(fl.visible and fl.emitting, "Both statue bowls must ignite together")
	# Melee bowl ignition on second modern relay statue.
	var st2 := KeeperFlameStatue.new()
	st2.level_id = 99
	st2.checkpoint_id = "cp_melee"
	st2.skin = KeeperFlameStatue.CheckpointSkin.PORT_RELAY
	st2.position = Vector3(6.0, 0.0, 0.0)
	arena.add_child(st2)
	await tree.physics_frame
	var bowl1: StaticBody3D = st2.find_child("BowlHitbox1", true, false) as StaticBody3D
	_assert(bowl1 != null, "BowlHitbox1 missing")
	bowl1.call(&"take_melee_hit", 10, 10)
	_assert(st2.is_lit, "Melee strike on bowl did not ignite relay")

	# Controlled respawn HP (75%) and safe facing.
	jashu.hp = 10
	var sp_info: Dictionary = CheckpointManager.respawn_player(jashu, 99, Vector3.ZERO, 0.75)
	_assert(str(sp_info.get("cp_id", "")) == "cp_melee", "Respawn did not pick latest checkpoint")
	_assert(jashu.hp == int(round(float(jashu.max_hp) * 0.75)), "Respawn HP policy mismatch")

	# 5. UnstableFloorSegment (auto_reform = false stays collapsed until reset_segment()).
	var seg := CrumblingSlab.new()
	seg.position = Vector3(12.0, 0.0, 0.0)
	seg.crumble_delay_sec = 0.08
	seg.auto_reform = false
	seg.visual_skin = &"steel"
	arena.add_child(seg)
	await tree.physics_frame
	_assert(seg.get_segment_state() == &"stable", "Segment should start stable")
	seg.trigger_warning()
	_assert(seg.get_segment_state() == &"warning", "Segment should enter warning state")
	for _i: int in 12:
		await tree.physics_frame
	_assert(seg.get_segment_state() == &"collapsed", "Segment did not collapse")
	for _i: int in 10:
		await tree.physics_frame
	_assert(seg.get_segment_state() == &"collapsed", "auto_reform=false segment unexpectedly reformed")
	var ctrl := TrapSequenceController.new()
	ctrl.register_unstable_segment(seg)
	arena.add_child(ctrl)
	ctrl.reset_all()
	_assert(seg.get_segment_state() == &"stable", "TrapSequenceController.reset_all did not reset segment")

	# 6. LeverMechanism + FloorSpikeTrap disable hook + PuzzleComponentKit sequence.
	var spike := FloorSpikeTrap.new()
	arena.add_child(spike)
	var gate := StaticBody3D.new()
	gate.collision_layer = 1
	arena.add_child(gate)
	var lever := LeverMechanism.new()
	lever.level_id = 99
	lever.lever_id = "lev_test"
	lever.linked_targets = [spike, gate]
	arena.add_child(lever)
	await tree.physics_frame
	_assert(lever.pull() == 1, "Lever pull failed")
	_assert(gate.collision_layer == 0, "Lever did not open linked gate")
	_assert(not spike._enabled, "Lever did not disable linked FloorSpikeTrap")

	var puz := PuzzleComponentKit.new()
	puz.level_id = 99
	puz.puzzle_id = "puz_test"
	puz.required_sequence = ["A", "B", "C"]
	puz.order_sensitive = true
	var pgate := StaticBody3D.new()
	pgate.collision_layer = 1
	arena.add_child(pgate)
	puz.linked_gates = [pgate]
	arena.add_child(puz)
	await tree.physics_frame
	_assert(not puz.submit_step("B"), "Puzzle accepted wrong step order")
	_assert(puz.submit_step("A") and puz.submit_step("B") and puz.submit_step("C"), "Puzzle rejected valid sequence")
	_assert(puz.is_solved and pgate.collision_layer == 0, "Solved puzzle did not open gate")

	# 7. ChainTraversal grab/release.
	var chain := ChainTraversal.new()
	chain.position = Vector3(20.0, 6.0, 0.0)
	arena.add_child(chain)
	await tree.physics_frame
	chain.grab_player(jashu)
	_assert(chain.is_holding_player(), "ChainTraversal grab failed")
	chain.release_player(Vector3(3.0, 5.0, 0.0))
	_assert(not chain.is_holding_player(), "ChainTraversal release failed")

	# 8. ComicSequencePlayer loads BOTH Prologue (8) and L01 opening (4).
	var csp: ComicSequencePlayer = (load("res://ui/comic_player/comic_sequence_player.tscn") as PackedScene).instantiate() as ComicSequencePlayer
	tree.root.add_child(csp)
	await tree.process_frame
	_assert(csp.load_sequence("res://data/season_1_reboot/prologue_sequence.json", {"replay_mode": true}), "ComicPlayer failed Prologue JSON")
	_assert(csp.get_scene_count() == 8, "Prologue panel count mismatch")
	_assert(csp.load_sequence("res://data/season_1_reboot/comics/s1_l01_opening.json", {"replay_mode": true}), "ComicPlayer failed L01 opening JSON")
	_assert(csp.get_scene_count() == 4, "L01 opening panel count mismatch")
	csp.advance_slide()
	_assert(csp.get_current_slide_index() == 1, "ComicPlayer advance failed")
	csp.prev_slide()
	_assert(csp.get_current_slide_index() == 0, "ComicPlayer prev failed")
	csp.queue_free()

	# Clean up & restore real user save.
	arena.queue_free()
	await tree.process_frame
	CheckpointManager.clear_runtime_cache()
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = save_backup
	CraftingDB._sync_from_save()

	if _failures.is_empty():
		print("ALL SHARED V2 SYSTEM TESTS PASSED (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		tree.quit(1)
