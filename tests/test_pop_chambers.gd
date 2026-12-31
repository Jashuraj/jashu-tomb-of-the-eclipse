extends Node
## A bot sprints through every Prince of Persia chamber in L03-L16 using real player physics,
## jumping at ledges and steps. Proves gaps, crumbling floors, terraces and timed doors are
## passable. Enemies are removed and HP is refilled, so this checks geometry and timing only.

const SCENES: Array[String] = [
	"l03_the_night_viaduct", "l04_the_auction_ship", "l05_the_bent_passage", "l06_the_sand_warden",
	"l07_the_red_dust_workbench", "l08_forty_three_degrees", "l09_the_unfinished_obelisk",
	"l10_iron_wing_down", "l11_pink_stone_echo", "l12_the_captains_decree", "l13_the_bitter_cup",
	"l14_the_first_alphabet", "l15_the_broken_seal", "l16_the_oath_stone",
]

var _failures: Array[String] = []
var _passed: int = 0


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var tree: SceneTree = get_tree()
	for scene: String in SCENES:
		CheckpointManager.clear_runtime_cache()
		var lvl: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_%s.tscn" % scene) as PackedScene).instantiate() as S1RebootLevelBase
		tree.root.add_child(lvl)
		for _i: int in 3:
			await tree.physics_frame
		lvl.skip_active_comic()
		for enemy: Node in lvl.enemies_root.get_children():
			enemy.queue_free()
		var rooms: Dictionary = {}
		for f: Dictionary in lvl.level_data.get("floors", []):
			if not f.has("pop_chamber"):
				continue
			var key: String = str(f["id"]).split("_Floor")[0]
			var r: Vector3 = rooms.get(key, Vector3(INF, -INF, 0.0))
			if float(f["x_start"]) < r.x:
				r = Vector3(float(f["x_start"]), r.y, float(f["top_y"]))
			r.y = maxf(r.y, float(f["x_end"]))
			rooms[key] = r
		if rooms.is_empty():
			_failures.append("%s has no chambers" % scene)
		for key: String in rooms:
			await _cross(lvl, key, rooms[key] as Vector3)
		lvl.queue_free()
		await tree.process_frame

	if _failures.is_empty():
		print("ALL POP CHAMBERS PASSABLE (%d rooms)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  FAIL: " + f)
		tree.quit(1)


func _cross(lvl: S1RebootLevelBase, key: String, room: Vector3) -> void:
	var p: JashuPlayer = lvl.player
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	p.global_position = Vector3(room.x + 0.8, room.z + 0.1, 0.0)
	p.velocity = Vector3.ZERO
	p.facing = 1
	for _i: int in 6:
		await get_tree().physics_frame
	Input.action_press(&"move_right")
	var held: int = 0
	var reached: bool = false
	for _frame: int in 600:
		p.hp = p.max_hp
		if p.is_on_floor():
			var pos: Vector3 = p.global_position
			var no_floor: bool = space.intersect_ray(PhysicsRayQueryParameters3D.create(
				pos + Vector3(0.55, 0.3, 0.0), pos + Vector3(0.55, -0.7, 0.0), 1)).is_empty()
			var step: bool = not space.intersect_ray(PhysicsRayQueryParameters3D.create(
				pos + Vector3(0.0, 0.45, 0.0), pos + Vector3(1.3, 0.45, 0.0), 1, [p.get_rid()])).is_empty()
			if (no_floor or step) and held <= 0:
				Input.action_press(&"jump")
				p.request_jump()
				held = 26
		held -= 1
		if held == 0:
			Input.action_release(&"jump")
			p.release_jump()
		await get_tree().physics_frame
		if p.global_position.y < room.z - 3.0:
			break
		if p.global_position.x >= room.y - 0.6 and p.is_on_floor():
			reached = true
			break
	Input.action_release(&"move_right")
	Input.action_release(&"jump")
	if reached:
		_passed += 1
	else:
		_failures.append("%s stuck at x=%.1f y=%.2f (room %.1f..%.1f)" % [key, p.global_position.x, p.global_position.y, room.x, room.y])
