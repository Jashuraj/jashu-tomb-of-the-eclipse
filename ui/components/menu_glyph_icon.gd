class_name MenuGlyphIcon
extends Control
## Crisp procedural antique-gold vector glyphs for the Eclipse parallax main menu.
## Zero emoji dependencies; renders cleanly on Windows, Android, and Web under gl_compatibility.

@export_enum("ankh", "pyramid", "book", "gear", "quit", "chevron") var glyph_kind: String = "ankh":
	set(v):
		glyph_kind = v
		queue_redraw()

@export var icon_color: Color = Color(0.925, 0.804, 0.494, 1.0):
	set(v):
		icon_color = v
		queue_redraw()

@export var glow_strength: float = 0.0:
	set(v):
		glow_strength = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(28.0, 28.0)


func _draw() -> void:
	var sz: Vector2 = size
	var c: Vector2 = sz * 0.5
	var r: float = minf(sz.x, sz.y) * 0.36
	var w: float = maxf(1.8, r * 0.22)
	if glow_strength > 0.01:
		draw_circle(c, r * 1.35, Color(1.0, 0.72, 0.24, 0.16 * glow_strength))
		draw_circle(c, r * 0.90, Color(1.0, 0.82, 0.38, 0.14 * glow_strength))

	match glyph_kind:
		"ankh":
			# Oval loop on top + crossbar + vertical stem.
			draw_arc(c + Vector2(0.0, -r * 0.42), r * 0.38, 0.0, TAU, 24, icon_color, w, true)
			draw_line(c + Vector2(-r * 0.62, r * 0.06), c + Vector2(r * 0.62, r * 0.06), icon_color, w * 1.15, true)
			draw_line(c + Vector2(0.0, -r * 0.02), c + Vector2(0.0, r * 0.96), icon_color, w * 1.20, true)
		"pyramid":
			# Stepped pyramid outline with inner eye dot.
			var p_top := c + Vector2(0.0, -r * 0.85)
			var p_l := c + Vector2(-r * 0.98, r * 0.78)
			var p_r := c + Vector2(r * 0.98, r * 0.78)
			draw_polyline(PackedVector2Array([p_top, p_r, p_l, p_top]), icon_color, w, true)
			draw_line(c + Vector2(-r * 0.58, r * 0.18), c + Vector2(r * 0.58, r * 0.18), icon_color, w * 0.8, true)
			draw_line(c + Vector2(-r * 0.80, r * 0.50), c + Vector2(r * 0.80, r * 0.50), icon_color, w * 0.8, true)
			draw_circle(c + Vector2(0.0, -r * 0.18), r * 0.16, icon_color)
		"book":
			# Open expedition journal.
			var spine_t := c + Vector2(0.0, -r * 0.56)
			var spine_b := c + Vector2(0.0, r * 0.72)
			draw_polyline(PackedVector2Array([
				spine_t, c + Vector2(-r * 0.95, -r * 0.72), c + Vector2(-r * 0.95, r * 0.56), spine_b,
				c + Vector2(r * 0.95, r * 0.56), c + Vector2(r * 0.95, -r * 0.72), spine_t,
			]), icon_color, w, true)
			draw_line(spine_t, spine_b, icon_color, w * 0.9, true)
			for i: int in 2:
				var yy: float = -r * 0.18 + float(i) * r * 0.36
				draw_line(c + Vector2(-r * 0.68, yy), c + Vector2(-r * 0.22, yy + r * 0.08), icon_color, w * 0.65, true)
				draw_line(c + Vector2(r * 0.22, yy + r * 0.08), c + Vector2(r * 0.68, yy), icon_color, w * 0.65, true)
		"gear":
			# Crisp 8-tooth bronze gear.
			for i: int in 8:
				var ang: float = float(i) * TAU / 8.0
				var dir := Vector2(cos(ang), sin(ang))
				draw_line(c + dir * (r * 0.66), c + dir * (r * 1.0), icon_color, w * 1.55, true)
			draw_arc(c, r * 0.62, 0.0, TAU, 24, icon_color, w * 1.4, true)
			draw_arc(c, r * 0.24, 0.0, TAU, 16, icon_color, w, true)
		"quit":
			# Door frame + outward arrow.
			draw_polyline(PackedVector2Array([
				c + Vector2(r * 0.25, -r * 0.76),
				c + Vector2(-r * 0.78, -r * 0.76),
				c + Vector2(-r * 0.78, r * 0.76),
				c + Vector2(r * 0.25, r * 0.76),
			]), icon_color, w, true)
			draw_line(c + Vector2(-r * 0.18, 0.0), c + Vector2(r * 0.88, 0.0), icon_color, w * 1.1, true)
			draw_polyline(PackedVector2Array([
				c + Vector2(r * 0.48, -r * 0.36),
				c + Vector2(r * 0.90, 0.0),
				c + Vector2(r * 0.48, r * 0.36),
			]), icon_color, w * 1.05, true)
		"chevron":
			draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.32, -r * 0.62),
				c + Vector2(r * 0.36, 0.0),
				c + Vector2(-r * 0.32, r * 0.62),
			]), icon_color, w * 1.15, true)
