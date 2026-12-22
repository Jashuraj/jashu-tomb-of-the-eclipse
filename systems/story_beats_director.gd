class_name StoryBeatsDirector
extends Node3D
## Spatial 4-beat storytelling trigger director auto-attached via BackdropLayer across L1-L20.
## Fires non-blocking mid-level (Z2), action/twist (Z3), and exit bridge (Z4) dialogue pills once per run.

var level_num: int = 0
var _player: Node3D = null
var _triggers: Array[Dictionary] = []


func setup(target_player: Node3D, level_id: int) -> void:
	_player = target_player
	level_num = level_id
	if level_num <= 0:
		return
	var max_x: float = _infer_max_x()
	# Zone 2 (mid), Zone 3 (action/twist), Zone 4 (exit bridge) — never blocks player input!
	var layout: Array = [
		["mid", max_x * 0.28],
		["action", max_x * 0.56],
		["exit", max_x * 0.80],
	]
	for item: Array in layout:
		var beat_name: String = str(item[0])
		var x_pos: float = float(item[1])
		if DialogueManager.get_level_beats(level_num, beat_name).is_empty():
			continue
		var area := Area3D.new()
		area.name = "StoryBeat_" + beat_name
		area.position = Vector3(x_pos, 1.8, 0.0)
		area.collision_layer = 0
		area.collision_mask = 2
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(5.0, 6.0, 4.0)
		cs.shape = bs
		area.add_child(cs)
		area.body_entered.connect(func(body: Node3D) -> void:
			if body == _player:
				trigger_beat(beat_name)
		)
		add_child(area)
		_triggers.append({"beat": beat_name, "x": x_pos})


func trigger_beat(beat_name: String) -> String:
	if level_num <= 0:
		return ""
	return DialogueManager.trigger_level_beat(level_num, beat_name)


func get_trigger_beats() -> Array[String]:
	var out: Array[String] = []
	for t: Dictionary in _triggers:
		out.append(str(t["beat"]))
	return out


func apply_json_beats(beats_arr: Array) -> void:
	if beats_arr.is_empty():
		return
	for ch: Node in get_children():
		ch.queue_free()
	_triggers.clear()
	for item: Variant in beats_arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var bt: String = str(d.get("beat_type", "mid"))
		var did: String = str(d.get("dialogue_id", "")).strip_edges()
		var x_pos: float = float(d.get("x_trigger", 20.0))
		var area := Area3D.new()
		area.name = "StoryBeat_" + bt
		area.position = Vector3(x_pos, 1.8, 0.0)
		area.collision_layer = 0
		area.collision_mask = 2
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(5.0, 6.0, 4.0)
		cs.shape = bs
		area.add_child(cs)
		area.body_entered.connect(func(body: Node3D) -> void:
			if body == _player:
				if not did.is_empty():
					var flag: String = "json_beat_l%02d_%s" % [level_num, bt]
					if GameManager.mark_beat_played(flag):
						if not DialogueManager.play_clip(did, "pill"):
							trigger_beat(bt)
				else:
					trigger_beat(bt)
		)
		add_child(area)
		_triggers.append({"beat": bt, "x": x_pos, "dialogue_id": did})


func _infer_max_x() -> float:
	if not GameManager.current_level_meta.is_empty():
		var mx: float = float(GameManager.current_level_meta.get("max_x", 0.0))
		if mx >= 40.0:
			return mx
	if level_num == 6 or level_num == 8:
		return 110.0
	return 192.0
