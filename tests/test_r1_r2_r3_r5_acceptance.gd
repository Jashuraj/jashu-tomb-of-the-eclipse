extends Node
## Black-box acceptance suite covering R1 (L04 chain reachability/swing/transfer),
## R2 (Season 1 gl_compatibility 4-light cap, 10 Hz culling, unlit-gap & signal-leak checks),
## R3 (Egyptian loading ring PNG, TransitionManager bottom-left SafeArea & web shell),
## and R5 (project invariants). Strictly skips protected legacy s1_l02 via D08Guard.

const D08Guard := preload("res://tests/_d08_guard.gd")

const EXPECTED_JASHU_SHEET_SHA256: String = "484ff2044f2fce88ded1730ff223b2bdb1577fcc99ae50146b8fd25f6dacc7d3"
const LOADING_RING_PATH: String = "res://assets/sprites/ui/loading/egyptian_loading_ring.png"
const WEB_SHELL_PATH: String = "res://web/custom_shell.html"
const MAX_OMNI_CAP: int = 4

var _failures: Array[String] = []
var _checks: int = 0


func _ready() -> void:
	call_deferred("_run_all")


func _assert(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures.append(msg)
		push_error("ACCEPTANCE FAILED: " + msg)


func _wait_physics(frames: int) -> void:
	for _i: int in frames:
		await get_tree().physics_frame


func _wait_process(frames: int) -> void:
	for _i: int in frames:
		await get_tree().process_frame


func _collect_active_omni_lights(root: Node) -> Array[OmniLight3D]:
	var active: Array[OmniLight3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is OmniLight3D:
			var ol: OmniLight3D = n as OmniLight3D
			if ol.visible and ol.is_visible_in_tree() and ol.light_energy > 0.01:
				active.append(ol)
	return active


func _collect_all_omni_lights(root: Node) -> Array[OmniLight3D]:
	var all_lights: Array[OmniLight3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is OmniLight3D:
			var ol: OmniLight3D = n as OmniLight3D
			if ol.light_energy > 0.01:
				all_lights.append(ol)
	return all_lights


func _release_test_inputs() -> void:
	for act: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump", &"interact"]:
		if Input.is_action_pressed(act):
			Input.action_release(act)


func _test_r1_level4_chain_and_physics() -> void:
	print("[R1] Checking TuningConfig jump physics & L04 chain traversal...")
	var tc: TuningConfig = load("res://resources/tuning_config.tres") as TuningConfig
	_assert(tc != null, "R1: tuning_config.tres missing")
	if tc != null:
		_assert(is_equal_approx(tc.jump_height, 1.68), "R1: TuningConfig.jump_height altered (%.3f != 1.68)" % tc.jump_height)
		_assert(is_equal_approx(tc.gravity, 27.5), "R1: TuningConfig.gravity altered (%.3f != 27.5)" % tc.gravity)
		_assert(is_equal_approx(tc.release_gravity_scale, 3.2), "R1: TuningConfig.release_gravity_scale altered")
		_assert(is_equal_approx(tc.apex_gravity_scale, 0.65), "R1: TuningConfig.apex_gravity_scale altered")
		_assert(is_equal_approx(tc.coyote_time, 0.11), "R1: TuningConfig.coyote_time altered")
		_assert(is_equal_approx(tc.jump_buffer, 0.12), "R1: TuningConfig.jump_buffer altered")

	var l04_path: String = "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn"
	_assert(D08Guard.assert_safe_path(l04_path), "R1: unsafe path")
	GameManager.clear_level_run_state()
	var lvl: Node3D = (load(l04_path) as PackedScene).instantiate() as Node3D
	get_tree().root.add_child(lvl)
	await _wait_physics(4)
	if lvl.has_method(&"skip_active_comic"):
		lvl.call(&"skip_active_comic")
	await _wait_physics(3)

	var p: JashuPlayer = lvl.get_node_or_null("Jashu") as JashuPlayer
	_assert(p != null, "R1: L04 missing Jashu player")
	var rigging_chain: ChainTraversal = lvl.find_child("Rigging_SideChain", true, false) as ChainTraversal
	var ballast_chain: ChainTraversal = lvl.find_child("Ballast_ExitChain", true, false) as ChainTraversal
	var ballast_ledge: ClimbableLedge = lvl.find_child("Ballast_CraneLedge", true, false) as ClimbableLedge
	_assert(rigging_chain != null, "R1: L04 missing Rigging_SideChain")
	_assert(ballast_chain != null, "R1: L04 missing Ballast_ExitChain")
	_assert(ballast_ledge != null, "R1: L04 missing Ballast_CraneLedge")

	if p != null and rigging_chain != null:
		# Place player on CraneRigging_Takeoff (x=48..50, top_y=0.0) and jump right toward Rigging_SideChain
		p.velocity = Vector3.ZERO
		p.facing = 1
		p.global_position = Vector3(49.2, 0.05, 0.0)
		await _wait_physics(5)
		_assert(p.is_on_floor(), "R1: Jashu not grounded on CraneRigging_Takeoff")

		var reached_chain: bool = false
		Input.action_press(&"move_right")
		p.request_jump()
		for _f: int in 45:
			await get_tree().physics_frame
			if rigging_chain.is_player_in_reach(p):
				reached_chain = true
				break
		Input.action_release(&"move_right")
		p.release_jump()
		_assert(reached_chain, "R1: Rigging_SideChain unreachable by jump from CraneRigging_Takeoff (final pos=%s)" % str(p.global_position))

		# Grab Rigging_SideChain, swing right, and launch to CraneRigging_Lane (x >= 57.0)
		p.velocity = Vector3(6.5, 0.0, 0.0)
		p.facing = 1
		p.global_position = rigging_chain.global_position + Vector3(0.0, -rigging_chain.length_m * 0.65, 0.0)
		rigging_chain.grab_player(p)
		p.register_chain(rigging_chain)
		p._active_chain = rigging_chain
		Input.action_press(&"move_right")
		await _wait_physics(24)
		Input.action_press(&"jump")
		await _wait_physics(2)
		Input.action_release(&"jump")
		var landed_lane: bool = false
		for _f: int in 90:
			await get_tree().physics_frame
			if p.is_on_floor() and p.global_position.x >= 56.8 and p.global_position.y >= -0.3:
				landed_lane = true
				break
		Input.action_release(&"move_right")
		_assert(landed_lane, "R1: Swing launch from Rigging_SideChain failed to land on CraneRigging_Lane (pos=%s)" % str(p.global_position))

	if p != null and ballast_chain != null and ballast_ledge != null:
		# Verify Ballast_ExitChain reachability from WinchRise_Plank / Ballast_Crawlspace edge (x=185.0)
		p.clear_active_chain(rigging_chain, 0.0)
		p._chain_regrab_cooldown = 0.0
		p.velocity = Vector3.ZERO
		p.facing = 1
		p.global_position = Vector3(185.2, 0.65, 0.0)
		await _wait_physics(4)
		var reached_ballast_chain: bool = false
		Input.action_press(&"move_right")
		p.request_jump()
		for _f: int in 40:
			await get_tree().physics_frame
			if ballast_chain.is_player_in_reach(p):
				reached_ballast_chain = true
				break
		Input.action_release(&"move_right")
		p.release_jump()
		_assert(reached_ballast_chain, "R1: Ballast_ExitChain unreachable from WinchRise_Plank/Ballast approach (pos=%s)" % str(p.global_position))

		# Grab Ballast_ExitChain and transfer/jump to Ballast_CraneLedge -> Winch_Gallery without headroom pinch
		p.velocity = Vector3.ZERO
		p.facing = 1
		p.global_position = ballast_chain.global_position + Vector3(0.0, -ballast_chain.length_m * 0.6, 0.0)
		ballast_chain.grab_player(p)
		p.register_chain(ballast_chain)
		p._active_chain = ballast_chain
		await _wait_physics(3)
		Input.action_press(&"move_right")
		Input.action_press(&"jump")
		await _wait_physics(2)
		Input.action_release(&"jump")
		var on_crane_or_winch: bool = false
		for _f: int in 90:
			await get_tree().physics_frame
			if p.is_hanging_on_ledge() or (p.is_on_floor() and p.global_position.x >= 184.5 and p.global_position.y >= 1.0):
				on_crane_or_winch = true
				break
		# If hanging on Ballast_CraneLedge, wait past _ledge_grab_timer settle then mantle up
		if p.is_hanging_on_ledge():
			await _wait_physics(16)
			Input.action_press(&"jump")
			await _wait_physics(2)
			Input.action_release(&"jump")
			await _wait_physics(32)
		# Now walk right onto Winch_Gallery (x >= 190.0, top_y = 1.2)
		for _f: int in 90:
			await get_tree().physics_frame
			if p.global_position.x >= 190.5 and p.is_on_floor() and p.global_position.y >= 1.0:
				break
		Input.action_release(&"move_right")
		_assert(on_crane_or_winch, "R1: Failed to reach Ballast_CraneLedge/Winch_Gallery from Ballast_ExitChain")
		_assert(p.global_position.x >= 190.0 and p.global_position.y >= 1.0, "R1: Headroom pinch or blockage between Ballast_CraneLedge and Winch_Gallery (pos=%s)" % str(p.global_position))

	_release_test_inputs()
	lvl.queue_free()
	await _wait_process(2)


func _test_r2_lighting_and_signals() -> void:
	print("[R2] Checking gl_compatibility 4-light cap, 10 Hz culling, gaps, and settings_changed cleanup across Season 1...")
	var targets: Array[Dictionary] = []
	var r_keys: Array = GameManager.REBOOT_LEVEL_SCENES.keys()
	r_keys.sort()
	for k: Variant in r_keys:
		targets.append({"tag": "s1r_l%02d" % int(k), "path": str(GameManager.REBOOT_LEVEL_SCENES[k])})
	var l_keys: Array = GameManager.LEVEL_SCENES.keys()
	l_keys.sort()
	for k: Variant in l_keys:
		var ln: int = int(k)
		if ln == 2:
			continue # CRITICAL: strictly skip legacy s1_l02_cairo_museum.tscn / s1_l02.json
		targets.append({"tag": "s1_l%02d" % ln, "path": str(GameManager.LEVEL_SCENES[k])})

	for entry: Dictionary in targets:
		var tag: String = str(entry["tag"])
		var path: String = str(entry["path"])
		_assert(D08Guard.assert_safe_path(path), "R2: D08Guard blocked %s" % path)
		if not D08Guard.is_path_safe(path) or not ResourceLoader.exists(path):
			_assert(false, "R2: Missing level scene %s (%s)" % [tag, path])
			continue

		var pre_conns: int = SaveManager.settings_changed.get_connections().size()
		GameManager.clear_level_run_state()
		var lvl: Node3D = (load(path) as PackedScene).instantiate() as Node3D
		get_tree().root.add_child(lvl)
		await _wait_physics(3)
		if lvl.has_method(&"skip_active_comic"):
			lvl.call(&"skip_active_comic")
		elif lvl.has_method(&"skip_opening_comic"):
			lvl.call(&"skip_opening_comic")
		# Wait > 0.10 s (8 physics frames at 60 Hz = 0.133 s) for 10 Hz light culling tick
		await _wait_physics(10)

		var envs: Array[Node] = lvl.find_children("*", "WorldEnvironment", true, false)
		var dir_lights: Array[Node] = lvl.find_children("*", "DirectionalLight3D", true, false)
		var has_ambient: bool = false
		for e_node: Node in envs:
			var we: WorldEnvironment = e_node as WorldEnvironment
			if we != null and we.environment != null and we.environment.ambient_light_energy > 0.1:
				has_ambient = true
				break
		var has_dir: bool = false
		for d_node: Node in dir_lights:
			var dl: DirectionalLight3D = d_node as DirectionalLight3D
			if dl != null and dl.visible and dl.light_energy > 0.1:
				has_dir = true
				break
		_assert(has_ambient or has_dir, "R2 [%s]: Missing base ambient/directional illumination (pitch-black risk)" % tag)

		var all_omni: Array[OmniLight3D] = _collect_all_omni_lights(lvl)
		var active_omni: Array[OmniLight3D] = _collect_active_omni_lights(lvl)
		_assert(active_omni.size() <= MAX_OMNI_CAP, "R2 [%s]: Active OmniLight3D count %d exceeds cap %d" % [tag, active_omni.size(), MAX_OMNI_CAP])
		if all_omni.size() > 0:
			_assert(active_omni.size() >= 1, "R2 [%s]: Zero active OmniLight3D despite %d lights present" % [tag, all_omni.size()])

		# Sweep player along safe X positions without triggering chasms/exits and verify 10 Hz culling + cap <= 4
		var p: JashuPlayer = lvl.find_child("Jashu", true, false) as JashuPlayer
		var zone_lights: Array = []
		var raw_zl: Variant = lvl.get("_zone_lights")
		if raw_zl is Array:
			for zl: Variant in raw_zl as Array:
				if zl is OmniLight3D and is_instance_valid(zl):
					zone_lights.append(zl)
		if zone_lights.is_empty():
			zone_lights = all_omni
		if p != null and not zone_lights.is_empty():
			p.set_physics_process(false)
			p.collision_layer = 0
			p.collision_mask = 0
			var min_x: float = (zone_lights[0] as OmniLight3D).global_position.x
			var max_x: float = min_x
			for ol_v: Variant in zone_lights:
				var ol: OmniLight3D = ol_v as OmniLight3D
				min_x = minf(min_x, ol.global_position.x)
				max_x = maxf(max_x, ol.global_position.x)
			var safe_hi: float = max_x
			if "exit_x" in lvl:
				safe_hi = minf(safe_hi, float(lvl.get("exit_x")) - 12.0)
			safe_hi = maxf(min_x, safe_hi)
			for sample_x: float in [min_x, (min_x + safe_hi) * 0.5, safe_hi]:
				p.global_position = Vector3(sample_x, 1.5, 0.0)
				await _wait_physics(10)
				var swept_active: Array[OmniLight3D] = _collect_active_omni_lights(lvl)
				_assert(swept_active.size() <= MAX_OMNI_CAP, "R2 [%s]: At X=%.1f active OmniLight3D=%d > %d" % [tag, sample_x, swept_active.size(), MAX_OMNI_CAP])
				var nearest: OmniLight3D = zone_lights[0] as OmniLight3D
				var best_d: float = absf(nearest.global_position.x - sample_x)
				for ol_v: Variant in zone_lights:
					var ol: OmniLight3D = ol_v as OmniLight3D
					var d: float = absf(ol.global_position.x - sample_x)
					if d < best_d:
						best_d = d
						nearest = ol
				_assert(nearest.visible and nearest.is_visible_in_tree(), "R2 [%s]: Nearest zone OmniLight3D culled off at X=%.1f (dist=%.1f)" % [tag, sample_x, best_d])

		lvl.queue_free()
		await _wait_process(3)
		var post_conns: int = SaveManager.settings_changed.get_connections().size()
		_assert(post_conns == pre_conns, "R2 [%s]: Leaked SaveManager.settings_changed connection (%d -> %d)" % [tag, pre_conns, post_conns])

	# Emitting settings_changed after all levels exited must succeed cleanly with zero errors
	SaveManager.settings_changed.emit(SaveManager.get_settings())
	await _wait_process(1)


func _test_r3_loading_circle_and_shell() -> void:
	print("[R3] Checking Egyptian loading ring asset, TransitionManager SafeArea placement, and web shell...")
	_assert(ResourceLoader.exists(LOADING_RING_PATH), "R3: Missing %s" % LOADING_RING_PATH)
	var abs_png: String = ProjectSettings.globalize_path(LOADING_RING_PATH)
	var img: Image = Image.load_from_file(abs_png)
	_assert(img != null, "R3: Failed to decode %s" % LOADING_RING_PATH)
	if img != null:
		_assert(img.get_width() == img.get_height() and img.get_width() >= 64, "R3: Loading ring must be square >=64px (got %dx%d)" % [img.get_width(), img.get_height()])
		_assert(img.get_format() == Image.FORMAT_RGBA8 or img.detect_alpha() != Image.ALPHA_NONE, "R3: Loading ring must have RGBA alpha channel (fmt=%d)" % img.get_format())
		var has_transparent: bool = false
		var has_opaque: bool = false
		for y: int in range(0, img.get_height(), 4):
			for x: int in range(0, img.get_width(), 4):
				var a: float = img.get_pixel(x, y).a
				if a < 0.08:
					has_transparent = true
				elif a > 0.80:
					has_opaque = true
		_assert(has_transparent and has_opaque, "R3: Loading ring PNG lacks valid transparent cutout + opaque ring artwork")

	var tm: Node = get_node_or_null("/root/TransitionManager")
	_assert(tm != null, "R3: TransitionManager autoload missing")
	if tm != null:
		var screen_root: Control = tm.get_node_or_null("TransitionCanvas/RealisticLoadingScreen") as Control
		_assert(screen_root != null, "R3: TransitionManager missing TransitionCanvas/RealisticLoadingScreen")
		if screen_root != null:
			# Locate ring texture node(s) using LOADING_RING_PATH or ring name
			var ring_nodes: Array[Control] = []
			var stack: Array[Node] = [screen_root]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				for ch: Node in n.get_children():
					stack.append(ch)
				if n is TextureRect:
					var tr: TextureRect = n as TextureRect
					if tr.texture != null and tr.texture.resource_path == LOADING_RING_PATH:
						ring_nodes.append(tr)
				elif n is Control and (n.name == "EclipseRing" or n.name.contains("LoadingRing")):
					if not ring_nodes.has(n):
						ring_nodes.append(n as Control)
			_assert(ring_nodes.size() == 1, "R3: Expected ONLY ONE loading ring node in TransitionManager, got %d" % ring_nodes.size())
			if ring_nodes.size() == 1:
				var ring: Control = ring_nodes[0]
				_assert(ring.mouse_filter == Control.MOUSE_FILTER_IGNORE, "R3: Loading ring mouse_filter must be MOUSE_FILTER_IGNORE")
				tm.call(&"pulse_fade_in", 0.5)
				await _wait_process(3)
				var vp_size: Vector2 = get_viewport().get_visible_rect().size
				var rect: Rect2 = ring.get_global_rect()
				_assert(rect.position.x < vp_size.x * 0.35 and rect.position.y > vp_size.y * 0.55, "R3: Loading ring must be bottom-left (rect=%s, vp=%s)" % [str(rect), str(vp_size)])
				var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
				if safe_rect.size.x > 0 and safe_rect.size.y > 0:
					_assert(rect.position.x >= float(safe_rect.position.x) - 1.0 and rect.end.y <= float(safe_rect.end.y) + 1.0, "R3: Loading ring outside DisplayServer SafeArea")
				var expected_pivot: Vector2 = ring.size * 0.5
				_assert(ring.pivot_offset.distance_to(expected_pivot) <= 2.0, "R3: Loading ring pivot_offset %s != center %s" % [str(ring.pivot_offset), str(expected_pivot)])
				var rot0: float = ring.rotation
				await _wait_process(8)
				var rot1: float = ring.rotation
				_assert(not is_equal_approx(rot0, rot1), "R3: Loading ring did not rotate across active frames (rot0=%.3f rot1=%.3f)" % [rot0, rot1])

	_assert(FileAccess.file_exists(WEB_SHELL_PATH), "R3: Missing %s" % WEB_SHELL_PATH)
	if FileAccess.file_exists(WEB_SHELL_PATH):
		var html: String = FileAccess.get_file_as_string(WEB_SHELL_PATH)
		_assert(html.contains("#egypt-loader-ring"), "R3: web/custom_shell.html missing #egypt-loader-ring")
		_assert(html.contains("data:image/png;base64,"), "R3: web/custom_shell.html missing embedded base64 PNG")
		_assert(html.contains(".loader-dock"), "R3: web/custom_shell.html missing .loader-dock")
		# Check bottom-left CSS positioning for #egypt-loader-ring and ensure it does not sit at left:50% overlapping .loader-dock
		var ring_css_idx: int = html.find("#egypt-loader-ring")
		var ring_snippet: String = html.substr(ring_css_idx, mini(600, html.length() - ring_css_idx))
		_assert(ring_snippet.contains("bottom:") and ring_snippet.contains("left:"), "R3: #egypt-loader-ring CSS must anchor bottom-left")
		_assert(not ring_snippet.contains("left: 50%") and not ring_snippet.contains("left:50%"), "R3: #egypt-loader-ring must not overlap centered .loader-dock")


func _check_orphan_uids(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var nm: String = dir.get_next()
	while not nm.is_empty():
		var full: String = dir_path.path_join(nm)
		if dir.current_is_dir():
			if not nm.begins_with("."):
				_check_orphan_uids(full)
		elif nm.ends_with(".uid"):
			var base_path: String = full.substr(0, full.length() - 4)
			_assert(FileAccess.file_exists(base_path), "R5: Orphan .uid without source file: %s" % full)
		nm = dir.get_next()
	dir.list_dir_end()


func _test_r5_invariants() -> void:
	print("[R5] Checking project invariants...")
	var sha: String = FileAccess.get_sha256("res://assets/sprites/player/jashu_sheet.png")
	_assert(sha == EXPECTED_JASHU_SHEET_SHA256, "R5: jashu_sheet.png SHA-256 mismatch (got %s)" % sha)

	var gen_abs: String = ProjectSettings.globalize_path("res://assets/audio/generated_s1")
	_assert(not DirAccess.dir_exists_absolute(gen_abs), "R5: assets/audio/generated_s1/ must stay absent")

	# ActionArc touch controls preserved without virtual joystick
	var hud_node: HudMain = (load("res://ui/hud_main.tscn") as PackedScene).instantiate() as HudMain
	get_tree().root.add_child(hud_node)
	await _wait_process(2)
	_assert(hud_node.has_node("SafeAreaHUD"), "R5: HudMain missing SafeAreaHUD")
	_assert(hud_node.has_node("SafeAreaHUD/RootVBox/BottomArea/TouchControls/DirectionPadAnchor/DirectionPad"), "R5: HudMain missing DirectionPad")
	var arc: Control = hud_node.get_node_or_null("SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc") as Control
	_assert(arc != null and arc.get_child_count() >= 5, "R5: HudMain missing ActionArc buttons")
	_assert(hud_node.find_child("*Joystick*", true, false) == null and hud_node.find_child("*Analog*", true, false) == null, "R5: Virtual joystick forbidden")
	hud_node.queue_free()
	await _wait_process(2)

	# D01-D16 / Mummy Reveal Lock across s1r_l03..s1r_l16 JSONs
	for n: int in range(3, 17):
		var jp: String = "res://data/season_1_reboot/levels/s1r_l%02d.json" % n
		_assert(D08Guard.assert_safe_path(jp), "R5: D08Guard check")
		_assert(FileAccess.file_exists(jp), "R5: Missing %s" % jp)
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
		_assert(parsed is Dictionary, "R5: Invalid JSON in %s" % jp)
		if parsed is Dictionary:
			var d: Dictionary = parsed as Dictionary
			var locks: Dictionary = d.get("meta", {}).get("canon_locks", {})
			var enemies: Array = d.get("enemies", [])
			var has_mummy_enemy: bool = false
			for en_v: Variant in enemies:
				if en_v is Dictionary:
					var tp: String = str((en_v as Dictionary).get("type", ""))
					if tp in ["linen_husk", "tomb_crawler", "khopesh_guardian"]:
						has_mummy_enemy = true
			if n < 14:
				_assert(not bool(locks.get("mummies_allowed", true)), "R5 [L%02d]: mummies_allowed must be false before L14" % n)
				_assert(not bool(locks.get("mummies_present", true)), "R5 [L%02d]: mummies_present must be false before L14" % n)
				_assert(not has_mummy_enemy, "R5 [L%02d]: Physical mummy enemy forbidden before L14" % n)
			else:
				_assert(bool(locks.get("mummies_allowed", false)), "R5 [L%02d]: mummies_allowed must be true on L14+" % n)

	for folder: String in ["res://scenes", "res://ui", "res://systems", "res://autoloads", "res://tests"]:
		_check_orphan_uids(folder)


func _run_all() -> void:
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	await _test_r1_level4_chain_and_physics()
	await _test_r2_lighting_and_signals()
	await _test_r3_loading_circle_and_shell()
	await _test_r5_invariants()

	SaveManager.current_data = backup
	GameManager.clear_level_run_state()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	await _wait_process(2)

	if _failures.is_empty():
		print("PASS ACCEPTANCE R1/R2/R3/R5 CHECKS=%d" % _checks)
		get_tree().quit(0)
	else:
		print("FAIL ACCEPTANCE R1/R2/R3/R5 FAILURES=%d CHECKS=%d" % [_failures.size(), _checks])
		get_tree().quit(1)
