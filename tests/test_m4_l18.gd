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
	var lvl: LevelTurquoiseCave = (load("res://scenes/levels/s1_l18_turquoise_cave.tscn") as PackedScene).instantiate() as LevelTurquoiseCave
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L18 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L18 missing ForegroundParallaxLayer")
	var mc: LootChest = lvl.interactables_root.get_node("ScarabMimicChest") as LootChest
	mc.collect(lvl.player)
	await tree.physics_frame
	_assert(lvl._mimic_triggered and lvl.enemies_root.has_node("MimicCrawler_L18"), "Mimic chest must spawn ambush Tomb Crawler")
	var ec: LootChest = lvl.interactables_root.get_node("ElectrumStripChest") as LootChest
	ec.collect(lvl.player)
	_assert(lvl._electrum_claimed, "Electrum Strip chest must register claimed")
	lvl.trigger_kareem_ally()
	_assert(lvl._kareem_ally_fired and lvl._kareem_sprite != null, "Kareem ally beat must fire")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 18, "Cave of the Turquoise Lady", 240.0, 290, 3, 0, 0, [])
	_assert(int(sum["level"]) == 18 and SaveManager.is_level_unlocked(19), "L18 must unlock L19")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_all_ambience(); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L18"); tree.quit(0)
	else: tree.quit(1)
