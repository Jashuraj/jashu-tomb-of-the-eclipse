class_name CheckpointLamp
extends Area3D
## Amber floodlight checkpoint updating GameManager spawn point once.

signal activated(checkpoint_id: String, spawn_pos: Vector3)

@export var checkpoint_id: String = "cp_1"

var _triggered: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _triggered or not (body is JashuPlayer):
		return
	_triggered = true
	var spawn := Vector3(global_position.x, global_position.y, 0.0)
	GameManager.set_checkpoint(get_tree().current_scene.scene_file_path, spawn)
	(body as JashuPlayer).set_external_prompt("CHECKPOINT REACHED")
	activated.emit(checkpoint_id, spawn)
