class_name PauseMenu
extends Control
## AAA Pause overlay freezing SceneTree with Resume, Restart, Controls, Settings, and Title.

signal resumed()
signal restart_requested()
signal quit_to_title_requested()

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://ui/components/controls_panel.tscn")

var _settings_overlay: SettingsMenu = null
var _controls_overlay: ControlsPanel = null
var _open_tween: Tween = null
var _hud_owner: Node = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var chapter_sub: Label = $SafeArea/Center/Panel/VBox/ChapterSub
@onready var difficulty_badge: Label = $SafeArea/Center/Panel/VBox/DifficultyBadge
@onready var resume_btn: Button = $SafeArea/Center/Panel/VBox/ResumeBtn
@onready var restart_btn: Button = $SafeArea/Center/Panel/VBox/RestartBtn
@onready var controls_btn: Button = $SafeArea/Center/Panel/VBox/ControlsBtn
@onready var hud_style_btn: Button = $SafeArea/Center/Panel/VBox/HudStyleBtn
@onready var touch_mode_btn: Button = $SafeArea/Center/Panel/VBox/TouchModeBtn
@onready var edit_touch_btn: Button = $SafeArea/Center/Panel/VBox/EditTouchBtn
@onready var settings_btn: Button = $SafeArea/Center/Panel/VBox/SettingsBtn
@onready var title_btn: Button = $SafeArea/Center/Panel/VBox/TitleBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hud_owner = get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(_hud_owner) and _hud_owner.has_method("set_modal_overlay_active"):
		_hud_owner.call("set_modal_overlay_active", true)
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("PAUSED")
		EclipseAAATheme.style_header(header, 24, EclipseAAATheme.GOLD_BRIGHT)
	if GameManager.current_level > 0:
		chapter_sub.text = "CHAPTER %02d  •  %s" % [GameManager.current_level, GameManager.current_level_title.to_upper()]
	else:
		chapter_sub.text = GameManager.current_level_title.to_upper()
	chapter_sub.add_theme_font_size_override("font_size", 11)
	chapter_sub.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	EclipseAAATheme.style_header(difficulty_badge, 12, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_primary_button(resume_btn)
	EclipseAAATheme.style_danger_button(title_btn)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [resume_btn, restart_btn, controls_btn, hud_style_btn, touch_mode_btn, edit_touch_btn, settings_btn, title_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	_refresh_hud_quick_labels()
	SaveManager.settings_changed.connect(_on_settings_changed)

	get_tree().paused = true
	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
	controls_btn.pressed.connect(_on_controls)
	hud_style_btn.pressed.connect(_on_cycle_hud_style)
	touch_mode_btn.pressed.connect(_on_cycle_touch_mode)
	edit_touch_btn.pressed.connect(_on_edit_touch)
	settings_btn.pressed.connect(_on_settings)
	title_btn.pressed.connect(_on_quit_to_title)
	_open_tween = EclipseAAATheme.animate_modal_open(panel, dim_rect)


func _exit_tree() -> void:
	if is_instance_valid(_hud_owner) and _hud_owner.has_method("set_modal_overlay_active"):
		_hud_owner.call("set_modal_overlay_active", false)
	_hud_owner = null
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if get_tree() != null and get_tree().paused:
		get_tree().paused = false


func _on_settings_changed(_s: Dictionary) -> void:
	_refresh_hud_quick_labels()


func _refresh_hud_quick_labels() -> void:
	var s: Dictionary = SaveManager.get_settings()
	var hs: String = str(s.get("hud_style", "noir"))
	var tm: String = str(s.get("touch_mode", "auto"))
	hud_style_btn.text = "HUD STYLE: EGYPTIAN" if hs == "egyptian" else ("HUD STYLE: MINIMAL" if hs == "minimal" else "HUD STYLE: NOIR")
	touch_mode_btn.text = "TOUCH HUD: ON" if tm == "on" else ("TOUCH HUD: OFF" if tm == "off" else "TOUCH HUD: AUTO")
	if difficulty_badge != null:
		difficulty_badge.text = "DIFFICULTY: %s" % DifficultyConfig.get_label(str(s.get("difficulty", DifficultyConfig.DEFAULT_ID)))


func _on_cycle_hud_style() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var s: Dictionary = SaveManager.get_settings()
	var cur: String = str(s.get("hud_style", "noir"))
	s["hud_style"] = "minimal" if cur == "noir" else ("egyptian" if cur == "minimal" else "noir")
	SaveManager.update_settings(s)


func _on_edit_touch() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var editor := TouchHudEditor.new()
	add_child(editor)


func _on_cycle_touch_mode() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var s: Dictionary = SaveManager.get_settings()
	var cur: String = str(s.get("touch_mode", "auto"))
	s["touch_mode"] = "on" if cur == "auto" else ("off" if cur == "on" else "auto")
	SaveManager.update_settings(s)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)


func _unhandled_input(event: InputEvent) -> void:
	if _settings_overlay != null or _controls_overlay != null:
		return
	if event.is_action_pressed(&"pause"):
		_on_resume()
		get_viewport().set_input_as_handled()


func _on_resume() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	GameManager.set_paused(false)
	resumed.emit()
	queue_free()


func _on_restart() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	GameManager.set_paused(false)
	restart_requested.emit()
	GameManager.restart_checkpoint()


func _on_controls() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _controls_overlay != null and is_instance_valid(_controls_overlay):
		return
	_controls_overlay = CONTROLS_SCENE.instantiate() as ControlsPanel
	add_child(_controls_overlay)
	_controls_overlay.closed.connect(func() -> void:
		_controls_overlay = null
	)


func _on_settings() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void:
		_settings_overlay = null
	)


func _on_quit_to_title() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	GameManager.set_paused(false)
	quit_to_title_requested.emit()
	GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
