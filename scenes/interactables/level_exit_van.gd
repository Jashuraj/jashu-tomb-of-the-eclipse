class_name LevelExitVan
extends Area3D
## Dr. Tariq's escape van trigger at the end of Level 1.

signal exit_reached(player: JashuPlayer)

var _done: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _done or not (body is JashuPlayer):
		return
	_done = true
	exit_reached.emit(body as JashuPlayer)
