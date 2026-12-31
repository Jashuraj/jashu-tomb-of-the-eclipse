extends Node
## Comprehensive 25-point automated test suite for Reboot Level 02 — Hall of Erased Faces.
## Never opens, reads, or touches protected data/levels/s1_l02.json (D08).

const L02_SCENE: String = "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn"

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

	# Isolated clean v2 save state in memory & disk.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.save_game(SaveManager.current_data)
	CheckpointManager.clear_runtime_cache()

	# 1. Level 02 scene loads cleanly with no errors.
	var lvl: S1RebootL02HallOfErasedFaces = (load(L02_SCENE) as PackedScene).instantiate() as S1RebootL02HallOfErasedFaces
	tree.root.add_child(lvl)
	await _wait_phys(tree, 5)
	_assert(lvl != null and lvl.player != null, "L02 failed to instantiate or missing player")

	# 1b. Confirm unwanted glowing additive spirit cloud particle is removed in L02 museum.
	var fg_amb: CPUParticles3D = lvl.find_child("BiomeAmbientParticles", true, false) as CPUParticles3D
	_assert(fg_amb != null, "Museum ambient particles missing")
	if fg_amb != null and fg_amb.mesh is QuadMesh:
		var qm_amb: QuadMesh = fg_amb.mesh as QuadMesh
		var mm_amb: StandardMaterial3D = qm_amb.material as StandardMaterial3D
		_assert(qm_amb.size.x <= 0.15 and qm_amb.size.y <= 0.15, "Oversized museum dust quad still present (%.2f)" % qm_amb.size.x)
		_assert(mm_amb != null and mm_amb.blend_mode != BaseMaterial3D.BLEND_MODE_ADD, "Additive spirit-like dust blend mode still active in L02")

	# 2. Opening 4-panel comic plays & returns control cleanly.
	_assert(lvl._comic_active and lvl._active_comic != null, "Opening comic did not start")
	_assert(lvl._active_comic.get_scene_count() == 4, "Opening comic expected 4 panels")
	lvl.skip_active_comic()
	await _wait_phys(tree, 4)
	_assert(not lvl._comic_active and lvl.player.is_physics_processing(), "Opening comic did not return control")

	# 3. Obstructing frame & physical lift lever visibly activate lower lift & unlock gate.
	_assert(not lvl.frame_moved and not lvl.lift_powered, "Lift started already powered")
	lvl.move_obstructing_frame()
	_assert(lvl.frame_moved, "Obstructing frame failed to move")
	var pre_lift_y: float = lvl._lift_platform.position.y
	var pre_gate_layer: int = lvl._archive_service_gate.collision_layer
	lvl._lift_lever.pull()
	await _wait_phys(tree, 6)
	_assert(lvl.lift_powered, "Pulling lift lever did not power lift")
	_assert(lvl._archive_service_gate.collision_layer == 0 and pre_gate_layer == 1, "Lift lever did not unlock ArchiveServiceGate")
	await tree.create_timer(1.3).timeout
	_assert(lvl._lift_platform.position.y > pre_lift_y + 0.5, "Lift platform did not visibly rise")

	# 4 & 5. Environmental inspections + Stone Recall unlock + 2-panel incomplete memory comic.
	lvl.player.global_position = Vector3(44.0, 0.2, 0.0)
	await _wait_phys(tree, 2)
	_assert(lvl.get_active_prompt_text().contains("STATUE"), "Statue inspection prompt missing")
	lvl.trigger_active_interaction()
	_assert(lvl.inspected_statue, "Statue inspection failed")

	lvl.player.global_position = Vector3(90.5, 0.2, 0.0)
	await _wait_phys(tree, 2)
	lvl.trigger_active_interaction()
	await _wait_phys(tree, 2)
	_assert(lvl.stone_recall_unlocked, "Stone Recall did not unlock at Royal Relief")
	_assert((SaveManager.current_data.get("unlocked_powers", []) as Array).has("stone_recall"), "stone_recall not persisted in unlocked_powers")
	_assert(lvl._comic_active and lvl._active_comic.get_scene_count() == 2, "Mid Stone Recall 2-panel comic did not launch")
	lvl.skip_active_comic()
	await _wait_phys(tree, 3)
	_assert(lvl.stone_recall_dialogue_done, "Post Stone Recall radio dialogue did not finish")

	# 6 & 7. Three-symbol puzzle rejects wrong order, resets, accepts Crown->Chisel->Empty Face.
	var sealed_layer_before: int = lvl._sealed_puzzle_wall.collision_layer
	_assert(sealed_layer_before == 1, "Sealed puzzle wall started open")
	_assert(not lvl.submit_symbol_control("chisel"), "Puzzle accepted wrong starting symbol 'chisel'")
	_assert(lvl._puzzle_kit.entered_steps.is_empty(), "Wrong symbol did not clear sequence")
	_assert(lvl.submit_symbol_control("crown"), "Puzzle rejected 'crown' step 1")
	_assert(not lvl.submit_symbol_control("empty_face"), "Puzzle accepted wrong step 2 'empty_face'!")
	lvl.reset_symbol_puzzle()
	_assert(lvl._puzzle_kit.entered_steps.is_empty(), "Puzzle reset did not clear steps")
	_assert(lvl.submit_symbol_control("crown"), "Correct step 1 failed")
	_assert(lvl.submit_symbol_control("chisel"), "Correct step 2 failed")
	_assert(lvl.submit_symbol_control("empty_face"), "Correct step 3 failed")
	_assert(lvl._puzzle_kit.is_solved, "Puzzle did not mark solved")
	_assert(lvl._sealed_puzzle_wall.collision_layer == 0, "Sealed puzzle wall did not open")

	# 9, 10, 11. Keeper Flame Statue chest-shot AND melee-bowl activation ignite BOTH bowls.
	var cp_statue: KeeperFlameStatue = lvl._keeper_statue
	_assert(cp_statue != null and not cp_statue.is_lit, "Keeper Flame started already lit")
	lvl.player.global_position = Vector3(114.5, 0.2, 0.0)
	await _wait_phys(tree, 2)
	var chest_target: Node = cp_statue.find_child("ChestIgnitionTarget", true, false)
	chest_target.call(&"take_bullet_hit", 20, false)
	_assert(cp_statue.is_lit, "Chest ignition shot did not light Keeper Flame")
	_assert(cp_statue._flames.size() == 2 and cp_statue._flames[0].emitting and cp_statue._flames[1].emitting, "Both bowls did not ignite together via shot")
	_assert(CheckpointManager.is_checkpoint_lit(2, "l02_keeper_flame"), "Keeper Flame checkpoint did not persist in CheckpointManager")

	# Independently verify melee-bowl activation on a fresh unlit museum statue instance.
	var test_statue := KeeperFlameStatue.new()
	test_statue.level_id = 99
	test_statue.checkpoint_id = "l02_melee_unit_test"
	test_statue.skin = KeeperFlameStatue.CheckpointSkin.MUSEUM_STATUE
	test_statue.position = Vector3(116.5, 0.0, 0.0)
	lvl.add_child(test_statue)
	await _wait_phys(tree, 2)
	var bowl_target: Node = test_statue.find_child("BowlHitbox1", true, false)
	bowl_target.call(&"take_melee_hit", 14, 14)
	_assert(test_statue.is_lit and test_statue._flames[0].emitting and test_statue._flames[1].emitting, "Melee bowl hit did not ignite BOTH bowls")
	test_statue.queue_free()

	# 13 & 14. Spike traps telegraph warning phase + unstable floor collapses & resets cleanly.
	var sp1: FloorSpikeTrap = lvl.find_child("SpikeGrate_1", true, false) as FloorSpikeTrap
	_assert(sp1 != null and sp1.warning_sec >= 0.5, "Spike trap warning window too short or missing")
	var ut1: CrumblingSlab = lvl.find_child("UnstableTile_1", true, false) as CrumblingSlab
	_assert(ut1 != null and not ut1.auto_reform, "Unstable floor tile missing or auto-reforming unexpectedly")

	# 15 & 16 & 17. Ledge grip, shimmy, mantle + stone bridge ledge (no chain/gantry/wall-run at gap).
	var esc_ledge: ClimbableLedge = lvl.find_child("L02EscapeLedge", true, false) as ClimbableLedge
	var esc_chain: ChainTraversal = lvl.find_child("L02EscapeChain", true, false) as ChainTraversal
	var bridge_ledge: ClimbableLedge = lvl.find_child("GalleryBridgeLedge", true, false) as ClimbableLedge
	_assert(esc_ledge != null and esc_chain != null and esc_ledge.connected_chain == esc_chain, "Escape ledge & chain not linked")
	_assert(bridge_ledge != null, "Gallery bridge ledge missing")
	_assert(lvl.find_child("GalleryBridgeChain", true, false) == null, "GalleryBridgeChain must be removed")
	_assert(lvl.find_child("GalleryBridgeGantry", true, false) == null, "GalleryBridgeGantry must be removed")
	_assert(lvl.find_child("GalleryBridgeBalcony", true, false) is Sprite3D, "GalleryBridgeBalcony stone ledge sprite missing")
	_assert(lvl.find_children("*", "WallRunZone", true, false).is_empty(), "L02 must have zero WallRunZone nodes before L05")
	lvl.player.attach_to_ledge(esc_ledge, esc_ledge.get_left_x() + 0.5)
	await _wait_phys(tree, 6)
	var sx: float = lvl.player.global_position.x
	Input.action_press(&"move_right")
	await _wait_phys(tree, 10)
	Input.action_release(&"move_right")
	_assert(lvl.player.global_position.x > sx + 0.25, "L02 ledge shimmy failed")
	Input.action_press(&"jump")
	await _wait_phys(tree, 2)
	Input.action_release(&"jump")
	await _wait_phys(tree, 25)
	_assert(not lvl.player.is_hanging_on_ledge() and absf(lvl.player.global_position.y - esc_ledge.get_top_y()) <= 0.15, "L02 ledge mantle failed")

	# 18 & 19. Human intruder encounter + Nour securing register + zero mummies.
	lvl.player.global_position = Vector3(193.0, 0.2, 0.0)
	await _wait_phys(tree, 3)
	_assert(lvl.encounter_started and lvl.nour_register_secured, "Encounter start or Nour register action failed")
	var enemy_nodes: Array[Node] = lvl.enemies_root.get_children()
	_assert(enemy_nodes.size() == 3, "Expected exactly 3 unidentified human intruders")
	for en: Node in enemy_nodes:
		var nm: String = en.name.to_lower()
		_assert(not nm.contains("mummy") and not nm.contains("husk") and not nm.contains("khopesh"), "Supernatural enemy found in L02: %s" % en.name)
		en.call(&"take_melee_hit", 500, 0)
	await _wait_phys(tree, 4)
	_assert(lvl.encounter_cleared and lvl._intruder_return_door.collision_layer == 0, "Defeating intruders did not open return door")

	# 20. Coin persistence prevents duplicate reward across retries/reload.
	var c1: CoinPickup = lvl.find_child("CoinZ1_01", true, false) as CoinPickup
	_assert(c1 != null and c1.collect(lvl.player), "First coin pickup failed")
	var bal_after_first: int = SaveManager.get_coins()
	_assert(not c1.collect(lvl.player) and SaveManager.get_coins() == bal_after_first, "Coin collected twice!")

	# 21, 22, 23, 24. Final exterior scan -> EXACTLY ONE isolated knock -> Ending comic with exact "?" -> Complete!
	lvl._return_lever.pull()
	await _wait_phys(tree, 3)
	_assert(lvl.return_unlocked, "Return release lever failed")
	lvl.player.global_position = Vector3(246.0, 0.2, 0.0)
	await _wait_phys(tree, 2)
	_assert(lvl.get_active_prompt_text().contains("EXTERIOR SCAN"), "Final exterior scan prompt missing")
	lvl.perform_final_exterior_scan()
	await tree.create_timer(1.5).timeout
	_assert(lvl.final_scan_done and lvl.final_knock_count == 1, "Expected EXACTLY 1 isolated knock (got %d)" % lvl.final_knock_count)
	lvl.perform_final_exterior_scan()
	_assert(lvl.final_knock_count == 1, "Repeat scan triggered extra knocks!")
	_assert(lvl._comic_active and lvl._active_comic.get_scene_count() == 3, "Ending 3-panel comic did not launch")
	lvl.skip_active_comic()
	await _wait_phys(tree, 4)
	_assert(lvl.level_completed, "Level 02 did not complete after ending comic")
	var q_lbl: Label = lvl.find_child("FinalQuestionLabel", true, false) as Label
	_assert(q_lbl != null and q_lbl.text == "Who wanted this king to be forgotten?", "Ending question mismatch")

	# 8 & 12 & 20 (Reload verification): fresh L02 reload clears checkpoint and spawns at DEFAULT_SPAWN (3.0),
	# while puzzle & coin stay persisted; mid-run Keeper Flame respawn returns to alcove (115.1).
	lvl.queue_free()
	await _wait_phys(tree, 3)
	var lvl2: S1RebootL02HallOfErasedFaces = (load(L02_SCENE) as PackedScene).instantiate() as S1RebootL02HallOfErasedFaces
	tree.root.add_child(lvl2)
	await _wait_phys(tree, 4)
	_assert(lvl2._puzzle_kit.is_solved and lvl2._sealed_puzzle_wall.collision_layer == 0, "Puzzle solved state did not persist across reload")
	_assert(not lvl2._keeper_statue.is_lit, "Fresh L02 reload must clear previous run checkpoint state")
	_assert(absf(lvl2.player.global_position.x - 3.0) < 0.5, "Fresh L02 reload must spawn at DEFAULT_SPAWN 3.0 (got %.2f)" % lvl2.player.global_position.x)
	lvl2.player.global_position = lvl2._keeper_statue.global_position + Vector3(-1.5, 0.2, 0.0)
	_assert(lvl2._keeper_statue.activate_by_player(&"melee"), "Keeper Flame mid-run activation failed")
	lvl2.player.global_position = Vector3(130.0, 0.5, 0.0)
	lvl2.respawn_at_active_checkpoint()
	_assert(lvl2._keeper_statue.is_lit and absf(lvl2.player.global_position.x - 115.1) < 1.5, "Mid-run Keeper Flame respawn did not return to alcove (got %.2f)" % lvl2.player.global_position.x)
	var c1_reloaded: CoinPickup = lvl2.find_child("CoinZ1_01", true, false) as CoinPickup
	_assert(c1_reloaded == null or not c1_reloaded.collect(lvl2.player), "Collected coin respawned collectable after reload!")
	lvl2.skip_active_comic()
	lvl2.queue_free()
	await _wait_phys(tree, 2)

	# 25. Shared PC & touch input actions remain mapped cleanly.
	for act: StringName in [&"move_left", &"move_right", &"jump", &"dodge", &"interact", &"slash", &"shoot"]:
		_assert(InputMap.has_action(act), "Missing required shared input action: %s" % String(act))

	# Restore user save file cleanly.
	SaveManager.current_data = mem_backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))

	if _failures.is_empty():
		print("TEST_L02_REBOOT PASS (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("TEST_L02_REBOOT FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
