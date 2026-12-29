extends Node
## Real gl_compatibility GPU capture + profiling runner across Season 1 reboot L01-L16.
## Writes 4 indexed runtime screenshots per level (64 total) plus mobile 19.5:9 HUD checks
## and real Performance/memory/load-time metrics under AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/.
## NEVER opens or references data/levels/s1_l02.json.

const OUT_DIR: String = "res://AI_BRIDGE/VISUAL_REVIEW/aaa_matrix"
const SCENES: Dictionary = {
	1: "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn",
	2: "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn",
	3: "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn",
	4: "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn",
	5: "res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn",
	6: "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn",
	7: "res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn",
	8: "res://scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn",
	9: "res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn",
	10: "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn",
	11: "res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn",
	12: "res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn",
	13: "res://scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn",
	14: "res://scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn",
	15: "res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn",
	16: "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn",
}


func _ready() -> void:
	call_deferred("_run")


func _parse_range() -> Vector2i:
	var lo: int = 1
	var hi: int = 16
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--from="):
			lo = clampi(int(a.substr(7)), 1, 16)
		elif a.begins_with("--to="):
			hi = clampi(int(a.substr(5)), 1, 16)
	return Vector2i(lo, hi)


func _wait_frames(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _settle_camera(p: JashuPlayer) -> void:
	if p == null:
		return
	for _i: int in 24:
		p._update_camera(0.08)


func _count_visible_omni_lights(root: Node) -> int:
	var c: int = 0
	for n: Node in root.find_children("*", "OmniLight3D", true, false):
		var ol: OmniLight3D = n as OmniLight3D
		if ol != null and ol.is_visible_in_tree() and ol.light_energy > 0.01:
			c += 1
	return c


func _save_shot(filename: String) -> bool:
	await _wait_frames(8)
	var img: Image = get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		push_error("Capture failed: empty viewport image for " + filename)
		return false
	var abs_path: String = ProjectSettings.globalize_path(OUT_DIR.path_join(filename))
	var err: Error = img.save_png(abs_path)
	if err != OK:
		push_error("Capture save_png error %d for %s" % [err, abs_path])
		return false
	return true


func _find_first_node(root: Node, cls_name: String) -> Node3D:
	for n: Node in root.find_children("*", cls_name, true, false):
		if n is Node3D:
			return n as Node3D
	return null


func _pick_encounter_x(lvl: Node, fallback_x: float) -> float:
	var boss_obj: Variant = lvl.get("_boss_node")
	if boss_obj != null and boss_obj is Node3D and is_instance_valid(boss_obj as Node3D):
		return (boss_obj as Node3D).global_position.x - 5.5
	var en_root: Node = lvl.get("enemies_root") as Node
	if en_root != null and en_root.get_child_count() > 0:
		var best_x: float = fallback_x
		for ch: Node in en_root.get_children():
			if ch is Node3D:
				best_x = (ch as Node3D).global_position.x - 3.5
				break
		return best_x
	return fallback_x


func _run() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var rng: Vector2i = _parse_range()

	var save_backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["unlocked_levels"] = range(1, 17)
	SaveManager.current_data["expedition_coins"] = 300

	var metrics_path: String = ProjectSettings.globalize_path(OUT_DIR.path_join("capture_metrics.json"))
	var all_metrics: Dictionary = {}
	if FileAccess.file_exists(metrics_path):
		var ef: FileAccess = FileAccess.open(metrics_path, FileAccess.READ)
		if ef != null:
			var parsed: Variant = JSON.parse_string(ef.get_as_text())
			ef.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				all_metrics = parsed as Dictionary

	if not all_metrics.has("levels"):
		all_metrics["levels"] = {}
	all_metrics["renderer"] = RenderingServer.get_current_rendering_method()
	all_metrics["gpu_name"] = RenderingServer.get_video_adapter_name()
	all_metrics["gpu_vendor"] = RenderingServer.get_video_adapter_vendor()
	all_metrics["godot_version"] = Engine.get_version_info()["string"]

	for num: int in range(rng.x, rng.y + 1):
		var scene_path: String = str(SCENES[num])
		CheckpointManager.clear_runtime_cache()
		var t0_ms: int = Time.get_ticks_msec()
		var packed: PackedScene = load(scene_path) as PackedScene
		if packed == null:
			push_error("Failed to load scene: " + scene_path)
			continue
		var lvl: Node = packed.instantiate()
		get_tree().root.add_child(lvl)
		await _wait_frames(8)
		if lvl.has_method(&"skip_opening_comic"):
			lvl.call(&"skip_opening_comic")
		elif lvl.has_method(&"skip_active_comic"):
			lvl.call(&"skip_active_comic")
		await _wait_frames(6)
		var load_ms: int = Time.get_ticks_msec() - t0_ms

		var p: JashuPlayer = lvl.get("player") as JashuPlayer
		var hud: HudMain = lvl.get("hud") as HudMain
		if p == null:
			lvl.queue_free()
			await _wait_frames(3)
			continue

		# 1. Establishing shot
		p.global_position = Vector3(p.global_position.x + 2.5, maxf(p.global_position.y, 0.35), 0.0)
		p.facing = 1
		_settle_camera(p)
		var f1: String = "l%02d_01_establish.png" % num
		await _save_shot(f1)
		var lights_1: int = _count_visible_omni_lights(lvl)
		var draws_1: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

		# 2. Traversal mechanic shot (attach to first ClimbableLedge if available, else Chain, else mid-jump)
		var lg: ClimbableLedge = _find_first_node(lvl, "ClimbableLedge") as ClimbableLedge
		var ch_n: ChainTraversal = _find_first_node(lvl, "ChainTraversal") as ChainTraversal
		var trav_kind: String = "jump"
		if lg != null:
			p.attach_to_ledge(lg, lg.global_position.x)
			trav_kind = "ledge_hang"
		elif ch_n != null:
			p.global_position = Vector3(ch_n.global_position.x, ch_n.global_position.y - 2.0, 0.0)
			p.velocity = Vector3(0.0, 3.0, 0.0)
			trav_kind = "chain_reach"
		else:
			p.global_position = Vector3(p.global_position.x + 12.0, 2.2, 0.0)
			p._set_state(&"jump")
		_settle_camera(p)
		var f2: String = "l%02d_02_traversal.png" % num
		await _save_shot(f2)
		if p._is_ledge_hanging:
			p._drop_from_ledge()

		# 3. Encounter / puzzle / boss / set-piece shot
		var exit_x_val: float = float(lvl.get("exit_x")) if "exit_x" in lvl else 220.0
		if num == 1:
			exit_x_val = 282.0
		elif num == 2:
			exit_x_val = 253.0
		var enc_x: float = _pick_encounter_x(lvl, exit_x_val * 0.55)
		p.active_lane = 0
		p.global_position = Vector3(clampf(enc_x, 8.0, exit_x_val - 4.0), 0.35, 0.0)
		p.velocity = Vector3.ZERO
		p.facing = 1
		_settle_camera(p)
		var f3: String = "l%02d_03_encounter.png" % num
		await _save_shot(f3)
		var lights_3: int = _count_visible_omni_lights(lvl)

		# 4. Exit / story / landmark shot
		var ex_pos_x: float = maxf(10.0, exit_x_val - 6.5)
		p.global_position = Vector3(ex_pos_x, 0.45, 0.0)
		p.velocity = Vector3.ZERO
		p.facing = 1
		_settle_camera(p)
		var f4: String = "l%02d_04_exit.png" % num
		await _save_shot(f4)
		var lights_4: int = _count_visible_omni_lights(lvl)

		# Mobile 19.5:9 safe-area + F4 touch HUD shots on L01 and L10.
		var mobile_file: String = ""
		if (num == 1 or num == 10 or num == 16) and hud != null:
			var orig_sz: Vector2i = DisplayServer.window_get_size()
			var prev_forced: bool = GameManager.touch_hud_forced
			DisplayServer.window_set_size(Vector2i(1170, 540))
			if not GameManager.touch_hud_forced:
				GameManager.toggle_touch_hud_override()
			hud._refresh_touch_visibility()
			hud._apply_safe_area_margins()
			_settle_camera(p)
			mobile_file = "l%02d_mobile_19_5_9.png" % num
			await _save_shot(mobile_file)
			if GameManager.touch_hud_forced != prev_forced:
				GameManager.toggle_touch_hud_override()
			hud._refresh_touch_visibility()
			DisplayServer.window_set_size(orig_sz)
			await _wait_frames(3)

		var lvl_key: String = "L%02d" % num
		(all_metrics["levels"] as Dictionary)[lvl_key] = {
			"scene": scene_path,
			"load_ms": load_ms,
			"max_active_omni_lights": maxi(lights_1, maxi(lights_3, lights_4)),
			"draw_calls_establish": draws_1,
			"fps_sample": snappedf(Performance.get_monitor(Performance.TIME_FPS), 0.1),
			"static_mem_mb": snappedf(float(OS.get_static_memory_usage()) / 1048576.0, 0.1),
			"static_peak_mb": snappedf(float(OS.get_static_memory_peak_usage()) / 1048576.0, 0.1),
			"traversal_shot_kind": trav_kind,
			"shots": [f1, f2, f3, f4],
			"mobile_shot": mobile_file,
		}
		print("CAPTURED %s load=%dms lights<=%d draws=%d mem=%.1fMB peak=%.1fMB" % [
			lvl_key, load_ms, maxi(lights_1, maxi(lights_3, lights_4)), draws_1,
			float(OS.get_static_memory_usage()) / 1048576.0,
			float(OS.get_static_memory_peak_usage()) / 1048576.0,
		])
		lvl.queue_free()
		await _wait_frames(4)

	var wf: FileAccess = FileAccess.open(metrics_path, FileAccess.WRITE)
	if wf != null:
		wf.store_string(JSON.stringify(all_metrics, "  ") + "\n")
		wf.close()
	SaveManager.current_data = save_backup
	print("CAPTURE_BATCH_DONE %d..%d" % [rng.x, rng.y])
	get_tree().quit(0)
