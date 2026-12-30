class_name LevelCairoMuseum
extends Node3D
## Season 1 Level 2: Hall of Erased Faces (Cairo Museum Archive Vaults, X = 0..188 m).
## Introduces Nour, chiseled King Senet statues (Plant), Stone Recall unlock, and Mind Room #1.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const NPC_SHEET_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet.png"
const NPC_META_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet_meta.json"
const NOUR_SHEET_PATH: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META_PATH: String = "res://assets/sprites/npcs/nour_sheet_meta.json"

const TEX_MARBLE_PATH: String = "res://assets/textures/cairo_museum/tex_museum_marble.png"
const TEX_WALL_PATH: String = "res://assets/textures/cairo_museum/tex_museum_wall.png"
const TEX_PILLAR_PATH: String = "res://assets/textures/cairo_museum/tex_museum_pillar.png"
const TEX_WOOD_CASE_PATH: String = "res://assets/textures/cairo_museum/tex_museum_wood_case.png"

const VO_DIR: String = "res://assets/audio/vo/"
const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

const TUT_RECALL_PC: String = "[Q] / [MIND BUTTON] ACTIVATE STONE RECALL"
const TUT_RECALL_TOUCH: String = "[RECALL BUTTON] ACTIVATE STONE RECALL"
const TUT_MIND_ROOM_HINT: String = "SCRUB TIMELINE [A / D]  •  INSPECT CLUES  •  [E] SHATTER MIND LIE"

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _combat_music_active: bool = false
var _combat_cooldown: float = 0.0
var _secret_unlocked: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _tariq_sprite: AnimatedSprite3D = null
var _nour_sprite: AnimatedSprite3D = null
var _recall_zone: StoneRecallZone = null
var _vault_gate: StaticBody3D = null
var _secret_case: Node3D = null
var _rifle_m2_1: IronWingRifle = null
var _active_mind_room: MindRoomOverlay = null
var _tut_recall_shown: bool = false
var _tut_sniper_done: bool = false

var _mat_marble: StandardMaterial3D = null
var _mat_wall: StandardMaterial3D = null
var _mat_pillar: StandardMaterial3D = null
var _mat_wood_case: StandardMaterial3D = null

@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var dialogue: DialogueOverlay = $DialogueOverlay
@onready var flash_rect: ColorRect = $FlashLayer/FlashRect
@onready var world_root: Node3D = $Geometry
@onready var interactables_root: Node3D = $Interactables
@onready var enemies_root: Node3D = $Enemies


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	GameManager.clear_level_run_state()
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_2_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path
	GameManager.set_active_power(&"stone_recall")
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "INVESTIGATE ARCHIVE VAULTS WITH STONE RECALL")
	hud.bind_player(player)
	player.global_position = Vector3(2.0, 0.5, 0.0)
	player.died.connect(_on_player_died)
	player.stone_recall_requested.connect(_open_mind_room)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_erased_statues()
	_build_npcs()
	_build_zone_lights()
	_build_interactables_and_echo()
	_spawn_enemies()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music(AudioManager.MUSIC_L2_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if player != null and is_instance_valid(player):
		if player.stone_recall_requested.is_connected(_open_mind_room):
			player.stone_recall_requested.disconnect(_open_mind_room)
	if hud != null and is_instance_valid(hud):
		hud.set_sniper_beacon(Vector2.ZERO, false)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_speaker_changed):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_speaker_changed)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended_npcs):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended_npcs)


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
		_update_combat_music(0.10)

	_update_npc_facing()
	_update_tutorials_and_beacon()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Jump at the carved sandstone wall and hold D to cross the shaft.")


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _update_combat_music(step_sec: float) -> void:
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		return
	var near_enemy: bool = false
	for node: Node in enemies_root.get_children():
		var en: Node3D = node as Node3D
		if en == null or not is_instance_valid(en):
			continue
		if "is_dead" in en and bool(en.get("is_dead")):
			continue
		var rng_lim: float = 16.0 if absf(en.global_position.z) > 1.0 else 13.0
		if absf(en.global_position.x - player.global_position.x) <= rng_lim:
			near_enemy = true
			break
	if near_enemy:
		_combat_cooldown = 4.0
		if not _combat_music_active:
			_combat_music_active = true
			AudioManager.play_music(AudioManager.MUSIC_L2_COMBAT, 1.0)
	elif _combat_music_active:
		_combat_cooldown -= step_sec
		if _combat_cooldown <= 0.0:
			_combat_music_active = false
			AudioManager.play_music(AudioManager.MUSIC_L2_EXPLORE, 1.4)


func _make_material(tex_path: String, fallback_col: Color, tile_size_m: float, roughness_val: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE if ResourceLoader.exists(tex_path) else fallback_col
	mat.roughness = roughness_val
	mat.metallic = 0.06
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_size_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	return mat


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"museum", player, "res://assets/textures/backgrounds/bg_l2_cairo_museum.png")


func _init_materials() -> void:
	_mat_marble = _make_material(TEX_MARBLE_PATH, Color(0.55, 0.50, 0.44, 1.0), 3.6, 0.28)
	_mat_wall = _make_material(TEX_WALL_PATH, Color(0.46, 0.40, 0.31, 1.0), 4.0, 0.84)
	_mat_pillar = _make_material(TEX_PILLAR_PATH, Color(0.58, 0.48, 0.34, 1.0), 3.2, 0.72)
	_mat_wood_case = _make_material(TEX_WOOD_CASE_PATH, Color(0.32, 0.20, 0.13, 1.0), 2.2, 0.46)


func _add_box_body(parent: Node3D, node_name: String, pos: Vector3, sz: Vector3, layer: int = 1, mat_override: StandardMaterial3D = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = layer
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = sz
	cs.shape = shape
	body.add_child(cs)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = sz
	mi.mesh = mesh
	mi.material_override = mat_override
	body.add_child(mi)
	parent.add_child(body)
	return body


func _build_geometry() -> void:
	# Zone 1: Archive Entry Gallery (X = -4..46)
	_add_box_body(world_root, "GalleryFloor", Vector3(21.0, -0.5, 0.0), Vector3(50.0, 1.0, 3.6), 1, _mat_marble)
	_add_box_body(world_root, "BackWallZ1", Vector3(21.0, 3.2, -3.8), Vector3(50.0, 7.6, 0.6), 0, _mat_wall)
	_add_box_body(world_root, "DisplayCaseA", Vector3(18.0, 0.65, -1.3), Vector3(2.8, 1.3, 1.1), 1, _mat_wood_case)
	_add_box_body(world_root, "DisplayCaseB", Vector3(29.0, 0.65, -1.3), Vector3(2.8, 1.3, 1.1), 1, _mat_wood_case)

	# Zone 2: 10 m sunken vault shaft (46..56) with carved sandstone wall-run panel
	var wr_wall := _add_box_body(world_root, "WallRunM2_Wall", Vector3(51.0, 2.3, -0.95), Vector3(11.0, 3.4, 0.4), 32, _mat_pillar)
	var chalk_mat := StandardMaterial3D.new()
	chalk_mat.albedo_color = Color(0.84, 0.81, 0.74, 0.44)
	chalk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_mat.roughness = 0.95
	for i: int in 6:
		var t: float = float(i) / 5.0 - 0.5
		var strip := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.9 if i % 2 == 0 else 0.52, 0.055, 0.025)
		strip.mesh = sm
		strip.material_override = chalk_mat
		strip.position = Vector3(t * 9.0, -0.25 + float((i * 3) % 5) * 0.24 - 0.25, 0.22)
		strip.rotation_degrees = Vector3(0.0, 0.0, -4.0 if i % 2 == 0 else 3.5)
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wr_wall.add_child(strip)
	var wr_zone := WallRunZone.new()
	wr_zone.name = "WallRunM2"
	wr_zone.position = Vector3(51.0, 2.3, -0.45)
	var wr_cs := CollisionShape3D.new()
	var wr_box := BoxShape3D.new()
	wr_box.size = Vector3(11.4, 2.8, 2.2)
	wr_cs.shape = wr_box
	wr_zone.add_child(wr_cs)
	interactables_root.add_child(wr_zone)

	# Zone 2 Shattered Vault Floor (56..86) + Back wall + Vault Gate blocking Zone 3 until Mind Lie shatters
	_add_box_body(world_root, "VaultFloor", Vector3(71.0, -0.5, 0.0), Vector3(30.0, 1.0, 3.6), 1, _mat_marble)
	_add_box_body(world_root, "BackWallZ2", Vector3(71.0, 3.2, -3.8), Vector3(30.0, 7.6, 0.6), 0, _mat_wall)
	_vault_gate = _add_box_body(world_root, "VaultGate", Vector3(79.0, 2.0, 0.0), Vector3(0.8, 4.0, 3.2), 1, _mat_pillar)

	# Zone 3: Guarded Wing (86..152) + Layer 2 upper gallery balcony (Z = -4.0)
	_add_box_body(world_root, "WingFloor", Vector3(119.0, -0.5, 0.0), Vector3(66.0, 1.0, 3.6), 1, _mat_marble)
	_add_box_body(world_root, "BackWallZ3", Vector3(119.0, 3.4, -5.6), Vector3(66.0, 8.0, 0.6), 0, _mat_wall)
	_add_box_body(world_root, "UpperGalleryL2", Vector3(118.0, 1.8, -4.0), Vector3(54.0, 0.8, 2.8), 1, _mat_pillar)
	_add_box_body(world_root, "PillarCover1", Vector3(106.0, 1.8, -1.6), Vector3(1.2, 3.6, 1.2), 0, _mat_pillar)
	_add_box_body(world_root, "PillarCover2", Vector3(132.0, 1.8, -1.6), Vector3(1.2, 3.6, 1.2), 0, _mat_pillar)

	# Zone 4: Metro Roof Exit Wing (152..188)
	_add_box_body(world_root, "ExitFloor", Vector3(170.0, -0.5, 0.0), Vector3(36.0, 1.0, 3.6), 1, _mat_marble)
	_add_box_body(world_root, "BackWallZ4", Vector3(170.0, 3.2, -3.8), Vector3(36.0, 7.6, 0.6), 0, _mat_wall)


func _build_erased_statues() -> void:
	# Environmental Plant: King Senet statues with visibly chiseled-off flat faces.
	for idx: int in 3:
		var sx: float = 14.0 + float(idx) * 10.0
		var base := MeshInstance3D.new()
		base.name = "ErasedStatue_%d" % idx
		var p_mesh := BoxMesh.new()
		p_mesh.size = Vector3(1.2, 1.0, 1.2)
		base.mesh = p_mesh
		base.material_override = _mat_wood_case
		base.position = Vector3(sx, 0.5, -2.5)
		world_root.add_child(base)

		var torso := MeshInstance3D.new()
		var t_mesh := BoxMesh.new()
		t_mesh.size = Vector3(0.75, 1.8, 0.65)
		torso.mesh = t_mesh
		torso.material_override = _mat_pillar
		torso.position = Vector3(0.0, 1.4, 0.0)
		base.add_child(torso)

		# Chiseled flat face plate (slightly lighter rough stone).
		var face := MeshInstance3D.new()
		var f_mesh := BoxMesh.new()
		f_mesh.size = Vector3(0.42, 0.42, 0.14)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.68, 0.60, 0.46, 1.0)
		face.mesh = f_mesh
		face.material_override = fmat
		face.position = Vector3(0.0, 1.08, 0.28)
		torso.add_child(face)


func _load_npc_sprite(npc_name: String, sheet_path: String, meta_path: String, idle_key: String, talk_key: String, pos: Vector3) -> AnimatedSprite3D:
	if not ResourceLoader.exists(sheet_path) or not FileAccess.file_exists(meta_path):
		return null
	var sheet: Texture2D = load(sheet_path)
	var mf: FileAccess = FileAccess.open(meta_path, FileAccess.READ)
	if mf == null:
		return null
	var parsed: Variant = JSON.parse_string(mf.get_as_text())
	mf.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	var anims: Dictionary = (parsed as Dictionary).get("animations", {})

	var s := AnimatedSprite3D.new()
	s.name = npc_name
	s.position = pos
	s.pixel_size = 0.008
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.shaded = true
	s.flip_h = true
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for pair_def: Array in [[&"idle", idle_key, NPC_IDLE_FPS], [&"talk", talk_key, NPC_TALK_FPS]]:
		var target_name: StringName = pair_def[0]
		var meta_key: String = pair_def[1]
		var fps: float = float(pair_def[2])
		if not anims.has(meta_key):
			continue
		sf.add_animation(target_name)
		sf.set_animation_speed(target_name, fps)
		sf.set_animation_loop(target_name, true)
		for cell: Variant in anims[meta_key]["frames"]:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(cell[0]) * 256, int(cell[1]) * 256, 256, 256)
			sf.add_frame(target_name, atlas)
	s.sprite_frames = sf
	if sf.has_animation(&"idle"):
		s.play(&"idle")
	world_root.add_child(s)
	return s


func _build_npcs() -> void:
	_tariq_sprite = _load_npc_sprite("DrTariq", NPC_SHEET_PATH, NPC_META_PATH, "tariq_idle", "tariq_talk", Vector3(5.6, 1.024, -0.7))
	_nour_sprite = _load_npc_sprite("Nour", NOUR_SHEET_PATH, NOUR_META_PATH, "nour_idle", "nour_talk", Vector3(9.4, 1.024, -0.7))
	DialogueManager.dialogue_started.connect(_on_dialogue_speaker_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended_npcs)


func _set_npc_anim_if_changed(npc: AnimatedSprite3D, anim_name: StringName) -> void:
	if npc != null and is_instance_valid(npc) and npc.animation != anim_name:
		npc.play(anim_name)


func _update_npc_facing() -> void:
	if player == null or not is_instance_valid(player):
		return
	var px: float = player.global_position.x
	for npc: AnimatedSprite3D in [_tariq_sprite, _nour_sprite]:
		if npc == null or not is_instance_valid(npc):
			continue
		var dx: float = px - npc.global_position.x
		if dx > NPC_FLIP_DEADZONE:
			npc.flip_h = false
		elif dx < -NPC_FLIP_DEADZONE:
			npc.flip_h = true


func _on_dialogue_speaker_changed(speaker: String, _line: String) -> void:
	var low: String = speaker.to_lower()
	_set_npc_anim_if_changed(_tariq_sprite, &"talk" if low.contains("tariq") else &"idle")
	_set_npc_anim_if_changed(_nour_sprite, &"talk" if low.contains("nour") else &"idle")


func _on_dialogue_ended_npcs() -> void:
	_set_npc_anim_if_changed(_tariq_sprite, &"idle")
	_set_npc_anim_if_changed(_nour_sprite, &"idle")


func _build_zone_lights() -> void:
	var positions: Array[Vector3] = [
		Vector3(8.0, 4.4, 2.2),
		Vector3(30.0, 4.4, 2.2),
		Vector3(50.0, 4.4, 2.2),
		Vector3(68.0, 4.4, 2.2),
		Vector3(88.0, 4.4, 2.2),
		Vector3(106.0, 4.4, 2.2),
		Vector3(122.0, 4.4, 2.2),
		Vector3(136.0, 4.4, 2.2),
		Vector3(154.0, 4.4, 2.2),
		Vector3(172.0, 4.4, 2.2),
	]
	for i: int in positions.size():
		var l := OmniLight3D.new()
		l.name = "MuseumLamp_%d" % i
		l.position = positions[i]
		l.light_color = Color(1.0, 0.78, 0.44, 1.0)
		l.light_energy = 2.1
		l.omni_range = 20.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	_update_active_lights()


func _build_interactables_and_echo() -> void:
	# Checkpoint #1 before Mind Room #1
	var cp := CheckpointLamp.new()
	cp.name = "CheckpointMuseum62"
	cp.checkpoint_id = "cp_museum_62"
	cp.position = Vector3(61.5, 1.2, 0.0)
	var cp_cs := CollisionShape3D.new()
	var cp_shape := BoxShape3D.new()
	cp_shape.size = Vector3(1.8, 2.8, 2.4)
	cp_cs.shape = cp_shape
	cp.add_child(cp_cs)
	interactables_root.add_child(cp)

	# Mind Room #1: Shattered Vault Break-In
	_recall_zone = StoneRecallZone.new()
	_recall_zone.name = "VaultRecallZone"
	_recall_zone.position = Vector3(69.0, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "m2_l2_vault_breakin",
		"title": "Vault Break-In",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "Night guard walks past the chiseled King Senet statue. The outer lock is intact.",
				"echoes": [
					{
						"id": "guard_before",
						"sheet": "smuggler",
						"cell": Vector2i(0, 0),
						"world_pos": Vector3(67.2, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_guard_patrol",
						"title": "Intact Front Lock",
						"note": "Minutes before midnight the museum front lock had zero pry scratches or broken brass.",
						"world_pos": Vector3(67.2, 1.85, -0.4),
						"is_mind_lie": false,
						"lie_hint": "The night watch report confirms this. Check the EVENT step closely.",
					},
				],
			},
			{
				"label": "EVENT",
				"summary": "The memory shows Kareem forcing the front lock with a crowbar while the door hinges swing from INSIDE.",
				"echoes": [
					{
						"id": "intruder_event",
						"sheet": "smuggler",
						"cell": Vector2i(2, 2),
						"world_pos": Vector3(69.5, 1.024, -0.8),
						"flip_h": true,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
						"is_lie_flicker": true,
					},
					{
						"id": "archive_shadow",
						"sheet": "npc",
						"cell": Vector2i(4, 0),
						"world_pos": Vector3(71.4, 1.024, -1.0),
						"flip_h": true,
						"tint": Color(0.20, 0.78, 0.95, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_inside_hinges_lie",
						"title": "Crowbar Marks vs Inside Hinges",
						"note": "Your memory blames Kareem's crowbar, yet the hidden brass wall hinges opened smoothly from INSIDE the vault.",
						"world_pos": Vector3(69.5, 1.92, -0.4),
						"is_mind_lie": true,
						"reveal_note": "CONTRADICTION EXPOSED: Someone inside unlocked the secret wall hinges before Kareem ever arrived!",
					},
				],
			},
			{
				"label": "AFTER",
				"summary": "The relic case stands empty. Fresh limestone dust leads behind the hidden alcove.",
				"echoes": [
					{
						"id": "after_echo",
						"sheet": "npc",
						"cell": Vector2i(0, 0),
						"world_pos": Vector3(70.6, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.24, 0.88, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_limestone_dust",
						"title": "Limestone Dust Trail",
						"note": "Fine stone powder tracks directly beneath the hidden relic case frame.",
						"world_pos": Vector3(70.6, 1.45, -0.4),
						"is_mind_lie": false,
						"lie_hint": "The dust trail is real. Check who actually opened the door in EVENT.",
					},
				],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(_on_mind_lie_broken)
	interactables_root.add_child(_recall_zone)

	# Secret Relic Case revealed when Mind Lie #1 shatters (real chest sprite, zero yellow box!).
	var c_root := Node3D.new()
	c_root.name = "SecretRelicCase"
	c_root.position = Vector3(74.2, 0.0, -1.2)
	if ResourceLoader.exists("res://assets/sprites/props/prop_loot_chest.png"):
		var csp := Sprite3D.new()
		var ctex: Texture2D = load("res://assets/sprites/props/prop_loot_chest.png") as Texture2D
		csp.texture = ctex
		csp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		csp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		csp.shaded = true
		csp.pixel_size = 1.15 / maxf(float(ctex.get_height()), 1.0)
		csp.position = Vector3(0.0, 0.56, 0.0)
		c_root.add_child(csp)
	_secret_case = c_root as Node3D
	interactables_root.add_child(c_root)

	# Lane portals for optional upper gallery stealth flank
	for px: float in [92.0, 142.0]:
		var pf := _make_lane_portal("PortalFront_%d" % int(px), Vector3(px, 1.5, 0.0))
		var pb := _make_lane_portal("PortalBack_%d" % int(px), Vector3(px, 1.5, -4.0))
		interactables_root.add_child(pf)
		interactables_root.add_child(pb)

	# Supply Chest in Wing 3
	var chest := LootChest.new()
	chest.name = "ArchiveSupplyCase"
	chest.position = Vector3(145.0, 0.35, 0.0)
	chest.gold_reward = 100
	chest.ammo_reward = 12
	chest.heal_reward = 35
	var ccs := CollisionShape3D.new()
	var csh := BoxShape3D.new()
	csh.size = Vector3(1.2, 1.2, 1.6)
	ccs.shape = csh
	chest.add_child(ccs)
	var cmi := MeshInstance3D.new()
	var cbm := BoxMesh.new()
	cbm.size = Vector3(0.9, 0.7, 0.9)
	cmi.mesh = cbm
	cmi.material_override = _mat_wood_case
	chest.add_child(cmi)
	interactables_root.add_child(chest)

	# Exit marker to Cairo Metro Roof
	var exit_zone := LevelExitVan.new()
	exit_zone.name = "MetroRoofExit"
	exit_zone.position = Vector3(176.0, 1.2, 0.0)
	var ecs := CollisionShape3D.new()
	var esh := BoxShape3D.new()
	esh.size = Vector3(3.0, 2.8, 2.8)
	ecs.shape = esh
	exit_zone.add_child(ecs)
	var emi := MeshInstance3D.new()
	var ebm := BoxMesh.new()
	ebm.size = Vector3(2.4, 3.0, 1.6)
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(0.23, 0.91, 1.0, 0.75)
	emat.emission_enabled = true
	emat.emission = Color(0.23, 0.91, 1.0, 1.0)
	emat.emission_energy_multiplier = 0.6
	emi.mesh = ebm
	emi.material_override = emat
	exit_zone.add_child(emi)
	exit_zone.exit_reached.connect(func(_p: JashuPlayer) -> void: complete_level_2())
	interactables_root.add_child(exit_zone)


func _make_lane_portal(node_name: String, pos: Vector3) -> LanePortal:
	var p := LanePortal.new()
	p.name = node_name
	p.position = pos
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.2, 3.0, 1.4)
	cs.shape = sh
	p.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 3.0, 0.18)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.23, 0.91, 1.0, 0.30)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.mesh = bm
	mi.material_override = mat
	p.add_child(mi)
	return p


func _spawn_enemies() -> void:
	for def: Array in [
		["Smuggler_M2_1", Vector3(98.0, 0.3, 0.0), false],
		["Smuggler_M2_2", Vector3(114.0, 0.3, 0.0), true],
	]:
		var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
		sm.name = str(def[0])
		sm.position = def[1]
		sm.force_red_first = bool(def[2])
		sm.defeated.connect(_on_enemy_defeated)
		enemies_root.add_child(sm)
		sm.set_player_ref(player)

	# Knife Flanker debut + Breacher Shotgunner in Cairo Museum gallery (6 enemies).
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_M2_1", 106.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_M2_2", 136.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_M2_1", 148.0, 0.0, player)

	_rifle_m2_1 = RIFLE_SCENE.instantiate() as IronWingRifle
	_rifle_m2_1.name = "Rifle_M2_1"
	_rifle_m2_1.position = Vector3(124.0, 2.336, -4.0)
	_rifle_m2_1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(_rifle_m2_1)
	_rifle_m2_1.set_player_ref(player)


func _on_enemy_defeated(gold_drop: int, ammo_drop: int) -> void:
	player.add_gold(gold_drop)
	player.add_ammo(ammo_drop)
	AudioManager.play_sfx(&"gold_pickup", 0.06, -4.0)


func _update_tutorials_and_beacon() -> void:
	var px: float = player.global_position.x
	if not _secret_unlocked and px >= 58.0 and px < 80.0 and _active_mind_room == null:
		if not _tut_recall_shown or hud.get_active_tutorial_id() != &"l2_stone_recall":
			_tut_recall_shown = true
			hud.set_tutorial_prompt(&"l2_stone_recall", TUT_RECALL_PC, TUT_RECALL_TOUCH)
	elif _secret_unlocked and hud.get_active_tutorial_id() == &"l2_stone_recall":
		hud.clear_tutorial_prompt(&"l2_stone_recall")

	# Pulsing beacon reticle on Wing 3 background sniper until defeated.
	var r_alive: bool = (_rifle_m2_1 != null and is_instance_valid(_rifle_m2_1) and not _rifle_m2_1.is_dead)
	if not r_alive:
		if not _tut_sniper_done:
			_tut_sniper_done = true
			hud.clear_tutorial_prompt(&"l2_bg_sniper")
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif px >= 108.0 and _active_mind_room == null:
		if hud.get_active_tutorial_id() != &"l2_bg_sniper":
			hud.set_tutorial_prompt(
				&"l2_bg_sniper",
				"BACKGROUND SNIPER! PRESS [F] OR CLICK TARGET TO SHOOT",
				"BACKGROUND SNIPER! TAP [SHOOT] TO AUTO-FIRE"
			)
		if player.camera != null:
			var tp: Vector3 = _rifle_m2_1.global_position + Vector3(0.0, 1.25, 0.0)
			hud.set_sniper_beacon(
				player.camera.unproject_position(tp) if not player.camera.is_position_behind(tp) else Vector2.ZERO,
				not player.camera.is_position_behind(tp)
			)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _open_mind_room(zone: Node) -> void:
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		return
	var rz: StoneRecallZone = zone as StoneRecallZone
	if rz == null:
		return
	hud.clear_tutorial_prompt(&"l2_stone_recall")
	_active_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_active_mind_room)
	_active_mind_room.setup(player, rz)
	var hint_lbl: Label = _active_mind_room.get_node_or_null("SafeArea/RootVBox/BottomPanel/BottomVBox/HintLabel") as Label
	if hint_lbl != null:
		hint_lbl.text = TUT_MIND_ROOM_HINT
	_active_mind_room.closed.connect(func() -> void:
		_active_mind_room = null
	)


func _on_mind_lie_broken(_echo_id: StringName, _clue_id: StringName, _secret_note: String) -> void:
	if _secret_unlocked:
		return
	_secret_unlocked = true
	player.add_gold(200)
	AudioManager.play_sfx(&"gold_pickup", 0.04, -2.0)
	if _secret_case != null:
		for ch: Node in _secret_case.get_children():
			if ch is Sprite3D:
				(ch as Sprite3D).modulate = Color(1.32, 1.24, 0.96, 1.0)
	if _vault_gate != null:
		var tw: Tween = create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_vault_gate, "position:y", 6.2, 0.75)
		_vault_gate.collision_layer = 0
	DialogueManager.show_line(
		"Dr. Tariq",
		"Hidden hinges from the inside? That cannot be right. Hurry toward the east wing before security locks down.",
		VO_DIR + "l2_mind_reveal.wav"
	)
	GameManager.set_level_info(1, 2, "HALL OF ERASED FACES", "CLEAR EAST WING & REACH METRO ROOF")


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Dr. Tariq",
			"line": "Kareem's crew hit the archive vault an hour ago. Touch the cracked limestone floor and use Stone Recall to see what they took.",
			"vo": VO_DIR + "l2_tariq_brief.wav",
		},
		{
			"speaker": "Nour",
			"line": "My signal scanner is spiking behind that sealed wall. Notice how every King Senet statue here has its face chiseled off?",
			"vo": VO_DIR + "l2_nour_intro.wav",
		},
		{
			"speaker": "Jashu",
			"line": "Not stolen. Erased. Like someone wanted nobody to remember who he was.",
			"vo": VO_DIR + "l2_jashu_statues.wav",
		},
		{
			"speaker": "Nour",
			"line": "Front lock has fresh crowbar paint, yet the hinges sit inside the wall. Something does not add up.",
			"vo": VO_DIR + "l2_nour_scan.wav",
		},
		{
			"speaker": "Jashu",
			"line": "Time to look inside the stone. Let's see the real break-in.",
			"vo": VO_DIR + "l2_jashu_recall.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_2() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"Got the Scarab frequency. Meet me up on the Cairo metro viaduct before sunrise.",
		VO_DIR + "l2_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		2,
		"Hall of Erased Faces",
		_elapsed_sec,
		player.gold,
		player.shards,
		GameManager.current_mind_lies_broken,
		1,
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
