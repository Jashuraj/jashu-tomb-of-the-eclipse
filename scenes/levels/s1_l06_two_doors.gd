class_name LevelTwoDoors
extends Node3D
## Season 1 Level 6: Two Doors, One Grave (Bent Pyramid Lower Chamber, X = -4..110 m).
## Rebuilt with 1.6 m solid floors (top Y=0.0), marked West Door spike recess, Mind Room #2,
## 16 m Weight Shift breakaway pit with isolated KillZone (X=62.5..77.5, Y <= -6.0), and 7 enemies.

const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")
const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const TEX_CRYPT_FLOOR_PATH: String = "res://assets/textures/two_doors/tex_crypt_floor.png"
const TEX_TWIN_DOOR_PATH: String = "res://assets/textures/two_doors/tex_twin_door.png"
const FALLBACK_LIMESTONE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const BG_TOMB_PATH: String = "res://assets/textures/backgrounds/bg_l6_two_doors.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.15, 0.0)
const TUT_RECALL_PC: String = "TWIN DOORS: [1] OR [X] -> [Q] TO READ THE SEAL WITH STONE RECALL"
const TUT_RECALL_TOUCH: String = "TWIN DOORS: [CYCLE] -> [POWER] FOR STONE RECALL"

var level_meta: Dictionary = {
	"max_x": 110.0,
	"has_mind_room": true,
	"zones": [
		{"label": "Corbelled Descent", "x0": -4.0, "x1": 24.0, "tag": "ENTRY"},
		{"label": "Twin-Door Crypt", "x0": 24.0, "x1": 56.0, "tag": "MIND ROOM #2"},
		{"label": "Weight Shift Pit", "x0": 56.0, "x1": 90.0, "tag": "BREAKAWAY PIT"},
		{"label": "Burial Shaft", "x0": 90.0, "x1": 110.0, "tag": "EXIT"},
	],
}

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _north_door_unlocked: bool = false
var _west_trap_warned: bool = false
var _spike_cooldown: float = 0.0
var _tut_recall_shown: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _north_door: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _west_door_visual: MeshInstance3D = null
var _recall_zone: StoneRecallZone = null
var _active_mind_room: MindRoomOverlay = null
var _breakaway_stones: Array[Dictionary] = []

var _mat_floor: StandardMaterial3D = null
var _mat_wall: StandardMaterial3D = null
var _mat_gold_door: StandardMaterial3D = null
var _mat_clay_door: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_6_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 6, "TWO DOORS, ONE GRAVE", "EXPOSE THE TWIN-DOOR LIE WITH STONE RECALL")
	GameManager.set_level_meta(level_meta)
	GameManager.set_gate_status("NORTH SEAL: 0/1")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	player.died.connect(_on_player_died)
	player.stone_recall_requested.connect(_open_mind_room)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_zone_lights()
	_build_mind_room_echo()
	_spawn_enemies()
	_build_exit()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L6_EXPLORE, AudioManager.MUSIC_L2_EXPLORE, 1.0)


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
	_spike_cooldown = maxf(0.0, _spike_cooldown - delta)
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
	_update_breakaway_stones(delta)
	_update_zone_triggers()


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _make_material(tex_path: String, fallback_path: String, tint: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.06
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var chosen: String = tex_path if ResourceLoader.exists(tex_path) else (fallback_path if ResourceLoader.exists(fallback_path) else "")
	if not chosen.is_empty():
		mat.albedo_texture = load(chosen)
		mat.albedo_color = tint
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	else:
		mat.albedo_color = tint
	return mat


func _init_materials() -> void:
	_mat_floor = _make_material(TEX_CRYPT_FLOOR_PATH, FALLBACK_LIMESTONE_PATH, Color(0.46, 0.42, 0.38, 1.0), 3.6, 0.88)
	_mat_wall = _make_material(FALLBACK_LIMESTONE_PATH, "", Color(0.54, 0.48, 0.40, 1.0), 3.4, 0.84)
	_mat_gold_door = _make_material(TEX_TWIN_DOOR_PATH, FALLBACK_LIMESTONE_PATH, Color(0.95, 0.78, 0.32, 1.0), 2.8, 0.52)
	_mat_clay_door = _make_material(TEX_TWIN_DOOR_PATH, FALLBACK_LIMESTONE_PATH, Color(0.52, 0.34, 0.25, 1.0), 2.8, 0.92)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"tomb", player, BG_TOMB_PATH)


func _add_solid_box(name_str: String, pos: Vector3, sz: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name_str
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	world_root.add_child(body)
	return body


func _add_wall_run_zone(name_str: String, center: Vector3, sz: Vector3) -> WallRunZone:
	var wz := WallRunZone.new()
	wz.name = name_str
	wz.position = center
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	wz.add_child(cs)
	interactables_root.add_child(wz)
	return wz


func _build_geometry() -> void:
	# Zone 1: Corbelled Descent (X=-4..24, solid 1.6 m thick, top Y=0.0, Z=-2..+2)
	_add_solid_box("DescentFloor", Vector3(10.0, -0.8, 0.0), Vector3(28.0, 1.6, 4.0), _mat_floor)
	_add_solid_box("DescentBoundaryLeft", Vector3(-4.6, 3.0, 0.0), Vector3(1.2, 8.0, 4.0), _mat_wall)
	_add_solid_box("DescentBackWall", Vector3(10.0, 4.0, -2.6), Vector3(28.0, 9.0, 1.2), _mat_wall)

	# Zone 2: Twin-Door Crypt (X=24..56, solid 1.6 m thick, top Y=0.0, Z=-2..+2)
	_add_solid_box("CryptFloor", Vector3(40.0, -0.8, 0.0), Vector3(32.0, 1.6, 4.0), _mat_floor)
	_add_solid_box("CryptBackWall", Vector3(40.0, 4.2, -2.6), Vector3(32.0, 9.4, 1.2), _mat_wall)
	S1LevelKit.add_floor_spikes(interactables_root, "DescentSpikes_L6", 16.0, 0.0, 2.6, 0.0)
	S1LevelKit.add_pendulum_blade(interactables_root, "CryptBlade_L6", 44.0, 3.65, 0.4, 2.5)
	S1LevelKit.add_floor_spikes(interactables_root, "CryptSpikes_L6", 49.0, 0.0, 2.6, 0.9)

	# West Door visual + marked 3.0 m spike trap recess (X=33.0..36.0, well away from spawn!)
	_west_door_visual = MeshInstance3D.new()
	_west_door_visual.name = "WestClayDoor"
	var wbm := BoxMesh.new()
	wbm.size = Vector3(2.8, 4.2, 0.6)
	_west_door_visual.mesh = wbm
	_west_door_visual.material_override = _mat_clay_door
	_west_door_visual.position = Vector3(34.5, 2.1, -1.75)
	world_root.add_child(_west_door_visual)

	var spike_mat := StandardMaterial3D.new()
	spike_mat.albedo_color = Color(0.76, 0.24, 0.16, 1.0)
	spike_mat.roughness = 0.45
	spike_mat.metallic = 0.6
	for sx: float in [33.4, 34.1, 34.8, 35.5]:
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.02
		cm.bottom_radius = 0.16
		cm.height = 0.42
		cm.radial_segments = 6
		cone.mesh = cm
		cone.material_override = spike_mat
		cone.position = Vector3(sx, 0.21, -0.95)
		world_root.add_child(cone)
	var recess_strip := MeshInstance3D.new()
	recess_strip.name = "WestSpikeRecessMark"
	var rbm := BoxMesh.new()
	rbm.size = Vector3(3.0, 0.05, 1.4)
	recess_strip.mesh = rbm
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = Color(0.86, 0.22, 0.16, 0.65)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	recess_strip.material_override = rmat
	recess_strip.position = Vector3(34.5, 0.03, -0.95)
	world_root.add_child(recess_strip)

	# North Door blocking Zone 3 progression until Mind Lie #2 is shattered
	_north_door = _add_solid_box("NorthGoldDoor", Vector3(54.0, 2.8, 0.0), Vector3(1.2, 6.6, 4.0), _mat_gold_door)
	_gate_ind = S1LevelKit.add_gate_indicator(_north_door, 1, "NORTH SEAL")

	# Zone 3: Weight Shift Pit (entry X=56..62 -> 16 m pit X=62..78 -> exit X=78..90)
	_add_solid_box("PitEntryLedge", Vector3(59.0, -0.8, 0.0), Vector3(6.0, 1.6, 4.0), _mat_floor)
	_add_solid_box("PitBackWall", Vector3(70.0, 3.2, -1.8), Vector3(24.0, 9.0, 1.4), _mat_wall)
	_add_wall_run_zone("WallRunCryptA", Vector3(65.5, 2.2, -0.45), Vector3(9.5, 3.6, 2.4))
	_add_wall_run_zone("WallRunCryptB", Vector3(74.5, 2.2, -0.45), Vector3(9.5, 3.6, 2.4))
	_breakaway_stones.clear()
	for i: int in 3:
		var bx: float = 65.0 + float(i) * 5.0
		var stone := _add_solid_box("BreakawayStone_%d" % i, Vector3(bx, -0.5, 0.0), Vector3(3.4, 1.0, 3.6), _mat_floor)
		_breakaway_stones.append({
			"node": stone,
			"base_pos": stone.position,
			"triggered": false,
			"timer": 0.0,
			"fallen": false,
		})
	_add_solid_box("PitExitLedge", Vector3(84.0, -0.8, 0.0), Vector3(12.0, 1.6, 4.0), _mat_floor)

	# Zone 4: Burial Shaft Exit (X=90..110, solid 1.6 m thick)
	_add_solid_box("ExitFloor", Vector3(100.0, -0.8, 0.0), Vector3(20.0, 1.6, 4.0), _mat_floor)
	_add_solid_box("ExitBackWall", Vector3(100.0, 4.0, -2.6), Vector3(20.0, 9.0, 1.2), _mat_wall)

	# Dedicated Pit KillZone strictly inside X=62.5..77.5 and Y <= -6.0 m
	var kz := Area3D.new()
	kz.name = "KillZone"
	kz.position = Vector3(70.0, -7.5, 0.0)
	kz.collision_layer = 0
	kz.collision_mask = 2
	var kz_cs := CollisionShape3D.new()
	var kz_bs := BoxShape3D.new()
	kz_bs.size = Vector3(15.0, 3.0, 6.0)
	kz_cs.shape = kz_bs
	kz.add_child(kz_cs)
	kz.body_entered.connect(func(body: Node3D) -> void:
		if body == player and not _death_shown:
			player.apply_damage(999, "Tip: Use Weight Shift [2 / X -> Q] to clear the collapsing crypt pit.")
	)
	world_root.add_child(kz)

	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L6_1", S1LevelKit.PROP_SARCOPHAGUS, 28.0, 0.0, -1.5, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L6_2", S1LevelKit.PROP_SARCOPHAGUS, 98.0, 0.0, -1.5, 2.2)


func _update_breakaway_stones(delta: float) -> void:
	for st: Dictionary in _breakaway_stones:
		var node: StaticBody3D = st["node"] as StaticBody3D
		if node == null or bool(st["fallen"]):
			continue
		if not bool(st["triggered"]):
			if absf(player.global_position.x - node.position.x) <= 1.85 and absf(player.global_position.y) <= 0.45:
				st["triggered"] = true
		else:
			st["timer"] = float(st["timer"]) + delta
			var t: float = float(st["timer"])
			var bp: Vector3 = st["base_pos"]
			if t < 0.90:
				# 0.9 s rumble strictly after player touches the stone.
				node.position = bp + Vector3(sin(t * 58.0) * 0.08, cos(t * 48.0) * 0.04, 0.0)
			else:
				node.position.y -= delta * 14.0
				if node.position.y < -12.0:
					st["fallen"] = true
					node.collision_layer = 0


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(10.0, 4.0, 2.2), Color(1.0, 0.72, 0.36, 1.0), 2.5, 20.0],
		[Vector3(27.0, 4.2, 2.1), Color(0.98, 0.74, 0.38, 1.0), 2.6, 20.0],
		[Vector3(44.0, 4.4, 2.0), Color(0.95, 0.78, 0.38, 1.0), 2.8, 22.0],
		[Vector3(58.0, 4.4, 2.0), Color(0.95, 0.72, 0.35, 1.0), 2.5, 20.0],
		[Vector3(70.0, 4.4, 2.0), Color(0.95, 0.68, 0.32, 1.0), 2.4, 20.0],
		[Vector3(85.0, 4.3, 2.0), Color(0.62, 0.78, 0.68, 1.0), 2.5, 20.0],
		[Vector3(100.0, 4.2, 2.0), Color(0.28, 0.88, 1.0, 1.0), 2.6, 20.0],
	]
	for sp: Array in specs:
		var l := OmniLight3D.new()
		l.position = sp[0]
		l.light_color = sp[1]
		l.light_energy = float(sp[2])
		l.omni_range = float(sp[3])
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	_update_active_lights()


func _build_mind_room_echo() -> void:
	_recall_zone = StoneRecallZone.new()
	_recall_zone.name = "SealedBurialRecallZone"
	_recall_zone.position = Vector3(44.0, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "m3_l6_sealed_burial",
		"title": "The Sealed Burial",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "Builders seal both doors in silence. Gold leaf shines fresh on the north doorway.",
				"echoes": [
					{
						"id": "builder_before",
						"sheet": "npc",
						"cell": Vector2i(0, 0),
						"world_pos": Vector3(42.2, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_gold_seal",
						"title": "Fresh Gold Seal",
						"note": "Gold leaf pressed cleanly across the north latch with zero tool scratches.",
						"world_pos": Vector3(42.2, 1.85, -0.4),
						"is_mind_lie": false,
						"lie_hint": "The north gold seal is real. Inspect the falling dust in EVENT.",
					},
				],
			},
			{
				"label": "EVENT",
				"summary": "Masons flee the west doorway while fine clay dust drifts straight UPWARD into the ceiling.",
				"echoes": [
					{
						"id": "mason_lie",
						"sheet": "smuggler",
						"cell": Vector2i(2, 2),
						"world_pos": Vector3(44.5, 1.024, -0.8),
						"flip_h": true,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
						"is_lie_flicker": true,
					},
				],
				"clues": [
					{
						"id": "clue_upward_dust_lie",
						"title": "Upward Falling Dust",
						"note": "The west door's cracked clay dust rises upward toward the shaft instead of falling to the floor.",
						"world_pos": Vector3(44.5, 1.92, -0.4),
						"is_mind_lie": true,
						"reveal_note": "CONTRADICTION EXPOSED: The west clay door hides a counterweight spike trap. The north gold seal is safe!",
					},
				],
			},
			{
				"label": "AFTER",
				"summary": "Fresh bootprints remain only beside the north seal; the west clay floor is scorched with iron spikes.",
				"echoes": [
					{
						"id": "footprints_after",
						"sheet": "npc",
						"cell": Vector2i(2, 0),
						"world_pos": Vector3(46.5, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.24, 0.88, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_safe_prints",
						"title": "North Bootprints",
						"note": "Builders walked away exclusively from the north golden door.",
						"world_pos": Vector3(46.5, 1.45, -0.4),
						"is_mind_lie": false,
						"lie_hint": "Those tracks match reality. Shatter the upward dust illusion in EVENT.",
					},
				],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(_on_mind_lie_broken)
	interactables_root.add_child(_recall_zone)


func _open_mind_room(zone: Node) -> void:
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		return
	var rz: StoneRecallZone = zone as StoneRecallZone
	if rz == null:
		return
	hud.clear_tutorial_prompt(&"l6_stone_recall")
	_active_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_active_mind_room)
	_active_mind_room.setup(player, rz)
	_active_mind_room.closed.connect(func() -> void:
		_active_mind_room = null
	)


func _on_mind_lie_broken(_echo_id: StringName, _clue_id: StringName, secret_note: String) -> void:
	if _north_door_unlocked:
		return
	_north_door_unlocked = true
	AudioManager.play_sfx(&"gold_pickup", 0.04, -2.0)
	if not secret_note.is_empty():
		GameManager.record_evidence("THE SEALED BURIAL", secret_note, "MIND LIE")
	if _north_door != null:
		S1LevelKit.update_gate_indicator(_gate_ind, 1, 1)
		S1LevelKit.ping_gate_open(world_root, _north_door.global_position, player)
		_north_door.visible = false
		_north_door.collision_layer = 0
	GameManager.set_gate_status("NORTH SEAL: 1/1 (OPEN)")
	DialogueManager.show_line(
		"Jashu",
		"That dust fell upward! The west door is a spike trap. The north seal opens clean.",
		VO_DIR + "l6_jashu_lie_broken.wav"
	)
	GameManager.set_level_info(1, 6, "TWO DOORS, ONE GRAVE", "CROSS THE COLLAPSING PIT TO THE BURIAL SHAFT")


func _spawn_enemies() -> void:
	# Wave 1 (Descent) -> Wave 2 (Crypt Exit Guard) -> Wave 3 (Pit Exit & Burial Shaft) = 7 enemies.
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L6_1", 16.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L6_1", 22.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L6_2", 50.0, 0.0, player)
	var shield := SHIELD_SCENE.instantiate() as IronWingShield
	shield.name = "Shield_L6_1"
	shield.position = Vector3(82.0, 0.05, 0.0)
	enemies_root.add_child(shield)
	shield.set_player_ref(player)
	var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	sm.name = "Smuggler_L6_1"
	sm.position = Vector3(88.0, 0.05, 0.0)
	enemies_root.add_child(sm)
	sm.set_player_ref(player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L6_1", 95.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L6_1", 100.0, 0.0, player)


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "BurialShaftExit"
	exit_area.position = Vector3(104.0, 1.4, 0.0)
	exit_area.collision_layer = 0
	exit_area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4.0, 4.0, 3.0)
	cs.shape = bs
	exit_area.add_child(cs)
	var beacon := MeshInstance3D.new()
	var bm_mesh := BoxMesh.new()
	bm_mesh.size = Vector3(2.4, 3.6, 0.4)
	beacon.mesh = bm_mesh
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color(0.24, 0.88, 1.0, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			complete_level_6()
	)
	interactables_root.add_child(exit_area)


func _update_zone_triggers() -> void:
	var px: float = player.global_position.x
	if not _west_trap_warned and not _north_door_unlocked and absf(px - 34.5) <= 3.0:
		_west_trap_warned = true
		player.set_external_prompt("WEST CLAY DOOR: SPIKE TRAP WARNING — CHECK STONE RECALL")
	if _spike_cooldown <= 0.0 and px >= 33.0 and px <= 36.0 and player.global_position.y <= 0.35 and absf(player.global_position.z) < 1.2:
		_spike_cooldown = 1.0
		player.apply_damage(12, "Tip: Avoid the recessed West Clay Door spikes.")
	if not _tut_recall_shown and not _north_door_unlocked and px >= 38.0 and px <= 52.0:
		_tut_recall_shown = true
		hud.set_tutorial_prompt(&"l6_stone_recall", TUT_RECALL_PC, TUT_RECALL_TOUCH)


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Nour",
			"line": "Radio static is thick down there. Two sealed doors ahead: one carries fresh gold leaf, the other cracked dry clay.",
			"vo": VO_DIR + "l6_nour_brief.wav",
		},
		{
			"speaker": "Jashu",
			"line": "Two doors, one grave. Let me read the dust with Stone Recall before I pick the wrong seal.",
			"vo": VO_DIR + "l6_jashu_brief.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_6() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"You cleared the crypt. Keep descending; thermal echoes point straight to the third tomb.",
		VO_DIR + "l6_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		6,
		"Two Doors, One Grave",
		_elapsed_sec,
		player.gold,
		player.shards,
		GameManager.current_mind_lies_broken,
		1,
		GameManager.current_mind_lie_ids
	)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(killer_tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = killer_tip
	var ds: DeathScreen = DEATH_SCENE.instantiate() as DeathScreen
	add_child(ds)
