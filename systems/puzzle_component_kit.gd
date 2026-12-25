class_name PuzzleComponentKit
extends Node
## Reusable data-configured puzzle solver for sequence switches, symbol sockets,
## rotating dials, mirror/reflector alignment, counterweights, and Cold-Weld repairs (D15).

signal step_accepted(puzzle_id: String, step_index: int, total_steps: int)
signal step_rejected(puzzle_id: String, supplied_id: String)
signal puzzle_solved(puzzle_id: String)
signal puzzle_reset(puzzle_id: String)

@export var level_id: int = 1
@export var puzzle_id: String = "puzzle_1"
@export var required_sequence: Array[String] = []
@export var order_sensitive: bool = true
@export var persist_solved: bool = true
@export var linked_gates: Array[Node3D] = []

var entered_steps: Array[String] = []
var is_solved: bool = false


func _ready() -> void:
	if persist_solved and bool(CheckpointManager.get_puzzle_state(level_id, puzzle_id, false)):
		is_solved = true
		_open_linked_gates()


func submit_step(step_id: String) -> bool:
	if is_solved or step_id.is_empty():
		return false
	if required_sequence.is_empty():
		_solve()
		return true
	if order_sensitive:
		var expected: String = required_sequence[entered_steps.size()]
		if step_id != expected:
			entered_steps.clear()
			AudioManager.play_sfx(&"mind_lie_wrong", 0.04, -5.0)
			step_rejected.emit(puzzle_id, step_id)
			return false
		entered_steps.append(step_id)
	else:
		if not required_sequence.has(step_id) or entered_steps.has(step_id):
			return false
		entered_steps.append(step_id)

	AudioManager.play_sfx(&"stone_recall_chime", 0.05, -5.0)
	step_accepted.emit(puzzle_id, entered_steps.size(), required_sequence.size())
	if entered_steps.size() >= required_sequence.size():
		_solve()
	return true


func reset_puzzle() -> void:
	if is_solved and persist_solved:
		return
	entered_steps.clear()
	puzzle_reset.emit(puzzle_id)


func _solve() -> void:
	if is_solved:
		return
	is_solved = true
	if persist_solved:
		CheckpointManager.set_puzzle_state(level_id, puzzle_id, true)
	_open_linked_gates()
	AudioManager.play_sfx(&"mind_lie_shatter", 0.04, -3.0)
	puzzle_solved.emit(puzzle_id)


func _open_linked_gates() -> void:
	for g: Node3D in linked_gates:
		if g == null or not is_instance_valid(g):
			continue
		if g is CollisionObject3D:
			(g as CollisionObject3D).collision_layer = 0
		g.visible = false
