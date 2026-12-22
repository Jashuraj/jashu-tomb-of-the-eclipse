class_name DeathScreen
extends Control
## 1.2 s slow-motion collapse (ignore_time_scale = true), killer tip, and instant checkpoint retry.

signal retry_requested()
signal camp_requested()

const SLOW_MO_DURATION: float = 1.2

var _token: int = 0

@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var tip_label: Label = $SafeArea/Center/Panel/VBox/TipLabel
@onready var retry_btn: Button = $SafeArea/Center/Panel/VBox/RetryBtn
@onready var camp_btn: Button = $SafeArea/Center/Panel/VBox/CampBtn
@onready var panel: PanelContainer = $SafeArea/Center/Panel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("FALLEN IN THE DARK")
		EclipseAAATheme.style_header(header, 26, EclipseAAATheme.CRIMSON)
	panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.CRIMSON, 1, 28.0, 22.0, EclipseAAATheme.OBSIDIAN_DEEP))
	EclipseAAATheme.style_danger_button(retry_btn)
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	retry_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	camp_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	)

	tip_label.text = GameManager.last_death_tip
	retry_btn.pressed.connect(_on_retry)
	camp_btn.pressed.connect(_on_load_camp)
	fade_rect.color = Color(0.08, 0.06, 0.02, 0.0)
	panel.modulate.a = 0.0
	_start_collapse_sequence()


func _exit_tree() -> void:
	_token += 1
	Engine.time_scale = 1.0


func set_killer_tip(tip: String) -> void:
	GameManager.last_death_tip = tip
	if tip_label != null:
		tip_label.text = tip


func _start_collapse_sequence() -> void:
	_token += 1
	var my_token: int = _token
	Engine.time_scale = 0.25
	var tween: Tween = create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_parallel(true)
	tween.tween_property(fade_rect, "color:a", 0.88, SLOW_MO_DURATION)
	tween.tween_property(panel, "modulate:a", 1.0, SLOW_MO_DURATION * 0.75)
	var timer: SceneTreeTimer = get_tree().create_timer(SLOW_MO_DURATION, true, false, true)
	await timer.timeout
	if my_token == _token:
		Engine.time_scale = 1.0


func _on_retry() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	_token += 1
	GameManager.cancel_time_scale_effects()
	retry_requested.emit()
	GameManager.restart_checkpoint()


func _on_load_camp() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	_token += 1
	GameManager.cancel_time_scale_effects()
	camp_requested.emit()
	GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
