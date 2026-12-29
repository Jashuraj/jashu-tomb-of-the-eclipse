extends Node
## Steady-state gl_compatibility FPS & memory soak benchmark (zero PNG write stalls).
## Measures 180 continuous rendered frames per representative level (L01, L06, L10, L16).

const OUT_PATH: String = "res://AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/fps_soak.json"
const LEVELS: Array[Dictionary] = [
	{"num": 1, "scene": "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"},
	{"num": 6, "scene": "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn"},
	{"num": 10, "scene": "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn"},
	{"num": 16, "scene": "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn"},
]
const WARMUP_FRAMES: int = 30
const SAMPLE_FRAMES: int = 180


func _ready() -> void:
	call_deferred("_run")


func _wait_frames(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _count_visible_omni_lights(root: Node) -> int:
	var c: int = 0
	for n: Node in root.find_children("*", "OmniLight3D", true, false):
		var ol: OmniLight3D = n as OmniLight3D
		if ol != null and ol.is_visible_in_tree() and ol.light_energy > 0.01:
			c += 1
	return c


func _run() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await _wait_frames(4)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _wait_frames(6)
	var save_backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["unlocked_levels"] = range(1, 17)

	var report: Dictionary = {
		"godot_version": Engine.get_version_info()["string"],
		"renderer": RenderingServer.get_current_rendering_method(),
		"gpu_name": RenderingServer.get_video_adapter_name(),
		"window_size": "%dx%d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y],
		"sample_frames": SAMPLE_FRAMES,
		"levels": {},
	}
	for entry: Dictionary in LEVELS:
		var num: int = int(entry["num"])
		var sp: String = str(entry["scene"])
		CheckpointManager.clear_runtime_cache()
		var t0_ms: int = Time.get_ticks_msec()
		var packed: PackedScene = load(sp) as PackedScene
		var lvl: Node = packed.instantiate()
		get_tree().root.add_child(lvl)
		await _wait_frames(8)
		if lvl.has_method(&"skip_opening_comic"):
			lvl.call(&"skip_opening_comic")
		elif lvl.has_method(&"skip_active_comic"):
			lvl.call(&"skip_active_comic")
		await _wait_frames(WARMUP_FRAMES)
		var load_ms: int = Time.get_ticks_msec() - t0_ms

		var p: JashuPlayer = lvl.get("player") as JashuPlayer
		if p != null:
			p.global_position = Vector3(p.global_position.x + 2.5, 0.06, 0.0)
			p.velocity = Vector3.ZERO
		await _wait_frames(8)

		var frame_ms: Array[float] = []
		frame_ms.resize(SAMPLE_FRAMES)
		var max_lights: int = 0
		var max_draws: int = 0
		var t_prev: int = Time.get_ticks_usec()
		for i: int in SAMPLE_FRAMES:
			await get_tree().process_frame
			var t_now: int = Time.get_ticks_usec()
			frame_ms[i] = float(t_now - t_prev) / 1000.0
			t_prev = t_now
			if i % 30 == 0:
				max_lights = maxi(max_lights, _count_visible_omni_lights(lvl))
				max_draws = maxi(max_draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))

		var sum_ms: float = 0.0
		for v: float in frame_ms:
			sum_ms += v
		var avg_ms: float = sum_ms / float(SAMPLE_FRAMES)
		frame_ms.sort()
		var p50_ms: float = frame_ms[int(SAMPLE_FRAMES * 0.50)]
		var p95_ms: float = frame_ms[mini(SAMPLE_FRAMES - 1, int(SAMPLE_FRAMES * 0.95))]
		var max_ms: float = frame_ms[SAMPLE_FRAMES - 1]
		var avg_fps: float = 1000.0 / maxf(avg_ms, 0.01)
		var static_mb: float = float(OS.get_static_memory_usage()) / 1048576.0
		var peak_mb: float = float(OS.get_static_memory_peak_usage()) / 1048576.0
		var cpu_proc_ms: float = float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0
		var cpu_phys_ms: float = float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
		var video_mb: float = float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0
		var we_n: WorldEnvironment = lvl.get_node_or_null("WorldEnvironment") as WorldEnvironment
		var sun_n: DirectionalLight3D = lvl.get_node_or_null("SunLight") as DirectionalLight3D
		var key: String = "L%02d" % num
		(report["levels"] as Dictionary)[key] = {
			"load_ms": load_ms,
			"avg_fps": snappedf(avg_fps, 0.1),
			"avg_frame_ms": snappedf(avg_ms, 0.02),
			"p50_frame_ms": snappedf(p50_ms, 0.02),
			"p95_frame_ms": snappedf(p95_ms, 0.02),
			"max_frame_ms": snappedf(max_ms, 0.02),
			"cpu_process_ms": snappedf(cpu_proc_ms, 0.02),
			"cpu_physics_ms": snappedf(cpu_phys_ms, 0.02),
			"video_mem_mb": snappedf(video_mb, 0.1),
			"preset": SaveManager.get_effective_graphics_preset(),
			"glow_enabled": (we_n != null and we_n.environment != null and we_n.environment.glow_enabled),
			"shadow_enabled": (sun_n != null and sun_n.shadow_enabled),
			"vsync_mode": int(DisplayServer.window_get_vsync_mode()),
			"scaling_3d": snappedf(get_viewport().scaling_3d_scale, 0.01),
			"max_active_omni_lights": max_lights,
			"max_draw_calls": max_draws,
			"static_mem_mb": snappedf(static_mb, 0.1),
			"static_peak_mb": snappedf(peak_mb, 0.1),
		}
		print("SOAK %s avg_fps=%.1f avg=%.2fms p95=%.2fms proc=%.2fms phys=%.2fms vram=%.1fMB glow=%s shd=%s lights<=%d draws<=%d mem=%.1fMB peak=%.1fMB" % [
			key, avg_fps, avg_ms, p95_ms, cpu_proc_ms, cpu_phys_ms, video_mb,
			str((we_n != null and we_n.environment != null and we_n.environment.glow_enabled)),
			str((sun_n != null and sun_n.shadow_enabled)),
			max_lights, max_draws, static_mb, peak_mb
		])
		lvl.queue_free()
		await _wait_frames(8)

	var abs_out: String = ProjectSettings.globalize_path(OUT_PATH)
	var wf: FileAccess = FileAccess.open(abs_out, FileAccess.WRITE)
	if wf != null:
		wf.store_string(JSON.stringify(report, "  ") + "\n")
		wf.close()
	SaveManager.current_data = save_backup
	print("FPS_SOAK_DONE")
	get_tree().quit(0)
