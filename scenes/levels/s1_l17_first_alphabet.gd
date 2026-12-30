class_name LevelFirstAlphabet
extends Node3D
## Season 1 Level 17: The First Alphabet (Sinai Turquoise Mine Tunnels, X = 0..196 m).
## Proto-Sinaitic carvings, Shard #3 breaking the tomb ward and waking Linen Husk mummies,
## plus Mind Room #4 (miner's wall note: two lives for one eclipse).

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l17_first_alphabet.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l6_two_doors.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _ward_broken: bool = false
var _mine_seal_open: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _recall_zone: StoneRecallZone = null
var _mind_room: MindRoomOverlay = null
var _mine_seal_gate: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _shard_chest: LootChest = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_17_SCENE_PATH
	GameManager.set_level_info(1, 17, "THE FIRST ALPHABET", "CLAIM SHARD #3 & EXPOSE MIND LIE #4")
	GameManager.set_gate_status("SEALS: 0/2")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	var prior_shards: int = maxi(2, int(SaveManager.current_data.get("scarab_shards", 2)))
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
	bg.setup(&"tomb", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_lights()
	_build_mind_room_echo()
	_spawn_enemies()
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Proto-Sinaitic carvings etched into the mine wall... for Ba'alat, Lady of Turquoise.",
		"vo": VO_DIR + "l17_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L17_TOMBS, AudioManager.MUSIC_L6_EXPLORE, 1.0)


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
	if not _mine_seal_open and player.global_position.x >= 122.0 and player.global_position.x <= 150.0:
		player.set_external_prompt("MINE SEAL LOCKED — PRESS [Q] ON CYAN STONE (X=132) & SHATTER MIND LIE #4")
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Chain jumps across the mine collapse with Weight Shift.")


func _build_geometry() -> void:
	var mine := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.95, 0.98, 0.96, 1.0), 3.4, 0.84)
	var rock := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.76, 0.86, 0.84, 1.0), 3.8, 0.84)
	var seal_mat := S1LevelKit.make_mat(S1LevelKit.TEX_SAND, Color(0.28, 0.54, 0.52, 1.0), 3.0, 0.72)

	# Zone 1: Turquoise mine entrance & Proto-Sinaitic wall plaque
	S1LevelKit.add_solid_box(world_root, "MineFloorA", Vector3(26.0, -0.5, 0.0), Vector3(64.0, 1.0, 4.8), mine)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), rock)
	var plaque := MeshInstance3D.new()
	plaque.name = "ProtoSinaiticPlaque"
	var pbm := BoxMesh.new()
	pbm.size = Vector3(3.2, 2.0, 0.25)
	plaque.mesh = pbm
	plaque.position = Vector3(18.0, 1.7, -2.0)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color(0.20, 0.82, 0.78, 0.90)
	plaque.material_override = pm
	world_root.add_child(plaque)
	S1LevelKit.add_brazier(world_root, "MineBrazier_1", 12.0, 0.0)
	S1LevelKit.add_brazier(world_root, "MineBrazier_2", 38.0, 0.0)
	S1LevelKit.add_prop_sprite(world_root, "MineCart_L17_1", S1LevelKit.PROP_MINE_CART, 28.0, 0.0, -1.5, 2.0)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L17_1", S1LevelKit.PROP_SARCOPHAGUS, 96.0, 0.0, -1.55, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L17_2", S1LevelKit.PROP_SARCOPHAGUS, 116.0, 0.0, -1.55, 2.2)
	S1LevelKit.add_loot_chest(interactables_root, "MineSupplyChest", 44.0, 0.0, 120, 8, 25)

	# Zone 2: Grounded mine-track trestle island (6.0 m wide) splits the 18.0 m chasm into safe <= 6.0 m jumps.
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL17", 67.0, 20.0, rock, 0.0, 2.3)
	var trestle := S1LevelKit.add_solid_box(world_root, "MineTrackTrestleIsland", Vector3(67.0, -0.5, 0.0), Vector3(6.0, 1.0, 4.2), mine)
	for lx: float in [-2.2, 2.2]:
		var leg := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.42, 7.0, 0.42)
		leg.mesh = lm
		leg.material_override = rock
		leg.position = Vector3(lx, -4.0, -1.2)
		trestle.add_child(leg)

	# Zone 3: Sealed mummy alcoves + Shard #3 chest + Mind Room #4
	S1LevelKit.add_solid_box(world_root, "MineVaultFloor", Vector3(114.0, -0.5, 0.0), Vector3(76.0, 1.0, 4.8), mine)
	S1LevelKit.add_solid_box(world_root, "AlcoveFrame1", Vector3(96.0, 2.0, -2.1), Vector3(2.8, 4.2, 0.8), rock)
	S1LevelKit.add_solid_box(world_root, "AlcoveFrame2", Vector3(116.0, 2.0, -2.1), Vector3(2.8, 4.2, 0.8), rock)
	_shard_chest = S1LevelKit.add_loot_chest(interactables_root, "Shard3Chest", 104.0, 0.0, 150, 10, 20, "", "", true)
	_shard_chest.loot_collected.connect(func(_g: int, _a: int, _h: int, _n: String) -> void:
		trigger_ward_break()
	)
	S1LevelKit.add_brazier(world_root, "MineBrazier_3", 102.0, 0.0)
	S1LevelKit.add_brazier(world_root, "MineBrazier_4", 132.0, 0.0)

	_mine_seal_gate = S1LevelKit.add_solid_box(world_root, "MineSealGate", Vector3(148.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.6), seal_mat)
	_gate_ind = S1LevelKit.add_gate_indicator(_mine_seal_gate, 2, "SEALS")

	# Prince of Persia inspired mine hazards: spikes, crumbling shortcut slab, boulder, timed bonus gate.
	S1LevelKit.add_floor_spikes(interactables_root, "MineSpikes_L17", 18.0, 0.0, 2.6, 0.0)
	S1LevelKit.add_crumbling_slab(interactables_root, "MineCrumbleSlab_L17", 67.0, 1.8, Vector3(3.4, 0.60, 3.4))
	S1LevelKit.add_rolling_boulder(interactables_root, "MineBoulder_L17", 144.0, 0.0, 42.0, -1.0, -22.0)
	var bonus_gate := S1LevelKit.add_solid_box(world_root, "TimedBonusGate_L17", Vector3(167.0, 2.2, 0.0), Vector3(0.9, 4.4, 3.6), seal_mat)
	S1LevelKit.add_timed_plate(interactables_root, "TimedPlate_L17", 159.0, 0.0, bonus_gate, 6.5)

	# Zone 4: Exit shaft to Hathor Cave Shrine
	S1LevelKit.add_solid_box(world_root, "MineExitFloor", Vector3(174.0, -0.5, 0.0), Vector3(44.0, 1.0, 4.8), mine)
	S1LevelKit.add_exit_area(interactables_root, "TurquoiseCaveExit", 184.0, 0.0, Color(0.22, 0.90, 0.80, 0.58), func(b: Node3D) -> void:
		if b == player:
			complete_level_17()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(18.0, 4.2, 2.2), Color(0.26, 0.92, 0.86, 1.0), 2.5, 20.0],
		[Vector3(40.0, 4.2, 2.2), Color(0.26, 0.92, 0.85, 1.0), 2.6, 20.0],
		[Vector3(62.0, 4.3, 2.2), Color(0.27, 0.93, 0.84, 1.0), 2.6, 20.0],
		[Vector3(83.0, 4.4, 2.2), Color(0.27, 0.94, 0.83, 1.0), 2.7, 22.0],
		[Vector3(104.0, 4.4, 2.2), Color(0.28, 0.94, 0.82, 1.0), 2.8, 22.0],
		[Vector3(118.0, 4.3, 2.2), Color(0.64, 0.81, 0.55, 1.0), 2.7, 20.0],
		[Vector3(132.0, 4.2, 2.2), Color(1.0, 0.68, 0.28, 1.0), 2.6, 20.0],
		[Vector3(149.0, 4.1, 2.1), Color(0.75, 0.74, 0.46, 1.0), 2.5, 20.0],
		[Vector3(166.0, 4.1, 2.1), Color(0.50, 0.81, 0.64, 1.0), 2.5, 20.0],
		[Vector3(182.0, 4.0, 2.0), Color(0.24, 0.88, 0.82, 1.0), 2.4, 20.0],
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
	_recall_zone.name = "MinerRecallZone"
	_recall_zone.position = Vector3(132.0, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "m4_l17_miner_note",
		"title": "Miner's Wall Note",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "A turquoise miner chisels Ba'alat glyphs by dim oil lamp.",
				"echoes": [{"id": "e0", "sheet": "npc", "cell": Vector2i(0, 0), "world_pos": Vector3(130.0, 1.024, -0.8), "flip_h": false, "tint": Color(0.26, 0.92, 0.88, 1.0)}],
				"clues": [{"id": "c_chisel", "title": "Copper Chisel", "note": "Ancient tool marks match the shrine entry inscription.", "world_pos": Vector3(130.0, 1.75, -0.4), "is_mind_lie": false, "lie_hint": "Real tool marks. Inspect the false wall tally in EVENT."}],
			},
			{
				"label": "EVENT",
				"summary": "The official ledger claims only one tomb life sealed the eclipse.",
				"echoes": [{"id": "e1", "sheet": "smuggler", "cell": Vector2i(1, 0), "world_pos": Vector3(132.5, 1.024, -0.8), "flip_h": true, "tint": Color(0.26, 0.92, 0.88, 1.0), "is_lie_flicker": true}],
				"clues": [{"id": "c_two_lives_lie", "title": "False Eclipse Tally", "note": "Scratch marks beneath the plaster warn a king paid two lives for one eclipse.", "world_pos": Vector3(132.5, 1.85, -0.4), "is_mind_lie": true, "reveal_note": "MIND LIE #4 EXPOSED: A king paid two lives for one eclipse!"}],
			},
			{
				"label": "AFTER",
				"summary": "Wet mortar seals the east alcove just after the shift ends.",
				"echoes": [{"id": "e2", "sheet": "npc", "cell": Vector2i(2, 0), "world_pos": Vector3(134.5, 1.024, -0.8), "flip_h": false, "tint": Color(0.24, 0.86, 0.88, 1.0)}],
				"clues": [{"id": "c_mortar", "title": "Fresh Alcove Mortar", "note": "The burial ward was resealed in haste.", "world_pos": Vector3(134.5, 1.5, -0.4), "is_mind_lie": false, "lie_hint": "Real mortar. Shatter the false tally in EVENT."}],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(func(_eid: StringName, cid: StringName, _note: String) -> void:
		unlock_mine_seal(str(cid))
	)
	interactables_root.add_child(_recall_zone)


func _spawn_enemies() -> void:
	# Keep sarcophagi dormant until Shard #3 breaks the ward: 6 non-mummy patrols + 2 ward-break Husks.
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L17_1", 26.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L17_1", 36.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L17_1", 74.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L17_2", 122.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L17_2", 150.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L17_1", 172.0, 0.0, player)


func trigger_ward_break() -> void:
	if _ward_broken:
		return
	_ward_broken = true
	SaveManager.current_data["scarab_shards"] = maxi(player.shards, 3)
	# Spawn both Linen Husks immediately with staggered emergence durations (0.72 s vs 1.35 s).
	var m1: MummyEnemy = S1LevelKit.spawn_mummy(enemies_root, "Mummy_L17_1", 96.0, 0.0, player, &"linen_husk")
	var m2: MummyEnemy = S1LevelKit.spawn_mummy(enemies_root, "Mummy_L17_2", 116.0, 0.0, player, &"linen_husk")
	if m1 != null:
		m1.begin_emergence(0.72)
	if m2 != null:
		m2.begin_emergence(1.35)
	AudioManager.play_sfx(&"menu_mummy_rise", 0.06, -4.0)
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L4_COMBAT, AudioManager.MUSIC_L1_COMBAT, 0.8)
	player.set_external_prompt("TOMB WARD BROKEN — SOMETHING IS WAKING UP!")
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Shard number three! The alcove seals just cracked! Something wrapped in linen is moving!",
		"vo": VO_DIR + "l17_jashu_ward_break.wav",
	}])


func unlock_mine_seal(lie_id: String = "c_two_lives_lie") -> void:
	if _mine_seal_open:
		return
	_mine_seal_open = true
	GameManager.record_mind_lie_broken(lie_id)
	player.add_mind_lie_broken()
	if _mine_seal_gate != null:
		S1LevelKit.update_gate_indicator(_gate_ind, 2, 2)
		GameManager.set_gate_status("SEALS: 2/2 (OPEN)")
		S1LevelKit.ping_gate_open(world_root, _mine_seal_gate.global_position, player)
		_mine_seal_gate.visible = false
		_mine_seal_gate.collision_layer = 0
	GameManager.set_level_info(1, 17, "THE FIRST ALPHABET", "SEAL BROKEN — REACH THE HATHOR CAVE SHRINE")
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Miner's wall note: a king paid two lives for one eclipse. Run for the Hathor cave shrine!",
		"vo": VO_DIR + "l17_jashu_miner_lie.wav",
	}])


func _on_stone_recall_requested(zone: Node) -> void:
	if _mind_room != null or not (zone is StoneRecallZone):
		return
	_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_mind_room)
	_mind_room.setup(player, zone as StoneRecallZone)
	_mind_room.closed.connect(func() -> void: _mind_room = null)


func complete_level_17() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 17, "The First Alphabet", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 1, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
