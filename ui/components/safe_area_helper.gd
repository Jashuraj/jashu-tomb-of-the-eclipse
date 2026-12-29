class_name SafeAreaHelper
extends RefCounted
## Shared helper for DisplayServer safe-area margins and MOUSE_FILTER_IGNORE setup.


static func get_insets(
	viewport: Viewport,
	pad_left: float = 16.0,
	pad_top: float = 12.0,
	pad_right: float = 16.0,
	pad_bottom: float = 12.0
) -> Vector4:
	if viewport == null:
		return Vector4(pad_left, pad_top, pad_right, pad_bottom)
	var vp_size: Vector2 = viewport.get_visible_rect().size
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var left_px: float = pad_left
	var top_px: float = pad_top
	var right_px: float = pad_right
	var bottom_px: float = pad_bottom
	if win_size.x > 0 and win_size.y > 0 and safe.size.x > 0 and safe.size.y > 0:
		var sx: float = vp_size.x / float(win_size.x)
		var sy: float = vp_size.y / float(win_size.y)
		left_px = maxf(pad_left, float(safe.position.x) * sx)
		top_px = maxf(pad_top, float(safe.position.y) * sy)
		right_px = maxf(pad_right, float(win_size.x - (safe.position.x + safe.size.x)) * sx)
		bottom_px = maxf(pad_bottom, float(win_size.y - (safe.position.y + safe.size.y)) * sy)
	return Vector4(left_px, top_px, right_px, bottom_px)


static func apply_margins(
	margin_container: MarginContainer,
	viewport: Viewport,
	pad_left: float = 16.0,
	pad_top: float = 12.0,
	pad_right: float = 16.0,
	pad_bottom: float = 12.0
) -> void:
	if margin_container == null or viewport == null:
		return
	var ins: Vector4 = get_insets(viewport, pad_left, pad_top, pad_right, pad_bottom)
	margin_container.add_theme_constant_override("margin_left", int(roundf(ins.x)))
	margin_container.add_theme_constant_override("margin_top", int(roundf(ins.y)))
	margin_container.add_theme_constant_override("margin_right", int(roundf(ins.z)))
	margin_container.add_theme_constant_override("margin_bottom", int(roundf(ins.w)))


static func set_tree_mouse_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		set_tree_mouse_ignore(child)


static func format_time_mm_ss(seconds: float) -> String:
	var total: int = maxi(0, int(floorf(seconds)))
	var mins: int = total / 60
	var secs: int = total % 60
	return "%02d:%02d" % [mins, secs]
