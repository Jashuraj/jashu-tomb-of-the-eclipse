class_name BreakableLock
extends StaticBody3D
## Padlock broken by starter slash to drop a linked gate barrier.

signal broken()

@export var gate_to_open: Node3D = null

var _is_broken: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0


func take_melee_hit(_dmg: int, _posture: int) -> void:
	_break()


func take_bullet_hit(_dmg: int, _is_headshot: bool) -> void:
	_break()


func _break() -> void:
	if _is_broken:
		return
	_is_broken = true
	visible = false
	collision_layer = 0
	if gate_to_open != null and is_instance_valid(gate_to_open):
		gate_to_open.visible = false
		if gate_to_open is CollisionObject3D:
			(gate_to_open as CollisionObject3D).collision_layer = 0
	broken.emit()
