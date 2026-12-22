extends Node
## Lightweight Smart Enemy AI Combat Director (autoload, reset cleanly on scene change/retry).
## Assigns inner engagement slots (player.x ± 1.75 m) & outer flank slots (±3.6..4.8 m),
## enforces >= 0.95 m horizontal melee separation, and staggers melee attack tokens
## (at most 1 active attacker, >= 0.55 s gap between strikes).

const SLOT_INNER_DIST: float = 1.75
const SLOT_OUTER_BASE: float = 3.6
const SLOT_OUTER_STEP: float = 0.65
const SLOT_OUTER_MAX: float = 4.8
const MIN_SEPARATION_M: float = 0.95
const SEPARATION_PUSH_SPEED: float = 4.2
const ATTACK_TOKEN_STAGGER_SEC: float = 0.55

var _active_token_owner: int = -1
var _token_cooldown_timer: float = 0.0
var _registered_enemies: Array[Node3D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _physics_process(delta: float) -> void:
	if _token_cooldown_timer > 0.0:
		_token_cooldown_timer = maxf(0.0, _token_cooldown_timer - delta)
	# Auto-release stale token if owner died or exited tree.
	if _active_token_owner != -1:
		var owner_obj: Object = instance_from_id(_active_token_owner)
		if owner_obj == null or not is_instance_valid(owner_obj):
			_active_token_owner = -1
			_token_cooldown_timer = ATTACK_TOKEN_STAGGER_SEC
		elif "is_dead" in owner_obj and bool(owner_obj.get("is_dead")):
			_active_token_owner = -1
			_token_cooldown_timer = ATTACK_TOKEN_STAGGER_SEC


func reset() -> void:
	_active_token_owner = -1
	_token_cooldown_timer = 0.0
	_registered_enemies.clear()


func register_enemy(enemy: Node3D) -> void:
	if enemy != null and not _registered_enemies.has(enemy):
		_registered_enemies.append(enemy)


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
	return _active_token_owner


func can_request_attack_token(enemy: Node3D) -> bool:
	if enemy == null:
		return false
	var id: int = enemy.get_instance_id()
	if _active_token_owner == id:
		return true
	return _active_token_owner == -1 and _token_cooldown_timer <= 0.0


func request_attack_token(enemy: Node3D) -> bool:
	if enemy == null:
		return false
	var id: int = enemy.get_instance_id()
	if _active_token_owner == id:
		return true
	if _active_token_owner != -1 or _token_cooldown_timer > 0.0:
		return false
	_active_token_owner = id
	return true


func release_attack_token(enemy: Node3D) -> void:
	if enemy == null:
		return
	if _active_token_owner == enemy.get_instance_id():
		_active_token_owner = -1
		_token_cooldown_timer = ATTACK_TOKEN_STAGGER_SEC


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
