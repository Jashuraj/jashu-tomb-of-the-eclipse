class_name S1LevelKit
extends RefCounted
## Compact reusable grounded geometry, lighting, prop, and actor builders for Levels 11-20.
## Strictly gl_compatibility safe: max 4 active lights, zero neon-cyan bars, ALPHA_CUT_DISCARD sprites.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const MUMMY_SCENE: PackedScene = preload("res://scenes/enemies/mummy_enemy.tscn")
const FLANKER_SCENE: PackedScene = preload("res://scenes/enemies/knife_flanker.tscn")
const BREACHER_SCENE: PackedScene = preload("res://scenes/enemies/breacher_shotgun.tscn")
const BRUTE_SCENE: PackedScene = preload("res://scenes/enemies/cultist_brute.tscn")
const SABOTEUR_SCENE: PackedScene = preload("res://scenes/enemies/saboteur_grenadier.tscn")
const SCARAB_SCENE: PackedScene = preload("res://scenes/enemies/scarab_swarm.tscn")

const TEX_CONCRETE: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const TEX_BRICK: String = "res://assets/textures/pier_nine/tex_warehouse_brick.png"
const TEX_CONTAINER: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const TEX_WOOD: String = "res://assets/textures/pier_nine/tex_barge_wood.png"
const TEX_CRATE: String = "res://assets/textures/pier_nine/tex_ancient_crate.png"
const TEX_LIMESTONE: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_SAND: String = "res://assets/textures/bent_pyramid/tex_corbelled_stone.png"
const TEX_CRYPT: String = "res://assets/textures/two_doors/tex_crypt_floor.png"
const TEX_MUSEUM_PILLAR: String = "res://assets/textures/cairo_museum/tex_museum_pillar.png"
const TEX_STEEL_DECK: String = "res://assets/textures/auction_ship/tex_ship_steel_deck.png"
const TEX_RED_PYRAMID: String = "res://assets/textures/red_pyramid/tex_red_pyramid_stone.png"
const TEX_ASWAN_GRANITE: String = "res://assets/textures/aswan_quarry/tex_aswan_granite.png"
const TEX_SINAI_CLIFF: String = "res://assets/textures/sinai_cliff/tex_sinai_cliff.png"
const TEX_TURQUOISE_MINE: String = "res://assets/textures/turquoise_mine/tex_turquoise_mine.png"

const PROP_STELA: String = "res://assets/sprites/props/prop_stela.png"
const PROP_TURRET: String = "res://assets/sprites/props/prop_turret.png"
const PROP_MINE_CART: String = "res://assets/sprites/props/prop_mine_cart.png"
const PROP_SARCOPHAGUS: String = "res://assets/sprites/props/prop_sarcophagus.png"
const PROP_LANTERN: String = "res://assets/sprites/props/prop_hanging_lantern.png"
const PROP_BOULDER: String = "res://assets/sprites/props/prop_boulder.png"
const PROP_OBELISK: String = "res://assets/sprites/props/prop_obelisk.png"


static func add_prop_sprite(parent: Node3D, node_name: String, tex_path: String, x: float, floor_top_y: float, z: float, target_h: float, hang_from_top: bool = false) -> Sprite3D:
	if not ResourceLoader.exists(tex_path):
		return null
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null or tex.get_height() <= 0:
		return null
	var sp := Sprite3D.new()
	sp.name = node_name
	sp.texture = tex
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.shaded = true
	var psize: float = target_h / float(tex.get_height())
	sp.pixel_size = psize
	# Ground strictly flush to floor_top_y (or hang cleanly from ceiling top).
	sp.position = Vector3(x, floor_top_y - target_h * 0.5 if hang_from_top else floor_top_y + target_h * 0.5, z)
	parent.add_child(sp)
	return sp


static func make_mat(tex_path: String, tint: Color, tile_m: float = 3.6, rough: float = 0.80, metal: float = 0.08) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = metal
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.albedo_color = tint
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	else:
		mat.albedo_color = tint
	return mat


static func add_solid_box(parent: Node3D, node_name: String, pos: Vector3, sz: Vector3, mat: Material, layer: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = layer
	body.collision_mask = 0
	body.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	parent.add_child(body)
	return body


static func add_wall_run_slab(world_root: Node3D, interact_root: Node3D, node_name: String, center_x: float, span_w: float, mat: Material, floor_base_y: float = 0.0, center_y: float = 2.3) -> WallRunZone:
	var wall := add_solid_box(world_root, node_name + "_Wall", Vector3(center_x, center_y, -1.05), Vector3(span_w, 3.4, 0.50), mat, 32)
	var pier_h: float = maxf(6.0, (center_y - 1.7) - (floor_base_y - 12.0))
	var base_skirt := MeshInstance3D.new()
	base_skirt.name = "WallRunBaseFoundation"
	var bsm := BoxMesh.new()
	bsm.size = Vector3(span_w, pier_h, 0.60)
	base_skirt.mesh = bsm
	base_skirt.material_override = mat
	base_skirt.position = Vector3(0.0, -1.7 - pier_h * 0.5, -0.04)
	base_skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall.add_child(base_skirt)
	var wz := WallRunZone.new()
	wz.name = node_name
	wz.position = Vector3(center_x, center_y, -0.45)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(span_w + 1.4, 3.6, 2.8)
	cs.shape = bs
	wz.add_child(cs)
	interact_root.add_child(wz)
	return wz


static func add_catwalk(world_root: Node3D, node_name: String, center_x: float, top_y: float, span_w: float, mat: Material, base_y: float = -2.2) -> StaticBody3D:
	var deck_h: float = 0.28
	var cy: float = top_y - deck_h * 0.5
	var deck := add_solid_box(world_root, node_name, Vector3(center_x, cy, -4.0), Vector3(span_w, deck_h, 2.6), mat, 1)
	var leg_h: float = maxf(0.8, (cy - deck_h * 0.5) - base_y)
	for lx: float in [-span_w * 0.42, span_w * 0.42]:
		var leg := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.32, leg_h, 0.36)
		leg.mesh = bm
		leg.material_override = mat
		leg.position = Vector3(lx, -deck_h * 0.5 - leg_h * 0.5, -0.8)
		deck.add_child(leg)
	return deck


static func add_loot_chest(interact_root: Node3D, node_name: String, x: float, floor_top_y: float, gold_amt: int, ammo_amt: int, heal_amt: int, spk: String = "", txt: String = "", grant_shard: bool = false) -> LootChest:
	var c := LootChest.new()
	c.name = node_name
	c.position = Vector3(x, floor_top_y + 0.35, 0.0)
	c.gold_reward = gold_amt
	c.ammo_reward = ammo_amt
	c.heal_reward = heal_amt
	c.note_speaker = spk
	c.note_text = txt
	c.grants_shard = grant_shard
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.2, 1.2, 1.6)
	cs.shape = bs
	c.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.9, 0.7, 0.9)
	mi.mesh = bm
	mi.material_override = make_mat(TEX_CRATE, Color(0.90, 0.80, 0.62, 1.0), 1.0, 0.74)
	c.add_child(mi)
	interact_root.add_child(c)
	return c


static func add_exit_area(interact_root: Node3D, node_name: String, x: float, floor_top_y: float, tint: Color, on_enter: Callable) -> Area3D:
	var area := Area3D.new()
	area.name = node_name
	area.position = Vector3(x, floor_top_y + 1.6, 0.0)
	area.collision_layer = 0
	area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.6, 3.8, 2.8)
	cs.shape = bs
	area.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.8, 3.2, 0.32)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	area.add_child(mi)
	area.body_entered.connect(on_enter)
	interact_root.add_child(area)
	return area


static func add_brazier(parent: Node3D, node_name: String, x: float, floor_top_y: float, z: float = -1.55) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.position = Vector3(x, floor_top_y, z)
	const BRAZIER_TEX := "res://assets/sprites/props/prop_brazier.png"
	if ResourceLoader.exists(BRAZIER_TEX):
		var bsp := Sprite3D.new()
		bsp.name = "BrazierSpriteVisual"
		var btex: Texture2D = load(BRAZIER_TEX) as Texture2D
		bsp.texture = btex
		bsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		bsp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		bsp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bsp.shaded = true
		bsp.pixel_size = 1.65 / maxf(float(btex.get_height()), 1.0)
		bsp.position = Vector3(0.0, 0.825, 0.0)
		root.add_child(bsp)
	else:
		var bronze := StandardMaterial3D.new()
		bronze.albedo_color = Color(0.36, 0.26, 0.16, 1.0)
		bronze.metallic = 0.7
		bronze.roughness = 0.45
		var stand := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.34
		cm.bottom_radius = 0.22
		cm.height = 0.90
		cm.radial_segments = 6
		stand.mesh = cm
		stand.material_override = bronze
		stand.position = Vector3(0.0, 0.45, 0.0)
		root.add_child(stand)
	var flame := CPUParticles3D.new()
	flame.amount = 10
	flame.lifetime = 0.72
	flame.position = Vector3(0.0, 1.68, 0.06)
	var fqm := QuadMesh.new()
	fqm.size = Vector2(0.75, 0.75)
	fqm.material = CombatTelegraphFX.make_cloud_material(Color(1.0, 0.56, 0.16, 0.88), true)
	flame.mesh = fqm
	flame.direction = Vector3(0.0, 1.0, 0.0)
	flame.spread = 20.0
	flame.gravity = Vector3(0.0, 2.0, 0.0)
	flame.initial_velocity_min = 0.6
	flame.initial_velocity_max = 1.4
	flame.emitting = true
	root.add_child(flame)
	parent.add_child(root)
	return root


static func spawn_smuggler(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer, red_first: bool = false) -> SmugglerMelee:
	var en := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	en.force_red_first = red_first
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_shield(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer, red_first: bool = false) -> IronWingShield:
	var en := SHIELD_SCENE.instantiate() as IronWingShield
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	en.force_red_first = red_first
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_rifle(enemies_root: Node3D, node_name: String, x: float, catwalk_top_y: float, player: JashuPlayer) -> IronWingRifle:
	var en := RIFLE_SCENE.instantiate() as IronWingRifle
	en.name = node_name
	en.position = Vector3(x, catwalk_top_y - 0.064, -4.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_mummy(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer, variant: StringName = &"linen_husk", lane_z: float = 0.0) -> MummyEnemy:
	var en := MUMMY_SCENE.instantiate() as MummyEnemy
	en.name = node_name
	en.variant = variant
	en.position = Vector3(x, floor_top_y + 0.05, lane_z)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.begin_emergence(0.72 if variant == &"linen_husk" else 0.58)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_flanker(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer) -> KnifeFlanker:
	var en := FLANKER_SCENE.instantiate() as KnifeFlanker
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_breacher(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer) -> BreacherShotgun:
	var en := BREACHER_SCENE.instantiate() as BreacherShotgun
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_brute(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer) -> CultistBrute:
	var en := BRUTE_SCENE.instantiate() as CultistBrute
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_saboteur(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer) -> SaboteurGrenadier:
	var en := SABOTEUR_SCENE.instantiate() as SaboteurGrenadier
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func spawn_scarab(enemies_root: Node3D, node_name: String, x: float, floor_top_y: float, player: JashuPlayer) -> ScarabSwarm:
	var en := SCARAB_SCENE.instantiate() as ScarabSwarm
	en.name = node_name
	en.position = Vector3(x, floor_top_y + 0.05, 0.0)
	enemies_root.add_child(en)
	en.set_player_ref(player)
	en.defeated.connect(func(g: int, a: int) -> void:
		player.add_gold(g)
		player.add_ammo(a)
	)
	return en


static func add_lane_portal(interact_root: Node3D, node_name: String, pos: Vector3) -> LanePortal:
	var p := LanePortal.new()
	p.name = node_name
	p.position = pos
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.4, 3.2, 1.8)
	cs.shape = sh
	p.add_child(cs)
	const PORTAL_TEX := "res://assets/sprites/props/prop_lane_portal_arch.png"
	if ResourceLoader.exists(PORTAL_TEX):
		var psp := Sprite3D.new()
		psp.name = "PortalArchSprite"
		var ptex: Texture2D = load(PORTAL_TEX) as Texture2D
		psp.texture = ptex
		psp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		psp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		psp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		psp.shaded = true
		psp.pixel_size = 3.25 / maxf(float(ptex.get_height()), 1.0)
		psp.position = Vector3(0.0, -0.10 if pos.y > 0.5 else 1.625, -0.08)
		p.add_child(psp)
	interact_root.add_child(p)
	return p


static func add_gate_indicator(gate: Node3D, total_pips: int, title_txt: String = "SEAL") -> Dictionary:
	var root := Node3D.new()
	root.name = "GateIndicator"
	root.position = Vector3(0.0, 3.85, 0.45)
	var lbl := Label3D.new()
	lbl.name = "LockLabel"
	lbl.text = "%s: 0/%d LOCKS BROKEN" % [title_txt, total_pips]
	lbl.font_size = 44
	lbl.pixel_size = 0.0085
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(1.0, 0.84, 0.36, 1.0)
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.05, 0.06, 0.09, 0.95)
	lbl.position = Vector3(0.0, 0.52, 0.0)
	root.add_child(lbl)
	var pips: Array[MeshInstance3D] = []
	var count: int = maxi(1, total_pips)
	var spacing: float = 0.58
	var x0: float = -float(count - 1) * spacing * 0.5
	for i: int in count:
		var p := MeshInstance3D.new()
		p.name = "LockPip_%d" % i
		var bm := BoxMesh.new()
		bm.size = Vector3(0.32, 0.32, 0.14)
		p.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.95, 0.24, 0.18, 0.95)
		p.material_override = mat
		p.position = Vector3(x0 + float(i) * spacing, 0.0, 0.0)
		p.rotation_degrees = Vector3(0.0, 0.0, 45.0)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(p)
		pips.append(p)
	gate.add_child(root)
	return {"root": root, "label": lbl, "pips": pips, "title": title_txt}


static func update_gate_indicator(ind: Dictionary, broken: int, total: int) -> void:
	if ind.is_empty():
		return
	var lbl: Label3D = ind.get("label") as Label3D
	var title_txt: String = str(ind.get("title", "SEAL"))
	if lbl != null and is_instance_valid(lbl):
		lbl.text = "%s: %d/%d LOCKS BROKEN" % [title_txt, broken, total]
		if broken >= total:
			lbl.modulate = Color(0.32, 0.96, 0.62, 1.0)
	var pips: Array = ind.get("pips", [])
	for i: int in pips.size():
		var p: MeshInstance3D = pips[i] as MeshInstance3D
		if p != null and is_instance_valid(p) and p.material_override is StandardMaterial3D:
			(p.material_override as StandardMaterial3D).albedo_color = Color(0.32, 0.96, 0.62, 1.0) if i < broken else Color(0.95, 0.24, 0.18, 0.95)


static func ping_gate_open(host: Node, gate_pos: Vector3, player: JashuPlayer = null) -> void:
	AudioManager.play_sfx(&"sword_parry_clang", 0.06, -2.0)
	if player != null and is_instance_valid(player):
		player.add_trauma(0.18)
	var flash := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 5.4, 0.6)
	flash.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.86, 0.42, 0.72)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.material_override = mat
	flash.position = gate_pos
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(flash)
	var tw: Tween = host.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.45)
	tw.tween_callback(flash.queue_free)


static func cull_lights(lights: Array[OmniLight3D], px: float, cap: int = 4, host_tree: SceneTree = null) -> void:
	var tree: SceneTree = host_tree
	if tree == null:
		for l_probe: OmniLight3D in lights:
			if l_probe != null and is_instance_valid(l_probe) and l_probe.is_inside_tree():
				tree = l_probe.get_tree()
				break
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	var ranked: Array[Dictionary] = []
	for l: OmniLight3D in lights:
		if l != null and is_instance_valid(l):
			ranked.append({"light": l, "dist": absf(l.global_position.x - px)})
	if tree != null:
		for n: Node in tree.get_nodes_in_group(&"dynamic_scene_lights"):
			var dl: OmniLight3D = n as OmniLight3D
			if dl != null and is_instance_valid(dl) and not lights.has(dl):
				if dl.light_energy > 0.01:
					ranked.append({"light": dl, "dist": absf(dl.global_position.x - px)})
				else:
					dl.visible = false
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	var effective_cap: int = clampi(cap, 0, 4)
	for i: int in ranked.size():
		(ranked[i]["light"] as OmniLight3D).visible = (i < effective_cap)


static func add_floor_spikes(parent: Node3D, node_name: String, x: float, floor_top_y: float = 0.0, width_m: float = 2.6, phase_offset: float = 0.0) -> FloorSpikeTrap:
	var t := FloorSpikeTrap.new()
	t.name = node_name
	t.width_m = width_m
	t.phase_offset_sec = phase_offset
	t.position = Vector3(x, floor_top_y, 0.0)
	parent.add_child(t)
	return t


static func add_pendulum_blade(parent: Node3D, node_name: String, x: float, pivot_y: float = 3.55, phase_offset: float = 0.0, period_sec: float = 2.6) -> PendulumBladeTrap:
	var p := PendulumBladeTrap.new()
	p.name = node_name
	p.phase_offset = phase_offset
	p.swing_period_sec = period_sec
	p.position = Vector3(x, pivot_y, 0.0)
	parent.add_child(p)
	return p


static func add_crumbling_slab(parent: Node3D, node_name: String, x: float, y: float, size_m: Vector3 = Vector3(3.0, 0.65, 3.6)) -> CrumblingSlab:
	var s := CrumblingSlab.new()
	s.name = node_name
	s.size_m = size_m
	s.position = Vector3(x, y, 0.0)
	parent.add_child(s)
	return s


static func add_rolling_boulder(parent: Node3D, node_name: String, start_x: float, floor_top_y: float = 0.0, run_dist: float = 32.0, dir: float = -1.0, trig_off: float = -12.0) -> RollingBoulderTrap:
	var b := RollingBoulderTrap.new()
	b.name = node_name
	b.run_distance_m = run_dist
	b.direction = dir
	b.trigger_x_offset = trig_off
	b.position = Vector3(start_x, floor_top_y, 0.0)
	parent.add_child(b)
	return b


static func add_timed_plate(parent: Node3D, node_name: String, x: float, floor_top_y: float, gate: StaticBody3D, duration_sec: float = 6.5) -> TimedPressurePlate:
	var pl := TimedPressurePlate.new()
	pl.name = node_name
	pl.open_duration_sec = duration_sec
	pl.linked_gate = gate
	pl.position = Vector3(x, floor_top_y, 0.0)
	parent.add_child(pl)
	return pl
