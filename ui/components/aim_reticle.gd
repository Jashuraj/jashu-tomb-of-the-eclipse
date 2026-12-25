class_name AimReticle
extends Control
## AAA 2D aiming diamond reticle with spring-smoothed tracking, segmented corner lock
## brackets, red Gun-Parry danger pulse, and rotating Layer 2 sniper warning beacon.

var _target_pos: Vector2 = Vector2.ZERO
var _draw_pos: Vector2 = Vector2.ZERO
var _has_pos: bool = false
var _reticle_visible: bool = false
var _locked: bool = false
var _is_bg_target: bool = false
var _is_red_target: bool = false

var _beacon_active: bool = false
var _beacon_pos: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0
var _suppressed: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchors_preset = Control.PRESET_FULL_RECT
	visible = false
	set_process(false)


func set_suppressed(suppressed: bool) -> void:
	_suppressed = suppressed
	var show_now: bool = (not _suppressed) and (_reticle_visible or _beacon_active)
	visible = show_now
	set_process(show_now)
	if show_now:
		queue_redraw()


func update_reticle(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool) -> void:
	_target_pos = screen_pos
	if not _has_pos or not _reticle_visible:
		_draw_pos = screen_pos
		_has_pos = true
	_reticle_visible = is_visible
	_locked = locked
	_is_bg_target = is_bg
	_is_red_target = is_red
	visible = (not _suppressed) and (_reticle_visible or _beacon_active)
	set_process(visible)
	if visible:
		queue_redraw()


func set_sniper_beacon(screen_pos: Vector2, active: bool) -> void:
	_beacon_active = active
	_beacon_pos = screen_pos
	visible = (not _suppressed) and (_beacon_active or _reticle_visible)
	set_process(visible)
	if not active:
		_pulse_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_pulse_time += delta
	if _reticle_visible:
		_draw_pos = _draw_pos.lerp(_target_pos, 1.0 - exp(-22.0 * minf(delta, 0.05)))
	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	if _beacon_active:
		var wave: float = 0.5 + 0.5 * sin(_pulse_time * 6.5)
		var b_rad: float = 24.0 + wave * 10.0
		var b_col := Color(1.0, 0.24 + wave * 0.42, 0.16, 0.94)
		var spin: float = _pulse_time * 2.2
		for seg: int in 4:
			var a0: float = spin + float(seg) * (PI * 0.5) + 0.16
			var a1: float = spin + float(seg + 1) * (PI * 0.5) - 0.16
			draw_arc(_beacon_pos, b_rad, a0, a1, 12, b_col, 2.6, true)
		draw_arc(_beacon_pos, 15.0, 0.0, TAU, 24, Color(0.23, 0.91, 1.0, 0.92), 1.8, true)
		var tick: float = b_rad + 8.0
		draw_line(_beacon_pos + Vector2(-tick, 0.0), _beacon_pos + Vector2(-17.0, 0.0), b_col, 2.0)
		draw_line(_beacon_pos + Vector2(17.0, 0.0), _beacon_pos + Vector2(tick, 0.0), b_col, 2.0)
		draw_line(_beacon_pos + Vector2(0.0, -tick), _beacon_pos + Vector2(0.0, -17.0), b_col, 2.0)
		draw_line(_beacon_pos + Vector2(0.0, 17.0), _beacon_pos + Vector2(0.0, tick), b_col, 2.0)

	if not _reticle_visible:
		return

	var pulse: float = 0.5 + 0.5 * sin(_pulse_time * 9.0)
	var col: Color = Color(0.96, 0.78, 0.36, 0.88)
	var radius: float = 11.0
	if _is_red_target:
		col = Color(1.0, 0.18 + pulse * 0.16, 0.18, 1.0)
		radius = 17.0 + pulse * 3.0
	elif _locked and _is_bg_target:
		col = Color(0.23, 0.91, 1.0, 0.98)
		radius = 15.5
	elif _locked:
		col = Color(0.98, 0.86, 0.40, 0.98)
		radius = 14.5

	var p: Vector2 = _draw_pos
	var pts := PackedVector2Array([
		p + Vector2(0.0, -radius),
		p + Vector2(radius, 0.0),
		p + Vector2(0.0, radius),
		p + Vector2(-radius, 0.0),
		p + Vector2(0.0, -radius),
	])
	# Subtle dark drop contrast beneath diamond lines.
	var shadow_pts := PackedVector2Array([
		pts[0] + Vector2(0.0, 1.0),
		pts[1] + Vector2(0.0, 1.0),
		pts[2] + Vector2(0.0, 1.0),
		pts[3] + Vector2(0.0, 1.0),
		pts[4] + Vector2(0.0, 1.0),
	])
	draw_polyline(shadow_pts, Color(0.0, 0.0, 0.0, 0.60), 3.4, true)
	draw_polyline(pts, col, 2.1, true)
	draw_circle(p, 2.4, col)

	if _locked or _is_red_target:
		var lt: float = radius + 7.0
		draw_line(p + Vector2(-lt, 0.0), p + Vector2(-radius + 2.0, 0.0), col, 2.0)
		draw_line(p + Vector2(radius - 2.0, 0.0), p + Vector2(lt, 0.0), col, 2.0)
		draw_line(p + Vector2(0.0, -lt), p + Vector2(0.0, -radius + 2.0), col, 1.8)
		draw_line(p + Vector2(0.0, radius - 2.0), p + Vector2(0.0, lt), col, 1.8)
	if _is_red_target:
		draw_arc(p, radius + 6.0, 0.0, TAU, 28, Color(1.0, 0.22, 0.18, 0.45 + pulse * 0.40), 1.6, true)
