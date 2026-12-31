class_name PopDepthDresser
extends RefCounted
## Visual-only 2.5D depth pass: a muted stone lip and tile seams so every ledge edge reads at a
## glance, a shadow course under the lip, and dark foreground rubble below the deck line that
## slides past faster than the play plane. Adds no collision.

const ROOT_NAME: String = "PopDepth"


static func dress(level: Node, world_root: Node3D, level_data: Dictionary = {}) -> void:
	if world_root == null or world_root.has_node(ROOT_NAME):
		return
	var num: int = int(level_data.get("meta", {}).get("level_num", 0))
	var root := Node3D.new()
	root.name = ROOT_NAME

	var lip: Array[Transform3D] = []
	var seams: Array[Transform3D] = []
	var shade: Array[Transform3D] = []
	var foreground: Array[Vector3] = []
	var ends: Array[Array] = []
	var deck_steel: bool = num in [1, 3, 4, 10, 12]
	for child: Node in world_root.get_children():
		var body: StaticBody3D = child as StaticBody3D
		if body == null or body is CrumblingSlab or (body.collision_layer & 1) == 0:
			continue
		var box: BoxShape3D = null
		for c: Node in body.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
				box = (c as CollisionShape3D).shape as BoxShape3D
		# Only walkable decks: wide, shallow and as deep as the play lane.
		if box == null or box.size.x < 2.0 or box.size.y > 1.35 or box.size.z < 3.4:
			continue
		var x0: float = body.position.x - box.size.x * 0.5
		var x1: float = body.position.x + box.size.x * 0.5
		var top: float = body.position.y + box.size.y * 0.5
		var front: float = body.position.z + box.size.z * 0.5
		lip.append(_box_xf(Vector3(body.position.x, top - 0.045, front + 0.03), Vector3(box.size.x, 0.09, 0.08)))
		shade.append(_box_xf(Vector3(body.position.x, top - 0.17, front + 0.02), Vector3(box.size.x, 0.16, 0.04)))
		ends.append([x0, 1.0, top, front])
		ends.append([x1, -1.0, top, front])
		var sx: float = x0 + 2.0
		while sx < x1 - 0.5:
			seams.append(_box_xf(Vector3(sx, top + 0.006, body.position.z), Vector3(0.05, 0.012, box.size.z)))
			seams.append(_box_xf(Vector3(sx, top - 0.5, front + 0.015), Vector3(0.06, 0.66, 0.03)))
			sx += 2.0
		var gx: float = x0 + 6.0
		while gx < x1 - 2.0:
			foreground.append(Vector3(gx, top - 2.3, 3.3))
			gx += 15.0

	# End-caps mark where a jump starts, so skip joints where two decks simply continue.
	for e: Array in ends:
		var joined: bool = false
		for o: Array in ends:
			if o[1] != e[1] and absf(float(o[0]) - float(e[0])) < 0.3 and absf(float(o[2]) - float(e[2])) < 0.3:
				joined = true
		if not joined:
			lip.append(_box_xf(Vector3(float(e[0]) + 0.12 * float(e[1]), float(e[2]) - 0.3, float(e[3]) + 0.04), Vector3(0.14, 0.6, 0.08)))

	var lip_color: Color = Color(0.36, 0.40, 0.44) if deck_steel else Color(0.56, 0.43, 0.26)
	_emit(root, "Lip", lip, lip_color, false)
	_emit(root, "Seams", seams, Color(0.07, 0.05, 0.04, 0.55), true)
	_emit(root, "LipShadow", shade, Color(0.02, 0.015, 0.01, 0.55), true)
	_emit_foreground(root, foreground, deck_steel)
	world_root.add_child(root)


static func _emit_foreground(root: Node3D, points: Array[Vector3], steel: bool) -> void:
	var path: String = "res://assets/sprites/props/prop_%s.png" % ("mooring_bollard" if steel else "boulder")
	if not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path) as Texture2D
	for i: int in points.size():
		var sp := Sprite3D.new()
		sp.name = "Foreground%d" % i
		sp.texture = tex
		sp.pixel_size = (1.5 + 0.4 * float(i % 3)) / maxf(float(tex.get_height()), 1.0)
		sp.flip_h = i % 2 == 1
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.modulate = Color(0.10, 0.08, 0.08, 1.0)
		sp.position = points[i]
		root.add_child(sp)


static func _box_xf(pos: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(size), pos)


static func _emit(root: Node3D, nm: String, xforms: Array[Transform3D], color: Color, unshaded: bool) -> void:
	if xforms.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh := BoxMesh.new()
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = nm
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inst)
