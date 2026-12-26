class_name SettingsMenu
extends Control
## AAA settings overlay persisting audio, graphics, touch HUD, and subtitles,
## with live percentage readouts and real-time audio volume preview.

signal closed()

var _orig_master: float = 1.0
var _orig_music: float = 0.8
var _orig_sfx: float = 1.0
var _open_tween: Tween = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var master_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/MasterSlider
@onready var master_val: Label = $SafeArea/Center/Panel/VBox/Grid/MasterVal
@onready var music_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/MusicSlider
@onready var music_val: Label = $SafeArea/Center/Panel/VBox/Grid/MusicVal
@onready var sfx_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/SfxSlider
@onready var sfx_val: Label = $SafeArea/Center/Panel/VBox/Grid/SfxVal
@onready var graphics_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/GraphicsOption
@onready var touch_opacity_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/TouchOpacitySlider
@onready var touch_op_val: Label = $SafeArea/Center/Panel/VBox/Grid/TouchOpVal
@onready var touch_scale_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/TouchScaleSlider
@onready var touch_sc_val: Label = $SafeArea/Center/Panel/VBox/Grid/TouchScVal
@onready var subtitle_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/SubtitleOption
@onready var hud_style_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/HudStyleOption
@onready var touch_mode_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/TouchModeOption
@onready var difficulty_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/DifficultyOption
@onready var edit_touch_btn: Button = $SafeArea/Center/Panel/VBox/EditTouchBtn
@onready var save_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/SaveBtn
@onready var back_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/BackBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	# Match sculpted dark-temple aesthetic from the main menu.
	var temple_sb := StyleBoxFlat.new()
	temple_sb.bg_color = Color(0.032, 0.024, 0.018, 0.94)
	temple_sb.border_width_left = 2
	temple_sb.border_width_top = 2
	temple_sb.border_width_right = 2
	temple_sb.border_width_bottom = 2
	temple_sb.border_color = Color(0.86, 0.66, 0.30, 0.85)
	temple_sb.set_corner_radius_all(4)
	temple_sb.content_margin_left = 30.0
	temple_sb.content_margin_right = 30.0
	temple_sb.content_margin_top = 22.0
	temple_sb.content_margin_bottom = 22.0
	temple_sb.shadow_color = Color(1.0, 0.58, 0.12, 0.14)
	temple_sb.shadow_size = 24
	panel.add_theme_stylebox_override("panel", temple_sb)
	dim_rect.color = Color(0.012, 0.009, 0.007, 0.82)

	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("SETTINGS")
		EclipseAAATheme.style_header(header, 24, EclipseAAATheme.IVORY)
		const GEAR_ICON := "res://assets/textures/title_menu/menu_icon_gear.png"
		if ResourceLoader.exists(GEAR_ICON) and header.get_parent().get_node_or_null("GearEmblem") == null:
			var g_row := HBoxContainer.new()
			g_row.name = "GearRow"
			g_row.alignment = BoxContainer.ALIGNMENT_CENTER
			g_row.add_theme_constant_override("separation", 10)
			g_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var gear_tex := TextureRect.new()
			gear_tex.name = "GearEmblem"
			gear_tex.texture = load(GEAR_ICON) as Texture2D
			gear_tex.custom_minimum_size = Vector2(34.0, 34.0)
			gear_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			gear_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			gear_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var parent_v: Node = header.get_parent()
			var idx: int = header.get_index()
			parent_v.add_child(g_row)
			parent_v.move_child(g_row, idx)
			parent_v.remove_child(header)
			g_row.add_child(gear_tex)
			g_row.add_child(header)

	# Give SAVE button the same sculpted molten-gold bar on hover/active!
	for act_btn: Button in [save_btn, back_btn]:
		var b_bar := EclipseMenuBar.new()
		b_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b_bar.is_active = false
		b_bar.glow_amount = 0.0
		b_bar.show_bottom_divider = true
		act_btn.add_child(b_bar)
		act_btn.move_child(b_bar, 0)
		act_btn.custom_minimum_size = Vector2(200.0, 48.0)
		act_btn.flat = true
		act_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		act_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		act_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		act_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		act_btn.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
		act_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.84, 1.0))
		act_btn.mouse_entered.connect(func() -> void: b_bar.glow_amount = 1.0)
		act_btn.mouse_exited.connect(func() -> void: b_bar.glow_amount = 0.0)
		act_btn.focus_entered.connect(func() -> void: b_bar.glow_amount = 1.0)
		act_btn.focus_exited.connect(func() -> void: b_bar.glow_amount = 0.0)
	for vl: Label in [master_val, music_val, sfx_val, touch_op_val, touch_sc_val]:
		EclipseAAATheme.style_header(vl, 13, EclipseAAATheme.GOLD_BRIGHT)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for c: Control in [
		master_slider, music_slider, sfx_slider, graphics_opt,
		touch_opacity_slider, touch_scale_slider, subtitle_opt,
		hud_style_opt, touch_mode_opt, difficulty_opt,
		save_btn, back_btn, edit_touch_btn,
	]:
		c.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	graphics_opt.clear()
	graphics_opt.add_item("Low (60 FPS)", 0)
	graphics_opt.add_item("Medium (Default)", 1)
	graphics_opt.add_item("High (Cinematic)", 2)
	subtitle_opt.clear()
	subtitle_opt.add_item("Normal", 0)
	subtitle_opt.add_item("Large", 1)
	hud_style_opt.clear()
	hud_style_opt.add_item("Noir Relic (Default)", 0)
	hud_style_opt.add_item("Minimal Obsidian", 1)
	hud_style_opt.add_item("Sculpted Egyptian Gold", 2)
	touch_mode_opt.clear()
	touch_mode_opt.add_item("Auto (Mobile & Web)", 0)
	touch_mode_opt.add_item("Always On", 1)
	touch_mode_opt.add_item("Always Off", 2)
	difficulty_opt.clear()
	difficulty_opt.add_item("Easy", 0)
	difficulty_opt.add_item("Medium (Default)", 1)
	difficulty_opt.add_item("Hard", 2)

	load_from_save()
	master_slider.value_changed.connect(_on_audio_slider_changed)
	music_slider.value_changed.connect(_on_audio_slider_changed)
	sfx_slider.value_changed.connect(_on_audio_slider_changed)
	touch_opacity_slider.value_changed.connect(func(_v: float) -> void: _refresh_value_labels())
	touch_scale_slider.value_changed.connect(func(_v: float) -> void: _refresh_value_labels())
	edit_touch_btn.pressed.connect(_on_edit_touch_pressed)
	save_btn.pressed.connect(_on_save_pressed)
	back_btn.pressed.connect(_on_cancel_pressed)
	_open_tween = EclipseAAATheme.animate_modal_open(panel, dim_rect)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)


func load_from_save() -> void:
	var s: Dictionary = SaveManager.get_settings()
	_orig_master = float(s.get("master_volume", 1.0))
	_orig_music = float(s.get("music_volume", 0.8))
	_orig_sfx = float(s.get("sfx_volume", 1.0))
	master_slider.set_value_no_signal(_orig_master)
	music_slider.set_value_no_signal(_orig_music)
	sfx_slider.set_value_no_signal(_orig_sfx)
	var gp: String = str(s.get("graphics_preset", "medium"))
	graphics_opt.selected = 0 if gp == "low" else (2 if gp == "high" else 1)
	touch_opacity_slider.set_value_no_signal(float(s.get("touch_opacity", 0.78)))
	touch_scale_slider.set_value_no_signal(float(s.get("touch_scale", 1.0)))
	subtitle_opt.selected = 1 if str(s.get("subtitle_size", "normal")) == "large" else 0
	var hs: String = str(s.get("hud_style", "noir"))
	hud_style_opt.selected = 2 if hs == "egyptian" else (1 if hs == "minimal" else 0)
	var tm: String = str(s.get("touch_mode", "auto"))
	touch_mode_opt.selected = 1 if tm == "on" else (2 if tm == "off" else 0)
	var diff_id: String = DifficultyConfig.normalize_id(str(s.get("difficulty", "medium")))
	difficulty_opt.selected = 0 if diff_id == "easy" else (2 if diff_id == "hard" else 1)
	_refresh_value_labels()


func _refresh_value_labels() -> void:
	master_val.text = "%d%%" % int(round(master_slider.value * 100.0))
	music_val.text = "%d%%" % int(round(music_slider.value * 100.0))
	sfx_val.text = "%d%%" % int(round(sfx_slider.value * 100.0))
	touch_op_val.text = "%d%%" % int(round(touch_opacity_slider.value * 100.0))
	touch_sc_val.text = "%.2fx" % touch_scale_slider.value


func _on_audio_slider_changed(_v: float) -> void:
	_refresh_value_labels()
	AudioManager.apply_volume_settings(master_slider.value, music_slider.value, sfx_slider.value)


func collect_settings() -> Dictionary:
	return {
		"master_volume": master_slider.value,
		"music_volume": music_slider.value,
		"sfx_volume": sfx_slider.value,
		"graphics_preset": "low" if graphics_opt.selected == 0 else ("high" if graphics_opt.selected == 2 else "medium"),
		"touch_opacity": touch_opacity_slider.value,
		"touch_scale": touch_scale_slider.value,
		"subtitle_size": "large" if subtitle_opt.selected == 1 else "normal",
		"hud_style": "egyptian" if hud_style_opt.selected == 2 else ("minimal" if hud_style_opt.selected == 1 else "noir"),
		"touch_mode": "on" if touch_mode_opt.selected == 1 else ("off" if touch_mode_opt.selected == 2 else "auto"),
		"difficulty": "easy" if difficulty_opt.selected == 0 else ("hard" if difficulty_opt.selected == 2 else "medium"),
	}


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			_on_cancel_pressed()
			get_viewport().set_input_as_handled()


func _on_edit_touch_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var editor := TouchHudEditor.new()
	add_child(editor)


func _on_save_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var collected: Dictionary = collect_settings()
	var prev_layout: Variant = SaveManager.get_settings().get("touch_layout", {})
	collected["touch_layout"] = prev_layout if typeof(prev_layout) == TYPE_DICTIONARY else {}
	SaveManager.update_settings(collected)
	GameManager.set_difficulty(str(collected.get("difficulty", "medium")))
	closed.emit()
	queue_free()


func _on_cancel_pressed() -> void:
	AudioManager.apply_volume_settings(_orig_master, _orig_music, _orig_sfx)
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()
