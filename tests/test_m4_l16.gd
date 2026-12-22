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
	var lvl: LevelForestOfStones = (load("res://scenes/levels/s1_l16_forest_of_stones.tscn") as PackedScene).instantiate() as LevelForestOfStones
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_L16_1") as IronWingRifle
	_assert(absf((rw.global_position.y + 0.064) - 2.2) <= 0.06, "L16 sniper not grounded")
	var l0: int = lvl.player.lucidity
	lvl.trigger_tea_cup_vision()
	_assert(lvl._tea_vision_fired and lvl.player.lucidity == l0 - 8, "Khaled tea cup vision must trigger and drop lucidity")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 16, "Forest of Stones", 240.0, 220, 2, 0, 0, [])
	_assert(int(sum["level"]) == 16 and SaveManager.is_level_unlocked(17), "L16 must unlock L17 (Mummies Wake!)")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L16"); tree.quit(0)
	else: tree.quit(1)
