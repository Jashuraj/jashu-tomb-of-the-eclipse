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
	var lvl: LevelClimbToMefkat = (load("res://scenes/levels/s1_l15_climb_to_mefkat.tscn") as PackedScene).instantiate() as LevelClimbToMefkat
	tree.root.add_child(lvl)
	await tree.physics_frame
	var boss: BossDuelist = lvl.enemies_root.get_node("BossCaptainRashid") as BossDuelist
	_assert(boss.find_child("RedTelegraphAura", true, false) == null, "Boss 3 must have zero red box aura")
	boss.engage()
	lvl.player.global_position = Vector3(boss.global_position.x - 2.0, 0.2, 0.0)
	boss._physics_process(0.016)
	_assert(boss._facing == -1 and boss.sprite.flip_h, "Boss 3 must track left-side player")
	boss.take_melee_hit(int(boss.max_hp * 0.55) + 1, 0)
	_assert(boss.phase == 2, "Boss 3 <=50% HP must transition to Phase 2")
	boss.take_melee_hit(999, 0)
	_assert(boss.is_surrendered and not boss.is_dead and lvl._boss_defeated and lvl._door_front.collision_layer == 0, "Disarming Boss 3 must keep Rashid alive (surrendered) and open exit door")
	var sum: Dictionary = GameManager.prepare_level_complete(1, 15, "Climb to Mefkat", 260.0, 300, 2, 0, 0, [])
	_assert(int(sum["level"]) == 15 and SaveManager.is_level_unlocked(16), "L15 must unlock L16")
	lvl.queue_free()
	await tree.process_frame
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0); AudioManager.stop_vo()
	if _failures.is_empty(): print("PASS L15"); tree.quit(0)
	else: tree.quit(1)
