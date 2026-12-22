class_name EclipseAAATheme
extends RefCounted
## Unified studio UI theme builder for Jashu: Tomb of the Eclipse.
## Palette: Deep Obsidian (#0B0E14), Brushed Antique Gold (#C8A45D),
## Warm Parchment (#D6CFC2), Crisp Ivory (#FFF8EB), Subtle Crimson (#B83232).

const THEME_RES_PATH: String = "res://ui/themes/eclipse_aaa_theme.tres"

const OBSIDIAN: Color = Color(0.043, 0.055, 0.078, 0.91)
const OBSIDIAN_SOLID: Color = Color(0.043, 0.055, 0.078, 0.95)
const OBSIDIAN_DEEP: Color = Color(0.027, 0.035, 0.051, 0.94)
const OBSIDIAN_CARD: Color = Color(0.055, 0.067, 0.094, 0.92)
const GOLD: Color = Color(0.784, 0.643, 0.365, 1.0)
const GOLD_MUTED: Color = Color(0.784, 0.643, 0.365, 0.48)
const GOLD_BRIGHT: Color = Color(0.925, 0.800, 0.502, 1.0)
const GOLD_WASH: Color = Color(0.784, 0.643, 0.365, 0.16)
const PARCHMENT: Color = Color(0.839, 0.812, 0.761, 1.0)
const PARCHMENT_DIM: Color = Color(0.600, 0.576, 0.533, 0.86)
const IVORY: Color = Color(1.0, 0.973, 0.922, 1.0)
const CRIMSON: Color = Color(0.722, 0.196, 0.196, 1.0)
const CRIMSON_SOFT: Color = Color(0.722, 0.196, 0.196, 0.24)
const SHADOW_TEXT: Color = Color(0.0, 0.0, 0.0, 0.78)

static var _cached_theme: Theme = null
static var _cached_header_font: SystemFont = null
static var _cached_body_font: SystemFont = null


static func get_header_font() -> SystemFont:
	if _cached_header_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Times New Roman", "Liberation Serif", "serif"])
		f.font_weight = 600
		f.allow_system_fallback = true
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		_cached_header_font = f
	return _cached_header_font


static func get_body_font() -> SystemFont:
	if _cached_body_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Segoe UI", "Roboto", "Noto Sans", "DejaVu Sans", "sans-serif"])
		f.font_weight = 400
		f.allow_system_fallback = true
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		_cached_body_font = f
	return _cached_body_font


static func make_panel_style(border_color: Color = GOLD, border_w: int = 1, pad_h: float = 26.0, pad_v: float = 20.0, bg: Color = OBSIDIAN) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.border_color = border_color
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 4
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func make_button_style(bg: Color, border_color: Color, left_accent_w: int = 1, pad_h: float = 18.0, pad_v: float = 10.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = left_accent_w
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = border_color
	sb.corner_radius_top_left = 2
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_right = 2
	sb.corner_radius_bottom_left = 2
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

	# PanelContainer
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
	var btn_normal: StyleBoxFlat = make_button_style(Color(0.055, 0.068, 0.098, 0.90), GOLD_MUTED, 2)
	var btn_hover: StyleBoxFlat = make_button_style(Color(0.115, 0.102, 0.075, 0.94), GOLD_BRIGHT, 3)
	var btn_pressed: StyleBoxFlat = make_button_style(Color(0.165, 0.138, 0.082, 0.96), GOLD_BRIGHT, 3)
	var btn_focus: StyleBoxFlat = make_button_style(Color(0.095, 0.090, 0.075, 0.92), GOLD, 3)
	var btn_disabled: StyleBoxFlat = make_button_style(Color(0.04, 0.046, 0.06, 0.62), Color(0.32, 0.30, 0.27, 0.42), 1)
	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("focus", "Button", btn_focus)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	theme.set_color("font_color", "Button", PARCHMENT)
	theme.set_color("font_hover_color", "Button", IVORY)
	theme.set_color("font_pressed_color", "Button", GOLD_BRIGHT)
	theme.set_color("font_focus_color", "Button", IVORY)
	theme.set_color("font_disabled_color", "Button", Color(0.45, 0.43, 0.40, 0.72))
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
	track.bg_color = Color(0.09, 0.11, 0.15, 0.96)
	track.border_width_left = 1
	track.border_width_top = 1
	track.border_width_right = 1
	track.border_width_bottom = 1
	track.border_color = Color(0.45, 0.39, 0.27, 0.55)
	track.corner_radius_top_left = 3
	track.corner_radius_top_right = 3
	track.corner_radius_bottom_right = 3
	track.corner_radius_bottom_left = 3
	track.content_margin_top = 4.0
	track.content_margin_bottom = 4.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.corner_radius_top_left = 3
	fill.corner_radius_top_right = 3
	fill.corner_radius_bottom_right = 3
	fill.corner_radius_bottom_left = 3
	fill.content_margin_top = 4.0
	fill.content_margin_bottom = 4.0
	var fill_hi := fill.duplicate() as StyleBoxFlat
	fill_hi.bg_color = GOLD_BRIGHT
	theme.set_stylebox("slider", "HSlider", track)
	theme.set_stylebox("grabber_area", "HSlider", fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", fill_hi)

	# ProgressBar
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = OBSIDIAN_DEEP
	pb_bg.border_width_left = 1
	pb_bg.border_width_top = 1
	pb_bg.border_width_right = 1
	pb_bg.border_width_bottom = 1
	pb_bg.border_color = GOLD_MUTED
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = GOLD
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)

	# Scrollbar
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.03, 0.04, 0.06, 0.72)
	sb_bg.content_margin_left = 4.0
	sb_bg.content_margin_right = 4.0
	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = GOLD_MUTED
	sb_grab.corner_radius_top_left = 3
	sb_grab.corner_radius_top_right = 3
	sb_grab.corner_radius_bottom_right = 3
	sb_grab.corner_radius_bottom_left = 3
	var sb_grab_hi := sb_grab.duplicate() as StyleBoxFlat
	sb_grab_hi.bg_color = GOLD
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
	_cached_header_font = null
	_cached_body_font = null


static func apply_to(control: Control) -> void:
	if control == null:
		return
	control.theme = get_theme()


static func style_header(label: Label, font_size: int = 24, color: Color = IVORY) -> void:
	if label == null:
		return
	label.add_theme_font_override("font", get_header_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", SHADOW_TEXT)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 3)


static func style_danger_button(btn: Button) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", make_button_style(Color(0.11, 0.04, 0.045, 0.90), CRIMSON, 2))
	btn.add_theme_stylebox_override("hover", make_button_style(CRIMSON_SOFT, Color(0.92, 0.34, 0.32, 1.0), 3))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color(0.32, 0.09, 0.09, 0.96), Color(1.0, 0.48, 0.44, 1.0), 3))
	btn.add_theme_color_override("font_color", IVORY)


static func make_gold_divider(width_px: float = 0.0, alpha: float = 0.72) -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(GOLD.r, GOLD.g, GOLD.b, alpha)
	line.custom_minimum_size = Vector2(width_px, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func format_tracked(text: String) -> String:
	var words: PackedStringArray = text.to_upper().split(" ", false)
	var tracked_words: PackedStringArray = PackedStringArray()
	for w: String in words:
		var chars: PackedStringArray = PackedStringArray()
		for i: int in w.length():
			chars.append(w[i])
		tracked_words.append(" ".join(chars))
	return "    ".join(tracked_words)
