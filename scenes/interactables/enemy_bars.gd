class_name EnemyBars
extends Node3D
## Lightweight Compatibility-safe overhead dual bars: bright red HP (top) + amber Posture (bottom).

const BAR_WIDTH: float = 1.25
const HP_HEIGHT: float = 0.13
const POSTURE_HEIGHT: float = 0.065
const BG_PAD: float = 0.04

var _hp_fill: MeshInstance3D
var _posture_fill: MeshInstance3D
var _posture_mat: StandardMaterial3D
var _hp_ratio: float = 1.0
var _posture_ratio: float = 0.0


func _ready() -> void:
	var bg_mat := _make_mat(Color(0.04, 0.05, 0.07, 0.85))
	var hp_mat := _make_mat(Color(1.0, 0.14, 0.14, 1.0))
	_posture_mat = _make_mat(Color(1.0, 0.65, 0.10, 1.0))

	var bg := _make_quad("BarBG", Vector2(BAR_WIDTH + BG_PAD, HP_HEIGHT + POSTURE_HEIGHT + 0.075), bg_mat)
	bg.position = Vector3(0.0, 0.0, -0.01)
	add_child(bg)

	_hp_fill = _make_quad("HPFill", Vector2(BAR_WIDTH, HP_HEIGHT), hp_mat)
	_hp_fill.position = Vector3(0.0, 0.045, 0.0)
	add_child(_hp_fill)

	_posture_fill = _make_quad("PostureFill", Vector2(BAR_WIDTH, POSTURE_HEIGHT), _posture_mat)
	_posture_fill.position = Vector3(0.0, -0.075, 0.0)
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


func update_bars(hp_ratio: float, posture_ratio: float, posture_broken: bool) -> void:
	_hp_ratio = clampf(hp_ratio, 0.0, 1.0)
	_posture_ratio = clampf(posture_ratio, 0.0, 1.0)
	if _hp_fill != null:
		_hp_fill.visible = _hp_ratio > 0.001
		_hp_fill.scale = Vector3(maxf(_hp_ratio, 0.001), 1.0, 1.0)
		_hp_fill.position.x = -BAR_WIDTH * 0.5 * (1.0 - _hp_ratio)
	if _posture_fill != null:
		_posture_fill.visible = _posture_ratio > 0.001
		_posture_fill.scale = Vector3(maxf(_posture_ratio, 0.001), 1.0, 1.0)
		_posture_fill.position.x = -BAR_WIDTH * 0.5 * (1.0 - _posture_ratio)
	if _posture_mat != null:
		_posture_mat.albedo_color = Color(1.0, 0.94, 0.35, 1.0) if posture_broken else Color(1.0, 0.65, 0.10, 1.0)
