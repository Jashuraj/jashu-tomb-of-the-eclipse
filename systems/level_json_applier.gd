class_name LevelJsonApplier
extends RefCounted
## Non-destructive shared runtime applier for res://data/levels/s1_lXX.json.
## On Web builds, also checks client-side localStorage override key jashu_level_override_lXX.

const LEVELS_DIR: String = "res://data/levels"
const CATALOG_PATH: String = "res://data/levels/asset_catalog.json"

static var _cached_catalog: Dictionary = {}


static func get_catalog() -> Dictionary:
	if _cached_catalog.is_empty() and FileAccess.file_exists(CATALOG_PATH):
		var fa: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
		if fa != null:
			var parsed: Variant = JSON.parse_string(fa.get_as_text())
			fa.close()
			if parsed is Dictionary:
				_cached_catalog = parsed as Dictionary
	return _cached_catalog


static func apply_for_level(level_root: Node, level_num: int) -> bool:
	if level_root == null or level_num < 1 or level_num > 60:
		return false
	var data: Dictionary = load_level_json(level_num)
	if data.is_empty() or int(data.get("schema_version", 0)) != 1:
		return false
	_apply_props(level_root, data.get("props", []) as Array)
	_apply_enemies(level_root, data.get("enemies", []) as Array)
	_apply_gates(level_root, data.get("gates_and_switches", []) as Array)
	return true


static func load_level_json(level_num: int) -> Dictionary:
	# 1. On Web, check isolated client-side localStorage preview override first (no server writes).
	if OS.has_feature("web"):
		var raw_ls: Variant = JavaScriptBridge.eval("window.localStorage.getItem('jashu_level_override_l%02d') || ''" % level_num)
		if raw_ls is String and not (raw_ls as String).is_empty():
			var p_ls: Variant = JSON.parse_string(raw_ls as String)
			if p_ls is Dictionary and int((p_ls as Dictionary).get("schema_version", 0)) == 1:
				return p_ls as Dictionary
	# 2. Fall back to shipped level JSON.
	var p: String = "%s/s1_l%02d.json" % [LEVELS_DIR, level_num]
	if not FileAccess.file_exists(p):
		return {}
	var fa: FileAccess = FileAccess.open(p, FileAccess.READ)
	if fa == null:
		return {}
	var parsed: Variant = JSON.parse_string(fa.get_as_text())
	fa.close()
	return parsed as Dictionary if parsed is Dictionary else {}


static func _apply_props(level_root: Node, props_arr: Array) -> void:
	if props_arr.is_empty():
		return
	var cat_props: Dictionary = get_catalog().get("props", {}) as Dictionary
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
					sp.render_priority = clampi(int(d["priority"]), -10, 20)
				if d.has("tint_hex"):
					sp.modulate = Color.html(str(d["tint_hex"]))
		elif cat_props.has(pid):
			var tex_path: String = str(cat_props[pid])
			if not ResourceLoader.exists(tex_path):
				continue
			var croot: Node = level_root.get_node_or_null("Geometry/CustomProps")
			if croot == null:
				var geo: Node = level_root.get_node_or_null("Geometry")
				if geo == null:
					continue
				croot = Node3D.new()
				croot.name = "CustomProps"
				geo.add_child(croot)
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
			nsp.flip_h = bool(d.get("flip_h", false))
			nsp.render_priority = clampi(int(d.get("priority", 0)), -10, 20)
			if d.has("tint_hex"):
				nsp.modulate = Color.html(str(d["tint_hex"]))
			croot.add_child(nsp)
			nsp.global_position = Vector3(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("z", -1.5)))


static func _apply_enemies(level_root: Node, enemies_arr: Array) -> void:
	if enemies_arr.is_empty():
		return
	var cat_enemies: Dictionary = get_catalog().get("enemies", {}) as Dictionary
	var enemies_root: Node = level_root.get_node_or_null("Enemies")
	var player: Node3D = level_root.get_node_or_null("Jashu") as Node3D
	for item: Variant in enemies_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var rel: String = str(d.get("id", ""))
		var aid: String = str(d.get("archetype_id", ""))
		var existing: Node3D = level_root.get_node_or_null(rel) as Node3D if not rel.is_empty() else null
		if existing != null:
			var ep := Vector3(float(d.get("x", existing.position.x)), float(d.get("y", existing.position.y)), float(d.get("z", existing.position.z)))
			if existing.position.distance_squared_to(ep) > 0.0001:
				existing.position = ep
			if d.has("facing"):
				existing.set_meta(&"json_facing", int(d["facing"]))
			if d.has("aggro_range"):
				existing.set_meta(&"json_aggro_range", float(d["aggro_range"]))
			if d.has("patrol_min_x") and d.has("patrol_max_x"):
				existing.set_meta(&"json_patrol", Vector2(float(d["patrol_min_x"]), float(d["patrol_max_x"])))
			if d.has("boss_tuning") and d["boss_tuning"] is Dictionary:
				_apply_boss_tuning(existing, d["boss_tuning"] as Dictionary)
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
			if d.has("boss_tuning") and d["boss_tuning"] is Dictionary:
				_apply_boss_tuning(inst, d["boss_tuning"] as Dictionary)


static func _apply_boss_tuning(boss: Node3D, tuning: Dictionary) -> void:
	if boss == null or boss.has_meta(&"boss_tuning_applied"):
		return
	boss.set_meta(&"boss_tuning_applied", true)
	boss.set_meta(&"boss_tuning", tuning.duplicate(true))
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
