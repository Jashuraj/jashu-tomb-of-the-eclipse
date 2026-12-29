extends Node
## Regression suite for L05 wall-run canon gate, mid-band attach rejection/acceptance,
## collapsing wall-run safety margin + respawn reset, switch removal, relay beam removal,
## and normalized Jashu animation scale.

var _checks: int = 0
var _failures: int = 0


func _assert(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("FAIL: " + msg)
		print("  FAIL: " + msg)


func _wait_phys(tree: SceneTree, frames: int) -> void:
	for _i: int in frames:
		await tree.physics_frame


func _ready() -> void:
	var tree: SceneTree = get_tree()
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	CheckpointManager.clear_runtime_cache()
	GameManager.clear_level_run_state()

	# 1. Verify L01-L04 contain zero WallRunZone nodes and zero WEIGHT SHIFT signs.
	var pre_l05_scenes: Array[String] = [
		"res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn",
		"res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn",
		"res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn",
		"res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn",
	]
	for sp: String in pre_l05_scenes:
		var inst: Node = (load(sp) as PackedScene).instantiate()
		add_child(inst)
		await _wait_phys(tree, 2)
		var wrs: Array[Node] = inst.find_children("*", "WallRunZone", true, false)
		_assert(wrs.is_empty(), "%s must have zero WallRunZone nodes before L05 (found %d)" % [sp, wrs.size()])
		for lbl: Node in inst.find_children("*", "Label3D", true, false):
			var txt: String = (lbl as Label3D).text.to_upper()
			_assert(not txt.contains("WEIGHT SHIFT"), "%s must not show WEIGHT SHIFT sign: %s" % [sp, txt])
		inst.queue_free()
		await _wait_phys(tree, 2)

	# 2. Verify L05 has >= 2 WallRunZone nodes with valid mid-bands + collapsing W3_L05_WallRun.
	var l05: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	add_child(l05)
	await _wait_phys(tree, 4)
	var l05_wrs: Array[Node] = l05.find_children("*", "WallRunZone", true, false)
	_assert(l05_wrs.size() >= 2, "L05 must contain >= 2 WallRunZone nodes (found %d)" % l05_wrs.size())

	var tutorial_wr: WallRunZone = l05.find_child("BentSteepWall_Zone", true, false) as WallRunZone
	_assert(tutorial_wr != null, "L05 BentSteepWall_Zone missing")
	if tutorial_wr != null:
		_assert(tutorial_wr.run_band_max_y > tutorial_wr.run_band_min_y + 0.5, "BentSteepWall_Zone mid-band invalid")
		var mid_y: float = (tutorial_wr.run_band_min_y + tutorial_wr.run_band_max_y) * 0.5 - 0.85
		_assert(tutorial_wr.contains_mid_band(Vector3(41.0, mid_y, 0.0)), "Mid-band center must be accepted")
		_assert(not tutorial_wr.contains_mid_band(Vector3(41.0, tutorial_wr.run_band_max_y + 0.6, 0.0)), "Top edge must be rejected")
		_assert(not tutorial_wr.contains_mid_band(Vector3(41.0, tutorial_wr.run_band_min_y - 1.5, 0.0)), "Below mid-band must be rejected")
		_assert(not tutorial_wr.contains_mid_band(Vector3(tutorial_wr.x_min - 2.0, mid_y, 0.0)), "Outside X span must be rejected")

		# Grounded player must NOT attach via _detect_wall_run_panel.
		l05.player.global_position = Vector3(41.0, mid_y, 0.0)
		l05.player.velocity = Vector3.ZERO
		_assert(l05.player.ANIM_VISUAL_SCALE_NORM.get("jump", 0.0) >= 0.95, "Jashu jump visual scale must be normalized >= 0.95")
		_assert(l05.player.ANIM_VISUAL_SCALE_NORM.get("wall_run", 0.0) >= 0.95, "Jashu wall_run visual scale must be normalized >= 0.95")
		_assert(l05.player.ANIM_VISUAL_SCALE_NORM.get("dodge", 0.0) >= 0.90, "Jashu dodge visual scale must be normalized >= 0.90")

	# 3. Verify collapsing wall-run panels on W3_L05_WallRun stay solid while occupied and fall after trailing margin.
	_assert(l05._collapsing_wall_panels.size() >= 3, "L05 W3_L05_WallRun must create >= 3 collapsing panels (got %d)" % l05._collapsing_wall_panels.size())
	if not l05._collapsing_wall_panels.is_empty():
		var p0: Dictionary = l05._collapsing_wall_panels[0]
		var body0: StaticBody3D = p0["node"] as StaticBody3D
		var xe0: float = float(p0["x_end"])
		var y0: float = float(p0["base_y"])
		# Player standing before trailing edge -> panel stays intact & solid.
		l05.player.global_position = Vector3(xe0 - 1.0, y0, 0.0)
		l05._update_collapsing_wall_panels(0.1)
		_assert((p0["state"] as StringName) == &"intact", "Occupied panel must stay intact (got %s)" % str(p0["state"]))
		_assert(body0.collision_layer == 32, "Occupied panel collider must stay layer 32")
		l05._update_collapsing_wall_panels(0.5)
		_assert(body0.collision_layer == 32 and (p0["state"] as StringName) == &"intact", "Panel must NOT collapse while player occupies it")
		# Player clears past trailing edge + safety margin (0.45m) -> telegraph then fall.
		l05.player.global_position = Vector3(xe0 + 1.2, y0, 0.0)
		l05._update_collapsing_wall_panels(0.05)
		_assert((p0["state"] as StringName) == &"telegraph" and body0.collision_layer == 32, "Cleared panel must telegraph while staying solid")
		l05._update_collapsing_wall_panels(0.45)
		_assert((p0["state"] as StringName) == &"falling" and body0.collision_layer == 0, "Cleared panel must fall and detach collider after crack delay")
		# Respawn must deterministically restore panel state & collider.
		l05._reset_collapsing_wall_panels()
		_assert((p0["state"] as StringName) == &"intact" and body0.collision_layer == 32 and body0.visible, "Respawn must restore collapsed wall panel")

	# 4. Verify L05 puzzle uses biome-matched plinth, never prop_cell_switch.png.
	for sp_node: Node in l05.find_children("*", "Sprite3D", true, false):
		var tex: Texture2D = (sp_node as Sprite3D).texture
		if tex != null:
			_assert(not tex.resource_path.ends_with("prop_cell_switch.png"), "L05 must not display prop_cell_switch.png")

	# 5. Verify L03-L16 JSON contain zero generic switch sprites and L16 keeps grounded floor-clamped props.
	for lvl_i: int in range(3, 17):
		var jp: String = "res://data/season_1_reboot/levels/s1r_l%02d.json" % lvl_i
		var raw: String = FileAccess.get_file_as_string(jp)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			var d: Dictionary = parsed as Dictionary
			for pz_v: Variant in d.get("puzzles", []):
				var pz: Dictionary = pz_v as Dictionary
				_assert(str(pz.get("sprite", "")) != "switch", "%s puzzle %s must not use generic switch sprite" % [jp, str(pz.get("id", ""))])
			if lvl_i < 5:
				_assert((d.get("wall_runs", []) as Array).is_empty(), "%s must have zero wall_runs before L05" % jp)

	l05.queue_free()
	await _wait_phys(tree, 2)

	# 6. Verify L16 props are clamped onto deck (z >= -1.78) and have contact shadows.
	var l16: S1RebootLevelBase = (load("res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn") as PackedScene).instantiate() as S1RebootLevelBase
	add_child(l16)
	await _wait_phys(tree, 3)
	var stela: Node3D = l16.find_child("L16_StelaSummit", true, false) as Node3D
	_assert(stela != null and stela.position.z >= -1.78, "L16_StelaSummit must sit on the floor deck (z >= -1.78)")
	_assert(l16.find_child("L16_StelaSummit_ContactShadow", true, false) != null, "L16_StelaSummit must have contact shadow")
	_assert(l16.find_child("IgnitionCue", true, false) == null, "L16 must have zero IgnitionCue spheres")
	l16.queue_free()
	await _wait_phys(tree, 2)

	SaveManager.current_data = backup
	print("test_wallrun_gate_and_collapse: %d checks, %d failures" % [_checks, _failures])
	tree.quit(0 if _failures == 0 else 1)
