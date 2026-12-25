extends Node
## Global scene transition & dynamic eclipse loading overlay.
## Uses threaded scene loading so the counter-rotating eclipse ring, corona pulse,
## orbiting embers, and progress bar animate smoothly instead of freezing on heavy loads.

signal transition_started(target_path: String)
signal transition_finished(target_path: String)

const DEFAULT_FADE_DURATION: float = 0.36
const GOLD_RING_COLOR: Color = Color(0.86, 0.68, 0.34, 1.0)
const OBSIDIAN_BLACK: Color = Color(0.02, 0.024, 0.035, 1.0)

var is_transitioning: bool = false
var _token: int = 0
var _threaded_path: String = ""
var _threaded_dur: float = DEFAULT_FADE_DURATION
var _threaded_token: int = -1
var _load_progress: Array = [0.0]
var _display_progress: float = 0.0
var _load_elapsed: float = 0.0

var _canvas: CanvasLayer = null
var _fade_rect: ColorRect = null
var _center_holder: VBoxContainer = null
var _ring_node: _EclipseLoaderGraphic = null
var _status_lbl: Label = null
var _tween: Tween = null


class _EclipseLoaderGraphic extends Control:
	var ring_alpha: float = 0.0:
		set(v):
			ring_alpha = v
			queue_redraw()
	var time_sec: float = 0.0:
		set(v):
			time_sec = v
			queue_redraw()
	var progress: float = 0.0:
		set(v):
			progress = clampf(v, 0.0, 1.0)
			queue_redraw()

	func _draw() -> void:
		if ring_alpha <= 0.01:
			return
		var center: Vector2 = size * 0.5
		var base_r: float = minf(size.x, size.y) * 0.36
		var pulse: float = 0.5 + 0.5 * sin(time_sec * 3.6)
		var outer_r: float = base_r * (1.0 + 0.045 * pulse)

		# Soft layered solar corona bloom (pure lightweight circles, gl_compatibility safe).
		for layer_i: int in 4:
			var frac: float = float(layer_i + 1) / 4.0
			var bloom_r: float = outer_r * (1.0 + frac * 0.42)
			var bloom_a: float = ring_alpha * (0.11 - frac * 0.022) * (0.75 + 0.25 * pulse)
			draw_circle(center, bloom_r, Color(0.95, 0.72, 0.30, maxf(bloom_a, 0.0)))

		# Counter-rotating outer astrolabe dial ring with 12 carved gold ticks.
		var tick_rot: float = -time_sec * 0.95
		draw_arc(center, outer_r * 1.18, 0.0, TAU, 56, Color(0.78, 0.62, 0.32, ring_alpha * 0.26), 1.4, true)
		for ti: int in 12:
			var ang: float = tick_rot + float(ti) * (TAU / 12.0)
			var major: bool = (ti % 3 == 0)
			var r0: float = outer_r * (1.08 if major else 1.13)
			var r1: float = outer_r * (1.27 if major else 1.22)
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(center + dir * r0, center + dir * r1, Color(0.92, 0.76, 0.42, ring_alpha * (0.78 if major else 0.42)), 2.2 if major else 1.3, true)

		# Background dim track + dual sweeping molten-gold eclipse arcs.
		draw_arc(center, outer_r, 0.0, TAU, 56, Color(0.78, 0.64, 0.36, ring_alpha * 0.22), 2.0, true)
		var spin_fast: float = time_sec * 3.4
		draw_arc(center, outer_r, spin_fast, spin_fast + PI * 1.05, 36, Color(0.98, 0.80, 0.42, ring_alpha * 0.96), 3.4, true)
		draw_arc(center, outer_r * 0.88, -spin_fast * 1.35, -spin_fast * 1.35 + PI * 0.72, 24, Color(1.0, 0.95, 0.78, ring_alpha * 0.70), 2.0, true)

		# Progress crescent overlay around the rim when threaded loading advances.
		if progress > 0.01:
			draw_arc(center, outer_r * 1.34, -PI * 0.5, -PI * 0.5 + TAU * progress, 48, Color(0.96, 0.78, 0.38, ring_alpha * 0.90), 2.4, true)

		# Dark eclipse inner disc shifted in smooth orbit for living shadow shimmer.
		var wobble := Vector2(cos(time_sec * 2.2) * 2.8, sin(time_sec * 1.9) * 2.2)
		draw_circle(center + wobble, base_r * 0.69, Color(0.015, 0.018, 0.028, ring_alpha))
		draw_arc(center + wobble, base_r * 0.70, spin_fast + PI * 0.2, spin_fast + PI * 1.1, 24, Color(1.0, 0.90, 0.60, ring_alpha * 0.55), 1.4, true)

		# 5 orbiting antique-gold eclipse embers.
		for ei: int in 5:
			var ea: float = time_sec * (1.8 + float(ei) * 0.32) + float(ei) * 1.25
			var er: float = outer_r * (1.02 + 0.16 * sin(time_sec * 2.5 + float(ei) * 1.7))
			var epos: Vector2 = center + Vector2(cos(ea), sin(ea)) * er
			var ea_alpha: float = ring_alpha * (0.45 + 0.50 * (0.5 + 0.5 * sin(time_sec * 4.2 + float(ei))))
			draw_circle(epos, 2.2 + float(ei % 2) * 0.9, Color(1.0, 0.88, 0.52, ea_alpha))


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

	_center_holder = VBoxContainer.new()
	_center_holder.name = "LoaderCenter"
	_center_holder.set_anchors_preset(Control.PRESET_CENTER)
	_center_holder.offset_left = -96.0
	_center_holder.offset_top = -84.0
	_center_holder.offset_right = 96.0
	_center_holder.offset_bottom = 84.0
	_center_holder.alignment = BoxContainer.ALIGNMENT_CENTER
	_center_holder.add_theme_constant_override("separation", 10)
	_center_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_center_holder)

	_ring_node = _EclipseLoaderGraphic.new()
	_ring_node.name = "EclipseRing"
	_ring_node.custom_minimum_size = Vector2(124.0, 124.0)
	_ring_node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ring_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_holder.add_child(_ring_node)

	_status_lbl = Label.new()
	_status_lbl.name = "LoadingLabel"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", Color(0.94, 0.82, 0.50, 1.0))
	_status_lbl.modulate.a = 0.0
	_status_lbl.visible = false
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_lbl.text = "LOADING"
	_center_holder.add_child(_status_lbl)


func _process(delta: float) -> void:
	if _ring_node == null:
		return
	var active: bool = _ring_node.ring_alpha > 0.01 or not _threaded_path.is_empty()
	if not active:
		if _status_lbl != null and _status_lbl.visible:
			_status_lbl.visible = false
			_status_lbl.modulate.a = 0.0
		return
	_ring_node.time_sec += delta
	_load_elapsed += delta
	var dots: int = int(floor(_load_elapsed * 3.2)) % 4
	if _status_lbl != null:
		_status_lbl.visible = true
		_status_lbl.modulate.a = _ring_node.ring_alpha
		_status_lbl.text = "LOADING" + ".".repeat(dots)

	if not _threaded_path.is_empty() and _threaded_token == _token:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(_threaded_path, _load_progress)
		var raw_p: float = float(_load_progress[0]) if _load_progress.size() > 0 else 0.0
		_display_progress = move_toward(_display_progress, raw_p, delta * 2.2)
		_ring_node.progress = _display_progress
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_ring_node.progress = 1.0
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
	if _tween != null and _tween.is_valid():
		_tween.kill()
		_tween = null
	if _canvas != null:
		_canvas.queue_free()
		_canvas = null


func get_fade_alpha() -> float:
	return _fade_rect.color.a if _fade_rect != null else 0.0


func get_ring_alpha() -> float:
	return _ring_node.ring_alpha if _ring_node != null else 0.0


func get_loader_angle() -> float:
	return _ring_node.time_sec if _ring_node != null else 0.0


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
	_display_progress = 0.0
	if _ring_node != null:
		_ring_node.progress = 0.0
	transition_started.emit(path)
	if _fade_rect != null:
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var dur: float = maxf(fade_duration, 0.08)
	# Begin background threaded scene loading immediately so the eclipse loader animates smoothly.
	var req_err: Error = ResourceLoader.load_threaded_request(path, "PackedScene", false)
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 1.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_ring_node, "ring_alpha", 1.0, dur * 0.72)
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
	_tween.tween_property(_ring_node, "ring_alpha", 0.0, dur * 0.75)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
		is_transitioning = false
		_threaded_path = ""
		if _fade_rect != null:
			_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		transition_finished.emit(path)
	)


func pulse_fade_in(fade_duration: float = DEFAULT_FADE_DURATION) -> void:
	if _fade_rect == null or _ring_node == null:
		return
	_token += 1
	_threaded_path = ""
	var my_token: int = _token
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_fade_rect.color.a = 1.0
	_ring_node.ring_alpha = 0.92
	_load_elapsed = 0.0
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 0.0, maxf(fade_duration, 0.05)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_ring_node, "ring_alpha", 0.0, maxf(fade_duration, 0.05) * 0.75)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
		is_transitioning = false
		if _fade_rect != null:
			_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	)
