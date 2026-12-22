class_name PauseMenu
extends Control
## Pause overlay freezing the SceneTree with Resume, Restart Checkpoint, Settings, and Title.

signal resumed()
signal restart_requested()
signal quit_to_title_requested()

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://ui/components/controls_panel.tscn")

var _settings_overlay: SettingsMenu = null
var _controls_overlay: ControlsPanel = null

@onready var safe_area: MarginContainer = $SafeArea
@onready var resume_btn: Button = $SafeArea/Center/Panel/VBox/ResumeBtn
@onready var restart_btn: Button = $SafeArea/Center/Panel/VBox/RestartBtn
@onready var controls_btn: Button = $SafeArea/Center/Panel/VBox/ControlsBtn
@onready var settings_btn: Button = $SafeArea/Center/Panel/VBox/SettingsBtn
@onready var title_btn: Button = $SafeArea/Center/Panel/VBox/TitleBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("PAUSED")
		EclipseAAATheme.style_header(header, 24, EclipseAAATheme.GOLD_BRIGHT)
	var panel: PanelContainer = get_node_or_null("SafeArea/Center/Panel") as PanelContainer
	if panel != null:
		panel.remove_theme_stylebox_override("panel")
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [resume_btn, restart_btn, controls_btn, settings_btn, title_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	)

	get_tree().paused = true
	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
	controls_btn.pressed.connect(_on_controls)
	settings_btn.pressed.connect(_on_settings)
	title_btn.pressed.connect(_on_quit_to_title)


func _exit_tree() -> void:
	if get_tree() != null and get_tree().paused:
		get_tree().paused = false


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
