class_name TrapSequenceController
extends Node
## Reusable coordinator grouping spikes, blades, boulders, crushers, falling stones,
## and UnstableFloorSegments (CrumblingSlab) for synchronized enable/disable and checkpoint resets (D15).

@export var trap_nodes: Array[Node] = []
@export var unstable_segments: Array[CrumblingSlab] = []


func register_trap(n: Node) -> void:
	if n != null and not trap_nodes.has(n):
		trap_nodes.append(n)


func register_unstable_segment(seg: CrumblingSlab) -> void:
	if seg != null and not unstable_segments.has(seg):
		unstable_segments.append(seg)


func set_sequence_enabled(on: bool) -> void:
	for t: Node in trap_nodes:
		if t != null and is_instance_valid(t) and t.has_method(&"set_trap_enabled"):
			t.call(&"set_trap_enabled", on)


func reset_all() -> void:
	for t: Node in trap_nodes:
		if t != null and is_instance_valid(t) and t.has_method(&"reset_trap"):
			t.call(&"reset_trap")
	for seg: CrumblingSlab in unstable_segments:
		if seg != null and is_instance_valid(seg):
			seg.reset_segment()
