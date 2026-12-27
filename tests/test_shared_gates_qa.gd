extends Node

const LEVELS: Array[Dictionary] = [
	{"num": 3, "scene": "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn"},
	{"num": 4, "scene": "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn"},
	{"num": 5, "scene": "res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn"},
	{"num": 6, "scene": "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn"},
	{"num": 7, "scene": "res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn"},
	{"num": 8, "scene": "res://scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn"},
	{"num": 9, "scene": "res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn"},
	{"num": 10, "scene": "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn"},
	{"num": 11, "scene": "res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn"},
	{"num": 12, "scene": "res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn"},
	{"num": 13, "scene": "res://scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn"},
	{"num": 14, "scene": "res://scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn"},
	{"num": 15, "scene": "res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn"},
	{"num": 16, "scene": "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn"},
]

var _checks: int = 0
var _fails: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _assert(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails.append(msg)
		push_error("FAIL: " + msg)


func _run() -> void:
	var total_gates: int = 0
	var iron_gates: int = 0
	var tomb_gates: int = 0
	var raised_gates: int = 0
	var lowered_gates: int = 0

	for entry: Dictionary in LEVELS:
		var num: int = int(entry["num"])
		var scene_path: String = str(entry["scene"])
		GameManager.clear_level_run_state()
		var lvl := (load(scene_path) as PackedScene).instantiate() as Node3D
		get_tree().root.add_child(lvl)
		await _wait(4)
		if lvl.has_method("skip_active_comic"):
			lvl.call("skip_active_comic")
		var gates_dict: Dictionary = lvl.get("_gates")
		var open_offsets: Dictionary = lvl.get("_gate_open_offsets")
		var level_data: Dictionary = lvl.get("level_data")
		var gate_defs: Array = level_data.get("gates", [])

		for gd_raw: Variant in gate_defs:
			var gd: Dictionary = gd_raw as Dictionary
			var gid: String = str(gd.get("id", "gate"))
			var style: String = str(gd.get("style", "iron"))
			var body: StaticBody3D = gates_dict.get(gid, null) as StaticBody3D
			_assert(body != null, "L%02d %s missing StaticBody3D" % [num, gid])
			if body == null:
				continue
			total_gates += 1
			var gx: float = body.global_position.x
			var floor_y: float = float(lvl.call("_floor_top_y_under_x", gx))
			if floor_y > 0.15:
				raised_gates += 1
			elif floor_y < -0.15:
				lowered_gates += 1

			# 1. Verify collision box dimensions & ground alignment
			var col_shape: CollisionShape3D = null
			var sp: Sprite3D = null
			for c: Node in body.get_children():
				if c is CollisionShape3D:
					col_shape = c as CollisionShape3D
				elif c is Sprite3D:
					sp = c as Sprite3D
			_assert(col_shape != null and col_shape.shape is BoxShape3D, "L%02d %s missing BoxShape3D" % [num, gid])
			_assert(sp != null and sp.texture != null, "L%02d %s missing Sprite3D texture" % [num, gid])
			if col_shape == null or sp == null or sp.texture == null:
				continue

			var bsz: Vector3 = (col_shape.shape as BoxShape3D).size
			var col_bot_y: float = body.global_position.y + col_shape.position.y - bsz.y * 0.5
			var sp_h: float = float(sp.texture.get_height()) * sp.pixel_size * absf(sp.scale.y)
			var sp_bot_y: float = body.global_position.y + sp.position.y - sp_h * 0.5
			var col_diff: float = absf(col_bot_y - floor_y)
			var sp_diff: float = absf(sp_bot_y - floor_y)

			# 2. Verify sill & jamb nodes anchored to floor_y
			var sill: Node3D = lvl.find_child(gid + "_Sill", true, false) as Node3D
			var jamb: Node3D = lvl.find_child(gid + "_JambBack", true, false) as Node3D
			_assert(sill != null, "L%02d %s missing _Sill" % [num, gid])
			_assert(jamb != null, "L%02d %s missing _JambBack" % [num, gid])
			var sill_top_y: float = (sill.global_position.y + 0.025) if sill != null else -999.0
			var sill_diff: float = absf(sill_top_y - (floor_y + 0.05))

			# 3. Verify rotation & texture matching style
			var expected_rot: float = -80.0 if style == "tomb" else -74.0
			var rot_ok: bool = absf(sp.rotation_degrees.y - expected_rot) <= 0.5
			if style == "tomb":
				tomb_gates += 1
			else:
				iron_gates += 1

			# Log detailed metrics for every gate
			print("GATE L%02d %-20s style=%-4s floor=%5.2f colBot=%5.2f(d=%.2f) spBot=%5.2f(d=%.2f) sillTop=%5.2f rotY=%5.1f" % [
				num, gid, style, floor_y, col_bot_y, col_bot_y - floor_y, sp_bot_y, sp_bot_y - floor_y, sill_top_y, sp.rotation_degrees.y
			])

			_assert(col_diff <= 0.12, "L%02d %s colBot %.2f vs floor %.2f (diff %.2f)" % [num, gid, col_bot_y, floor_y, col_diff])
			_assert(sp_diff <= 0.06, "L%02d %s spBot %.2f vs floor %.2f (diff %.2f)" % [num, gid, sp_bot_y, floor_y, sp_diff])
			_assert(sill_diff <= 0.05, "L%02d %s sillTop %.2f vs floor+0.05 %.2f" % [num, gid, sill_top_y, floor_y + 0.05])
			_assert(rot_ok, "L%02d %s rotY %.1f expected %.1f" % [num, gid, sp.rotation_degrees.y, expected_rot])

			# 4. Verify opening animation moves sprite & collision together + player clears height
			var start_y: float = body.global_position.y
			var start_sp_world_y: float = sp.global_position.y
			var off_y: float = float(open_offsets.get(gid, 4.6))
			lvl.call("open_gate", gid)
			_assert(body.collision_layer == 0, "L%02d %s collision_layer did not clear on open_gate" % [num, gid])
			await get_tree().create_timer(0.85).timeout
			var end_y: float = body.global_position.y
			var end_sp_world_y: float = sp.global_position.y
			var moved_body: float = end_y - start_y
			var moved_sp: float = end_sp_world_y - start_sp_world_y
			var open_sp_bot_y: float = end_sp_world_y - sp_h * 0.5
			var clearance: float = open_sp_bot_y - floor_y
			_assert(absf(moved_body - off_y) <= 0.15, "L%02d %s body moved %.2f expected %.2f" % [num, gid, moved_body, off_y])
			_assert(absf(moved_sp - moved_body) <= 0.05, "L%02d %s sprite drifted from body (%.2f vs %.2f)" % [num, gid, moved_sp, moved_body])
			_assert(clearance >= 2.2, "L%02d %s open clearance %.2f < 2.2 m" % [num, gid, clearance])

		lvl.queue_free()
		await _wait(3)

	print("SUMMARY: total=%d iron=%d tomb=%d raised=%d lowered=%d checks=%d fails=%d" % [
		total_gates, iron_gates, tomb_gates, raised_gates, lowered_gates, _checks, _fails.size()
	])
	if _fails.is_empty():
		print("PASS: test_shared_gates_qa (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("FAIL: test_shared_gates_qa (%d fails)" % _fails.size())
		for f: String in _fails:
			print("  - ", f)
		get_tree().quit(1)
