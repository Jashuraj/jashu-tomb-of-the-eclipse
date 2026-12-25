class_name LevelExitVan
extends Area3D
## Dr. Tariq's escape van trigger at the end of Level 1.
## Supports an optional validator Callable so rejected entries never permanently latch the Area.

signal exit_reached(player: JashuPlayer)

var validator: Callable = Callable()
var _done: bool = false
var _player_inside: JashuPlayer = null
var _rejected_while_inside: bool = false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func is_completed() -> bool:
	return _done


func mark_completed() -> void:
	_done = true
	_player_inside = null
	_rejected_while_inside = false


func reset_trigger() -> void:
	_done = false
	_rejected_while_inside = false


func _on_body_entered(body: Node3D) -> void:
	if _done or not (body is JashuPlayer):
		return
	_player_inside = body as JashuPlayer
	_rejected_while_inside = false
	_try_emit_exit(true)


func _on_body_exited(body: Node3D) -> void:
	if body == _player_inside:
		_player_inside = null
		_rejected_while_inside = false


func _physics_process(_delta: float) -> void:
	if _done or _player_inside == null or not is_instance_valid(_player_inside):
		return
	if validator.is_valid():
		_try_emit_exit(false)


func _try_emit_exit(is_initial_enter: bool) -> void:
	if _done or _player_inside == null or not is_instance_valid(_player_inside):
		return
	if validator.is_valid():
		var ok: bool = bool(validator.call(_player_inside, is_initial_enter or not _rejected_while_inside))
		if not ok:
			_rejected_while_inside = true
			return
	_done = true
	var p: JashuPlayer = _player_inside
	_player_inside = null
	_rejected_while_inside = false
	exit_reached.emit(p)
