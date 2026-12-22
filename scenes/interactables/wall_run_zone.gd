class_name WallRunZone
extends Area3D
## Dedicated 2.5D runnable background wall zone triggering forgiving wall-runs when airborne.


func _ready() -> void:
	collision_layer = 32
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method(&"register_wall_run_zone"):
		body.call(&"register_wall_run_zone", self)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method(&"unregister_wall_run_zone"):
		body.call(&"unregister_wall_run_zone", self)
