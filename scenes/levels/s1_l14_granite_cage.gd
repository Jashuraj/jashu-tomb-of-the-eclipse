class_name LevelGraniteCage
extends Node3D
## Season 1 Level 14: Granite Cage (Aswan Underground Shaft, X = 0..192 m).
## High-tension horror sand-drain portcullis, silent stalkers, and fresh claw scratches clue.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l14_granite_cage.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l6_two_doors.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _claw_found: bool = false
var _portcullis_open: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _portcullis: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _total_stalkers: int = 8
var _last_dead_count: int = -1
var _cell_switches_done: int = 0
var _cell_switch_states: Array[bool] = [false, false]
var _switch_conduits: Array[StandardMaterial3D] = []

@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var dialogue: DialogueOverlay = $DialogueOverlay
@onready var world_root: Node3D = $Geometry
@onready var interactables_root: Node3D = $Interactables
@onready var enemies_root: Node3D = $Enemies


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	GameManager.clear_level_run_state()
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_14_SCENE_PATH
	GameManager.set_level_info(1, 14, "GRANITE CAGE", "FLIP CELL LOCKS OR CLEAR STALKERS")
	GameManager.set_gate_status("CELL LOCKS: 0/2")
	hud.bind_player(player)
	player.global_position = SPAWN_POS
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"tomb", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_lights()
	_spawn_enemies()
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Portcullis sealed tight. Masked cult hunters are stalking strictly by sound in here.",
		"vo": VO_DIR + "l14_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L7_EXPLORE, AudioManager.MUSIC_L6_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func _on_settings_changed(_s: Dictionary) -> void:
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta
	_light_timer += delta
	if _light_timer >= 0.10:
		_light_timer = 0.0
		S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())
	if not _claw_found and player.global_position.x >= 96.0:
		trigger_claw_scratches()
	var sw_xs: Array[float] = [48.0, 112.0]
	for idx: int in sw_xs.size():
		if not _cell_switch_states[idx] and absf(player.global_position.x - sw_xs[idx]) <= 3.0:
			player.set_external_prompt("[E] FLIP CELL LOCK %d/2" % (idx + 1))
			if Input.is_action_just_pressed(&"interact"):
				flip_cell_switch(idx)
	var alive: int = _count_alive_stalkers()
	var dead_cnt: int = maxi(0, _total_stalkers - alive)
	if dead_cnt != _last_dead_count:
		_last_dead_count = dead_cnt
		if not _portcullis_open and _cell_switches_done == 0:
			S1LevelKit.update_gate_indicator(_gate_ind, mini(2, int(dead_cnt >= 4) + int(dead_cnt >= 8)), 2)
	if not _portcullis_open and (alive == 0 or _cell_switches_done >= 2):
		open_portcullis()
	elif not _portcullis_open and player.global_position.x >= 122.0 and player.global_position.x <= 138.0:
		player.set_external_prompt("PORTCULLIS SEALED — CELL LOCKS: %d/2" % _cell_switches_done)
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Parry silent hunters and watch for the red bash glint.")


func _count_alive_stalkers() -> int:
	var alive: int = 0
	for ch: Node in enemies_root.get_children():
		if "is_dead" in ch and not bool(ch.get("is_dead")):
			alive += 1
	return alive


func _all_stalkers_down() -> bool:
	return _count_alive_stalkers() == 0


func flip_cell_switch(idx: int) -> void:
	if idx < 0 or idx >= _cell_switch_states.size() or _cell_switch_states[idx]:
		return
	_cell_switch_states[idx] = true
	_cell_switches_done += 1
	if idx < _switch_conduits.size() and _switch_conduits[idx] != null:
		_switch_conduits[idx].albedo_color = Color(0.28, 0.96, 0.62, 0.92)
	AudioManager.play_sfx(&"sword_parry_clang", 0.12, -2.0)
	S1LevelKit.update_gate_indicator(_gate_ind, _cell_switches_done, 2)
	GameManager.set_gate_status("CELL LOCKS: %d/2" % _cell_switches_done)
	if _cell_switches_done >= 2:
		open_portcullis()


func open_portcullis() -> void:
	if _portcullis_open:
		return
	_portcullis_open = true
	S1LevelKit.update_gate_indicator(_gate_ind, 2, 2)
	GameManager.set_gate_status("CELL LOCKS: 2/2 (OPEN)")
	if _portcullis != null:
		S1LevelKit.ping_gate_open(world_root, _portcullis.global_position, player)
		_portcullis.visible = false
		_portcullis.collision_layer = 0
	GameManager.set_level_info(1, 14, "GRANITE CAGE", "PORTCULLIS OPEN — REACH AIR SHAFT")
	dialogue.show_sequence([{
		"speaker": "Nour",
		"line": "Air shaft cleared! Next bearing leads straight into the Sinai cliffs.",
		"vo": VO_DIR + "l14_nour_exit.wav",
	}])


func trigger_claw_scratches() -> void:
	if _claw_found:
		return
	_claw_found = true
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Fresh claw scratches gouged inside solid sealed stone. Whatever made these is waking up.",
		"vo": VO_DIR + "l14_jashu_claws.wav",
	}])


func _build_geometry() -> void:
	var stone := S1LevelKit.make_mat(S1LevelKit.TEX_CRYPT, Color(0.46, 0.36, 0.34, 1.0), 3.6, 0.88)
	var wall := S1LevelKit.make_mat(S1LevelKit.TEX_LIMESTONE, Color(0.38, 0.30, 0.28, 1.0), 3.4, 0.86)
	var iron := S1LevelKit.make_mat(S1LevelKit.TEX_CONTAINER, Color(0.24, 0.22, 0.24, 1.0), 3.0, 0.56, 0.65)

	S1LevelKit.add_solid_box(world_root, "CageFloor", Vector3(68.0, -0.5, 0.0), Vector3(148.0, 1.0, 4.8), stone)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), wall)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL14", 62.0, 14.0, wall, 0.0, 2.4)
	_portcullis = S1LevelKit.add_solid_box(world_root, "SandDrainPortcullis", Vector3(136.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.6), iron)
	_gate_ind = S1LevelKit.add_gate_indicator(_portcullis, 2, "CELL LOCKS")
	# 2 visible Cell Lock switches with lit floor conduits leading straight to SandDrainPortcullis.
	_switch_conduits.clear()
	for idx: int in 2:
		var sx: float = 48.0 if idx == 0 else 112.0
		var sw := MeshInstance3D.new()
		sw.name = "CellSwitch_%d" % (idx + 1)
		var sm := BoxMesh.new()
		sm.size = Vector3(0.55, 1.35, 0.35)
		sw.mesh = sm
		var smat := StandardMaterial3D.new()
		smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		smat.albedo_color = Color(1.0, 0.62, 0.18, 0.96)
		sw.material_override = smat
		sw.position = Vector3(sx, 0.68, -1.65)
		world_root.add_child(sw)
		var span: float = 136.0 - sx
		var cond := MeshInstance3D.new()
		cond.name = "CellConduit_%d" % (idx + 1)
		var cm := BoxMesh.new()
		cm.size = Vector3(span, 0.025, 0.12)
		cond.mesh = cm
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(0.32, 0.22, 0.16, 0.72)
		cmat.metallic = 0.65
		cmat.roughness = 0.55
		cond.material_override = cmat
		cond.position = Vector3(sx + span * 0.5, 0.015, -1.52 - float(idx) * 0.18)
		cond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(cond)
		_switch_conduits.append(cmat)
	S1LevelKit.add_solid_box(world_root, "ExitHall", Vector3(168.0, -0.5, 0.0), Vector3(52.0, 1.0, 4.6), stone)
	S1LevelKit.add_loot_chest(interactables_root, "ShaftSupplyL14", 50.0, 0.0, 150, 12, 30)
	S1LevelKit.add_brazier(world_root, "CageBrazier_1", 18.0, 0.0)
	S1LevelKit.add_brazier(world_root, "CageBrazier_2", 96.0, 0.0)
	S1LevelKit.add_brazier(world_root, "CageBrazier_3", 158.0, 0.0)
	S1LevelKit.add_prop_sprite(world_root, "Boulder_L14_1", S1LevelKit.PROP_BOULDER, 32.0, 0.0, -1.8, 1.8)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L14_1", S1LevelKit.PROP_SARCOPHAGUS, 108.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_exit_area(interactables_root, "SinaiShaftExit", 184.0, 0.0, Color(0.95, 0.72, 0.34, 0.55), func(b: Node3D) -> void:
		if b == player:
			complete_level_14()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(16.0, 4.0, 2.2), Color(0.95, 0.62, 0.30, 1.0), 2.2, 20.0],
		[Vector3(36.0, 4.0, 2.2), Color(0.93, 0.60, 0.30, 1.0), 2.3, 20.0],
		[Vector3(56.0, 4.0, 2.2), Color(0.92, 0.58, 0.29, 1.0), 2.3, 20.0],
		[Vector3(76.0, 4.0, 2.2), Color(0.90, 0.56, 0.28, 1.0), 2.4, 20.0],
		[Vector3(96.0, 4.0, 2.2), Color(0.88, 0.54, 0.28, 1.0), 2.4, 20.0],
		[Vector3(114.0, 4.0, 2.2), Color(0.90, 0.58, 0.30, 1.0), 2.4, 20.0],
		[Vector3(131.0, 4.0, 2.2), Color(0.91, 0.62, 0.32, 1.0), 2.4, 20.0],
		[Vector3(148.0, 4.0, 2.2), Color(0.92, 0.66, 0.34, 1.0), 2.4, 20.0],
		[Vector3(165.0, 3.9, 2.1), Color(0.62, 0.76, 0.65, 1.0), 2.5, 20.0],
		[Vector3(182.0, 3.8, 2.0), Color(0.32, 0.86, 0.96, 1.0), 2.6, 20.0],
	]:
		var l := OmniLight3D.new()
		l.position = sp[0]
		l.light_color = sp[1]
		l.light_energy = float(sp[2])
		l.omni_range = float(sp[3])
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _spawn_enemies() -> void:
	# Wave 1 (Upper Shaft) -> Wave 2 (Claw Hall) -> Wave 3 (Portcullis Guard) = 8 stalkers.
	S1LevelKit.spawn_smuggler(enemies_root, "Stalker_L14_4", 26.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L14_1", 34.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L14_1", 40.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L14_1", 54.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L14_1", 78.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Stalker_L14_6", 104.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L14_1", 118.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L14_2", 126.0, 0.0, player)
	_total_stalkers = enemies_root.get_child_count()


func complete_level_14() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 14, "Granite Cage", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
