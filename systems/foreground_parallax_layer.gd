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


func switch_mode(new_mode: StringName) -> void:
	if _mode == new_mode:
		return
	_mode = new_mode
	for entry: Dictionary in _prop_entries:
		var node: Node3D = entry.get("node", null) as Node3D
		if node != null and is_instance_valid(node):
			node.queue_free()
	_prop_entries.clear()
	if _ambient_particles != null and is_instance_valid(_ambient_particles):
		_ambient_particles.queue_free()
		_ambient_particles = null
	if _splash_particles != null and is_instance_valid(_splash_particles):
		_splash_particles.queue_free()
		_splash_particles = null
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
				# Subtle upper-edge crane chain hook framing only (zero clunky black floor boxes).
				_add_fg_piece(root, Vector3(0.06, 1.8, 0.06), Vector3(0.0, 5.8, 0.0), mat)
				_add_fg_piece(root, Vector3(0.26, 0.34, 0.12), Vector3(0.0, 4.85, 0.0), mat)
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
				# Desert / Tomb: subtle sparse top architectural lintel framing only (zero dark floor blocks).
				if idx % 2 == 0:
					_add_fg_piece(root, Vector3(2.8, 0.34, 0.20), Vector3(-1.2, 6.0, 0.0), mat)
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
			# Crisp soft-tapered rain streaks aligned along slanted velocity (zero chunky boxes).
			var rimg := Image.create(4, 32, false, Image.FORMAT_RGBA8)
			for ry: int in 32:
				var vy: float = float(ry) / 31.0
				var vf: float = pow(sin(vy * PI), 1.4)
				for rx: int in 4:
					var hx: float = sin((float(rx) + 0.5) / 4.0 * PI)
					rimg.set_pixel(rx, ry, Color(0.76, 0.86, 0.98, clampf(vf * hx * 0.55, 0.0, 1.0)))
			mat.albedo_texture = ImageTexture.create_from_image(rimg)
			mat.albedo_color = Color(0.78, 0.88, 1.0, 0.44)
			mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var rain_q := QuadMesh.new()
			rain_q.size = Vector2(0.024, 0.95)
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
			rain_q.material = mat
			_ambient_particles.mesh = rain_q
			_ambient_particles.amount = 64
			_ambient_particles.lifetime = 0.72
			_ambient_particles.preprocess = 0.8
			_ambient_particles.local_coords = false
			_ambient_particles.particle_flag_align_y = true
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(14.0, 1.2, 1.5)
			_ambient_particles.direction = Vector3(-0.28, -1.0, 0.0)
			_ambient_particles.spread = 2.0
			_ambient_particles.gravity = Vector3.ZERO
			_ambient_particles.initial_velocity_min = 16.0
			_ambient_particles.initial_velocity_max = 21.0
			# Soft mist splash puffs along wet floor.
			_splash_particles = CPUParticles3D.new()
			_splash_particles.name = "RainSplashTicks"
			_splash_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var sp_qm := QuadMesh.new()
			sp_qm.size = Vector2(0.32, 0.16)
			sp_qm.material = CombatTelegraphFX.make_cloud_material(Color(0.76, 0.88, 0.98, 0.34), false)
			_splash_particles.mesh = sp_qm
			_splash_particles.amount = 18
			_splash_particles.lifetime = 0.34
			_splash_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_splash_particles.emission_box_extents = Vector3(12.0, 0.04, 0.9)
			_splash_particles.direction = Vector3(0.0, 1.0, 0.0)
			_splash_particles.spread = 55.0
			_splash_particles.gravity = Vector3(0.0, -2.5, 0.0)
			_splash_particles.initial_velocity_min = 0.5
			_splash_particles.initial_velocity_max = 1.2
			_splash_particles.emitting = true
			add_child(_splash_particles)
		&"museum":
			# Subtle non-additive drifting dust motes (replaces 0.90 m additive cloud that looked like a spirit orb).
			var mote_grad := Gradient.new()
			mote_grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
			mote_grad.colors = PackedColorArray([
				Color(0.92, 0.84, 0.66, 0.42),
				Color(0.86, 0.78, 0.58, 0.16),
				Color(0.86, 0.78, 0.58, 0.0),
			])
			var mote_tex := GradientTexture2D.new()
			mote_tex.gradient = mote_grad
			mote_tex.fill = GradientTexture2D.FILL_RADIAL
			mote_tex.fill_from = Vector2(0.5, 0.5)
			mote_tex.fill_to = Vector2(0.5, 0.0)
			mote_tex.width = 16
			mote_tex.height = 16
			var mote_mat := StandardMaterial3D.new()
			mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mote_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			mote_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			mote_mat.albedo_texture = mote_tex
			var dust_qm := QuadMesh.new()
			dust_qm.size = Vector2(0.08, 0.08)
			dust_qm.material = mote_mat
			_ambient_particles.mesh = dust_qm
			_ambient_particles.amount = 16
			_ambient_particles.lifetime = 4.6
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(12.0, 3.2, 1.2)
			_ambient_particles.direction = Vector3(0.3, -0.22, 0.0)
			_ambient_particles.spread = 45.0
			_ambient_particles.gravity = Vector3(0.0, -0.04, 0.0)
			_ambient_particles.initial_velocity_min = 0.12
			_ambient_particles.initial_velocity_max = 0.35
		_:
			# Desert / Tomb (L5-L20): billowing dust & gas cloud wisps + glowing amber embers.
			var sand_qm := QuadMesh.new()
			sand_qm.size = Vector2(2.6, 1.35)
			sand_qm.material = CombatTelegraphFX.make_cloud_material(Color(0.86, 0.68, 0.44, 0.22), false)
			_ambient_particles.mesh = sand_qm
			_ambient_particles.amount = 18
			_ambient_particles.lifetime = 3.2
			_ambient_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_ambient_particles.emission_box_extents = Vector3(14.0, 1.8, 1.1)
			_ambient_particles.direction = Vector3(-1.0, 0.08, 0.0)
			_ambient_particles.spread = 14.0
			_ambient_particles.gravity = Vector3.ZERO
			_ambient_particles.initial_velocity_min = 1.4
			_ambient_particles.initial_velocity_max = 2.8
			_splash_particles = CPUParticles3D.new()
			_splash_particles.name = "SparseWarmEmbers"
			_splash_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var em_qm := QuadMesh.new()
			em_qm.size = Vector2(0.24, 0.24)
			var em_mat := StandardMaterial3D.new()
			em_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			em_mat.albedo_color = Color(1.0, 0.56, 0.16, 0.85)
			em_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			em_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			em_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			if ResourceLoader.exists(CombatTelegraphFX.TEX_ALERT_FLARE):
				em_mat.albedo_texture = load(CombatTelegraphFX.TEX_ALERT_FLARE) as Texture2D
			em_qm.material = em_mat
			_splash_particles.mesh = em_qm
			_splash_particles.amount = 12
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
