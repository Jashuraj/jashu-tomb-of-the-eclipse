class_name LeverMechanism
extends Area3D
## Reusable physical lever mechanism (D15): pull_once, hold, or multi_position.
## Emits lever_changed(lever_id, state_index) and visibly drives linked doors, bridges, lifts, or traps.

signal lever_changed(lever_id: String, state_index: int)

enum LeverMode {
	PULL_ONCE,
	HOLD,
	MULTI_POSITION,
}

const TEX_LEVER: String = "res://assets/sprites/props/prop_lever.png"
const TEX_LEVER_PULLED: String = "res://assets/sprites/props/prop_lever_pulled.png"

@export var level_id: int = 1
@export var lever_id: String = "lever_1"
@export var mode: LeverMode = LeverMode.PULL_ONCE
@export var num_positions: int = 2
@export var persist_state: bool = true
@export var linked_targets: Array[Node3D] = []
@export var gate_open_offset_y: float = 4.2

var state_index: int = 0
var _player_inside: JashuPlayer = null
var _base_sprite: Sprite3D = null
var _tex_idle: Texture2D = null
var _tex_pulled: Texture2D = null
var _arm: Node3D = null
var _base_positions: Dictionary = {}


func _ready() -> void:
	add_to_group(&"lever_interactable")
	collision_layer = 16
	collision_mask = 2
	monitoring = true
	monitorable = false
	_build_visuals()
	for t: Node3D in linked_targets:
		if t != null:
			_base_positions[t.get_instance_id()] = t.position
	if persist_state:
		var saved: int = int(CheckpointManager.get_puzzle_state(level_id, lever_id, 0))
		if saved != 0:
			state_index = saved
			_apply_visual_angle(false)
			_apply_targets(false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _build_visuals() -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.8, 2.0, 2.0)
	cs.shape = sh
	cs.position = Vector3(0.0, 0.9, 0.0)
	add_child(cs)

	_base_sprite = Sprite3D.new()
	if ResourceLoader.exists(TEX_LEVER):
		_tex_idle = load(TEX_LEVER) as Texture2D
		_base_sprite.texture = _tex_idle
	if ResourceLoader.exists(TEX_LEVER_PULLED):
		_tex_pulled = load(TEX_LEVER_PULLED) as Texture2D
	_base_sprite.pixel_size = 0.0038
	_base_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_base_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var lh: float = float(_tex_idle.get_height()) if _tex_idle != null else 295.0
	_base_sprite.position = Vector3(0.0, lh * 0.0038 * 0.5, -0.18)
	add_child(_base_sprite)

	_arm = Node3D.new()
	_arm.visible = (_tex_pulled == null)
	_arm.position = Vector3(0.0, 0.36, -0.14)
	var rod := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.11, 1.05, 0.11)
	rod.mesh = bm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.76, 0.62, 0.34, 1.0)
	rm.metallic = 0.72
	rod.material_override = rm
	rod.position = Vector3(0.0, 0.52, 0.0)
	_arm.add_child(rod)
	add_child(_arm)
	_apply_visual_angle(false)


func _physics_process(_delta: float) -> void:
	if _player_inside == null or not is_instance_valid(_player_inside):
		return
	if mode == LeverMode.HOLD:
		var holding: bool = Input.is_action_pressed(&"interact")
		var desired: int = 1 if holding else 0
		if desired != state_index:
			state_index = desired
			_apply_visual_angle(true)
			_apply_targets(true)
			lever_changed.emit(lever_id, state_index)
	elif Input.is_action_just_pressed(&"interact"):
		pull()


func pull() -> int:
	if mode == LeverMode.PULL_ONCE and state_index >= 1:
		return state_index
	if mode == LeverMode.MULTI_POSITION:
		state_index = (state_index + 1) % maxi(2, num_positions)
	else:
		state_index = 1
	AudioManager.play_sfx(&"lever_pull", 0.05, -2.0)
	_apply_visual_angle(true)
	_apply_targets(true)
	if persist_state:
		CheckpointManager.set_puzzle_state(level_id, lever_id, state_index)
	lever_changed.emit(lever_id, state_index)
	return state_index


func _apply_visual_angle(animate: bool) -> void:
	if _base_sprite != null and _tex_idle != null and _tex_pulled != null:
		_base_sprite.texture = _tex_pulled if state_index >= 1 else _tex_idle
	if _arm == null:
		return
	var target_deg: float = -34.0
	if mode == LeverMode.MULTI_POSITION and num_positions > 2:
		var t: float = float(state_index) / float(num_positions - 1)
		target_deg = lerpf(-38.0, 38.0, t)
	elif state_index >= 1:
		target_deg = 34.0
	if animate:
		var tw: Tween = create_tween()
		tw.tween_property(_arm, "rotation_degrees:z", target_deg, 0.22).set_trans(Tween.TRANS_BACK)
	else:
		_arm.rotation_degrees.z = target_deg


func _apply_targets(animate: bool) -> void:
	var active: bool = (state_index > 0)
	for t: Node3D in linked_targets:
		if t == null or not is_instance_valid(t):
			continue
		if t.has_method(&"set_trap_enabled"):
			t.call(&"set_trap_enabled", not active)
		elif t.has_method(&"set_lever_state"):
			t.call(&"set_lever_state", state_index)
		else:
			var bp: Vector3 = _base_positions.get(t.get_instance_id(), t.position) as Vector3
			var target_y: float = bp.y + (gate_open_offset_y if active else 0.0)
			if t is CollisionObject3D:
				(t as CollisionObject3D).collision_layer = 0 if active else 1
			if animate:
				var tw: Tween = create_tween()
				tw.tween_property(t, "position:y", target_y, 0.55).set_trans(Tween.TRANS_CUBIC)
			else:
				t.position.y = target_y


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer:
		_player_inside = body as JashuPlayer
		if mode != LeverMode.PULL_ONCE or state_index == 0:
			_player_inside.set_external_prompt("[E] HOLD LEVER" if mode == LeverMode.HOLD else "[E] PULL LEVER")


func _on_body_exited(body: Node3D) -> void:
	if body == _player_inside:
		_player_inside = null
