class_name LevelOathStone
extends Node3D
## Season 1 Finale — Level 20: The Oath Stone (Serabit el-Khadim Summit, X = 0..196 m).
## Red sandstorm approach with waking mummies, Boss 4: Kareem, The Framed Guard,
## Oath Stone Mind Room exposing Dr. Tariq's betrayal, and sealed cave cliffhanger.

const BOSS_SCENE: PackedScene = preload("res://scenes/enemies/boss_duelist.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l20_oath_stone.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _arena_locked: bool = false
var _boss_defeated: bool = false
var _oath_turn_done: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _boss: BossDuelist = null
var _door_back: StaticBody3D = null
var _door_front: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _recall_zone: StoneRecallZone = null
var _mind_room: MindRoomOverlay = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_20_SCENE_PATH
	GameManager.set_level_info(1, 20, "THE OATH STONE", "CONFRONT KAREEM & TOUCH THE OATH STONE")
	GameManager.set_gate_status("ECLIPSE SEALS: 0/2")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	var prior_shards: int = maxi(4, int(SaveManager.current_data.get("scarab_shards", 4)))
	player.shards = clampi(prior_shards, 0, JashuPlayer.TOTAL_SHARDS)
	player.shards_changed.emit(player.shards, JashuPlayer.TOTAL_SHARDS)
	player.died.connect(_on_player_died)
	player.stone_recall_requested.connect(_on_stone_recall_requested)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"desert", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_sandstorm_fx()
	_build_lights()
	_build_oath_stone_echo()
	_spawn_enemies()
	_build_boss()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L15_CLIFF, AudioManager.MUSIC_L5_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if hud != null and is_instance_valid(hud):
		hud.hide_boss_bar()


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
	if _boss != null and not _boss.is_engaged and not _boss.is_dead and not _boss.is_surrendered and player.global_position.x >= 80.0:
		_boss.engage()
	if not _oath_turn_done and player.global_position.x >= 130.0 and player.global_position.x <= 152.0:
		player.set_external_prompt("TOUCH THE OATH STONE WITH [Q] TO SHATTER THE DECREE & OPEN THE EXIT")
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Parry Kareem's slashes or test the Oath Stone with [Q].")


func _build_geometry() -> void:
	var summit := S1LevelKit.make_mat(S1LevelKit.TEX_SINAI_CLIFF, Color(0.95, 0.68, 0.56, 1.0), 3.6, 0.82)
	var monolith := S1LevelKit.make_mat(S1LevelKit.TEX_SINAI_CLIFF, Color(0.62, 0.44, 0.38, 1.0), 3.2, 0.86)

	# Zone 1: Storm approach with waking mummies
	S1LevelKit.add_solid_box(world_root, "SummitApproach", Vector3(26.0, -0.5, 0.0), Vector3(64.0, 1.0, 4.8), summit)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), monolith)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL20", 67.0, 20.0, summit, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "SummitSafeStep", Vector3(67.0, -0.5, 0.0), Vector3(4.5, 1.0, 4.2), summit)

	# Zone 2/3: Summit Boss Arena + Oath Stone monolith
	S1LevelKit.add_solid_box(world_root, "OathArena", Vector3(114.0, -0.5, 0.0), Vector3(76.0, 1.0, 4.8), summit)
	S1LevelKit.add_solid_box(world_root, "ArenaParapet", Vector3(114.0, 0.65, -2.4), Vector3(76.0, 1.3, 1.2), monolith)
	_door_back = S1LevelKit.add_solid_box(world_root, "ArenaDoorBack", Vector3(77.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.6), monolith)
	_door_back.visible = false
	_door_back.collision_layer = 0
	_door_front = S1LevelKit.add_solid_box(world_root, "ArenaDoorFront", Vector3(151.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.6), monolith)
	_gate_ind = S1LevelKit.add_gate_indicator(_door_front, 2, "ECLIPSE SEALS")

	var oath_monolith := MeshInstance3D.new()
	oath_monolith.name = "OathStoneMonolith"
	var om := BoxMesh.new()
	om.size = Vector3(1.6, 3.4, 0.8)
	oath_monolith.mesh = om
	oath_monolith.position = Vector3(138.0, 1.7, -1.5)
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.56, 0.34, 0.28, 1.0)
	omat.emission_enabled = true
	omat.emission = Color(0.18, 0.72, 0.88, 1.0)
	omat.emission_energy_multiplier = 0.55
	oath_monolith.material_override = omat
	world_root.add_child(oath_monolith)

	S1LevelKit.add_brazier(world_root, "SummitBrazier_1", 18.0, 0.0)
	S1LevelKit.add_brazier(world_root, "SummitBrazier_2", 96.0, 0.0)
	S1LevelKit.add_brazier(world_root, "SummitBrazier_3", 132.0, 0.0)
	S1LevelKit.add_prop_sprite(world_root, "PropObelisk_L20", S1LevelKit.PROP_OBELISK, 102.0, 0.0, -1.9, 4.0)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L20", S1LevelKit.PROP_BOULDER, 26.0, 0.0, -1.8, 1.9)

	# Zone 4: Sealed cave mouth exit
	S1LevelKit.add_solid_box(world_root, "SummitExitFloor", Vector3(174.0, -0.5, 0.0), Vector3(44.0, 1.0, 4.8), summit)
	S1LevelKit.add_exit_area(interactables_root, "SeasonFinaleExit", 182.0, 0.0, Color(1.0, 0.42, 0.22, 0.62), func(b: Node3D) -> void:
		if b == player and _oath_turn_done:
			complete_level_20()
	)


func _build_sandstorm_fx() -> void:
	var dust := CPUParticles3D.new()
	dust.name = "RedSandstormFX"
	dust.amount = 36
	dust.lifetime = 2.4
	dust.position = Vector3(106.0, 4.0, 1.2)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(70.0, 4.5, 2.0)
	dust.direction = Vector3(-1.0, -0.15, 0.0)
	dust.spread = 10.0
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = 9.0
	dust.initial_velocity_max = 15.0
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.05, 0.05)
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color(0.92, 0.44, 0.26, 0.45)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = bmat
	dust.mesh = bm
	dust.emitting = true
	world_root.add_child(dust)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(6.0, 4.2, 2.2), Color(1.0, 0.46, 0.24, 1.0), 2.5, 22.0],
		[Vector3(24.0, 4.2, 2.2), Color(1.0, 0.44, 0.24, 1.0), 2.5, 22.0],
		[Vector3(46.0, 4.3, 2.2), Color(1.0, 0.43, 0.23, 1.0), 2.6, 22.0],
		[Vector3(69.0, 4.5, 2.3), Color(1.0, 0.42, 0.23, 1.0), 2.6, 22.0],
		[Vector3(92.0, 4.7, 2.3), Color(1.0, 0.41, 0.22, 1.0), 2.7, 24.0],
		[Vector3(114.0, 4.8, 2.4), Color(1.0, 0.40, 0.22, 1.0), 2.8, 26.0],
		[Vector3(138.0, 3.8, 2.0), Color(0.26, 0.84, 0.96, 1.0), 2.6, 20.0],
		[Vector3(160.0, 3.9, 2.0), Color(0.64, 0.65, 0.60, 1.0), 2.5, 20.0],
		[Vector3(182.0, 4.0, 2.0), Color(1.0, 0.46, 0.24, 1.0), 2.4, 20.0],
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


func _build_oath_stone_echo() -> void:
	_recall_zone = StoneRecallZone.new()
	_recall_zone.name = "OathStoneRecallZone"
	_recall_zone.position = Vector3(138.0, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "m4_l20_oath_stone",
		"title": "The Oath Stone",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "Kareem steps between Nesu-Nakht and the raised bronze dagger.",
				"echoes": [{"id": "e0", "sheet": "smuggler", "cell": Vector2i(0, 0), "world_pos": Vector3(136.0, 1.024, -0.8), "flip_h": false, "tint": Color(0.32, 0.88, 1.0, 1.0)}],
				"clues": [{"id": "c_guard_oath", "title": "Shielded Oath", "note": "Kareem stood in front of the prince, not behind him.", "world_pos": Vector3(136.0, 1.85, -0.4), "is_mind_lie": false, "lie_hint": "Real oath. Inspect the false decree in EVENT."}],
			},
			{
				"label": "EVENT",
				"summary": "The decree names Kareem traitor, signed beside a poisoned cup.",
				"echoes": [{"id": "e1", "sheet": "npc", "cell": Vector2i(0, 0), "world_pos": Vector3(138.5, 1.024, -0.8), "flip_h": true, "tint": Color(0.32, 0.88, 1.0, 1.0), "is_lie_flicker": true}],
				"clues": [{"id": "c_tariq_decree_lie", "title": "Tariq's Sealed Decree", "note": "Dr. Tariq read the death decree and drugged my wine cup himself.", "world_pos": Vector3(138.5, 1.9, -0.4), "is_mind_lie": true, "reveal_note": "THE TURN: Kareem fought to save me. Dr. Tariq betrayed us all!"}],
			},
			{
				"label": "AFTER",
				"summary": "Detonator wires already line the mummy-filled cave mouth.",
				"echoes": [{"id": "e2", "sheet": "npc", "cell": Vector2i(2, 0), "world_pos": Vector3(140.5, 1.024, -0.8), "flip_h": false, "tint": Color(0.95, 0.56, 0.34, 1.0)}],
				"clues": [{"id": "c_charges", "title": "Wired Cave Charges", "note": "Tariq planned to seal the summit chamber from the start.", "world_pos": Vector3(140.5, 1.55, -0.4), "is_mind_lie": false, "lie_hint": "Real charges. Shatter Tariq's decree in EVENT."}],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(func(_eid: StringName, cid: StringName, _note: String) -> void:
		trigger_oath_turn(str(cid))
	)
	interactables_root.add_child(_recall_zone)


func _spawn_enemies() -> void:
	# Wave 1 (Red Sandstorm Approach) -> Wave 2 (Exit Ridge) + Boss 4 Kareem = 8 regular + 1 boss.
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L20_1", 20.0, 0.0, player)
	S1LevelKit.spawn_mummy(enemies_root, "Mummy_L20_1", 28.0, 0.0, player, &"linen_husk")
	S1LevelKit.spawn_mummy(enemies_root, "Crawler_L20_1", 36.0, 0.0, player, &"tomb_crawler")
	S1LevelKit.spawn_mummy(enemies_root, "Mummy_L20_2", 44.0, 0.0, player, &"linen_husk")
	S1LevelKit.spawn_mummy(enemies_root, "Khopesh_L20_1", 52.0, 0.0, player, &"khopesh_guardian")
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L20_2", 60.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L20_1", 158.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L20_1", 166.0, 0.0, player)


func _build_boss() -> void:
	_boss = BOSS_SCENE.instantiate() as BossDuelist
	_boss.name = "BossKareem"
	_boss.boss_title = "KAREEM, THE FRAMED GUARD"
	_boss.max_hp = 280
	_boss.max_posture = 100
	_boss.arena_min_x = 80.0
	_boss.arena_max_x = 148.0
	_boss.position = Vector3(122.0, 0.2, 0.0)
	_boss.boss_tint = Color.WHITE
	_boss.unit_id = &"kareem"
	enemies_root.add_child(_boss)
	_boss.engaged.connect(_on_boss_engaged)
	_boss.stats_changed.connect(func(hp_r: float, p_r: float, st: bool) -> void:
		if not _boss_defeated and not _oath_turn_done:
			hud.show_boss_bar("KAREEM, THE FRAMED GUARD", hp_r, p_r, st)
	)
	_boss.defeated.connect(_on_boss_defeated)


func _on_boss_engaged() -> void:
	dialogue.dismiss_all()
	if not _arena_locked:
		_arena_locked = true
		_door_back.visible = true
		_door_back.collision_layer = 1
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_BOSS_DUEL_FINALE, AudioManager.MUSIC_L4_COMBAT, 0.8)
	dialogue.show_sequence([{
		"speaker": "Kareem",
		"line": "One last fight to the Oath Stone! Then test that rock before you swing again!",
		"vo": VO_DIR + "l20_kareem_intro.wav",
	}])
	hud.show_boss_bar("KAREEM, THE FRAMED GUARD", 1.0, 0.0, false)


func _on_boss_defeated(gold_drop: int) -> void:
	_boss_defeated = true
	hud.hide_boss_bar()
	player.add_gold(gold_drop)
	player.set_external_prompt("TOUCH THE OATH STONE WITH [Q] TO REVEAL THE TRUTH")


func trigger_oath_turn(lie_id: String = "c_tariq_decree_lie") -> void:
	if _oath_turn_done:
		return
	_oath_turn_done = true
	GameManager.record_mind_lie_broken(lie_id)
	player.add_mind_lie_broken()
	if _boss != null and not _boss.is_dead:
		_boss.is_dead = true
		_boss.collision_layer = 0
		_boss.is_engaged = false
	_boss_defeated = true
	hud.hide_boss_bar()
	if _door_back != null:
		_door_back.visible = false
		_door_back.collision_layer = 0
	if _door_front != null:
		S1LevelKit.update_gate_indicator(_gate_ind, 2, 2)
		GameManager.set_gate_status("ECLIPSE SEALS: 2/2 (OPEN)")
		S1LevelKit.ping_gate_open(world_root, _door_front.global_position, player)
		_door_front.visible = false
		_door_front.collision_layer = 0
	GameManager.set_level_info(1, 20, "THE OATH STONE", "OATH REVEALED — REACH THE CAVE MOUTH")
	dialogue.show_sequence([
		{
			"speaker": "Jashu",
			"line": "The Oath Stone... Kareem fought to save me. Tariq drugged the wine and wrote the death decree!",
			"vo": VO_DIR + "l20_oath_turn.wav",
		},
		{
			"speaker": "Dr. Tariq",
			"line": "Forgive me, Jashu. You were never meant to remember the real king. Sleep inside the mountain.",
			"vo": VO_DIR + "l20_tariq_betray.wav",
		},
		{
			"speaker": "Nour",
			"line": "Jashu! Hold on! The cave mouth is sealed, but Kareem and I are digging through from the west ridge!",
			"vo": VO_DIR + "l20_nour_finale.wav",
		},
	])


func _on_stone_recall_requested(zone: Node) -> void:
	if _mind_room != null or not (zone is StoneRecallZone):
		return
	_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_mind_room)
	_mind_room.setup(player, zone as StoneRecallZone)
	_mind_room.closed.connect(func() -> void: _mind_room = null)


func complete_level_20() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 20, "The Oath Stone", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
