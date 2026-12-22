class_name AimReticle
extends Control
## Lightweight 2D aiming diamond reticle snapping softly onto Layer 1 / Layer 2 targets,
## plus an optional pulsing beacon highlight for tutorialized background snipers.

var _target_pos: Vector2 = Vector2.ZERO
var _locked: bool = false
var _is_bg_target: bool = false
var _is_red_target: bool = false

var _beacon_active: bool = false
var _beacon_pos: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchors_preset = Control.PRESET_FULL_RECT
	visible = false
	set_process(false)


func update_reticle(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool) -> void:
	_target_pos = screen_pos
	_locked = locked
	_is_bg_target = is_bg
	_is_red_target = is_red
	visible = is_visible or _beacon_active
	if visible:
		queue_redraw()


func set_sniper_beacon(screen_pos: Vector2, active: bool) -> void:
	_beacon_active = active
	_beacon_pos = screen_pos
	set_process(active)
	visible = active or _locked or visible
	if not active:
		_pulse_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if not _beacon_active:
		set_process(false)
		return
	_pulse_time += delta
	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	if _beacon_active:
		var wave: float = 0.5 + 0.5 * sin(_pulse_time * 6.5)
		var b_rad: float = 24.0 + wave * 12.0
		var b_col := Color(1.0, 0.28 + wave * 0.45, 0.18, 0.92)
		draw_arc(_beacon_pos, b_rad, 0.0, TAU, 32, b_col, 2.8, true)
		draw_arc(_beacon_pos, 16.0, 0.0, TAU, 24, Color(0.23, 0.91, 1.0, 0.95), 2.0, true)
		var tick: float = b_rad + 8.0
		draw_line(_beacon_pos + Vector2(-tick, 0.0), _beacon_pos + Vector2(-18.0, 0.0), b_col, 2.2)
		draw_line(_beacon_pos + Vector2(18.0, 0.0), _beacon_pos + Vector2(tick, 0.0), b_col, 2.2)
		draw_line(_beacon_pos + Vector2(0.0, -tick), _beacon_pos + Vector2(0.0, -18.0), b_col, 2.2)
		draw_line(_beacon_pos + Vector2(0.0, 18.0), _beacon_pos + Vector2(0.0, tick), b_col, 2.2)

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
		var lt: float = radius + 6.0
		draw_line(_target_pos + Vector2(-lt, 0.0), _target_pos + Vector2(-radius + 2.0, 0.0), col, 2.0)
		draw_line(_target_pos + Vector2(radius - 2.0, 0.0), _target_pos + Vector2(lt, 0.0), col, 2.0)
