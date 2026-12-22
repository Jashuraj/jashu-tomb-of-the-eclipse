extends Node
var _failures: Array[String] = []
func _assert(c: bool, m: String) -> void:
	if not c:
		_failures.append(m)
		push_error("ASSERT FAILED: " + m)
func _ready() -> void:
	call_deferred("_run")
func _run() -> void:
	var tree := get_tree()
	var backup := SaveManager.current_data.duplicate(true)
	var lvl: LevelQuarryKiln = (load("res://scenes/levels/s1_l13_quarry_kiln.tscn") as PackedScene).instantiate() as LevelQuarryKiln
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(lvl._kiln_gate.collision_layer == 1, "KilnGate must start locked")
	lvl.jam_smelter_turret()
	_assert(lvl._turret_jammed and lvl._rail_core_claimed and lvl._kiln_gate.collision_layer == 0, "Cold-Weld turret jam must unlock KilnGate")
	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_L13_1") as IronWingRifle
	_assert(absf((rw.global_position.y + 0.064) - 2.4) <= 0.06, "L13 sniper not grounded on catwalk")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 13, "The Quarry Kiln", 210.0, 220, 2, 0, 0, [])
	_assert(int(sum["level"]) == 13 and SaveManager.is_level_unlocked(14), "L13 must unlock L14")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L13"); tree.quit(0)
	else: tree.quit(1)
