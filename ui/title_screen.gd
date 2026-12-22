class_name TitleScreen
extends Node3D
## Interactive AAA 4-Layer Mouse-Reactive Parallax Diorama Title Screen.
## Strictly gl_compatibility safe (zero hint_screen_texture), 60 FPS spring-damped motion,
## live flooded floor ripple shader, cursor relic-light monolith reveal, and world hover reactions.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const CHAPTER_SELECT_SCENE: PackedScene = preload("res://ui/components/chapter_select_overlay.tscn")
const TITLE_LOGO_PATH: String = "res://assets/sprites/ui/title_logo.png"

const MASTER_KEYART_PATH: String = "res://assets/textures/title_parallax/title_master_keyart.png"
const LAYER0_PATH: String = "res://assets/textures/title_parallax/title_layer0_sanctuary.png"
const LAYER0_FALLBACKS: Array[String] = [
	"res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	"res://assets/sprites/ui/title_bg.png",
]
const LAYER2_PATH: String = "res://assets/textures/title_parallax/title_layer2_jashu_pillar.png"
const LAYER3_PATH: String = "res://assets/textures/title_parallax/title_layer3_left_monolith.png"

const L0_BASE_SCALE: float = 1.06
const L2_BASE_SCALE: float = 1.04
const L2_BASE_OFFSET_Y: float = 0.0
const L3_BASE_SCALE: float = 1.22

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

var _hover_shaft_boost: float = 0.0
var _hover_zoom_boost: float = 0.0
var _hover_settle_dim: float = 0.0
var _hover_cyan_pulse: float = 0.0
var _world_tween: Tween = null
var _cyan_tween: Tween = null

var _boot_shadow: TextureRect = null
var _boot_ripple: TextureRect = null
var _settings_overlay: SettingsMenu = null
var _chapter_overlay: ChapterSelectOverlay = null
var _item_tweens: Dictionary = {}
var _item_visuals: Dictionary = {}

@onready var bg_art: TextureRect = $CanvasLayer/BgClip/Layer0Sanctuary
@onready var layer1_atmo: Control = $CanvasLayer/BgClip/Layer1Atmosphere
@onready var shaft_a: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftA
@onready var shaft_b: TextureRect = $CanvasLayer/BgClip/Layer1Atmosphere/LightShaftB
@onready var far_rain: CPUParticles2D = $CanvasLayer/BgClip/Layer1Atmosphere/FarRainParticles
@onready var layer2_jashu: TextureRect = $CanvasLayer/BgClip/Layer2JashuPillar
@onready var layer3_monolith: TextureRect = $CanvasLayer/BgClip/Layer3LeftMonolith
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
@onready var footer_label: Label = $CanvasLayer/FooterSafe/FooterLabel


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	EclipseAAATheme.apply_to($CanvasLayer/SafeArea)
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

	_setup_diorama_layers()
	_setup_light_shafts_and_rain()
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
	_apply_parallax_transforms()

	btn_continue.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.continue_game()
	)
	btn_new_game.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_new_game()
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
		get_tree().quit(0)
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
	if _cyan_tween != null and _cyan_tween.is_valid():
		_cyan_tween.kill()
		_cyan_tween = null
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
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
			# Android/touch fallback: blend subtle gyroscope tilt with calm breathing camera sway.
			var grav: Vector3 = Input.get_gravity()
			var gx: float = clampf(grav.x / 5.5, -0.8, 0.8) if grav.length() > 0.1 else 0.0
			var gy: float = clampf((grav.y + 4.5) / 5.5, -0.8, 0.8) if grav.length() > 0.1 else 0.0
			_target_mx = clampf(gx + sin(_time * 0.24) * 0.28, -1.0, 1.0)
			_target_my = clampf(gy + cos(_time * 0.19) * 0.18, -1.0, 1.0)
			if vp_size.x > 1.0 and vp_size.y > 1.0:
				_cursor_screen = Vector2(vp_size.x * (0.20 + _target_mx * 0.08), vp_size.y * (0.48 + _target_my * 0.10))

	# Silky spring-damped smoothing (~5.5 * delta).
	var w: float = 1.0 - exp(-5.5 * dt)
	_mx = lerpf(_mx, _target_mx, w)
	_my = lerpf(_my, _target_my, w)
	_smooth_cursor = _smooth_cursor.lerp(_cursor_screen, 1.0 - exp(-9.0 * dt))

	_apply_parallax_transforms()
	_update_shader_uniforms()

	if title_logo.visible:
		title_logo.modulate.a = 0.94 + 0.06 * sin(_time * 1.05)


func _apply_parallax_transforms() -> void:
	var z: float = _hover_zoom_boost
	if _using_master_keyart:
		# Unified grounded master keyart: zero detached floating cutout, subtle 2.5D pan/zoom (±18 px / ±8 px).
		var sm: float = L0_BASE_SCALE + z + sin(_time * 0.14) * 0.008
		bg_art.offset_transform_scale = Vector2(sm, sm)
		bg_art.offset_transform_position = Vector2(-_mx * 18.0, -_my * 8.0)
		layer1_atmo.offset_transform_scale = Vector2(1.04 + z, 1.04 + z)
		layer1_atmo.offset_transform_position = Vector2(-_mx * 24.0, -_my * 12.0)
		menu_column.offset_transform_position = Vector2(_mx * 4.0, _my * 2.0)
		return

	# Fallback 3-layer mode: lock Layer 2 strictly within ±6 px of Layer 0 on shared floor plane.
	var s0: float = L0_BASE_SCALE + z + sin(_time * 0.14) * 0.008
	bg_art.offset_transform_scale = Vector2(s0, s0)
	bg_art.offset_transform_position = Vector2(-_mx * 10.0, -_my * 6.0)

	layer1_atmo.offset_transform_scale = Vector2(1.04 + z, 1.04 + z)
	layer1_atmo.offset_transform_position = Vector2(-_mx * 24.0, -_my * 12.0)

	var breath: float = 0.004 * sin(_time * 2.1)
	layer2_jashu.offset_transform_scale = Vector2(L2_BASE_SCALE + z - breath * 0.35, L2_BASE_SCALE + z + breath)
	layer2_jashu.offset_transform_position = Vector2(-_mx * 14.0, L2_BASE_OFFSET_Y - _my * 6.0)
	if _boot_ripple != null:
		_boot_ripple.pivot_offset = _boot_ripple.size * 0.5
		var rp: float = 0.92 + 0.08 * sin(_time * 1.8)
		_boot_ripple.scale = Vector2(rp, 1.0)
		_boot_ripple.modulate.a = 0.24 + 0.10 * sin(_time * 1.8 + 0.7)

	var s3: float = L3_BASE_SCALE + z * 1.25
	layer3_monolith.offset_transform_scale = Vector2(s3, s3)
	layer3_monolith.offset_transform_position = Vector2(-_mx * 82.0, -_my * 28.0)

	menu_column.offset_transform_position = Vector2(_mx * 4.0, _my * 2.0)


func _update_shader_uniforms() -> void:
	# 0.35 Hz pulsing eclipse shafts brightened +25% on CONTINUE / NEW GAME hover.
	var shaft_pulse: float = 0.24 + 0.06 * sin(_time * TAU * 0.35)
	var shaft_alpha: float = clampf((shaft_pulse * (1.0 + _hover_shaft_boost)) * (1.0 - _hover_settle_dim * 0.6), 0.05, 0.58)
	shaft_a.modulate.a = shaft_alpha
	shaft_b.modulate.a = shaft_alpha * 0.78

	var l0_mat: ShaderMaterial = bg_art.material as ShaderMaterial
	if l0_mat != null:
		l0_mat.set_shader_parameter("exposure_boost", _hover_shaft_boost * 0.28 - _hover_settle_dim * 0.35)
		l0_mat.set_shader_parameter("cyan_pulse", _hover_cyan_pulse)
		l0_mat.set_shader_parameter("settle_dim", _hover_settle_dim)
		l0_mat.set_shader_parameter("relic_light_enabled", 1.0 if _using_master_keyart else 0.0)
		var bsize: Vector2 = bg_art.size
		if _using_master_keyart and bsize.x > 1.0 and bsize.y > 1.0:
			var s0: float = maxf(0.1, bg_art.offset_transform_scale.x)
			var p0: Vector2 = bg_art.offset_transform_position
			var lpx: Vector2 = (_smooth_cursor - (bsize * 0.5 + p0)) / s0 + bsize * 0.5
			l0_mat.set_shader_parameter("cursor_uv", Vector2(lpx.x / bsize.x, lpx.y / bsize.y))
			l0_mat.set_shader_parameter("layer_size_px", bsize * s0)

	var l2_mat: ShaderMaterial = layer2_jashu.material as ShaderMaterial
	if l2_mat != null:
		l2_mat.set_shader_parameter("cyan_pulse", _hover_cyan_pulse)
		l2_mat.set_shader_parameter("exposure_boost", _hover_shaft_boost * 0.22 - _hover_settle_dim * 0.30)

	# Map viewport cursor coordinate into overscanned Layer 3 UV space for exact relic-light reveal.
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
	# Priority 1: Unified Master Key Art (eliminates any cutout levitation completely).
	if ResourceLoader.exists(MASTER_KEYART_PATH):
		_using_master_keyart = true
		bg_art.texture = load(MASTER_KEYART_PATH) as Texture2D
		bg_art.offset_transform_enabled = true
		bg_art.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		bg_art.offset_transform_scale = Vector2(L0_BASE_SCALE, L0_BASE_SCALE)
		layer1_atmo.offset_transform_enabled = true
		layer1_atmo.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		layer1_atmo.offset_transform_scale = Vector2(1.04, 1.04)
		layer2_jashu.visible = false
		layer3_monolith.visible = false
		near_rain.reparent(layer1_atmo)
		near_rain.emitting = true
		return

	_using_master_keyart = false
	# Fallback 3-layer mode: load sanctuary vista, floor-locked Jashu+Pillar, and left monolith.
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

	if ResourceLoader.exists(LAYER2_PATH):
		layer2_jashu.texture = load(LAYER2_PATH) as Texture2D
	else:
		layer2_jashu.visible = false
	layer2_jashu.offset_transform_enabled = true
	layer2_jashu.offset_transform_pivot_ratio = Vector2(0.58, 0.50)
	layer2_jashu.offset_transform_scale = Vector2(L2_BASE_SCALE, L2_BASE_SCALE)
	_build_jashu_boot_grounding()

	# Layer 3: Dark foreground carved Left Monolith (graceful silhouette fallback if missing).
	if ResourceLoader.exists(LAYER3_PATH):
		layer3_monolith.texture = load(LAYER3_PATH) as Texture2D
	else:
		var fb_grad := Gradient.new()
		fb_grad.offsets = PackedFloat32Array([0.0, 0.28, 0.42])
		fb_grad.colors = PackedColorArray([
			Color(0.03, 0.035, 0.05, 0.98),
			Color(0.04, 0.045, 0.06, 0.85),
			Color(0.0, 0.0, 0.0, 0.0),
		])
		var fb_tex := GradientTexture2D.new()
		fb_tex.gradient = fb_grad
		fb_tex.width = 256
		fb_tex.height = 4
		layer3_monolith.texture = fb_tex
	layer3_monolith.offset_transform_enabled = true
	layer3_monolith.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	layer3_monolith.offset_transform_scale = Vector2(L3_BASE_SCALE, L3_BASE_SCALE)


func _setup_light_shafts_and_rain() -> void:
	# Soft additive eclipse beam texture faded both lengthwise AND sideways (no hard diagonal edges!).
	var beam_img := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	for y: int in 128:
		var v: float = float(y) / 127.0
		var v_fade: float = sin(v * PI)
		v_fade = v_fade * pow(1.0 - v * 0.55, 0.7)
		for x: int in 64:
			var u: float = float(x) / 63.0
			var h_fade: float = pow(sin(u * PI), 2.2)
			var a: float = clampf(h_fade * v_fade * 0.72, 0.0, 1.0)
			beam_img.set_pixel(x, y, Color(0.96, 0.84, 0.54, a))
	var beam_tex := ImageTexture.create_from_image(beam_img)
	shaft_a.texture = beam_tex
	shaft_b.texture = beam_tex

	# Crisp lightweight rain streak texture (shared across far + near rain).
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


func _setup_scrim_and_vignette() -> void:
	# Balanced dark obsidian scrim keeping left menu ultra-readable while letting the monolith reveal.
	var scrim_grad := Gradient.new()
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.26, 0.46, 0.70, 1.0])
	scrim_grad.colors = PackedColorArray([
		Color(0.02, 0.025, 0.04, 0.64),
		Color(0.02, 0.025, 0.04, 0.48),
		Color(0.025, 0.03, 0.045, 0.20),
		Color(0.025, 0.03, 0.045, 0.04),
		Color(0.02, 0.025, 0.04, 0.14),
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
		Color(0.04, 0.03, 0.02, 0.14),
		Color(0.015, 0.018, 0.028, 0.66),
	])
	var vig_tex := GradientTexture2D.new()
	vig_tex.gradient = vig_grad
	vig_tex.width = 256
	vig_tex.height = 256
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.58, 0.46)
	vig_tex.fill_to = Vector2(1.2, 1.2)
	vignette_rect.texture = vig_tex


func _setup_dust_particles() -> void:
	var dot_grad := Gradient.new()
	dot_grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	dot_grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.58, 0.90),
		Color(0.86, 0.68, 0.34, 0.38),
		Color(0.78, 0.62, 0.28, 0.0),
	])
	var dot_tex := GradientTexture2D.new()
	dot_tex.gradient = dot_grad
	dot_tex.width = 24
	dot_tex.height = 24
	dot_tex.fill = GradientTexture2D.FILL_RADIAL
	dot_tex.fill_from = Vector2(0.5, 0.5)
	dot_tex.fill_to = Vector2(1.0, 0.5)
	dust_particles.texture = dot_tex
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
	if hovered:
		if btn == btn_continue or btn == btn_new_game:
			_tween_world_reaction(0.25, 0.015, 0.0)
		elif btn == btn_chapters:
			_tween_world_reaction(0.08, 0.005, 0.0)
			_trigger_pillar_cyan_pulse()
		elif btn == btn_settings or btn == btn_exit:
			_tween_world_reaction(0.0, 0.0, 0.22)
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


func _trigger_pillar_cyan_pulse() -> void:
	if _cyan_tween != null and _cyan_tween.is_valid():
		_cyan_tween.kill()
	_cyan_tween = create_tween()
	_cyan_tween.set_ignore_time_scale(true)
	_cyan_tween.tween_property(self, "_hover_cyan_pulse", 0.95, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_cyan_tween.tween_property(self, "_hover_cyan_pulse", 0.24, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cyan_tween.tween_property(self, "_hover_cyan_pulse", 0.0, 0.45)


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


func _build_jashu_boot_grounding() -> void:
	# Soft dark elliptical contact shadow + faint water ripple directly beneath Jashu's boots on Layer 2.
	var sh_grad := Gradient.new()
	sh_grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	sh_grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.72),
		Color(0.02, 0.03, 0.05, 0.34),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var sh_tex := GradientTexture2D.new()
	sh_tex.gradient = sh_grad
	sh_tex.width = 128
	sh_tex.height = 40
	sh_tex.fill = GradientTexture2D.FILL_RADIAL
	sh_tex.fill_from = Vector2(0.5, 0.5)
	sh_tex.fill_to = Vector2(1.0, 0.5)

	_boot_shadow = TextureRect.new()
	_boot_shadow.name = "BootContactShadow"
	_boot_shadow.texture = sh_tex
	_boot_shadow.anchor_left = 0.68
	_boot_shadow.anchor_right = 0.90
	_boot_shadow.anchor_top = 0.91
	_boot_shadow.anchor_bottom = 0.985
	_boot_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer2_jashu.add_child(_boot_shadow)

	var rip_grad := Gradient.new()
	rip_grad.offsets = PackedFloat32Array([0.0, 0.58, 0.78, 1.0])
	rip_grad.colors = PackedColorArray([
		Color(0.92, 0.76, 0.44, 0.0),
		Color(0.92, 0.76, 0.44, 0.24),
		Color(0.55, 0.72, 0.85, 0.14),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var rip_tex := GradientTexture2D.new()
	rip_tex.gradient = rip_grad
	rip_tex.width = 128
	rip_tex.height = 28
	rip_tex.fill = GradientTexture2D.FILL_RADIAL
	rip_tex.fill_from = Vector2(0.5, 0.5)
	rip_tex.fill_to = Vector2(1.0, 0.5)

	_boot_ripple = TextureRect.new()
	_boot_ripple.name = "BootWaterRipple"
	_boot_ripple.texture = rip_tex
	_boot_ripple.anchor_left = 0.66
	_boot_ripple.anchor_right = 0.92
	_boot_ripple.anchor_top = 0.925
	_boot_ripple.anchor_bottom = 0.99
	_boot_ripple.pivot_offset = Vector2(160.0, 22.0)
	_boot_ripple.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer2_jashu.add_child(_boot_ripple)


func _on_settings_changed(_settings: Dictionary) -> void:
	refresh_buttons()
