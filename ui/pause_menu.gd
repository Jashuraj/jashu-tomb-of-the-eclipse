class_name PauseMenu
extends Control
## Pause overlay freezing the SceneTree with Resume, Restart Checkpoint, Settings, and Title.

signal resumed()
signal restart_requested()
signal quit_to_title_requested()

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")

var _settings_overlay: SettingsMenu = null

@onready var safe_area: MarginContainer = $SafeArea
@onready var resume_btn: Button = $SafeArea/Center/Panel/VBox/ResumeBtn
@onready var restart_btn: Button = $SafeArea/Center/Panel/VBox/RestartBtn
@onready var settings_btn: Button = $SafeArea/Center/Panel/VBox/SettingsBtn
@onready var title_btn: Button = $SafeArea/Center/Panel/VBox/TitleBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [resume_btn, restart_btn, settings_btn, title_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	)

	get_tree().paused = true
	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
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
