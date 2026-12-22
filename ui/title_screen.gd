class_name TitleScreen
extends Node3D
## Cinematic AAA Title Screen with full-bleed Ken Burns key art, scrim, dust motes,
## borderless left-aligned menu stack, and dedicated Chapter Select overlay.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CHAPTER_SELECT_SCENE: PackedScene = preload("res://ui/components/chapter_select_overlay.tscn")
const KEY_ART_PATHS: Array[String] = [
	"res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	"res://assets/sprites/ui/title_bg.png",
]
const TITLE_LOGO_PATH: String = "res://assets/sprites/ui/title_logo.png"

var _time: float = 0.0
var _settings_overlay: SettingsMenu = null
var _chapter_overlay: ChapterSelectOverlay = null
var _item_tweens: Dictionary = {}
var _item_visuals: Dictionary = {}

@onready var bg_art: TextureRect = $CanvasLayer/BgClip/BgArt
@onready var scrim_rect: TextureRect = $CanvasLayer/BgClip/ScrimGradient
@onready var vignette_rect: TextureRect = $CanvasLayer/BgClip/VignetteOverlay
@onready var dust_particles: CPUParticles2D = $CanvasLayer/DustParticles
@onready var safe_area: MarginContainer = $CanvasLayer/SafeArea
@onready var title_logo: TextureRect = $CanvasLayer/SafeArea/MenuColumn/TitleLogo
@onready var title_label: Label = $CanvasLayer/SafeArea/MenuColumn/TitleLabel
@onready var logo_divider: ColorRect = $CanvasLayer/SafeArea/MenuColumn/LogoDivider
@onready var tagline_label: Label = $CanvasLayer/SafeArea/MenuColumn/TaglineLabel
@onready var menu_list: VBoxContainer = $CanvasLayer/SafeArea/MenuColumn/MenuStack
@onready var btn_continue: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ContinueBtn
@onready var btn_new_game: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/NewGameBtn
@onready var btn_chapters: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ChaptersBtn
@onready var btn_settings: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/SettingsBtn
@onready var btn_exit: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ExitBtn
@onready var footer_label: Label = $CanvasLayer/FooterSafe/FooterLabel


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	EclipseAAATheme.apply_to($CanvasLayer/SafeArea)
	EclipseAAATheme.style_header(title_label, 30, EclipseAAATheme.IVORY)
	title_label.text = GameManager.GAME_TITLE
	if ResourceLoader.exists(TITLE_LOGO_PATH):
		title_logo.texture = load(TITLE_LOGO_PATH) as Texture2D
		title_logo.visible = true
		title_label.visible = false
	else:
		title_logo.visible = false
		title_label.visible = true

	tagline_label.text = GameManager.TAGLINE.to_upper()
	tagline_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	tagline_label.add_theme_font_size_override("font_size", 11)
	logo_divider.color = Color(EclipseAAATheme.GOLD.r, EclipseAAATheme.GOLD.g, EclipseAAATheme.GOLD.b, 0.72)

	footer_label.text = "SEASON I  •  COMPATIBILITY BUILD"
	footer_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	footer_label.add_theme_font_size_override("font_size", 11)
	footer_label.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70, 0.56))

	_setup_backdrop()
	_setup_dust_particles()
	_setup_menu_items()

	AudioManager.stop_all_ambience()
	AudioManager.play_music(AudioManager.MUSIC_TITLE, 0.8)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [btn_continue, btn_new_game, btn_chapters, btn_settings, btn_exit]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe_areas()
	get_viewport().size_changed.connect(_apply_safe_areas)
	SaveManager.settings_changed.connect(_on_settings_changed)

	refresh_buttons()

	btn_continue.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.continue_game()
	)
	btn_new_game.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_new_game()
	)
	btn_chapters.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_chapter_select()
	)
	btn_settings.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		_open_settings()
	)
	btn_exit.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		get_tree().quit(0)
	)


func _exit_tree() -> void:
	for k: Variant in _item_tweens.keys():
		var tw: Tween = _item_tweens[k] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_item_tweens.clear()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_areas):
		vp.size_changed.disconnect(_apply_safe_areas)


func _process(delta: float) -> void:
	_time += delta
	# Slow hypnotic Ken Burns drift (stays >= 1.06 scale so edges never expose).
	if bg_art.texture != null:
		var s: float = 1.09 + sin(_time * 0.14) * 0.03
		bg_art.offset_transform_scale = Vector2(s, s)
		bg_art.offset_transform_position = Vector2(sin(_time * 0.11) * 26.0, cos(_time * 0.09) * 8.0)
	if title_logo.visible:
		title_logo.modulate.a = 0.94 + 0.06 * sin(_time * 1.05)


func _setup_backdrop() -> void:
	for p: String in KEY_ART_PATHS:
		if ResourceLoader.exists(p):
			bg_art.texture = load(p) as Texture2D
			break
	if bg_art.texture != null:
		bg_art.offset_transform_enabled = true
		bg_art.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		bg_art.offset_transform_scale = Vector2(1.06, 1.06)

	# Left-to-right cinematic dark obsidian scrim fading cleanly to transparent right.
	var scrim_grad := Gradient.new()
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.36, 0.56, 0.78, 1.0])
	scrim_grad.colors = PackedColorArray([
		Color(0.025, 0.031, 0.047, 0.94),
		Color(0.025, 0.031, 0.047, 0.88),
		Color(0.030, 0.035, 0.051, 0.52),
		Color(0.030, 0.035, 0.051, 0.14),
		Color(0.030, 0.035, 0.051, 0.04),
	])
	var scrim_tex := GradientTexture2D.new()
	scrim_tex.gradient = scrim_grad
	scrim_tex.width = 256
	scrim_tex.height = 4
	scrim_tex.fill_from = Vector2(0.0, 0.5)
	scrim_tex.fill_to = Vector2(1.0, 0.5)
	scrim_rect.texture = scrim_tex

	# Subtle slow dark-gold atmospheric vignette.
	var vig_grad := Gradient.new()
	vig_grad.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	vig_grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.05, 0.04, 0.02, 0.16),
		Color(0.02, 0.02, 0.03, 0.72),
	])
	var vig_tex := GradientTexture2D.new()
	vig_tex.gradient = vig_grad
	vig_tex.width = 256
	vig_tex.height = 256
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.55, 0.48)
	vig_tex.fill_to = Vector2(1.18, 1.18)
	vignette_rect.texture = vig_tex


func _setup_dust_particles() -> void:
	# Soft warm golden radial dot (gl_compatibility safe CPUParticles2D).
	var dot_grad := Gradient.new()
	dot_grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	dot_grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.58, 0.90),
		Color(0.86, 0.68, 0.34, 0.38),
		Color(0.78, 0.62, 0.28, 0.0),
	])
	var dot_tex := GradientTexture2D.new()
	dot_tex.gradient = dot_grad
	dot_tex.width = 24
	dot_tex.height = 24
	dot_tex.fill = GradientTexture2D.FILL_RADIAL
	dot_tex.fill_from = Vector2(0.5, 0.5)
	dot_tex.fill_to = Vector2(1.0, 0.5)
	dust_particles.texture = dot_tex
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
	fade.colors = PackedColorArray([
		Color(1.0, 0.90, 0.66, 0.0),
		Color(1.0, 0.90, 0.66, 0.62),
		Color(0.92, 0.76, 0.46, 0.45),
		Color(0.92, 0.76, 0.46, 0.0),
	])
	dust_particles.color_ramp = fade
	dust_particles.emitting = true


func _setup_menu_items() -> void:
	var hover_grad := Gradient.new()
	hover_grad.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	hover_grad.colors = PackedColorArray([
		Color(0.784, 0.643, 0.365, 0.22),
		Color(0.784, 0.643, 0.365, 0.07),
		Color(0.784, 0.643, 0.365, 0.0),
	])
	var hover_tex := GradientTexture2D.new()
	hover_tex.gradient = hover_grad
	hover_tex.width = 256
	hover_tex.height = 4
	hover_tex.fill_from = Vector2(0.0, 0.5)
	hover_tex.fill_to = Vector2(1.0, 0.5)

	var entries: Array = [
		[btn_continue, "CONTINUE", ""],
		[btn_new_game, "NEW GAME", ""],
		[btn_chapters, "CHAPTERS", ""],
		[btn_settings, "SETTINGS", ""],
		[btn_exit, "QUIT", ""],
	]
	for item: Array in entries:
		var btn: Button = item[0] as Button
		var caption: String = str(item[1])
		btn.text = ""
		btn.flat = true
		btn.custom_minimum_size = Vector2(360.0, 52.0 if btn == btn_continue else 44.0)
		btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())

		var bg_wash := TextureRect.new()
		bg_wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_wash.texture = hover_tex
		bg_wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_wash.modulate.a = 0.0
		bg_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(bg_wash)

		var accent_bar := ColorRect.new()
		accent_bar.color = EclipseAAATheme.GOLD_BRIGHT
		accent_bar.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		accent_bar.offset_right = 2.0
		accent_bar.offset_top = 6.0
		accent_bar.offset_bottom = -6.0
		accent_bar.modulate.a = 0.0
		accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(accent_bar)

		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 14.0
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(row)

		var glyph := Label.new()
		glyph.text = "◆"
		glyph.add_theme_font_size_override("font_size", 11)
		glyph.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
		glyph.modulate.a = 0.0
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(glyph)

		var text_col := VBoxContainer.new()
		text_col.alignment = BoxContainer.ALIGNMENT_CENTER
		text_col.add_theme_constant_override("separation", 1)
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(text_col)

		var main_lbl := Label.new()
		main_lbl.text = EclipseAAATheme.format_tracked(caption)
		EclipseAAATheme.style_header(main_lbl, 20, Color.WHITE)
		main_lbl.self_modulate = EclipseAAATheme.PARCHMENT
		main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(main_lbl)

		var sub_lbl: Label = null
		if btn == btn_continue:
			sub_lbl = Label.new()
			sub_lbl.name = "ContinueSub"
			sub_lbl.add_theme_font_size_override("font_size", 11)
			sub_lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
			sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			text_col.add_child(sub_lbl)

		_item_visuals[btn] = {
			"row": row,
			"accent": accent_bar,
			"glyph": glyph,
			"wash": bg_wash,
			"label": main_lbl,
			"sub": sub_lbl,
		}

		btn.mouse_entered.connect(func() -> void: _animate_menu_item(btn, true))
		btn.mouse_exited.connect(func() -> void: _animate_menu_item(btn, false))
		btn.focus_entered.connect(func() -> void: _animate_menu_item(btn, true))
		btn.focus_exited.connect(func() -> void: _animate_menu_item(btn, false))


func _animate_menu_item(btn: Button, hovered: bool) -> void:
	var vis: Dictionary = _item_visuals.get(btn, {})
	if vis.is_empty():
		return
	var prev: Tween = _item_tweens.get(btn, null) as Tween
	if prev != null and prev.is_valid():
		prev.kill()
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	var dur: float = 0.14
	var row: HBoxContainer = vis["row"]
	var accent: ColorRect = vis["accent"]
	var glyph: Label = vis["glyph"]
	var wash: TextureRect = vis["wash"]
	var lbl: Label = vis["label"]
	tw.tween_property(row, "offset_left", 24.0 if hovered else 14.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(accent, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(glyph, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(wash, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(lbl, "self_modulate", EclipseAAATheme.IVORY if hovered else EclipseAAATheme.PARCHMENT, dur)
	_item_tweens[btn] = tw


func refresh_buttons() -> void:
	var has_prog: bool = SaveManager.has_campaign_progress()
	btn_continue.visible = has_prog
	btn_exit.visible = GameManager.should_show_exit_button()
	var vis: Dictionary = _item_visuals.get(btn_continue, {})
	if not vis.is_empty() and vis.get("sub") != null:
		var lvl: int = maxi(1, int(SaveManager.current_data.get("current_level", 1)))
		var sub: Label = vis["sub"] as Label
		sub.text = "LEVEL %02d  •  %s" % [lvl, ChapterSelectOverlay.get_chapter_title(lvl).to_upper()]
	if _chapter_overlay != null and is_instance_valid(_chapter_overlay):
		_chapter_overlay.rebuild_cards()


func _apply_safe_areas() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 58.0, 42.0, 40.0, 40.0)
	SafeAreaHelper.apply_margins($CanvasLayer/FooterSafe, get_viewport(), 28.0, 12.0, 32.0, 22.0)


func open_chapter_select() -> ChapterSelectOverlay:
	if _chapter_overlay != null and is_instance_valid(_chapter_overlay):
		return _chapter_overlay
	_chapter_overlay = CHAPTER_SELECT_SCENE.instantiate() as ChapterSelectOverlay
	$CanvasLayer.add_child(_chapter_overlay)
	_chapter_overlay.closed.connect(func() -> void:
		_chapter_overlay = null
	)
	return _chapter_overlay


func _open_settings() -> void:
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	$CanvasLayer.add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void:
		_settings_overlay = null
	)


func _on_settings_changed(_settings: Dictionary) -> void:
	refresh_buttons()
