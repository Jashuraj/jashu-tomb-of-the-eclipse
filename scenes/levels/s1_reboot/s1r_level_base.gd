class_name S1RebootLevelBase
extends Node3D
## Data-driven Season 1 Reboot playable campaign level engine (Levels 03-16).
## Builds all floors, walls, traversals, traps, checkpoints, levers, puzzles, pickups,
## enemies, bosses, story beats, comics, and transitions directly from JSON.
## Preserves D01-D10, Mummy Lock (zero physical mummies before L14), gl_compatibility,
## max 4 dynamic lights via 10 Hz culling, ALPHA_CUT_DISCARD, and PC + Android touch UI.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const COMIC_PLAYER_SCENE: PackedScene = preload("res://ui/comic_player/comic_sequence_player.tscn")
const UPGRADE_BENCH_SCENE: PackedScene = preload("res://ui/upgrade_bench/upgrade_bench.tscn")
const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")

const ENEMY_SCENES: Dictionary = {
	"smuggler_melee": "res://scenes/enemies/smuggler_melee.tscn",
	"knife_flanker": "res://scenes/enemies/knife_flanker.tscn",
	"ironwing_shield": "res://scenes/enemies/ironwing_shield.tscn",
	"ironwing_rifle": "res://scenes/enemies/ironwing_rifle.tscn",
	"breacher_shotgun": "res://scenes/enemies/breacher_shotgun.tscn",
	"cultist_brute": "res://scenes/enemies/cultist_brute.tscn",
	"saboteur_grenadier": "res://scenes/enemies/saboteur_grenadier.tscn",
	"scarab_swarm": "res://scenes/enemies/scarab_swarm.tscn",
	"linen_husk": "res://scenes/enemies/mummy_enemy.tscn",
	"tomb_crawler": "res://scenes/enemies/mummy_enemy.tscn",
	"khopesh_guardian": "res://scenes/enemies/mummy_enemy.tscn",
	"boss_sand_warden": "res://scenes/enemies/boss_sand_warden.tscn",
	"boss_gunship_rig": "res://scenes/enemies/boss_gunship_rig.tscn",
	"boss_rashid": "res://scenes/enemies/boss_duelist.tscn",
	"boss_kareem": "res://scenes/enemies/boss_duelist.tscn",
}
const MUMMY_ARCHETYPES: Array[String] = ["linen_husk", "tomb_crawler", "khopesh_guardian"]
const PROP_LEDGE_ANCIENT: String = "res://assets/sprites/props/prop_ledge_platform_ancient.png"
const PROP_LEDGE_INDUSTRIAL: String = "res://assets/sprites/props/prop_ledge_platform_industrial.png"
const LEVEL_AMBIENCE_PATHS: Dictionary = {}
const LEVEL_FLOOR_SURFACES: Dictionary = {
	3: &"metal",
	4: &"wood",
	5: &"sand",
	6: &"sand",
	7: &"sand",
	8: &"sand",
	9: &"metal",
	10: &"metal",
	11: &"wood",
	12: &"stone",
	13: &"sand",
	14: &"stone",
	15: &"stone",
	16: &"stone",
}

@export var level_data_path: String = ""

@onready var world_root: Node3D = $Geometry
@onready var interactables_root: Node3D = $Interactables
@onready var enemies_root: Node3D = $Enemies
@onready var npcs_root: Node3D = $NPCs
@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var dialogue: DialogueOverlay = $DialogueOverlay
@onready var status_pill: PanelContainer = $LevelUI/StatusPill
@onready var status_label: Label = $LevelUI/StatusPill/StatusLabel
@onready var interact_btn: Button = $LevelUI/InteractBtn
@onready var fade_rect: ColorRect = $LevelUI/FadeRect

var level_data: Dictionary = {}
var level_num: int = 3
var level_title: String = ""
var ending_question: String = ""
var next_level_scene: String = ""
var is_finale: bool = false
var default_spawn: Vector3 = Vector3(3.0, 0.5, 0.0)
var kill_y: float = -7.0
var exit_x: float = 120.0
var require_boss_for_exit: bool = false
var require_shard_for_exit: bool = false
var require_enemies_cleared_for_exit: bool = false

var _mat_floor: StandardMaterial3D = null
var _mat_wall: StandardMaterial3D = null
var _mat_steel: StandardMaterial3D = null
var _mat_iron_frame: StandardMaterial3D = null
var _mat_brass: StandardMaterial3D = null
var _mat_pit_back: StandardMaterial3D = null
var _mat_chalk: StandardMaterial3D = null
var _mat_hazard: StandardMaterial3D = null

var _zone_lights: Array[OmniLight3D] = []
var _light_timer: float = 0.0
var _toast_timer: float = 0.0
var _hazard_time: float = 0.0
var _hazard_cd: float = 0.0
var _combat_music_on: bool = false
var _combat_calm_timer: float = 0.0
var _music_explore: String = AudioManager.MUSIC_L5_EXPLORE
var _music_combat: String = AudioManager.MUSIC_L1_COMBAT

var _gates: Dictionary = {} # gate_id -> StaticBody3D
var _gate_base_y: Dictionary = {} # gate_id -> float closed Y
var _gate_open_offsets: Dictionary = {} # gate_id -> float
var _gate_open_state: Dictionary = {} # gate_id -> bool
var _gate_wave_counts: Dictionary = {} # gate_id -> int remaining enemies
var _gate_required_enemy_ids: Dictionary = {} # gate_id -> Array[String]
var _enemy_by_id: Dictionary = {} # enemy_id -> Node3D
var _tracked_required_enemies: Array[String] = []
var _puzzles: Dictionary = {} # puzzle_id -> PuzzleComponentKit
var _puzzle_nodes: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _turrets: Array[Dictionary] = []
var _pylons: Dictionary = {} # pylon_id -> Dictionary
var _collapsing_wall_panels: Array[Dictionary] = []
var _prop_shadow_tex: Texture2D = null
var _fume_vents: Array[Dictionary] = []
var _story_beats: Array[Dictionary] = []
var _triggered_beats: Dictionary = {}
var _interact_targets: Array[Dictionary] = []
var _active_prompt: Dictionary = {}
var _boss_node: Node3D = null
var _boss_title: String = ""
var _boss_defeated: bool = false
var _shard_collected: bool = false
var _oath_stone_pos: Vector3 = Vector3.ZERO
var _has_oath_stone: bool = false
var _oath_stone_echoed: bool = false
var _oath_knock_count: int = 0
var _oath_betrayal_cfg: Dictionary = {}
var oath_betrayal_beats_recorded: int = 0
var cave_sealed: bool = false
var escape_sequence_active: bool = false
var _mind_rooms: Array[Dictionary] = []
var _mind_room_meta_by_zone: Dictionary = {}
var _active_mind_room: MindRoomOverlay = null
var mind_lies_broken_here: int = 0
var _prison_workers: Array[Dictionary] = []
var _worker_tweens: Dictionary = {}
var _worker_capture_pending: int = 0
var workers_freed: bool = false
var workers_capture_arrived: bool = false
var rashid_captured_by_workers: bool = false
var _allies: Array[Dictionary] = []
var _companions: Array[Dictionary] = []
var _fleeing_npcs: Array[Dictionary] = []
var _oath_reveal_npcs: Array[Dictionary] = []
var ally_attacks_landed: int = 0
var _speaker_npcs: Dictionary = {}
var _active_talking_sprites: Array[AnimatedSprite3D] = []
var props_loaded_count: int = 0
var _props_root: Node3D = null
var _active_puzzle_overlay: GlyphPuzzleOverlay = null
var _collected_key_items: Dictionary = {}
var _puzzle_counterweights: Dictionary = {}

var _backdrop_layer: BackdropLayer = null
var _backdrop_zones: Array[Dictionary] = []
var _active_backdrop_zone_idx: int = -1
var _trap_controller: TrapSequenceController = null
var _comic_layer: CanvasLayer = null
var _active_comic: ComicSequencePlayer = null
var _active_comic_kind: StringName = &""
var _comic_active: bool = false
var _ending_overlay: Control = null
var _upgrade_bench: UpgradeBenchUI = null
var _next_level_btn: Button = null
var _advancing_to_next: bool = false
var _death_shown: bool = false
var level_completed: bool = false
var spawned_enemy_count: int = 0
var spawned_coin_count: int = 0
var spawned_checkpoint_count: int = 0
var spawned_trap_count: int = 0
var spawned_wall_run_count: int = 0
var spawned_ledge_count: int = 0
var spawned_chain_count: int = 0
var spawned_unstable_count: int = 0


func _ready() -> void:
	set_meta(&"skip_legacy_dressing", true)
	Engine.time_scale = 1.0
	get_tree().paused = false
	var is_retry: bool = bool(GameManager.triggered_flags.get("online_is_retry", false))
	GameManager.clear_level_run_state()

	_load_level_data()
	var meta: Dictionary = level_data.get("meta", {})
	level_num = int(meta.get("level_num", 3))
	CheckpointManager.clear_level_checkpoints(level_num, false)
	var ols_start: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_start != null:
		ols_start.call(&"notify_level_started", level_num, is_retry)
	level_title = str(meta.get("title", "LEVEL %02d" % level_num))
	ending_question = str(meta.get("ending_question", ""))
	next_level_scene = str(meta.get("next_level_scene", ""))
	is_finale = bool(meta.get("is_finale", false))
	kill_y = float(meta.get("kill_y", -7.0))
	exit_x = float(meta.get("exit_x", 120.0))
	require_boss_for_exit = bool(meta.get("require_boss_for_exit", false))
	require_shard_for_exit = bool(meta.get("require_shard_for_exit", false))
	require_enemies_cleared_for_exit = bool(meta.get("require_enemies_cleared_for_exit", false))
	_music_explore = str(meta.get("music_explore", AudioManager.MUSIC_L5_EXPLORE))
	_music_combat = str(meta.get("music_combat", AudioManager.MUSIC_L1_COMBAT))

	var sp_arr: Array = meta.get("spawn_point", [3.0, 0.5, 0.0])
	if sp_arr.size() >= 3:
		default_spawn = Vector3(float(sp_arr[0]), float(sp_arr[1]), float(sp_arr[2]))

	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else str(meta.get("scene_path", ""))
	GameManager.set_level_info(1, level_num, level_title, str(meta.get("objective_start", "REACH THE EXIT")))

	hud.bind_player(player)
	hud.set_coins_label_mode(true)
	player.gold = SaveManager.get_coins()
	player.gold_changed.emit(player.gold)
	player.camera_min_x = 5.5
	player.camera_max_x = maxf(5.5, exit_x - 3.5)
	player.died.connect(_on_player_died)
	player.stone_recall_requested.connect(_open_mind_room)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	EgyptianTempleUI.style_gold_cta(interact_btn, 13)
	EgyptianTempleUI.style_banner_pill(status_pill, EgyptianTempleUI.GOLD_BORDER, 18.0, 8.0)
	EclipseAAATheme.style_header(status_label, 14, EgyptianTempleUI.GOLD_BRIGHT)
	interact_btn.focus_mode = Control.FOCUS_NONE
	interact_btn.pressed.connect(trigger_active_interaction)
	CheckpointManager.checkpoint_activated.connect(_on_checkpoint_activated)

	_trap_controller = TrapSequenceController.new()
	_trap_controller.name = "TrapSequenceController"
	add_child(_trap_controller)

	_init_materials(meta)
	_apply_level_lighting(meta)
	_build_backdrop(meta)
	_build_geometry()
	_build_traversals()
	_build_pylons()
	_build_gates_levers_puzzles()
	_build_pressure_plates()
	_build_mind_rooms()
	_build_traps_and_hazards()
	_build_checkpoints()
	_build_pickups_and_shards()
	_build_npcs_and_oath_stone()
	_build_decorative_props()
	_build_enemies()
	_build_exit_marker()
	_build_zone_lights()
	PopDepthDresser.dress(self, world_root, level_data)
	_story_beats = []
	for sb: Variant in level_data.get("story_beats", []):
		if typeof(sb) == TYPE_DICTIONARY:
			_story_beats.append(sb as Dictionary)

	var spawn_info: Dictionary = CheckpointManager.get_latest_spawn(level_num, default_spawn, 1)
	player.global_position = spawn_info["pos"] as Vector3
	player.facing = int(spawn_info.get("facing", 1))
	player.velocity = Vector3.ZERO

	if ResourceLoader.exists(_music_explore):
		AudioManager.play_music(_music_explore, 0.85)
	AudioManager.stop_all_ambience(false)
	player.floor_surface = LEVEL_FLOOR_SURFACES.get(level_num, &"stone") as StringName
	var comics: Dictionary = level_data.get("comics", {})
	var open_json: String = str(comics.get("opening", ""))
	if not open_json.is_empty() and ResourceLoader.exists(open_json):
		_start_comic_sequence(open_json, &"opening", "START LEVEL %02d" % level_num)


func _load_level_data() -> void:
	if level_data_path.is_empty() or not FileAccess.file_exists(level_data_path):
		push_error("S1RebootLevelBase: missing level_data_path '%s'" % level_data_path)
		return
	var f: FileAccess = FileAccess.open(level_data_path, FileAccess.READ)
	if f == null:
		push_error("S1RebootLevelBase: failed to open '%s'" % level_data_path)
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("S1RebootLevelBase: invalid JSON object in '%s'" % level_data_path)
		return
	level_data = parsed as Dictionary


func _exit_tree() -> void:
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if player != null and is_instance_valid(player) and player.stone_recall_requested.is_connected(_open_mind_room):
		player.stone_recall_requested.disconnect(_open_mind_room)
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		_active_mind_room.queue_free()
		_active_mind_room = null
	if _active_puzzle_overlay != null and is_instance_valid(_active_puzzle_overlay):
		_active_puzzle_overlay.close()
		_active_puzzle_overlay = null
	if CheckpointManager.checkpoint_activated.is_connected(_on_checkpoint_activated):
		CheckpointManager.checkpoint_activated.disconnect(_on_checkpoint_activated)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_started):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_started)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)
	_restore_talking_npcs_to_idle()
	AudioManager.stop_vo()
	AudioManager.stop_all_sfx_3d()
	Engine.time_scale = 1.0
	if hud != null and is_instance_valid(hud):
		hud.hide_boss_bar()


func _unhandled_input(event: InputEvent) -> void:
	if level_completed or _comic_active:
		return
	if event.is_action_pressed(&"interact") and not _active_prompt.is_empty():
		var kind: StringName = _active_prompt.get("kind", &"") as StringName
		if kind != &"chain_grab" and kind != &"chain_drop":
			trigger_active_interaction()
			get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
		if _toast_timer <= 0.0:
			status_pill.visible = false
	if level_completed or _death_shown or _comic_active:
		return

	_hazard_time += delta
	_hazard_cd = maxf(0.0, _hazard_cd - delta)
	_update_turrets_and_fumes(delta)
	_update_collapsing_wall_panels(delta)
	_sweep_fallen_enemies()
	_update_allies(delta)
	_update_fleeing_npcs(delta)
	_update_backdrop_zones()
	_update_story_beats()
	_update_boss_bar()
	_update_combat_music(delta)
	_refresh_contextual_prompt()

	_light_timer += delta
	if _light_timer >= 0.1:
		_light_timer = 0.0
		_cull_lights_to_cap(4)

	if player.global_position.y < kill_y:
		_on_pit_fall()
		return

	if player.global_position.x >= exit_x and absf(player.global_position.y - _floor_top_y_under_x(exit_x)) <= 4.2:
		_try_complete_at_exit()


func _init_materials(meta: Dictionary) -> void:
	var vp: Dictionary = meta.get("visual_parity", {})
	var f_tint: Color = Color.from_string(str(vp.get("floor_tint", "#D6D1C7")), Color(0.84, 0.82, 0.78, 1.0))
	var w_tint: Color = Color.from_string(str(vp.get("wall_tint", "#D6D1C7")), Color(0.84, 0.82, 0.78, 1.0))
	_mat_floor = _make_mat(str(meta.get("floor_texture", "")), Color(0.30, 0.28, 0.25, 1.0), 4.0, 0.72, f_tint)
	_mat_wall = _make_mat(str(meta.get("wall_texture", "")), Color(0.24, 0.22, 0.19, 1.0), 4.2, 0.84, w_tint)
	_mat_steel = _make_mat("res://assets/textures/auction_ship/tex_ship_steel_deck.png", Color(0.32, 0.36, 0.42, 1.0), 3.0, 0.48)
	_mat_steel.metallic = 0.28
	_mat_iron_frame = _make_mat("res://assets/textures/auction_ship/tex_ship_steel_deck.png", Color(0.28, 0.31, 0.36, 1.0), 2.4, 0.48, Color(0.72, 0.76, 0.82, 1.0))
	_mat_iron_frame.metallic = 0.36
	_mat_brass = StandardMaterial3D.new()
	_mat_brass.albedo_color = Color(0.76, 0.58, 0.28, 1.0)
	_mat_brass.metallic = 0.52
	_mat_brass.roughness = 0.36
	_mat_pit_back = _make_mat(str(meta.get("wall_texture", "")), Color(0.14, 0.12, 0.10, 1.0), 4.0, 0.94, Color(0.24, 0.20, 0.18, 1.0))
	_mat_chalk = StandardMaterial3D.new()
	_mat_chalk.albedo_color = Color(0.86, 0.74, 0.44, 0.88)
	_mat_chalk.roughness = 0.9
	_mat_hazard = StandardMaterial3D.new()
	_mat_hazard.albedo_color = Color(0.92, 0.30, 0.16, 1.0)
	_mat_hazard.emission_enabled = true
	_mat_hazard.emission = Color(1.0, 0.26, 0.10, 1.0)
	_mat_hazard.emission_energy_multiplier = 0.9


func _make_mat(path: String, fallback: Color, tile_m: float, rough: float, tint: Color = Color(0.84, 0.82, 0.78, 1.0)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = rough
	m.metallic = 0.06
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not path.is_empty() and ResourceLoader.exists(path):
		m.albedo_texture = load(path) as Texture2D
		m.albedo_color = tint
		m.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		m.uv1_scale = Vector3(inv, inv, inv)
	else:
		m.albedo_color = fallback
	return m


func _on_settings_changed(_s: Dictionary) -> void:
	var we: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	SaveManager.apply_graphics_profile(get_viewport(), we)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _apply_level_lighting(meta: Dictionary) -> void:
	var vp: Dictionary = meta.get("visual_parity", {})
	var we: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null and we.environment != null:
		we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		if vp.has("bg_color"):
			we.environment.background_color = Color.from_string(str(vp["bg_color"]), we.environment.background_color)
		if vp.has("ambient_color"):
			we.environment.ambient_light_color = Color.from_string(str(vp["ambient_color"]), we.environment.ambient_light_color)
		if vp.has("ambient_energy"):
			we.environment.ambient_light_energy = float(vp["ambient_energy"])
	var sun: DirectionalLight3D = get_node_or_null("SunLight") as DirectionalLight3D
	if sun != null:
		if vp.has("sun_color"):
			sun.light_color = Color.from_string(str(vp["sun_color"]), sun.light_color)
		if vp.has("sun_energy"):
			sun.light_energy = float(vp["sun_energy"])
	SaveManager.apply_graphics_profile(get_viewport(), we)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)


func _build_backdrop(meta: Dictionary) -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	_backdrop_layer = bg
	_backdrop_zones.clear()
	_active_backdrop_zone_idx = -1
	var mode: StringName = StringName(str(meta.get("biome_mode", "desert")))
	var pano: String = str(meta.get("backdrop_path", ""))
	bg.setup(mode, player, pano)
	var vp: Dictionary = meta.get("visual_parity", {})
	if not vp.is_empty():
		var y_off: float = float(vp.get("backdrop_y_offset", 0.0))
		var sc: float = float(vp.get("backdrop_scale", 1.0))
		var bt: Color = Color.from_string(str(vp.get("backdrop_tint", "#FFFFFF")), Color.WHITE)
		bg.configure_visual_parity(y_off, sc, bt)
	var zones_raw: Variant = meta.get("backdrop_zones", [])
	if typeof(zones_raw) == TYPE_ARRAY:
		for z_raw: Variant in (zones_raw as Array):
			if typeof(z_raw) == TYPE_DICTIONARY:
				_backdrop_zones.append(z_raw as Dictionary)
	if not _backdrop_zones.is_empty():
		_update_backdrop_zones(true)


func _update_backdrop_zones(force: bool = false) -> void:
	if _backdrop_layer == null or _backdrop_zones.is_empty() or player == null:
		return
	var px: float = player.global_position.x
	var match_idx: int = -1
	for i: int in _backdrop_zones.size():
		var z: Dictionary = _backdrop_zones[i]
		var xmin: float = float(z.get("x_min", z.get("x_start", -9999.0)))
		var xmax: float = float(z.get("x_max", z.get("x_end", 99999.0)))
		if px >= xmin and px < xmax:
			match_idx = i
			break
	if match_idx < 0 or (not force and match_idx == _active_backdrop_zone_idx):
		return
	_active_backdrop_zone_idx = match_idx
	var z: Dictionary = _backdrop_zones[match_idx]
	var mode: StringName = StringName(str(z.get("biome_mode", z.get("mode", "tomb"))))
	var pano: String = str(z.get("backdrop_path", z.get("path", "")))
	var y_off: float = float(z.get("backdrop_y_offset", 0.8))
	var sc: float = float(z.get("backdrop_scale", 0.92))
	var bt: Color = Color.from_string(str(z.get("backdrop_tint", "#FFFFFF")), Color.WHITE)
	_backdrop_layer.set_zone_backdrop(mode, pano, y_off, sc, bt)
	var vp: Dictionary = level_data.get("meta", {}).get("visual_parity", {})
	var we: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null and we.environment != null:
		we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		if z.has("bg_color"):
			we.environment.background_color = Color.from_string(str(z["bg_color"]), we.environment.background_color)
		elif vp.has("bg_color"):
			we.environment.background_color = Color.from_string(str(vp["bg_color"]), we.environment.background_color)
		if z.has("ambient_color"):
			we.environment.ambient_light_color = Color.from_string(str(z["ambient_color"]), we.environment.ambient_light_color)
		elif vp.has("ambient_color"):
			we.environment.ambient_light_color = Color.from_string(str(vp["ambient_color"]), we.environment.ambient_light_color)
		if z.has("ambient_energy"):
			we.environment.ambient_light_energy = float(z["ambient_energy"])
		elif vp.has("ambient_energy"):
			we.environment.ambient_light_energy = float(vp["ambient_energy"])
	var sun: DirectionalLight3D = get_node_or_null("SunLight") as DirectionalLight3D
	if sun != null:
		if z.has("sun_color"):
			sun.light_color = Color.from_string(str(z["sun_color"]), sun.light_color)
		elif vp.has("sun_color"):
			sun.light_color = Color.from_string(str(vp["sun_color"]), sun.light_color)
		if z.has("sun_energy"):
			sun.light_energy = float(z["sun_energy"])
		elif vp.has("sun_energy"):
			sun.light_energy = float(vp["sun_energy"])


func _add_box(node_name: String, pos: Vector3, sz: Vector3, mat: StandardMaterial3D, layer: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = layer
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = sz
	cs.shape = s
	body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	world_root.add_child(body)
	return body


func _add_sign(node_name: String, txt: String, pos: Vector3, col: Color = Color(0.96, 0.84, 0.44)) -> Label3D:
	var lbl := Label3D.new()
	lbl.name = node_name
	lbl.text = txt
	lbl.position = pos
	var is_shard: bool = txt.to_upper().begins_with("SHARD")
	lbl.font_size = 34 if is_shard else 28
	lbl.pixel_size = 0.0056 if is_shard else 0.0052
	EclipseAAATheme.style_label_3d(lbl, is_shard, col)
	world_root.add_child(lbl)
	return lbl


func _build_geometry() -> void:
	var max_x: float = exit_x + 8.0
	var l_bnd := _add_box("LeftBound", Vector3(-3.5, 4.0, 0.0), Vector3(0.6, 10.0, 4.0), _mat_steel, 1)
	var r_bnd := _add_box("RightBound", Vector3(max_x, 4.0, 0.0), Vector3(0.6, 10.0, 4.0), _mat_steel, 1)
	for b_node: StaticBody3D in [l_bnd, r_bnd]:
		for ch: Node in b_node.get_children():
			if ch is MeshInstance3D:
				(ch as MeshInstance3D).visible = false

	for f_raw: Variant in level_data.get("floors", []):
		var f: Dictionary = f_raw as Dictionary
		var xs: float = float(f.get("x_start", 0.0))
		var xe: float = float(f.get("x_end", 10.0))
		var top_y: float = float(f.get("top_y", 0.0))
		var thk: float = float(f.get("thickness", 1.2))
		var z0: float = float(f.get("z_min", -2.0))
		var z1: float = float(f.get("z_max", 2.0))
		var style: String = str(f.get("style", "floor"))
		var mat: StandardMaterial3D = _mat_steel if style == "steel" else _mat_floor
		var body := _add_box(
			str(f.get("id", "Floor")),
			Vector3((xs + xe) * 0.5, top_y - thk * 0.5, (z0 + z1) * 0.5),
			Vector3(xe - xs, thk, z1 - z0),
			mat,
			1
		)
		# Ground every floor slab with a deep non-colliding foundation skirt so zero sky slivers show below the deck.
		var skirt_bottom: float = -8.5
		var slab_bottom: float = top_y - thk
		if slab_bottom > skirt_bottom:
			var skirt_h: float = slab_bottom - skirt_bottom
			_add_box(
				"%s_Skirt" % body.name,
				Vector3((xs + xe) * 0.5, slab_bottom - skirt_h * 0.5, (z0 + z1) * 0.5 - 0.12),
				Vector3(xe - xs, skirt_h, maxf(1.2, (z1 - z0) - 0.24)),
				_mat_wall,
				0
			)
		# Keep accent piers flush on the deck face for structural depth.
		if xe - xs >= 8.0:
			var span: float = xe - xs
			var count: int = maxi(2, int(span / 16.0))
			for pi: int in count:
				var px: float = xs + 2.0 + (span - 4.0) * (float(pi) / maxf(1.0, float(count - 1)))
				_add_box("%s_Pier_%d" % [body.name, pi], Vector3(px, top_y - thk - 2.2, -0.35), Vector3(1.1, 4.4, 2.45), _mat_steel if style == "steel" else _mat_wall, 0)

	for w_raw: Variant in level_data.get("walls", []):
		var w: Dictionary = w_raw as Dictionary
		_add_box(
			str(w.get("id", "Wall")),
			Vector3(float(w.get("x", 0.0)), float(w.get("y", 1.2)), float(w.get("z", -1.9))),
			Vector3(float(w.get("w", 4.0)), float(w.get("h", 2.2)), float(w.get("d", 0.45))),
			_mat_wall,
			int(w.get("layer", 0))
		)


func _floor_top_y_under_x(x_val: float, void_fallback_y: float = 0.0) -> float:
	for f_raw: Variant in level_data.get("floors", []):
		var f: Dictionary = f_raw as Dictionary
		if x_val >= float(f.get("x_start", 0.0)) and x_val <= float(f.get("x_end", 0.0)):
			return float(f.get("top_y", 0.0))
	return void_fallback_y


func _add_brace(node_name: String, p1: Vector3, p2: Vector3, thick: float, mat: StandardMaterial3D) -> void:
	var diff: Vector3 = p2 - p1
	var length: float = diff.length()
	if length < 0.05:
		return
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = Vector3(length, thick, thick)
	mi.mesh = bm
	mi.material_override = mat
	mi.position = (p1 + p2) * 0.5
	mi.rotation.z = atan2(diff.y, diff.x)
	world_root.add_child(mi)


func _build_traversals() -> void:
	var is_industrial_biome: bool = level_num in [3, 4, 9, 10, 11, 12]
	var frame_mat: StandardMaterial3D = _mat_iron_frame if is_industrial_biome else _mat_wall
	var accent_mat: StandardMaterial3D = _mat_steel if is_industrial_biome else _mat_brass

	for wr_raw: Variant in level_data.get("wall_runs", []):
		var wr: Dictionary = wr_raw as Dictionary
		var wr_id: String = str(wr.get("id", "WallRun"))
		var xs: float = float(wr.get("x_start", 0.0))
		var xe: float = float(wr.get("x_end", 10.0))
		var base_y: float = float(wr.get("base_y", 0.5))
		var h: float = float(wr.get("height", 3.6))
		var cx: float = (xs + xe) * 0.5
		var w: float = xe - xs
		# Add recessed biome-matched pit backing beneath every wall-run span (zero black void).
		_add_box(wr_id + "_PitBack", Vector3(cx, -5.2, -2.05), Vector3(w + 1.6, 10.5, 0.4), _mat_pit_back, 0)
		var band_min_y: float = base_y + h * 0.25
		var band_max_y: float = base_y + h * 0.72
		var band_h: float = maxf(0.9, band_max_y - band_min_y)
		var is_collapsing_wr: bool = bool(wr.get("collapsing", false))
		if is_collapsing_wr:
			var seg_count: int = maxi(3, int(roundf(w / 2.4)))
			var seg_w: float = w / float(seg_count)
			for si: int in seg_count:
				var sx0: float = xs + float(si) * seg_w
				var scx: float = sx0 + seg_w * 0.5
				var pbody := _add_box("%s_Panel_%d" % [wr_id, si], Vector3(scx, base_y + h * 0.5, -0.95), Vector3(seg_w - 0.08, h, 0.42), _mat_wall, 32)
				pbody.set_meta(&"run_band_min_y", band_min_y)
				pbody.set_meta(&"run_band_max_y", band_max_y)
				_collapsing_wall_panels.append({
					"node": pbody,
					"base_y": base_y + h * 0.5,
					"x_end": sx0 + seg_w,
					"state": &"intact",
					"timer": 0.0,
					"delay": 0.34,
					"safety_margin": 0.45,
				})
		else:
			var wall := _add_box(wr_id, Vector3(cx, base_y + h * 0.5, -0.95), Vector3(w, h, 0.42), _mat_wall, 32)
			wall.set_meta(&"run_band_min_y", band_min_y)
			wall.set_meta(&"run_band_max_y", band_max_y)
		# Mid-band grip trim so the runnable strip reads visually against the stone wall.
		_add_box(wr_id + "_BandTrimTop", Vector3(cx, band_max_y, -0.71), Vector3(w, 0.08, 0.08), accent_mat, 0)
		_add_box(wr_id + "_BandTrimBot", Vector3(cx, band_min_y, -0.71), Vector3(w, 0.08, 0.08), accent_mat, 0)
		# Grounded retaining piers framing takeoff & landing edges into the pit shaft.
		_add_box(wr_id + "_SupportL", Vector3(xs + 0.15, base_y * 0.5 - 1.2, -0.98), Vector3(0.95, base_y + 2.8, 0.58), frame_mat, 0)
		_add_box(wr_id + "_SupportR", Vector3(xe - 0.15, base_y * 0.5 - 1.2, -0.98), Vector3(0.95, base_y + 2.8, 0.58), frame_mat, 0)
		if base_y > 0.08:
			_add_box(wr_id + "_SupportC", Vector3(cx, base_y * 0.5, -0.95), Vector3(0.36, base_y, 0.34), accent_mat, 0)
		var zone := WallRunZone.new()
		zone.name = wr_id + "_Zone"
		zone.run_band_min_y = band_min_y
		zone.run_band_max_y = band_max_y
		zone.x_min = xs
		zone.x_max = xe
		zone.position = Vector3(cx, (band_min_y + band_max_y) * 0.5, -0.45)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(w, band_h, 1.5)
		cs.shape = sh
		zone.add_child(cs)
		world_root.add_child(zone)
		if bool(wr.get("weight_shift_required", false)) and level_num >= 5:
			_add_sign(zone.name + "_Sign", "WEIGHT SHIFT [Q] — EXTEND GRIP (STAMINA)", Vector3(cx, base_y + h + 0.5, -0.8), Color(0.55, 0.88, 1.0))
		spawned_wall_run_count += 1

	var ledge_map: Dictionary = {}
	for lg_raw: Variant in level_data.get("ledges", []):
		var lg: Dictionary = lg_raw as Dictionary
		var lid: String = str(lg.get("id", "ledge"))
		var lx: float = float(lg.get("x", 0.0))
		var ly: float = float(lg.get("y", 2.6))
		var lw: float = float(lg.get("width_m", 4.5))
		var base_fl: float = _floor_top_y_under_x(lx, -8.5 if is_industrial_biome else 0.0)
		var leg_h: float = maxf(0.6, (ly - 0.34) - base_fl)
		var leg_cy: float = base_fl + leg_h * 0.5
		var leg_lx: float = lx - lw * 0.42
		var leg_rx: float = lx + lw * 0.42
		var plat := _add_box(lid + "_Platform", Vector3(lx, ly - 0.17, -0.35), Vector3(lw, 0.34, 1.3), _mat_steel if is_industrial_biome else _mat_floor, 1)
		if not is_industrial_biome and ResourceLoader.exists(PROP_LEDGE_ANCIENT):
			for pch: Node in plat.get_children():
				if pch is MeshInstance3D:
					(pch as MeshInstance3D).visible = false
			var b_tex: Texture2D = load(PROP_LEDGE_ANCIENT) as Texture2D
			var span_h: float = maxf(1.2, ly - base_fl)
			var l_sp := Sprite3D.new()
			l_sp.name = lid + "_BalconySprite"
			l_sp.texture = b_tex
			l_sp.pixel_size = 0.005
			l_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			l_sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			l_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var bw_px: float = maxf(1.0, float(b_tex.get_width()))
			var bh_px: float = maxf(1.0, float(b_tex.get_height()))
			var crop_y: float = clampf(bh_px * (195.0 / 444.0), 0.0, bh_px - 1.0)
			var crop_h: float = maxf(1.0, bh_px - crop_y)
			l_sp.region_enabled = true
			l_sp.region_rect = Rect2(0.0, crop_y, bw_px, crop_h)
			l_sp.scale = Vector3((lw + 0.32) / (bw_px * 0.005), span_h / (crop_h * 0.005), 1.0)
			l_sp.position = Vector3(lx, base_fl + span_h * 0.5, -0.32)
			world_root.add_child(l_sp)
		elif is_industrial_biome and ResourceLoader.exists(PROP_LEDGE_INDUSTRIAL):
			for pch2: Node in plat.get_children():
				if pch2 is MeshInstance3D:
					(pch2 as MeshInstance3D).visible = false
			var i_tex: Texture2D = load(PROP_LEDGE_INDUSTRIAL) as Texture2D
			var i_span_h: float = maxf(1.2, ly - base_fl)
			var i_sp := Sprite3D.new()
			i_sp.name = lid + "_CatwalkSprite"
			i_sp.texture = i_tex
			i_sp.pixel_size = 0.005
			i_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			i_sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			i_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var iw_px: float = maxf(1.0, float(i_tex.get_width()))
			var ih_px: float = maxf(1.0, float(i_tex.get_height()))
			i_sp.scale = Vector3((lw + 0.30) / (iw_px * 0.005), i_span_h / (ih_px * 0.005), 1.0)
			i_sp.position = Vector3(lx, base_fl + i_span_h * 0.5, -0.32)
			world_root.add_child(i_sp)
		else:
			_add_box(lid + "_Fascia", Vector3(lx, ly - 0.22, 0.29), Vector3(lw + 0.08, 0.12, 0.08), accent_mat, 0)
			_add_box(lid + "_LegL", Vector3(leg_lx, leg_cy, -0.85), Vector3(0.24, leg_h, 0.24), frame_mat, 0)
			_add_box(lid + "_LegR", Vector3(leg_rx, leg_cy, -0.85), Vector3(0.24, leg_h, 0.24), frame_mat, 0)
			_add_box(lid + "_FootL", Vector3(leg_lx, base_fl + 0.05, -0.85), Vector3(0.56, 0.10, 0.56), accent_mat, 0)
			_add_box(lid + "_FootR", Vector3(leg_rx, base_fl + 0.05, -0.85), Vector3(0.56, 0.10, 0.56), accent_mat, 0)
			_add_brace(lid + "_BraceA", Vector3(leg_lx, base_fl + 0.16, -0.85), Vector3(leg_rx, ly - 0.38, -0.85), 0.08, frame_mat)
			_add_brace(lid + "_BraceB", Vector3(leg_rx, base_fl + 0.16, -0.85), Vector3(leg_lx, ly - 0.38, -0.85), 0.08, frame_mat)
		var ledge := ClimbableLedge.new()
		ledge.name = lid
		ledge.ledge_id = lid
		ledge.position = Vector3(lx, ly, 0.0)
		ledge.width_m = lw
		ledge.platform_body = plat
		if lg.has("approach_side"):
			ledge.approach_side = int(lg["approach_side"])
		if lg.has("safe_stand_z"):
			ledge.safe_stand_z = float(lg["safe_stand_z"])
		interactables_root.add_child(ledge)
		ledge_map[lid] = ledge
		spawned_ledge_count += 1

	for lg_link_raw: Variant in level_data.get("ledges", []):
		var lg_l: Dictionary = lg_link_raw as Dictionary
		var src_id: String = str(lg_l.get("id", ""))
		if not ledge_map.has(src_id):
			continue
		var src_lg: ClimbableLedge = ledge_map[src_id] as ClimbableLedge
		var left_id: String = str(lg_l.get("connected_ledge_left", ""))
		var right_id: String = str(lg_l.get("connected_ledge_right", ""))
		if not left_id.is_empty() and ledge_map.has(left_id):
			src_lg.connected_ledge_left = ledge_map[left_id] as ClimbableLedge
		if not right_id.is_empty() and ledge_map.has(right_id):
			src_lg.connected_ledge_right = ledge_map[right_id] as ClimbableLedge

	for ch_raw: Variant in level_data.get("chains", []):
		var ch: Dictionary = ch_raw as Dictionary
		var cid: String = str(ch.get("id", "chain"))
		var cx: float = float(ch.get("x", 0.0))
		var top_y: float = float(ch.get("top_y", 6.0))
		var length_m: float = float(ch.get("length_m", 4.2))
		var ch_fl: float = _floor_top_y_under_x(cx)
		const GANTRY_TEX := "res://assets/sprites/props/prop_chain_gantry_museum.png"
		if ResourceLoader.exists(GANTRY_TEX):
			var span_h: float = maxf(2.2, top_y - ch_fl)
			var px_sz: float = span_h / (960.0 * 0.855)
			var gsp := Sprite3D.new()
			gsp.name = cid + "_GantrySprite"
			gsp.texture = load(GANTRY_TEX) as Texture2D
			gsp.pixel_size = px_sz
			gsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			gsp.flip_h = true
			var ring_off_x: float = -(0.400 * 506.0 * px_sz)
			var ring_off_y: float = (0.355 * 960.0 * px_sz)
			gsp.position = Vector3(cx - ring_off_x, top_y - ring_off_y, -0.35)
			world_root.add_child(gsp)
		else:
			var post_x: float = cx + 0.92
			var post_h: float = maxf(1.6, top_y - ch_fl)
			_add_box(cid + "_Post", Vector3(post_x, ch_fl + post_h * 0.5, -1.22), Vector3(0.24, post_h, 0.24), frame_mat, 0)
			_add_box(cid + "_Foot", Vector3(post_x, ch_fl + 0.05, -1.22), Vector3(0.60, 0.10, 0.60), accent_mat, 0)
			_add_box(cid + "_Collar", Vector3(post_x, ch_fl + 0.55, -1.22), Vector3(0.32, 0.14, 0.32), accent_mat, 0)
			_add_box(cid + "_Boom", Vector3((post_x + cx) * 0.5, top_y + 0.08, -0.58), Vector3(1.55, 0.22, 1.48), frame_mat, 0)
			_add_box(cid + "_BoomCap", Vector3(cx, top_y + 0.08, 0.0), Vector3(0.34, 0.26, 0.34), accent_mat, 0)
			_add_brace(cid + "_Gusset", Vector3(post_x, top_y - 1.05, -1.08), Vector3(cx + 0.16, top_y + 0.02, -0.18), 0.10, accent_mat)
		var chain := ChainTraversal.new()
		chain.name = cid
		chain.position = Vector3(cx, top_y, 0.0)
		var v_str: String = str(ch.get("variant", "vertical"))
		if v_str == "swing":
			chain.variant = ChainTraversal.ChainVariant.HANGING_SWING
		elif v_str == "horizontal":
			chain.variant = ChainTraversal.ChainVariant.HORIZONTAL
		else:
			chain.variant = ChainTraversal.ChainVariant.VERTICAL
		chain.length_m = length_m
		var linked_lid: String = str(ch.get("linked_ledge_id", ""))
		if not linked_lid.is_empty() and ledge_map.has(linked_lid):
			var lg_node: ClimbableLedge = ledge_map[linked_lid] as ClimbableLedge
			chain.connected_ledge = lg_node
			lg_node.connected_chain = chain
		interactables_root.add_child(chain)
		spawned_chain_count += 1

	for uf_raw: Variant in level_data.get("unstable_floors", []):
		var uf: Dictionary = uf_raw as Dictionary
		var uf_x: float = float(uf.get("x", 0.0))
		var uf_w: float = float(uf.get("w", 3.0))
		# Ensure carved recessed backing below every unstable floor slab so collapse reveals shaft depth.
		_add_box(str(uf.get("id", "UnstableSlab")) + "_PitBack", Vector3(uf_x, -5.2, -2.05), Vector3(uf_w + 1.2, 10.5, 0.4), _mat_pit_back, 0)
		var seg := CrumblingSlab.new()
		seg.name = str(uf.get("id", "UnstableSlab"))
		seg.position = Vector3(uf_x, float(uf.get("y", -0.25)), 0.0)
		seg.size_m = Vector3(uf_w, float(uf.get("h", 0.65)), 3.6)
		seg.crumble_delay_sec = float(uf.get("delay_s", 0.72))
		seg.auto_reform = bool(uf.get("auto_reform", false))
		seg.visual_skin = StringName(str(uf.get("skin", "stone")))
		world_root.add_child(seg)
		if _trap_controller != null:
			_trap_controller.register_unstable_segment(seg)
		spawned_unstable_count += 1


func _build_gates_levers_puzzles() -> void:
	for g_raw: Variant in level_data.get("gates", []):
		var g: Dictionary = g_raw as Dictionary
		var gid: String = str(g.get("id", "gate"))
		var w: float = float(g.get("w", 0.5))
		var h: float = float(g.get("h", 3.6))
		var gx: float = float(g.get("x", 0.0))
		var gy: float = float(g.get("y", h * 0.5))
		var floor_y: float = _floor_top_y_under_x(gx)
		var is_tomb: bool = str(g.get("style", "iron")) == "tomb"
		var body := _add_box(gid, Vector3(gx, gy, 0.0), Vector3(w, h, 3.8), _mat_steel, 1)
		var g_tex_path: String = "res://assets/sprites/props/prop_tomb_door_side.png" if is_tomb else "res://assets/sprites/props/prop_iron_gate_side.png"
		if ResourceLoader.exists(g_tex_path):
			var sp := Sprite3D.new()
			sp.texture = load(g_tex_path) as Texture2D
			sp.pixel_size = 0.0066
			sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			sp.position = Vector3(0.0, 0.05 if not is_tomb else -0.01, 0.0)
			sp.rotation_degrees.y = -80.0 if is_tomb else -74.0
			sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			body.add_child(sp)
			for c: Node in body.get_children():
				if c is MeshInstance3D:
					(c as MeshInstance3D).visible = false
		# Grounded threshold track sill anchoring every gate flush to floor; low rear steel anchor keeps decks clean.
		var sill_mat: StandardMaterial3D = _mat_wall if is_tomb else _mat_iron_frame
		_add_box(gid + "_Sill", Vector3(gx, floor_y + 0.025, -0.05), Vector3(0.42, 0.05, 3.6), sill_mat, 0)
		var jamb_h: float = 0.12 if not is_tomb else h + 0.1
		_add_box(gid + "_JambBack", Vector3(gx, floor_y + jamb_h * 0.5, -1.78), Vector3(0.42 if not is_tomb else 0.62, jamb_h, 0.32 if not is_tomb else 0.36), _mat_wall if is_tomb else _mat_iron_frame, 0)
		_gates[gid] = body
		_gate_base_y[gid] = body.position.y
		_gate_open_offsets[gid] = float(g.get("open_offset_y", 4.6))
		_gate_open_state[gid] = false

	for lv_raw: Variant in level_data.get("levers", []):
		var lv: Dictionary = lv_raw as Dictionary
		var lvid: String = str(lv.get("id", "lever"))
		var lever := LeverMechanism.new()
		lever.name = lvid
		lever.level_id = level_num
		lever.lever_id = lvid
		lever.position = Vector3(float(lv.get("x", 0.0)), float(lv.get("y", 0.0)), -0.35)
		var target_gid: String = str(lv.get("unlocks_gate_id", ""))
		var disable_turrets: bool = bool(lv.get("disables_turrets", false))
		var disable_pylon_id: String = str(lv.get("disables_pylon_id", ""))
		var frees_workers: bool = bool(lv.get("frees_workers", false))
		var pylon_already_off: bool = (not disable_pylon_id.is_empty()) and bool((_pylons.get(disable_pylon_id, {}) as Dictionary).get("disabled", false))
		lever.lever_changed.connect(func(_id: String, state_idx: int) -> void:
			if state_idx > 0:
				if not target_gid.is_empty():
					open_gate(target_gid)
				if frees_workers:
					_free_prison_workers()
				if disable_turrets:
					for t: Dictionary in _turrets:
						t["disabled"] = true
						(t["beam"] as MeshInstance3D).visible = false
					_show_toast("TURRETS DISABLED", 2.4)
				if not disable_pylon_id.is_empty():
					disable_pylon(disable_pylon_id)
		)
		interactables_root.add_child(lever)
		_interact_targets.append({
			"id": lvid,
			"kind": &"lever",
			"node": lever,
			"x": lever.position.x,
			"label": str(lv.get("label", "PULL LEVER")),
			"used": pylon_already_off,
		})

	for pz_raw: Variant in level_data.get("puzzles", []):
		var pz: Dictionary = pz_raw as Dictionary
		var pid: String = str(pz.get("id", "puzzle"))
		var kit := PuzzleComponentKit.new()
		kit.name = pid
		kit.level_id = level_num
		kit.puzzle_id = pid
		var seq: Array[String] = []
		for s: Variant in pz.get("sequence", ["crown", "seal"]):
			seq.append(str(s))
		kit.required_sequence = seq
		var target_gid: String = str(pz.get("unlocks_gate_id", ""))
		var reward_c: int = int(pz.get("reward_coins", 30))
		var cw_cfg: Variant = pz.get("counterweight", null)
		if typeof(cw_cfg) == TYPE_DICTIONARY:
			var cd: Dictionary = cw_cfg as Dictionary
			var sx: float = float(cd.get("slab_x", float(pz.get("x", 0.0)) + 1.8))
			var s_start: float = float(cd.get("slab_start_y", 3.2))
			var s_end: float = float(cd.get("slab_end_y", 1.05))
			var bx: float = float(cd.get("bridge_x", sx + 3.4))
			var b_start: float = float(cd.get("bridge_start_y", -1.45))
			var b_end: float = float(cd.get("bridge_end_y", -0.15))
			var bw: float = float(cd.get("bridge_w", 2.8))
			var slab := _add_box(pid + "_CounterweightSlab", Vector3(sx, s_start, -1.05), Vector3(1.15, 1.45, 0.9), _mat_wall, 0)
			_add_box(pid + "_CwCollar", Vector3(0.0, 0.0, 0.0), Vector3(1.26, 0.16, 0.98), _mat_brass, 0).reparent(slab, false)
			var guide_chain := _add_box(pid + "_CounterweightChain", Vector3(sx, s_start + 2.4, -1.05), Vector3(0.12, 4.8, 0.12), _mat_iron_frame, 0)
			guide_chain.name = pid + "_CounterweightChain"
			_add_box(pid + "_CwPulleyCap", Vector3(sx, s_start + 4.8, -1.05), Vector3(0.75, 0.24, 0.56), _mat_brass, 0)
			var bridge := _add_box(pid + "_CounterweightBridge", Vector3(bx, b_start, 0.0), Vector3(bw, 0.36, 2.2), _mat_steel, 1)
			_puzzle_counterweights[pid] = {
				"slab": slab, "s_end": s_end,
				"bridge": bridge, "b_end": b_end,
			}
		var wrong_trauma: float = float(pz.get("wrong_trauma", 0.0))
		if wrong_trauma > 0.0:
			kit.step_rejected.connect(func(_rp: String, _sym: String) -> void:
				if player != null and is_instance_valid(player):
					player.add_trauma(wrong_trauma)
			)
		kit.puzzle_solved.connect(func(_p: String) -> void:
			if not target_gid.is_empty():
				open_gate(target_gid)
			if _puzzle_counterweights.has(pid):
				var cwr: Dictionary = _puzzle_counterweights[pid] as Dictionary
				var snode: Node3D = cwr["slab"] as Node3D
				var bnode: Node3D = cwr["bridge"] as Node3D
				var ctw: Tween = create_tween()
				ctw.set_parallel(true)
				if snode != null:
					ctw.tween_property(snode, "position:y", float(cwr["s_end"]), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				if bnode != null:
					ctw.tween_property(bnode, "position:y", float(cwr["b_end"]), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			if reward_c > 0 and SaveManager.mark_coin_collected("s1r_l%02d_%s_bonus" % [level_num, pid], reward_c, SaveManager.DEFAULT_SLOT_PATH, true):
				player.gold = SaveManager.get_coins()
				player.gold_changed.emit(player.gold)
			for t_entry: Dictionary in _interact_targets:
				if str(t_entry.get("id", "")) == pid:
					t_entry["used"] = true
			_show_toast("PUZZLE SOLVED", 2.5)
		)
		add_child(kit)
		if kit.is_solved and _puzzle_counterweights.has(pid):
			var cwr_done: Dictionary = _puzzle_counterweights[pid] as Dictionary
			(cwr_done["slab"] as Node3D).position.y = float(cwr_done["s_end"])
			(cwr_done["bridge"] as Node3D).position.y = float(cwr_done["b_end"])
		_puzzles[pid] = kit
		var px: float = float(pz.get("x", 0.0))
		var py: float = float(pz.get("y", 0.0))
		var pz_skin: String = str(pz.get("sprite", "pressure"))
		var pz_tex_p: String = "res://assets/sprites/props/prop_pressure_plate.png"
		var is_arch_plinth: bool = false
		var is_industrial_mech: bool = pz_skin in ["relay_plate", "ballast_valve", "obelisk_drum", "pylon_override", "evidence_lock", "prison_latch"]
		var is_ancient_mech: bool = pz_skin in ["sun_medallion", "sanctum_seal", "shrine_socket", "oath_seal"]
		if pz_skin == "mirror":
			pz_tex_p = "res://assets/sprites/props/prop_mirror_plate.png"
		elif is_industrial_mech or is_ancient_mech or pz_skin == "switch":
			# Never use generic prop_cell_switch.png in reboot puzzles; build biome-matched plinth + medallions.
			is_arch_plinth = true
			pz_tex_p = ""
		var ped_y_off: float = 0.12 if pz_skin == "pressure" else 0.72
		var ped_mat: StandardMaterial3D = _mat_iron_frame if is_industrial_mech else _mat_wall
		var ped: Node3D = _add_box(pid + "_Console", Vector3(px, py + ped_y_off, -0.78), Vector3(1.65 if is_arch_plinth else 1.2, 0.24 if pz_skin == "pressure" else 1.44, 0.52 if is_arch_plinth else 0.7), ped_mat, 0)
		if is_arch_plinth:
			var trim_m: StandardMaterial3D = _mat_brass if is_ancient_mech else _mat_steel
			_add_box(pid + "_BasePlinth", Vector3(px, py + 0.08, -0.78), Vector3(1.92, 0.16, 0.74), trim_m, 0)
			_add_box(pid + "_CapTrim", Vector3(px, py + 1.48, -0.78), Vector3(1.80, 0.12, 0.62), trim_m, 0)
		if not pz_tex_p.is_empty() and ResourceLoader.exists(pz_tex_p):
			var psp := Sprite3D.new()
			psp.texture = load(pz_tex_p) as Texture2D
			psp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			psp.pixel_size = 0.0038
			psp.position = Vector3(0.0, 0.04 if pz_skin == "pressure" else 0.08, 0.0)
			ped.add_child(psp)
			for ch: Node in ped.get_children():
				if ch is MeshInstance3D:
					(ch as MeshInstance3D).visible = false
		# Display sculpted carved stone/bronze sequence medallions above the puzzle stand.
		if pz_skin != "pressure" or seq.size() >= 2:
			for di: int in seq.size():
				var d_path: String = "res://assets/sprites/props/puzzle_dials/prop_dial_%s.png" % seq[di]
				if not ResourceLoader.exists(d_path):
					continue
				var dx: float = px + (float(di) - float(seq.size() - 1) * 0.5) * 0.78
				var dsp := Sprite3D.new()
				dsp.name = "%s_Medallion_%s" % [pid, seq[di]]
				dsp.texture = load(d_path) as Texture2D
				dsp.pixel_size = 0.0026
				dsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				dsp.position = Vector3(dx, py + (1.02 if is_arch_plinth else 1.15), -0.49 if is_arch_plinth else -0.78)
				world_root.add_child(dsp)
		_add_sign(pid + "_Hint", str(pz.get("hint_text", "PUZZLE")), Vector3(px, py + 2.05, -0.6), Color(0.95, 0.84, 0.44))
		var choices: Array[String] = []
		var raw_choices: Array = pz.get("choices", [])
		if raw_choices.is_empty():
			for s_i: int in range(seq.size() - 1, -1, -1):
				choices.append(seq[s_i])
		else:
			for ch_s: Variant in raw_choices:
				choices.append(str(ch_s))
		_puzzle_nodes.append({"id": pid, "kit": kit, "x": px, "seq": seq, "node": ped})
		_interact_targets.append({
			"id": pid,
			"kind": &"puzzle",
			"kit": kit,
			"seq": seq,
			"choices": choices,
			"title": str(pz.get("label", "MECHANISM LOCK")),
			"hint": str(pz.get("hint_text", "Select the symbols in order.")),
			"requires_power": str(pz.get("requires_power", "")),
			"requires_key_item": str(pz.get("requires_key_item", "")),
			"x": px,
			"label": str(pz.get("label", "SOLVE MECHANISM")),
			"used": kit.is_solved,
		})


func _build_pressure_plates() -> void:
	# Prince of Persia timed doors: the plate holds its gate open only for a sprint window.
	for pp_raw: Variant in level_data.get("pressure_plates", []):
		var pp: Dictionary = pp_raw as Dictionary
		var gate: StaticBody3D = _gates.get(str(pp.get("unlocks_gate_id", "")), null) as StaticBody3D
		if gate == null:
			push_warning("S1RebootLevelBase: pressure plate without gate '%s'" % str(pp.get("id", "")))
			continue
		var plate := TimedPressurePlate.new()
		plate.name = str(pp.get("id", "PressurePlate"))
		plate.position = Vector3(float(pp.get("x", 0.0)), float(pp.get("y", 0.0)), 0.0)
		plate.open_duration_sec = float(pp.get("duration_s", 4.0))
		plate.linked_gate = gate
		interactables_root.add_child(plate)


func _build_traps_and_hazards() -> void:
	for tr_raw: Variant in level_data.get("traps", []):
		var tr: Dictionary = tr_raw as Dictionary
		var t_type: String = str(tr.get("type", "spikes"))
		var tid: String = str(tr.get("id", "Trap"))
		var tx: float = float(tr.get("x", 0.0))
		var ty: float = float(tr.get("y", 0.0))
		match t_type:
			"spikes":
				var sp := FloorSpikeTrap.new()
				sp.name = tid
				sp.position = Vector3(tx, ty, 0.0)
				sp.width_m = float(tr.get("width_m", 2.6))
				sp.damage = int(tr.get("damage", 20))
				sp.phase_offset_sec = float(tr.get("phase_offset", 0.0))
				sp.retracted_sec = float(tr.get("retracted_sec", sp.retracted_sec))
				sp.warning_sec = float(tr.get("warning_sec", sp.warning_sec))
				sp.extended_sec = float(tr.get("extended_sec", sp.extended_sec))
				interactables_root.add_child(sp)
				_trap_controller.register_trap(sp)
			"pendulum":
				var pb := PendulumBladeTrap.new()
				pb.name = tid
				pb.arm_length_m = 3.05
				pb.position = Vector3(tx, ty + 4.05, 0.0)
				pb.damage = int(tr.get("damage", 24))
				pb.phase_offset = float(tr.get("phase_offset", 0.0))
				pb.swing_period_sec = float(tr.get("swing_period_sec", pb.swing_period_sec))
				interactables_root.add_child(pb)
				_trap_controller.register_trap(pb)
			"boulder":
				var rb := RollingBoulderTrap.new()
				rb.name = tid
				rb.position = Vector3(tx, ty, 0.0)
				rb.run_distance_m = float(tr.get("run_distance_m", 22.0))
				rb.damage = int(tr.get("damage", 26))
				interactables_root.add_child(rb)
				_trap_controller.register_trap(rb)
			"falling_stone":
				var fs := FallingStoneTrap.new()
				fs.name = tid
				fs.position = Vector3(tx, ty, 0.0)
				fs.damage = int(tr.get("damage", 22))
				fs.drop_height_m = float(tr.get("drop_height_m", 6.5))
				fs.warn_sec = float(tr.get("warn_sec", fs.warn_sec))
				interactables_root.add_child(fs)
				_trap_controller.register_trap(fs)
			"turret":
				var t_body := _add_box(tid, Vector3(tx, ty + 0.9, -0.5), Vector3(0.9, 1.8, 0.9), _mat_steel, 0)
				_add_box(tid + "_BasePlate", Vector3(tx, ty + 0.06, -0.5), Vector3(1.15, 0.12, 0.95), _mat_iron_frame, 0)
				if ResourceLoader.exists("res://assets/sprites/props/prop_turret.png"):
					var tsp := Sprite3D.new()
					tsp.texture = load("res://assets/sprites/props/prop_turret.png") as Texture2D
					tsp.pixel_size = 0.0042
					tsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
					t_body.add_child(tsp)
					for tc: Node in t_body.get_children():
						if tc is MeshInstance3D:
							(tc as MeshInstance3D).visible = false
				var beam := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(float(tr.get("range_m", 9.0)), 0.14)
				beam.mesh = qm
				beam.material_override = _mat_hazard
				beam.position = Vector3(tx - float(tr.get("range_m", 9.0)) * 0.5, ty + 1.05, 0.05)
				beam.visible = false
				world_root.add_child(beam)
				_turrets.append({
					"id": tid,
					"x": tx,
					"y": ty,
					"range_m": float(tr.get("range_m", 9.0)),
					"phase": float(tr.get("phase_offset", 0.0)),
					"beam": beam,
					"disabled": false,
					"warn_played": false,
				})
			"fumes":
				# Grounded industrial/mine vent nozzle + painted gas/steam wisps (style="steam" uses white ship steam).
				var fv_style: String = str(tr.get("style", "fumes"))
				var is_steam: bool = fv_style == "steam"
				var nozzle := Sprite3D.new()
				nozzle.name = tid + "_VentPipe"
				nozzle.texture = load("res://assets/sprites/props/prop_steam_vent_pipe.png") as Texture2D
				nozzle.pixel_size = 0.0022
				nozzle.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				nozzle.shaded = true
				nozzle.position = Vector3(tx, ty + 0.40, -0.35)
				world_root.add_child(nozzle)
				var plume := Sprite3D.new()
				plume.name = tid + "_GasPlume"
				var plume_tex_p: String = "res://assets/sprites/vfx/vfx_dust_cloud.png" if is_steam and ResourceLoader.exists("res://assets/sprites/vfx/vfx_dust_cloud.png") else "res://assets/sprites/vfx/vfx_poison_gas.png"
				plume.texture = load(plume_tex_p) as Texture2D
				plume.pixel_size = 0.0056
				plume.shaded = false
				plume.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
				plume.modulate = Color(0.86, 0.90, 0.95, 0.88) if is_steam else Color(0.28, 0.98, 0.44, 0.98)
				plume.position = Vector3(tx, ty + 1.55, 0.05)
				plume.visible = false
				var plume_core := Sprite3D.new()
				plume_core.texture = plume.texture
				plume_core.pixel_size = 0.0046
				plume_core.flip_h = true
				plume_core.shaded = false
				plume_core.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
				plume_core.modulate = Color(0.94, 0.97, 1.0, 0.84) if is_steam else Color(0.46, 1.0, 0.56, 0.95)
				plume_core.position = Vector3(0.12, -0.25, 0.04)
				plume.add_child(plume_core)
				world_root.add_child(plume)
				_fume_vents.append({"id": tid, "style": fv_style, "x": tx, "y": ty, "phase": float(tr.get("phase_offset", 0.0)), "plume": plume, "base_y": ty + 1.55})
		spawned_trap_count += 1


func _build_checkpoints() -> void:
	for cp_raw: Variant in level_data.get("checkpoints", []):
		var cp: Dictionary = cp_raw as Dictionary
		var st := KeeperFlameStatue.new()
		st.name = str(cp.get("id", "Checkpoint"))
		st.level_id = level_num
		st.checkpoint_id = str(cp.get("id", "cp_%d" % level_num))
		st.position = Vector3(float(cp.get("x", 0.0)), float(cp.get("y", 0.0)), -0.55)
		st.hud_label_override = str(cp.get("hud_label", "CHECKPOINT ACTIVATED"))
		match str(cp.get("skin", "ANCIENT_STATUE")):
			"PORT_RELAY": st.skin = KeeperFlameStatue.CheckpointSkin.PORT_RELAY
			"METRO_RELAY": st.skin = KeeperFlameStatue.CheckpointSkin.METRO_RELAY
			"WINCH_STATION": st.skin = KeeperFlameStatue.CheckpointSkin.WINCH_STATION
			"CAMP_BRAZIER": st.skin = KeeperFlameStatue.CheckpointSkin.CAMP_BRAZIER
			"MUSEUM_STATUE": st.skin = KeeperFlameStatue.CheckpointSkin.MUSEUM_STATUE
			_: st.skin = KeeperFlameStatue.CheckpointSkin.ANCIENT_STATUE
		interactables_root.add_child(st)
		spawned_checkpoint_count += 1


func _build_pickups_and_shards() -> void:
	var pickups: Dictionary = level_data.get("pickups", {})
	for ki_raw: Variant in pickups.get("key_items", []):
		var ki: Dictionary = ki_raw as Dictionary
		var kid: String = str(ki.get("id", "key_item"))
		var kx: float = float(ki.get("x", 0.0))
		var ky: float = float(ki.get("y", 0.9))
		var already: bool = bool(CheckpointManager.get_puzzle_state(level_num, "key_" + kid, false))
		_collected_key_items[kid] = already
		var card := Sprite3D.new()
		card.name = kid
		card.texture = load("res://assets/sprites/props/prop_keycard.png") as Texture2D
		card.pixel_size = 0.0026
		card.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		card.shaded = false
		card.modulate = Color(1.06, 1.04, 1.0, 1.0)
		card.position = Vector3(kx, ky, -0.25)
		card.visible = not already
		interactables_root.add_child(card)
		_add_sign(kid + "_Tag", "KEYCARD" if not already else "", Vector3(kx, ky + 0.58, -0.2), Color(1.0, 0.88, 0.42))
		_interact_targets.append({
			"id": kid,
			"kind": &"key_item",
			"node": card,
			"x": kx,
			"base_y": ky,
			"label": str(ki.get("label", "TAKE KEYCARD")),
			"used": already,
		})
	for c_raw: Variant in pickups.get("coins", []):
		var c: Dictionary = c_raw as Dictionary
		var coin := CoinPickup.new()
		coin.name = str(c.get("id", "Coin"))
		coin.pickup_id = str(c.get("id", ""))
		coin.coin_value = int(c.get("value", 10))
		coin.position = Vector3(float(c.get("x", 0.0)), float(c.get("y", 1.0)), 0.0)
		interactables_root.add_child(coin)
		spawned_coin_count += 1

	for ch_raw: Variant in pickups.get("chests", []):
		var ch: Dictionary = ch_raw as Dictionary
		var chest := LootChest.new()
		chest.name = str(ch.get("id", "Chest"))
		chest.pickup_id = str(ch.get("id", ""))
		chest.gold_reward = int(ch.get("coins", 30))
		chest.ammo_reward = int(ch.get("ammo", 12))
		chest.heal_reward = int(ch.get("heal", 35))
		chest.position = Vector3(float(ch.get("x", 0.0)), float(ch.get("y", 0.45)), 0.0)
		var cs := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(1.4, 1.4, 2.0)
		cs.shape = s
		chest.add_child(cs)
		interactables_root.add_child(chest)

	for sh_raw: Variant in pickups.get("shards", []):
		var sh: Dictionary = sh_raw as Dictionary
		var snum: int = int(sh.get("shard_num", 1))
		var sx: float = float(sh.get("x", 0.0))
		var sy: float = float(sh.get("y", 1.1))
		var orb := Sprite3D.new()
		orb.name = "HeartScarabShard_%d" % snum
		var shard_path: String = "res://assets/sprites/props/prop_shard_%d.png" % clampi(snum, 1, 4)
		if not ResourceLoader.exists(shard_path):
			shard_path = "res://assets/sprites/ui/icon_scarab_shard.png"
		var stex: Texture2D = load(shard_path) as Texture2D
		orb.texture = stex
		orb.pixel_size = 1.08 / maxf(float(stex.get_height()) if stex != null else 256.0, 1.0)
		orb.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		orb.shaded = false
		orb.modulate = Color(1.06, 1.12, 1.18, 1.0)
		orb.position = Vector3(sx, sy, 0.0)
		interactables_root.add_child(orb)
		var lbl_col: Color = Color(1.0, 0.80, 0.30) if snum == 1 else Color(0.55, 0.96, 0.90)
		var sh_lbl: Label3D = _add_sign("ShardLabel_%d" % snum, "SHARD %d/4" % snum, Vector3(sx, sy + 0.72, 0.0), lbl_col)
		var rec: Dictionary = {"shard_num": snum, "node": orb, "label": sh_lbl, "x": sx, "base_y": sy, "collected": false}
		_shards.append(rec)
		_interact_targets.append({
			"id": "shard_%d" % snum,
			"kind": &"shard",
			"rec": rec,
			"x": sx,
			"label": str(sh.get("label", "TAKE HEART SCARAB SHARD %d/4" % snum)),
			"used": false,
		})


func _create_npc_sprite(sheet_kind: String) -> AnimatedSprite3D:
	var sheet_p: String = ""
	var meta_p: String = ""
	var cell: int = 256
	var idle_key: String = "idle"
	var talk_key: String = ""
	var atk_key: String = ""
	var walk_sheet_p: String = ""
	var walk_meta_p: String = ""
	var y_off: float = 1.02
	match sheet_kind:
		"hold_worker":
			sheet_p = "res://assets/sprites/npcs/hold_worker_sheet.png"
			meta_p = "res://assets/sprites/npcs/hold_worker_sheet_meta.json"
			walk_sheet_p = "res://assets/sprites/npcs/hold_worker_walk_sheet.png"
			walk_meta_p = "res://assets/sprites/npcs/hold_worker_walk_sheet_meta.json"
			idle_key = "idle"
			talk_key = "warn"
		"nour":
			sheet_p = "res://assets/sprites/npcs/nour_sheet.png"
			meta_p = "res://assets/sprites/npcs/nour_sheet_meta.json"
			walk_sheet_p = "res://assets/sprites/npcs/nour_walk_strip.png"
			walk_meta_p = "res://assets/sprites/npcs/nour_walk_strip_meta.json"
			idle_key = "nour_idle"
			talk_key = "nour_talk"
		"khaled":
			sheet_p = "res://assets/sprites/npcs/tariq_khaled_sheet.png"
			meta_p = "res://assets/sprites/npcs/tariq_khaled_sheet_meta.json"
			idle_key = "khaled_idle"
			talk_key = "khaled_talk"
			var tea_sheet_p: String = "res://assets/sprites/npcs/khaled_tea_strip.png"
			var tea_meta_p: String = "res://assets/sprites/npcs/khaled_tea_strip_meta.json"
			if ResourceLoader.exists(tea_sheet_p) and FileAccess.file_exists(tea_meta_p):
				walk_sheet_p = tea_sheet_p
				walk_meta_p = tea_meta_p
		"tariq":
			sheet_p = "res://assets/sprites/npcs/tariq_khaled_sheet.png"
			meta_p = "res://assets/sprites/npcs/tariq_khaled_sheet_meta.json"
			idle_key = "tariq_idle"
			talk_key = "tariq_talk"
		"kareem_ally":
			sheet_p = "res://assets/sprites/enemies/boss_kareem_sheet.png"
			meta_p = "res://assets/sprites/enemies/boss_kareem_sheet_meta.json"
			walk_sheet_p = "res://assets/sprites/enemies/boss_kareem_walk_strip.png"
			walk_meta_p = "res://assets/sprites/enemies/boss_kareem_walk_strip_meta.json"
			cell = 320
			idle_key = "ally_idle"
			atk_key = "boss_attack"
			y_off = 1.24
		_:
			return null
	if not ResourceLoader.exists(sheet_p) or not FileAccess.file_exists(meta_p):
		return null
	var tex: Texture2D = load(sheet_p) as Texture2D
	var mf: FileAccess = FileAccess.open(meta_p, FileAccess.READ)
	if tex == null or mf == null:
		return null
	var parsed: Variant = JSON.parse_string(mf.get_as_text())
	mf.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	var anims: Dictionary = (parsed as Dictionary).get("animations", {})
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var add_anim := func(dst: StringName, src_key: String, fps: float, loop_flag: bool) -> void:
		if not anims.has(src_key):
			return
		sf.add_animation(dst)
		sf.set_animation_speed(dst, fps)
		sf.set_animation_loop(dst, loop_flag)
		for pair: Variant in anims[src_key].get("frames", []):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(int(pair[0]) * cell, int(pair[1]) * cell, cell, cell)
			sf.add_frame(dst, at)
	add_anim.call(&"idle", idle_key, 5.0, true)
	if not talk_key.is_empty():
		add_anim.call(&"talk", talk_key, 5.5, true)
	if not atk_key.is_empty():
		add_anim.call(&"attack", atk_key, 10.0, false)
	if not walk_sheet_p.is_empty() and ResourceLoader.exists(walk_sheet_p) and FileAccess.file_exists(walk_meta_p):
		var wtex: Texture2D = load(walk_sheet_p) as Texture2D
		var wf: FileAccess = FileAccess.open(walk_meta_p, FileAccess.READ)
		if wtex != null and wf != null:
			var wp_parsed: Variant = JSON.parse_string(wf.get_as_text())
			wf.close()
			if typeof(wp_parsed) == TYPE_DICTIONARY:
				var wd: Dictionary = wp_parsed as Dictionary
				var wcell: int = int(wd.get("cell_size", cell))
				var w_anims: Dictionary = wd.get("animations", {})
				var src_strip_key: String = "walk" if w_anims.has("walk") else ("tea" if w_anims.has("tea") else "")
				var dst_anim: StringName = &"idle" if src_strip_key == "tea" else &"walk"
				var wentry: Dictionary = w_anims.get(src_strip_key, {}) if not src_strip_key.is_empty() else {}
				var wframes: Array = wentry.get("frames", [])
				if not wframes.is_empty():
					if sf.has_animation(dst_anim):
						sf.remove_animation(dst_anim)
					sf.add_animation(dst_anim)
					sf.set_animation_speed(dst_anim, float(wentry.get("fps", 7.5)))
					sf.set_animation_loop(dst_anim, bool(wentry.get("loop", true)))
					for pair: Variant in wframes:
						var wat := AtlasTexture.new()
						wat.atlas = wtex
						wat.region = Rect2(int(pair[0]) * wcell, int(pair[1]) * wcell, wcell, wcell)
						sf.add_frame(dst_anim, wat)
	if not sf.has_animation(&"idle"):
		return null
	var sp := AnimatedSprite3D.new()
	sp.sprite_frames = sf
	sp.pixel_size = 0.008
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.shaded = true
	sp.position = Vector3(0.0, y_off, 0.0)
	sp.play(&"idle")
	return sp


func _build_decorative_props() -> void:
	var prop_list: Variant = level_data.get("props", [])
	if typeof(prop_list) != TYPE_ARRAY or (prop_list as Array).is_empty():
		return
	if _props_root == null:
		_props_root = Node3D.new()
		_props_root.name = "DecorativeProps"
		world_root.add_child(_props_root)
	var seen_ids: Dictionary = {}
	for p_raw: Variant in (prop_list as Array):
		if typeof(p_raw) != TYPE_DICTIONARY:
			continue
		var p: Dictionary = p_raw as Dictionary
		var pid: String = str(p.get("id", "")).strip_edges()
		if pid.is_empty():
			push_warning("S1RebootLevelBase: decorative prop missing id on L%02d" % level_num)
			continue
		if seen_ids.has(pid):
			push_warning("S1RebootLevelBase: duplicate decorative prop id '%s' on L%02d" % [pid, level_num])
			continue
		seen_ids[pid] = true
		var asset_p: String = str(p.get("asset", "")).strip_edges()
		if not asset_p.begins_with("res://") or not ResourceLoader.exists(asset_p):
			push_warning("S1RebootLevelBase: missing prop asset '%s' (id=%s)" % [asset_p, pid])
			continue
		var tex: Texture2D = load(asset_p) as Texture2D
		if tex == null:
			continue
		var sp := Sprite3D.new()
		sp.name = pid
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = bool(p.get("shaded", true))
		var depth_layer: String = str(p.get("depth_layer", "midground"))
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if depth_layer == "midground" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.pixel_size = float(p.get("scale", 0.0055))
		sp.flip_h = bool(p.get("flip_h", false))
		var pos_arr: Array = p.get("position", [0.0, 0.0, -1.6])
		var px: float = float(pos_arr[0]) if pos_arr.size() > 0 else 0.0
		var py: float = float(pos_arr[1]) if pos_arr.size() > 1 else 0.0
		var pz: float = float(pos_arr[2]) if pos_arr.size() > 2 else -1.6
		var low_name: String = asset_p.to_lower()
		var is_wall_or_vista: bool = (
			low_name.contains("metro_train")
			or low_name.contains("wall_relief")
			or low_name.contains("claw_marks")
			or low_name.contains("wrapped_figure")
			or low_name.contains("wall_sconce")
			or low_name.contains("dock_lamp")
			or low_name.contains("hanging_lantern")
		)
		# Keep every floor-standing prop strictly inside the floor deck (z_min=-2.0) so none levitate off the rear edge.
		if not is_wall_or_vista and pz < -1.78:
			pz = -1.72
		sp.position = Vector3(px, py, pz)
		var rot_arr: Array = p.get("rotation_degrees", [0.0, 0.0, 0.0])
		if rot_arr.size() >= 3:
			sp.rotation_degrees = Vector3(float(rot_arr[0]), float(rot_arr[1]), float(rot_arr[2]))
		var tint_hex: String = str(p.get("tint_hex", ""))
		if not tint_hex.is_empty():
			sp.modulate = Color.from_string(tint_hex, Color.WHITE)
		_props_root.add_child(sp)
		if not is_wall_or_vista:
			_add_prop_contact_shadow(pid, px, _floor_top_y_under_x(px), pz, maxf(0.55, float(tex.get_width()) * sp.pixel_size * 0.92))
		props_loaded_count += 1


func _add_prop_contact_shadow(pid: String, px: float, floor_y: float, pz: float, width_m: float) -> void:
	if _prop_shadow_tex == null:
		var sg := Gradient.new()
		sg.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		sg.colors = PackedColorArray([Color(0.0, 0.0, 0.0, 0.52), Color(0.0, 0.0, 0.0, 0.22), Color(0.0, 0.0, 0.0, 0.0)])
		var gt := GradientTexture2D.new()
		gt.gradient = sg
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		gt.width = 64
		gt.height = 64
		_prop_shadow_tex = gt
	var sh := MeshInstance3D.new()
	sh.name = pid + "_ContactShadow"
	var qm := QuadMesh.new()
	qm.size = Vector2(width_m, 0.58)
	sh.mesh = qm
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sm.albedo_texture = _prop_shadow_tex
	sh.material_override = sm
	sh.position = Vector3(px, floor_y + 0.012, pz + 0.05)
	sh.rotation_degrees.x = -90.0
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_props_root.add_child(sh)


func _update_collapsing_wall_panels(delta: float) -> void:
	if _collapsing_wall_panels.is_empty() or player == null:
		return
	var px: float = player.global_position.x
	for rec: Dictionary in _collapsing_wall_panels:
		var st: StringName = rec["state"] as StringName
		var node: StaticBody3D = rec["node"] as StaticBody3D
		if node == null or not is_instance_valid(node):
			continue
		if st == &"intact":
			# Only start telegraph AFTER Jashu's trailing edge clears panel end + safety margin.
			if px > float(rec["x_end"]) + float(rec["safety_margin"]):
				rec["state"] = &"telegraph"
				rec["timer"] = float(rec["delay"])
				AudioManager.play_sfx(&"sfx_trap_slab_crack", 0.06, -6.0)
		elif st == &"telegraph":
			rec["timer"] = float(rec["timer"]) - delta
			node.position.y = float(rec["base_y"]) + sin(float(Time.get_ticks_msec()) * 0.045) * 0.05
			if float(rec["timer"]) <= 0.0:
				rec["state"] = &"falling"
				rec["timer"] = 0.75
				node.collision_layer = 0
		elif st == &"falling":
			rec["timer"] = float(rec["timer"]) - delta
			node.position.y -= 10.5 * delta
			if float(rec["timer"]) <= 0.0:
				rec["state"] = &"collapsed"
				node.visible = false


func _reset_collapsing_wall_panels() -> void:
	for rec: Dictionary in _collapsing_wall_panels:
		var node: StaticBody3D = rec["node"] as StaticBody3D
		if node == null or not is_instance_valid(node):
			continue
		rec["state"] = &"intact"
		rec["timer"] = 0.0
		node.position.y = float(rec["base_y"])
		node.collision_layer = 32
		node.visible = true


func _restore_talking_npcs_to_idle() -> void:
	for sp: AnimatedSprite3D in _active_talking_sprites:
		if is_instance_valid(sp) and sp.sprite_frames != null and sp.sprite_frames.has_animation(&"idle"):
			sp.play(&"idle")
	_active_talking_sprites.clear()


func _on_dialogue_started(speaker: String, _line: String) -> void:
	_restore_talking_npcs_to_idle()
	var key: String = speaker.to_lower().strip_edges()
	if key.begins_with("old "):
		key = key.trim_prefix("old ")
	if key.begins_with("dr. "):
		key = key.trim_prefix("dr. ")
	if key.begins_with("captain "):
		key = key.trim_prefix("captain ")
	for map_key: Variant in _speaker_npcs.keys():
		var mk: String = str(map_key)
		if key == mk or key.contains(mk) or mk.contains(key):
			for sp_raw: Variant in (_speaker_npcs[map_key] as Array):
				var sp: AnimatedSprite3D = sp_raw as AnimatedSprite3D
				if is_instance_valid(sp) and sp.sprite_frames != null and sp.sprite_frames.has_animation(&"talk"):
					sp.play(&"talk")
					_active_talking_sprites.append(sp)


func _on_dialogue_ended() -> void:
	_restore_talking_npcs_to_idle()


func _build_npcs_and_oath_stone() -> void:
	for n_raw: Variant in level_data.get("npcs", []):
		var n: Dictionary = n_raw as Dictionary
		var nx: float = float(n.get("x", 0.0))
		var ny: float = float(n.get("y", 0.0))
		var nname: String = str(n.get("name", "ALLY"))
		var role: String = str(n.get("role", ""))
		var sheet_kind: String = str(n.get("sprite_sheet", ""))
		var root := Node3D.new()
		root.name = "NPC_" + nname + "_" + str(npcs_root.get_child_count() + 1)
		root.position = Vector3(nx, ny, -0.45 if role != "fighting_ally" else 0.0)
		var sp: AnimatedSprite3D = _create_npc_sprite(sheet_kind)
		if sp != null:
			root.add_child(sp)
		else:
			var fig := MeshInstance3D.new()
			var cm := CapsuleMesh.new()
			cm.radius = 0.28
			cm.height = 1.68
			fig.mesh = cm
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.46, 0.38, 0.28, 1.0)
			fig.material_override = mat
			fig.position = Vector3(0.0, 0.84, 0.0)
			root.add_child(fig)
		var tag := Label3D.new()
		tag.text = nname.to_upper()
		tag.position = Vector3(0.0, 2.38, 0.08)
		tag.font_size = 24
		tag.pixel_size = 0.0050
		EclipseAAATheme.style_label_3d(tag, false, Color(0.96, 0.86, 0.50))
		root.add_child(tag)
		npcs_root.add_child(root)
		if sp != null:
			var spk_key: String = nname.to_lower().strip_edges()
			if not _speaker_npcs.has(spk_key):
				_speaker_npcs[spk_key] = []
			(_speaker_npcs[spk_key] as Array).append(sp)
			if sheet_kind == "hold_worker":
				if not _speaker_npcs.has("quarry worker"):
					_speaker_npcs["quarry worker"] = []
				(_speaker_npcs["quarry worker"] as Array).append(sp)
		if bool(n.get("reveal_on_oath_stone", false)):
			root.visible = false
			_oath_reveal_npcs.append({"node": root, "sprite": sp, "name": nname})
		if role == "prison_worker":
			_prison_workers.append({"node": root, "sprite": sp, "home_x": nx, "freed": false})
		elif role == "companion_follower":
			_companions.append({
				"node": root,
				"sprite": sp,
				"name": nname,
				"move_speed": float(n.get("move_speed", 4.9)),
				"facing": 1,
				"offset_behind": float(n.get("offset_behind", 3.3)),
			})
		elif not str(n.get("flee_on_beat", "")).is_empty():
			_fleeing_npcs.append({
				"node": root,
				"sprite": sp,
				"beat": str(n.get("flee_on_beat", "")),
				"target_x": float(n.get("flee_target_x", exit_x)),
				"speed": float(n.get("flee_speed", 6.8)),
				"active": false,
				"done": false,
			})
		elif role == "fighting_ally":
			_allies.append({
				"node": root,
				"sprite": sp,
				"name": nname,
				"cooldown": 0.6,
				"melee_cooldown": float(n.get("melee_cooldown", 4.5)),
				"ranged_assist": bool(n.get("ranged_assist", false)),
				"shoot_cooldown": float(n.get("shoot_cooldown", 11.0)),
				"shoot_timer": 3.0,
				"min_enemies_for_shot": int(n.get("min_enemies_for_shot", 2)),
				"atk_timer": 0.0,
				"damage": int(n.get("damage", 14)),
				"posture": int(n.get("posture", 12)),
				"move_speed": float(n.get("move_speed", 4.6)),
				"facing": 1,
				"greeted": false,
			})

	var os_raw: Variant = level_data.get("oath_stone", null)
	if typeof(os_raw) == TYPE_DICTIONARY:
		var osd: Dictionary = os_raw as Dictionary
		var ox: float = float(osd.get("x", exit_x - 6.0))
		var oy: float = float(osd.get("y", 0.0))
		_oath_stone_pos = Vector3(ox, oy, -0.3)
		_has_oath_stone = true
		_oath_betrayal_cfg = osd.duplicate(true)
		var stone := _add_box("OathStone", Vector3(ox, oy + 1.4, -0.5), Vector3(1.6, 2.8, 0.8), _mat_wall, 0)
		if ResourceLoader.exists("res://assets/sprites/props/prop_oath_stone.png"):
			var osp := Sprite3D.new()
			var otex: Texture2D = load("res://assets/sprites/props/prop_oath_stone.png") as Texture2D
			osp.texture = otex
			osp.pixel_size = 0.0046
			osp.position = Vector3(0.0, 0.36, 0.0)
			osp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			stone.add_child(osp)
			for c: Node in stone.get_children():
				if c is MeshInstance3D:
					(c as MeshInstance3D).visible = false
		_add_sign("OathStoneSign", "OATH STONE", Vector3(ox, oy + 3.1, -0.3), Color(1.0, 0.88, 0.44))
		_interact_targets.append({
			"id": "oath_stone",
			"kind": &"oath_stone",
			"x": ox,
			"label": "TOUCH THE OATH STONE",
			"used": false,
		})


func _build_enemies() -> void:
	CombatDirector.set_level_threat(level_num)
	for e_raw: Variant in level_data.get("enemies", []):
		var e: Dictionary = e_raw as Dictionary
		var arch: String = str(e.get("archetype", "smuggler_melee"))
		# Canon enforcement: Mummy Lock (ZERO physical mummies before Level 14!).
		if level_num < 14 and MUMMY_ARCHETYPES.has(arch):
			push_error("S1RebootLevelBase: Mummy Lock violation in Level %02d (%s)" % [level_num, arch])
			continue
		var scene_p: String = str(ENEMY_SCENES.get(arch, ""))
		if scene_p.is_empty() or not ResourceLoader.exists(scene_p):
			push_warning("S1RebootLevelBase: unknown enemy archetype '%s'" % arch)
			continue
		var inst: Node3D = (load(scene_p) as PackedScene).instantiate() as Node3D
		var base_eid: String = str(e.get("id", "")).strip_edges()
		if base_eid.is_empty():
			base_eid = "L%02d_%s_%d" % [level_num, arch, spawned_enemy_count + 1]
		var eid: String = base_eid
		var dup_idx: int = 2
		while _enemy_by_id.has(eid):
			eid = "%s_%d" % [base_eid, dup_idx]
			dup_idx += 1
		inst.name = eid
		inst.set_meta(&"enemy_id", eid)
		inst.position = Vector3(float(e.get("x", 0.0)), float(e.get("y", 0.12)), float(e.get("z", 0.0)))
		if arch in MUMMY_ARCHETYPES:
			inst.set("variant", StringName(arch))
		if e.has("hp"):
			inst.set("max_hp", int(e["hp"]))
		if e.has("posture"):
			inst.set("max_posture", int(e["posture"]))
		if e.has("damage") and "attack_damage" in inst:
			inst.set("attack_damage", int(e["damage"]))
		if e.has("aggro_range") and "aggro_range" in inst:
			inst.set("aggro_range", float(e["aggro_range"]))
		if arch == "boss_rashid":
			inst.set("unit_id", &"rashid")
			inst.set("boss_title", str(e.get("boss_title", "CAPTAIN RASHID")))
		elif arch == "boss_kareem":
			inst.set("unit_id", &"kareem")
			inst.set("boss_title", str(e.get("boss_title", "KAREEM")))
		enemies_root.add_child(inst)
		_enemy_by_id[eid] = inst
		if not bool(e.get("is_boss", false)):
			_tracked_required_enemies.append(eid)
		# Give ALL background snipers a structured steel scaffolding perch at z=-4.0 (matching IronWingRifle._ready()).
		if arch == "ironwing_rifle":
			var deck_y: float = _floor_top_y_under_x(inst.position.x)
			var sniper_y: float = maxf(inst.position.y, deck_y + 0.12)
			inst.position.y = sniper_y
			inst.position.z = -4.0
			var perch_top_y: float = sniper_y - 0.02
			var perch_y: float = perch_top_y - 0.13
			var px: float = inst.position.x
			var pz: float = -4.0
			_add_box(inst.name + "_Perch", Vector3(px, perch_y, pz), Vector3(3.6, 0.26, 1.4), _mat_steel, 1)
			_add_box(inst.name + "_PerchLip", Vector3(px, perch_top_y - 0.09, pz + 0.68), Vector3(3.68, 0.12, 0.10), _mat_steel, 0)
			_add_box(inst.name + "_PerchRail", Vector3(px, perch_top_y + 0.92, pz - 0.62), Vector3(3.6, 0.07, 0.07), _mat_steel, 0)
			_add_box(inst.name + "_PerchMidRail", Vector3(px, perch_top_y + 0.46, pz - 0.62), Vector3(3.6, 0.06, 0.06), _mat_steel, 0)
			for side_s: float in [-1.0, 1.0]:
				_add_box(inst.name + ("_RailPL" if side_s < 0.0 else "_RailPR"), Vector3(px + side_s * 1.62, perch_top_y + 0.48, pz - 0.62), Vector3(0.08, 0.96, 0.08), _mat_steel, 0)
			var post_bottom_y: float = deck_y - 2.6
			var post_top_y: float = perch_y - 0.13
			var ph: float = maxf(1.2, post_top_y - post_bottom_y)
			for side_l: float in [-1.0, 1.0]:
				_add_box(inst.name + ("_PerchPost" if side_l < 0.0 else "_PerchPostR"), Vector3(px + side_l * 1.32, post_bottom_y + ph * 0.5, pz - 0.35), Vector3(0.24, ph, 0.24), _mat_steel, 0)
			var diag_len: float = Vector2(2.64, ph * 0.86).length()
			var diag_ang: float = atan2(ph * 0.86, 2.64)
			for bs: float in [-1.0, 1.0]:
				var br := _add_box(inst.name + ("_BraceA" if bs > 0.0 else "_BraceB"), Vector3(px, post_bottom_y + ph * 0.5, pz - 0.35), Vector3(diag_len, 0.08, 0.08), _mat_steel, 0)
				br.rotation.z = bs * diag_ang
		# Apply arena bounds & canon non-lethal flag AFTER add_child so boss _ready() cannot overwrite reboot config.
		if e.has("arena_min_x") and "arena_min_x" in inst:
			inst.set("arena_min_x", float(e["arena_min_x"]))
		if e.has("arena_max_x") and "arena_max_x" in inst:
			inst.set("arena_max_x", float(e["arena_max_x"]))
		if e.has("non_lethal_defeat") and "non_lethal_defeat" in inst:
			inst.set("non_lethal_defeat", bool(e["non_lethal_defeat"]))
		if not arch.begins_with("boss_") and not inst.has_meta(&"pop_intel"):
			inst.set_meta(&"pop_intel", PopIntel.intel_for(arch, level_num))
		spawned_enemy_count += 1

		var unlock_gid: String = str(e.get("gate_unlock_id", ""))
		if not unlock_gid.is_empty():
			if not _gate_required_enemy_ids.has(unlock_gid):
				_gate_required_enemy_ids[unlock_gid] = []
			(_gate_required_enemy_ids[unlock_gid] as Array).append(eid)
			_gate_wave_counts[unlock_gid] = get_gate_remaining_enemy_count(unlock_gid)
		if inst.has_signal(&"defeated"):
			inst.connect(&"defeated", func(_a: Variant = 0, _b: Variant = 0) -> void: register_enemy_defeated(eid, unlock_gid))

		if bool(e.get("is_boss", false)):
			_boss_node = inst
			_boss_title = str(e.get("boss_title", arch.to_upper()))
			if inst.has_signal(&"defeated"):
				inst.connect(&"defeated", func(_g: Variant = 0) -> void: _on_boss_defeated())
			_sync_boss_pylon_state()


## D06: Builds grounded Gunship support power pylons (replaces legacy quarry turret on L10).
## Uses zero dynamic OmniLight3D nodes so the 4-light compatibility budget stays intact.
func _build_pylons() -> void:
	for py_raw: Variant in level_data.get("pylons", []):
		if typeof(py_raw) != TYPE_DICTIONARY:
			continue
		var py: Dictionary = py_raw as Dictionary
		var pid: String = str(py.get("id", "ArenaPylon"))
		var px: float = float(py.get("x", 0.0))
		var pz: float = float(py.get("z", -1.15))
		var floor_y: float = _floor_top_y_under_x(px)
		var base_y: float = float(py.get("y", floor_y))
		var root := Node3D.new()
		root.name = pid
		root.position = Vector3(px, maxf(base_y, floor_y), pz)

		# Grounded concrete/iron footing plinth bolted flush onto deck.
		var plinth := MeshInstance3D.new()
		plinth.name = pid + "_Plinth"
		var pm := BoxMesh.new()
		pm.size = Vector3(1.18, 0.12, 0.92)
		plinth.mesh = pm
		plinth.material_override = _mat_iron_frame
		plinth.position = Vector3(0.0, 0.06, 0.0)
		root.add_child(plinth)

		var tex_path: String = "res://assets/sprites/props/prop_signal_relay.png"
		var sp := Sprite3D.new()
		sp.name = pid + "_Mast"
		sp.pixel_size = 0.0056
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.shaded = true
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if ResourceLoader.exists(tex_path):
			sp.texture = load(tex_path) as Texture2D
			var h_m: float = float(sp.texture.get_height()) * sp.pixel_size
			sp.position = Vector3(0.0, 0.10 + h_m * 0.5, 0.0)
		root.add_child(sp)

		# Soft feathered additive glow inside twin lanterns (zero hard SphereMesh circles).
		var pgrad := Gradient.new()
		pgrad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		pgrad.colors = PackedColorArray([
			Color(0.45, 0.96, 1.0, 0.85),
			Color(0.18, 0.82, 1.0, 0.32),
			Color(0.08, 0.55, 0.85, 0.0),
		])
		var ptex := GradientTexture2D.new()
		ptex.gradient = pgrad
		ptex.fill = GradientTexture2D.FILL_RADIAL
		ptex.fill_from = Vector2(0.5, 0.5)
		ptex.fill_to = Vector2(0.5, 0.0)
		ptex.width = 64
		ptex.height = 64
		var glow_mat := StandardMaterial3D.new()
		glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		glow_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		glow_mat.albedo_texture = ptex
		glow_mat.albedo_color = Color.WHITE

		var halos: Array[MeshInstance3D] = []
		for off: Vector3 in [Vector3(-0.548, 2.504, 0.05), Vector3(0.548, 2.516, 0.05)]:
			var orb := MeshInstance3D.new()
			var qm_h := QuadMesh.new()
			qm_h.size = Vector2(0.58, 0.58)
			orb.mesh = qm_h
			orb.material_override = glow_mat
			orb.position = off
			orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(orb)
			halos.append(orb)

		var tag := Label3D.new()
		tag.name = pid + "_StatusTag"
		tag.text = "PYLON ACTIVE"
		tag.font_size = 24
		tag.pixel_size = 0.011
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.modulate = Color(0.32, 0.95, 1.0)
		tag.outline_size = 6
		tag.position = Vector3(0.0, 3.45, 0.1)
		root.add_child(tag)

		world_root.add_child(root)
		var is_off: bool = bool(CheckpointManager.get_puzzle_state(level_num, "pylon_" + pid, false))
		_pylons[pid] = {
			"id": pid,
			"root": root,
			"sprite": sp,
			"halos": halos,
			"tag": tag,
			"disabled": is_off,
		}
		_apply_pylon_node_visuals(_pylons[pid] as Dictionary)


func _apply_pylon_node_visuals(rec: Dictionary) -> void:
	var disabled: bool = bool(rec.get("disabled", false))
	var sp: Sprite3D = rec.get("sprite", null) as Sprite3D
	if sp != null:
		sp.modulate = Color(0.50, 0.48, 0.46, 1.0) if disabled else Color(1.0, 1.0, 1.0, 1.0)
	for h: Variant in (rec.get("halos", []) as Array):
		if h is MeshInstance3D:
			(h as MeshInstance3D).visible = not disabled
	var tag: Label3D = rec.get("tag", null) as Label3D
	if tag != null:
		tag.text = "PYLON OFFLINE" if disabled else "PYLON ACTIVE"
		tag.modulate = Color(0.95, 0.52, 0.30) if disabled else Color(0.32, 0.95, 1.0)


func disable_pylon(pid: String) -> bool:
	if not _pylons.has(pid):
		return false
	var rec: Dictionary = _pylons[pid] as Dictionary
	if bool(rec.get("disabled", false)):
		return true
	rec["disabled"] = true
	CheckpointManager.set_puzzle_state(level_num, "pylon_" + pid, true)
	_apply_pylon_node_visuals(rec)
	_sync_boss_pylon_state()
	AudioManager.play_sfx(&"mind_lie_shatter", 0.14, -7.0)
	_show_toast("GUNSHIP SUPPORT PYLON DISABLED", 2.6)
	return true


func _sync_boss_pylon_state() -> void:
	if _boss_node == null or not is_instance_valid(_boss_node):
		return
	if not _boss_node.has_method(&"set_pylon_support_active"):
		return
	var any_active: bool = false
	for pid_raw: Variant in _pylons.keys():
		var rec: Dictionary = _pylons[str(pid_raw)] as Dictionary
		if not bool(rec.get("disabled", false)):
			any_active = true
			break
	if _pylons.is_empty():
		any_active = true
	_boss_node.call(&"set_pylon_support_active", any_active)


func get_gate_remaining_enemy_count(gid: String) -> int:
	if not _gate_required_enemy_ids.has(gid):
		return 0
	var rem: int = 0
	for eid_raw: Variant in (_gate_required_enemy_ids[gid] as Array):
		var eid: String = str(eid_raw)
		if not GameManager.is_enemy_defeated(eid):
			var en: Node3D = _enemy_by_id.get(eid, null) as Node3D
			if en != null and is_instance_valid(en) and "is_surrendered" in en and bool(en.get("is_surrendered")):
				continue
			rem += 1
	return rem


func register_enemy_defeated(enemy_id: String, unlock_gid: String = "") -> void:
	if not GameManager.record_enemy_defeated(enemy_id):
		return
	if not unlock_gid.is_empty():
		_on_gate_enemy_defeated(unlock_gid)
	for gid_v: Variant in _gate_required_enemy_ids.keys():
		var gid: String = str(gid_v)
		if gid != unlock_gid and (_gate_required_enemy_ids[gid] as Array).has(enemy_id):
			_on_gate_enemy_defeated(gid)


func _on_gate_enemy_defeated(gid: String) -> void:
	if not _gate_required_enemy_ids.has(gid):
		return
	var rem: int = get_gate_remaining_enemy_count(gid)
	_gate_wave_counts[gid] = rem
	if rem == 0 and not GameManager.is_gate_opened(gid):
		open_gate(gid)
		_show_toast("ROUTE CLEARED", 2.0)


func _cancel_worker_tween(idx: int) -> void:
	var prev: Tween = _worker_tweens.get(idx, null) as Tween
	if prev != null and prev.is_valid():
		prev.kill()
	_worker_tweens.erase(idx)


func _free_prison_workers() -> void:
	if workers_freed:
		return
	workers_freed = true
	for i: int in _prison_workers.size():
		var w: Dictionary = _prison_workers[i]
		w["freed"] = true
		var n: Node3D = w["node"] as Node3D
		var sp: AnimatedSprite3D = w["sprite"] as AnimatedSprite3D
		if n != null:
			_cancel_worker_tween(i)
			var target_x: float = 39.2 + float(i) * 1.65
			if sp != null:
				sp.flip_h = (target_x > n.position.x)
				if sp.sprite_frames != null and sp.sprite_frames.has_animation(&"walk"):
					sp.play(&"walk")
			var tw: Tween = create_tween()
			_worker_tweens[i] = tw
			tw.tween_property(n, "position:x", target_x, 0.9).set_trans(Tween.TRANS_CUBIC)
			tw.finished.connect(func() -> void:
				if is_instance_valid(sp) and sp.sprite_frames != null and sp.sprite_frames.has_animation(&"idle"):
					sp.play(&"idle")
			)
	if not _prison_workers.is_empty():
		DialogueManager.show_line("Quarry Worker", "Gate's open! We'll help hold Rashid once you disarm him!", "", "pill")
		_show_toast("QUARRY WORKERS FREED", 2.4)


func _escort_workers_to_capture_boss(boss_pos: Vector3) -> void:
	if _prison_workers.is_empty():
		return
	if not workers_freed:
		open_gate("CellGate")
		workers_freed = true
	workers_capture_arrived = false
	rashid_captured_by_workers = false
	_worker_capture_pending = 0
	var offsets: Array[float] = [-1.55, 1.55, 2.85]
	for i: int in _prison_workers.size():
		var w: Dictionary = _prison_workers[i]
		w["freed"] = true
		var n: Node3D = w["node"] as Node3D
		var sp: AnimatedSprite3D = w["sprite"] as AnimatedSprite3D
		if n == null:
			continue
		_cancel_worker_tween(i)
		var dest_x: float = boss_pos.x + offsets[mini(i, offsets.size() - 1)]
		var dist: float = absf(dest_x - n.position.x)
		var dur: float = clampf(dist / 18.0, 0.80, 1.45)
		if sp != null:
			sp.flip_h = (dest_x > n.position.x)
			if sp.sprite_frames != null and sp.sprite_frames.has_animation(&"walk"):
				sp.play(&"walk")
		_worker_capture_pending += 1
		var tw: Tween = create_tween()
		_worker_tweens[i] = tw
		tw.set_parallel(true)
		tw.tween_property(n, "position:x", dest_x, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(n, "position:z", -0.30, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.finished.connect(func() -> void:
			if not is_instance_valid(self) or not is_instance_valid(n):
				return
			if is_instance_valid(sp):
				sp.flip_h = (dest_x < boss_pos.x)
				if sp.sprite_frames != null and sp.sprite_frames.has_animation(&"idle"):
					sp.play(&"idle")
			_worker_capture_pending = maxi(0, _worker_capture_pending - 1)
			if _worker_capture_pending == 0:
				workers_capture_arrived = true
				rashid_captured_by_workers = true
				if find_child("RashidCapturedSign", true, false) == null:
					_add_sign("RashidCapturedSign", "DISARMED & CAPTURED", Vector3(boss_pos.x, 3.05, 0.0), Color(0.98, 0.86, 0.40))
		)


func _floor_span_under_x(x_val: float) -> Vector2:
	for f_raw: Variant in level_data.get("floors", []):
		var f: Dictionary = f_raw as Dictionary
		var xs: float = float(f.get("x_start", 0.0))
		var xe: float = float(f.get("x_end", 0.0))
		if x_val >= xs and x_val <= xe:
			return Vector2(xs + 0.8, xe - 0.8)
	return Vector2(x_val - 2.0, x_val + 2.0)


func _sweep_fallen_enemies() -> void:
	for en_raw: Node in enemies_root.get_children():
		var en: Node3D = en_raw as Node3D
		if en == null or not is_instance_valid(en):
			continue
		if en == _boss_node:
			continue
		if "is_dead" in en and bool(en.get("is_dead")):
			continue
		if "is_surrendered" in en and bool(en.get("is_surrendered")):
			continue
		if en.global_position.y < kill_y:
			var eid: String = str(en.get_meta(&"enemy_id", ""))
			var ugid: String = str(en.get_meta(&"gate_unlock_id", ""))
			if "is_dead" in en:
				en.set("is_dead", true)
			CombatDirector.unregister_enemy(en)
			if not eid.is_empty():
				register_enemy_defeated(eid, ugid)
			en.queue_free()


func _update_fleeing_npcs(delta: float) -> void:
	for fn: Dictionary in _fleeing_npcs:
		if not bool(fn["active"]) or bool(fn["done"]):
			continue
		var node: Node3D = fn["node"] as Node3D
		var sp: AnimatedSprite3D = fn["sprite"] as AnimatedSprite3D
		if node == null or not is_instance_valid(node):
			fn["done"] = true
			continue
		var tx: float = float(fn["target_x"])
		var spd: float = float(fn["speed"])
		var dx: float = tx - node.position.x
		if absf(dx) <= 0.45:
			fn["done"] = true
			node.visible = false
			continue
		node.position.x += signf(dx) * minf(absf(dx), spd * delta)
		if sp != null:
			sp.flip_h = (dx < 0.0)
			if sp.sprite_frames != null and sp.sprite_frames.has_animation(&"walk") and sp.animation != &"walk":
				sp.play(&"walk")


func _spawn_ally_tracer(from_pos: Vector3, to_pos: Vector3) -> void:
	var dir: Vector3 = to_pos - from_pos
	var dist: float = maxf(dir.length(), 0.2)
	var bm := BoxMesh.new()
	bm.size = Vector3(dist, 0.06, 0.06)
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.84, 0.36, 0.92)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.24)
	mat.emission_energy_multiplier = 2.0
	mi.material_override = mat
	mi.position = (from_pos + to_pos) * 0.5
	mi.rotation.z = atan2(dir.y, dir.x)
	add_child(mi)
	var tw: Tween = create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.14)
	tw.finished.connect(func() -> void:
		if is_instance_valid(mi):
			mi.queue_free()
	)


func _update_allies(delta: float) -> void:
	var px: float = player.global_position.x
	for comp: Dictionary in _companions:
		var cnode: Node3D = comp["node"] as Node3D
		var csp: AnimatedSprite3D = comp["sprite"] as AnimatedSprite3D
		if cnode == null or not is_instance_valid(cnode):
			continue
		var c_tx: float = px - float(comp["offset_behind"]) * float(player.facing)
		var c_span: Vector2 = _floor_span_under_x(cnode.position.x)
		var cp_span: Vector2 = _floor_span_under_x(px)
		var c_moving: bool = false
		if cp_span != c_span and absf(px - cnode.position.x) > 4.5:
			cnode.position.x = lerpf(cnode.position.x, clampf(c_tx, cp_span.x, cp_span.y), minf(1.0, delta * 2.5))
			c_moving = true
		else:
			var clamped_ctx: float = clampf(c_tx, c_span.x, c_span.y)
			var cdx: float = clamped_ctx - cnode.position.x
			if absf(cdx) > 0.35:
				cnode.position.x += signf(cdx) * float(comp["move_speed"]) * delta
				cnode.position.x = clampf(cnode.position.x, c_span.x, c_span.y)
				comp["facing"] = 1 if cdx > 0.0 else -1
				c_moving = true
		if csp != null:
			csp.flip_h = (int(comp["facing"]) < 0)
			if csp.sprite_frames != null:
				if c_moving and csp.sprite_frames.has_animation(&"walk") and csp.animation != &"walk":
					csp.play(&"walk")
				elif not c_moving and csp.sprite_frames.has_animation(&"idle") and csp.animation != &"idle":
					csp.play(&"idle")

	for a: Dictionary in _allies:
		var node: Node3D = a["node"] as Node3D
		var sp: AnimatedSprite3D = a["sprite"] as AnimatedSprite3D
		if node == null or not is_instance_valid(node):
			continue
		if not bool(a["greeted"]) and absf(px - node.position.x) <= 9.0:
			a["greeted"] = true
			DialogueManager.show_line(str(a["name"]), "Stay sharp! I'll fight beside you through this shrine.", "", "pill")
		a["cooldown"] = maxf(0.0, float(a["cooldown"]) - delta)
		a["shoot_timer"] = maxf(0.0, float(a["shoot_timer"]) - delta)
		if float(a["atk_timer"]) > 0.0:
			a["atk_timer"] = maxf(0.0, float(a["atk_timer"]) - delta)
			if float(a["atk_timer"]) <= 0.0 and sp != null and sp.sprite_frames.has_animation(&"idle"):
				sp.play(&"idle")
		var best_enemy: Node3D = null
		var best_d: float = 11.5
		var nearby_enemies: int = 0
		for en_raw: Node in enemies_root.get_children():
			var en: Node3D = en_raw as Node3D
			if en == null or not is_instance_valid(en):
				continue
			if "is_dead" in en and bool(en.get("is_dead")):
				continue
			if "is_surrendered" in en and bool(en.get("is_surrendered")):
				continue
			if absf(en.global_position.z) > 1.5:
				continue
			var d: float = absf(en.global_position.x - node.global_position.x)
			if d <= 13.0:
				nearby_enemies += 1
			if d < best_d:
				best_d = d
				best_enemy = en
		var target_x: float = px - 2.2 * float(player.facing)
		if best_enemy != null and not bool(a["ranged_assist"]):
			target_x = best_enemy.global_position.x - signf(best_enemy.global_position.x - node.global_position.x) * 1.45
		elif best_enemy != null and best_d <= 3.0:
			target_x = best_enemy.global_position.x - signf(best_enemy.global_position.x - node.global_position.x) * 1.65
		var span: Vector2 = _floor_span_under_x(node.position.x)
		var p_span: Vector2 = _floor_span_under_x(px)
		var ally_moving: bool = false
		if p_span != span and absf(px - node.position.x) > 4.0 and best_enemy == null:
			var next_ax: float = lerpf(node.position.x, clampf(px - 2.2, p_span.x, p_span.y), minf(1.0, delta * 2.5))
			if absf(next_ax - node.position.x) > 0.01:
				a["facing"] = 1 if next_ax > node.position.x else -1
			node.position.x = next_ax
			ally_moving = true
		else:
			var clamped_tx: float = clampf(target_x, span.x, span.y)
			var dx: float = clamped_tx - node.position.x
			if absf(dx) > 0.25:
				node.position.x += signf(dx) * float(a["move_speed"]) * delta
				node.position.x = clampf(node.position.x, span.x, span.y)
				a["facing"] = 1 if dx > 0.0 else -1
				ally_moving = true
		if sp != null:
			sp.flip_h = (int(a["facing"]) < 0)
			if float(a["atk_timer"]) <= 0.0 and sp.sprite_frames != null:
				if ally_moving and sp.sprite_frames.has_animation(&"walk") and sp.animation != &"walk":
					sp.play(&"walk")
				elif not ally_moving and sp.sprite_frames.has_animation(&"idle") and sp.animation != &"idle":
					sp.play(&"idle")
		if best_enemy != null and bool(a["ranged_assist"]) and nearby_enemies >= int(a["min_enemies_for_shot"]) and float(a["shoot_timer"]) <= 0.0 and best_d >= 3.2:
			a["shoot_timer"] = float(a["shoot_cooldown"])
			a["atk_timer"] = 0.42
			a["facing"] = 1 if best_enemy.global_position.x >= node.global_position.x else -1
			if sp != null:
				sp.flip_h = (int(a["facing"]) < 0)
				if sp.sprite_frames.has_animation(&"attack"):
					sp.play(&"attack")
			_spawn_ally_tracer(node.global_position + Vector3(float(a["facing"]) * 0.65, 1.32, 0.0), best_enemy.global_position + Vector3(0.0, 1.15, 0.0))
			if best_enemy.has_method(&"take_bullet_hit"):
				best_enemy.call(&"take_bullet_hit", int(a["damage"]), false)
			elif best_enemy.has_method(&"take_melee_hit"):
				best_enemy.call(&"take_melee_hit", int(a["damage"]), int(a["posture"]))
			ally_attacks_landed += 1
			AudioManager.play_sfx(&"pistol_shot", 0.08, -6.0)
		elif best_enemy != null and absf(best_enemy.global_position.x - node.global_position.x) <= 2.3 and float(a["cooldown"]) <= 0.0:
			a["cooldown"] = float(a["melee_cooldown"])
			a["atk_timer"] = 0.42
			a["facing"] = 1 if best_enemy.global_position.x >= node.global_position.x else -1
			if sp != null:
				sp.flip_h = (int(a["facing"]) < 0)
				if sp.sprite_frames.has_animation(&"attack"):
					sp.play(&"attack")
			if best_enemy.has_method(&"take_melee_hit"):
				best_enemy.call(&"take_melee_hit", int(a["damage"]), int(a["posture"]))
				ally_attacks_landed += 1
				AudioManager.play_sfx(&"dagger_slash", 0.14, -5.0)


func _on_boss_defeated() -> void:
	_boss_defeated = true
	hud.hide_boss_bar()
	var survived: bool = (_boss_node != null and "is_surrendered" in _boss_node and bool(_boss_node.get("is_surrendered")))
	if survived and level_num == 12:
		_escort_workers_to_capture_boss(_boss_node.global_position)
		DialogueManager.show_line("Captain Rashid", "I surrender! Dr. Tariq paid for the gunship and signed the order.", "", "pill")
		_show_toast("RASHID DISARMED & CAPTURED ALIVE", 3.0)
	elif survived and level_num == 16:
		if _boss_node != null and find_child("KareemStandDownSign", true, false) == null:
			_add_sign("KareemStandDownSign", "STANDS DOWN", Vector3(_boss_node.global_position.x, 3.00, 0.0), Color(0.76, 0.90, 0.98))
		DialogueManager.show_line("Kareem", "Enough. You're ready. Touch the Oath Stone — hear what Tariq buried.", "", "pill")
		_show_toast("DUEL ENDED — KAREEM STANDS DOWN", 3.0)
	else:
		var after_msg: String = str(level_data.get("meta", {}).get("boss_defeated_message", "Encounter cleared!"))
		var after_vo: String = str(level_data.get("meta", {}).get("boss_defeated_vo_path", ""))
		DialogueManager.show_line("Narrator", after_msg, after_vo, "pill")
		_show_toast("ENCOUNTER CLEARED", 2.8)
		if level_num == 10 and world_root.get_node_or_null("GunshipWreckageProp") == null:
			const WRECK_TEX := "res://assets/sprites/props/boss_gunship_rig_wrecked.png"
			if ResourceLoader.exists(WRECK_TEX):
				var wx: float = _boss_node.global_position.x if _boss_node != null else 52.0
				var wsp := Sprite3D.new()
				wsp.name = "GunshipWreckageProp"
				wsp.texture = load(WRECK_TEX) as Texture2D
				wsp.pixel_size = 0.0086
				wsp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				wsp.position = Vector3(wx, _floor_top_y_under_x(wx) + 2.15, -1.35)
				world_root.add_child(wsp)
	_combat_music_on = false
	_combat_calm_timer = 0.0
	AudioManager.play_music(_music_explore, 0.9)
	for gid: String in _gates.keys():
		if gid.begins_with("W2_") or gid.begins_with("W3_"):
			continue
		if not bool(_gate_open_state.get(gid, false)):
			open_gate(gid)
	var esc_raw: Variant = level_data.get("collapsing_escape", null)
	if typeof(esc_raw) == TYPE_DICTIONARY and str((esc_raw as Dictionary).get("trigger", "boss_defeated")) == "boss_defeated":
		_start_collapsing_escape(esc_raw as Dictionary)


func _build_mind_rooms() -> void:
	for mr_raw: Variant in level_data.get("mind_rooms", []):
		if typeof(mr_raw) != TYPE_DICTIONARY:
			continue
		var mr: Dictionary = mr_raw as Dictionary
		var rid: String = str(mr.get("id", "mind_room_%d" % _mind_rooms.size()))
		var rx: float = float(mr.get("x", 0.0))
		var ry: float = float(mr.get("y", 0.0))
		var zone := StoneRecallZone.new()
		zone.name = rid
		zone.position = Vector3(rx, ry, 0.0)
		zone.echo_id = StringName(rid)
		zone.echo_title = str(mr.get("title", "MEMORY ECHO"))
		var converted_steps: Array = []
		for st_raw: Variant in mr.get("steps", []):
			if typeof(st_raw) != TYPE_DICTIONARY:
				continue
			var st: Dictionary = st_raw as Dictionary
			var echoes_out: Array = []
			for e_raw: Variant in st.get("echoes", []):
				var ed: Dictionary = (e_raw as Dictionary).duplicate(true)
				var wp: Array = ed.get("world_pos", [rx, ry + 1.024, -0.8])
				ed["world_pos"] = Vector3(float(wp[0]), float(wp[1]), float(wp[2]))
				var cl: Array = ed.get("cell", [0, 0])
				ed["cell"] = Vector2i(int(cl[0]), int(cl[1]))
				var tn: Array = ed.get("tint", [0.26, 0.94, 1.0, 1.0])
				ed["tint"] = Color(float(tn[0]), float(tn[1]), float(tn[2]), float(tn[3]))
				echoes_out.append(ed)
			var clues_out: Array = []
			for c_raw: Variant in st.get("clues", []):
				var cd: Dictionary = (c_raw as Dictionary).duplicate(true)
				var cwp: Array = cd.get("world_pos", [rx, ry + 1.8, -0.4])
				cd["world_pos"] = Vector3(float(cwp[0]), float(cwp[1]), float(cwp[2]))
				clues_out.append(cd)
			converted_steps.append({
				"label": str(st.get("label", "ECHO")),
				"summary": str(st.get("summary", "")),
				"echoes": echoes_out,
				"clues": clues_out,
			})
		zone.set_echo_data({
			"echo_id": rid,
			"title": str(mr.get("title", "MEMORY ECHO")),
			"steps": converted_steps,
		})
		zone.mind_lie_broken.connect(_on_mind_lie_broken)
		interactables_root.add_child(zone)
		_add_sign(rid + "_Sign", str(mr.get("sign_text", "STONE RECALL [E]")), Vector3(rx, ry + 2.55, -0.35), Color(0.32, 0.94, 1.0))
		var meta_rec: Dictionary = {
			"id": rid,
			"zone": zone,
			"x": rx,
			"unlocks_gate_id": str(mr.get("unlocks_gate_id", "")),
			"reward_coins": int(mr.get("reward_coins", 0)),
			"reveal_speaker": str(mr.get("reveal_speaker", "Jashu")),
			"reveal_line": str(mr.get("reveal_line", "")),
			"reveal_vo_path": str(mr.get("reveal_vo_path", "")),
		}
		_mind_rooms.append(meta_rec)
		_mind_room_meta_by_zone[zone.get_instance_id()] = meta_rec
		_interact_targets.append({
			"id": rid,
			"kind": &"mind_room",
			"zone": zone,
			"x": rx,
			"label": str(mr.get("label", "STONE RECALL — INSPECT ECHO")),
			"used": false,
		})


func open_mind_room_by_id(room_id: String) -> MindRoomOverlay:
	for rec: Dictionary in _mind_rooms:
		if str(rec.get("id", "")) == room_id:
			_open_mind_room(rec["zone"] as StoneRecallZone)
			return _active_mind_room
	return null


func _open_mind_room(zone: Node) -> void:
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		return
	if _comic_active or level_completed or not (zone is StoneRecallZone):
		return
	var sz: StoneRecallZone = zone as StoneRecallZone
	_active_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_active_mind_room)
	_active_mind_room.setup(player, sz)
	_active_mind_room.closed.connect(func() -> void:
		_active_mind_room = null
	)


func _on_mind_lie_broken(echo_id: StringName, clue_id: StringName, reveal_note: String) -> void:
	mind_lies_broken_here += 1
	GameManager.record_mind_lie_broken(String(clue_id), reveal_note)
	for rec: Dictionary in _mind_rooms:
		if str(rec.get("id", "")) == String(echo_id):
			var gid: String = str(rec.get("unlocks_gate_id", ""))
			if not gid.is_empty():
				open_gate(gid)
			var rew: int = int(rec.get("reward_coins", 0))
			if rew > 0 and SaveManager.mark_coin_collected("s1r_l%02d_%s_lie" % [level_num, String(echo_id)], rew, SaveManager.DEFAULT_SLOT_PATH, true):
				player.gold = SaveManager.get_coins()
				player.gold_changed.emit(player.gold)
			var r_line: String = str(rec.get("reveal_line", ""))
			if not r_line.is_empty():
				DialogueManager.show_line(str(rec.get("reveal_speaker", "Jashu")), r_line, str(rec.get("reveal_vo_path", "")), "pill")
			break
	for t: Dictionary in _interact_targets:
		if str(t.get("id", "")) == String(echo_id):
			t["used"] = true
	_show_toast("FALSE MEMORY SHATTERED", 2.8)


func _start_collapsing_escape(cfg: Dictionary) -> void:
	if escape_sequence_active:
		return
	escape_sequence_active = true
	player.add_trauma(float(cfg.get("camera_trauma", 0.45)))
	var spk: String = str(cfg.get("speaker", "Jashu"))
	var ln: String = str(cfg.get("line", "Everything's collapsing! Run for the exit!"))
	DialogueManager.show_line(spk, ln, str(cfg.get("vo_path", "")), "pill")
	_show_toast(str(cfg.get("toast", "ESCAPE — STRUCTURE COLLAPSING!")), 3.4)
	for fx_raw: Variant in cfg.get("falling_x", []):
		var fs := FallingStoneTrap.new()
		fs.name = "CollapseStone_%d" % int(round(float(fx_raw)))
		fs.position = Vector3(float(fx_raw), 0.0, 0.0)
		fs.damage = 18
		fs.drop_height_m = 6.2
		interactables_root.add_child(fs)
		if _trap_controller != null:
			_trap_controller.register_trap(fs)


func _build_exit_marker() -> void:
	var vp: Dictionary = level_data.get("meta", {}).get("visual_parity", {})
	var exit_prop: String = str(vp.get("exit_prop", "res://assets/sprites/props/prop_lane_portal_arch.png"))
	if not ResourceLoader.exists(exit_prop):
		exit_prop = "res://assets/sprites/props/prop_lane_portal_arch.png"
	var exit_h: float = float(vp.get("exit_height_m", 4.3))
	var exit_floor_y: float = _floor_top_y_under_x(exit_x)
	var exit_y: float = exit_floor_y + float(vp.get("exit_y_offset", exit_h * 0.5))
	var arch := _add_box("LevelExitArch", Vector3(exit_x, exit_y, -0.55), Vector3(1.6, exit_h, 0.6), _mat_chalk, 0)
	if ResourceLoader.exists(exit_prop):
		var sp := Sprite3D.new()
		var etex: Texture2D = load(exit_prop) as Texture2D
		sp.texture = etex
		sp.pixel_size = exit_h / maxf(float(etex.get_height()) if etex != null else 768.0, 1.0)
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.shaded = true
		arch.add_child(sp)
		for c: Node in arch.get_children():
			if c is MeshInstance3D:
				(c as MeshInstance3D).visible = false
	_add_sign("ExitSign", "FINISH ->" if is_finale else "EXIT ->", Vector3(exit_x, exit_y + exit_h * 0.5 + 0.35, -0.25), Color(1.0, 0.92, 0.54))


func _build_zone_lights() -> void:
	var vp: Dictionary = level_data.get("meta", {}).get("visual_parity", {})
	var o_col: Color = Color.from_string(str(vp.get("omni_color", "#F5D69E")), Color(0.96, 0.84, 0.62))
	var o_eng: float = float(vp.get("omni_energy", 2.0))
	var span: float = maxf(40.0, exit_x)
	var cnt: int = clampi(int(span / 22.0) + 1, 4, 15)
	for i: int in cnt:
		var lx: float = 8.0 + (span - 12.0) * (float(i) / maxf(1.0, float(cnt - 1)))
		var l := OmniLight3D.new()
		l.position = Vector3(lx, _floor_top_y_under_x(lx) + 3.8, 2.0)
		l.light_color = o_col
		l.light_energy = o_eng
		l.omni_range = 22.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	_cull_lights_to_cap(4)


func _cull_lights_to_cap(cap: int) -> void:
	var px: float = player.global_position.x
	var list: Array[Dictionary] = []
	for l: OmniLight3D in _zone_lights:
		if l != null and is_instance_valid(l):
			list.append({"l": l, "d": absf(l.global_position.x - px)})
	for n: Node in get_tree().get_nodes_in_group(&"dynamic_scene_lights"):
		var dl: OmniLight3D = n as OmniLight3D
		if dl != null and is_instance_valid(dl) and not _zone_lights.has(dl) and dl.light_energy > 0.01:
			list.append({"l": dl, "d": absf(dl.global_position.x - px)})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	for i: int in list.size():
		(list[i]["l"] as OmniLight3D).visible = (i < cap)


func open_gate(gid: String) -> void:
	if not _gates.has(gid):
		return
	if bool(_gate_open_state.get(gid, false)) or GameManager.is_gate_opened(gid):
		_gate_open_state[gid] = true
		GameManager.record_gate_opened(gid)
		var g_keep: StaticBody3D = _gates[gid] as StaticBody3D
		if g_keep != null:
			g_keep.collision_layer = 0
			g_keep.position.y = float(_gate_base_y.get(gid, g_keep.position.y)) + float(_gate_open_offsets.get(gid, 4.6))
		return
	_gate_open_state[gid] = true
	GameManager.record_gate_opened(gid)
	var g: StaticBody3D = _gates[gid] as StaticBody3D
	if g == null:
		return
	g.collision_layer = 0
	var tw: Tween = create_tween()
	tw.tween_property(g, "position:y", g.position.y + float(_gate_open_offsets.get(gid, 4.6)), 0.75).set_trans(Tween.TRANS_CUBIC)


func _update_turrets_and_fumes(_delta: float) -> void:
	var px: float = player.global_position.x
	var py: float = player.global_position.y
	for t: Dictionary in _turrets:
		if bool(t.get("disabled", false)):
			continue
		var tx: float = float(t["x"])
		var rng: float = float(t["range_m"])
		var cyc: float = fmod(_hazard_time + float(t["phase"]), 3.4)
		var warn: bool = cyc >= 1.8 and cyc < 2.4
		var fire: bool = cyc >= 2.4
		var beam: MeshInstance3D = t["beam"] as MeshInstance3D
		beam.visible = warn or fire
		if warn and not bool(t.get("warn_played", false)):
			t["warn_played"] = true
			AudioManager.play_sfx(&"ui_click", 0.30, -8.0)
		elif not warn and not fire:
			t["warn_played"] = false
		if fire and _hazard_cd <= 0.0 and absf(px - tx) <= rng and absf(py - float(t["y"])) <= 2.1:
			_hazard_cd = 0.85
			player.apply_damage(14, "Tip: Disable quarry turrets with the nearby lever.")
			player.add_trauma(0.22)
	for fv: Dictionary in _fume_vents:
		var fx: float = float(fv["x"])
		var cyc2: float = fmod(_hazard_time + float(fv["phase"]), 4.0)
		var show_gas: bool = cyc2 >= 1.8
		var active: bool = cyc2 >= 2.3
		var plume_n: Sprite3D = fv["plume"] as Sprite3D
		if plume_n != null:
			plume_n.visible = show_gas
			if show_gas:
				var gt: float = clampf((cyc2 - 1.8) / 2.2, 0.0, 1.0)
				plume_n.position.y = float(fv.get("base_y", 1.55)) + gt * 0.65
				plume_n.scale = Vector3.ONE * lerpf(0.75, 1.18, gt)
				plume_n.modulate = Color(0.88, 0.92, 0.97, 0.80 if active else 0.42) if str(fv.get("style", "fumes")) == "steam" else Color(0.42, 0.96, 0.56, 0.88 if active else 0.48)
		var fy: float = float(fv["y"])
		if active and _hazard_cd <= 0.0 and absf(px - fx) <= 1.25 and py >= fy - 0.5 and py <= fy + 2.3:
			_hazard_cd = 0.85
			var is_steam_hit: bool = str(fv.get("style", "fumes")) == "steam"
			player.apply_damage(12, "Tip: Wait for steam vents to clear before crossing." if is_steam_hit else "Tip: Wait for green shrine fumes to clear before crossing.")
	for sh_rec: Dictionary in _shards:
		if not bool(sh_rec.get("collected", false)):
			var sh_node: Node3D = sh_rec.get("node", null) as Node3D
			var bob: float = sin(_hazard_time * 2.8) * 0.09
			if sh_node != null:
				sh_node.position.y = float(sh_rec.get("base_y", 1.1)) + bob
			var sh_lbl: Label3D = sh_rec.get("label", null) as Label3D
			if sh_lbl != null:
				sh_lbl.position.y = float(sh_rec.get("base_y", 1.1)) + 0.72 + bob
				var glow: float = 0.5 + 0.5 * sin(_hazard_time * 3.4)
				var base_sh_col: Color = Color(1.0, 0.80, 0.30) if int(sh_rec.get("shard_num", 1)) == 1 else Color(0.55, 0.96, 0.90)
				sh_lbl.modulate = base_sh_col.lerp(Color(1.0, 0.94, 0.66), glow * 0.38)
	for kt: Dictionary in _interact_targets:
		if kt.get("kind", &"") == &"key_item" and not bool(kt.get("used", false)):
			var kn: Node3D = kt.get("node", null) as Node3D
			if kn != null:
				kn.position.y = float(kt.get("base_y", 0.9)) + sin(_hazard_time * 3.0) * 0.06


func _update_story_beats() -> void:
	var px: float = player.global_position.x
	for sb: Dictionary in _story_beats:
		var bid: String = str(sb.get("id", ""))
		if bid.is_empty() or _triggered_beats.has(bid):
			continue
		if px >= float(sb.get("x_trigger", 0.0)):
			_triggered_beats[bid] = true
			var spk: String = str(sb.get("speaker", "Narrator"))
			var ln: String = str(sb.get("line", ""))
			if not ln.is_empty():
				var vo_p: String = str(sb.get("vo_path", ""))
				if not vo_p.is_empty() and not ResourceLoader.exists(vo_p):
					vo_p = ""
				DialogueManager.show_line(spk, ln, vo_p, str(sb.get("mode", "pill")))
			# T-034: generated one-shot stingers for l13/l14/l10 beats were removed; keep dialogue/power/boss hooks active.
			var pwr: String = str(sb.get("unlocks_power", ""))
			if not pwr.is_empty():
				GameManager.set_active_power(StringName(pwr))
				_show_toast("POWER UNLOCKED: " + pwr.replace("_", " ").to_upper(), 2.6)
			if bool(sb.get("triggers_boss", false)) and _boss_node != null and _boss_node.has_method(&"engage"):
				_boss_node.call(&"engage")
				if not _combat_music_on and ResourceLoader.exists(_music_combat):
					_combat_music_on = true
					_combat_calm_timer = 4.0
					AudioManager.play_music(_music_combat, 0.8)
			for fn: Dictionary in _fleeing_npcs:
				if str(fn["beat"]) == bid and not bool(fn["done"]):
					fn["active"] = true
					var fsp: AnimatedSprite3D = fn["sprite"] as AnimatedSprite3D
					if fsp != null and fsp.sprite_frames != null and fsp.sprite_frames.has_animation(&"walk"):
						fsp.play(&"walk")


func get_alive_enemy_count() -> int:
	var alive: int = 0
	for en_raw: Node in enemies_root.get_children():
		var en: Node3D = en_raw as Node3D
		if en == null or not is_instance_valid(en):
			continue
		var eid: String = str(en.get_meta(&"enemy_id", ""))
		if not eid.is_empty() and GameManager.is_enemy_defeated(eid):
			continue
		if "is_dead" in en and bool(en.get("is_dead")):
			continue
		if "is_surrendered" in en and bool(en.get("is_surrendered")):
			continue
		if en != _boss_node and en.global_position.y < kill_y:
			continue
		alive += 1
	return alive


func _has_active_nearby_enemy(radius_m: float = 14.0) -> bool:
	var px: float = player.global_position.x
	for en_raw: Node in enemies_root.get_children():
		var en: Node3D = en_raw as Node3D
		if en == null or not is_instance_valid(en):
			continue
		if "is_dead" in en and bool(en.get("is_dead")):
			continue
		if "is_surrendered" in en and bool(en.get("is_surrendered")):
			continue
		if en != _boss_node and en.global_position.y < kill_y:
			continue
		if en == _boss_node and "is_engaged" in en and bool(en.get("is_engaged")):
			return true
		if absf(en.global_position.x - px) <= radius_m:
			return true
	return false


func _update_combat_music(delta: float) -> void:
	if player == null or not is_instance_valid(player) or player.hp <= 0:
		return
	var in_combat: bool = _has_active_nearby_enemy(14.0)
	if in_combat:
		_combat_calm_timer = 4.0
		if not _combat_music_on and ResourceLoader.exists(_music_combat):
			_combat_music_on = true
			AudioManager.play_music(_music_combat, 0.75)
	elif _combat_music_on:
		_combat_calm_timer = maxf(0.0, _combat_calm_timer - delta)
		if _combat_calm_timer <= 0.0:
			_combat_music_on = false
			if ResourceLoader.exists(_music_explore):
				AudioManager.play_music(_music_explore, 1.1)


func _update_boss_bar() -> void:
	if _boss_node == null or not is_instance_valid(_boss_node) or _boss_defeated:
		hud.hide_boss_bar()
		return
	var is_eng: bool = bool(_boss_node.get("is_engaged")) if "is_engaged" in _boss_node else false
	var is_dead: bool = bool(_boss_node.get("is_dead")) if "is_dead" in _boss_node else false
	var is_surr: bool = bool(_boss_node.get("is_surrendered")) if "is_surrendered" in _boss_node else false
	var near_boss: bool = absf(player.global_position.x - _boss_node.global_position.x) <= 34.0
	if is_eng and near_boss and not is_dead and not is_surr:
		var hp_r: float = float(_boss_node.get("hp")) / maxf(1.0, float(_boss_node.get("max_hp")))
		var pos_r: float = float(_boss_node.get("posture")) / maxf(1.0, float(_boss_node.get("max_posture")))
		var stag: bool = _boss_node.has_method(&"is_staggered_executable") and bool(_boss_node.call(&"is_staggered_executable"))
		hud.show_boss_bar(_boss_title, hp_r, pos_r, stag)
	else:
		hud.hide_boss_bar()


func _refresh_contextual_prompt() -> void:
	var chosen: Dictionary = {}
	if player != null and is_instance_valid(player) and player.is_on_chain():
		chosen = {"kind": &"chain_drop", "label": "DROP CHAIN"}
	else:
		var px: float = player.global_position.x
		for t: Dictionary in _interact_targets:
			if bool(t.get("used", false)):
				continue
			if absf(px - float(t["x"])) <= 3.2:
				chosen = t
				break
		if chosen.is_empty() and player != null and is_instance_valid(player) and player.can_grab_chain():
			chosen = {"kind": &"chain_grab", "label": "GRAB CHAIN"}
	_active_prompt = chosen
	if chosen.is_empty():
		interact_btn.visible = false
	else:
		interact_btn.visible = true
		var touch_on: bool = hud != null and hud.is_touch_hud_active()
		interact_btn.text = ("TAP — " if touch_on else "[E] ") + str(chosen.get("label", "INTERACT"))


func trigger_active_interaction() -> void:
	if _active_prompt.is_empty():
		return
	var kind: StringName = _active_prompt.get("kind", &"") as StringName
	match kind:
		&"lever":
			var lv: LeverMechanism = _active_prompt["node"] as LeverMechanism
			if lv != null:
				lv.pull()
			_active_prompt["used"] = true
		&"puzzle":
			var kit: PuzzleComponentKit = _active_prompt["kit"] as PuzzleComponentKit
			if kit == null or kit.is_solved:
				return
			var req_power: String = str(_active_prompt.get("requires_power", ""))
			if not req_power.is_empty() and String(GameManager.active_power) != req_power:
				AudioManager.play_sfx(&"mind_lie_wrong", 0.04, -6.0)
				_show_toast("SWITCH TO %s [Q] FIRST!" % req_power.replace("_", " ").to_upper(), 2.4)
				return
			var req_key: String = str(_active_prompt.get("requires_key_item", ""))
			if not req_key.is_empty() and not has_key_item(req_key):
				AudioManager.play_sfx(&"mind_lie_wrong", 0.04, -6.0)
				_show_toast("FIND DR. TARIQ'S KEYCARD FIRST!", 2.4)
				return
			open_puzzle_overlay(_active_prompt)
		&"key_item":
			var kid: String = str(_active_prompt.get("id", ""))
			_collected_key_items[kid] = true
			CheckpointManager.set_puzzle_state(level_num, "key_" + kid, true)
			var knode: Node3D = _active_prompt.get("node", null) as Node3D
			if knode != null:
				knode.visible = false
			var tag_n: Label3D = world_root.get_node_or_null(kid + "_Tag") as Label3D
			if tag_n != null:
				tag_n.visible = false
			_show_toast("KEYCARD ACQUIRED", 2.4)
			_active_prompt["used"] = true
		&"shard":
			var rec: Dictionary = _active_prompt["rec"] as Dictionary
			rec["collected"] = true
			_shard_collected = true
			var orb: Node3D = rec["node"] as Node3D
			if orb != null:
				orb.visible = false
			var sh_lbl_hide: Label3D = rec.get("label", null) as Label3D
			if sh_lbl_hide != null:
				sh_lbl_hide.visible = false
			SaveManager.current_data["scarab_shards"] = maxi(int(SaveManager.current_data.get("scarab_shards", 0)), int(rec["shard_num"]))
			SaveManager.save_game(SaveManager.current_data)
			var ols_sh: Node = get_node_or_null("/root/OnlineLeaderboardService")
			if ols_sh != null:
				ols_sh.call(&"notify_shard_collected", level_num)
			_show_toast("HEART SCARAB SHARD %d/4 COLLECTED" % int(rec["shard_num"]), 2.8)
			_active_prompt["used"] = true
		&"oath_stone":
			trigger_oath_stone_echo()
			_active_prompt["used"] = true
		&"mind_room":
			_open_mind_room(_active_prompt["zone"] as StoneRecallZone)
		&"chain_grab":
			if player != null and is_instance_valid(player):
				player.try_grab_overlapping_chain()
				_refresh_contextual_prompt()
		&"chain_drop":
			if player != null and is_instance_valid(player):
				player.request_chain_drop()
				_refresh_contextual_prompt()


func has_key_item(kid: String) -> bool:
	return bool(_collected_key_items.get(kid, false))


func is_puzzle_overlay_open() -> bool:
	return _active_puzzle_overlay != null and is_instance_valid(_active_puzzle_overlay)


func get_active_puzzle_overlay() -> GlyphPuzzleOverlay:
	return _active_puzzle_overlay


func open_puzzle_overlay(prompt_entry: Dictionary) -> GlyphPuzzleOverlay:
	if is_puzzle_overlay_open():
		return _active_puzzle_overlay
	var kit: PuzzleComponentKit = prompt_entry.get("kit", null) as PuzzleComponentKit
	if kit == null or kit.is_solved:
		return null
	var ov := GlyphPuzzleOverlay.new()
	var choices_typed: Array[String] = []
	for c_raw: Variant in prompt_entry.get("choices", []):
		choices_typed.append(str(c_raw))
	ov.setup(kit, str(prompt_entry.get("title", "MECHANISM LOCK")), str(prompt_entry.get("hint", "Select the symbols in order.")), choices_typed)
	ov.closed.connect(func() -> void:
		_active_puzzle_overlay = null
	)
	add_child(ov)
	_active_puzzle_overlay = ov
	return ov


func trigger_oath_stone_echo() -> void:
	if _oath_stone_echoed or not _has_oath_stone:
		return
	_oath_stone_echoed = true
	# D02 MANDATORY RULE: Level 16 Oath Stone echoes exact three-knock rhythm!
	_oath_knock_count = 3
	AudioManager.play_sfx(&"oath_stone_three_knocks", 0.0, 1.5)
	player.add_trauma(0.32)
	var beats: Array = _oath_betrayal_cfg.get("betrayal_beats", [])
	if beats.is_empty():
		DialogueManager.show_line("Narrator", "Three slow knocks echoed straight out of the Oath Stone. The exact rhythm from Pier Nine.", "", "pill")
	else:
		oath_betrayal_beats_recorded = 0
		var last_spk: String = "Narrator"
		var last_ln: String = ""
		var last_vo: String = ""
		for b_raw: Variant in beats:
			if typeof(b_raw) != TYPE_DICTIONARY:
				continue
			var bd: Dictionary = b_raw as Dictionary
			var ev_title: String = str(bd.get("evidence_title", "OATH STONE TRUTH"))
			var b_spk: String = str(bd.get("speaker", "Narrator"))
			var b_ln: String = str(bd.get("line", ""))
			if not b_ln.is_empty():
				GameManager.record_evidence(ev_title, b_ln, "OATH")
				oath_betrayal_beats_recorded += 1
				last_spk = b_spk
				last_ln = b_ln
				last_vo = str(bd.get("vo_path", ""))
		if not last_ln.is_empty():
			DialogueManager.show_line(last_spk, last_ln, last_vo, "pill")
	var seal_cfg: Variant = _oath_betrayal_cfg.get("collapse_seal", null)
	if typeof(seal_cfg) == TYPE_DICTIONARY and not cave_sealed:
		cave_sealed = true
		var sx: float = float((seal_cfg as Dictionary).get("seal_x", 96.0))
		var seal := _add_box("CaveSealBlock", Vector3(sx, 2.2, 0.0), Vector3(2.2, 4.4, 3.8), _mat_wall, 1)
		const BOULDER_TEX := "res://assets/sprites/props/prop_boulder.png"
		if ResourceLoader.exists(BOULDER_TEX):
			for ch_s: Node in seal.get_children():
				if ch_s is MeshInstance3D:
					(ch_s as MeshInstance3D).visible = false
			var b_tex: Texture2D = load(BOULDER_TEX) as Texture2D
			for oy: float in [-1.25, 0.15, 1.35]:
				var rsp_seal := Sprite3D.new()
				rsp_seal.texture = b_tex
				rsp_seal.pixel_size = 0.0085
				rsp_seal.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				rsp_seal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				rsp_seal.shaded = true
				rsp_seal.position = Vector3(0.0, oy, 0.12 if oy < 0.5 else -0.08)
				seal.add_child(rsp_seal)
		CombatTelegraphFX.spawn_death_dust_puff(self, Vector3(sx, 0.6, 0.0))
		_add_sign("CaveSealedSign", "CAVE SEALED", Vector3(sx, 4.8, 0.0), Color(1.0, 0.36, 0.24))
		player.add_trauma(0.55)
		_show_toast(str((seal_cfg as Dictionary).get("toast", "TARIQ SEALED THE CAVE!")), 3.6)
		seal.visible = true
		for rn: Dictionary in _oath_reveal_npcs:
			var rnode: Node3D = rn["node"] as Node3D
			var rsp: AnimatedSprite3D = rn["sprite"] as AnimatedSprite3D
			if rnode != null and is_instance_valid(rnode):
				rnode.visible = true
			if rsp != null and is_instance_valid(rsp):
				rsp.flip_h = (player.global_position.x < rnode.global_position.x)
				if rsp.sprite_frames != null and rsp.sprite_frames.has_animation(&"talk"):
					rsp.play(&"talk")
	else:
		_show_toast("OATH STONE ACTIVATED", 2.8)


func _try_complete_at_exit() -> void:
	if require_boss_for_exit and _boss_node != null and not _boss_defeated:
		_show_toast("Defeat the boss first!", 1.8)
		return
	if require_shard_for_exit and not _shard_collected:
		_show_toast("Collect the Heart Scarab Shard first!", 1.8)
		return
	if require_enemies_cleared_for_exit:
		var rem: int = get_alive_enemy_count()
		if rem > 0:
			_show_toast("CLEAR AREA HOSTILES (%d LEFT)" % rem, 2.0)
			return
	if _has_oath_stone and not _oath_stone_echoed:
		trigger_oath_stone_echo()
	var end_json: String = str(level_data.get("comics", {}).get("ending", ""))
	if not end_json.is_empty() and ResourceLoader.exists(end_json):
		_start_comic_sequence(end_json, &"ending", "FINISH LEVEL %02d" % level_num)
	else:
		complete_level()


func _start_comic_sequence(json_path: String, kind: StringName, cta_txt: String) -> void:
	if _comic_layer != null and is_instance_valid(_comic_layer):
		_comic_layer.queue_free()
	_comic_active = true
	_active_comic_kind = kind
	var ols_cm: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_cm != null:
		ols_cm.call(&"set_pause_reason", "comic", true)
	player.set_physics_process(false)
	_comic_layer = CanvasLayer.new()
	_comic_layer.name = "ComicLayer_" + String(kind)
	_comic_layer.layer = 40
	add_child(_comic_layer)
	_active_comic = COMIC_PLAYER_SCENE.instantiate() as ComicSequencePlayer
	_comic_layer.add_child(_active_comic)
	_active_comic.sequence_finished.connect(_on_comic_finished)
	_active_comic.load_sequence(json_path, {
		"sequence_type": String(kind),
		"final_cta_text": cta_txt,
		"auto_play": true,
		"replay_mode": true,
	})


func skip_active_comic() -> void:
	if _active_comic != null and is_instance_valid(_active_comic):
		_active_comic.skip_sequence()
	elif _comic_active:
		_on_comic_finished(String(_active_comic_kind), false)


func _on_comic_finished(_seq_type: String, _completed: bool) -> void:
	if not _comic_active:
		return
	var kind: StringName = _active_comic_kind
	_comic_active = false
	_active_comic_kind = &""
	var ols_cm2: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_cm2 != null:
		ols_cm2.call(&"set_pause_reason", "comic", false)
	if _comic_layer != null and is_instance_valid(_comic_layer):
		_comic_layer.queue_free()
		_comic_layer = null
		_active_comic = null
	player.set_physics_process(true)
	if kind == &"ending":
		complete_level()


func _on_checkpoint_activated(lvl: int, _cp_id: String, _pos: Vector3, label_txt: String) -> void:
	if lvl == level_num:
		_show_toast(label_txt, 2.6)


func _show_toast(msg: String, dur: float = 2.2) -> void:
	status_label.text = msg
	status_pill.visible = true
	_toast_timer = dur


func _on_pit_fall() -> void:
	_on_player_died("Mind the gap — time your jump, ledge grab, or chain transfer.")


func _on_player_died(killer_tip: String) -> void:
	if _death_shown or level_completed:
		return
	_death_shown = true
	var rem_lives: int = GameManager.consume_life()
	var ols_d: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_d != null:
		ols_d.call(&"notify_player_death", level_num)
		ols_d.call(&"set_pause_reason", "death_screen", true)
	GameManager.last_death_tip = killer_tip
	var ds: DeathScreen = DEATH_SCENE.instantiate() as DeathScreen
	add_child(ds)
	ds.configure_for_lives(rem_lives, GameManager.MAX_LIVES, Callable(self, "respawn_at_active_checkpoint"))


func respawn_at_active_checkpoint() -> void:
	if _trap_controller != null:
		_trap_controller.reset_all()
	_reset_collapsing_wall_panels()
	CheckpointManager.respawn_player(player, level_num, default_spawn, 1.0)
	# Preserve every gate already opened during this level run.
	for gid: String in GameManager.opened_gate_ids:
		if _gates.has(gid):
			_gate_open_state[gid] = true
			var g_open: StaticBody3D = _gates[gid] as StaticBody3D
			if g_open != null:
				g_open.collision_layer = 0
				g_open.position.y = float(_gate_base_y.get(gid, g_open.position.y)) + float(_gate_open_offsets.get(gid, 4.6))
	_death_shown = false
	GameManager.unlock_death_lock()
	var ols_r: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_r != null:
		ols_r.call(&"notify_checkpoint_respawn", level_num)
	_show_toast("RESPAWNED  •  LIVES: %d/%d" % [GameManager.lives, GameManager.MAX_LIVES], 2.2)


func complete_level() -> void:
	if level_completed:
		return
	level_completed = true
	# T-034: finale/complete generated stingers were removed; proceed directly to completion persistence.
	CheckpointManager.clear_level_checkpoints(level_num, false)
	var earned_coins: int = maxi(0, player.gold - SaveManager.get_coins()) if player != null else 0
	var run_rank: String = "S" if (player != null and player.hp >= int(round(player.max_hp * 0.75))) else "A"
	SaveManager.record_level_complete(1, level_num, earned_coins, int(SaveManager.current_data.get("scarab_shards", 0)), GameManager.current_mind_lie_ids, run_rank)
	var ols_c: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_c != null:
		ols_c.call(&"notify_level_completed", level_num, _shard_collected)
	if not is_finale and not next_level_scene.is_empty():
		var nxt_num: int = mini(16, level_num + 1)
		SaveManager.current_data["current_level"] = nxt_num
		SaveManager.current_data["reboot_resume_scene"] = next_level_scene
		SaveManager.save_game(SaveManager.current_data)
	var tw: Tween = create_tween()
	tw.tween_property(fade_rect, "color:a", 0.88, 0.65)
	_build_ending_card()


func _build_ending_card() -> void:
	if _ending_overlay != null:
		return
	var built: Dictionary = EgyptianTempleUI.build_ending_card($LevelUI, "LevelEndingCard", {
		"title": "THE SECOND CROWN" if is_finale else ("LEVEL %02d COMPLETE" % level_num),
		"subtitle": "JASHU: TOMB OF THE ECLIPSE" if is_finale else level_title,
		"body": "THE TRUTH WAS BURIED.\nBUT THE CURSE IS NOT OVER..." if is_finale else str(level_data.get("meta", {}).get("ending_summary", "Provisional playable build — awaiting final script & art pass.")),
		"question": ending_question,
		"epilogue": "SEASON II — FORTY-SEVEN DAYS." if is_finale else "",
		"replay_text": "REPLAY LEVEL %02d" % level_num,
		"next_text": ("CONTINUE TO LEVEL %02d" % (level_num + 1)) if (not is_finale and not next_level_scene.is_empty()) else "",
		"upgrades_btn_name": "UpgradesBtn",
		"menu_btn_name": "MenuBtn",
		"postgame_btn_text": "UNLOCK FIRST ADVENTURE" if is_finale else "",
		"on_postgame": func() -> void:
			AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
			OS.shell_open("https://jashuraj.github.io/the-game/"),
		"on_replay": func() -> void: GameManager.restart_level(),
		"on_next": _on_continue_next_level,
		"on_upgrades": func() -> void:
			if _upgrade_bench == null:
				_upgrade_bench = UPGRADE_BENCH_SCENE.instantiate() as UpgradeBenchUI
				$LevelUI.add_child(_upgrade_bench)
			_upgrade_bench.open_bench(player),
		"on_menu": func() -> void: TransitionManager.transition_to_scene(GameManager.TITLE_SCENE_PATH),
	})
	_ending_overlay = built["root"] as Control
	_next_level_btn = built["next_btn"] as Button


func _on_continue_next_level() -> void:
	if _advancing_to_next or next_level_scene.is_empty():
		return
	_advancing_to_next = true
	if _next_level_btn != null and is_instance_valid(_next_level_btn):
		_next_level_btn.disabled = true
	AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
	TransitionManager.transition_to_scene(next_level_scene)
