class_name StressedColumn
extends StaticBody3D
## Cracked limestone pillar that shifts from crushing load to stretching tension under Weight Shift.
## Once flipped to tension, one pistol shot or heavy strike snaps it open cleanly.

signal flipped_to_tension(col: StressedColumn)
signal snapped(col: StressedColumn)

var in_tension: bool = false
var is_snapped: bool = false
var _mesh: MeshInstance3D = null
var _mat: StandardMaterial3D = null


func _ready() -> void:
	collision_layer = 1 | 16
	collision_mask = 0
	if get_child_count() == 0:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.5, 4.6, 1.8)
		cs.shape = bs
		cs.position = Vector3(0.0, 2.3, 0.0)
		add_child(cs)
	_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.4, 4.6, 1.6)
	_mesh.mesh = bm
	_mesh.position = Vector3(0.0, 2.3, 0.0)
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.72, 0.62, 0.44, 1.0)
	_mat.emission_enabled = true
	_mat.emission = Color(0.95, 0.68, 0.20, 1.0)
	_mat.emission_energy_multiplier = 0.25
	_mesh.material_override = _mat
	add_child(_mesh)


func is_red_unblockable_active() -> bool:
	return false


func flip_to_tension() -> void:
	if is_snapped or in_tension:
		return
	in_tension = true
	_mat.albedo_color = Color(0.95, 0.40, 0.24, 1.0)
	_mat.emission = Color(0.24, 0.90, 1.0, 1.0)
	_mat.emission_energy_multiplier = 0.95
	AudioManager.play_sfx(&"stone_recall_chime", 0.08, -4.0)
	flipped_to_tension.emit(self)


func take_bullet_hit(_dmg: int, _is_head: bool = false) -> void:
	if is_snapped:
		return
	if not in_tension:
		AudioManager.play_sfx(&"sword_parry_clang", 0.05, -6.0)
		return
	_snap_open()


func take_melee_hit(_dmg: int, _posture: int = 0) -> void:
	if is_snapped or not in_tension:
		return
	_snap_open()


func _snap_open() -> void:
	is_snapped = true
	collision_layer = 0
	visible = false
	AudioManager.play_sfx(&"mind_lie_shatter", 0.04, -2.0)
	snapped.emit(self)
