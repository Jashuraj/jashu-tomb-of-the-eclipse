class_name IntroSequence
extends Control
## 4-slide Ken Burns Opening Intro (~75 s total, skippable) matching GDD Section 8.2.

const SLIDES: Array[Dictionary] = [
	{
		"texture": "res://assets/sprites/intro/slide_01.png",
		"duration": 18.0,
		"subtitle": "Three thousand years ago, the sun went black over Egypt.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.16, 1.16),
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-22.0, -10.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_02.png",
		"duration": 18.0,
		"subtitle": "They called him Nesu-Nakht—Victorious King. Forty-seven days later, his own court cut his throat.",
		"scale_from": Vector2(1.15, 1.15),
		"scale_to": Vector2(1.06, 1.06),
		"pan_from": Vector2(18.0, 6.0),
		"pan_to": Vector2(-12.0, -6.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_03.png",
		"duration": 19.0,
		"subtitle": "Some debts do not stay buried in the sand.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.15, 1.15),
		"pan_from": Vector2(-16.0, 8.0),
		"pan_to": Vector2(16.0, -8.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_04.png",
		"duration": 20.0,
		"subtitle": "Alexandria Harbor. Midnight. Forty-seven days to the next eclipse.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.18, 1.18),
		"pan_from": Vector2(0.0, 12.0),
		"pan_to": Vector2(0.0, -12.0),
	},
]

var _slide_index: int = 0
var _slide_elapsed: float = 0.0
var _finished: bool = false

@onready var slide_rect: TextureRect = $SlideClip/SlideRect
@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var skip_btn: Button = $SafeArea/RootVBox/TopRow/SkipBtn
@onready var subtitle_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubtitleLabel
@onready var progress_label: Label = $SafeArea/RootVBox/TopRow/SlideCounter


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	skip_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 24.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 24.0)
	)

	skip_btn.pressed.connect(skip_intro)
	slide_rect.offset_transform_enabled = true
	slide_rect.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(func(s: Dictionary) -> void:
		_apply_subtitle_size(str(s.get("subtitle_size", "normal")))
	)
	_show_slide(0)


func _process(delta: float) -> void:
	if _finished or _slide_index >= SLIDES.size():
		return
	var entry: Dictionary = SLIDES[_slide_index]
	var dur: float = float(entry["duration"])
	_slide_elapsed += delta
	var t: float = clampf(_slide_elapsed / maxf(dur, 0.1), 0.0, 1.0)
	slide_rect.offset_transform_scale = (entry["scale_from"] as Vector2).lerp(entry["scale_to"] as Vector2, t)
	slide_rect.offset_transform_position = (entry["pan_from"] as Vector2).lerp(entry["pan_to"] as Vector2, t)
	# Smooth fade in/out edges per slide
	var fade_alpha: float = 0.0
	if _slide_elapsed < 0.8:
		fade_alpha = 1.0 - (_slide_elapsed / 0.8)
	elif dur - _slide_elapsed < 0.8:
		fade_alpha = 1.0 - ((dur - _slide_elapsed) / 0.8)
	fade_rect.color.a = clampf(fade_alpha, 0.0, 1.0)
	if _slide_elapsed >= dur:
		_show_slide(_slide_index + 1)


func get_total_duration() -> float:
	var total: float = 0.0
	for entry: Dictionary in SLIDES:
		total += float(entry["duration"])
	return total


func get_current_slide_index() -> int:
	return _slide_index


func _show_slide(idx: int) -> void:
	if idx >= SLIDES.size():
		skip_intro()
		return
	_slide_index = idx
	_slide_elapsed = 0.0
	var entry: Dictionary = SLIDES[idx]
	var tex_path: String = str(entry["texture"])
	if ResourceLoader.exists(tex_path):
		slide_rect.texture = load(tex_path)
	else:
		push_warning("IntroSequence: missing slide texture '%s'" % tex_path)
	subtitle_label.text = str(entry["subtitle"])
	progress_label.text = "INTRO  %d / %d" % [idx + 1, SLIDES.size()]
	slide_rect.offset_transform_scale = entry["scale_from"]
	slide_rect.offset_transform_position = entry["pan_from"]


func _apply_subtitle_size(mode: String) -> void:
	var px: int = 28 if mode == "large" else 20
	subtitle_label.add_theme_font_size_override("font_size", px)


func skip_intro() -> void:
	if _finished:
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	_finished = true
	GameManager.start_level(1)
