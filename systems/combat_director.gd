extends Node
## Lightweight Smart Enemy AI Combat Director (autoload, reset cleanly on scene change/retry).
## Assigns inner engagement slots (player.x ± 1.75 m) & outer flank slots (±3.6..4.8 m),
## enforces >= 0.95 m horizontal melee separation, and staggers up to 2 simultaneous
## melee attack tokens with a 0.45 s minimum launch offset between attackers.

const SLOT_INNER_DIST: float = 1.75
const SLOT_OUTER_BASE: float = 3.6
const SLOT_OUTER_STEP: float = 0.65
const SLOT_OUTER_MAX: float = 4.8
const MIN_SEPARATION_M: float = 0.95
const SEPARATION_PUSH_SPEED: float = 4.2
const MAX_CONCURRENT_ATTACKERS: int = 2
const ATTACK_TOKEN_STAGGER_SEC: float = 0.45

var _active_token_owners: Array[int] = []
var _token_cooldown_timer: float = 0.0
var _registered_enemies: Array[Node3D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _physics_process(delta: float) -> void:
	if _token_cooldown_timer > 0.0:
		_token_cooldown_timer = maxf(0.0, _token_cooldown_timer - delta)
	# Auto-release stale tokens if owners died or exited tree.
	var alive_owners: Array[int] = []
	for oid: int in _active_token_owners:
		var owner_obj: Object = instance_from_id(oid)
		if owner_obj == null or not is_instance_valid(owner_obj):
			continue
		if "is_dead" in owner_obj and bool(owner_obj.get("is_dead")):
			continue
		alive_owners.append(oid)
	_active_token_owners = alive_owners


func reset() -> void:
	_active_token_owners.clear()
	_token_cooldown_timer = 0.0
	_registered_enemies.clear()


func register_enemy(enemy: Node3D) -> void:
	if enemy != null and not _registered_enemies.has(enemy):
		_registered_enemies.append(enemy)
		PopEnemyBrain.attach(enemy)


func unregister_enemy(enemy: Node3D) -> void:
	if enemy != null:
		release_attack_token(enemy)
		_registered_enemies.erase(enemy)


func _prune_enemies() -> void:
	var kept: Array[Node3D] = []
	for en: Node3D in _registered_enemies:
		if en != null and is_instance_valid(en):
			if "is_dead" in en and bool(en.get("is_dead")):
				continue
			kept.append(en)
	_registered_enemies = kept


func get_active_token_owner() -> int:
	return _active_token_owners[0] if not _active_token_owners.is_empty() else -1


func get_active_token_count() -> int:
	return _active_token_owners.size()


func can_request_attack_token(enemy: Node3D) -> bool:
	if enemy == null:
		return false
	var id: int = enemy.get_instance_id()
	if _active_token_owners.has(id):
		return true
	return _active_token_owners.size() < MAX_CONCURRENT_ATTACKERS and _token_cooldown_timer <= 0.0


func request_attack_token(enemy: Node3D) -> bool:
	if enemy == null:
		return false
	var id: int = enemy.get_instance_id()
	if _active_token_owners.has(id):
		return true
	if _active_token_owners.size() >= MAX_CONCURRENT_ATTACKERS or _token_cooldown_timer > 0.0:
		return false
	_active_token_owners.append(id)
	_token_cooldown_timer = ATTACK_TOKEN_STAGGER_SEC
	return true


func release_attack_token(enemy: Node3D) -> void:
	if enemy == null:
		return
	var id: int = enemy.get_instance_id()
	if _active_token_owners.has(id):
		_active_token_owners.erase(id)


func is_visible_in_camera(enemy: Node3D, max_dx: float = 13.5) -> bool:
	if enemy == null or not enemy.is_inside_tree():
		return false
	var vp: Viewport = enemy.get_viewport()
	if vp == null:
		return false
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return false
	return cam.is_position_in_frustum(enemy.global_position) and absf(enemy.global_position.x - cam.global_position.x) <= max_dx


func get_assigned_slot_x(enemy: Node3D, player_x: float) -> float:
	_prune_enemies()
	var same_lane: Array[Node3D] = []
	for en: Node3D in _registered_enemies:
		if absf(en.global_position.z - enemy.global_position.z) < 1.2:
			if absf(en.global_position.x - player_x) <= 14.0:
				same_lane.append(en)
	if not same_lane.has(enemy):
		same_lane.append(enemy)
	same_lane.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		var da: float = absf(a.global_position.x - player_x)
		var db: float = absf(b.global_position.x - player_x)
		if is_equal_approx(da, db):
			return a.get_instance_id() < b.get_instance_id()
		return da < db
	)
	var left_taken: bool = false
	var right_taken: bool = false
	var outer_left_idx: int = 0
	var outer_right_idx: int = 0
	for en: Node3D in same_lane:
		var prefer_right: bool = en.global_position.x >= player_x
		var slot_x: float = player_x
		if prefer_right:
			if not right_taken:
				right_taken = true
				slot_x = player_x + SLOT_INNER_DIST
			elif not left_taken:
				left_taken = true
				slot_x = player_x - SLOT_INNER_DIST
			else:
				slot_x = player_x + minf(SLOT_OUTER_MAX, SLOT_OUTER_BASE + float(outer_right_idx) * SLOT_OUTER_STEP)
				outer_right_idx += 1
		else:
			if not left_taken:
				left_taken = true
				slot_x = player_x - SLOT_INNER_DIST
			elif not right_taken:
				right_taken = true
				slot_x = player_x + SLOT_INNER_DIST
			else:
				slot_x = player_x - minf(SLOT_OUTER_MAX, SLOT_OUTER_BASE + float(outer_left_idx) * SLOT_OUTER_STEP)
				outer_left_idx += 1
		if en == enemy:
			return slot_x
	return player_x + (SLOT_INNER_DIST if enemy.global_position.x >= player_x else -SLOT_INNER_DIST)


func get_separation_push(enemy: Node3D) -> float:
	_prune_enemies()
	var push: float = 0.0
	var my_x: float = enemy.global_position.x
	var my_z: float = enemy.global_position.z
	for other: Node3D in _registered_enemies:
		if other == enemy or absf(other.global_position.z - my_z) >= 1.2:
			continue
		var dx: float = my_x - other.global_position.x
		var adx: float = absf(dx)
		if adx < MIN_SEPARATION_M:
			var dir: float = 0.0
			if adx > 0.005:
				dir = signf(dx)
			else:
				dir = 1.0 if enemy.get_instance_id() > other.get_instance_id() else -1.0
			var strength: float = (MIN_SEPARATION_M - adx) / MIN_SEPARATION_M
			push += dir * strength * SEPARATION_PUSH_SPEED
	return clampf(push, -SEPARATION_PUSH_SPEED * 1.4, SEPARATION_PUSH_SPEED * 1.4)


func has_floor_ahead(enemy: CharacterBody3D, dir_x: float, look_dist: float = 0.82, drop_depth: float = 1.65) -> bool:
	if enemy == null or not enemy.is_inside_tree() or absf(dir_x) < 0.02:
		return true
	var space: PhysicsDirectSpaceState3D = enemy.get_world_3d().direct_space_state
	if space == null:
		return true
	var probe_x: float = enemy.global_position.x + signf(dir_x) * look_dist
	var from := Vector3(probe_x, enemy.global_position.y + 0.35, enemy.global_position.z)
	var to := Vector3(probe_x, enemy.global_position.y - drop_depth, enemy.global_position.z)
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.exclude = [enemy.get_rid()]
	return not space.intersect_ray(q).is_empty()


func clamp_vx_to_edges(enemy: CharacterBody3D, desired_vx: float, look_dist: float = 0.82) -> float:
	if absf(desired_vx) < 0.05:
		return 0.0
	if enemy == null or not enemy.is_on_floor():
		return desired_vx
	var probe_dist: float = maxf(look_dist, absf(desired_vx) * enemy.get_physics_process_delta_time() + 0.65)
	if has_floor_ahead(enemy, desired_vx, probe_dist):
		return desired_vx
	return 0.0
