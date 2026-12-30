extends Node
## Global scene transition & cinematic realistic loading screen.
## Uses threaded scene loading over a full-bleed photorealistic eclipse temple backdrop,
## destination-aware chapter title, spoiler-free expedition tip, slim bronze/gold progress bar,
## and a compact spinning eclipse emblem. Zero cost during gameplay (hidden when idle).

signal transition_started(target_path: String)
signal transition_finished(target_path: String)

const DEFAULT_FADE_DURATION: float = 0.36
const OBSIDIAN_BLACK: Color = Color(0.025, 0.020, 0.015, 1.0)
const BG_TEX_PATH: String = "res://assets/sprites/ui/loading/loading_sanctuary.jpg"
const LOADING_BG_DIR: String = "res://assets/sprites/ui/loading/"
const LOADING_RING_TEX_PATH: String = "res://assets/sprites/ui/loading/egyptian_loading_ring.png"

const SCENE_LABELS: Dictionary = {
	"title_screen": ["SANCTUARY", "MAIN MENU"],
	"intro_sequence": ["PROLOGUE", "BEFORE PIER NINE"],
	"s1r_l01_pier_nine": ["LEVEL 01", "RAIN ON PIER NINE"],
	"s1r_l02_hall_of_erased_faces": ["LEVEL 02", "HALL OF ERASED FACES"],
	"s1r_l03": ["LEVEL 03", "THE NIGHT VIADUCT"],
	"s1r_l04": ["LEVEL 04", "THE AUCTION SHIP"],
	"s1r_l05": ["LEVEL 05", "THE BENT PASSAGE"],
	"s1r_l06": ["LEVEL 06", "THE SAND WARDEN"],
	"s1r_l07": ["LEVEL 07", "THE RED DUST WORKBENCH"],
	"s1r_l08": ["LEVEL 08", "FORTY-THREE DEGREES"],
	"s1r_l09": ["LEVEL 09", "THE UNFINISHED OBELISK"],
	"s1r_l10": ["LEVEL 10", "IRON WING DOWN"],
	"s1r_l11": ["LEVEL 11", "PINK STONE ECHO"],
	"s1r_l12": ["LEVEL 12", "THE CAPTAIN'S DECREE"],
	"s1r_l13": ["LEVEL 13", "THE BITTER CUP"],
	"s1r_l14": ["LEVEL 14", "THE FIRST ALPHABET"],
	"s1r_l15": ["LEVEL 15", "THE BROKEN SEAL"],
	"s1r_l16": ["LEVEL 16", "THE OATH STONE"],
}

const SCENE_BACKGROUNDS: Dictionary = {
	"title_screen": LOADING_BG_DIR + "loading_sanctuary.jpg",
	"intro_sequence": LOADING_BG_DIR + "loading_prologue.jpg",
	"s1r_l01_pier_nine": LOADING_BG_DIR + "loading_l01.jpg",
	"s1r_l02_hall_of_erased_faces": LOADING_BG_DIR + "loading_l02.jpg",
	"s1r_l03": LOADING_BG_DIR + "loading_l03.jpg",
	"s1r_l04": LOADING_BG_DIR + "loading_l04.jpg",
	"s1r_l05": LOADING_BG_DIR + "loading_l05.jpg",
	"s1r_l06": LOADING_BG_DIR + "loading_l06.jpg",
	"s1r_l07": LOADING_BG_DIR + "loading_l07.jpg",
	"s1r_l08": LOADING_BG_DIR + "loading_l08.jpg",
	"s1r_l09": LOADING_BG_DIR + "loading_l09.jpg",
	"s1r_l10": LOADING_BG_DIR + "loading_l10.jpg",
	"s1r_l11": LOADING_BG_DIR + "loading_l11.jpg",
	"s1r_l12": LOADING_BG_DIR + "loading_l12.jpg",
	"s1r_l13": LOADING_BG_DIR + "loading_l13.jpg",
	"s1r_l14": LOADING_BG_DIR + "loading_l14.jpg",
	"s1r_l15": LOADING_BG_DIR + "loading_l15.jpg",
	"s1r_l16": LOADING_BG_DIR + "loading_l16.jpg",
}

const TIPS: Array[String] = [
	"Watch weathered ledges and stone grooves for safe climbing and wall-run lines.",
	"Reload behind cover before stepping into open courtyards or elevated sightlines.",
	"Use Stone Recall near carved reliefs to uncover erased clues and seals.",
	"Adjust graphics quality, difficulty, or Touch HUD layout anytime in Settings.",
	"Keeper Flames mark safe checkpoints along longer chapters.",
]

var is_transitioning: bool = false
var _token: int = 0
var _threaded_path: String = ""
var _threaded_dur: float = DEFAULT_FADE_DURATION
var _threaded_token: int = -1
var _load_progress: Array = [0.0]
var _display_progress: float = 0.0
var _load_elapsed: float = 0.0
var _tip_index: int = 0

var _ring_alpha: float = 0.0:
	set(v):
		_ring_alpha = clampf(v, 0.0, 1.0)
var _loader_time: float = 0.0

var _canvas: CanvasLayer = null
var _fade_rect: ColorRect = null
var _screen_root: Control = null
var _bg_tex: TextureRect = null
var _top_margin: MarginContainer = null
var _bot_margin: MarginContainer = null
var _loader_circle_safe: MarginContainer = null
var _egyptian_ring: TextureRect = null
var _chapter_eyebrow: Label = null
var _chapter_title: Label = null
var _tip_lbl: Label = null
var _progress_bar: ProgressBar = null
var _status_lbl: Label = null
var _pct_lbl: Label = null
var _tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = CanvasLayer.new()
	_canvas.name = "TransitionCanvas"
	_canvas.layer = 100
	_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_canvas)

	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeRect"
	_fade_rect.color = Color(OBSIDIAN_BLACK.r, OBSIDIAN_BLACK.g, OBSIDIAN_BLACK.b, 0.0)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_fade_rect)

	_screen_root = Control.new()
	_screen_root.name = "RealisticLoadingScreen"
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_root.modulate.a = 0.0
	_screen_root.visible = false
	_canvas.add_child(_screen_root)

	# Full-bleed photorealistic Egyptian temple courtyard under a total solar eclipse.
	_bg_tex = TextureRect.new()
	_bg_tex.name = "Backdrop"
	_bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(BG_TEX_PATH):
		_bg_tex.texture = load(BG_TEX_PATH) as Texture2D
	_screen_root.add_child(_bg_tex)

	# Cinematic vertical vignette (pure GradientTexture2D, zero fragment shader cost).
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.24, 0.56, 0.84, 1.0])
	grad.colors = PackedColorArray([
		Color(0.025, 0.020, 0.015, 0.62),
		Color(0.025, 0.020, 0.015, 0.08),
		Color(0.025, 0.020, 0.015, 0.14),
		Color(0.020, 0.016, 0.012, 0.82),
		Color(0.016, 0.012, 0.010, 0.96),
	])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_LINEAR
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 8
	gtex.height = 128

	var scrim := TextureRect.new()
	scrim.name = "CinemaScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.texture = gtex
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_root.add_child(scrim)

	var header_font: Font = EclipseAAATheme.get_header_font()
	var body_font: Font = EclipseAAATheme.get_body_font()

	# Top-left destination title block.
	_top_margin = MarginContainer.new()
	_top_margin.name = "TopMargin"
	_top_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_top_margin.add_theme_constant_override("margin_left", 42)
	_top_margin.add_theme_constant_override("margin_top", 28)
	_top_margin.add_theme_constant_override("margin_right", 42)
	_screen_root.add_child(_top_margin)

	var title_col := VBoxContainer.new()
	title_col.add_theme_constant_override("separation", 2)
	_top_margin.add_child(title_col)

	_chapter_eyebrow = Label.new()
	_chapter_eyebrow.name = "ChapterEyebrow"
	_chapter_eyebrow.text = "SEASON I"
	if header_font != null:
		_chapter_eyebrow.add_theme_font_override("font", header_font)
	_chapter_eyebrow.add_theme_font_size_override("font_size", 13)
	_chapter_eyebrow.add_theme_color_override("font_color", Color(0.89, 0.75, 0.45, 0.92))
	_chapter_eyebrow.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	_chapter_eyebrow.add_theme_constant_override("shadow_offset_y", 2)
	title_col.add_child(_chapter_eyebrow)

	_chapter_title = Label.new()
	_chapter_title.name = "ChapterTitle"
	_chapter_title.text = "THE SECOND CROWN"
	if header_font != null:
		_chapter_title.add_theme_font_override("font", header_font)
	_chapter_title.add_theme_font_size_override("font_size", 28)
	_chapter_title.add_theme_color_override("font_color", Color(0.97, 0.92, 0.79, 1.0))
	_chapter_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.96))
	_chapter_title.add_theme_constant_override("shadow_offset_y", 3)
	title_col.add_child(_chapter_title)

	# Bottom-left Egyptian solar-eclipse loading ring inside safe-area container.
	_loader_circle_safe = MarginContainer.new()
	_loader_circle_safe.name = "LoaderCircleSafe"
	_loader_circle_safe.anchor_left = 0.0
	_loader_circle_safe.anchor_right = 0.0
	_loader_circle_safe.anchor_top = 1.0
	_loader_circle_safe.anchor_bottom = 1.0
	_loader_circle_safe.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_loader_circle_safe.offset_left = 0.0
	_loader_circle_safe.offset_top = -120.0
	_loader_circle_safe.offset_right = 140.0
	_loader_circle_safe.offset_bottom = 0.0
	_screen_root.add_child(_loader_circle_safe)

	var ring_holder := Control.new()
	ring_holder.name = "RingHolder"
	ring_holder.custom_minimum_size = Vector2(56.0, 56.0)
	ring_holder.size = Vector2(56.0, 56.0)
	ring_holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	ring_holder.size_flags_vertical = Control.SIZE_SHRINK_END
	_loader_circle_safe.add_child(ring_holder)

	_egyptian_ring = TextureRect.new()
	_egyptian_ring.name = "EgyptianLoadingRing"
	_egyptian_ring.custom_minimum_size = Vector2(56.0, 56.0)
	_egyptian_ring.size = Vector2(56.0, 56.0)
	_egyptian_ring.pivot_offset = Vector2(28.0, 28.0)
	_egyptian_ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_egyptian_ring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(LOADING_RING_TEX_PATH):
		_egyptian_ring.texture = load(LOADING_RING_TEX_PATH) as Texture2D
	ring_holder.add_child(_egyptian_ring)

	# Bottom expedition tip, bronze/gold progress bar, stage label & percentage.
	_bot_margin = MarginContainer.new()
	_bot_margin.name = "BottomMargin"
	_bot_margin.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bot_margin.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bot_margin.offset_top = -132.0
	_bot_margin.offset_bottom = 0.0
	_screen_root.add_child(_bot_margin)

	var bot_col := VBoxContainer.new()
	bot_col.alignment = BoxContainer.ALIGNMENT_END
	bot_col.add_theme_constant_override("separation", 8)
	_bot_margin.add_child(bot_col)

	_tip_lbl = Label.new()
	_tip_lbl.name = "TipLabel"
	_tip_lbl.text = TIPS[0]
	_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if body_font != null:
		_tip_lbl.add_theme_font_override("font", body_font)
	_tip_lbl.add_theme_font_size_override("font_size", 14)
	_tip_lbl.add_theme_color_override("font_color", Color(0.86, 0.81, 0.70, 0.92))
	_tip_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_tip_lbl.add_theme_constant_override("shadow_offset_y", 1)
	bot_col.add_child(_tip_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.name = "LoadingProgressBar"
	_progress_bar.custom_minimum_size = Vector2(0.0, 7.0)
	_progress_bar.show_percentage = false
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	var track_sb := StyleBoxFlat.new()
	track_sb.bg_color = Color(0.95, 0.86, 0.65, 0.14)
	track_sb.border_color = Color(0.82, 0.66, 0.34, 0.45)
	track_sb.set_border_width_all(1)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.94, 0.76, 0.38, 1.0)
	fill_sb.shadow_color = Color(0.96, 0.78, 0.36, 0.42)
	fill_sb.shadow_size = 6
	_progress_bar.add_theme_stylebox_override("background", track_sb)
	_progress_bar.add_theme_stylebox_override("fill", fill_sb)
	bot_col.add_child(_progress_bar)

	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 10)
	bot_col.add_child(meta_row)

	_status_lbl = Label.new()
	_status_lbl.name = "LoadingLabel"
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if header_font != null:
		_status_lbl.add_theme_font_override("font", header_font)
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.94, 0.80, 0.46, 0.96))
	_status_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_status_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_status_lbl.text = "UNSEALING CHAMBER"
	meta_row.add_child(_status_lbl)

	_pct_lbl = Label.new()
	_pct_lbl.name = "PercentLabel"
	if header_font != null:
		_pct_lbl.add_theme_font_override("font", header_font)
	_pct_lbl.add_theme_font_size_override("font_size", 13)
	_pct_lbl.add_theme_color_override("font_color", Color(0.99, 0.93, 0.74, 1.0))
	_pct_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_pct_lbl.text = "0%"
	meta_row.add_child(_pct_lbl)

	SafeAreaHelper.set_tree_mouse_ignore(_screen_root)
	_apply_safe_margins()
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_apply_safe_margins):
		vp.size_changed.connect(_apply_safe_margins)


func _apply_safe_margins() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var ins: Vector4 = SafeAreaHelper.get_insets(vp, 28.0, 0.0, 42.0, 26.0)
	var left_ins: float = ins.x
	if _top_margin != null:
		SafeAreaHelper.apply_margins(_top_margin, vp, 42.0, 28.0, 42.0, 0.0)
	if _loader_circle_safe != null:
		SafeAreaHelper.apply_margins(_loader_circle_safe, vp, 28.0, 0.0, 0.0, 26.0)
	if _bot_margin != null:
		SafeAreaHelper.apply_margins(_bot_margin, vp, left_ins + 76.0, 0.0, 42.0, 30.0)


func _configure_for_target(path: String) -> void:
	var eyebrow: String = "SEASON I"
	var title: String = "THE SECOND CROWN"
	var bg_path: String = BG_TEX_PATH
	for key: Variant in SCENE_LABELS.keys():
		if path.contains(str(key)):
			var pair: Array = SCENE_LABELS[key] as Array
			eyebrow = str(pair[0])
			title = str(pair[1])
			if SCENE_BACKGROUNDS.has(key):
				bg_path = str(SCENE_BACKGROUNDS[key])
			break
	if _bg_tex != null and ResourceLoader.exists(bg_path):
		var next_tex: Texture2D = load(bg_path) as Texture2D
		if next_tex != null:
			_bg_tex.texture = next_tex
	if _chapter_eyebrow != null:
		_chapter_eyebrow.text = eyebrow
	if _chapter_title != null:
		_chapter_title.text = title
	if _tip_lbl != null:
		_tip_lbl.text = TIPS[_tip_index % TIPS.size()]
		_tip_index += 1


func _process(delta: float) -> void:
	if _screen_root == null:
		return
	var active: bool = _ring_alpha > 0.01 or not _threaded_path.is_empty()
	if not active:
		if _screen_root.visible:
			_screen_root.visible = false
			_screen_root.modulate.a = 0.0
		return
	_screen_root.visible = true
	_screen_root.modulate.a = _ring_alpha
	_loader_time += delta
	_load_elapsed += delta
	if _egyptian_ring != null:
		var ring_size: Vector2 = _egyptian_ring.size
		if ring_size.x > 0.0 and ring_size.y > 0.0:
			_egyptian_ring.pivot_offset = ring_size * 0.5
		else:
			_egyptian_ring.pivot_offset = Vector2(28.0, 28.0)
		_egyptian_ring.rotation = fmod(_loader_time * 3.6, TAU)
		_egyptian_ring.modulate.a = _ring_alpha

	# Subtle slow cinematic camera drift on backdrop during load.
	if _bg_tex != null:
		_bg_tex.pivot_offset = _bg_tex.size * 0.5
		var s: float = 1.0 + minf(_load_elapsed * 0.008, 0.045)
		_bg_tex.scale = Vector2(s, s)

	var dots: int = int(floor(_load_elapsed * 2.8)) % 4
	if _status_lbl != null:
		var stage: String = "UNSEALING CHAMBER"
		if _display_progress >= 0.85:
			stage = "IGNITING KEEPER FLAMES"
		elif _display_progress >= 0.45:
			stage = "RESTORING ARCHIVES"
		_status_lbl.text = stage + ".".repeat(dots)
	if _progress_bar != null:
		_progress_bar.value = clampf(_display_progress * 100.0, 2.0, 100.0)
	if _pct_lbl != null:
		_pct_lbl.text = "%d%%" % int(round(clampf(_display_progress, 0.0, 1.0) * 100.0))

	if not _threaded_path.is_empty() and _threaded_token == _token:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(_threaded_path, _load_progress)
		var raw_p: float = float(_load_progress[0]) if _load_progress.size() > 0 else 0.0
		_display_progress = move_toward(_display_progress, raw_p, delta * 2.4)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_display_progress = 1.0
			var packed: PackedScene = ResourceLoader.load_threaded_get(_threaded_path) as PackedScene
			var path_done: String = _threaded_path
			var tok: int = _threaded_token
			var dur: float = _threaded_dur
			_threaded_path = ""
			_threaded_token = -1
			if packed != null:
				GameManager.cancel_time_scale_effects()
				get_tree().paused = false
				get_tree().change_scene_to_packed(packed)
			else:
				get_tree().change_scene_to_file(path_done)
			_fade_in_after_swap(tok, path_done, dur)
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			var fallback_path: String = _threaded_path
			var tok_f: int = _threaded_token
			var dur_f: float = _threaded_dur
			_threaded_path = ""
			_threaded_token = -1
			push_error("TransitionManager: threaded load failed for '%s', falling back" % fallback_path)
			get_tree().change_scene_to_file(fallback_path)
			_fade_in_after_swap(tok_f, fallback_path, dur_f)


func _exit_tree() -> void:
	_token += 1
	_threaded_path = ""
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe_margins):
		vp.size_changed.disconnect(_apply_safe_margins)
	if _tween != null and _tween.is_valid():
		_tween.kill()
		_tween = null
	if _canvas != null:
		_canvas.queue_free()
		_canvas = null


func get_fade_alpha() -> float:
	return _fade_rect.color.a if _fade_rect != null else 0.0


func get_ring_alpha() -> float:
	return _ring_alpha


func get_loader_angle() -> float:
	return _loader_time


func transition_to_scene(path: String, fade_duration: float = DEFAULT_FADE_DURATION) -> Error:
	if path.is_empty():
		push_error("TransitionManager.transition_to_scene: empty path")
		return ERR_INVALID_PARAMETER
	if not ResourceLoader.exists(path):
		push_error("TransitionManager.transition_to_scene: missing scene '%s'" % path)
		return ERR_DOES_NOT_EXIST
	if is_transitioning:
		return OK

	is_transitioning = true
	_token += 1
	var my_token: int = _token
	_load_elapsed = 0.0
	_display_progress = 0.04
	_configure_for_target(path)
	if _bg_tex != null:
		_bg_tex.scale = Vector2.ONE
	transition_started.emit(path)
	if _fade_rect != null:
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var dur: float = maxf(fade_duration, 0.08)
	var req_err: Error = ResourceLoader.load_threaded_request(path, "PackedScene", false)
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 1.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "_ring_alpha", 1.0, dur * 0.80)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
		if req_err == OK:
			_threaded_path = path
			_threaded_dur = dur
			_threaded_token = my_token
		else:
			GameManager.cancel_time_scale_effects()
			get_tree().paused = false
			var err: Error = get_tree().change_scene_to_file(path)
			if err != OK:
				push_error("TransitionManager: failed to load '%s' (err=%d)" % [path, err])
			_fade_in_after_swap(my_token, path, dur)
	)
	return OK


func _fade_in_after_swap(my_token: int, path: String, dur: float) -> void:
	await get_tree().process_frame
	if my_token != _token:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 0.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "_ring_alpha", 0.0, dur * 0.72)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
		is_transitioning = false
		_threaded_path = ""
		if _screen_root != null:
			_screen_root.visible = false
		if _fade_rect != null:
			_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		transition_finished.emit(path)
	)


func pulse_fade_in(fade_duration: float = DEFAULT_FADE_DURATION) -> void:
	if _fade_rect == null:
		return
	_token += 1
	_threaded_path = ""
	var my_token: int = _token
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_fade_rect.color.a = 1.0
	_ring_alpha = 0.92
	_load_elapsed = 0.0
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 0.0, maxf(fade_duration, 0.05)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "_ring_alpha", 0.0, maxf(fade_duration, 0.05) * 0.75)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
		is_transitioning = false
		if _screen_root != null:
			_screen_root.visible = false
		if _fade_rect != null:
			_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	)
