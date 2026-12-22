class_name LevelCompleteScreen
extends Control
## Level Complete summary screen showing time, gold, shards, mind lies, and rank.

@onready var safe_area: MarginContainer = $SafeArea
@onready var title_label: Label = $SafeArea/Center/Panel/VBox/LevelTitle
@onready var time_label: Label = $SafeArea/Center/Panel/VBox/StatsGrid/TimeVal
@onready var gold_label: Label = $SafeArea/Center/Panel/VBox/StatsGrid/GoldVal
@onready var shards_label: Label = $SafeArea/Center/Panel/VBox/StatsGrid/ShardsVal
@onready var lies_label: Label = $SafeArea/Center/Panel/VBox/StatsGrid/LiesVal
@onready var rank_label: Label = $SafeArea/Center/Panel/VBox/RankLabel
@onready var next_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/NextBtn
@onready var replay_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/ReplayBtn
@onready var title_btn: Button = $SafeArea/Center/Panel/VBox/TitleBtn


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("LEVEL COMPLETE")
		EclipseAAATheme.style_header(header, 26, EclipseAAATheme.GOLD_BRIGHT)
	var panel: PanelContainer = get_node_or_null("SafeArea/Center/Panel") as PanelContainer
	if panel != null:
		panel.remove_theme_stylebox_override("panel")
	EclipseAAATheme.style_header(rank_label, 22, EclipseAAATheme.GOLD_BRIGHT)
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [next_btn, replay_btn, title_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)
	)

	apply_summary(GameManager.pending_level_summary)
	next_btn.pressed.connect(_on_next)
	replay_btn.pressed.connect(_on_replay)
	title_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.load_scene(GameManager.TITLE_SCENE_PATH)
	)


func apply_summary(summary: Dictionary) -> void:
	var lvl: int = int(summary.get("level", 1))
	var season: int = int(summary.get("season", 1))
	var lvl_title: String = str(summary.get("title", "Rain on Pier Nine"))
	title_label.text = "SEASON %d | LEVEL %d: %s" % [season, lvl, lvl_title.to_upper()]
	time_label.text = SafeAreaHelper.format_time_mm_ss(float(summary.get("time_sec", 0.0)))
	gold_label.text = str(int(summary.get("gold", 0)))
	shards_label.text = "%d / 4" % int(summary.get("shards", 0))
	lies_label.text = "%d / %d" % [int(summary.get("mind_lies_broken", 0)), int(summary.get("mind_lies_total", 0))]
	rank_label.text = "RANK: %s" % str(summary.get("rank", "B"))
	var next_lvl: int = lvl + 1
	var has_next: bool = GameManager.LEVEL_SCENES.has(next_lvl) and ResourceLoader.exists(str(GameManager.LEVEL_SCENES[next_lvl]))
	next_btn.visible = has_next


func _on_next() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var lvl: int = int(GameManager.pending_level_summary.get("level", 1))
	GameManager.start_level(lvl + 1)


func _on_replay() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var lvl: int = int(GameManager.pending_level_summary.get("level", 1))
	GameManager.start_level(lvl)
