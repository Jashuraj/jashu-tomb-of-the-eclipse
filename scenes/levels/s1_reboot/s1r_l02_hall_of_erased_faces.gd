class_name S1RebootL02HallOfErasedFaces
extends Node3D
## Season 1 Reboot — Level 02: Hall of Erased Faces (Cairo Museum & Lower Archive).
## Implements approved Novel Draft 2, Gameplay Design (Part B), and Production Screenplay Draft 1 (Part C).
## Canon locks preserved: Crate 09 sealed (D01), EXACTLY ONE isolated knock on L02 scan (D02),
## incomplete Stone Recall with zero Kareem reveal (D05), zero mummies/supernatural enemies,
## Nour active partner agency, ending "?": "Who wanted this king to be forgotten?".

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const FLANKER_SCENE: PackedScene = preload("res://scenes/enemies/knife_flanker.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const COMIC_PLAYER_SCENE: PackedScene = preload("res://ui/comic_player/comic_sequence_player.tscn")
const UPGRADE_BENCH_SCENE: PackedScene = preload("res://ui/upgrade_bench/upgrade_bench.tscn")

const OPENING_JSON: String = "res://data/season_1_reboot/comics/s1_l02_opening.json"
const MID_RECALL_JSON: String = "res://data/season_1_reboot/comics/s1_l02_stone_recall_mid.json"
const ENDING_JSON: String = "res://data/season_1_reboot/comics/s1_l02_ending.json"
const L02_DATA_JSON: String = "res://data/season_1_reboot/level_02_data.json"

const TEX_MARBLE: String = "res://assets/textures/cairo_museum/tex_museum_marble.png"
const TEX_WALL: String = "res://assets/textures/cairo_museum/tex_museum_wall.png"
const TEX_PILLAR: String = "res://assets/textures/cairo_museum/tex_museum_pillar.png"
const TEX_WOOD_CASE: String = "res://assets/textures/cairo_museum/tex_museum_wood_case.png"
const PROP_STATUE: String = "res://assets/sprites/props/prop_museum_statue_erased.png"
const PROP_RELIEF: String = "res://assets/sprites/props/prop_wall_relief.png"
const PROP_PILLAR: String = "res://assets/sprites/props/prop_stone_pillar.png"
const PROP_CRATE_09: String = "res://assets/sprites/props/prop_crate_09.png"
const PROP_CRATE_WOOD: String = "res://assets/sprites/props/prop_ancient_crate.png"
const PROP_WORKBENCH: String = "res://assets/sprites/props/prop_workbench.png"
const PROP_SCONCE: String = "res://assets/sprites/props/prop_wall_sconce.png"
const PROP_STELA: String = "res://assets/sprites/props/prop_stela.png"
const PROP_IRON_GATE: String = "res://assets/sprites/props/prop_iron_gate_side.png"
const PROP_TOMB_DOOR: String = "res://assets/sprites/props/prop_tomb_door_side.png"
const NOUR_SHEET: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META: String = "res://assets/sprites/npcs/nour_sheet_meta.json"
const NEXT_LEVEL_SCENE: String = "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn"
const FINAL_QUESTION: String = "Who wanted this king to be forgotten?"

const DEFAULT_SPAWN := Vector3(3.0, 0.5, 0.0)
const PUZZLE_ID: String = "l02_symbol_puzzle"
const LIFT_LEVER_ID: String = "l02_lift_lever"
const RETURN_LEVER_ID: String = "l02_return_release"
const KEEPER_CP_ID: String = "l02_keeper_flame"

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

var _mat_marble: StandardMaterial3D = null
var _mat_wall: StandardMaterial3D = null
var _mat_pillar: StandardMaterial3D = null
var _mat_wood: StandardMaterial3D = null
var _mat_steel: StandardMaterial3D = null
var _mat_cable: StandardMaterial3D = null
var _mat_lamp_state: StandardMaterial3D = null
var _mat_relief_glow: StandardMaterial3D = null

var _zone_lights: Array[OmniLight3D] = []
var _light_timer: float = 0.0
var _toast_timer: float = 0.0
var _comic_layer: CanvasLayer = null
var _active_comic: ComicSequencePlayer = null
var _active_comic_kind: StringName = &""
var _comic_active: bool = false
var _ending_overlay: Control = null
var _next_level_btn: Button = null
var _advancing_to_next: bool = false
var _upgrade_bench: UpgradeBenchUI = null
var _trap_controller: TrapSequenceController = null
var _death_shown: bool = false
var _combat_music_on: bool = false

# Level entities & mechanics.
var _lift_platform: MeshInstance3D = null
var _lift_counterweight: MeshInstance3D = null
var _archive_service_gate: StaticBody3D = null
var _obstructing_frame: StaticBody3D = null
var _lift_lever: LeverMechanism = null
var _return_lever: LeverMechanism = null
var _return_storage_gate: StaticBody3D = null
var _sealed_puzzle_wall: StaticBody3D = null
var _puzzle_kit: PuzzleComponentKit = null
var _symbol_mats: Dictionary = {}
var _symbol_meshes: Dictionary = {}
var _keeper_statue: KeeperFlameStatue = null
var _nour_storage: AnimatedSprite3D = null
var _nour_chamber: AnimatedSprite3D = null
var _nour_final: AnimatedSprite3D = null
var _nour_shelf: MeshInstance3D = null
var _crate_09_final: Node3D = null
var _scan_beam: MeshInstance3D = null
var _intruder_return_door: StaticBody3D = null
var _intruders: Array[Node] = []

# Runtime state flags.
var frame_moved: bool = false
var lift_powered: bool = false
var inspected_statue: bool = false
var inspected_nameplate: bool = false
var stone_recall_unlocked: bool = false
var stone_recall_dialogue_done: bool = false
var puzzle_status_label_node: Label3D = null
var sprint_banter_triggered: bool = false
var encounter_started: bool = false
var encounter_remaining: int = 3
var encounter_cleared: bool = false
var nour_register_secured: bool = false
var return_unlocked: bool = false
var final_scan_started: bool = false
var final_scan_done: bool = false
var final_knock_count: int = 0
var level_completed: bool = false
var _active_prompt_id: StringName = &""
var _is_scanning: bool = false


func _ready() -> void:
	set_meta(&"skip_legacy_dressing", true)
	Engine.time_scale = 1.0
	get_tree().paused = false
	GameManager.clear_level_run_state()
	CheckpointManager.clear_level_checkpoints(2, false)
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn"
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "RESTORE POWER TO THE LOWER ARCHIVE")

	hud.bind_player(player)
	hud.set_coins_label_mode(true)
	player.gold = SaveManager.get_coins()
	player.gold_changed.emit(player.gold)
	player.died.connect(_on_player_died)
	EclipseAAATheme.style_primary_button(interact_btn)
	EclipseAAATheme.style_header(status_label, 14, EclipseAAATheme.GOLD_BRIGHT)
	interact_btn.pressed.connect(trigger_active_interaction)
	CheckpointManager.checkpoint_activated.connect(_on_checkpoint_activated)

	_trap_controller = TrapSequenceController.new()
	_trap_controller.name = "TrapSequenceController"
	add_child(_trap_controller)

	_init_materials()
	_build_backdrop()
	_build_zone1_storage_and_maintenance()
	_build_zone2_hall_of_erased_faces()
	_build_zone3_keeper_alcove()
	_build_zone4_ancient_passage_and_sprint()
	_build_zone5_intruder_chamber()
	_build_zone6_return_and_final_scan()
	_build_zone_lights()
	_restore_persisted_state()

	var spawn_info: Dictionary = CheckpointManager.get_latest_spawn(2, DEFAULT_SPAWN, 1)
	player.global_position = spawn_info["pos"] as Vector3
	player.facing = int(spawn_info.get("facing", 1))
	player.velocity = Vector3.ZERO

	AudioManager.play_music(AudioManager.MUSIC_L2_EXPLORE, 0.85)
	AudioManager.stop_all_ambience()
	_start_comic_sequence(OPENING_JSON, &"opening", "START MISSION")


func _exit_tree() -> void:
	if CheckpointManager.checkpoint_activated.is_connected(_on_checkpoint_activated):
		CheckpointManager.checkpoint_activated.disconnect(_on_checkpoint_activated)
	AudioManager.stop_vo()
	Engine.time_scale = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if level_completed or _comic_active:
		return
	if event.is_action_pressed(&"interact") and _active_prompt_id != &"":
		trigger_active_interaction()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
		if _toast_timer <= 0.0:
			status_pill.visible = false
	if level_completed or _death_shown or _comic_active:
		return

	_update_nour_facing()
	_update_zone_triggers()
	_refresh_contextual_prompt()

	_light_timer += delta
	if _light_timer >= 0.1:
		_light_timer = 0.0
		_cull_lights_to_cap(4)

	if player.global_position.y < -6.5:
		_on_pit_fall()


func _on_checkpoint_activated(lvl: int, _cp_id: String, _pos: Vector3, label_txt: String) -> void:
	if lvl == 2:
		_show_toast(label_txt, 2.8)


func _show_toast(msg: String, dur: float = 2.4) -> void:
	status_label.text = msg
	status_pill.visible = true
	_toast_timer = dur


func _init_materials() -> void:
	_mat_marble = _make_mat(TEX_MARBLE, Color(0.42, 0.38, 0.32), 7.2, 0.46)
	_mat_marble.albedo_color = Color(0.58, 0.53, 0.46, 1.0)
	_mat_wall = _make_mat(TEX_WALL, Color(0.24, 0.21, 0.18), 4.2, 0.84)
	_mat_wall.albedo_color = Color(0.48, 0.43, 0.36, 1.0)
	_mat_pillar = _make_mat(TEX_PILLAR, Color(0.36, 0.32, 0.26), 3.4, 0.72)
	_mat_pillar.albedo_color = Color(0.56, 0.50, 0.42, 1.0)
	_mat_wood = _make_mat(TEX_WOOD_CASE, Color(0.34, 0.24, 0.16), 2.8, 0.74)
	_mat_wood.albedo_color = Color(0.68, 0.56, 0.44, 1.0)

	_mat_steel = StandardMaterial3D.new()
	_mat_steel.albedo_color = Color(0.24, 0.27, 0.31, 1.0)
	_mat_steel.metallic = 0.58
	_mat_steel.roughness = 0.46

	_mat_cable = StandardMaterial3D.new()
	_mat_cable.albedo_color = Color(0.75, 0.24, 0.16, 1.0)
	_mat_cable.emission_enabled = true
	_mat_cable.emission = Color(0.88, 0.22, 0.12)
	_mat_cable.emission_energy_multiplier = 0.5

	_mat_lamp_state = StandardMaterial3D.new()
	_mat_lamp_state.albedo_color = Color(0.95, 0.20, 0.14, 1.0)
	_mat_lamp_state.emission_enabled = true
	_mat_lamp_state.emission = Color(0.95, 0.20, 0.14)
	_mat_lamp_state.emission_energy_multiplier = 1.6

	_mat_relief_glow = StandardMaterial3D.new()
	_mat_relief_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_relief_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_relief_glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat_relief_glow.albedo_color = Color(0.35, 0.88, 0.96, 0.45)


func _make_mat(path: String, fallback: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = rough
	m.metallic = 0.08
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path) as Texture2D
		m.albedo_color = Color.WHITE
		m.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		m.uv1_scale = Vector3(inv, inv, inv)
	else:
		m.albedo_color = fallback
	return m


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"museum", player, "res://assets/textures/backgrounds/bg_l2_cairo_museum.png")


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


func _add_mesh(node_name: String, pos: Vector3, sz: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	world_root.add_child(mi)
	return mi


func _add_prop(node_name: String, path: String, pos: Vector3, pixel_size: float, tint: Color = Color.WHITE) -> Sprite3D:
	if not ResourceLoader.exists(path):
		return null
	var sp := Sprite3D.new()
	sp.name = node_name
	sp.texture = load(path) as Texture2D
	sp.pixel_size = pixel_size
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.modulate = tint
	sp.position = pos
	world_root.add_child(sp)
	return sp


func _add_sign(node_name: String, text_val: String, pos: Vector3, col: Color, px_sz: float = 0.0056) -> Label3D:
	var lbl := Label3D.new()
	lbl.name = node_name
	lbl.text = text_val
	lbl.position = pos
	lbl.font_size = 28
	lbl.pixel_size = px_sz
	EclipseAAATheme.style_label_3d(lbl, false, col)
	world_root.add_child(lbl)
	return lbl


func _spawn_coin(n: String, pid: String, pos: Vector3, value: int = 10) -> void:
	var c := CoinPickup.new()
	c.name = n
	c.pickup_id = pid
	c.coin_value = value
	c.position = pos
	interactables_root.add_child(c)


func _spawn_cache_chest(n: String, pid: String, pos: Vector3, coins: int, ammo: int = 8, heal: int = 20) -> void:
	var ch := LootChest.new()
	ch.name = n
	ch.pickup_id = pid
	ch.position = pos
	ch.gold_reward = coins
	ch.ammo_reward = ammo
	ch.heal_reward = heal
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.4, 1.4, 2.0)
	cs.shape = sh
	ch.add_child(cs)
	const CHEST_TEX := "res://assets/sprites/props/prop_loot_chest.png"
	if ResourceLoader.exists(CHEST_TEX):
		var csp := Sprite3D.new()
		csp.texture = load(CHEST_TEX) as Texture2D
		csp.pixel_size = 0.0028
		csp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		csp.position = Vector3(0.0, 0.22, -0.15)
		ch.add_child(csp)
	interactables_root.add_child(ch)


func _build_nour_sprite(node_name: String, pos: Vector3) -> AnimatedSprite3D:
	var sp := AnimatedSprite3D.new()
	sp.name = node_name
	sp.position = pos
	sp.pixel_size = 0.0076
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var sf := SpriteFrames.new()
	if ResourceLoader.exists(NOUR_SHEET) and FileAccess.file_exists(NOUR_META):
		var tex: Texture2D = load(NOUR_SHEET) as Texture2D
		var f: FileAccess = FileAccess.open(NOUR_META, FileAccess.READ)
		var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
		if f != null:
			f.close()
		if typeof(parsed) == TYPE_DICTIONARY and tex != null:
			var cell: int = int((parsed as Dictionary).get("cell_size", 256))
			var anims: Dictionary = (parsed as Dictionary).get("animations", {})
			for aname: String in ["nour_idle", "nour_talk"]:
				if not anims.has(aname):
					continue
				sf.add_animation(StringName(aname))
				sf.set_animation_speed(StringName(aname), 4.0)
				sf.set_animation_loop(StringName(aname), true)
				for pair: Variant in anims[aname].get("frames", []):
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2(int(pair[0]) * cell, int(pair[1]) * cell, cell, cell)
					sf.add_frame(StringName(aname), at)
	sp.sprite_frames = sf
	if sf.has_animation(&"nour_idle"):
		sp.play(&"nour_idle")
	npcs_root.add_child(sp)
	return sp


func _build_crate_09(node_name: String, pos: Vector3) -> Node3D:
	var grp := Node3D.new()
	grp.name = node_name
	grp.position = pos
	var sp := Sprite3D.new()
	sp.name = "IronBoxSprite"
	if ResourceLoader.exists(PROP_CRATE_09):
		sp.texture = load(PROP_CRATE_09) as Texture2D
	sp.pixel_size = 0.00188
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	grp.add_child(sp)
	var plate := Label3D.new()
	plate.name = "Crate09Plate"
	plate.text = "CRATE 09"
	plate.font_size = 18
	plate.pixel_size = 0.0026
	plate.position = Vector3(-0.22, 0.10, 0.12)
	plate.rotation_degrees = Vector3(0.0, 16.0, -3.0)
	plate.modulate = Color(0.95, 0.92, 0.84, 1.0)
	plate.outline_size = 4
	plate.outline_modulate = Color(0.03, 0.04, 0.06, 1.0)
	grp.add_child(plate)
	interactables_root.add_child(grp)
	return grp


func _build_zone1_storage_and_maintenance() -> void:
	# Invisible outer boundaries.
	var l_bnd := _add_box("LeftBound", Vector3(-3.8, 3.5, 0.0), Vector3(0.6, 9.0, 4.0), _mat_steel)
	var r_bnd := _add_box("RightBound", Vector3(254.0, 3.5, 0.0), Vector3(0.6, 9.0, 4.0), _mat_steel)
	for bn: StaticBody3D in [l_bnd, r_bnd]:
		for ch: Node in bn.get_children():
			if ch is MeshInstance3D:
				(ch as MeshInstance3D).visible = false

	# Solid Storage Wing & Maintenance Room floor (X = -4..36 m) with low wainscot so museum arches breathe!
	_add_box("StorageFloor", Vector3(16.0, -0.5, 0.0), Vector3(40.0, 1.0, 4.2), _mat_marble)
	_add_box("StorageFoundation", Vector3(16.0, -2.5, -0.3), Vector3(40.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("StorageBackWall", Vector3(16.0, 0.75, -2.0), Vector3(40.0, 1.5, 0.5), _mat_wall, 0)
	_add_prop("StartSconce", PROP_SCONCE, Vector3(6.5, 2.7, -1.62), 0.0022)
	_add_prop("MaintSconce", PROP_SCONCE, Vector3(22.5, 2.7, -1.62), 0.0022)
	_add_prop("StorageWorkbench", PROP_WORKBENCH, Vector3(11.0, 0.65, -1.3), 0.0028)

	# Sealed Crate 09 grounded cleanly on marble floor behind low museum brass stanchion rail.
	_build_crate_09("Crate09StorageHero", Vector3(5.6, 0.36, -0.45))
	_add_mesh("StanchionBar", Vector3(5.6, 0.36, 0.20), Vector3(2.2, 0.05, 0.05), _mat_steel)
	_add_mesh("StanchionPostL", Vector3(4.5, 0.18, 0.20), Vector3(0.06, 0.36, 0.06), _mat_steel)
	_add_mesh("StanchionPostR", Vector3(6.7, 0.18, 0.20), Vector3(0.06, 0.36, 0.06), _mat_steel)
	_add_sign("CrateSign", "CRATE 09 — SEALED", Vector3(5.6, 1.55, -0.4), Color(0.95, 0.84, 0.44), 0.0046)
	_nour_storage = _build_nour_sprite("NourStorage", Vector3(8.6, 0.96, -0.35))

	# Inactive lower archive lift + counterweight + status lamp + damaged cable.
	_add_box("LiftShaftBack", Vector3(16.5, 2.9, -1.65), Vector3(3.4, 6.0, 0.35), _mat_steel, 0)
	_lift_platform = _add_mesh("ArchiveLiftPlatform", Vector3(16.5, 0.35, -0.85), Vector3(2.8, 0.35, 1.2), _mat_steel)
	_lift_counterweight = _add_mesh("LiftCounterweight", Vector3(18.3, 3.6, -1.1), Vector3(0.55, 1.1, 0.55), _mat_steel)
	_add_mesh("LiftLampHousing", Vector3(14.5, 2.1, -1.55), Vector3(0.32, 0.52, 0.25), _mat_steel)
	_add_mesh("LiftStatusLamp", Vector3(14.5, 2.1, -1.38), Vector3(0.18, 0.18, 0.08), _mat_lamp_state)
	_add_sign("LiftSign", "LOWER ARCHIVE LIFT", Vector3(16.5, 3.6, -1.2), Color(0.90, 0.82, 0.62), 0.0048)

	# Visible damaged power cable leading straight from lift to maintenance junction & lever.
	_add_mesh("PowerCableH", Vector3(23.0, 0.22, -1.62), Vector3(13.0, 0.12, 0.10), _mat_cable)
	_add_mesh("PowerCableUp", Vector3(29.5, 0.92, -1.62), Vector3(0.12, 1.4, 0.10), _mat_cable)

	# Obstructing fallen metal frame blocking lever reach until moved!
	_obstructing_frame = _add_box("ObstructingFrame", Vector3(26.6, 0.95, 0.0), Vector3(1.15, 1.85, 1.6), _mat_steel, 1)
	_add_sign("FrameHint", "MAINTENANCE", Vector3(26.6, 2.55, -0.8), Color(0.95, 0.78, 0.42), 0.0046)

	# Physical Lift Lever (LeverMechanism).
	_lift_lever = LeverMechanism.new()
	_lift_lever.name = "LiftPowerLever"
	_lift_lever.level_id = 2
	_lift_lever.lever_id = LIFT_LEVER_ID
	_lift_lever.mode = LeverMechanism.LeverMode.PULL_ONCE
	_lift_lever.position = Vector3(29.5, 0.0, -0.35)
	_lift_lever.persist_state = true
	_archive_service_gate = _add_box("ArchiveServiceGate", Vector3(33.5, 1.9, 0.0), Vector3(0.45, 3.8, 3.8), _mat_steel, 1)
	var gate_sp := _add_prop("ArchiveGateSp", PROP_IRON_GATE, Vector3(33.5, 1.9, 0.0), 0.0068)
	if gate_sp != null:
		gate_sp.reparent(_archive_service_gate, true)
	for gc: Node in _archive_service_gate.get_children():
		if gc is MeshInstance3D:
			(gc as MeshInstance3D).visible = false
	_lift_lever.linked_targets = [_archive_service_gate]
	_lift_lever.gate_open_offset_y = 4.5
	_lift_lever.lever_changed.connect(func(_id: String, state_idx: int) -> void:
		if state_idx >= 1:
			_on_lift_powered(true)
	)
	interactables_root.add_child(_lift_lever)

	# Main route coins (3 x 10 = 30).
	for i: int in 3:
		_spawn_coin("CoinZ1_%02d" % (i + 1), "s1r_l02_main_%02d" % (i + 1), Vector3(12.5 + float(i) * 4.5, 0.95, 0.0), 10)


func _build_zone2_hall_of_erased_faces() -> void:
	# Quiet museum archive stone floor (X = 36..109 m) — low dado wall keeps painted arches visible!
	_add_box("GalleryFloor", Vector3(72.5, -0.5, 0.0), Vector3(73.0, 1.0, 4.2), _mat_marble)
	_add_box("GalleryFoundation", Vector3(72.5, -2.5, -0.3), Vector3(73.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("GalleryBackWall", Vector3(72.5, 0.75, -2.0), Vector3(73.0, 1.5, 0.5), _mat_wall, 0)

	# Environmental pillars, sconces, and damaged royal statues (art already depicts erased faces!).
	for px: float in [40.0, 52.0, 66.0, 84.0, 96.0]:
		_add_prop("GalleryPillar_%.0f" % px, PROP_PILLAR, Vector3(px, 2.25, -1.65), 0.0068)
		_add_prop("GallerySconce_%.0f" % px, PROP_SCONCE, Vector3(px + 2.5, 2.75, -1.62), 0.0022)

	for si: int in 2:
		var sx: float = 44.0 + float(si) * 6.0
		_add_prop("ErasedStatue_%d" % (si + 1), PROP_STATUE, Vector3(sx, 2.12, -1.25), 0.0056)
		# Empty chiselled stone name plate at statue plinth base.
		_add_mesh("EmptyNamePlate_%d" % (si + 1), Vector3(sx, 0.16, -1.04), Vector3(0.92, 0.24, 0.10), _mat_pillar)
	_add_sign("HallTitle", "HALL OF ERASED FACES", Vector3(47.0, 3.65, -1.2), Color(0.95, 0.84, 0.44), 0.0054)

	# Preserved authored WallRun surface (X = 55..65 m) with chalk line.
	var wr_wall := _add_box("GalleryWallRun", Vector3(60.0, 2.35, -1.0), Vector3(10.0, 3.6, 0.42), _mat_pillar, 32)
	var wr_zone := WallRunZone.new()
	wr_zone.name = "GalleryWallRunZone"
	wr_zone.position = Vector3(60.0, 2.3, -0.45)
	var wr_cs := CollisionShape3D.new()
	var wr_sh := BoxShape3D.new()
	wr_sh.size = Vector3(10.0, 3.2, 1.4)
	wr_cs.shape = wr_sh
	wr_zone.add_child(wr_cs)
	world_root.add_child(wr_zone)
	var chalk_mat := StandardMaterial3D.new()
	chalk_mat.albedo_color = Color(0.88, 0.80, 0.52)
	var scuff := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(9.4, 0.12, 0.06)
	scuff.mesh = sm
	scuff.material_override = chalk_mat
	scuff.position = Vector3(0.0, 0.18, 0.24)
	wr_wall.add_child(scuff)

	# Optional elevated ClimbableLedge + ChainTraversal route with extra coins & cache chest.
	var opt_plat := _add_box("GalleryHighShelf", Vector3(75.5, 2.45, -0.38), Vector3(7.4, 0.40, 1.25), _mat_steel, 1)
	_add_box("HighShelfLegL", Vector3(72.3, 1.12, -0.88), Vector3(0.28, 2.26, 0.28), _mat_steel, 0)
	_add_box("HighShelfLegR", Vector3(78.7, 1.12, -0.88), Vector3(0.28, 2.26, 0.28), _mat_steel, 0)
	_add_box("HighChainPost", Vector3(70.5, 3.05, -0.92), Vector3(0.28, 6.1, 0.28), _mat_steel, 0)
	_add_box("HighChainBoom", Vector3(71.0, 6.0, -0.45), Vector3(1.6, 0.26, 0.95), _mat_steel, 0)
	var opt_ledge := ClimbableLedge.new()
	opt_ledge.name = "GalleryOptionalLedge"
	opt_ledge.ledge_id = "l02_gallery_opt_ledge"
	opt_ledge.position = Vector3(75.5, 2.65, 0.0)
	opt_ledge.width_m = 7.4
	opt_ledge.marker_z_offset = 0.28
	opt_ledge.hang_visual_z_offset = 0.44
	opt_ledge.platform_body = opt_plat
	var opt_chain := ChainTraversal.new()
	opt_chain.name = "GalleryOptionalChain"
	opt_chain.position = Vector3(71.2, 5.9, 0.0)
	opt_chain.variant = ChainTraversal.ChainVariant.VERTICAL
	opt_chain.length_m = 4.0
	interactables_root.add_child(opt_ledge)
	interactables_root.add_child(opt_chain)
	opt_ledge.connected_chain = opt_chain
	opt_chain.connected_ledge = opt_ledge
	for oi: int in 4:
		_spawn_coin("CoinOpt_%02d" % (oi + 1), "s1r_l02_opt_%02d" % (oi + 1), Vector3(73.2 + float(oi) * 1.4, 3.45, 0.0), 10)
	_spawn_cache_chest("GalleryOptChest", "s1r_l02_chest_gallery", Vector3(78.3, 3.10, 0.0), 30, 8, 20)

	# Main gallery coins (4 x 10 = 40).
	for mi: int in 4:
		_spawn_coin("CoinMain_%02d" % (mi + 4), "s1r_l02_main_%02d" % (mi + 4), Vector3(38.5 + float(mi) * 11.5, 0.95, 0.0), 10)

	# Royal Relief (Stone Recall unlock trigger).
	_add_prop("RoyalRelief", PROP_RELIEF, Vector3(90.5, 2.05, -1.55), 0.0068)
	var cue := MeshInstance3D.new()
	cue.name = "StoneRecallCue"
	var cm := SphereMesh.new()
	cm.radius = 0.22
	cm.height = 0.44
	cue.mesh = cm
	cue.material_override = _mat_relief_glow
	cue.position = Vector3(90.5, 1.55, -1.30)
	world_root.add_child(cue)
	_add_sign("ReliefSign", "ROYAL RELIEF", Vector3(90.5, 3.55, -1.3), Color(0.45, 0.90, 0.98), 0.0048)

	# Environmental clue tablets teaching exact symbol sequence: CROWN -> CHISEL -> EMPTY FACE.
	_add_prop("ClueStela", PROP_STELA, Vector3(94.2, 1.45, -1.55), 0.0038)
	_add_sign("PuzzleClue", "ORDER: I. CROWN  ->  II. CHISEL  ->  III. EMPTY FACE", Vector3(100.8, 3.65, -1.4), Color(0.95, 0.84, 0.44), 0.0048)
	puzzle_status_label_node = _add_sign("PuzzleStatus", "STEP: 0 / 3", Vector3(100.8, 3.12, -1.4), Color(0.84, 0.86, 0.90), 0.0046)

	# Three-symbol puzzle backed by PuzzleComponentKit.
	_sealed_puzzle_wall = _add_box("SealedPuzzleWall", Vector3(106.5, 2.2, 0.0), Vector3(0.75, 4.4, 3.8), _mat_pillar, 1)
	var door_sp := _add_prop("SealedWallSp", PROP_TOMB_DOOR, Vector3(106.5, 1.82, 0.0), 0.0072)
	if door_sp != null:
		door_sp.reparent(_sealed_puzzle_wall, true)
	for sc: Node in _sealed_puzzle_wall.get_children():
		if sc is MeshInstance3D:
			(sc as MeshInstance3D).visible = false

	_puzzle_kit = PuzzleComponentKit.new()
	_puzzle_kit.name = "ThreeSymbolPuzzleKit"
	_puzzle_kit.level_id = 2
	_puzzle_kit.puzzle_id = PUZZLE_ID
	_puzzle_kit.required_sequence = ["crown", "chisel", "empty_face"]
	_puzzle_kit.order_sensitive = true
	_puzzle_kit.persist_solved = true
	_puzzle_kit.linked_gates = [_sealed_puzzle_wall]
	add_child(_puzzle_kit)
	_puzzle_kit.step_accepted.connect(_on_puzzle_step_accepted)
	_puzzle_kit.step_rejected.connect(_on_puzzle_step_rejected)
	_puzzle_kit.puzzle_reset.connect(_on_puzzle_reset)
	_puzzle_kit.puzzle_solved.connect(_on_puzzle_solved)

	# Physical Reset pedestal + 3 Symbol pedestal dials with rich dark bronze & Roman-numeral glyphs.
	_build_symbol_pedestal("reset", "RESET", "R", 95.8, Color(0.36, 0.18, 0.15))
	_build_symbol_pedestal("crown", "CROWN", "I", 98.2, Color(0.38, 0.30, 0.14))
	_build_symbol_pedestal("chisel", "CHISEL", "II", 100.8, Color(0.20, 0.24, 0.28))
	_build_symbol_pedestal("empty_face", "EMPTY FACE", "III", 103.4, Color(0.22, 0.20, 0.18))

	# One-time puzzle reward cache behind sealed wall!
	_spawn_cache_chest("PuzzleCoinCache", "s1r_l02_cache_puzzle", Vector3(108.4, 0.50, -0.2), 40, 10, 20)


func _build_symbol_pedestal(sym_id: String, label_txt: String, glyph_txt: String, x_pos: float, col: Color) -> void:
	_add_box("PedestalBase_" + sym_id, Vector3(x_pos, 0.55, -0.85), Vector3(0.95, 1.1, 0.85), _mat_pillar, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.metallic = 0.45
	mat.roughness = 0.38
	var dial := MeshInstance3D.new()
	dial.name = "Dial_" + sym_id
	dial.position = Vector3(x_pos, 1.38, -0.85)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.36
	cyl.bottom_radius = 0.36
	cyl.height = 0.22
	dial.mesh = cyl
	dial.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	dial.material_override = mat
	world_root.add_child(dial)
	var glyph := Label3D.new()
	glyph.text = glyph_txt
	glyph.font_size = 42
	glyph.pixel_size = 0.0085
	glyph.position = Vector3(x_pos, 1.38, -0.71)
	glyph.modulate = Color(0.96, 0.84, 0.46)
	glyph.outline_size = 6
	glyph.outline_modulate = Color(0.03, 0.03, 0.04, 1.0)
	world_root.add_child(glyph)
	_symbol_mats[sym_id] = mat
	_symbol_meshes[sym_id] = dial
	_add_sign("PedLbl_" + sym_id, label_txt, Vector3(x_pos, 2.02, -0.85), Color(0.95, 0.90, 0.78), 0.0044)


func _build_zone3_keeper_alcove() -> void:
	# Safe alcove (zero enemies, zero traps) from X = 109..125 m.
	_add_box("AlcoveFloor", Vector3(117.0, -0.5, 0.0), Vector3(16.0, 1.0, 4.2), _mat_marble)
	_add_box("AlcoveFoundation", Vector3(117.0, -2.5, -0.3), Vector3(16.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("AlcoveBackWall", Vector3(117.0, 0.75, -2.0), Vector3(16.0, 1.5, 0.5), _mat_wall, 0)
	_keeper_statue = KeeperFlameStatue.new()
	_keeper_statue.name = "KeeperFlameAlcove"
	_keeper_statue.level_id = 2
	_keeper_statue.checkpoint_id = KEEPER_CP_ID
	_keeper_statue.skin = KeeperFlameStatue.CheckpointSkin.MUSEUM_STATUE
	_keeper_statue.position = Vector3(116.5, 0.0, -0.35)
	_keeper_statue.respawn_offset = Vector3(-1.4, 0.5, 0.0)
	_keeper_statue.safe_facing = 1
	_keeper_statue.hud_label_override = "CHECKPOINT ACTIVATED"
	interactables_root.add_child(_keeper_statue)


func _build_zone4_ancient_passage_and_sprint() -> void:
	# Safe observation landing + pop-up spikes corridor (X = 125..152 m).
	_add_box("PassageFloor", Vector3(138.5, -0.5, 0.0), Vector3(27.0, 1.0, 4.2), _mat_pillar)
	_add_box("PassageFoundation", Vector3(138.5, -2.5, -0.3), Vector3(27.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("PassageBackWall", Vector3(138.5, 0.75, -2.0), Vector3(27.0, 1.5, 0.5), _mat_wall, 0)
	_add_sign("TrapSign", "WATCH THE FLOOR GRATES", Vector3(129.0, 2.9, -1.2), Color(0.96, 0.72, 0.36), 0.0046)

	var spike_xs: Array[float] = [134.5, 140.5, 146.5]
	for i: int in spike_xs.size():
		var sp := FloorSpikeTrap.new()
		sp.name = "SpikeGrate_%d" % (i + 1)
		sp.position = Vector3(spike_xs[i], 0.0, 0.0)
		sp.width_m = 2.6
		sp.retracted_sec = 1.65
		sp.warning_sec = 0.65
		sp.extended_sec = 1.00
		sp.phase_offset_sec = float(i) * 0.75
		sp.damage = 18
		interactables_root.add_child(sp)
		_trap_controller.register_trap(sp)

	# Overhead chain above the final spike grate for alternate swing crossing.
	_add_box("SpikeChainPost", Vector3(146.5, 3.05, -1.0), Vector3(0.28, 6.1, 0.28), _mat_steel, 0)
	_add_box("SpikeChainBoom", Vector3(146.5, 5.95, -0.45), Vector3(1.1, 0.25, 1.0), _mat_steel, 0)
	var sp_chain := ChainTraversal.new()
	sp_chain.name = "SpikeSwingChain"
	sp_chain.position = Vector3(146.5, 5.8, 0.0)
	sp_chain.variant = ChainTraversal.ChainVariant.HANGING_SWING
	sp_chain.length_m = 3.2
	interactables_root.add_child(sp_chain)

	# Trap Section B — Unstable Floor Sprint -> LedgeGrip -> Shimmy -> Pull-Up -> ChainTraversal -> Safe Landing!
	for ui: int in 3:
		var seg := CrumblingSlab.new()
		seg.name = "UnstableTile_%d" % (ui + 1)
		seg.position = Vector3(153.5 + float(ui) * 3.0, -0.325, 0.0)
		seg.size_m = Vector3(3.0, 0.65, 3.6)
		seg.crumble_delay_sec = 0.78
		seg.auto_reform = false
		seg.visual_skin = &"stone"
		world_root.add_child(seg)
		_trap_controller.register_unstable_segment(seg)

	# First broken gap (161.0..164.6 = 3.6 m fair jump) -> marked ClimbableLedge platform (164.6..171.0, top Y=2.15).
	var esc_plat := _add_box("L02EscapePlat", Vector3(167.8, 1.95, -0.38), Vector3(6.4, 0.40, 1.25), _mat_steel, 1)
	_add_box("EscLegL", Vector3(165.1, -1.6, -0.88), Vector3(0.30, 6.8, 0.30), _mat_steel, 0)
	_add_box("EscLegR", Vector3(170.5, -1.6, -0.88), Vector3(0.30, 6.8, 0.30), _mat_steel, 0)
	var esc_ledge := ClimbableLedge.new()
	esc_ledge.name = "L02EscapeLedge"
	esc_ledge.ledge_id = "l02_escape_ledge"
	esc_ledge.position = Vector3(167.8, 2.15, 0.0)
	esc_ledge.width_m = 6.4
	esc_ledge.marker_z_offset = 0.28
	esc_ledge.hang_visual_z_offset = 0.44
	esc_ledge.platform_body = esc_plat
	interactables_root.add_child(esc_ledge)

	# Linked ChainTraversal crossing final gap (171.0..176.5) onto safe landing.
	_add_box("EscChainPost", Vector3(173.8, 1.0, -0.95), Vector3(0.30, 9.8, 0.30), _mat_steel, 0)
	_add_box("EscChainBoom", Vector3(173.1, 5.8, -0.45), Vector3(1.8, 0.28, 0.95), _mat_steel, 0)
	var esc_chain := ChainTraversal.new()
	esc_chain.name = "L02EscapeChain"
	esc_chain.position = Vector3(172.6, 5.7, 0.0)
	esc_chain.variant = ChainTraversal.ChainVariant.HANGING_SWING
	esc_chain.length_m = 3.8
	interactables_root.add_child(esc_chain)
	esc_ledge.connected_chain = esc_chain
	esc_chain.connected_ledge = esc_ledge

	# Safe landing bridge before intruder chamber (X = 176.5..188.0).
	_add_box("SprintLanding", Vector3(182.25, -0.5, 0.0), Vector3(11.5, 1.0, 4.2), _mat_pillar)
	_add_box("SprintLandingBase", Vector3(182.25, -2.5, -0.3), Vector3(11.5, 3.0, 3.8), _mat_wall, 0)


func _build_zone5_intruder_chamber() -> void:
	# Record Storage Chamber (X = 188..224 m) — 3 unnamed human intruders, ZERO named faction or supernatural enemy.
	_add_box("ChamberFloor", Vector3(206.0, -0.5, 0.0), Vector3(36.0, 1.0, 4.2), _mat_marble)
	_add_box("ChamberFoundation", Vector3(206.0, -2.5, -0.3), Vector3(36.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("ChamberBackWall", Vector3(206.0, 0.75, -2.0), Vector3(36.0, 1.5, 0.5), _mat_wall, 0)
	_add_prop("ChamberToolbench", PROP_WORKBENCH, Vector3(191.5, 0.65, -1.25), 0.0028)
	_add_prop("ChamberCrateL", PROP_CRATE_WOOD, Vector3(194.0, 0.55, -1.35), 0.0020)

	# Surviving stone register pedestal + Nour actively securing it!
	_add_box("RegisterPedestal", Vector3(204.5, 0.55, -0.75), Vector3(1.2, 1.1, 0.8), _mat_pillar, 0)
	_add_mesh("StoneRegisterTablet", Vector3(204.5, 1.32, -0.75), Vector3(0.85, 0.45, 0.14), _mat_wood)
	_add_sign("RegisterSign", "STONE REGISTER", Vector3(204.5, 2.05, -0.8), Color(0.95, 0.84, 0.44), 0.0044)
	_nour_chamber = _build_nour_sprite("NourChamber", Vector3(203.1, 0.96, -0.45))
	_nour_shelf = _add_mesh("NourProtectiveShelf", Vector3(201.5, 0.95, -0.85), Vector3(0.35, 1.9, 1.2), _mat_wood)

	# Grounded Layer 2 stone balcony for the human firearm intruder.
	_add_box("IntruderBalcony", Vector3(212.0, 1.8, -4.0), Vector3(6.2, 0.40, 2.2), _mat_pillar, 1)
	_add_box("BalconyLegL", Vector3(209.4, -0.1, -4.0), Vector3(0.38, 3.8, 0.38), _mat_pillar, 0)
	_add_box("BalconyLegR", Vector3(214.6, -0.1, -4.0), Vector3(0.38, 3.8, 0.38), _mat_pillar, 0)

	# Encounter coins (3 x 10 = 30).
	for ei: int in 3:
		_spawn_coin("CoinEnc_%02d" % (ei + 1), "s1r_l02_enc_%02d" % (ei + 1), Vector3(196.0 + float(ei) * 8.5, 0.95, 0.0), 10)

	# Spawn 3 unidentified human intruders using existing AI classes.
	var i1: SmugglerMelee = SMUGGLER_SCENE.instantiate() as SmugglerMelee
	i1.name = "Intruder_Melee_1"
	i1.position = Vector3(197.0, 0.12, 0.0)
	i1.max_hp = 75
	enemies_root.add_child(i1)
	i1.defeated.connect(func(_g: int, _a: int) -> void: _on_intruder_down("L02_Intruder_Melee_1"))
	_intruders.append(i1)

	var i2: KnifeFlanker = FLANKER_SCENE.instantiate() as KnifeFlanker
	i2.name = "Intruder_Flanker_2"
	i2.position = Vector3(209.5, 0.12, 0.0)
	i2.max_hp = 65
	enemies_root.add_child(i2)
	i2.defeated.connect(func(_g: int, _a: int) -> void: _on_intruder_down("L02_Intruder_Flanker_2"))
	_intruders.append(i2)

	var i3: IronWingRifle = RIFLE_SCENE.instantiate() as IronWingRifle
	i3.name = "Intruder_Rifle_3"
	i3.position = Vector3(212.0, 2.02, -4.0)
	enemies_root.add_child(i3)
	i3.defeated.connect(func(_g: int, _a: int) -> void: _on_intruder_down("L02_Intruder_Rifle_3"))
	_intruders.append(i3)

	_intruder_return_door = _add_box("ReturnServiceDoor", Vector3(221.5, 1.9, 0.0), Vector3(0.45, 3.8, 3.8), _mat_steel, 1)
	var rd_sp := _add_prop("ReturnDoorSp", PROP_IRON_GATE, Vector3(221.5, 1.9, 0.0), 0.0068)
	if rd_sp != null:
		rd_sp.reparent(_intruder_return_door, true)
	for rc: Node in _intruder_return_door.get_children():
		if rc is MeshInstance3D:
			(rc as MeshInstance3D).visible = false


func _build_zone6_return_and_final_scan() -> void:
	# Playable service stair route + manual release door (X = 222..253 m) — zero teleportation!
	_add_box("ReturnFloor", Vector3(237.5, -0.5, 0.0), Vector3(31.0, 1.0, 4.2), _mat_marble)
	_add_box("ReturnFoundation", Vector3(237.5, -2.5, -0.3), Vector3(31.0, 3.0, 3.8), _mat_wall, 0)
	_add_box("ReturnBackWall", Vector3(237.5, 0.75, -2.0), Vector3(31.0, 1.5, 0.5), _mat_wall, 0)

	# Physical service stairs steps rising slightly along the return corridor.
	for st: int in 4:
		_add_box("ServiceStep_%d" % (st + 1), Vector3(224.5 + float(st) * 1.4, 0.25 * float(st + 1) - 0.125, 0.0), Vector3(1.3, 0.25 * float(st + 1), 3.6), _mat_pillar)
	_add_box("ServiceLanding", Vector3(232.0, 0.5, 0.0), Vector3(4.0, 1.0, 3.8), _mat_pillar)

	_return_storage_gate = _add_box("StorageReturnGate", Vector3(237.5, 1.9, 0.0), Vector3(0.45, 3.8, 3.8), _mat_steel, 1)
	var sg_sp := _add_prop("StorageGateSp", PROP_IRON_GATE, Vector3(237.5, 1.9, 0.0), 0.0068)
	if sg_sp != null:
		sg_sp.reparent(_return_storage_gate, true)
	for sgc: Node in _return_storage_gate.get_children():
		if sgc is MeshInstance3D:
			(sgc as MeshInstance3D).visible = false

	_return_lever = LeverMechanism.new()
	_return_lever.name = "ReturnReleaseLever"
	_return_lever.level_id = 2
	_return_lever.lever_id = RETURN_LEVER_ID
	_return_lever.mode = LeverMechanism.LeverMode.PULL_ONCE
	_return_lever.position = Vector3(234.5, 0.0, -0.35)
	_return_lever.persist_state = true
	_return_lever.linked_targets = [_return_storage_gate]
	_return_lever.gate_open_offset_y = 4.4
	_return_lever.lever_changed.connect(func(_id: String, state_idx: int) -> void:
		if state_idx >= 1:
			return_unlocked = true
			GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "RETURN TO CRATE 09")
	)
	interactables_root.add_child(_return_lever)

	# Final exterior scan area (sealed Crate 09 grounded + Nour).
	_crate_09_final = _build_crate_09("Crate09ScanHero", Vector3(246.5, 0.36, -0.45))
	_nour_final = _build_nour_sprite("NourFinal", Vector3(244.1, 0.96, -0.35))
	_scan_beam = _add_mesh("ExteriorScanBeam", Vector3(246.5, 0.54, 0.05), Vector3(0.08, 1.45, 0.25), _mat_relief_glow)
	_scan_beam.visible = false
	_add_sign("FinalScanSign", "CRATE 09 — EXTERIOR SCAN ONLY", Vector3(246.5, 1.65, -0.4), Color(0.45, 0.90, 0.98), 0.0046)


func _build_zone_lights() -> void:
	var pts: Array[Dictionary] = [
		{"pos": Vector3(8.0, 3.8, 1.8), "col": Color(1.0, 0.84, 0.62), "e": 1.25},
		{"pos": Vector3(26.0, 3.8, 1.8), "col": Color(1.0, 0.80, 0.54), "e": 1.20},
		{"pos": Vector3(48.0, 4.0, 1.8), "col": Color(1.0, 0.82, 0.56), "e": 1.30},
		{"pos": Vector3(76.0, 4.2, 2.0), "col": Color(1.0, 0.80, 0.52), "e": 1.25},
		{"pos": Vector3(99.0, 4.0, 1.8), "col": Color(0.76, 0.90, 1.0), "e": 1.20},
		{"pos": Vector3(138.0, 4.0, 1.8), "col": Color(1.0, 0.72, 0.42), "e": 1.25},
		{"pos": Vector3(168.0, 4.2, 1.8), "col": Color(1.0, 0.70, 0.40), "e": 1.20},
		{"pos": Vector3(204.0, 4.2, 2.0), "col": Color(1.0, 0.80, 0.52), "e": 1.35},
		{"pos": Vector3(245.5, 3.8, 1.8), "col": Color(0.84, 0.94, 1.0), "e": 1.35},
	]
	for p: Dictionary in pts:
		var l := OmniLight3D.new()
		l.position = p["pos"]
		l.light_color = p["col"]
		l.light_energy = float(p["e"])
		l.omni_range = 19.0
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
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	for i: int in list.size():
		(list[i]["l"] as OmniLight3D).visible = (i < cap)


func _restore_persisted_state() -> void:
	if bool(CheckpointManager.get_puzzle_state(2, LIFT_LEVER_ID, 0)):
		frame_moved = true
		if _obstructing_frame != null:
			_obstructing_frame.position.x = 24.4
			_obstructing_frame.collision_layer = 0
		_on_lift_powered(false)
	if bool(CheckpointManager.get_puzzle_state(2, "l02_stone_recall_unlocked", false)):
		stone_recall_unlocked = true
		stone_recall_dialogue_done = true
	if _puzzle_kit != null and _puzzle_kit.is_solved:
		_apply_solved_puzzle_visuals()
	if bool(CheckpointManager.get_puzzle_state(2, RETURN_LEVER_ID, 0)):
		return_unlocked = true


func _on_lift_powered(animate: bool) -> void:
	if lift_powered:
		return
	lift_powered = true
	if _mat_cable != null:
		_mat_cable.albedo_color = Color(0.18, 0.85, 0.56)
		_mat_cable.emission = Color(0.18, 0.88, 0.56)
		_mat_cable.emission_energy_multiplier = 1.1
	if _mat_lamp_state != null:
		_mat_lamp_state.albedo_color = Color(0.20, 0.94, 0.45)
		_mat_lamp_state.emission = Color(0.20, 0.94, 0.45)
	if animate:
		if _lift_platform != null:
			var tw1: Tween = create_tween()
			tw1.tween_property(_lift_platform, "position:y", 2.45, 1.2).set_trans(Tween.TRANS_CUBIC)
		if _lift_counterweight != null:
			var tw2: Tween = create_tween()
			tw2.tween_property(_lift_counterweight, "position:y", 1.2, 1.2).set_trans(Tween.TRANS_CUBIC)
		dialogue.show_sequence([
			{"speaker": "Nour (Radio)", "line": "Can you get it running?", "mode": "pill"},
			{"speaker": "Jashu", "line": "I'm working on it. Power's back — lift is moving.", "mode": "pill"},
		])
		_show_toast("LOWER ARCHIVE LIFT POWERED", 2.6)
	else:
		if _lift_platform != null:
			_lift_platform.position.y = 2.45
		if _lift_counterweight != null:
			_lift_counterweight.position.y = 1.2
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "SEARCH THE HALL OF ERASED FACES")


func _update_nour_facing() -> void:
	for sp: AnimatedSprite3D in [_nour_storage, _nour_chamber, _nour_final]:
		if sp != null and is_instance_valid(sp):
			sp.flip_h = (player.global_position.x < sp.global_position.x)


func _update_zone_triggers() -> void:
	var px: float = player.global_position.x

	# Unstable floor sprint banter.
	if not sprint_banter_triggered and px >= 152.5:
		sprint_banter_triggered = true
		dialogue.show_sequence([
			{"speaker": "Jashu", "line": "That's not going to hold!", "mode": "pill"},
			{"speaker": "Nour (Radio)", "line": "Your movement sensors are spiking. What are you standing on?", "mode": "pill"},
			{"speaker": "Jashu", "line": "Something that used to be a floor!", "mode": "pill"},
		])
		GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "REACH THE LOWER PASSAGE")

	# Human intruder encounter + Nour securing the surviving stone register.
	if not encounter_started and px >= 191.0:
		encounter_started = true
		nour_register_secured = true
		_set_combat_music(true)
		if _nour_shelf != null:
			var tw: Tween = create_tween()
			tw.tween_property(_nour_shelf, "position:x", 202.3, 0.5).set_trans(Tween.TRANS_CUBIC)
		if _nour_chamber != null:
			var tw2: Tween = create_tween()
			tw2.tween_property(_nour_chamber, "position:x", 204.2, 0.45)
		dialogue.show_sequence([
			{"speaker": "Intruder", "line": "Stop! You're not supposed to be down here!", "mode": "pill"},
			{"speaker": "Jashu", "line": "Funny. I was about to say the same thing.", "mode": "pill"},
		])
		GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "DEFEAT THE INTRUDERS (0/3)")

	# Keeper Flame alcove objective hint.
	if px >= 109.5 and px <= 122.0 and _keeper_statue != null and not _keeper_statue.is_lit:
		GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "LIGHT THE KEEPER FLAME")


func _set_combat_music(active: bool) -> void:
	if _combat_music_on == active:
		return
	_combat_music_on = active
	AudioManager.play_music(AudioManager.MUSIC_L2_COMBAT if active else AudioManager.MUSIC_L2_EXPLORE, 0.8)


const INTRUDER_IDS: Array[String] = ["L02_Intruder_Melee_1", "L02_Intruder_Flanker_2", "L02_Intruder_Rifle_3"]


func _on_intruder_down(enemy_id: String = "") -> void:
	if not enemy_id.is_empty() and not GameManager.record_enemy_defeated(enemy_id):
		return
	var rem: int = 0
	for iid: String in INTRUDER_IDS:
		if not GameManager.is_enemy_defeated(iid):
			rem += 1
	encounter_remaining = rem if not enemy_id.is_empty() else maxi(0, encounter_remaining - 1)
	var done_n: int = INTRUDER_IDS.size() - encounter_remaining
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "DEFEAT THE INTRUDERS (%d/3)" % done_n)
	if encounter_remaining == 0 and not encounter_cleared:
		encounter_cleared = true
		GameManager.record_gate_opened("ReturnServiceDoor")
		_set_combat_music(false)
		if _intruder_return_door != null:
			_intruder_return_door.collision_layer = 0
			var tw: Tween = create_tween()
			tw.tween_property(_intruder_return_door, "position:y", 6.2, 0.7).set_trans(Tween.TRANS_CUBIC)
		dialogue.show_sequence([
			{"speaker": "Jashu", "line": "They weren't looking for museum records.", "mode": "pill"},
			{"speaker": "Nour", "line": "Then what were they looking for?", "mode": "pill"},
			{"speaker": "Jashu", "line": "I don't know. But they knew someone was coming.", "mode": "pill"},
		])
		GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "RETURN TO CRATE 09")


func _refresh_contextual_prompt() -> void:
	var px: float = player.global_position.x
	var next_id: StringName = &""
	var next_txt: String = ""

	if not frame_moved and absf(px - 26.6) <= 2.3 and player.global_position.y < 1.8:
		next_id = &"move_frame"
		next_txt = "[E] MOVE OBSTRUCTING FRAME"
	elif not inspected_statue and absf(px - 44.0) <= 2.4 and player.global_position.y < 1.8:
		next_id = &"inspect_statue"
		next_txt = "[E] INSPECT DAMAGED STATUE"
	elif not inspected_nameplate and absf(px - 50.0) <= 2.4 and player.global_position.y < 1.8:
		next_id = &"inspect_nameplate"
		next_txt = "[E] INSPECT EMPTY NAME PLATE"
	elif not stone_recall_unlocked and absf(px - 90.5) <= 2.5 and player.global_position.y < 1.8:
		next_id = &"stone_recall"
		next_txt = "[E] EXAMINE ROYAL RELIEF"
	elif _puzzle_kit != null and not _puzzle_kit.is_solved and player.global_position.y < 1.8:
		if absf(px - 95.8) <= 1.25:
			next_id = &"sym_reset"
			next_txt = "[E] RESET SYMBOLS"
		elif absf(px - 98.2) <= 1.25:
			next_id = &"sym_crown"
			next_txt = "[E] TURN: CROWN"
		elif absf(px - 100.8) <= 1.25:
			next_id = &"sym_chisel"
			next_txt = "[E] TURN: CHISEL"
		elif absf(px - 103.4) <= 1.25:
			next_id = &"sym_empty_face"
			next_txt = "[E] TURN: EMPTY FACE"
	elif not final_scan_started and absf(px - 246.0) <= 3.6 and player.global_position.y < 1.8:
		next_id = &"final_scan"
		next_txt = "[E] EXTERIOR SCAN — CRATE 09"

	_active_prompt_id = next_id
	if next_id != &"":
		interact_btn.text = next_txt
		interact_btn.visible = true
	else:
		interact_btn.visible = false


func get_active_prompt_text() -> String:
	return interact_btn.text if interact_btn != null and interact_btn.visible else ""


func trigger_active_interaction() -> void:
	match _active_prompt_id:
		&"move_frame":
			move_obstructing_frame()
		&"inspect_statue":
			inspected_statue = true
			DialogueManager.show_line("Jashu", "That's not weather damage. Someone did this deliberately.", "", "pill")
		&"inspect_nameplate":
			inspected_nameplate = true
			dialogue.show_sequence([
				{"speaker": "Jashu", "line": "They didn't just remove a face. They removed the name.", "mode": "pill"},
				{"speaker": "Nour (Radio)", "line": "Can you read anything?", "mode": "pill"},
				{"speaker": "Jashu", "line": "Not yet. But somebody wanted this person forgotten.", "mode": "pill"},
			])
		&"stone_recall":
			trigger_stone_recall()
		&"sym_reset":
			reset_symbol_puzzle()
		&"sym_crown":
			submit_symbol_control("crown")
		&"sym_chisel":
			submit_symbol_control("chisel")
		&"sym_empty_face":
			submit_symbol_control("empty_face")
		&"final_scan":
			perform_final_exterior_scan()


func move_obstructing_frame() -> void:
	if frame_moved:
		return
	frame_moved = true
	AudioManager.play_sfx(&"lever_pull", 0.08, -4.0)
	if _obstructing_frame != null:
		_obstructing_frame.collision_layer = 0
		var tw: Tween = create_tween()
		tw.tween_property(_obstructing_frame, "position:x", 24.4, 0.45).set_trans(Tween.TRANS_CUBIC)
	DialogueManager.show_line("Jashu", "Someone shut this down in a hurry.", "", "pill")


func trigger_stone_recall() -> void:
	if stone_recall_unlocked:
		return
	stone_recall_unlocked = true
	CheckpointManager.set_puzzle_state(2, "l02_stone_recall_unlocked", true)
	var powers: Array = SaveManager.current_data.get("unlocked_powers", [])
	if typeof(powers) != TYPE_ARRAY:
		powers = []
	if not powers.has("stone_recall"):
		powers.append("stone_recall")
	SaveManager.current_data["unlocked_powers"] = powers
	SaveManager.save_game(SaveManager.current_data)
	GameManager.set_active_power(&"stone_recall")
	AudioManager.play_sfx(&"stone_recall_chime", 0.03, -2.0)
	_show_toast("ABILITY UNLOCKED: STONE RECALL", 3.0)
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "FIND A WAY THROUGH THE SEALED WALL")
	_start_comic_sequence(MID_RECALL_JSON, &"mid_stone_recall", "RESUME")


func submit_symbol_control(symbol_id: String) -> bool:
	if _puzzle_kit == null:
		return false
	if _symbol_meshes.has(symbol_id):
		var dial: MeshInstance3D = _symbol_meshes[symbol_id] as MeshInstance3D
		var tw: Tween = create_tween()
		tw.tween_property(dial, "rotation_degrees:z", dial.rotation_degrees.z + 120.0, 0.25).set_trans(Tween.TRANS_BACK)
	return _puzzle_kit.submit_step(symbol_id)


func reset_symbol_puzzle() -> void:
	if _puzzle_kit != null:
		_puzzle_kit.reset_puzzle()


func _on_puzzle_step_accepted(_pid: String, step_idx: int, total_steps: int) -> void:
	if puzzle_status_label_node != null:
		puzzle_status_label_node.text = "STEP: %d / %d" % [step_idx, total_steps]
	if _puzzle_kit != null and step_idx > 0 and step_idx <= _puzzle_kit.entered_steps.size():
		var sym_id: String = _puzzle_kit.entered_steps[step_idx - 1]
		if _symbol_mats.has(sym_id):
			var m: StandardMaterial3D = _symbol_mats[sym_id] as StandardMaterial3D
			m.emission_enabled = true
			m.emission = Color(0.95, 0.80, 0.30)
			m.emission_energy_multiplier = 1.4


func _on_puzzle_step_rejected(_pid: String, _supplied: String) -> void:
	if puzzle_status_label_node != null:
		puzzle_status_label_node.text = "WRONG ORDER — RESET (0 / 3)"
	_show_toast("WRONG SYMBOL ORDER — RESET", 2.0)
	for sym_id: String in ["crown", "chisel", "empty_face"]:
		if _symbol_mats.has(sym_id):
			(_symbol_mats[sym_id] as StandardMaterial3D).emission_enabled = false


func _on_puzzle_reset(_pid: String) -> void:
	if puzzle_status_label_node != null:
		puzzle_status_label_node.text = "STEP: 0 / 3"
	for sym_id: String in ["crown", "chisel", "empty_face"]:
		if _symbol_mats.has(sym_id):
			(_symbol_mats[sym_id] as StandardMaterial3D).emission_enabled = false


func _on_puzzle_solved(_pid: String) -> void:
	_apply_solved_puzzle_visuals()
	dialogue.show_sequence([
		{"speaker": "Jashu", "line": "Crown… chisel… then nothing.", "mode": "pill"},
		{"speaker": "Nour", "line": "An empty face?", "mode": "pill"},
		{"speaker": "Jashu", "line": "Maybe that was the point.", "mode": "pill"},
	])
	_show_toast("SEALED WALL OPENED", 2.6)
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "LIGHT THE KEEPER FLAME")


func _apply_solved_puzzle_visuals() -> void:
	if puzzle_status_label_node != null:
		puzzle_status_label_node.text = "SOLVED — PASSAGE OPEN"
	for sym_id: String in ["crown", "chisel", "empty_face"]:
		if _symbol_mats.has(sym_id):
			var m: StandardMaterial3D = _symbol_mats[sym_id] as StandardMaterial3D
			m.emission_enabled = true
			m.emission = Color(0.28, 0.90, 0.56)
			m.emission_energy_multiplier = 1.2


func perform_final_exterior_scan() -> void:
	if final_scan_started or _is_scanning:
		return
	final_scan_started = true
	_is_scanning = true
	if _scan_beam != null:
		_scan_beam.visible = true
		var bx: float = _crate_09_final.position.x if _crate_09_final != null else 246.5
		_scan_beam.position = Vector3(bx - 0.75, 0.65, 0.05)
		var tw: Tween = create_tween()
		tw.tween_property(_scan_beam, "position:x", bx + 0.75, 0.65)
		tw.tween_property(_scan_beam, "position:x", bx - 0.75, 0.65)
		tw.tween_callback(func() -> void: _trigger_single_isolated_knock())
	else:
		_trigger_single_isolated_knock()


func _trigger_single_isolated_knock() -> void:
	if _scan_beam != null:
		_scan_beam.visible = false
	# D02 MANDATORY RULE: EXACTLY ONE isolated knock on L02 exterior scan! Never 3, never repeated.
	if final_knock_count == 0:
		final_knock_count = 1
		AudioManager.play_sfx(&"crate_knock_single", 0.0, 3.0)
		player.add_trauma(0.18)
		if _crate_09_final != null:
			var bx: float = _crate_09_final.position.x
			var tw: Tween = create_tween()
			tw.tween_property(_crate_09_final, "position:x", bx + 0.04, 0.05)
			tw.tween_property(_crate_09_final, "position:x", bx - 0.03, 0.05)
			tw.tween_property(_crate_09_final, "position:x", bx, 0.05)
	final_scan_done = true
	_is_scanning = false
	dialogue.show_sequence([
		{"speaker": "Nour", "line": "I've finished the exterior scan. Readings match no known material.", "mode": "pill"},
		{"speaker": "Jashu", "line": "Can you identify what's inside?", "mode": "pill"},
		{"speaker": "Nour", "line": "No. And I'm not opening it. Did you hear that?", "mode": "pill"},
		{"speaker": "Jashu", "line": "Yes. Finish the scan. Then we secure it.", "mode": "pill"},
	])
	_start_comic_sequence(ENDING_JSON, &"ending", "FINISH LEVEL 02")


func _start_comic_sequence(json_path: String, kind: StringName, cta_txt: String) -> void:
	if _comic_layer != null and is_instance_valid(_comic_layer):
		_comic_layer.queue_free()
	_comic_active = true
	_active_comic_kind = kind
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
	var finished_kind: StringName = _active_comic_kind
	_comic_active = false
	_active_comic_kind = &""
	if _comic_layer != null and is_instance_valid(_comic_layer):
		_comic_layer.queue_free()
		_comic_layer = null
		_active_comic = null
	player.set_physics_process(true)
	if finished_kind == &"mid_stone_recall":
		stone_recall_dialogue_done = true
		AudioManager.play_music(AudioManager.MUSIC_L2_EXPLORE, 0.8)
		dialogue.show_sequence([
			{"speaker": "Nour (Radio)", "line": "Jashu? Your signal dropped. What happened?", "mode": "pill"},
			{"speaker": "Jashu", "line": "I touched the carving. Something came back.", "mode": "pill"},
			{"speaker": "Nour (Radio)", "line": "What did you see?", "mode": "pill"},
			{"speaker": "Jashu", "line": "I'm not sure. That's the problem.", "mode": "pill"},
		])
	elif finished_kind == &"ending":
		complete_level()
	else:
		AudioManager.play_music(AudioManager.MUSIC_L2_EXPLORE, 0.8)


func _on_pit_fall() -> void:
	if _trap_controller != null:
		_trap_controller.reset_all()
	CheckpointManager.respawn_player(player, 2, DEFAULT_SPAWN, 0.75)
	_show_toast("RETURNED TO CHECKPOINT", 2.0)


func _on_player_died(killer_tip: String) -> void:
	if _death_shown or level_completed:
		return
	_death_shown = true
	var rem_lives: int = GameManager.consume_life()
	GameManager.last_death_tip = killer_tip
	var ds: DeathScreen = DEATH_SCENE.instantiate() as DeathScreen
	add_child(ds)
	ds.configure_for_lives(rem_lives, GameManager.MAX_LIVES, Callable(self, "respawn_at_active_checkpoint"))


func respawn_at_active_checkpoint() -> void:
	if _trap_controller != null:
		_trap_controller.reset_all()
	CheckpointManager.respawn_player(player, 2, DEFAULT_SPAWN, 1.0)
	if encounter_cleared and _intruder_return_door != null:
		_intruder_return_door.collision_layer = 0
	_death_shown = false
	GameManager.unlock_death_lock()
	_show_toast("RESPAWNED  •  LIVES: %d/%d" % [GameManager.lives, GameManager.MAX_LIVES], 2.2)


func complete_level() -> void:
	if level_completed:
		return
	level_completed = true
	CheckpointManager.clear_level_checkpoints(2, false)
	AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
	SaveManager.record_level_complete(1, 2, 0, 0, [], "S")
	SaveManager.current_data["current_level"] = 3
	SaveManager.current_data["reboot_resume_scene"] = NEXT_LEVEL_SCENE
	SaveManager.save_game(SaveManager.current_data)
	var tw: Tween = create_tween()
	tw.tween_property(fade_rect, "color:a", 0.88, 0.65)
	_build_ending_card()


func _build_ending_card() -> void:
	if _ending_overlay != null:
		return
	var root := CenterContainer.new()
	root.name = "L02EndingCard"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$LevelUI.add_child(root)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780.0, 330.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.036, 0.052, 0.96)
	sb.border_color = Color(0.84, 0.68, 0.36, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 34.0
	sb.content_margin_right = 34.0
	sb.content_margin_top = 28.0
	sb.content_margin_bottom = 28.0
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vb)

	var tag := Label.new()
	tag.text = "LEVEL 02 COMPLETE  •  HALL OF ERASED FACES"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	EclipseAAATheme.style_header(tag, 13, EclipseAAATheme.GOLD_BRIGHT)
	vb.add_child(tag)

	var body := Label.new()
	body.text = "Crate 09 stayed sealed inside Cairo Museum.\nThe damaged register survived. The king's name did not."
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	body.add_theme_font_size_override("font_size", 15)
	vb.add_child(body)

	var q_lbl := Label.new()
	q_lbl.name = "FinalQuestionLabel"
	q_lbl.text = FINAL_QUESTION
	q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	EclipseAAATheme.style_header(q_lbl, 22, Color(1.0, 0.94, 0.72, 1.0))
	vb.add_child(q_lbl)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	var replay_btn := Button.new()
	replay_btn.name = "ReplayBtn"
	replay_btn.custom_minimum_size = Vector2(160.0, 44.0)
	replay_btn.text = "REPLAY LEVEL 02"
	EclipseAAATheme.style_primary_button(replay_btn)
	replay_btn.pressed.connect(func() -> void: GameManager.restart_level())
	row.add_child(replay_btn)

	var next_btn := Button.new()
	next_btn.name = "NextLevelBtn"
	next_btn.custom_minimum_size = Vector2(220.0, 44.0)
	next_btn.text = "CONTINUE TO LEVEL 03"
	next_btn.visible = true
	next_btn.disabled = false
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	EclipseAAATheme.style_primary_button(next_btn)
	_next_level_btn = next_btn
	next_btn.pressed.connect(_on_continue_next_level)
	row.add_child(next_btn)

	var upg_btn := Button.new()
	upg_btn.name = "UpgradesBtn"
	upg_btn.custom_minimum_size = Vector2(136.0, 44.0)
	upg_btn.text = "UPGRADES"
	EclipseAAATheme.style_primary_button(upg_btn)
	upg_btn.pressed.connect(func() -> void:
		if _upgrade_bench == null:
			_upgrade_bench = UPGRADE_BENCH_SCENE.instantiate() as UpgradeBenchUI
			$LevelUI.add_child(_upgrade_bench)
		_upgrade_bench.open_bench(player)
	)
	row.add_child(upg_btn)

	var title_btn := Button.new()
	title_btn.name = "TitleBtn"
	title_btn.custom_minimum_size = Vector2(136.0, 44.0)
	title_btn.text = "MAIN MENU"
	EclipseAAATheme.style_primary_button(title_btn)
	title_btn.pressed.connect(func() -> void: TransitionManager.transition_to_scene(GameManager.TITLE_SCENE_PATH))
	row.add_child(title_btn)

	_ending_overlay = root


func _on_continue_next_level() -> void:
	if _advancing_to_next:
		return
	_advancing_to_next = true
	if _next_level_btn != null and is_instance_valid(_next_level_btn):
		_next_level_btn.disabled = true
	AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
	TransitionManager.transition_to_scene(NEXT_LEVEL_SCENE)
