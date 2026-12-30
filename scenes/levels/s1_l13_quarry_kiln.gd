class_name LevelQuarryKiln
extends Node3D
## Season 1 Level 13: The Quarry Kiln (Old Smelter Ruins, X = 0..192 m).
## Cold-Weld jams automated smelter turrets; unlocks Piezo-Quartz Rail Core; backward Spell 30B clue.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l13_quarry_kiln.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _turret_jammed: bool = false
var _rail_core_claimed: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _turret_node: Node3D = null
var _kiln_gate: StaticBody3D = null
var _gate_ind: Dictionary = {}
var _cable_mat: StandardMaterial3D = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_13_SCENE_PATH
	GameManager.set_level_info(1, 13, "THE QUARRY KILN", "COLD-WELD TURRET & CLAIM RAIL CORE")
	GameManager.set_gate_status("TURRET: ACTIVE")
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
		"line": "Automated smelter turrets guarding the kiln. Cold-Weld should jam their barrels dead.",
		"vo": VO_DIR + "l13_jashu_brief.wav",
	}])
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L9_EXPLORE, AudioManager.MUSIC_L5_EXPLORE, 1.0)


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
	if not _turret_jammed and player.global_position.x >= 70.0 and player.global_position.x <= 88.0:
		player.set_external_prompt("PRESS [Q] OR [E] TO COLD-WELD TURRET & OPEN KILN GATE")
		if Input.is_action_just_pressed(&"power_activate") or Input.is_action_just_pressed(&"interact"):
			jam_smelter_turret()
	elif not _turret_jammed and player.global_position.x >= 128.0 and player.global_position.x <= 140.0:
		player.set_external_prompt("KILN GATE LOCKED — JAM SMELTER TURRET AT X=78 WITH [Q/E]")
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Cold-Weld [Q/E] the turret chassis to open the kiln gate.")


func _build_geometry() -> void:
	var stone := S1LevelKit.make_mat(S1LevelKit.TEX_RED_PYRAMID, Color(0.95, 0.78, 0.70, 1.0), 3.6, 0.80)
	var steel := S1LevelKit.make_mat(S1LevelKit.TEX_CONTAINER, Color(0.32, 0.26, 0.24, 1.0), 3.2, 0.56, 0.55)

	S1LevelKit.add_solid_box(world_root, "KilnEntry", Vector3(22.0, -0.5, 0.0), Vector3(56.0, 1.0, 4.6), stone)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.6), stone)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL13", 59.0, 20.0, stone, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "KilnSafeStep", Vector3(59.0, -0.5, 0.0), Vector3(4.5, 1.0, 4.0), steel)
	S1LevelKit.add_solid_box(world_root, "SmelterYard", Vector3(108.0, -0.5, 0.0), Vector3(80.0, 1.0, 4.8), steel)
	S1LevelKit.add_catwalk(world_root, "KilnCatwalk", 112.0, 2.4, 9.0, steel, -1.8)
	_turret_node = S1LevelKit.add_solid_box(world_root, "SmelterTurret", Vector3(78.0, 0.9, -1.2), Vector3(1.4, 1.8, 1.4), steel)
	var turret_vis := S1LevelKit.add_prop_sprite(_turret_node, "PropTurretSprite", S1LevelKit.PROP_TURRET, 0.0, -0.9, 0.72, 2.15)
	if turret_vis != null:
		(_turret_node.get_child(1) as MeshInstance3D).visible = false
	var beacon := MeshInstance3D.new()
	beacon.name = "TurretPromptBeacon"
	var bbm := BoxMesh.new()
	bbm.size = Vector3(0.42, 0.42, 0.42)
	beacon.mesh = bbm
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color(1.0, 0.72, 0.18, 0.95)
	beacon.material_override = bmat
	beacon.position = Vector3(0.0, 1.35, 0.0)
	_turret_node.add_child(beacon)
	var btn_lbl := Label3D.new()
	btn_lbl.name = "TurretControlLabel"
	btn_lbl.text = "[E] / TAP — DISABLE TURRET"
	btn_lbl.font_size = 42
	btn_lbl.pixel_size = 0.0085
	btn_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	btn_lbl.modulate = Color(1.0, 0.86, 0.36, 1.0)
	btn_lbl.outline_size = 6
	btn_lbl.outline_modulate = Color(0.05, 0.06, 0.09, 0.95)
	btn_lbl.position = Vector3(0.0, 2.05, 0.25)
	_turret_node.add_child(btn_lbl)
	# Subtle recessed iron floor conduit linking turret console (X=78) to KilnGate (X=138).
	var cable := MeshInstance3D.new()
	cable.name = "TurretGateCable"
	var cbm := BoxMesh.new()
	cbm.size = Vector3(60.0, 0.03, 0.14)
	cable.mesh = cbm
	_cable_mat = StandardMaterial3D.new()
	_cable_mat.albedo_color = Color(0.32, 0.22, 0.14, 0.72)
	_cable_mat.metallic = 0.65
	_cable_mat.roughness = 0.55
	cable.material_override = _cable_mat
	cable.position = Vector3(108.0, 0.02, -1.42)
	cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(cable)
	_kiln_gate = S1LevelKit.add_solid_box(world_root, "KilnGate", Vector3(138.0, 2.8, 0.0), Vector3(1.2, 6.2, 4.4), steel)
	_gate_ind = S1LevelKit.add_gate_indicator(_kiln_gate, 1, "SEAL")
	S1LevelKit.add_loot_chest(interactables_root, "RailCoreChest", 96.0, 0.0, 180, 12, 30, "PIEZO-QUARTZ CORE", "Rail Core salvaged! Back of Shard #2 shows Spell 30B carved backward.")
	S1LevelKit.add_solid_box(world_root, "KilnExitDeck", Vector3(172.0, -0.5, 0.0), Vector3(44.0, 1.0, 4.6), stone)
	S1LevelKit.add_brazier(world_root, "KilnBrazier_1", 16.0, 0.0)
	S1LevelKit.add_brazier(world_root, "KilnBrazier_2", 78.0, 0.0)
	S1LevelKit.add_brazier(world_root, "KilnBrazier_3", 156.0, 0.0)
	S1LevelKit.add_exit_area(interactables_root, "ShaftExitL13", 184.0, 0.0, Color(0.96, 0.56, 0.22, 0.55), func(b: Node3D) -> void:
		if b == player:
			complete_level_13()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(14.0, 4.0, 2.2), Color(1.0, 0.62, 0.28, 1.0), 2.6, 20.0],
		[Vector3(36.0, 4.0, 2.2), Color(1.0, 0.56, 0.25, 1.0), 2.6, 20.0],
		[Vector3(57.0, 4.0, 2.2), Color(1.0, 0.50, 0.22, 1.0), 2.7, 20.0],
		[Vector3(78.0, 4.0, 2.2), Color(1.0, 0.44, 0.20, 1.0), 2.8, 22.0],
		[Vector3(96.0, 4.2, 2.2), Color(0.98, 0.56, 0.26, 1.0), 2.6, 20.0],
		[Vector3(114.0, 4.4, 2.2), Color(0.95, 0.68, 0.32, 1.0), 2.4, 20.0],
		[Vector3(136.0, 4.2, 2.1), Color(0.75, 0.74, 0.54, 1.0), 2.4, 20.0],
		[Vector3(158.0, 4.0, 2.1), Color(0.52, 0.80, 0.76, 1.0), 2.4, 20.0],
		[Vector3(180.0, 3.8, 2.0), Color(0.30, 0.85, 0.98, 1.0), 2.4, 20.0],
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
	# Wave 1 (Kiln Entry) -> Wave 2 (Smelter Yard) -> Wave 3 (Exit Deck) = 9 enemies.
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L13_2", 20.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L13_1", 32.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L13_1", 40.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L13_1", 88.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L13_1", 104.0, 0.0, player)
	S1LevelKit.spawn_rifle(enemies_root, "Rifle_L13_1", 112.0, 2.4, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L13_1", 124.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L13_2", 156.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L13_1", 164.0, 0.0, player)


func jam_smelter_turret() -> void:
	if _turret_jammed:
		return
	_turret_jammed = true
	_rail_core_claimed = true
	player.set_external_prompt("KILN GATE UNLOCKED")
	AudioManager.play_sfx(&"sfx_turret_jam", 0.04, -1.0)
	AudioManager.play_sfx(&"sword_parry_clang", 0.06, -4.0)
	if _cable_mat != null:
		_cable_mat.albedo_color = Color(0.28, 0.96, 0.62, 0.85)
	if _kiln_gate != null:
		S1LevelKit.update_gate_indicator(_gate_ind, 1, 1)
		GameManager.set_gate_status("TURRET: DISABLED (GATE OPEN)")
		S1LevelKit.ping_gate_open(world_root, _kiln_gate.global_position, player)
		_kiln_gate.visible = false
		_kiln_gate.collision_layer = 0
	GameManager.set_level_info(1, 13, "THE QUARRY KILN", "KILN GATE OPEN — PROCEED TO SHAFT EXIT")
	dialogue.show_sequence([
		{
			"speaker": "Nour",
			"line": "Look closely at the back of Shard number two. Spell thirty B is carved completely backward.",
			"vo": VO_DIR + "l13_nour_spell30b.wav",
		},
		{
			"speaker": "Nour",
			"line": "Rail core salvaged. Watch the underground granite shaft east of the kiln.",
			"vo": VO_DIR + "l13_nour_exit.wav",
		},
	])


func complete_level_13() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 13, "The Quarry Kiln", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
