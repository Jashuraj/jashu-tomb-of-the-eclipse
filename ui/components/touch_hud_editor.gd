class_name TouchHudEditor
extends CanvasLayer
## Interactive drag-and-drop editor for mobile/APK touch HUD controls (DPAD + all action buttons).
## Persists normalized coordinates, scale, and opacity per control in SaveManager settings["touch_layout"].

signal saved(layout: Dictionary)
signal closed()

const CONTROL_DEFS: Array[Dictionary] = [
	{"id": "dpad", "label": "DPAD", "kind": "dpad", "base_size": Vector2(180.0, 84.0), "nx": 0.088, "ny": 0.900, "icon": ""},
	{"id": "btn_jump", "label": "JUMP", "kind": "circle", "base_size": Vector2(62.0, 62.0), "nx": 0.964, "ny": 0.692, "icon": "res://assets/sprites/ui/icon_jump.png"},
	{"id": "btn_sword", "label": "SLASH", "kind": "circle", "base_size": Vector2(62.0, 62.0), "nx": 0.903, "ny": 0.703, "icon": "res://assets/sprites/ui/icon_sword.png"},
	{"id": "btn_parry", "label": "PARRY", "kind": "circle", "base_size": Vector2(60.0, 60.0), "nx": 0.841, "ny": 0.744, "icon": "res://assets/sprites/ui/icon_parry.png"},
	{"id": "btn_shoot", "label": "SHOOT", "kind": "circle", "base_size": Vector2(62.0, 62.0), "nx": 0.964, "ny": 0.797, "icon": "res://assets/sprites/ui/icon_shoot.png"},
	{"id": "btn_dodge", "label": "DODGE", "kind": "circle", "base_size": Vector2(62.0, 62.0), "nx": 0.900, "ny": 0.814, "icon": "res://assets/sprites/ui/icon_dodge.png"},
	{"id": "btn_craft", "label": "CRAFT", "kind": "circle", "base_size": Vector2(60.0, 60.0), "nx": 0.827, "ny": 0.922, "icon": "res://assets/sprites/ui/icon_craft.png"},
	{"id": "btn_cycle_power", "label": "CYCLE", "kind": "circle", "base_size": Vector2(62.0, 62.0), "nx": 0.889, "ny": 0.924, "icon": ""},
	{"id": "btn_power", "label": "POWER", "kind": "circle", "base_size": Vector2(76.0, 76.0), "nx": 0.957, "ny": 0.922, "icon": "res://assets/sprites/ui/icon_mind_power.png"},
	{"id": "btn_tgt_prev", "label": "< TGT", "kind": "pill", "base_size": Vector2(54.0, 32.0), "nx": 0.922, "ny": 0.610, "icon": ""},
	{"id": "btn_tgt_next", "label": "TGT >", "kind": "pill", "base_size": Vector2(54.0, 32.0), "nx": 0.969, "ny": 0.610, "icon": ""},
]

var _canvas: Control = null
var _toolbar: PanelContainer = null
var _selected_lbl: Label = null
var _size_slider: HSlider = null
var _size_val: Label = null
var _op_slider: HSlider = null
var _op_val: Label = null
var _bar_pos_btn: Button = null
var _bar_at_top: bool = true

var _working_layout: Dictionary = {}
var _selected_id: String = "dpad"
var _dragging_id: String = ""
var _drag_finger: int = -1
var _drag_offset: Vector2 = Vector2.ZERO
var _mouse_dragging: bool = false
var _icons: Dictionary = {}


static func get_default_entry(ctrl_id: String) -> Dictionary:
	for d: Dictionary in CONTROL_DEFS:
		if str(d["id"]) == ctrl_id:
			return {
				"nx": float(d["nx"]),
				"ny": float(d["ny"]),
				"scale": 1.0,
				"opacity": float(SaveManager.get_settings().get("touch_opacity", 0.78)),
			}
	return {"nx": 0.5, "ny": 0.5, "scale": 1.0, "opacity": 0.85}


static func get_valid_ids() -> Array[String]:
	var ids: Array[String] = []
	for d: Dictionary in CONTROL_DEFS:
		ids.append(str(d["id"]))
	return ids


class _EditorCanvas extends Control:
	var owner_editor: TouchHudEditor = null

	func _draw() -> void:
		if owner_editor == null:
			return
		owner_editor._draw_editor_canvas(self)

	func _gui_input(event: InputEvent) -> void:
		if owner_editor != null:
			owner_editor._handle_canvas_input(event)


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_icons()
	_init_working_layout()
	_build_ui()
	_sync_toolbar_to_selected()
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.size_changed.connect(_on_vp_resized)


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_vp_resized):
		vp.size_changed.disconnect(_on_vp_resized)


func _load_icons() -> void:
	for d: Dictionary in CONTROL_DEFS:
		var ip: String = str(d.get("icon", ""))
		if not ip.is_empty() and ResourceLoader.exists(ip):
			_icons[str(d["id"])] = load(ip) as Texture2D


func _init_working_layout() -> void:
	var s: Dictionary = SaveManager.get_settings()
	var existing: Variant = s.get("touch_layout", {})
	var base_sc: float = clampf(float(s.get("touch_scale", 1.0)), 0.75, 1.35)
	var base_op: float = clampf(float(s.get("touch_opacity", 0.78)), 0.30, 1.0)
	_working_layout = {}
	for d: Dictionary in CONTROL_DEFS:
		var cid: String = str(d["id"])
		var entry: Dictionary = {
			"nx": float(d["nx"]),
			"ny": float(d["ny"]),
			"scale": base_sc,
			"opacity": base_op,
		}
		if typeof(existing) == TYPE_DICTIONARY and (existing as Dictionary).has(cid):
			var raw: Variant = (existing as Dictionary)[cid]
			if typeof(raw) == TYPE_DICTIONARY:
				var rd: Dictionary = raw
				entry["nx"] = clampf(float(rd.get("nx", entry["nx"])), 0.05, 0.95)
				entry["ny"] = clampf(float(rd.get("ny", entry["ny"])), 0.08, 0.95)
				entry["scale"] = clampf(float(rd.get("scale", entry["scale"])), 0.60, 1.60)
				entry["opacity"] = clampf(float(rd.get("opacity", entry["opacity"])), 0.25, 1.0)
		_working_layout[cid] = entry


func _build_ui() -> void:
	var root := Control.new()
	root.name = "EditorRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	EclipseAAATheme.apply_to(root)

	_canvas = _EditorCanvas.new()
	_canvas.name = "EditorCanvas"
	_canvas.owner_editor = self
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_canvas)

	_toolbar = PanelContainer.new()
	_toolbar.name = "EditorToolbar"
	_toolbar.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.032, 0.025, 0.019, 0.94)
	sb.border_color = Color(0.86, 0.68, 0.32, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 16
	_toolbar.add_theme_stylebox_override("panel", sb)
	root.add_child(_toolbar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_toolbar.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 14)
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "EDIT TOUCH HUD"
	EclipseAAATheme.style_header(title, 15, EclipseAAATheme.GOLD_BRIGHT)
	top_row.add_child(title)

	_selected_lbl = Label.new()
	_selected_lbl.text = "SELECTED: DPAD"
	_selected_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	EclipseAAATheme.style_header(_selected_lbl, 13, EclipseAAATheme.IVORY)
	top_row.add_child(_selected_lbl)

	_bar_pos_btn = Button.new()
	_bar_pos_btn.text = "BAR -> BOTTOM"
	_bar_pos_btn.custom_minimum_size = Vector2(126.0, 30.0)
	_bar_pos_btn.pressed.connect(_toggle_bar_position)
	top_row.add_child(_bar_pos_btn)

	var hint := Label.new()
	hint.text = "DRAG DPAD OR ANY BUTTON  •  TAP TO SELECT & RESIZE"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vbox.add_child(hint)

	var sliders := HBoxContainer.new()
	sliders.add_theme_constant_override("separation", 14)
	vbox.add_child(sliders)

	var sz_lbl := Label.new()
	sz_lbl.text = "SIZE"
	sz_lbl.add_theme_font_size_override("font_size", 12)
	sliders.add_child(sz_lbl)

	_size_slider = HSlider.new()
	_size_slider.min_value = 0.60
	_size_slider.max_value = 1.60
	_size_slider.step = 0.05
	_size_slider.value = 1.0
	_size_slider.custom_minimum_size = Vector2(150.0, 26.0)
	_size_slider.value_changed.connect(_on_size_changed)
	sliders.add_child(_size_slider)

	_size_val = Label.new()
	_size_val.custom_minimum_size = Vector2(46.0, 0.0)
	_size_val.text = "1.00x"
	_size_val.add_theme_font_size_override("font_size", 12)
	sliders.add_child(_size_val)

	var op_lbl := Label.new()
	op_lbl.text = "OPACITY"
	op_lbl.add_theme_font_size_override("font_size", 12)
	sliders.add_child(op_lbl)

	_op_slider = HSlider.new()
	_op_slider.min_value = 0.25
	_op_slider.max_value = 1.00
	_op_slider.step = 0.05
	_op_slider.value = 0.78
	_op_slider.custom_minimum_size = Vector2(150.0, 26.0)
	_op_slider.value_changed.connect(_on_opacity_changed)
	sliders.add_child(_op_slider)

	_op_val = Label.new()
	_op_val.custom_minimum_size = Vector2(42.0, 0.0)
	_op_val.text = "78%"
	_op_val.add_theme_font_size_override("font_size", 12)
	sliders.add_child(_op_val)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btns)

	var reset_btn := Button.new()
	reset_btn.text = "RESET ALL"
	reset_btn.custom_minimum_size = Vector2(124.0, 38.0)
	reset_btn.pressed.connect(_on_reset_pressed)
	btns.add_child(reset_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCEL"
	cancel_btn.custom_minimum_size = Vector2(124.0, 38.0)
	cancel_btn.pressed.connect(_on_cancel_pressed)
	btns.add_child(cancel_btn)

	var save_btn := Button.new()
	save_btn.text = "SAVE LAYOUT"
	save_btn.custom_minimum_size = Vector2(152.0, 38.0)
	EclipseAAATheme.style_primary_button(save_btn)
	save_btn.pressed.connect(_on_save_pressed)
	btns.add_child(save_btn)

	_layout_toolbar()


func _layout_toolbar() -> void:
	if _toolbar == null:
		return
	_toolbar.anchor_left = 0.5
	_toolbar.anchor_right = 0.5
	if _bar_at_top:
		_toolbar.anchor_top = 0.0
		_toolbar.anchor_bottom = 0.0
		_toolbar.offset_left = -310.0
		_toolbar.offset_right = 310.0
		_toolbar.offset_top = 18.0
		_toolbar.offset_bottom = 170.0
		_bar_pos_btn.text = "BAR -> BOTTOM"
	else:
		_toolbar.anchor_top = 1.0
		_toolbar.anchor_bottom = 1.0
		_toolbar.offset_left = -310.0
		_toolbar.offset_right = 310.0
		_toolbar.offset_top = -176.0
		_toolbar.offset_bottom = -20.0
		_bar_pos_btn.text = "BAR -> TOP"


func _toggle_bar_position() -> void:
	_bar_at_top = not _bar_at_top
	_layout_toolbar()


func _on_vp_resized() -> void:
	_layout_toolbar()
	if _canvas != null:
		_canvas.queue_redraw()


func _get_vp_size() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Vector2(1280.0, 720.0)
	var sz: Vector2 = vp.get_visible_rect().size
	return sz if sz.x > 10.0 and sz.y > 10.0 else Vector2(1280.0, 720.0)


func _get_ctrl_rect(d: Dictionary) -> Rect2:
	var vp_sz: Vector2 = _get_vp_size()
	var cid: String = str(d["id"])
	var entry: Dictionary = _working_layout.get(cid, {})
	var sc: float = clampf(float(entry.get("scale", 1.0)), 0.60, 1.60)
	var draw_sz: Vector2 = (d["base_size"] as Vector2) * sc
	var center := Vector2(float(entry.get("nx", d["nx"])) * vp_sz.x, float(entry.get("ny", d["ny"])) * vp_sz.y)
	return Rect2(center - draw_sz * 0.5, draw_sz)


func _hit_test(pt: Vector2) -> String:
	for i: int in range(CONTROL_DEFS.size() - 1, -1, -1):
		var d: Dictionary = CONTROL_DEFS[i]
		var rect: Rect2 = _get_ctrl_rect(d).grow(8.0)
		if rect.has_point(pt):
			return str(d["id"])
	return ""


func _sync_toolbar_to_selected() -> void:
	var label_txt: String = _selected_id.to_upper()
	for d: Dictionary in CONTROL_DEFS:
		if str(d["id"]) == _selected_id:
			label_txt = str(d["label"])
			break
	var entry: Dictionary = _working_layout.get(_selected_id, {})
	if _selected_lbl != null:
		_selected_lbl.text = "SELECTED: %s" % label_txt
	if _size_slider != null:
		var sc: float = clampf(float(entry.get("scale", 1.0)), 0.60, 1.60)
		_size_slider.set_value_no_signal(sc)
		_size_val.text = "%.2fx" % sc
	if _op_slider != null:
		var op: float = clampf(float(entry.get("opacity", 0.78)), 0.25, 1.0)
		_op_slider.set_value_no_signal(op)
		_op_val.text = "%d%%" % int(round(op * 100.0))
	if _canvas != null:
		_canvas.queue_redraw()


func _move_control_to(cid: String, target_center: Vector2) -> void:
	var vp_sz: Vector2 = _get_vp_size()
	var d_ref: Dictionary = {}
	for d: Dictionary in CONTROL_DEFS:
		if str(d["id"]) == cid:
			d_ref = d
			break
	if d_ref.is_empty():
		return
	var entry: Dictionary = _working_layout.get(cid, {})
	var sc: float = clampf(float(entry.get("scale", 1.0)), 0.60, 1.60)
	var half: Vector2 = (d_ref["base_size"] as Vector2) * sc * 0.5
	var cx: float = clampf(target_center.x, maxf(14.0 + half.x, vp_sz.x * 0.03), minf(vp_sz.x - 14.0 - half.x, vp_sz.x * 0.97))
	var cy: float = clampf(target_center.y, maxf(14.0 + half.y, vp_sz.y * 0.06), minf(vp_sz.y - 12.0 - half.y, vp_sz.y * 0.97))
	entry["nx"] = snappedf(cx / vp_sz.x, 0.001)
	entry["ny"] = snappedf(cy / vp_sz.y, 0.001)
	_working_layout[cid] = entry
	if _canvas != null:
		_canvas.queue_redraw()


func _handle_canvas_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed and _drag_finger == -1:
			var hit: String = _hit_test(t.position)
			if not hit.is_empty():
				_selected_id = hit
				_dragging_id = hit
				_drag_finger = t.index
				for d: Dictionary in CONTROL_DEFS:
					if str(d["id"]) == hit:
						var r: Rect2 = _get_ctrl_rect(d)
						_drag_offset = (r.position + r.size * 0.5) - t.position
						break
				_sync_toolbar_to_selected()
				_canvas.accept_event()
		elif not t.pressed and t.index == _drag_finger:
			_drag_finger = -1
			_dragging_id = ""
			_canvas.accept_event()
	elif event is InputEventScreenDrag:
		var dr: InputEventScreenDrag = event
		if dr.index == _drag_finger and not _dragging_id.is_empty():
			_move_control_to(_dragging_id, dr.position + _drag_offset)
			_canvas.accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed and _drag_finger == -1:
			var hit_m: String = _hit_test(mb.position)
			if not hit_m.is_empty():
				_selected_id = hit_m
				_dragging_id = hit_m
				_mouse_dragging = true
				for d: Dictionary in CONTROL_DEFS:
					if str(d["id"]) == hit_m:
						var rm: Rect2 = _get_ctrl_rect(d)
						_drag_offset = (rm.position + rm.size * 0.5) - mb.position
						break
				_sync_toolbar_to_selected()
				_canvas.accept_event()
		elif not mb.pressed and _mouse_dragging:
			_mouse_dragging = false
			_dragging_id = ""
			_canvas.accept_event()
	elif event is InputEventMouseMotion and _mouse_dragging and not _dragging_id.is_empty():
		var mm: InputEventMouseMotion = event
		_move_control_to(_dragging_id, mm.position + _drag_offset)
		_canvas.accept_event()


func _on_size_changed(val: float) -> void:
	var entry: Dictionary = _working_layout.get(_selected_id, {})
	entry["scale"] = snappedf(clampf(val, 0.60, 1.60), 0.05)
	_working_layout[_selected_id] = entry
	_size_val.text = "%.2fx" % float(entry["scale"])
	var c_ref: Vector2 = Vector2(float(entry.get("nx", 0.5)), float(entry.get("ny", 0.5))) * _get_vp_size()
	_move_control_to(_selected_id, c_ref)


func _on_opacity_changed(val: float) -> void:
	var entry: Dictionary = _working_layout.get(_selected_id, {})
	entry["opacity"] = snappedf(clampf(val, 0.25, 1.0), 0.05)
	_working_layout[_selected_id] = entry
	_op_val.text = "%d%%" % int(round(float(entry["opacity"]) * 100.0))
	if _canvas != null:
		_canvas.queue_redraw()


func _on_reset_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	_working_layout = {}
	for d: Dictionary in CONTROL_DEFS:
		_working_layout[str(d["id"])] = {
			"nx": float(d["nx"]),
			"ny": float(d["ny"]),
			"scale": 1.0,
			"opacity": 0.78,
		}
	_sync_toolbar_to_selected()


func _on_save_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var s: Dictionary = SaveManager.get_settings()
	s["touch_layout"] = _working_layout.duplicate(true)
	SaveManager.update_settings(s)
	saved.emit(_working_layout.duplicate(true))
	closed.emit()
	queue_free()


func _on_cancel_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()


func get_working_layout() -> Dictionary:
	return _working_layout.duplicate(true)


func set_control_entry_for_test(cid: String, nx: float, ny: float, sc: float, op: float) -> void:
	_selected_id = cid
	_working_layout[cid] = {
		"nx": clampf(nx, 0.05, 0.95),
		"ny": clampf(ny, 0.08, 0.95),
		"scale": clampf(sc, 0.60, 1.60),
		"opacity": clampf(op, 0.25, 1.0),
	}
	_sync_toolbar_to_selected()


func _draw_editor_canvas(c: Control) -> void:
	var vp_sz: Vector2 = _get_vp_size()
	c.draw_rect(Rect2(Vector2.ZERO, vp_sz), Color(0.015, 0.018, 0.025, 0.78))

	# Alignment grid (rule of thirds + safe center crosshair).
	var grid_col := Color(0.86, 0.68, 0.32, 0.14)
	c.draw_line(Vector2(vp_sz.x * 0.5, 0.0), Vector2(vp_sz.x * 0.5, vp_sz.y), grid_col, 1.0)
	c.draw_line(Vector2(0.0, vp_sz.y * 0.5), Vector2(vp_sz.x, vp_sz.y * 0.5), grid_col, 1.0)
	c.draw_line(Vector2(vp_sz.x / 3.0, 0.0), Vector2(vp_sz.x / 3.0, vp_sz.y), Color(1.0, 1.0, 1.0, 0.06), 1.0)
	c.draw_line(Vector2(vp_sz.x * 2.0 / 3.0, 0.0), Vector2(vp_sz.x * 2.0 / 3.0, vp_sz.y), Color(1.0, 1.0, 1.0, 0.06), 1.0)
	c.draw_rect(Rect2(Vector2(14.0, 12.0), vp_sz - Vector2(28.0, 24.0)), Color(0.86, 0.68, 0.32, 0.26), false, 1.2)

	var font: Font = EclipseAAATheme.get_header_font()
	for d: Dictionary in CONTROL_DEFS:
		var cid: String = str(d["id"])
		var entry: Dictionary = _working_layout.get(cid, {})
		var op: float = clampf(float(entry.get("opacity", 0.78)), 0.25, 1.0)
		var rect: Rect2 = _get_ctrl_rect(d)
		var selected: bool = (cid == _selected_id)
		var kind: String = str(d["kind"])
		var center: Vector2 = rect.position + rect.size * 0.5

		if kind == "dpad":
			var half_w: float = (rect.size.x - 10.0) * 0.5
			var lrect := Rect2(rect.position, Vector2(half_w, rect.size.y))
			var rrect := Rect2(Vector2(rect.position.x + half_w + 10.0, rect.position.y), Vector2(half_w, rect.size.y))
			for sub_i: int in range(2):
				var sr: Rect2 = lrect if sub_i == 0 else rrect
				c.draw_rect(sr, Color(0.05, 0.06, 0.09, 0.88 * op))
				c.draw_rect(sr, Color(0.98, 0.82, 0.38, 1.0 if selected else 0.78 * op), false, 2.5 if selected else 1.8)
				var sc_pt: Vector2 = sr.position + sr.size * 0.5
				var aw: float = sr.size.y * 0.16
				var ah: float = sr.size.y * 0.21
				var dir_sign: float = -1.0 if sub_i == 0 else 1.0
				var tri := PackedVector2Array([
					Vector2(sc_pt.x + dir_sign * aw, sc_pt.y),
					Vector2(sc_pt.x - dir_sign * aw * 0.85, sc_pt.y - ah),
					Vector2(sc_pt.x - dir_sign * aw * 0.85, sc_pt.y + ah),
				])
				c.draw_colored_polygon(tri, Color(0.98, 0.94, 0.86, op))
		elif kind == "pill":
			c.draw_rect(rect, Color(0.08, 0.07, 0.05, 0.90 * op))
			c.draw_rect(rect, Color(0.98, 0.82, 0.38, 1.0 if selected else 0.82 * op), false, 2.4 if selected else 1.6)
			var pts: Vector2 = font.get_string_size(str(d["label"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
			c.draw_string(font, Vector2(center.x - pts.x * 0.5, center.y + 4.0), str(d["label"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 11, Color(1.0, 0.96, 0.86, op))
		else:
			var rad: float = minf(rect.size.x, rect.size.y) * 0.46
			var rim: Color = Color(0.28, 0.90, 1.0, 1.0 if selected else 0.88 * op) if (cid == "btn_parry" or cid == "btn_power") else Color(0.96, 0.78, 0.36, 1.0 if selected else 0.88 * op)
			c.draw_circle(center, rad, Color(0.045, 0.056, 0.084, 0.88 * op))
			c.draw_arc(center, rad, 0.0, TAU, 36, rim, 3.0 if selected else 2.0, true)
			var tex: Texture2D = _icons.get(cid, null) as Texture2D
			if tex != null:
				var max_d: float = rad * 1.24
				var tsz: Vector2 = tex.get_size()
				var fit: float = minf(max_d / maxf(1.0, tsz.x), max_d / maxf(1.0, tsz.y))
				var dsz: Vector2 = tsz * fit
				c.draw_texture_rect(tex, Rect2(center - dsz * 0.5, dsz), false, Color(1.0, 1.0, 1.0, op))
			else:
				var lbl: String = str(d["label"])
				var lsz: Vector2 = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
				c.draw_string(font, Vector2(center.x - lsz.x * 0.5, center.y + 4.0), lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, 11, Color(1.0, 0.97, 0.88, op))

		if selected:
			c.draw_rect(rect.grow(5.0), Color(0.98, 0.86, 0.42, 0.95), false, 2.0)
			var badge: String = str(d["label"])
			var bsz: Vector2 = font.get_string_size(badge, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
			c.draw_rect(Rect2(Vector2(center.x - bsz.x * 0.5 - 6.0, rect.position.y - 24.0), Vector2(bsz.x + 12.0, 18.0)), Color(0.06, 0.04, 0.02, 0.92))
			c.draw_string(font, Vector2(center.x - bsz.x * 0.5, rect.position.y - 11.0), badge, HORIZONTAL_ALIGNMENT_CENTER, -1, 11, Color(1.0, 0.88, 0.46, 1.0))
