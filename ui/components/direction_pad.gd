class_name TouchDirectionPad
extends Control
## Direct-action digital LEFT / RIGHT touch pad with seamless thumb-slide switching.
## Zero deadzone, zero analog creep, multi-touch safe, cached AAA obsidian-gold StyleBoxes.

signal direction_changed(direction: int)

const BTN_SIZE: float = 84.0
const BTN_GAP: float = 12.0
const HIT_PAD: float = 10.0
const SEAM_HYSTERESIS: float = 4.0

const FILL_IDLE: Color = Color(0.040, 0.050, 0.075, 0.86)
const FILL_ACTIVE: Color = Color(0.76, 0.54, 0.14, 0.95)
const BORDER_IDLE: Color = Color(0.82, 0.66, 0.34, 0.88)
const BORDER_ACTIVE: Color = Color(0.98, 0.86, 0.44, 1.0)
const ARROW_IDLE: Color = Color(0.94, 0.91, 0.84, 0.96)
const ARROW_ACTIVE: Color = Color(1.0, 0.99, 0.94, 1.0)

var _finger_id: int = -1
var _mouse_active: bool = false
var _active_dir: int = 0 # -1 = left, 0 = none, 1 = right
var _style_idle: StyleBoxFlat = null
var _style_active: StyleBoxFlat = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(BTN_SIZE * 2.0 + BTN_GAP, BTN_SIZE)
	_build_cached_styles()
	queue_redraw()


func _build_cached_styles() -> void:
	_style_idle = StyleBoxFlat.new()
	_style_idle.bg_color = FILL_IDLE
	_style_idle.border_color = BORDER_IDLE
	_style_idle.set_border_width_all(2)
	_style_idle.set_corner_radius_all(12)
	_style_idle.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	_style_idle.shadow_size = 8
	_style_idle.shadow_offset = Vector2(0.0, 3.0)

	_style_active = StyleBoxFlat.new()
	_style_active.bg_color = FILL_ACTIVE
	_style_active.border_color = BORDER_ACTIVE
	_style_active.set_border_width_all(3)
	_style_active.set_corner_radius_all(12)
	_style_active.shadow_color = Color(0.92, 0.72, 0.24, 0.38)
	_style_active.shadow_size = 12
	_style_active.shadow_offset = Vector2(0.0, 2.0)


func _exit_tree() -> void:
	_release_all()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()) or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_input()


func release_input() -> void:
	_release_all()


func get_active_direction() -> int:
	return _active_dir


func set_pressed_direction(dir: int) -> void:
	var clamped: int = clampi(dir, -1, 1)
	if clamped == _active_dir:
		return
	_active_dir = clamped
	if clamped < 0:
		Input.action_release(&"move_right")
		Input.action_press(&"move_left", 1.0)
	elif clamped > 0:
		Input.action_release(&"move_left")
		Input.action_press(&"move_right", 1.0)
	else:
		Input.action_release(&"move_left")
		Input.action_release(&"move_right")
	direction_changed.emit(_active_dir)
	queue_redraw()


func _release_all() -> void:
	_finger_id = -1
	_mouse_active = false
	set_pressed_direction(0)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if _active_dir != 0 or _finger_id != -1:
			_release_all()
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and _finger_id == -1:
			if _contains_global_point(touch.position):
				_finger_id = touch.index
				set_pressed_direction(_dir_from_global_x(touch.position.x))
				get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _finger_id:
			_finger_id = -1
			set_pressed_direction(0)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == _finger_id:
			set_pressed_direction(_dir_from_global_x(drag.position.x))
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _mouse_active:
		var mm: InputEventMouseMotion = event
		set_pressed_direction(_dir_from_global_x(mm.position.x))
	elif event is InputEventMouseButton and _mouse_active:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_mouse_active = false
			set_pressed_direction(0)


func _gui_input(event: InputEvent) -> void:
	# Mouse fallback strictly for PC testing when F4 forces touch HUD visible.
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed and _finger_id == -1:
			_mouse_active = true
			set_pressed_direction(_dir_from_global_x(global_position.x + mb.position.x))
			accept_event()
		elif not mb.pressed and _mouse_active:
			_mouse_active = false
			set_pressed_direction(0)
			accept_event()


func _contains_global_point(pt: Vector2) -> bool:
	var rect: Rect2 = get_global_rect().grow(HIT_PAD)
	return rect.has_point(pt)


func _dir_from_global_x(gx: float) -> int:
	var rect: Rect2 = get_global_rect()
	var mid_x: float = rect.position.x + rect.size.x * 0.5
	if _active_dir < 0 and gx <= mid_x + SEAM_HYSTERESIS:
		return -1
	if _active_dir > 0 and gx >= mid_x - SEAM_HYSTERESIS:
		return 1
	return -1 if gx < mid_x else 1


func _draw() -> void:
	if _style_idle == null or _style_active == null:
		_build_cached_styles()
	var left_rect := Rect2(0.0, 0.0, BTN_SIZE, BTN_SIZE)
	var right_rect := Rect2(BTN_SIZE + BTN_GAP, 0.0, BTN_SIZE, BTN_SIZE)
	_draw_dir_button(left_rect, -1, _active_dir < 0)
	_draw_dir_button(right_rect, 1, _active_dir > 0)


func _draw_dir_button(rect: Rect2, dir: int, active: bool) -> void:
	var draw_rect: Rect2 = rect.grow(-2.0) if active else rect
	draw_style_box(_style_active if active else _style_idle, draw_rect)

	# Subtle recessed inner bevel line.
	var inset: Rect2 = draw_rect.grow(-5.0)
	draw_rect(inset, Color(1.0, 0.94, 0.78, 0.14 if not active else 0.28), false, 1.0)

	var c: Vector2 = draw_rect.position + draw_rect.size * 0.5
	var half_w: float = 14.0
	var half_h: float = 17.0
	var pts: PackedVector2Array
	var shadow_pts: PackedVector2Array
	if dir < 0:
		pts = PackedVector2Array([
			Vector2(c.x - half_w, c.y),
			Vector2(c.x + half_w * 0.85, c.y - half_h),
			Vector2(c.x + half_w * 0.85, c.y + half_h),
		])
	else:
		pts = PackedVector2Array([
			Vector2(c.x + half_w, c.y),
			Vector2(c.x - half_w * 0.85, c.y - half_h),
			Vector2(c.x - half_w * 0.85, c.y + half_h),
		])
	shadow_pts = PackedVector2Array([
		pts[0] + Vector2(0.0, 1.5),
		pts[1] + Vector2(0.0, 1.5),
		pts[2] + Vector2(0.0, 1.5),
	])
	draw_colored_polygon(shadow_pts, Color(0.0, 0.0, 0.0, 0.52))
	draw_colored_polygon(pts, ARROW_ACTIVE if active else ARROW_IDLE)
