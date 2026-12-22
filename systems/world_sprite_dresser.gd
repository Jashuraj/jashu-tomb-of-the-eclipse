class_name WorldSpriteDresser
extends RefCounted
## Replaces flat solid-colored placeholder exits, doors, gates, chests, checkpoints,
## padlocks, statues, switches, portals, braziers, workbench, oath stone, and bare walls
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

const PROP_WALL_RELIEF: String = "res://assets/sprites/props/prop_wall_relief.png"
const PROP_BRAZIER: String = "res://assets/sprites/props/prop_brazier.png"
const PROP_CHECKPOINT_LAMP: String = "res://assets/sprites/props/prop_checkpoint_lamp.png"
const PROP_MUSEUM_STATUE: String = "res://assets/sprites/props/prop_museum_statue.png"
const PROP_SHIPPING_BARRELS: String = "res://assets/sprites/props/prop_shipping_barrels.png"
const PROP_MOORING_BOLLARD: String = "res://assets/sprites/props/prop_mooring_bollard.png"
const PROP_PADLOCK: String = "res://assets/sprites/props/prop_padlock.png"
const PROP_STONE_PILLAR: String = "res://assets/sprites/props/prop_stone_pillar.png"
const PROP_WORKBENCH: String = "res://assets/sprites/props/prop_workbench.png"
const PROP_CELL_SWITCH: String = "res://assets/sprites/props/prop_cell_switch.png"
const PROP_OATH_STONE: String = "res://assets/sprites/props/prop_oath_stone.png"
const PROP_ANCIENT_CRATE: String = "res://assets/sprites/props/prop_ancient_crate.png"
const PROP_WOOD_SUPPORT: String = "res://assets/sprites/props/prop_wood_support.png"
const PROP_LANE_PORTAL_ARCH: String = "res://assets/sprites/props/prop_lane_portal_arch.png"

const VFX_POISON_GAS: String = "res://assets/sprites/vfx/vfx_poison_gas.png"

const EXIT_TEX_BY_LEVEL: Dictionary = {
	1: PROP_VAN,
	3: PROP_VAN,
	4: PROP_ZODIAC,
	11: PROP_ZODIAC,
	12: PROP_ZODIAC,
}

const INDUSTRIAL_LEVELS: Array[int] = [1, 3, 4, 10, 12, 13]
const RELIEF_LEVELS: Array[int] = [2, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
const BRAZIER_LEVELS: Array[int] = [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
const DOCK_LEVELS: Array[int] = [1, 4, 12]
const PILLAR_LEVELS: Array[int] = [5, 7, 9, 14]
const WOOD_SUPPORT_LEVELS: Array[int] = [1, 4, 12, 17]


static func dress_level(level_root: Node, mode: StringName, level_num: int) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	var interact_root: Node = level_root.get_node_or_null("Interactables")
	var geo_root: Node = level_root.get_node_or_null("Geometry")
	if interact_root != null:
		_dress_exits(interact_root, level_num)
		_dress_loot_chests(interact_root)
		_dress_checkpoints(interact_root)
		_dress_padlocks(interact_root)
		_dress_lane_portals(interact_root)
		_dress_special_interactables(interact_root, level_num)
	if geo_root != null:
		_dress_gates_and_doors(geo_root, level_num)
		_raise_wall_run_walls(geo_root)
		_dress_braziers(geo_root)
		_dress_statues(geo_root, level_num)
		_dress_cell_switches(geo_root, level_num)
		_add_wall_props(geo_root, mode, level_num)
		_add_biome_floor_props(geo_root, level_num)
		_dress_fume_gas(geo_root, level_num)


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
		var box_bottom_local_y: float = -1.2
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
			elif sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				box_bottom_local_y = -((sub as CollisionShape3D).shape as BoxShape3D).size.y * 0.5
		var sp: Sprite3D = _make_sprite("ExitSpriteVisual", exit_tex, exit_h)
		if sp != null:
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


static func _dress_checkpoints(interact_root: Node) -> void:
	if not ResourceLoader.exists(PROP_CHECKPOINT_LAMP):
		return
	for ch: Node in interact_root.get_children():
		if not (ch is CheckpointLamp) or ch.has_node("CheckpointLampSprite"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("CheckpointLampSprite", PROP_CHECKPOINT_LAMP, 1.95)
		if sp != null:
			sp.position = Vector3(0.0, -ch.position.y + 0.975, -0.35)
			ch.add_child(sp)
			var glow: Node3D = CombatTelegraphFX.create_glint_star("CheckpointGlow", Color(1.0, 0.78, 0.30, 0.62), 0.62)
			glow.visible = true
			glow.position = Vector3(0.0, -ch.position.y + 1.56, -0.22)
			ch.add_child(glow)


static func _dress_padlocks(interact_root: Node) -> void:
	if not ResourceLoader.exists(PROP_PADLOCK):
		return
	for ch: Node in interact_root.get_children():
		if not (ch is BreakableLock) or ch.has_node("PadlockSpriteVisual"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("PadlockSpriteVisual", PROP_PADLOCK, 0.95)
		if sp != null:
			sp.position = Vector3(0.0, 0.0, 0.18)
			ch.add_child(sp)


static func _dress_lane_portals(interact_root: Node) -> void:
	if not ResourceLoader.exists(PROP_LANE_PORTAL_ARCH):
		return
	for ch: Node in interact_root.get_children():
		if not (ch is LanePortal) or ch.has_node("PortalArchSprite"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var arch_h: float = 3.25
		var sp: Sprite3D = _make_sprite("PortalArchSprite", PROP_LANE_PORTAL_ARCH, arch_h)
		if sp != null:
			sp.position = Vector3(0.0, -0.10 if ch.position.y > 0.5 else arch_h * 0.5, -0.10)
			ch.add_child(sp)


static func _dress_special_interactables(interact_root: Node, level_num: int) -> void:
	for ch: Node in interact_root.get_children():
		var nm: String = ch.name
		if level_num == 8 and nm.contains("Workbench") and ResourceLoader.exists(PROP_WORKBENCH) and not ch.has_node("WorkbenchSpriteVisual"):
			for sub: Node in ch.get_children():
				if sub is MeshInstance3D:
					(sub as MeshInstance3D).visible = false
			var sp_wb: Sprite3D = _make_sprite("WorkbenchSpriteVisual", PROP_WORKBENCH, 1.55)
			if sp_wb != null:
				sp_wb.position = Vector3(0.0, -ch.position.y + 0.775, -0.25)
				ch.add_child(sp_wb)
		elif (level_num == 13 or level_num == 14) and (nm.contains("Switch") or nm.contains("TurretBtn") or nm.contains("Control")) and ResourceLoader.exists(PROP_CELL_SWITCH) and not ch.has_node("CellSwitchSprite"):
			for sub: Node in ch.get_children():
				if sub is MeshInstance3D:
					(sub as MeshInstance3D).visible = false
			var sp_sw: Sprite3D = _make_sprite("CellSwitchSprite", PROP_CELL_SWITCH, 1.15)
			if sp_sw != null:
				sp_sw.position = Vector3(0.0, 0.25, -0.45)
				ch.add_child(sp_sw)
		elif level_num == 20 and nm.contains("OathStone") and ResourceLoader.exists(PROP_OATH_STONE) and not ch.has_node("OathStoneSprite"):
			for sub: Node in ch.get_children():
				if sub is MeshInstance3D:
					(sub as MeshInstance3D).visible = false
			var sp_os: Sprite3D = _make_sprite("OathStoneSprite", PROP_OATH_STONE, 4.1)
			if sp_os != null:
				sp_os.position = Vector3(0.0, -ch.position.y + 2.05, -0.45)
				ch.add_child(sp_os)


static func _dress_braziers(geo_root: Node) -> void:
	if not ResourceLoader.exists(PROP_BRAZIER):
		return
	for ch: Node in geo_root.get_children():
		if not ch.name.contains("Brazier") or ch.has_node("BrazierSpriteVisual"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("BrazierSpriteVisual", PROP_BRAZIER, 1.65)
		if sp != null:
			sp.position = Vector3(0.0, 0.825, 0.0)
			ch.add_child(sp)


static func _dress_statues(geo_root: Node, level_num: int) -> void:
	if level_num != 2 or not ResourceLoader.exists(PROP_MUSEUM_STATUE):
		return
	for ch: Node in geo_root.get_children():
		if not ch.name.contains("ErasedStatue") or ch.has_node("StatueSpriteVisual"):
			continue
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).mesh = null
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("StatueSpriteVisual", PROP_MUSEUM_STATUE, 3.2)
		if sp != null:
			# Ground flush to floor Y = 0.0 relative to base.position.y (0.5).
			sp.position = Vector3(0.0, -ch.position.y + 1.6, 0.0)
			ch.add_child(sp)


static func _dress_cell_switches(geo_root: Node, level_num: int) -> void:
	if (level_num != 13 and level_num != 14) or not ResourceLoader.exists(PROP_CELL_SWITCH):
		return
	for ch: Node in geo_root.get_children():
		if not (ch.name.contains("CellSwitch") or ch.name.contains("TurretBtn")) or ch.has_node("CellSwitchSprite"):
			continue
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).mesh = null
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("CellSwitchSprite", PROP_CELL_SWITCH, 1.35)
		if sp != null:
			sp.position = Vector3(0.0, -ch.position.y + 0.675, 0.05)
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
			for sub: Node in ch.get_children():
				if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
					door_h = clampf(((sub as CollisionShape3D).shape as BoxShape3D).size.y, 3.0, 6.2)
				elif sub is MeshInstance3D:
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
	var idx: int = 0
	while x <= max_x:
		if RELIEF_LEVELS.has(level_num) and (idx % 2 == 1) and ResourceLoader.exists(PROP_WALL_RELIEF):
			var rel: Sprite3D = _make_sprite("WallRelief_%d" % int(x), PROP_WALL_RELIEF, 1.85)
			if rel != null:
				rel.position = Vector3(x, 2.55, -1.78)
				layer.add_child(rel)
		else:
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
		idx += 1


static func _add_biome_floor_props(geo_root: Node, level_num: int) -> void:
	if geo_root.has_node("BiomeFloorProps"):
		return
	var root := Node3D.new()
	root.name = "BiomeFloorProps"
	geo_root.add_child(root)
	# Dock / harbor / barge props grounded flush at Y = 0.0 (rear edge Z = -1.65 so combat lane stays clear).
	if DOCK_LEVELS.has(level_num):
		for bx: float in [14.0, 44.0, 126.0]:
			var sp_b: Sprite3D = _make_sprite("Barrels_%d" % int(bx), PROP_SHIPPING_BARRELS, 1.55)
			if sp_b != null:
				sp_b.position = Vector3(bx, 0.775, -1.62)
				root.add_child(sp_b)
		for mx: float in [20.0, 88.0, 168.0]:
			var sp_m: Sprite3D = _make_sprite("Bollard_%d" % int(mx), PROP_MOORING_BOLLARD, 1.05)
			if sp_m != null:
				sp_m.position = Vector3(mx, 0.525, -1.68)
				root.add_child(sp_m)
	if level_num == 1 or level_num == 4:
		var sp_c: Sprite3D = _make_sprite("RelicCrateProp", PROP_ANCIENT_CRATE, 1.05)
		if sp_c != null:
			sp_c.position = Vector3(16.5 if level_num == 1 else 26.0, 0.525, -1.60)
			root.add_child(sp_c)
	if WOOD_SUPPORT_LEVELS.has(level_num):
		for wx: float in [28.0, 96.0]:
			var sp_w: Sprite3D = _make_sprite("WoodSupport_%d" % int(wx), PROP_WOOD_SUPPORT, 1.10)
			if sp_w != null:
				sp_w.position = Vector3(wx, 0.55, -1.65)
				root.add_child(sp_w)
	if PILLAR_LEVELS.has(level_num):
		for px: float in [22.0, 56.0, 118.0]:
			var sp_p: Sprite3D = _make_sprite("StonePillarProp_%d" % int(px), PROP_STONE_PILLAR, 4.4)
			if sp_p != null:
				sp_p.position = Vector3(px, 2.2, -1.70)
				root.add_child(sp_p)
	if level_num == 13 and ResourceLoader.exists(PROP_WORKBENCH):
		var sp_wb: Sprite3D = _make_sprite("KilnWorkbenchProp", PROP_WORKBENCH, 1.45)
		if sp_wb != null:
			sp_wb.position = Vector3(24.0, 0.725, -1.62)
			root.add_child(sp_wb)
	if level_num == 20 and ResourceLoader.exists(PROP_OATH_STONE):
		var sp_o: Sprite3D = _make_sprite("OathStoneBackdropProp", PROP_OATH_STONE, 4.4)
		if sp_o != null:
			sp_o.position = Vector3(176.0, 2.2, -1.72)
			root.add_child(sp_o)
	if BRAZIER_LEVELS.has(level_num) and not _has_named_child(geo_root, "Brazier"):
		for brx: float in [16.0, 52.0]:
			var sp_br: Sprite3D = _make_sprite("BrazierProp_%d" % int(brx), PROP_BRAZIER, 1.65)
			if sp_br != null:
				sp_br.position = Vector3(brx, 0.825, -1.62)
				root.add_child(sp_br)


static func _dress_fume_gas(geo_root: Node, level_num: int) -> void:
	if (level_num != 18 and level_num != 19) or not ResourceLoader.exists(VFX_POISON_GAS):
		return
	var fume_plane: MeshInstance3D = geo_root.get_node_or_null("RisingFumeHaze") as MeshInstance3D
	if fume_plane != null:
		fume_plane.visible = false
	if geo_root.has_node("PoisonGasParticles"):
		return
	var gas := CPUParticles3D.new()
	gas.name = "PoisonGasParticles"
	gas.amount = 26
	gas.lifetime = 3.8
	gas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	gas.emission_box_extents = Vector3(82.0, 0.45, 1.6)
	var qm := QuadMesh.new()
	qm.size = Vector2(3.6, 3.2)
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(0.76, 0.94, 0.56, 0.48)
	gm.albedo_texture = load(VFX_POISON_GAS) as Texture2D
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	qm.material = gm
	gas.mesh = qm
	gas.position = Vector3(96.0, 0.65, -0.8)
	gas.direction = Vector3(0.08, 1.0, 0.0)
	gas.spread = 22.0
	gas.gravity = Vector3.ZERO
	gas.initial_velocity_min = 0.25
	gas.initial_velocity_max = 0.65
	gas.emitting = true
	geo_root.add_child(gas)


static func _has_named_child(parent: Node, token: String) -> bool:
	for ch: Node in parent.get_children():
		if ch.name.contains(token):
			return true
	return false
