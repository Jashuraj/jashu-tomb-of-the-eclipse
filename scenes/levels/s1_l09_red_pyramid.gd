class_name LevelRedPyramid
extends Node3D
## Season 1 Level 9: Forty-Three Degrees (Red Pyramid Corbel Halls, X = 0..198 m — GDD Section 12).
## Warm iron-red sandstone corbelled vaults, stepped wall-run climbs, Layer 2 snipers,
## scraped-face scribe mural clue, and Heart Scarab Shard #2 (SHARDS: 2/4 + auto-save).

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const TEX_RED_PATH: String = "res://assets/textures/red_pyramid/tex_red_pyramid_stone.png"
const TEX_LIMESTONE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_CRYPT_FLOOR_PATH: String = "res://assets/textures/two_doors/tex_crypt_floor.png"
const BG_RED_PYR_PATH: String = "res://assets/textures/backgrounds/bg_l9_red_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _shard_collected: bool = false
var _mural_inspected: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _shard_node: Area3D = null
var _mural_node: Area3D = null
var _rifle_l9_1: IronWingRifle = null

var _mat_red_wall: StandardMaterial3D = null
var _mat_floor: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_9_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 9, "FORTY-THREE DEGREES", "CLAIM HEART SCARAB SHARD #2 IN THE CORBEL HALLS")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	# Carry Shard #1 forward (or 1 baseline when entering L9 directly from Level Select).
	var prior_shards: int = maxi(1, int(SaveManager.current_data.get("scarab_shards", 1)))
	player.shards = clampi(prior_shards, 0, JashuPlayer.TOTAL_SHARDS)
	player.shards_changed.emit(player.shards, JashuPlayer.TOTAL_SHARDS)
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_zone_lights()
	_build_interactables()
	_spawn_enemies()
	_build_exit()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L9_EXPLORE, AudioManager.MUSIC_L6_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if hud != null and is_instance_valid(hud):
		hud.set_sniper_beacon(Vector2.ZERO, false)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func _on_settings_changed(_s: Dictionary) -> void:
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
	_update_sniper_beacon()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Chain Weight Shift wall-runs across stepped corbel walls.")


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
	_mat_red_wall = _make_material(TEX_RED_PATH, TEX_LIMESTONE_PATH, Color(0.76, 0.42, 0.30, 1.0), 3.4, 0.80)
	_mat_floor = _make_material(TEX_CRYPT_FLOOR_PATH, TEX_LIMESTONE_PATH, Color(0.56, 0.36, 0.28, 1.0), 3.6, 0.86)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"tomb", player, BG_RED_PYR_PATH)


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
	# Zone 1: Corbel Hall entry (X = -6..46)
	_add_solid_box("CorbelFloorZ1", Vector3(20.0, -0.5, 0.0), Vector3(52.0, 1.0, 4.6), _mat_floor)
	_add_solid_box("BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.5, 8.0, 4.4), _mat_red_wall)
	_add_solid_box("SteppedBackZ1", Vector3(20.0, 4.8, -2.5), Vector3(52.0, 10.6, 1.4), _mat_red_wall)

	# Zone 2: Soaring stepped corbel wall-run chasm (X = 46..102)
	_add_solid_box("SteppedBackZ2", Vector3(74.0, 5.2, -1.6), Vector3(60.0, 11.4, 1.8), _mat_red_wall)
	_add_wall_run_zone("WallRunRedA", Vector3(51.5, 2.2, -0.5), Vector3(14.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunRedA2", Vector3(62.5, 2.2, -0.5), Vector3(13.0, 3.6, 2.2))
	_add_solid_box("CorbelSafeStepW", Vector3(56.5, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_floor)
	_add_solid_box("CorbelStepMid", Vector3(72.0, -0.4, 0.0), Vector3(10.0, 1.0, 4.4), _mat_floor)
	_add_wall_run_zone("WallRunRedB", Vector3(82.0, 2.2, -0.5), Vector3(14.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunRedB2", Vector3(95.5, 2.2, -0.5), Vector3(15.0, 3.6, 2.2))
	_add_solid_box("CorbelSafeStepE", Vector3(85.0, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_floor)
	_add_solid_box("CorbelSafeStepE2", Vector3(94.0, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_floor)

	# Zone 3: Ambush & Sniper Gallery (X = 102..160)
	_add_solid_box("AmbushFloorZ3", Vector3(131.0, -0.5, 0.0), Vector3(58.0, 1.0, 4.8), _mat_floor)
	_add_solid_box("CorbelBackZ3", Vector3(131.0, 5.2, -2.6), Vector3(58.0, 11.4, 1.4), _mat_red_wall)
	_add_solid_box("SniperPerchL9", Vector3(132.0, -0.5, -4.0), Vector3(16.0, 1.0, 2.8), _mat_red_wall)

	# Zone 4: Shard #2 Sanctuary & Exit (X = 160..202)
	_add_solid_box("SanctuaryFloor", Vector3(181.0, -0.5, 0.0), Vector3(42.0, 1.0, 4.8), _mat_floor)
	_add_solid_box("SanctuaryBack", Vector3(181.0, 5.0, -2.4), Vector3(42.0, 11.0, 1.4), _mat_red_wall)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L9_1", S1LevelKit.PROP_SARCOPHAGUS, 18.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L9_2", S1LevelKit.PROP_SARCOPHAGUS, 162.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_rolling_boulder(interactables_root, "RedHallBoulder_L9", 42.0, 0.0, 36.0, -1.0, -12.0)
	S1LevelKit.add_pendulum_blade(interactables_root, "GalleryBladeA_L9", 114.0, 3.65, 0.0, 2.45)
	S1LevelKit.add_pendulum_blade(interactables_root, "GalleryBladeB_L9", 122.0, 3.65, 1.2, 2.45)
	S1LevelKit.add_floor_spikes(interactables_root, "SanctuarySpikes_L9", 170.0, 0.0, 2.6, 0.3)


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(12.0, 4.4, 2.2), Color(1.0, 0.56, 0.30, 1.0), 2.8, 20.0],
		[Vector3(32.0, 4.6, 2.2), Color(1.0, 0.58, 0.32, 1.0), 2.8, 20.0],
		[Vector3(52.0, 4.7, 2.2), Color(1.0, 0.60, 0.33, 1.0), 2.8, 22.0],
		[Vector3(72.0, 4.8, 2.2), Color(1.0, 0.62, 0.34, 1.0), 2.8, 22.0],
		[Vector3(92.0, 4.8, 2.2), Color(1.0, 0.60, 0.32, 1.0), 2.8, 22.0],
		[Vector3(112.0, 4.8, 2.2), Color(1.0, 0.59, 0.30, 1.0), 2.8, 22.0],
		[Vector3(132.0, 4.8, 2.2), Color(1.0, 0.58, 0.28, 1.0), 2.8, 22.0],
		[Vector3(153.0, 4.7, 2.2), Color(0.68, 0.74, 0.64, 1.0), 2.9, 20.0],
		[Vector3(174.0, 4.6, 2.2), Color(0.28, 0.90, 1.0, 1.0), 3.0, 20.0],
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


func _build_interactables() -> void:
	# Hooded scribe mural clue (scraped-off face)
	_mural_node = Area3D.new()
	_mural_node.name = "ScribeMuralClue"
	_mural_node.position = Vector3(72.0, 1.4, -0.4)
	_mural_node.collision_layer = 0
	_mural_node.collision_mask = 2
	var mcs := CollisionShape3D.new()
	var mbs := BoxShape3D.new()
	mbs.size = Vector3(3.0, 2.8, 2.4)
	mcs.shape = mbs
	_mural_node.add_child(mcs)
	var slab := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(2.0, 2.4, 0.2)
	slab.mesh = sbm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.84, 0.62, 0.44, 1.0)
	smat.emission_enabled = true
	smat.emission = Color(0.95, 0.55, 0.26, 1.0)
	smat.emission_energy_multiplier = 0.28
	slab.material_override = smat
	_mural_node.add_child(slab)
	_mural_node.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			inspect_mural_clue()
	)
	interactables_root.add_child(_mural_node)

	# Heart Scarab Shard #2 pickup (SHARDS: 2/4 + auto-save)
	_shard_node = Area3D.new()
	_shard_node.name = "HeartScarabShard2"
	_shard_node.position = Vector3(172.0, 1.25, 0.0)
	_shard_node.collision_layer = 0
	_shard_node.collision_mask = 2
	var scs := CollisionShape3D.new()
	var sbs := BoxShape3D.new()
	sbs.size = Vector3(2.6, 2.6, 2.6)
	scs.shape = sbs
	_shard_node.add_child(scs)
	if ResourceLoader.exists("res://assets/sprites/props/prop_shard_2.png"):
		var csp := Sprite3D.new()
		var ctex: Texture2D = load("res://assets/sprites/props/prop_shard_2.png") as Texture2D
		csp.texture = ctex
		csp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		csp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		csp.pixel_size = 0.92 / maxf(float(ctex.get_height()), 1.0)
		_shard_node.add_child(csp)
	_shard_node.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			collect_shard_2()
	)
	interactables_root.add_child(_shard_node)


func inspect_mural_clue() -> void:
	if _mural_inspected:
		return
	_mural_inspected = true
	DialogueManager.show_line(
		"Jashu",
		"A mural of a hooded scribe leading a chained youth up temple steps... and the face is scraped clean off.",
		VO_DIR + "l9_jashu_mural.wav"
	)


func collect_shard_2() -> void:
	if _shard_collected:
		return
	_shard_collected = true
	if _shard_node != null:
		_shard_node.visible = false
		_shard_node.collision_mask = 0
	player.add_shard()
	player.add_gold(250)
	SaveManager.current_data["scarab_shards"] = maxi(int(SaveManager.current_data.get("scarab_shards", 0)), player.shards)
	SaveManager.save_game(SaveManager.current_data)
	AudioManager.play_sfx(&"stone_recall_chime", 0.04, -2.0)
	DialogueManager.show_line(
		"Jashu",
		"Heart Scarab Shard number two! Two down, two left before the eclipse.",
		VO_DIR + "l9_jashu_shard2.wav"
	)
	GameManager.set_level_info(1, 9, "FORTY-THREE DEGREES", "EXIT TO ASWAN ROSE GRANITE QUARRY")


func _spawn_enemies() -> void:
	# Wave 1 (Scarab Entry + Flanker) -> Wave 2 (Gallery Shield/Saboteur/Sniper) -> Wave 3 (Brute Sanctuary) = 8 enemies.
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L9_1", 28.0, 0.0, player)
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L9_1", 36.0, 0.0, player, true)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L9_1", 44.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L9_1", 112.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L9_1", 122.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L9_2", 138.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L9_1", 166.0, 0.0, player)

	_rifle_l9_1 = RIFLE_SCENE.instantiate() as IronWingRifle
	_rifle_l9_1.name = "Rifle_L9_1"
	_rifle_l9_1.position = Vector3(132.0, 0.2, -4.0)
	enemies_root.add_child(_rifle_l9_1)
	_rifle_l9_1.set_player_ref(player)


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "AswanExit"
	exit_area.position = Vector3(190.0, 1.4, 0.0)
	exit_area.collision_layer = 0
	exit_area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4.0, 4.0, 3.0)
	cs.shape = bs
	exit_area.add_child(cs)
	var beacon := MeshInstance3D.new()
	var qm := BoxMesh.new()
	qm.size = Vector3(2.4, 3.6, 0.4)
	beacon.mesh = qm
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color(0.24, 0.90, 1.0, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			complete_level_9()
	)
	interactables_root.add_child(exit_area)


func _update_sniper_beacon() -> void:
	var r_alive: bool = (_rifle_l9_1 != null and is_instance_valid(_rifle_l9_1) and not _rifle_l9_1.is_dead)
	if not r_alive:
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif player.global_position.x >= 102.0 and player.camera != null:
		var tp: Vector3 = _rifle_l9_1.global_position + Vector3(0.0, 1.25, 0.0)
		var vis: bool = not player.camera.is_position_behind(tp)
		hud.set_sniper_beacon(player.camera.unproject_position(tp) if vis else Vector2.ZERO, vis)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _play_opening_dialogue() -> void:
	dialogue.show_sequence([
		{
			"speaker": "Jashu",
			"line": "Iron-red limestone soaring straight into the dark. Stay sharp for snipers in the upper corbel arches.",
			"vo": VO_DIR + "l9_jashu_brief.wav",
		},
	])


func complete_level_9() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"I have a chopper bearing south toward Aswan. Kareem is moving heavy rigs into the rose granite quarry!",
		VO_DIR + "l9_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		9,
		"Forty-Three Degrees",
		_elapsed_sec,
		player.gold,
		player.shards,
		GameManager.current_mind_lies_broken,
		0,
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
