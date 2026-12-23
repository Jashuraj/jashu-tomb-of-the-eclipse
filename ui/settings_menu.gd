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
@onready var save_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/SaveBtn
@onready var back_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/BackBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("SETTINGS")
		EclipseAAATheme.style_header(header, 24, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_primary_button(save_btn)
	for vl: Label in [master_val, music_val, sfx_val, touch_op_val, touch_sc_val]:
		EclipseAAATheme.style_header(vl, 13, EclipseAAATheme.GOLD_BRIGHT)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for c: Control in [
		master_slider, music_slider, sfx_slider, graphics_opt,
		touch_opacity_slider, touch_scale_slider, subtitle_opt,
		hud_style_opt, touch_mode_opt,
		save_btn, back_btn,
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

	load_from_save()
	master_slider.value_changed.connect(_on_audio_slider_changed)
	music_slider.value_changed.connect(_on_audio_slider_changed)
	sfx_slider.value_changed.connect(_on_audio_slider_changed)
	touch_opacity_slider.value_changed.connect(func(_v: float) -> void: _refresh_value_labels())
	touch_scale_slider.value_changed.connect(func(_v: float) -> void: _refresh_value_labels())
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
	}


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			_on_cancel_pressed()
			get_viewport().set_input_as_handled()


func _on_save_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	SaveManager.update_settings(collect_settings())
	closed.emit()
	queue_free()


func _on_cancel_pressed() -> void:
	AudioManager.apply_volume_settings(_orig_master, _orig_music, _orig_sfx)
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()
