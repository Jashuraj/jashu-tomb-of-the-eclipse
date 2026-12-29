extends Node
## Global 90-frame gravity-settle, geometry safety cap, lane access,
## and Expedition Map / Evidence Journal verification across ALL 20 Season 1 levels.

const D08Guard := preload("res://tests/_d08_guard.gd")

const MAX_SAFE_JUMP_M: float = 6.2
const MAX_WEIGHT_WR_M: float = 22.2
const SETTLE_FRAMES: int = 90

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("GEO AUDIT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _collect_geom(lvl: Node3D) -> Dictionary:
	var floors: Array[Dictionary] = []
	var wrs: Array[Dictionary] = []
	var max_x: float = 0.0
	var stack: Array[Node] = [lvl]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is StaticBody3D:
			var sb: StaticBody3D = n as StaticBody3D
			if sb.collision_layer != 1 or absf(sb.global_position.z) > 1.2:
				continue
			for ch: Node in sb.get_children():
				if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
					var bs: BoxShape3D = (ch as CollisionShape3D).shape as BoxShape3D
					if bs.size.y <= 1.8 and bs.size.x >= 2.5 and sb.global_position.y + bs.size.y * 0.5 <= 0.6:
						var x0: float = sb.global_position.x - bs.size.x * 0.5
						var x1: float = sb.global_position.x + bs.size.x * 0.5
						floors.append({"name": sb.name, "x0": x0, "x1": x1})
						max_x = maxf(max_x, x1)
		elif n is WallRunZone:
			var wz: WallRunZone = n as WallRunZone
			for ch: Node in wz.get_children():
				if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
					var bs: BoxShape3D = (ch as CollisionShape3D).shape as BoxShape3D
					_assert(bs.size.x <= MAX_WEIGHT_WR_M, "%s WallRunZone exceeds cap: %.1f m" % [wz.name, bs.size.x])
					wrs.append({
						"name": wz.name,
						"x0": wz.global_position.x - bs.size.x * 0.5,
						"x1": wz.global_position.x + bs.size.x * 0.5,
					})
		elif n is ClimbableLedge:
			var cl: ClimbableLedge = n as ClimbableLedge
			wrs.append({
				"name": cl.name,
				"x0": cl.get_left_x() - 1.0,
				"x1": cl.get_right_x() + 1.0,
			})
		elif n is ChainTraversal:
			var ct: ChainTraversal = n as ChainTraversal
			wrs.append({
				"name": ct.name,
				"x0": ct.global_position.x - 4.0,
				"x1": ct.global_position.x + 4.0,
			})
	floors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x0"]) < float(b["x0"]))
	return {"floors": floors, "wrs": wrs, "max_x": max_x}


func _audit_level(lvl_num: int) -> void:
	var scene_path: String = D08Guard.safe_season1_scene_path(lvl_num)
	_assert(D08Guard.assert_safe_path(scene_path), "L%02d blocked legacy D08 path: %s" % [lvl_num, scene_path])
	if not D08Guard.is_path_safe(scene_path):
		return
	var lvl: Node3D = (load(scene_path) as PackedScene).instantiate() as Node3D
	get_tree().root.add_child(lvl)
	if "_comic_active" in lvl and bool(lvl.get("_comic_active")) and lvl.has_method(&"skip_active_comic"):
		lvl.call(&"skip_active_comic")
	var p: JashuPlayer = lvl.get_node("Jashu") as JashuPlayer
	var hp0: int = p.hp
	var start_pos: Vector3 = p.global_position

	# 1. 90-frame zero-input gravity settle at SpawnPoint
	for _i: int in SETTLE_FRAMES:
		await get_tree().physics_frame
	_assert(p.global_position.y >= -0.5, "L%02d SpawnPoint fell below -0.5 m (y=%.2f)" % [lvl_num, p.global_position.y])
	_assert(p.is_on_floor(), "L%02d SpawnPoint Jashu not on floor after 90 frames (y=%.2f)" % [lvl_num, p.global_position.y])
	_assert(p.hp == hp0, "L%02d SpawnPoint took damage during 90-frame idle settle (%d->%d)" % [lvl_num, hp0, p.hp])

	# Also verify every CheckpointLamp in the level settles safely without falling or taking damage
	var cps: Array[Node] = lvl.find_children("*", "CheckpointLamp", true, false)
	for cp_node: Node in cps:
		var cp: Node3D = cp_node as Node3D
		p.velocity = Vector3.ZERO
		p.global_position = Vector3(cp.global_position.x, cp.global_position.y + 0.35, 0.0)
		var chp0: int = p.hp
		for _f: int in SETTLE_FRAMES:
			await get_tree().physics_frame
		_assert(p.global_position.y >= -0.5 and p.is_on_floor(), "L%02d checkpoint %s unsafe drop (y=%.2f, floor=%s)" % [lvl_num, cp.name, p.global_position.y, str(p.is_on_floor())])
		_assert(p.hp == chp0, "L%02d checkpoint %s hurt player (%d->%d)" % [lvl_num, cp.name, chp0, p.hp])
	p.global_position = start_pos

	# 2. Geometry gaps & WallRunZone caps
	var g: Dictionary = _collect_geom(lvl)
	var floors: Array = g["floors"]
	var wrs: Array = g["wrs"]
	var max_reach_x: float = float(floors[0]["x1"]) if not floors.is_empty() else 0.0
	for i: int in range(1, floors.size()):
		var f: Dictionary = floors[i]
		var gap: float = float(f["x0"]) - max_reach_x
		if gap > MAX_SAFE_JUMP_M:
			var covered: bool = false
			var reach_end: float = max_reach_x + 2.0
			var progress: bool = true
			while progress and reach_end < float(f["x0"]) - 2.0:
				progress = false
				for w: Dictionary in wrs:
					var wx0: float = float(w["x0"])
					var wx1: float = float(w["x1"])
					if wx0 <= reach_end + MAX_SAFE_JUMP_M and wx1 > reach_end:
						reach_end = maxf(reach_end, wx1)
						progress = true
			if reach_end >= float(f["x0"]) - 2.0:
				covered = true
			_assert(covered, "L%02d gap %.1f m uncovered (%.1f->%.1f)" % [lvl_num, gap, max_reach_x, float(f["x0"])])
		max_reach_x = maxf(max_reach_x, float(f["x1"]))

	# 3. Reachable enemy lanes
	var has_portals: bool = lvl.find_children("*", "LanePortal", true, false).size() >= 2
	var en_cnt: int = 0
	if lvl.has_node("Enemies"):
		en_cnt = lvl.get_node("Enemies").get_child_count()
		for en: Node in lvl.get_node("Enemies").get_children():
			if (en is MummyEnemy or en is IronWingShield or en is SmugglerMelee) and absf((en as Node3D).global_position.z + 4.0) < 0.6:
				_assert(has_portals, "L%02d rear-lane melee %s unreachable" % [lvl_num, en.name])

	# 4. Expedition Map / Evidence Journal overlay opens, pauses, renders zones/gates/lore, closes cleanly
	var hud: HudMain = lvl.get_node("HudMain") as HudMain
	GameManager.record_evidence("AUDIT NOTE", "Test lore entry for L%02d." % lvl_num, "NOTE")
	var map_ov: ExpeditionMapOverlay = hud.toggle_expedition_map()
	_assert(map_ov != null and get_tree().paused, "L%02d Map overlay failed to open or pause" % lvl_num)
	if map_ov != null:
		map_ov.refresh_from_world(lvl, p)
		var m: Dictionary = map_ov.get_built_meta()
		_assert((m.get("zones", []) as Array).size() >= 4, "L%02d Map overlay missing 4 zones" % lvl_num)
		_assert(not str(m.get("gate_rules", "")).is_empty(), "L%02d Map overlay missing gate rules" % lvl_num)
		_assert(map_ov.entries_vbox.get_child_count() >= 1, "L%02d Map overlay missing recorded lore entry" % lvl_num)
		map_ov.close()
	await get_tree().process_frame
	_assert(not get_tree().paused, "L%02d Map overlay failed to unpause on close" % lvl_num)

	# 5. Specific Level 6 blueprint verification
	if lvl_num == 6:
		_assert(lvl.has_node("Geometry/KillZone"), "L06 missing dedicated KillZone")
		var kz: Area3D = lvl.get_node("Geometry/KillZone") as Area3D
		var kz_bs: BoxShape3D = (kz.get_child(0) as CollisionShape3D).shape as BoxShape3D
		var kz_x0: float = kz.global_position.x - kz_bs.size.x * 0.5
		var kz_x1: float = kz.global_position.x + kz_bs.size.x * 0.5
		var kz_top: float = kz.global_position.y + kz_bs.size.y * 0.5
		_assert(kz_x0 >= 62.4 and kz_x1 <= 77.6 and kz_top <= -5.9, "L06 KillZone bounds wrong: %.1f..%.1f top=%.1f" % [kz_x0, kz_x1, kz_top])
		_assert(lvl.has_node("Geometry/WestSpikeRecessMark"), "L06 missing WestSpikeRecessMark")
		_assert(lvl.has_node("Geometry/BreakawayStone_0") and lvl.has_node("Geometry/BreakawayStone_2"), "L06 missing breakaway stones")
		_assert(en_cnt == 7, "L06 enemy count must equal 7 (got %d)" % en_cnt)

	print("GEO_OK L%02d | len=%.0fm | enemies=%d | cps=%d" % [lvl_num, float(g["max_x"]), en_cnt, cps.size()])
	lvl.queue_free()
	await get_tree().process_frame


func _run_all() -> void:
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	for lvl_num: int in range(1, 21):
		await _audit_level(lvl_num)

	# Verify exact Season 1 Shard count stays strictly at 4/4 (L4, L9, L17, L19)
	_assert(JashuPlayer.TOTAL_SHARDS == 4, "Total Season 1 Shards must stay 4/4")

	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if _failures.is_empty():
		print("PASS GEOMETRY AUDIT L1-L20")
		get_tree().quit(0)
	else:
		print("FAIL GEOMETRY AUDIT COUNT=%d" % _failures.size())
		get_tree().quit(1)
