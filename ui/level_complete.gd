class_name LevelCompleteScreen
extends Control
## AAA Mission Debrief screen with level backdrop, drifting dust motes,
## animated stat count-up, sculpted Rank Medallion stamp, and TransitionManager routing.

const STORY_DEBRIEFS_PATH: String = "res://data/story_debriefs_s1.json"
const LEADERBOARD_SCENE: PackedScene = preload("res://ui/leaderboard_overlay.tscn")

var _leaderboard_overlay: LeaderboardOverlay = null

var _count_tween: Tween = null
var _stamp_tween: Tween = null
var _story_tween: Tween = null
var _story_cache: Dictionary = {}
var _story_panel: PanelContainer = null
var _story_beat_lbl: Label = null
var _story_body_lbl: Label = null
var _story_next_lbl: Label = null
var _ken_time: float = 0.0

@onready var backdrop_tex: TextureRect = $BackdropTex
@onready var vignette_rect: TextureRect = $Vignette
@onready var dust_particles: CPUParticles2D = $DustParticles
@onready var safe_area: MarginContainer = $SafeArea
@onready var header_label: Label = $SafeArea/Center/Panel/VBox/HeaderBlock/Header
@onready var title_label: Label = $SafeArea/Center/Panel/VBox/HeaderBlock/LevelTitle
@onready var time_label: Label = $SafeArea/Center/Panel/VBox/DebriefCols/StatsCol/TimeRow/TimeVal
@onready var gold_label: Label = $SafeArea/Center/Panel/VBox/DebriefCols/StatsCol/GoldRow/GoldVal
@onready var shards_label: Label = $SafeArea/Center/Panel/VBox/DebriefCols/StatsCol/ShardsRow/ShardsVal
@onready var lies_label: Label = $SafeArea/Center/Panel/VBox/DebriefCols/StatsCol/LiesRow/LiesVal
@onready var medallion: PanelContainer = $SafeArea/Center/Panel/VBox/DebriefCols/RankCol/Medallion
@onready var rank_letter: Label = $SafeArea/Center/Panel/VBox/DebriefCols/RankCol/Medallion/RankLetter
@onready var rank_label: Label = $SafeArea/Center/Panel/VBox/DebriefCols/RankCol/RankLabel
@onready var next_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/NextBtn
@onready var replay_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/ReplayBtn
@onready var title_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/TitleBtn


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	EclipseAAATheme.apply_to(self)

	header_label.text = EclipseAAATheme.format_tracked("LEVEL COMPLETE")
	EclipseAAATheme.style_header(header_label, 30, EclipseAAATheme.GOLD_BRIGHT)
	title_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	title_label.add_theme_font_size_override("font_size", 13)
	title_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)

	for lbl: Label in [time_label, gold_label, shards_label, lies_label]:
		EclipseAAATheme.style_header(lbl, 19, EclipseAAATheme.IVORY)
	EclipseAAATheme.style_header(rank_label, 16, EclipseAAATheme.GOLD_BRIGHT)

	_setup_vignette_and_dust()
	_ensure_story_panel()
	backdrop_tex.offset_transform_enabled = true
	backdrop_tex.offset_transform_pivot_ratio = Vector2(0.5, 0.5)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [next_btn, replay_btn, title_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 28.0, 22.0, 28.0, 22.0)
	get_viewport().size_changed.connect(_apply_safe)

	apply_summary(GameManager.pending_level_summary)
	next_btn.pressed.connect(_on_next)
	replay_btn.pressed.connect(_on_replay)
	_ensure_leaderboard_btn()
	title_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.clear_level_run_state()
		GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
	)


func _process(delta: float) -> void:
	_ken_time += delta
	if backdrop_tex != null:
		var s: float = 1.06 + 0.03 * (0.5 + 0.5 * sin(_ken_time * 0.22))
		backdrop_tex.offset_transform_scale = Vector2(s, s)
		backdrop_tex.offset_transform_position = Vector2(sin(_ken_time * 0.16) * 14.0, cos(_ken_time * 0.13) * 6.0)


func _ensure_story_panel() -> void:
	if _story_panel != null:
		return
	var vbox: VBoxContainer = $SafeArea/Center/Panel/VBox as VBoxContainer
	_story_panel = PanelContainer.new()
	_story_panel.name = "StoryDebriefPanel"
	_story_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.028, 0.022, 0.018, 0.88)
	sb.border_width_left = 3
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.90, 0.70, 0.32, 0.82)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	_story_panel.add_theme_stylebox_override("panel", sb)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_panel.add_child(inner)

	_story_beat_lbl = Label.new()
	EclipseAAATheme.style_header(_story_beat_lbl, 12, EclipseAAATheme.GOLD_BRIGHT)
	_story_beat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_story_beat_lbl)

	_story_body_lbl = Label.new()
	_story_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_body_lbl.add_theme_font_size_override("font_size", 15)
	_story_body_lbl.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	_story_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_story_body_lbl)

	_story_next_lbl = Label.new()
	_story_next_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_next_lbl.add_theme_font_size_override("font_size", 12)
	_story_next_lbl.add_theme_color_override("font_color", Color(0.88, 0.78, 0.56, 0.96))
	_story_next_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_story_next_lbl)

	vbox.add_child(_story_panel)
	vbox.move_child(_story_panel, 1)


func _get_story_debrief(lvl: int) -> Dictionary:
	if _story_cache.is_empty() and FileAccess.file_exists(STORY_DEBRIEFS_PATH):
		var f: FileAccess = FileAccess.open(STORY_DEBRIEFS_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				_story_cache = parsed as Dictionary
	return _story_cache.get(str(lvl), {}) as Dictionary


func _exit_tree() -> void:
	if _story_tween != null and _story_tween.is_valid():
		_story_tween.kill()
		_story_tween = null
	if _count_tween != null and _count_tween.is_valid():
		_count_tween.kill()
		_count_tween = null
	if _stamp_tween != null and _stamp_tween.is_valid():
		_stamp_tween.kill()
		_stamp_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 28.0, 22.0, 28.0, 22.0)


func _setup_vignette_and_dust() -> void:
	var vig_grad := Gradient.new()
	vig_grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	vig_grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.02, 0.025, 0.04, 0.25),
		Color(0.015, 0.018, 0.028, 0.80),
	])
	var vig_tex := GradientTexture2D.new()
	vig_tex.gradient = vig_grad
	vig_tex.width = 256
	vig_tex.height = 256
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.5, 0.5)
	vig_tex.fill_to = Vector2(1.15, 1.15)
	vignette_rect.texture = vig_tex

	var dot_grad := Gradient.new()
	dot_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	dot_grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.58, 0.88),
		Color(0.86, 0.68, 0.34, 0.35),
		Color(0.78, 0.62, 0.28, 0.0),
	])
	var dot_tex := GradientTexture2D.new()
	dot_tex.gradient = dot_grad
	dot_tex.width = 20
	dot_tex.height = 20
	dot_tex.fill = GradientTexture2D.FILL_RADIAL
	dot_tex.fill_from = Vector2(0.5, 0.5)
	dot_tex.fill_to = Vector2(1.0, 0.5)
	dust_particles.texture = dot_tex
	dust_particles.emitting = true


func _resolve_level_backdrop(level_num: int) -> Texture2D:
	for entry: Dictionary in ChapterSelectOverlay.CHAPTERS:
		if int(entry["level"]) == level_num:
			var p: String = str(entry["bg"])
			if ResourceLoader.exists(p):
				return load(p) as Texture2D
			var fb: String = str(entry["fallback_bg"])
			if ResourceLoader.exists(fb):
				return load(fb) as Texture2D
	if ResourceLoader.exists("res://assets/textures/backgrounds/bg_l1_pier_nine.png"):
		return load("res://assets/textures/backgrounds/bg_l1_pier_nine.png") as Texture2D
	return null


func _style_medallion(rank: String) -> void:
	var border_col: Color = EclipseAAATheme.GOLD_BRIGHT if (rank == "S" or rank == "A") else (EclipseAAATheme.GOLD if rank == "B" else EclipseAAATheme.CRIMSON)
	var bg_col: Color = Color(0.10, 0.08, 0.04, 0.94) if (rank == "S" or rank == "A") else Color(0.08, 0.05, 0.05, 0.94)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_width_left = 3
	sb.border_width_top = 3
	sb.border_width_right = 3
	sb.border_width_bottom = 3
	sb.border_color = border_col
	sb.corner_radius_top_left = 69
	sb.corner_radius_top_right = 69
	sb.corner_radius_bottom_right = 69
	sb.corner_radius_bottom_left = 69
	sb.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.30)
	sb.shadow_size = 18
	medallion.add_theme_stylebox_override("panel", sb)
	rank_letter.text = rank
	EclipseAAATheme.style_header(rank_letter, 62, border_col)


func apply_summary(summary: Dictionary) -> void:
	var lvl: int = maxi(1, int(summary.get("level", 1)))
	var season: int = maxi(1, int(summary.get("season", 1)))
	var lvl_title: String = str(summary.get("title", ChapterSelectOverlay.get_chapter_title(lvl)))
	var roman_s: String = "I" if season == 1 else ("II" if season == 2 else "III")
	title_label.text = "SEASON %s  •  CHAPTER %02d — %s" % [roman_s, lvl, lvl_title.to_upper()]

	var target_time: float = float(summary.get("time_sec", 0.0))
	var target_gold: int = int(summary.get("gold", 0))
	var target_shards: int = int(summary.get("shards", 0))
	var target_lies_b: int = int(summary.get("mind_lies_broken", 0))
	var target_lies_t: int = int(summary.get("mind_lies_total", 0))
	var rank: String = str(summary.get("rank", "B"))

	backdrop_tex.texture = _resolve_level_backdrop(lvl)
	_ensure_story_panel()
	var story: Dictionary = _get_story_debrief(lvl)
	if not story.is_empty():
		_story_panel.visible = true
		_story_beat_lbl.text = "CHAPTER %02d STORY  •  %s" % [lvl, str(story.get("beat", ""))]
		var full_body: String = str(story.get("happened", ""))
		_story_next_lbl.text = "NEXT LEAD: " + str(story.get("next", ""))
		if DisplayServer.get_name() == "headless":
			_story_body_lbl.text = full_body
		else:
			_story_body_lbl.text = ""
			if _story_tween != null and _story_tween.is_valid():
				_story_tween.kill()
			_story_tween = create_tween()
			_story_tween.set_ignore_time_scale(true)
			_story_tween.tween_method(func(n: float) -> void:
				_story_body_lbl.text = full_body.substr(0, int(round(n)))
			, 0.0, float(full_body.length()), 1.4)
	else:
		_story_panel.visible = false
	_style_medallion(rank)
	rank_label.text = "RANK: %s" % rank

	var next_lvl: int = lvl + 1
	var has_next: bool = (lvl < 20) and GameManager.LEVEL_SCENES.has(next_lvl) and ResourceLoader.exists(str(GameManager.LEVEL_SCENES[next_lvl]))
	next_btn.visible = has_next
	if lvl == 20:
		header_label.text = EclipseAAATheme.format_tracked("SEASON I COMPLETE")
		title_label.text = "THE CAVE IS SEALED. BENEATH THE SAND, FORTY-SEVEN DAYS BEGIN."
	else:
		header_label.text = EclipseAAATheme.format_tracked("LEVEL COMPLETE")

	if DisplayServer.get_name() == "headless":
		time_label.text = SafeAreaHelper.format_time_mm_ss(target_time)
		gold_label.text = str(target_gold)
		shards_label.text = "%d / 4" % target_shards
		lies_label.text = "%d / %d" % [target_lies_b, target_lies_t]
		return

	# Animated 0.6 s stat count-up + sculpted medallion stamp overshoot tween.
	time_label.text = "00:00"
	gold_label.text = "0"
	shards_label.text = "0 / 4"
	lies_label.text = "0 / %d" % target_lies_t
	if _count_tween != null and _count_tween.is_valid():
		_count_tween.kill()
	_count_tween = create_tween()
	_count_tween.set_ignore_time_scale(true)
	_count_tween.tween_method(func(p: float) -> void:
		time_label.text = SafeAreaHelper.format_time_mm_ss(target_time * p)
		gold_label.text = str(int(round(float(target_gold) * p)))
		shards_label.text = "%d / 4" % int(round(float(target_shards) * p))
		lies_label.text = "%d / %d" % [int(round(float(target_lies_b) * p)), target_lies_t]
	, 0.0, 1.0, 0.60).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	medallion.pivot_offset = Vector2(69.0, 69.0)
	medallion.scale = Vector2(1.65, 1.65)
	medallion.modulate.a = 0.0
	if _stamp_tween != null and _stamp_tween.is_valid():
		_stamp_tween.kill()
	_stamp_tween = create_tween()
	_stamp_tween.set_ignore_time_scale(true)
	_stamp_tween.set_parallel(true)
	_stamp_tween.tween_property(medallion, "scale", Vector2.ONE, 0.42).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_stamp_tween.tween_property(medallion, "modulate:a", 1.0, 0.20).set_delay(0.18)
	_stamp_tween.chain().tween_callback(func() -> void:
		AudioManager.play_sfx(&"sword_parry_clang", 0.04, -7.0)
	)


func _on_next() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var lvl: int = int(GameManager.pending_level_summary.get("level", 1))
	GameManager.clear_level_run_state()
	GameManager.start_level(lvl + 1)


func _on_replay() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var lvl: int = int(GameManager.pending_level_summary.get("level", 1))
	GameManager.clear_level_run_state()
	GameManager.start_level(lvl)


func _ensure_leaderboard_btn() -> void:
	var row: HBoxContainer = $SafeArea/Center/Panel/VBox/BtnRow as HBoxContainer
	if row == null or row.get_node_or_null("LeaderboardBtn") != null:
		return
	var lb_btn := Button.new()
	lb_btn.name = "LeaderboardBtn"
	lb_btn.text = "LEADERBOARD"
	lb_btn.custom_minimum_size = Vector2(142.0, 40.0)
	lb_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	EgyptianTempleUI.style_temple_btn(lb_btn, 12)
	lb_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		if _leaderboard_overlay != null and is_instance_valid(_leaderboard_overlay):
			return
		_leaderboard_overlay = LEADERBOARD_SCENE.instantiate() as LeaderboardOverlay
		add_child(_leaderboard_overlay)
		_leaderboard_overlay.closed.connect(func() -> void:
			_leaderboard_overlay = null
		)
	)
	row.add_child(lb_btn)
