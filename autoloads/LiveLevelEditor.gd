extends Node
## Global real-time F9 Level & Prop Editor (gl_compatibility safe).
## Allows live selection, XY/Z drag, cross-angle Y rotation, scale, flip,
## floor snap, duplicate, delete, undo, prop spawning, and JSON layout save/load.

const LAYOUT_DIR_RES: String = "res://custom_layouts"
const LAYOUT_DIR_USER: String = "user://custom_layouts"
const PROPS_DIR: String = "res://assets/sprites/props"
const CUSTOM_PROPS_NODE: String = "CustomProps"
const CONTAINER_NAMES: Array[String] = ["BiomeFloorProps", "WallPropsLayer", "CustomProps"]
const PICK_ROOT_NAMES: Array[String] = ["Geometry", "Interactables", "Enemies"]
const IGNORED_SCENES: Array[String] = ["title_screen", "intro_sequence", "level_complete", "death_screen"]
const MAX_UNDO: int = 30
const PANEL_WIDTH: float = 312.0

var is_open: bool = false
var selected_node: Node3D = null
var _pause_ai: bool = true
var _prev_paused: bool = false
var _bound_level: Node = null
var _bound_level_num: int = 0
var _layout_key: String = ""

var _overrides: Dictionary = {}
var _deletions: Array[String] = []
var _spawns: Array[Dictionary] = []
var _orig_cache: Dictionary = {}
var _undo_stack: Array[Dictionary] = []
var _spawn_counter: int = 1
var _prop_paths: Array[String] = []

var _canvas: CanvasLayer = null
var _root_ctrl: Control = null
var _panel: PanelContainer = null
var _lbl_title: Label = null
var _lbl_sel: Label = null
var _lbl_status: Label = null
var _lbl_path: Label = null
var _btn_pause_ai: Button = null
var _sb_px: SpinBox = null
var _sb_py: SpinBox = null
var _sb_pz: SpinBox = null
var _sb_rx: SpinBox = null
var _sb_ry: SpinBox = null
var _sb_rz: SpinBox = null
var _sb_sx: SpinBox = null
var _sb_sy: SpinBox = null
var _sb_sz: SpinBox = null
var _opt_props: OptionButton = null
var _syncing_ui: bool = false

var _gizmo: Node3D = null
var _dragging_prop: bool = false
var _drag_mode: StringName = &"xy"
var _drag_start_mouse: Vector2 = Vector2.ZERO
var _drag_start_pos: Vector3 = Vector3.ZERO
var _drag_start_rot_y: float = 0.0
var _drag_plane_z: float = 0.0
var _panning_cam: bool = false
var _cam_saved_pos: Vector3 = Vector3.ZERO
var _cam_saved_ref: Camera3D = null
var _cam_has_saved: bool = false
var _cam_override_pos: Vector3 = Vector3.ZERO
var _cam_override_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_refresh_prop_catalog()


func _exit_tree() -> void:
	_destroy_gizmo()
	if _canvas != null and is_instance_valid(_canvas):
		_canvas.queue_free()
	_canvas = null


func _process(delta: float) -> void:
	if not is_open:
		return
	var cur: Node = get_tree().current_scene
	if cur == null or not is_instance_valid(cur) or _is_ignored_scene(cur):
		close_editor()
		return
	if cur != _bound_level:
		_bind_to_level(cur)
	_update_camera_pan(delta)
	_sync_gizmo()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_F9:
			toggle_editor()
			get_viewport().set_input_as_handled()
			return
		if not is_open:
			return
		if _is_typing_in_input():
			return
		if ke.pressed and not ke.echo:
			if ke.ctrl_pressed and ke.keycode == KEY_Z:
				undo()
				get_viewport().set_input_as_handled()
				return
			if ke.ctrl_pressed and ke.keycode == KEY_D:
				duplicate_selected()
				get_viewport().set_input_as_handled()
				return
			if ke.ctrl_pressed and ke.keycode == KEY_S:
				save_layout()
				get_viewport().set_input_as_handled()
				return
			if ke.keycode == KEY_DELETE:
				delete_selected()
				get_viewport().set_input_as_handled()
				return
			if ke.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
				_handle_arrow_nudge(ke)
				get_viewport().set_input_as_handled()
				return
	if not is_open:
		return
	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)


func toggle_editor() -> void:
	if is_open:
		close_editor()
	else:
		open_editor()


func open_editor() -> void:
	var cur: Node = get_tree().current_scene
	if cur == null or _is_ignored_scene(cur):
		return
	if is_open:
		return
	_ensure_ui()
	_refresh_prop_catalog()
	_bind_to_level(cur)
	is_open = true
	_prev_paused = get_tree().paused
	if _pause_ai:
		get_tree().paused = true
	_save_camera_baseline()
	_canvas.visible = true
	_ensure_gizmo()
	_sync_ui_from_selection()
	_set_status("READY - CLICK PROP OR DRAG")


func close_editor() -> void:
	if not is_open:
		return
	is_open = false
	_dragging_prop = false
	_panning_cam = false
	_restore_camera_baseline()
	_destroy_gizmo()
	if _canvas != null:
		_canvas.visible = false
	get_tree().paused = _prev_paused


func bind_level_for_edit(level_root: Node, level_num: int = -1) -> void:
	_bind_to_level(level_root, level_num)


func get_prop_catalog() -> Array[String]:
	if _prop_paths.is_empty():
		_refresh_prop_catalog()
	return _prop_paths.duplicate()


func get_layout_key(level_root: Node, level_num: int = -1) -> String:
	var n: int = level_num if level_num > 0 else _infer_level_num(level_root)
	if n >= 1 and n <= 99:
		return "s1_l%02d" % n
	if level_root != null and not level_root.scene_file_path.is_empty():
		return level_root.scene_file_path.get_file().get_basename()
	return "custom_level"


func get_layout_path(level_root: Node, level_num: int = -1) -> String:
	var key: String = get_layout_key(level_root, level_num)
	return "%s/%s.json" % [LAYOUT_DIR_RES, key]


func select_node(node: Node3D) -> void:
	if node != null and is_instance_valid(node) and _is_editable_node(node):
		selected_node = node
		_cache_original(node)
	else:
		selected_node = null
	_sync_ui_from_selection()
	_sync_gizmo()


func apply_transform_edit(pos: Vector3, rot_deg: Vector3, scl: Vector3, flip_h: bool) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	var clamped_scl := Vector3(maxf(0.05, scl.x), maxf(0.05, scl.y), maxf(0.05, scl.z))
	selected_node.position = pos
	selected_node.rotation_degrees = rot_deg
	selected_node.scale = clamped_scl
	_set_node_flip_h(selected_node, flip_h)
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()


func spawn_prop(tex_path: String, world_pos: Vector3 = Vector3.INF) -> Sprite3D:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return null
	if not ResourceLoader.exists(tex_path):
		_set_status("MISSING TEX: " + tex_path.get_file())
		return null
	var geo: Node = _get_or_create_custom_props_root(_bound_level)
	if geo == null:
		return null
	_push_undo()
	var nm: String = "CustomProp_%d" % _spawn_counter
	while geo.has_node(nm):
		_spawn_counter += 1
		nm = "CustomProp_%d" % _spawn_counter
	_spawn_counter += 1
	var pos: Vector3 = world_pos
	if not pos.is_finite():
		var cam: Camera3D = _get_active_camera()
		var px: float = cam.global_position.x if cam != null else 4.0
		pos = Vector3(px, 1.0, -1.5)
	var entry: Dictionary = {
		"name": nm,
		"tex": tex_path,
		"pos": _v3_arr(pos),
		"rot_deg": [0.0, 0.0, 0.0],
		"scale": [1.0, 1.0, 1.0],
		"flip_h": false,
	}
	var sp: Sprite3D = _instantiate_spawn(geo, entry)
	if sp == null:
		return null
	_spawns.append(entry)
	select_node(sp)
	_snap_node_to_floor(sp, false)
	_set_status("SPAWNED " + nm)
	return sp


func duplicate_selected() -> Node3D:
	if selected_node == null or not is_instance_valid(selected_node) or _bound_level == null:
		return null
	var idx: int = _find_spawn_index(selected_node.name)
	if idx >= 0:
		var src: Dictionary = _spawns[idx]
		var np: Vector3 = selected_node.position + Vector3(1.2, 0.0, 0.0)
		var dup: Sprite3D = spawn_prop(str(src.get("tex", "")), np)
		if dup != null:
			dup.rotation_degrees = selected_node.rotation_degrees
			dup.scale = selected_node.scale
			dup.flip_h = _get_node_flip_h(selected_node)
			_record_node_state(dup)
			_set_status("DUPLICATED " + dup.name)
		return dup
	# For existing level Sprite3D / dressed props, clone visual as custom spawn!
	var sp_src: SpriteBase3D = _get_sprite_target(selected_node)
	if sp_src is Sprite3D and (sp_src as Sprite3D).texture != null:
		var tex_path: String = (sp_src as Sprite3D).texture.resource_path
		if not tex_path.is_empty():
			var dup2: Sprite3D = spawn_prop(tex_path, selected_node.global_position + Vector3(1.2, 0.0, 0.0))
			if dup2 != null:
				dup2.pixel_size = (sp_src as Sprite3D).pixel_size
				dup2.rotation_degrees = selected_node.rotation_degrees
				dup2.scale = selected_node.scale
				dup2.flip_h = (sp_src as Sprite3D).flip_h
				_record_node_state(dup2)
				_set_status("CLONED AS " + dup2.name)
			return dup2
	_set_status("DUPLICATE WORKS ON PROPS")
	return null


func delete_selected() -> void:
	if selected_node == null or not is_instance_valid(selected_node) or _bound_level == null:
		return
	_push_undo()
	var nm: String = selected_node.name
	var s_idx: int = _find_spawn_index(nm)
	if s_idx >= 0 and _is_custom_spawn(selected_node):
		_spawns.remove_at(s_idx)
		var gone: Node3D = selected_node
		selected_node = null
		gone.queue_free()
		_set_status("REMOVED " + nm)
	else:
		var rel: String = _rel_path(_bound_level, selected_node)
		if rel.is_empty():
			return
		_cache_original(selected_node)
		if not _deletions.has(rel):
			_deletions.append(rel)
		_overrides.erase(rel)
		_set_node_deleted(selected_node, true)
		selected_node = null
		_set_status("HIDDEN " + nm)
	_sync_ui_from_selection()
	_sync_gizmo()


func undo() -> void:
	if _undo_stack.is_empty() or _bound_level == null or not is_instance_valid(_bound_level):
		_set_status("NOTHING TO UNDO")
		return
	var snap: Dictionary = _undo_stack.pop_back()
	_restore_draft_state(snap)
	_set_status("UNDONE (%d LEFT)" % _undo_stack.size())


func save_layout(custom_path: String = "") -> bool:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return false
	var payload: Dictionary = {
		"version": 1,
		"level": _bound_level_num,
		"scene": _bound_level.scene_file_path,
		"overrides": _overrides.duplicate(true),
		"deletions": _deletions.duplicate(),
		"spawns": _spawns.duplicate(true),
	}
	var json_str: String = JSON.stringify(payload, "  ")
	var target_path: String = custom_path if not custom_path.is_empty() else get_layout_path(_bound_level, _bound_level_num)
	var written: String = _write_json_safe(target_path, json_str)
	if written.is_empty():
		var fb_path: String = "%s/%s.json" % [LAYOUT_DIR_USER, get_layout_key(_bound_level, _bound_level_num)]
		written = _write_json_safe(fb_path, json_str)
	if written.is_empty():
		_set_status("SAVE FAILED")
		push_error("LiveLevelEditor: failed to save layout to '%s'" % target_path)
		return false
	_update_path_label(written)
	_set_status("SAVED %d OVR / %d DEL / %d NEW" % [_overrides.size(), _deletions.size(), _spawns.size()])
	return true


func load_layout(custom_path: String = "") -> bool:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return false
	var data: Dictionary = _read_layout_json(_bound_level, _bound_level_num, custom_path)
	if data.is_empty():
		_set_status("NO SAVED LAYOUT FOUND")
		return false
	_push_undo()
	_restore_draft_state({
		"overrides": (data.get("overrides", {}) as Dictionary).duplicate(true),
		"deletions": _to_str_array(data.get("deletions", [])),
		"spawns": _to_dict_array(data.get("spawns", [])),
	})
	_set_status("LOADED %d OVR / %d DEL / %d NEW" % [_overrides.size(), _deletions.size(), _spawns.size()])
	return true


func reset_layout_draft() -> void:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return
	_push_undo()
	_restore_draft_state({"overrides": {}, "deletions": [], "spawns": []})
	_set_status("RESET DRAFT TO DEFAULT")


func apply_layout_for_node(level_root: Node, level_num: int = -1, custom_path: String = "") -> bool:
	if level_root == null or not is_instance_valid(level_root):
		return false
	var data: Dictionary = _read_layout_json(level_root, level_num, custom_path)
	if data.is_empty():
		return false
	var ovr: Dictionary = data.get("overrides", {}) as Dictionary
	for rel_key: Variant in ovr.keys():
		var rel: String = str(rel_key)
		var target: Node3D = level_root.get_node_or_null(rel) as Node3D
		if target == null:
			continue
		var entry: Dictionary = ovr[rel_key] as Dictionary
		_apply_entry_to_node(target, entry)
	var dels: Array[String] = _to_str_array(data.get("deletions", []))
	for rel_del: String in dels:
		var dt: Node3D = level_root.get_node_or_null(rel_del) as Node3D
		if dt != null:
			_set_node_deleted(dt, true)
	var sp_list: Array[Dictionary] = _to_dict_array(data.get("spawns", []))
	if not sp_list.is_empty():
		var croot: Node = _get_or_create_custom_props_root(level_root)
		if croot != null:
			for ch: Node in croot.get_children():
				ch.queue_free()
			for entry_sp: Dictionary in sp_list:
				_instantiate_spawn(croot, entry_sp)
	return true


func _bind_to_level(level_root: Node, level_num: int = -1) -> void:
	_bound_level = level_root
	_bound_level_num = level_num if level_num > 0 else _infer_level_num(level_root)
	_layout_key = get_layout_key(level_root, _bound_level_num)
	selected_node = null
	_undo_stack.clear()
	_orig_cache.clear()
	_overrides.clear()
	_deletions.clear()
	_spawns.clear()
	var data: Dictionary = _read_layout_json(level_root, _bound_level_num, "")
	if not data.is_empty():
		_overrides = (data.get("overrides", {}) as Dictionary).duplicate(true)
		_deletions = _to_str_array(data.get("deletions", []))
		_spawns = _to_dict_array(data.get("spawns", []))
	_spawn_counter = _spawns.size() + 1
	_update_path_label(get_layout_path(level_root, _bound_level_num))


func _restore_draft_state(state: Dictionary) -> void:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return
	# Restore cached originals first so removed overrides/deletions revert cleanly.
	for rel_key: Variant in _orig_cache.keys():
		var rel: String = str(rel_key)
		var node: Node3D = _bound_level.get_node_or_null(rel) as Node3D
		if node == null or _is_custom_spawn(node):
			continue
		var orig: Dictionary = _orig_cache[rel_key] as Dictionary
		node.position = orig["pos"] as Vector3
		node.rotation_degrees = orig["rot_deg"] as Vector3
		node.scale = orig["scale"] as Vector3
		_set_node_flip_h(node, bool(orig["flip_h"]))
		_set_node_deleted(node, false)
	_overrides = (state.get("overrides", {}) as Dictionary).duplicate(true)
	_deletions = _to_str_array(state.get("deletions", []))
	_spawns = _to_dict_array(state.get("spawns", []))
	for rel_key2: Variant in _overrides.keys():
		var rel2: String = str(rel_key2)
		var target: Node3D = _bound_level.get_node_or_null(rel2) as Node3D
		if target != null:
			_cache_original(target)
			_apply_entry_to_node(target, _overrides[rel_key2] as Dictionary)
	for rel_del: String in _deletions:
		var dt: Node3D = _bound_level.get_node_or_null(rel_del) as Node3D
		if dt != null:
			_cache_original(dt)
			_set_node_deleted(dt, true)
	var croot: Node = _get_or_create_custom_props_root(_bound_level)
	if croot != null:
		for ch: Node in croot.get_children():
			ch.queue_free()
		for sp_entry: Dictionary in _spawns:
			_instantiate_spawn(croot, sp_entry)
	selected_node = null
	_sync_ui_from_selection()
	_sync_gizmo()


func _push_undo() -> void:
	_undo_stack.append({
		"overrides": _overrides.duplicate(true),
		"deletions": _deletions.duplicate(),
		"spawns": _spawns.duplicate(true),
	})
	if _undo_stack.size() > MAX_UNDO:
		_undo_stack.pop_front()


func _record_node_state(node: Node3D) -> void:
	if _bound_level == null or node == null or not is_instance_valid(node):
		return
	if _is_custom_spawn(node):
		var s_idx: int = _find_spawn_index(node.name)
		if s_idx >= 0:
			_spawns[s_idx]["pos"] = _v3_arr(node.position)
			_spawns[s_idx]["rot_deg"] = _v3_arr(node.rotation_degrees)
			_spawns[s_idx]["scale"] = _v3_arr(node.scale)
			_spawns[s_idx]["flip_h"] = _get_node_flip_h(node)
		return
	var rel: String = _rel_path(_bound_level, node)
	if rel.is_empty():
		return
	_overrides[rel] = {
		"pos": _v3_arr(node.position),
		"rot_deg": _v3_arr(node.rotation_degrees),
		"scale": _v3_arr(node.scale),
		"flip_h": _get_node_flip_h(node),
	}


func _cache_original(node: Node3D) -> void:
	if _bound_level == null or node == null or _is_custom_spawn(node):
		return
	var rel: String = _rel_path(_bound_level, node)
	if rel.is_empty() or _orig_cache.has(rel):
		return
	_orig_cache[rel] = {
		"pos": node.position,
		"rot_deg": node.rotation_degrees,
		"scale": node.scale,
		"flip_h": _get_node_flip_h(node),
	}


func _apply_entry_to_node(node: Node3D, entry: Dictionary) -> void:
	if entry.has("pos"):
		node.position = _arr_v3(entry["pos"] as Array)
	if entry.has("rot_deg"):
		node.rotation_degrees = _arr_v3(entry["rot_deg"] as Array)
	if entry.has("scale"):
		var s: Vector3 = _arr_v3(entry["scale"] as Array)
		node.scale = Vector3(maxf(0.05, s.x), maxf(0.05, s.y), maxf(0.05, s.z))
	if entry.has("flip_h"):
		_set_node_flip_h(node, bool(entry["flip_h"]))


func _instantiate_spawn(parent: Node, entry: Dictionary) -> Sprite3D:
	var tex_path: String = str(entry.get("tex", ""))
	if not ResourceLoader.exists(tex_path):
		return null
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null or tex.get_height() <= 0:
		return null
	var sp := Sprite3D.new()
	sp.name = str(entry.get("name", "CustomProp"))
	sp.texture = tex
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.shaded = true
	sp.pixel_size = 1.6 / float(tex.get_height())
	_apply_entry_to_node(sp, entry)
	parent.add_child(sp)
	return sp


func _set_node_deleted(node: Node3D, deleted: bool) -> void:
	node.visible = not deleted
	node.process_mode = Node.PROCESS_MODE_DISABLED if deleted else Node.PROCESS_MODE_INHERIT
	for ch: Node in node.find_children("*", "CollisionShape3D", true, false):
		(ch as CollisionShape3D).disabled = deleted


func _get_sprite_target(node: Node3D) -> SpriteBase3D:
	if node is SpriteBase3D:
		return node as SpriteBase3D
	for ch: Node in node.get_children():
		if ch is SpriteBase3D:
			return ch as SpriteBase3D
	return null


func _get_node_flip_h(node: Node3D) -> bool:
	var sp: SpriteBase3D = _get_sprite_target(node)
	return sp.flip_h if sp != null else false


func _set_node_flip_h(node: Node3D, val: bool) -> void:
	var sp: SpriteBase3D = _get_sprite_target(node)
	if sp != null:
		sp.flip_h = val


func _snap_node_to_floor(node: Node3D, record_undo: bool = true) -> void:
	if node == null or not is_instance_valid(node):
		return
	var w3d: World3D = node.get_world_3d()
	if w3d == null:
		return
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var origin: Vector3 = node.global_position + Vector3(0.0, 2.0, 0.0)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3(0.0, -18.0, 0.0), 1)
	query.collide_with_areas = false
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		_set_status("NO FLOOR BELOW")
		return
	if record_undo:
		_push_undo()
		_cache_original(node)
	var floor_y: float = (hit["position"] as Vector3).y
	var half_h: float = _estimate_half_height(node)
	var dy: float = (floor_y + half_h) - node.global_position.y
	node.position.y += dy
	_record_node_state(node)
	_sync_ui_from_selection()
	_sync_gizmo()
	_set_status("SNAPPED TO Y=%.2f" % floor_y)


func _estimate_half_height(node: Node3D) -> float:
	var sp: SpriteBase3D = _get_sprite_target(node)
	if sp is Sprite3D and (sp as Sprite3D).texture != null:
		var sy: float = absf(node.scale.y * (sp.scale.y if sp != node else 1.0))
		return float((sp as Sprite3D).texture.get_height()) * (sp as Sprite3D).pixel_size * sy * 0.5
	for ch: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = ch as MeshInstance3D
		if mi.mesh is BoxMesh:
			return ((mi.mesh as BoxMesh).size.y * absf(node.scale.y)) * 0.5
	if node is MeshInstance3D and (node as MeshInstance3D).mesh is BoxMesh:
		return (((node as MeshInstance3D).mesh as BoxMesh).size.y * absf(node.scale.y)) * 0.5
	return 0.5


func _handle_mouse_button(mb: InputEventMouseButton) -> void:
	if _panel != null and _panel.get_global_rect().has_point(mb.position):
		return
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
		_adjust_camera_zoom(-0.8)
		get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
		_adjust_camera_zoom(0.8)
		get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_MIDDLE:
		_panning_cam = mb.pressed
		if mb.pressed:
			_enable_cam_override()
		get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			var picked: Node3D = _pick_at_screen(cam, mb.position)
			if picked != null:
				select_node(picked)
				_push_undo()
				_cache_original(picked)
				_dragging_prop = true
				_drag_start_mouse = mb.position
				_drag_start_pos = picked.position
				_drag_start_rot_y = picked.rotation_degrees.y
				_drag_plane_z = picked.global_position.z
				if mb.ctrl_pressed:
					_drag_mode = &"rot_y"
				elif mb.shift_pressed:
					_drag_mode = &"z"
				else:
					_drag_mode = &"xy"
				get_viewport().set_input_as_handled()
			else:
				select_node(null)
		else:
			if _dragging_prop:
				_dragging_prop = false
				if selected_node != null:
					_record_node_state(selected_node)
					_sync_ui_from_selection()
				get_viewport().set_input_as_handled()


func _handle_mouse_motion(mm: InputEventMouseMotion) -> void:
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return
	if _panning_cam:
		_enable_cam_override()
		_cam_override_pos.x -= mm.relative.x * 0.025
		_cam_override_pos.y += mm.relative.y * 0.020
		cam.global_position = _cam_override_pos
		get_viewport().set_input_as_handled()
		return
	if not _dragging_prop or selected_node == null or not is_instance_valid(selected_node):
		return
	var delta_px: Vector2 = mm.position - _drag_start_mouse
	if _drag_mode == &"rot_y":
		var ry: float = clampf(_drag_start_rot_y + delta_px.x * 0.45, -180.0, 180.0)
		selected_node.rotation_degrees.y = roundf(ry)
	elif _drag_mode == &"z":
		selected_node.position.z = snappedf(_drag_start_pos.z + delta_px.y * 0.02, 0.05)
	else:
		var world_now: Vector3 = _project_to_z_plane(cam, mm.position, _drag_plane_z)
		var world_start: Vector3 = _project_to_z_plane(cam, _drag_start_mouse, _drag_plane_z)
		if world_now.is_finite() and world_start.is_finite():
			selected_node.position = _drag_start_pos + (world_now - world_start)
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()
	get_viewport().set_input_as_handled()


func _handle_arrow_nudge(ke: InputEventKey) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	var step: float = 0.05 if ke.shift_pressed else 0.25
	if ke.keycode == KEY_LEFT:
		selected_node.position.x -= step
	elif ke.keycode == KEY_RIGHT:
		selected_node.position.x += step
	elif ke.keycode == KEY_UP:
		selected_node.position.y += step
	elif ke.keycode == KEY_DOWN:
		selected_node.position.y -= step
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()


func _pick_at_screen(cam: Camera3D, screen_pos: Vector2) -> Node3D:
	if _bound_level == null:
		return null
	# 1. Screen-space priority for Sprite3D & small props (even without colliders).
	var best_node: Node3D = null
	var best_dist: float = 54.0
	for root_name: String in PICK_ROOT_NAMES:
		var r: Node = _bound_level.get_node_or_null(root_name)
		if r == null:
			continue
		for cand: Node3D in _collect_pick_candidates(r):
			if not cand.visible:
				continue
			if cam.is_position_behind(cand.global_position):
				continue
			var sp2d: Vector2 = cam.unproject_position(cand.global_position)
			var d: float = sp2d.distance_to(screen_pos)
			if d < best_dist:
				best_dist = d
				best_node = cand
	if best_node != null:
		return best_node
	# 2. Physics raycast fallback for solid geometry, gates, platforms, enemies.
	var from: Vector3 = cam.project_ray_origin(screen_pos)
	var to: Vector3 = from + cam.project_ray_normal(screen_pos) * 140.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit: Dictionary = cam.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var col: Object = hit.get("collider", null)
		if col is Node3D:
			var resolved: Node3D = _resolve_pick_root(col as Node3D)
			if resolved != null:
				return resolved
	return null


func _collect_pick_candidates(root_node: Node) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for ch: Node in root_node.get_children():
		if CONTAINER_NAMES.has(ch.name):
			for sub: Node in ch.get_children():
				if sub is Node3D:
					out.append(sub as Node3D)
		elif ch is Node3D:
			# Skip huge continuous floor/wall slabs in 2D sprite priority pass.
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is BoxMesh:
				if ((ch as MeshInstance3D).mesh as BoxMesh).size.x > 18.0:
					continue
			if ch is StaticBody3D:
				var skip_huge: bool = false
				for cs: Node in ch.get_children():
					if cs is CollisionShape3D and (cs as CollisionShape3D).shape is BoxShape3D:
						if ((cs as CollisionShape3D).shape as BoxShape3D).size.x > 18.0:
							skip_huge = true
				if skip_huge:
					continue
			out.append(ch as Node3D)
	return out


func _resolve_pick_root(n: Node3D) -> Node3D:
	var cur: Node = n
	while cur != null and cur != _bound_level:
		var par: Node = cur.get_parent()
		if par != null and (PICK_ROOT_NAMES.has(par.name) or CONTAINER_NAMES.has(par.name)):
			if not CONTAINER_NAMES.has(cur.name) and cur is Node3D:
				return cur as Node3D
		cur = par
	return null


func _is_editable_node(node: Node3D) -> bool:
	if _bound_level == null or node == null:
		return false
	return _bound_level.is_ancestor_of(node) and _resolve_pick_root(node) != null


func _is_custom_spawn(node: Node3D) -> bool:
	if node == null or node.get_parent() == null:
		return false
	return node.get_parent().name == CUSTOM_PROPS_NODE


func _rel_path(root_node: Node, target: Node) -> String:
	if root_node == null or target == null or not root_node.is_ancestor_of(target):
		return ""
	return str(root_node.get_path_to(target))


func _find_spawn_index(nm: String) -> int:
	for i: int in _spawns.size():
		if str(_spawns[i].get("name", "")) == nm:
			return i
	return -1


func _get_or_create_custom_props_root(level_root: Node) -> Node:
	var geo: Node = level_root.get_node_or_null("Geometry")
	if geo == null:
		return level_root
	var existing: Node = geo.get_node_or_null(CUSTOM_PROPS_NODE)
	if existing != null:
		return existing
	var node := Node3D.new()
	node.name = CUSTOM_PROPS_NODE
	geo.add_child(node)
	return node


func _refresh_prop_catalog() -> void:
	_prop_paths.clear()
	var dir: DirAccess = DirAccess.open(PROPS_DIR)
	if dir != null:
		dir.list_dir_begin()
		var fn: String = dir.get_next()
		while not fn.is_empty():
			if not dir.current_is_dir() and fn.to_lower().ends_with(".png"):
				_prop_paths.append(PROPS_DIR + "/" + fn)
			fn = dir.get_next()
		dir.list_dir_end()
	_prop_paths.sort()
	if _opt_props != null:
		_opt_props.clear()
		for i: int in _prop_paths.size():
			var label: String = _prop_paths[i].get_file().get_basename().trim_prefix("prop_")
			_opt_props.add_item(label, i)


func _read_layout_json(level_root: Node, level_num: int, custom_path: String) -> Dictionary:
	var candidates: Array[String] = []
	if not custom_path.is_empty():
		candidates.append(custom_path)
	else:
		var key: String = get_layout_key(level_root, level_num)
		candidates.append("%s/%s.json" % [LAYOUT_DIR_RES, key])
		candidates.append("%s/%s.json" % [LAYOUT_DIR_USER, key])
	for p: String in candidates:
		if not FileAccess.file_exists(p):
			continue
		var fa: FileAccess = FileAccess.open(p, FileAccess.READ)
		if fa == null:
			continue
		var txt: String = fa.get_as_text()
		fa.close()
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			return parsed as Dictionary
	return {}


func _write_json_safe(res_or_abs_path: String, content: String) -> String:
	var abs_path: String = res_or_abs_path
	if res_or_abs_path.begins_with("res://") or res_or_abs_path.begins_with("user://"):
		abs_path = ProjectSettings.globalize_path(res_or_abs_path)
	var dir_path: String = abs_path.get_base_dir()
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(dir_path)
	if mk_err != OK and not DirAccess.dir_exists_absolute(dir_path):
		return ""
	var fa: FileAccess = FileAccess.open(res_or_abs_path, FileAccess.WRITE)
	if fa == null:
		return ""
	fa.store_string(content)
	fa.close()
	return res_or_abs_path


func _infer_level_num(node: Node) -> int:
	if node != null and not node.scene_file_path.is_empty():
		var fn: String = node.scene_file_path.get_file()
		if fn.begins_with("s1_l") and fn.length() >= 6:
			var s: String = fn.substr(4, 2)
			if s.is_valid_int():
				return int(s)
	return GameManager.current_level


func _is_ignored_scene(node: Node) -> bool:
	var p: String = node.scene_file_path.to_lower()
	for tok: String in IGNORED_SCENES:
		if p.contains(tok):
			return true
	return false


func _get_active_camera() -> Camera3D:
	if is_inside_tree():
		return get_viewport().get_camera_3d()
	return null


func _save_camera_baseline() -> void:
	var cam: Camera3D = _get_active_camera()
	_cam_saved_ref = cam
	_cam_override_active = false
	if cam != null:
		_cam_saved_pos = cam.global_position
		_cam_override_pos = cam.global_position
		_cam_has_saved = true
	else:
		_cam_has_saved = false


func _enable_cam_override() -> void:
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return
	if not _cam_override_active:
		_cam_override_pos = cam.global_position
		_cam_override_active = true


func _adjust_camera_zoom(dz: float) -> void:
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return
	_enable_cam_override()
	_cam_override_pos.z = clampf(_cam_override_pos.z + dz, 2.5, 28.0)
	cam.global_position = _cam_override_pos


func _restore_camera_baseline() -> void:
	if _cam_has_saved and _cam_saved_ref != null and is_instance_valid(_cam_saved_ref):
		_cam_saved_ref.global_position = _cam_saved_pos
	_cam_override_active = false
	_cam_has_saved = false
	_cam_saved_ref = null


func _update_camera_pan(delta: float) -> void:
	if _is_typing_in_input():
		return
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return
	var mx: float = 0.0
	var my: float = 0.0
	if Input.is_physical_key_pressed(KEY_A):
		mx -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		mx += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		my += 1.0
	if Input.is_physical_key_pressed(KEY_S):
		my -= 1.0
	if absf(mx) > 0.01 or absf(my) > 0.01:
		_enable_cam_override()
		var spd: float = 18.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 10.0
		_cam_override_pos.x += mx * spd * delta
		_cam_override_pos.y += my * spd * delta
		cam.global_position = _cam_override_pos


func _project_to_z_plane(cam: Camera3D, screen_pos: Vector2, plane_z: float) -> Vector3:
	var ro: Vector3 = cam.project_ray_origin(screen_pos)
	var rd: Vector3 = cam.project_ray_normal(screen_pos)
	if absf(rd.z) < 0.0001:
		return Vector3.INF
	var t: float = (plane_z - ro.z) / rd.z
	if t <= 0.0:
		return Vector3.INF
	return ro + rd * t


func _is_typing_in_input() -> bool:
	var f: Control = get_viewport().gui_get_focus_owner()
	return f is LineEdit


func _ensure_gizmo() -> void:
	if _gizmo != null and is_instance_valid(_gizmo):
		return
	if _bound_level == null or not is_instance_valid(_bound_level):
		return
	_gizmo = Node3D.new()
	_gizmo.name = "LiveEditorGizmo"
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color = Color(0.95, 0.78, 0.30, 0.95)
	gold.no_depth_test = true
	var cyan := StandardMaterial3D.new()
	cyan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cyan.albedo_color = Color(0.25, 0.95, 1.0, 0.95)
	cyan.no_depth_test = true
	_add_gizmo_bar(Vector3(1.1, 0.05, 0.05), Vector3.ZERO, gold)
	_add_gizmo_bar(Vector3(0.05, 1.1, 0.05), Vector3.ZERO, gold)
	_add_gizmo_bar(Vector3(0.05, 0.05, 0.95), Vector3(0.0, 0.0, 0.45), cyan)
	_bound_level.add_child(_gizmo)
	_gizmo.visible = false


func _add_gizmo_bar(sz: Vector3, offset: Vector3, mat: StandardMaterial3D) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = offset
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gizmo.add_child(mi)


func _sync_gizmo() -> void:
	if _gizmo == null or not is_instance_valid(_gizmo):
		return
	if selected_node == null or not is_instance_valid(selected_node):
		_gizmo.visible = false
		return
	_gizmo.visible = true
	_gizmo.global_position = selected_node.global_position
	_gizmo.rotation_degrees = selected_node.rotation_degrees


func _destroy_gizmo() -> void:
	if _gizmo != null and is_instance_valid(_gizmo):
		_gizmo.queue_free()
	_gizmo = null


func _ensure_ui() -> void:
	if _canvas != null and is_instance_valid(_canvas):
		return
	_canvas = CanvasLayer.new()
	_canvas.name = "LiveLevelEditorLayer"
	_canvas.layer = 40
	_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_canvas)

	_root_ctrl = Control.new()
	_root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	EclipseAAATheme.apply_to(_root_ctrl)
	_canvas.add_child(_root_ctrl)

	_panel = PanelContainer.new()
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -PANEL_WIDTH - 10.0
	_panel.offset_right = -10.0
	_panel.offset_top = 10.0
	_panel.offset_bottom = -10.0
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD, 1, 12.0, 12.0, EclipseAAATheme.OBSIDIAN_SOLID))
	_root_ctrl.add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	scroll.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	_lbl_title = Label.new()
	_lbl_title.text = "LEVEL EDITOR  [F9]"
	_lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	EclipseAAATheme.style_header(_lbl_title, 15, EclipseAAATheme.GOLD_BRIGHT)
	hdr.add_child(_lbl_title)

	_btn_pause_ai = _make_btn("AI: PAUSED", func() -> void:
		_pause_ai = not _pause_ai
		get_tree().paused = _pause_ai
		_btn_pause_ai.text = "AI: PAUSED" if _pause_ai else "AI: LIVE"
	)
	hdr.add_child(_btn_pause_ai)
	hdr.add_child(_make_btn("X", close_editor))

	var hint := Label.new()
	hint.text = "Drag:XY  Shift:Z  Ctrl:RotY  WASD/RMB:Pan"
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vb.add_child(hint)
	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))

	_lbl_sel = Label.new()
	_lbl_sel.text = "Selected: NONE"
	_lbl_sel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_sel.add_theme_font_size_override("font_size", 12)
	_lbl_sel.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	vb.add_child(_lbl_sel)

	var p_row: Array[SpinBox] = _add_vec3_row(vb, "POS", -500.0, 500.0, 0.05)
	_sb_px = p_row[0]; _sb_py = p_row[1]; _sb_pz = p_row[2]
	var r_row: Array[SpinBox] = _add_vec3_row(vb, "ROT°", -180.0, 180.0, 1.0)
	_sb_rx = r_row[0]; _sb_ry = r_row[1]; _sb_rz = r_row[2]

	var ang_row := HBoxContainer.new()
	ang_row.add_theme_constant_override("separation", 4)
	vb.add_child(ang_row)
	for ang: int in [-35, 0, 35, 90]:
		var btn_a: Button = _make_btn("%+d°" % ang if ang != 0 else "0°", func() -> void:
			if selected_node == null:
				return
			_sb_ry.value = float(ang)
			_on_spinbox_changed(0.0)
		)
		btn_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ang_row.add_child(btn_a)

	var s_row: Array[SpinBox] = _add_vec3_row(vb, "SCL", 0.05, 20.0, 0.05)
	_sb_sx = s_row[0]; _sb_sy = s_row[1]; _sb_sz = s_row[2]

	var uni_row := HBoxContainer.new()
	uni_row.add_theme_constant_override("separation", 4)
	vb.add_child(uni_row)
	var b_sm: Button = _make_btn("SCL -", func() -> void: _scale_uniform(0.9))
	var b_lg: Button = _make_btn("SCL +", func() -> void: _scale_uniform(1.1))
	var b_fl: Button = _make_btn("FLIP H", func() -> void:
		if selected_node == null:
			return
		_push_undo()
		_cache_original(selected_node)
		_set_node_flip_h(selected_node, not _get_node_flip_h(selected_node))
		_record_node_state(selected_node)
		_set_status("FLIPPED " + selected_node.name)
	)
	var b_sn: Button = _make_btn("SNAP", func() -> void: _snap_node_to_floor(selected_node, true))
	for bb: Button in [b_sm, b_lg, b_fl, b_sn]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		uni_row.add_child(bb)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 4)
	vb.add_child(act_row)
	var b_dup: Button = _make_btn("DUP", duplicate_selected)
	var b_del: Button = _make_btn("DEL", delete_selected)
	EclipseAAATheme.style_danger_button(b_del)
	var b_und: Button = _make_btn("UNDO", undo)
	for bb: Button in [b_dup, b_del, b_und]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act_row.add_child(bb)

	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))
	var sp_lbl := Label.new()
	sp_lbl.text = "PROP SPAWNER"
	EclipseAAATheme.style_header(sp_lbl, 12, EclipseAAATheme.GOLD)
	vb.add_child(sp_lbl)

	_opt_props = OptionButton.new()
	_opt_props.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(_opt_props)
	_refresh_prop_catalog()

	var b_spawn: Button = _make_btn("SPAWN PROP", func() -> void:
		if _opt_props == null or _opt_props.selected < 0 or _opt_props.selected >= _prop_paths.size():
			return
		spawn_prop(_prop_paths[_opt_props.selected])
	)
	vb.add_child(b_spawn)

	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))
	var io_lbl := Label.new()
	io_lbl.text = "LAYOUT SAVE FILE"
	EclipseAAATheme.style_header(io_lbl, 12, EclipseAAATheme.GOLD)
	vb.add_child(io_lbl)

	_lbl_path = Label.new()
	_lbl_path.text = "res://custom_layouts/..."
	_lbl_path.add_theme_font_size_override("font_size", 11)
	_lbl_path.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	_lbl_path.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_lbl_path)

	var io_row := HBoxContainer.new()
	io_row.add_theme_constant_override("separation", 4)
	vb.add_child(io_row)
	var b_save: Button = _make_btn("SAVE", func() -> void: save_layout())
	var b_load: Button = _make_btn("LOAD", func() -> void: load_layout())
	var b_rst: Button = _make_btn("RESET", reset_layout_draft)
	EclipseAAATheme.style_danger_button(b_rst)
	for bb: Button in [b_save, b_load, b_rst]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		io_row.add_child(bb)

	_lbl_status = Label.new()
	_lbl_status.text = "READY"
	_lbl_status.add_theme_font_size_override("font_size", 11)
	_lbl_status.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
	_lbl_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_lbl_status)


func _add_vec3_row(parent: VBoxContainer, label_txt: String, min_v: float, max_v: float, step_v: float) -> Array[SpinBox]:
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
	parent.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var out: Array[SpinBox] = []
	for axis: String in ["X", "Y", "Z"]:
		var sb := SpinBox.new()
		sb.min_value = min_v
		sb.max_value = max_v
		sb.step = step_v
		sb.prefix = axis + " "
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.value_changed.connect(_on_spinbox_changed)
		row.add_child(sb)
		out.append(sb)
	return out


func _make_btn(txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", 11)
	b.custom_minimum_size = Vector2(0.0, 28.0)
	b.pressed.connect(cb)
	return b


func _on_spinbox_changed(_val: float) -> void:
	if _syncing_ui or selected_node == null or not is_instance_valid(selected_node):
		return
	apply_transform_edit(
		Vector3(_sb_px.value, _sb_py.value, _sb_pz.value),
		Vector3(_sb_rx.value, _sb_ry.value, _sb_rz.value),
		Vector3(_sb_sx.value, _sb_sy.value, _sb_sz.value),
		_get_node_flip_h(selected_node)
	)


func _scale_uniform(mult: float) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	apply_transform_edit(
		selected_node.position,
		selected_node.rotation_degrees,
		selected_node.scale * mult,
		_get_node_flip_h(selected_node)
	)


func _sync_ui_from_selection() -> void:
	if _lbl_sel == null:
		return
	_syncing_ui = true
	if selected_node == null or not is_instance_valid(selected_node):
		_lbl_sel.text = "Selected: NONE"
		_sb_px.value = 0.0; _sb_py.value = 0.0; _sb_pz.value = 0.0
		_sb_rx.value = 0.0; _sb_ry.value = 0.0; _sb_rz.value = 0.0
		_sb_sx.value = 1.0; _sb_sy.value = 1.0; _sb_sz.value = 1.0
	else:
		var rel: String = _rel_path(_bound_level, selected_node)
		_lbl_sel.text = "%s\n(%s)" % [rel, selected_node.get_class()]
		_sb_px.value = selected_node.position.x
		_sb_py.value = selected_node.position.y
		_sb_pz.value = selected_node.position.z
		_sb_rx.value = selected_node.rotation_degrees.x
		_sb_ry.value = selected_node.rotation_degrees.y
		_sb_rz.value = selected_node.rotation_degrees.z
		_sb_sx.value = selected_node.scale.x
		_sb_sy.value = selected_node.scale.y
		_sb_sz.value = selected_node.scale.z
	_syncing_ui = false


func _set_status(msg: String) -> void:
	if _lbl_status != null:
		_lbl_status.text = msg


func _update_path_label(path_str: String) -> void:
	if _lbl_path != null:
		_lbl_path.text = path_str


static func _v3_arr(v: Vector3) -> Array:
	return [snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)]


static func _arr_v3(a: Array) -> Vector3:
	if a.size() < 3:
		return Vector3.ZERO
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _to_str_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for item: Variant in (raw as Array):
			out.append(str(item))
	return out


static func _to_dict_array(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if raw is Array:
		for item: Variant in (raw as Array):
			if item is Dictionary:
				out.append((item as Dictionary).duplicate(true))
	return out
