class_name EgyptianTempleUI
extends RefCounted
## Reusable Egyptian temple UI framing, buttons, embers, medallions, and Level Complete stele.
## Matches the sculpted visual language established in ui/difficulty_select_overlay.gd.

const TEX_CREST: String = "res://assets/sprites/ui/egyptian_hud/hud_topcenter_crest.png"
const TEX_GOLD: String = "res://assets/sprites/ui/egyptian_hud/hud_icon_gold.png"
const TEX_SHARD: String = "res://assets/sprites/ui/egyptian_hud/hud_icon_shard.png"

const GOLD_BRIGHT := Color(0.98, 0.84, 0.44, 1.0)
const GOLD_BORDER := Color(0.88, 0.68, 0.30, 0.92)
const GOLD_DIM := Color(0.76, 0.56, 0.24, 0.42)
const CRIMSON_BRIGHT := Color(0.96, 0.38, 0.32, 1.0)
const CRIMSON_BORDER := Color(0.80, 0.22, 0.18, 0.92)
const TEAL_ACCENT := Color(0.32, 0.88, 0.84, 1.0)
const OBSIDIAN_BG := Color(0.036, 0.028, 0.022, 0.96)
const OBSIDIAN_CRIMSON := Color(0.048, 0.018, 0.016, 0.96)
const CARD_BG := Color(0.056, 0.044, 0.032, 0.94)


class TempleEmbers extends Control:
	var t: float = 0.0
	var seeds: Array[Vector4] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i: int in range(26):
			seeds.append(Vector4(
				fmod(float(i) * 0.371 + 0.07, 0.96),
				fmod(float(i) * 0.593 + 0.10, 0.94),
				1.3 + fmod(float(i) * 1.17, 2.1),
				0.022 + fmod(float(i) * 0.015, 0.042)
			))

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		draw_circle(Vector2(size.x * 0.08, size.y * 0.50), size.y * 0.42, Color(0.96, 0.56, 0.14, 0.035 + 0.01 * sin(t * 2.0)))
		draw_circle(Vector2(size.x * 0.92, size.y * 0.50), size.y * 0.42, Color(0.96, 0.56, 0.14, 0.035 + 0.01 * cos(t * 1.7)))
		for s: Vector4 in seeds:
			var py: float = fposmod(s.y - t * s.w, 1.0)
			var px: float = s.x + sin(t * 0.85 + s.y * 12.0) * 0.012
			var alpha: float = (0.16 + 0.22 * sin(t * 2.4 + s.x * 19.0)) * sin(py * PI)
			if alpha > 0.02:
				draw_circle(Vector2(px * size.x, py * size.y), s.z, Color(0.98, 0.78, 0.34, alpha))


class TemplePanelFrame extends Control:
	var accent: Color = GOLD_BORDER

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 40.0 or h < 40.0:
			return
		draw_rect(Rect2(10.0, 10.0, w - 20.0, h - 20.0), Color(accent.r, accent.g, accent.b, 0.40), false, 1.2)
		var x: float = 40.0
		var mid_l: float = w * 0.5 - 88.0
		var mid_r: float = w * 0.5 + 88.0
		while x < w - 44.0:
			if x + 12.0 < mid_l or x > mid_r:
				draw_rect(Rect2(x, 4.0, 12.0, 3.0), Color(0.94, 0.74, 0.34, 0.48))
			draw_rect(Rect2(x, h - 7.0, 12.0, 3.0), Color(0.94, 0.74, 0.34, 0.48))
			x += 28.0
		for pt: Vector2 in [Vector2(0.0, 0.0), Vector2(w, 0.0), Vector2(0.0, h), Vector2(w, h)]:
			var sx: float = 1.0 if pt.x == 0.0 else -1.0
			var sy: float = 1.0 if pt.y == 0.0 else -1.0
			draw_line(pt + Vector2(sx * 2.0, sy * 2.0), pt + Vector2(sx * 32.0, sy * 2.0), accent, 3.0)
			draw_line(pt + Vector2(sx * 2.0, sy * 2.0), pt + Vector2(sx * 2.0, sy * 32.0), accent, 3.0)
			var c: Vector2 = pt + Vector2(sx * 10.0, sy * 10.0)
			var d := PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)])
			draw_colored_polygon(d, accent)


class TempleDivider extends Control:
	var accent: Color = GOLD_BRIGHT

	func _init(min_h: float = 14.0) -> void:
		custom_minimum_size = Vector2(0.0, min_h)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var cy: float = size.y * 0.5
		var cx: float = size.x * 0.5
		var span: float = minf(size.x * 0.44, 280.0)
		draw_line(Vector2(cx - span, cy), Vector2(cx - 16.0, cy), Color(accent.r, accent.g, accent.b, 0.46), 1.4)
		draw_line(Vector2(cx + 16.0, cy), Vector2(cx + span, cy), Color(accent.r, accent.g, accent.b, 0.46), 1.4)
		var dm := PackedVector2Array([Vector2(cx, cy - 5.5), Vector2(cx + 9.0, cy), Vector2(cx, cy + 5.5), Vector2(cx - 9.0, cy)])
		draw_colored_polygon(dm, accent)
		draw_circle(Vector2(cx - 26.0, cy), 2.2, Color(accent.r, accent.g, accent.b, 0.72))
		draw_circle(Vector2(cx + 26.0, cy), 2.2, Color(accent.r, accent.g, accent.b, 0.72))


class MedallionRing extends Control:
	var accent: Color = GOLD_BRIGHT
	var active: bool = true

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.46
		if active:
			draw_circle(c, r + 4.0, Color(accent.r, accent.g, accent.b, 0.14))
		draw_circle(c, r, Color(0.028, 0.020, 0.014, 0.96))
		draw_arc(c, r - 3.5, 0.0, TAU, 36, Color(0.94, 0.78, 0.38, 0.28), 1.0, true)
		draw_arc(c, r, 0.0, TAU, 40, Color(accent.r, accent.g, accent.b, 0.92 if active else 0.50), 2.2, true)
		for ang: float in [0.0, PI * 0.5, PI, PI * 1.5]:
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(c + dir * (r - 2.0), c + dir * (r + 3.0), accent, 1.8)


class TierDiamonds extends Control:
	var tier: int = 0
	var max_tier: int = 3
	var accent: Color = GOLD_BRIGHT

	func _init() -> void:
		custom_minimum_size = Vector2(78.0, 18.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var cy: float = size.y * 0.5
		for i: int in max_tier:
			var cx: float = 12.0 + float(i) * 26.0
			var dm := PackedVector2Array([Vector2(cx, cy - 6.5), Vector2(cx + 8.0, cy), Vector2(cx, cy + 6.5), Vector2(cx - 8.0, cy)])
			if i < tier:
				draw_colored_polygon(dm, accent)
				draw_polyline(PackedVector2Array([dm[0], dm[1], dm[2], dm[3], dm[0]]), Color(1.0, 0.95, 0.76, 0.9), 1.2)
			else:
				draw_colored_polygon(dm, Color(0.10, 0.08, 0.06, 0.92))
				draw_polyline(PackedVector2Array([dm[0], dm[1], dm[2], dm[3], dm[0]]), Color(0.68, 0.54, 0.28, 0.48), 1.2)


static func make_panel_style(pad_x: float = 36.0, pad_y: float = 26.0, border_col: Color = GOLD_BORDER, bg_col: Color = OBSIDIAN_BG) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0.84, 0.58, 0.16, 0.16)
	sb.shadow_size = 18
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func make_btn_style(bg: Color, border: Color, bw: int = 2, shadow_a: float = 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	if shadow_a > 0.0:
		sb.shadow_color = Color(0.95, 0.72, 0.22, shadow_a)
		sb.shadow_size = 10
	return sb


static func style_gold_cta(btn: Button, font_size: int = 13) -> void:
	btn.add_theme_stylebox_override("normal", make_btn_style(Color(0.26, 0.18, 0.06, 0.98), GOLD_BRIGHT, 2, 0.24))
	btn.add_theme_stylebox_override("hover", make_btn_style(Color(0.36, 0.25, 0.08, 1.0), Color(1.0, 0.92, 0.58, 1.0), 2, 0.38))
	btn.add_theme_stylebox_override("pressed", make_btn_style(Color(0.18, 0.12, 0.04, 1.0), GOLD_BRIGHT, 2, 0.12))
	btn.add_theme_stylebox_override("focus", make_btn_style(Color(0.30, 0.21, 0.07, 1.0), Color(1.0, 0.92, 0.58, 1.0), 2, 0.30))
	btn.add_theme_stylebox_override("disabled", make_btn_style(Color(0.08, 0.07, 0.06, 0.72), Color(0.45, 0.38, 0.24, 0.40), 1, 0.0))
	btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.88, 1.0))
	btn.add_theme_color_override("font_pressed_color", GOLD_BRIGHT)
	btn.add_theme_color_override("font_disabled_color", Color(0.62, 0.56, 0.44, 0.65))
	btn.add_theme_font_size_override("font_size", font_size)
	var fnt: Font = EclipseAAATheme.get_display_font()
	if fnt != null:
		btn.add_theme_font_override("font", fnt)


static func style_temple_btn(btn: Button, font_size: int = 12) -> void:
	btn.add_theme_stylebox_override("normal", make_btn_style(Color(0.075, 0.058, 0.042, 0.96), Color(0.74, 0.58, 0.28, 0.72), 1))
	btn.add_theme_stylebox_override("hover", make_btn_style(Color(0.14, 0.10, 0.06, 0.98), GOLD_BRIGHT, 2, 0.14))
	btn.add_theme_stylebox_override("pressed", make_btn_style(Color(0.05, 0.038, 0.026, 1.0), GOLD_BORDER, 1))
	btn.add_theme_stylebox_override("focus", make_btn_style(Color(0.12, 0.09, 0.05, 0.98), GOLD_BRIGHT, 2))
	btn.add_theme_stylebox_override("disabled", make_btn_style(Color(0.06, 0.05, 0.04, 0.65), Color(0.38, 0.32, 0.22, 0.35), 1))
	btn.add_theme_color_override("font_color", Color(0.95, 0.88, 0.72, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.80, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.40, 0.60))
	btn.add_theme_font_size_override("font_size", font_size)


static func style_maxed_badge_btn(btn: Button) -> void:
	btn.add_theme_stylebox_override("disabled", make_btn_style(Color(0.08, 0.20, 0.14, 0.88), Color(0.34, 0.84, 0.58, 0.72), 1))
	btn.add_theme_color_override("font_disabled_color", Color(0.60, 0.98, 0.76, 1.0))
	btn.add_theme_font_size_override("font_size", 12)


static func style_danger_btn(btn: Button, font_size: int = 12) -> void:
	btn.add_theme_stylebox_override("normal", make_btn_style(Color(0.24, 0.055, 0.050, 0.98), CRIMSON_BORDER, 2, 0.22))
	btn.add_theme_stylebox_override("hover", make_btn_style(Color(0.36, 0.085, 0.072, 1.0), Color(1.0, 0.48, 0.38, 1.0), 2, 0.34))
	btn.add_theme_stylebox_override("pressed", make_btn_style(Color(0.16, 0.036, 0.032, 1.0), CRIMSON_BRIGHT, 2, 0.10))
	btn.add_theme_stylebox_override("focus", make_btn_style(Color(0.30, 0.070, 0.062, 1.0), Color(1.0, 0.48, 0.38, 1.0), 2, 0.28))
	btn.add_theme_stylebox_override("disabled", make_btn_style(Color(0.08, 0.05, 0.05, 0.70), Color(0.42, 0.24, 0.22, 0.40), 1, 0.0))
	btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.86, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.92, 1.0))
	btn.add_theme_color_override("font_pressed_color", CRIMSON_BRIGHT)
	btn.add_theme_color_override("font_disabled_color", Color(0.60, 0.48, 0.46, 0.65))
	btn.add_theme_font_size_override("font_size", font_size)
	var fnt: Font = EclipseAAATheme.get_display_font()
	if fnt != null:
		btn.add_theme_font_override("font", fnt)


static func style_banner_pill(panel: PanelContainer, accent: Color = GOLD_BORDER, pad_x: float = 18.0, pad_y: float = 8.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.036, 0.028, 0.020, 0.92)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.86)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	sb.shadow_size = 8
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	panel.add_theme_stylebox_override("panel", sb)


static func wrap_with_temple_frame(panel: PanelContainer, pad_x: int, pad_y: int, accent: Color = GOLD_BORDER, bg: Color = OBSIDIAN_BG) -> MarginContainer:
	## Moves existing direct children under an InnerPad MarginContainer so TempleOrnament
	## aligns cleanly flush to the outer PanelContainer border without clipping content.
	var existing_pad: MarginContainer = panel.get_node_or_null("InnerPad") as MarginContainer
	if existing_pad != null:
		return existing_pad
	panel.add_theme_stylebox_override("panel", make_panel_style(0.0, 0.0, accent, bg))
	var old_children: Array[Node] = []
	for ch: Node in panel.get_children():
		if ch.name != "TempleOrnament":
			old_children.append(ch)
	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_theme_constant_override("margin_left", pad_x)
	pad.add_theme_constant_override("margin_right", pad_x)
	pad.add_theme_constant_override("margin_top", pad_y)
	pad.add_theme_constant_override("margin_bottom", pad_y)
	panel.add_child(pad)
	for ch: Node in old_children:
		panel.remove_child(ch)
		pad.add_child(ch)
	attach_panel_ornament(panel, accent)
	return pad


static func replace_divider_with_temple(div_node: Node, accent: Color = GOLD_BRIGHT) -> void:
	if div_node == null or not is_instance_valid(div_node):
		return
	var parent_n: Node = div_node.get_parent()
	if parent_n == null:
		return
	var idx: int = div_node.get_index()
	var tdiv := TempleDivider.new(12.0)
	tdiv.accent = accent
	tdiv.name = div_node.name
	parent_n.add_child(tdiv)
	parent_n.move_child(tdiv, idx)
	parent_n.remove_child(div_node)
	div_node.queue_free()


static func add_temple_embers_behind(root_ctrl: Control, sibling_after: Node) -> TempleEmbers:
	var existing: TempleEmbers = root_ctrl.get_node_or_null("TempleEmbers") as TempleEmbers
	if existing != null:
		return existing
	var embers := TempleEmbers.new()
	embers.name = "TempleEmbers"
	embers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ctrl.add_child(embers)
	if sibling_after != null:
		root_ctrl.move_child(embers, sibling_after.get_index() + 1)
	return embers


static func attach_panel_ornament(panel: PanelContainer, accent: Color = GOLD_BORDER) -> void:
	var orn := TemplePanelFrame.new()
	orn.name = "TempleOrnament"
	orn.accent = accent
	orn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(orn)


static func build_crest_header(parent_vb: VBoxContainer, title_txt: String, sub_txt: String = "", crest_h: float = 42.0, crest_tint: Color = Color.WHITE, title_col: Color = GOLD_BRIGHT) -> void:
	if ResourceLoader.exists(TEX_CREST):
		var c_row := CenterContainer.new()
		c_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var crest := TextureRect.new()
		crest.texture = load(TEX_CREST) as Texture2D
		crest.modulate = crest_tint
		crest.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crest.custom_minimum_size = Vector2(crest_h * 3.8, crest_h)
		crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_row.add_child(crest)
		parent_vb.add_child(c_row)

	var tag := Label.new()
	tag.text = title_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	EclipseAAATheme.style_header(tag, 18, title_col)
	parent_vb.add_child(tag)

	if not sub_txt.is_empty():
		var sub := Label.new()
		sub.text = sub_txt
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub.add_theme_color_override("font_color", Color(0.84, 0.78, 0.64, 0.90))
		sub.add_theme_font_size_override("font_size", 12)
		parent_vb.add_child(sub)

	parent_vb.add_child(TempleDivider.new(12.0))


static func build_stat_pill(icon_path: String, label_txt: String) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", make_btn_style(Color(0.06, 0.048, 0.032, 0.94), Color(0.82, 0.64, 0.30, 0.65), 1))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 7)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	if ResourceLoader.exists(icon_path):
		var ic := TextureRect.new()
		ic.texture = load(icon_path) as Texture2D
		ic.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(18.0, 18.0)
		hb.add_child(ic)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.add_theme_color_override("font_color", Color(0.98, 0.90, 0.68, 1.0))
	lbl.add_theme_font_size_override("font_size", 12)
	hb.add_child(lbl)
	pill.add_child(hb)
	return pill


static func build_ending_card(parent_ui: Node, card_name: String, cfg: Dictionary) -> Dictionary:
	var root := Control.new()
	root.name = card_name
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent_ui.add_child(root)

	var embers := TempleEmbers.new()
	embers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(embers)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(900.0, 440.0)
	panel.add_theme_stylebox_override("panel", make_panel_style(0.0, 0.0))
	center.add_child(panel)

	var inner_pad := MarginContainer.new()
	inner_pad.add_theme_constant_override("margin_left", 42)
	inner_pad.add_theme_constant_override("margin_right", 42)
	inner_pad.add_theme_constant_override("margin_top", 30)
	inner_pad.add_theme_constant_override("margin_bottom", 30)
	panel.add_child(inner_pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 13)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	inner_pad.add_child(vb)

	build_crest_header(vb, str(cfg.get("title", "LEVEL COMPLETE")), str(cfg.get("subtitle", "")), 40.0)

	# Compact gilded expedition tally row (Coins + Shards).
	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 14)
	var sm: Node = parent_ui.get_node_or_null("/root/SaveManager")
	var coins_val: int = int(sm.call(&"get_coins")) if sm != null else 0
	var shards_val: int = int((sm.get("current_data") as Dictionary).get("scarab_shards", 0)) if sm != null else 0
	stats_row.add_child(build_stat_pill(TEX_GOLD, "COINS  %d" % coins_val))
	stats_row.add_child(build_stat_pill(TEX_SHARD, "SHARDS  %d / 4" % shards_val))
	vb.add_child(stats_row)

	var body := Label.new()
	body.text = str(cfg.get("body", ""))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	body.add_theme_font_size_override("font_size", 14)
	vb.add_child(body)

	var q_panel := PanelContainer.new()
	q_panel.add_theme_stylebox_override("panel", make_btn_style(Color(0.08, 0.056, 0.026, 0.72), Color(0.88, 0.68, 0.30, 0.44), 1))
	var q_lbl := Label.new()
	q_lbl.name = "FinalQuestionLabel"
	q_lbl.text = str(cfg.get("question", ""))
	q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	EclipseAAATheme.style_header(q_lbl, 20, Color(1.0, 0.94, 0.72, 1.0))
	q_panel.add_child(q_lbl)
	vb.add_child(q_panel)

	var epilogue: String = str(cfg.get("epilogue", ""))
	if not epilogue.is_empty():
		var s2 := Label.new()
		s2.text = epilogue
		s2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		EclipseAAATheme.style_header(s2, 13, EclipseAAATheme.GOLD)
		vb.add_child(s2)


	var postgame_txt: String = str(cfg.get("postgame_btn_text", ""))
	var postgame_cb: Variant = cfg.get("on_postgame", Callable())
	if not postgame_txt.is_empty() and postgame_cb is Callable and (postgame_cb as Callable).is_valid():
		var postgame_row := HBoxContainer.new()
		postgame_row.alignment = BoxContainer.ALIGNMENT_CENTER
		postgame_row.add_theme_constant_override("separation", 8)
		var postgame_btn := Button.new()
		postgame_btn.name = "PostgameFirstAdventureBtn"
		postgame_btn.custom_minimum_size = Vector2(340.0, 44.0)
		postgame_btn.text = postgame_txt
		style_gold_cta(postgame_btn)
		postgame_btn.pressed.connect(postgame_cb as Callable)
		postgame_row.add_child(postgame_btn)
		vb.add_child(postgame_row)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	vb.add_child(row)

	var replay_btn := Button.new()
	replay_btn.name = "ReplayBtn"
	replay_btn.custom_minimum_size = Vector2(138.0, 44.0)
	replay_btn.text = str(cfg.get("replay_text", "REPLAY"))
	style_temple_btn(replay_btn)
	replay_btn.pressed.connect(cfg["on_replay"] as Callable)
	row.add_child(replay_btn)

	var next_btn: Button = null
	var next_txt: String = str(cfg.get("next_text", ""))
	if not next_txt.is_empty():
		next_btn = Button.new()
		next_btn.name = "NextLevelBtn"
		next_btn.custom_minimum_size = Vector2(204.0, 46.0)
		next_btn.text = next_txt
		next_btn.visible = true
		next_btn.disabled = false
		next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		style_gold_cta(next_btn)
		next_btn.pressed.connect(cfg["on_next"] as Callable)
		row.add_child(next_btn)

	var upg_btn := Button.new()
	upg_btn.name = str(cfg.get("upgrades_btn_name", "UpgradesBtn"))
	upg_btn.custom_minimum_size = Vector2(124.0, 44.0)
	upg_btn.text = "UPGRADES"
	style_temple_btn(upg_btn)
	upg_btn.pressed.connect(cfg["on_upgrades"] as Callable)
	row.add_child(upg_btn)

	var lb_btn := Button.new()
	lb_btn.name = "LeaderboardBtn"
	lb_btn.custom_minimum_size = Vector2(134.0, 44.0)
	lb_btn.text = "LEADERBOARD"
	style_temple_btn(lb_btn)
	lb_btn.pressed.connect(func() -> void:
		if parent_ui.get_node_or_null("EndingLeaderboardOverlay") != null:
			return
		var lb_scene: PackedScene = load("res://ui/leaderboard_overlay.tscn") as PackedScene
		if lb_scene != null:
			var lb_inst: Control = lb_scene.instantiate() as Control
			lb_inst.name = "EndingLeaderboardOverlay"
			parent_ui.add_child(lb_inst)
	)
	row.add_child(lb_btn)

	var menu_btn := Button.new()
	menu_btn.name = str(cfg.get("menu_btn_name", "MenuBtn"))
	menu_btn.custom_minimum_size = Vector2(124.0, 44.0)
	menu_btn.text = "MAIN MENU"
	style_temple_btn(menu_btn)
	menu_btn.pressed.connect(cfg["on_menu"] as Callable)
	row.add_child(menu_btn)

	attach_panel_ornament(panel, GOLD_BORDER)
	panel.scale = Vector2(0.95, 0.95)
	panel.modulate.a = 0.0
	var tw: Tween = root.create_tween().set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	return {"root": root, "next_btn": next_btn}
