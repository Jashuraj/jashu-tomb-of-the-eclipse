class_name WallRunZone
extends Area3D
## Dedicated 2.5D runnable background wall zone triggering mid-band wall-runs when airborne.
## Enforces authored vertical mid-band (never floor or top cap) so top jumps do not snap-attach.

@export var run_band_min_y: float = 0.0
@export var run_band_max_y: float = 0.0
@export var x_min: float = -9999.0
@export var x_max: float = 9999.0


func _ready() -> void:
	collision_layer = 32
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func contains_mid_band(world_pos: Vector3) -> bool:
	if world_pos.x < x_min or world_pos.x > x_max:
		return false
	if run_band_max_y > run_band_min_y:
		var torso_y: float = world_pos.y + 0.85
		return torso_y >= run_band_min_y and torso_y <= run_band_max_y
	return true


func _on_body_entered(body: Node3D) -> void:
	if body.has_method(&"register_wall_run_zone"):
		body.call(&"register_wall_run_zone", self)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method(&"unregister_wall_run_zone"):
		body.call(&"unregister_wall_run_zone", self)
