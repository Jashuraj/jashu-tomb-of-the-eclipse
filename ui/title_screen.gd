class_name TitleScreen
extends Node3D
## Interactive Horror Mummy Multi-Layer Parallax Main Menu (gl_compatibility safe).
## 4-layer spring-damped parallax: Ruins BG (0.2x), Mummy (0.65x), Hunter (0.9x), Left Arch (1.4x).
## 5 non-spamming hover reactions: dolly ruins + torch, revolver shot + recoil, mummy rise + amber eyes,
## dynamic weather cycle (storm/sandstorm/blood-eclipse), and QUIT lunge jumpscare scream.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CHAPTER_SELECT_SCENE: PackedScene = preload("res://ui/components/chapter_select_overlay.tscn")
const TITLE_LOGO_PATH: String = "res://assets/sprites/ui/title_logo.png"

const MENU_RUINS_BG_PATH: String = "res://assets/textures/title_menu/menu_ruins_bg.png"
const MENU_MUMMY_PATH: String = "res://assets/textures/title_menu/menu_mummy.png"
const MENU_HUNTER_PATH: String = "res://assets/textures/title_menu/menu_hunter_back.png"
const BG_FALLBACKS: Array[String] = [
	"res://assets/textures/title_parallax/title_layer0_sanctuary.png",
	"res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	"res://assets/sprites/ui/title_bg.png",
]
const MUMMY_FALLBACK_SHEET: String = "res://assets/sprites/enemies/boss_sand_warden_sheet.png"
const HUNTER_FALLBACK_SHEET: String = "res://assets/sprites/player/jashu_sheet.png"

const L0_BASE_SCALE: float = 1.08
const L3_ARCH_BASE_SCALE: float = 1.18
const GUNSHOT_COOLDOWN_SEC: float = 1.2
const JUMPSCARE_COOLDOWN_SEC: float = 2.5

enum WeatherMode { STORM_RAIN = 0, SANDSTORM = 1, BLOOD_ECLIPSE = 2 }

static var _intro_played_once: bool = false

var _using_master_keyart: bool = false
var _time: float = 0.0
var _mx: float = 0.0
var _my: float = 0.0
var _target_mx: float = 0.0
var _target_my: float = 0.0
var _cursor_screen: Vector2 = Vector2(260.0, 360.0)
var _smooth_cursor: Vector2 = Vector2(260.0, 360.0)
var _mouse_active: bool = false
var _simulated_override: bool = false
var _cam_ctrl: EclipseCameraController = EclipseCameraController.new()
var _intro_ctrl: EclipseIntroController = EclipseIntroController.new()
var _eclipse_fx: EclipseFxController = null
var _confirm_overlay: Control = null
var _doorway_boost: float = 0.0
var _guardian_eye_boost: float = 0.0
var _intro_zoom_bias: float = 0.0
var _intro_torch_bias: float = 0.0
var _intro_eye_bias: float = 0.0

# Interactive horror menu animation states.
var _dolly_zoom: float = 0.0
var _dolly_shift: Vector2 = Vector2.ZERO
var _torch_intensity: float = 0.14
var _mummy_rise_y: float = 0.0
var _mummy_eye_boost: float = 0.28
var _mummy_recoil_x: float = 0.0
var _mummy_recoil_rot: float = 0.0
var _hunter_recoil_rot: float = 0.0
var _shake_amp: float = 0.0
var _weather_mode: int = WeatherMode.STORM_RAIN
var _weather_cycle_idx: int = 0
var _lightning_alpha: float = 0.0
var _starting_game: bool = false

var _gunshot_cooldown: float = 0.0
var _jumpscare_cooldown: float = 0.0
var _jumpscare_active: bool = false
var _gunshot_count: int = 0
var _jumpscare_count: int = 0
var _mummy_rise_count: int = 0
var _weather_shift_count: int = 0
var _dolly_tween: Tween = null
var _mummy_tween: Tween = null
var _hunter_tween: Tween = null
var _lunge_tween: Tween = null
var _weather_tween: Tween = null
var _fx_token: int = 0

var _settings_overlay: SettingsMenu = null
var _chapter_overlay: ChapterSelectOverlay = null
var _item_tweens: Dictionary = {}
var _item_visuals: Dictionary = {}

@onready var bg_clip: Control = $CanvasLayer/BgClip
@onready var bg_art: TextureRect = $CanvasLayer/BgClip/Layer0Sanctuary
@onready var doorway_torch: TextureRect = $CanvasLayer/BgClip/Layer0Sanctuary/DoorwayTorchGlow
@onready var sky_slot: Control = $CanvasLayer/BgClip/EclipseSkySlot
@onready var cloud_slot: Control = $CanvasLayer/BgClip/EclipseCloudSlot
@onready var mid_temple_slot: Control = $CanvasLayer/BgClip/EclipseMidTempleSlot
@onready var fog_slot: Control = $CanvasLayer/BgClip/EclipseFogSlot
@onready var layer1_atmo: Control = $CanvasLayer/BgClip/Layer1Atmosphere
@onready var shaft_a: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftA
@onready var shaft_b: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftB
@onready var far_rain: CPUParticles2D = $CanvasLayer/BgClip/Layer1Atmosphere/FarRainParticles
@onready var sand_particles: CPUParticles2D = $CanvasLayer/BgClip/Layer1Atmosphere/SandstormParticles
@onready var ember_particles: CPUParticles2D = $CanvasLayer/BgClip/Layer1Atmosphere/BloodEmberParticles
@onready var weather_tint: ColorRect = $CanvasLayer/BgClip/Layer1Atmosphere/WeatherTintRect
@onready var mummy_clip: Control = $CanvasLayer/BgClip/Layer2MummyClip
@onready var mummy_sprite: TextureRect = $CanvasLayer/BgClip/Layer2MummyClip/MummySprite
@onready var eye_l: TextureRect = $CanvasLayer/BgClip/Layer2MummyClip/MummySprite/EyeFlareL
@onready var eye_r: TextureRect = $CanvasLayer/BgClip/Layer2MummyClip/MummySprite/EyeFlareR
@onready var mummy_dust: CPUParticles2D = $CanvasLayer/BgClip/Layer2MummyClip/MummyRiseDust
@onready var mummy_sparks: CPUParticles2D = $CanvasLayer/BgClip/Layer2MummyClip/MummyHitSparks
@onready var layer2_jashu: TextureRect = $CanvasLayer/BgClip/Layer2JashuPillar
@onready var hunter_sprite: TextureRect = $CanvasLayer/BgClip/Layer3Hunter
@onready var muzzle_flash: TextureRect = $CanvasLayer/BgClip/Layer3Hunter/MuzzleFlash
@onready var bullet_tracer: ColorRect = $CanvasLayer/BgClip/BulletTracer
@onready var layer3_monolith: TextureRect = $CanvasLayer/BgClip/Layer3LeftMonolith
@onready var near_rain: CPUParticles2D = $CanvasLayer/BgClip/Layer3LeftMonolith/NearRainParticles
@onready var atmo_front_slot: Control = $CanvasLayer/BgClip/EclipseAtmoFrontSlot
@onready var mummy_lunge: TextureRect = $CanvasLayer/BgClip/MummyLungeOverlay
@onready var lunge_eye_l: TextureRect = $CanvasLayer/BgClip/MummyLungeOverlay/LungeEyeL
@onready var lunge_eye_r: TextureRect = $CanvasLayer/BgClip/MummyLungeOverlay/LungeEyeR
@onready var eye_slot: Control = $CanvasLayer/BgClip/EclipseEyeSlot
@onready var scrim_rect: TextureRect = $CanvasLayer/BgClip/ScrimGradient
@onready var vignette_rect: TextureRect = $CanvasLayer/BgClip/VignetteOverlay
@onready var blood_flash: ColorRect = $CanvasLayer/BgClip/BloodFlashRect
@onready var dust_particles: CPUParticles2D = $CanvasLayer/DustParticles
@onready var safe_area: MarginContainer = $CanvasLayer/SafeArea
@onready var menu_column: VBoxContainer = $CanvasLayer/SafeArea/MenuColumn
@onready var title_logo: TextureRect = $CanvasLayer/SafeArea/MenuColumn/TitleLogo
@onready var logo_fx_slot: Control = $CanvasLayer/SafeArea/MenuColumn/TitleLogo/EclipseLogoFxSlot
@onready var title_label: Label = $CanvasLayer/SafeArea/MenuColumn/TitleLabel
@onready var logo_divider: ColorRect = $CanvasLayer/SafeArea/MenuColumn/LogoDivider
@onready var tagline_label: Label = $CanvasLayer/SafeArea/MenuColumn/TaglineLabel
@onready var menu_list: VBoxContainer = $CanvasLayer/SafeArea/MenuColumn/MenuStack
@onready var btn_continue: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ContinueBtn
@onready var btn_new_game: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/NewGameBtn
@onready var btn_chapters: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ChaptersBtn
@onready var btn_settings: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/SettingsBtn
@onready var btn_exit: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ExitBtn
@onready var footer_label: Label = $CanvasLayer/FooterSafe/FooterLabel
@onready var transition_slot: Control = $CanvasLayer/EclipseTransitionSlot


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	EclipseAAATheme.apply_to(safe_area)
	EclipseAAATheme.style_header(title_label, 30, EclipseAAATheme.IVORY)
	title_label.text = GameManager.GAME_TITLE
	if ResourceLoader.exists(TITLE_LOGO_PATH):
		title_logo.texture = load(TITLE_LOGO_PATH) as Texture2D
		title_logo.visible = true
		title_label.visible = false
	else:
		title_logo.visible = false
		title_label.visible = true

	tagline_label.text = GameManager.TAGLINE.to_upper()
	tagline_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	tagline_label.add_theme_font_size_override("font_size", 11)
	logo_divider.color = Color(EclipseAAATheme.GOLD.r, EclipseAAATheme.GOLD.g, EclipseAAATheme.GOLD.b, 0.72)

	footer_label.text = "SEASON I  •  COMPATIBILITY BUILD"
	footer_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	footer_label.add_theme_font_size_override("font_size", 11)
	footer_label.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70, 0.56))

	_setup_horror_layers()
	_setup_eclipse_fx()
	_setup_fx_textures()
	_setup_scrim_and_vignette()
	_setup_dust_particles()
	_setup_menu_items()

	AudioManager.stop_all_ambience()
	AudioManager.play_music(AudioManager.MUSIC_TITLE, 0.8)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [btn_continue, btn_new_game, btn_chapters, btn_settings, btn_exit]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_column.offset_transform_enabled = true
	_apply_safe_areas()
	get_viewport().size_changed.connect(_apply_safe_areas)
	SaveManager.settings_changed.connect(_on_settings_changed)

	refresh_buttons()
	_apply_weather_visuals(WeatherMode.STORM_RAIN, false)
	var run_intro: bool = (DisplayServer.get_name() != "headless") and (not _intro_played_once)
	if run_intro:
		_intro_played_once = true
		_intro_ctrl.intro_finished.connect(_on_intro_finished)
	_intro_ctrl.begin(run_intro)
	_apply_parallax_transforms()

	btn_continue.pressed.connect(_on_continue_pressed)
	btn_new_game.pressed.connect(_on_new_game_pressed)
	btn_chapters.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_chapter_select()
	)
	btn_settings.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		_open_settings()
	)
	btn_exit.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		get_tree().quit(0)
	)


func _exit_tree() -> void:
	_fx_token += 1
	for k: Variant in _item_tweens.keys():
		var tw: Tween = _item_tweens[k] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_item_tweens.clear()
	for t: Tween in [_dolly_tween, _mummy_tween, _hunter_tween, _lunge_tween, _weather_tween]:
		if t != null and t.is_valid():
			t.kill()
	_dolly_tween = null
	_mummy_tween = null
	_hunter_tween = null
	_lunge_tween = null
	_weather_tween = null
	AudioManager.set_rain_ambience(false)
	if _intro_ctrl.intro_finished.is_connected(_on_intro_finished):
		_intro_ctrl.intro_finished.disconnect(_on_intro_finished)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_areas):
		vp.size_changed.disconnect(_apply_safe_areas)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_cam_ctrl.on_mouse_motion((event as InputEventMouseMotion).position)
		_mouse_active = true
		_simulated_override = false
		_cursor_screen = (event as InputEventMouseMotion).position


func _unhandled_input(event: InputEvent) -> void:
	if _intro_ctrl.active:
		var skip_now: bool = false
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			skip_now = true
		elif event is InputEventKey:
			var ke: InputEventKey = event as InputEventKey
			if ke.pressed and not ke.echo and ke.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]:
				skip_now = true
		if skip_now:
			_intro_ctrl.skip()
			get_viewport().set_input_as_handled()
			return
	if _confirm_overlay != null and _confirm_overlay.visible:
		if event is InputEventKey:
			var ke2: InputEventKey = event as InputEventKey
			if ke2.pressed and not ke2.echo and ke2.keycode == KEY_ESCAPE:
				dismiss_new_game_confirm()
				get_viewport().set_input_as_handled()


func get_eclipse_fx() -> EclipseFxController:
	return _eclipse_fx


func get_intro_controller() -> EclipseIntroController:
	return _intro_ctrl


func is_new_game_confirm_visible() -> bool:
	return _confirm_overlay != null and is_instance_valid(_confirm_overlay) and _confirm_overlay.visible


func set_simulated_cursor_norm(norm_xy: Vector2) -> void:
	_simulated_override = true
	_target_mx = clampf(norm_xy.x, -1.0, 1.0)
	_target_my = clampf(norm_xy.y, -1.0, 1.0)
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	_cursor_screen = vp_size * 0.5 + Vector2(_target_mx * vp_size.x * 0.5, _target_my * vp_size.y * 0.5)
	_cam_ctrl.set_simulated_norm(norm_xy, vp_size)


func get_layer_offset(layer_idx: int) -> Vector2:
	match layer_idx:
		0: return bg_art.offset_transform_position
		1: return layer1_atmo.offset_transform_position
		2: return mummy_clip.offset_transform_position
		3: return layer3_monolith.offset_transform_position
		4: return menu_column.offset_transform_position
		5: return hunter_sprite.offset_transform_position
		_: return Vector2.ZERO


func get_weather_mode() -> int:
	return _weather_mode


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_time += dt
	_gunshot_cooldown = maxf(0.0, _gunshot_cooldown - dt)
	_jumpscare_cooldown = maxf(0.0, _jumpscare_cooldown - dt)
	_shake_amp = maxf(0.0, _shake_amp - dt * 28.0)
	_lightning_alpha = maxf(0.0, _lightning_alpha - dt * 3.6)

	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var kb_ok: bool = _settings_overlay == null and _chapter_overlay == null and not is_new_game_confirm_visible()
	_cam_ctrl.step(dt, _time, vp_size, kb_ok)
	_mx = _cam_ctrl.mx
	_my = _cam_ctrl.my
	_target_mx = _cam_ctrl.target_mx
	_target_my = _cam_ctrl.target_my
	_smooth_cursor = _cam_ctrl.smooth_cursor

	var intro_state: Dictionary = _intro_ctrl.step(dt)
	_intro_zoom_bias = float(intro_state["zoom_bias"])
	_intro_torch_bias = float(intro_state["torch_boost"])
	_intro_eye_bias = float(intro_state["eye_pulse"])
	if _eclipse_fx != null:
		_eclipse_fx.set_intro_veil(float(intro_state["veil_alpha"]), float(intro_state["veil_time"]))
		_eclipse_fx.set_doorway_boost(maxf(_doorway_boost, _intro_torch_bias))
		_eclipse_fx.set_guardian_pulse(maxf(_guardian_eye_boost, _intro_eye_bias))
		_eclipse_fx.step(dt)

	if _intro_ctrl.active:
		menu_list.modulate.a = float(intro_state["menu_alpha"])
		title_logo.modulate.a = float(intro_state["logo_alpha"])
		title_label.modulate.a = float(intro_state["logo_alpha"])
		footer_label.text = "CLICK OR PRESS SPACE TO SKIP INTRO"
	else:
		menu_list.modulate.a = 1.0
		if title_logo.visible:
			title_logo.modulate.a = 0.94 + 0.06 * sin(_time * 1.05)
		else:
			title_label.modulate.a = 1.0
		if footer_label.text != "SEASON I  •  COMPATIBILITY BUILD":
			footer_label.text = "SEASON I  •  COMPATIBILITY BUILD"

	_apply_parallax_transforms()
	_update_visual_pulses()


func _on_intro_finished() -> void:
	if _eclipse_fx != null:
		_eclipse_fx.set_intro_veil(0.0, 0.0)
	menu_list.modulate.a = 1.0
	title_logo.modulate.a = 1.0
	title_label.modulate.a = 1.0
	footer_label.text = "SEASON I  •  COMPATIBILITY BUILD"


func _apply_parallax_transforms() -> void:
	var shake := Vector2.ZERO
	if _shake_amp > 0.1:
		shake = Vector2(sin(_time * 73.0) * _shake_amp, cos(_time * 89.0) * _shake_amp * 0.72)

	# Layered parallax depth multipliers:
	# Eclipse: 0.08x | Ruins BG & Mid Temple: 0.20x | Fog: 0.48x | Mummy: 0.65x | Hunter: 0.90x | Arch: 1.40x
	var base_pan_x: float = 42.0
	var base_pan_y: float = 18.0
	var z: float = _dolly_zoom + _intro_zoom_bias

	var s0: float = L0_BASE_SCALE + z + sin(_time * 0.14) * 0.006
	var p0: Vector2 = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_BG, -_my * base_pan_y * EclipseCameraController.MULT_BG) + _dolly_shift + shake
	bg_art.offset_transform_scale = Vector2(s0, s0)
	bg_art.offset_transform_position = p0

	sky_slot.offset_transform_scale = Vector2(L0_BASE_SCALE + z * 0.45, L0_BASE_SCALE + z * 0.45)
	sky_slot.offset_transform_position = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_ECLIPSE, -_my * base_pan_y * EclipseCameraController.MULT_ECLIPSE) + _dolly_shift * 0.35 + shake * 0.4

	cloud_slot.offset_transform_scale = Vector2(1.06 + z * 0.55, 1.06 + z * 0.55)
	cloud_slot.offset_transform_position = Vector2(-_mx * base_pan_x * 0.14, -_my * base_pan_y * 0.14) + _dolly_shift * 0.55 + shake * 0.5

	# Lock temple torches, doorway glow, scarab crest, and wall hieroglyphs tightly to Layer0Sanctuary.
	mid_temple_slot.offset_transform_scale = Vector2(s0, s0)
	mid_temple_slot.offset_transform_position = p0

	fog_slot.offset_transform_scale = Vector2(1.05 + z * 0.7, 1.05 + z * 0.7)
	fog_slot.offset_transform_position = Vector2(-_mx * base_pan_x * 0.48, -_my * base_pan_y * 0.48) + shake * 0.65

	layer1_atmo.offset_transform_scale = Vector2(1.04 + z * 0.6, 1.04 + z * 0.6)
	layer1_atmo.offset_transform_position = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_ATMO, -_my * base_pan_y * EclipseCameraController.MULT_ATMO) + shake * 0.7

	var m_scale: float = 1.0 + z * 0.95
	mummy_clip.offset_transform_scale = Vector2(m_scale, m_scale)
	mummy_clip.offset_transform_position = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_MUMMY, -_my * base_pan_y * EclipseCameraController.MULT_MUMMY) + _dolly_shift * 0.7 + shake

	var sway: float = sin(_time * 1.7) * 0.006
	mummy_sprite.offset_transform_scale = Vector2(1.0 - sway * 0.4, 1.0 + sway)
	mummy_sprite.offset_transform_position = Vector2(_mummy_recoil_x, _mummy_rise_y)
	mummy_sprite.rotation = _mummy_recoil_rot

	var h_scale: float = 1.0 + z * 1.15
	hunter_sprite.offset_transform_scale = Vector2(h_scale, h_scale)
	hunter_sprite.offset_transform_position = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_HUNTER, -_my * base_pan_y * EclipseCameraController.MULT_HUNTER) + Vector2(-z * 110.0, z * 45.0) + shake * 0.9
	hunter_sprite.rotation = _hunter_recoil_rot

	var s3: float = L3_ARCH_BASE_SCALE + z * 1.35
	layer3_monolith.offset_transform_scale = Vector2(s3, s3)
	layer3_monolith.offset_transform_position = Vector2(-_mx * base_pan_x * EclipseCameraController.MULT_FG_ARCH, -_my * base_pan_y * EclipseCameraController.MULT_FG_ARCH) + Vector2(-z * 180.0, 0.0) + shake * 1.15

	atmo_front_slot.offset_transform_scale = Vector2(1.04 + z * 1.0, 1.04 + z * 1.0)
	atmo_front_slot.offset_transform_position = Vector2(-_mx * base_pan_x * 1.0, -_my * base_pan_y * 1.0) + shake * 0.8

	eye_slot.offset_transform_position = shake * 1.2

	if _jumpscare_active and mummy_lunge.visible:
		mummy_lunge.offset_transform_position = shake * 1.35

	menu_column.offset_transform_position = Vector2(_mx * 4.0, _my * 2.0) + shake * 0.25


func _update_visual_pulses() -> void:
	var shaft_pulse: float = 0.19 + 0.05 * sin(_time * TAU * 0.35)
	shaft_a.modulate.a = clampf(shaft_pulse + _lightning_alpha * 0.65, 0.05, 0.72)
	shaft_b.modulate.a = clampf(shaft_pulse * 0.80 + _lightning_alpha * 0.50, 0.05, 0.62)

	# Flickering doorway torchlight glows warm when hovering NEW GAME.
	var flicker: float = 0.78 + 0.22 * sin(_time * 17.0) * sin(_time * 6.3)
	doorway_torch.modulate.a = clampf(_torch_intensity * flicker, 0.08, 0.95)

	# Mummy glowing amber eye flares ignite when rising or lunging.
	var eye_flick: float = 0.88 + 0.12 * sin(_time * 9.5)
	var ea: float = clampf(_mummy_eye_boost * eye_flick, 0.12, 1.0)
	var escale: float = lerpf(0.85, 1.85, clampf(_mummy_eye_boost, 0.0, 1.0))
	for ef: TextureRect in [eye_l, eye_r, lunge_eye_l, lunge_eye_r]:
		ef.modulate.a = ea
		ef.pivot_offset = ef.size * 0.5
		ef.scale = Vector2(escale, escale)

	# Cursor relic-light reveal on left shadowed ruins arch.
	var l3_mat: ShaderMaterial = layer3_monolith.material as ShaderMaterial
	if l3_mat != null and layer3_monolith.size.x > 1.0 and layer3_monolith.size.y > 1.0:
		var s3: float = maxf(0.1, layer3_monolith.offset_transform_scale.x)
		var p3: Vector2 = layer3_monolith.offset_transform_position
		var local_px: Vector2 = (_smooth_cursor - (layer3_monolith.size * 0.5 + p3)) / s3 + layer3_monolith.size * 0.5
		l3_mat.set_shader_parameter("cursor_uv", Vector2(local_px.x / layer3_monolith.size.x, local_px.y / layer3_monolith.size.y))
		l3_mat.set_shader_parameter("layer_size_px", layer3_monolith.size * s3)


func _load_first_tex(paths: Array[String]) -> Texture2D:
	for p: String in paths:
		if ResourceLoader.exists(p):
			return load(p) as Texture2D
	return null


func _make_atlas_fallback(sheet_path: String, cell_size: int) -> Texture2D:
	if not ResourceLoader.exists(sheet_path):
		return null
	var at := AtlasTexture.new()
	at.atlas = load(sheet_path) as Texture2D
	at.region = Rect2(0, 0, cell_size, cell_size)
	return at


func _setup_horror_layers() -> void:
	# Layer 0: Eclipse Ruins Courtyard BG (0.2x parallax).
	var bg_list: Array[String] = [MENU_RUINS_BG_PATH]
	bg_list.append_array(BG_FALLBACKS)
	bg_art.texture = _load_first_tex(bg_list)
	bg_art.offset_transform_enabled = true
	bg_art.offset_transform_pivot_ratio = Vector2(0.715, 0.55)
	bg_art.offset_transform_scale = Vector2(L0_BASE_SCALE, L0_BASE_SCALE)
	layer1_atmo.offset_transform_enabled = true
	layer1_atmo.offset_transform_pivot_ratio = Vector2(0.5, 0.5)

	# Layer 2: Cursed Mummy (0.65x parallax) clipped cleanly along courtyard floor line.
	var m_tex: Texture2D = null
	if ResourceLoader.exists(MENU_MUMMY_PATH):
		m_tex = load(MENU_MUMMY_PATH) as Texture2D
	else:
		m_tex = _make_atlas_fallback(MUMMY_FALLBACK_SHEET, 320)
		mummy_sprite.modulate = Color(0.72, 0.68, 0.62, 1.0)
	mummy_sprite.texture = m_tex
	mummy_lunge.texture = m_tex
	mummy_clip.offset_transform_enabled = true
	mummy_clip.offset_transform_pivot_ratio = Vector2(0.55, 0.90)
	mummy_sprite.offset_transform_enabled = true
	mummy_sprite.offset_transform_pivot_ratio = Vector2(0.5, 0.92)
	mummy_sprite.pivot_offset = Vector2(220.0, 420.0)
	mummy_lunge.offset_transform_enabled = true
	mummy_lunge.pivot_offset = Vector2(260.0, 260.0)

	# Layer 3: Rear-view explorer aiming revolver straight at Mummy (0.9x parallax).
	var h_tex: Texture2D = null
	if ResourceLoader.exists(MENU_HUNTER_PATH):
		h_tex = load(MENU_HUNTER_PATH) as Texture2D
	else:
		h_tex = _make_atlas_fallback(HUNTER_FALLBACK_SHEET, 256)
		hunter_sprite.modulate = Color(0.32, 0.34, 0.40, 1.0)
	hunter_sprite.texture = h_tex
	hunter_sprite.offset_transform_enabled = true
	hunter_sprite.offset_transform_pivot_ratio = Vector2(0.45, 0.95)
	hunter_sprite.pivot_offset = Vector2(140.0, 420.0)

	# Layer 4: Foreground shadowed left temple arch framing (1.4x parallax, soft feathered right edge).
	var arch_img := Image.create(512, 288, false, Image.FORMAT_RGBA8)
	for y: int in 288:
		var vy: float = float(y) / 287.0
		var arch_curve: float = 0.28 + 0.055 * pow(maxf(0.0, 1.0 - vy * 1.4), 1.6)
		for x: int in 512:
			var ux: float = float(x) / 511.0
			var edge_noise: float = sin(vy * 21.0) * 0.012 + cos(vy * 47.0) * 0.006
			var t: float = clampf((arch_curve + edge_noise - ux) / 0.14, 0.0, 1.0)
			var a: float = t * t * (3.0 - 2.0 * t) * 0.92
			var col_val: float = 0.025 + 0.025 * (1.0 - vy) + sin(vy * 60.0 + ux * 40.0) * 0.006
			arch_img.set_pixel(x, y, Color(col_val, col_val * 0.95, col_val * 1.1, a))
	layer3_monolith.texture = ImageTexture.create_from_image(arch_img)
	layer3_monolith.visible = true
	layer3_monolith.offset_transform_enabled = true
	layer3_monolith.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	layer3_monolith.offset_transform_scale = Vector2(L3_ARCH_BASE_SCALE, L3_ARCH_BASE_SCALE)


func _setup_eclipse_fx() -> void:
	for ctrl: Control in [sky_slot, cloud_slot, mid_temple_slot, fog_slot, atmo_front_slot, eye_slot]:
		ctrl.offset_transform_enabled = true
	sky_slot.offset_transform_pivot_ratio = Vector2(0.46, 0.14)
	cloud_slot.offset_transform_pivot_ratio = Vector2(0.5, 0.25)
	mid_temple_slot.offset_transform_pivot_ratio = Vector2(0.715, 0.55)
	fog_slot.offset_transform_pivot_ratio = Vector2(0.5, 0.85)
	atmo_front_slot.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	eye_slot.offset_transform_pivot_ratio = Vector2(0.5, 0.5)

	_eclipse_fx = EclipseFxController.new()
	_eclipse_fx.name = "EclipseFxController"
	add_child(_eclipse_fx)
	_eclipse_fx.setup({
		"sky_back": sky_slot,
		"sky_clouds": cloud_slot,
		"mid_temple": mid_temple_slot,
		"mid_fog": fog_slot,
		"atmo_front": atmo_front_slot,
		"eye_overlay": eye_slot,
		"logo_fx": logo_fx_slot,
		"transition_top": transition_slot,
	})


func _make_radial_tex(c0: Color, c1: Color, c2: Color, sz: int = 64) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	g.colors = PackedColorArray([c0, c1, c2])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = sz
	t.height = sz
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _setup_fx_textures() -> void:
	# Soft additive eclipse beams.
	var beam_img := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	for y: int in 128:
		var v: float = float(y) / 127.0
		var v_fade: float = sin(v * PI) * pow(1.0 - v * 0.55, 0.7)
		for x: int in 64:
			var u: float = float(x) / 63.0
			var h_fade: float = pow(sin(u * PI), 2.2)
			beam_img.set_pixel(x, y, Color(0.96, 0.84, 0.54, clampf(h_fade * v_fade * 0.72, 0.0, 1.0)))
	var beam_tex := ImageTexture.create_from_image(beam_img)
	shaft_a.texture = beam_tex
	shaft_b.texture = beam_tex

	# Doorway warm torchlight bloom.
	doorway_torch.texture = _make_radial_tex(
		Color(1.0, 0.70, 0.24, 0.92),
		Color(0.95, 0.42, 0.12, 0.42),
		Color(0.90, 0.25, 0.05, 0.0),
		96
	)

	# Glowing amber eye flares.
	var eye_tex := _make_radial_tex(
		Color(1.0, 0.96, 0.72, 1.0),
		Color(1.0, 0.58, 0.10, 0.75),
		Color(0.95, 0.24, 0.02, 0.0),
		48
	)
	for ef: TextureRect in [eye_l, eye_r, lunge_eye_l, lunge_eye_r]:
		ef.texture = eye_tex

	# Revolver muzzle flash bloom.
	muzzle_flash.texture = _make_radial_tex(
		Color(1.0, 0.98, 0.82, 1.0),
		Color(1.0, 0.74, 0.22, 0.80),
		Color(1.0, 0.36, 0.05, 0.0),
		64
	)

	# Rain, sandstorm, ember & dust particle textures.
	var streak_img := Image.create(3, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		var a: float = sin(float(y) / 31.0 * PI)
		streak_img.set_pixel(0, y, Color(0.72, 0.82, 0.94, a * 0.16))
		streak_img.set_pixel(1, y, Color(0.84, 0.91, 1.0, a * 0.42))
		streak_img.set_pixel(2, y, Color(0.72, 0.82, 0.94, a * 0.16))
	var streak_tex := ImageTexture.create_from_image(streak_img)
	far_rain.texture = streak_tex
	near_rain.texture = streak_tex
	far_rain.emitting = true
	near_rain.emitting = true

	var sand_img := Image.create(24, 6, false, Image.FORMAT_RGBA8)
	for y: int in 6:
		var vy: float = sin(float(y) / 5.0 * PI)
		for x: int in 24:
			var vx: float = sin(float(x) / 23.0 * PI)
			sand_img.set_pixel(x, y, Color(0.92, 0.72, 0.38, vx * vy * 0.58))
	sand_particles.texture = ImageTexture.create_from_image(sand_img)

	ember_particles.texture = _make_radial_tex(
		Color(1.0, 0.42, 0.18, 0.95),
		Color(0.86, 0.14, 0.10, 0.50),
		Color(0.55, 0.04, 0.04, 0.0),
		24
	)
	mummy_dust.texture = _make_radial_tex(
		Color(0.76, 0.64, 0.46, 0.56),
		Color(0.54, 0.44, 0.32, 0.28),
		Color(0.32, 0.26, 0.18, 0.0),
		48
	)
	mummy_sparks.texture = _make_radial_tex(
		Color(1.0, 0.95, 0.65, 1.0),
		Color(1.0, 0.62, 0.18, 0.65),
		Color(1.0, 0.25, 0.05, 0.0),
		20
	)


func _setup_scrim_and_vignette() -> void:
	var scrim_grad := Gradient.new()
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.28, 0.46, 0.72, 1.0])
	scrim_grad.colors = PackedColorArray([
		Color(0.02, 0.025, 0.04, 0.76),
		Color(0.02, 0.025, 0.04, 0.52),
		Color(0.025, 0.03, 0.045, 0.16),
		Color(0.025, 0.03, 0.045, 0.02),
		Color(0.02, 0.025, 0.04, 0.16),
	])
	var scrim_tex := GradientTexture2D.new()
	scrim_tex.gradient = scrim_grad
	scrim_tex.width = 256
	scrim_tex.height = 4
	scrim_tex.fill_from = Vector2(0.0, 0.5)
	scrim_tex.fill_to = Vector2(1.0, 0.5)
	scrim_rect.texture = scrim_tex

	var vig_grad := Gradient.new()
	vig_grad.offsets = PackedFloat32Array([0.0, 0.60, 1.0])
	vig_grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.04, 0.03, 0.02, 0.16),
		Color(0.015, 0.018, 0.028, 0.72),
	])
	var vig_tex := GradientTexture2D.new()
	vig_tex.gradient = vig_grad
	vig_tex.width = 256
	vig_tex.height = 256
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.60, 0.48)
	vig_tex.fill_to = Vector2(1.2, 1.2)
	vignette_rect.texture = vig_tex


func _setup_dust_particles() -> void:
	dust_particles.texture = _make_radial_tex(
		Color(1.0, 0.88, 0.58, 0.90),
		Color(0.86, 0.68, 0.34, 0.38),
		Color(0.78, 0.62, 0.28, 0.0),
		24
	)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
	fade.colors = PackedColorArray([
		Color(1.0, 0.90, 0.66, 0.0),
		Color(1.0, 0.90, 0.66, 0.62),
		Color(0.92, 0.76, 0.46, 0.45),
		Color(0.92, 0.76, 0.46, 0.0),
	])
	dust_particles.color_ramp = fade
	dust_particles.emitting = true


func _setup_menu_items() -> void:
	var hover_grad := Gradient.new()
	hover_grad.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	hover_grad.colors = PackedColorArray([
		Color(0.784, 0.643, 0.365, 0.24),
		Color(0.784, 0.643, 0.365, 0.08),
		Color(0.784, 0.643, 0.365, 0.0),
	])
	var hover_tex := GradientTexture2D.new()
	hover_tex.gradient = hover_grad
	hover_tex.width = 256
	hover_tex.height = 4
	hover_tex.fill_from = Vector2(0.0, 0.5)
	hover_tex.fill_to = Vector2(1.0, 0.5)

	var entries: Array = [
		[btn_continue, "CONTINUE"],
		[btn_new_game, "NEW GAME"],
		[btn_chapters, "CHAPTERS"],
		[btn_settings, "SETTINGS"],
		[btn_exit, "QUIT"],
	]
	for item: Array in entries:
		var btn: Button = item[0] as Button
		var caption: String = str(item[1])
		btn.text = ""
		btn.flat = true
		btn.custom_minimum_size = Vector2(360.0, 52.0 if btn == btn_continue else 44.0)
		btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())

		var bg_wash := TextureRect.new()
		bg_wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_wash.texture = hover_tex
		bg_wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_wash.modulate.a = 0.0
		bg_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(bg_wash)

		var accent_bar := ColorRect.new()
		accent_bar.color = EclipseAAATheme.GOLD_BRIGHT
		accent_bar.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		accent_bar.offset_right = 2.0
		accent_bar.offset_top = 6.0
		accent_bar.offset_bottom = -6.0
		accent_bar.modulate.a = 0.0
		accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(accent_bar)

		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 14.0
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(row)

		var glyph := Label.new()
		glyph.text = "◆"
		glyph.add_theme_font_size_override("font_size", 11)
		glyph.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
		glyph.modulate.a = 0.0
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(glyph)

		var text_col := VBoxContainer.new()
		text_col.alignment = BoxContainer.ALIGNMENT_CENTER
		text_col.add_theme_constant_override("separation", 1)
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(text_col)

		var main_lbl := Label.new()
		main_lbl.text = EclipseAAATheme.format_tracked(caption)
		EclipseAAATheme.style_header(main_lbl, 20, Color.WHITE)
		main_lbl.self_modulate = EclipseAAATheme.PARCHMENT
		main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(main_lbl)

		var sub_lbl: Label = null
		if btn == btn_continue:
			sub_lbl = Label.new()
			sub_lbl.name = "ContinueSub"
			sub_lbl.add_theme_font_size_override("font_size", 11)
			sub_lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
			sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			text_col.add_child(sub_lbl)

		_item_visuals[btn] = {
			"row": row,
			"accent": accent_bar,
			"glyph": glyph,
			"wash": bg_wash,
			"label": main_lbl,
			"sub": sub_lbl,
		}

		btn.mouse_entered.connect(func() -> void: _on_item_hover(btn, true))
		btn.mouse_exited.connect(func() -> void: _on_item_hover(btn, false))
		btn.focus_entered.connect(func() -> void: _on_item_hover(btn, true))
		btn.focus_exited.connect(func() -> void: _on_item_hover(btn, false))


func _on_item_hover(btn: Button, hovered: bool) -> void:
	_animate_menu_item(btn, hovered)
	if _starting_game:
		return
	if btn == btn_new_game:
		_trigger_new_game_dolly(0.15 if hovered else 0.0, 0.90 if hovered else 0.14)
	elif btn == btn_continue:
		if hovered:
			_trigger_continue_gunshot()
	elif btn == btn_settings:
		_trigger_settings_mummy_rise(hovered)
	elif btn == btn_chapters:
		if hovered:
			_weather_cycle_idx = (_weather_cycle_idx + 1) % 3
			_weather_shift_count += 1
			_apply_weather_visuals(_weather_cycle_idx, true)
	elif btn == btn_exit:
		if hovered:
			_trigger_quit_jumpscare()
		else:
			_retreat_jumpscare()


func _trigger_new_game_dolly(target_zoom: float, torch_val: float, dur: float = 0.65) -> void:
	if _dolly_tween != null and _dolly_tween.is_valid():
		_dolly_tween.kill()
	_dolly_tween = create_tween()
	_dolly_tween.set_ignore_time_scale(true)
	_dolly_tween.set_parallel(true)
	var shift := Vector2(-target_zoom * 145.0, -target_zoom * 22.0)
	_dolly_tween.tween_property(self, "_dolly_zoom", target_zoom, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_dolly_tween.tween_property(self, "_dolly_shift", shift, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_dolly_tween.tween_property(self, "_torch_intensity", torch_val, dur * 0.8)
	_dolly_tween.tween_property(self, "_doorway_boost", 1.0 if target_zoom > 0.05 else 0.0, dur * 0.8)


func _on_continue_pressed() -> void:
	if _starting_game:
		return
	_starting_game = true
	AudioManager.play_sfx(&"ui_click", 0.04)
	AudioManager.play_sfx(&"stone_recall_chime", 0.02, -4.0)
	if _eclipse_fx != null and DisplayServer.get_name() != "headless":
		_eclipse_fx.play_transition(&"temple_door", func() -> void:
			GameManager.continue_game()
		)
	else:
		GameManager.continue_game()


func _on_new_game_pressed() -> void:
	if _starting_game:
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	if SaveManager.has_campaign_progress():
		_show_new_game_confirm()
		return
	_begin_new_game_transition()


func _show_new_game_confirm() -> void:
	if _confirm_overlay == null:
		_build_new_game_confirm_dialog()
	_confirm_overlay.visible = true
	var panel: PanelContainer = _confirm_overlay.find_child("ConfirmPanel", true, false) as PanelContainer
	if panel != null:
		EclipseAAATheme.animate_modal_open(panel)


func dismiss_new_game_confirm() -> void:
	if _confirm_overlay != null and is_instance_valid(_confirm_overlay):
		AudioManager.play_sfx(&"ui_click", 0.04)
		_confirm_overlay.visible = false


func confirm_new_game_overwrite() -> void:
	if _confirm_overlay != null and is_instance_valid(_confirm_overlay):
		_confirm_overlay.visible = false
	_begin_new_game_transition()


func _build_new_game_confirm_dialog() -> void:
	var overlay := Control.new()
	overlay.name = "NewGameConfirmOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	EclipseAAATheme.apply_to(overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.025, 0.04, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.name = "ConfirmPanel"
	panel.custom_minimum_size = Vector2(460.0, 0.0)
	panel.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD, 2, 30.0, 24.0, EclipseAAATheme.OBSIDIAN_SOLID))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = EclipseAAATheme.format_tracked("START NEW GAME")
	EclipseAAATheme.style_header(hdr, 20, EclipseAAATheme.GOLD_BRIGHT)
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(hdr)

	vb.add_child(EclipseAAATheme.make_gold_divider(0.0, 0.65))

	var body := Label.new()
	body.text = "This will overwrite your current campaign progress."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	vb.add_child(body)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	var cancel_btn := Button.new()
	cancel_btn.name = "CancelOverwriteBtn"
	cancel_btn.text = EclipseAAATheme.format_tracked("CANCEL")
	cancel_btn.custom_minimum_size = Vector2(150.0, 42.0)
	cancel_btn.pressed.connect(dismiss_new_game_confirm)
	row.add_child(cancel_btn)

	var ok_btn := Button.new()
	ok_btn.name = "ConfirmOverwriteBtn"
	ok_btn.text = EclipseAAATheme.format_tracked("OVERWRITE")
	ok_btn.custom_minimum_size = Vector2(160.0, 42.0)
	EclipseAAATheme.style_danger_button(ok_btn)
	ok_btn.pressed.connect(confirm_new_game_overwrite)
	row.add_child(ok_btn)

	$CanvasLayer.add_child(overlay)
	_confirm_overlay = overlay


func _begin_new_game_transition() -> void:
	if _starting_game:
		return
	_starting_game = true
	AudioManager.play_sfx(&"stone_recall_chime", 0.02, -3.0)
	_trigger_new_game_dolly(0.28, 1.0, 0.42)
	if _eclipse_fx != null and DisplayServer.get_name() != "headless":
		_eclipse_fx.play_transition(&"temple_door", func() -> void:
			GameManager.start_new_game()
		)
	else:
		var my_tok: int = _fx_token
		await get_tree().create_timer(0.38, true, false, true).timeout
		if my_tok == _fx_token and is_inside_tree():
			GameManager.start_new_game()


func _trigger_continue_gunshot() -> void:
	if _gunshot_cooldown > 0.0:
		return
	_gunshot_cooldown = GUNSHOT_COOLDOWN_SEC
	_gunshot_count += 1
	AudioManager.play_sfx(&"menu_gunshot", 0.04, -1.5)
	_shake_amp = maxf(_shake_amp, 6.5)

	# Compute live tracer line from Hunter barrel tip straight to Mummy chest.
	var barrel_px: Vector2 = hunter_sprite.global_position + Vector2(hunter_sprite.size.x * 0.96, hunter_sprite.size.y * 0.14)
	var chest_px: Vector2 = mummy_sprite.global_position + Vector2(mummy_sprite.size.x * 0.48, mummy_sprite.size.y * 0.44)
	var diff: Vector2 = chest_px - barrel_px
	bullet_tracer.position = barrel_px
	bullet_tracer.size = Vector2(maxf(40.0, diff.length()), 3.5)
	bullet_tracer.pivot_offset = Vector2(0.0, 1.75)
	bullet_tracer.rotation = diff.angle()
	bullet_tracer.visible = true
	bullet_tracer.modulate.a = 1.0
	muzzle_flash.visible = true
	muzzle_flash.modulate.a = 1.0
	mummy_sparks.restart()

	if _hunter_tween != null and _hunter_tween.is_valid():
		_hunter_tween.kill()
	_hunter_tween = create_tween()
	_hunter_tween.set_ignore_time_scale(true)
	_hunter_tween.set_parallel(true)
	_hunter_recoil_rot = -0.095
	_mummy_recoil_x = 26.0
	_mummy_recoil_rot = 0.075
	_hunter_tween.tween_property(self, "_hunter_recoil_rot", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hunter_tween.tween_property(self, "_mummy_recoil_x", 0.0, 0.34).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_hunter_tween.tween_property(self, "_mummy_recoil_rot", 0.0, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_hunter_tween.tween_property(muzzle_flash, "modulate:a", 0.0, 0.09)
	_hunter_tween.tween_property(bullet_tracer, "modulate:a", 0.0, 0.08)
	_hunter_tween.chain().tween_callback(func() -> void:
		muzzle_flash.visible = false
		bullet_tracer.visible = false
	)


func _trigger_settings_mummy_rise(hovered: bool) -> void:
	if _mummy_tween != null and _mummy_tween.is_valid():
		_mummy_tween.kill()
	_mummy_tween = create_tween()
	_mummy_tween.set_ignore_time_scale(true)
	_mummy_tween.set_parallel(true)
	if hovered:
		_mummy_rise_count += 1
		AudioManager.play_sfx(&"menu_mummy_rise", 0.03, -2.5)
		_shake_amp = maxf(_shake_amp, 4.5)
		mummy_dust.emitting = true
		# Start clipped deep inside courtyard floor, then rise menacingly to full height + ignite amber eyes.
		_mummy_rise_y = 220.0
		_mummy_tween.tween_property(self, "_mummy_rise_y", -18.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_mummy_tween.tween_property(self, "_mummy_eye_boost", 1.0, 0.55)
	else:
		mummy_dust.emitting = false
		_mummy_tween.tween_property(self, "_mummy_rise_y", 0.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_mummy_tween.tween_property(self, "_mummy_eye_boost", 0.28, 0.45)


func _apply_weather_visuals(mode: int, animate: bool) -> void:
	_weather_mode = mode
	if _eclipse_fx != null:
		_eclipse_fx.set_weather_mode(mode)
	AudioManager.set_rain_ambience(mode == WeatherMode.STORM_RAIN and DisplayServer.get_name() != "headless")
	var target_tint := Color(0.10, 0.16, 0.26, 0.10)
	match mode:
		WeatherMode.STORM_RAIN:
			far_rain.emitting = true
			near_rain.emitting = true
			sand_particles.emitting = false
			ember_particles.emitting = false
			target_tint = Color(0.10, 0.18, 0.30, 0.12)
			if animate:
				_lightning_alpha = 0.88
		WeatherMode.SANDSTORM:
			far_rain.emitting = false
			near_rain.emitting = false
			sand_particles.emitting = true
			ember_particles.emitting = false
			target_tint = Color(0.76, 0.52, 0.18, 0.24)
		WeatherMode.BLOOD_ECLIPSE:
			far_rain.emitting = false
			near_rain.emitting = false
			sand_particles.emitting = false
			ember_particles.emitting = true
			target_tint = Color(0.68, 0.08, 0.08, 0.28)
	if not animate:
		weather_tint.color = target_tint
		return
	if _weather_tween != null and _weather_tween.is_valid():
		_weather_tween.kill()
	_weather_tween = create_tween()
	_weather_tween.set_ignore_time_scale(true)
	_weather_tween.tween_property(weather_tint, "color", target_tint, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _trigger_quit_jumpscare() -> void:
	if _jumpscare_cooldown > 0.0 or _jumpscare_active:
		return
	_jumpscare_cooldown = JUMPSCARE_COOLDOWN_SEC
	_jumpscare_active = true
	_jumpscare_count += 1
	var my_tok: int = _fx_token
	# Brief 0.08 s tension drop before explosive lunge!
	await get_tree().create_timer(0.08, true, false, true).timeout
	if my_tok != _fx_token or not is_inside_tree() or not _jumpscare_active:
		return
	AudioManager.play_sfx(&"menu_mummy_scream", 0.03, -0.5)
	_shake_amp = 14.0
	_mummy_eye_boost = 1.0
	_guardian_eye_boost = 0.72
	mummy_sprite.visible = false
	mummy_lunge.visible = true
	mummy_lunge.scale = Vector2(1.0, 1.0)
	mummy_lunge.position = Vector2(680.0, 110.0)
	blood_flash.color.a = 0.44
	if _lunge_tween != null and _lunge_tween.is_valid():
		_lunge_tween.kill()
	_lunge_tween = create_tween()
	_lunge_tween.set_ignore_time_scale(true)
	_lunge_tween.set_parallel(true)
	_lunge_tween.tween_property(mummy_lunge, "scale", Vector2(2.75, 2.75), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_lunge_tween.tween_property(mummy_lunge, "position", Vector2(390.0, 42.0), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_lunge_tween.tween_property(blood_flash, "color:a", 0.08, 0.55)


func _retreat_jumpscare() -> void:
	if not _jumpscare_active:
		return
	_jumpscare_active = false
	if _lunge_tween != null and _lunge_tween.is_valid():
		_lunge_tween.kill()
	_lunge_tween = create_tween()
	_lunge_tween.set_ignore_time_scale(true)
	_lunge_tween.set_parallel(true)
	_lunge_tween.tween_property(mummy_lunge, "scale", Vector2(1.0, 1.0), 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_lunge_tween.tween_property(blood_flash, "color:a", 0.0, 0.24)
	_lunge_tween.tween_property(self, "_mummy_eye_boost", 0.28, 0.28)
	_lunge_tween.tween_property(self, "_guardian_eye_boost", 0.0, 0.24)
	_lunge_tween.chain().tween_callback(func() -> void:
		mummy_lunge.visible = false
		mummy_lunge.offset_transform_position = Vector2.ZERO
		mummy_sprite.visible = true
	)


func _animate_menu_item(btn: Button, hovered: bool) -> void:
	var vis: Dictionary = _item_visuals.get(btn, {})
	if vis.is_empty():
		return
	var prev: Tween = _item_tweens.get(btn, null) as Tween
	if prev != null and prev.is_valid():
		prev.kill()
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	var dur: float = 0.14
	var row: HBoxContainer = vis["row"]
	var accent: ColorRect = vis["accent"]
	var glyph: Label = vis["glyph"]
	var wash: TextureRect = vis["wash"]
	var lbl: Label = vis["label"]
	tw.tween_property(row, "offset_left", 24.0 if hovered else 14.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(accent, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(glyph, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(wash, "modulate:a", 1.0 if hovered else 0.0, dur)
	tw.tween_property(lbl, "self_modulate", EclipseAAATheme.IVORY if hovered else EclipseAAATheme.PARCHMENT, dur)
	_item_tweens[btn] = tw


func refresh_buttons() -> void:
	var has_prog: bool = SaveManager.has_campaign_progress()
	btn_continue.visible = has_prog
	btn_exit.visible = GameManager.should_show_exit_button()
	var vis: Dictionary = _item_visuals.get(btn_continue, {})
	if not vis.is_empty() and vis.get("sub") != null:
		var lvl: int = maxi(1, int(SaveManager.current_data.get("current_level", 1)))
		var sub: Label = vis["sub"] as Label
		sub.text = "LEVEL %02d  •  %s" % [lvl, ChapterSelectOverlay.get_chapter_title(lvl).to_upper()]
	if _chapter_overlay != null and is_instance_valid(_chapter_overlay):
		_chapter_overlay.rebuild_cards()


func _apply_safe_areas() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 58.0, 42.0, 40.0, 40.0)
	SafeAreaHelper.apply_margins($CanvasLayer/FooterSafe, get_viewport(), 28.0, 12.0, 32.0, 22.0)


func open_chapter_select() -> ChapterSelectOverlay:
	if _chapter_overlay != null and is_instance_valid(_chapter_overlay):
		return _chapter_overlay
	_chapter_overlay = CHAPTER_SELECT_SCENE.instantiate() as ChapterSelectOverlay
	$CanvasLayer.add_child(_chapter_overlay)
	_chapter_overlay.closed.connect(func() -> void:
		_chapter_overlay = null
	)
	return _chapter_overlay


func _open_settings() -> void:
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	$CanvasLayer.add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void:
		_settings_overlay = null
	)


func _on_settings_changed(settings: Dictionary) -> void:
	if _eclipse_fx != null:
		_eclipse_fx.apply_quality_profile(str(settings.get("graphics_preset", "medium")))
	refresh_buttons()
