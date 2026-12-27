class_name PauseMenu
extends Control
## AAA Pause overlay freezing SceneTree with Resume, Restart, Controls, Settings, and Title.

signal resumed()
signal restart_requested()
signal quit_to_title_requested()

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://ui/components/controls_panel.tscn")
const LEADERBOARD_SCENE: PackedScene = preload("res://ui/leaderboard_overlay.tscn")
const STATS_SCENE: PackedScene = preload("res://ui/player_stats_overlay.tscn")
const PRIVACY_SCENE: PackedScene = preload("res://ui/privacy_settings_overlay.tscn")

var _settings_overlay: SettingsMenu = null
var _controls_overlay: ControlsPanel = null
var _leaderboard_overlay: LeaderboardOverlay = null
var _stats_overlay: PlayerStatsOverlay = null
var _privacy_overlay: PrivacySettingsOverlay = null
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
	dim_rect.color = Color(0.012, 0.009, 0.007, 0.80)
	EgyptianTempleUI.add_temple_embers_behind(self, dim_rect)
	var inner_pad: MarginContainer = EgyptianTempleUI.wrap_with_temple_frame(panel, 30, 18, EgyptianTempleUI.GOLD_BORDER, EgyptianTempleUI.OBSIDIAN_BG)
	var vbox: VBoxContainer = inner_pad.get_node_or_null("VBox") as VBoxContainer
	if vbox != null:
		vbox.add_theme_constant_override("separation", 7)
	var header: Label = vbox.get_node_or_null("Header") as Label if vbox != null else null
	if header != null:
		header.text = EclipseAAATheme.format_tracked("PAUSED")
		EclipseAAATheme.style_header(header, 22, EgyptianTempleUI.GOLD_BRIGHT)
		if ResourceLoader.exists(EgyptianTempleUI.TEX_CREST) and vbox.get_node_or_null("TempleCrest") == null:
			var c_row := CenterContainer.new()
			c_row.name = "TempleCrest"
			c_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var crest := TextureRect.new()
			crest.texture = load(EgyptianTempleUI.TEX_CREST) as Texture2D
			crest.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			crest.custom_minimum_size = Vector2(118.0, 28.0)
			crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c_row.add_child(crest)
			vbox.add_child(c_row)
			vbox.move_child(c_row, 0)
	if vbox != null:
		EgyptianTempleUI.replace_divider_with_temple(vbox.get_node_or_null("Divider"), EgyptianTempleUI.GOLD_BRIGHT)
	if GameManager.current_level > 0:
		chapter_sub.text = "CHAPTER %02d  •  %s" % [GameManager.current_level, GameManager.current_level_title.to_upper()]
	else:
		chapter_sub.text = GameManager.current_level_title.to_upper()
	chapter_sub.add_theme_font_size_override("font_size", 11)
	chapter_sub.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	EclipseAAATheme.style_header(difficulty_badge, 12, EgyptianTempleUI.GOLD_BRIGHT)
	EgyptianTempleUI.style_gold_cta(resume_btn, 13)
	resume_btn.custom_minimum_size.y = 38.0
	for sb_btn: Button in [restart_btn, controls_btn, hud_style_btn, touch_mode_btn, edit_touch_btn, settings_btn]:
		EgyptianTempleUI.style_temple_btn(sb_btn, 12)
		sb_btn.custom_minimum_size.y = 34.0
	EgyptianTempleUI.style_danger_btn(title_btn, 12)
	title_btn.custom_minimum_size.y = 36.0
	if vbox != null and vbox.get_node_or_null("OnlineBtnsRow") == null:
		var online_row := HBoxContainer.new()
		online_row.name = "OnlineBtnsRow"
		online_row.add_theme_constant_override("separation", 6)
		var lb_btn := Button.new()
		lb_btn.name = "LeaderboardBtn"
		lb_btn.text = "LEADERBOARD"
		lb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb_btn.custom_minimum_size.y = 32.0
		EgyptianTempleUI.style_temple_btn(lb_btn, 11)
		lb_btn.pressed.connect(_on_leaderboard)
		online_row.add_child(lb_btn)
		var st_btn := Button.new()
		st_btn.name = "PlayerStatsBtn"
		st_btn.text = "MY STATS"
		st_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		st_btn.custom_minimum_size.y = 32.0
		EgyptianTempleUI.style_temple_btn(st_btn, 11)
		st_btn.pressed.connect(_on_stats)
		online_row.add_child(st_btn)
		var pr_btn := Button.new()
		pr_btn.name = "PrivacyBtn"
		pr_btn.text = "PRIVACY"
		pr_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pr_btn.custom_minimum_size.y = 32.0
		EgyptianTempleUI.style_temple_btn(pr_btn, 10)
		pr_btn.pressed.connect(_on_privacy)
		online_row.add_child(pr_btn)
		vbox.add_child(online_row)
		vbox.move_child(online_row, maxi(0, title_btn.get_index()))
	if DisplayServer.get_name() != "headless":
		resume_btn.call_deferred("grab_focus")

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
	if _settings_overlay != null or _controls_overlay != null or _leaderboard_overlay != null or _stats_overlay != null or _privacy_overlay != null:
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


func _on_leaderboard() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _leaderboard_overlay != null and is_instance_valid(_leaderboard_overlay):
		return
	_leaderboard_overlay = LEADERBOARD_SCENE.instantiate() as LeaderboardOverlay
	add_child(_leaderboard_overlay)
	_leaderboard_overlay.closed.connect(func() -> void:
		_leaderboard_overlay = null
	)


func _on_stats() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _stats_overlay != null and is_instance_valid(_stats_overlay):
		return
	_stats_overlay = STATS_SCENE.instantiate() as PlayerStatsOverlay
	add_child(_stats_overlay)
	_stats_overlay.closed.connect(func() -> void:
		_stats_overlay = null
	)


func _on_privacy() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _privacy_overlay != null and is_instance_valid(_privacy_overlay):
		return
	_privacy_overlay = PRIVACY_SCENE.instantiate() as PrivacySettingsOverlay
	add_child(_privacy_overlay)
	_privacy_overlay.closed.connect(func() -> void:
		_privacy_overlay = null
	)


func _on_quit_to_title() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	GameManager.set_paused(false)
	quit_to_title_requested.emit()
	GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
