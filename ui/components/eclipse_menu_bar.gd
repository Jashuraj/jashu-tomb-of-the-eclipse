class_name EclipseMenuBar
extends Control
## Custom gl_compatibility-safe menu selection bar matching the Eclipse reference design.
## Active/hovered bars render a pointed-right chamfered amber-gold glowing arrow frame;
## inactive bars render sleek translucent obsidian backing with hairline gold dividers.

@export var is_active: bool = false:
	set(v):
		is_active = v
		queue_redraw()

@export var glow_amount: float = 0.0:
	set(v):
		glow_amount = clampf(v, 0.0, 1.0)
		queue_redraw()

@export var show_top_divider: bool = false:
	set(v):
		show_top_divider = v
		queue_redraw()

@export var show_bottom_divider: bool = true:
	set(v):
		show_bottom_divider = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return

	var arrow_tip: float = 16.0
	var poly := PackedVector2Array([
		Vector2(2.0, 2.0),
		Vector2(w - arrow_tip, 2.0),
		Vector2(w - 2.0, h * 0.5),
		Vector2(w - arrow_tip, h - 2.0),
		Vector2(2.0, h - 2.0),
	])
	var closed := PackedVector2Array([
		Vector2(2.0, 2.0),
		Vector2(w - arrow_tip, 2.0),
		Vector2(w - 2.0, h * 0.5),
		Vector2(w - arrow_tip, h - 2.0),
		Vector2(2.0, h - 2.0),
		Vector2(2.0, 2.0),
	])

	var g: float = maxf(glow_amount, 1.0 if is_active else 0.0)
	if g > 0.01:
		# Multi-ring warm amber halo around pointed arrow frame.
		for step_i: int in [10, 6, 3]:
			var off: float = float(step_i)
			var halo_a: float = g * (0.05 if step_i == 10 else (0.10 if step_i == 6 else 0.16))
			draw_polyline(closed, Color(1.0, 0.62, 0.16, halo_a), off * 1.4, true)
		# Dark espresso-gold fill with bright warm left-side wash under the Ankh tile.
		draw_colored_polygon(poly, Color(0.11, 0.068, 0.028, 0.86 * g + 0.08))
		var left_glow_rect := Rect2(Vector2(2.0, 2.0), Vector2(w * 0.34, h - 4.0))
		draw_rect(left_glow_rect, Color(0.96, 0.56, 0.14, 0.22 * g))
		var left_core := Rect2(Vector2(2.0, 2.0), Vector2(68.0, h - 4.0))
		draw_rect(left_core, Color(1.0, 0.68, 0.22, 0.28 * g))
		# Crisp brushed-gold double bevel border.
		draw_polyline(closed, Color(0.98, 0.78, 0.36, 0.94 * g), 1.8, true)
		# Bright white-gold edge highlight near the left glowing icon anchor.
		draw_line(Vector2(2.0, 2.0), Vector2(2.0, h - 2.0), Color(1.0, 0.90, 0.60, 0.95 * g), 2.4, true)
	else:
		# Subtle dark readability wash behind inactive row (no box border).
		draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(w - arrow_tip * 0.5, h)), Color(0.028, 0.022, 0.018, 0.34))

	if show_top_divider and g < 0.5:
		draw_line(Vector2(0.0, 0.5), Vector2(w - 18.0, 0.5), Color(0.82, 0.66, 0.38, 0.30), 1.0, true)
		draw_line(Vector2(0.0, 0.5), Vector2(w * 0.45, 0.5), Color(0.92, 0.74, 0.40, 0.18), 1.0, true)
	if show_bottom_divider and g < 0.5:
		draw_line(Vector2(0.0, h - 0.5), Vector2(w - 18.0, h - 0.5), Color(0.82, 0.66, 0.38, 0.30), 1.0, true)
