class_name HudMain
extends CanvasLayer
## Safe-area, signal-driven HUD for PC, Web, and Android landscape (GDD Section 9.3).

signal pause_requested()
signal settings_requested()
signal map_requested()
signal craft_requested()

const PAUSE_SCENE: PackedScene = preload("res://ui/pause_menu.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CONTROLS_SCENE: PackedScene = preload("res://ui/components/controls_panel.tscn")
const EXPEDITION_MAP_SCENE: PackedScene = preload("res://ui/components/expedition_map_overlay.tscn")
const PORTRAIT_NORMAL_PATH: String = "res://assets/sprites/ui/jashu_portrait_normal.png"
const PORTRAIT_LOW_PATH: String = "res://assets/sprites/ui/jashu_portrait_low.png"
const PORTRAIT_FALLBACK_PATH: String = "res://assets/sprites/ui/jashu_portrait_placeholder.png"
const ICON_GOLD_PATH: String = "res://assets/sprites/ui/icon_gold_coin.png"
const ICON_SHARD_PATH: String = "res://assets/sprites/ui/icon_scarab_shard.png"
const ICON_LUCIDITY_PATH: String = "res://assets/sprites/ui/icon_lucidity.png"
const ICON_MIND_POWER_PATH: String = "res://assets/sprites/ui/icon_mind_power.png"
const ICON_JUMP_PATH: String = "res://assets/sprites/ui/icon_jump.png"
const ICON_SHOOT_PATH: String = "res://assets/sprites/ui/icon_shoot.png"
const ICON_SWORD_PATH: String = "res://assets/sprites/ui/icon_sword.png"
const ICON_DODGE_PATH: String = "res://assets/sprites/ui/icon_dodge.png"
const ICON_CRAFT_PATH: String = "res://assets/sprites/ui/icon_craft.png"
const ICON_PAUSE_PATH: String = "res://assets/sprites/ui/icon_pause.png"
const ICON_SETTINGS_PATH: String = "res://assets/sprites/ui/icon_settings.png"
const ICON_MAP_PATH: String = "res://assets/sprites/ui/icon_map.png"
const LOW_PORTRAIT_THRESHOLD: int = 35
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
var _pause_overlay: PauseMenu = null
var _settings_overlay: SettingsMenu = null
var _controls_overlay: ControlsPanel = null
var _map_overlay: ExpeditionMapOverlay = null
var _tutorial_id: StringName = &""
var _tutorial_pc_text: String = ""
var _tutorial_touch_text: String = ""
var _portrait_normal: Texture2D = null
var _portrait_low: Texture2D = null
var _current_hp: int = 100
var _current_lucidity: int = 100
var _is_low_portrait: bool = false
var _aim_reticle: AimReticle = null

@onready var safe_area_hud: MarginContainer = $SafeAreaHUD
@onready var portrait_rect: TextureRect = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/PortraitFrame/Portrait
@onready var hp_bar: ProgressBar = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/HealthBar
@onready var lucidity_icon: TextureRect = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/LucidityRow/LucidityIcon
@onready var lucidity_bar: ProgressBar = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/LucidityRow/LucidityBar
@onready var gold_icon: TextureRect = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/GoldGroup/GoldIcon
@onready var gold_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/GoldGroup/GoldLabel
@onready var shards_icon: TextureRect = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/ShardsGroup/ShardsIcon
@onready var shards_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/BarsVBox/CountersRow/ShardsGroup/ShardsLabel
@onready var banner_panel: PanelContainer = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner
@onready var banner_title: Label = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner/BannerVBox/BannerTitle
@onready var banner_objective: Label = $SafeAreaHUD/RootVBox/TopRow/TopCenterBanner/BannerVBox/BannerObjective
@onready var ammo_label: Label = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/AmmoLabel
@onready var power_badge: Label = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/PowerBadge
@onready var weight_stamina_bar: ProgressBar = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/WeightStaminaBar
@onready var boss_bar_panel: PanelContainer = $SafeAreaHUD/RootVBox/BossBarPanel
@onready var boss_name_label: Label = $SafeAreaHUD/RootVBox/BossBarPanel/BossVBox/BossNameLabel
@onready var boss_hp_bar: ProgressBar = $SafeAreaHUD/RootVBox/BossBarPanel/BossVBox/BossHpBar
@onready var boss_posture_bar: ProgressBar = $SafeAreaHUD/RootVBox/BossBarPanel/BossVBox/BossPostureBar
@onready var settings_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/SettingsBtn
@onready var pause_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/PauseBtn
@onready var map_btn: Button = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow/MapBtn
@onready var touch_root: Control = $SafeAreaHUD/RootVBox/BottomArea/TouchControls
@onready var dpad_anchor: Control = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/DirectionPadAnchor
@onready var direction_pad: TouchDirectionPad = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/DirectionPadAnchor/DirectionPad
@onready var action_arc: Control = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc
@onready var btn_jump: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnJump
@onready var btn_shoot: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnShoot
@onready var btn_sword: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnSword
@onready var btn_parry: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnParry
@onready var btn_dodge: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnDodge
@onready var btn_craft: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnCraft
@onready var btn_cycle_power: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnCyclePower
@onready var btn_power: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnPower
@onready var context_pill: PanelContainer = $SafeAreaHUD/RootVBox/BottomArea/ContextPill
@onready var context_label: Label = $SafeAreaHUD/RootVBox/BottomArea/ContextPill/ContextLabel
@onready var tutorial_banner: PanelContainer = $SafeAreaHUD/RootVBox/TutorialPromptBanner
@onready var tutorial_label: Label = $SafeAreaHUD/RootVBox/TutorialPromptBanner/TutorialLabel
@onready var debug_label: Label = $SafeAreaHUD/RootVBox/DebugLabel


func _ready() -> void:
	layer = 10
	if ResourceLoader.exists(PORTRAIT_NORMAL_PATH):
		_portrait_normal = load(PORTRAIT_NORMAL_PATH)
	elif ResourceLoader.exists(PORTRAIT_FALLBACK_PATH):
		_portrait_normal = load(PORTRAIT_FALLBACK_PATH)
	if ResourceLoader.exists(PORTRAIT_LOW_PATH):
		_portrait_low = load(PORTRAIT_LOW_PATH)
	else:
		_portrait_low = _portrait_normal
	_refresh_portrait_texture()
	_load_hud_icons()
	_enforce_mouse_filter_ignore(safe_area_hud)
	_restore_interactive_filters()
	_apply_safe_area_margins()
	get_viewport().size_changed.connect(_apply_safe_area_margins)

	settings_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_settings()
		settings_requested.emit()
	)
	pause_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_pause()
		pause_requested.emit()
	)
	map_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		toggle_expedition_map()
		map_requested.emit()
	)

	_setup_touch_controls()
	_touch_detected = OS.has_feature("mobile")
	_refresh_touch_visibility()
	_apply_hud_settings(SaveManager.get_settings())
	SaveManager.settings_changed.connect(_apply_hud_settings)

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
	_aim_reticle = AimReticle.new()
	_aim_reticle.name = "AimReticle"
	add_child(_aim_reticle)
	move_child(_aim_reticle, 0)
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
	elif event.is_action_pressed(&"map"):
		toggle_expedition_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"pause"):
		if _map_overlay != null and is_instance_valid(_map_overlay):
			_map_overlay.close()
		else:
			open_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_F1:
			toggle_controls_overlay()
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
	_player.reticle_updated.connect(_on_reticle_updated)
	_player.weight_shift_changed.connect(_on_weight_shift_changed)
	_player.emit_all_hud_signals()


func _on_weight_shift_changed(active: bool, stamina: float, max_stamina: float) -> void:
	weight_stamina_bar.max_value = maxf(1.0, max_stamina)
	weight_stamina_bar.value = clampf(stamina, 0.0, max_stamina)
	weight_stamina_bar.visible = active


func show_boss_bar(boss_name: String, hp_ratio: float, posture_ratio: float, staggered: bool = false) -> void:
	boss_name_label.text = boss_name + ("  [STAGGERED!]" if staggered else "")
	boss_hp_bar.max_value = 100.0
	boss_hp_bar.value = clampf(hp_ratio * 100.0, 0.0, 100.0)
	boss_posture_bar.max_value = 100.0
	boss_posture_bar.value = clampf(posture_ratio * 100.0, 0.0, 100.0)
	boss_bar_panel.visible = true


func hide_boss_bar() -> void:
	boss_bar_panel.visible = false


func _on_reticle_updated(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool) -> void:
	if _aim_reticle != null:
		_aim_reticle.update_reticle(screen_pos, is_visible, locked, is_bg, is_red)


func _setup_touch_controls() -> void:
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
	btn_parry.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_parry()
	)
	btn_dodge.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_dodge()
	)
	btn_shoot.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_shoot()
	)
	btn_craft.action_pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		craft_requested.emit()
	)
	btn_cycle_power.action_pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.cycle_power()
	)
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
	direction_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	for btn: TouchActionButton in [btn_jump, btn_shoot, btn_sword, btn_parry, btn_dodge, btn_craft, btn_cycle_power, btn_power]:
		btn.mouse_filter = Control.MOUSE_FILTER_STOP


func _apply_safe_area_margins() -> void:
	SafeAreaHelper.apply_margins(safe_area_hud, get_viewport(), 16.0, 12.0, 16.0, 12.0)


func _apply_hud_settings(settings: Dictionary) -> void:
	var op: float = clampf(float(settings.get("touch_opacity", 0.78)), 0.30, 1.0)
	var sc: float = clampf(float(settings.get("touch_scale", 1.0)), 0.75, 1.35)
	touch_root.modulate.a = op
	dpad_anchor.offset_transform_enabled = true
	dpad_anchor.offset_transform_pivot_ratio = Vector2(0.0, 1.0)
	dpad_anchor.offset_transform_scale = Vector2(sc, sc)
	action_arc.offset_transform_enabled = true
	action_arc.offset_transform_pivot_ratio = Vector2(1.0, 1.0)
	action_arc.offset_transform_scale = Vector2(sc, sc)


func open_pause() -> void:
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		return
	_pause_overlay = PAUSE_SCENE.instantiate() as PauseMenu
	add_child(_pause_overlay)
	_pause_overlay.resumed.connect(func() -> void: _pause_overlay = null)


func open_settings() -> void:
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void: _settings_overlay = null)


func toggle_controls_overlay() -> void:
	if _controls_overlay != null and is_instance_valid(_controls_overlay):
		_controls_overlay.queue_free()
		_controls_overlay = null
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	_controls_overlay = CONTROLS_SCENE.instantiate() as ControlsPanel
	add_child(_controls_overlay)
	_controls_overlay.closed.connect(func() -> void: _controls_overlay = null)


func toggle_expedition_map() -> ExpeditionMapOverlay:
	if _map_overlay != null and is_instance_valid(_map_overlay):
		_map_overlay.close()
		_map_overlay = null
		return null
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		return null
	AudioManager.play_sfx(&"ui_click", 0.04)
	_map_overlay = EXPEDITION_MAP_SCENE.instantiate() as ExpeditionMapOverlay
	add_child(_map_overlay)
	_map_overlay.closed.connect(func() -> void: _map_overlay = null)
	return _map_overlay


func set_tutorial_prompt(prompt_id: StringName, pc_text: String, touch_text: String) -> void:
	_tutorial_id = prompt_id
	_tutorial_pc_text = pc_text
	_tutorial_touch_text = touch_text
	refresh_tutorial_text()


func clear_tutorial_prompt(prompt_id: StringName = &"") -> void:
	if prompt_id != &"" and _tutorial_id != prompt_id:
		return
	_tutorial_id = &""
	_tutorial_pc_text = ""
	_tutorial_touch_text = ""
	tutorial_banner.visible = false
	tutorial_label.text = ""


func get_active_tutorial_id() -> StringName:
	return _tutorial_id


func is_touch_hud_active() -> bool:
	return _touch_detected or GameManager.touch_hud_forced


func refresh_tutorial_text() -> void:
	if _tutorial_id == &"":
		tutorial_banner.visible = false
		return
	tutorial_label.text = _tutorial_touch_text if is_touch_hud_active() else _tutorial_pc_text
	tutorial_banner.visible = not tutorial_label.text.is_empty()


func set_sniper_beacon(screen_pos: Vector2, active: bool) -> void:
	if _aim_reticle != null:
		_aim_reticle.set_sniper_beacon(screen_pos, active)


func _refresh_touch_visibility() -> void:
	touch_root.visible = _touch_detected or GameManager.touch_hud_forced
	refresh_tutorial_text()


func _on_health_changed(current: int, max_val: int) -> void:
	_current_hp = current
	hp_bar.max_value = maxi(1, max_val)
	hp_bar.value = current
	_refresh_portrait_texture()


func _on_lucidity_changed(current: int, max_val: int) -> void:
	_current_lucidity = current
	lucidity_bar.max_value = maxi(1, max_val)
	lucidity_bar.value = current
	_refresh_portrait_texture()


func _load_hud_icons() -> void:
	if ResourceLoader.exists(ICON_LUCIDITY_PATH):
		lucidity_icon.texture = load(ICON_LUCIDITY_PATH)
	if ResourceLoader.exists(ICON_GOLD_PATH):
		gold_icon.texture = load(ICON_GOLD_PATH)
	if ResourceLoader.exists(ICON_SHARD_PATH):
		shards_icon.texture = load(ICON_SHARD_PATH)
	if ResourceLoader.exists(ICON_SETTINGS_PATH):
		settings_btn.icon = load(ICON_SETTINGS_PATH)
		settings_btn.text = ""
	else:
		settings_btn.text = "OPT"
	if ResourceLoader.exists(ICON_PAUSE_PATH):
		pause_btn.icon = load(ICON_PAUSE_PATH)
		pause_btn.text = ""
	else:
		pause_btn.text = "||"
	if ResourceLoader.exists(ICON_MAP_PATH):
		map_btn.icon = load(ICON_MAP_PATH)
		map_btn.text = ""
	else:
		map_btn.text = "MAP"

	var touch_icon_map: Array = [
		[btn_jump, ICON_JUMP_PATH, 0.58],
		[btn_shoot, ICON_SHOOT_PATH, 0.62],
		[btn_sword, ICON_SWORD_PATH, 0.62],
		[btn_dodge, ICON_DODGE_PATH, 0.60],
		[btn_craft, ICON_CRAFT_PATH, 0.58],
		[btn_power, ICON_MIND_POWER_PATH, 0.90],
	]
	for entry: Array in touch_icon_map:
		var btn: TouchActionButton = entry[0]
		var path: String = str(entry[1])
		btn.icon_scale = float(entry[2])
		if ResourceLoader.exists(path):
			btn.icon_texture = load(path)
			btn.icon_modulate = Color.WHITE
		btn.queue_redraw()


func _refresh_portrait_texture() -> void:
	var low_state: bool = (_current_hp <= LOW_PORTRAIT_THRESHOLD or _current_lucidity <= LOW_PORTRAIT_THRESHOLD)
	_is_low_portrait = low_state
	portrait_rect.texture = _portrait_low if low_state else _portrait_normal
	portrait_rect.modulate = Color(1.0, 0.72, 0.72, 1.0) if (_current_hp <= LOW_PORTRAIT_THRESHOLD and _portrait_low == _portrait_normal) else Color.WHITE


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
