class_name TimedPressurePlate
extends Area3D
## Prince of Persia inspired timed floor switch that opens a linked gate until timer expires.

signal plate_triggered(duration_sec: float)
signal plate_expired()

@export var open_duration_sec: float = 6.5

var linked_gate: StaticBody3D = null
var _active_timer: float = 0.0
var _tick_accum: float = 0.0
var _plate_mesh: MeshInstance3D = null
var _ring_mat: StandardMaterial3D = null
var _label: Label3D = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	_build_visuals()


func _build_visuals() -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.9, 0.55, 1.8)
	cs.shape = sh
	cs.position = Vector3(0.0, 0.25, 0.0)
	add_child(cs)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.68, 0.54, 0.30, 1.0)
	mat.metallic = 0.72
	mat.roughness = 0.35

	_ring_mat = StandardMaterial3D.new()
	_ring_mat.albedo_color = Color(0.24, 0.88, 0.92, 1.0)
	_ring_mat.emission_enabled = true
	_ring_mat.emission = Color(0.20, 0.86, 0.96, 1.0)
	_ring_mat.emission_energy_multiplier = 1.4

	_plate_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.75, 0.14, 1.75)
	_plate_mesh.mesh = bm
	_plate_mesh.material_override = mat
	_plate_mesh.position = Vector3(0.0, 0.07, 0.0)
	add_child(_plate_mesh)

	const PLATE_TEX := "res://assets/sprites/props/prop_pressure_plate.png"
	if ResourceLoader.exists(PLATE_TEX):
		var sp := Sprite3D.new()
		var tex: Texture2D = load(PLATE_TEX) as Texture2D
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = true
		sp.pixel_size = 2.15 / maxf(float(tex.get_width()), 1.0)
		sp.position = Vector3(0.0, 0.34, 0.20)
		_plate_mesh.add_child(sp)
		_plate_mesh.transparency = 1.0

	_label = Label3D.new()
	_label.text = "STEP TO OPEN"
	_label.font_size = 26
	EclipseAAATheme.style_label_3d(_label, false, Color(0.96, 0.84, 0.48, 0.96))
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position = Vector3(0.0, 1.45, 0.0)
	add_child(_label)


func trigger() -> void:
	_active_timer = open_duration_sec
	_tick_accum = 0.0
	_plate_mesh.position.y = 0.015
	_ring_mat.emission = Color(1.0, 0.68, 0.18, 1.0)
	if linked_gate != null and is_instance_valid(linked_gate):
		linked_gate.visible = false
		linked_gate.collision_layer = 0
	AudioManager.play_sfx_near(global_position, &"stone_recall_chime", 14.0, 0.05, -8.0)
	plate_triggered.emit(open_duration_sec)


func is_open() -> bool:
	return _active_timer > 0.0


func _physics_process(delta: float) -> void:
	for b: Node3D in get_overlapping_bodies():
		if b is JashuPlayer and _active_timer <= 0.1:
			trigger()
			break

	if _active_timer > 0.0:
		_active_timer = maxf(_active_timer - delta, 0.0)
		_tick_accum += delta
		_label.text = "GATE OPEN: %.1fs" % _active_timer
		if _tick_accum >= 0.75:
			_tick_accum = 0.0
			AudioManager.play_sfx_near(global_position, &"ui_click", 14.0, 0.10, -10.0)
		if _active_timer <= 0.0:
			_plate_mesh.position.y = 0.07
			_ring_mat.emission = Color(0.20, 0.86, 0.96, 1.0)
			_label.text = "STEP TO OPEN"
			if linked_gate != null and is_instance_valid(linked_gate):
				linked_gate.visible = true
				linked_gate.collision_layer = 1
			AudioManager.play_sfx_near(global_position, &"hit_thud", 14.0, 0.06, -6.0)
			plate_expired.emit()
