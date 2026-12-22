extends Node
## Headless Godot scene exporter: instantiates Levels 1-20 after WorldSpriteDresser
## with full autoloads active, validates IDs against asset_catalog.json,
## and writes res://data/levels/s1_l01.json .. s1_l20.json matching schema_v1.json.

const OUT_DIR: String = "res://data/levels"
const CATALOG_PATH: String = "res://data/levels/asset_catalog.json"

var _catalog: Dictionary = {}


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var tree: SceneTree = get_tree()
	var cf: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if cf == null:
		push_error("Missing asset_catalog.json; run tools/generate_asset_catalog.py first")
		tree.quit(1)
		return
	_catalog = JSON.parse_string(cf.get_as_text()) as Dictionary
	cf.close()

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm == null:
		push_error("GameManager autoload missing")
		tree.quit(1)
		return

	var exported: int = 0
	var scenes_map: Dictionary = gm.get("LEVEL_SCENES") as Dictionary
	for lvl_num: int in range(1, 21):
		var spath: String = str(scenes_map.get(lvl_num, ""))
		if spath.is_empty() or not ResourceLoader.exists(spath):
			push_error("Missing level scene for L%d: %s" % [lvl_num, spath])
			continue
		var ps: PackedScene = load(spath) as PackedScene
		var lvl: Node = ps.instantiate()
		tree.root.add_child(lvl)
		await tree.process_frame
		await tree.process_frame

		var data: Dictionary = _extract_level(lvl, lvl_num, spath, gm)
		var out_path: String = "%s/s1_l%02d.json" % [OUT_DIR, lvl_num]
		var wf: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if wf == null:
			push_error("Cannot write " + out_path)
			lvl.queue_free()
			tree.quit(1)
			return
		wf.store_string(JSON.stringify(data, "  ") + "\n")
		wf.close()
		exported += 1
		print("EXPORTED L%02d -> %s (floors=%d wr=%d plat=%d props=%d enemies=%d cp=%d lore=%d)" % [
			lvl_num,
			out_path,
			(data["geometry"]["floors"] as Array).size(),
			(data["geometry"]["wall_runs"] as Array).size(),
			(data["geometry"]["platforms"] as Array).size(),
			(data["props"] as Array).size(),
			(data["enemies"] as Array).size(),
			(data["collectibles_and_story"]["checkpoints"] as Array).size(),
			(data["collectibles_and_story"]["lore_notes"] as Array).size(),
		])
		lvl.queue_free()
		await tree.process_frame

	var cd: Node = get_node_or_null("/root/CombatDirector")
	if cd != null:
		cd.call(&"reset")
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call(&"stop_music", 0.0)
		am.call(&"stop_all_ambience")
		am.call(&"stop_vo")
	await tree.process_frame
	print("EXPORT_ALL_OK count=%d" % exported)
	tree.quit(0 if exported == 20 else 1)


func _extract_level(lvl: Node, lvl_num: int, scene_path: String, gm: Node) -> Dictionary:
	var slug: String = scene_path.get_file().get_basename()
	var title: String = str(gm.get("current_level_title"))
	if title.is_empty():
		title = slug.to_upper()
	var jashu: Node3D = lvl.get_node_or_null("Jashu") as Node3D
	var spawn_pt: Vector3 = jashu.global_position if jashu != null else Vector3(2.0, 0.5, 0.0)

	var geo: Node = lvl.get_node_or_null("Geometry")
	var interact: Node = lvl.get_node_or_null("Interactables")
	var enemies_root: Node = lvl.get_node_or_null("Enemies")
	var bg: Node = lvl.get_node_or_null("BackdropLayer")

	var backdrop_file: String = _infer_backdrop(bg, lvl_num)
	var bgm_track: String = _infer_bgm(lvl_num)
	var biome_tex: String = _infer_biome_tex(geo)

	var floors: Array[Dictionary] = []
	var wall_runs: Array[Dictionary] = []
	var platforms: Array[Dictionary] = []
	var kill_zones: Array[Dictionary] = []
	var props: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var gates: Array[Dictionary] = []
	var shards: Array[Dictionary] = []
	var checkpoints: Array[Dictionary] = []
	var lore_notes: Array[Dictionary] = []
	var story_beats: Array[Dictionary] = []
	var lane_portals: Array[Dictionary] = []

	var max_x: float = 110.0 if (lvl_num == 6 or lvl_num == 8) else 192.0
	var meta_dict: Dictionary = gm.get("current_level_meta") as Dictionary
	if meta_dict != null and float(meta_dict.get("max_x", 0.0)) >= 40.0:
		max_x = float(meta_dict.get("max_x"))

	var floor_spans: Array[Dictionary] = []
	if geo != null:
		for ch: Node in geo.get_children():
			var nm: String = ch.name
			if ch.name in ["BiomeFloorProps", "WallPropsLayer", "CustomProps"]:
				for pnode: Node in ch.get_children():
					if pnode is Sprite3D:
						var p_entry: Dictionary = _sprite_to_prop(pnode as Sprite3D, lvl, ch.name != "WallPropsLayer", [])
						if not p_entry.is_empty():
							props.append(p_entry)
				continue
			if nm.contains("Gate") or nm.contains("Door") or nm.contains("Switch") or nm.contains("TurretBtn") or nm.contains("Portcullis"):
				if ch is Node3D:
					var g3: Node3D = ch as Node3D
					gates.append({
						"id": str(lvl.get_path_to(g3)),
						"type": "switch" if (nm.contains("Switch") or nm.contains("Btn")) else "gate",
						"x": _r(g3.position.x),
						"y": _r(g3.position.y),
						"z": _r(g3.position.z),
						"unlocks_gate_id": "",
						"rule_label": str(gm.get("current_gate_status")),
						"target_count": 1,
					})
			if ch is StaticBody3D:
				var sb: StaticBody3D = ch as StaticBody3D
				var sz: Vector3 = _box_shape_size(sb)
				if sz == Vector3.ZERO:
					continue
				if nm.contains("WallRun") and nm.ends_with("_Wall"):
					wall_runs.append({
						"id": str(lvl.get_path_to(sb)),
						"x_start": _r(sb.position.x - sz.x * 0.5),
						"x_end": _r(sb.position.x + sz.x * 0.5),
						"base_y": _r(sb.position.y - sz.y * 0.5),
						"height": _r(sz.y),
						"weight_shift_required": sz.x > 12.2,
					})
					continue
				if nm.contains("Boundary") or nm.contains("Parapet") or nm.contains("Gate") or nm.contains("Door") or nm.contains("BackWall") or nm.contains("Wall") or nm.contains("Piling") or nm.contains("Pier_"):
					if not (nm.contains("Deck") or nm.contains("Floor") or nm.contains("Approach") or nm.contains("Yard") or nm.contains("Entry") or nm.contains("Arena") or nm.contains("Hall") or nm.contains("Walk") or nm.contains("PierStart")):
						continue
				if absf(sb.position.z) > 2.2:
					continue
				var top_y: float = sb.position.y + sz.y * 0.5
				max_x = maxf(max_x, sb.position.x + sz.x * 0.5)
				if top_y > 0.6 or sz.x <= 8.5:
					platforms.append({
						"id": str(lvl.get_path_to(sb)),
						"x": _r(sb.position.x),
						"y": _r(top_y),
						"width": _r(sz.x),
						"height": _r(sz.y),
						"supported_by": "deck",
						"breakaway_delay_s": 0.9 if nm.contains("Breakaway") else 0.0,
					})
					floor_spans.append({"x0": sb.position.x - sz.x * 0.5, "x1": sb.position.x + sz.x * 0.5, "top_y": top_y})
				else:
					floors.append({
						"id": str(lvl.get_path_to(sb)),
						"x_start": _r(sb.position.x - sz.x * 0.5),
						"x_end": _r(sb.position.x + sz.x * 0.5),
						"top_y": _r(top_y),
						"depth_z_min": _r(sb.position.z - sz.z * 0.5),
						"depth_z_max": _r(sb.position.z + sz.z * 0.5),
						"thickness": _r(sz.y),
						"style": biome_tex,
					})
					floor_spans.append({"x0": sb.position.x - sz.x * 0.5, "x1": sb.position.x + sz.x * 0.5, "top_y": top_y})
			elif ch is Sprite3D:
				var sp_entry: Dictionary = _sprite_to_prop(ch as Sprite3D, lvl, true, floor_spans)
				if not sp_entry.is_empty():
					props.append(sp_entry)

		# Re-evaluate grounded_to_floor now that floor_spans are fully collected.
		for p_dict: Dictionary in props:
			var px: float = float(p_dict["x"])
			var py: float = float(p_dict["y"])
			var hh: float = float(p_dict.get("_hh", 0.5))
			p_dict.erase("_hh")
			var support_y: float = _nearest_support_y(floor_spans, px, py)
			var is_wall: bool = str(p_dict["id"]).contains("WallPropsLayer")
			var grounded: bool = (not is_wall) and (absf((py - hh) - support_y) <= 0.05)
			p_dict["grounded_to_floor"] = grounded
			p_dict["airborne"] = not grounded
			if is_finite(hh):
				p_dict["sprite_half_h"] = _r(hh)

	if interact != null:
		for ch: Node in interact.get_children():
			var nm: String = ch.name
			if ch is Area3D and nm.contains("KillZone"):
				var ksz: Vector3 = _box_shape_size(ch as CollisionObject3D)
				if ksz != Vector3.ZERO:
					var kp: Vector3 = (ch as Area3D).position
					kill_zones.append({
						"x_start": _r(kp.x - ksz.x * 0.5),
						"x_end": _r(kp.x + ksz.x * 0.5),
						"top_y": _r(kp.y + ksz.y * 0.5),
					})
			elif ch is Area3D and (nm.contains("WallRun") or ch.get_script() != null and str(ch.get_script().resource_path).contains("wall_run_zone")):
				var wsz: Vector3 = _box_shape_size(ch as CollisionObject3D)
				if wsz != Vector3.ZERO:
					var wp: Vector3 = (ch as Area3D).position
					var wid: String = str(lvl.get_path_to(ch))
					var dup_wr: bool = false
					for ex_wr: Dictionary in wall_runs:
						if absf(float(ex_wr["x_start"]) - (wp.x - wsz.x * 0.5)) < 1.5:
							dup_wr = true
							break
					if not dup_wr:
						wall_runs.append({
							"id": wid,
							"x_start": _r(wp.x - wsz.x * 0.5),
							"x_end": _r(wp.x + wsz.x * 0.5),
							"base_y": _r(wp.y - wsz.y * 0.5),
							"height": _r(wsz.y),
							"weight_shift_required": wsz.x > 12.2,
						})
			elif ch is CheckpointLamp:
				var cp: CheckpointLamp = ch as CheckpointLamp
				checkpoints.append({"id": str(lvl.get_path_to(cp)), "x": _r(cp.position.x), "y": _r(cp.position.y), "z": _r(cp.position.z)})
			elif ch is LanePortal:
				var lp: LanePortal = ch as LanePortal
				var tgt: Vector3 = lp.get("target_position") if lp.get("target_position") is Vector3 else lp.position
				lane_portals.append({
					"id": str(lvl.get_path_to(lp)),
					"from_x": _r(lp.position.x),
					"from_z": _r(lp.position.z),
					"to_x": _r(tgt.x),
					"to_z": _r(tgt.z),
				})
			elif nm.contains("Shard"):
				var s3: Node3D = ch as Node3D
				shards.append({"id": str(lvl.get_path_to(s3)), "x": _r(s3.position.x), "y": _r(s3.position.y), "z": _r(s3.position.z)})
			elif ch is LootChest or nm.contains("Note") or nm.contains("Crate") or nm.contains("Manifest") or nm.contains("Clue"):
				var n3: Node3D = ch as Node3D
				lore_notes.append({"id": str(lvl.get_path_to(n3)), "x": _r(n3.position.x), "y": _r(n3.position.y), "z": _r(n3.position.z), "dialogue_id": ""})
			elif ch is BreakableLock or nm.contains("Switch") or nm.contains("Btn"):
				var b3: Node3D = ch as Node3D
				gates.append({
					"id": str(lvl.get_path_to(b3)),
					"type": "lock" if ch is BreakableLock else "switch",
					"x": _r(b3.position.x),
					"y": _r(b3.position.y),
					"z": _r(b3.position.z),
					"unlocks_gate_id": "",
					"rule_label": "",
					"target_count": 1,
				})

	if bg != null:
		var sbd: Node = bg.get_node_or_null("StoryBeatsDirector")
		if sbd != null:
			var trig_arr: Variant = sbd.get("_triggers")
			if trig_arr is Array:
				for item: Variant in (trig_arr as Array):
					if item is Dictionary:
						var bt: String = str((item as Dictionary).get("beat", ""))
						var bx: float = float((item as Dictionary).get("x", 0.0))
						var did: String = _find_dialogue_id(lvl_num, bt)
						story_beats.append({
							"id": "beat_l%02d_%s" % [lvl_num, bt],
							"x_trigger": _r(bx),
							"dialogue_id": did,
							"beat_type": bt,
						})

	var arch_list: Array = _catalog.get("archetype_ids", []) as Array
	if enemies_root != null:
		for ch: Node in enemies_root.get_children():
			if not (ch is Node3D):
				continue
			var e3: Node3D = ch as Node3D
			var aid: String = e3.scene_file_path.get_file().get_basename()
			if aid.is_empty() or not arch_list.has(aid):
				continue
			enemies.append({
				"id": str(lvl.get_path_to(e3)),
				"archetype_id": aid,
				"wave_id": _infer_wave(e3.position.x, max_x),
				"x": _r(e3.position.x),
				"y": _r(e3.position.y),
				"z": _r(e3.position.z),
				"facing": -1,
				"aggro_range": 14.0 if aid.begins_with("boss_") else 10.5,
				"patrol_min_x": _r(e3.position.x - 4.0),
				"patrol_max_x": _r(e3.position.x + 4.0),
				"is_boss": aid.begins_with("boss_"),
			})

	return {
		"schema_version": 1,
		"meta": {
			"level_num": lvl_num,
			"slug": slug,
			"title": title,
			"length_m": _r(max_x),
			"backdrop_file": backdrop_file,
			"bgm_track": bgm_track,
			"biome_texture": biome_tex,
			"spawn_point": [_r(spawn_pt.x), _r(spawn_pt.y), _r(spawn_pt.z)],
			"floor_top_y": 0.0,
		},
		"geometry": {
			"floors": floors,
			"wall_runs": wall_runs,
			"platforms": platforms,
			"kill_zones": kill_zones,
		},
		"props": props,
		"enemies": enemies,
		"gates_and_switches": gates,
		"collectibles_and_story": {
			"shards": shards,
			"checkpoints": checkpoints,
			"lore_notes": lore_notes,
			"story_beats": story_beats,
			"lane_portals": lane_portals,
		},
	}


func _sprite_to_prop(sp: Sprite3D, lvl: Node, _check_floor: bool, _spans: Array[Dictionary]) -> Dictionary:
	if sp.texture == null:
		return {}
	var tpath: String = sp.texture.resource_path
	var pid: String = tpath.get_file().get_basename()
	var prop_ids: Array = _catalog.get("prop_ids", []) as Array
	if not prop_ids.has(pid):
		return {}
	var hh: float = float(sp.texture.get_height()) * sp.pixel_size * absf(sp.scale.y) * 0.5
	var hex: String = "#" + sp.modulate.to_html(false).to_upper()
	var entry: Dictionary = {
		"id": str(lvl.get_path_to(sp)),
		"prop_id": pid,
		"x": _r(sp.global_position.x),
		"y": _r(sp.global_position.y),
		"z": _r(sp.global_position.z),
		"rot_y_deg": _r(sp.rotation_degrees.y),
		"priority": clampi(sp.render_priority, -10, 20),
		"scale": _r(sp.scale.x),
		"flip_h": sp.flip_h,
		"grounded_to_floor": true,
		"airborne": false,
		"tint_hex": hex,
		"note": "",
		"_hh": hh,
	}
	var bh: Node = sp.get_node_or_null("LivePropBehavior")
	if bh != null and bh.has_method(&"get_config"):
		entry["behavior"] = bh.call(&"get_config") as Dictionary
	return entry


func _nearest_support_y(spans: Array[Dictionary], px: float, py: float) -> float:
	var best: float = 0.0
	var best_dy: float = 999.0
	for s: Dictionary in spans:
		var x0: float = float(s["x0"]) - 0.6
		var x1: float = float(s["x1"]) + 0.6
		if px >= x0 and px <= x1:
			var dy: float = absf(py - float(s["top_y"]))
			if dy < best_dy:
				best_dy = dy
				best = float(s["top_y"])
	return best


func _box_shape_size(body: CollisionObject3D) -> Vector3:
	for ch: Node in body.get_children():
		if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
			return ((ch as CollisionShape3D).shape as BoxShape3D).size
	return Vector3.ZERO


func _infer_backdrop(bg: Node, lvl_num: int) -> String:
	var bds: Array = _catalog.get("backdrops", []) as Array
	if bg != null:
		var bp: MeshInstance3D = bg.get_node_or_null("BackdropPlane") as MeshInstance3D
		if bp != null and bp.material_override is StandardMaterial3D:
			var t: Texture2D = (bp.material_override as StandardMaterial3D).albedo_texture
			if t != null:
				var fn: String = t.resource_path.get_file()
				if bds.has(fn):
					return fn
	var pref: String = "bg_l%d_" % lvl_num
	for item: Variant in bds:
		if str(item).begins_with(pref):
			return str(item)
	return str(bds[0]) if not bds.is_empty() else ""


func _infer_bgm(lvl_num: int) -> String:
	var tracks: Array = _catalog.get("bgm_tracks", []) as Array
	var by_lvl: Dictionary = {
		1: "l1_harbor_explore", 2: "l2_museum_explore", 3: "l3_viaduct_chase",
		4: "l4_auction_explore", 5: "l5_pyramid_explore", 6: "l6_crypt_explore",
		7: "l7_bent_interior", 8: "l7_bent_interior", 9: "l9_red_kiln",
		10: "l10_aswan_quarry", 11: "l10_aswan_quarry", 12: "l12_nile_barge",
		13: "l9_red_kiln", 14: "l6_crypt_explore", 15: "l15_sinai_cliff",
		16: "l15_sinai_cliff", 17: "l17_turquoise_tombs", 18: "l17_turquoise_tombs",
		19: "l17_turquoise_tombs", 20: "boss_duel_finale",
	}
	var want: String = str(by_lvl.get(lvl_num, "l1_harbor_explore"))
	return want if tracks.has(want) else (str(tracks[0]) if not tracks.is_empty() else "")


func _infer_biome_tex(geo: Node) -> String:
	var bts: Array = _catalog.get("biome_texture_ids", []) as Array
	if geo != null:
		for ch: Node in geo.get_children():
			for mi: Node in ch.find_children("*", "MeshInstance3D", true, false):
				var m: Material = (mi as MeshInstance3D).material_override
				if m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture != null:
					var st: String = (m as StandardMaterial3D).albedo_texture.resource_path.get_file().get_basename()
					if bts.has(st):
						return st
	return str(bts[0]) if not bts.is_empty() else ""


func _find_dialogue_id(lvl_num: int, beat: String) -> String:
	var ids: Array = _catalog.get("dialogue_ids", []) as Array
	var pref: String = "l%d_%s" % [lvl_num, beat]
	for item: Variant in ids:
		if str(item).begins_with(pref):
			return str(item)
	return ""


func _infer_wave(x: float, max_x: float) -> String:
	if x < max_x * 0.35:
		return "wave_1"
	if x < max_x * 0.70:
		return "wave_2"
	return "wave_3"


func _r(v: float) -> float:
	if not is_finite(v):
		return 0.0
	return snappedf(v, 0.001)
