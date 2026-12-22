class_name IntroSequence
extends Control
## 4-slide Ken Burns Opening Intro (~75 s total, skippable) with AAA Eclipse typography & progress bar.

const SLIDES: Array[Dictionary] = [
	{
		"texture": "res://assets/sprites/intro/slide_01.png",
		"duration": 18.0,
		"subtitle": "Three thousand years ago, the sky went black over Egypt.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.16, 1.16),
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-22.0, -10.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_02.png",
		"duration": 18.0,
		"subtitle": "Forty-seven days after crowning Nesu-Nakht, his own court killed him.",
		"scale_from": Vector2(1.15, 1.15),
		"scale_to": Vector2(1.06, 1.06),
		"pan_from": Vector2(18.0, 6.0),
		"pan_to": Vector2(-12.0, -6.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_03.png",
		"duration": 19.0,
		"subtitle": "Some debts never stay buried in the sand.",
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

const VO_PATHS: Array[String] = [
	"res://assets/audio/vo/intro_01.wav",
	"res://assets/audio/vo/intro_02.wav",
	"res://assets/audio/vo/intro_03.wav",
	"res://assets/audio/vo/intro_04.wav",
]
const VO_TAIL_SEC: float = 2.0

var _slide_index: int = 0
var _slide_elapsed: float = 0.0
var _slide_display_dur: float = 18.0
var _finished: bool = false

@onready var slide_rect: TextureRect = $SlideClip/SlideRect
@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var next_btn: Button = $SafeArea/RootVBox/TopRow/NextBtn
@onready var skip_btn: Button = $SafeArea/RootVBox/TopRow/SkipBtn
@onready var speaker_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SpeakerLabel
@onready var subtitle_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SubtitleLabel
@onready var slide_progress: ProgressBar = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SlideProgress
@onready var progress_label: Label = $SafeArea/RootVBox/TopRow/SlideCounter


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(progress_label, 12, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(speaker_label, 12, EclipseAAATheme.GOLD)
	EclipseAAATheme.style_primary_button(next_btn)
	subtitle_label.add_theme_color_override("font_color", EclipseAAATheme.IVORY)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	skip_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	next_btn.pressed.connect(advance_slide)
	skip_btn.pressed.connect(skip_intro)
	slide_rect.offset_transform_enabled = true
	slide_rect.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(_on_settings_changed)
	AudioManager.play_music(AudioManager.MUSIC_TITLE, 0.8)
	_show_slide(0)


func _exit_tree() -> void:
	AudioManager.stop_vo()
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 24.0)


func _on_settings_changed(s: Dictionary) -> void:
	_apply_subtitle_size(str(s.get("subtitle_size", "normal")))


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"jump"):
		advance_slide()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _finished or _slide_index >= SLIDES.size():
		return
	var entry: Dictionary = SLIDES[_slide_index]
	var dur: float = maxf(_slide_display_dur, 0.1)
	_slide_elapsed += delta
	var t: float = clampf(_slide_elapsed / dur, 0.0, 1.0)
	slide_progress.value = t
	slide_rect.offset_transform_scale = (entry["scale_from"] as Vector2).lerp(entry["scale_to"] as Vector2, t)
	slide_rect.offset_transform_position = (entry["pan_from"] as Vector2).lerp(entry["pan_to"] as Vector2, t)
	var fade_alpha: float = 0.0
	if _slide_elapsed < 0.7:
		fade_alpha = 1.0 - (_slide_elapsed / 0.7)
	elif dur - _slide_elapsed < 0.7:
		fade_alpha = 1.0 - ((dur - _slide_elapsed) / 0.7)
	fade_rect.color.a = clampf(fade_alpha, 0.0, 1.0)
	if _slide_elapsed >= dur:
		_show_slide(_slide_index + 1)


func advance_slide() -> void:
	if _finished:
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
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
	slide_progress.value = 0.0
	var entry: Dictionary = SLIDES[idx]
	var vo_path: String = VO_PATHS[idx] if idx < VO_PATHS.size() else ""
	var line_text: String = str(entry["subtitle"])
	var spk_text: String = "NARRATOR"
	if not vo_path.is_empty():
		var cid: String = vo_path.get_file().get_basename()
		var json_entry: Dictionary = DialogueManager.get_line(cid)
		if not json_entry.is_empty():
			line_text = str(json_entry.get("text", line_text))
			spk_text = str(json_entry.get("speaker", spk_text)).to_upper()
		AudioManager.play_vo(vo_path)
	var vo_len: float = AudioManager.last_vo_duration_sec
	_slide_display_dur = maxf(vo_len + VO_TAIL_SEC, 5.5) if vo_len > 0.1 else float(entry["duration"])
	var tex_path: String = str(entry["texture"])
	if ResourceLoader.exists(tex_path):
		slide_rect.texture = load(tex_path)
	else:
		push_warning("IntroSequence: missing slide texture '%s'" % tex_path)
	speaker_label.text = spk_text
	subtitle_label.text = line_text
	progress_label.text = "INTRO  %d / %d" % [idx + 1, SLIDES.size()]
	slide_rect.offset_transform_scale = entry["scale_from"]
	slide_rect.offset_transform_position = entry["pan_from"]


func _apply_subtitle_size(mode: String) -> void:
	var px: int = 26 if mode == "large" else 19
	subtitle_label.add_theme_font_size_override("font_size", px)


func skip_intro() -> void:
	if _finished:
		return
	AudioManager.stop_vo()
	AudioManager.play_sfx(&"ui_click", 0.04)
	_finished = true
	GameManager.start_level(1)
