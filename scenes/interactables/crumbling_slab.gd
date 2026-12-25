class_name CrumblingSlab
extends StaticBody3D
## Reusable UnstableFloorSegment (Blueprint v2.0 + legacy CrumblingSlab compatibility).
## Explicit states: stable -> warning -> collapse -> collapsed -> reset.
## Set auto_reform = false (default for Blueprint v2.0 sprint runs) so tiles stay collapsed until reset().

signal warning_started(seg: CrumblingSlab)
signal collapsed(seg: CrumblingSlab)
signal segment_reset(seg: CrumblingSlab)

@export var size_m: Vector3 = Vector3(3.0, 0.65, 3.6)
@export var crumble_delay_sec: float = 0.65
@export var auto_reform: bool = false
@export var reform_delay_sec: float = 3.8
@export var visual_skin: StringName = &"stone" # &"stone", &"wood", &"steel", &"train_roof"

var _state: StringName = &"solid"
var _timer: float = 0.0
var _base_pos: Vector3 = Vector3.ZERO
var _mesh: MeshInstance3D = null
var _col: CollisionShape3D = null
var _sensor: Area3D = null
var _dust: CPUParticles3D = null


func _ready() -> void:
	_base_pos = position
	collision_layer = 1
	collision_mask = 0
	_build_visuals()


func _build_visuals() -> void:
	_col = CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size_m
	_col.shape = sh
	add_child(_col)

	var mat := StandardMaterial3D.new()
	mat.roughness = 0.85
	match visual_skin:
		&"wood":
			mat.albedo_color = Color(0.42, 0.28, 0.16, 1.0)
			if ResourceLoader.exists("res://assets/textures/pier_nine/tex_barge_wood.png"):
				mat.albedo_texture = load("res://assets/textures/pier_nine/tex_barge_wood.png") as Texture2D
				mat.albedo_color = Color(0.95, 0.78, 0.62, 1.0)
		&"steel", &"train_roof":
			mat.albedo_color = Color(0.28, 0.30, 0.34, 1.0)
			mat.metallic = 0.55
			if ResourceLoader.exists("res://assets/textures/pier_nine/tex_container_rust.png"):
				mat.albedo_texture = load("res://assets/textures/pier_nine/tex_container_rust.png") as Texture2D
				mat.albedo_color = Color(0.88, 0.76, 0.64, 1.0)
		_:
			mat.albedo_color = Color(0.56, 0.44, 0.30, 1.0)

	_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size_m
	_mesh.mesh = bm
	_mesh.material_override = mat
	add_child(_mesh)

	if visual_skin == &"stone":
		const SLAB_TEX := "res://assets/sprites/props/prop_crumbling_slab.png"
		if ResourceLoader.exists(SLAB_TEX):
			var sp := Sprite3D.new()
			var tex: Texture2D = load(SLAB_TEX) as Texture2D
			sp.texture = tex
			sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			sp.shaded = true
			sp.pixel_size = (size_m.x * 1.12) / maxf(float(tex.get_width()), 1.0)
			sp.position = Vector3(0.0, 0.08, size_m.z * 0.28)
			_mesh.add_child(sp)
			_mesh.transparency = 1.0

	# Dust burst telegraph on crack & collapse.
	_dust = CPUParticles3D.new()
	_dust.amount = 14
	_dust.lifetime = 0.55
	_dust.one_shot = false
	_dust.emitting = false
	var qm := QuadMesh.new()
	qm.size = Vector2(0.18, 0.18)
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = Color(0.76, 0.68, 0.54, 0.72)
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.material = dmat
	_dust.mesh = qm
	_dust.direction = Vector3(0.0, -1.0, 0.0)
	_dust.spread = 35.0
	_dust.gravity = Vector3(0.0, -4.5, 0.0)
	_dust.initial_velocity_min = 0.8
	_dust.initial_velocity_max = 2.0
	_dust.position = Vector3(0.0, -0.1, 0.2)
	add_child(_dust)

	_sensor = Area3D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = 2
	_sensor.monitoring = true
	_sensor.monitorable = false
	var scs := CollisionShape3D.new()
	var ssh := BoxShape3D.new()
	ssh.size = Vector3(size_m.x * 0.95, 0.45, size_m.z)
	scs.shape = ssh
	scs.position = Vector3(0.0, size_m.y * 0.5 + 0.22, 0.0)
	_sensor.add_child(scs)
	add_child(_sensor)


func get_state() -> StringName:
	return _state


func get_segment_state() -> StringName:
	match _state:
		&"solid":
			return &"stable"
		&"shaking":
			return &"warning"
		&"fallen":
			return &"collapsed"
		_:
			return _state


func trigger_warning() -> void:
	if _state != &"solid":
		return
	_state = &"shaking"
	_timer = 0.0
	if _dust != null:
		_dust.emitting = true
	AudioManager.play_sfx_near(global_position, &"sfx_trap_slab_crack", 14.0, 0.08, -6.0)
	warning_started.emit(self)


func reset_segment() -> void:
	_state = &"solid"
	_timer = 0.0
	position = _base_pos
	if _col != null:
		_col.disabled = false
	if _mesh != null:
		_mesh.position = Vector3.ZERO
		_mesh.visible = true
	if _dust != null:
		_dust.emitting = false
	segment_reset.emit(self)


func _physics_process(delta: float) -> void:
	match _state:
		&"solid":
			for b: Node3D in _sensor.get_overlapping_bodies():
				if b is JashuPlayer:
					trigger_warning()
					break
		&"shaking":
			_timer += delta
			var j: float = sin(_timer * 62.0) * 0.055
			_mesh.position = Vector3(j, -_timer * 0.20, 0.0)
			if _timer >= crumble_delay_sec:
				_state = &"fallen"
				_timer = 0.0
				_col.disabled = true
				_mesh.visible = false
				if _dust != null:
					_dust.emitting = false
				AudioManager.play_sfx_near(global_position, &"sfx_mummy_death_crumble", 14.0, 0.06, -8.0)
				collapsed.emit(self)
		&"fallen":
			if auto_reform:
				_timer += delta
				if _timer >= reform_delay_sec:
					reset_segment()
