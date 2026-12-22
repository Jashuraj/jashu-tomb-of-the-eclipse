extends Node
## Global scene transition manager with smooth 0.30 s fade-to-black and antique-gold eclipse ring.

signal transition_started(target_path: String)
signal transition_finished(target_path: String)

const DEFAULT_FADE_DURATION: float = 0.30
const GOLD_RING_COLOR: Color = Color(0.784, 0.643, 0.365, 1.0)
const OBSIDIAN_BLACK: Color = Color(0.02, 0.024, 0.035, 1.0)

var is_transitioning: bool = false
var _token: int = 0
var _canvas: CanvasLayer = null
var _fade_rect: ColorRect = null
var _ring_holder: Control = null
var _ring_node: _EclipseRingIndicator = null
var _tween: Tween = null


class _EclipseRingIndicator extends Control:
	var ring_alpha: float = 0.0:
		set(v):
			ring_alpha = v
			queue_redraw()
	var angle: float = 0.0:
		set(v):
			angle = v
			queue_redraw()

	func _draw() -> void:
		if ring_alpha <= 0.01:
			return
		var center: Vector2 = size * 0.5
		var radius: float = minf(size.x, size.y) * 0.38
		var gold := Color(0.784, 0.643, 0.365, ring_alpha)
		var dim := Color(0.784, 0.643, 0.365, ring_alpha * 0.25)
		# Thin outer eclipse corona circle.
		draw_arc(center, radius, 0.0, TAU, 48, dim, 1.5, true)
		# Bright sweeping antique-gold arc.
		draw_arc(center, radius, angle, angle + PI * 1.15, 36, gold, 2.2, true)
		# Dark eclipse inner disc shifted subtly to create crescent silhouette.
		draw_circle(center + Vector2(cos(angle) * 2.5, sin(angle) * 2.5), radius * 0.72, Color(0.02, 0.024, 0.035, ring_alpha))
		# Subtle opposing hairline inner rim.
		draw_arc(center, radius * 0.76, angle + PI, angle + PI * 1.65, 20, Color(1.0, 0.96, 0.85, ring_alpha * 0.55), 1.0, true)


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

	_ring_holder = Control.new()
	_ring_holder.name = "RingAnchor"
	_ring_holder.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_ring_holder.offset_left = -84.0
	_ring_holder.offset_top = -84.0
	_ring_holder.offset_right = -28.0
	_ring_holder.offset_bottom = -28.0
	_ring_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_ring_holder)

	_ring_node = _EclipseRingIndicator.new()
	_ring_node.name = "EclipseRing"
	_ring_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ring_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring_holder.add_child(_ring_node)


func _process(delta: float) -> void:
	if _ring_node != null and _ring_node.ring_alpha > 0.01:
		_ring_node.angle = fmod(_ring_node.angle + delta * 3.8, TAU)


func _exit_tree() -> void:
	_token += 1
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
	transition_started.emit(path)
	if _fade_rect != null:
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var dur: float = maxf(fade_duration, 0.05)
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_fade_rect, "color:a", 1.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_ring_node, "ring_alpha", 1.0, dur * 0.8)
	_tween.chain().tween_callback(func() -> void:
		if my_token != _token:
			return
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
		if _fade_rect != null:
			_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		transition_finished.emit(path)
	)


func pulse_fade_in(fade_duration: float = DEFAULT_FADE_DURATION) -> void:
	if _fade_rect == null or _ring_node == null:
		return
	_token += 1
	var my_token: int = _token
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_fade_rect.color.a = 1.0
	_ring_node.ring_alpha = 0.85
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
