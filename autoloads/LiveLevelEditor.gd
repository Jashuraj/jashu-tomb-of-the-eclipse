extends Node
## Global real-time F9 Level & Prop Editor (gl_compatibility safe).
## Viewport-clamped panel with XY/Z drag, cross-angle Y rotation, bring-to-front
## Z + render_priority ordering, prop thumbnail preview, object behaviors, and JSON save/load.

const LAYOUT_DIR_RES: String = "res://custom_layouts"
const LAYOUT_DIR_USER: String = "user://custom_layouts"
const PROPS_DIR: String = "res://assets/sprites/props"
const CUSTOM_PROPS_NODE: String = "CustomProps"
const BEHAVIOR_NODE_NAME: String = "LivePropBehavior"
const CONTAINER_NAMES: Array[String] = ["BiomeFloorProps", "WallPropsLayer", "CustomProps"]
const PICK_ROOT_NAMES: Array[String] = ["Geometry", "Interactables", "Enemies"]
const IGNORED_SCENES: Array[String] = ["title_screen", "intro_sequence", "level_complete", "death_screen"]
const MAX_UNDO: int = 30
const PANEL_MAX_W: float = 296.0
const PANEL_MIN_W: float = 248.0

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
var _sb_prio: SpinBox = null
var _opt_beh: OptionButton = null
var _chk_solid: CheckBox = null
var _chk_hide_play: CheckBox = null
var _sb_amp: SpinBox = null
var _sb_spd: SpinBox = null
var _sb_dmg: SpinBox = null
var _opt_props: OptionButton = null
var _prop_preview: TextureRect = null
var _syncing_ui: bool = false
var _compact_btn_n: StyleBoxFlat = null
var _compact_btn_h: StyleBoxFlat = null
var _compact_btn_p: StyleBoxFlat = null
var _compact_danger_n: StyleBoxFlat = null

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
var _vp_connected: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.is_debug_build():
		return
	_refresh_prop_catalog()
	_maybe_mount_web_dev_button()


func _maybe_mount_web_dev_button() -> void:
	if not OS.is_debug_build() or not OS.has_feature("web"):
		return
	var qs: Variant = JavaScriptBridge.eval("window.location.search || ''")
	var qstr: String = str(qs) if qs != null else ""
	if not (qstr.contains("dev=1") or qstr.contains("edit=1")):
		return
	var layer := CanvasLayer.new()
	layer.name = "WebDevEditGate"
	layer.layer = 39
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var btn := Button.new()
	btn.text = "EDIT"
	btn.anchor_left = 1.0
	btn.anchor_right = 1.0
	btn.anchor_top = 0.0
	btn.anchor_bottom = 0.0
	btn.offset_left = -74.0
	btn.offset_right = -10.0
	btn.offset_top = 48.0
	btn.offset_bottom = 76.0
	btn.add_theme_font_size_override("font_size", 11)
	EclipseAAATheme.apply_to(btn)
	btn.pressed.connect(toggle_editor)
	layer.add_child(btn)
	add_child(layer)


func export_schema_json() -> bool:
	if not OS.is_debug_build():
		return false
	if _bound_level == null or not is_instance_valid(_bound_level):
		return false
	if _bound_level_num == 2:
		_set_status("EXPORT BLOCKED: D08 PROTECTED")
		push_warning("LiveLevelEditor: export blocked for protected level 2")
		return false
	var base: Dictionary = LevelJsonApplier.load_level_json(_bound_level_num)
	if base.is_empty():
		save_layout()
		_set_status("NO BASE SCHEMA JSON")
		return false
	# Merge live overrides/spawns into schema v1 copy strictly client-side.
	var props_arr: Array = (base.get("props", []) as Array).duplicate(true)
	for rel_key: Variant in _overrides.keys():
		var rel: String = str(rel_key)
		var ov: Dictionary = _overrides[rel_key] as Dictionary
		var pos: Array = ov.get("pos", [0.0, 0.0, 0.0]) as Array
		var rot: Array = ov.get("rot_deg", [0.0, 0.0, 0.0]) as Array
		var scl: Array = ov.get("scale", [1.0, 1.0, 1.0]) as Array
		var matched: bool = false
		for pi: int in props_arr.size():
			if str((props_arr[pi] as Dictionary).get("id", "")) == rel:
				var pd: Dictionary = props_arr[pi] as Dictionary
				pd["x"] = float(pos[0]); pd["y"] = float(pos[1]); pd["z"] = float(pos[2])
				pd["rot_y_deg"] = float(rot[1]); pd["scale"] = float(scl[0])
				pd["flip_h"] = bool(ov.get("flip_h", false))
				pd["priority"] = int(ov.get("priority", 0))
				pd["behavior"] = ov.get("behavior", {})
				matched = true
				break
		if not matched:
			for en_item: Variant in (base.get("enemies", []) as Array):
				if en_item is Dictionary and str((en_item as Dictionary).get("id", "")) == rel:
					var ed: Dictionary = en_item as Dictionary
					ed["x"] = float(pos[0]); ed["y"] = float(pos[1]); ed["z"] = float(pos[2])
					break
	for sp_d: Dictionary in _spawns:
		var sp_pos: Array = sp_d.get("pos", [0.0, 0.0, -1.5]) as Array
		var sp_rot: Array = sp_d.get("rot_deg", [0.0, 0.0, 0.0]) as Array
		var sp_scl: Array = sp_d.get("scale", [1.0, 1.0, 1.0]) as Array
		props_arr.append({
			"id": "Geometry/CustomProps/" + str(sp_d.get("name", "CustomProp")),
			"prop_id": str(sp_d.get("tex", "")).get_file().get_basename(),
			"x": float(sp_pos[0]), "y": float(sp_pos[1]), "z": float(sp_pos[2]),
			"rot_y_deg": float(sp_rot[1]), "priority": int(sp_d.get("priority", 0)),
			"scale": float(sp_scl[0]), "flip_h": bool(sp_d.get("flip_h", false)),
			"grounded_to_floor": false, "airborne": true, "tint_hex": "#FFFFFF",
			"note": "Exported from live editor",
			"behavior": sp_d.get("behavior", {}),
		})
	base["props"] = props_arr
	var json_str: String = JSON.stringify(base, "  ") + "\n"
	if OS.has_feature("web"):
		var ls_key: String = "jashu_level_override_l%02d" % _bound_level_num
		var fname: String = "s1_l%02d.json" % _bound_level_num
		var safe_json: String = (
			json_str
			.replace("\\", "\\\\")
			.replace("'", "\\'")
			.replace("\r", "\\r")
			.replace("\n", "\\n")
			.replace("\u2028", "\\u2028")
			.replace("\u2029", "\\u2029")
		)
		JavaScriptBridge.eval("window.localStorage.setItem('%s','%s');(function(){var b=new Blob(['%s'],{type:'application/json'});var a=document.createElement('a');a.href=URL.createObjectURL(b);a.download='%s';a.click();URL.revokeObjectURL(a.href);})();" % [ls_key, safe_json, safe_json, fname])
		_set_status("EXPORTED " + fname + " (WEB)")
		return true
	var out_p: String = "res://data/levels/s1_l%02d.json" % _bound_level_num
	var written: String = _write_json_safe(out_p, json_str)
	_set_status("EXPORTED " + written.get_file() if not written.is_empty() else "EXPORT FAILED")
	return not written.is_empty()


func clear_web_local_override() -> void:
	if OS.has_feature("web") and _bound_level_num > 0:
		JavaScriptBridge.eval("window.localStorage.removeItem('jashu_level_override_l%02d');" % _bound_level_num)
		_set_status("CLEARED LOCAL PREVIEW")


func import_web_json() -> void:
	if not OS.has_feature("web") or _bound_level_num <= 0:
		load_layout()
		return
	var ls_key: String = "jashu_level_override_l%02d" % _bound_level_num
	JavaScriptBridge.eval("(function(){var i=document.createElement('input');i.type='file';i.accept='.json';i.onchange=function(e){var f=e.target.files[0];if(!f)return;var r=new FileReader();r.onload=function(){try{var d=JSON.parse(r.result);if(d&&d.schema_version===1){window.localStorage.setItem('%s',r.result);window.location.reload();}}catch(err){console.error(err);}};r.readAsText(f);};i.click();})();" % ls_key)
	_set_status("PICK s1_l%02d.json" % _bound_level_num)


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
	if not OS.is_debug_build():
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_F9:
			toggle_editor()
			get_viewport().set_input_as_handled()
			return
		if not is_open or _is_typing_in_input():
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
	if not OS.is_debug_build():
		return
	var cur: Node = get_tree().current_scene
	if cur == null or _is_ignored_scene(cur) or is_open:
		return
	_ensure_ui()
	_refresh_prop_catalog()
	_bind_to_level(cur)
	is_open = true
	_prev_paused = get_tree().paused
	if _pause_ai:
		get_tree().paused = true
	_save_camera_baseline()
	_fit_panel_to_viewport()
	_canvas.visible = true
	_sync_all_behavior_visibility(true)
	_ensure_gizmo()
	_sync_ui_from_selection()
	_set_status("READY - CLICK PROP OR DRAG")


func close_editor() -> void:
	if not is_open:
		return
	is_open = false
	_dragging_prop = false
	_panning_cam = false
	_sync_all_behavior_visibility(false)
	_restore_camera_baseline()
	_destroy_gizmo()
	if _canvas != null:
		_canvas.visible = false
	get_tree().paused = _prev_paused


func bind_level_for_edit(level_root: Node, level_num: int = -1) -> void:
	_bind_to_level(level_root, level_num)


func get_panel_rect() -> Rect2:
	if _panel != null and is_instance_valid(_panel):
		return _panel.get_global_rect()
	return Rect2()


func get_preview_texture() -> Texture2D:
	if _prop_preview != null:
		return _prop_preview.texture
	return null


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
	return "%s/%s.json" % [LAYOUT_DIR_RES, get_layout_key(level_root, level_num)]


func select_node(node: Node3D) -> void:
	if node != null and is_instance_valid(node) and _is_editable_node(node):
		selected_node = node
		_cache_original(node)
	else:
		selected_node = null
	_sync_ui_from_selection()
	_sync_gizmo()


func apply_transform_edit(pos: Vector3, rot_deg: Vector3, scl: Vector3, flip_h: bool, priority: int = -999) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	var clamped_scl := Vector3(maxf(0.05, scl.x), maxf(0.05, scl.y), maxf(0.05, scl.z))
	selected_node.position = pos
	selected_node.rotation_degrees = rot_deg
	selected_node.scale = clamped_scl
	_set_node_flip_h(selected_node, flip_h)
	if priority != -999:
		_set_node_priority(selected_node, priority)
	var bh: PropBehavior = selected_node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if bh != null:
		bh.update_base()
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()


func apply_layer_order(target_z: float, priority: int) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	selected_node.position.z = snappedf(target_z, 0.05)
	_set_node_priority(selected_node, priority)
	var bh: PropBehavior = selected_node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if bh != null:
		bh.update_base()
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()


func apply_behavior_edit(cfg: Dictionary) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	_attach_or_update_behavior(selected_node, cfg, true)
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_set_status("BEHAVIOR: " + str(cfg.get("mode", "static")).to_upper())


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
		"priority": 0,
		"behavior": PropBehavior.default_config(),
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
	var cur_prio: int = _get_node_priority(selected_node)
	var cur_beh: Dictionary = _get_node_behavior(selected_node)
	if idx >= 0:
		var src: Dictionary = _spawns[idx]
		var dup: Sprite3D = spawn_prop(str(src.get("tex", "")), selected_node.position + Vector3(1.2, 0.0, 0.0))
		if dup != null:
			dup.rotation_degrees = selected_node.rotation_degrees
			dup.scale = selected_node.scale
			dup.flip_h = _get_node_flip_h(selected_node)
			_set_node_priority(dup, cur_prio)
			_attach_or_update_behavior(dup, cur_beh, true)
			_record_node_state(dup)
			_set_status("DUPLICATED " + dup.name)
		return dup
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
				_set_node_priority(dup2, cur_prio)
				_attach_or_update_behavior(dup2, cur_beh, true)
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
	_restore_draft_state(_undo_stack.pop_back())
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
		var target: Node3D = level_root.get_node_or_null(str(rel_key)) as Node3D
		if target != null:
			_apply_entry_to_node(target, ovr[rel_key] as Dictionary)
	for rel_del: String in _to_str_array(data.get("deletions", [])):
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
	for rel_key: Variant in _orig_cache.keys():
		var node: Node3D = _bound_level.get_node_or_null(str(rel_key)) as Node3D
		if node == null or _is_custom_spawn(node):
			continue
		var orig: Dictionary = _orig_cache[rel_key] as Dictionary
		node.position = orig["pos"] as Vector3
		node.rotation_degrees = orig["rot_deg"] as Vector3
		node.scale = orig["scale"] as Vector3
		_set_node_flip_h(node, bool(orig["flip_h"]))
		_set_node_priority(node, int(orig["priority"]))
		_attach_or_update_behavior(node, orig["behavior"] as Dictionary, true)
		_set_node_deleted(node, false)
	_overrides = (state.get("overrides", {}) as Dictionary).duplicate(true)
	_deletions = _to_str_array(state.get("deletions", []))
	_spawns = _to_dict_array(state.get("spawns", []))
	for rel_key2: Variant in _overrides.keys():
		var target: Node3D = _bound_level.get_node_or_null(str(rel_key2)) as Node3D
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
	var entry_fields: Dictionary = {
		"pos": _v3_arr(node.position),
		"rot_deg": _v3_arr(node.rotation_degrees),
		"scale": _v3_arr(node.scale),
		"flip_h": _get_node_flip_h(node),
		"priority": _get_node_priority(node),
		"behavior": _get_node_behavior(node),
	}
	if _is_custom_spawn(node):
		var s_idx: int = _find_spawn_index(node.name)
		if s_idx >= 0:
			for k: String in entry_fields.keys():
				_spawns[s_idx][k] = entry_fields[k]
		return
	var rel: String = _rel_path(_bound_level, node)
	if not rel.is_empty():
		_overrides[rel] = entry_fields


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
		"priority": _get_node_priority(node),
		"behavior": _get_node_behavior(node),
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
	if entry.has("priority"):
		_set_node_priority(node, int(entry["priority"]))
	if entry.has("behavior") and entry["behavior"] is Dictionary:
		_attach_or_update_behavior(node, entry["behavior"] as Dictionary, true)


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
	parent.add_child(sp)
	_apply_entry_to_node(sp, entry)
	return sp


func _attach_or_update_behavior(node: Node3D, cfg: Dictionary, capture_base: bool) -> void:
	var existing: PropBehavior = node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if PropBehavior.is_default_config(cfg):
		if existing != null:
			existing.configure(cfg, is_open, false)
			existing.queue_free()
		return
	if existing == null:
		existing = PropBehavior.new()
		existing.name = BEHAVIOR_NODE_NAME
		node.add_child(existing)
	existing.configure(cfg, is_open, capture_base)


func _get_node_behavior(node: Node3D) -> Dictionary:
	var bh: PropBehavior = node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if bh != null:
		return bh.get_config()
	return PropBehavior.default_config()


func _sync_all_behavior_visibility(editor_open: bool) -> void:
	if _bound_level == null or not is_instance_valid(_bound_level):
		return
	for n: Node in _bound_level.find_children(BEHAVIOR_NODE_NAME, "Node", true, false):
		if n is PropBehavior:
			(n as PropBehavior).apply_editor_visibility(editor_open)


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


func _get_node_priority(node: Node3D) -> int:
	var sp: SpriteBase3D = _get_sprite_target(node)
	if sp != null:
		return sp.render_priority
	if node.has_meta(&"editor_priority"):
		return int(node.get_meta(&"editor_priority"))
	return 0


func _set_node_priority(node: Node3D, prio: int) -> void:
	var p: int = clampi(prio, -10, 20)
	node.set_meta(&"editor_priority", p)
	var sp: SpriteBase3D = _get_sprite_target(node)
	if sp != null:
		sp.render_priority = p
		sp.sorting_offset = float(p) * 0.25
		# Transparent alpha mode lets render_priority reliably sort in front of overlapping sprites.
		if sp is Sprite3D and p != 0:
			(sp as Sprite3D).transparent = true
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).sorting_offset = float(p) * 0.25


func _snap_node_to_floor(node: Node3D, record_undo: bool = true) -> void:
	if node == null or not is_instance_valid(node):
		return
	var w3d: World3D = node.get_world_3d()
	if w3d == null:
		return
	var origin: Vector3 = node.global_position + Vector3(0.0, 2.0, 0.0)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3(0.0, -18.0, 0.0), 1)
	query.collide_with_areas = false
	var hit: Dictionary = w3d.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		_set_status("NO FLOOR BELOW")
		return
	if record_undo:
		_push_undo()
		_cache_original(node)
	var floor_y: float = (hit["position"] as Vector3).y
	node.position.y += (floor_y + _estimate_half_height(node)) - node.global_position.y
	var bh: PropBehavior = node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if bh != null:
		bh.update_base()
	_record_node_state(node)
	_sync_ui_from_selection()
	_sync_gizmo()
	_set_status("SNAPPED Y=%.2f" % floor_y)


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
				_drag_mode = &"rot_y" if mb.ctrl_pressed else (&"z" if mb.shift_pressed else &"xy")
				get_viewport().set_input_as_handled()
			else:
				select_node(null)
		elif _dragging_prop:
			_dragging_prop = false
			if selected_node != null:
				var bh: PropBehavior = selected_node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
				if bh != null:
					bh.update_base()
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
		selected_node.rotation_degrees.y = roundf(clampf(_drag_start_rot_y + delta_px.x * 0.45, -180.0, 180.0))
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
	var bh: PropBehavior = selected_node.get_node_or_null(BEHAVIOR_NODE_NAME) as PropBehavior
	if bh != null:
		bh.update_base()
	_record_node_state(selected_node)
	_sync_ui_from_selection()
	_sync_gizmo()


func _pick_at_screen(cam: Camera3D, screen_pos: Vector2) -> Node3D:
	if _bound_level == null:
		return null
	var best_node: Node3D = null
	var best_dist: float = 54.0
	for root_name: String in PICK_ROOT_NAMES:
		var r: Node = _bound_level.get_node_or_null(root_name)
		if r == null:
			continue
		for cand: Node3D in _collect_pick_candidates(r):
			if not cand.visible or cam.is_position_behind(cand.global_position):
				continue
			var d: float = cam.unproject_position(cand.global_position).distance_to(screen_pos)
			if d < best_dist:
				best_dist = d
				best_node = cand
	if best_node != null:
		return best_node
	var from: Vector3 = cam.project_ray_origin(screen_pos)
	var to: Vector3 = from + cam.project_ray_normal(screen_pos) * 140.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit: Dictionary = cam.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and hit.get("collider", null) is Node3D:
		return _resolve_pick_root(hit["collider"] as Node3D)
	return null


func _collect_pick_candidates(root_node: Node) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for ch: Node in root_node.get_children():
		if CONTAINER_NAMES.has(ch.name):
			for sub: Node in ch.get_children():
				if sub is Node3D:
					out.append(sub as Node3D)
		elif ch is Node3D:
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
	return _bound_level != null and node != null and _bound_level.is_ancestor_of(node) and _resolve_pick_root(node) != null


func _is_custom_spawn(node: Node3D) -> bool:
	return node != null and node.get_parent() != null and node.get_parent().name == CUSTOM_PROPS_NODE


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
		var prev_idx: int = maxi(0, _opt_props.selected)
		_opt_props.clear()
		for i: int in _prop_paths.size():
			var label: String = _prop_paths[i].get_file().get_basename().trim_prefix("prop_")
			_opt_props.add_item(label, i)
		if _prop_paths.size() > 0:
			var sel: int = mini(prev_idx, _prop_paths.size() - 1)
			_opt_props.select(sel)
			_update_prop_preview(sel)


func _update_prop_preview(idx: int) -> void:
	if _prop_preview == null:
		return
	if idx < 0 or idx >= _prop_paths.size():
		_prop_preview.texture = null
		return
	var p: String = _prop_paths[idx]
	if ResourceLoader.exists(p):
		_prop_preview.texture = load(p) as Texture2D
	else:
		_prop_preview.texture = null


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
		var parsed: Variant = JSON.parse_string(fa.get_as_text())
		fa.close()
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
	return get_viewport().get_camera_3d() if is_inside_tree() else null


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
	if cam != null and not _cam_override_active:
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
	return (ro + rd * t) if t > 0.0 else Vector3.INF


func _is_typing_in_input() -> bool:
	return get_viewport().gui_get_focus_owner() is LineEdit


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


func _fit_panel_to_viewport() -> void:
	if _panel == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var pw: float = clampf(floorf(vp.x * 0.24), PANEL_MIN_W, PANEL_MAX_W)
	var ph: float = maxf(220.0, vp.y - 16.0)
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = -pw - 8.0
	_panel.offset_right = -8.0
	_panel.offset_top = 8.0
	_panel.offset_bottom = 8.0 + ph


func _init_compact_styles() -> void:
	if _compact_btn_n != null:
		return
	_compact_btn_n = EclipseAAATheme.make_button_style(Color(0.055, 0.068, 0.098, 0.92), EclipseAAATheme.GOLD_MUTED, 1, 5.0, 3.0)
	_compact_btn_h = EclipseAAATheme.make_button_style(Color(0.115, 0.102, 0.075, 0.95), EclipseAAATheme.GOLD_BRIGHT, 2, 5.0, 3.0)
	_compact_btn_p = EclipseAAATheme.make_button_style(Color(0.165, 0.138, 0.082, 0.98), EclipseAAATheme.GOLD_BRIGHT, 2, 5.0, 3.0)
	_compact_danger_n = EclipseAAATheme.make_button_style(Color(0.14, 0.045, 0.05, 0.92), EclipseAAATheme.CRIMSON, 1, 5.0, 3.0)


func _ensure_ui() -> void:
	if _canvas != null and is_instance_valid(_canvas):
		return
	_init_compact_styles()
	if not _vp_connected and is_inside_tree():
		get_viewport().size_changed.connect(_fit_panel_to_viewport)
		_vp_connected = true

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
	_panel.clip_contents = true
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD, 1, 8.0, 8.0, EclipseAAATheme.OBSIDIAN_SOLID))
	_root_ctrl.add_child(_panel)
	_fit_panel_to_viewport()

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.clip_contents = true
	_panel.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	scroll.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 4)
	vb.add_child(hdr)
	_lbl_title = Label.new()
	_lbl_title.text = "EDITOR [F9]"
	_lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	EclipseAAATheme.style_header(_lbl_title, 13, EclipseAAATheme.GOLD_BRIGHT)
	hdr.add_child(_lbl_title)

	_btn_pause_ai = _make_btn("AI: PAUSE", func() -> void:
		_pause_ai = not _pause_ai
		get_tree().paused = _pause_ai
		_btn_pause_ai.text = "AI: PAUSE" if _pause_ai else "AI: LIVE"
	)
	hdr.add_child(_btn_pause_ai)
	hdr.add_child(_make_btn("X", close_editor))

	var hint := Label.new()
	hint.text = "Drag:XY Shift:Z Ctrl:RotY RMB:Pan"
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vb.add_child(hint)
	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))

	_lbl_sel = Label.new()
	_lbl_sel.text = "Selected: NONE"
	_lbl_sel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_sel.add_theme_font_size_override("font_size", 10)
	_lbl_sel.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	vb.add_child(_lbl_sel)

	var p_row: Array[SpinBox] = _add_vec3_row(vb, "POS", -500.0, 500.0, 0.05)
	_sb_px = p_row[0]; _sb_py = p_row[1]; _sb_pz = p_row[2]

	# Draw Order / Bring In Front controls
	var layer_lbl := Label.new()
	layer_lbl.text = "DEPTH & LAYER ORDER"
	layer_lbl.add_theme_font_size_override("font_size", 10)
	layer_lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
	vb.add_child(layer_lbl)

	var z_row := HBoxContainer.new()
	z_row.add_theme_constant_override("separation", 3)
	vb.add_child(z_row)
	var b_bk: Button = _make_btn("BACK", func() -> void:
		if selected_node != null:
			apply_layer_order(-1.8, -2)
	)
	var b_zm: Button = _make_btn("Z-", func() -> void:
		if selected_node != null:
			apply_layer_order(selected_node.position.z - 0.35, _get_node_priority(selected_node) - 1)
	)
	var b_zp: Button = _make_btn("Z+", func() -> void:
		if selected_node != null:
			apply_layer_order(selected_node.position.z + 0.35, _get_node_priority(selected_node) + 1)
	)
	var b_fr: Button = _make_btn("FRONT", func() -> void:
		if selected_node != null:
			apply_layer_order(1.35, 4)
	)
	for bb: Button in [b_bk, b_zm, b_zp, b_fr]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		z_row.add_child(bb)

	var prio_row := HBoxContainer.new()
	prio_row.add_theme_constant_override("separation", 4)
	vb.add_child(prio_row)
	var prio_lbl := Label.new()
	prio_lbl.text = "Priority"
	prio_lbl.add_theme_font_size_override("font_size", 10)
	prio_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prio_row.add_child(prio_lbl)
	_sb_prio = _make_compact_spin(-10.0, 20.0, 1.0)
	_sb_prio.custom_minimum_size = Vector2(78.0, 24.0)
	_sb_prio.value_changed.connect(_on_spinbox_changed)
	prio_row.add_child(_sb_prio)

	var r_row: Array[SpinBox] = _add_vec3_row(vb, "ROT°", -180.0, 180.0, 1.0)
	_sb_rx = r_row[0]; _sb_ry = r_row[1]; _sb_rz = r_row[2]

	var ang_row := HBoxContainer.new()
	ang_row.add_theme_constant_override("separation", 3)
	vb.add_child(ang_row)
	for ang: int in [-35, 0, 35, 90]:
		var btn_a: Button = _make_btn("%+d°" % ang if ang != 0 else "0°", func() -> void:
			if selected_node != null:
				_sb_ry.value = float(ang)
				_on_spinbox_changed(0.0)
		)
		btn_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ang_row.add_child(btn_a)

	var s_row: Array[SpinBox] = _add_vec3_row(vb, "SCALE", 0.05, 20.0, 0.05)
	_sb_sx = s_row[0]; _sb_sy = s_row[1]; _sb_sz = s_row[2]

	var uni_row := HBoxContainer.new()
	uni_row.add_theme_constant_override("separation", 3)
	vb.add_child(uni_row)
	var b_sm: Button = _make_btn("S-", func() -> void: _scale_uniform(0.9))
	var b_lg: Button = _make_btn("S+", func() -> void: _scale_uniform(1.1))
	var b_fl: Button = _make_btn("FLIP", _flip_selected)
	var b_sn: Button = _make_btn("SNAP", func() -> void: _snap_node_to_floor(selected_node, true))
	for ub: Button in [b_sm, b_lg, b_fl, b_sn]:
		ub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		uni_row.add_child(ub)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 3)
	vb.add_child(act_row)
	var b_dup: Button = _make_btn("DUP", duplicate_selected)
	var b_del: Button = _make_btn("DEL", delete_selected, true)
	var b_und: Button = _make_btn("UNDO", undo)
	for bb: Button in [b_dup, b_del, b_und]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act_row.add_child(bb)

	# Object Behavior Section
	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))
	var beh_lbl := Label.new()
	beh_lbl.text = "OBJECT BEHAVIOR"
	EclipseAAATheme.style_header(beh_lbl, 11, EclipseAAATheme.GOLD)
	vb.add_child(beh_lbl)

	_opt_beh = OptionButton.new()
	_opt_beh.fit_to_longest_item = false
	_opt_beh.clip_text = true
	_opt_beh.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_opt_beh.custom_minimum_size = Vector2(0.0, 24.0)
	_opt_beh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_opt_beh.add_theme_font_size_override("font_size", 11)
	for i: int in PropBehavior.BEHAVIOR_MODES.size():
		_opt_beh.add_item(PropBehavior.BEHAVIOR_MODES[i].replace("_", " ").to_upper(), i)
	_opt_beh.item_selected.connect(func(_idx: int) -> void: _on_behavior_ui_changed())
	vb.add_child(_opt_beh)

	var chk_row := HBoxContainer.new()
	chk_row.add_theme_constant_override("separation", 4)
	vb.add_child(chk_row)
	_chk_solid = CheckBox.new()
	_chk_solid.text = "Solid"
	_chk_solid.add_theme_font_size_override("font_size", 10)
	_chk_solid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chk_solid.toggled.connect(func(_on: bool) -> void: _on_behavior_ui_changed())
	chk_row.add_child(_chk_solid)
	_chk_hide_play = CheckBox.new()
	_chk_hide_play.text = "Hide Play"
	_chk_hide_play.add_theme_font_size_override("font_size", 10)
	_chk_hide_play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chk_hide_play.toggled.connect(func(_on: bool) -> void: _on_behavior_ui_changed())
	chk_row.add_child(_chk_hide_play)

	var beh_vals := HBoxContainer.new()
	beh_vals.add_theme_constant_override("separation", 2)
	vb.add_child(beh_vals)
	_sb_amp = _add_labeled_spin(beh_vals, "A", 0.05, 10.0, 0.05)
	_sb_spd = _add_labeled_spin(beh_vals, "S", 0.1, 10.0, 0.1)
	_sb_dmg = _add_labeled_spin(beh_vals, "D", 0.0, 100.0, 5.0)
	for bsb: SpinBox in [_sb_amp, _sb_spd, _sb_dmg]:
		bsb.value_changed.connect(func(_v: float) -> void: _on_behavior_ui_changed())

	# Prop Spawner with live thumbnail preview RIGHT NEXT to selector
	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))
	var sp_lbl := Label.new()
	sp_lbl.text = "PROP SPAWNER"
	EclipseAAATheme.style_header(sp_lbl, 11, EclipseAAATheme.GOLD)
	vb.add_child(sp_lbl)

	var sp_hbox := HBoxContainer.new()
	sp_hbox.add_theme_constant_override("separation", 6)
	vb.add_child(sp_hbox)

	var sp_left := VBoxContainer.new()
	sp_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_left.add_theme_constant_override("separation", 4)
	sp_hbox.add_child(sp_left)

	_opt_props = OptionButton.new()
	_opt_props.fit_to_longest_item = false
	_opt_props.clip_text = true
	_opt_props.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_opt_props.custom_minimum_size = Vector2(0.0, 26.0)
	_opt_props.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_opt_props.add_theme_font_size_override("font_size", 11)
	_opt_props.item_selected.connect(_update_prop_preview)
	sp_left.add_child(_opt_props)

	var b_spawn: Button = _make_btn("SPAWN PROP", func() -> void:
		if _opt_props == null or _opt_props.selected < 0 or _opt_props.selected >= _prop_paths.size():
			return
		spawn_prop(_prop_paths[_opt_props.selected])
	)
	sp_left.add_child(b_spawn)

	var prev_frame := PanelContainer.new()
	prev_frame.custom_minimum_size = Vector2(68.0, 68.0)
	prev_frame.size_flags_horizontal = Control.SIZE_SHRINK_END
	prev_frame.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD_MUTED, 1, 3.0, 3.0, EclipseAAATheme.OBSIDIAN_DEEP))
	sp_hbox.add_child(prev_frame)

	_prop_preview = TextureRect.new()
	_prop_preview.custom_minimum_size = Vector2(60.0, 60.0)
	_prop_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prop_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prop_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prev_frame.add_child(_prop_preview)

	_refresh_prop_catalog()

	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.55))
	var io_lbl := Label.new()
	io_lbl.text = "LAYOUT JSON"
	EclipseAAATheme.style_header(io_lbl, 11, EclipseAAATheme.GOLD)
	vb.add_child(io_lbl)

	_lbl_path = Label.new()
	_lbl_path.text = "res://custom_layouts/..."
	_lbl_path.add_theme_font_size_override("font_size", 10)
	_lbl_path.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	_lbl_path.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	vb.add_child(_lbl_path)

	var io_row := HBoxContainer.new()
	io_row.add_theme_constant_override("separation", 3)
	vb.add_child(io_row)
	var b_save: Button = _make_btn("SAVE", func() -> void: save_layout())
	var b_load: Button = _make_btn("LOAD", func() -> void: load_layout())
	var b_rst: Button = _make_btn("RESET", reset_layout_draft, true)
	for bb: Button in [b_save, b_load, b_rst]:
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		io_row.add_child(bb)

	var web_row := HBoxContainer.new()
	web_row.add_theme_constant_override("separation", 3)
	vb.add_child(web_row)
	var b_exp: Button = _make_btn("EXPORT", func() -> void: export_schema_json())
	b_exp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	web_row.add_child(b_exp)
	if OS.has_feature("web"):
		var b_imp: Button = _make_btn("IMPORT", import_web_json)
		b_imp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		web_row.add_child(b_imp)
		var b_clr: Button = _make_btn("CLR", clear_web_local_override, true)
		b_clr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		web_row.add_child(b_clr)

	_lbl_status = Label.new()
	_lbl_status.text = "READY"
	_lbl_status.add_theme_font_size_override("font_size", 10)
	_lbl_status.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
	_lbl_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_lbl_status)


func _make_compact_spin(min_v: float, max_v: float, step_v: float) -> SpinBox:
	var sb := SpinBox.new()
	sb.min_value = min_v
	sb.max_value = max_v
	sb.step = step_v
	sb.custom_minimum_size = Vector2(0.0, 24.0)
	sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var le: LineEdit = sb.get_line_edit()
	if le != null:
		le.custom_minimum_size = Vector2(28.0, 0.0)
		le.expand_to_text_length = false
		le.add_theme_font_size_override("font_size", 10)
	return sb


func _add_labeled_spin(row: HBoxContainer, tag: String, min_v: float, max_v: float, step_v: float) -> SpinBox:
	var lbl := Label.new()
	lbl.text = tag
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD_MUTED)
	row.add_child(lbl)
	var sb: SpinBox = _make_compact_spin(min_v, max_v, step_v)
	row.add_child(sb)
	return sb


func _add_vec3_row(parent: VBoxContainer, label_txt: String, min_v: float, max_v: float, step_v: float) -> Array[SpinBox]:
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
	parent.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	var out: Array[SpinBox] = []
	for axis: String in ["X", "Y", "Z"]:
		var sb: SpinBox = _add_labeled_spin(row, axis, min_v, max_v, step_v)
		sb.value_changed.connect(_on_spinbox_changed)
		out.append(sb)
	return out


func _make_btn(txt: String, cb: Callable, danger: bool = false) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_stylebox_override("normal", _compact_danger_n if danger else _compact_btn_n)
	b.add_theme_stylebox_override("hover", _compact_btn_h)
	b.add_theme_stylebox_override("pressed", _compact_btn_p)
	b.add_theme_stylebox_override("focus", _compact_btn_n)
	b.custom_minimum_size = Vector2(0.0, 24.0)
	b.clip_text = true
	b.pressed.connect(cb)
	return b


func _on_spinbox_changed(_val: float) -> void:
	if _syncing_ui or selected_node == null or not is_instance_valid(selected_node):
		return
	apply_transform_edit(
		Vector3(_sb_px.value, _sb_py.value, _sb_pz.value),
		Vector3(_sb_rx.value, _sb_ry.value, _sb_rz.value),
		Vector3(_sb_sx.value, _sb_sy.value, _sb_sz.value),
		_get_node_flip_h(selected_node),
		int(_sb_prio.value)
	)


func _on_behavior_ui_changed() -> void:
	if _syncing_ui or selected_node == null or not is_instance_valid(selected_node):
		return
	var m_idx: int = clampi(_opt_beh.selected, 0, PropBehavior.BEHAVIOR_MODES.size() - 1)
	apply_behavior_edit({
		"mode": PropBehavior.BEHAVIOR_MODES[m_idx],
		"solid": _chk_solid.button_pressed,
		"hidden_in_play": _chk_hide_play.button_pressed,
		"amp": _sb_amp.value,
		"speed": _sb_spd.value,
		"damage": int(_sb_dmg.value),
	})


func _scale_uniform(mult: float) -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	apply_transform_edit(
		selected_node.position,
		selected_node.rotation_degrees,
		selected_node.scale * mult,
		_get_node_flip_h(selected_node),
		_get_node_priority(selected_node)
	)


func _flip_selected() -> void:
	if selected_node == null or not is_instance_valid(selected_node):
		return
	_push_undo()
	_cache_original(selected_node)
	_set_node_flip_h(selected_node, not _get_node_flip_h(selected_node))
	_record_node_state(selected_node)
	_set_status("FLIPPED " + selected_node.name)


func _sync_ui_from_selection() -> void:
	if _lbl_sel == null:
		return
	_syncing_ui = true
	if selected_node == null or not is_instance_valid(selected_node):
		_lbl_sel.text = "Selected: NONE"
		_sb_px.value = 0.0; _sb_py.value = 0.0; _sb_pz.value = 0.0
		_sb_rx.value = 0.0; _sb_ry.value = 0.0; _sb_rz.value = 0.0
		_sb_sx.value = 1.0; _sb_sy.value = 1.0; _sb_sz.value = 1.0
		_sb_prio.value = 0.0
		_opt_beh.select(0)
		_chk_solid.button_pressed = false
		_chk_hide_play.button_pressed = false
		_sb_amp.value = 0.45; _sb_spd.value = 1.8; _sb_dmg.value = 10.0
	else:
		_lbl_sel.text = "%s\n(%s)" % [_rel_path(_bound_level, selected_node), selected_node.get_class()]
		_sb_px.value = selected_node.position.x
		_sb_py.value = selected_node.position.y
		_sb_pz.value = selected_node.position.z
		_sb_rx.value = selected_node.rotation_degrees.x
		_sb_ry.value = selected_node.rotation_degrees.y
		_sb_rz.value = selected_node.rotation_degrees.z
		_sb_sx.value = selected_node.scale.x
		_sb_sy.value = selected_node.scale.y
		_sb_sz.value = selected_node.scale.z
		_sb_prio.value = float(_get_node_priority(selected_node))
		var bcfg: Dictionary = _get_node_behavior(selected_node)
		var m_idx: int = maxi(0, PropBehavior.BEHAVIOR_MODES.find(str(bcfg.get("mode", "static"))))
		_opt_beh.select(m_idx)
		_chk_solid.button_pressed = bool(bcfg.get("solid", false))
		_chk_hide_play.button_pressed = bool(bcfg.get("hidden_in_play", false))
		_sb_amp.value = float(bcfg.get("amp", 0.45))
		_sb_spd.value = float(bcfg.get("speed", 1.8))
		_sb_dmg.value = float(bcfg.get("damage", 10))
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
	return Vector3(float(a[0]), float(a[1]), float(a[2])) if a.size() >= 3 else Vector3.ZERO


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
