class_name TitleScreen
extends Node3D
## Interactive 5-Plane Solar Eclipse Parallax Main Menu.
## Strictly gl_compatibility safe (zero hint_screen_texture), 60 FPS spring-damped motion,
## exact reference-matched pointed-right gold arrow selection bars, photorealistic layers.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CHAPTER_SELECT_SCENE: PackedScene = preload("res://ui/components/chapter_select_overlay.tscn")
const DIFFICULTY_SELECT_SCENE: PackedScene = preload("res://ui/difficulty_select_overlay.tscn")
const REGISTRATION_SCENE: PackedScene = preload("res://ui/registration_overlay.tscn")
const LEADERBOARD_SCENE: PackedScene = preload("res://ui/leaderboard_overlay.tscn")
const STATS_SCENE: PackedScene = preload("res://ui/player_stats_overlay.tscn")
const AGREEMENT_SCENE: PackedScene = preload("res://ui/agreement_gate_overlay.tscn")
const PRIVACY_SCENE: PackedScene = preload("res://ui/privacy_settings_overlay.tscn")

const TITLE_LOGO_PATH: String = "res://assets/textures/title_menu/eclipse_title_logo.png"
const TITLE_LOGO_FALLBACK: String = "res://assets/sprites/ui/title_logo.png"
const LAYER0_PATH: String = "res://assets/textures/title_menu/eclipse_menu_bg.png"
const LAYER0_FALLBACKS: Array[String] = [
	"res://assets/textures/title_parallax/title_layer0_sanctuary.png",
	"res://assets/sprites/ui/title_bg.png",
]
const MUMMY_PATH: String = "res://assets/textures/title_menu/eclipse_menu_mummy.png"
const JASHU_PATH: String = "res://assets/textures/title_menu/eclipse_menu_jashu.png"
const FG_LEFT_PATH: String = "res://assets/textures/title_menu/eclipse_fg_left.png"
const FG_RIGHT_PATH: String = "res://assets/textures/title_menu/eclipse_fg_right.png"

const L0_BASE_SCALE: float = 1.07
const MUMMY_BASE_SCALE: float = 1.04
const L2_BASE_SCALE: float = 1.04
const L3_BASE_SCALE: float = 1.08

var _time: float = 0.0
var _mx: float = 0.0
var _my: float = 0.0
var _target_mx: float = 0.0
var _target_my: float = 0.0
var _cursor_screen: Vector2 = Vector2(260.0, 360.0)
var _smooth_cursor: Vector2 = Vector2(260.0, 360.0)
var _mouse_active: bool = false
var _simulated_override: bool = false

var _hover_shaft_boost: float = 0.0
var _hover_zoom_boost: float = 0.0
var _hover_settle_dim: float = 0.0
var _hover_eye_pulse: float = 0.0
var _scare_flare: float = 0.0
var _quit_scare_active: bool = false
var _scare_flash: ColorRect = null
var _world_tween: Tween = null
var _eye_tween: Tween = null

var _settings_overlay: SettingsMenu = null
var _chapter_overlay: ChapterSelectOverlay = null
var _difficulty_overlay: DifficultySelectOverlay = null
var _registration_overlay: RegistrationOverlay = null
var _leaderboard_overlay: LeaderboardOverlay = null
var _stats_overlay: PlayerStatsOverlay = null
var _agreement_overlay: AgreementGateOverlay = null
var _privacy_overlay: PrivacySettingsOverlay = null
var _profile_bar: HBoxContainer = null
var _profile_btn: Button = null
var _leaderboard_btn: Button = null
var _item_tweens: Dictionary = {}
var _item_visuals: Dictionary = {}

@onready var bg_art: TextureRect = $CanvasLayer/BgClip/Layer0Sanctuary
@onready var layer1_atmo: Control = $CanvasLayer/BgClip/Layer1Atmosphere
@onready var eclipse_halo: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/EclipseGlowHalo
@onready var shaft_a: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftA
@onready var shaft_b: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftB
@onready var far_rain: CPUParticles2D = $CanvasLayer/BgClip/Layer1Atmosphere/FarRainParticles
@onready var mummy_titan: TextureRect = $CanvasLayer/BgClip/MummyTitan
@onready var layer2_jashu: TextureRect = $CanvasLayer/BgClip/Layer2JashuPillar
@onready var jashu_shadow: TextureRect = $CanvasLayer/BgClip/Layer2JashuPillar/JashuBootShadow
@onready var layer3_monolith: TextureRect = $CanvasLayer/BgClip/Layer3LeftMonolith
@onready var left_ruins: TextureRect = $CanvasLayer/BgClip/Layer3LeftMonolith/LeftRuins
@onready var right_ruins: TextureRect = $CanvasLayer/BgClip/Layer3LeftMonolith/RightRuins
@onready var near_rain: CPUParticles2D = $CanvasLayer/BgClip/Layer3LeftMonolith/NearRainParticles
@onready var scrim_rect: TextureRect = $CanvasLayer/BgClip/ScrimGradient
@onready var vignette_rect: TextureRect = $CanvasLayer/BgClip/VignetteOverlay
@onready var dust_particles: CPUParticles2D = $CanvasLayer/DustParticles
@onready var safe_area: MarginContainer = $CanvasLayer/SafeArea
@onready var menu_column: VBoxContainer = $CanvasLayer/SafeArea/MenuColumn
@onready var title_logo: TextureRect = $CanvasLayer/SafeArea/MenuColumn/TitleLogo
@onready var title_label: Label = $CanvasLayer/SafeArea/MenuColumn/TitleLabel
@onready var logo_divider: ColorRect = $CanvasLayer/SafeArea/MenuColumn/LogoDivider
@onready var tagline_label: Label = $CanvasLayer/SafeArea/MenuColumn/TaglineLabel
@onready var menu_list: VBoxContainer = $CanvasLayer/SafeArea/MenuColumn/MenuStack
@onready var btn_continue: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ContinueBtn
@onready var btn_new_game: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/NewGameBtn
@onready var btn_chapters: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ChaptersBtn
@onready var btn_settings: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/SettingsBtn
@onready var btn_exit: Button = $CanvasLayer/SafeArea/MenuColumn/MenuStack/ExitBtn
@onready var studio_name: Label = $CanvasLayer/SafeArea/MenuColumn/StudioLine/StudioName
@onready var footer_label: Label = $CanvasLayer/FooterSafe/FooterLabel


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	EclipseAAATheme.apply_to($CanvasLayer/SafeArea)
	EclipseAAATheme.style_header(title_label, 30, EclipseAAATheme.IVORY, true)
	title_label.text = GameManager.GAME_TITLE
	if ResourceLoader.exists(TITLE_LOGO_PATH):
		title_logo.texture = load(TITLE_LOGO_PATH) as Texture2D
		title_logo.visible = true
		title_label.visible = false
		logo_divider.visible = false
		tagline_label.visible = false
	elif ResourceLoader.exists(TITLE_LOGO_FALLBACK):
		title_logo.texture = load(TITLE_LOGO_FALLBACK) as Texture2D
		title_logo.visible = true
		title_label.visible = false
		logo_divider.visible = false
		tagline_label.visible = false
	else:
		title_logo.visible = false
		title_label.visible = true
		logo_divider.visible = true
		tagline_label.visible = true

	tagline_label.text = GameManager.TAGLINE.to_upper()
	studio_name.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	studio_name.add_theme_font_size_override("font_size", 10)
	studio_name.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62, 0.78))

	footer_label.text = "SEASON I  •  COMPATIBILITY BUILD"
	footer_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	footer_label.add_theme_font_size_override("font_size", 9)
	footer_label.add_theme_color_override("font_color", Color(0.76, 0.70, 0.58, 0.42))

	_setup_diorama_layers()
	_setup_light_shafts_and_embers()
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
	_setup_online_profile_bar()
	_apply_parallax_transforms()
	if not OnlineLeaderboardService.profile_changed.is_connected(_on_online_profile_changed):
		OnlineLeaderboardService.profile_changed.connect(_on_online_profile_changed)
	if DisplayServer.get_name() != "headless":
		if OnlineLeaderboardService.needs_agreement_gate():
			call_deferred("open_agreement_gate")
		elif OnlineLeaderboardService.needs_first_launch_registration():
			call_deferred("open_registration")

	btn_continue.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.continue_game()
	)
	btn_new_game.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_difficulty_select()
	)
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
		trigger_quit_scare(true)
	)


func _exit_tree() -> void:
	for k: Variant in _item_tweens.keys():
		var tw: Tween = _item_tweens[k] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_item_tweens.clear()
	if _world_tween != null and _world_tween.is_valid():
		_world_tween.kill()
		_world_tween = null
	if _eye_tween != null and _eye_tween.is_valid():
		_eye_tween.kill()
		_eye_tween = null
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if OnlineLeaderboardService.profile_changed.is_connected(_on_online_profile_changed):
		OnlineLeaderboardService.profile_changed.disconnect(_on_online_profile_changed)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_areas):
		vp.size_changed.disconnect(_apply_safe_areas)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_active = true
		_simulated_override = false
		_cursor_screen = (event as InputEventMouseMotion).position


func set_simulated_cursor_norm(norm_xy: Vector2) -> void:
	_simulated_override = true
	_target_mx = clampf(norm_xy.x, -1.0, 1.0)
	_target_my = clampf(norm_xy.y, -1.0, 1.0)
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	_cursor_screen = vp_size * 0.5 + Vector2(_target_mx * vp_size.x * 0.5, _target_my * vp_size.y * 0.5)


func get_layer_offset(layer_idx: int) -> Vector2:
	match layer_idx:
		0: return bg_art.offset_transform_position
		1: return layer1_atmo.offset_transform_position
		2: return layer2_jashu.offset_transform_position
		3: return layer3_monolith.offset_transform_position
		_: return menu_column.offset_transform_position


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_time += dt

	if not _simulated_override:
		var vp_size: Vector2 = get_viewport().get_visible_rect().size
		if _mouse_active and vp_size.x > 1.0 and vp_size.y > 1.0:
			var centered: Vector2 = (_cursor_screen - vp_size * 0.5) / (vp_size * 0.5)
			_target_mx = clampf(centered.x, -1.0, 1.0)
			_target_my = clampf(centered.y, -1.0, 1.0)
		else:
			var grav: Vector3 = Input.get_gravity()
			var gx: float = clampf(grav.x / 5.5, -0.8, 0.8) if grav.length() > 0.1 else 0.0
			var gy: float = clampf((grav.y + 4.5) / 5.5, -0.8, 0.8) if grav.length() > 0.1 else 0.0
			_target_mx = clampf(gx + sin(_time * 0.24) * 0.22, -1.0, 1.0)
			_target_my = clampf(gy + cos(_time * 0.19) * 0.12, -1.0, 1.0)
			if vp_size.x > 1.0 and vp_size.y > 1.0:
				_cursor_screen = Vector2(vp_size.x * (0.20 + _target_mx * 0.08), vp_size.y * (0.48 + _target_my * 0.08))

	var w: float = 1.0 - exp(-5.5 * dt)
	_mx = lerpf(_mx, _target_mx, w)
	_my = lerpf(_my, _target_my, w)
	_smooth_cursor = _smooth_cursor.lerp(_cursor_screen, 1.0 - exp(-9.0 * dt))

	_apply_parallax_transforms()
	_update_shader_uniforms()

	if title_logo.visible:
		title_logo.modulate.a = 0.96 + 0.04 * sin(_time * 1.1)


func _apply_parallax_transforms() -> void:
	var z: float = _hover_zoom_boost
	# Layer 0: Solar eclipse + twin pharaoh temple (10 px / 6 px).
	var s0: float = L0_BASE_SCALE + z + sin(_time * 0.14) * 0.005
	bg_art.offset_transform_scale = Vector2(s0, s0)
	bg_art.offset_transform_position = Vector2(-_mx * 10.0, -_my * 6.0)

	# Layer 1: Golden eclipse rays & drifting ash (22 px / 10 px).
	layer1_atmo.offset_transform_scale = Vector2(1.04 + z, 1.04 + z)
	layer1_atmo.offset_transform_position = Vector2(-_mx * 22.0, -_my * 10.0)

	# Layer 2A: Towering Pharaoh Mummy standing left of the right column (34 px / 13 px + ominous sway).
	if not _quit_scare_active:
		var mb: float = 0.007 * sin(_time * 1.55)
		mummy_titan.offset_transform_scale = Vector2(MUMMY_BASE_SCALE + z + mb * 0.3, MUMMY_BASE_SCALE + z + mb)
		mummy_titan.offset_transform_position = Vector2(-_mx * 34.0 + sin(_time * 0.72) * 2.8, -_my * 13.0)

	# Layer 2B: Grounded Jashu in foreground courtyard (48 px / 17 px + subtle chest breath).
	var jb: float = 0.005 * sin(_time * 2.05)
	layer2_jashu.offset_transform_scale = Vector2(L2_BASE_SCALE + z - jb * 0.25, L2_BASE_SCALE + z + jb)
	layer2_jashu.offset_transform_position = Vector2(-_mx * 48.0, -_my * 17.0)

	# Layer 3: Framing left brazier pillar + right pharaoh head, banner & chest (76 px / 24 px).
	var s3: float = L3_BASE_SCALE + z * 1.15
	layer3_monolith.offset_transform_scale = Vector2(s3, s3)
	layer3_monolith.offset_transform_position = Vector2(-_mx * 76.0, -_my * 24.0)

	# Subtle counter-parallax on UI typography so navigation floats crisply above the scene.
	menu_column.offset_transform_position = Vector2(_mx * 4.5, _my * 2.0)


func _update_shader_uniforms() -> void:
	var shaft_pulse: float = 0.16 + 0.05 * sin(_time * TAU * 0.32)
	var shaft_alpha: float = clampf((shaft_pulse * (1.0 + _hover_shaft_boost)) * (1.0 - _hover_settle_dim * 0.5), 0.05, 0.48)
	shaft_a.modulate.a = shaft_alpha
	shaft_b.modulate.a = shaft_alpha * 0.85
	eclipse_halo.modulate.a = clampf(0.24 + 0.06 * sin(_time * 1.35) + _hover_shaft_boost * 0.20, 0.10, 0.58)

	var l0_mat: ShaderMaterial = bg_art.material as ShaderMaterial
	if l0_mat != null:
		l0_mat.set_shader_parameter("exposure_boost", _hover_shaft_boost * 0.24 - _hover_settle_dim * 0.28)

	var m_mat: ShaderMaterial = mummy_titan.material as ShaderMaterial
	if m_mat != null:
		var eye_base: float = 0.68 + 0.34 * (0.5 + 0.5 * sin(_time * 2.7))
		m_mat.set_shader_parameter("eye_glow_pulse", clampf(eye_base + _hover_eye_pulse * 0.70, 0.0, 1.5))
		m_mat.set_shader_parameter("scare_flare", _scare_flare)
		m_mat.set_shader_parameter("eye_track_offset", Vector2(_mx, _my))
		m_mat.set_shader_parameter("exposure_boost", _hover_shaft_boost * 0.16 - _hover_settle_dim * 0.24)

	var j_mat: ShaderMaterial = layer2_jashu.material as ShaderMaterial
	if j_mat != null:
		j_mat.set_shader_parameter("exposure_boost", _hover_shaft_boost * 0.20 - _hover_settle_dim * 0.26)

	var l3_mat: ShaderMaterial = layer3_monolith.material as ShaderMaterial
	if l3_mat != null:
		var vp_size: Vector2 = layer3_monolith.size
		if vp_size.x > 1.0 and vp_size.y > 1.0:
			var s3: float = maxf(0.1, layer3_monolith.offset_transform_scale.x)
			var p3: Vector2 = layer3_monolith.offset_transform_position
			var center_px: Vector2 = vp_size * 0.5 + p3
			var local_px: Vector2 = (_smooth_cursor - center_px) / s3 + vp_size * 0.5
			var uv := Vector2(local_px.x / vp_size.x, local_px.y / vp_size.y)
			l3_mat.set_shader_parameter("cursor_uv", uv)
			l3_mat.set_shader_parameter("layer_size_px", vp_size * s3)
			l3_mat.set_shader_parameter("settle_dim", _hover_settle_dim)


func _setup_diorama_layers() -> void:
	if ResourceLoader.exists(LAYER0_PATH):
		bg_art.texture = load(LAYER0_PATH) as Texture2D
	else:
		for p: String in LAYER0_FALLBACKS:
			if ResourceLoader.exists(p):
				bg_art.texture = load(p) as Texture2D
				break
	bg_art.offset_transform_enabled = true
	bg_art.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	bg_art.offset_transform_scale = Vector2(L0_BASE_SCALE, L0_BASE_SCALE)

	layer1_atmo.offset_transform_enabled = true
	layer1_atmo.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	layer1_atmo.offset_transform_scale = Vector2(1.04, 1.04)

	if ResourceLoader.exists(MUMMY_PATH):
		mummy_titan.texture = load(MUMMY_PATH) as Texture2D
		mummy_titan.visible = true
	mummy_titan.offset_transform_enabled = true
	mummy_titan.offset_transform_pivot_ratio = Vector2(0.5, 0.90)
	mummy_titan.offset_transform_scale = Vector2(MUMMY_BASE_SCALE, MUMMY_BASE_SCALE)

	if ResourceLoader.exists(JASHU_PATH):
		layer2_jashu.texture = load(JASHU_PATH) as Texture2D
		layer2_jashu.visible = true
	layer2_jashu.offset_transform_enabled = true
	layer2_jashu.offset_transform_pivot_ratio = Vector2(0.5, 0.96)
	layer2_jashu.offset_transform_scale = Vector2(L2_BASE_SCALE, L2_BASE_SCALE)

	# Elliptical contact shadow directly beneath Jashu's planted boots.
	var sh_grad := Gradient.new()
	sh_grad.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	sh_grad.colors = PackedColorArray([
		Color(0.02, 0.015, 0.01, 0.80),
		Color(0.02, 0.015, 0.01, 0.36),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var sh_tex := GradientTexture2D.new()
	sh_tex.gradient = sh_grad
	sh_tex.width = 128
	sh_tex.height = 48
	sh_tex.fill = GradientTexture2D.FILL_RADIAL
	sh_tex.fill_from = Vector2(0.5, 0.5)
	sh_tex.fill_to = Vector2(1.0, 0.5)
	jashu_shadow.texture = sh_tex

	# Foreground ruins container (subtle warm-dark edge texture).
	var edge_grad := Gradient.new()
	edge_grad.offsets = PackedFloat32Array([0.0, 0.12, 0.88, 1.0])
	edge_grad.colors = PackedColorArray([
		Color(0.015, 0.012, 0.010, 0.42),
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.015, 0.012, 0.010, 0.42),
	])
	var edge_tex := GradientTexture2D.new()
	edge_tex.gradient = edge_grad
	edge_tex.width = 256
	edge_tex.height = 4
	layer3_monolith.texture = edge_tex
	layer3_monolith.offset_transform_enabled = true
	layer3_monolith.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	layer3_monolith.offset_transform_scale = Vector2(L3_BASE_SCALE, L3_BASE_SCALE)

	if ResourceLoader.exists(FG_LEFT_PATH):
		left_ruins.texture = load(FG_LEFT_PATH) as Texture2D
	if ResourceLoader.exists(FG_RIGHT_PATH):
		right_ruins.texture = load(FG_RIGHT_PATH) as Texture2D


func _setup_light_shafts_and_embers() -> void:
	var halo_grad := Gradient.new()
	halo_grad.offsets = PackedFloat32Array([0.0, 0.25, 0.62, 1.0])
	halo_grad.colors = PackedColorArray([
		Color(1.0, 0.72, 0.24, 0.58),
		Color(0.98, 0.54, 0.14, 0.26),
		Color(0.75, 0.34, 0.08, 0.08),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var halo_tex := GradientTexture2D.new()
	halo_tex.gradient = halo_grad
	halo_tex.width = 192
	halo_tex.height = 192
	halo_tex.fill = GradientTexture2D.FILL_RADIAL
	halo_tex.fill_from = Vector2(0.5, 0.5)
	halo_tex.fill_to = Vector2(1.0, 0.5)
	eclipse_halo.texture = halo_tex

	var beam_img := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	for y: int in 128:
		var v: float = float(y) / 127.0
		var v_fade: float = sin(v * PI) * pow(1.0 - v * 0.48, 0.8)
		for x: int in 64:
			var u: float = float(x) / 63.0
			var h_fade: float = pow(sin(u * PI), 2.5)
			beam_img.set_pixel(x, y, Color(1.0, 0.74, 0.32, clampf(h_fade * v_fade * 0.54, 0.0, 1.0)))
	var beam_tex := ImageTexture.create_from_image(beam_img)
	shaft_a.texture = beam_tex
	shaft_b.texture = beam_tex

	var ember_grad := Gradient.new()
	ember_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	ember_grad.colors = PackedColorArray([
		Color(1.0, 0.78, 0.34, 0.90),
		Color(0.96, 0.46, 0.14, 0.44),
		Color(0.55, 0.18, 0.04, 0.0),
	])
	var ember_tex := GradientTexture2D.new()
	ember_tex.gradient = ember_grad
	ember_tex.width = 16
	ember_tex.height = 16
	ember_tex.fill = GradientTexture2D.FILL_RADIAL
	ember_tex.fill_from = Vector2(0.5, 0.5)
	ember_tex.fill_to = Vector2(1.0, 0.5)

	var ash_grad := Gradient.new()
	ash_grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ash_grad.colors = PackedColorArray([
		Color(0.84, 0.76, 0.62, 0.48),
		Color(0.66, 0.58, 0.46, 0.22),
		Color(0.45, 0.38, 0.30, 0.0),
	])
	var ash_tex := GradientTexture2D.new()
	ash_tex.gradient = ash_grad
	ash_tex.width = 12
	ash_tex.height = 12
	ash_tex.fill = GradientTexture2D.FILL_RADIAL
	ash_tex.fill_from = Vector2(0.5, 0.5)
	ash_tex.fill_to = Vector2(1.0, 0.5)

	far_rain.texture = ash_tex
	near_rain.texture = ember_tex
	far_rain.emitting = true
	near_rain.emitting = true


func _setup_scrim_and_vignette() -> void:
	var scrim_grad := Gradient.new()
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.24, 0.40, 0.68, 1.0])
	scrim_grad.colors = PackedColorArray([
		Color(0.025, 0.018, 0.014, 0.44),
		Color(0.025, 0.018, 0.014, 0.30),
		Color(0.025, 0.018, 0.014, 0.08),
		Color(0.02, 0.014, 0.010, 0.0),
		Color(0.02, 0.014, 0.010, 0.10),
	])
	var scrim_tex := GradientTexture2D.new()
	scrim_tex.gradient = scrim_grad
	scrim_tex.width = 256
	scrim_tex.height = 4
	scrim_tex.fill_from = Vector2(0.0, 0.5)
	scrim_tex.fill_to = Vector2(1.0, 0.5)
	scrim_rect.texture = scrim_tex

	var vig_grad := Gradient.new()
	vig_grad.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	vig_grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.04, 0.026, 0.016, 0.14),
		Color(0.02, 0.014, 0.010, 0.62),
	])
	var vig_tex := GradientTexture2D.new()
	vig_tex.gradient = vig_grad
	vig_tex.width = 256
	vig_tex.height = 256
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.55, 0.46)
	vig_tex.fill_to = Vector2(1.22, 1.22)
	vignette_rect.texture = vig_tex


func _setup_dust_particles() -> void:
	var dot_grad := Gradient.new()
	dot_grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	dot_grad.colors = PackedColorArray([
		Color(1.0, 0.80, 0.36, 0.92),
		Color(0.95, 0.52, 0.18, 0.44),
		Color(0.78, 0.36, 0.10, 0.0),
	])
	var dot_tex := GradientTexture2D.new()
	dot_tex.gradient = dot_grad
	dot_tex.width = 22
	dot_tex.height = 22
	dot_tex.fill = GradientTexture2D.FILL_RADIAL
	dot_tex.fill_from = Vector2(0.5, 0.5)
	dot_tex.fill_to = Vector2(1.0, 0.5)
	dust_particles.texture = dot_tex
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
	fade.colors = PackedColorArray([
		Color(1.0, 0.84, 0.48, 0.0),
		Color(1.0, 0.84, 0.48, 0.70),
		Color(0.96, 0.62, 0.24, 0.50),
		Color(0.92, 0.50, 0.18, 0.0),
	])
	dust_particles.color_ramp = fade
	dust_particles.emitting = true


func _make_icon_tile_style(active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if active:
		sb.bg_color = Color(0.96, 0.60, 0.14, 0.92)
		sb.border_width_left = 1
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.border_color = Color(1.0, 0.90, 0.58, 0.98)
		sb.shadow_color = Color(1.0, 0.62, 0.16, 0.75)
		sb.shadow_size = 16
	else:
		sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.set_corner_radius_all(3)
	return sb


func _setup_menu_items() -> void:
	const ICON_PATHS: Dictionary = {
		"ankh": "res://assets/textures/title_menu/menu_icon_ankh.png",
		"pyramid": "res://assets/textures/title_menu/menu_icon_pyramid.png",
		"book": "res://assets/textures/title_menu/menu_icon_book.png",
		"gear": "res://assets/textures/title_menu/menu_icon_gear.png",
		"quit": "res://assets/textures/title_menu/menu_icon_quit.png",
	}
	var entries: Array = [
		[btn_continue, "CONTINUE", "LEVEL 01  •  RAIN ON PIER NINE", "ankh", false, false, true],
		[btn_new_game, "NEW GAME", "BEGIN YOUR EXPEDITION", "pyramid", false, false, true],
		[btn_chapters, "CHAPTERS", "EXPLORE YOUR JOURNEY", "book", false, false, true],
		[btn_settings, "SETTINGS", "GAMEPLAY  •  AUDIO  •  DISPLAY", "gear", false, false, true],
		[btn_exit, "QUIT", "EXIT EXPEDITION", "quit", false, false, false],
	]
	for item: Array in entries:
		var btn: Button = item[0] as Button
		var caption: String = str(item[1])
		var sub_text: String = str(item[2])
		var glyph_kind: String = str(item[3])
		var is_primary: bool = bool(item[4])
		var div_top: bool = bool(item[5])
		var div_bot: bool = bool(item[6])

		btn.text = ""
		btn.flat = true
		btn.custom_minimum_size = Vector2(372.0, 68.0 if btn == btn_continue else 54.0)
		btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())

		var bar := EclipseMenuBar.new()
		bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bar.is_active = false
		bar.glow_amount = 0.0
		bar.show_top_divider = div_top
		bar.show_bottom_divider = div_bot
		btn.add_child(bar)

		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 18.0
		row.offset_right = -52.0
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.add_theme_constant_override("separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(row)

		var icon_rect := TextureRect.new()
		var icon_p: String = str(ICON_PATHS.get(glyph_kind, ""))
		if ResourceLoader.exists(icon_p):
			icon_rect.texture = load(icon_p) as Texture2D
		icon_rect.custom_minimum_size = Vector2(44.0, 44.0) if btn == btn_continue else Vector2(38.0, 38.0)
		icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.modulate = Color(0.90, 0.85, 0.78, 0.92)
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.pivot_offset = icon_rect.custom_minimum_size * 0.5
		row.add_child(icon_rect)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.alignment = BoxContainer.ALIGNMENT_CENTER
		text_col.add_theme_constant_override("separation", 2)
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(text_col)

		var main_lbl := Label.new()
		main_lbl.text = caption
		EclipseAAATheme.style_header(main_lbl, 19 if btn == btn_continue else 16, Color.WHITE)
		main_lbl.self_modulate = Color(0.92, 0.88, 0.80, 0.94)
		main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(main_lbl)

		var sub_lbl := Label.new()
		if btn == btn_continue:
			sub_lbl.name = "ContinueSub"
		sub_lbl.text = sub_text
		sub_lbl.add_theme_font_size_override("font_size", 9)
		sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.70, 0.56, 0.82))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(sub_lbl)

		var chevron := MenuGlyphIcon.new()
		chevron.glyph_kind = "chevron"
		chevron.icon_color = Color(1.0, 0.90, 0.58, 0.98)
		chevron.custom_minimum_size = Vector2(18.0, 18.0)
		chevron.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chevron.modulate.a = 0.0
		chevron.visible = false
		row.add_child(chevron)

		_item_visuals[btn] = {
			"bar": bar,
			"row": row,
			"icon": icon_rect,
			"label": main_lbl,
			"sub": sub_lbl,
			"chevron": chevron,
			"primary": false,
		}

		btn.mouse_entered.connect(func() -> void: _on_item_hover(btn, true))
		btn.mouse_exited.connect(func() -> void: _on_item_hover(btn, false))
		btn.focus_entered.connect(func() -> void: _on_item_hover(btn, true))
		btn.focus_exited.connect(func() -> void: _on_item_hover(btn, false))


func _on_item_hover(btn: Button, hovered: bool) -> void:
	_animate_menu_item(btn, hovered)
	if hovered:
		if btn == btn_continue or btn == btn_new_game:
			_tween_world_reaction(0.24, 0.014, 0.0)
		elif btn == btn_chapters:
			_tween_world_reaction(0.08, 0.005, 0.0)
			_trigger_mummy_eye_pulse()
		elif btn == btn_exit:
			_tween_world_reaction(0.0, 0.0, 0.22)
			_trigger_mummy_eye_pulse(1.0)
		elif btn == btn_settings:
			_tween_world_reaction(0.0, 0.0, 0.18)
	else:
		_tween_world_reaction(0.0, 0.0, 0.0)


func _tween_world_reaction(shaft_boost: float, zoom_boost: float, settle_dim: float) -> void:
	if _world_tween != null and _world_tween.is_valid():
		_world_tween.kill()
	_world_tween = create_tween()
	_world_tween.set_ignore_time_scale(true)
	_world_tween.set_parallel(true)
	_world_tween.tween_property(self, "_hover_shaft_boost", shaft_boost, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_world_tween.tween_property(self, "_hover_zoom_boost", zoom_boost, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_world_tween.tween_property(self, "_hover_settle_dim", settle_dim, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _trigger_mummy_eye_pulse(peak: float = 0.90) -> void:
	if _eye_tween != null and _eye_tween.is_valid():
		_eye_tween.kill()
	_eye_tween = create_tween()
	_eye_tween.set_ignore_time_scale(true)
	_eye_tween.tween_property(self, "_hover_eye_pulse", peak, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_eye_tween.tween_property(self, "_hover_eye_pulse", 0.25, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_eye_tween.tween_property(self, "_hover_eye_pulse", 0.0, 0.45)


func trigger_quit_scare(actually_quit: bool = true) -> void:
	if _quit_scare_active:
		return
	_quit_scare_active = true
	for b: Button in [btn_continue, btn_new_game, btn_chapters, btn_settings, btn_exit]:
		b.disabled = true
	# Pull Mummy straight in front of ruins and menu for a sudden pop-out lunge!
	mummy_titan.reparent($CanvasLayer, true)
	$CanvasLayer.move_child(mummy_titan, $CanvasLayer.get_child_count() - 1)
	mummy_titan.offset_transform_pivot_ratio = Vector2(0.54, 0.26)

	if _scare_flash == null:
		_scare_flash = ColorRect.new()
		_scare_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_scare_flash.color = Color(0.55, 0.04, 0.02, 0.0)
		_scare_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$CanvasLayer.add_child(_scare_flash)
	$CanvasLayer.move_child(_scare_flash, $CanvasLayer.get_child_count() - 1)

	AudioManager.play_sfx(&"menu_mummy_scream", 0.05, 4.0)
	AudioManager.play_sfx(&"sfx_mummy_taunt_orig", 0.06, 2.5)
	AudioManager.play_sfx(&"sfx_priest_wail_orig", 0.05, -2.0)

	var vp_c: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var m_cur_c: Vector2 = mummy_titan.global_position + mummy_titan.size * Vector2(0.54, 0.26)
	var lunge_delta: Vector2 = (vp_c - m_cur_c) * 0.92
	var scare_tw: Tween = create_tween()
	scare_tw.set_ignore_time_scale(true)
	scare_tw.set_parallel(true)
	scare_tw.tween_property(self, "_scare_flare", 1.0, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	scare_tw.tween_property(mummy_titan, "offset_transform_scale", Vector2(3.15, 3.15), 0.28).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	scare_tw.tween_property(mummy_titan, "offset_transform_position", lunge_delta, 0.28).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	scare_tw.tween_property(_scare_flash, "color:a", 0.52, 0.12).set_trans(Tween.TRANS_CUBIC)
	scare_tw.chain().tween_property($CanvasLayer/BgClip, "position", Vector2(-14.0, 8.0), 0.05)
	scare_tw.chain().tween_property($CanvasLayer/BgClip, "position", Vector2(14.0, -8.0), 0.05)
	scare_tw.chain().tween_property($CanvasLayer/BgClip, "position", Vector2(-8.0, 4.0), 0.05)
	scare_tw.chain().tween_property(_scare_flash, "color:a", 0.88, 0.16)
	scare_tw.chain().tween_callback(func() -> void:
		if actually_quit and is_inside_tree():
			get_tree().quit(0)
	)


func _animate_menu_item(btn: Button, hovered: bool) -> void:
	var vis: Dictionary = _item_visuals.get(btn, {})
	if vis.is_empty():
		return
	var prev: Tween = _item_tweens.get(btn, null) as Tween
	if prev != null and prev.is_valid():
		prev.kill()
	var is_primary: bool = bool(vis.get("primary", false))
	var lit: bool = is_primary or hovered
	var bar: EclipseMenuBar = vis["bar"] as EclipseMenuBar
	var icon_rect: TextureRect = vis["icon"] as TextureRect

	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	var dur: float = 0.16
	var row: HBoxContainer = vis["row"]
	var chev: MenuGlyphIcon = vis["chevron"]
	var lbl: Label = vis["label"]
	tw.tween_property(bar, "glow_amount", 1.0 if lit else 0.0, dur)
	tw.tween_property(icon_rect, "scale", Vector2(1.08, 1.08) if lit else Vector2.ONE, dur).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(icon_rect, "modulate", Color(1.08, 1.03, 0.96, 1.0) if lit else Color(0.88, 0.84, 0.78, 0.92), dur)
	tw.tween_property(row, "offset_left", 24.0 if hovered else 18.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(chev, "modulate:a", 0.0, dur)
	tw.tween_property(lbl, "self_modulate", EclipseAAATheme.IVORY if lit else Color(0.92, 0.88, 0.80, 0.94), dur)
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
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 56.0, 22.0, 32.0, 34.0)
	SafeAreaHelper.apply_margins($CanvasLayer/FooterSafe, get_viewport(), 56.0, 4.0, 24.0, 10.0)


func open_difficulty_select() -> DifficultySelectOverlay:
	if _difficulty_overlay != null and is_instance_valid(_difficulty_overlay):
		return _difficulty_overlay
	_difficulty_overlay = DIFFICULTY_SELECT_SCENE.instantiate() as DifficultySelectOverlay
	$CanvasLayer.add_child(_difficulty_overlay)
	_difficulty_overlay.cancelled.connect(func() -> void:
		_difficulty_overlay = null
	)
	_difficulty_overlay.difficulty_confirmed.connect(func(_id: String) -> void:
		_difficulty_overlay = null
	)
	return _difficulty_overlay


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


func _on_settings_changed(_settings: Dictionary) -> void:
	refresh_buttons()


func _setup_online_profile_bar() -> void:
	if _profile_bar != null:
		return
	var cl: CanvasLayer = $CanvasLayer
	_profile_bar = HBoxContainer.new()
	_profile_bar.name = "OnlineProfileBar"
	_profile_bar.anchor_left = 1.0
	_profile_bar.anchor_right = 1.0
	_profile_bar.anchor_top = 0.0
	_profile_bar.anchor_bottom = 0.0
	_profile_bar.offset_left = -410.0
	_profile_bar.offset_right = -24.0
	_profile_bar.offset_top = 18.0
	_profile_bar.offset_bottom = 58.0
	_profile_bar.alignment = BoxContainer.ALIGNMENT_END
	_profile_bar.add_theme_constant_override("separation", 8)
	cl.add_child(_profile_bar)

	_profile_btn = Button.new()
	_profile_btn.name = "ProfileBadgeBtn"
	_profile_btn.custom_minimum_size = Vector2(180.0, 36.0)
	EgyptianTempleUI.style_temple_btn(_profile_btn, 11)
	_profile_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		if OnlineLeaderboardService.needs_agreement_gate():
			open_agreement_gate()
		elif OnlineLeaderboardService.needs_first_launch_registration():
			open_registration()
		else:
			open_player_stats()
	)
	_profile_bar.add_child(_profile_btn)

	_leaderboard_btn = Button.new()
	_leaderboard_btn.name = "GlobalLeaderboardBtn"
	_leaderboard_btn.text = "LEADERBOARD"
	_leaderboard_btn.custom_minimum_size = Vector2(142.0, 36.0)
	EgyptianTempleUI.style_gold_cta(_leaderboard_btn, 11)
	_leaderboard_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_leaderboard()
	)
	_profile_bar.add_child(_leaderboard_btn)

	var priv_btn := Button.new()
	priv_btn.name = "PrivacyCenterBtn"
	priv_btn.text = "PRIVACY"
	priv_btn.custom_minimum_size = Vector2(90.0, 36.0)
	EgyptianTempleUI.style_temple_btn(priv_btn, 10)
	priv_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		open_privacy_settings()
	)
	_profile_bar.add_child(priv_btn)
	_profile_bar.offset_left = -520.0
	_refresh_profile_bar()


func _refresh_profile_bar() -> void:
	if _profile_btn == null:
		return
	var nick: String = OnlineLeaderboardService.get_display_name()
	var st: String = OnlineLeaderboardService.get_registration_status()
	if nick.is_empty():
		_profile_btn.text = "REGISTER EXPLORER"
	else:
		_profile_btn.text = "%s  •  %s" % [nick, st]


func _on_online_profile_changed(_prof: Dictionary) -> void:
	_refresh_profile_bar()


func open_agreement_gate() -> AgreementGateOverlay:
	if _agreement_overlay != null and is_instance_valid(_agreement_overlay):
		return _agreement_overlay
	_agreement_overlay = AGREEMENT_SCENE.instantiate() as AgreementGateOverlay
	$CanvasLayer.add_child(_agreement_overlay)
	_agreement_overlay.agreement_accepted.connect(func(_opt_in: bool, _age: String) -> void:
		_agreement_overlay = null
		_refresh_profile_bar()
		if DisplayServer.get_name() != "headless" and OnlineLeaderboardService.needs_first_launch_registration():
			call_deferred("open_registration")
	)
	_agreement_overlay.tree_exiting.connect(func() -> void:
		_agreement_overlay = null
	)
	return _agreement_overlay


func open_privacy_settings() -> PrivacySettingsOverlay:
	if _privacy_overlay != null and is_instance_valid(_privacy_overlay):
		return _privacy_overlay
	_privacy_overlay = PRIVACY_SCENE.instantiate() as PrivacySettingsOverlay
	$CanvasLayer.add_child(_privacy_overlay)
	_privacy_overlay.closed.connect(func() -> void:
		_privacy_overlay = null
		_refresh_profile_bar()
	)
	return _privacy_overlay


func open_registration() -> RegistrationOverlay:
	if _registration_overlay != null and is_instance_valid(_registration_overlay):
		return _registration_overlay
	_registration_overlay = REGISTRATION_SCENE.instantiate() as RegistrationOverlay
	$CanvasLayer.add_child(_registration_overlay)
	_registration_overlay.tree_exiting.connect(func() -> void:
		_registration_overlay = null
		_refresh_profile_bar()
	)
	return _registration_overlay


func open_leaderboard() -> LeaderboardOverlay:
	if _leaderboard_overlay != null and is_instance_valid(_leaderboard_overlay):
		return _leaderboard_overlay
	_leaderboard_overlay = LEADERBOARD_SCENE.instantiate() as LeaderboardOverlay
	$CanvasLayer.add_child(_leaderboard_overlay)
	_leaderboard_overlay.closed.connect(func() -> void:
		_leaderboard_overlay = null
	)
	return _leaderboard_overlay


func open_player_stats() -> PlayerStatsOverlay:
	if _stats_overlay != null and is_instance_valid(_stats_overlay):
		return _stats_overlay
	_stats_overlay = STATS_SCENE.instantiate() as PlayerStatsOverlay
	$CanvasLayer.add_child(_stats_overlay)
	_stats_overlay.closed.connect(func() -> void:
		_stats_overlay = null
	)
	return _stats_overlay
