class_name ChainTraversal
extends Area3D
## Reusable marked climbable/swinging/horizontal chain system (D15).
## Only marked ChainTraversal nodes are grabbable; decorative ropes stay non-interactive.
## Reuses existing Input Map: interact to grab/release, move_up/down/left/right to climb, jump to launch.

signal player_grabbed(chain: ChainTraversal)
signal player_released(chain: ChainTraversal)

enum ChainVariant {
	VERTICAL,
	HANGING_SWING,
	HORIZONTAL,
}

const TEX_CHAIN: String = "res://assets/sprites/props/prop_climb_chain.png"

@export var variant: ChainVariant = ChainVariant.VERTICAL
@export var length_m: float = 5.5
@export var sway_angle_deg: float = 20.0
@export var sway_period_sec: float = 2.8
@export var climb_speed: float = 4.2
@export var connected_ledge: ClimbableLedge = null

var _pivot: Node3D = null
var _collision_shape: CollisionShape3D = null
var _time: float = 0.0
var _holder: JashuPlayer = null
var _grab_progress: float = 0.5 # 0 = anchor/top/left, 1 = end/bottom/right
var _grabbed_physics_frame: int = -1
var _swing_angle_rad: float = 0.0
var _swing_ang_vel: float = 0.0


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	monitoring = true
	monitorable = false
	_build_visuals()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _build_visuals() -> void:
	_pivot = Node3D.new()
	add_child(_pivot)

	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var grab_mult: float = CraftingDB.get_grip_grab_multiplier() if CraftingDB != null else 1.0
	if variant == ChainVariant.HORIZONTAL:
		sh.size = Vector3(length_m, 1.45 * grab_mult, 2.0)
		cs.position = Vector3(0.0, 0.0, 0.0)
	else:
		sh.size = Vector3(1.55 * grab_mult, length_m, 2.0)
		cs.position = Vector3(0.0, -length_m * 0.5, 0.0)
	cs.shape = sh
	_collision_shape = cs
	add_child(cs)

	var chain_tex: Texture2D = load(TEX_CHAIN) as Texture2D if ResourceLoader.exists(TEX_CHAIN) else null
	var px_sz: float = 0.0020
	var seg_h: float = (float(chain_tex.get_height()) * px_sz) if chain_tex != null else 1.02
	var seg_count: int = maxi(1, int(ceilf(length_m / maxf(seg_h * 0.82, 0.35))))
	var span: float = maxf(0.0, length_m - seg_h)
	for si: int in seg_count:
		var sp := Sprite3D.new()
		sp.texture = chain_tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.pixel_size = px_sz
		sp.region_enabled = false
		var t_pos: float = (float(si) / float(maxi(1, seg_count - 1))) if seg_count > 1 else 0.5
		if variant == ChainVariant.HORIZONTAL:
			sp.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			sp.position = Vector3(-span * 0.5 + t_pos * span, 0.0, -0.08 + float(si % 2) * 0.004)
		else:
			var y_center: float = (-seg_h * 0.5 - t_pos * span) if seg_count > 1 else (-length_m * 0.5)
			sp.position = Vector3(0.0, y_center, -0.08 + float(si % 2) * 0.004)
		_pivot.add_child(sp)
	# Overhead iron pulley shackle and bottom counterweight ring so chain ends cleanly.
	if variant != ChainVariant.HORIZONTAL:
		var iron_mat := StandardMaterial3D.new()
		iron_mat.albedo_color = Color(0.32, 0.35, 0.40, 1.0)
		iron_mat.metallic = 0.45
		iron_mat.roughness = 0.48
		var shackle := MeshInstance3D.new()
		shackle.name = "ChainShackle"
		var shm := BoxMesh.new()
		shm.size = Vector3(0.28, 0.24, 0.24)
		shackle.mesh = shm
		shackle.material_override = iron_mat
		shackle.position = Vector3(0.0, 0.04, -0.08)
		_pivot.add_child(shackle)
		var ring := MeshInstance3D.new()
		ring.name = "ChainEndWeight"
		var rm := CylinderMesh.new()
		rm.top_radius = 0.11
		rm.bottom_radius = 0.11
		rm.height = 0.08
		ring.mesh = rm
		ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		ring.material_override = iron_mat
		ring.position = Vector3(0.0, -length_m + 0.04, -0.08)
		_pivot.add_child(ring)


func _physics_process(delta: float) -> void:
	_time += delta
	var holding: bool = _holder != null and is_instance_valid(_holder)
	if _holder != null and (not is_instance_valid(_holder) or _holder._is_dead):
		release_player(Vector3.ZERO)
		holding = false
	if variant != ChainVariant.HORIZONTAL:
		var max_ang: float = deg_to_rad(46.0 if variant == ChainVariant.HANGING_SWING else 28.0)
		var g_eff: float = 9.8 / maxf(length_m * 0.65, 1.4)
		if holding:
			var ax_swing: float = Input.get_axis(&"move_left", &"move_right")
			if absf(ax_swing) > 0.05:
				_swing_ang_vel += ax_swing * 4.4 * delta
			_swing_ang_vel += -g_eff * sin(_swing_angle_rad) * delta
			_swing_ang_vel *= exp(-1.10 * delta)
			_swing_angle_rad = clampf(_swing_angle_rad + _swing_ang_vel * delta, -max_ang, max_ang)
			if absf(_swing_angle_rad) >= max_ang:
				_swing_ang_vel *= -0.25
		elif variant == ChainVariant.HANGING_SWING:
			# Gentle idle harbor sway when unoccupied, keeping pendulum continuity after release.
			var omega: float = TAU / maxf(sway_period_sec, 1.0)
			var ambient: float = deg_to_rad(minf(sway_angle_deg, 18.0)) * sin(_time * omega)
			_swing_ang_vel += -g_eff * sin(_swing_angle_rad - ambient) * delta
			_swing_ang_vel *= exp(-2.2 * delta)
			_swing_angle_rad = clampf(_swing_angle_rad + _swing_ang_vel * delta, -max_ang, max_ang)
		else:
			_swing_ang_vel += -g_eff * sin(_swing_angle_rad) * delta
			_swing_ang_vel *= exp(-3.4 * delta)
			_swing_angle_rad = clampf(_swing_angle_rad + _swing_ang_vel * delta, -max_ang, max_ang)
		_pivot.rotation.z = _swing_angle_rad
		if _collision_shape != null:
			_collision_shape.position = Vector3(sin(_swing_angle_rad) * length_m * 0.5, -cos(_swing_angle_rad) * length_m * 0.5, 0.0)
			_collision_shape.rotation.z = _swing_angle_rad

	if holding:
		var spd: float = climb_speed * CraftingDB.get_grip_climb_multiplier()
		if variant == ChainVariant.HORIZONTAL:
			var ax: float = Input.get_axis(&"move_left", &"move_right")
			_grab_progress = clampf(_grab_progress + (ax * spd * delta) / maxf(length_m, 0.5), 0.05, 0.95)
		else:
			var ay: float = Input.get_axis(&"move_up", &"move_down")
			_grab_progress = clampf(_grab_progress + (ay * spd * delta) / maxf(length_m, 0.5), 0.05, 0.95)
			var ax_face: float = Input.get_axis(&"move_left", &"move_right")
			if absf(ax_face) > 0.2:
				_holder.facing = 1 if ax_face > 0.0 else -1
		_holder.global_position = get_world_grip_position()
		_holder.velocity = Vector3.ZERO
		if Engine.get_physics_frames() == _grabbed_physics_frame:
			return
		if Input.is_action_just_pressed(&"jump"):
			var move_ax: float = Input.get_axis(&"move_left", &"move_right")
			var pushing_away_from_ledge: bool = false
			if connected_ledge != null and is_instance_valid(connected_ledge):
				var ledge_dir: float = signf(connected_ledge.global_position.x - get_world_grip_position().x)
				pushing_away_from_ledge = (ledge_dir != 0.0 and move_ax * ledge_dir < -0.25)
			if not pushing_away_from_ledge and connected_ledge != null and is_instance_valid(connected_ledge) and _try_transfer_to_connected_ledge(_holder):
				return
			var launch_dir: float = float(_holder.facing)
			var tang_vel: float = _swing_ang_vel * maxf(_grab_progress * length_m, 1.5)
			release_player(Vector3(launch_dir * 6.8 + tang_vel * 1.15, 9.6, 0.0))
		elif Input.is_action_just_pressed(&"interact"):
			release_player(Vector3(_swing_ang_vel * length_m * 0.45, 0.0, 0.0))


func is_player_in_reach(p: JashuPlayer) -> bool:
	if p == null or not is_instance_valid(p) or p._is_dead:
		return false
	var grab_mult: float = CraftingDB.get_grip_grab_multiplier() if CraftingDB != null else 1.0
	var pp: Vector3 = p.global_position
	if variant == ChainVariant.HORIZONTAL:
		return absf(pp.x - global_position.x) <= length_m * 0.5 + 0.8 and absf(pp.y - global_position.y) <= 1.8 * grab_mult
	var bot_pt: Vector3 = global_position + (_pivot.transform.basis * Vector3(0.0, -length_m, 0.0))
	var min_x: float = minf(global_position.x, bot_pt.x) - 1.35 * grab_mult
	var max_x: float = maxf(global_position.x, bot_pt.x) + 1.35 * grab_mult
	var bot_y: float = minf(global_position.y, bot_pt.y)
	var min_y: float = bot_y - 0.9
	var max_y: float = maxf(global_position.y, bot_pt.y) + 0.6
	var vert_ok: bool = pp.y <= max_y and (pp.y >= min_y or (pp.y + 1.0) >= (bot_y - 0.35))
	return pp.x >= min_x and pp.x <= max_x and vert_ok


func get_world_grip_position() -> Vector3:
	if variant == ChainVariant.HORIZONTAL:
		return global_position + Vector3((_grab_progress - 0.5) * length_m, -0.5, 0.0)
	var local_pt := Vector3(0.0, -_grab_progress * length_m, 0.0)
	var rotated: Vector3 = _pivot.transform.basis * local_pt
	return global_position + Vector3(rotated.x, rotated.y, 0.0)


func grab_player(p: JashuPlayer) -> void:
	if p == null or _holder == p:
		return
	_holder = p
	_grabbed_physics_frame = Engine.get_physics_frames()
	if variant != ChainVariant.HORIZONTAL:
		_swing_ang_vel += clampf(p.velocity.x * 0.24, -2.2, 2.2)
	if variant == ChainVariant.HORIZONTAL:
		_grab_progress = clampf((p.global_position.x - global_position.x) / maxf(length_m, 0.5) + 0.5, 0.05, 0.95)
	else:
		_grab_progress = clampf((global_position.y - p.global_position.y) / maxf(length_m, 0.5), 0.05, 0.95)
	p.set_external_prompt("[A/D] SWING  •  [W/S] CLIMB  •  [SPACE] JUMP  •  [E] DROP")
	AudioManager.play_sfx(&"chain_grab", 0.05, -3.0)
	player_grabbed.emit(self)


func release_player(launch_vel: Vector3) -> void:
	if _holder == null:
		return
	var p: JashuPlayer = _holder
	_holder = null
	if is_instance_valid(p):
		p.velocity = launch_vel
		if p.has_method(&"clear_active_chain"):
			p.call(&"clear_active_chain", self)
		if not is_player_in_reach(p) and p.has_method(&"unregister_chain"):
			p.call(&"unregister_chain", self)
	player_released.emit(self)


func _try_transfer_to_connected_ledge(p: JashuPlayer) -> bool:
	if p == null or connected_ledge == null or not is_instance_valid(connected_ledge):
		return false
	var grip_pos: Vector3 = get_world_grip_position()
	var nearest_x: float = connected_ledge.clamp_hang_x(grip_pos.x)
	var target_pt := Vector3(nearest_x, connected_ledge.get_top_y(), connected_ledge.safe_stand_z)
	if grip_pos.distance_to(target_pt) > 3.6:
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if not connected_ledge.has_line_of_sight(grip_pos, space, [p.get_rid()]):
		return false
	release_player(Vector3.ZERO)
	if p.has_method(&"attach_to_ledge"):
		return bool(p.call(&"attach_to_ledge", connected_ledge, nearest_x))
	return false


func is_holding_player() -> bool:
	return _holder != null


func request_drop_from_player(p: JashuPlayer) -> void:
	if p == null or _holder != p:
		return
	if Engine.get_physics_frames() == _grabbed_physics_frame:
		return
	release_player(Vector3(_swing_ang_vel * length_m * 0.45, 0.0, 0.0))


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer:
		var p: JashuPlayer = body as JashuPlayer
		if p.has_method(&"register_chain"):
			p.call(&"register_chain", self)
		if p.has_method(&"_refresh_context_prompt"):
			p.call(&"_refresh_context_prompt")


func _on_body_exited(body: Node3D) -> void:
	if body is JashuPlayer:
		if body.has_method(&"unregister_chain") and body != _holder:
			body.call(&"unregister_chain", self)
