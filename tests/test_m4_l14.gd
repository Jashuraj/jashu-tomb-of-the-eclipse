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
	var lvl: LevelGraniteCage = (load("res://scenes/levels/s1_l14_granite_cage.tscn") as PackedScene).instantiate() as LevelGraniteCage
	tree.root.add_child(lvl)
	await tree.physics_frame
	_assert(lvl._portcullis.collision_layer == 1, "Portcullis must start locked")
	lvl.trigger_claw_scratches()
	lvl.open_portcullis()
	_assert(lvl._claw_found and lvl._portcullis.collision_layer == 0, "Claw clue and portcullis unlock must fire")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 14, "Granite Cage", 240.0, 220, 2, 0, 0, [])
	_assert(int(sum["level"]) == 14 and SaveManager.is_level_unlocked(15), "L14 must unlock L15")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L14"); tree.quit(0)
	else: tree.quit(1)
