class_name SettingsMenu
extends Control
## Reusable settings overlay persisting audio, graphics, touch HUD, and subtitles.

signal closed()

@onready var safe_area: MarginContainer = $SafeArea
@onready var master_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/MasterSlider
@onready var music_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/MusicSlider
@onready var sfx_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/SfxSlider
@onready var graphics_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/GraphicsOption
@onready var touch_opacity_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/TouchOpacitySlider
@onready var touch_scale_slider: HSlider = $SafeArea/Center/Panel/VBox/Grid/TouchScaleSlider
@onready var subtitle_opt: OptionButton = $SafeArea/Center/Panel/VBox/Grid/SubtitleOption
@onready var save_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/SaveBtn
@onready var back_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/BackBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("SETTINGS")
		EclipseAAATheme.style_header(header, 24, EclipseAAATheme.GOLD_BRIGHT)
	var panel: PanelContainer = get_node_or_null("SafeArea/Center/Panel") as PanelContainer
	if panel != null:
		panel.remove_theme_stylebox_override("panel")
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for c: Control in [
		master_slider, music_slider, sfx_slider, graphics_opt,
		touch_opacity_slider, touch_scale_slider, subtitle_opt,
		save_btn, back_btn,
	]:
		c.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	)

	graphics_opt.clear()
	graphics_opt.add_item("Low (60 FPS)", 0)
	graphics_opt.add_item("Medium (Default)", 1)
	subtitle_opt.clear()
	subtitle_opt.add_item("Normal", 0)
	subtitle_opt.add_item("Large", 1)

	load_from_save()
	save_btn.pressed.connect(_on_save_pressed)
	back_btn.pressed.connect(_on_close_pressed)


func load_from_save() -> void:
	var s: Dictionary = SaveManager.get_settings()
	master_slider.value = float(s.get("master_volume", 1.0))
	music_slider.value = float(s.get("music_volume", 0.8))
	sfx_slider.value = float(s.get("sfx_volume", 1.0))
	graphics_opt.selected = 0 if str(s.get("graphics_preset", "medium")) == "low" else 1
	touch_opacity_slider.value = float(s.get("touch_opacity", 0.78))
	touch_scale_slider.value = float(s.get("touch_scale", 1.0))
	subtitle_opt.selected = 1 if str(s.get("subtitle_size", "normal")) == "large" else 0


func collect_settings() -> Dictionary:
	return {
		"master_volume": master_slider.value,
		"music_volume": music_slider.value,
		"sfx_volume": sfx_slider.value,
		"graphics_preset": "low" if graphics_opt.selected == 0 else "medium",
		"touch_opacity": touch_opacity_slider.value,
		"touch_scale": touch_scale_slider.value,
		"subtitle_size": "large" if subtitle_opt.selected == 1 else "normal",
	}


func _on_save_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	SaveManager.update_settings(collect_settings())
	_on_close_pressed()


func _on_close_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()
