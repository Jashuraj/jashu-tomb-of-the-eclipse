class_name TouchActionButton
extends Control
## Multi-touch circular action button tracking its own finger index alongside VirtualJoystick.

signal action_pressed()
signal action_released()
signal aim_dragged(direction: Vector2, active: bool)
signal long_pressed()

@export var label_text: String = "BTN"
@export var icon_texture: Texture2D = null
@export var icon_scale: float = 0.60
@export var icon_modulate: Color = Color(0.98, 0.95, 0.88, 1.0)
@export var button_color: Color = Color(0.16, 0.14, 0.12, 0.72)
@export var border_color: Color = Color(0.95, 0.72, 0.30, 0.92)
@export var active_color: Color = Color(1.0, 0.62, 0.24, 0.90)
@export var enable_aim_drag: bool = false
@export var long_press_sec: float = 0.0
@export var trigger_action_name: StringName = &""

var _finger_id: int = -1
var _mouse_active: bool = false
var _pressed: bool = false
var _press_center: Vector2 = Vector2.ZERO
var _drag_vec: Vector2 = Vector2.ZERO
var _hold_time: float = 0.0
var _long_fired: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _process(delta: float) -> void:
	if _pressed and long_press_sec > 0.0 and not _long_fired:
		_hold_time += delta
		if _hold_time >= long_press_sec:
			_long_fired = true
			long_pressed.emit()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if _pressed:
			_end_press()
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and _finger_id == -1:
			if _contains_global_point(touch.position):
				_finger_id = touch.index
				_start_press(touch.position)
				get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _finger_id:
			_finger_id = -1
			_end_press()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == _finger_id and _pressed and enable_aim_drag:
			_update_drag(drag.position)
			get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	# Mouse fallback strictly for PC testing when F4 forces touch HUD visible.
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed and _finger_id == -1:
			_mouse_active = true
			_start_press(global_position + mb.position)
			accept_event()
		elif not mb.pressed and _mouse_active:
			_mouse_active = false
			_end_press()
			accept_event()
	elif event is InputEventMouseMotion and _mouse_active and enable_aim_drag:
		var mm: InputEventMouseMotion = event
		_update_drag(global_position + mm.position)
		accept_event()


func _contains_global_point(pt: Vector2) -> bool:
	var rect: Rect2 = get_global_rect()
	var center: Vector2 = rect.position + rect.size * 0.5
	var radius: float = minf(rect.size.x, rect.size.y) * 0.58
	return center.distance_squared_to(pt) <= radius * radius


func _start_press(global_pt: Vector2) -> void:
	_pressed = true
	_hold_time = 0.0
	_long_fired = false
	_press_center = global_pt
	_drag_vec = Vector2.ZERO
	if trigger_action_name != &"":
		Input.action_press(trigger_action_name)
	action_pressed.emit()
	queue_redraw()


func _update_drag(global_pt: Vector2) -> void:
	var delta_v: Vector2 = global_pt - _press_center
	# Flip Y so screen-up maps to positive world Y aim.
	var v := Vector2(delta_v.x, -delta_v.y)
	if v.length() > 10.0:
		_drag_vec = v.normalized()
		aim_dragged.emit(_drag_vec, true)
	queue_redraw()


func _end_press() -> void:
	if not _pressed:
		return
	_pressed = false
	if enable_aim_drag:
		aim_dragged.emit(Vector2.ZERO, false)
	if trigger_action_name != &"":
		Input.action_release(trigger_action_name)
	action_released.emit()
	_drag_vec = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.46
	var fill: Color = active_color if _pressed else button_color
	draw_circle(center, radius, fill)
	draw_arc(center, radius, 0.0, TAU, 32, border_color, 2.5, true)
	if enable_aim_drag and _pressed and _drag_vec.length_squared() > 0.01:
		var tip: Vector2 = center + Vector2(_drag_vec.x, -_drag_vec.y) * (radius * 0.85)
		draw_line(center, tip, Color(1.0, 0.9, 0.5, 1.0), 3.0)
	if icon_texture != null:
		var tex_sz: Vector2 = icon_texture.get_size()
		if tex_sz.x > 0.0 and tex_sz.y > 0.0:
			var max_dim: float = radius * 2.0 * clampf(icon_scale, 0.25, 1.05)
			var fit: float = minf(max_dim / tex_sz.x, max_dim / tex_sz.y)
			var draw_sz := tex_sz * fit
			var rect := Rect2(center - draw_sz * 0.5, draw_sz)
			draw_texture_rect(icon_texture, rect, false, icon_modulate)
			return
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 12 if size.x < 68.0 else 13
	var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var text_pos := Vector2(center.x - text_size.x * 0.5, center.y + text_size.y * 0.25)
	draw_string(font, text_pos, label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(0.98, 0.95, 0.88, 1.0))
