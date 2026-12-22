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
	_assert(GameManager.LEVEL_SCENES.get(11, "") == "res://scenes/levels/s1_l11_pink_stone_echo.tscn", "LEVEL_SCENES[11] missing")
	_assert(ResourceLoader.exists("res://assets/audio/vo/l11_kareem_save.wav"), "Missing L11 Kareem VO")
	var lvl: LevelPinkStoneEcho = (load("res://scenes/levels/s1_l11_pink_stone_echo.tscn") as PackedScene).instantiate() as LevelPinkStoneEcho
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L11 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L11 missing ForegroundParallaxLayer")
	var lights: int = 0
	for l: Node in lvl.find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree(): lights += 1
	_assert(lights <= 4, "L11 light cap exceeded: %d" % lights)
	var rw: IronWingRifle = lvl.enemies_root.get_node("Rifle_L11_1") as IronWingRifle
	_assert(absf((rw.global_position.y + 0.064) - 1.4) <= 0.06, "L11 sniper not grounded on catwalk")
	lvl.player.global_position = Vector3(135.0, -0.8, 0.0)
	lvl.trigger_kareem_rock_save()
	_assert(lvl._kareem_beat_played, "Kareem rock-save reveal must fire")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 11, "Pink Stone Echo", 220.0, 200, 2, 0, 0, [])
	_assert(int(sum["level"]) == 11 and SaveManager.is_level_unlocked(12), "L11 completion must unlock L12")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L11"); tree.quit(0)
	else: tree.quit(1)
