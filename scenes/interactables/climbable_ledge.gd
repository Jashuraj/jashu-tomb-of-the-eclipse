class_name ClimbableLedge
extends Area3D
## Explicit marked climbable ledge edge (separate from WallRunZone and ChainTraversal).
## Only explicitly placed ClimbableLedge nodes can be caught; solid walls never auto-grab.
## Collision layer 64 keeps ledge triggers isolated from World (1), Interactables (16), and WallRun (32).

signal player_grabbed(ledge: ClimbableLedge)
signal player_mantled(ledge: ClimbableLedge)
signal player_dropped(ledge: ClimbableLedge)

enum ApproachSide {
	BOTH,
	LEFT,
	RIGHT,
}

const MASK_WORLD: int = 1
const HAND_OFFSET_Y: float = 1.80
const PLAYER_STAND_BOX := Vector3(0.68, 1.78, 0.72)

@export var ledge_id: String = ""
@export var width_m: float = 4.0
@export var approach_side: ApproachSide = ApproachSide.BOTH
@export var safe_stand_z: float = 0.0
@export var landing_inset_x: float = 0.45
@export var hang_drop_y: float = 1.92
@export var marker_z_offset: float = 0.14
@export var hang_visual_z_offset: float = 0.42
@export var edge_reach_x: float = 0.90
@export var grab_below_top_y: float = 0.70
@export var grab_above_top_y: float = 0.65
@export var allow_drop: bool = true
@export var debug_marker_visible: bool = true
@export var platform_body: CollisionObject3D = null
@export var connected_ledge_left: ClimbableLedge = null
@export var connected_ledge_right: ClimbableLedge = null
@export var connected_chain: ChainTraversal = null

var _chalk_mat: StandardMaterial3D = null


func _ready() -> void:
	collision_layer = 64
	collision_mask = 2
	monitoring = true
	monitorable = false
	_build_trigger_and_marker()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _build_trigger_and_marker() -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(width_m + edge_reach_x * 2.0, 2.25, 2.4)
	cs.shape = sh
	cs.position = Vector3(0.0, -0.55, 0.0)
	add_child(cs)

	if not debug_marker_visible:
		return

	_chalk_mat = StandardMaterial3D.new()
	_chalk_mat.albedo_color = Color(0.86, 0.72, 0.36, 0.88)
	_chalk_mat.emission_enabled = true
	_chalk_mat.emission = Color(0.82, 0.62, 0.20)
	_chalk_mat.emission_energy_multiplier = 0.22
	_chalk_mat.roughness = 0.72

	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.36, 0.40, 0.46, 1.0)
	iron_mat.metallic = 0.42
	iron_mat.roughness = 0.48

	var rail := MeshInstance3D.new()
	rail.name = "SteelGripRail"
	var rm := BoxMesh.new()
	rm.size = Vector3(width_m + 0.08, 0.08, 0.14)
	rail.mesh = rm
	rail.material_override = iron_mat
	rail.position = Vector3(0.0, -0.05, marker_z_offset - 0.02)
	add_child(rail)

	var strip := MeshInstance3D.new()
	strip.name = "ChalkGripStrip"
	var sm := BoxMesh.new()
	sm.size = Vector3(maxf(0.4, width_m - 0.16), 0.042, 0.11)
	strip.mesh = sm
	strip.material_override = _chalk_mat
	strip.position = Vector3(0.0, 0.005, marker_z_offset)
	add_child(strip)

	var bracket_count: int = maxi(2, int(round(width_m / 2.2)) + 1)
	var half_span: float = maxf(0.15, width_m * 0.5 - 0.18)
	for bi: int in bracket_count:
		var t: float = float(bi) / float(maxi(1, bracket_count - 1))
		var bx: float = lerpf(-half_span, half_span, t)
		var br := MeshInstance3D.new()
		br.name = "GripBracketL" if bi == 0 else ("GripBracketR" if bi == bracket_count - 1 else "GripBracket_%d" % bi)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 0.16, 0.18)
		br.mesh = bm
		br.material_override = iron_mat
		br.position = Vector3(bx, -0.06, marker_z_offset)
		add_child(br)


func set_active_highlight(active: bool) -> void:
	if _chalk_mat == null:
		return
	_chalk_mat.emission_energy_multiplier = 0.85 if active else 0.22


func get_left_x() -> float:
	return global_position.x - width_m * 0.5


func get_right_x() -> float:
	return global_position.x + width_m * 0.5


func get_top_y() -> float:
	return global_position.y


func clamp_hang_x(world_x: float) -> float:
	var pad: float = minf(0.20, width_m * 0.25)
	return clampf(world_x, get_left_x() + pad, get_right_x() - pad)


func get_hang_pos(world_x: float) -> Vector3:
	return Vector3(clamp_hang_x(world_x), get_top_y() - hang_drop_y, safe_stand_z)


func get_stand_pos(world_x: float) -> Vector3:
	var inset: float = minf(landing_inset_x, width_m * 0.35)
	var lx: float = clampf(world_x, get_left_x() + inset, get_right_x() - inset)
	return Vector3(lx, get_top_y() + 0.05, safe_stand_z)


func _build_exclude_rids(extra_exclude: Array[RID]) -> Array[RID]:
	var excl: Array[RID] = extra_exclude.duplicate()
	if platform_body != null and is_instance_valid(platform_body):
		excl.append(platform_body.get_rid())
	return excl


func has_line_of_sight(player_pos: Vector3, space_state: PhysicsDirectSpaceState3D, extra_exclude: Array[RID] = []) -> bool:
	if space_state == null:
		return false
	var target_x: float = clamp_hang_x(player_pos.x)
	var chest_pos := Vector3(player_pos.x, player_pos.y + 1.25, safe_stand_z)
	var edge_pos := Vector3(target_x, get_top_y() + 0.12, safe_stand_z)
	var query := PhysicsRayQueryParameters3D.create(chest_pos, edge_pos, MASK_WORLD)
	query.exclude = _build_exclude_rids(extra_exclude)
	return space_state.intersect_ray(query).is_empty()


func has_stand_clearance(world_x: float, space_state: PhysicsDirectSpaceState3D, extra_exclude: Array[RID] = []) -> bool:
	if space_state == null:
		return false
	var stand_pos: Vector3 = get_stand_pos(world_x)
	var shape := BoxShape3D.new()
	shape.size = PLAYER_STAND_BOX
	var qp := PhysicsShapeQueryParameters3D.new()
	qp.shape = shape
	qp.collision_mask = MASK_WORLD
	qp.transform = Transform3D(Basis.IDENTITY, stand_pos + Vector3(0.0, 0.95, 0.0))
	qp.exclude = extra_exclude.duplicate()
	return space_state.intersect_shape(qp, 1).is_empty()


func is_approach_allowed(player_x: float, player_facing: int) -> bool:
	match approach_side:
		ApproachSide.LEFT:
			return player_x <= global_position.x + 0.15 and player_facing >= 0
		ApproachSide.RIGHT:
			return player_x >= global_position.x - 0.15 and player_facing <= 0
		_:
			return true


func can_player_grab(player: Node3D, space_state: PhysicsDirectSpaceState3D) -> bool:
	if player == null or not is_instance_valid(player):
		return false
	var ppos: Vector3 = player.global_position
	if absf(ppos.z - safe_stand_z) > 1.25:
		return false
	if ppos.x < get_left_x() - edge_reach_x or ppos.x > get_right_x() + edge_reach_x:
		return false
	var hand_y: float = ppos.y + HAND_OFFSET_Y
	var top_y: float = get_top_y()
	if hand_y < top_y - grab_below_top_y or hand_y > top_y + grab_above_top_y:
		return false
	# Prevent snapping down onto a ledge the player is already standing/jumping far above.
	if ppos.y >= top_y - 0.35:
		return false
	var p_facing: int = int(player.get("facing")) if "facing" in player else 1
	if not is_approach_allowed(ppos.x, p_facing):
		return false
	var excl: Array[RID] = []
	if player is CollisionObject3D:
		excl.append((player as CollisionObject3D).get_rid())
	return has_line_of_sight(ppos, space_state, excl)


func notify_grabbed() -> void:
	set_active_highlight(true)
	player_grabbed.emit(self)


func notify_mantled() -> void:
	set_active_highlight(false)
	player_mantled.emit(self)


func notify_dropped() -> void:
	set_active_highlight(false)
	player_dropped.emit(self)


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer and body.has_method(&"register_ledge"):
		body.call(&"register_ledge", self)


func _on_body_exited(body: Node3D) -> void:
	if body is JashuPlayer and body.has_method(&"unregister_ledge"):
		body.call(&"unregister_ledge", self)
