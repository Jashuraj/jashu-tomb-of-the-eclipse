class_name ForegroundParallaxLayer
extends Node3D
## Non-obstructive 2.5D foreground parallax depth layer (Z = +2.3 m, scrolls 1.25x faster than Layer 1).
## Fades sparse edge silhouettes cleanly to 15% alpha whenever near Jashu's screen center,
## plus spawns standardized gl_compatibility ambient biome CPUParticles3D across Levels 1-10.

const FOREGROUND_Z: float = 2.3
const PARALLAX_MULT: float = 0.25 # Shifts -0.25 * player_dx relative to world -> 1.25x visual screen scroll!
const FADE_NEAR_X: float = 2.8
const FADE_ALPHA: float = 0.15
const BASE_ALPHA: float = 0.86

var _mode: StringName = &"harbor"
var _target: Node3D = null
var _prop_entries: Array[Dictionary] = []
var _ambient_particles: CPUParticles3D = null
var _splash_particles: CPUParticles3D = null


func setup(mode: StringName, track_target: Node3D) -> void:
	_mode = mode
	_target = track_target
	_build_edge_silhouettes()
	_build_biome_particles()
	_sync_foreground(1.0)


func _process(delta: float) -> void:
	_sync_foreground(clampf(delta * 10.0, 0.0, 1.0))


func _sync_foreground(lerp_w: float) -> void:
	if _target == null or not is_instance_valid(_target):
		return
	var px: float = _target.global_position.x
	var shift_x: float = -(px * PARALLAX_MULT)
	for entry: Dictionary in _prop_entries:
		var node: Node3D = entry["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var base_x: float = float(entry["base_x"])
		var world_x: float = base_x + shift_x
		# Wrap gently along active corridor around player so sparse silhouettes stay populated everywhere.
		while world_x < px - 32.0:
			base_x += 88.0
			world_x = base_x + shift_x
		while world_x > px + 56.0:
			base_x -= 88.0
			world_x = base_x + shift_x
		entry["base_x"] = base_x
		node.position.x = world_x

		var near_center: bool = absf(world_x - px) <= FADE_NEAR_X
		var target_a: float = FADE_ALPHA if near_center else BASE_ALPHA
		var mat: StandardMaterial3D = entry["mat"] as StandardMaterial3D
		if mat != null:
			mat.albedo_color.a = lerpf(mat.albedo_color.a, target_a, lerp_w)

	if _ambient_particles != null and is_instance_valid(_ambient_particles):
		_ambient_particles.global_position = Vector3(px, _target.global_position.y + (3.2 if _mode == &"museum" else 5.2), 1.4)
	if _splash_particles != null and is_instance_valid(_splash_particles):
		_splash_particles.global_position = Vector3(px, 0.08, 0.4)


func _make_fg_mat() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.03, 0.035, 0.05, BASE_ALPHA)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


func _add_fg_piece(parent: Node3D, sz: Vector3, local_pos: Vector3, mat: StandardMaterial3D) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = local_pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _build_edge_silhouettes() -> void:
	# Sparse thin matte edge silhouettes spaced every 22 m across an 88 m wrapping window.
	var positions_x: Array[float] = [-10.0, 12.0, 34.0, 56.0]
	for idx: int in positions_x.size():
		var bx: float = positions_x[idx]
		var root := Node3D.new()
		root.name = "FgEdge_%s_%d" % [String(_mode), idx]
		root.position = Vector3(bx, 0.0, FOREGROUND_Z)
		var mat := _make_fg_mat()
		match _mode:
			&"harbor", &"ship":
				# Hanging crane chain hook at top edge + low dock bollard at bottom border.
				_add_fg_piece(root, Vector3(0.08, 2.2, 0.08), Vector3(0.0, 5.4, 0.0), mat)
				_add_fg_piece(root, Vector3(0.32, 0.42, 0.14), Vector3(0.0, 4.25, 0.0), mat)
				_add_fg_piece(root, Vector3(0.46, 0.62, 0.24), Vector3(2.4, -1.05, 0.0), mat)
				_add_fg_piece(root, Vector3(0.60, 0.14, 0.28), Vector3(2.4, -0.72, 0.0), mat)
			&"museum":
				# Shadowed stone arch corner framing along top border only.
				_add_fg_piece(root, Vector3(2.8, 0.48, 0.24), Vector3(0.0, 5.7, 0.0), mat)
				_add_fg_piece(root, Vector3(0.55, 1.5, 0.24), Vector3(-1.1, 4.95, 0.0), mat)
				_add_fg_piece(root, Vector3(0.55, 1.5, 0.24), Vector3(1.1, 4.95, 0.0), mat)
			&"viaduct":
				# Thin overhead steel gantry crossbars passing cleanly above combat lane.
				_add_fg_piece(root, Vector3(0.28, 1.8, 0.22), Vector3(0.0, 5.2, 0.0), mat)
				_add_fg_piece(root, Vector3(4.2, 0.18, 0.18), Vector3(0.0, 5.65, 0.0), mat)
			_:
				# Desert / Tomb (L5-L10): low ruined sandstone rubble along bottom + sparse top lintel.
				_add_fg_piece(root, Vector3(1.4, 0.65, 0.32), Vector3(0.0, -1.0, 0.0), mat)
				_add_fg_piece(root, Vector3(0.75, 0.45, 0.28), Vector3(0.9, -0.92, 0.0), mat)
				if idx % 2 == 0:
					_add_fg_piece(root, Vector3(3.2, 0.42, 0.24), Vector3(-1.2, 5.6, 0.0), mat)
		add_child(root)
		_prop_entries.append({"node": root, "base_x": bx, "mat": mat})


func _build_biome_particles() -> void:
	_ambient_particles = CPUParticles3D.new()
	_ambient_particles.name = "BiomeAmbientParticles"
	_ambient_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var bm := BoxMesh.new()

	match _mode:
		&"harbor", &"viaduct", &"ship":
			mat.albedo_color = Color(0.68, 0.80, 0.94, 0.36)
			bm.size = Vector3(0.025, 0.58, 0.025)
			bm.material = mat
			_ambient_particles.mesh = bm
			_ambient_particles.amount = 34
			_ambient_particles.lifetime = 0.95
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(14.0, 2.0, 1.5)
			_ambient_particles.direction = Vector3(-0.22, -1.0, 0.0)
			_ambient_particles.spread = 4.0
			_ambient_particles.gravity = Vector3.ZERO
			_ambient_particles.initial_velocity_min = 9.0
			_ambient_particles.initial_velocity_max = 12.5
			# Tiny floor raindrop splash ticks.
			_splash_particles = CPUParticles3D.new()
			_splash_particles.name = "RainSplashTicks"
			_splash_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var sp_bm := BoxMesh.new()
			sp_bm.size = Vector3(0.10, 0.03, 0.03)
			var sp_mat := StandardMaterial3D.new()
			sp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sp_mat.albedo_color = Color(0.76, 0.88, 0.98, 0.42)
			sp_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sp_bm.material = sp_mat
			_splash_particles.mesh = sp_bm
			_splash_particles.amount = 18
			_splash_particles.lifetime = 0.24
			_splash_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_splash_particles.emission_box_extents = Vector3(12.0, 0.04, 0.9)
			_splash_particles.direction = Vector3(0.0, 1.0, 0.0)
			_splash_particles.spread = 55.0
			_splash_particles.gravity = Vector3(0.0, -5.0, 0.0)
			_splash_particles.initial_velocity_min = 0.6
			_splash_particles.initial_velocity_max = 1.4
			_splash_particles.emitting = true
			add_child(_splash_particles)
		&"museum":
			mat.albedo_color = Color(0.95, 0.82, 0.48, 0.44)
			bm.size = Vector3(0.07, 0.07, 0.03)
			bm.material = mat
			_ambient_particles.mesh = bm
			_ambient_particles.amount = 24
			_ambient_particles.lifetime = 4.2
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(12.0, 3.2, 1.2)
			_ambient_particles.direction = Vector3(0.3, -0.25, 0.0)
			_ambient_particles.spread = 45.0
			_ambient_particles.gravity = Vector3(0.0, -0.05, 0.0)
			_ambient_particles.initial_velocity_min = 0.15
			_ambient_particles.initial_velocity_max = 0.45
		_:
			# Desert / Tomb (L5-L10): low drifting sand wisps + sparse warm brazier embers.
			mat.albedo_color = Color(0.88, 0.68, 0.40, 0.34)
			bm.size = Vector3(0.22, 0.035, 0.03)
			bm.material = mat
			_ambient_particles.mesh = bm
			_ambient_particles.amount = 26
			_ambient_particles.lifetime = 2.6
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(14.0, 1.8, 1.1)
			_ambient_particles.direction = Vector3(-1.0, 0.08, 0.0)
			_ambient_particles.spread = 12.0
			_ambient_particles.gravity = Vector3.ZERO
			_ambient_particles.initial_velocity_min = 1.6
			_ambient_particles.initial_velocity_max = 3.2
			_splash_particles = CPUParticles3D.new()
			_splash_particles.name = "SparseWarmEmbers"
			_splash_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var em_bm := BoxMesh.new()
			em_bm.size = Vector3(0.06, 0.06, 0.03)
			var em_mat := StandardMaterial3D.new()
			em_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			em_mat.albedo_color = Color(1.0, 0.56, 0.16, 0.72)
			em_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			em_bm.material = em_mat
			_splash_particles.mesh = em_bm
			_splash_particles.amount = 10
			_splash_particles.lifetime = 2.8
			_splash_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_splash_particles.emission_box_extents = Vector3(12.0, 0.3, 0.8)
			_splash_particles.direction = Vector3(0.15, 1.0, 0.0)
			_splash_particles.spread = 28.0
			_splash_particles.gravity = Vector3(0.0, 0.2, 0.0)
			_splash_particles.initial_velocity_min = 0.4
			_splash_particles.initial_velocity_max = 1.1
			_splash_particles.emitting = true
			add_child(_splash_particles)

	_ambient_particles.emitting = true
	add_child(_ambient_particles)
