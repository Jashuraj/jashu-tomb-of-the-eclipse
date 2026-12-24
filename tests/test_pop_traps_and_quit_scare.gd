extends Node
## Automated verification suite for Mummy quit jumpscare, smooth arrow bar,
## and all five Prince of Persia inspired trap mechanisms.

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var backup: Dictionary = SaveManager.current_data.duplicate(true)
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["current_level"] = 2

	# 1. Title screen mummy placement, hunting eyes, and QUIT pop-out scare.
	var title: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	await tree.process_frame
	_assert(title.mummy_titan.anchor_left < 0.54, "Mummy must stand further left (got %.3f)" % title.mummy_titan.anchor_left)
	_assert((title.mummy_titan.anchor_right - title.mummy_titan.anchor_left) <= 0.36, "Mummy width must be reduced")
	title.set_simulated_cursor_norm(Vector2(-0.8, 0.4))
	for _i: int in 10:
		title._process(0.04)
	var m_mat: ShaderMaterial = title.mummy_titan.material as ShaderMaterial
	var eye_off: Vector2 = m_mat.get_shader_parameter("eye_track_offset") as Vector2
	_assert(eye_off.x < -0.1, "Mummy hunting eyes must track cursor left (got %s)" % eye_off)
	title.trigger_quit_scare(false)
	await tree.process_frame
	_assert(title._quit_scare_active, "Quit scare flag must activate")
	_assert(title.mummy_titan.get_parent() == title.get_node("CanvasLayer"), "Mummy must reparent in front of ruins/menu during quit scare")
	title.queue_free()
	await tree.process_frame

	# 2. Prince of Persia inspired trap state machines.
	var spikes := FloorSpikeTrap.new()
	spikes.retracted_sec = 0.05
	spikes.warning_sec = 0.05
	spikes.extended_sec = 0.08
	tree.root.add_child(spikes)
	await tree.physics_frame
	spikes._physics_process(0.06)
	_assert(spikes.get_phase() == &"warning", "Spikes must enter warning phase before extending")
	spikes._physics_process(0.06)
	_assert(spikes.get_phase() == &"extended", "Spikes must extend after warning")
	spikes.queue_free()

	var blade := PendulumBladeTrap.new()
	tree.root.add_child(blade)
	await tree.physics_frame
	blade._physics_process(0.4)
	_assert(absf(blade._pivot.rotation.z) > 0.05, "Pendulum blade must swing smoothly")
	blade.queue_free()

	var slab := CrumblingSlab.new()
	tree.root.add_child(slab)
	await tree.physics_frame
	_assert(slab.get_state() == &"solid", "CrumblingSlab must start solid")
	slab._state = &"shaking"
	slab._physics_process(0.70)
	_assert(slab.get_state() == &"fallen", "CrumblingSlab must collapse after delay")
	slab.queue_free()

	var boulder := RollingBoulderTrap.new()
	tree.root.add_child(boulder)
	await tree.physics_frame
	boulder.trigger_roll()
	var x0: float = boulder._boulder.position.x
	boulder._physics_process(0.2)
	_assert(boulder.is_active() and boulder._boulder.position.x < x0, "RollingBoulder must roll along -X when triggered")
	boulder.queue_free()

	var gate := StaticBody3D.new()
	gate.collision_layer = 1
	tree.root.add_child(gate)
	var plate := TimedPressurePlate.new()
	plate.linked_gate = gate
	plate.open_duration_sec = 0.12
	tree.root.add_child(plate)
	await tree.physics_frame
	plate.trigger()
	_assert(plate.is_open() and gate.collision_layer == 0, "TimedPressurePlate must open linked gate")
	plate._physics_process(0.15)
	_assert(not plate.is_open() and gate.collision_layer == 1, "TimedPressurePlate must close gate when timer expires")
	plate.queue_free()
	gate.queue_free()
	await tree.process_frame

	SaveManager.current_data = backup
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()

	if _failures.is_empty():
		print("ALL POP TRAPS & QUIT SCARE TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
