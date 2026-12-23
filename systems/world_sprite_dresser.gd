class_name WorldSpriteDresser
extends RefCounted
## Unified AAA World Architecture & Interactable Dresser (gl_compatibility safe).
## - Builds solid grounded floor substructures (deep cliff/stone foundations, ship/barge hulls,
##   viaduct concrete box-girders, and underground tomb soffits) so NO level looks like a thin
##   floating plank with sky/rooftops peeking underneath.
## - Dresses real exits, gates, doors, chests, checkpoints, padlocks, portals, statues, switches,
##   braziers, and the L20 Oath Stone cleanly ONCE (zero duplicates, zero raw primitive boxes).
## - Zero blind floating WallPropsLayer / BiomeFloorProps scatter (LevelJsonApplier owns props).

const PROP_VAN: String = "res://assets/sprites/props/prop_escape_van.png"
const PROP_ZODIAC: String = "res://assets/sprites/props/prop_exit_zodiac_boat.png"
const PROP_ARCH_EXIT: String = "res://assets/sprites/props/prop_tomb_arch_exit.png"
const PROP_TOMB_DOOR: String = "res://assets/sprites/props/prop_tomb_door.png"
const PROP_IRON_GATE: String = "res://assets/sprites/props/prop_iron_gate.png"
const PROP_LOOT_CHEST: String = "res://assets/sprites/props/prop_loot_chest.png"
const PROP_BRAZIER: String = "res://assets/sprites/props/prop_brazier.png"
const PROP_CHECKPOINT_LAMP: String = "res://assets/sprites/props/prop_checkpoint_lamp.png"
const PROP_MUSEUM_STATUE: String = "res://assets/sprites/props/prop_museum_statue.png"
const PROP_PADLOCK: String = "res://assets/sprites/props/prop_padlock.png"
const PROP_WORKBENCH: String = "res://assets/sprites/props/prop_workbench.png"
const PROP_CELL_SWITCH: String = "res://assets/sprites/props/prop_cell_switch.png"
const PROP_OATH_STONE: String = "res://assets/sprites/props/prop_oath_stone.png"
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
const UNDERGROUND_LEVELS: Array[int] = [6, 7, 9, 13, 14, 17, 18, 19]


static func dress_level(level_root: Node, mode: StringName, level_num: int) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	var interact_root: Node = level_root.get_node_or_null("Interactables")
	var geo_root: Node = level_root.get_node_or_null("Geometry")
	if geo_root != null:
		_build_grounded_architecture(geo_root, mode, level_num)
		_clean_primitive_clutter(geo_root, level_num)
		_dress_gates_and_doors(geo_root, level_num)
		_raise_wall_run_walls(geo_root)
		_dress_braziers(geo_root)
		_dress_statues(geo_root, level_num)
		_dress_cell_switches(geo_root, level_num)
		_dress_oath_stone(geo_root, level_num)
		_support_hardcoded_lanterns(geo_root, level_num)
		_dress_fume_gas(geo_root, level_num)
	if interact_root != null:
		_dress_exits(interact_root, level_num)
		_dress_loot_chests(interact_root)
		_dress_checkpoints(interact_root)
		_dress_padlocks(interact_root)
		_dress_lane_portals(interact_root)
		_dress_special_interactables(interact_root, level_num)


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


static func _make_darkened_mat(src_mat: Material, mult: float = 0.56, fallback_col: Color = Color(0.14, 0.14, 0.16, 1.0)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = 0.90
	m.metallic = 0.08
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if src_mat is StandardMaterial3D:
		var s: StandardMaterial3D = src_mat as StandardMaterial3D
		m.albedo_texture = s.albedo_texture
		m.uv1_triplanar = s.uv1_triplanar
		m.uv1_scale = s.uv1_scale
		var c: Color = s.albedo_color
		m.albedo_color = Color(c.r * mult, c.g * mult, c.b * mult, 1.0)
	else:
		m.albedo_color = fallback_col
	return m


static func _add_arch_box(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _build_grounded_architecture(geo_root: Node, mode: StringName, level_num: int) -> void:
	if geo_root.has_node("ArchitectureSubstructure"):
		return
	var sub := Node3D.new()
	sub.name = "ArchitectureSubstructure"
	geo_root.add_child(sub)

	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.10, 0.11, 0.13, 1.0)
	trim_mat.roughness = 0.72
	trim_mat.metallic = 0.22

	var hull_mat := StandardMaterial3D.new()
	hull_mat.albedo_color = Color(0.08, 0.09, 0.11, 1.0) if level_num == 4 else Color(0.16, 0.11, 0.08, 1.0)
	hull_mat.roughness = 0.65
	hull_mat.metallic = 0.42 if level_num == 4 else 0.10

	var waterline_mat := StandardMaterial3D.new()
	waterline_mat.albedo_color = Color(0.04, 0.05, 0.07, 1.0)
	waterline_mat.roughness = 0.25
	waterline_mat.metallic = 0.30

	var is_water_pier: bool = (level_num == 1)
	var is_vessel: bool = (level_num == 4 or level_num == 12)
	var is_viaduct: bool = (level_num == 3)
	var is_underground: bool = UNDERGROUND_LEVELS.has(level_num)
	var has_back_wall_level: bool = (level_num == 2 or level_num == 6 or level_num == 7 or level_num == 9)

	for ch: Node in geo_root.get_children():
		if not (ch is StaticBody3D):
			continue
		var sb: StaticBody3D = ch as StaticBody3D
		if sb.collision_layer != 1:
			continue
		if absf(sb.position.z) > 1.0:
			continue
		var nm: String = sb.name
		if nm.contains("Breakaway") or nm.contains("Swinging") or nm.contains("Skylight") or nm.contains("Ceiling") or nm.contains("Roof") or nm.contains("Soffit") or nm.contains("Canopy") or nm.contains("Overhang") or nm.contains("Crate") or nm.contains("Table") or nm.contains("Cover") or nm.contains("Turret") or nm.contains("Gate") or nm.contains("Door") or nm.contains("Plinth") or nm.contains("Slab") and nm.contains("Wet"):
			continue
		var bs: BoxShape3D = null
		var src_mat: Material = null
		for c2: Node in sb.get_children():
			if c2 is CollisionShape3D and (c2 as CollisionShape3D).shape is BoxShape3D:
				bs = (c2 as CollisionShape3D).shape as BoxShape3D
			elif c2 is MeshInstance3D and src_mat == null:
				src_mat = (c2 as MeshInstance3D).material_override
		if bs == null or bs.size.x < 4.5 or bs.size.y > 2.2:
			continue

		var cx: float = sb.position.x
		var top_y: float = sb.position.y + bs.size.y * 0.5
		if top_y > 1.2:
			continue
		var bot_y: float = sb.position.y - bs.size.y * 0.5
		var w: float = bs.size.x
		var d: float = bs.size.z

		# Moving barge gets a hull skirt attached directly to itself so it moves together!
		if nm.contains("Moving"):
			if not sb.has_node("MovingHullSkirt"):
				_add_arch_box(sb, "MovingHullSkirt", Vector3(0.0, -bs.size.y * 0.5 - 1.1, 0.0), Vector3(w - 0.3, 2.2, d - 0.15), hull_mat)
			continue

		var skirt_mat: StandardMaterial3D = _make_darkened_mat(src_mat, 0.55)
		var curb_mat: StandardMaterial3D = _make_darkened_mat(src_mat, 0.72)

		# Crisp front walkway trim fascia along the playable edge on ALL levels.
		_add_arch_box(sub, nm + "_FrontTrim", Vector3(cx, top_y - 0.09, d * 0.5 + 0.04), Vector3(w, 0.18, 0.12), trim_mat)

		if is_water_pier:
			if nm.contains("Barge"):
				# Solid wooden barge hull plunging into animated harbor water.
				_add_arch_box(sub, nm + "_BargeHull", Vector3(cx, bot_y - 1.3, 0.0), Vector3(w - 0.2, 2.6, d - 0.1), _make_darkened_mat(src_mat, 0.48))
				_add_arch_box(sub, nm + "_WaterlineBand", Vector3(cx, -0.95, d * 0.5 + 0.02), Vector3(w, 0.28, 0.12), waterline_mat)
			else:
				# Heavy concrete dock fascia beam + dark under-deck girder shadow.
				_add_arch_box(sub, nm + "_PierFascia", Vector3(cx, bot_y - 0.24, 0.0), Vector3(w, 0.48, d - 0.12), skirt_mat)
		elif is_vessel:
			# Real deep riveted steel / timber hull skirt descending cleanly into Nile water!
			_add_arch_box(sub, nm + "_HullSkirt", Vector3(cx, bot_y - 1.45, 0.0), Vector3(w - 0.15, 2.9, d - 0.10), hull_mat)
			_add_arch_box(sub, nm + "_WaterlineTrim", Vector3(cx, -1.25, d * 0.5 + 0.03), Vector3(w, 0.32, 0.14), waterline_mat)
			_add_arch_box(sub, nm + "_RearGunwale", Vector3(cx, top_y + 0.24, -d * 0.5 + 0.08), Vector3(w, 0.48, 0.20), curb_mat)
		elif is_viaduct:
			# Thick engineered concrete highway box-girder underside spanning over Cairo roofs.
			_add_arch_box(sub, nm + "_ViaductGirder", Vector3(cx, bot_y - 0.92, -0.08), Vector3(w, 1.85, d - 0.35), skirt_mat)
			_add_arch_box(sub, nm + "_GirderLip", Vector3(cx, bot_y - 1.82, 0.0), Vector3(w, 0.22, d - 0.65), trim_mat)
		else:
			# Solid earth / cliff / tomb / quarry / mine / museum foundation reaching past bottom of camera!
			if w >= 5.5 and not nm.contains("SafeStep") and not nm.contains("MidStep") and not nm.contains("CasingStep") and not nm.contains("Trestle"):
				_add_arch_box(sub, nm + "_FoundationPlinth", Vector3(cx, bot_y - 7.2, -0.05), Vector3(w, 14.4, d + 0.2), skirt_mat)
				# Subtle low rear architectural curb so background props anchor naturally against stone.
				if not has_back_wall_level and not nm.contains("BossArena") and not nm.contains("RashidArena") and not nm.contains("OathArena"):
					_add_arch_box(sub, nm + "_RearCurb", Vector3(cx, top_y + 0.22, -d * 0.5 + 0.12), Vector3(w, 0.44, 0.32), curb_mat)
			else:
				# Deep pillar beneath narrow chasm stepping stones so they never float in mid-air!
				_add_arch_box(sub, nm + "_StepPillar", Vector3(cx, bot_y - 6.0, 0.0), Vector3(maxf(1.6, w * 0.65), 12.0, maxf(1.6, d * 0.65)), skirt_mat)

			# Underground enclosed tomb/mine/prison ceiling cornice (keeps vista open across Y=0..6.6 m).
			if is_underground and w >= 12.0:
				_add_arch_box(sub, nm + "_VaultSoffit", Vector3(cx, top_y + 9.2, -1.8), Vector3(w + 2.0, 4.8, 3.6), _make_darkened_mat(src_mat, 0.35))


static func _clean_primitive_clutter(geo_root: Node, level_num: int) -> void:
	# L01: Keep DockProps node (for tests) & rusted iron rails/puddles; hide raw primitive bollards & barrels.
	if level_num == 1:
		var dp: Node = geo_root.get_node_or_null("DockProps")
		if dp != null:
			for ch: Node in dp.get_children():
				if ch.name.begins_with("MooringBollard_") or ch.name.begins_with("CargoCluster_"):
					if ch is Node3D:
						(ch as Node3D).visible = false
	# L05: Replace raw primitive DesertProps cylinders/boxes with clean painted sprites.
	elif level_num == 5:
		var desp: Node = geo_root.get_node_or_null("DesertProps")
		if desp != null:
			for ch: Node in desp.get_children():
				if ch.name.begins_with("FireBrazier_"):
					for sub: Node in ch.get_children():
						if sub is MeshInstance3D:
							(sub as MeshInstance3D).visible = false
					if not ch.has_node("BrazierSpriteVisual"):
						var sp_b: Sprite3D = _make_sprite("BrazierSpriteVisual", PROP_BRAZIER, 1.65)
						if sp_b != null:
							sp_b.position = Vector3(0.0, 0.80, 0.0)
							ch.add_child(sp_b)
				elif ch is MeshInstance3D:
					(ch as MeshInstance3D).visible = false


static func _dress_oath_stone(geo_root: Node, level_num: int) -> void:
	if level_num != 20 or not ResourceLoader.exists(PROP_OATH_STONE):
		return
	var mono: Node = geo_root.get_node_or_null("OathStoneMonolith")
	if mono == null or mono.has_node("OathStoneSpriteVisual"):
		return
	if mono is MeshInstance3D:
		(mono as MeshInstance3D).mesh = null
	var sp: Sprite3D = _make_sprite("OathStoneSpriteVisual", PROP_OATH_STONE, 4.55)
	if sp != null:
		sp.position = Vector3(0.0, -mono.position.y + 2.24, 0.0)
		mono.add_child(sp)


static func _support_hardcoded_lanterns(geo_root: Node, level_num: int) -> void:
	if level_num != 12:
		return
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.18, 0.12, 0.08, 1.0)
	wood_mat.roughness = 0.86
	for ch: Node in geo_root.get_children():
		if not ch.name.begins_with("Lantern_L12_") or not (ch is Node3D):
			continue
		if ch.has_node("BargeLanternPost"):
			continue
		var ln: Node3D = ch as Node3D
		var post_h: float = maxf(2.0, ln.position.y + 0.95)
		var post_root := Node3D.new()
		post_root.name = "BargeLanternPost"
		# Vertical timber post tucked behind lantern reaching strictly down to deck Y = 0.0!
		_add_arch_box(post_root, "Post", Vector3(-0.36, -ln.position.y + post_h * 0.5, -0.10), Vector3(0.16, post_h, 0.16), wood_mat)
		# Horizontal gallows arm holding the lantern chain from above!
		_add_arch_box(post_root, "Arm", Vector3(-0.14, 0.88, -0.06), Vector3(0.60, 0.12, 0.12), wood_mat)
		_add_arch_box(post_root, "BasePlinth", Vector3(-0.36, -ln.position.y + 0.10, -0.10), Vector3(0.36, 0.20, 0.36), wood_mat)
		ln.add_child(post_root)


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
		var box_bottom_local_y: float = -1.6
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
			elif sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				box_bottom_local_y = -((sub as CollisionShape3D).shape as BoxShape3D).size.y * 0.5
		var sp: Sprite3D = _make_sprite("ExitSpriteVisual", exit_tex, exit_h)
		if sp != null:
			# Ground exit flush onto floor centered directly on Area3D trigger.
			var floor_local_y: float = -ch.position.y
			if absf(ch.position.y + box_bottom_local_y) < 1.35:
				floor_local_y = box_bottom_local_y
			var is_boat: bool = (exit_tex == PROP_ZODIAC)
			var target_y: float = floor_local_y + (exit_h * 0.34 if is_boat else exit_h * 0.5) - 0.05
			sp.position = Vector3(0.0, target_y, -0.18 if exit_tex == PROP_ARCH_EXIT else 0.05)
			if exit_tex == PROP_ARCH_EXIT:
				sp.modulate = Color(1.06, 1.0, 0.92, 1.0)
			ch.add_child(sp)
			if is_boat and not ch.has_node("ExitWaterSlip"):
				var water_slip := MeshInstance3D.new()
				water_slip.name = "ExitWaterSlip"
				var wpm := PlaneMesh.new()
				wpm.size = Vector2(9.2, 4.2)
				water_slip.mesh = wpm
				var wmat: Material = null
				if ResourceLoader.exists("res://shaders/harbor_water.gdshader"):
					var sm := ShaderMaterial.new()
					sm.shader = load("res://shaders/harbor_water.gdshader") as Shader
					wmat = sm
				else:
					var bm_w := StandardMaterial3D.new()
					bm_w.albedo_color = Color(0.04, 0.11, 0.18, 0.94)
					bm_w.roughness = 0.22
					wmat = bm_w
				water_slip.material_override = wmat
				water_slip.position = Vector3(0.0, floor_local_y + 0.04, -0.15)
				water_slip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				ch.add_child(water_slip)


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
			sp.position = Vector3(0.0, 0.09, 0.06)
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
			# Grounded flush onto the floor directly beneath CheckpointLamp (center sits 1.2 m above floor).
			sp.position = Vector3(0.0, -1.2 + 0.95, -0.45)
			ch.add_child(sp)


static func _dress_padlocks(interact_root: Node) -> void:
	if not ResourceLoader.exists(PROP_PADLOCK):
		return
	for ch: Node in interact_root.get_children():
		if not (ch is BreakableLock) or ch.has_node("PadlockSpriteVisual"):
			continue
		for sub: Node in ch.get_children():
			if sub is MeshInstance3D:
				(sub as MeshInstance3D).visible = false
		var sp: Sprite3D = _make_sprite("PadlockSpriteVisual", PROP_PADLOCK, 0.92)
		if sp != null:
			sp.position = Vector3(0.0, 0.0, 0.18)
			ch.add_child(sp)
		if not ch.has_node("HitGatePrompt"):
			var lbl := Label3D.new()
			lbl.name = "HitGatePrompt"
			lbl.text = "HIT TO OPEN"
			lbl.position = Vector3(0.0, 1.45, 0.25)
			lbl.font_size = 34
			lbl.pixel_size = 0.0085
			lbl.modulate = Color(1.0, 0.86, 0.42, 1.0)
			lbl.outline_size = 6
			lbl.outline_modulate = Color(0.04, 0.05, 0.08, 0.95)
			lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lbl.no_depth_test = true
			ch.add_child(lbl)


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
			sp.position = Vector3(0.0, -0.14 if ch.position.y > 0.5 else (arch_h * 0.5 - 0.04), -0.15)
			ch.add_child(sp)


static func _dress_special_interactables(interact_root: Node, level_num: int) -> void:
	for ch: Node in interact_root.get_children():
		var nm: String = ch.name
		if level_num == 8 and nm.contains("Workbench") and ResourceLoader.exists(PROP_WORKBENCH) and not ch.has_node("WorkbenchSpriteVisual"):
			for sub: Node in ch.get_children():
				if sub is MeshInstance3D:
					(sub as MeshInstance3D).visible = false
			var sp_wb: Sprite3D = _make_sprite("WorkbenchSpriteVisual", PROP_WORKBENCH, 1.50)
			if sp_wb != null:
				sp_wb.position = Vector3(0.0, -ch.position.y + 0.72, -0.35)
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
			sp.position = Vector3(0.0, 0.80, 0.0)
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
			sp.position = Vector3(0.0, -ch.position.y + 1.56, 0.0)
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
		var sp: Sprite3D = _make_sprite("CellSwitchSprite", PROP_CELL_SWITCH, 1.32)
		if sp != null:
			sp.position = Vector3(0.0, -ch.position.y + 0.64, 0.05)
			ch.add_child(sp)


static func _dress_gates_and_doors(geo_root: Node, level_num: int) -> void:
	var use_iron: bool = INDUSTRIAL_LEVELS.has(level_num)
	var preferred_tex: String = PROP_IRON_GATE if (use_iron and ResourceLoader.exists(PROP_IRON_GATE)) else PROP_TOMB_DOOR
	for ch: Node in geo_root.get_children():
		var nm: String = ch.name
		if not (nm.contains("Gate") or nm.contains("Door")):
			continue
		if nm.contains("Cable"):
			continue
		if nm.contains("DockGate") and not ResourceLoader.exists(PROP_IRON_GATE):
			continue
		if ch.has_node("DoorSpriteVisual"):
			continue
		if ch is StaticBody3D:
			var door_h: float = 4.5
			for sub: Node in ch.get_children():
				if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
					door_h = clampf(((sub as CollisionShape3D).shape as BoxShape3D).size.y, 3.2, 5.8)
				elif sub is MeshInstance3D:
					(sub as MeshInstance3D).visible = false
			var tex_p: String = preferred_tex
			if nm.contains("Gold") or nm.contains("Clay") or nm.contains("Chamber") or nm.contains("Seal") or nm.contains("Vault"):
				tex_p = PROP_TOMB_DOOR
			var sp: Sprite3D = _make_sprite("DoorSpriteVisual", tex_p, door_h)
			if sp != null:
				# Angle 3/4 toward approaching player (-X) so gates read in 2.5D and never swallow Jashu.
				sp.double_sided = true
				sp.position = Vector3(0.0, -ch.position.y + door_h * 0.5 - 0.04, -0.18)
				sp.rotation_degrees = Vector3(0.0, -64.0, 0.0)
				if nm.contains("Clay"):
					sp.modulate = Color(0.76, 0.56, 0.44, 1.0)
				elif nm.contains("Gold"):
					sp.modulate = Color(1.08, 0.94, 0.68, 1.0)
				ch.add_child(sp)
		elif ch is MeshInstance3D and nm.contains("Door"):
			var mi: MeshInstance3D = ch as MeshInstance3D
			var h: float = 4.2
			if mi.mesh is BoxMesh:
				h = clampf((mi.mesh as BoxMesh).size.y, 3.0, 5.2)
			var sp2: Sprite3D = _make_sprite("DoorSpriteVisual", PROP_TOMB_DOOR, h)
			if sp2 != null:
				mi.visible = false
				sp2.position = Vector3(mi.position.x, h * 0.5 - 0.04, mi.position.z + 0.08)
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
		if not ch.has_node("WallRunFoundation"):
			var fnd := MeshInstance3D.new()
			fnd.name = "WallRunFoundation"
			var fbm := BoxMesh.new()
			fbm.size = Vector3(new_sz.x, 12.0, maxf(0.45, new_sz.z + 0.08))
			fnd.mesh = fbm
			fnd.material_override = mi.material_override
			fnd.position = Vector3(0.0, -new_sz.y * 0.5 - 6.0, -0.02)
			fnd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ch.add_child(fnd)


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
	gm.albedo_color = Color(0.76, 0.94, 0.56, 0.44)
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
