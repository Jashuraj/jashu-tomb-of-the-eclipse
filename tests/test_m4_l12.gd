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
	var lvl: LevelBargeOnNile = (load("res://scenes/levels/s1_l12_barge_on_nile.tscn") as PackedScene).instantiate() as LevelBargeOnNile
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L12 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L12 missing ForegroundParallaxLayer")
	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_L12_1") as IronWingRifle
	_assert(absf((rw.global_position.y + 0.064) - 2.4) <= 0.06, "L12 sniper not grounded on catwalk")
	_assert(lvl._gate_exit.collision_layer == 1, "ConvoyGate must start locked")
	lvl.unlock_convoy_gate("c_jacket_lie")
	_assert(lvl._gate_exit.collision_layer == 0 and GameManager.current_mind_lies_broken == 1, "Mind Lie #3 must unlock ConvoyGate")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 12, "Barge on the Nile", 230.0, 240, 2, 1, 1, ["c_jacket_lie"])
	_assert(int(sum["level"]) == 12 and SaveManager.is_level_unlocked(13), "L12 must unlock L13")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_all_ambience(); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L12"); tree.quit(0)
	else: tree.quit(1)
