extends Node
## Automated verification suite for Milestone 2, Step 1 (Stone Recall, Mind Room, Mind Lie Breaker).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _scan_dir_for_spoiler(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while not name.is_empty():
		var full: String = dir_path.path_join(name)
		if dir.current_is_dir() and not name.begins_with("."):
			_scan_dir_for_spoiler(full)
		elif name.ends_with(".gd") or name.ends_with(".tscn") or name.ends_with(".gdshader"):
			var f: FileAccess = FileAccess.open(full, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text().to_lower()
				f.close()
				_assert(not txt.contains("substitute"), "SPOILER WORD in: " + full)
		name = dir.get_next()
	dir.list_dir_end()


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	GameManager.reset_level_mind_lies()

	# 1. Spoiler scan across new folders
	for folder: String in ["res://ui", "res://scenes", "res://systems", "res://shaders"]:
		_scan_dir_for_spoiler(folder)

	# 2. Verify M2 SFX assets exist & load as AudioStreamWAV
	for sfx_id: StringName in [&"stone_recall_chime", &"mind_lie_shatter", &"mind_lie_wrong"]:
		var sp: String = str(AudioManager.SFX_PATHS.get(sfx_id, ""))
		_assert(not sp.is_empty() and ResourceLoader.exists(sp), "Missing M2 SFX: " + str(sfx_id))
		_assert(load(sp) is AudioStreamWAV, "M2 SFX not WAV: " + sp)

	# 3. Verify input bindings (Q = power_activate, X = power_cycle, E = interact)
	var has_q_power: bool = false
	for ev: InputEvent in InputMap.action_get_events(&"power_activate"):
		if ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_Q:
			has_q_power = true
	_assert(has_q_power, "power_activate must bind KEY_Q")
	var has_e_interact: bool = false
	for ev: InputEvent in InputMap.action_get_events(&"interact"):
		if ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_E:
			has_e_interact = true
	_assert(has_e_interact, "interact must bind KEY_E")

	# 4. Instantiate TestRoom and inspect sandbox echo
	var room: Node3D = (load("res://scenes/levels/test_room.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(room)
	await tree.physics_frame
	await tree.physics_frame

	var p: JashuPlayer = room.get_node("Jashu") as JashuPlayer
	var rz: StoneRecallZone = room.get_node("SmugglersDropZone") as StoneRecallZone
	_assert(rz != null, "SmugglersDropZone missing in test_room.tscn")
	_assert((rz.get_echo_data().get("steps", []) as Array).size() == 3, "Echo must have 3 timeline steps")

	# 5. Enter StoneRecallZone & trigger Stone Recall
	p.global_position = rz.global_position + Vector3(0.0, 0.2, 0.0)
	p.register_stone_recall_zone(rz)
	_assert(p._context_prompt.contains("[Q] ENTER MIND ROOM"), "Unexpected Stone Recall prompt: " + p._context_prompt)

	var luc_before: int = p.lucidity
	GameManager.set_active_power(&"stone_recall")
	var signal_state: Dictionary = {"activated": false, "wrong": false, "shattered": false}
	rz.recall_activated.connect(func(_z: StoneRecallZone) -> void: signal_state["activated"] = true)
	rz.mind_lie_broken.connect(func(_e: StringName, _c: StringName, _n: String) -> void: signal_state["shattered"] = true)

	p.trigger_power_action()
	_assert(p.lucidity == luc_before - 6, "Stone Recall must cost 6 Lucidity (got %d from %d)" % [p.lucidity, luc_before])
	_assert(p.current_state == &"stone_recall_kneel", "Must play stone_recall_kneel animation on activation")

	await tree.create_timer(0.38, true, false, true).timeout
	var overlay: MindRoomOverlay = room.get("_active_mind_room") as MindRoomOverlay
	_assert(overlay != null, "MindRoomOverlay failed to open after Stone Recall")
	_assert(bool(signal_state["activated"]), "StoneRecallZone.recall_activated did not fire")
	_assert(tree.paused, "MindRoomOverlay must pause world AI while active")
	_assert(p._in_mind_room, "Player must lock controls while inside Mind Room")

	# Check Echo Sprite3D uses ALPHA_CUT_DISCARD
	var echo_world: Node3D = overlay._echo_world_root
	_assert(echo_world != null and echo_world.get_child_count() > 0, "Echo silhouettes must spawn in 3D")
	var found_discard_echo: bool = false
	for ch: Node in echo_world.get_children():
		if ch is Sprite3D:
			_assert((ch as Sprite3D).alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Echo Sprite3D must use ALPHA_CUT_DISCARD")
			found_discard_echo = true
	_assert(found_discard_echo, "Must spawn at least one Echo Sprite3D silhouette")

	# 6. Check low-Lucidity glitch threshold (<= 25)
	var saved_luc: int = p.lucidity
	p.adjust_lucidity(-(p.lucidity - 20))
	_assert(overlay.glitch_warn.visible, "Low-Lucidity warning must appear at Lucidity <= 25")
	_assert(float(overlay._grade_mat.get_shader_parameter("glitch_amount")) > 0.4, "Shader glitch_amount must activate at Lucidity <= 25")
	p.adjust_lucidity(saved_luc - p.lucidity)
	_assert(not overlay.glitch_warn.visible, "Low-Lucidity warning must clear above 25")

	# 7. Scrub timeline steps 0 -> 1 -> 2 -> 0
	overlay.set_step(1)
	_assert(overlay._current_step == 1 and overlay.step_summary.text.contains("EVENT"), "Step 1 EVENT summary missing")
	overlay.set_step(2)
	_assert(overlay._current_step == 2 and overlay.step_summary.text.contains("AFTER"), "Step 2 AFTER summary missing")
	overlay.set_step(0)
	_assert(overlay._current_step == 0 and overlay.step_summary.text.contains("BEFORE"), "Step 0 BEFORE summary missing")

	# 8. Wrong accusation on true clue drains -10 Lucidity
	overlay.wrong_accusation.connect(func(_cid: StringName, _l: int) -> void: signal_state["wrong"] = true)
	var luc_pre_wrong: int = p.lucidity
	overlay.select_clue(&"clue_smuggler_entry")
	var wrong_res: bool = overlay.attempt_shatter_selected()
	_assert(not wrong_res, "True clue must not shatter")
	_assert(bool(signal_state["wrong"]), "wrong_accusation signal did not fire")
	_assert(p.lucidity == luc_pre_wrong - 10, "Wrong guess must drain 10 Lucidity (got %d vs %d)" % [p.lucidity, luc_pre_wrong - 10])

	# 9. Shatter real Mind Lie (+12 Lucidity, mind_lies_broken increment, secret hatch unlocked)
	var luc_pre_shatter: int = p.lucidity
	var gold_pre_shatter: int = p.gold
	overlay.set_step(1)
	overlay.select_clue(&"clue_handedness_lie")
	var right_res: bool = overlay.attempt_shatter_selected()
	_assert(right_res, "Real Mind Lie must shatter")
	_assert(bool(signal_state["shattered"]), "mind_lie_broken signal did not fire")
	_assert(rz.is_lie_broken, "StoneRecallZone must mark is_lie_broken = true")
	_assert(p.lucidity == mini(p.max_lucidity, luc_pre_shatter + 12), "Shattering lie must restore +12 Lucidity")
	_assert(p.mind_lies_broken == 1 and GameManager.current_mind_lies_broken == 1, "mind_lies_broken counter must increment to 1")
	_assert(p.gold == gold_pre_shatter + 200, "Shattering sandbox lie must unlock +200 Gold hatch reward")
	_assert(overlay.clue_tag.text.contains("EXPOSED CONTRADICTION"), "Clue panel must show EXPOSED CONTRADICTION")

	# 10. Idempotency: cannot shatter twice
	var gold_after: int = p.gold
	var luc_after: int = p.lucidity
	_assert(not overlay.attempt_shatter_selected(), "Second shatter attempt must be ignored")
	_assert(p.gold == gold_after and p.lucidity == luc_after and GameManager.current_mind_lies_broken == 1, "Duplicate shatter must not reward again")

	# 11. Clean exit restores unpaused gameplay and frees Echo world
	overlay.close()
	await tree.process_frame
	_assert(not tree.paused, "Exiting Mind Room must unpause SceneTree")
	_assert(not p._in_mind_room, "Exiting Mind Room must unlock player")
	_assert(room.get_node_or_null("MindRoomEchoWorld") == null, "EchoWorldRoot must be cleaned up on exit")

	room.queue_free()
	await tree.process_frame
	GameManager.reset_level_mind_lies()

	if _failures.is_empty():
		print("ALL M2 STEP 1 TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
