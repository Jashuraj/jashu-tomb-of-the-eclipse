class_name CombatTelegraphFX
extends RefCounted
## Reusable gl_compatibility-safe textured VFX helpers:
## soft-alpha alert/parry star flares, billowing dust/gas clouds, explosion bursts,
## glowing laser beams, and posture-break execute prompts (zero colored square boxes!).

const TEX_ALERT_FLARE: String = "res://assets/sprites/vfx/vfx_alert_flare.png"
const TEX_DUST_CLOUD: String = "res://assets/sprites/vfx/vfx_dust_cloud.png"
const TEX_EXPLOSION: String = "res://assets/sprites/vfx/vfx_explosion_burst.png"
const TEX_LASER_BEAM: String = "res://assets/sprites/vfx/vfx_laser_beam.png"
const TEX_BLAST_RING: String = "res://assets/sprites/vfx/vfx_blast_ring.png"
const TEX_SPARK: String = "res://assets/sprites/vfx/vfx_spark_streak.png"


static func create_glint_star(node_name: String, col: Color, arm_len: float = 1.05, _thickness: float = 0.10) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.visible = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	if ResourceLoader.exists(TEX_ALERT_FLARE):
		mat.albedo_texture = load(TEX_ALERT_FLARE) as Texture2D

	var qm := QuadMesh.new()
	qm.size = Vector2(arm_len * 1.45, arm_len * 1.45)
	var flare := MeshInstance3D.new()
	flare.name = "FlareSprite"
	flare.mesh = qm
	flare.material_override = mat
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(flare)
	root.set_meta(&"glint_mat", mat)
	return root


static func pulse_glint(star: Node3D, base_col: Color, phase_sec: float, freq: float = 20.0) -> void:
	if star == null or not star.visible:
		return
	var p: float = 0.5 + 0.5 * sin(phase_sec * freq)
	var sc: float = lerpf(0.82, 1.34, p)
	star.scale = Vector3(sc, sc, 1.0)
	var mat: StandardMaterial3D = star.get_meta(&"glint_mat", null) as StandardMaterial3D
	if mat != null:
		mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, lerpf(0.66, 1.0, p))


static func create_laser_material(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(TEX_LASER_BEAM):
		mat.albedo_texture = load(TEX_LASER_BEAM) as Texture2D
	return mat


static func create_execute_label(height_y: float = 2.65) -> Label3D:
	var lbl := Label3D.new()
	lbl.name = "ExecutePrompt"
	lbl.text = "[E] / SLASH — EXECUTE"
	lbl.position = Vector3(0.0, height_y, 0.22)
	lbl.font_size = 34
	lbl.pixel_size = 0.008
	lbl.modulate = Color(1.0, 0.86, 0.34, 1.0)
	lbl.outline_size = 7
	lbl.outline_modulate = Color(0.04, 0.04, 0.06, 0.94)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.visible = false
	return lbl


static func make_cloud_material(tint: Color, additive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if additive:
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if ResourceLoader.exists(TEX_DUST_CLOUD):
		mat.albedo_texture = load(TEX_DUST_CLOUD) as Texture2D
	return mat


static func spawn_death_dust_puff(parent: Node, world_pos: Vector3, tint: Color = Color(0.72, 0.67, 0.58, 0.68)) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root: Node = parent.get_tree().current_scene
	if root == null:
		root = parent
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 10
	p.lifetime = 0.72
	p.top_level = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.55, 0.22, 0.20)
	var qm := QuadMesh.new()
	qm.size = Vector2(1.15, 1.15)
	qm.material = make_cloud_material(tint, false)
	p.mesh = qm
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 60.0
	p.gravity = Vector3(0.0, -0.3, 0.0)
	p.initial_velocity_min = 0.7
	p.initial_velocity_max = 2.0
	p.scale_amount_min = 0.65
	p.scale_amount_max = 1.45
	root.add_child(p)
	p.global_position = world_pos + Vector3(0.0, 0.35, 0.14)
	p.emitting = true
	var tree: SceneTree = root.get_tree()
	if tree != null:
		var t: SceneTreeTimer = tree.create_timer(0.95, true, false, true)
		t.timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)


static func spawn_explosion_burst(parent: Node, world_pos: Vector3, blast_scale: float = 3.2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root: Node = parent.get_tree().current_scene
	if root == null:
		root = parent
	var burst := MeshInstance3D.new()
	burst.top_level = true
	var qm := QuadMesh.new()
	qm.size = Vector2(blast_scale, blast_scale)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(TEX_EXPLOSION):
		mat.albedo_texture = load(TEX_EXPLOSION) as Texture2D
	mat.albedo_color = Color(1.0, 0.96, 0.88, 1.0)
	burst.mesh = qm
	burst.material_override = mat
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(burst)
	burst.global_position = world_pos + Vector3(0.0, blast_scale * 0.34, 0.25)
	var tw: Tween = root.create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(burst, "scale", Vector3(1.35, 1.35, 1.35), 0.32)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.42)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)
	spawn_death_dust_puff(parent, world_pos, Color(0.28, 0.24, 0.22, 0.72))
