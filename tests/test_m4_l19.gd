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
	SaveManager.current_data["scarab_shards"] = 3
	var lvl: LevelBrokenSeal = (load("res://scenes/levels/s1_l19_broken_seal.tscn") as PackedScene).instantiate() as LevelBrokenSeal
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L19 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L19 missing ForegroundParallaxLayer")
	var k_fg: MummyEnemy = lvl.enemies_root.get_node("Khopesh_L19_FG") as MummyEnemy
	var k_bg: MummyEnemy = lvl.enemies_root.get_node("Khopesh_L19_BG") as MummyEnemy
	_assert(k_fg.variant == &"khopesh_guardian" and absf(k_fg.global_position.z) < 0.2, "FG Khopesh Guardian must guard Layer 1")
	_assert(k_bg.variant == &"khopesh_guardian" and absf(k_bg.global_position.z + 4.0) < 0.2, "BG Khopesh Guardian must guard Layer 2")
	var sc: LootChest = lvl.interactables_root.get_node("Shard4Chest") as LootChest
	sc.collect(lvl.player)
	await tree.physics_frame
	_assert(lvl.player.shards == 4 and lvl._keycard_found, "Shard #4 chest must hit 4/4 and reveal keycard clue")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 19, "Broken Seal", 245.0, 320, 4, 0, 0, [])
	_assert(int(sum["level"]) == 19 and SaveManager.is_level_unlocked(20), "L19 must unlock L20")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_all_ambience(); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L19"); tree.quit(0)
	else: tree.quit(1)
