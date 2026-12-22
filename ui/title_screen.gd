class_name TitleScreen
extends Node3D
## Boot and Title Screen with slow-panning Compatibility 2.5D doorway and spoiler-free menus.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")
const TITLE_BG_PATH: String = "res://assets/sprites/ui/title_bg.png"
const TITLE_LOGO_PATH: String = "res://assets/sprites/ui/title_logo.png"

var _time: float = 0.0
var _motes: Array[MeshInstance3D] = []
var _mote_base_pos: Array[Vector3] = []
var _settings_overlay: SettingsMenu = null

@onready var cam: Camera3D = $Backdrop/Camera3D
@onready var torch: OmniLight3D = $Backdrop/TorchLight
@onready var bg_art: TextureRect = $CanvasLayer/BgClip/BgArt
@onready var safe_area: MarginContainer = $CanvasLayer/SafeArea
@onready var btn_continue: Button = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/ButtonsVBox/ContinueBtn
@onready var btn_new_game: Button = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/ButtonsVBox/NewGameBtn
@onready var btn_level_select: Button = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/ButtonsVBox/LevelSelectBtn
@onready var btn_settings: Button = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/ButtonsVBox/SettingsBtn
@onready var btn_exit: Button = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/ButtonsVBox/ExitBtn
@onready var level_select_overlay: Control = $CanvasLayer/LevelSelectOverlay
@onready var level_select_safe: MarginContainer = $CanvasLayer/LevelSelectOverlay/SafeArea
@onready var s1_label: Label = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Label
@onready var s2_label: Label = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S2Label
@onready var s3_label: Label = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S3Label
@onready var l1_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level1Btn
@onready var l2_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level2Btn
@onready var l3_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level3Btn
@onready var l4_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level4Btn
@onready var l5_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level5Btn
@onready var l6_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level6Btn
@onready var l7_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level7Btn
@onready var l8_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level8Btn
@onready var l9_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level9Btn
@onready var l10_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/S1Row/Level10Btn
@onready var test_room_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/DebugRow/TestRoomBtn
@onready var ls_back_btn: Button = $CanvasLayer/LevelSelectOverlay/SafeArea/Center/Panel/VBox/BackBtn
@onready var title_logo: TextureRect = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/TitleLogo
@onready var title_label: Label = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/TitleLabel
@onready var tagline_label: Label = $CanvasLayer/SafeArea/LayoutHBox/MenuPanel/MenuVBox/TaglineLabel


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	title_label.text = GameManager.GAME_TITLE
	if ResourceLoader.exists(TITLE_LOGO_PATH):
		title_logo.texture = load(TITLE_LOGO_PATH)
		title_logo.visible = true
		title_label.visible = false
	else:
		title_logo.visible = false
		title_label.visible = true
	tagline_label.text = GameManager.TAGLINE
	AudioManager.stop_all_ambience()
	AudioManager.play_music(AudioManager.MUSIC_TITLE, 0.8)
	if ResourceLoader.exists(TITLE_BG_PATH):
		bg_art.texture = load(TITLE_BG_PATH)
		bg_art.offset_transform_enabled = true
		bg_art.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		bg_art.offset_transform_scale = Vector2(1.06, 1.06)
	s1_label.text = "Season 1: %s" % GameManager.get_season_public_title(1)
	s2_label.text = "Season 2: %s" % GameManager.get_season_public_title(2)
	s3_label.text = "Season 3: %s" % GameManager.get_season_public_title(3)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	_restore_title_buttons()
	_apply_safe_areas()
	get_viewport().size_changed.connect(_apply_safe_areas)

	refresh_buttons()
	_spawn_dust_motes()
	_apply_graphics_setting(str(SaveManager.get_settings().get("graphics_preset", "medium")))
	SaveManager.settings_changed.connect(_on_settings_changed)

	btn_continue.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.continue_game()
	)
	btn_new_game.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_new_game()
	)
	btn_level_select.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		_open_level_select()
	)
	btn_settings.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		_open_settings()
	)
	btn_exit.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		get_tree().quit(0)
	)

	l1_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(1)
	)
	l2_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(2)
	)
	l3_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(3)
	)
	l4_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(4)
	)
	l5_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(5)
	)
	l6_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(6)
	)
	l7_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(7)
	)
	l8_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(8)
	)
	l9_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(9)
	)
	l10_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_level(10)
	)
	test_room_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_test_room()
	)
	ls_back_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		level_select_overlay.visible = false
	)

	level_select_overlay.visible = false


func _process(delta: float) -> void:
	_time += delta
	cam.position.x = sin(_time * 0.16) * 1.15
	cam.position.y = 2.05 + cos(_time * 0.11) * 0.18
	cam.look_at(Vector3(0.0, 2.0, -3.5), Vector3.UP)
	torch.light_energy = 2.2 + sin(_time * 9.3) * 0.28 + cos(_time * 15.1) * 0.14
	if bg_art.texture != null:
		bg_art.offset_transform_scale = Vector2(1.06 + sin(_time * 0.12) * 0.02 + 0.02, 1.06 + sin(_time * 0.12) * 0.02 + 0.02)
		bg_art.offset_transform_position = Vector2(sin(_time * 0.16) * 18.0, cos(_time * 0.11) * 8.0)
	for i: int in _motes.size():
		var base: Vector3 = _mote_base_pos[i]
		var phase: float = float(i) * 1.37
		_motes[i].position = Vector3(
			base.x + sin(_time * 0.45 + phase) * 0.35,
			base.y + fmod(_time * 0.18 + phase, 3.6) - 1.2,
			base.z
		)


func refresh_buttons() -> void:
	btn_continue.visible = SaveManager.has_campaign_progress()
	btn_exit.visible = GameManager.should_show_exit_button()
	l1_btn.disabled = not SaveManager.is_level_unlocked(1)
	l2_btn.disabled = not SaveManager.is_level_unlocked(2)
	l2_btn.text = "L2: Hall of Erased Faces" if not l2_btn.disabled else "L2: LOCKED"
	l3_btn.disabled = not SaveManager.is_level_unlocked(3)
	l3_btn.text = "L3: Viaduct Chase" if not l3_btn.disabled else "L3: LOCKED"
	l4_btn.disabled = not SaveManager.is_level_unlocked(4)
	l4_btn.text = "L4: The Auction Ship" if not l4_btn.disabled else "L4: LOCKED"
	l5_btn.disabled = not SaveManager.is_level_unlocked(5)
	l5_btn.text = "L5: Fifty-Four Degrees" if not l5_btn.disabled else "L5: LOCKED"
	l6_btn.disabled = not SaveManager.is_level_unlocked(6)
	l6_btn.text = "L6: Two Doors, One Grave" if not l6_btn.disabled else "L6: LOCKED"
	l7_btn.disabled = not SaveManager.is_level_unlocked(7)
	l7_btn.text = "L7: The Angle Breaks" if not l7_btn.disabled else "L7: LOCKED"
	l8_btn.disabled = not SaveManager.is_level_unlocked(8)
	l8_btn.text = "L8: Red Dust Workbench" if not l8_btn.disabled else "L8: LOCKED"
	l9_btn.disabled = not SaveManager.is_level_unlocked(9)
	l9_btn.text = "L9: Forty-Three Degrees" if not l9_btn.disabled else "L9: LOCKED"
	l10_btn.disabled = not SaveManager.is_level_unlocked(10)
	l10_btn.text = "L10: Unfinished Giant" if not l10_btn.disabled else "L10: LOCKED"


func _restore_title_buttons() -> void:
	for b: Button in [btn_continue, btn_new_game, btn_level_select, btn_settings, btn_exit]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP


func _apply_safe_areas() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 44.0, 28.0, 28.0, 28.0)
	SafeAreaHelper.apply_margins(level_select_safe, get_viewport(), 28.0, 24.0, 28.0, 24.0)


func _spawn_dust_motes() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.95, 0.85, 0.55, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var box := BoxMesh.new()
	box.size = Vector3(0.055, 0.055, 0.055)
	var backdrop: Node3D = $Backdrop
	for i: int in 14:
		var m := MeshInstance3D.new()
		m.mesh = box
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pos := Vector3(
			-3.8 + float(i) * 0.58,
			1.2 + float(i % 4) * 0.65,
			-1.8 - float(i % 3) * 0.7
		)
		m.position = pos
		backdrop.add_child(m)
		_motes.append(m)
		_mote_base_pos.append(pos)


func _open_level_select() -> void:
	refresh_buttons()
	level_select_overlay.visible = true


func _open_settings() -> void:
	if _settings_overlay != null and is_instance_valid(_settings_overlay):
		return
	_settings_overlay = SETTINGS_SCENE.instantiate() as SettingsMenu
	$CanvasLayer.add_child(_settings_overlay)
	_settings_overlay.closed.connect(func() -> void:
		_settings_overlay = null
	)


func _on_settings_changed(settings: Dictionary) -> void:
	_apply_graphics_setting(str(settings.get("graphics_preset", "medium")))


func _apply_graphics_setting(preset: String) -> void:
	GameManager.apply_graphics_preset_to_lights($Backdrop, preset)
