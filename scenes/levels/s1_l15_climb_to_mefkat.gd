class_name LevelClimbToMefkat
extends Node3D
## Season 1 Level 15: Climb to Mefkat (Sinai Cliffs, X = 0..192 m).
## Desert crosswinds + cliff wall-runs + Boss 3: Captain Rashid rooftop duel.

const BOSS_SCENE: PackedScene = preload("res://scenes/enemies/boss_duelist.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l15_climb_to_mefkat.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _boss_defeated: bool = false
var _arena_locked: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _boss: BossDuelist = null
var _door_back: StaticBody3D = null
var _door_front: StaticBody3D = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_15_SCENE_PATH
	GameManager.set_level_info(1, 15, "CLIMB TO MEFKAT", "SCALE CLIFFS & DEFEAT CAPTAIN RASHID")
	hud.bind_player(player)
	hud.hide_boss_bar()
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
	_build_boss()
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Eight hundred fifty meters up Serabit el-Khadim. Crosswinds are tearing right across the slabs.",
		"vo": VO_DIR + "l15_jashu_brief.wav",
	}])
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
	if _boss != null and not _boss.is_engaged and not _boss.is_dead and not _boss.is_surrendered and player.global_position.x >= 96.0:
		_boss.engage()
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Chain jumps with Weight Shift against high desert crosswinds.")


func _build_geometry() -> void:
	var cliff := S1LevelKit.make_mat(S1LevelKit.TEX_SINAI_CLIFF, Color(0.95, 0.84, 0.76, 1.0), 3.6, 0.80)
	var dark_stone := S1LevelKit.make_mat(S1LevelKit.TEX_CRYPT, Color(0.40, 0.32, 0.26, 1.0), 3.4, 0.86)

	S1LevelKit.add_solid_box(world_root, "CliffApproach", Vector3(20.0, -0.5, 0.0), Vector3(52.0, 1.0, 4.6), cliff)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.6), cliff)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL15A", 54.5, 19.0, cliff, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "CliffSafeStep", Vector3(54.5, -0.5, 0.0), Vector3(4.5, 1.0, 4.0), cliff)
	S1LevelKit.add_solid_box(world_root, "MidSlab", Vector3(72.0, -0.5, 0.0), Vector3(18.0, 1.0, 4.4), cliff)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL15B", 86.5, 13.0, cliff, 0.0, 2.3)
	# Boss 3 Rooftop Arena (X = 92..148) with low parapet revealing Sinai vista
	S1LevelKit.add_solid_box(world_root, "RashidArena", Vector3(120.0, -0.5, 0.0), Vector3(56.0, 1.0, 4.8), cliff)
	S1LevelKit.add_solid_box(world_root, "ArenaParapet", Vector3(120.0, 0.65, -2.4), Vector3(56.0, 1.3, 1.2), cliff)
	_door_back = S1LevelKit.add_solid_box(world_root, "ArenaDoorBack", Vector3(93.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.4), dark_stone)
	_door_back.visible = false
	_door_back.collision_layer = 0
	_door_front = S1LevelKit.add_solid_box(world_root, "ArenaDoorFront", Vector3(147.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.4), dark_stone)
	S1LevelKit.add_solid_box(world_root, "StelaeExitSlab", Vector3(171.0, -0.5, 0.0), Vector3(46.0, 1.0, 4.6), cliff)
	S1LevelKit.add_brazier(world_root, "CliffBrazier_1", 18.0, 0.0)
	S1LevelKit.add_brazier(world_root, "CliffBrazier_2", 104.0, 0.0)
	S1LevelKit.add_brazier(world_root, "CliffBrazier_3", 138.0, 0.0)
	S1LevelKit.add_prop_sprite(world_root, "PropObelisk_L15", S1LevelKit.PROP_OBELISK, 14.0, 0.0, -1.9, 3.8)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L15", S1LevelKit.PROP_BOULDER, 108.0, 0.0, -1.9, 2.0)
	S1LevelKit.add_exit_area(interactables_root, "StelaeExit", 184.0, 0.0, Color(0.95, 0.72, 0.34, 0.55), func(b: Node3D) -> void:
		if b == player and _boss_defeated:
			complete_level_15()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(16.0, 4.2, 2.2), Color(1.0, 0.76, 0.44, 1.0), 2.5, 20.0],
		[Vector3(37.0, 4.3, 2.2), Color(1.0, 0.74, 0.42, 1.0), 2.5, 20.0],
		[Vector3(58.0, 4.4, 2.2), Color(1.0, 0.72, 0.40, 1.0), 2.6, 20.0],
		[Vector3(79.0, 4.5, 2.3), Color(1.0, 0.71, 0.39, 1.0), 2.6, 22.0],
		[Vector3(100.0, 4.6, 2.3), Color(1.0, 0.70, 0.38, 1.0), 2.7, 22.0],
		[Vector3(120.0, 4.8, 2.4), Color(1.0, 0.68, 0.36, 1.0), 2.8, 24.0],
		[Vector3(140.0, 4.5, 2.3), Color(0.80, 0.74, 0.56, 1.0), 2.7, 22.0],
		[Vector3(159.0, 4.3, 2.2), Color(0.56, 0.80, 0.76, 1.0), 2.5, 20.0],
		[Vector3(178.0, 4.0, 2.2), Color(0.32, 0.86, 0.96, 1.0), 2.4, 20.0],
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


func _build_boss() -> void:
	_boss = BOSS_SCENE.instantiate() as BossDuelist
	_boss.name = "BossCaptainRashid"
	_boss.boss_title = "CAPTAIN RASHID"
	_boss.max_hp = 260
	_boss.max_posture = 90
	_boss.arena_min_x = 95.0
	_boss.arena_max_x = 144.0
	_boss.position = Vector3(128.0, 0.2, 0.0)
	_boss.boss_tint = Color(0.95, 0.82, 0.62, 1.0)
	enemies_root.add_child(_boss)
	_boss.engaged.connect(_on_boss_engaged)
	_boss.stats_changed.connect(func(hp_r: float, p_r: float, st: bool) -> void:
		if not _boss_defeated:
			hud.show_boss_bar("CAPTAIN RASHID", hp_r, p_r, st)
	)
	_boss.defeated.connect(_on_boss_defeated)
	# Wave 1 (Cliff Approach) + Mid-Slab Guard + Exit Guard + Boss 3 = 6 enemies.
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L15_1", 20.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L15_1", 29.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L15_1", 38.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L15_1", 68.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L15_1", 76.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L15_1", 158.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L15_1", 166.0, 0.0, player)


func _on_boss_engaged() -> void:
	dialogue.dismiss_all()
	if not _arena_locked:
		_arena_locked = true
		_door_back.visible = true
		_door_back.collision_layer = 1
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_BOSS_DUEL_FINALE, AudioManager.MUSIC_L4_COMBAT, 0.8)
	dialogue.show_sequence([{
		"speaker": "Captain Rashid",
		"line": "Stand down, thief! Doctor Tariq warned me you would lie your way to the summit.",
		"vo": VO_DIR + "l15_rashid_intro.wav",
	}])
	hud.show_boss_bar("CAPTAIN RASHID", 1.0, 0.0, false)


func _on_boss_defeated(gold_drop: int) -> void:
	_boss_defeated = true
	hud.hide_boss_bar()
	player.add_gold(gold_drop)
	_door_back.visible = false; _door_back.collision_layer = 0
	_door_front.visible = false; _door_front.collision_layer = 0
	dialogue.show_sequence([
		{
			"speaker": "Captain Rashid",
			"line": "Wait... count how many days remain until the eclipse. Ask Tariq who wrote the decree.",
			"vo": VO_DIR + "l15_rashid_fall.wav",
		},
		{
			"speaker": "Nour",
			"line": "Rashid was Tariq's own student! Push through the stelae field toward the turquoise mines.",
			"vo": VO_DIR + "l15_nour_exit.wav",
		},
	])


func complete_level_15() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 15, "Climb to Mefkat", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
