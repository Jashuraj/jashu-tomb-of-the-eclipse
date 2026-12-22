class_name AimReticle
extends Control
## Lightweight 2D aiming diamond reticle snapping softly onto Layer 1 / Layer 2 targets.

var _target_pos: Vector2 = Vector2.ZERO
var _locked: bool = false
var _is_bg_target: bool = false
var _is_red_target: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchors_preset = Control.PRESET_FULL_RECT
	visible = false


func update_reticle(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool) -> void:
	visible = is_visible
	_target_pos = screen_pos
	_locked = locked
	_is_bg_target = is_bg
	_is_red_target = is_red
	if is_visible:
		queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var col: Color = Color(1.0, 0.72, 0.25, 0.85)
	var radius: float = 11.0
	if _is_red_target:
		col = Color(1.0, 0.18, 0.18, 1.0)
		radius = 18.0
	elif _locked and _is_bg_target:
		col = Color(0.23, 0.91, 1.0, 0.98)
		radius = 16.0
	elif _locked:
		col = Color(1.0, 0.88, 0.32, 0.98)
		radius = 15.0

	var pts := PackedVector2Array([
		_target_pos + Vector2(0.0, -radius),
		_target_pos + Vector2(radius, 0.0),
		_target_pos + Vector2(0.0, radius),
		_target_pos + Vector2(-radius, 0.0),
		_target_pos + Vector2(0.0, -radius),
	])
	draw_polyline(pts, col, 2.2, true)
	draw_circle(_target_pos, 2.5, col)
	if _locked:
		var tick: float = radius + 6.0
		draw_line(_target_pos + Vector2(-tick, 0.0), _target_pos + Vector2(-radius + 2.0, 0.0), col, 2.0)
		draw_line(_target_pos + Vector2(radius - 2.0, 0.0), _target_pos + Vector2(tick, 0.0), col, 2.0)
