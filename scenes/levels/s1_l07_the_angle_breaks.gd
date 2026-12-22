class_name LevelTheAngleBreaks
extends Node3D
## Season 1 Level 7: The Angle Breaks (Bent Pyramid Upper Shaft, X = 0..192 m — GDD Section 12).
## Weight Shift flips cracked stone from crushing into stretching force so one shot blasts an escape.
## Story beats: quiet voice whispers "Count to forty-seven" + dry torn linen behind a sealed door.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const TEX_LIMESTONE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_SAND_PATH: String = "res://assets/textures/bent_pyramid/tex_corbelled_stone.png"
const TEX_FLOOR_PATH: String = "res://assets/textures/two_doors/tex_crypt_floor.png"
const BG_ANGLE_PATH: String = "res://assets/textures/backgrounds/bg_l7_the_angle_breaks.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)
const TUT_LOAD_PC: String = "WEIGHT SHIFT: PRESS [2 / X -> Q] NEAR CRACKED PILLAR, THEN SHOOT [F]"
const TUT_LOAD_TOUCH: String = "WEIGHT SHIFT: TAP [CYCLE -> POWER] NEAR PILLAR, THEN [SHOOT]"

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _whisper_played: bool = false
var _linen_inspected: bool = false
var _tut_load_shown: bool = false
var _seal_opened: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _stressed_col: StressedColumn = null
var _shaft_seal_gate: StaticBody3D = null
var _linen_clue_node: Area3D = null
var _rifle_l7_1: IronWingRifle = null

var _mat_wall: StandardMaterial3D = null
var _mat_floor: StandardMaterial3D = null
var _mat_sand: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_7_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 7, "THE ANGLE BREAKS", "FLIP THE CRACKED PILLAR & BLAST AN ESCAPE")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	player.died.connect(_on_player_died)
	player.weight_shift_changed.connect(_on_weight_shift_changed)
	GameManager.apply_graphics_preset_to_lights(self, str(SaveManager.get_settings().get("graphics_preset", "medium")))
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
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L7_EXPLORE, AudioManager.MUSIC_L5_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if hud != null and is_instance_valid(hud):
		hud.set_sniper_beacon(Vector2.ZERO, false)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func _on_settings_changed(s: Dictionary) -> void:
	GameManager.apply_graphics_preset_to_lights(self, str(s.get("graphics_preset", "medium")))


func _on_weight_shift_changed(active: bool, _stam: float, _max_s: float) -> void:
	if active and _stressed_col != null and not _stressed_col.is_snapped:
		if absf(player.global_position.x - _stressed_col.global_position.x) <= 12.0:
			_stressed_col.flip_to_tension()


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
	_update_zone_triggers_and_beacon()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Flip cracked pillars with Weight Shift [2 / X -> Q] then shoot.")


func _update_active_lights() -> void:
	var px: float = player.global_position.x
	var ranked: Array[Dictionary] = []
	for l: OmniLight3D in _zone_lights:
		ranked.append({"light": l, "dist": absf(l.global_position.x - px)})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	for i: int in ranked.size():
		(ranked[i]["light"] as OmniLight3D).visible = (i < 3)


func _make_material(tex_path: String, tint: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.05
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.albedo_color = tint
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	else:
		mat.albedo_color = tint
	return mat


func _init_materials() -> void:
	_mat_wall = _make_material(TEX_LIMESTONE_PATH, Color(0.72, 0.62, 0.48, 1.0), 3.4, 0.80)
	_mat_floor = _make_material(TEX_FLOOR_PATH, Color(0.55, 0.48, 0.42, 1.0), 3.6, 0.86)
	_mat_sand = _make_material(TEX_SAND_PATH, Color(0.76, 0.60, 0.38, 1.0), 3.8, 0.90)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"tomb", player, BG_ANGLE_PATH)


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
	var stripe := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(sz.x, 0.22, 0.08)
	stripe.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.28, 0.90, 1.0, 0.78)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stripe.material_override = mat
	stripe.position = Vector3(0.0, 0.0, -0.05)
	stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wz.add_child(stripe)
	interactables_root.add_child(wz)
	return wz


func _build_geometry() -> void:
	# Zone 1: Upper Bent Shaft approach (X = -6..42)
	_add_solid_box("ShaftStartFloor", Vector3(18.0, -0.5, 0.0), Vector3(48.0, 1.0, 4.4), _mat_floor)
	_add_solid_box("ShaftBoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.5, 8.0, 4.4), _mat_wall)
	_add_solid_box("ShaftBackZ1", Vector3(18.0, 4.0, -2.4), Vector3(48.0, 9.0, 1.2), _mat_wall)

	# Zone 2: Weight Shift Load-Flip Chamber (X = 42..92)
	_add_solid_box("LoadFlipFloor", Vector3(67.0, -0.5, 0.0), Vector3(50.0, 1.0, 4.8), _mat_floor)
	_add_solid_box("LoadFlipBack", Vector3(67.0, 4.2, -2.4), Vector3(50.0, 9.4, 1.4), _mat_wall)
	_shaft_seal_gate = _add_solid_box("ShaftSealGate", Vector3(79.0, 2.8, 0.0), Vector3(1.4, 6.4, 4.4), _mat_wall)

	# Zone 3: Chained Wall-Run Ascent + Torn Linen + Ambush (X = 92..156)
	_add_solid_box("AscentBackWall", Vector3(124.0, 3.8, -1.6), Vector3(64.0, 10.0, 1.8), _mat_wall)
	_add_wall_run_zone("WallRunAngleA", Vector3(101.5, 2.2, -0.5), Vector3(21.0, 3.6, 2.2))
	_add_solid_box("AscentStepWest", Vector3(101.0, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_floor)
	_add_solid_box("AscentMidLedge", Vector3(116.0, -0.4, 0.0), Vector3(12.0, 1.0, 4.4), _mat_floor)
	_add_wall_run_zone("WallRunAngleB", Vector3(128.5, 2.2, -0.5), Vector3(17.0, 3.6, 2.2))
	_add_solid_box("AscentStepEast", Vector3(128.5, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_floor)
	_add_solid_box("AmbushLedge", Vector3(147.0, -0.5, 0.0), Vector3(24.0, 1.0, 4.6), _mat_floor)
	# Layer 2 sniper perch
	_add_solid_box("SniperPerchL7", Vector3(145.0, -0.5, -4.0), Vector3(12.0, 1.0, 2.8), _mat_wall)

	# Zone 4: Daylight Ridge Exit (X = 158..194)
	_add_solid_box("RidgeFloor", Vector3(176.0, -0.5, 0.0), Vector3(36.0, 1.0, 4.6), _mat_sand)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L7_1", S1LevelKit.PROP_SARCOPHAGUS, 34.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L7_2", S1LevelKit.PROP_SARCOPHAGUS, 162.0, 0.0, -1.6, 2.2)


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(10.0, 4.0, 2.2), Color(1.0, 0.72, 0.36, 1.0), 2.5, 18.0],
		[Vector3(68.0, 4.4, 2.2), Color(0.95, 0.78, 0.36, 1.0), 2.8, 22.0],
		[Vector3(132.0, 4.4, 2.2), Color(0.95, 0.68, 0.34, 1.0), 2.5, 22.0],
		[Vector3(178.0, 4.6, 2.2), Color(1.0, 0.88, 0.62, 1.0), 3.0, 20.0],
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
	_stressed_col = StressedColumn.new()
	_stressed_col.name = "CrackedPillarL7"
	_stressed_col.position = Vector3(68.0, 0.0, 0.0)
	_stressed_col.flipped_to_tension.connect(func(_c: StressedColumn) -> void:
		hud.clear_tutorial_prompt(&"l7_load_flip")
		player.set_external_prompt("PILLAR IN TENSION — SHOOT [F] TO SNAP SEAL!")
	)
	_stressed_col.snapped.connect(_on_pillar_snapped)
	interactables_root.add_child(_stressed_col)

	# Story clue: dry torn linen snagged behind a sealed door
	_linen_clue_node = Area3D.new()
	_linen_clue_node.name = "DryLinenClue"
	_linen_clue_node.position = Vector3(116.0, 1.0, -0.4)
	_linen_clue_node.collision_layer = 0
	_linen_clue_node.collision_mask = 2
	var lcs := CollisionShape3D.new()
	var lbs := BoxShape3D.new()
	lbs.size = Vector3(2.4, 2.6, 2.4)
	lcs.shape = lbs
	_linen_clue_node.add_child(lcs)
	var strip := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(0.45, 1.1, 0.14)
	strip.mesh = sbm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.92, 0.86, 0.72, 1.0)
	smat.emission_enabled = true
	smat.emission = Color(0.92, 0.86, 0.72, 1.0)
	smat.emission_energy_multiplier = 0.35
	strip.material_override = smat
	_linen_clue_node.add_child(strip)
	_linen_clue_node.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			inspect_dry_linen()
	)
	interactables_root.add_child(_linen_clue_node)


func _on_pillar_snapped(_col: StressedColumn) -> void:
	if _seal_opened:
		return
	_seal_opened = true
	if _shaft_seal_gate != null:
		_shaft_seal_gate.visible = false
		_shaft_seal_gate.collision_layer = 0
	player.add_trauma(0.45)
	player.add_gold(150)
	hud.clear_tutorial_prompt(&"l7_load_flip")
	player.set_external_prompt("UPPER SHAFT BLASTED OPEN!")
	GameManager.set_level_info(1, 7, "THE ANGLE BREAKS", "CLIMB OUT TO THE RED PYRAMID CAMP")


func inspect_dry_linen() -> void:
	if _linen_inspected:
		return
	_linen_inspected = true
	if _linen_clue_node != null:
		_linen_clue_node.visible = false
		_linen_clue_node.collision_mask = 0
	DialogueManager.show_line(
		"Jashu",
		"Dry torn linen snagged behind a sealed door? Nobody opened this shaft for three thousand years.",
		VO_DIR + "l7_jashu_linen.wav"
	)


func _spawn_enemies() -> void:
	# Wave 1 (Flanker + Breacher + Scarab) -> Wave 2 (Shield + Cultist Brute + Smuggler + Sniper) = 7 enemies.
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L7_1", 52.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L7_1", 60.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L7_1", 68.0, 0.0, player)
	var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	sm.name = "Smuggler_L7_1"
	sm.position = Vector3(148.0, 0.2, 0.0)
	enemies_root.add_child(sm)
	sm.set_player_ref(player)
	var shield := SHIELD_SCENE.instantiate() as IronWingShield
	shield.name = "Shield_L7_1"
	shield.position = Vector3(141.0, 0.2, 0.0)
	enemies_root.add_child(shield)
	shield.set_player_ref(player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L7_1", 154.0, 0.0, player)

	_rifle_l7_1 = RIFLE_SCENE.instantiate() as IronWingRifle
	_rifle_l7_1.name = "Rifle_L7_1"
	_rifle_l7_1.position = Vector3(145.0, 0.2, -4.0)
	enemies_root.add_child(_rifle_l7_1)
	_rifle_l7_1.set_player_ref(player)


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "RidgeCampExit"
	exit_area.position = Vector3(184.0, 1.4, 0.0)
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
	bm.albedo_color = Color(1.0, 0.82, 0.34, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			complete_level_7()
	)
	interactables_root.add_child(exit_area)


func _update_zone_triggers_and_beacon() -> void:
	var px: float = player.global_position.x
	if not _whisper_played and px >= 28.0:
		_whisper_played = true
		DialogueManager.show_line("STONE WHISPER", "Count to forty-seven.", VO_DIR + "l7_stone_whisper.wav")
	if not _tut_load_shown and not _seal_opened and px >= 54.0 and px < 80.0:
		_tut_load_shown = true
		hud.set_tutorial_prompt(&"l7_load_flip", TUT_LOAD_PC, TUT_LOAD_TOUCH)

	var r_alive: bool = (_rifle_l7_1 != null and is_instance_valid(_rifle_l7_1) and not _rifle_l7_1.is_dead)
	if not r_alive:
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif px >= 116.0 and player.camera != null:
		var tp: Vector3 = _rifle_l7_1.global_position + Vector3(0.0, 1.25, 0.0)
		var visible_pt: bool = not player.camera.is_position_behind(tp)
		hud.set_sniper_beacon(player.camera.unproject_position(tp) if visible_pt else Vector2.ZERO, visible_pt)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Jashu",
			"line": "The casing angle breaks right above this shaft. These cracked pillars are holding the entire upper seal.",
			"vo": VO_DIR + "l7_jashu_brief.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_7() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"I see daylight at the ridge! Meet me and Old Khaled at the Red Pyramid camp.",
		VO_DIR + "l7_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		7,
		"The Angle Breaks",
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
