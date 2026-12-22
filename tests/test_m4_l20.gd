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
	SaveManager.current_data["scarab_shards"] = 4
	var lvl: LevelOathStone = (load("res://scenes/levels/s1_l20_oath_stone.tscn") as PackedScene).instantiate() as LevelOathStone
	tree.root.add_child(lvl)
	await tree.physics_frame
	await tree.physics_frame
	_assert(absf(lvl.player.global_position.x - 2.0) <= 0.2, "L20 must spawn at Zone 1")
	_assert(lvl.has_node("BackdropLayer/ForegroundParallaxLayer"), "L20 missing ForegroundParallaxLayer")
	var boss: BossDuelist = lvl.enemies_root.get_node("BossKareem") as BossDuelist
	_assert(boss.find_child("RedTelegraphAura", true, false) == null, "Boss 4 must have zero red box aura")
	boss.engage()
	lvl.player.global_position = Vector3(boss.global_position.x - 2.0, 0.2, 0.0)
	boss._physics_process(0.016)
	_assert(boss._facing == -1 and boss.sprite.flip_h, "Boss 4 must track left-side player")
	boss.take_melee_hit(int(boss.max_hp * 0.55) + 1, 0)
	_assert(boss.phase == 2, "Boss 4 <=50% HP must enter Phase 2")
	_assert(lvl._door_front.collision_layer == 1, "ArenaDoorFront must start sealed")
	lvl.trigger_oath_turn("c_tariq_decree_lie")
	_assert(lvl._oath_turn_done and lvl._door_front.collision_layer == 0 and GameManager.current_mind_lies_broken == 1, "Oath Stone Turn must unlock finale exit and record lie")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 20, "The Oath Stone", 300.0, 400, 4, 1, 1, ["c_tariq_decree_lie"])
	var lc: LevelCompleteScreen = (load("res://ui/level_complete.tscn") as PackedScene).instantiate() as LevelCompleteScreen
	tree.root.add_child(lc)
	await tree.process_frame
	_assert(not lc.next_btn.visible, "Level 20 debrief must hide Next Level button")
	_assert(lc.header_label.text.contains("S E A S O N"), "Level 20 debrief must display SEASON I COMPLETE header")
	_assert(not lc.title_label.text.to_lower().contains("substitute"), "Level 20 debrief must stay spoiler-free")
	lc.queue_free()
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_all_ambience(); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L20"); tree.quit(0)
	else: tree.quit(1)
