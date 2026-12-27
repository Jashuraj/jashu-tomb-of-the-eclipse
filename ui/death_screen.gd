class_name DeathScreen
extends Control
## 1.2 s slow-motion collapse (ignore_time_scale = true), killer tip, and instant checkpoint retry.

signal retry_requested()
signal camp_requested()

const SLOW_MO_DURATION: float = 1.2

var _token: int = 0
var _collapse_tween: Tween = null
var _hud_owner: Node = null
var is_game_over: bool = true
var _respawn_cb: Callable = Callable()

var _header_label: Label = null

@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var tip_label: Label = $SafeArea/Center/Panel/VBox/TipLabel
@onready var retry_btn: Button = $SafeArea/Center/Panel/VBox/RetryBtn
@onready var camp_btn: Button = $SafeArea/Center/Panel/VBox/CampBtn
@onready var panel: PanelContainer = $SafeArea/Center/Panel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hud_owner = get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(_hud_owner) and _hud_owner.has_method("set_modal_overlay_active"):
		_hud_owner.call("set_modal_overlay_active", true)
	EclipseAAATheme.apply_to(self)
	EgyptianTempleUI.add_temple_embers_behind(self, fade_rect)
	var inner_pad: MarginContainer = EgyptianTempleUI.wrap_with_temple_frame(panel, 36, 28, EgyptianTempleUI.CRIMSON_BORDER, EgyptianTempleUI.OBSIDIAN_CRIMSON)
	var vbox: VBoxContainer = inner_pad.get_node_or_null("VBox") as VBoxContainer
	_header_label = vbox.get_node_or_null("Header") as Label if vbox != null else null
	if _header_label != null:
		_header_label.text = EclipseAAATheme.format_tracked("FALLEN IN THE DARK")
		EclipseAAATheme.style_header(_header_label, 24, EgyptianTempleUI.CRIMSON_BRIGHT)
		if ResourceLoader.exists(EgyptianTempleUI.TEX_CREST) and vbox.get_node_or_null("TempleCrest") == null:
			var c_row := CenterContainer.new()
			c_row.name = "TempleCrest"
			c_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var crest := TextureRect.new()
			crest.texture = load(EgyptianTempleUI.TEX_CREST) as Texture2D
			crest.modulate = Color(1.0, 0.44, 0.36, 0.92)
			crest.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			crest.custom_minimum_size = Vector2(150.0, 38.0)
			crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c_row.add_child(crest)
			vbox.add_child(c_row)
			vbox.move_child(c_row, 0)
	if vbox != null:
		EgyptianTempleUI.replace_divider_with_temple(vbox.get_node_or_null("Divider"), EgyptianTempleUI.CRIMSON_BORDER)
	tip_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	EgyptianTempleUI.style_danger_btn(retry_btn, 13)
	EgyptianTempleUI.style_temple_btn(camp_btn, 12)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	retry_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	camp_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	tip_label.text = GameManager.last_death_tip
	retry_btn.pressed.connect(_on_retry)
	camp_btn.pressed.connect(_on_load_camp)
	fade_rect.color = Color(0.06, 0.018, 0.02, 0.0)
	panel.modulate.a = 0.0
	_apply_lives_ui()
	_start_collapse_sequence()


func configure_for_lives(lives_remaining: int, max_lives: int, respawn_cb: Callable = Callable()) -> void:
	is_game_over = (lives_remaining <= 0)
	_respawn_cb = respawn_cb
	_apply_lives_ui(lives_remaining, max_lives)


func _apply_lives_ui(lives_remaining: int = -1, max_lives: int = -1) -> void:
	var rem: int = GameManager.lives if lives_remaining < 0 else lives_remaining
	var mx: int = GameManager.MAX_LIVES if max_lives < 0 else max_lives
	is_game_over = (rem <= 0) or not _respawn_cb.is_valid()
	var header: Label = _header_label if _header_label != null else (get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label)
	if header != null:
		if not is_game_over:
			header.text = EclipseAAATheme.format_tracked("FALLEN  •  LIVES: %d / %d" % [rem, mx])
		else:
			header.text = EclipseAAATheme.format_tracked("GAME OVER")
	if retry_btn != null:
		retry_btn.text = "RESTART LEVEL" if is_game_over else "RESPAWN AT CHECKPOINT (%d LEFT)" % rem
	if camp_btn != null:
		camp_btn.text = "MAIN MENU" if is_game_over else "RESTART LEVEL"


func _exit_tree() -> void:
	if is_instance_valid(_hud_owner) and _hud_owner.has_method("set_modal_overlay_active"):
		_hud_owner.call("set_modal_overlay_active", false)
	_hud_owner = null
	_token += 1
	if _collapse_tween != null and _collapse_tween.is_valid():
		_collapse_tween.kill()
		_collapse_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	Engine.time_scale = 1.0


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)


func set_killer_tip(tip: String) -> void:
	GameManager.last_death_tip = tip
	if tip_label != null:
		tip_label.text = tip


func _start_collapse_sequence() -> void:
	_token += 1
	var my_token: int = _token
	Engine.time_scale = 0.25
	if _collapse_tween != null and _collapse_tween.is_valid():
		_collapse_tween.kill()
	panel.offset_transform_enabled = true
	panel.offset_transform_position = Vector2(0.0, 16.0)
	_collapse_tween = create_tween()
	_collapse_tween.set_ignore_time_scale(true)
	_collapse_tween.set_parallel(true)
	_collapse_tween.tween_property(fade_rect, "color:a", 0.88, SLOW_MO_DURATION)
	_collapse_tween.tween_property(panel, "modulate:a", 1.0, SLOW_MO_DURATION * 0.72).set_trans(Tween.TRANS_CUBIC)
	_collapse_tween.tween_property(panel, "offset_transform_position:y", 0.0, SLOW_MO_DURATION * 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var timer: SceneTreeTimer = get_tree().create_timer(SLOW_MO_DURATION, true, false, true)
	await timer.timeout
	if my_token == _token:
		Engine.time_scale = 1.0


func _on_retry() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	_token += 1
	GameManager.cancel_time_scale_effects()
	retry_requested.emit()
	if not is_game_over and _respawn_cb.is_valid():
		var cb: Callable = _respawn_cb
		queue_free()
		cb.call()
		return
	GameManager.restart_level()


func _on_load_camp() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	_token += 1
	GameManager.cancel_time_scale_effects()
	if not is_game_over:
		GameManager.restart_level()
		return
	camp_requested.emit()
	GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
