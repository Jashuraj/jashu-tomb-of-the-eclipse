class_name LevelPinkStoneEcho
extends Node3D
## Season 1 Level 11: Pink Stone Echo (Aswan Deep Trench, X = 0..192 m).
## Wet-sand slide ramps, ricochet granite banks, and Kareem falling-rock save reveal.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l11_pink_stone_echo.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _kareem_beat_played: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _falling_block: MeshInstance3D = null
var _ricochet_target: IronWingShield = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_11_SCENE_PATH
	GameManager.set_level_info(1, 11, "PINK STONE ECHO", "DESCEND ASWAN TRENCH & REACH THE NILE DOCK")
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
		"line": "Wet granite ramps straight down into the trench. Angled walls should bounce a round around cover.",
		"vo": VO_DIR + "l11_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L10_BOSS, AudioManager.MUSIC_L5_EXPLORE, 1.0)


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

	if not _kareem_beat_played and player.global_position.x >= 132.0:
		trigger_kareem_rock_save()
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Wall-run the rose-granite walls to cross trench gaps.")


func _build_geometry() -> void:
	var granite := S1LevelKit.make_mat(S1LevelKit.TEX_ASWAN_GRANITE, Color(0.95, 0.84, 0.78, 1.0), 3.6, 0.74)
	var wet_sand := S1LevelKit.make_mat(S1LevelKit.TEX_SAND, Color(0.58, 0.40, 0.36, 1.0), 3.8, 0.48)
	var iron := S1LevelKit.make_mat(S1LevelKit.TEX_CONTAINER, Color(0.28, 0.24, 0.26, 1.0), 3.0, 0.55, 0.45)

	# Zone 1: Upper granite approach + slide ramp drop (X = -6..56)
	S1LevelKit.add_solid_box(world_root, "ApproachFloor", Vector3(14.0, -0.5, 0.0), Vector3(40.0, 1.0, 4.6), granite)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.6), granite)
	S1LevelKit.add_solid_box(world_root, "TrenchRamp", Vector3(44.0, -1.6, 0.0), Vector3(24.0, 1.0, 4.6), wet_sand)
	# Zone 2: Ricochet granite corridor + forgiving wall-run gap & rest stone (X = 56..118)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL11A", 64.5, 19.0, granite, -1.6, 1.4)
	S1LevelKit.add_solid_box(world_root, "TrenchSafeStep", Vector3(64.5, -1.6, 0.0), Vector3(4.8, 1.0, 4.2), granite)
	S1LevelKit.add_solid_box(world_root, "RicochetFloor", Vector3(95.0, -1.6, 0.0), Vector3(44.0, 1.0, 4.6), wet_sand)
	S1LevelKit.add_solid_box(world_root, "AngledGraniteBank", Vector3(92.0, 1.45, -1.8), Vector3(5.2, 5.1, 0.8), granite)
	S1LevelKit.add_catwalk(world_root, "SniperCatwalkL11", 104.0, 1.4, 8.5, iron, -2.5)
	S1LevelKit.add_loot_chest(interactables_root, "QuarryStashL11", 80.0, -1.1, 140, 10, 25, "MINER LOG", "Granite echoes double down here. Check the ledges before rushing.")
	# Zone 3: Kareem falling-rock reveal terrace + Zone 4 Nile dock exit (X = 118..194)
	S1LevelKit.add_solid_box(world_root, "RevealFloor", Vector3(156.0, -1.6, 0.0), Vector3(76.0, 1.0, 4.8), granite)
	S1LevelKit.add_solid_box(world_root, "LowParapet", Vector3(156.0, -0.4, -2.3), Vector3(76.0, 1.4, 1.0), granite)
	_falling_block = MeshInstance3D.new()
	_falling_block.name = "FallingGraniteBlock"
	var bm := BoxMesh.new()
	bm.size = Vector3(2.4, 2.2, 2.0)
	_falling_block.mesh = bm
	_falling_block.material_override = granite
	_falling_block.position = Vector3(142.0, 6.2, 0.0)
	world_root.add_child(_falling_block)
	S1LevelKit.add_brazier(world_root, "Brazier_1", 18.0, 0.0)
	S1LevelKit.add_brazier(world_root, "Brazier_2", 90.0, -1.1)
	S1LevelKit.add_brazier(world_root, "Brazier_3", 148.0, -1.1)
	S1LevelKit.add_prop_sprite(world_root, "PropObelisk_L11", S1LevelKit.PROP_OBELISK, 24.0, 0.0, -1.8, 4.0)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L11_1", S1LevelKit.PROP_BOULDER, 82.0, -1.1, -1.8, 1.9)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L11_2", S1LevelKit.PROP_BOULDER, 156.0, -1.1, -1.9, 2.0)
	S1LevelKit.add_exit_area(interactables_root, "NileDockExit", 184.0, -1.1, Color(0.95, 0.68, 0.30, 0.55), func(b: Node3D) -> void:
		if b == player:
			complete_level_11()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(12.0, 4.2, 2.2), Color(1.0, 0.72, 0.44, 1.0), 2.5, 20.0],
		[Vector3(32.0, 4.1, 2.2), Color(0.98, 0.70, 0.42, 1.0), 2.5, 20.0],
		[Vector3(52.0, 4.0, 2.2), Color(0.97, 0.68, 0.40, 1.0), 2.5, 20.0],
		[Vector3(72.0, 3.9, 2.2), Color(0.96, 0.66, 0.39, 1.0), 2.5, 20.0],
		[Vector3(92.0, 3.8, 2.2), Color(0.95, 0.64, 0.38, 1.0), 2.6, 20.0],
		[Vector3(110.0, 3.9, 2.2), Color(0.97, 0.62, 0.36, 1.0), 2.6, 20.0],
		[Vector3(128.0, 4.0, 2.2), Color(0.98, 0.60, 0.34, 1.0), 2.7, 22.0],
		[Vector3(146.0, 4.0, 2.2), Color(1.0, 0.58, 0.32, 1.0), 2.8, 22.0],
		[Vector3(164.0, 3.6, 2.1), Color(0.65, 0.72, 0.65, 1.0), 2.6, 20.0],
		[Vector3(182.0, 3.2, 2.0), Color(0.30, 0.85, 0.98, 1.0), 2.5, 20.0],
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
	# Wave 1 (Approach) -> Wave 2 (Ricochet Hall) -> Wave 3 (Exit Terrace) = 7 enemies.
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L11_3", 28.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L11_1", 40.0, -1.1, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L11_1", 84.0, -1.1, player)
	_ricochet_target = S1LevelKit.spawn_shield(enemies_root, "Shield_L11_1", 98.0, -1.1, player)
	S1LevelKit.spawn_rifle(enemies_root, "Rifle_L11_1", 104.0, 1.4, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L11_1", 162.0, -1.1, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L11_2", 172.0, -1.1, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L11_1", 178.0, -1.1, player)


func trigger_kareem_rock_save() -> void:
	if _kareem_beat_played:
		return
	_kareem_beat_played = true
	AudioManager.play_sfx(&"gun_parry_boom", 0.05, -2.0)
	player.add_trauma(0.35)
	if _falling_block != null:
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_falling_block, "position", Vector3(148.0, 0.2, -1.4), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	dialogue.show_sequence([
		{
			"speaker": "Kareem",
			"line": "Stop reading Tariq's fairy tales! That block would have flattened you. Stay out of Dahshur!",
			"vo": VO_DIR + "l11_kareem_save.wav",
		},
		{
			"speaker": "Nour",
			"line": "Wait... why did Kareem shoot the falling stone instead of you? Get to the Nile convoy dock!",
			"vo": VO_DIR + "l11_nour_exit.wav",
		},
	])


func complete_level_11() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 11, "Pink Stone Echo", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
