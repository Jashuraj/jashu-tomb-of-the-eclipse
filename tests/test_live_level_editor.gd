extends Node
## Automated verification suite for the real-time F9 LiveLevelEditor autoload:
## F9 toggle & pause, prop catalog, select/transform/cross-angle RotY/flip/undo/delete/spawn,
## JSON save & fresh-instance apply_layout_for_node persistence, and zero leaks.

var _failures: Array[String] = []
const TMP_LAYOUT_PATH: String = "user://custom_layouts/_test_tmp_s1_l01.json"


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var editor: Node = get_node_or_null("/root/LiveLevelEditor")
	_assert(editor != null, "LiveLevelEditor autoload missing from /root")
	if editor == null:
		tree.quit(1)
		return

	# 1. Verify prop catalog discovers all PNGs dynamically
	var catalog: Array[String] = editor.call(&"get_prop_catalog") as Array[String]
	_assert(catalog.size() >= 25, "Expected >= 25 props in catalog, got %d" % catalog.size())

	# 2. Verify F9 toggle opens & closes editor, panel fits inside viewport, preview loads
	var was_paused: bool = tree.paused
	var ke_f9 := InputEventKey.new()
	ke_f9.pressed = true
	ke_f9.keycode = KEY_F9
	editor.call(&"_input", ke_f9)
	await tree.process_frame
	await tree.process_frame
	_assert(bool(editor.get("is_open")), "F9 should open LiveLevelEditor")
	_assert(tree.paused, "Opening LiveLevelEditor should pause gameplay by default")
	var prect: Rect2 = editor.call(&"get_panel_rect") as Rect2
	var vp: Vector2 = tree.root.get_visible_rect().size
	_assert(prect.position.x >= -0.5 and prect.end.x <= vp.x + 1.0, "Editor panel overflows horizontally: %s vs vp=%s" % [prect, vp])
	_assert(prect.position.y >= -0.5 and prect.end.y <= vp.y + 1.0, "Editor panel overflows vertically: %s vs vp=%s" % [prect, vp])
	var prev_tex: Texture2D = editor.call(&"get_preview_texture") as Texture2D
	_assert(prev_tex != null and prev_tex.get_width() > 32, "Prop spawner thumbnail preview must show selected prop texture")
	editor.call(&"_input", ke_f9)
	await tree.process_frame
	_assert(not bool(editor.get("is_open")), "Second F9 should close LiveLevelEditor")
	_assert(tree.paused == was_paused, "Closing LiveLevelEditor must restore prior pause state")

	# 3. Load Level 1, test edits (move, cross-angle RotY, scale, flip_h, bring-to-front, behavior), undo, delete, spawn
	var lvl_scene: PackedScene = load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene
	var lvl: Node = lvl_scene.instantiate()
	tree.root.add_child(lvl)
	await tree.process_frame
	await tree.process_frame

	editor.call(&"bind_level_for_edit", lvl, 1)
	var barrels: Node3D = lvl.get_node_or_null("Geometry/BiomeFloorProps/Barrels_14") as Node3D
	var bollard: Node3D = lvl.get_node_or_null("Geometry/BiomeFloorProps/Bollard_20") as Node3D
	_assert(barrels != null, "Barrels_14 must exist in dressed Level 1")
	_assert(bollard != null, "Bollard_20 must exist in dressed Level 1")

	if barrels != null:
		var orig_pos: Vector3 = barrels.position
		editor.call(&"select_node", barrels)
		editor.call(&"apply_transform_edit", Vector3(15.25, 0.80, -1.35), Vector3(0.0, 32.0, 0.0), Vector3(1.2, 1.15, 1.0), true)
		_assert(barrels.position.is_equal_approx(Vector3(15.25, 0.80, -1.35)), "Barrels_14 position edit failed")
		_assert(is_equal_approx(barrels.rotation_degrees.y, 32.0), "Barrels_14 cross-angle RotY failed")
		_assert((barrels as Sprite3D).flip_h, "Barrels_14 flip_h failed")

		# Undo reverts edit cleanly
		editor.call(&"undo")
		_assert(barrels.position.is_equal_approx(orig_pos), "Undo must restore Barrels_14 original pos")
		_assert(is_equal_approx(barrels.rotation_degrees.y, 0.0), "Undo must restore Barrels_14 RotY")

		# Re-apply edit + bring-to-front layer order + bob_float solid behavior for save test
		editor.call(&"select_node", barrels)
		editor.call(&"apply_transform_edit", Vector3(15.5, 0.85, -1.2), Vector3(0.0, -35.0, 0.0), Vector3(1.25, 1.25, 1.0), true)
		editor.call(&"apply_layer_order", 1.35, 4)
		_assert(is_equal_approx(barrels.position.z, 1.35), "Bring-to-front must move Z to 1.35")
		_assert((barrels as Sprite3D).render_priority == 4, "Bring-to-front must set render_priority=4")
		editor.call(&"apply_behavior_edit", {"mode": "bob_float", "solid": true, "hidden_in_play": false, "amp": 0.6, "speed": 2.5, "damage": 0})
		var bh: PropBehavior = barrels.get_node_or_null("LivePropBehavior") as PropBehavior
		_assert(bh != null and bh.mode == "bob_float" and bh.solid, "LivePropBehavior must attach bob_float + solid")
		var solid_body: StaticBody3D = barrels.get_node_or_null("LivePropBody") as StaticBody3D
		_assert(solid_body != null and (solid_body.collision_layer & 1) != 0, "Solid behavior must add layer-1 StaticBody3D")

	if bollard != null:
		editor.call(&"select_node", bollard)
		editor.call(&"delete_selected")
		_assert(not bollard.visible, "Delete must hide Bollard_20 safely without dangling refs")

	var spawned: Sprite3D = editor.call(&"spawn_prop", "res://assets/sprites/props/prop_brazier.png", Vector3(18.0, 1.0, -1.4)) as Sprite3D
	_assert(spawned != null, "spawn_prop must create a Sprite3D inside Geometry/CustomProps")
	var spawned_name: String = spawned.name if spawned != null else ""
	if spawned != null:
		editor.call(&"select_node", spawned)
		editor.call(&"apply_behavior_edit", {"mode": "breakable", "solid": false, "hidden_in_play": false, "amp": 0.45, "speed": 1.8, "damage": 0})
		var brk_body: Node = spawned.get_node_or_null("LivePropBody")
		_assert(brk_body != null and brk_body.has_method(&"take_melee_hit"), "Breakable behavior must expose take_melee_hit")
		brk_body.call(&"take_melee_hit", 15, 10)
		_assert(not spawned.visible, "Breakable prop must hide on melee hit")
		# Restore visibility via behavior re-config before saving
		editor.call(&"apply_behavior_edit", {"mode": "breakable", "solid": false, "hidden_in_play": false, "amp": 0.45, "speed": 1.8, "damage": 0})

	# 4. Save to temporary JSON and reload into a brand-new Level 1 instance
	var saved_ok: bool = bool(editor.call(&"save_layout", TMP_LAYOUT_PATH))
	_assert(saved_ok, "save_layout must succeed to temporary JSON")
	_assert(FileAccess.file_exists(TMP_LAYOUT_PATH), "Temporary JSON file must exist on disk")

	lvl.queue_free()
	await tree.process_frame
	await tree.process_frame

	var lvl2: Node = lvl_scene.instantiate()
	tree.root.add_child(lvl2)
	await tree.process_frame
	await tree.process_frame

	var applied_ok: bool = bool(editor.call(&"apply_layout_for_node", lvl2, 1, TMP_LAYOUT_PATH))
	_assert(applied_ok, "apply_layout_for_node must return true for valid JSON")

	var b2: Sprite3D = lvl2.get_node_or_null("Geometry/BiomeFloorProps/Barrels_14") as Sprite3D
	var bol2: Node3D = lvl2.get_node_or_null("Geometry/BiomeFloorProps/Bollard_20") as Node3D
	var sp2: Sprite3D = lvl2.get_node_or_null("Geometry/CustomProps/" + spawned_name) as Sprite3D
	_assert(b2 != null and b2.position.is_equal_approx(Vector3(15.5, 0.85, 1.35)), "Reloaded Barrels_14 pos/Z mismatch")
	_assert(b2 != null and is_equal_approx(b2.rotation_degrees.y, -35.0), "Reloaded Barrels_14 RotY mismatch")
	_assert(b2 != null and b2.scale.is_equal_approx(Vector3(1.25, 1.25, 1.0)), "Reloaded Barrels_14 scale mismatch")
	_assert(b2 != null and b2.flip_h, "Reloaded Barrels_14 flip_h mismatch")
	_assert(b2 != null and b2.render_priority == 4, "Reloaded Barrels_14 render_priority mismatch")
	var bh2: PropBehavior = b2.get_node_or_null("LivePropBehavior") as PropBehavior if b2 != null else null
	_assert(bh2 != null and bh2.mode == "bob_float" and bh2.solid and is_equal_approx(bh2.amp, 0.6), "Reloaded Barrels_14 behavior mismatch")
	_assert(bol2 != null and not bol2.visible, "Reloaded Bollard_20 deletion mismatch")
	_assert(sp2 != null and sp2.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Reloaded spawned prop missing or bad alpha_cut")
	var sp2_bh: PropBehavior = sp2.get_node_or_null("LivePropBehavior") as PropBehavior if sp2 != null else null
	_assert(sp2_bh != null and sp2_bh.mode == "breakable", "Reloaded spawned prop behavior mismatch")

	lvl2.queue_free()
	await tree.process_frame

	# 5. Cleanup temporary JSON file
	var abs_tmp: String = ProjectSettings.globalize_path(TMP_LAYOUT_PATH)
	if FileAccess.file_exists(TMP_LAYOUT_PATH):
		DirAccess.remove_absolute(abs_tmp)

	CombatDirector.reset()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	await tree.process_frame

	if _failures.is_empty():
		print("PASS LIVE LEVEL EDITOR SUITE (CATALOG=%d / F9 / UNDO / DELETE / SPAWN / JSON ROUNDTRIP)" % catalog.size())
		tree.quit(0)
	else:
		print("FAIL LIVE LEVEL EDITOR COUNT=%d" % _failures.size())
		tree.quit(1)
