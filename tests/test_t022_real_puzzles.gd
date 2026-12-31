extends Node
## Focused regression suite for ChatGPT's T-022 blocker review:
## - Zero one-press puzzle auto-solve bypass
## - Wrong symbol rejects & resets; incomplete sequence stays locked; exact sequence solves once & persists
## - L05 physical Weight Shift counterweight (power gate + slab drop + bridge lift)
## - L08 reversed Spell 30B (forward fails & shakes; backwards unlocks MuralSealGate)
## - L15 collectible Tariq keycard gate + shrine glyph lock

var _failures: Array[String] = []
var _passed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var tree: SceneTree = get_tree()
	var backup_data: Dictionary = SaveManager.current_data.duplicate(true)
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_bak: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_bak = bf.get_as_text()
			bf.close()

	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["expedition_coins"] = 200
	CheckpointManager.clear_runtime_cache()

	# 1. L05 — Power requirement + real counterweight slab/bridge + no one-press bypass
	GameManager.set_active_power(&"stone_recall")
	var l05: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[5])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l05)
	await tree.physics_frame
	l05.skip_active_comic()
	var cw_gate: StaticBody3D = l05._gates["CounterweightGate"] as StaticBody3D
	var cw_slab: Node3D = l05._puzzle_counterweights["l05_counterweight_puzzle"]["slab"] as Node3D
	var cw_bridge: Node3D = l05._puzzle_counterweights["l05_counterweight_puzzle"]["bridge"] as Node3D
	var slab_y0: float = cw_slab.position.y
	var bridge_y0: float = cw_bridge.position.y
	var kit5: PuzzleComponentKit = l05._puzzles["l05_counterweight_puzzle"] as PuzzleComponentKit
	_assert(cw_gate.collision_layer != 0 and not kit5.is_solved, "L05 CounterweightGate must start locked")

	l05.player.global_position = Vector3(91.0, 0.2, 0.0)
	l05._refresh_contextual_prompt()
	l05.trigger_active_interaction()
	_assert(not l05.is_puzzle_overlay_open() and not kit5.is_solved, "L05 counterweight must refuse wrong active power (stone_recall)")

	GameManager.set_active_power(&"weight_shift")
	l05.trigger_active_interaction()
	_assert(l05.is_puzzle_overlay_open() and not kit5.is_solved, "L05 pressing E must open real GlyphPuzzleOverlay, NOT auto-solve")
	var ov5: GlyphPuzzleOverlay = l05.get_active_puzzle_overlay()
	_assert(not ov5.submit_symbol("weight"), "L05 wrong first symbol must reject")
	_assert(kit5.entered_steps.is_empty() and cw_gate.collision_layer != 0, "L05 wrong symbol must reset and keep gate locked")
	_assert(ov5.submit_symbol("sun") and ov5.submit_symbol("scale"), "L05 first 2 correct symbols must advance")
	_assert(not kit5.is_solved and cw_gate.collision_layer != 0, "L05 incomplete 2/3 sequence must stay locked")
	_assert(ov5.submit_symbol("weight") and kit5.is_solved, "L05 final correct symbol must solve puzzle")
	_assert(SaveManager.get_coins() == 240, "L05 puzzle must grant +40 coins exactly once (got %d)" % SaveManager.get_coins())
	await tree.create_timer(0.8).timeout
	_assert(cw_gate.collision_layer == 0, "L05 CounterweightGate must open when solved")
	_assert(cw_slab.position.y < slab_y0 - 1.5, "L05 CounterweightSlab must physically drop down (%.2f -> %.2f)" % [slab_y0, cw_slab.position.y])
	_assert(cw_bridge.position.y > bridge_y0 + 1.0, "L05 CounterweightBridge must physically rise up (%.2f -> %.2f)" % [bridge_y0, cw_bridge.position.y])
	var coins_before_reload: int = SaveManager.get_coins()
	l05.queue_free()
	await tree.process_frame

	# Reload L05 to prove persistence of solved state + counterweight positions.
	var l05b: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[5])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l05b)
	await tree.physics_frame
	l05b.skip_active_comic()
	_assert((l05b._puzzles["l05_counterweight_puzzle"] as PuzzleComponentKit).is_solved, "L05 solved state must persist on reload")
	_assert((l05b._puzzle_counterweights["l05_counterweight_puzzle"]["bridge"] as Node3D).position.y > bridge_y0 + 1.0, "L05 bridge must restore raised position on reload")
	_assert(SaveManager.get_coins() == coins_before_reload, "L05 reload must not duplicate reward coins (before=%d after=%d)" % [coins_before_reload, SaveManager.get_coins()])
	l05b.queue_free()
	await tree.process_frame

	# 2. L08 — Reversed Spell 30B (forward order MUST fail & reset; reversed unlocks MuralSealGate)
	var l08: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[8])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l08)
	await tree.physics_frame
	l08.skip_active_comic()
	var g8: StaticBody3D = l08._gates["MuralSealGate"] as StaticBody3D
	var kit8: PuzzleComponentKit = l08._puzzles["l08_reversed_puzzle"] as PuzzleComponentKit
	_assert(g8.collision_layer != 0, "L08 MuralSealGate must start locked")
	l08.player.global_position = Vector3(116.0, 0.2, 0.0)
	l08._refresh_contextual_prompt()
	l08.trigger_active_interaction()
	_assert(l08.is_puzzle_overlay_open() and not kit8.is_solved, "L08 must open GlyphPuzzleOverlay without auto-solve")
	var ov8: GlyphPuzzleOverlay = l08.get_active_puzzle_overlay()
	_assert(not ov8.submit_symbol("bird") and kit8.entered_steps.is_empty(), "L08 forward Spell 30B input ('bird') must reject and reset")
	_assert(ov8.submit_symbol("seal") and ov8.submit_symbol("crown") and ov8.submit_symbol("bird"), "L08 reversed Spell 30B must solve step-by-step")
	_assert(kit8.is_solved and g8.collision_layer == 0, "L08 MuralSealGate must open after reversed solution")
	l08.queue_free()
	await tree.process_frame

	# 3. L15 — Keycard gate before shrine lock + real symbol input
	var l15: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[15])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l15)
	await tree.physics_frame
	l15.skip_active_comic()
	var g15: StaticBody3D = l15._gates["ShrineVaultGate"] as StaticBody3D
	var kit15: PuzzleComponentKit = l15._puzzles["l15_shrine_lock"] as PuzzleComponentKit
	_assert(g15.collision_layer != 0 and not l15.has_key_item("l15_tariq_keycard"), "L15 keycard & gate must start locked")
	l15.player.global_position = Vector3(109.5, 0.2, 0.0)
	l15._refresh_contextual_prompt()
	l15.trigger_active_interaction()
	_assert(not l15.is_puzzle_overlay_open() and not kit15.is_solved, "L15 shrine lock must refuse access without Tariq's keycard")
	l15.player.global_position = Vector3(96.0, 0.2, 0.0)
	l15._refresh_contextual_prompt()
	l15.trigger_active_interaction()
	_assert(l15.has_key_item("l15_tariq_keycard"), "L15 must allow collecting Tariq's keycard")
	l15.player.global_position = Vector3(109.5, 0.2, 0.0)
	l15._refresh_contextual_prompt()
	l15.trigger_active_interaction()
	var ov15: GlyphPuzzleOverlay = l15.get_active_puzzle_overlay()
	_assert(ov15 != null and not ov15.submit_symbol("seal"), "L15 wrong symbol must reject")
	_assert(ov15.submit_symbol("keycard") and ov15.submit_symbol("scarab") and ov15.submit_symbol("seal"), "L15 correct sequence must solve shrine lock")
	_assert(kit15.is_solved and g15.collision_layer == 0, "L15 ShrineVaultGate must unlock after keycard + glyph sequence")
	l15.queue_free()
	await tree.process_frame

	# Restore real user save.
	CheckpointManager.clear_runtime_cache()
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_bak)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = backup_data
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if _failures.is_empty():
		print("ALL T-022 REAL PUZZLE TESTS PASSED (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for m: String in _failures:
			print("  - " + m)
		tree.quit(1)
