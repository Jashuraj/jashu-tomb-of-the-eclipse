class_name ComicSequencePlayer
extends Control
## ONE reusable data-driven graphic-novel player for Prologue + Levels 01-16 (D13/D16).
## Supports opening, mid, ending, and prologue JSON sequences, zero baked text in art,
## multi-speaker captions, SFX cues, Ken Burns motion, auto-play, pause, skip, and replay mode.

signal sequence_finished(sequence_type: String, completed: bool)
signal panel_changed(panel_index: int, panel_count: int)

const VO_TAIL_SEC: float = 0.95
const VO_END_TAIL_SEC: float = 1.25
const SLIDE_INPUT_GUARD_SEC: float = 0.55

const MOTION_PRESETS: Array[Dictionary] = [
	{"s0": Vector2(1.03, 1.03), "s1": Vector2(1.10, 1.10), "p0": Vector2(0.0, 0.0), "p1": Vector2(-16.0, -6.0)},
	{"s0": Vector2(1.09, 1.09), "s1": Vector2(1.03, 1.03), "p0": Vector2(12.0, 4.0), "p1": Vector2(-10.0, -4.0)},
	{"s0": Vector2(1.03, 1.03), "s1": Vector2(1.09, 1.09), "p0": Vector2(-12.0, 5.0), "p1": Vector2(10.0, -5.0)},
	{"s0": Vector2(1.04, 1.04), "s1": Vector2(1.11, 1.11), "p0": Vector2(0.0, 6.0), "p1": Vector2(0.0, -8.0)},
]

var _scenes: Array[Dictionary] = []
var _sequence_type: String = "opening"
var _sequence_title: String = ""
var _final_cta_text: String = "CONTINUE"
var _auto_play: bool = true
var _replay_mode: bool = false
var _slide_index: int = 0
var _slide_elapsed: float = 0.0
var _slide_display_dur: float = 6.0
var _vo_was_busy: bool = false
var _vo_tail_elapsed: float = 0.0
var _slide_vo_expected_sec: float = 0.0
var _completed_naturally: bool = false
var _knock_played: bool = false
var _paused: bool = false
var _finished: bool = false
var _next_scene_path: String = ""
var _panel_vo_lines: Array[Dictionary] = []
var _panel_vo_index: int = 0
var _panel_vo_active: bool = false
var _panel_vo_context: String = ""

@onready var slide_rect: TextureRect = $SlideClip/SlideRect
@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var back_btn: Button = $SafeArea/RootVBox/TopRow/BackBtn
@onready var auto_btn: Button = $SafeArea/RootVBox/TopRow/AutoBtn
@onready var pause_btn: Button = $SafeArea/RootVBox/TopRow/PauseBtn
@onready var next_btn: Button = $SafeArea/RootVBox/TopRow/NextBtn
@onready var skip_btn: Button = $SafeArea/RootVBox/TopRow/SkipBtn
@onready var progress_label: Label = $SafeArea/RootVBox/TopRow/TitlePill/SlideCounter
@onready var subtitle_panel: PanelContainer = $SafeArea/RootVBox/SubtitlePanel
@onready var speaker_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/MetaRow/SpeakerLabel
@onready var time_tag_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/MetaRow/TimeTagLabel
@onready var subtitle_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SubtitleLabel
@onready var slide_progress: ProgressBar = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SlideProgress


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(progress_label, 12, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(speaker_label, 11, EclipseAAATheme.GOLD_BRIGHT)
	time_tag_label.add_theme_font_size_override("font_size", 11)
	time_tag_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	subtitle_label.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	EclipseAAATheme.style_primary_button(next_btn)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [back_btn, auto_btn, pause_btn, next_btn, skip_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.size_changed.connect(_apply_safe)

	back_btn.pressed.connect(prev_slide)
	auto_btn.pressed.connect(toggle_auto_play)
	pause_btn.pressed.connect(toggle_pause)
	next_btn.pressed.connect(advance_slide)
	skip_btn.pressed.connect(skip_sequence)

	slide_rect.offset_transform_enabled = true
	slide_rect.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_apply_settings(SaveManager.get_settings())
	SaveManager.settings_changed.connect(_on_settings_changed)
	if AudioManager._vo_player != null and not AudioManager._vo_player.finished.is_connected(_on_panel_vo_finished):
		AudioManager._vo_player.finished.connect(_on_panel_vo_finished)


func _exit_tree() -> void:
	_panel_vo_active = false
	_panel_vo_lines.clear()
	if not _completed_naturally:
		AudioManager.stop_vo()
	if AudioManager._vo_player != null and AudioManager._vo_player.finished.is_connected(_on_panel_vo_finished):
		AudioManager._vo_player.finished.disconnect(_on_panel_vo_finished)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func load_sequence(json_path: String, opts: Dictionary = {}) -> bool:
	_scenes.clear()
	_finished = false
	_paused = false
	_replay_mode = bool(opts.get("replay_mode", false))
	_next_scene_path = str(opts.get("next_scene_path", ""))
	_final_cta_text = str(opts.get("final_cta_text", "BEGIN" if _sequence_type == "opening" else "CONTINUE"))
	_auto_play = bool(opts.get("auto_play", true))
	auto_btn.text = "AUTO: ON" if _auto_play else "AUTO: OFF"
	pause_btn.text = "PAUSE"

	if not FileAccess.file_exists(json_path):
		push_warning("ComicSequencePlayer: missing sequence '%s'" % json_path)
		finish_sequence(false)
		return false
	var f: FileAccess = FileAccess.open(json_path, FileAccess.READ)
	if f == null:
		finish_sequence(false)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		finish_sequence(false)
		return false

	var d: Dictionary = parsed as Dictionary
	_sequence_type = str(d.get("sequence_type", opts.get("sequence_type", "opening")))
	_sequence_title = str(d.get("title", _sequence_type.to_upper()))
	if not opts.has("final_cta_text"):
		_final_cta_text = "PLAY LEVEL 1" if _sequence_type == "prologue" else ("START MISSION" if _sequence_type == "opening" else "CONTINUE")
	# Dialogue-only storytelling: silence ambience, rain, alarm, and background music.
	AudioManager.stop_all_ambience()
	AudioManager.stop_music(0.2)

	var raw_list: Variant = d.get("scenes", d.get("panels", []))
	if typeof(raw_list) == TYPE_ARRAY:
		for item: Variant in raw_list:
			if typeof(item) == TYPE_DICTIONARY:
				_scenes.append(item as Dictionary)
	if _scenes.is_empty():
		finish_sequence(false)
		return false

	# Dialogue-only storytelling: silence ambience, rain, alarm, and background music.
	AudioManager.stop_all_ambience()
	AudioManager.stop_music(0.2)
	_show_slide(0)
	return true


func load_inline_sequence(entries: Array[Dictionary], title: String, seq_type: String = "opening", opts: Dictionary = {}) -> void:
	_scenes = entries.duplicate(true)
	_sequence_title = title
	_sequence_type = seq_type
	_replay_mode = bool(opts.get("replay_mode", false))
	_next_scene_path = str(opts.get("next_scene_path", ""))
	_final_cta_text = str(opts.get("final_cta_text", "START MISSION"))
	_auto_play = bool(opts.get("auto_play", true))
	_finished = false
	_paused = false
	auto_btn.text = "AUTO: ON" if _auto_play else "AUTO: OFF"
	pause_btn.text = "PAUSE"
	if _scenes.is_empty():
		finish_sequence(false)
		return
	# Dialogue-only storytelling: silence ambience, rain, alarm, and background music.
	AudioManager.stop_all_ambience()
	AudioManager.stop_music(0.2)
	_show_slide(0)


func _apply_safe() -> void:
	var vp: Viewport = get_viewport()
	if vp != null:
		SafeAreaHelper.apply_margins(safe_area, vp, 24.0, 16.0, 24.0, 20.0)


func _on_settings_changed(s: Dictionary) -> void:
	_apply_settings(s)


func _apply_settings(s: Dictionary) -> void:
	var px: int = 22 if str(s.get("subtitle_size", "normal")) == "large" else 17
	subtitle_label.add_theme_font_size_override("font_size", px)
	var sub_on: bool = bool(s.get("subtitle_enabled", true))
	subtitle_panel.visible = sub_on


func _unhandled_input(event: InputEvent) -> void:
	if _finished or not visible:
		return
	# Prevent buffered level-exit Jump/Interact/Accept presses from skipping the ending voice!
	if _slide_elapsed < SLIDE_INPUT_GUARD_SEC and (event.is_action_pressed(&"interact") or event.is_action_pressed(&"jump") or event.is_action_pressed(&"ui_accept")):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"jump"):
		advance_slide()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		prev_slide()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _finished or _paused or not visible or _slide_index >= _scenes.size():
		return
	var entry: Dictionary = _scenes[_slide_index]
	var preset: Dictionary = MOTION_PRESETS[_slide_index % MOTION_PRESETS.size()]
	var dur: float = maxf(_slide_display_dur, 0.1)
	_slide_elapsed += delta
	var t: float = clampf(_slide_elapsed / dur, 0.0, 1.0)
	slide_progress.value = t
	slide_rect.offset_transform_scale = (preset["s0"] as Vector2).lerp(preset["s1"] as Vector2, t)
	slide_rect.offset_transform_position = (preset["p0"] as Vector2).lerp(preset["p1"] as Vector2, t)

	if bool(entry.get("knock_sfx", false)) and not _knock_played:
		var kd: float = float(entry.get("knock_delay_sec", 8.6))
		if _slide_elapsed >= kd:
			_knock_played = true
			AudioManager.play_sfx(&"crate_knock_three", 0.0, 2.5)

	var is_last_slide: bool = (_slide_index >= _scenes.size() - 1)
	var tail_req: float = VO_END_TAIL_SEC if is_last_slide else VO_TAIL_SEC
	var vo_busy: bool = AudioManager.is_vo_playing() or _panel_vo_active
	if vo_busy:
		_vo_was_busy = true
		_vo_tail_elapsed = 0.0
	elif _vo_was_busy:
		_vo_tail_elapsed += delta
	# Wait until real VO finishes + clean tail AND at least the measured clip duration (protects against Web/Android AudioStreamPlayer flicker).
	var min_vo_hold: bool = (_slide_vo_expected_sec > 0.1) and (_slide_elapsed < _slide_vo_expected_sec + tail_req)
	var vo_holding: bool = min_vo_hold or (_vo_was_busy and (vo_busy or _vo_tail_elapsed < tail_req))
	var safety_cap: float = maxf(maxf(_slide_vo_expected_sec + 12.0, dur + 22.0), 50.0)

	var fade_alpha: float = 0.0
	if _slide_elapsed < 0.35:
		fade_alpha = 1.0 - (_slide_elapsed / 0.35)
	elif _auto_play and not vo_holding and dur - _slide_elapsed < 0.35:
		fade_alpha = 1.0 - ((dur - _slide_elapsed) / 0.35)
	fade_rect.color.a = clampf(fade_alpha, 0.0, 1.0)

	if _auto_play and ((_slide_elapsed >= dur and not vo_holding) or (_slide_elapsed >= safety_cap and not vo_busy)):
		_show_slide(_slide_index + 1)


func advance_slide() -> void:
	if _finished:
		return
	_paused = false
	pause_btn.text = "PAUSE"
	AudioManager.play_sfx(&"comic_page_turn", 0.04, -5.0)
	_show_slide(_slide_index + 1)


func prev_slide() -> void:
	if _finished or _slide_index <= 0:
		return
	_paused = false
	pause_btn.text = "PAUSE"
	AudioManager.play_sfx(&"comic_page_turn", 0.04, -5.0)
	_show_slide(_slide_index - 1)


func toggle_pause() -> void:
	if _finished:
		return
	_paused = not _paused
	pause_btn.text = "RESUME" if _paused else "PAUSE"
	if AudioManager._vo_player != null:
		AudioManager._vo_player.stream_paused = _paused


func toggle_auto_play() -> void:
	_auto_play = not _auto_play
	auto_btn.text = "AUTO: ON" if _auto_play else "AUTO: OFF"


func skip_sequence() -> void:
	if _finished:
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	finish_sequence(false)


func finish_sequence(completed: bool) -> void:
	if _finished:
		return
	_finished = true
	_completed_naturally = completed
	_panel_vo_active = false
	_panel_vo_lines.clear()
	if not completed:
		AudioManager.stop_vo()
	sequence_finished.emit(_sequence_type, completed)
	if not _replay_mode and not _next_scene_path.is_empty():
		TransitionManager.transition_to_scene(_next_scene_path)


func get_scene_count() -> int:
	return _scenes.size()


func get_total_duration() -> float:
	var total: float = 0.0
	for entry: Dictionary in _scenes:
		total += float(entry.get("duration_sec", 6.0)) + VO_TAIL_SEC
	return total


func get_current_slide_index() -> int:
	return _slide_index


func _start_panel_vo_turns(turns: Array, panel_index: int) -> void:
	_panel_vo_lines.clear()
	_panel_vo_index = 0
	_panel_vo_active = false
	for raw_turn: Variant in turns:
		if typeof(raw_turn) == TYPE_DICTIONARY:
			_panel_vo_lines.append(raw_turn as Dictionary)
	if _panel_vo_lines.is_empty():
		return
	_panel_vo_context = "Comic '%s' panel %d" % [_sequence_title, panel_index + 1]
	# Dummy audio drivers do not emit finished; headless suites validate assets separately.
	if not AudioManager._can_submit_playback():
		return
	_panel_vo_active = true
	_play_next_panel_vo_turn()


func _play_next_panel_vo_turn() -> void:
	while _panel_vo_index < _panel_vo_lines.size():
		var turn: Dictionary = _panel_vo_lines[_panel_vo_index]
		_panel_vo_index += 1
		var speaker: String = str(turn.get("speaker", ""))
		var line: String = str(turn.get("line", ""))
		var path: String = str(turn.get("vo_path", ""))
		if speaker.strip_edges().is_empty() or line.strip_edges().is_empty() or path.is_empty():
			push_warning("ComicSequencePlayer: invalid VO turn. %s | speaker='%s' | line='%s' | path='%s'" % [_panel_vo_context, speaker, line, path])
			continue
		speaker_label.text = speaker
		subtitle_label.text = line
		if AudioManager.play_vo(path, "%s | %s | %s" % [_panel_vo_context, speaker, line]):
			return
	_panel_vo_active = false


func _on_panel_vo_finished() -> void:
	if _panel_vo_active:
		_play_next_panel_vo_turn()


func _show_slide(idx: int) -> void:
	_panel_vo_active = false
	_panel_vo_lines.clear()
	_panel_vo_index = 0
	AudioManager.stop_vo()
	if idx >= _scenes.size():
		finish_sequence(true)
		return
	_slide_index = idx
	_slide_elapsed = 0.0
	_vo_was_busy = false
	_vo_tail_elapsed = 0.0
	_slide_vo_expected_sec = 0.0
	_completed_naturally = false
	_knock_played = false
	slide_progress.value = 0.0
	var entry: Dictionary = _scenes[idx]
	var total_n: int = _scenes.size()
	var is_last: bool = (idx == total_n - 1)

	back_btn.disabled = (idx == 0)
	next_btn.text = _final_cta_text if is_last else "NEXT"
	progress_label.text = "%s  •  %d / %d  —  %s" % [_sequence_title, idx + 1, total_n, str(entry.get("title", ""))]
	speaker_label.text = str(entry.get("speaker", "NARRATOR"))
	time_tag_label.text = str(entry.get("time_tag", ""))
	subtitle_label.text = str(entry.get("subtitle", ""))

	var tex_path: String = str(entry.get("image", ""))
	if ResourceLoader.exists(tex_path):
		slide_rect.texture = load(tex_path) as Texture2D
	else:
		push_warning("ComicSequencePlayer: missing panel '%s'" % tex_path)

	# Panel SFX intentionally suppressed during storytelling so only dialogue VO plays.

	var panel_speaker: String = str(entry.get("speaker", "NARRATOR"))
	var panel_subtitle: String = str(entry.get("subtitle", ""))
	var vo_turns: Array = entry.get("vo_lines", [])
	var vo_len: float = 0.0
	var fallback_dur: float = float(entry.get("duration_sec", 6.0))
	if not vo_turns.is_empty():
		for turn_raw: Variant in vo_turns:
			if typeof(turn_raw) == TYPE_DICTIONARY:
				vo_len += maxf(0.0, float((turn_raw as Dictionary).get("duration_sec", 0.0)))
		_start_panel_vo_turns(vo_turns, idx)
	else:
		var vo_path: String = str(entry.get("vo_path", ""))
		if vo_path.is_empty() or not ResourceLoader.exists(vo_path):
			vo_path = DialogueManager.resolve_vo_path(panel_speaker, panel_subtitle)
		if not vo_path.is_empty():
			AudioManager.play_vo(vo_path, "Comic '%s' panel %d | %s | %s" % [_sequence_title, idx + 1, panel_speaker, panel_subtitle])
			vo_len = AudioManager.last_vo_duration_sec
		else:
			if not panel_subtitle.strip_edges().is_empty():
				push_warning("ComicSequencePlayer: silent spoken panel. Sequence='%s' panel=%d speaker='%s' subtitle='%s'. Add a matching entry to %s." % [_sequence_title, idx + 1, panel_speaker, panel_subtitle, DialogueManager.VOICE_MANIFEST_PATH])
	_slide_vo_expected_sec = vo_len
	_slide_display_dur = maxf(vo_len + VO_END_TAIL_SEC, fallback_dur) if vo_len > 0.1 else fallback_dur

	var preset: Dictionary = MOTION_PRESETS[idx % MOTION_PRESETS.size()]
	slide_rect.offset_transform_scale = preset["s0"]
	slide_rect.offset_transform_position = preset["p0"]
	panel_changed.emit(idx, total_n)
