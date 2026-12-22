extends Node
## Automated traversal and passability audit across ALL 20 Season 1 levels.
## Verifies zero uncrossable floor gaps, valid WallRunZone overlaps, and L19 LanePortal access.

const MAX_SAFE_JUMP_M: float = 6.5
const MAX_WR_EDGE_MARGIN_M: float = 2.0

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("PASSABILITY FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run")


func _collect_floors_and_wall_runs(lvl: Node3D) -> Dictionary:
	var floors: Array[Dictionary] = []
	var wrs: Array[Dictionary] = []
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
						floors.append({
							"name": sb.name,
							"x0": sb.global_position.x - bs.size.x * 0.5,
							"x1": sb.global_position.x + bs.size.x * 0.5,
						})
		elif n is WallRunZone:
			var wz: WallRunZone = n as WallRunZone
			for ch: Node in wz.get_children():
				if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
					var bs: BoxShape3D = (ch as CollisionShape3D).shape as BoxShape3D
					wrs.append({
						"name": wz.name,
						"x0": wz.global_position.x - bs.size.x * 0.5,
						"x1": wz.global_position.x + bs.size.x * 0.5,
					})
	floors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x0"]) < float(b["x0"]))
	return {"floors": floors, "wrs": wrs}


func _check_level(lvl_num: int) -> void:
	var scene_path: String = str(GameManager.LEVEL_SCENES.get(lvl_num, ""))
	_assert(not scene_path.is_empty() and ResourceLoader.exists(scene_path), "L%02d missing scene" % lvl_num)
	if scene_path.is_empty():
		return
	var lvl: Node3D = (load(scene_path) as PackedScene).instantiate() as Node3D
	get_tree().root.add_child(lvl)
	await get_tree().physics_frame

	var data: Dictionary = _collect_floors_and_wall_runs(lvl)
	var floors: Array = data["floors"]
	var wrs: Array = data["wrs"]
	_assert(floors.size() >= 1, "L%02d has zero Layer 1 floor slabs" % lvl_num)

	# Track merged solid coverage so overlapping decks never create false gaps.
	var max_reach_x: float = float(floors[0]["x1"]) if not floors.is_empty() else 0.0
	for i: int in range(1, floors.size()):
		var f: Dictionary = floors[i]
		var x0: float = float(f["x0"])
		var x1: float = float(f["x1"])
		var gap: float = x0 - max_reach_x
		if gap > MAX_SAFE_JUMP_M:
			var covered: bool = false
			for w: Dictionary in wrs:
				var wx0: float = float(w["x0"])
				var wx1: float = float(w["x1"])
				if wx0 <= max_reach_x + MAX_WR_EDGE_MARGIN_M and wx1 >= x0 - MAX_WR_EDGE_MARGIN_M:
					covered = true
					break
			_assert(covered, "L%02d uncrossable gap %.1fm (%.1f -> %.1f into %s)" % [lvl_num, gap, max_reach_x, x0, str(f["name"])])
		max_reach_x = maxf(max_reach_x, x1)

	if lvl_num >= 6 and lvl_num <= 20 and lvl.has_node("Enemies"):
		var en_cnt: int = lvl.get_node("Enemies").get_child_count()
		_assert(en_cnt >= 6 and en_cnt <= 10, "L%02d enemy count must be 6..10 (got %d)" % [lvl_num, en_cnt])
	if lvl_num == 19:
		_assert(lvl.has_node("Interactables/VaultLanePortalFG") and lvl.has_node("Interactables/VaultLanePortalBG"), "L19 missing LanePortal access to Layer 2 Khopesh Guardian")
	if lvl_num == 13:
		_assert(lvl.has_node("Geometry/SmelterTurret/TurretPromptBeacon"), "L13 missing visible TurretPromptBeacon")
		_assert(lvl.has_node("Geometry/SmelterTurret/TurretControlLabel"), "L13 missing TurretControlLabel")
		_assert(lvl.has_node("Geometry/TurretGateCable"), "L13 missing TurretGateCable")
		_assert(lvl.has_node("Geometry/KilnGate/GateIndicator"), "L13 missing KilnGate GateIndicator")
	if lvl_num in [12, 14, 17, 20]:
		var found_ind: bool = lvl.find_child("GateIndicator", true, false) != null
		_assert(found_ind, "L%02d missing diegetic GateIndicator lock pips" % lvl_num)
	# Verify no rear-lane melee enemy (Mummy / Shield / Smuggler) sits stranded without a LanePortal.
	if lvl.has_node("Enemies"):
		var has_portals: bool = lvl.find_children("*", "LanePortal", true, false).size() >= 2
		for en: Node in lvl.get_node("Enemies").get_children():
			if (en is MummyEnemy or en is IronWingShield or en is SmugglerMelee) and absf((en as Node3D).global_position.z + 4.0) < 0.6:
				_assert(has_portals, "L%02d rear-lane melee enemy %s has no LanePortal access" % [lvl_num, en.name])

	lvl.queue_free()
	await get_tree().process_frame


func _run() -> void:
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	var tc: TuningConfig = load("res://resources/tuning_config.tres") as TuningConfig
	_assert(tc != null, "tuning_config.tres missing")
	if tc != null:
		var hs_ratio: float = float(tc.pistol_damage_headshot) / float(maxi(1, tc.pistol_damage_body))
		_assert(absf(hs_ratio - 1.3) <= 0.05, "Pistol headshot multiplier must be 1.3x (got %.2f)" % hs_ratio)
		_assert(tc.pistol_mag_size == 8 and is_equal_approx(tc.pistol_fire_interval, 0.38), "Pistol mag/cadence mismatch")

	# Verify Shield & Mummy full-HP parry finishers deal chunk damage, never 1-shot!
	var sh: IronWingShield = (load("res://scenes/enemies/ironwing_shield.tscn") as PackedScene).instantiate() as IronWingShield
	get_tree().root.add_child(sh)
	await get_tree().process_frame
	sh._state = &"stagger"
	sh.posture = sh.max_posture
	_assert(sh.execute_finisher() and not sh.is_dead and sh.hp > 0, "Full-HP Shield finisher must deal chunk damage")
	sh.queue_free()

	var mum: MummyEnemy = (load("res://scenes/enemies/mummy_enemy.tscn") as PackedScene).instantiate() as MummyEnemy
	mum.variant = &"khopesh_guardian"
	get_tree().root.add_child(mum)
	await get_tree().process_frame
	mum._state = &"stagger"
	mum.posture = mum.max_posture
	_assert(mum.execute_finisher() and not mum.is_dead and mum.hp > 0, "Full-HP Khopesh Guardian finisher must deal chunk damage")
	mum.queue_free()
	await get_tree().process_frame

	for lvl_num: int in range(1, 21):
		await _check_level(lvl_num)
	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if _failures.is_empty():
		print("PASS PASSABILITY L1-L20")
		get_tree().quit(0)
	else:
		print("FAIL PASSABILITY COUNT=%d" % _failures.size())
		get_tree().quit(1)
