class_name HudMain
extends CanvasLayer
## Safe-area, signal-driven HUD for PC, Web, and Android landscape (GDD Section 9.3).

signal pause_requested()
signal settings_requested()
signal map_requested()
signal craft_requested()

const PORTRAIT_PATH: String = "res://assets/sprites/ui/jashu_portrait_placeholder.png"
const POWER_LABELS: Dictionary = {
	&"stone_recall": "RECALL",
	&"weight_shift": "WEIGHT",
	&"self_blind": "BLIND",
	&"cold_weld": "WELD",
}

var _player: JashuPlayer = null
var _touch_detected: bool = false
var _banner_tween: Tween = null
var _debug_visible: bool = false

@onready var safe_area_hud: MarginContainer = $SafeAreaHUD
@onready var portrait_rect: TextureRect = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/Portrait
@onready var hp_bar: ProgressBar = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/HealthBar
@onready var lucidity_bar: ProgressBar = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/LucidityBar
@onready var gold_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/GoldLabel
@onready var shards_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/ShardsLabel
@onready var banner_panel: PanelContainer = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner
@onready var banner_title: Label = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner/BannerVBox/BannerTitle
@onready var banner_objective: Label = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner/BannerVBox/BannerObjective
@onready var ammo_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/AmmoLabel
@onready var power_badge: Label = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/PowerBadge
@onready var settings_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/SettingsBtn
@onready var pause_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/PauseBtn
@onready var map_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/MapBtn
@onready var touch_root: Control = $SafeAreaHUD/RootVBox/BottomArea/TouchControls
@onready var joystick: VirtualJoystick = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/JoystickAnchor/VirtualJoystick
@onready var btn_jump: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnJump
@onready var btn_shoot: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnShoot
@onready var btn_sword: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnSword
@onready var btn_dodge: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnDodge
@onready var btn_craft: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnCraft
@onready var btn_power: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnPower
@onready var context_pill: PanelContainer = $SafeAreaHUD/RootVBox/BottomArea/ContextPill
@onready var context_label: Label = $SafeAreaHUD/RootVBox/BottomArea/ContextPill/ContextLabel
@onready var debug_label: Label = $SafeAreaHUD/RootVBox/DebugLabel


func _ready() -> void:
	layer = 10
	if ResourceLoader.exists(PORTRAIT_PATH):
		portrait_rect.texture = load(PORTRAIT_PATH)
	_enforce_mouse_filter_ignore(safe_area_hud)
	_restore_interactive_filters()
	_apply_safe_area_margins()
	get_viewport().size_changed.connect(_apply_safe_area_margins)

	settings_btn.pressed.connect(func() -> void: settings_requested.emit())
	pause_btn.pressed.connect(func() -> void:
		GameManager.toggle_pause()
		pause_requested.emit()
	)
	map_btn.pressed.connect(func() -> void: map_requested.emit())

	_setup_touch_controls()
	_touch_detected = OS.has_feature("mobile")
	_refresh_touch_visibility()

	GameManager.level_changed.connect(_on_level_changed)
	GameManager.active_power_changed.connect(_on_active_power_changed)
	GameManager.touch_hud_override_changed.connect(func(_v: bool) -> void: _refresh_touch_visibility())

	_on_level_changed(
		GameManager.current_season,
		GameManager.current_level,
		GameManager.current_level_title,
		GameManager.current_objective
	)
	_on_active_power_changed(GameManager.active_power)
	debug_label.visible = false
	set_process(false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not _touch_detected:
		_touch_detected = true
		_refresh_touch_visibility()
	if event.is_action_pressed(&"toggle_touch_hud"):
		GameManager.toggle_touch_hud_override()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"toggle_debug"):
		_debug_visible = not _debug_visible
		debug_label.visible = _debug_visible
		set_process(_debug_visible)
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	# Active ONLY when F3 debug overlay is toggled on.
	if not _debug_visible or _player == null:
		return
	debug_label.text = "FPS:%d  POS:(%.2f, %.2f, %.2f)  VEL:(%.1f, %.1f)  LANE:%d  STATE:%s  TOUCH_HUD:%s" % [
		Engine.get_frames_per_second(),
		_player.global_position.x,
		_player.global_position.y,
		_player.global_position.z,
		_player.velocity.x,
		_player.velocity.y,
		_player.active_lane,
		str(_player.current_state),
		"ON" if touch_root.visible else "OFF",
	]


func bind_player(player: JashuPlayer) -> void:
	_player = player
	_player.health_changed.connect(_on_health_changed)
	_player.lucidity_changed.connect(_on_lucidity_changed)
	_player.gold_changed.connect(_on_gold_changed)
	_player.shards_changed.connect(_on_shards_changed)
	_player.ammo_changed.connect(_on_ammo_changed)
	_player.context_prompt_changed.connect(_on_context_prompt_changed)
	_player.emit_all_hud_signals()


func _setup_touch_controls() -> void:
	joystick.joystick_mode = VirtualJoystick.JOYSTICK_FIXED
	joystick.joystick_size = 132.0
	joystick.tip_size = 56.0
	joystick.action_left = &"move_left"
	joystick.action_right = &"move_right"
	joystick.action_up = &"move_up"
	joystick.action_down = &"move_down"

	btn_jump.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_jump()
	)
	btn_jump.action_released.connect(func() -> void:
		if _player != null:
			_player.release_jump()
	)
	btn_sword.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_slash()
	)
	btn_dodge.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_dodge()
	)
	btn_shoot.enable_aim_drag = true
	btn_shoot.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_shoot()
	)
	btn_shoot.aim_dragged.connect(func(dir: Vector2, active: bool) -> void:
		if _player != null:
			_player.set_touch_aim_vector(dir, active)
	)
	btn_craft.action_pressed.connect(func() -> void: craft_requested.emit())
	btn_power.long_press_sec = 0.30
	btn_power.action_pressed.connect(func() -> void:
		if _player != null:
			_player.trigger_power_action()
	)
	btn_power.long_pressed.connect(func() -> void:
		GameManager.cycle_power()
	)


func _enforce_mouse_filter_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		_enforce_mouse_filter_ignore(child)


func _restore_interactive_filters() -> void:
	settings_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	map_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	for btn: TouchActionButton in [btn_jump, btn_shoot, btn_sword, btn_dodge, btn_craft, btn_power]:
		btn.mouse_filter = Control.MOUSE_FILTER_STOP


func _apply_safe_area_margins() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var left_px: float = 16.0
	var top_px: float = 12.0
	var right_px: float = 16.0
	var bottom_px: float = 12.0
	if win_size.x > 0 and win_size.y > 0 and safe.size.x > 0 and safe.size.y > 0:
		var sx: float = vp_size.x / float(win_size.x)
		var sy: float = vp_size.y / float(win_size.y)
		left_px = maxf(16.0, float(safe.position.x) * sx)
		top_px = maxf(12.0, float(safe.position.y) * sy)
		right_px = maxf(16.0, float(win_size.x - (safe.position.x + safe.size.x)) * sx)
		bottom_px = maxf(12.0, float(win_size.y - (safe.position.y + safe.size.y)) * sy)
	safe_area_hud.add_theme_constant_override("margin_left", int(roundf(left_px)))
	safe_area_hud.add_theme_constant_override("margin_top", int(roundf(top_px)))
	safe_area_hud.add_theme_constant_override("margin_right", int(roundf(right_px)))
	safe_area_hud.add_theme_constant_override("margin_bottom", int(roundf(bottom_px)))


func _refresh_touch_visibility() -> void:
	touch_root.visible = _touch_detected or GameManager.touch_hud_forced


func _on_health_changed(current: int, max_val: int) -> void:
	hp_bar.max_value = maxi(1, max_val)
	hp_bar.value = current
	portrait_rect.modulate = Color(1.0, 0.55, 0.55, 1.0) if current <= 30 else Color.WHITE


func _on_lucidity_changed(current: int, max_val: int) -> void:
	lucidity_bar.max_value = maxi(1, max_val)
	lucidity_bar.value = current


func _on_gold_changed(amount: int) -> void:
	gold_label.text = "GOLD: %d" % amount


func _on_shards_changed(current: int, total: int) -> void:
	shards_label.text = "SHARDS: %d/%d" % [current, total]


func _on_ammo_changed(mag: int, reserve: int, reloading: bool) -> void:
	ammo_label.text = "RELOADING..." if reloading else "%02d/%02d  [CRAFTED PISTOL]" % [mag, reserve]


func _on_context_prompt_changed(text: String) -> void:
	context_label.text = text
	context_pill.visible = not text.is_empty()


func _on_active_power_changed(power_id: StringName) -> void:
	var short_name: String = str(POWER_LABELS.get(power_id, "POWER"))
	power_badge.text = "POWER: %s" % short_name
	btn_power.label_text = short_name
	btn_power.queue_redraw()


func _on_level_changed(season: int, level: int, title: String, objective: String) -> void:
	var season_label: String = GameManager.get_season_public_title(season).to_upper()
	if level <= 0:
		banner_title.text = "S%d %s | %s" % [season, season_label, title]
	else:
		banner_title.text = "SEASON %d | LEVEL %d: %s" % [season, level, title]
	banner_objective.text = "OBJECTIVE: %s" % objective
	banner_panel.modulate.a = 1.0
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(5.0)
	_banner_tween.tween_property(banner_panel, "modulate:a", 0.35, 0.6)
