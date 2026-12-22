class_name EnemyBars
extends Node3D
## AAA studio overhead dual bars matching eclipse_aaa_theme:
## Razor-thin obsidian frame, tarnished antique-gold hairline border, diamond pip,
## deep crimson HP fill with 0.35 s delayed pale-gold drain trail, amber posture beneath.

const BAR_WIDTH: float = 1.15
const HP_HEIGHT: float = 0.056
const POSTURE_HEIGHT: float = 0.028
const GAP_Y: float = 0.020
const BORDER_T: float = 0.012
const PAD_X: float = 0.022
const PAD_Y: float = 0.020
const TRAIL_DELAY_SEC: float = 0.35
const TRAIL_LERP_SPEED: float = 2.6

var _frame_bg: MeshInstance3D
var _border_quads: Array[MeshInstance3D] = []
var _hp_fill: MeshInstance3D
var _trail_fill: MeshInstance3D
var _posture_fill: MeshInstance3D
var _pip: MeshInstance3D
var _hp_mat: StandardMaterial3D
var _trail_mat: StandardMaterial3D
var _posture_mat: StandardMaterial3D
var _bg_mat: StandardMaterial3D
var _border_mat: StandardMaterial3D
var _pip_mat: StandardMaterial3D

var _hp_ratio: float = 1.0
var _trail_ratio: float = 1.0
var _trail_hold_timer: float = 0.0
var _posture_ratio: float = 0.0
var _posture_hidden: bool = false
var _fade_alpha: float = 1.0
var _fading_out: bool = false


func _ready() -> void:
	_bg_mat = _make_mat(Color(0.039, 0.051, 0.071, 0.88)) # #0A0D12 88% alpha
	_border_mat = _make_mat(Color(0.710, 0.576, 0.322, 0.92)) # #B59352 antique gold
	_hp_mat = _make_mat(Color(0.78, 0.11, 0.13, 0.98)) # deep crimson-to-blood-red
	_trail_mat = _make_mat(Color(0.95, 0.80, 0.44, 0.90)) # pale-gold drain trail
	_posture_mat = _make_mat(Color(0.92, 0.62, 0.18, 0.96)) # amber posture
	_pip_mat = _make_mat(Color(0.84, 0.68, 0.36, 0.98))

	var total_w: float = BAR_WIDTH + PAD_X * 2.0
	var total_h: float = HP_HEIGHT + GAP_Y + POSTURE_HEIGHT + PAD_Y * 2.0

	_frame_bg = _make_quad("BarBG", Vector2(total_w, total_h), _bg_mat)
	_frame_bg.position = Vector3(0.0, 0.0, -0.02)
	add_child(_frame_bg)

	# Crisp hairline antique-gold border (4 thin edge quads).
	var top_b := _make_quad("BorderTop", Vector2(total_w + BORDER_T * 2.0, BORDER_T), _border_mat)
	top_b.position = Vector3(0.0, total_h * 0.5 + BORDER_T * 0.5, -0.015)
	add_child(top_b)
	var bot_b := _make_quad("BorderBottom", Vector2(total_w + BORDER_T * 2.0, BORDER_T), _border_mat)
	bot_b.position = Vector3(0.0, -total_h * 0.5 - BORDER_T * 0.5, -0.015)
	add_child(bot_b)
	var left_b := _make_quad("BorderLeft", Vector2(BORDER_T, total_h), _border_mat)
	left_b.position = Vector3(-total_w * 0.5 - BORDER_T * 0.5, 0.0, -0.015)
	add_child(left_b)
	var right_b := _make_quad("BorderRight", Vector2(BORDER_T, total_h), _border_mat)
	right_b.position = Vector3(total_w * 0.5 + BORDER_T * 0.5, 0.0, -0.015)
	add_child(right_b)
	_border_quads = [top_b, bot_b, left_b, right_b]

	# Small rotated archetype diamond pip on left edge.
	_pip = _make_quad("RankPip", Vector2(0.075, 0.075), _pip_mat)
	_pip.position = Vector3(-total_w * 0.5 - 0.078, 0.0, -0.005)
	_pip.rotation_degrees = Vector3(0.0, 0.0, 45.0)
	add_child(_pip)

	var hp_y: float = (GAP_Y + POSTURE_HEIGHT) * 0.5
	var pos_y: float = -(HP_HEIGHT + GAP_Y) * 0.5

	_trail_fill = _make_quad("HPTrailFill", Vector2(BAR_WIDTH, HP_HEIGHT), _trail_mat)
	_trail_fill.position = Vector3(0.0, hp_y, -0.008)
	add_child(_trail_fill)

	_hp_fill = _make_quad("HPFill", Vector2(BAR_WIDTH, HP_HEIGHT), _hp_mat)
	_hp_fill.position = Vector3(0.0, hp_y, 0.0)
	add_child(_hp_fill)

	_posture_fill = _make_quad("PostureFill", Vector2(BAR_WIDTH, POSTURE_HEIGHT), _posture_mat)
	_posture_fill.position = Vector3(0.0, pos_y, 0.0)
	add_child(_posture_fill)

	update_bars(1.0, 0.0, false)


func _make_mat(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.no_depth_test = true
	return mat


func _make_quad(node_name: String, sz: Vector2, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var qm := QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _apply_fill_quad(mi: MeshInstance3D, ratio: float) -> void:
	if mi == null:
		return
	mi.visible = ratio > 0.001
	mi.scale = Vector3(maxf(ratio, 0.001), 1.0, 1.0)
	mi.position.x = -BAR_WIDTH * 0.5 * (1.0 - ratio)


func _apply_alpha(a: float) -> void:
	if _bg_mat != null:
		_bg_mat.albedo_color.a = 0.88 * a
	if _border_mat != null:
		_border_mat.albedo_color.a = 0.92 * a
	if _hp_mat != null:
		_hp_mat.albedo_color.a = 0.98 * a
	if _trail_mat != null:
		_trail_mat.albedo_color.a = 0.90 * a
	if _posture_mat != null:
		_posture_mat.albedo_color.a = 0.96 * a
	if _pip_mat != null:
		_pip_mat.albedo_color.a = 0.98 * a


func _process(delta: float) -> void:
	if _trail_ratio > _hp_ratio + 0.001:
		if _trail_hold_timer > 0.0:
			_trail_hold_timer = maxf(0.0, _trail_hold_timer - delta)
		else:
			_trail_ratio = move_toward(_trail_ratio, _hp_ratio, delta * TRAIL_LERP_SPEED)
		_apply_fill_quad(_trail_fill, _trail_ratio)
	elif _trail_ratio < _hp_ratio:
		_trail_ratio = _hp_ratio
		_apply_fill_quad(_trail_fill, _trail_ratio)

	if _fading_out:
		_fade_alpha = maxf(0.0, _fade_alpha - delta * 2.8)
		_apply_alpha(_fade_alpha)
		if _fade_alpha <= 0.01:
			_fading_out = false
			visible = false


func fade_out_death() -> void:
	_fading_out = true
	_hp_ratio = 0.0
	_apply_fill_quad(_hp_fill, 0.0)


func is_hiding_or_dead() -> bool:
	return (not visible) or _fading_out


func set_posture_visible(show: bool) -> void:
	_posture_hidden = not show
	if _posture_fill != null:
		_posture_fill.visible = show and _posture_ratio > 0.001
	if _frame_bg != null and _posture_hidden:
		_frame_bg.scale = Vector3(1.0, 0.72, 1.0)


func update_bars(hp_ratio: float, posture_ratio: float, posture_broken: bool) -> void:
	var new_hp: float = clampf(hp_ratio, 0.0, 1.0)
	if new_hp < _hp_ratio - 0.001:
		_trail_hold_timer = TRAIL_DELAY_SEC
	elif new_hp > _hp_ratio + 0.001:
		_trail_ratio = new_hp
	_hp_ratio = new_hp
	_posture_ratio = clampf(posture_ratio, 0.0, 1.0)
	if new_hp > 0.001:
		_fading_out = false
		_fade_alpha = 1.0
		_apply_alpha(1.0)
	_apply_fill_quad(_hp_fill, _hp_ratio)
	_apply_fill_quad(_trail_fill, maxf(_trail_ratio, _hp_ratio))
	if _posture_hidden:
		if _posture_fill != null:
			_posture_fill.visible = false
	else:
		_apply_fill_quad(_posture_fill, _posture_ratio)
	if _posture_mat != null:
		_posture_mat.albedo_color = Color(1.0, 0.92, 0.36, 0.98 * _fade_alpha) if posture_broken else Color(0.92, 0.62, 0.18, 0.96 * _fade_alpha)
