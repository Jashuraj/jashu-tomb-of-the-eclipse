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
	SaveManager.current_data["scarab_shards"] = 2
	var lvl: LevelFirstAlphabet = (load("res://scenes/levels/s1_l17_first_alphabet.tscn") as PackedScene).instantiate() as LevelFirstAlphabet
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L17 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L17 missing ForegroundParallaxLayer")
	var sc: LootChest = lvl.interactables_root.get_node("Shard3Chest") as LootChest
	sc.collect(lvl.player)
	await tree.physics_frame
	_assert(lvl.player.shards == 3, "Shard #3 chest must advance shards to 3/4")
	_assert(lvl._ward_broken and lvl.enemies_root.has_node("Mummy_L17_1") and lvl.enemies_root.has_node("Mummy_L17_2"), "Ward break must wake Linen Husk mummies")
	_assert(lvl._mine_seal_gate.collision_layer == 1, "MineSealGate must start locked")
	lvl.unlock_mine_seal("c_two_lives_lie")
	_assert(lvl._mine_seal_gate.collision_layer == 0 and GameManager.current_mind_lies_broken == 1, "Mind Lie #4 must open MineSealGate")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 17, "The First Alphabet", 250.0, 260, 3, 1, 1, ["c_two_lives_lie"])
	_assert(int(sum["level"]) == 17 and SaveManager.is_level_unlocked(18), "L17 must unlock L18")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_all_ambience(); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L17"); tree.quit(0)
	else: tree.quit(1)
