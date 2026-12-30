class_name LevelBargeOnNile
extends Node3D
## Season 1 Level 12: Barge on the Nile (Night River Convoy, X = 0..192 m).
## Moving lantern-lit barges, wet stone blocking Stone Recall, dry granite Mind Room #3 lie.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l12_barge_on_nile.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l4_auction_ship.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _sway_time: float = 0.0
var _zone_lights: Array[OmniLight3D] = []
var _moving_barge: StaticBody3D = null
var _recall_zone: StoneRecallZone = null
var _mind_room: MindRoomOverlay = null
var _gate_exit: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _wet_block_hit: bool = false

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_12_SCENE_PATH
	GameManager.set_level_info(1, 12, "BARGE ON THE NILE", "CROSS CONVOY & EXPOSE MIND LIE #3")
	GameManager.set_gate_status("WINCH LOCKS: 0/2")
	hud.bind_player(player)
	player.global_position = SPAWN_POS
	player.died.connect(_on_player_died)
	player.stone_recall_requested.connect(_on_stone_recall_requested)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"ship", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_lights()
	_build_mind_room_echo()
	_spawn_enemies()
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Wet stone blocks Stone Recall completely. Need dry deck granite to read the ambush.",
		"vo": VO_DIR + "l12_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.set_rain_ambience(true)
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L12_BARGE, AudioManager.MUSIC_L4_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_all_ambience()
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
	_sway_time += delta
	if _moving_barge != null:
		_moving_barge.position.x = 57.5 + sin(_sway_time * 1.1) * 1.4
	_light_timer += delta
	if _light_timer >= 0.10:
		_light_timer = 0.0
		S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())
	if not _wet_block_hit and player.global_position.x >= 34.0 and player.global_position.x <= 46.0:
		_wet_block_hit = true
		player.set_external_prompt("WET STONE BLOCKS STONE RECALL — FIND DRY GRANITE AHEAD")
	if _gate_exit != null and _gate_exit.collision_layer != 0 and player.global_position.x >= 106.0 and player.global_position.x <= 148.0:
		player.set_external_prompt("CONVOY GATE SEALED — PRESS [Q] ON CYAN STONE (X=114) & SHATTER MIND LIE #3")
	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Time your jumps onto the swaying river barges.")


func _build_geometry() -> void:
	var wood := S1LevelKit.make_mat(S1LevelKit.TEX_WOOD, Color(0.58, 0.44, 0.30, 1.0), 3.4, 0.65)
	var hull := S1LevelKit.make_mat(S1LevelKit.TEX_STEEL_DECK, Color(0.28, 0.32, 0.36, 1.0), 3.6, 0.48, 0.55)
	var granite := S1LevelKit.make_mat(S1LevelKit.TEX_LIMESTONE, Color(0.62, 0.58, 0.52, 1.0), 3.2, 0.80)

	# Zone 1: Barge A (X = -6..50) with wet stone zone teaching weakness
	S1LevelKit.add_solid_box(world_root, "BargeA", Vector3(22.0, -0.5, 0.0), Vector3(56.0, 1.0, 4.6), wood)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.6), hull)
	S1LevelKit.add_solid_box(world_root, "WetStoneSlab", Vector3(40.0, 0.35, -1.6), Vector3(4.0, 1.6, 0.8), hull)
	# Zone 2: Moored center skiff (8.0 m wide) splits the convoy crossing into safe <= 5.0 m hops.
	_moving_barge = S1LevelKit.add_solid_box(world_root, "MovingBargeB", Vector3(57.5, -0.45, 0.0), Vector3(11.0, 1.0, 4.2), wood)
	S1LevelKit.add_solid_box(world_root, "MooredCenterSkiff", Vector3(71.5, -0.45, 0.0), Vector3(8.0, 1.0, 4.2), wood)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL12", 77.5, 13.0, hull, -0.5, 2.2)
	S1LevelKit.add_solid_box(world_root, "BargeSafeStep", Vector3(78.5, -0.45, 0.0), Vector3(5.0, 1.0, 3.8), wood)
	# Zone 3: Dry cargo freighter Barge C hosting Mind Room #3 (X = 82..154)
	S1LevelKit.add_solid_box(world_root, "BargeC", Vector3(118.0, -0.5, 0.0), Vector3(72.0, 1.0, 4.8), hull)
	S1LevelKit.add_solid_box(world_root, "DryGranitePlinth", Vector3(114.0, 0.15, -1.2), Vector3(5.0, 0.3, 2.6), granite)
	S1LevelKit.add_catwalk(world_root, "ShipCatwalkL12", 132.0, 2.4, 9.0, hull, -1.6)
	_gate_exit = S1LevelKit.add_solid_box(world_root, "ConvoyGate", Vector3(148.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.4), hull)
	_gate_ind = S1LevelKit.add_gate_indicator(_gate_exit, 2, "WINCH LOCKS")
	S1LevelKit.add_loot_chest(interactables_root, "BargeChestL12", 104.0, 0.0, 150, 8, 25)
	S1LevelKit.add_prop_sprite(world_root, "Lantern_L12_1", S1LevelKit.PROP_LANTERN, 16.0, 4.6, -1.2, 2.0, true)
	S1LevelKit.add_prop_sprite(world_root, "Lantern_L12_2", S1LevelKit.PROP_LANTERN, 114.0, 4.8, -1.2, 2.0, true)
	S1LevelKit.add_prop_sprite(world_root, "Lantern_L12_3", S1LevelKit.PROP_LANTERN, 174.0, 4.6, -1.2, 2.0, true)
	# Zone 4: Stern exit (X = 154..194)
	S1LevelKit.add_solid_box(world_root, "SternDeck", Vector3(174.0, -0.5, 0.0), Vector3(40.0, 1.0, 4.6), wood)
	S1LevelKit.add_exit_area(interactables_root, "SmelterDockExit", 184.0, 0.0, Color(0.28, 0.88, 1.0, 0.55), func(b: Node3D) -> void:
		if b == player:
			complete_level_12()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(16.0, 4.2, 2.2), Color(1.0, 0.72, 0.34, 1.0), 2.5, 20.0],
		[Vector3(36.0, 4.2, 2.2), Color(0.86, 0.75, 0.48, 1.0), 2.5, 20.0],
		[Vector3(56.0, 4.3, 2.1), Color(0.72, 0.78, 0.62, 1.0), 2.5, 20.0],
		[Vector3(76.0, 4.3, 2.1), Color(0.58, 0.81, 0.76, 1.0), 2.5, 20.0],
		[Vector3(95.0, 4.4, 2.0), Color(0.45, 0.84, 0.88, 1.0), 2.6, 20.0],
		[Vector3(114.0, 4.4, 2.0), Color(0.32, 0.86, 1.0, 1.0), 2.6, 20.0],
		[Vector3(136.0, 4.6, 2.2), Color(1.0, 0.62, 0.28, 1.0), 2.4, 20.0],
		[Vector3(159.0, 4.3, 2.1), Color(0.98, 0.69, 0.32, 1.0), 2.4, 20.0],
		[Vector3(182.0, 4.0, 2.0), Color(0.95, 0.76, 0.36, 1.0), 2.4, 20.0],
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


func _build_mind_room_echo() -> void:
	_recall_zone = StoneRecallZone.new()
	_recall_zone.name = "AmbushRecallZone"
	_recall_zone.position = Vector3(114.0, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "m4_l12_boat_ambush",
		"title": "Boat Ambush",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "Two figures argue over the manifest beneath a swinging lantern.",
				"echoes": [{"id": "e0", "sheet": "npc", "cell": Vector2i(0, 0), "world_pos": Vector3(112.0, 1.024, -0.8), "flip_h": false, "tint": Color(0.28, 0.90, 1.0, 1.0)}],
				"clues": [{"id": "c_lantern", "title": "Swinging Lantern", "note": "Lantern light hits only the river side of the railing.", "world_pos": Vector3(112.0, 1.85, -0.4), "is_mind_lie": false, "lie_hint": "Real light. Check the attacker's jacket in EVENT."}],
			},
			{
				"label": "EVENT",
				"summary": "A figure strikes from the shadow wearing a bright Iron Wing mercenary jacket.",
				"echoes": [{"id": "e1", "sheet": "smuggler", "cell": Vector2i(2, 2), "world_pos": Vector3(114.5, 1.024, -0.8), "flip_h": true, "tint": Color(0.28, 0.90, 1.0, 1.0), "is_lie_flicker": true}],
				"clues": [{"id": "c_jacket_lie", "title": "Mercenary Jacket", "note": "My memory painted an Iron Wing jacket over a trusted friend's coat sleeve.", "world_pos": Vector3(114.5, 1.9, -0.4), "is_mind_lie": true, "reveal_note": "MIND LIE #3 EXPOSED: The jacket was fabricated in my own head!"}],
			},
			{
				"label": "AFTER",
				"summary": "A wet wool cuff lies snagged on the brass bollard.",
				"echoes": [{"id": "e2", "sheet": "npc", "cell": Vector2i(2, 0), "world_pos": Vector3(116.5, 1.024, -0.8), "flip_h": false, "tint": Color(0.24, 0.88, 1.0, 1.0)}],
				"clues": [{"id": "c_cuff", "title": "Torn Wool Cuff", "note": "Too fine for dock muscle. Matches an expedition coat.", "world_pos": Vector3(116.5, 1.5, -0.4), "is_mind_lie": false, "lie_hint": "Real fabric. Shatter the false jacket in EVENT."}],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(func(_eid: StringName, cid: StringName, _note: String) -> void:
		unlock_convoy_gate(str(cid))
	)
	interactables_root.add_child(_recall_zone)


func unlock_convoy_gate(lie_id: String = "c_jacket_lie") -> void:
	GameManager.record_mind_lie_broken(lie_id)
	player.add_mind_lie_broken()
	if _gate_exit != null:
		S1LevelKit.update_gate_indicator(_gate_ind, 2, 2)
		GameManager.set_gate_status("WINCH LOCKS: 2/2 (OPEN)")
		S1LevelKit.ping_gate_open(world_root, _gate_exit.global_position, player)
		_gate_exit.visible = false
		_gate_exit.collision_layer = 0
	GameManager.set_level_info(1, 12, "BARGE ON THE NILE", "GATE OPEN — REACH THE SMELTER DOCK")
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "That jacket was painted over in my head... my own memory lied to me.",
		"vo": VO_DIR + "l12_jashu_lie.wav",
	}])


func _on_stone_recall_requested(zone: Node) -> void:
	if _mind_room != null or not (zone is StoneRecallZone):
		return
	_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_mind_room)
	_mind_room.setup(player, zone as StoneRecallZone)
	_mind_room.closed.connect(func() -> void: _mind_room = null)


func _spawn_enemies() -> void:
	# Wave 1 (Barge A) -> Wave 2 (Freighter Deck) -> Wave 3 (Stern Exit) = 8 enemies.
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L12_1", 26.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L12_1", 36.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L12_1", 96.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L12_2", 108.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L12_1", 124.0, 0.0, player, true)
	S1LevelKit.spawn_rifle(enemies_root, "Rifle_L12_1", 132.0, 2.4, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L12_1", 164.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L12_2", 174.0, 0.0, player)


func complete_level_12() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 12, "Barge on the Nile", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
