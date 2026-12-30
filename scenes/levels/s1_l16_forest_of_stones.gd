class_name LevelForestOfStones
extends Node3D
## Season 1 Level 16: Forest of Stones (Serabit el-Khadim Stelae Field, X = 0..192 m).
## Sniper hunt woven through carved stelae; Old Khaled bitter tea + golden banquet cup flash.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l16_forest_of_stones.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _tea_vision_fired: bool = false
var _zone_lights: Array[OmniLight3D] = []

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_16_SCENE_PATH
	GameManager.set_level_info(1, 16, "FOREST OF STONES", "CLEAR STELAE SNIPERS & REACH THE MINE")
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
	bg.setup(&"desert", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_lights()
	_spawn_enemies()
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Stelae packed shoulder to shoulder. Background spotters are watching through the narrow gaps.",
		"vo": VO_DIR + "l16_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L15_CLIFF, AudioManager.MUSIC_L5_EXPLORE, 1.0)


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
	if not _tea_vision_fired and player.global_position.x >= 142.0:
		trigger_tea_cup_vision()
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Use the carved stelae for cover against background sniper lasers.")


func trigger_tea_cup_vision() -> void:
	if _tea_vision_fired:
		return
	_tea_vision_fired = true
	player.adjust_lucidity(-8)
	dialogue.show_sequence([
		{
			"speaker": "Old Khaled",
			"line": "Bitter Sinai herb tea warms the chest before the mines, boy. Drink slowly.",
			"vo": VO_DIR + "l16_khaled_tea.wav",
		},
		{
			"speaker": "Jashu",
			"line": "Whoa... why did that tin mug just flash like a golden banquet cup?",
			"vo": VO_DIR + "l16_jashu_vision.wav",
		},
	])


func _build_geometry() -> void:
	var stone := S1LevelKit.make_mat(S1LevelKit.TEX_SINAI_CLIFF, Color(0.92, 0.82, 0.72, 1.0), 3.6, 0.84)
	var sand := S1LevelKit.make_mat(S1LevelKit.TEX_SAND, Color(0.62, 0.50, 0.38, 1.0), 4.0, 0.90)

	S1LevelKit.add_solid_box(world_root, "StelaeGround", Vector3(94.0, -0.5, 0.0), Vector3(200.0, 1.0, 4.8), sand)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), stone)
	# Real packed carved stelae monoliths weaving cover along back edge.
	for i: int in 9:
		var sx: float = 20.0 + float(i) * 14.0
		var sh: float = 3.4 + float((i * 5) % 3) * 0.65
		var sp_st := S1LevelKit.add_prop_sprite(world_root, "Stele_%d" % i, S1LevelKit.PROP_STELA, sx, 0.0, -1.8, sh)
		if sp_st == null:
			S1LevelKit.add_solid_box(world_root, "Stele_%d" % i, Vector3(sx, sh * 0.5, -1.8), Vector3(1.3, sh, 0.7), stone)
	S1LevelKit.add_prop_sprite(world_root, "Boulder_L16_1", S1LevelKit.PROP_BOULDER, 72.0, 0.0, -1.9, 1.8)
	S1LevelKit.add_catwalk(world_root, "SpotterLedgeA", 56.0, 2.2, 8.0, stone, -1.4)
	S1LevelKit.add_catwalk(world_root, "SpotterLedgeB", 108.0, 2.4, 8.0, stone, -1.4)
	S1LevelKit.add_loot_chest(interactables_root, "StelaeCacheL16", 84.0, 0.0, 160, 14, 30)
	S1LevelKit.add_brazier(world_root, "CampBrazier_1", 144.0, 0.0)
	S1LevelKit.add_exit_area(interactables_root, "TurquoiseMineExit", 184.0, 0.0, Color(0.24, 0.90, 0.84, 0.55), func(b: Node3D) -> void:
		if b == player:
			complete_level_16()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(18.0, 4.0, 2.2), Color(0.98, 0.76, 0.44, 1.0), 2.4, 20.0],
		[Vector3(38.0, 4.1, 2.2), Color(0.96, 0.74, 0.42, 1.0), 2.4, 20.0],
		[Vector3(58.0, 4.1, 2.2), Color(0.94, 0.72, 0.41, 1.0), 2.4, 20.0],
		[Vector3(78.0, 4.2, 2.2), Color(0.92, 0.70, 0.40, 1.0), 2.4, 20.0],
		[Vector3(100.0, 4.1, 2.2), Color(0.95, 0.67, 0.36, 1.0), 2.5, 20.0],
		[Vector3(122.0, 3.9, 2.2), Color(0.98, 0.64, 0.32, 1.0), 2.5, 20.0],
		[Vector3(144.0, 3.8, 2.2), Color(1.0, 0.62, 0.28, 1.0), 2.6, 20.0],
		[Vector3(163.0, 3.7, 2.1), Color(0.62, 0.76, 0.58, 1.0), 2.5, 20.0],
		[Vector3(182.0, 3.6, 2.0), Color(0.24, 0.90, 0.86, 1.0), 2.5, 20.0],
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
	# Wave 1 (Entry Stelae) -> Wave 2 (Sniper Alley) -> Wave 3 (Camp Approach) = 8 enemies.
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L16_2", 34.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L16_1", 48.0, 0.0, player)
	S1LevelKit.spawn_rifle(enemies_root, "Rifle_L16_1", 56.0, 2.2, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L16_1", 68.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L16_2", 88.0, 0.0, player)
	S1LevelKit.spawn_rifle(enemies_root, "Rifle_L16_2", 108.0, 2.4, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L16_1", 118.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L16_1", 125.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L16_1", 132.0, 0.0, player)


func complete_level_16() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 16, "Forest of Stones", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
