class_name LevelJsonApplier
extends RefCounted
## Non-destructive shared runtime applier for res://data/levels/s1_lXX.json.
## Syncs meta, WallPropsLayer cleanup, props, enemies + wave_boss_p2 gating,
## checkpoints (L04-L20), story_beats, and boss_difficulty_tuning.json.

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
	_apply_props(level_root, data.get("props", []) as Array)
	_apply_enemies(level_root, data.get("enemies", []) as Array, level_num)
	_apply_gates(level_root, data.get("gates_and_switches", []) as Array)
	var cs: Dictionary = data.get("collectibles_and_story", {}) as Dictionary
	_apply_checkpoints(level_root, cs.get("checkpoints", []) as Array)
	_apply_story_beats(level_root, cs.get("story_beats", []) as Array)
	return true


static func load_level_json(level_num: int) -> Dictionary:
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


static func _apply_props(level_root: Node, props_arr: Array) -> void:
	if props_arr.is_empty():
		return
	var cat_props: Dictionary = get_catalog().get("props", {}) as Dictionary
	# Remove stale WallPropsLayer nodes not present in the JSON layout.
	var json_wall_ids: Dictionary = {}
	for item_w: Variant in props_arr:
		if item_w is Dictionary:
			var id_w: String = str((item_w as Dictionary).get("id", ""))
			if id_w.contains("WallPropsLayer/"):
				json_wall_ids[id_w.get_file()] = true
	var wall_layer: Node = level_root.get_node_or_null("Geometry/WallPropsLayer")
	if wall_layer != null and not json_wall_ids.is_empty():
		for ch: Node in wall_layer.get_children():
			var cnm: String = ch.name
			if (cnm.begins_with("WallProp_") or cnm.begins_with("WallRelief_")) and not json_wall_ids.has(cnm):
				ch.queue_free()

	for item: Variant in props_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		var pid: String = str(d.get("prop_id", ""))
		var existing: Node3D = level_root.get_node_or_null(rel) as Node3D if not rel.is_empty() else null
		if existing != null:
			var np := Vector3(float(d.get("x", existing.global_position.x)), float(d.get("y", existing.global_position.y)), float(d.get("z", existing.global_position.z)))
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
			nsp.global_position = Vector3(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("z", -1.5)))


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

	# Gate wave_boss_p2 support enemies to activate cleanly when the boss crosses phase2_hp_ratio.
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


static func _apply_checkpoints(level_root: Node, cps_arr: Array) -> void:
	if cps_arr.is_empty():
		return
	var interact: Node = level_root.get_node_or_null("Interactables")
	if interact == null:
		return
	for item: Variant in cps_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		if rel.is_empty():
			continue
		var cp_name: String = rel.get_file()
		var existing: Node3D = level_root.get_node_or_null(rel) as Node3D
		if existing != null:
			existing.position = Vector3(float(d.get("x", existing.position.x)), float(d.get("y", existing.position.y)), float(d.get("z", existing.position.z)))
			continue
		var cp := CheckpointLamp.new()
		cp.name = cp_name
		cp.checkpoint_id = cp_name.to_lower()
		cp.position = Vector3(float(d.get("x", 0.0)), float(d.get("y", 1.2)), float(d.get("z", 0.0)))
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.8, 2.8, 2.4)
		cs.shape = bs
		cp.add_child(cs)
		if ResourceLoader.exists(PROP_CHECKPOINT_LAMP):
			var tex: Texture2D = load(PROP_CHECKPOINT_LAMP) as Texture2D
			if tex != null and tex.get_height() > 0:
				var sp := Sprite3D.new()
				sp.name = "CheckpointLampSprite"
				sp.texture = tex
				sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				sp.shaded = true
				sp.pixel_size = 1.95 / float(tex.get_height())
				sp.position = Vector3(0.0, -cp.position.y + 0.975, -0.35)
				cp.add_child(sp)
				var glow: Node3D = CombatTelegraphFX.create_glint_star("CheckpointGlow", Color(1.0, 0.78, 0.30, 0.62), 0.62)
				glow.visible = true
				glow.position = Vector3(0.0, -cp.position.y + 1.56, -0.22)
				cp.add_child(glow)
		interact.add_child(cp)


static func _apply_story_beats(level_root: Node, beats_arr: Array) -> void:
	if beats_arr.is_empty():
		return
	var sbd: Node = level_root.get_node_or_null("BackdropLayer/StoryBeatsDirector")
	if sbd != null and sbd.has_method(&"apply_json_beats"):
		sbd.call(&"apply_json_beats", beats_arr)
