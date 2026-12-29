class_name StoneRecallZone
extends Area3D
## Reusable Stone Recall echo anchor emitting subtle pulsing cyan dust motes (gl_compatibility safe).

signal recall_activated(zone: StoneRecallZone)
signal mind_lie_broken(echo_id: StringName, clue_id: StringName, secret_note: String)

@export var echo_id: StringName = &"default_echo"
@export var echo_title: String = "MEMORY ECHO"
@export var lucidity_cost: int = 6
@export var zone_size: Vector3 = Vector3(3.2, 2.8, 2.4)

var echo_data: Dictionary = {}
var is_lie_broken: bool = false
var _motes: MultiMeshInstance3D = null
var _mote_mat: StandardMaterial3D = null
var _pulse_time: float = 0.0


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	_ensure_collision_shape()
	_build_dust_motes()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func set_echo_data(data: Dictionary) -> void:
	echo_data = data.duplicate(true)
	if echo_data.has("echo_id"):
		echo_id = StringName(str(echo_data["echo_id"]))
	if echo_data.has("title"):
		echo_title = str(echo_data["title"])


func get_echo_data() -> Dictionary:
	return echo_data


func mark_lie_broken(clue_id: StringName, secret_note: String) -> void:
	if is_lie_broken:
		return
	is_lie_broken = true
	if _mote_mat != null:
		_mote_mat.albedo_color = Color(0.95, 0.78, 0.30, 0.85)
	mind_lie_broken.emit(echo_id, clue_id, secret_note)


func notify_activated() -> void:
	recall_activated.emit(self)


func _ensure_collision_shape() -> void:
	for c: Node in get_children():
		if c is CollisionShape3D:
			return
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = zone_size
	cs.shape = box
	cs.position = Vector3(0.0, zone_size.y * 0.5, 0.0)
	add_child(cs)


func _build_dust_motes() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 12
	var speck := SphereMesh.new()
	speck.radius = 0.032
	speck.height = 0.064
	speck.radial_segments = 8
	speck.rings = 4
	mm.mesh = speck
	for i: int in 12:
		var ang: float = float(i) * (TAU / 12.0)
		var r: float = 0.50 + float(i % 3) * 0.28
		var pos := Vector3(cos(ang) * r, 0.30 + float(i % 4) * 0.34, sin(ang) * 0.42)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))

	_mote_mat = StandardMaterial3D.new()
	_mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mote_mat.albedo_color = Color(0.28, 0.88, 0.96, 0.42)
	_mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mote_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD

	_motes = MultiMeshInstance3D.new()
	_motes.name = "CyanDustMotes"
	_motes.multimesh = mm
	_motes.material_override = _mote_mat
	_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_motes)

	# Subtle ground marker rune ring (soft radial torus instead of flat cyan box).
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "StoneRuneRing"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.86
	ring_mesh.outer_radius = 0.96
	ring_mesh.rings = 24
	ring_mesh.ring_segments = 8
	ring_mi.mesh = ring_mesh
	ring_mi.position = Vector3(0.0, 0.03, 0.0)
	ring_mi.scale = Vector3(1.0, 0.35, 0.55)
	ring_mi.material_override = _mote_mat
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring_mi)


func _process(delta: float) -> void:
	_pulse_time += delta
	if _motes != null:
		_motes.position.y = sin(_pulse_time * 2.1) * 0.14
	if _mote_mat != null:
		var wave: float = 0.5 + 0.5 * sin(_pulse_time * 3.4)
		_mote_mat.albedo_color.a = 0.24 + wave * 0.22


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer:
		(body as JashuPlayer).register_stone_recall_zone(self)


func _on_body_exited(body: Node3D) -> void:
	if body is JashuPlayer:
		(body as JashuPlayer).unregister_stone_recall_zone(self)
