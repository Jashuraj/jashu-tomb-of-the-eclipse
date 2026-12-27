class_name DifficultySelectOverlay
extends Control
## Sculpted Egyptian temple difficulty stele picker (EASY / MEDIUM default / HARD).
## Reuses authentic game emblems (Ankh, Eye Pyramid, Pharaoh Mummy), carved double borders,
## visual stat gauges, warm golden embers, and EclipseMenuBar hover styling.

signal difficulty_confirmed(diff_id: String)
signal cancelled()

const TEX_CREST: String = "res://assets/sprites/ui/egyptian_hud/hud_topcenter_crest.png"
const TEX_ANKH: String = "res://assets/textures/title_menu/menu_icon_ankh.png"
const TEX_PYRAMID: String = "res://assets/textures/title_menu/menu_icon_pyramid.png"
const TEX_MUMMY: String = "res://assets/textures/title_menu/eclipse_menu_mummy.png"

const TIER_META: Dictionary = {
	"easy": {
		"accent": Color(0.28, 0.86, 0.64, 1.0),
		"accent_soft": Color(0.14, 0.44, 0.34, 0.36),
		"rank": "BLESSING OF THE ANKH",
		"icon": TEX_ANKH,
	},
	"medium": {
		"accent": Color(0.96, 0.78, 0.34, 1.0),
		"accent_soft": Color(0.56, 0.40, 0.14, 0.40),
		"rank": "BALANCE OF MA'AT",
		"icon": TEX_PYRAMID,
	},
	"hard": {
		"accent": Color(0.92, 0.32, 0.24, 1.0),
		"accent_soft": Color(0.52, 0.12, 0.10, 0.42),
		"rank": "CURSE OF THE PHARAOH",
		"icon": TEX_MUMMY,
	},
}

var _selected_id: String = DifficultyConfig.DEFAULT_ID
var _card_buttons: Dictionary = {} # diff_id -> Button
var _card_badges: Dictionary = {} # diff_id -> Label
var _card_badge_panels: Dictionary = {} # diff_id -> PanelContainer
var _card_titles: Dictionary = {} # diff_id -> Label
var _card_medallions: Dictionary = {} # diff_id -> _MedallionRing
var _card_caps: Dictionary = {} # diff_id -> ColorRect
var _card_frames: Dictionary = {} # diff_id -> _SteleFrame
var _open_tween: Tween = null
var _motes_layer: _AmbientEmbers = null
var _mummy_tex_crop: AtlasTexture = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var crest_rect: TextureRect = $SafeArea/Center/Panel/VBox/CrestRow/CrestRect
@onready var header: Label = $SafeArea/Center/Panel/VBox/Header
@onready var sub_header: Label = $SafeArea/Center/Panel/VBox/SubHeader
@onready var cards_row: HBoxContainer = $SafeArea/Center/Panel/VBox/CardsRow
@onready var start_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/StartBtn
@onready var back_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/BackBtn


class _AmbientEmbers extends Control:
	var t: float = 0.0
	var seeds: Array[Vector4] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i: int in range(28):
			seeds.append(Vector4(
				fmod(float(i) * 0.371 + 0.08, 0.96),
				fmod(float(i) * 0.593 + 0.12, 0.94),
				1.4 + fmod(float(i) * 1.13, 2.2),
				0.025 + fmod(float(i) * 0.017, 0.045)
			))

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		# Soft warm temple brazier glow flanking the left and right edges.
		draw_circle(Vector2(size.x * 0.06, size.y * 0.52), size.y * 0.44, Color(0.96, 0.56, 0.14, 0.032 + 0.01 * sin(t * 2.1)))
		draw_circle(Vector2(size.x * 0.94, size.y * 0.52), size.y * 0.44, Color(0.96, 0.56, 0.14, 0.032 + 0.01 * cos(t * 1.8)))
		for s: Vector4 in seeds:
			var py: float = fposmod(s.y - t * s.w, 1.0)
			var px: float = s.x + sin(t * 0.9 + s.y * 12.0) * 0.012
			var alpha: float = (0.18 + 0.22 * sin(t * 2.4 + s.x * 19.0)) * sin(py * PI)
			if alpha > 0.02:
				draw_circle(Vector2(px * size.x, py * size.y), s.z, Color(0.98, 0.78, 0.34, alpha))


class _TemplePanelFrame extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 40.0 or h < 40.0:
			return
		var gold := Color(0.90, 0.70, 0.32, 0.88)
		var gold_dim := Color(0.76, 0.56, 0.24, 0.42)
		# Inner carved border line
		draw_rect(Rect2(10.0, 10.0, w - 20.0, h - 20.0), gold_dim, false, 1.2)
		# Rhythmic Egyptian frieze dashes along top & bottom rails
		var step: float = 28.0
		var x: float = 38.0
		while x < w - 42.0:
			draw_rect(Rect2(x, 4.0, 12.0, 3.0), Color(0.94, 0.74, 0.34, 0.46))
			draw_rect(Rect2(x, h - 7.0, 12.0, 3.0), Color(0.94, 0.74, 0.34, 0.46))
			x += step
		# Stepped gold corner brackets & diamond studs
		for pt: Vector2 in [Vector2(0.0, 0.0), Vector2(w, 0.0), Vector2(0.0, h), Vector2(w, h)]:
			var sx: float = 1.0 if pt.x == 0.0 else -1.0
			var sy: float = 1.0 if pt.y == 0.0 else -1.0
			draw_line(pt + Vector2(sx * 2.0, sy * 2.0), pt + Vector2(sx * 32.0, sy * 2.0), gold, 3.0)
			draw_line(pt + Vector2(sx * 2.0, sy * 2.0), pt + Vector2(sx * 2.0, sy * 32.0), gold, 3.0)
			var c: Vector2 = pt + Vector2(sx * 10.0, sy * 10.0)
			var d := PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)])
			draw_colored_polygon(d, gold)


class _SteleFrame extends Control:
	var accent: Color = Color(0.96, 0.78, 0.34, 1.0)
	var active: bool = false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 20.0 or h < 20.0:
			return
		var col: Color = Color(accent.r, accent.g, accent.b, 0.92 if active else 0.34)
		var inset_col: Color = Color(0.96, 0.80, 0.40, 0.40 if active else 0.14)
		draw_rect(Rect2(7.0, 7.0, w - 14.0, h - 14.0), inset_col, false, 1.0)
		# Corner chevrons
		for pt: Vector2 in [Vector2(4.0, 4.0), Vector2(w - 4.0, 4.0), Vector2(4.0, h - 4.0), Vector2(w - 4.0, h - 4.0)]:
			var sx: float = 1.0 if pt.x < w * 0.5 else -1.0
			var sy: float = 1.0 if pt.y < h * 0.5 else -1.0
			draw_line(pt, pt + Vector2(sx * 18.0, 0.0), col, 2.2 if active else 1.4)
			draw_line(pt, pt + Vector2(0.0, sy * 18.0), col, 2.2 if active else 1.4)
		if active:
			# Top crown diamond centered on active stele
			var top_c := Vector2(w * 0.5, 4.0)
			var crown := PackedVector2Array([
				top_c + Vector2(0, -5), top_c + Vector2(9, 0),
				top_c + Vector2(0, 6), top_c + Vector2(-9, 0),
			])
			draw_colored_polygon(crown, accent)


class _MedallionRing extends Control:
	var accent: Color = Color(0.96, 0.78, 0.34, 1.0)
	var active: bool = false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.46
		if active:
			draw_circle(c, r + 5.0, Color(accent.r, accent.g, accent.b, 0.16))
		draw_circle(c, r, Color(0.032, 0.024, 0.018, 0.96))
		draw_arc(c, r - 3.5, 0.0, TAU, 36, Color(0.94, 0.78, 0.38, 0.32 if active else 0.18), 1.0, true)
		draw_arc(c, r, 0.0, TAU, 40, Color(accent.r, accent.g, accent.b, 0.95 if active else 0.52), 2.6 if active else 1.6, true)
		# Four cardinal sun notches
		for ang: float in [0.0, PI * 0.5, PI, PI * 1.5]:
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(c + dir * (r - 2.0), c + dir * (r + 3.0), accent, 2.0)


class _StatBar extends Control:
	var ratio: float = 0.5
	var bar_color: Color = Color(0.96, 0.78, 0.34, 1.0)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if size.x < 8.0 or size.y < 4.0:
			return
		draw_rect(Rect2(0.0, 0.0, size.x, size.y), Color(0.02, 0.016, 0.012, 0.92))
		draw_rect(Rect2(0.0, 0.0, size.x, size.y), Color(0.76, 0.58, 0.28, 0.28), false, 1.0)
		var fw: float = maxf(2.0, (size.x - 2.0) * clampf(ratio, 0.08, 1.0))
		draw_rect(Rect2(1.0, 1.0, fw, size.y - 2.0), bar_color)
		draw_rect(Rect2(1.0, 1.0, fw, maxf(1.0, (size.y - 2.0) * 0.35)), Color(1.0, 0.96, 0.85, 0.26))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)

	_motes_layer = _AmbientEmbers.new()
	_motes_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_motes_layer)
	move_child(_motes_layer, 1)

	if ResourceLoader.exists(TEX_MUMMY):
		var m_full: Texture2D = load(TEX_MUMMY) as Texture2D
		if m_full != null:
			_mummy_tex_crop = AtlasTexture.new()
			_mummy_tex_crop.atlas = m_full
			_mummy_tex_crop.region = Rect2(250.0, 0.0, 440.0, 440.0)

	var temple_sb := StyleBoxFlat.new()
	temple_sb.bg_color = Color(0.028, 0.020, 0.014, 0.96)
	temple_sb.set_border_width_all(2)
	temple_sb.border_color = Color(0.88, 0.68, 0.30, 0.90)
	temple_sb.set_corner_radius_all(4)
	temple_sb.content_margin_left = 34.0
	temple_sb.content_margin_right = 34.0
	temple_sb.content_margin_top = 20.0
	temple_sb.content_margin_bottom = 22.0
	temple_sb.shadow_color = Color(1.0, 0.56, 0.12, 0.24)
	temple_sb.shadow_size = 36
	panel.add_theme_stylebox_override("panel", temple_sb)

	var orn := _TemplePanelFrame.new()
	orn.name = "TempleOrnament"
	orn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(orn)

	if crest_rect != null and ResourceLoader.exists(TEX_CREST):
		crest_rect.texture = load(TEX_CREST) as Texture2D

	header.text = EclipseAAATheme.format_tracked("CHOOSE YOUR TRIAL")
	EclipseAAATheme.style_header(header, 28, EclipseAAATheme.GOLD_BRIGHT)
	sub_header.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62, 0.92))
	sub_header.add_theme_font_size_override("font_size", 12)

	_style_temple_button(start_btn, true)
	_style_temple_button(back_btn, false)

	_build_cards()
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in _card_buttons.values():
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	start_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	back_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	start_btn.pressed.connect(_on_start_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	select_difficulty(DifficultyConfig.DEFAULT_ID)
	_open_tween = EclipseAAATheme.animate_modal_open(panel, dim_rect)


func _style_temple_button(btn: Button, primary: bool) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.28, 0.18, 0.05, 0.96) if primary else Color(0.10, 0.04, 0.04, 0.90)
	n.border_color = Color(0.98, 0.78, 0.32, 0.96) if primary else Color(0.76, 0.46, 0.36, 0.72)
	n.set_border_width_all(2 if primary else 1)
	n.set_corner_radius_all(4)
	n.content_margin_left = 22.0
	n.content_margin_right = 22.0
	n.content_margin_top = 10.0
	n.content_margin_bottom = 10.0
	if primary:
		n.shadow_color = Color(1.0, 0.62, 0.16, 0.32)
		n.shadow_size = 14
	var h: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.42, 0.27, 0.08, 0.98) if primary else Color(0.20, 0.07, 0.07, 0.95)
	h.border_color = Color(1.0, 0.90, 0.54, 1.0) if primary else Color(0.96, 0.64, 0.48, 0.92)
	var p: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	p.bg_color = Color(0.56, 0.38, 0.12, 1.0) if primary else Color(0.28, 0.10, 0.10, 0.98)
	btn.flat = false
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(1.0, 0.93, 0.66, 1.0) if primary else EclipseAAATheme.IVORY)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.88, 1.0))
	btn.add_theme_constant_override("outline_size", 0)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 18.0)


func _build_cards() -> void:
	for c: Node in cards_row.get_children():
		c.queue_free()
	_card_buttons.clear()
	_card_badges.clear()
	_card_badge_panels.clear()
	_card_titles.clear()
	_card_medallions.clear()
	_card_caps.clear()
	_card_frames.clear()

	for diff_id: String in DifficultyConfig.DIFFICULTY_IDS:
		var prof: Dictionary = DifficultyConfig.get_profile(diff_id)
		var meta: Dictionary = TIER_META.get(diff_id, TIER_META["medium"])
		var accent: Color = meta["accent"] as Color

		var btn := Button.new()
		btn.name = "Card_" + diff_id
		btn.custom_minimum_size = Vector2(284.0, 358.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.flat = false
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx(&"ui_click", 0.04)
			select_difficulty(diff_id)
		)
		cards_row.add_child(btn)

		var stele_frame := _SteleFrame.new()
		stele_frame.accent = accent
		stele_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.add_child(stele_frame)

		var cap := ColorRect.new()
		cap.anchor_left = 0.0
		cap.anchor_right = 1.0
		cap.offset_top = 0.0
		cap.offset_bottom = 5.0
		cap.color = accent
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(cap)

		var pad := MarginContainer.new()
		pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pad.add_theme_constant_override("margin_left", 18)
		pad.add_theme_constant_override("margin_right", 18)
		pad.add_theme_constant_override("margin_top", 16)
		pad.add_theme_constant_override("margin_bottom", 24)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(pad)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 7)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_child(vb)

		# Badge pill row (DEFAULT / SELECTED cartouche)
		var badge_center := CenterContainer.new()
		badge_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(badge_center)

		var badge_panel := PanelContainer.new()
		badge_panel.custom_minimum_size = Vector2(96.0, 20.0)
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_center.add_child(badge_panel)

		var badge := Label.new()
		badge.text = "DEFAULT" if diff_id == DifficultyConfig.DEFAULT_ID else ""
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		EclipseAAATheme.style_header(badge, 10, EclipseAAATheme.GOLD_BRIGHT)
		badge.add_theme_constant_override("outline_size", 0)
		badge_panel.add_child(badge)

		# Circular Egyptian emblem medallion
		var med_center := CenterContainer.new()
		med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(med_center)

		var med := _MedallionRing.new()
		med.accent = accent
		med.custom_minimum_size = Vector2(78.0, 78.0)
		med_center.add_child(med)

		var icon_rect := TextureRect.new()
		icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon_rect.offset_left = 8.0
		icon_rect.offset_top = 8.0
		icon_rect.offset_right = -8.0
		icon_rect.offset_bottom = -8.0
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if diff_id == "hard" and _mummy_tex_crop != null:
			icon_rect.texture = _mummy_tex_crop
		else:
			var ip: String = str(meta["icon"])
			if ResourceLoader.exists(ip):
				icon_rect.texture = load(ip) as Texture2D
		med.add_child(icon_rect)

		var title := Label.new()
		title.text = str(prof["label"])
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		EclipseAAATheme.style_header(title, 22, EclipseAAATheme.IVORY)
		vb.add_child(title)

		var rank_lbl := Label.new()
		rank_lbl.text = str(meta["rank"])
		rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rank_lbl.add_theme_font_size_override("font_size", 9)
		rank_lbl.add_theme_color_override("font_color", Color(accent.r, accent.g, accent.b, 0.90))
		rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(rank_lbl)

		var desc := Label.new()
		desc.text = str(prof["short_desc"])
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(0.0, 34.0)
		desc.add_theme_font_size_override("font_size", 10)
		desc.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68, 0.92))
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(desc)

		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0.0, 1.0)
		div.color = Color(accent.r, accent.g, accent.b, 0.34)
		div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(div)

		var stat_rows: Array[Dictionary] = [
			{"label": "HEALTH", "val": float(prof["enemy_hp_mult"]), "max": 1.45, "good_low": true},
			{"label": "DAMAGE", "val": float(prof["enemy_damage_mult"]), "max": 1.45, "good_low": true},
			{"label": "DETECT", "val": float(prof["detection_mult"]), "max": 1.35, "good_low": true},
			{"label": "RECOVERY", "val": float(prof["attack_recovery_mult"]), "max": 1.40, "good_low": false},
			{"label": "DROPS", "val": float(prof["resource_drop_mult"]), "max": 1.40, "good_low": false},
		]
		for sr: Dictionary in stat_rows:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_child(row)

			var sl := Label.new()
			sl.text = str(sr["label"])
			sl.custom_minimum_size = Vector2(68.0, 0.0)
			sl.add_theme_font_size_override("font_size", 10)
			sl.add_theme_color_override("font_color", Color(0.84, 0.78, 0.66, 0.92))
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(sl)

			var bar := _StatBar.new()
			bar.custom_minimum_size = Vector2(0.0, 9.0)
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.ratio = clampf(float(sr["val"]) / float(sr["max"]), 0.12, 1.0)
			bar.bar_color = accent
			row.add_child(bar)

			var vl := Label.new()
			vl.text = "%.2fx" % float(sr["val"])
			vl.custom_minimum_size = Vector2(38.0, 0.0)
			vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			vl.add_theme_font_size_override("font_size", 10)
			vl.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
			vl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(vl)

		_card_buttons[diff_id] = btn
		_card_badges[diff_id] = badge
		_card_badge_panels[diff_id] = badge_panel
		_card_titles[diff_id] = title
		_card_medallions[diff_id] = med
		_card_caps[diff_id] = cap
		_card_frames[diff_id] = stele_frame


func select_difficulty(diff_id: String) -> void:
	_selected_id = DifficultyConfig.normalize_id(diff_id)
	for id: String in DifficultyConfig.DIFFICULTY_IDS:
		var btn: Button = _card_buttons.get(id, null) as Button
		if btn == null:
			continue
		var meta: Dictionary = TIER_META.get(id, TIER_META["medium"])
		var accent: Color = meta["accent"] as Color
		var active: bool = (id == _selected_id)

		var sb := StyleBoxFlat.new()
		if active:
			sb.bg_color = Color(0.10, 0.068, 0.036, 0.96).lerp(meta["accent_soft"] as Color, 0.32)
			sb.set_border_width_all(2)
			sb.border_color = accent
			sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.36)
			sb.shadow_size = 20
		else:
			sb.bg_color = Color(0.044, 0.034, 0.026, 0.90)
			sb.set_border_width_all(1)
			sb.border_color = Color(0.68, 0.54, 0.30, 0.42)
		sb.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)

		var title: Label = _card_titles.get(id, null) as Label
		if title != null:
			title.add_theme_color_override("font_color", accent.lightened(0.28) if active else EclipseAAATheme.IVORY)

		var med: _MedallionRing = _card_medallions.get(id, null) as _MedallionRing
		if med != null:
			med.active = active
			med.queue_redraw()

		var cap: ColorRect = _card_caps.get(id, null) as ColorRect
		if cap != null:
			cap.color = accent if active else Color(accent.r, accent.g, accent.b, 0.42)

		var sf: _SteleFrame = _card_frames.get(id, null) as _SteleFrame
		if sf != null:
			sf.active = active
			sf.queue_redraw()

		var bp: PanelContainer = _card_badge_panels.get(id, null) as PanelContainer
		var badge: Label = _card_badges.get(id, null) as Label
		if badge != null and bp != null:
			var bsb := StyleBoxFlat.new()
			bsb.set_corner_radius_all(99)
			bsb.content_margin_left = 10.0
			bsb.content_margin_right = 10.0
			bsb.content_margin_top = 2.0
			bsb.content_margin_bottom = 2.0
			if active:
				badge.text = "SELECTED"
				badge.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02, 1.0))
				badge.add_theme_constant_override("outline_size", 0)
				bsb.bg_color = accent
				bp.visible = true
			elif id == DifficultyConfig.DEFAULT_ID:
				badge.text = "DEFAULT"
				badge.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
				bsb.bg_color = Color(0.18, 0.13, 0.05, 0.85)
				bsb.set_border_width_all(1)
				bsb.border_color = Color(0.86, 0.66, 0.30, 0.55)
				bp.visible = true
			else:
				badge.text = ""
				bsb.bg_color = Color(0, 0, 0, 0)
				bp.visible = true
			bp.add_theme_stylebox_override("panel", bsb)

	start_btn.text = "START EXPEDITION  •  %s" % DifficultyConfig.get_label(_selected_id)


func get_selected_difficulty() -> String:
	return _selected_id


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			_on_back_pressed()
			get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var chosen: String = _selected_id
	difficulty_confirmed.emit(chosen)
	queue_free()
	GameManager.start_new_game(chosen)


func _on_back_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	cancelled.emit()
	queue_free()
