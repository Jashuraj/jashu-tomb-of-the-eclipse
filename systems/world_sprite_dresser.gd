class_name WorldSpriteDresser
extends RefCounted
## Replaces flat solid-colored placeholder exits, doors, gates, chests, and bare walls
## across Levels 1-20 with painted RGBA sprites, grounded flush and gl_compatibility safe.

const PROP_VAN: String = "res://assets/sprites/props/prop_escape_van.png"
const PROP_ZODIAC: String = "res://assets/sprites/props/prop_exit_zodiac_boat.png"
const PROP_ARCH_EXIT: String = "res://assets/sprites/props/prop_tomb_arch_exit.png"
const PROP_TOMB_DOOR: String = "res://assets/sprites/props/prop_tomb_door.png"
const PROP_IRON_GATE: String = "res://assets/sprites/props/prop_iron_gate.png"
const PROP_WALL_SCONCE: String = "res://assets/sprites/props/prop_wall_sconce.png"
const PROP_DOCK_LAMP: String = "res://assets/sprites/props/prop_dock_lamp_wall.png"
const PROP_LOOT_CHEST: String = "res://assets/sprites/props/prop_loot_chest.png"
const PROP_LANTERN: String = "res://assets/sprites/props/prop_hanging_lantern.png"

const EXIT_TEX_BY_LEVEL: Dictionary = {
	1: PROP_VAN,
	3: PROP_VAN,
	4: PROP_ZODIAC,
	11: PROP_ZODIAC,
	12: PROP_ZODIAC,
}

const INDUSTRIAL_LEVELS: Array[int] = [1, 3, 4, 10, 12, 13]


static func dress_level(level_root: Node, mode: StringName, level_num: int) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	var interact_root: Node = level_root.get_node_or_null("Interactables")
	var geo_root: Node = level_root.get_node_or_null("Geometry")
	if interact_root != null:
		_dress_exits(interact_root, level_num)
		_dress_loot_chests(interact_root)
	if geo_root != null:
		_dress_gates_and_doors(geo_root, level_num)
		_raise_wall_run_walls(geo_root)
		_add_wall_props(geo_root, mode, level_num)


static func _make_sprite(node_name: String, tex_path: String, target_h: float, target_w: float = -1.0) -> Sprite3D:
	if not ResourceLoader.exists(tex_path):
		return null
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null or tex.get_height() <= 0 or tex.get_width() <= 0:
		return null
	var sp := Sprite3D.new()
	sp.name = node_name
	sp.texture = tex
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.shaded = true
	if target_w > 0.0:
		var sx: float = target_w / float(tex.get_width())
		var sy: float = target_h / float(tex.get_height())
		sp.pixel_size = maxf(sx, sy)
	else:
		sp.pixel_size = target_h / float(tex.get_height())
	return sp


static func _dress_exits(interact_root: Node, level_num: int) -> void:
	var exit_tex: String = str(EXIT_TEX_BY_LEVEL.get(level_num, PROP_ARCH_EXIT))
	var exit_h: float = 2.65 if exit_tex == PROP_VAN else (1.85 if exit_tex == PROP_ZODIAC else 4.25)
	for ch: Node in interact_root.get_children():
		if not (ch is Area3D):
			continue
		var nm: String = ch.name
		if not (nm.contains("Exit") or nm.contains("Van")):
			continue
		if ch.has_node("ExitSpriteVisual"):
			continue
		# Hide raw flat placeholder box meshes while preserving Area3D collision trigger.
		var box_bottom_local_y: float = -1.2
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
			elif sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				box_bottom_local_y = -((sub as CollisionShape3D).shape as BoxShape3D).size.y * 0.5
		var sp: Sprite3D = _make_sprite("ExitSpriteVisual", exit_tex, exit_h)
		if sp != null:
			# Seat sprite bottom flush on floor level relative to Area3D center.
			var target_y: float = -ch.position.y + exit_h * 0.5
			if absf(ch.position.y + box_bottom_local_y) < 0.8:
				target_y = box_bottom_local_y + exit_h * 0.5
			sp.position = Vector3(0.0, target_y, 0.10)
			if exit_tex == PROP_ARCH_EXIT:
				sp.modulate = Color(1.06, 1.0, 0.92, 1.0)
			ch.add_child(sp)
			var flare: Node3D = CombatTelegraphFX.create_glint_star("ExitBeaconFlare", Color(1.0, 0.86, 0.42, 0.72), 0.72)
			flare.visible = true
			flare.position = Vector3(0.0, target_y + exit_h * 0.22, 0.35)
			ch.add_child(flare)


static func _dress_loot_chests(interact_root: Node) -> void:
	if not ResourceLoader.exists(PROP_LOOT_CHEST):
		return
	for ch: Node in interact_root.get_children():
		if not (ch is LootChest) or ch.has_node("ChestSpriteVisual"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("ChestSpriteVisual", PROP_LOOT_CHEST, 0.92)
		if sp != null:
			sp.position = Vector3(0.0, 0.11, 0.08)
			ch.add_child(sp)


static func _dress_gates_and_doors(geo_root: Node, level_num: int) -> void:
	var use_iron: bool = INDUSTRIAL_LEVELS.has(level_num)
	var preferred_tex: String = PROP_IRON_GATE if (use_iron and ResourceLoader.exists(PROP_IRON_GATE)) else PROP_TOMB_DOOR
	for ch: Node in geo_root.get_children():
		var nm: String = ch.name
		if not (nm.contains("Gate") or nm.contains("Door")):
			continue
		if nm.contains("DockGate") and not ResourceLoader.exists(PROP_IRON_GATE):
			continue
		if ch.has_node("DoorSpriteVisual"):
			continue
		if ch is StaticBody3D:
			var door_h: float = 4.6
			var box_sz := Vector3(1.2, 4.6, 3.6)
			for sub: Node in ch.get_children():
				if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
					box_sz = ((sub as CollisionShape3D).shape as BoxShape3D).size
					door_h = clampf(box_sz.y, 3.0, 6.2)
				elif sub is MeshInstance3D:
					# Keep collider solid, replace ugly solid cube visual with painted door/gate sprite.
					(sub as MeshInstance3D).visible = false
			var tex_p: String = preferred_tex
			if nm.contains("Gold") or nm.contains("Clay") or nm.contains("Chamber") or nm.contains("Seal") or nm.contains("Vault"):
				tex_p = PROP_TOMB_DOOR
			var sp: Sprite3D = _make_sprite("DoorSpriteVisual", tex_p, door_h)
			if sp != null:
				sp.position = Vector3(0.0, 0.0, 0.05)
				if nm.contains("Clay"):
					sp.modulate = Color(0.76, 0.56, 0.44, 1.0)
				elif nm.contains("Gold"):
					sp.modulate = Color(1.08, 0.94, 0.68, 1.0)
				ch.add_child(sp)
		elif ch is MeshInstance3D and nm.contains("Door"):
			var mi: MeshInstance3D = ch as MeshInstance3D
			var h: float = 4.2
			if mi.mesh is BoxMesh:
				h = clampf((mi.mesh as BoxMesh).size.y, 3.0, 5.4)
			var sp2: Sprite3D = _make_sprite("DoorSpriteVisual", PROP_TOMB_DOOR, h)
			if sp2 != null:
				mi.visible = false
				sp2.position = mi.position + Vector3(0.0, 0.0, 0.08)
				if nm.contains("Clay"):
					sp2.modulate = Color(0.74, 0.54, 0.42, 1.0)
				geo_root.add_child(sp2)


static func _raise_wall_run_walls(geo_root: Node) -> void:
	# Prevent players from jumping straight over wall-run panels while keeping zone triggers reachable.
	for ch: Node in geo_root.get_children():
		if not (ch is StaticBody3D) or not ch.name.contains("WallRun") or not ch.name.ends_with("_Wall"):
			continue
		if ch.has_meta(&"wall_raised"):
			continue
		ch.set_meta(&"wall_raised", true)
		var old_h: float = 3.2
		var target_h: float = 5.0
		var delta_h: float = target_h - old_h
		var cs: CollisionShape3D = null
		var mi: MeshInstance3D = null
		for sub: Node in ch.get_children():
			if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				cs = sub as CollisionShape3D
				old_h = (cs.shape as BoxShape3D).size.y
				delta_h = target_h - old_h
			elif sub is MeshInstance3D and mi == null and (sub as MeshInstance3D).mesh is BoxMesh:
				mi = sub as MeshInstance3D
		if delta_h <= 0.15 or mi == null:
			continue
		var bm: BoxMesh = (mi.mesh as BoxMesh).duplicate() as BoxMesh
		var new_sz := Vector3(bm.size.x, target_h, bm.size.z)
		bm.size = new_sz
		mi.mesh = bm
		if cs != null:
			var nbs := BoxShape3D.new()
			nbs.size = new_sz
			cs.shape = nbs
		# Shift wall up by half delta so bottom base stays seated at the exact same Y!
		ch.position.y += delta_h * 0.5


static func _add_wall_props(geo_root: Node, mode: StringName, level_num: int) -> void:
	if geo_root.has_node("WallPropsLayer"):
		return
	var use_industrial: bool = (mode == &"harbor" or mode == &"viaduct" or mode == &"ship" or INDUSTRIAL_LEVELS.has(level_num))
	var prop_tex: String = (PROP_DOCK_LAMP if ResourceLoader.exists(PROP_DOCK_LAMP) else PROP_LANTERN) if use_industrial else PROP_WALL_SCONCE
	if not ResourceLoader.exists(prop_tex):
		return
	var layer := Node3D.new()
	layer.name = "WallPropsLayer"
	geo_root.add_child(layer)
	var step_x: float = 16.0
	var max_x: float = 104.0 if (level_num == 6 or level_num == 8) else 182.0
	var prop_h: float = 0.95 if prop_tex == PROP_WALL_SCONCE else 0.85
	var x: float = 12.0
	while x <= max_x:
		var sp: Sprite3D = _make_sprite("WallProp_%d" % int(x), prop_tex, prop_h)
		if sp != null:
			sp.position = Vector3(x, 2.75, -1.78)
			layer.add_child(sp)
			if prop_tex == PROP_WALL_SCONCE:
				var glow: Node3D = CombatTelegraphFX.create_glint_star("SconceGlow_%d" % int(x), Color(1.0, 0.72, 0.28, 0.42), 0.56)
				glow.visible = true
				glow.position = Vector3(x, 3.08, -1.68)
				layer.add_child(glow)
		x += step_x
