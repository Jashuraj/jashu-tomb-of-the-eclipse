class_name LevelJsonApplier
extends RefCounted
## Authoritative shared runtime applier for res://data/levels/s1_lXX.json.
## - Purges ALL stale WallPropsLayer / BiomeFloorProps / CustomProps not listed in JSON.
## - Verifies solid floor slabs beneath every grounded prop (zero props on water or over chasms!).
## - Automatically mounts grounded wrought-iron lampposts or timber gallows arms under every
##   elevated dock lamp / sconce / hanging lantern that lacks a solid back-wall (ZERO levitation!).
## - Syncs biome textures, enemies + wave_boss_p2 gating, hard boss tuning, checkpoints & story beats.

const LEVELS_DIR: String = "res://data/levels"
const CATALOG_PATH: String = "res://data/levels/asset_catalog.json"
const BOSS_TUNING_PATH: String = "res://data/levels/boss_difficulty_tuning.json"
const PROP_CHECKPOINT_LAMP: String = "res://assets/sprites/props/prop_checkpoint_lamp.png"

static var _cached_catalog: Dictionary = {}
static var _cached_boss_tuning: Dictionary = {}


static func get_catalog() -> Dictionary:
	if _cached_catalog.is_empty() and FileAccess.file_exists(CATALOG_PATH):
		var fa: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
		if fa != null:
			var parsed: Variant = JSON.parse_string(fa.get_as_text())
			fa.close()
			if parsed is Dictionary:
				_cached_catalog = parsed as Dictionary
	return _cached_catalog


static func get_boss_tuning_fallback(level_key: String) -> Dictionary:
	if _cached_boss_tuning.is_empty() and FileAccess.file_exists(BOSS_TUNING_PATH):
		var fa: FileAccess = FileAccess.open(BOSS_TUNING_PATH, FileAccess.READ)
		if fa != null:
			var parsed: Variant = JSON.parse_string(fa.get_as_text())
			fa.close()
			if parsed is Dictionary:
				_cached_boss_tuning = parsed as Dictionary
	var bosses: Dictionary = _cached_boss_tuning.get("bosses", {}) as Dictionary
	if bosses.has(level_key) and bosses[level_key] is Dictionary:
		return (bosses[level_key] as Dictionary).duplicate(true)
	return {}


static func apply_for_level(level_root: Node, level_num: int) -> bool:
	if level_root == null or level_num < 1 or level_num > 60:
		return false
	var data: Dictionary = load_level_json(level_num)
	if data.is_empty() or int(data.get("schema_version", 0)) != 1:
		return false
	_apply_meta(level_root, data.get("meta", {}) as Dictionary)
	_apply_props(level_root, data.get("props", []) as Array, data.get("geometry", {}) as Dictionary)
	_apply_enemies(level_root, data.get("enemies", []) as Array, level_num)
	_apply_gates(level_root, data.get("gates_and_switches", []) as Array)
	var cs: Dictionary = data.get("collectibles_and_story", {}) as Dictionary
	_apply_checkpoints(level_root, cs.get("checkpoints", []) as Array)
	_apply_story_beats(level_root, cs.get("story_beats", []) as Array)
	return true


static func load_level_json(level_num: int) -> Dictionary:
	if level_num == 2 and OS.get_environment("JASHU_DISABLE_L02_JSON") == "1":
		return {}
	if OS.has_feature("web"):
		var raw_ls: Variant = JavaScriptBridge.eval("window.localStorage.getItem('jashu_level_override_l%02d') || ''" % level_num)
		if raw_ls is String and not (raw_ls as String).is_empty():
			var p_ls: Variant = JSON.parse_string(raw_ls as String)
			if p_ls is Dictionary and int((p_ls as Dictionary).get("schema_version", 0)) == 1:
				return p_ls as Dictionary
	var p: String = "%s/s1_l%02d.json" % [LEVELS_DIR, level_num]
	if not FileAccess.file_exists(p):
		return {}
	var fa: FileAccess = FileAccess.open(p, FileAccess.READ)
	if fa == null:
		return {}
	var parsed: Variant = JSON.parse_string(fa.get_as_text())
	fa.close()
	return parsed as Dictionary if parsed is Dictionary else {}


static func _apply_meta(level_root: Node, meta: Dictionary) -> void:
	if meta.is_empty():
		return
	var bgm: String = str(meta.get("bgm_track", ""))
	if not bgm.is_empty():
		level_root.set_meta(&"json_bgm_track", bgm)
	var btex: String = str(meta.get("biome_texture", ""))
	if not btex.is_empty():
		level_root.set_meta(&"json_biome_texture", btex)
		var cat_tex: Dictionary = get_catalog().get("biome_textures", {}) as Dictionary
		if cat_tex.has(btex):
			var tpath: String = str(cat_tex[btex])
			if ResourceLoader.exists(tpath):
				var tex: Texture2D = load(tpath) as Texture2D
				var geo: Node = level_root.get_node_or_null("Geometry")
				if tex != null and geo != null:
					for ch: Node in geo.get_children():
						if ch is StaticBody3D and (ch as StaticBody3D).collision_layer == 1 and absf((ch as StaticBody3D).position.z) < 1.0:
							var nm: String = ch.name
							if nm.contains("Floor") or nm.contains("Ground") or nm.contains("Deck") or nm.contains("Slab"):
								for sub: Node in ch.get_children():
									if sub is MeshInstance3D and (sub as MeshInstance3D).material_override is StandardMaterial3D:
										var sm: StandardMaterial3D = (sub as MeshInstance3D).material_override as StandardMaterial3D
										if sm.albedo_texture == null:
											sm.albedo_texture = tex


static func _find_floor_top_at(floors_arr: Array, x: float) -> Dictionary:
	for fl_v: Variant in floors_arr:
		if fl_v is Dictionary:
			var fl: Dictionary = fl_v as Dictionary
			if str(fl.get("id", "")).contains("Moving"):
				continue
			if x >= float(fl.get("x_start", 0.0)) + 0.5 and x <= float(fl.get("x_end", 0.0)) - 0.5:
				return {"found": true, "top_y": float(fl.get("top_y", 0.0))}
	return {"found": false, "top_y": 0.0}


static func _has_back_wall_behind(geo_root: Node, x: float, z_pos: float) -> bool:
	if geo_root == null:
		return false
	for ch: Node in geo_root.get_children():
		var nm: String = ch.name
		if not (nm.contains("BackWall") or nm.contains("HullBack") or nm.contains("CorbelledBack") or nm.contains("SteppedBack") or nm.contains("SanctuaryBack") or nm.contains("LoadFlipBack") or nm.contains("ShaftBack") or nm.contains("CorbelBack") or nm.contains("AscentBackWall")):
			continue
		if not (ch is Node3D):
			continue
		var n3: Node3D = ch as Node3D
		var half_w: float = 0.0
		for sub: Node in n3.get_children():
			if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				half_w = ((sub as CollisionShape3D).shape as BoxShape3D).size.x * 0.5
				break
			elif sub is MeshInstance3D and (sub as MeshInstance3D).mesh is BoxMesh:
				half_w = ((sub as MeshInstance3D).mesh as BoxMesh).size.x * 0.5
				break
		if half_w > 0.5 and absf(x - n3.position.x) <= half_w - 0.3 and n3.position.z <= z_pos + 0.4 and n3.position.z >= z_pos - 4.5:
			return true
	return false


static func _attach_lamp_support(nsp: Sprite3D, pid: String, x: float, y: float, z: float, floor_y: float, geo_root: Node) -> void:
	if not (pid == "prop_dock_lamp_wall" or pid == "prop_wall_sconce" or pid == "prop_hanging_lantern"):
		return
	if nsp.has_node("LampSupportPost"):
		return
	if _has_back_wall_behind(geo_root, x, z):
		# Mounted directly onto a real solid back-wall — keep subtle warm tint only.
		var glow_w: Node3D = CombatTelegraphFX.create_glint_star("LampWarmGlow", Color(1.0, 0.78, 0.36, 0.24), 0.24)
		glow_w.visible = true
		glow_w.position = Vector3(0.0, 0.16, 0.08)
		nsp.add_child(glow_w)
		return

	# Open-air deck / cliff / pier / barge / mine: build a real grounded lamppost or timber gallows arm!
	var post_root := Node3D.new()
	post_root.name = "LampSupportPost"
	var sc: float = maxf(0.1, nsp.scale.y)
	var local_floor_y: float = (floor_y - y) / sc
	var post_mat := StandardMaterial3D.new()
	if pid == "prop_hanging_lantern":
		post_mat.albedo_color = Color(0.18, 0.12, 0.08, 1.0)
		post_mat.roughness = 0.86
		post_mat.metallic = 0.08
	else:
		post_mat.albedo_color = Color(0.10, 0.11, 0.13, 1.0)
		post_mat.roughness = 0.48
		post_mat.metallic = 0.72

	var post_top_y: float = 0.62 if pid == "prop_hanging_lantern" else 0.12
	var post_h: float = maxf(0.8, post_top_y - local_floor_y)
	var post_x: float = -0.34 if pid == "prop_hanging_lantern" else 0.0
	var post_z: float = -0.09

	var shaft := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(0.13 if pid == "prop_hanging_lantern" else 0.11, post_h, 0.13 if pid == "prop_hanging_lantern" else 0.11)
	shaft.mesh = sbm
	shaft.material_override = post_mat
	shaft.position = Vector3(post_x, local_floor_y + post_h * 0.5, post_z)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post_root.add_child(shaft)

	var plinth := MeshInstance3D.new()
	var pbm := BoxMesh.new()
	pbm.size = Vector3(0.32, 0.18, 0.32)
	plinth.mesh = pbm
	plinth.material_override = post_mat
	plinth.position = Vector3(post_x, local_floor_y + 0.09, post_z)
	plinth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post_root.add_child(plinth)

	if pid == "prop_hanging_lantern":
		var arm := MeshInstance3D.new()
		var abm := BoxMesh.new()
		abm.size = Vector3(0.56, 0.10, 0.10)
		arm.mesh = abm
		arm.material_override = post_mat
		arm.position = Vector3(-0.12, post_top_y - 0.04, post_z + 0.03)
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		post_root.add_child(arm)

	var glow: Node3D = CombatTelegraphFX.create_glint_star("LampWarmGlow", Color(1.0, 0.80, 0.38, 0.26), 0.26)
	glow.visible = true
	glow.position = Vector3(0.0, 0.06, 0.08)
	post_root.add_child(glow)
	nsp.add_child(post_root)


static func _apply_props(level_root: Node, props_arr: Array, geom_dict: Dictionary) -> void:
	var cat_props: Dictionary = get_catalog().get("props", {}) as Dictionary
	var floors_arr: Array = geom_dict.get("floors", []) as Array
	var geo_root: Node = level_root.get_node_or_null("Geometry")

	# Build exact keep-sets per container folder so stale nodes are ALWAYS purged (even if empty!).
	var keep_by_folder: Dictionary = {
		"WallPropsLayer": {},
		"BiomeFloorProps": {},
		"CustomProps": {},
	}
	for item_k: Variant in props_arr:
		if item_k is Dictionary:
			var id_k: String = str((item_k as Dictionary).get("id", ""))
			for folder_k: String in keep_by_folder.keys():
				if id_k.contains(folder_k + "/"):
					(keep_by_folder[folder_k] as Dictionary)[id_k.get_file()] = true

	if geo_root != null:
		for folder_nm: String in keep_by_folder.keys():
			var folder_node: Node = geo_root.get_node_or_null(folder_nm)
			if folder_node == null:
				continue
			var keep_set: Dictionary = keep_by_folder[folder_nm] as Dictionary
			for ch: Node in folder_node.get_children():
				if not keep_set.has(ch.name):
					ch.queue_free()

	for item: Variant in props_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		var pid: String = str(d.get("prop_id", ""))
		var px: float = float(d.get("x", 0.0))
		var py: float = float(d.get("y", 0.0))
		var pz: float = float(d.get("z", -1.55))
		var is_grounded: bool = bool(d.get("grounded_to_floor", false))

		# Safety gate: never spawn a grounded floor prop over empty water or chasm!
		var fl_info: Dictionary = _find_floor_top_at(floors_arr, px)
		if is_grounded and not floors_arr.is_empty() and not bool(fl_info["found"]):
			continue
		var floor_y: float = float(d.get("support_floor_y", fl_info["top_y"]))

		var existing: Node3D = level_root.get_node_or_null(rel) as Node3D if not rel.is_empty() else null
		if existing != null:
			var np := Vector3(px, py, pz)
			if existing.global_position.distance_squared_to(np) > 0.0001:
				existing.global_position = np
			if d.has("rot_y_deg"):
				existing.rotation_degrees.y = float(d["rot_y_deg"])
			if d.has("scale"):
				var sc: float = maxf(0.05, float(d["scale"]))
				existing.scale = Vector3(sc, sc, sc)
			if existing is Sprite3D:
				var sp: Sprite3D = existing as Sprite3D
				if d.has("flip_h"):
					sp.flip_h = bool(d["flip_h"])
				if d.has("priority"):
					var pr: int = clampi(int(d["priority"]), -10, 20)
					sp.render_priority = pr
					sp.sorting_offset = float(pr) * 0.25
				if d.has("tint_hex"):
					sp.modulate = Color.html(str(d["tint_hex"]))
				_attach_lamp_support(sp, pid, px, py, pz, floor_y, geo_root)
		elif cat_props.has(pid):
			var tex_path: String = str(cat_props[pid])
			if not ResourceLoader.exists(tex_path):
				continue
			var parent_node: Node = _ensure_prop_parent(level_root, rel)
			if parent_node == null:
				continue
			var tex: Texture2D = load(tex_path) as Texture2D
			if tex == null or tex.get_height() <= 0:
				continue
			var nsp := Sprite3D.new()
			nsp.name = rel.get_file() if not rel.is_empty() else pid
			nsp.texture = tex
			nsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			nsp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			nsp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			nsp.shaded = true
			var sc2: float = maxf(0.05, float(d.get("scale", 1.0)))
			if d.has("sprite_half_h") and float(d["sprite_half_h"]) > 0.05:
				nsp.pixel_size = (float(d["sprite_half_h"]) * 2.0) / (float(tex.get_height()) * sc2)
			else:
				nsp.pixel_size = 1.6 / float(tex.get_height())
			nsp.scale = Vector3(sc2, sc2, sc2)
			nsp.rotation_degrees.y = float(d.get("rot_y_deg", 0.0))
			nsp.flip_h = bool(d.get("flip_h", false))
			var pr2: int = clampi(int(d.get("priority", 0)), -10, 20)
			nsp.render_priority = pr2
			nsp.sorting_offset = float(pr2) * 0.25
			if d.has("tint_hex"):
				nsp.modulate = Color.html(str(d["tint_hex"]))
			parent_node.add_child(nsp)
			nsp.global_position = Vector3(px, py, pz)
			_attach_lamp_support(nsp, pid, px, py, pz, floor_y, geo_root)


static func _ensure_prop_parent(level_root: Node, rel_path: String) -> Node:
	var geo: Node = level_root.get_node_or_null("Geometry")
	if geo == null:
		return null
	var folder_name: String = "CustomProps"
	if rel_path.contains("BiomeFloorProps/"):
		folder_name = "BiomeFloorProps"
	elif rel_path.contains("WallPropsLayer/"):
		folder_name = "WallPropsLayer"
	var folder: Node = geo.get_node_or_null(folder_name)
	if folder == null:
		folder = Node3D.new()
		folder.name = folder_name
		geo.add_child(folder)
	return folder


static func _apply_enemies(level_root: Node, enemies_arr: Array, level_num: int) -> void:
	if enemies_arr.is_empty():
		return
	var cat_enemies: Dictionary = get_catalog().get("enemies", {}) as Dictionary
	var enemies_root: Node = level_root.get_node_or_null("Enemies")
	var player: Node3D = level_root.get_node_or_null("Jashu") as Node3D
	var boss_node: Node3D = null
	var p2_adds: Array[Node3D] = []
	var lvl_key: String = "s1_l%02d" % level_num

	for item: Variant in enemies_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		var aid: String = str(d.get("archetype_id", ""))
		var wave_id: String = str(d.get("wave_id", ""))
		var is_boss: bool = bool(d.get("is_boss", false)) or aid.begins_with("boss_")
		var existing: Node3D = level_root.get_node_or_null(rel) as Node3D if not rel.is_empty() else null
		var node_ref: Node3D = existing
		if existing != null:
			var ep := Vector3(float(d.get("x", existing.position.x)), float(d.get("y", existing.position.y)), float(d.get("z", existing.position.z)))
			if existing.position.distance_squared_to(ep) > 0.0001:
				existing.position = ep
		elif enemies_root != null and cat_enemies.has(aid):
			var spath: String = str(cat_enemies[aid])
			if not ResourceLoader.exists(spath):
				continue
			var ps: PackedScene = load(spath) as PackedScene
			if ps == null:
				continue
			var inst: Node3D = ps.instantiate() as Node3D
			inst.name = rel.get_file() if not rel.is_empty() else (aid + "_extra")
			inst.position = Vector3(float(d.get("x", 10.0)), float(d.get("y", 0.25)), float(d.get("z", 0.0)))
			if player != null and inst.has_method(&"set_target"):
				inst.call(&"set_target", player)
			enemies_root.add_child(inst)
			node_ref = inst

		if node_ref == null:
			continue
		node_ref.set_meta(&"wave_id", wave_id)
		if d.has("facing"):
			node_ref.set_meta(&"json_facing", int(d["facing"]))
		if d.has("aggro_range"):
			node_ref.set_meta(&"json_aggro_range", float(d["aggro_range"]))
		if d.has("patrol_min_x") and d.has("patrol_max_x"):
			node_ref.set_meta(&"json_patrol", Vector2(float(d["patrol_min_x"]), float(d["patrol_max_x"])))

		if is_boss:
			boss_node = node_ref
			var bt: Dictionary = {}
			if d.has("boss_tuning") and d["boss_tuning"] is Dictionary:
				bt = (d["boss_tuning"] as Dictionary).duplicate(true)
			if bt.is_empty():
				bt = get_boss_tuning_fallback(lvl_key)
			if not bt.is_empty():
				_apply_boss_tuning(node_ref, bt)
		elif wave_id == "wave_boss_p2":
			p2_adds.append(node_ref)

	if boss_node != null and not p2_adds.is_empty():
		for add_n: Node3D in p2_adds:
			if boss_node.has_method(&"register_p2_add"):
				boss_node.call(&"register_p2_add", add_n)


static func _apply_boss_tuning(boss: Node3D, tuning: Dictionary) -> void:
	if boss == null or boss.has_meta(&"boss_tuning_applied"):
		return
	boss.set_meta(&"boss_tuning_applied", true)
	boss.set_meta(&"boss_tuning", tuning.duplicate(true))
	if boss.has_method(&"apply_boss_tuning"):
		boss.call(&"apply_boss_tuning", tuning)
		return
	if tuning.has("hp_mult"):
		var base_hp: int = int(boss.get("max_hp"))
		if base_hp > 0:
			var new_hp: int = int(roundf(float(base_hp) * float(tuning["hp_mult"])))
			boss.set("max_hp", new_hp)
			boss.set("hp", new_hp)
	if tuning.has("posture_mult"):
		var base_p: int = int(boss.get("max_posture"))
		if base_p > 0:
			boss.set("max_posture", int(roundf(float(base_p) * float(tuning["posture_mult"]))))
	if tuning.has("damage_mult") and boss.get("attack_damage") != null:
		var base_d: int = int(boss.get("attack_damage"))
		if base_d > 0:
			boss.set("attack_damage", int(roundf(float(base_d) * float(tuning["damage_mult"]))))
	if tuning.has("arena_bounds") and (tuning["arena_bounds"] as Array).size() >= 2:
		var ab: Array = tuning["arena_bounds"] as Array
		if boss.get("arena_min_x") != null:
			boss.set("arena_min_x", float(ab[0]))
		if boss.get("arena_max_x") != null:
			boss.set("arena_max_x", float(ab[1]))


static func _apply_gates(level_root: Node, gates_arr: Array) -> void:
	for item: Variant in gates_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		if rel.is_empty():
			continue
		var g: Node3D = level_root.get_node_or_null(rel) as Node3D
		if g == null:
			continue
		var gp := Vector3(float(d.get("x", g.position.x)), float(d.get("y", g.position.y)), float(d.get("z", g.position.z)))
		if g.position.distance_squared_to(gp) > 0.0001:
			g.position = gp


static func _apply_checkpoints(level_root: Node, cp_arr: Array) -> void:
	if cp_arr.is_empty():
		return
	var interact_root: Node = level_root.get_node_or_null("Interactables")
	if interact_root == null:
		return
	var player: Node = level_root.get_node_or_null("Jashu")
	for item: Variant in cp_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		var cp_name: String = rel.get_file() if not rel.is_empty() else "Checkpoint_JSON"
		var existing: Node = level_root.get_node_or_null(rel) if not rel.is_empty() else interact_root.get_node_or_null(cp_name)
		if existing != null:
			continue
		var cp := CheckpointLamp.new()
		cp.name = cp_name
		cp.position = Vector3(float(d.get("x", 20.0)), float(d.get("y", 1.2)), float(d.get("z", 0.0)))
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.4, 2.8, 2.8)
		cs.shape = bs
		cp.add_child(cs)
		interact_root.add_child(cp)
		if player != null:
			cp.body_entered.connect(func(body: Node3D) -> void:
				if body == player:
					GameManager.set_checkpoint(level_root.scene_file_path, Vector3(cp.position.x, cp.position.y - 0.6, 0.0))
			)
	# Dress newly created JSON checkpoints cleanly ONCE with prop_checkpoint_lamp.
	WorldSpriteDresser._dress_checkpoints(interact_root)


static func _apply_story_beats(level_root: Node, beats_arr: Array) -> void:
	if beats_arr.is_empty():
		return
	var bg: Node = level_root.get_node_or_null("BackdropLayer")
	if bg == null:
		return
	var sbd: Node = bg.get_node_or_null("StoryBeatsDirector")
	if sbd != null and sbd.has_method(&"apply_custom_beats"):
		sbd.call(&"apply_custom_beats", beats_arr)
