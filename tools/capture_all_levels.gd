extends Node
## Automated screenshot generator capturing Start, Door/Gate, Mid, and Exit views
## for every Season 1 level (L01-L20) into raw_art/_level_screenshots/.

const OUT_DIR: String = "res://raw_art/_level_screenshots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	SaveManager.update_settings({"hud_style": "noir", "touch_mode": "off"})
	# Reparent self safely to root? No — disable exit/kill Area3Ds instead so we never leave the tree.
	for lvl_num: int in range(1, 21):
		await _capture_level(lvl_num)
	SaveManager.update_settings({"hud_style": "noir", "touch_mode": "auto"})
	print("CAPTURE_ALL_DONE")
	get_tree().quit(0)


func _disable_triggers(lvl: Node) -> void:
	var stack: Array[Node] = [lvl]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is Area3D:
			var a: Area3D = n as Area3D
			var nm: String = a.name.to_lower()
			if nm.contains("exit") or nm.contains("van") or nm.contains("kill") or nm.contains("hazard") or nm.contains("trap") or nm.contains("zodiac") or nm.contains("alarm") or nm.contains("barge_end"):
				a.set_deferred("monitoring", false)
				a.set_deferred("monitorable", false)


func _find_shot_points(lvl: Node3D, start_pos: Vector3) -> Array[Dictionary]:
	var max_x: float = start_pos.x + 60.0
	var exit_x: float = -9999.0
	var gate_x: float = -9999.0
	var mid_wr_x: float = -9999.0

	var stack: Array[Node] = [lvl]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is StaticBody3D:
			var sb: StaticBody3D = n as StaticBody3D
			if sb.collision_layer == 1 and absf(sb.global_position.z) <= 1.5:
				for ch: Node in sb.get_children():
					if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
						var bs: BoxShape3D = (ch as CollisionShape3D).shape as BoxShape3D
						if bs.size.x >= 2.5 and bs.size.y <= 2.2:
							max_x = maxf(max_x, sb.global_position.x + bs.size.x * 0.5)
			var nm_low: String = sb.name.to_lower()
			if gate_x < -9000.0 and (nm_low.contains("gate") or nm_low.contains("door")):
				gate_x = sb.global_position.x
		elif n is Area3D:
			var a: Area3D = n as Area3D
			var anm: String = a.name.to_lower()
			if anm.contains("exit") or anm.contains("van") or anm.contains("zodiac") or anm.contains("barge_end"):
				if a.global_position.x > exit_x:
					exit_x = a.global_position.x
		elif n is WallRunZone and mid_wr_x < -9000.0:
			mid_wr_x = (n as Node3D).global_position.x

	if exit_x < -9000.0:
		exit_x = maxf(start_pos.x + 12.0, max_x - 5.0)
	var mid_x: float = mid_wr_x if mid_wr_x > -9000.0 else lerpf(start_pos.x, exit_x, 0.50)

	var shots: Array[Dictionary] = [{"tag": "start", "x": start_pos.x, "hide_dlg": false}]
	if gate_x > -9000.0 and absf(gate_x - start_pos.x) > 8.0 and absf(gate_x - exit_x) > 8.0:
		shots.append({"tag": "door", "x": gate_x - 2.5, "hide_dlg": true})
	if absf(mid_x - start_pos.x) > 8.0 and absf(mid_x - exit_x) > 8.0:
		if gate_x < -9000.0 or absf(mid_x - gate_x) > 10.0:
			shots.append({"tag": "mid", "x": mid_x, "hide_dlg": true})
	shots.append({"tag": "exit", "x": exit_x - 4.8, "hide_dlg": true})
	return shots


func _snap_camera(lvl: Node3D, player: JashuPlayer, tx: float) -> void:
	if player != null and is_instance_valid(player):
		player.velocity = Vector3.ZERO
		player.global_position = Vector3(tx, 0.05, 0.0)
		if "hp" in player:
			player.hp = 100
		if "invuln_timer" in player:
			player.set("invuln_timer", 5.0)
	var cam: Camera3D = lvl.find_child("Camera3D", true, false) as Camera3D
	if cam != null and is_instance_valid(cam):
		cam.global_position.x = tx + 2.2
		cam.global_position.y = 2.55
		cam.reset_physics_interpolation()


func _capture_level(lvl_num: int) -> void:
	var path: String = str(GameManager.LEVEL_SCENES.get(lvl_num, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		push_warning("Skip missing L%02d: %s" % [lvl_num, path])
		return
	var lvl: Node3D = (load(path) as PackedScene).instantiate() as Node3D
	add_child(lvl)
	_disable_triggers(lvl)
	for _f: int in 8:
		await get_tree().process_frame
	var player: JashuPlayer = lvl.get_node_or_null("Jashu") as JashuPlayer
	var start_pos: Vector3 = player.global_position if player != null else Vector3(2.0, 0.2, 0.0)
	var shots: Array[Dictionary] = _find_shot_points(lvl, start_pos)
	var dlg: CanvasLayer = lvl.find_child("DialogueOverlay", true, false) as CanvasLayer

	for s: Dictionary in shots:
		var tag: String = str(s["tag"])
		var tx: float = float(s["x"])
		if dlg != null and is_instance_valid(dlg):
			if bool(s["hide_dlg"]):
				DialogueManager.hide_line()
				dlg.visible = false
			else:
				dlg.visible = true
		for _f: int in 10:
			_snap_camera(lvl, player, tx)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		var out_file: String = "%s/L%02d_%s.png" % [OUT_DIR, lvl_num, tag]
		img.save_png(out_file)
		print("SHOT L%02d_%s x=%.1f" % [lvl_num, tag, tx])

	lvl.queue_free()
	DialogueManager.hide_line()
	for _f: int in 3:
		await get_tree().process_frame
