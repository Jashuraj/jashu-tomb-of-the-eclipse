class_name HudMain
extends CanvasLayer
## Safe-area, signal-driven AAA HUD for PC, Web, and Android landscape.
## Features delayed pale-gold HP drain trails, boss phase notches, low-vitals
## screen-edge vignette (gl_compatibility safe), and tactile obsidian-gold chrome.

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
const ICON_PARRY_PATH: String = "res://assets/sprites/ui/icon_parry.png"
const ICON_DODGE_PATH: String = "res://assets/sprites/ui/icon_dodge.png"
const ICON_CRAFT_PATH: String = "res://assets/sprites/ui/icon_craft.png"
const ICON_PAUSE_PATH: String = "res://assets/sprites/ui/icon_pause.png"
const ICON_SETTINGS_PATH: String = "res://assets/sprites/ui/icon_settings.png"
const ICON_MAP_PATH: String = "res://assets/sprites/ui/icon_map.png"
const EGYPT_DIR: String = "res://assets/sprites/ui/egyptian_hud/"
const TEX_HUD_TOPLEFT: String = EGYPT_DIR + "hud_topleft_frame.png"
const TEX_HUD_TOPLEFT_V2: String = EGYPT_DIR + "hud_topleft_v2.png"
const TEX_HUD_HP_MASK: String = EGYPT_DIR + "hud_hp_trough_mask.png"
const TEX_HUD_LUC_MASK: String = EGYPT_DIR + "hud_luc_trough_mask.png"
const TEX_HUD_LIVES_BAR: String = EGYPT_DIR + "hud_lives_bar.png"
const TEX_HUD_LIFE_FULL: String = EGYPT_DIR + "hud_life_ankh_full.png"
const TEX_HUD_LIFE_EMPTY: String = EGYPT_DIR + "hud_life_ankh_empty.png"
const TEX_HUD_OBJECTIVE_BANNER: String = EGYPT_DIR + "hud_objective_banner.png"
const TEX_HUD_BOSS_FRAME: String = EGYPT_DIR + "hud_boss_bar_frame.png"
const TEX_HUD_CREST: String = EGYPT_DIR + "hud_topcenter_crest.png"
const TEX_HUD_AMMO: String = EGYPT_DIR + "hud_ammo_frame.png"
const TEX_HUD_AMMO_V2: String = EGYPT_DIR + "hud_ammo_frame_v2.png"
const TEX_HUD_POWER: String = EGYPT_DIR + "hud_power_frame.png"
const TEX_HUD_POWER_V2: String = EGYPT_DIR + "hud_power_frame_v2.png"
const TEX_HUD_CONTEXT_PILL: String = EGYPT_DIR + "hud_context_pill_frame.png"
const TEX_HUD_BTN_SETTINGS: String = EGYPT_DIR + "hud_btn_settings.png"
const TEX_HUD_BTN_PAUSE: String = EGYPT_DIR + "hud_btn_pause.png"
const TEX_HUD_BTN_MAP: String = EGYPT_DIR + "hud_btn_map.png"
const TEX_HUD_ICON_GOLD: String = EGYPT_DIR + "hud_icon_gold.png"
const TEX_HUD_ICON_SHARD: String = EGYPT_DIR + "hud_icon_shard.png"
const TEX_HUD_ICON_LUCIDITY: String = EGYPT_DIR + "hud_icon_lucidity.png"
const NOIR_DIR: String = "res://assets/sprites/ui/noir_hud/"
const TEX_NOIR_TOPLEFT: String = NOIR_DIR + "noir_topleft_frame.png"
const TEX_NOIR_TACTICAL: String = NOIR_DIR + "noir_tactical_plaque.png"
const TEX_NOIR_BANNER: String = NOIR_DIR + "noir_banner_frame.png"
const TEX_NOIR_ICON_HP: String = NOIR_DIR + "noir_icon_hp.png"
const TEX_NOIR_ICON_LUCIDITY: String = NOIR_DIR + "noir_icon_lucidity.png"
const TEX_NOIR_ICON_GOLD: String = NOIR_DIR + "noir_icon_gold.png"
const TEX_NOIR_ICON_SHARD: String = NOIR_DIR + "noir_icon_shard.png"
const TEX_NOIR_HP_LIQUID: String = NOIR_DIR + "noir_hp_liquid.png"
const TEX_NOIR_LUC_FOG: String = NOIR_DIR + "noir_lucidity_fog.png"
const POWER_ICON_PATHS: Dictionary = {
	&"stone_recall": NOIR_DIR + "power_icon_recall.png",
	&"weight_shift": NOIR_DIR + "power_icon_weight.png",
}
const SHADER_LIQUID_BAR: String = "res://shaders/liquid_bar.gdshader"
const SHADER_FOG_BAR: String = "res://shaders/magic_fog_bar.gdshader"
const LOW_PORTRAIT_THRESHOLD: int = 35
const TRAIL_HOLD_SEC: float = 0.30
const TRAIL_DRAIN_RATE: float = 2.4

const POWER_LABELS: Dictionary = {
	&"stone_recall": "RECALL",
	&"weight_shift": "WEIGHT",
}
const POWER_COLORS: Dictionary = {
	&"stone_recall": Color(0.23, 0.91, 1.0, 1.0),
	&"weight_shift": Color(0.95, 0.80, 0.32, 1.0),
}


class _BarTrailOverlay extends Control:
	var fill_ratio: float = 1.0
	var trail_ratio: float = 1.0
	var phase_notches: PackedFloat32Array = PackedFloat32Array()
	var trail_color: Color = Color(0.96, 0.82, 0.46, 0.92)
	var bevel_px: float = 0.0

	func _draw() -> void:
		if size.x <= 2.0 or size.y <= 2.0:
			return
		var inner_x: float = 0.0 if bevel_px > 0.0 else 1.0
		var inner_y: float = 0.0 if bevel_px > 0.0 else 1.0
		var inner_w: float = maxf(0.0, size.x if bevel_px > 0.0 else (size.x - 2.0))
		var inner_h: float = maxf(0.0, size.y if bevel_px > 0.0 else (size.y - 2.0))
		var top_cap: float = inner_x + inner_w
		var bot_cap: float = maxf(inner_x, top_cap - bevel_px)
		if trail_ratio > fill_ratio + 0.002:
			var x0: float = inner_x + inner_w * clampf(fill_ratio, 0.0, 1.0)
			var x1: float = inner_x + inner_w * clampf(trail_ratio, 0.0, 1.0)
			if x1 > x0:
				var pts := PackedVector2Array([
					Vector2(minf(x0, top_cap), inner_y),
					Vector2(minf(x1, top_cap), inner_y),
					Vector2(minf(x1, bot_cap), inner_y + inner_h),
					Vector2(minf(x0, bot_cap), inner_y + inner_h),
				])
				draw_colored_polygon(pts, trail_color)
		# Crisp subtle top highlight sheen along filled bar.
		var fill_w: float = inner_w * clampf(fill_ratio, 0.0, 1.0)
		if fill_w > 2.0 and bevel_px <= 0.0:
			draw_rect(Rect2(inner_x, inner_y, fill_w, 2.0), Color(1.0, 0.96, 0.88, 0.24))
		# Optional boss phase threshold notches.
		for notch: float in phase_notches:
			var nx: float = inner_x + inner_w * clampf(notch, 0.05, 0.95)
			draw_line(Vector2(nx, 0.0), Vector2(nx, size.y), Color(0.03, 0.04, 0.06, 0.90), 3.0)
			draw_line(Vector2(nx, 1.0), Vector2(nx, size.y - 1.0), Color(0.95, 0.82, 0.48, 0.92), 1.4)


var _player: JashuPlayer = null
var _touch_detected: bool = false
var _banner_tween: Tween = null
var _boss_tween: Tween = null
var _debug_visible: bool = false
var _pause_overlay: PauseMenu = null
var _modal_ui_blocked: bool = false
var _settings_overlay: SettingsMenu = null
var _controls_overlay: ControlsPanel = null
var _map_overlay: ExpeditionMapOverlay = null
var _tutorial_id: StringName = &""
var _tutorial_pc_text: String = ""
var _tutorial_touch_text: String = ""
var _portrait_normal: Texture2D = null
var _portrait_low: Texture2D = null
var _current_hp: int = 100
var _max_hp: int = 100
var _current_lucidity: int = 100
var _max_lucidity: int = 100
var _is_low_portrait: bool = false
var _aim_reticle: AimReticle = null

# AAA combat feedback states
var _vignette_rect: TextureRect = null
var _hp_trail_overlay: _BarTrailOverlay = null
var _luc_trail_overlay: _BarTrailOverlay = null
var _boss_trail_overlay: _BarTrailOverlay = null
var _power_icon_rect: TextureRect = null
var _hp_ratio: float = 1.0
var _hp_trail_ratio: float = 1.0
var _hp_trail_hold: float = 0.0
var _boss_hp_ratio: float = 1.0
var _boss_trail_ratio: float = 1.0
var _boss_trail_hold: float = 0.0
var _boss_staggered: bool = false
var _damage_flash: float = 0.0
var _parry_flash: float = 0.0
var _fx_time: float = 0.0
var use_coins_label: bool = false
var _last_gold_amount: int = 0
var _portrait_style_gold: StyleBoxFlat = null
var _portrait_style_low_hp: StyleBoxFlat = null
var _portrait_style_low_luc: StyleBoxFlat = null
var _hud_style: String = "egyptian"
var _hp_fill_flat: StyleBox = null
var _luc_fill_flat: StyleBox = null
var _boss_fill_flat: StyleBox = null
var _hp_fill_noir: StyleBox = null
var _luc_fill_noir: StyleBox = null
var _hp_liquid_rect: TextureRect = null
var _luc_fog_rect: TextureRect = null
var _boss_liquid_rect: TextureRect = null
var _hp_liquid_mat: ShaderMaterial = null
var _luc_fog_mat: ShaderMaterial = null
var _boss_liquid_mat: ShaderMaterial = null
var _banner_noir_sb: StyleBox = null
var _boss_noir_sb: StyleBox = null
var _banner_egypt_sb: StyleBox = null
var _boss_egypt_sb: StyleBox = null
var _banner_minimal_sb: StyleBox = null
var _last_mag: int = 12
var _last_reserve: int = 36
var _last_reloading: bool = false
var _tex_hp_mask_cache: Texture2D = null
var _tex_luc_mask_cache: Texture2D = null
var _gun_parry_bound_player: JashuPlayer = null
var _crest_emblem: TextureRect = null
var _boss_crest_emblem: TextureRect = null
var _top_align_spacer: Control = null
var _lives_badge: PanelContainer = null
var _lives_label: Label = null
var _lives_pips: Array[ColorRect] = []
var _lives_ankh_rects: Array[TextureRect] = []
var _tex_life_full: Texture2D = null
var _tex_life_empty: Texture2D = null

@onready var safe_area_hud: MarginContainer = $SafeAreaHUD
@onready var top_left_panel: PanelContainer = $SafeAreaHUD/RootVBox/TopRow/TopLeft
@onready var top_left_hbox: HBoxContainer = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox
@onready var top_right_panel: PanelContainer = $SafeAreaHUD/RootVBox/TopRow/TopRight
@onready var portrait_frame: PanelContainer = $SafeAreaHUD/RootVBox/TopRow/TopLeft/HBox/PortraitFrame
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
@onready var btn_row: HBoxContainer = $SafeAreaHUD/RootVBox/TopRow/TopRight/RightVBox/BtnRow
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
@onready var btn_reload: TouchActionButton = $SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc/BtnReload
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
	add_to_group("game_hud")
	EclipseAAATheme.apply_to(safe_area_hud)
	_setup_aaa_chrome()
	_setup_combat_vignette()
	_setup_bar_trails()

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
	call_deferred("_capture_touch_defaults")
	_touch_detected = _detect_touch_platform()
	_apply_hud_settings(SaveManager.get_settings())
	_refresh_touch_visibility()
	SaveManager.settings_changed.connect(_apply_hud_settings)

	GameManager.level_changed.connect(_on_level_changed)
	GameManager.active_power_changed.connect(_on_active_power_changed)
	GameManager.touch_hud_override_changed.connect(_on_touch_override_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	_setup_lives_badge()
	_on_lives_changed(GameManager.lives, GameManager.MAX_LIVES)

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
	if _vignette_rect != null:
		move_child(_vignette_rect, 0)
	debug_label.visible = false
	DialogueManager.dialogue_started.connect(_on_dialogue_visibility_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_visibility_ended)
	_sync_context_pill_offset()
	set_process(false)


func _exit_tree() -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
		_banner_tween = null
	if _boss_tween != null and _boss_tween.is_valid():
		_boss_tween.kill()
		_boss_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_area_margins):
		vp.size_changed.disconnect(_apply_safe_area_margins)
	if SaveManager.settings_changed.is_connected(_apply_hud_settings):
		SaveManager.settings_changed.disconnect(_apply_hud_settings)
	if GameManager.level_changed.is_connected(_on_level_changed):
		GameManager.level_changed.disconnect(_on_level_changed)
	if GameManager.lives_changed.is_connected(_on_lives_changed):
		GameManager.lives_changed.disconnect(_on_lives_changed)
	if GameManager.active_power_changed.is_connected(_on_active_power_changed):
		GameManager.active_power_changed.disconnect(_on_active_power_changed)
	if GameManager.touch_hud_override_changed.is_connected(_on_touch_override_changed):
		GameManager.touch_hud_override_changed.disconnect(_on_touch_override_changed)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_visibility_changed):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_visibility_changed)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_visibility_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_visibility_ended)


func _setup_aaa_chrome() -> void:
	EclipseAAATheme.style_header(banner_title, 15, EclipseAAATheme.GOLD_BRIGHT, true)
	banner_objective.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	banner_objective.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	EclipseAAATheme.style_header(boss_name_label, 16, EclipseAAATheme.GOLD_BRIGHT, true)
	EclipseAAATheme.style_header(ammo_label, 16, EclipseAAATheme.IVORY)
	EclipseAAATheme.style_header(gold_label, 13, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(shards_label, 13, EclipseAAATheme.CYAN)
	power_badge.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	power_badge.add_theme_font_size_override("font_size", 12)
	tutorial_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	boss_bar_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_boss_bar_frame_style(false))
	_float_boss_bar_top_center()

	_portrait_style_gold = _make_portrait_ring(Color(0.88, 0.72, 0.36, 0.90))
	_portrait_style_low_hp = _make_portrait_ring(EclipseAAATheme.CRIMSON_BRIGHT)
	_portrait_style_low_luc = _make_portrait_ring(EclipseAAATheme.CYAN)

	# Build optional crest emblems once and toggle visibility via _apply_hud_style().
	if ResourceLoader.exists(TEX_HUD_CREST):
		var crest_tex: Texture2D = load(TEX_HUD_CREST) as Texture2D
		if crest_tex != null:
			var bv: VBoxContainer = banner_title.get_parent() as VBoxContainer
			if bv != null and not bv.has_node("CrestEmblem"):
				_crest_emblem = TextureRect.new()
				_crest_emblem.name = "CrestEmblem"
				_crest_emblem.texture = crest_tex
				_crest_emblem.custom_minimum_size = Vector2(184.0, 42.0)
				_crest_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				_crest_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				_crest_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bv.add_child(_crest_emblem)
				bv.move_child(_crest_emblem, 0)
			var bsv: VBoxContainer = boss_name_label.get_parent() as VBoxContainer
			if bsv != null and not bsv.has_node("BossCrestEmblem"):
				_boss_crest_emblem = TextureRect.new()
				_boss_crest_emblem.name = "BossCrestEmblem"
				_boss_crest_emblem.texture = crest_tex
				_boss_crest_emblem.custom_minimum_size = Vector2(210.0, 48.0)
				_boss_crest_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				_boss_crest_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				_boss_crest_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bsv.add_child(_boss_crest_emblem)
				bsv.move_child(_boss_crest_emblem, 0)

	var bars_v: VBoxContainer = hp_bar.get_parent() as VBoxContainer
	if bars_v != null and not bars_v.has_node("TopAlignSpacer"):
		_top_align_spacer = Control.new()
		_top_align_spacer.name = "TopAlignSpacer"
		_top_align_spacer.custom_minimum_size = Vector2(0.0, 0.0)
		_top_align_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bars_v.add_child(_top_align_spacer)
		bars_v.move_child(_top_align_spacer, 0)

	_hp_fill_flat = hp_bar.get_theme_stylebox("fill")
	_luc_fill_flat = lucidity_bar.get_theme_stylebox("fill")
	_boss_fill_flat = boss_hp_bar.get_theme_stylebox("fill")
	_banner_minimal_sb = banner_panel.get_theme_stylebox("panel")
	_hp_fill_noir = _make_gradient_bar_style(Color(0.42, 0.06, 0.08, 1.0), Color(0.76, 0.12, 0.15, 1.0), Color(0.90, 0.24, 0.22, 1.0))
	_luc_fill_noir = _make_gradient_bar_style(Color(0.05, 0.30, 0.40, 1.0), Color(0.14, 0.64, 0.78, 1.0), Color(0.46, 0.90, 0.98, 1.0))
	_setup_noir_bar_fx()
	_setup_power_icon_slot()
	if ResourceLoader.exists(TEX_HUD_OBJECTIVE_BANNER):
		var eb_sb := StyleBoxTexture.new()
		eb_sb.texture = load(TEX_HUD_OBJECTIVE_BANNER) as Texture2D
		eb_sb.content_margin_left = 54.0
		eb_sb.content_margin_right = 54.0
		eb_sb.content_margin_top = 20.0
		eb_sb.content_margin_bottom = 20.0
		_banner_egypt_sb = eb_sb
	if ResourceLoader.exists(TEX_HUD_BOSS_FRAME):
		var ebf_sb := StyleBoxTexture.new()
		ebf_sb.texture = load(TEX_HUD_BOSS_FRAME) as Texture2D
		ebf_sb.content_margin_left = 44.0
		ebf_sb.content_margin_right = 44.0
		ebf_sb.content_margin_top = 34.0
		ebf_sb.content_margin_bottom = 18.0
		_boss_egypt_sb = ebf_sb
	if ResourceLoader.exists(TEX_HUD_LIFE_FULL):
		_tex_life_full = load(TEX_HUD_LIFE_FULL) as Texture2D
	if ResourceLoader.exists(TEX_HUD_LIFE_EMPTY):
		_tex_life_empty = load(TEX_HUD_LIFE_EMPTY) as Texture2D
	if ResourceLoader.exists(TEX_HUD_CONTEXT_PILL):
		var cp_sb := StyleBoxTexture.new()
		cp_sb.texture = load(TEX_HUD_CONTEXT_PILL) as Texture2D
		cp_sb.content_margin_left = 36.0
		cp_sb.content_margin_right = 36.0
		cp_sb.content_margin_top = 10.0
		cp_sb.content_margin_bottom = 10.0
		if context_pill != null:
			context_pill.add_theme_stylebox_override("panel", cp_sb)
		if tutorial_banner != null:
			tutorial_banner.add_theme_stylebox_override("panel", cp_sb)
	else:
		if context_pill != null:
			EgyptianTempleUI.style_banner_pill(context_pill, EgyptianTempleUI.GOLD_BORDER, 20.0, 8.0)
		if tutorial_banner != null:
			EgyptianTempleUI.style_banner_pill(tutorial_banner, EgyptianTempleUI.GOLD_BRIGHT, 18.0, 8.0)
	if ResourceLoader.exists(TEX_NOIR_BANNER):
		var nb_tex: Texture2D = load(TEX_NOIR_BANNER) as Texture2D
		var bn_sb := StyleBoxTexture.new()
		bn_sb.texture = nb_tex
		bn_sb.content_margin_left = 26.0
		bn_sb.content_margin_right = 26.0
		bn_sb.content_margin_top = 15.0
		bn_sb.content_margin_bottom = 11.0
		_banner_noir_sb = bn_sb
		var bs_sb := StyleBoxTexture.new()
		bs_sb.texture = nb_tex
		bs_sb.content_margin_left = 28.0
		bs_sb.content_margin_right = 28.0
		bs_sb.content_margin_top = 20.0
		bs_sb.content_margin_bottom = 14.0
		_boss_noir_sb = bs_sb
	var clip_sh_path: String = "res://shaders/circle_clip.gdshader"
	if ResourceLoader.exists(clip_sh_path):
		var cmat := ShaderMaterial.new()
		cmat.shader = load(clip_sh_path) as Shader
		portrait_rect.material = cmat
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED

	_apply_hud_style(str(SaveManager.get_settings().get("hud_style", "egyptian")))


func _setup_noir_bar_fx() -> void:
	if ResourceLoader.exists(SHADER_LIQUID_BAR) and ResourceLoader.exists(TEX_NOIR_HP_LIQUID):
		var liq_tex: Texture2D = load(TEX_NOIR_HP_LIQUID) as Texture2D
		var liq_sh: Shader = load(SHADER_LIQUID_BAR) as Shader
		_hp_liquid_mat = ShaderMaterial.new()
		_hp_liquid_mat.shader = liq_sh
		_hp_liquid_mat.set_shader_parameter("liquid_tex", liq_tex)
		_hp_liquid_mat.set_shader_parameter("flow_speed", 0.24)
		_hp_liquid_mat.set_shader_parameter("tile_x", 1.8)
		_hp_liquid_mat.set_shader_parameter("is_boss", 0.0)
		_hp_liquid_mat.set_shader_parameter("fill_ratio", 1.0)
		_hp_liquid_mat.set_shader_parameter("bar_width_px", 276.0)
		_hp_liquid_mat.set_shader_parameter("bevel_px", 0.0)
		_hp_liquid_rect = TextureRect.new()
		_hp_liquid_rect.name = "HpLiquidStream"
		_hp_liquid_rect.texture = liq_tex
		_hp_liquid_rect.material = _hp_liquid_mat
		_hp_liquid_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_hp_liquid_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_hp_liquid_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_hp_liquid_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hp_liquid_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hp_bar.add_child(_hp_liquid_rect)
		hp_bar.move_child(_hp_liquid_rect, 0)

		_boss_liquid_mat = ShaderMaterial.new()
		_boss_liquid_mat.shader = liq_sh
		_boss_liquid_mat.set_shader_parameter("liquid_tex", liq_tex)
		_boss_liquid_mat.set_shader_parameter("flow_speed", 0.34)
		_boss_liquid_mat.set_shader_parameter("tile_x", 2.6)
		_boss_liquid_mat.set_shader_parameter("is_boss", 1.0)
		_boss_liquid_mat.set_shader_parameter("fill_ratio", 1.0)
		_boss_liquid_mat.set_shader_parameter("bar_width_px", 484.0)
		_boss_liquid_mat.set_shader_parameter("bevel_px", 0.0)
		_boss_liquid_rect = TextureRect.new()
		_boss_liquid_rect.name = "BossLiquidStream"
		_boss_liquid_rect.texture = liq_tex
		_boss_liquid_rect.material = _boss_liquid_mat
		_boss_liquid_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_boss_liquid_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_boss_liquid_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_boss_liquid_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boss_liquid_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		boss_hp_bar.add_child(_boss_liquid_rect)
		boss_hp_bar.move_child(_boss_liquid_rect, 0)

	if ResourceLoader.exists(SHADER_FOG_BAR) and ResourceLoader.exists(TEX_NOIR_LUC_FOG):
		var fog_tex: Texture2D = load(TEX_NOIR_LUC_FOG) as Texture2D
		_luc_fog_mat = ShaderMaterial.new()
		_luc_fog_mat.shader = load(SHADER_FOG_BAR) as Shader
		_luc_fog_mat.set_shader_parameter("fog_tex", fog_tex)
		_luc_fog_mat.set_shader_parameter("flow_speed", 0.14)
		_luc_fog_mat.set_shader_parameter("tile_x", 1.65)
		_luc_fog_mat.set_shader_parameter("fill_ratio", 1.0)
		_luc_fog_mat.set_shader_parameter("bar_width_px", 252.0)
		_luc_fog_mat.set_shader_parameter("bevel_px", 0.0)
		_luc_fog_rect = TextureRect.new()
		_luc_fog_rect.name = "LucidityMagicFog"
		_luc_fog_rect.texture = fog_tex
		_luc_fog_rect.material = _luc_fog_mat
		_luc_fog_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_luc_fog_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_luc_fog_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_luc_fog_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_luc_fog_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lucidity_bar.add_child(_luc_fog_rect)
		lucidity_bar.move_child(_luc_fog_rect, 0)


func _setup_power_icon_slot() -> void:
	if ammo_label == null or ammo_label.has_node("PowerIconSlot"):
		return
	_power_icon_rect = TextureRect.new()
	_power_icon_rect.name = "PowerIconSlot"
	_power_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_power_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_power_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_power_icon_rect.position = Vector2(2.0, -2.0)
	_power_icon_rect.size = Vector2(32.0, 32.0)
	ammo_label.add_child(_power_icon_rect)


func _sync_noir_bar_fx() -> void:
	var active: bool = (_hud_style == "noir" or _hud_style == "egyptian")
	var luc_ratio: float = clampf(float(_current_lucidity) / float(maxi(1, _max_lucidity)), 0.0, 1.0)
	if _hp_liquid_rect != null:
		_hp_liquid_rect.visible = active and (_hp_ratio > 0.002)
		var use_eg_hp_mask: bool = (_hud_style == "egyptian") and ResourceLoader.exists(TEX_HUD_HP_MASK)
		_hp_liquid_rect.anchor_left = 0.0
		_hp_liquid_rect.anchor_right = 0.0 if use_eg_hp_mask else 1.0
		_hp_liquid_rect.anchor_top = 0.0
		_hp_liquid_rect.anchor_bottom = 0.0 if use_eg_hp_mask else 1.0
		var hp_w_eff: float = maxf(16.0, hp_bar.size.x if hp_bar.size.x > 16.0 else 276.0)
		if use_eg_hp_mask:
			# Measured exact carved trough inside 440x160 hud_topleft_v2: (130.6, 18.4, 302.0x42.8).
			var hp_local: Vector2 = (hp_bar.global_position - top_left_panel.global_position) if (hp_bar.size.x > 10.0 and top_left_panel.size.x > 10.0) else Vector2(155.0, 22.0)
			_hp_liquid_rect.offset_left = 130.6 - hp_local.x
			_hp_liquid_rect.offset_top = 18.4 - hp_local.y
			_hp_liquid_rect.offset_right = _hp_liquid_rect.offset_left + 302.0
			_hp_liquid_rect.offset_bottom = _hp_liquid_rect.offset_top + 42.8
			hp_w_eff = 302.0
		else:
			_hp_liquid_rect.offset_left = 0.0
			_hp_liquid_rect.offset_top = 0.0
			_hp_liquid_rect.offset_right = 0.0
			_hp_liquid_rect.offset_bottom = 0.0
		if _hp_liquid_mat != null:
			_hp_liquid_mat.set_shader_parameter("fill_ratio", clampf(_hp_ratio, 0.001, 1.0))
			_hp_liquid_mat.set_shader_parameter("bar_width_px", hp_w_eff)
			_hp_liquid_mat.set_shader_parameter("bevel_px", 0.0)
			_hp_liquid_mat.set_shader_parameter("use_mask", 1.0 if use_eg_hp_mask else 0.0)
			if use_eg_hp_mask:
				if _tex_hp_mask_cache == null:
					_tex_hp_mask_cache = load(TEX_HUD_HP_MASK) as Texture2D
				_hp_liquid_mat.set_shader_parameter("mask_tex", _tex_hp_mask_cache)
	if _luc_fog_rect != null:
		_luc_fog_rect.visible = active and (luc_ratio > 0.002)
		var use_eg_luc_mask: bool = (_hud_style == "egyptian") and ResourceLoader.exists(TEX_HUD_LUC_MASK)
		_luc_fog_rect.anchor_left = 0.0
		_luc_fog_rect.anchor_right = 0.0 if use_eg_luc_mask else 1.0
		_luc_fog_rect.anchor_top = 0.0
		_luc_fog_rect.anchor_bottom = 0.0 if use_eg_luc_mask else 1.0
		var luc_w_eff: float = maxf(16.0, lucidity_bar.size.x if lucidity_bar.size.x > 16.0 else 252.0)
		if use_eg_luc_mask:
			# Measured exact carved trough inside 440x160 hud_topleft_v2: (153.5, 79.5, 256.7x26.2).
			var luc_local: Vector2 = (lucidity_bar.global_position - top_left_panel.global_position) if (lucidity_bar.size.x > 10.0 and top_left_panel.size.x > 10.0) else Vector2(155.0, 81.0)
			_luc_fog_rect.offset_left = 153.5 - luc_local.x
			_luc_fog_rect.offset_top = 79.5 - luc_local.y
			_luc_fog_rect.offset_right = _luc_fog_rect.offset_left + 256.7
			_luc_fog_rect.offset_bottom = _luc_fog_rect.offset_top + 26.2
			luc_w_eff = 256.7
		else:
			_luc_fog_rect.offset_left = 0.0
			_luc_fog_rect.offset_top = 0.0
			_luc_fog_rect.offset_right = 0.0
			_luc_fog_rect.offset_bottom = 0.0
		if _luc_fog_mat != null:
			_luc_fog_mat.set_shader_parameter("fill_ratio", maxf(luc_ratio, 0.001))
			_luc_fog_mat.set_shader_parameter("bar_width_px", luc_w_eff)
			_luc_fog_mat.set_shader_parameter("bevel_px", 0.0)
			_luc_fog_mat.set_shader_parameter("use_mask", 1.0 if use_eg_luc_mask else 0.0)
			if use_eg_luc_mask:
				if _tex_luc_mask_cache == null:
					_tex_luc_mask_cache = load(TEX_HUD_LUC_MASK) as Texture2D
				_luc_fog_mat.set_shader_parameter("mask_tex", _tex_luc_mask_cache)
	if _hp_trail_overlay != null:
		_hp_trail_overlay.visible = not (_hud_style == "egyptian" and ResourceLoader.exists(TEX_HUD_HP_MASK))
	if _boss_liquid_rect != null:
		_boss_liquid_rect.visible = active and (_boss_hp_ratio > 0.002)
		_boss_liquid_rect.anchor_right = 1.0
		_boss_liquid_rect.offset_left = 0.0
		_boss_liquid_rect.offset_right = 0.0
		if _boss_liquid_mat != null:
			_boss_liquid_mat.set_shader_parameter("fill_ratio", clampf(_boss_hp_ratio, 0.001, 1.0))
			_boss_liquid_mat.set_shader_parameter("bar_width_px", maxf(16.0, boss_hp_bar.size.x if boss_hp_bar.size.x > 16.0 else 484.0))
			_boss_liquid_mat.set_shader_parameter("bevel_px", 0.0)


func _make_gradient_bar_style(c0: Color, c1: Color, c2: Color) -> StyleBoxTexture:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.68, 1.0])
	grad.colors = PackedColorArray([c0, c1, c2])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 128
	gtex.height = 16
	gtex.fill = GradientTexture2D.FILL_LINEAR
	gtex.fill_from = Vector2(0.0, 0.0)
	gtex.fill_to = Vector2(1.0, 0.0)
	var sb := StyleBoxTexture.new()
	sb.texture = gtex
	return sb


func _apply_hud_style(style_id: String) -> void:
	if style_id == "egyptian":
		_hud_style = "egyptian"
	elif style_id == "minimal":
		_hud_style = "minimal"
	else:
		_hud_style = "noir"
	var use_egypt: bool = (_hud_style == "egyptian") and (ResourceLoader.exists(TEX_HUD_TOPLEFT_V2) or ResourceLoader.exists(TEX_HUD_TOPLEFT))
	var use_noir: bool = (_hud_style == "noir") and ResourceLoader.exists(TEX_NOIR_TOPLEFT)
	var bars_v: VBoxContainer = hp_bar.get_parent() as VBoxContainer
	var luc_row: HBoxContainer = lucidity_bar.get_parent() as HBoxContainer
	var counters_row: HBoxContainer = gold_label.get_parent().get_parent() as HBoxContainer

	if _crest_emblem != null:
		_crest_emblem.visible = use_egypt and _banner_egypt_sb == null
	if _boss_crest_emblem != null:
		_boss_crest_emblem.visible = use_egypt and _boss_egypt_sb == null
	if _top_align_spacer != null:
		_top_align_spacer.visible = use_egypt or use_noir
		_top_align_spacer.custom_minimum_size = Vector2(0.0, 6.0 if use_noir else 0.0)

	if use_noir:
		# AAA Noir Relic HUD — antique engraved bronze bezel & living blood/fog bars.
		var n_sb := StyleBoxTexture.new()
		n_sb.texture = load(TEX_NOIR_TOPLEFT) as Texture2D
		n_sb.content_margin_left = 21.0
		n_sb.content_margin_top = 13.0
		n_sb.content_margin_right = 34.0
		n_sb.content_margin_bottom = 15.0
		top_left_panel.custom_minimum_size = Vector2(440.0, 124.0)
		top_left_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		top_left_panel.add_theme_stylebox_override("panel", n_sb)
		top_left_hbox.add_theme_constant_override("separation", 23)
		portrait_frame.custom_minimum_size = Vector2(96.0, 96.0)
		portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		portrait_frame.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED
		for st: StyleBoxFlat in [_portrait_style_gold, _portrait_style_low_hp, _portrait_style_low_luc]:
			st.set_corner_radius_all(48)
			st.set_border_width_all(0)
			st.bg_color = Color(0.02, 0.02, 0.03, 0.0)
		_portrait_style_gold.border_color = Color(0.784, 0.643, 0.365, 0.0)
		hp_bar.custom_minimum_size = Vector2(269.0, 15.0)
		lucidity_bar.custom_minimum_size = Vector2(217.0, 11.0)
		if _hp_trail_overlay != null:
			_hp_trail_overlay.bevel_px = 8.0
			_hp_trail_overlay.queue_redraw()
		lucidity_icon.custom_minimum_size = Vector2(0.0, 11.0)
		lucidity_icon.modulate.a = 0.0
		if luc_row != null:
			luc_row.add_theme_constant_override("separation", 0)
		gold_icon.custom_minimum_size = Vector2(14.0, 14.0)
		shards_icon.custom_minimum_size = Vector2(14.0, 14.0)
		gold_label.add_theme_font_size_override("font_size", 11)
		shards_label.add_theme_font_size_override("font_size", 11)
		if counters_row != null:
			counters_row.custom_minimum_size.y = 26.0
			counters_row.add_theme_constant_override("separation", 14)
		if bars_v != null:
			bars_v.size_flags_vertical = Control.SIZE_FILL
			bars_v.add_theme_constant_override("separation", 11)
		var empty_nbg := StyleBoxEmpty.new()
		hp_bar.add_theme_stylebox_override("background", empty_nbg)
		lucidity_bar.add_theme_stylebox_override("background", empty_nbg)
		hp_bar.add_theme_stylebox_override("fill", empty_nbg if _hp_liquid_rect != null else _hp_fill_noir)
		lucidity_bar.add_theme_stylebox_override("fill", empty_nbg if _luc_fog_rect != null else _luc_fill_noir)
		if _boss_liquid_rect != null:
			boss_hp_bar.add_theme_stylebox_override("fill", empty_nbg)
		if _banner_noir_sb != null:
			banner_panel.add_theme_stylebox_override("panel", _banner_noir_sb)
		if _boss_noir_sb != null:
			boss_bar_panel.add_theme_stylebox_override("panel", _boss_noir_sb)
		boss_bar_panel.self_modulate = Color.WHITE
	elif use_egypt:
		# Museum-grade Nano Banana 3 sculpted antique gold & obsidian Egyptian vitals bezel.
		var has_v2: bool = ResourceLoader.exists(TEX_HUD_TOPLEFT_V2)
		var tl_tex: Texture2D = load(TEX_HUD_TOPLEFT_V2 if has_v2 else TEX_HUD_TOPLEFT) as Texture2D
		var tl_sb := StyleBoxTexture.new()
		tl_sb.texture = tl_tex
		if has_v2:
			# Measured (960x348 -> 440x160): hole x=[29.3..133.8] w=104.5, y=[25.3..130.1] h=104.8.
			tl_sb.content_margin_left = 28.0
			tl_sb.content_margin_top = 24.0
			tl_sb.content_margin_right = 9.0
			tl_sb.content_margin_bottom = 18.0
			top_left_panel.custom_minimum_size = Vector2(440.0, 160.0)
			top_left_hbox.add_theme_constant_override("separation", 20)
			portrait_frame.custom_minimum_size = Vector2(107.0, 107.0)
			hp_bar.custom_minimum_size = Vector2(276.0, 34.0)
			hp_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			lucidity_bar.custom_minimum_size = Vector2(252.0, 20.0)
			lucidity_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			if counters_row != null:
				counters_row.custom_minimum_size.y = 14.0
				counters_row.add_theme_constant_override("separation", 12)
			if bars_v != null:
				bars_v.size_flags_vertical = Control.SIZE_FILL
				bars_v.add_theme_constant_override("separation", 25)
			if _top_align_spacer != null:
				_top_align_spacer.visible = false
			if _hp_trail_overlay != null:
				_hp_trail_overlay.bevel_px = 0.0
				_hp_trail_overlay.queue_redraw()
			lucidity_icon.custom_minimum_size = Vector2(0.0, 18.0)
			lucidity_icon.modulate.a = 0.0
		else:
			tl_sb.content_margin_left = 29.0
			tl_sb.content_margin_top = 12.0
			tl_sb.content_margin_right = 20.0
			tl_sb.content_margin_bottom = 35.0
			top_left_panel.custom_minimum_size = Vector2(435.0, 151.0)
			top_left_hbox.add_theme_constant_override("separation", 53)
			portrait_frame.custom_minimum_size = Vector2(104.0, 104.0)
			hp_bar.custom_minimum_size = Vector2(218.0, 18.0)
			lucidity_bar.custom_minimum_size = Vector2(200.0, 15.0)
			if counters_row != null:
				counters_row.custom_minimum_size.y = 28.0
				counters_row.add_theme_constant_override("separation", 8)
			if bars_v != null:
				bars_v.size_flags_vertical = Control.SIZE_FILL
				bars_v.add_theme_constant_override("separation", 14)
		top_left_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		top_left_panel.add_theme_stylebox_override("panel", tl_sb)
		portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		portrait_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		for st: StyleBoxFlat in [_portrait_style_gold, _portrait_style_low_hp, _portrait_style_low_luc]:
			st.set_corner_radius_all(50)
			st.set_border_width_all(2)
			st.bg_color = Color(0.03, 0.024, 0.018, 1.0)
		_portrait_style_gold.border_color = Color(0.88, 0.72, 0.36, 0.0)
		if luc_row != null:
			luc_row.add_theme_constant_override("separation", 0)
		gold_icon.custom_minimum_size = Vector2(14.0, 14.0)
		shards_icon.custom_minimum_size = Vector2(14.0, 14.0)
		gold_label.add_theme_font_size_override("font_size", 11)
		shards_label.add_theme_font_size_override("font_size", 11)
		var empty_bg := StyleBoxEmpty.new()
		hp_bar.add_theme_stylebox_override("background", empty_bg)
		lucidity_bar.add_theme_stylebox_override("background", empty_bg)
		hp_bar.add_theme_stylebox_override("fill", empty_bg if (has_v2 and _hp_liquid_rect != null) else (_hp_fill_flat if _hp_fill_flat != null else _hp_fill_noir))
		lucidity_bar.add_theme_stylebox_override("fill", empty_bg if (has_v2 and _luc_fog_rect != null) else (_luc_fill_flat if _luc_fill_flat != null else _luc_fill_noir))
		if has_v2 and _boss_liquid_rect != null:
			boss_hp_bar.add_theme_stylebox_override("fill", empty_bg)
		elif _boss_fill_flat != null:
			boss_hp_bar.add_theme_stylebox_override("fill", _boss_fill_flat)
		if _banner_egypt_sb != null:
			banner_panel.custom_minimum_size = Vector2(520.0, 86.0)
			banner_panel.add_theme_stylebox_override("panel", _banner_egypt_sb)
			banner_title.add_theme_font_size_override("font_size", 13)
			banner_objective.add_theme_font_size_override("font_size", 11)
		elif _banner_minimal_sb != null:
			banner_panel.add_theme_stylebox_override("panel", _banner_minimal_sb)
		if _boss_egypt_sb != null:
			_boss_egypt_sb.content_margin_left = 40.0
			_boss_egypt_sb.content_margin_right = 40.0
			_boss_egypt_sb.content_margin_top = 30.0
			_boss_egypt_sb.content_margin_bottom = 16.0
			boss_bar_panel.custom_minimum_size = Vector2(460.0, 92.0)
			boss_hp_bar.custom_minimum_size.y = 14.0
			boss_name_label.add_theme_font_size_override("font_size", 13)
			boss_name_label.add_theme_constant_override("outline_size", 3)
			boss_name_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.96))
			boss_bar_panel.add_theme_stylebox_override("panel", _boss_egypt_sb)
		else:
			boss_bar_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_boss_bar_frame_style(_boss_staggered))
		boss_bar_panel.self_modulate = Color.WHITE
		_position_boss_bar_top_center(get_viewport().get_visible_rect().size.x if get_viewport() != null else 1280.0)
	else:
		# Sleek Obsidian Minimal AAA HUD.
		top_left_panel.custom_minimum_size = Vector2(292.0, 0.0)
		top_left_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		top_left_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_hud_card_style(true, Color(0.784, 0.643, 0.365, 0.68), Color(0.024, 0.031, 0.048, 0.86)))
		top_left_hbox.add_theme_constant_override("separation", 12)
		portrait_frame.custom_minimum_size = Vector2(62.0, 62.0)
		portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		portrait_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		for st: StyleBoxFlat in [_portrait_style_gold, _portrait_style_low_hp, _portrait_style_low_luc]:
			st.set_corner_radius_all(31)
			st.set_border_width_all(2)
			st.bg_color = Color(0.04, 0.05, 0.08, 1.0)
		_portrait_style_gold.border_color = Color(0.84, 0.68, 0.36, 0.88)
		hp_bar.custom_minimum_size = Vector2(186.0, 12.0)
		lucidity_bar.custom_minimum_size = Vector2(164.0, 9.0)
		if _hp_trail_overlay != null:
			_hp_trail_overlay.bevel_px = 0.0
			_hp_trail_overlay.queue_redraw()
		lucidity_icon.custom_minimum_size = Vector2(16.0, 16.0)
		lucidity_icon.modulate.a = 1.0
		if luc_row != null:
			luc_row.add_theme_constant_override("separation", 6)
		gold_icon.custom_minimum_size = Vector2(15.0, 15.0)
		shards_icon.custom_minimum_size = Vector2(15.0, 15.0)
		gold_label.add_theme_font_size_override("font_size", 12)
		shards_label.add_theme_font_size_override("font_size", 12)
		if counters_row != null:
			counters_row.custom_minimum_size.y = 0.0
			counters_row.add_theme_constant_override("separation", 14)
		if bars_v != null:
			bars_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bars_v.add_theme_constant_override("separation", 6)
		var bar_bg := StyleBoxFlat.new()
		bar_bg.bg_color = Color(0.018, 0.024, 0.038, 0.94)
		bar_bg.set_border_width_all(1)
		bar_bg.border_color = Color(0.784, 0.643, 0.365, 0.42)
		bar_bg.set_corner_radius_all(2)
		hp_bar.add_theme_stylebox_override("background", bar_bg)
		lucidity_bar.add_theme_stylebox_override("background", bar_bg)
		if _hp_fill_flat != null:
			hp_bar.add_theme_stylebox_override("fill", _hp_fill_flat)
		if _luc_fill_flat != null:
			lucidity_bar.add_theme_stylebox_override("fill", _luc_fill_flat)
		if _boss_fill_flat != null:
			boss_hp_bar.add_theme_stylebox_override("fill", _boss_fill_flat)
		if _banner_minimal_sb != null:
			banner_panel.add_theme_stylebox_override("panel", _banner_minimal_sb)
		boss_bar_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_boss_bar_frame_style(_boss_staggered))
		boss_bar_panel.self_modulate = Color.WHITE

	_refresh_portrait_texture()

	var has_tr_skin: bool = use_egypt and (ResourceLoader.exists(TEX_HUD_AMMO_V2) or ResourceLoader.exists(TEX_HUD_AMMO)) and (ResourceLoader.exists(TEX_HUD_POWER_V2) or ResourceLoader.exists(TEX_HUD_POWER))
	var has_noir_tr: bool = use_noir and ResourceLoader.exists(TEX_NOIR_TACTICAL)
	if has_tr_skin:
		var ammo_v2: bool = ResourceLoader.exists(TEX_HUD_AMMO_V2)
		var pwr_v2: bool = ResourceLoader.exists(TEX_HUD_POWER_V2)
		top_right_panel.custom_minimum_size = Vector2.ZERO
		top_right_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var ammo_sb := StyleBoxTexture.new()
		ammo_sb.texture = load(TEX_HUD_AMMO_V2 if ammo_v2 else TEX_HUD_AMMO) as Texture2D
		ammo_sb.content_margin_left = 138.0 if ammo_v2 else 112.0
		ammo_sb.content_margin_right = 34.0 if ammo_v2 else 18.0
		ammo_sb.content_margin_top = 8.0 if ammo_v2 else 14.0
		ammo_sb.content_margin_bottom = 8.0 if ammo_v2 else 14.0
		ammo_label.custom_minimum_size = Vector2(250.0, 58.0) if ammo_v2 else Vector2(228.0, 78.0)
		ammo_label.size_flags_horizontal = Control.SIZE_SHRINK_END
		ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if ammo_v2 else HORIZONTAL_ALIGNMENT_CENTER
		ammo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ammo_label.add_theme_font_size_override("font_size", 15 if ammo_v2 else 16)
		ammo_label.add_theme_stylebox_override("normal", ammo_sb)

		var pwr_sb := StyleBoxTexture.new()
		pwr_sb.texture = load(TEX_HUD_POWER_V2 if pwr_v2 else TEX_HUD_POWER) as Texture2D
		pwr_sb.content_margin_left = 96.0 if pwr_v2 else 66.0
		pwr_sb.content_margin_right = 30.0 if pwr_v2 else 20.0
		pwr_sb.content_margin_top = 8.0
		pwr_sb.content_margin_bottom = 8.0
		power_badge.custom_minimum_size = Vector2(250.0, 58.0) if pwr_v2 else Vector2(240.0, 47.0)
		power_badge.add_theme_constant_override("outline_size", 3)
		power_badge.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.98))
		power_badge.add_theme_font_size_override("font_size", 11 if pwr_v2 else 12)
		ammo_label.add_theme_constant_override("outline_size", 3)
		ammo_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.98))
		power_badge.size_flags_horizontal = Control.SIZE_SHRINK_END
		power_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if pwr_v2 else HORIZONTAL_ALIGNMENT_CENTER
		power_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		power_badge.add_theme_stylebox_override("normal", pwr_sb)
	elif has_noir_tr:
		var tac_sb := StyleBoxTexture.new()
		tac_sb.texture = load(TEX_NOIR_TACTICAL) as Texture2D
		tac_sb.content_margin_left = 18.0
		tac_sb.content_margin_right = 18.0
		tac_sb.content_margin_top = 10.0
		tac_sb.content_margin_bottom = 10.0
		top_right_panel.custom_minimum_size = Vector2(204.0, 98.0)
		top_right_panel.add_theme_stylebox_override("panel", tac_sb)
		ammo_label.custom_minimum_size = Vector2(0.0, 0.0)
		ammo_label.size_flags_horizontal = Control.SIZE_FILL
		ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ammo_label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		power_badge.custom_minimum_size = Vector2(0.0, 0.0)
		power_badge.size_flags_horizontal = Control.SIZE_FILL
		power_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		power_badge.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	else:
		top_right_panel.custom_minimum_size = Vector2.ZERO
		top_right_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_hud_card_style(false, Color(0.784, 0.643, 0.365, 0.56), Color(0.024, 0.031, 0.048, 0.84)))
		ammo_label.custom_minimum_size = Vector2(0.0, 0.0)
		ammo_label.size_flags_horizontal = Control.SIZE_FILL
		ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ammo_label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		power_badge.custom_minimum_size = Vector2(0.0, 0.0)
		power_badge.size_flags_horizontal = Control.SIZE_FILL
		power_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		power_badge.add_theme_stylebox_override("normal", StyleBoxEmpty.new())

	var use_gold_btns: bool = use_egypt and ResourceLoader.exists(TEX_HUD_BTN_SETTINGS)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER if use_noir else BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 10 if use_noir else 6)
	var pad_val: float = 5.0 if use_noir else 6.0
	var icon_idle: StyleBox = StyleBoxEmpty.new() if use_gold_btns else EclipseAAATheme.make_button_style(Color(0.050, 0.064, 0.094, 0.88), EclipseAAATheme.GOLD_MUTED, 1, pad_val, pad_val)
	var icon_hover: StyleBoxFlat = EclipseAAATheme.make_button_style(Color(0.88, 0.72, 0.32, 0.18), EclipseAAATheme.GOLD_BRIGHT, 1, 2.0, 2.0) if use_gold_btns else EclipseAAATheme.make_button_style(Color(0.140, 0.118, 0.078, 0.96), EclipseAAATheme.GOLD_BRIGHT, 1, pad_val, pad_val)
	var icon_press: StyleBoxFlat = EclipseAAATheme.make_button_style(Color(0.95, 0.78, 0.36, 0.30), EclipseAAATheme.GOLD_BRIGHT, 1, 2.0, 2.0) if use_gold_btns else EclipseAAATheme.make_button_style(Color(0.200, 0.160, 0.090, 0.98), EclipseAAATheme.GOLD_BRIGHT, 1, pad_val, pad_val)
	for b: Button in [settings_btn, pause_btn, map_btn]:
		b.custom_minimum_size = Vector2(56.0, 56.0)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_theme_stylebox_override("normal", icon_idle)
		b.add_theme_stylebox_override("hover", icon_hover)
		b.add_theme_stylebox_override("pressed", icon_press)
		b.add_theme_stylebox_override("focus", icon_hover)

	if _power_icon_rect != null:
		_power_icon_rect.visible = use_noir
		_power_icon_rect.position = Vector2(0.0, 4.0)
		_power_icon_rect.size = Vector2(34.0, 34.0)
	_load_hud_icons()
	_on_active_power_changed(GameManager.active_power)
	_sync_noir_bar_fx()
	call_deferred("_sync_noir_bar_fx")
	_on_ammo_changed(_last_mag, _last_reserve, _last_reloading)


func _make_portrait_ring(border_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 1.0)
	sb.set_border_width_all(2)
	sb.border_color = border_col
	sb.set_corner_radius_all(34)
	sb.set_content_margin_all(0.0)
	return sb


func _setup_combat_vignette() -> void:
	_vignette_rect = TextureRect.new()
	_vignette_rect.name = "CombatVignette"
	_vignette_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.06),
		Color(1.0, 1.0, 1.0, 0.78),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 192
	tex.height = 192
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.12, 1.12)
	_vignette_rect.texture = tex
	_vignette_rect.modulate = Color(0.85, 0.12, 0.12, 0.0)
	add_child(_vignette_rect)


func _setup_bar_trails() -> void:
	_hp_trail_overlay = _BarTrailOverlay.new()
	_hp_trail_overlay.name = "HpTrailOverlay"
	_hp_trail_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hp_trail_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_bar.add_child(_hp_trail_overlay)

	_boss_trail_overlay = _BarTrailOverlay.new()
	_boss_trail_overlay.name = "BossTrailOverlay"
	_boss_trail_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_trail_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_trail_overlay.phase_notches = PackedFloat32Array([0.25, 0.60])
	boss_hp_bar.add_child(_boss_trail_overlay)


func _needs_fx_process() -> bool:
	if _debug_visible:
		return true
	if _hp_trail_ratio > _hp_ratio + 0.002 or _boss_trail_ratio > _boss_hp_ratio + 0.002:
		return true
	if _damage_flash > 0.01 or _parry_flash > 0.01:
		return true
	if _current_hp <= LOW_PORTRAIT_THRESHOLD or _current_lucidity <= LOW_PORTRAIT_THRESHOLD:
		return true
	if boss_bar_panel.visible and _boss_staggered:
		return true
	return false


func _update_process_state() -> void:
	set_process(_needs_fx_process())


func pulse_parry_flash() -> void:
	_parry_flash = 0.65
	_update_process_state()


func _on_touch_override_changed(_v: bool) -> void:
	_refresh_touch_visibility()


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
		_update_process_state()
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


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_fx_time += dt

	# Delayed pale-gold damage trail on Player HealthBar
	if _hp_trail_ratio > _hp_ratio + 0.001:
		if _hp_trail_hold > 0.0:
			_hp_trail_hold = maxf(0.0, _hp_trail_hold - dt)
		else:
			_hp_trail_ratio = move_toward(_hp_trail_ratio, _hp_ratio, dt * TRAIL_DRAIN_RATE)
		if _hp_trail_overlay != null:
			_hp_trail_overlay.fill_ratio = _hp_ratio
			_hp_trail_overlay.trail_ratio = _hp_trail_ratio
			_hp_trail_overlay.queue_redraw()

	# Delayed pale-gold damage trail on BossHpBar
	if _boss_trail_ratio > _boss_hp_ratio + 0.001:
		if _boss_trail_hold > 0.0:
			_boss_trail_hold = maxf(0.0, _boss_trail_hold - dt)
		else:
			_boss_trail_ratio = move_toward(_boss_trail_ratio, _boss_hp_ratio, dt * TRAIL_DRAIN_RATE)
		if _boss_trail_overlay != null:
			_boss_trail_overlay.fill_ratio = _boss_hp_ratio
			_boss_trail_overlay.trail_ratio = _boss_trail_ratio
			_boss_trail_overlay.queue_redraw()

	# Screen-edge combat vignette (Damage flash, Parry gold flash, Low HP/Lucidity heartbeat)
	_damage_flash = maxf(0.0, _damage_flash - dt * 2.2)
	_parry_flash = maxf(0.0, _parry_flash - dt * 2.8)
	if _vignette_rect != null:
		var low_hp: bool = _current_hp <= LOW_PORTRAIT_THRESHOLD
		var low_luc: bool = _current_lucidity <= LOW_PORTRAIT_THRESHOLD
		var pulse: float = 0.5 + 0.5 * sin(_fx_time * 4.8)
		if _parry_flash > 0.02 and _parry_flash >= _damage_flash:
			_vignette_rect.modulate = Color(0.95, 0.80, 0.36, _parry_flash * 0.48)
		elif _damage_flash > 0.02 or low_hp:
			var a: float = maxf(_damage_flash * 0.65, (0.20 + pulse * 0.22) if low_hp else 0.0)
			_vignette_rect.modulate = Color(0.84, 0.12, 0.14, clampf(a, 0.0, 0.72))
		elif low_luc:
			_vignette_rect.modulate = Color(0.18, 0.76, 0.94, 0.16 + pulse * 0.18)
		else:
			_vignette_rect.modulate.a = 0.0

	if _debug_visible and _player != null:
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

	if not _needs_fx_process():
		set_process(false)


func _on_gun_parry_fired(_target_name: String) -> void:
	pulse_parry_flash()


func bind_player(player: JashuPlayer) -> void:
	if _gun_parry_bound_player != null and is_instance_valid(_gun_parry_bound_player):
		if _gun_parry_bound_player.has_signal(&"gun_parry_fired") and _gun_parry_bound_player.is_connected(&"gun_parry_fired", _on_gun_parry_fired):
			_gun_parry_bound_player.disconnect(&"gun_parry_fired", _on_gun_parry_fired)
	_player = player
	_gun_parry_bound_player = player
	_player.health_changed.connect(_on_health_changed)
	_player.lucidity_changed.connect(_on_lucidity_changed)
	_player.gold_changed.connect(_on_gold_changed)
	_player.shards_changed.connect(_on_shards_changed)
	_player.ammo_changed.connect(_on_ammo_changed)
	_player.context_prompt_changed.connect(_on_context_prompt_changed)
	_player.reticle_updated.connect(_on_reticle_updated)
	_player.weight_shift_changed.connect(_on_weight_shift_changed)
	if _player.has_signal(&"gun_parry_fired") and not _player.is_connected(&"gun_parry_fired", _on_gun_parry_fired):
		_player.connect(&"gun_parry_fired", _on_gun_parry_fired)
	_player.emit_all_hud_signals()
	_on_lives_changed(GameManager.lives, GameManager.MAX_LIVES)


func _setup_lives_badge() -> void:
	if _lives_badge != null:
		return
	var badge := PanelContainer.new()
	badge.name = "LivesBadge"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(TEX_HUD_LIVES_BAR):
		var lb_sb := StyleBoxTexture.new()
		lb_sb.texture = load(TEX_HUD_LIVES_BAR) as Texture2D
		lb_sb.content_margin_left = 18.0
		lb_sb.content_margin_right = 18.0
		lb_sb.content_margin_top = 8.0
		lb_sb.content_margin_bottom = 8.0
		badge.add_theme_stylebox_override("panel", lb_sb)
		badge.custom_minimum_size = Vector2(204.0, 56.0)
	else:
		EgyptianTempleUI.style_banner_pill(badge, EgyptianTempleUI.GOLD_BORDER, 12.0, 5.0)

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 8)
	badge.add_child(hb)

	var lbl := Label.new()
	lbl.name = "LivesLabel"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = "LIVES"
	EclipseAAATheme.style_header(lbl, 11, EgyptianTempleUI.GOLD_BRIGHT)
	hb.add_child(lbl)

	_lives_pips.clear()
	_lives_ankh_rects.clear()
	for i: int in GameManager.MAX_LIVES:
		var ankh := TextureRect.new()
		ankh.name = "LifeAnkh_%d" % i
		ankh.custom_minimum_size = Vector2(28.0, 28.0)
		ankh.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ankh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ankh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ankh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ankh.texture = _tex_life_full
		hb.add_child(ankh)
		_lives_ankh_rects.append(ankh)
		var pip := ColorRect.new()
		pip.name = "LifePip_%d" % i
		pip.visible = (_tex_life_full == null)
		pip.custom_minimum_size = Vector2(10.0, 10.0)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.color = Color(0.92, 0.22, 0.20, 1.0)
		ankh.add_child(pip)
		_lives_pips.append(pip)

	_lives_badge = badge
	_lives_label = lbl
	var root_vbox: Node = safe_area_hud.get_node_or_null("RootVBox")
	if root_vbox != null:
		var holder := HBoxContainer.new()
		holder.name = "LivesRowHolder"
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(badge)
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(sp)
		root_vbox.add_child(holder)
		root_vbox.move_child(holder, 1)


func _on_lives_changed(new_lives: int, max_lives: int) -> void:
	if _lives_label != null:
		_lives_label.text = "LIVES %d/%d" % [new_lives, max_lives]
	for i: int in _lives_ankh_rects.size():
		if _tex_life_full != null and _tex_life_empty != null:
			_lives_ankh_rects[i].texture = _tex_life_full if i < new_lives else _tex_life_empty
			_lives_ankh_rects[i].modulate = Color.WHITE if i < new_lives else Color(0.82, 0.78, 0.74, 0.85)
		if i < _lives_pips.size():
			_lives_pips[i].color = Color(0.92, 0.22, 0.20, 1.0) if i < new_lives else Color(0.18, 0.16, 0.18, 0.72)


func _on_weight_shift_changed(active: bool, stamina: float, max_stamina: float) -> void:
	weight_stamina_bar.max_value = maxf(1.0, max_stamina)
	weight_stamina_bar.value = clampf(stamina, 0.0, max_stamina)
	weight_stamina_bar.visible = active


func show_boss_bar(boss_name: String, hp_ratio: float, posture_ratio: float, staggered: bool = false) -> void:
	var was_hidden: bool = not boss_bar_panel.visible
	var clamped_hp: float = clampf(hp_ratio, 0.0, 1.0)
	if was_hidden:
		_boss_hp_ratio = clamped_hp
		_boss_trail_ratio = clamped_hp
		_boss_trail_hold = 0.0
	elif clamped_hp < _boss_hp_ratio - 0.002:
		_boss_trail_hold = TRAIL_HOLD_SEC
	elif clamped_hp > _boss_hp_ratio + 0.002:
		_boss_trail_ratio = clamped_hp
	_boss_hp_ratio = clamped_hp
	_boss_staggered = staggered

	boss_name_label.text = boss_name + ("  [STAGGERED!]" if staggered else "")
	boss_hp_bar.max_value = 100.0
	boss_hp_bar.value = clamped_hp * 100.0
	boss_posture_bar.max_value = 100.0
	boss_posture_bar.value = clampf(posture_ratio * 100.0, 0.0, 100.0)
	if _hud_style == "egyptian" and _boss_egypt_sb != null:
		boss_bar_panel.add_theme_stylebox_override("panel", _boss_egypt_sb)
		boss_bar_panel.self_modulate = Color(1.18, 1.06, 0.84, 1.0) if staggered else Color.WHITE
	elif _hud_style == "noir" and _boss_noir_sb != null:
		boss_bar_panel.add_theme_stylebox_override("panel", _boss_noir_sb)
		boss_bar_panel.self_modulate = Color(1.16, 1.06, 0.84, 1.0) if staggered else Color.WHITE
	else:
		boss_bar_panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_boss_bar_frame_style(staggered))
		boss_bar_panel.self_modulate = Color.WHITE
	if _boss_trail_overlay != null:
		_boss_trail_overlay.fill_ratio = _boss_hp_ratio
		_boss_trail_overlay.trail_ratio = maxf(_boss_trail_ratio, _boss_hp_ratio)
		_boss_trail_overlay.queue_redraw()
	_sync_noir_bar_fx()
	_position_boss_bar_top_center(get_viewport().get_visible_rect().size.x if get_viewport() != null else 1280.0)
	boss_bar_panel.visible = true

	if was_hidden and DisplayServer.get_name() != "headless":
		if _boss_tween != null and _boss_tween.is_valid():
			_boss_tween.kill()
		boss_bar_panel.modulate.a = 0.0
		boss_bar_panel.offset_transform_enabled = true
		boss_bar_panel.offset_transform_position = Vector2(0.0, -14.0)
		_boss_tween = create_tween()
		_boss_tween.set_ignore_time_scale(true)
		_boss_tween.set_parallel(true)
		_boss_tween.tween_property(boss_bar_panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_boss_tween.tween_property(boss_bar_panel, "offset_transform_position:y", 0.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_update_process_state()


func _float_boss_bar_top_center() -> void:
	# Detach BossBarPanel from RootVBox so tall TopLeft + LivesBadge never pushes it into screen center.
	if boss_bar_panel == null or boss_bar_panel.get_parent() == self:
		return
	boss_bar_panel.reparent(self, false)
	boss_bar_panel.anchor_left = 0.5
	boss_bar_panel.anchor_right = 0.5
	boss_bar_panel.anchor_top = 0.0
	boss_bar_panel.anchor_bottom = 0.0
	boss_bar_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	boss_bar_panel.z_index = 2
	_position_boss_bar_top_center(get_viewport().get_visible_rect().size.x if get_viewport() != null else 1280.0)


func _position_boss_bar_top_center(vp_w: float) -> void:
	if boss_bar_panel == null:
		return
	var boss_w: float = clampf(vp_w * 0.36, 320.0, 460.0)
	var top_y: float = 102.0 if _hud_style == "egyptian" else 88.0
	var center_x: float = vp_w * 0.5
	if banner_panel != null and banner_panel.size.x > 40.0:
		center_x = banner_panel.get_global_rect().get_center().x
		top_y = maxf(top_y, banner_panel.get_global_rect().end.y + 18.0)
	var ins: Vector4 = SafeAreaHelper.get_insets(get_viewport(), 16.0, 12.0, 16.0, 12.0)
	top_y = maxf(top_y, ins.y)
	center_x = clampf(center_x, boss_w * 0.5 + ins.x, vp_w - boss_w * 0.5 - ins.z)
	var bar_h: float = 92.0 if _hud_style == "egyptian" else 84.0
	boss_bar_panel.anchor_left = 0.0
	boss_bar_panel.anchor_right = 0.0
	boss_bar_panel.anchor_top = 0.0
	boss_bar_panel.anchor_bottom = 0.0
	boss_bar_panel.custom_minimum_size.x = boss_w
	boss_bar_panel.offset_left = center_x - boss_w * 0.5
	boss_bar_panel.offset_right = center_x + boss_w * 0.5
	boss_bar_panel.offset_top = top_y
	boss_bar_panel.offset_bottom = top_y + bar_h
	if boss_hp_bar != null:
		boss_hp_bar.custom_minimum_size.x = boss_w - 80.0
	if boss_posture_bar != null:
		boss_posture_bar.custom_minimum_size.x = boss_w - 80.0


func hide_boss_bar() -> void:
	_boss_staggered = false
	boss_bar_panel.visible = false
	_update_process_state()


func _on_reticle_updated(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool) -> void:
	if _aim_reticle != null:
		_aim_reticle.set_suppressed(_modal_ui_blocked)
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
	btn_reload.action_pressed.connect(func() -> void:
		if _player != null:
			_player.request_reload()
	)
	var rel_icon_path: String = EGYPT_DIR + "btn_reload_icon.png"
	if ResourceLoader.exists(rel_icon_path):
		btn_reload.icon_texture = load(rel_icon_path) as Texture2D
		btn_reload.icon_scale = 0.72
		btn_reload.label_text = ""
		btn_reload.queue_redraw()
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
	_build_touch_target_switch_buttons()


var _btn_tgt_prev: Button = null
var _btn_tgt_next: Button = null
var _touch_defaults: Dictionary = {}


func _get_touch_control_map() -> Dictionary:
	var m: Dictionary = {
		"dpad": dpad_anchor,
		"btn_jump": btn_jump,
		"btn_sword": btn_sword,
		"btn_parry": btn_parry,
		"btn_shoot": btn_shoot,
		"btn_dodge": btn_dodge,
		"btn_reload": btn_reload,
		"btn_craft": btn_craft,
		"btn_cycle_power": btn_cycle_power,
		"btn_power": btn_power,
	}
	if _btn_tgt_prev != null:
		m["btn_tgt_prev"] = _btn_tgt_prev
	if _btn_tgt_next != null:
		m["btn_tgt_next"] = _btn_tgt_next
	return m


func _capture_touch_defaults() -> void:
	if not _touch_defaults.is_empty():
		return
	var ctrl_map: Dictionary = _get_touch_control_map()
	for cid: String in ctrl_map.keys():
		var c: Control = ctrl_map[cid] as Control
		if c == null:
			continue
		_touch_defaults[cid] = {
			"anchor_left": c.anchor_left,
			"anchor_top": c.anchor_top,
			"anchor_right": c.anchor_right,
			"anchor_bottom": c.anchor_bottom,
			"offset_left": c.offset_left,
			"offset_top": c.offset_top,
			"offset_right": c.offset_right,
			"offset_bottom": c.offset_bottom,
			"position": c.position,
			"size": c.size,
		}
	_apply_touch_layout(SaveManager.get_settings())


func _apply_touch_layout(settings: Dictionary) -> void:
	var op: float = clampf(float(settings.get("touch_opacity", 0.78)), 0.30, 1.0)
	var sc: float = clampf(float(settings.get("touch_scale", 1.0)), 1.0, 1.35)
	var raw_layout: Variant = settings.get("touch_layout", {})
	var layout: Dictionary = raw_layout if typeof(raw_layout) == TYPE_DICTIONARY else {}
	var has_custom: bool = not layout.is_empty()
	if not has_custom:
		touch_root.modulate.a = op
		dpad_anchor.offset_transform_enabled = true
		dpad_anchor.offset_transform_pivot_ratio = Vector2(0.0, 1.0)
		dpad_anchor.offset_transform_scale = Vector2(sc, sc)
		action_arc.offset_transform_enabled = true
		action_arc.offset_transform_pivot_ratio = Vector2(1.0, 1.0)
		action_arc.offset_transform_scale = Vector2(sc, sc)
		var ctrl_map_def: Dictionary = _get_touch_control_map()
		for cid: String in _touch_defaults.keys():
			var c_def: Control = ctrl_map_def.get(cid, null) as Control
			if c_def == null:
				continue
			var df: Dictionary = _touch_defaults[cid]
			c_def.anchor_left = float(df["anchor_left"])
			c_def.anchor_top = float(df["anchor_top"])
			c_def.anchor_right = float(df["anchor_right"])
			c_def.anchor_bottom = float(df["anchor_bottom"])
			c_def.offset_left = float(df["offset_left"])
			c_def.offset_top = float(df["offset_top"])
			c_def.offset_right = float(df["offset_right"])
			c_def.offset_bottom = float(df["offset_bottom"])
			c_def.pivot_offset = Vector2.ZERO
			c_def.scale = Vector2.ONE
			c_def.modulate.a = 1.0
		return

	# Custom per-control coordinates, scale, and opacity across full viewport.
	touch_root.modulate.a = 1.0
	dpad_anchor.offset_transform_enabled = false
	dpad_anchor.offset_transform_scale = Vector2.ONE
	action_arc.offset_transform_enabled = false
	action_arc.offset_transform_scale = Vector2.ONE
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	if vp_sz.x <= 10.0 or vp_sz.y <= 10.0:
		vp_sz = Vector2(1280.0, 720.0)
	var ctrl_map: Dictionary = _get_touch_control_map()
	for cid: String in ctrl_map.keys():
		var c: Control = ctrl_map[cid] as Control
		if c == null:
			continue
		if layout.has(cid) and typeof(layout[cid]) == TYPE_DICTIONARY:
			var entry: Dictionary = layout[cid]
			var base_sz: Vector2 = (_touch_defaults[cid]["size"] as Vector2) if _touch_defaults.has(cid) else c.size
			if base_sz.x <= 1.0 or base_sz.y <= 1.0:
				base_sz = c.custom_minimum_size
			var min_dp_scale: float = maxf(1.0, 56.0 / maxf(1.0, minf(base_sz.x, base_sz.y)))
			var c_sc: float = clampf(float(entry.get("scale", sc)), min_dp_scale, 1.60)
			var c_op: float = clampf(float(entry.get("opacity", op)), 0.25, 1.0)
			var target_center := Vector2(
				clampf(float(entry.get("nx", 0.5)), 0.05, 0.95) * vp_sz.x,
				clampf(float(entry.get("ny", 0.5)), 0.08, 0.95) * vp_sz.y
			)
			c.anchor_left = 0.0
			c.anchor_top = 0.0
			c.anchor_right = 0.0
			c.anchor_bottom = 0.0
			c.size = base_sz
			c.pivot_offset = base_sz * 0.5
			c.scale = Vector2(c_sc, c_sc)
			c.modulate.a = c_op
			c.global_position = target_center - base_sz * 0.5
		else:
			c.modulate.a = op
			c.scale = Vector2(sc, sc)


func _build_touch_target_switch_buttons() -> void:
	# Removed < TGT / TGT > buttons per creator request (auto target-lock handles aiming cleanly).
	_btn_tgt_prev = null
	_btn_tgt_next = null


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
	for btn: TouchActionButton in [btn_jump, btn_shoot, btn_sword, btn_parry, btn_dodge, btn_reload, btn_craft, btn_cycle_power, btn_power]:
		btn.mouse_filter = Control.MOUSE_FILTER_STOP


func _apply_safe_area_margins() -> void:
	SafeAreaHelper.apply_margins(safe_area_hud, get_viewport(), 16.0, 12.0, 16.0, 12.0)
	var vp_w: float = get_viewport().get_visible_rect().size.x
	_position_boss_bar_top_center(vp_w)
	call_deferred("_sync_noir_bar_fx")
	if not _touch_defaults.is_empty():
		call_deferred("_apply_touch_layout", SaveManager.get_settings())


func _detect_touch_platform() -> bool:
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		return true
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	if DisplayServer.is_touchscreen_available():
		return true
	if OS.has_feature("web"):
		var res: Variant = JavaScriptBridge.eval("Boolean(((navigator.maxTouchPoints||0)>0)||('ontouchstart' in window)||/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent||''))")
		if typeof(res) == TYPE_BOOL and bool(res):
			return true
	return false


func _apply_hud_settings(settings: Dictionary) -> void:
	_apply_touch_layout(settings)
	var desired_style: String = str(settings.get("hud_style", "egyptian"))
	if desired_style != _hud_style:
		_apply_hud_style(desired_style)
	_refresh_touch_visibility()


func open_pause() -> void:
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		return
	_pause_overlay = PAUSE_SCENE.instantiate() as PauseMenu
	add_child(_pause_overlay)
	_pause_overlay.resumed.connect(func() -> void: _pause_overlay = null)


func open_settings() -> void:
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	set_modal_overlay_active(true)
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void:
		_settings_overlay = null
		set_modal_overlay_active(false)
	)


func toggle_controls_overlay() -> void:
	if _controls_overlay != null and is_instance_valid(_controls_overlay):
		_controls_overlay.queue_free()
		_controls_overlay = null
		set_modal_overlay_active(false)
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	set_modal_overlay_active(true)
	_controls_overlay = CONTROLS_SCENE.instantiate() as ControlsPanel
	add_child(_controls_overlay)
	_controls_overlay.closed.connect(func() -> void:
		_controls_overlay = null
		set_modal_overlay_active(false)
	)


func toggle_expedition_map() -> ExpeditionMapOverlay:
	if _map_overlay != null and is_instance_valid(_map_overlay):
		_map_overlay.close()
		_map_overlay = null
		return null
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		return null
	AudioManager.play_sfx(&"ui_click", 0.04)
	set_modal_overlay_active(true)
	_map_overlay = EXPEDITION_MAP_SCENE.instantiate() as ExpeditionMapOverlay
	add_child(_map_overlay)
	_map_overlay.closed.connect(func() -> void:
		_map_overlay = null
		set_modal_overlay_active(false)
	)
	return _map_overlay


func set_modal_overlay_active(active: bool) -> void:
	## Hides transient gameplay controls/prompts and reticle while a blocking modal is open.
	## The persistent HUD remains visible beneath the modal dimmer.
	_modal_ui_blocked = active
	if _aim_reticle != null:
		_aim_reticle.set_suppressed(_modal_ui_blocked)
	if _modal_ui_blocked:
		release_all_touch_inputs()
		tutorial_banner.visible = false
		context_pill.visible = false
		touch_root.visible = false
	else:
		refresh_tutorial_text()
		context_pill.visible = not context_label.text.is_empty()
		_refresh_touch_visibility()


func release_all_touch_inputs() -> void:
	if direction_pad != null:
		direction_pad.release_input()
	for btn: TouchActionButton in [btn_jump, btn_shoot, btn_sword, btn_parry, btn_dodge, btn_reload, btn_craft, btn_cycle_power, btn_power]:
		if btn != null:
			btn.release_input()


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
	var mode: String = str(SaveManager.get_settings().get("touch_mode", "auto"))
	if mode == "on":
		return true
	if mode == "off":
		return GameManager.touch_hud_forced
	return _touch_detected or GameManager.touch_hud_forced


func refresh_tutorial_text() -> void:
	if _tutorial_id == &"":
		tutorial_banner.visible = false
		return
	tutorial_label.text = _tutorial_touch_text if is_touch_hud_active() else _tutorial_pc_text
	tutorial_banner.visible = not _modal_ui_blocked and not tutorial_label.text.is_empty()


func set_sniper_beacon(screen_pos: Vector2, active: bool) -> void:
	if _aim_reticle != null:
		_aim_reticle.set_suppressed(_modal_ui_blocked)
		_aim_reticle.set_sniper_beacon(screen_pos, active)


func _refresh_touch_visibility() -> void:
	touch_root.visible = is_touch_hud_active() and not _modal_ui_blocked
	refresh_tutorial_text()


func _on_health_changed(current: int, max_val: int) -> void:
	var prev_hp: int = _current_hp
	_current_hp = current
	_max_hp = maxi(1, max_val)
	hp_bar.max_value = _max_hp
	hp_bar.value = current
	var new_ratio: float = clampf(float(current) / float(_max_hp), 0.0, 1.0)
	if new_ratio < _hp_ratio - 0.005:
		_hp_trail_hold = TRAIL_HOLD_SEC
		if current < prev_hp:
			_damage_flash = clampf(float(prev_hp - current) / 28.0, 0.45, 0.95)
	elif new_ratio > _hp_ratio + 0.005:
		_hp_trail_ratio = new_ratio
	_hp_ratio = new_ratio
	if _hp_trail_overlay != null:
		_hp_trail_overlay.fill_ratio = _hp_ratio
		_hp_trail_overlay.trail_ratio = maxf(_hp_trail_ratio, _hp_ratio)
		_hp_trail_overlay.queue_redraw()
	_refresh_portrait_texture()
	_sync_noir_bar_fx()
	_update_process_state()


func _on_lucidity_changed(current: int, max_val: int) -> void:
	_current_lucidity = current
	_max_lucidity = maxi(1, max_val)
	lucidity_bar.max_value = _max_lucidity
	lucidity_bar.value = current
	_refresh_portrait_texture()
	_sync_noir_bar_fx()
	_update_process_state()


func _load_hud_icons() -> void:
	var egypt: bool = (_hud_style == "egyptian")
	var noir: bool = (_hud_style == "noir")
	if noir and ResourceLoader.exists(TEX_NOIR_ICON_LUCIDITY):
		lucidity_icon.texture = load(TEX_NOIR_ICON_LUCIDITY)
	elif ResourceLoader.exists(TEX_HUD_ICON_LUCIDITY):
		lucidity_icon.texture = load(TEX_HUD_ICON_LUCIDITY)
	elif ResourceLoader.exists(ICON_LUCIDITY_PATH):
		lucidity_icon.texture = load(ICON_LUCIDITY_PATH)
	if noir and ResourceLoader.exists(TEX_NOIR_ICON_GOLD):
		gold_icon.texture = load(TEX_NOIR_ICON_GOLD)
	elif egypt and ResourceLoader.exists(TEX_HUD_ICON_GOLD):
		gold_icon.texture = load(TEX_HUD_ICON_GOLD)
	elif ResourceLoader.exists(ICON_GOLD_PATH):
		gold_icon.texture = load(ICON_GOLD_PATH)
	if noir and ResourceLoader.exists(TEX_NOIR_ICON_SHARD):
		shards_icon.texture = load(TEX_NOIR_ICON_SHARD)
	elif egypt and ResourceLoader.exists(TEX_HUD_ICON_SHARD):
		shards_icon.texture = load(TEX_HUD_ICON_SHARD)
	elif ResourceLoader.exists(ICON_SHARD_PATH):
		shards_icon.texture = load(ICON_SHARD_PATH)
	if egypt and ResourceLoader.exists(TEX_HUD_BTN_SETTINGS):
		settings_btn.icon = load(TEX_HUD_BTN_SETTINGS)
		settings_btn.text = ""
	elif ResourceLoader.exists(ICON_SETTINGS_PATH):
		settings_btn.icon = load(ICON_SETTINGS_PATH)
		settings_btn.text = ""
	else:
		settings_btn.text = "OPT"
	if egypt and ResourceLoader.exists(TEX_HUD_BTN_PAUSE):
		pause_btn.icon = load(TEX_HUD_BTN_PAUSE)
		pause_btn.text = ""
	elif ResourceLoader.exists(ICON_PAUSE_PATH):
		pause_btn.icon = load(ICON_PAUSE_PATH)
		pause_btn.text = ""
	else:
		pause_btn.text = "||"
	if egypt and ResourceLoader.exists(TEX_HUD_BTN_MAP):
		map_btn.icon = load(TEX_HUD_BTN_MAP)
		map_btn.text = ""
	elif ResourceLoader.exists(ICON_MAP_PATH):
		map_btn.icon = load(ICON_MAP_PATH)
		map_btn.text = ""
	else:
		map_btn.text = "MAP"

	var touch_icon_map: Array = [
		[btn_jump, ICON_JUMP_PATH, 0.58],
		[btn_shoot, ICON_SHOOT_PATH, 0.62],
		[btn_sword, ICON_SWORD_PATH, 0.62],
		[btn_parry, ICON_PARRY_PATH, 0.64],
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
	var low_hp: bool = _current_hp <= LOW_PORTRAIT_THRESHOLD
	var low_luc: bool = _current_lucidity <= LOW_PORTRAIT_THRESHOLD
	var low_state: bool = low_hp or low_luc
	_is_low_portrait = low_state
	portrait_rect.texture = _portrait_low if low_state else _portrait_normal
	portrait_rect.modulate = Color(1.0, 0.72, 0.72, 1.0) if (low_hp and _portrait_low == _portrait_normal) else Color.WHITE
	if portrait_frame != null:
		if low_hp and _portrait_style_low_hp != null:
			portrait_frame.add_theme_stylebox_override("panel", _portrait_style_low_hp)
		elif low_luc and _portrait_style_low_luc != null:
			portrait_frame.add_theme_stylebox_override("panel", _portrait_style_low_luc)
		elif _portrait_style_gold != null:
			portrait_frame.add_theme_stylebox_override("panel", _portrait_style_gold)


func _on_gold_changed(amount: int) -> void:
	_last_gold_amount = amount
	gold_label.text = ("COINS: %d" if use_coins_label else "GOLD: %d") % amount


func set_coins_label_mode(enabled: bool) -> void:
	use_coins_label = enabled
	gold_label.text = ("COINS: %d" if use_coins_label else "GOLD: %d") % _last_gold_amount


func _on_shards_changed(current: int, total: int) -> void:
	shards_label.text = "SHARDS: %d/%d" % [current, total]


func _on_ammo_changed(mag: int, reserve: int, reloading: bool) -> void:
	_last_mag = mag
	_last_reserve = reserve
	_last_reloading = reloading
	var compact_ammo: bool = (_hud_style == "egyptian") and ResourceLoader.exists(TEX_HUD_AMMO)
	ammo_label.text = "RELOAD..." if (reloading and compact_ammo) else ("RELOADING..." if reloading else ("%02d/%02d" % [mag, reserve] if compact_ammo else "%02d/%02d" % [mag, reserve]))
	if reloading:
		ammo_label.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
	elif mag <= 2:
		ammo_label.add_theme_color_override("font_color", EclipseAAATheme.CRIMSON_BRIGHT)
	else:
		ammo_label.add_theme_color_override("font_color", EclipseAAATheme.IVORY)


func _on_dialogue_visibility_changed(_speaker: String, _line: String) -> void:
	_sync_context_pill_offset()


func _on_dialogue_visibility_ended() -> void:
	_sync_context_pill_offset()


func _sync_context_pill_offset() -> void:
	if context_pill == null:
		return
	if DialogueManager.is_showing:
		context_pill.offset_top = -140.0
		context_pill.offset_bottom = -102.0
	else:
		context_pill.offset_top = -44.0
		context_pill.offset_bottom = -6.0


func _on_context_prompt_changed(text: String) -> void:
	context_label.text = text
	_sync_context_pill_offset()
	context_pill.visible = not _modal_ui_blocked and not text.is_empty()


func _on_active_power_changed(power_id: StringName) -> void:
	var short_name: String = str(POWER_LABELS.get(power_id, "POWER"))
	var pcol: Color = POWER_COLORS.get(power_id, EclipseAAATheme.CYAN)
	power_badge.text = "POWER: %s" % short_name
	power_badge.add_theme_color_override("font_color", pcol)
	btn_power.label_text = short_name
	btn_power.border_color = pcol
	btn_power.active_color = Color(pcol.r, pcol.g, pcol.b, 0.92)
	var icon_path: String = str(POWER_ICON_PATHS.get(power_id, ICON_MIND_POWER_PATH))
	var icon_tex: Texture2D = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else (load(ICON_MIND_POWER_PATH) as Texture2D if ResourceLoader.exists(ICON_MIND_POWER_PATH) else null)
	if _power_icon_rect != null:
		_power_icon_rect.texture = icon_tex
		_power_icon_rect.visible = (_hud_style == "noir") and (icon_tex != null)
	if icon_tex != null:
		btn_power.icon_texture = icon_tex
		btn_power.icon_scale = 0.82
		btn_power.icon_modulate = Color.WHITE
	btn_power.queue_redraw()


func _on_level_changed(season: int, level: int, title: String, objective: String) -> void:
	var season_label: String = GameManager.get_season_public_title(season).to_upper()
	if level <= 0:
		banner_title.text = "S%d %s | %s" % [season, season_label, title]
	else:
		banner_title.text = "SEASON %d | LEVEL %d: %s" % [season, level, title]
	banner_objective.text = "OBJECTIVE: %s" % objective
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	call_deferred("_animate_level_banner")


func _animate_level_banner() -> void:
	if not is_instance_valid(banner_panel):
		return
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	banner_panel.pivot_offset = banner_panel.size * 0.5
	banner_panel.scale = Vector2(0.965, 0.965)
	banner_panel.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_property(banner_panel, "modulate:a", 1.0, 0.28)
	_banner_tween.parallel().tween_property(banner_panel, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(3.9)
	_banner_tween.tween_property(banner_panel, "modulate:a", 0.84, 0.72).set_trans(Tween.TRANS_CUBIC)
