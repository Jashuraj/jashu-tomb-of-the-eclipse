class_name LevelBrokenSeal
extends Node3D
## Season 1 Level 19: Broken Seal (Inner Shrine Vault, X = 0..200 m).
## Rising mine fumes, collapsing Weight Shift bridge, Khopesh Guardians on both lanes,
## Heart Scarab Shard #4 (4/4), and Dr. Tariq's Cairo museum keycard discovery.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l19_broken_seal.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l6_two_doors.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _fume_active: bool = false
var _fume_y: float = -3.8
var _bridge_triggered: bool = false
var _bridge_timer: float = 0.0
var _keycard_found: bool = false
var _exit_hint_fired: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _fume_plane: MeshInstance3D = null
var _collapsing_bridge: StaticBody3D = null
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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_19_SCENE_PATH
	GameManager.set_level_info(1, 19, "BROKEN SEAL", "CLAIM SHARD #4 & OUTRUN MINE FUMES")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	var prior_shards: int = maxi(3, int(SaveManager.current_data.get("scarab_shards", 3)))
	player.shards = clampi(prior_shards, 0, JashuPlayer.TOTAL_SHARDS)
	player.shards_changed.emit(player.shards, JashuPlayer.TOTAL_SHARDS)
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
		"line": "Armored Khopesh Guardians on both lanes! Hold Weight Shift across the collapsing bridge.",
		"vo": VO_DIR + "l19_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L17_TOMBS, AudioManager.MUSIC_L4_COMBAT, 0.9)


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

	if not _fume_active and player.global_position.x >= 18.0:
		_fume_active = true
		player.set_external_prompt("MINING FUMES RISING — CROSS THE COLLAPSING BRIDGE")
	if _fume_active and _fume_plane != null:
		_fume_y = minf(-1.2, _fume_y + delta * 0.08)
		_fume_plane.position.y = _fume_y
	if not _bridge_triggered and absf(player.global_position.x - 77.0) <= 4.5 and player.global_position.y <= 0.8:
		_bridge_triggered = true
	if _bridge_triggered and _collapsing_bridge != null:
		_bridge_timer += delta
		if _bridge_timer >= 0.85:
			_collapsing_bridge.position.y = maxf(-8.0, _collapsing_bridge.position.y - delta * 5.0)

	if not _exit_hint_fired and player.global_position.x >= 165.0:
		_exit_hint_fired = true
		dialogue.show_sequence([{
			"speaker": "Nour",
			"line": "Jashu, get to the summit Oath Stone now. A red sandstorm is closing over the shrine.",
			"vo": VO_DIR + "l19_nour_exit.wav",
		}])
	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Chain Weight Shift wall-runs across the collapsing bridge.")


func _build_geometry() -> void:
	var vault := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.90, 0.94, 0.88, 1.0), 3.4, 0.85)
	var slab := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.95, 0.88, 0.78, 1.0), 3.6, 0.82)

	# Zone 1: Inner shrine entry
	S1LevelKit.add_solid_box(world_root, "VaultFloorA", Vector3(24.0, -0.5, 0.0), Vector3(60.0, 1.0, 4.8), vault)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), slab)
	S1LevelKit.add_brazier(world_root, "VaultBrazier_1", 16.0, 0.0)

	# Zone 2: Weight Shift collapsing bridge corridor (overlapping slabs + safe rest stones)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL19A", 63.0, 20.0, slab, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "VaultSafeStepA", Vector3(63.0, -0.5, 0.0), Vector3(4.5, 1.0, 4.0), slab)
	_collapsing_bridge = S1LevelKit.add_solid_box(world_root, "CollapsingBridgeMid", Vector3(77.0, -0.5, 0.0), Vector3(10.0, 1.0, 4.4), slab)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL19B", 91.0, 20.0, slab, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "VaultSafeStepB", Vector3(91.0, -0.5, 0.0), Vector3(4.5, 1.0, 4.0), slab)

	# Zone 3: Dual-lane Khopesh Guardian vault + Shard #4 chest + LanePortal access
	S1LevelKit.add_solid_box(world_root, "GuardianVaultFloor", Vector3(131.0, -0.5, 0.0), Vector3(62.0, 1.0, 4.8), vault)
	S1LevelKit.add_catwalk(world_root, "VaultCatwalkL19", 132.0, 2.0, 14.0, slab, -2.0)
	var pf := S1LevelKit.add_lane_portal(interactables_root, "VaultLanePortalFG", Vector3(126.0, 1.5, 0.0))
	var plbl := Label3D.new()
	plbl.name = "PortalPrompt"
	plbl.text = "[V] GUARDIAN LANE"
	plbl.position = Vector3(0.0, 2.1, 0.25)
	plbl.font_size = 34
	plbl.pixel_size = 0.008
	plbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plbl.modulate = Color(0.32, 0.94, 1.0, 1.0)
	pf.add_child(plbl)
	S1LevelKit.add_lane_portal(interactables_root, "VaultLanePortalBG", Vector3(126.0, 3.5, -4.0))
	S1LevelKit.add_brazier(world_root, "VaultBrazier_2", 112.0, 0.0)
	S1LevelKit.add_brazier(world_root, "VaultBrazier_3", 148.0, 0.0)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L19_1", S1LevelKit.PROP_SARCOPHAGUS, 20.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "MineCart_L19_1", S1LevelKit.PROP_MINE_CART, 110.0, 0.0, -1.6, 2.0)
	_shard_chest = S1LevelKit.add_loot_chest(interactables_root, "Shard4Chest", 148.0, 0.0, 180, 12, 30, "", "", true)
	_shard_chest.loot_collected.connect(func(_g: int, _a: int, _h: int, _n: String) -> void:
		record_keycard_clue()
	)

	# Zone 4: Summit shaft exit
	S1LevelKit.add_solid_box(world_root, "SummitShaftFloor", Vector3(181.0, -0.5, 0.0), Vector3(38.0, 1.0, 4.8), vault)
	S1LevelKit.add_exit_area(interactables_root, "SummitExit", 188.0, 0.0, Color(0.95, 0.36, 0.20, 0.58), func(b: Node3D) -> void:
		if b == player:
			complete_level_19()
	)

	# Rising toxic fume haze plane (gl_compatibility unshaded translucent)
	_fume_plane = MeshInstance3D.new()
	_fume_plane.name = "RisingFumeHaze"
	var fm_mesh := BoxMesh.new()
	fm_mesh.size = Vector3(240.0, 1.4, 16.0)
	_fume_plane.mesh = fm_mesh
	var fm_mat := StandardMaterial3D.new()
	fm_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm_mat.albedo_color = Color(0.28, 0.44, 0.20, 0.46)
	fm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fume_plane.material_override = fm_mat
	_fume_plane.position = Vector3(98.0, _fume_y, -1.5)
	_fume_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(_fume_plane)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(16.0, 4.2, 2.2), Color(0.76, 0.90, 0.42, 1.0), 2.4, 20.0],
		[Vector3(37.0, 4.3, 2.2), Color(0.81, 0.84, 0.38, 1.0), 2.5, 20.0],
		[Vector3(58.0, 4.4, 2.3), Color(0.86, 0.78, 0.34, 1.0), 2.6, 20.0],
		[Vector3(79.0, 4.4, 2.3), Color(0.91, 0.73, 0.31, 1.0), 2.6, 22.0],
		[Vector3(100.0, 4.5, 2.4), Color(0.96, 0.68, 0.28, 1.0), 2.7, 22.0],
		[Vector3(122.0, 4.6, 2.4), Color(1.0, 0.62, 0.24, 1.0), 2.8, 22.0],
		[Vector3(135.0, 4.5, 2.3), Color(0.64, 0.77, 0.60, 1.0), 2.7, 20.0],
		[Vector3(148.0, 4.4, 2.2), Color(0.26, 0.92, 0.96, 1.0), 2.6, 20.0],
		[Vector3(167.0, 4.2, 2.1), Color(0.62, 0.68, 0.58, 1.0), 2.6, 20.0],
		[Vector3(186.0, 4.0, 2.0), Color(0.96, 0.42, 0.22, 1.0), 2.5, 20.0],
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
	# Wave 1 (Vault Entry) -> Wave 2 (Dual-Lane Guardian Vault) -> Wave 3 (Summit Shaft) = 10 enemies.
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L19_1", 28.0, 0.0, player)
	S1LevelKit.spawn_mummy(enemies_root, "Crawler_L19_1", 40.0, 0.0, player, &"tomb_crawler")
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L19_1", 114.0, 0.0, player)
	S1LevelKit.spawn_mummy(enemies_root, "Khopesh_L19_FG", 122.0, 0.0, player, &"khopesh_guardian", 0.0)
	S1LevelKit.spawn_mummy(enemies_root, "Khopesh_L19_BG", 132.0, 2.0, player, &"khopesh_guardian", -4.0)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L19_1", 136.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L19_2", 142.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L19_1", 152.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L19_1", 160.0, 0.0, player)
	S1LevelKit.spawn_mummy(enemies_root, "Husk_L19_2", 168.0, 0.0, player, &"linen_husk")


func record_keycard_clue() -> void:
	if _keycard_found:
		return
	_keycard_found = true
	SaveManager.current_data["scarab_shards"] = JashuPlayer.TOTAL_SHARDS
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Heart Scarab Shard number four! Wait... these dead cultists carry Doctor Tariq's Cairo museum keycards.",
		"vo": VO_DIR + "l19_jashu_keycard.wav",
	}])


func complete_level_19() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 19, "Broken Seal", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
