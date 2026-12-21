class_name TestTargetDummy
extends StaticBody3D
## Greybox target dummy cycling a Red Unblockable flash to verify gun parry and 360 aim.

signal dummy_hit(damage: int, is_headshot: bool)
signal dummy_gun_parried()
signal dummy_deflected()

@export var flash_cycle_sec: float = 3.6
@export var red_window_sec: float = 0.9

var _cycle_timer: float = 0.0
var _stun_timer: float = 0.0
var _hit_flash_timer: float = 0.0
var _red_active: bool = false
var _mat: StandardMaterial3D

@onready var mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.45, 0.55, 0.68, 1.0)
	mesh.material_override = _mat


func _physics_process(delta: float) -> void:
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	if _stun_timer > 0.0:
		_stun_timer = maxf(0.0, _stun_timer - delta)
		_red_active = false
		_mat.albedo_color = Color(0.25, 0.9, 1.0, 1.0)
		return
	_cycle_timer = fmod(_cycle_timer + delta, maxf(flash_cycle_sec, 0.5))
	_red_active = _cycle_timer >= (flash_cycle_sec - red_window_sec)
	if _hit_flash_timer > 0.0:
		_mat.albedo_color = Color.WHITE
	elif _red_active:
		_mat.albedo_color = Color(1.0, 0.16, 0.16, 1.0)
	else:
		_mat.albedo_color = Color(0.45, 0.55, 0.68, 1.0)


func is_red_unblockable_active() -> bool:
	return _red_active and _stun_timer <= 0.0


func apply_gun_parry(stun_duration: float) -> void:
	_stun_timer = stun_duration
	_red_active = false
	dummy_gun_parried.emit()


func try_sword_deflect() -> bool:
	if not _red_active and _stun_timer <= 0.0:
		_stun_timer = 0.6
		dummy_deflected.emit()
		return true
	return false


func take_melee_hit(dmg: int, _posture: int) -> void:
	_hit_flash_timer = 0.08
	dummy_hit.emit(dmg, false)


func take_bullet_hit(dmg: int, is_headshot: bool) -> void:
	_hit_flash_timer = 0.08
	dummy_hit.emit(dmg, is_headshot)
