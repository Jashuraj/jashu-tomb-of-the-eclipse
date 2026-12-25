extends Node
## Comprehensive tests for ClimbableLedge + Jashu Ledge Grip & Wall Climb system.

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


func _make_box(arena: Node3D, node_name: String, pos: Vector3, sz: Vector3, layer: int = 1) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = node_name
	b.position = pos
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = sz
	cs.shape = sh
	b.add_child(cs)
	arena.add_child(b)
	return b


func _wait_phys(tree: SceneTree, frames: int) -> void:
	for _i: int in frames:
		await tree.physics_frame


func _release_all_actions() -> void:
	for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump", &"dodge", &"interact"]:
		if Input.is_action_pressed(a):
			Input.action_release(a)


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()
	var save_mem_backup: Dictionary = SaveManager.current_data.duplicate(true)

	var arena := Node3D.new()
	tree.root.add_child(arena)
	_make_box(arena, "MainFloor", Vector3(15.0, -0.5, 0.0), Vector3(80.0, 1.0, 6.0), 1)
	var plat := _make_box(arena, "TestPlat", Vector3(6.0, 2.45, 0.0), Vector3(6.0, 0.40, 2.0), 1)

	var ledge := ClimbableLedge.new()
	ledge.name = "MainLedge"
	ledge.ledge_id = "test_main_ledge"
	ledge.position = Vector3(6.0, 2.65, 0.0)
	ledge.width_m = 6.0
	ledge.platform_body = plat
	arena.add_child(ledge)

	var jashu: JashuPlayer = (load("res://scenes/player/Jashu.tscn") as PackedScene).instantiate() as JashuPlayer
	jashu.position = Vector3(0.0, 0.05, 0.0)
	arena.add_child(jashu)
	await _wait_phys(tree, 3)

	# 1. Fallback ledge animations exist without mutating jashu_sheet.png.
	var sf: SpriteFrames = jashu.sprite.sprite_frames
	for anim_name: StringName in [&"ledge_grab", &"ledge_hang", &"ledge_shimmy_left", &"ledge_shimmy_right", &"ledge_pull_up", &"ledge_drop"]:
		_assert(sf != null and sf.has_animation(anim_name), "Missing ledge animation: %s" % String(anim_name))
	var sheet_tex: Texture2D = load("res://assets/sprites/player/jashu_sheet.png") as Texture2D
	_assert(sheet_tex != null and sheet_tex.get_width() == 2048 and sheet_tex.get_height() == 2048, "Locked jashu_sheet.png dimensions changed!")

	# 2. Unmarked solid wall does NOT auto-grab.
	var plain_wall := _make_box(arena, "PlainSolidWall", Vector3(-6.0, 1.5, 0.0), Vector3(1.5, 3.0, 2.0), 1)
	jashu.global_position = Vector3(-5.0, 1.1, 0.0)
	jashu.velocity = Vector3(0.0, -1.0, 0.0)
	jashu.facing = -1
	await _wait_phys(tree, 4)
	_assert(not jashu.is_hanging_on_ledge(), "Unmarked solid wall triggered auto-grab!")
	plain_wall.queue_free()

	# 3. Distance / vertical window rejection.
	var space: PhysicsDirectSpaceState3D = jashu.get_world_3d().direct_space_state
	jashu.global_position = Vector3(-2.0, 0.9, 0.0) # too far left
	_assert(not ledge.can_player_grab(jashu, space), "Grabbed ledge from too far away!")
	jashu.global_position = Vector3(6.0, -1.5, 0.0) # too low
	_assert(not ledge.can_player_grab(jashu, space), "Grabbed ledge from too low!")
	jashu.global_position = Vector3(6.0, 2.7, 0.0) # standing above
	_assert(not ledge.can_player_grab(jashu, space), "Grabbed ledge while already above it!")

	# 4. Catch from LEFT approach while falling near left edge.
	jashu.global_position = Vector3(2.4, 1.15, 0.0) # left of platform (left_x=3.0)
	jashu.velocity = Vector3(1.2, -1.0, 0.0)
	jashu.facing = 1
	await _wait_phys(tree, 5)
	_assert(jashu.is_hanging_on_ledge() and jashu.get_active_ledge() == ledge, "Failed to catch marked ledge from left approach!")
	var grabbed_y: float = jashu.global_position.y
	_assert(is_equal_approx(grabbed_y, ledge.get_top_y() - ledge.hang_drop_y), "Hang Y mismatch (got %.3f)" % grabbed_y)

	# 5. Hanging stability across 15 physics frames (zero Y drift).
	await _wait_phys(tree, 15)
	_assert(jashu.is_hanging_on_ledge(), "Dropped unexpectedly while idle hanging!")
	_assert(absf(jashu.global_position.y - grabbed_y) < 0.005, "Hanging Y drifted unexpectedly!")
	_assert(jashu.current_state == &"ledge_hang", "Expected ledge_hang state, got %s" % String(jashu.current_state))

	# 6. Controlled shimmy right & left (shared PC + touch move_left/move_right actions).
	var start_x: float = jashu.global_position.x
	Input.action_press(&"move_right")
	await _wait_phys(tree, 12)
	Input.action_release(&"move_right")
	_assert(jashu.global_position.x > start_x + 0.3, "Shimmy right did not move player right!")
	var mid_x: float = jashu.global_position.x
	Input.action_press(&"move_left")
	await _wait_phys(tree, 18)
	Input.action_release(&"move_left")
	_assert(jashu.global_position.x < mid_x - 0.25, "Shimmy left did not move player left!")
	_assert(jashu.global_position.x >= ledge.get_left_x() + 0.19, "Shimmy left escaped past ledge bound!")

	# 7. Blocked ceiling above ledge rejects mantle cleanly without clipping.
	var low_ceil := _make_box(arena, "LowCeiling", Vector3(3.4, 3.3, 0.0), Vector3(1.6, 0.4, 2.0), 1)
	await _wait_phys(tree, 2)
	Input.action_press(&"jump")
	await _wait_phys(tree, 2)
	Input.action_release(&"jump")
	_assert(jashu.is_hanging_on_ledge(), "Mantled right through a low ceiling!")
	_assert(not ledge.has_stand_clearance(jashu.global_position.x, jashu.get_world_3d().direct_space_state, [jashu.get_rid()]), "Clearance check missed low ceiling!")
	low_ceil.queue_free()
	await _wait_phys(tree, 2)

	# 8. Shimmy right past cleared spot & mantle onto platform.
	var mantle_events: Array[bool] = []
	ledge.player_mantled.connect(func(_lg: ClimbableLedge) -> void: mantle_events.append(true))
	Input.action_press(&"move_right")
	await _wait_phys(tree, 16)
	Input.action_release(&"move_right")
	Input.action_press(&"jump")
	await _wait_phys(tree, 2)
	Input.action_release(&"jump")
	await _wait_phys(tree, 25)
	_assert(not jashu.is_hanging_on_ledge(), "Player still hanging after mantle completed!")
	_assert(absf(jashu.global_position.y - ledge.get_top_y()) <= 0.12, "Mantle did not land flush on ledge top (got %.3f vs %.3f)" % [jashu.global_position.y, ledge.get_top_y()])
	_assert(mantle_events.size() == 1, "player_mantled signal did not fire!")

	# 9. Catch from RIGHT approach & controlled drop with regrab cooldown.
	jashu.global_position = Vector3(9.45, 1.15, 0.0) # right of platform (right_x=9.0)
	jashu.velocity = Vector3(-1.2, -1.0, 0.0)
	jashu.facing = -1
	await _wait_phys(tree, 5)
	_assert(jashu.is_hanging_on_ledge(), "Failed to catch marked ledge from right approach!")
	Input.action_press(&"move_down")
	await _wait_phys(tree, 2)
	Input.action_release(&"move_down")
	await _wait_phys(tree, 6)
	_assert(not jashu.is_hanging_on_ledge(), "Controlled drop did not detach from ledge!")
	_assert(jashu.global_position.y < grabbed_y - 0.1, "Player did not fall after controlled drop!")
	await _wait_phys(tree, 25) # settle on floor and expire cooldown

	# 10. Dodge button also performs controlled drop.
	jashu.attach_to_ledge(ledge, 6.0)
	await _wait_phys(tree, 8)
	Input.action_press(&"dodge")
	await _wait_phys(tree, 2)
	Input.action_release(&"dodge")
	await _wait_phys(tree, 4)
	_assert(not jashu.is_hanging_on_ledge(), "Dodge action did not trigger controlled drop!")
	await _wait_phys(tree, 30)

	# 11. ApproachSide restriction + blocking wall LOS rejection.
	ledge.approach_side = ClimbableLedge.ApproachSide.LEFT
	jashu.global_position = Vector3(9.35, 1.1, 0.0)
	jashu.facing = -1
	_assert(not ledge.can_player_grab(jashu, jashu.get_world_3d().direct_space_state), "LEFT-only ledge allowed RIGHT approach!")
	jashu.global_position = Vector3(2.55, 1.1, 0.0)
	jashu.facing = 1
	_assert(ledge.can_player_grab(jashu, jashu.get_world_3d().direct_space_state), "LEFT-only ledge blocked valid LEFT approach!")
	var blocker := _make_box(arena, "BlockingWall", Vector3(2.8, 2.0, 0.0), Vector3(0.3, 3.0, 2.0), 1)
	await _wait_phys(tree, 2)
	_assert(not ledge.can_player_grab(jashu, jashu.get_world_3d().direct_space_state), "LOS check allowed grabbing through a solid wall!")
	blocker.queue_free()
	ledge.approach_side = ClimbableLedge.ApproachSide.BOTH
	await _wait_phys(tree, 2)

	# 12. Connected ledges transfer seamlessly left -> right.
	var plat_r := _make_box(arena, "TestPlatR", Vector3(12.2, 2.45, 0.0), Vector3(5.0, 0.40, 2.0), 1)
	var ledge_r := ClimbableLedge.new()
	ledge_r.name = "RightLedge"
	ledge_r.position = Vector3(12.2, 2.65, 0.0)
	ledge_r.width_m = 5.0
	ledge_r.platform_body = plat_r
	arena.add_child(ledge_r)
	ledge.connected_ledge_right = ledge_r
	ledge_r.connected_ledge_left = ledge
	await _wait_phys(tree, 2)
	jashu.attach_to_ledge(ledge, ledge.get_right_x() - 0.35)
	await _wait_phys(tree, 3)
	Input.action_press(&"move_right")
	await _wait_phys(tree, 14)
	Input.action_release(&"move_right")
	_assert(jashu.get_active_ledge() == ledge_r, "Shimmying off connected ledge did not transfer right!")

	# 13. Bilateral Ledge <-> ChainTraversal transfers.
	var chain := ChainTraversal.new()
	chain.name = "TestChain"
	chain.position = Vector3(15.6, 5.8, 0.0)
	chain.variant = ChainTraversal.ChainVariant.VERTICAL
	chain.length_m = 4.2
	arena.add_child(chain)
	ledge_r.connected_chain = chain
	chain.connected_ledge = ledge_r
	await _wait_phys(tree, 2)
	jashu.attach_to_ledge(ledge_r, ledge_r.get_right_x() - 0.25)
	await _wait_phys(tree, 8)
	Input.action_press(&"interact")
	await _wait_phys(tree, 2)
	Input.action_release(&"interact")
	_assert(jashu.is_on_chain() and not jashu.is_hanging_on_ledge(), "Ledge -> Chain transfer via interact failed!")
	await _wait_phys(tree, 4)
	Input.action_press(&"jump")
	await _wait_phys(tree, 2)
	Input.action_release(&"jump")
	await _wait_phys(tree, 2)
	_assert(jashu.is_hanging_on_ledge() and jashu.get_active_ledge() == ledge_r and not jashu.is_on_chain(), "Chain -> Ledge transfer via jump failed!")

	_release_all_actions()
	arena.queue_free()
	await _wait_phys(tree, 2)

	# 14. Verify Level 01 demo integration nodes & wiring.
	var l01: Node3D = (load("res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(l01)
	await _wait_phys(tree, 4)
	var d_plat: Node = l01.find_child("LedgeDemoPlatform", true, false)
	var d_ledge: ClimbableLedge = l01.find_child("LedgeDemoEdge", true, false) as ClimbableLedge
	var d_chain: ChainTraversal = l01.find_child("LedgeDemoChain", true, false) as ChainTraversal
	_assert(d_plat != null, "L01 missing LedgeDemoPlatform!")
	_assert(d_ledge != null and d_chain != null, "L01 missing LedgeDemoEdge or LedgeDemoChain!")
	if d_ledge != null and d_chain != null:
		_assert(d_ledge.connected_chain == d_chain and d_chain.connected_ledge == d_ledge, "L01 demo ledge & chain not linked bilaterally!")
	l01.queue_free()
	await _wait_phys(tree, 2)

	# Restore save state cleanly.
	SaveManager.current_data = save_mem_backup
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))

	if _failures.is_empty():
		print("TEST_LEDGE_GRIP PASS (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("TEST_LEDGE_GRIP FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
