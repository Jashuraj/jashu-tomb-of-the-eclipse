extends Node
## Real OpenGL 3.3 capture of D06 L10 ArenaPylon_1 powered vs offline beside l10_power_lever.

const OUT_DIR: String = "res://AI_BRIDGE/VISUAL_REVIEW/aaa_matrix"


func _ready() -> void:
	call_deferred("_run")


func _wait_frames(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _save(name: String) -> void:
	await _wait_frames(10)
	var img: Image = get_viewport().get_texture().get_image()
	var abs_p: String = ProjectSettings.globalize_path(OUT_DIR.path_join(name))
	var err: Error = img.save_png(abs_p)
	print("CAPTURE %s err=%d size=%dx%d" % [name, err, img.get_width(), img.get_height()])


func _run() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await _wait_frames(4)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _wait_frames(4)
	CheckpointManager.clear_runtime_cache()
	GameManager.clear_level_run_state()
	var lvl: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	get_tree().root.add_child(lvl)
	await _wait_frames(10)
	if lvl._comic_active:
		lvl.skip_active_comic()
	await _wait_frames(8)

	# Move Jashu grounded beside l10_power_lever (x=20.5) & ArenaPylon_1 (x=22.8).
	lvl.player.global_position = Vector3(20.5, 0.08, 0.0)
	lvl.player.velocity = Vector3.ZERO
	lvl.player.facing = 1
	lvl._refresh_contextual_prompt()
	for _i: int in 24:
		lvl.player._update_camera(0.08)
	await _save("l10_pylon_powered.png")

	# Pull lever via real interaction handler to disable ArenaPylon_1.
	lvl.trigger_active_interaction()
	lvl._refresh_contextual_prompt()
	await _save("l10_pylon_offline.png")

	CheckpointManager.clear_runtime_cache()
	GameManager.clear_level_run_state()
	lvl.queue_free()
	await _wait_frames(2)
	get_tree().quit(0)
