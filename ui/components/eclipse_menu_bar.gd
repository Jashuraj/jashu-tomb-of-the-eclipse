class_name EclipseMenuBar
extends Control
## Smooth gl_compatibility-safe pointed-right molten-gold selection bar.
## Zero hard vertical rectangle seams; uses a seamless radial-left + horizontal gradient wash.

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

var _wash_poly: PackedVector2Array = PackedVector2Array()
static var _grad_tex: GradientTexture2D = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _grad_tex == null:
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.14, 0.34, 0.68, 1.0])
		grad.colors = PackedColorArray([
			Color(1.0, 0.68, 0.20, 0.42),
			Color(0.86, 0.46, 0.10, 0.24),
			Color(0.18, 0.10, 0.04, 0.72),
			Color(0.06, 0.04, 0.025, 0.84),
			Color(0.04, 0.025, 0.015, 0.62),
		])
		_grad_tex = GradientTexture2D.new()
		_grad_tex.gradient = grad
		_grad_tex.width = 256
		_grad_tex.height = 4
		_grad_tex.fill_from = Vector2(0.0, 0.5)
		_grad_tex.fill_to = Vector2(1.0, 0.5)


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
	var uvs := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2((w - arrow_tip) / w, 0.0),
		Vector2(1.0, 0.5),
		Vector2((w - arrow_tip) / w, 1.0),
		Vector2(0.0, 1.0),
	])

	var g: float = maxf(glow_amount, 1.0 if is_active else 0.0)
	if g > 0.01:
		# Outer soft golden glow rings.
		for step_w: float in [11.0, 6.0, 2.8]:
			var a: float = g * (0.045 if step_w > 8.0 else (0.09 if step_w > 4.0 else 0.17))
			draw_polyline(closed, Color(1.0, 0.62, 0.14, a), step_w, true)
		# Seamless gradient fill with zero vertical hard seams.
		draw_colored_polygon(poly, Color(0.055, 0.036, 0.020, 0.78 * g))
		if _grad_tex != null:
			var cols := PackedColorArray()
			for _i: int in poly.size():
				cols.append(Color(1.0, 1.0, 1.0, g))
			draw_polygon(poly, cols, uvs, _grad_tex)
		# Crisp sculpted bronze/gold outer bevel.
		draw_polyline(closed, Color(0.96, 0.74, 0.30, 0.92 * g), 1.5, true)
		# Subtle inner top specular hairline.
		draw_line(Vector2(4.0, 3.5), Vector2(w - arrow_tip - 2.0, 3.5), Color(1.0, 0.88, 0.56, 0.28 * g), 1.0, true)
		# Soft radial bloom right behind the left Ankh emblem.
		draw_circle(Vector2(31.0, h * 0.5), h * 0.44, Color(1.0, 0.66, 0.18, 0.16 * g))
	else:
		draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(w - arrow_tip * 0.6, h)), Color(0.022, 0.016, 0.012, 0.26))

	if show_top_divider and g < 0.45:
		draw_line(Vector2(0.0, 0.5), Vector2(w - 20.0, 0.5), Color(0.82, 0.66, 0.38, 0.28), 1.0, true)
	if show_bottom_divider and g < 0.45:
		draw_line(Vector2(0.0, h - 0.5), Vector2(w - 20.0, h - 0.5), Color(0.82, 0.66, 0.38, 0.28), 1.0, true)
