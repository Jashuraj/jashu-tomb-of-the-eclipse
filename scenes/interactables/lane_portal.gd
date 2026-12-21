class_name LanePortal
extends Area3D
## Marked archway zone allowing raycast-checked Z-lane hops (Z = 0.0 <-> Z = -4.0).


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method(&"register_lane_portal"):
		body.call(&"register_lane_portal", self)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method(&"unregister_lane_portal"):
		body.call(&"unregister_lane_portal", self)
