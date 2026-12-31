extends Node
## Guard tactics through the player's real sword path: pack alert, block, cooldown, flanking.

var _failures: Array[String] = []


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_failures.append(msg)


func _frames(n: int) -> void:
	for _i: int in n:
		await get_tree().physics_frame


func _run() -> void:
	CheckpointManager.clear_runtime_cache()
	var lvl: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	get_tree().root.add_child(lvl)
	await _frames(3)
	lvl.skip_active_comic()
	var guard: SmugglerMelee = null
	for e: Node in lvl.enemies_root.get_children():
		if e is SmugglerMelee and guard == null:
			guard = e as SmugglerMelee
	_check(guard != null, "L11 needs a smuggler")
	await _frames(3)
	var brain: PopEnemyBrain = guard.get_node_or_null(^"PopBrain") as PopEnemyBrain
	_check(brain != null and brain.tier > 0.5, "smuggler must carry a high-tier brain")
	_check(not brain.try_guard(guard.global_position.x - 1.5), "unaware enemy must not block")

	var p: JashuPlayer = lvl.player
	p.global_position = guard.global_position + Vector3(-1.5, 0.1, 0.0)
	p.facing = 1
	for _i: int in 50:
		p.hp = p.max_hp
		await get_tree().physics_frame
	guard._state = &"patrol"
	guard._facing = -1
	p.global_position = guard.global_position + Vector3(-1.4, 0.05, 0.0)
	var before: int = guard.hp
	p.request_slash()
	await _frames(2)
	_check(guard.hp == before, "first frontal slash must be blocked (hp %d -> %d)" % [before, guard.hp])
	_check(not brain.try_guard(p.global_position.x), "guard must be on cooldown after a block")
	brain._guard_cd = 0.0
	guard._state = &"patrol"
	guard._facing = -1
	_check(not brain.try_guard(guard.global_position.x + 1.5), "a blow from behind must land")
	guard._state = &"stagger"
	_check(not brain.try_guard(guard.global_position.x - 1.5), "a staggered enemy cannot block")

	for e: Node in lvl.enemies_root.get_children():
		var sc: String = (e.get_script() as Script).resource_path.get_file()
		if sc.begins_with("boss_"):
			_check(not e.has_node(^"PopBrain"), "bosses keep authored AI")

	if _failures.is_empty():
		print("POP ENEMY BRAIN PASSED")
	else:
		for f: String in _failures:
			print("FAIL: " + f)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _ready() -> void:
	call_deferred("_run")
