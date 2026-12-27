class_name TouchActionButton
extends Control
## Single-tap multi-touch circular AAA obsidian-glass action button tracking its own finger index.

signal action_pressed()
signal action_released()
signal long_pressed()

@export var label_text: String = "BTN"
@export var icon_texture: Texture2D = null
@export var icon_scale: float = 0.60
@export var icon_modulate: Color = Color(0.98, 0.95, 0.88, 1.0)
@export var button_color: Color = Color(0.045, 0.056, 0.084, 0.84)
@export var border_color: Color = Color(0.86, 0.69, 0.36, 0.94)
@export var active_color: Color = Color(0.86, 0.60, 0.18, 0.94)
@export var long_press_sec: float = 0.0
@export var trigger_action_name: StringName = &""

var _finger_id: int = -1
var _mouse_active: bool = false
var _pressed: bool = false
var _hold_time: float = 0.0
var _long_fired: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _exit_tree() -> void:
	release_input()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()) or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_input()


func release_input() -> void:
	_finger_id = -1
	_mouse_active = false
	_end_press()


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
				_start_press()
				get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _finger_id:
			_finger_id = -1
			_end_press()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and _mouse_active:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_mouse_active = false
			_end_press()


func _gui_input(event: InputEvent) -> void:
	# Mouse fallback strictly for PC testing when F4 forces touch HUD visible.
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed and _finger_id == -1:
			_mouse_active = true
			_start_press()
			accept_event()
		elif not mb.pressed and _mouse_active:
			_mouse_active = false
			_end_press()
			accept_event()


func _contains_global_point(pt: Vector2) -> bool:
	var rect: Rect2 = get_global_rect()
	var center: Vector2 = rect.position + rect.size * 0.5
	var radius: float = minf(rect.size.x, rect.size.y) * 0.58
	return center.distance_squared_to(pt) <= radius * radius


func _start_press() -> void:
	_pressed = true
	_hold_time = 0.0
	_long_fired = false
	if trigger_action_name != &"":
		Input.action_press(trigger_action_name)
	action_pressed.emit()
	queue_redraw()


func _end_press() -> void:
	if not _pressed:
		return
	_pressed = false
	if trigger_action_name != &"":
		Input.action_release(trigger_action_name)
	action_released.emit()
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var base_radius: float = minf(size.x, size.y) * 0.46
	var radius: float = base_radius * (0.93 if _pressed else 1.0)

	# Soft outer shadow halo for crisp contrast over sunlit sand or rain.
	draw_circle(center + Vector2(0.0, 2.0), radius + 2.5, Color(0.0, 0.0, 0.0, 0.46))

	# Active outer aura when pressed.
	if _pressed:
		draw_arc(center, radius + 2.5, 0.0, TAU, 36, Color(border_color.r, border_color.g, border_color.b, 0.55), 3.0, true)

	# Obsidian glass core disc.
	var fill: Color = active_color if _pressed else button_color
	draw_circle(center, radius, fill)

	# Subtle top-half glass sheen & recessed inner hairline ring.
	draw_arc(center, radius * 0.84, -PI * 0.85, -PI * 0.15, 20, Color(1.0, 0.97, 0.88, 0.22 if not _pressed else 0.42), 1.4, true)
	draw_arc(center, radius - 3.5, 0.0, TAU, 32, Color(border_color.r, border_color.g, border_color.b, 0.24), 1.0, true)

	# Brushed antique-gold / eclipse-cyan outer bezel rim.
	var rim_col: Color = Color(minf(1.0, border_color.r + 0.14), minf(1.0, border_color.g + 0.14), minf(1.0, border_color.b + 0.10), 1.0) if _pressed else border_color
	draw_arc(center, radius, 0.0, TAU, 36, rim_col, 2.6 if _pressed else 2.1, true)

	if icon_texture != null:
		var tex_sz: Vector2 = icon_texture.get_size()
		if tex_sz.x > 0.0 and tex_sz.y > 0.0:
			var max_dim: float = radius * 2.0 * clampf(icon_scale, 0.25, 1.05)
			var fit: float = minf(max_dim / tex_sz.x, max_dim / tex_sz.y)
			var draw_sz := tex_sz * fit
			var rect := Rect2(center - draw_sz * 0.5, draw_sz)
			draw_texture_rect(icon_texture, rect, false, icon_modulate)
			return

	var font: Font = EclipseAAATheme.get_header_font()
	var font_size: int = 11 if size.x < 64.0 else 12
	var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var text_pos := Vector2(center.x - text_size.x * 0.5, center.y + text_size.y * 0.26)
	draw_string(font, text_pos + Vector2(0.0, 1.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(0.0, 0.0, 0.0, 0.78))
	draw_string(font, text_pos, label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(1.0, 0.97, 0.90, 1.0))
