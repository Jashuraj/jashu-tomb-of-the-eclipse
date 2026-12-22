class_name CombatTelegraphFX
extends RefCounted
## Reusable gl_compatibility-safe 4-point parry/red glint stars, death dust puffs,
## and pulsing gold "[E] / SLASH — EXECUTE" posture-break indicators (zero colored boxes!).


static func create_glint_star(node_name: String, col: Color, arm_len: float = 1.05, thickness: float = 0.10) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.visible = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.set_meta(&"shared_glint_mat", true)

	# Horizontal & vertical razor-sharp diamond flare beams.
	var qh := QuadMesh.new()
	qh.size = Vector2(arm_len, thickness)
	var fh := MeshInstance3D.new()
	fh.mesh = qh
	fh.material_override = mat
	fh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fh)

	var qv := QuadMesh.new()
	qv.size = Vector2(thickness, arm_len * 0.92)
	var fv := MeshInstance3D.new()
	fv.mesh = qv
	fv.material_override = mat
	fv.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fv)

	var qc := QuadMesh.new()
	qc.size = Vector2(thickness * 2.1, thickness * 2.1)
	var fc := MeshInstance3D.new()
	fc.mesh = qc
	fc.rotation_degrees = Vector3(0.0, 0.0, 45.0)
	fc.material_override = mat
	fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fc)

	root.set_meta(&"glint_mat", mat)
	return root


static func pulse_glint(star: Node3D, base_col: Color, phase_sec: float, freq: float = 20.0) -> void:
	if star == null or not star.visible:
		return
	var p: float = 0.5 + 0.5 * sin(phase_sec * freq)
	var sc: float = lerpf(0.78, 1.32, p)
	star.scale = Vector3(sc, sc, 1.0)
	star.rotation.z = sin(phase_sec * 6.0) * 0.14
	var mat: StandardMaterial3D = star.get_meta(&"glint_mat", null) as StandardMaterial3D
	if mat != null:
		mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, lerpf(0.62, 1.0, p))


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


static func spawn_death_dust_puff(parent: Node, world_pos: Vector3, tint: Color = Color(0.68, 0.64, 0.56, 0.55)) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root: Node = parent.get_tree().current_scene
	if root == null:
		root = parent
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 14
	p.lifetime = 0.55
	p.top_level = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.65, 0.15, 0.25)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.20, 0.05)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = mat
	p.mesh = bm
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 58.0
	p.gravity = Vector3(0.0, -0.8, 0.0)
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 2.6
	root.add_child(p)
	p.global_position = world_pos + Vector3(0.0, 0.25, 0.10)
	p.emitting = true
	var tree: SceneTree = root.get_tree()
	if tree != null:
		var t: SceneTreeTimer = tree.create_timer(0.85, true, false, true)
		t.timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)
