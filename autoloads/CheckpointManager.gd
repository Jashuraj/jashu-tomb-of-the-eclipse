extends Node
## Central persistent CheckpointManager shared by Keeper Flame Statues and modern relays.
## Persists checkpoint activation, coin pickup IDs, and puzzle flags via SaveManager v2.

signal checkpoint_activated(level_id: int, checkpoint_id: String, spawn_pos: Vector3, label: String)
signal pickup_recorded(pickup_id: String, coin_value: int)
signal puzzle_state_changed(level_id: int, flag_key: String, value: Variant)

var _runtime_spawns: Dictionary = {} # "<level_id>:<cp_id>" -> {"pos": Vector3, "facing": int}
var _active_toast_cb: Callable = Callable()


func clear_runtime_cache() -> void:
	_runtime_spawns.clear()


func clear_level_checkpoints(level_id: int, persist_now: bool = true) -> void:
	var prefix: String = "%d:" % level_id
	var stale: Array[String] = []
	for k: Variant in _runtime_spawns.keys():
		if str(k).begins_with(prefix):
			stale.append(str(k))
	for sk: String in stale:
		_runtime_spawns.erase(sk)
	SaveManager.clear_level_checkpoints(level_id, SaveManager.DEFAULT_SLOT_PATH, persist_now)


func clear_all_checkpoints(persist_now: bool = true) -> void:
	_runtime_spawns.clear()
	SaveManager.clear_all_checkpoints(SaveManager.DEFAULT_SLOT_PATH, persist_now)


func register_checkpoint_anchor(level_id: int, cp_id: String, spawn_pos: Vector3, facing_dir: int = 1) -> void:
	var key: String = "%d:%s" % [level_id, cp_id]
	_runtime_spawns[key] = {"pos": spawn_pos, "facing": facing_dir}


func is_checkpoint_lit(level_id: int, cp_id: String) -> bool:
	return SaveManager.is_checkpoint_activated(level_id, cp_id)


func activate_checkpoint(
	level_id: int,
	cp_id: String,
	spawn_pos: Vector3,
	facing_dir: int = 1,
	label_text: String = "CHECKPOINT ACTIVATED",
	persist_now: bool = true
) -> bool:
	var already_lit: bool = SaveManager.is_checkpoint_activated(level_id, cp_id)
	register_checkpoint_anchor(level_id, cp_id, spawn_pos, facing_dir)
	SaveManager.mark_checkpoint_activated(level_id, cp_id, SaveManager.DEFAULT_SLOT_PATH, persist_now)
	var scene_path: String = ""
	if is_inside_tree() and get_tree().current_scene != null:
		scene_path = get_tree().current_scene.scene_file_path
	if scene_path.is_empty():
		scene_path = GameManager.checkpoint_scene_path
	GameManager.set_checkpoint(scene_path, spawn_pos)
	checkpoint_activated.emit(level_id, cp_id, spawn_pos, label_text)
	return not already_lit


func get_latest_spawn(level_id: int, default_pos: Vector3, default_facing: int = 1) -> Dictionary:
	var active_id: String = SaveManager.get_active_checkpoint_id(level_id)
	if not active_id.is_empty():
		var key: String = "%d:%s" % [level_id, active_id]
		if _runtime_spawns.has(key):
			var info: Dictionary = _runtime_spawns[key]
			return {
				"cp_id": active_id,
				"pos": info["pos"],
				"facing": int(info.get("facing", default_facing)),
			}
	return {"cp_id": "", "pos": default_pos, "facing": default_facing}


func respawn_player(player: JashuPlayer, level_id: int, default_pos: Vector3, hp_restore_ratio: float = 0.75) -> Dictionary:
	var info: Dictionary = get_latest_spawn(level_id, default_pos, 1)
	if player != null and is_instance_valid(player):
		var target_hp: int = maxi(1, int(round(float(player.max_hp) * clampf(hp_restore_ratio, 0.25, 1.0))))
		var sp_pos: Vector3 = info["pos"] as Vector3
		var sp_face: int = int(info.get("facing", 1))
		if player.has_method(&"revive_at_position") and player._is_dead:
			player.call(&"revive_at_position", sp_pos, target_hp, sp_face)
		else:
			player.global_position = sp_pos
			player.velocity = Vector3.ZERO
			player.facing = sp_face
			player.hp = target_hp
			player.health_changed.emit(player.hp, player.max_hp)
	var cd: Node = get_node_or_null("/root/CombatDirector")
	if cd != null:
		cd.call(&"reset")
	return info


func is_pickup_collected(pickup_id: String) -> bool:
	return SaveManager.has_collected_coin(pickup_id)


func record_pickup(pickup_id: String, coin_value: int, persist_now: bool = false) -> bool:
	var recorded: bool = SaveManager.mark_coin_collected(pickup_id, coin_value, SaveManager.DEFAULT_SLOT_PATH, persist_now)
	if recorded:
		pickup_recorded.emit(pickup_id, coin_value)
	return recorded


func set_puzzle_state(level_id: int, flag_key: String, value: Variant, persist_now: bool = true) -> void:
	SaveManager.set_puzzle_flag(level_id, flag_key, value, SaveManager.DEFAULT_SLOT_PATH, persist_now)
	puzzle_state_changed.emit(level_id, flag_key, value)


func get_puzzle_state(level_id: int, flag_key: String, default_val: Variant = false) -> Variant:
	return SaveManager.get_puzzle_flag(level_id, flag_key, default_val)
