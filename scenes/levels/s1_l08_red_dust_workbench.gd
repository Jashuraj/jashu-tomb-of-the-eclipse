class_name LevelRedDustWorkbench
extends Node3D
## Season 1 Level 8: Red Dust Workbench (Dahshur: Red Pyramid Camp, X = 0..108 m — GDD Section 12).
## Quiet relief level unlocking Cold-Weld Gun Crafting (Air-Dart Core + Sky-Iron Bayonet)
## and camp supply economy. Includes Nour & Old Khaled camp dialogue ("stiff fingers" Plant).

const WORKBENCH_SCENE: PackedScene = preload("res://ui/cold_weld_workbench.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const NOUR_SHEET_PATH: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META_PATH: String = "res://assets/sprites/npcs/nour_sheet_meta.json"
const NPC_SHEET_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet.png"
const NPC_META_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet_meta.json"

const TEX_SAND_PATH: String = "res://assets/textures/bent_pyramid/tex_corbelled_stone.png"
const TEX_LIMESTONE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_RED_PATH: String = "res://assets/textures/red_pyramid/tex_red_pyramid_stone.png"
const BG_CAMP_PATH: String = "res://assets/textures/backgrounds/bg_l8_red_dust_workbench.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)
const CAMP_SALVAGE_GOLD: int = 280
const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

const TUT_CRAFT_PC: String = "COLD-WELD BENCH: PRESS [E] OR TAP [CRAFT] TO FUSE YOUR FIRST HYBRID WEAPON"
const TUT_CRAFT_TOUCH: String = "COLD-WELD BENCH: TAP [CRAFT] TO FUSE YOUR FIRST HYBRID WEAPON"

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _near_bench: bool = false
var _tut_craft_shown: bool = false
var _camp_talk_played: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _nour_sprite: AnimatedSprite3D = null
var _khaled_sprite: AnimatedSprite3D = null
var _workbench_overlay: ColdWeldWorkbench = null

var _mat_sand: StandardMaterial3D = null
var _mat_red_stone: StandardMaterial3D = null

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
	CraftingDB.reset_run_defaults()
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_8_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 8, "RED DUST WORKBENCH", "COLD-WELD YOUR WEAPON & HEAD TO THE RED PYRAMID")
	hud.bind_player(player)
	hud.hide_boss_bar()
	hud.craft_requested.connect(open_workbench)
	player.global_position = SPAWN_POS
	player.add_gold(CAMP_SALVAGE_GOLD)
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_camp_npcs()
	_spawn_outer_raiders()
	_build_zone_lights()
	_build_workbench_prop()
	_build_exit()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L8_CAMP, AudioManager.MUSIC_L5_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_speaker_changed):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_speaker_changed)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended_npcs):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended_npcs)


func _on_settings_changed(_s: Dictionary) -> void:
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _unhandled_input(event: InputEvent) -> void:
	if _near_bench and event.is_action_pressed(&"interact"):
		open_workbench()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
	_update_npc_facing()
	_update_triggers()


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _make_material(tex_path: String, fallback_path: String, tint: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.04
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
	_mat_sand = _make_material(TEX_SAND_PATH, "", Color(0.84, 0.56, 0.36, 1.0), 4.0, 0.90)
	_mat_red_stone = _make_material(TEX_RED_PATH, TEX_LIMESTONE_PATH, Color(0.76, 0.44, 0.32, 1.0), 3.6, 0.78)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"desert", player, BG_CAMP_PATH)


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


func _build_geometry() -> void:
	_add_solid_box("CampSandFloor", Vector3(52.0, -0.5, 0.0), Vector3(118.0, 1.0, 5.2), _mat_sand)
	_add_solid_box("CampBoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.5, 8.0, 5.0), _mat_red_stone)
	_add_solid_box("CampCrateTable", Vector3(24.0, 0.55, -0.9), Vector3(3.6, 1.1, 1.6), _mat_red_stone)
	_add_solid_box("RedPyramidSteps", Vector3(88.0, 0.25, -1.6), Vector3(22.0, 3.4, 2.2), _mat_red_stone)
	S1LevelKit.add_prop_sprite(world_root, "Boulder_L8_1", S1LevelKit.PROP_BOULDER, 42.0, 0.0, -1.8, 1.9)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L8_1", S1LevelKit.PROP_SARCOPHAGUS, 72.0, 0.0, -1.5, 2.2)


func _build_npc_sprite(node_name: String, sheet_path: String, meta_path: String, idle_key: String, talk_key: String, pos: Vector3) -> AnimatedSprite3D:
	if not (ResourceLoader.exists(sheet_path) and FileAccess.file_exists(meta_path)):
		return null
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var sheet: Texture2D = load(sheet_path)
	var meta: Dictionary = {}
	var mf: FileAccess = FileAccess.open(meta_path, FileAccess.READ)
	if mf != null:
		var parsed: Variant = JSON.parse_string(mf.get_as_text())
		mf.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			meta = parsed
	var anims: Dictionary = meta.get("animations", {})
	for cfg: Array in [[&"idle", idle_key, NPC_IDLE_FPS], [&"talk", talk_key, NPC_TALK_FPS]]:
		var aname: StringName = cfg[0]
		sf.add_animation(aname)
		sf.set_animation_speed(aname, float(cfg[2]))
		sf.set_animation_loop(aname, true)
		var cells: Array = anims.get(str(cfg[1]), {}).get("frames", [])
		for c: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(c[0]) * 256, int(c[1]) * 256, 256, 256)
			sf.add_frame(aname, atlas)
	var sp := AnimatedSprite3D.new()
	sp.name = node_name
	sp.sprite_frames = sf
	sp.pixel_size = 0.008
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.shaded = true
	sp.position = pos
	sp.flip_h = true
	sp.play(&"idle")
	world_root.add_child(sp)
	return sp


func _build_camp_npcs() -> void:
	_nour_sprite = _build_npc_sprite("NourCamp", NOUR_SHEET_PATH, NOUR_META_PATH, "nour_idle", "nour_talk", Vector3(8.5, 1.02, -0.35))
	_khaled_sprite = _build_npc_sprite("OldKhaledCamp", NPC_SHEET_PATH, NPC_META_PATH, "khaled_idle", "khaled_talk", Vector3(13.5, 1.02, -0.35))
	DialogueManager.dialogue_started.connect(_on_dialogue_speaker_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended_npcs)


func _on_dialogue_speaker_changed(speaker: String, _line: String) -> void:
	var low: String = speaker.to_lower()
	if _nour_sprite != null:
		_nour_sprite.play(&"talk" if low.contains("nour") else &"idle")
	if _khaled_sprite != null:
		_khaled_sprite.play(&"talk" if low.contains("khaled") else &"idle")


func _on_dialogue_ended_npcs() -> void:
	if _nour_sprite != null:
		_nour_sprite.play(&"idle")
	if _khaled_sprite != null:
		_khaled_sprite.play(&"idle")


func _update_npc_facing() -> void:
	for sp: AnimatedSprite3D in [_nour_sprite, _khaled_sprite]:
		if sp == null:
			continue
		var dx: float = player.global_position.x - sp.global_position.x
		if dx > NPC_FLIP_DEADZONE:
			sp.flip_h = false
		elif dx < -NPC_FLIP_DEADZONE:
			sp.flip_h = true


func _spawn_outer_raiders() -> void:
	# Keep Zone 1 camp calm (X=0..30); patrol 6 raiders along eastern Red Pyramid approach.
	S1LevelKit.spawn_smuggler(enemies_root, "Raider_L8_1", 52.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L8_1", 60.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L8_1", 68.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L8_1", 80.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L8_1", 88.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L8_1", 96.0, 0.0, player)


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(11.0, 3.6, 2.2), Color(1.0, 0.66, 0.28, 1.0), 3.0, 20.0],
		[Vector3(24.0, 3.8, 2.0), Color(0.28, 0.90, 1.0, 1.0), 2.5, 20.0],
		[Vector3(42.0, 4.0, 2.0), Color(1.0, 0.64, 0.30, 1.0), 2.7, 20.0],
		[Vector3(60.0, 4.2, 2.0), Color(1.0, 0.64, 0.32, 1.0), 2.7, 20.0],
		[Vector3(78.0, 4.3, 2.0), Color(1.0, 0.62, 0.34, 1.0), 2.8, 20.0],
		[Vector3(96.0, 4.4, 2.0), Color(1.0, 0.62, 0.34, 1.0), 2.8, 20.0],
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


func _build_workbench_prop() -> void:
	var wb_area := Area3D.new()
	wb_area.name = "ColdWeldWorkbenchArea"
	wb_area.position = Vector3(24.0, 1.2, 0.0)
	wb_area.collision_layer = 0
	wb_area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(5.0, 3.0, 3.2)
	cs.shape = bs
	wb_area.add_child(cs)
	var glow := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.8, 0.25, 1.1)
	glow.mesh = bm
	glow.position = Vector3(0.0, 0.05, -0.9)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.28, 0.92, 1.0, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.material_override = mat
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wb_area.add_child(glow)
	wb_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			_near_bench = true
			player.set_external_prompt("COLD-WELD BENCH • [E] / [CRAFT] OPEN")
	)
	wb_area.body_exited.connect(func(body: Node3D) -> void:
		if body == player:
			_near_bench = false
			player.set_external_prompt("")
	)
	interactables_root.add_child(wb_area)


func open_workbench() -> void:
	if _workbench_overlay != null and is_instance_valid(_workbench_overlay):
		return
	hud.clear_tutorial_prompt(&"l8_cold_weld")
	AudioManager.play_sfx(&"ui_click", 0.04)
	_workbench_overlay = WORKBENCH_SCENE.instantiate() as ColdWeldWorkbench
	add_child(_workbench_overlay)
	_workbench_overlay.setup(player)
	_workbench_overlay.closed.connect(func() -> void:
		_workbench_overlay = null
	)


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "RedPyramidExit"
	exit_area.position = Vector3(98.0, 1.4, 0.0)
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
	bm.albedo_color = Color(0.98, 0.62, 0.28, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player:
			complete_level_8()
	)
	interactables_root.add_child(exit_area)


func _update_triggers() -> void:
	var px: float = player.global_position.x
	if not _camp_talk_played and px >= 12.0:
		_camp_talk_played = true
		dialogue.show_sequence([
			{
				"speaker": "Jashu",
				"line": "Khaled, pass me that bare iron bayonet strip for the weld.",
				"vo": VO_DIR + "l8_jashu_iron.wav",
			},
			{
				"speaker": "Old Khaled",
				"line": "No, keep raw iron away from my hands. Stiff fingers cannot touch old metal.",
				"vo": VO_DIR + "l8_khaled_refuse.wav",
			},
		])
	if not _tut_craft_shown and px >= 18.0 and px <= 34.0:
		_tut_craft_shown = true
		hud.set_tutorial_prompt(&"l8_cold_weld", TUT_CRAFT_PC, TUT_CRAFT_TOUCH)


func _play_opening_dialogue() -> void:
	dialogue.show_sequence([
		{
			"speaker": "Nour",
			"line": "Quiet night finally. Test the Cold-Weld bench before we enter the Red Pyramid corbel halls.",
			"vo": VO_DIR + "l8_nour_camp.wav",
		},
		{
			"speaker": "Old Khaled",
			"line": "Drink hot tea first, my boy. I am just the farmer who keeps the kettle warm.",
			"vo": VO_DIR + "l8_khaled_tea.wav",
		},
	])


func complete_level_8() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"Red Pyramid entrance lies just east of the ridge. Time to find Shard number two.",
		VO_DIR + "l8_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		8,
		"Red Dust Workbench",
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
