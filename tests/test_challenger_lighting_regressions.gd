extends Node3D

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	for spec: Array in [
		["res://scenes/levels/s1_l20_oath_stone.tscn", [0.0, 2.0]],
		["res://scenes/levels/test_room.tscn", [0.0, 15.0, 30.0]],
	]:
		var ps: PackedScene = load(spec[0]) as PackedScene
		var lvl: Node = ps.instantiate()
		get_tree().root.add_child(lvl)
		for _i: int in 2:
			await get_tree().physics_frame
		var p: Node3D = lvl.get("player") as Node3D
		if p == null:
			p = lvl.find_child("Jashu", true, false) as Node3D
		p.set_physics_process(false)
		for x_pos: float in spec[1]:
			p.global_position = Vector3(x_pos, 0.5, 0.0)
			for _f: int in 8:
				await get_tree().physics_frame
			var omnis: Array[OmniLight3D] = []
			_collect(lvl, omnis)
			var vis_cnt: int = 0
			var min_d: float = 999999.0
			var min_r: float = 0.0
			for ol: OmniLight3D in omnis:
				if ol.visible and ol.is_visible_in_tree() and ol.light_energy > 0.01:
					vis_cnt += 1
					var d: float = absf(ol.global_position.x - x_pos)
					if d < min_d:
						min_d = d
						min_r = ol.omni_range
			if vis_cnt < 1 or vis_cnt > 4 or min_d > min_r:
				failures.append("%s at x=%.1f vis_cnt=%d min_d=%.2f > omni_range=%.2f" % [str(spec[0]).get_file(), x_pos, vis_cnt, min_d, min_r])
		lvl.queue_free()
		await get_tree().process_frame

	if failures.is_empty():
		print("PASS: test_challenger_lighting_regressions")
		get_tree().quit(0)
	else:
		for f: String in failures:
			printerr("FAIL: ", f)
		get_tree().quit(1)

func _collect(n: Node, out: Array[OmniLight3D]) -> void:
	if n is OmniLight3D:
		out.append(n as OmniLight3D)
	for ch: Node in n.get_children():
		_collect(ch, out)
