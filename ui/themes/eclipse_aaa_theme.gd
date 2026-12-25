class_name EclipseAAATheme
extends RefCounted
## Unified AAA studio UI design system for Jashu: Tomb of the Eclipse.
## Palette: Deep Obsidian Glass (#090C12), Brushed Antique Gold (#C8A45D),
## Highlight Gold (#ECCD7E), Eclipse Cyan (#3AE8FF), Warm Parchment (#D6CFC2),
## Crisp Ivory (#FFF8EB), Blood Crimson (#C42828).

const THEME_RES_PATH: String = "res://ui/themes/eclipse_aaa_theme.tres"
const DISPLAY_FONT_PATH: String = "res://assets/fonts/CinzelDecorative-Bold.ttf"
const HEADER_FONT_PATH: String = "res://assets/fonts/Cinzel-Variable.ttf"
const BODY_FONT_PATH: String = "res://assets/fonts/CormorantGaramond-Variable.ttf"

const OBSIDIAN: Color = Color(0.036, 0.047, 0.071, 0.92)
const OBSIDIAN_SOLID: Color = Color(0.036, 0.047, 0.071, 0.96)
const OBSIDIAN_DEEP: Color = Color(0.022, 0.029, 0.045, 0.95)
const OBSIDIAN_HUD: Color = Color(0.031, 0.041, 0.062, 0.84)
const OBSIDIAN_CARD: Color = Color(0.052, 0.064, 0.092, 0.92)
const GOLD: Color = Color(0.784, 0.643, 0.365, 1.0)
const GOLD_MUTED: Color = Color(0.784, 0.643, 0.365, 0.50)
const GOLD_BRIGHT: Color = Color(0.925, 0.804, 0.494, 1.0)
const GOLD_WASH: Color = Color(0.784, 0.643, 0.365, 0.16)
const CYAN: Color = Color(0.227, 0.910, 1.0, 1.0)
const CYAN_MUTED: Color = Color(0.227, 0.910, 1.0, 0.48)
const PARCHMENT: Color = Color(0.839, 0.812, 0.761, 1.0)
const PARCHMENT_DIM: Color = Color(0.608, 0.584, 0.541, 0.88)
const IVORY: Color = Color(1.0, 0.973, 0.922, 1.0)
const CRIMSON: Color = Color(0.769, 0.165, 0.165, 1.0)
const CRIMSON_BRIGHT: Color = Color(0.960, 0.300, 0.280, 1.0)
const CRIMSON_SOFT: Color = Color(0.769, 0.165, 0.165, 0.26)
const SHADOW_TEXT: Color = Color(0.0, 0.0, 0.0, 0.82)

static var _cached_theme: Theme = null
static var _cached_display_font: Font = null
static var _cached_header_font: Font = null
static var _cached_body_font: Font = null


static func get_display_font() -> Font:
	if _cached_display_font == null:
		if ResourceLoader.exists(DISPLAY_FONT_PATH):
			var base: FontFile = load(DISPLAY_FONT_PATH) as FontFile
			if base != null:
				var fv := FontVariation.new()
				fv.base_font = base
				fv.spacing_glyph = 2
				fv.spacing_space = 5
				_cached_display_font = fv
		if _cached_display_font == null:
			_cached_display_font = get_header_font()
	return _cached_display_font


static func get_header_font() -> Font:
	if _cached_header_font == null:
		if ResourceLoader.exists(HEADER_FONT_PATH):
			var base: FontFile = load(HEADER_FONT_PATH) as FontFile
			if base != null:
				var fv := FontVariation.new()
				fv.base_font = base
				fv.variation_opentype = {2003265652: 700}
				fv.spacing_glyph = 1
				_cached_header_font = fv
		if _cached_header_font == null:
			var f := SystemFont.new()
			f.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Times New Roman", "Liberation Serif", "serif"])
			f.font_weight = 600
			f.allow_system_fallback = true
			_cached_header_font = f
	return _cached_header_font


static func get_body_font() -> Font:
	if _cached_body_font == null:
		if ResourceLoader.exists(BODY_FONT_PATH):
			var base: FontFile = load(BODY_FONT_PATH) as FontFile
			if base != null:
				var fv := FontVariation.new()
				fv.base_font = base
				fv.variation_opentype = {2003265652: 600}
				_cached_body_font = fv
		if _cached_body_font == null:
			var f := SystemFont.new()
			f.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif", "serif"])
			f.font_weight = 500
			f.allow_system_fallback = true
			_cached_body_font = f
	return _cached_body_font


static func style_label_3d(lbl: Label3D, is_display: bool = false, col: Color = GOLD_BRIGHT) -> void:
	if lbl == null:
		return
	lbl.font = get_display_font() if is_display else get_header_font()
	lbl.modulate = col
	lbl.outline_size = 9 if is_display else 8
	lbl.outline_modulate = Color(0.03, 0.024, 0.014, 0.98)
	lbl.uppercase = true
	lbl.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	lbl.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func make_panel_style(border_color: Color = GOLD, border_w: int = 1, pad_h: float = 26.0, pad_v: float = 20.0, bg: Color = OBSIDIAN) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = border_w
	sb.border_width_top = maxi(border_w, 2)
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.border_color = border_color
	sb.set_corner_radius_all(4)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.62)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0.0, 6.0)
	return sb


static func make_hud_card_style(accent_left: bool = false, border_color: Color = GOLD_MUTED, bg: Color = OBSIDIAN_HUD) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 3 if accent_left else 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = border_color
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


static func make_pill_subtitle_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.020, 0.026, 0.040, 0.84)
	sb.border_width_left = 0
	sb.border_width_top = 1
	sb.border_width_right = 0
	sb.border_width_bottom = 1
	sb.border_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.52)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


static func make_boss_bar_frame_style(staggered: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.028, 0.035, 0.054, 0.90)
	sb.border_width_left = 1
	sb.border_width_top = 2
	sb.border_width_right = 1
	sb.border_width_bottom = 2
	sb.border_color = GOLD_BRIGHT if staggered else Color(GOLD.r, GOLD.g, GOLD.b, 0.86)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 9.0
	sb.shadow_color = Color(0.85, 0.62, 0.18, 0.34) if staggered else Color(0.0, 0.0, 0.0, 0.58)
	sb.shadow_size = 16
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func make_dossier_card_style(accent_color: Color = GOLD_MUTED) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.048, 0.058, 0.084, 0.90)
	sb.border_width_left = 3
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = accent_color
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


static func make_button_style(bg: Color, border_color: Color, left_accent_w: int = 2, pad_h: float = 18.0, pad_v: float = 10.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = left_accent_w
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = border_color
	sb.set_corner_radius_all(3)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


static func build_theme() -> Theme:
	var theme := Theme.new()
	var body_font: Font = get_body_font()
	var header_font: Font = get_header_font()
	theme.default_font = body_font
	theme.default_font_size = 15

	# PanelContainer & Panel
	theme.set_stylebox("panel", "PanelContainer", make_panel_style(GOLD, 1, 26.0, 20.0, OBSIDIAN))
	theme.set_stylebox("panel", "Panel", make_panel_style(GOLD_MUTED, 1, 14.0, 12.0, OBSIDIAN_DEEP))

	# Label
	theme.set_color("font_color", "Label", PARCHMENT)
	theme.set_color("font_shadow_color", "Label", SHADOW_TEXT)
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 1)
	theme.set_constant("shadow_outline_size", "Label", 2)
	theme.set_font("font", "Label", body_font)

	# Button
	var btn_normal: StyleBoxFlat = make_button_style(Color(0.052, 0.064, 0.094, 0.90), GOLD_MUTED, 2)
	var btn_hover: StyleBoxFlat = make_button_style(Color(0.125, 0.106, 0.072, 0.95), GOLD_BRIGHT, 3)
	var btn_pressed: StyleBoxFlat = make_button_style(Color(0.180, 0.145, 0.082, 0.98), GOLD_BRIGHT, 3)
	var btn_focus: StyleBoxFlat = make_button_style(Color(0.098, 0.090, 0.074, 0.94), GOLD, 3)
	var btn_disabled: StyleBoxFlat = make_button_style(Color(0.038, 0.044, 0.058, 0.62), Color(0.32, 0.30, 0.27, 0.40), 1)
	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("focus", "Button", btn_focus)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	theme.set_color("font_color", "Button", PARCHMENT)
	theme.set_color("font_hover_color", "Button", IVORY)
	theme.set_color("font_pressed_color", "Button", GOLD_BRIGHT)
	theme.set_color("font_focus_color", "Button", IVORY)
	theme.set_color("font_disabled_color", "Button", Color(0.46, 0.44, 0.40, 0.72))
	theme.set_color("font_outline_color", "Button", SHADOW_TEXT)
	theme.set_font("font", "Button", header_font)
	theme.set_font_size("font_size", "Button", 15)

	# OptionButton & PopupMenu
	theme.set_stylebox("normal", "OptionButton", btn_normal)
	theme.set_stylebox("hover", "OptionButton", btn_hover)
	theme.set_stylebox("pressed", "OptionButton", btn_pressed)
	theme.set_stylebox("focus", "OptionButton", btn_focus)
	theme.set_stylebox("disabled", "OptionButton", btn_disabled)
	theme.set_color("font_color", "OptionButton", PARCHMENT)
	theme.set_color("font_hover_color", "OptionButton", IVORY)
	theme.set_font("font", "OptionButton", body_font)

	var popup_bg: StyleBoxFlat = make_panel_style(GOLD, 1, 8.0, 8.0, OBSIDIAN_SOLID)
	var popup_hover: StyleBoxFlat = make_button_style(GOLD_WASH, GOLD, 2, 10.0, 6.0)
	theme.set_stylebox("panel", "PopupMenu", popup_bg)
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_color("font_color", "PopupMenu", PARCHMENT)
	theme.set_color("font_hover_color", "PopupMenu", IVORY)
	theme.set_font("font", "PopupMenu", body_font)

	# HSlider
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.082, 0.102, 0.142, 0.96)
	track.border_width_left = 1
	track.border_width_top = 1
	track.border_width_right = 1
	track.border_width_bottom = 1
	track.border_color = Color(0.48, 0.41, 0.28, 0.58)
	track.set_corner_radius_all(3)
	track.content_margin_top = 4.0
	track.content_margin_bottom = 4.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(3)
	fill.content_margin_top = 4.0
	fill.content_margin_bottom = 4.0
	var fill_hi := fill.duplicate() as StyleBoxFlat
	fill_hi.bg_color = GOLD_BRIGHT
	theme.set_stylebox("slider", "HSlider", track)
	theme.set_stylebox("grabber_area", "HSlider", fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", fill_hi)

	# ProgressBar
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.024, 0.032, 0.048, 0.95)
	pb_bg.border_width_left = 1
	pb_bg.border_width_top = 1
	pb_bg.border_width_right = 1
	pb_bg.border_width_bottom = 1
	pb_bg.border_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.52)
	pb_bg.set_corner_radius_all(2)
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = GOLD
	pb_fill.set_corner_radius_all(2)
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)

	# VScrollBar
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.025, 0.034, 0.052, 0.78)
	sb_bg.content_margin_left = 4.0
	sb_bg.content_margin_right = 4.0
	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = GOLD_MUTED
	sb_grab.set_corner_radius_all(3)
	var sb_grab_hi := sb_grab.duplicate() as StyleBoxFlat
	sb_grab_hi.bg_color = GOLD_BRIGHT
	theme.set_stylebox("scroll", "VScrollBar", sb_bg)
	theme.set_stylebox("grabber", "VScrollBar", sb_grab)
	theme.set_stylebox("grabber_highlight", "VScrollBar", sb_grab_hi)
	theme.set_stylebox("grabber_pressed", "VScrollBar", sb_grab_hi)

	return theme


static func get_theme() -> Theme:
	if _cached_theme == null:
		if ResourceLoader.exists(THEME_RES_PATH):
			var loaded: Resource = load(THEME_RES_PATH)
			if loaded is Theme:
				_cached_theme = loaded as Theme
		if _cached_theme == null:
			_cached_theme = build_theme()
	return _cached_theme


static func clear_cache() -> void:
	_cached_theme = null
	_cached_display_font = null
	_cached_header_font = null
	_cached_body_font = null


static func apply_to(control: Control) -> void:
	if control == null:
		return
	control.theme = get_theme()


static func style_header(label: Label, font_size: int = 24, color: Color = IVORY, use_display: bool = false) -> void:
	if label == null:
		return
	label.add_theme_font_override("font", get_display_font() if use_display else get_header_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.015, 0.92))
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_color_override("font_shadow_color", Color(0.10, 0.06, 0.01, 0.88))
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 4)


static func style_danger_button(btn: Button) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", make_button_style(Color(0.13, 0.04, 0.045, 0.92), CRIMSON, 3))
	btn.add_theme_stylebox_override("hover", make_button_style(Color(0.24, 0.06, 0.065, 0.96), CRIMSON_BRIGHT, 3))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color(0.36, 0.09, 0.09, 0.98), Color(1.0, 0.50, 0.45, 1.0), 3))
	btn.add_theme_color_override("font_color", IVORY)


static func style_primary_button(btn: Button) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", make_button_style(Color(0.12, 0.10, 0.065, 0.94), GOLD, 3))
	btn.add_theme_stylebox_override("hover", make_button_style(Color(0.18, 0.145, 0.082, 0.98), GOLD_BRIGHT, 4))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color(0.24, 0.19, 0.095, 1.0), GOLD_BRIGHT, 4))
	btn.add_theme_color_override("font_color", IVORY)


static func make_gold_divider(width_px: float = 0.0, alpha: float = 0.65) -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(GOLD.r, GOLD.g, GOLD.b, alpha)
	line.custom_minimum_size = Vector2(width_px, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func make_section_label(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = format_tracked(text)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", get_header_font())
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", GOLD)
	return lbl


static func animate_modal_open(panel: Control, backdrop: CanvasItem = null) -> Tween:
	if panel == null or DisplayServer.get_name() == "headless":
		return null
	panel.modulate.a = 0.0
	panel.offset_transform_enabled = true
	panel.offset_transform_position = Vector2(0.0, 14.0)
	var tw: Tween = panel.create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "offset_transform_position:y", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if backdrop != null:
		var target_a: float = backdrop.modulate.a
		backdrop.modulate.a = 0.0
		tw.tween_property(backdrop, "modulate:a", target_a, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tw


static func format_tracked(text: String) -> String:
	var words: PackedStringArray = text.to_upper().split(" ", false)
	var tracked_words: PackedStringArray = PackedStringArray()
	for w: String in words:
		var chars: PackedStringArray = PackedStringArray()
		for i: int in w.length():
			chars.append(w[i])
		tracked_words.append(" ".join(chars))
	return "    ".join(tracked_words)
