class_name LevelPierNine
extends Node3D
## Season 1 Level 1: Rain on Pier Nine (Zones 1-5, X = 0..230 m) per GDD Section 12.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const NPC_SHEET_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet.png"
const NPC_META_PATH: String = "res://assets/sprites/npcs/tariq_khaled_sheet_meta.json"
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const TEX_CONCRETE_PATH: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const TEX_BRICK_PATH: String = "res://assets/textures/pier_nine/tex_warehouse_brick.png"
const TEX_CONTAINER_PATH: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const TEX_BARGE_WOOD_PATH: String = "res://assets/textures/pier_nine/tex_barge_wood.png"
const TEX_CRATE_PATH: String = "res://assets/textures/pier_nine/tex_ancient_crate.png"

const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

const TUT1_PC: String = "MOVE: [A / D]  •  JUMP: [SPACE]"
const TUT1_TOUCH: String = "MOVE: [LEFT / RIGHT]  •  JUMP: [JUMP BUTTON]"
const TUT2_PC: String = "WALL-RUN: JUMP AT THE CHALKED WALL + HOLD [D]  •  TAP [SPACE] TO WALL-KICK"
const TUT2_TOUCH: String = "WALL-RUN: [JUMP] AT CHALKED WALL + HOLD [RIGHT]  •  TAP [JUMP] TO WALL-KICK"
const TUT3_PC: String = "MELEE FIGHT: [J / L-CLICK] SLASH  •  [I / R-CLICK] PARRY  •  [K / SHIFT] DODGE"
const TUT3_TOUCH: String = "MELEE FIGHT: [SLASH] ATTACK  •  [PARRY] DEFLECT  •  [DODGE] ROLL"
const TUT4_PC: String = "RED ATTACK! PRESS [F / L] TO GUN-PARRY & STUN"
const TUT4_TOUCH: String = "RED ATTACK! TAP [SHOOT] TO GUN-PARRY & STUN"
const TUT5_PC: String = "BACKGROUND SNIPER! PRESS [F / L] OR CLICK TARGET TO SHOOT"
const TUT5_TOUCH: String = "BACKGROUND SNIPER! TAP [SHOOT] TO AUTO-FIRE"

var _elapsed_sec: float = 0.0
var _flashback_triggered: bool = false
var _clues_inspected: int = 0
var _alarm_active: bool = false
var _alarm_remaining: float = 45.0
var _level_done: bool = false
var _death_shown: bool = false
var _tut_deflect_shown: bool = false
var _tut_gun_parry_shown: bool = false
var _tut_bg_shown: bool = false
var _light_check_timer: float = 0.0
var _tut_token: int = 0
var _clue_nodes: Array[Area3D] = []
var _zone_lights: Array[OmniLight3D] = []
var _rain_mm: Node3D = null
var _rain_splashes: CPUParticles3D = null
var _swing_beam: StaticBody3D = null
var _swing_base_x: float = 212.0
var _swing_time: float = 0.0
var _alarm_light: OmniLight3D = null
var _tariq_sprite: AnimatedSprite3D = null
var _khaled_sprite: AnimatedSprite3D = null
var _smuggler_z3_1: SmugglerMelee = null
var _smuggler_z3_2: SmugglerMelee = null
var _rifle_z3_1: IronWingRifle = null

var _intro_dismissed: bool = false
var _tut1_spawn_x: float = 2.0
var _tut1_moved: bool = false
var _tut1_jumped: bool = false
var _tut1_done: bool = false
var _tut2_entered_wall_run: bool = false
var _tut2_done: bool = false
var _tut3_done: bool = false
var _tut4_active: bool = false
var _tut4_done: bool = false
var _tut5_shown: bool = false
var _tut5_done: bool = false

var _combat_music_active: bool = false
var _combat_cooldown: float = 0.0
var _mat_concrete: StandardMaterial3D = null
var _mat_brick_wall: StandardMaterial3D = null
var _mat_container: StandardMaterial3D = null
var _mat_wood: StandardMaterial3D = null
var _mat_crate: StandardMaterial3D = null
var _mat_steel: StandardMaterial3D = null
var _mat_iron: StandardMaterial3D = null
var _mat_brass: StandardMaterial3D = null
var _barge_crate_prompt: Label3D = null
var _barge_crate_node: Area3D = null

@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var dialogue: DialogueOverlay = $DialogueOverlay
@onready var flash_rect: ColorRect = $FlashLayer/FlashRect
@onready var alarm_label: Label = $FlashLayer/AlarmLabel
@onready var world_root: Node3D = $Geometry
@onready var enemies_root: Node3D = $Enemies
@onready var interactables_root: Node3D = $Interactables


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	GameManager.clear_level_run_state()
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_1_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "REACH PIER NINE BARGE")
	hud.bind_player(player)
	player.global_position = Vector3(2.0, 0.5, 0.0)
	_tut1_spawn_x = player.global_position.x
	player.died.connect(_on_player_died)
	player.wall_run_state_changed.connect(_on_player_wall_run_changed)
	player.gun_parry_fired.connect(_on_player_gun_parry_fired)
	GameManager.apply_graphics_preset_to_lights(self, str(SaveManager.get_settings().get("graphics_preset", "medium")))
	SaveManager.settings_changed.connect(func(s: Dictionary) -> void:
		GameManager.apply_graphics_preset_to_lights(self, str(s.get("graphics_preset", "medium")))
	)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_npcs()
	_build_rain_multimesh()
	_build_zone_lights()
	_build_interactables_and_triggers()
	_spawn_enemies()
	_play_opening_dialogue()
	AudioManager.play_music(AudioManager.MUSIC_L1_EXPLORE, 1.0)
	AudioManager.set_rain_ambience(true)
	AudioManager.set_harbor_alarm(false)


func _exit_tree() -> void:
	_tut_token += 1
	Engine.time_scale = 1.0
	AudioManager.stop_all_ambience()
	if player != null and is_instance_valid(player):
		if player.wall_run_state_changed.is_connected(_on_player_wall_run_changed):
			player.wall_run_state_changed.disconnect(_on_player_wall_run_changed)
		if player.gun_parry_fired.is_connected(_on_player_gun_parry_fired):
			player.gun_parry_fired.disconnect(_on_player_gun_parry_fired)
	if hud != null and is_instance_valid(hud):
		hud.set_sniper_beacon(Vector2.ZERO, false)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_speaker_changed):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_speaker_changed)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended_npcs):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended_npcs)


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta

	# Keep animated harbor rain & wet-deck splashes centered on camera X.
	if _rain_mm != null:
		_rain_mm.global_position = Vector3(player.global_position.x, player.global_position.y + 8.5, 0.8)
	if _rain_splashes != null:
		_rain_splashes.global_position = Vector3(player.global_position.x, 0.06, 0.0)

	# Swing cargo beam gently in Zone 5.
	if _swing_beam != null:
		_swing_time += delta
		_swing_beam.position.x = _swing_base_x + sin(_swing_time * 1.4) * 2.2

	# 10 Hz light budget cull + combat music crossfade check.
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
		_update_combat_music(0.10)

	_update_npc_facing()
	_update_ambient_dialogue_dismiss()
	_update_barge_crate_prompt()
	_update_level_tutorials()

	if _alarm_active:
		_alarm_remaining -= delta
		alarm_label.visible = true
		alarm_label.text = "HARBOR ALARM — ESCAPE: %02ds" % maxi(0, int(ceilf(_alarm_remaining)))
		if _alarm_light != null:
			_alarm_light.visible = true
			_alarm_light.light_energy = 2.6 if fmod(_alarm_remaining * 3.0, 1.0) > 0.45 else 0.4
			_alarm_light.global_position = Vector3(player.global_position.x + 2.0, 4.2, 2.0)
		if _alarm_remaining <= 0.0:
			_on_player_died("Tip: Chain wall-runs and dodge-roll under sniper shots to beat the alarm.")

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Sprint into dark teal dock walls to wall-run across gaps.")


func _update_active_lights() -> void:
	var px: float = player.global_position.x
	var ranked: Array[Dictionary] = []
	for l: OmniLight3D in _zone_lights:
		ranked.append({"light": l, "dist": absf(l.global_position.x - px)})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	var cap: int = 2 if _alarm_active else 3
	for i: int in ranked.size():
		(ranked[i]["light"] as OmniLight3D).visible = (i < cap)


func _update_combat_music(step_sec: float) -> void:
	var near_enemy: bool = false
	if not _alarm_active:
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
	var want_combat: bool = _alarm_active or near_enemy
	if want_combat:
		_combat_cooldown = 4.0
		if not _combat_music_active:
			_combat_music_active = true
			AudioManager.play_music(AudioManager.MUSIC_L1_COMBAT, 1.0)
	elif _combat_music_active:
		_combat_cooldown -= step_sec
		if _combat_cooldown <= 0.0:
			_combat_music_active = false
			AudioManager.play_music(AudioManager.MUSIC_L1_EXPLORE, 1.4)


func _make_world_material(tex_path: String, fallback_col: Color, tile_size_m: float, roughness_val: float, triplanar: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE if ResourceLoader.exists(tex_path) else fallback_col
	mat.roughness = roughness_val
	mat.metallic = 0.08
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		if triplanar:
			mat.uv1_triplanar = true
			var inv: float = 1.0 / maxf(tile_size_m, 0.25)
			mat.uv1_scale = Vector3(inv, inv, inv)
		else:
			mat.uv1_scale = Vector3(1.0, 1.0, 1.0)
	return mat


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"harbor", player, "res://assets/textures/backgrounds/bg_l1_pier_nine.png")


func _init_materials() -> void:
	# Wet dark concrete gets subtle sheen (roughness 0.34) for harbor rain reflections under GL Compatibility.
	_mat_concrete = _make_world_material(TEX_CONCRETE_PATH, Color(0.24, 0.25, 0.27, 1.0), 3.6, 0.34, true)
	_mat_brick_wall = _make_world_material(TEX_BRICK_PATH, Color(0.16, 0.32, 0.38, 1.0), 2.8, 0.78, true)
	if _mat_brick_wall.albedo_texture != null:
		# Subtle cool teal tint so runnable brick walls stay distinct while showing masonry grain.
		_mat_brick_wall.albedo_color = Color(0.68, 0.88, 0.96, 1.0)
	_mat_container = _make_world_material(TEX_CONTAINER_PATH, Color(0.30, 0.34, 0.30, 1.0), 3.2, 0.52, true)
	_mat_wood = _make_world_material(TEX_BARGE_WOOD_PATH, Color(0.36, 0.25, 0.16, 1.0), 3.4, 0.72, true)
	_mat_crate = _make_world_material(TEX_CRATE_PATH, Color(0.45, 0.32, 0.18, 1.0), 1.0, 0.74, false)
	_mat_steel = StandardMaterial3D.new()
	_mat_steel.albedo_color = Color(0.14, 0.16, 0.19, 1.0)
	_mat_steel.metallic = 0.65
	_mat_steel.roughness = 0.42
	_mat_iron = StandardMaterial3D.new()
	_mat_iron.albedo_color = Color(0.09, 0.10, 0.12, 1.0)
	_mat_iron.metallic = 0.78
	_mat_iron.roughness = 0.50
	_mat_brass = StandardMaterial3D.new()
	_mat_brass.albedo_color = Color(0.68, 0.52, 0.24, 1.0)
	_mat_brass.metallic = 0.85
	_mat_brass.roughness = 0.38


func _add_box_body(parent: Node3D, node_name: String, pos: Vector3, sz: Vector3, col: Color, layer: int = 1, mat_override: StandardMaterial3D = null) -> StaticBody3D:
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
	if mat_override != null:
		mi.material_override = mat_override
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mi.material_override = mat
	body.add_child(mi)
	parent.add_child(body)
	return body


func _add_wall_run_panel(node_name: String, center_x: float, span_width: float) -> WallRunZone:
	# Dedicated runnable brick wall grounded cleanly via weathered masonry piers down into water.
	var visual_wall := _add_box_body(
		world_root,
		node_name + "_Wall",
		Vector3(center_x, 2.3, -0.95),
		Vector3(span_width, 3.2, 0.40),
		Color(0.24, 0.22, 0.21, 1.0),
		32,
		_mat_brick_wall
	)
	# Grounded masonry foundation piers reaching down to Y = -2.2 m (zero floating wall).
	for px_off: float in [-span_width * 0.42, 0.0, span_width * 0.42]:
		var pier := MeshInstance3D.new()
		pier.name = "FoundationPier"
		var pm := BoxMesh.new()
		pm.size = Vector3(1.15, 3.2, 0.52)
		pier.mesh = pm
		pier.material_override = _mat_concrete
		pier.position = Vector3(px_off, -2.9, -0.04)
		visual_wall.add_child(pier)

	# Subtle diegetic parkour cues: distressed pale-chalk scrape streaks & weathered mortar marks.
	var chalk_mat := StandardMaterial3D.new()
	chalk_mat.albedo_color = Color(0.84, 0.81, 0.74, 0.46)
	chalk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_mat.roughness = 0.95
	var ochre_mat := StandardMaterial3D.new()
	ochre_mat.albedo_color = Color(0.76, 0.68, 0.52, 0.34)
	ochre_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ochre_mat.roughness = 0.96
	var marks: int = maxi(4, int(span_width / 1.8))
	for i: int in marks:
		var t: float = float(i) / float(maxi(1, marks - 1)) - 0.5
		var mx: float = t * (span_width - 1.6)
		var mark := MeshInstance3D.new()
		var mb := BoxMesh.new()
		var is_long: bool = (i % 2 == 0)
		mb.size = Vector3(0.95 if is_long else 0.55, 0.055 if is_long else 0.04, 0.025)
		mark.mesh = mb
		mark.material_override = chalk_mat if is_long else ochre_mat
		mark.position = Vector3(mx, -0.15 + float((i * 3) % 5) * 0.24 - 0.32, 0.21)
		mark.rotation_degrees = Vector3(0.0, 0.0, -4.0 if is_long else 3.5)
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual_wall.add_child(mark)

	var zone := WallRunZone.new()
	zone.name = node_name
	zone.position = Vector3(center_x, 2.3, -0.45)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(span_width + 0.6, 2.8, 2.2)
	cs.shape = box
	zone.add_child(cs)
	interactables_root.add_child(zone)
	return zone


func _add_pier_pilings(x_start: float, x_end: float, step_m: float, z_pos: float = -1.1) -> void:
	var wet_mat := StandardMaterial3D.new()
	wet_mat.albedo_color = Color(0.05, 0.07, 0.10, 1.0)
	wet_mat.roughness = 0.16
	wet_mat.metallic = 0.25
	var x: float = x_start
	var idx: int = 0
	while x <= x_end + 0.1:
		var p_node := MeshInstance3D.new()
		p_node.name = "PierPiling_%d_%d" % [int(x), idx]
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.24
		cyl.bottom_radius = 0.28
		cyl.height = 6.2
		cyl.radial_segments = 8
		p_node.mesh = cyl
		p_node.material_override = _mat_concrete
		p_node.position = Vector3(x, -3.9, z_pos)
		p_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(p_node)
		# Wet dark tide waterline collar at Y = -0.65 m where harbor water laps against pilings.
		var collar := MeshInstance3D.new()
		collar.name = "WaterlineCollar_%d_%d" % [int(x), idx]
		var cc := CylinderMesh.new()
		cc.top_radius = 0.275
		cc.bottom_radius = 0.29
		cc.height = 0.48
		cc.radial_segments = 8
		collar.mesh = cc
		collar.material_override = wet_mat
		collar.position = Vector3(x, -0.65, z_pos)
		collar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(collar)
		x += step_m
		idx += 1


func _add_industrial_catwalk(node_name: String, center_x: float, top_y: float, span_w: float, depth_z: float) -> StaticBody3D:
	var deck_h: float = 0.24
	var deck_center_y: float = top_y - deck_h * 0.5
	var body := _add_box_body(world_root, node_name, Vector3(center_x, deck_center_y, -4.0), Vector3(span_w, deck_h, depth_z), Color(0.14, 0.16, 0.19, 1.0), 1, _mat_steel)

	# Heavy steel side I-beam trim.
	var beam := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(span_w, 0.18, 0.12)
	beam.mesh = bb
	beam.material_override = _mat_iron
	beam.position = Vector3(0.0, -0.18, depth_z * 0.5 - 0.06)
	body.add_child(beam)

	# Vertical steel support pillars extending down into the pier/water (Y = -2.2 m).
	var pillar_h: float = (deck_center_y - deck_h * 0.5) - (-2.2)
	for px_off: float in [-span_w * 0.44, 0.0, span_w * 0.44]:
		for pz_off: float in [-depth_z * 0.42, depth_z * 0.42]:
			var pil := MeshInstance3D.new()
			var pm := BoxMesh.new()
			pm.size = Vector3(0.24, pillar_h, 0.24)
			pil.mesh = pm
			pil.material_override = _mat_iron
			pil.position = Vector3(px_off, -deck_h * 0.5 - pillar_h * 0.5, pz_off)
			body.add_child(pil)

	# Rear safety guardrail posts + top & mid horizontal rails.
	var rail_z: float = -depth_z * 0.5 + 0.08
	var post_count: int = maxi(3, int(span_w / 2.2))
	for i: int in post_count:
		var t: float = float(i) / float(maxi(1, post_count - 1)) - 0.5
		var post := MeshInstance3D.new()
		var pom := BoxMesh.new()
		pom.size = Vector3(0.06, 0.96, 0.06)
		post.mesh = pom
		post.material_override = _mat_iron
		post.position = Vector3(t * (span_w - 0.3), deck_h * 0.5 + 0.48, rail_z)
		body.add_child(post)
	for ry: float in [0.46, 0.92]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(span_w - 0.1, 0.045, 0.045)
		rail.mesh = rm
		rail.material_override = _mat_iron
		rail.position = Vector3(0.0, deck_h * 0.5 + ry, rail_z)
		body.add_child(rail)

	return body


func _build_geometry() -> void:
	var concrete := Color(0.24, 0.25, 0.27, 1.0)
	var wood := Color(0.36, 0.25, 0.16, 1.0)
	var crate := Color(0.30, 0.34, 0.30, 1.0)
	var catwalk := Color(0.26, 0.28, 0.33, 1.0)

	# Zone 1: Pier Start (X = -4..24) + gap (24..28) + Dock Gate apron (28..48)
	_add_box_body(world_root, "PierStart", Vector3(10.0, -0.5, 0.0), Vector3(28.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(-2.0, 22.0, 6.0, -1.2)
	_add_pier_pilings(-2.0, 22.0, 8.0, 1.2)
	_add_box_body(world_root, "ShippingCrates", Vector3(15.0, 0.65, 0.0), Vector3(3.2, 1.3, 2.4), crate, 1, _mat_container)
	_add_box_body(world_root, "PierApron", Vector3(38.0, -0.5, 0.0), Vector3(20.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(30.0, 46.0, 5.5, -1.2)
	_add_pier_pilings(30.0, 46.0, 8.0, 1.2)

	# Zone 2: 10.5 m gap (48..58.5) requiring forgiving WallRunZone + Warehouse Roof (58.5..85)
	_add_wall_run_panel("WallRunZ2", 53.25, 11.4)
	_add_box_body(world_root, "WarehouseRoof", Vector3(71.75, -0.5, 0.0), Vector3(26.5, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(60.0, 83.0, 6.0, -1.2)
	_add_box_body(world_root, "SkylightLedge", Vector3(64.0, 3.1, 0.0), Vector3(5.0, 0.5, 2.6), crate, 1, _mat_container)
	# Ground the elevated container platform with support container & steel girder legs reaching Y = 0.0.
	_add_box_body(world_root, "SkylightSupportContainer", Vector3(64.0, 1.425, -0.35), Vector3(4.2, 2.85, 1.85), crate, 1, _mat_container)
	for lx: float in [61.75, 66.25]:
		for lz: float in [-1.05, 1.05]:
			var leg := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(0.22, 2.85, 0.22)
			leg.mesh = lm
			leg.material_override = _mat_iron
			leg.position = Vector3(lx, 1.425, lz)
			world_root.add_child(leg)

	# Zone 3: Crane Yard (85..135) + grounded industrial steel sniper catwalk (top Y = 2.4)
	_add_box_body(world_root, "CraneYard", Vector3(110.0, -0.5, 0.0), Vector3(50.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(88.0, 132.0, 7.5, -1.2)
	_add_industrial_catwalk("CatwalkL2", 122.0, 2.4, 10.0, 2.8)

	# Zone 4: Smuggler Barge (136..170)
	_add_box_body(world_root, "BargeDeck", Vector3(153.0, -0.4, 0.0), Vector3(34.0, 1.0, 3.6), wood, 1, _mat_wood)

	# Zone 5: Harbor Alarm Escape (170..236) with 10 m WallRunZone gaps
	_add_box_body(world_root, "EscapeA", Vector3(172.5, -0.5, 0.0), Vector3(5.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(171.0, 174.0, 3.0, -1.2)
	_add_wall_run_panel("WallRunZ5A", 180.0, 10.8)
	_add_box_body(world_root, "EscapeB", Vector3(189.0, -0.5, 0.0), Vector3(8.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(186.0, 192.0, 6.0, -1.2)
	_add_industrial_catwalk("CatwalkZ5A", 189.0, 2.05, 6.0, 2.6)
	_add_wall_run_panel("WallRunZ5B", 198.0, 10.8)
	_add_box_body(world_root, "EscapeC", Vector3(206.0, -0.5, 0.0), Vector3(6.0, 1.0, 3.2), concrete, 1, _mat_concrete)
	_add_pier_pilings(204.0, 208.0, 4.0, -1.2)
	_add_industrial_catwalk("CatwalkZ5B", 206.0, 2.05, 6.0, 2.6)
	_swing_beam = _add_box_body(world_root, "SwingingCargoBeam", Vector3(_swing_base_x, 0.2, 0.0), Vector3(4.2, 0.6, 2.4), wood, 1, _mat_wood)
	_add_box_body(world_root, "EscapeEnd", Vector3(226.0, -0.5, 0.0), Vector3(20.0, 1.0, 3.4), concrete, 1, _mat_concrete)
	_add_pier_pilings(218.0, 234.0, 6.0, -1.2)
	_build_dock_props()


func _make_lamp_halo_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.28, 1.0])
	g.colors = PackedColorArray([
		Color(1.0, 0.78, 0.36, 0.62),
		Color(1.0, 0.62, 0.22, 0.22),
		Color(0.95, 0.52, 0.18, 0.0),
	])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 64
	t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _build_dock_props() -> void:
	var props := Node3D.new()
	props.name = "DockProps"
	world_root.add_child(props)

	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.28, 0.22, 0.15, 1.0)
	rope_mat.roughness = 0.96
	var barrel_mat := StandardMaterial3D.new()
	barrel_mat.albedo_color = Color(0.26, 0.19, 0.13, 1.0)
	barrel_mat.roughness = 0.80
	var rust_rail_mat := StandardMaterial3D.new()
	rust_rail_mat.albedo_color = Color(0.18, 0.13, 0.11, 1.0)
	rust_rail_mat.metallic = 0.62
	rust_rail_mat.roughness = 0.68
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb_mat.albedo_color = Color(1.0, 0.82, 0.44, 1.0)
	var puddle_mat := StandardMaterial3D.new()
	puddle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puddle_mat.albedo_color = Color(0.10, 0.16, 0.24, 0.34)
	puddle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var halo_tex: GradientTexture2D = _make_lamp_halo_tex()

	# 1. Heavy iron mooring bollards + rope coils flush on deck (Y = 0.0) along back edge.
	for bx: float in [4.0, 18.0, 30.0, 44.0, 61.5, 78.0, 91.0, 114.0, 128.0, 174.0, 219.0, 232.0]:
		var bollard := Node3D.new()
		bollard.name = "MooringBollard_%d" % int(bx)
		bollard.position = Vector3(bx, 0.0, -1.32)
		var base := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(0.56, 0.10, 0.46)
		base.mesh = bbm
		base.material_override = _mat_iron
		base.position = Vector3(0.0, 0.05, 0.0)
		bollard.add_child(base)
		var post := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 0.12
		pcm.bottom_radius = 0.14
		pcm.height = 0.46
		pcm.radial_segments = 8
		post.mesh = pcm
		post.material_override = _mat_iron
		post.position = Vector3(0.0, 0.30, 0.0)
		bollard.add_child(post)
		var cap := MeshInstance3D.new()
		var ccm := CylinderMesh.new()
		ccm.top_radius = 0.17
		ccm.bottom_radius = 0.15
		ccm.height = 0.09
		ccm.radial_segments = 8
		cap.mesh = ccm
		cap.material_override = _mat_iron
		cap.position = Vector3(0.0, 0.54, 0.0)
		bollard.add_child(cap)
		var rope := MeshInstance3D.new()
		var rcm := TorusMesh.new()
		rcm.inner_radius = 0.12
		rcm.outer_radius = 0.19
		rope.mesh = rcm
		rope.material_override = rope_mat
		rope.position = Vector3(0.0, 0.24, 0.0)
		bollard.add_child(rope)
		props.add_child(bollard)

	# 2. Wooden cargo pallets & stacked barrels along back edge (never blocking combat lane).
	for px: float in [9.5, 36.5, 74.5, 102.0, 132.5, 224.0]:
		var grp := Node3D.new()
		grp.name = "CargoCluster_%d" % int(px)
		grp.position = Vector3(px, 0.0, -1.18)
		var pallet := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(1.55, 0.12, 0.95)
		pallet.mesh = pbm
		pallet.material_override = _mat_wood
		pallet.position = Vector3(0.0, 0.06, 0.0)
		grp.add_child(pallet)
		for bi: int in 2:
			var barrel := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.26
			bcm.bottom_radius = 0.26
			bcm.height = 0.78
			bcm.radial_segments = 10
			barrel.mesh = bcm
			barrel.material_override = barrel_mat
			barrel.position = Vector3(-0.34 + float(bi) * 0.62, 0.12 + 0.39, 0.0)
			grp.add_child(barrel)
		var top_crate := MeshInstance3D.new()
		var cbm := BoxMesh.new()
		cbm.size = Vector3(0.58, 0.50, 0.58)
		top_crate.mesh = cbm
		top_crate.material_override = _mat_crate
		top_crate.position = Vector3(0.0, 0.12 + 0.78 + 0.25, -0.04)
		grp.add_child(top_crate)
		props.add_child(grp)

	# 3. Rusted background dock railings along solid pier spans.
	var rail_spans: Array = [
		[-3.0, 23.0],
		[29.0, 47.0],
		[60.0, 84.0],
		[86.5, 134.0],
		[217.5, 235.0],
	]
	for span: Array in rail_spans:
		var sx: float = float(span[0])
		var ex: float = float(span[1])
		var w: float = ex - sx
		var mid: float = (sx + ex) * 0.5
		for ry: float in [0.46, 0.92]:
			var bar := MeshInstance3D.new()
			var bbm := BoxMesh.new()
			bbm.size = Vector3(w, 0.045, 0.045)
			bar.mesh = bbm
			bar.material_override = rust_rail_mat
			bar.position = Vector3(mid, ry, -1.52)
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			props.add_child(bar)
		var count: int = maxi(2, int(w / 2.8))
		for i: int in count:
			var t: float = float(i) / float(maxi(1, count - 1))
			var post := MeshInstance3D.new()
			var pm := BoxMesh.new()
			pm.size = Vector3(0.06, 0.96, 0.06)
			post.mesh = pm
			post.material_override = rust_rail_mat
			post.position = Vector3(lerpf(sx, ex, t), 0.48, -1.52)
			post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			props.add_child(post)

	# 4. Warm-amber hanging pier lamp posts (emissive bulb + soft halo billboard, zero extra OmniLight3D).
	for lx: float in [8.0, 21.0, 38.0, 68.0, 94.0, 108.0, 126.0, 156.0, 189.0, 206.0, 226.0]:
		var lamp := Node3D.new()
		lamp.name = "PierLampPost_%d" % int(lx)
		var deck_y: float = 0.10 if (lx >= 136.0 and lx <= 170.0) else 0.0
		lamp.position = Vector3(lx, deck_y, -1.42)
		var pole := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.055
		pm.bottom_radius = 0.08
		pm.height = 4.3
		pm.radial_segments = 8
		pole.mesh = pm
		pole.material_override = _mat_iron
		pole.position = Vector3(0.0, 2.15, 0.0)
		pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp.add_child(pole)
		var arm := MeshInstance3D.new()
		var abm := BoxMesh.new()
		abm.size = Vector3(0.08, 0.08, 0.78)
		arm.mesh = abm
		arm.material_override = _mat_iron
		arm.position = Vector3(0.0, 4.26, 0.34)
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp.add_child(arm)
		var bulb := MeshInstance3D.new()
		var sbm := SphereMesh.new()
		sbm.radius = 0.12
		sbm.height = 0.24
		sbm.radial_segments = 8
		sbm.rings = 4
		bulb.mesh = sbm
		bulb.material_override = bulb_mat
		bulb.position = Vector3(0.0, 4.02, 0.66)
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp.add_child(bulb)
		var halo := Sprite3D.new()
		halo.texture = halo_tex
		halo.pixel_size = 0.032
		halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		halo.position = Vector3(0.0, 4.02, 0.68)
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.modulate = Color(1.0, 0.80, 0.42, 0.56)
		lamp.add_child(halo)
		props.add_child(lamp)

	# 5. Subtle damp concrete puddle reflections flush on Pier Nine deck.
	for pdx: float in [6.5, 13.0, 32.0, 42.0, 67.0, 77.0, 99.0, 118.0, 126.0, 222.0]:
		var pud := MeshInstance3D.new()
		var qm := PlaneMesh.new()
		qm.size = Vector2(2.8, 1.3)
		pud.mesh = qm
		pud.material_override = puddle_mat
		pud.position = Vector3(pdx, 0.012, -0.35 + fmod(pdx, 3.0) * 0.22)
		pud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		props.add_child(pud)


func _build_npcs() -> void:
	if not ResourceLoader.exists(NPC_SHEET_PATH) or not FileAccess.file_exists(NPC_META_PATH):
		return
	var sheet: Texture2D = load(NPC_SHEET_PATH)
	var mf: FileAccess = FileAccess.open(NPC_META_PATH, FileAccess.READ)
	if mf == null:
		return
	var parsed: Variant = JSON.parse_string(mf.get_as_text())
	mf.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var anims: Dictionary = (parsed as Dictionary).get("animations", {})
	_tariq_sprite = _spawn_npc_animated("DrTariq", sheet, anims, "tariq_idle", "tariq_talk", Vector3(6.0, 1.024, -0.7))
	_khaled_sprite = _spawn_npc_animated("OldKhaled", sheet, anims, "khaled_idle", "khaled_talk", Vector3(11.0, 1.024, -0.7))
	# Initial calm orientation facing Jashu at spawn (X = 2.0).
	if _tariq_sprite != null:
		_tariq_sprite.flip_h = true
	if _khaled_sprite != null:
		_khaled_sprite.flip_h = true
	DialogueManager.dialogue_started.connect(_on_dialogue_speaker_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended_npcs)


func _spawn_npc_animated(
	npc_name: String,
	sheet: Texture2D,
	anims: Dictionary,
	idle_key: String,
	talk_key: String,
	pos: Vector3
) -> AnimatedSprite3D:
	var s := AnimatedSprite3D.new()
	s.name = npc_name
	s.position = pos
	s.pixel_size = 0.008
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.shaded = true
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


func _set_npc_anim_if_changed(npc: AnimatedSprite3D, anim_name: StringName) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	if npc.animation != anim_name:
		npc.play(anim_name)


func _update_npc_facing() -> void:
	if player == null or not is_instance_valid(player):
		return
	var px: float = player.global_position.x
	for npc: AnimatedSprite3D in [_tariq_sprite, _khaled_sprite]:
		if npc == null or not is_instance_valid(npc):
			continue
		var dx: float = px - npc.global_position.x
		# 0.6 m horizontal deadzone prevents rapid flipping when Jashu passes nearby.
		if dx > NPC_FLIP_DEADZONE:
			npc.flip_h = false
		elif dx < -NPC_FLIP_DEADZONE:
			npc.flip_h = true


func _update_ambient_dialogue_dismiss() -> void:
	if not DialogueManager.is_showing or player == null or not is_instance_valid(player):
		return
	var spk_low: String = DialogueManager.current_speaker.to_lower()
	var target_npc: AnimatedSprite3D = null
	if spk_low.contains("tariq"):
		target_npc = _tariq_sprite
	elif spk_low.contains("khaled"):
		target_npc = _khaled_sprite
	if target_npc != null and is_instance_valid(target_npc):
		if absf(player.global_position.x - target_npc.global_position.x) > 9.0:
			DialogueManager.hide_line()


func _update_barge_crate_prompt() -> void:
	if _barge_crate_prompt == null or _barge_crate_node == null or player == null:
		return
	var near: bool = (not _flashback_triggered) and player.global_position.distance_to(_barge_crate_node.global_position) <= 4.5
	_barge_crate_prompt.visible = near


func _on_dialogue_speaker_changed(speaker: String, _line: String) -> void:
	var spk_low: String = speaker.to_lower()
	var is_tariq: bool = spk_low.contains("tariq")
	var is_khaled: bool = spk_low.contains("khaled")
	_set_npc_anim_if_changed(_tariq_sprite, &"talk" if is_tariq else &"idle")
	_set_npc_anim_if_changed(_khaled_sprite, &"talk" if is_khaled else &"idle")


func _on_dialogue_ended_npcs() -> void:
	_set_npc_anim_if_changed(_tariq_sprite, &"idle")
	_set_npc_anim_if_changed(_khaled_sprite, &"idle")
	if not _intro_dismissed:
		_intro_dismissed = true
		if not _tut1_done:
			hud.set_tutorial_prompt(&"tut_move_jump", TUT1_PC, TUT1_TOUCH)


func _make_rain_streak_texture() -> ImageTexture:
	var img := Image.create(4, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		var vy: float = float(y) / 31.0
		var v_fade: float = pow(sin(vy * PI), 1.35)
		for x: int in 4:
			var hx: float = sin((float(x) + 0.5) / 4.0 * PI)
			img.set_pixel(x, y, Color(0.76, 0.86, 0.98, clampf(v_fade * hx * 0.55, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _make_splash_ellipse_texture() -> ImageTexture:
	var img := Image.create(16, 8, false, Image.FORMAT_RGBA8)
	for y: int in 8:
		var ny: float = (float(y) + 0.5) / 8.0 * 2.0 - 1.0
		for x: int in 16:
			var nx: float = (float(x) + 0.5) / 16.0 * 2.0 - 1.0
			var d: float = sqrt(nx * nx + ny * ny)
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.86, 0.94, 1.0, a * a * 0.48))
	return ImageTexture.create_from_image(img)


func _build_rain_multimesh() -> void:
	# Replaced static frozen BoxMesh sticks with real fast-falling slanted CPUParticles3D rain.
	var streak_tex: ImageTexture = _make_rain_streak_texture()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = streak_tex
	mat.albedo_color = Color(0.80, 0.90, 1.0, 0.56)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED

	var qm := QuadMesh.new()
	qm.size = Vector2(0.030, 1.25)
	qm.material = mat

	var rain := CPUParticles3D.new()
	rain.name = "HarborRainParticles"
	rain.mesh = qm
	rain.amount = 180
	rain.lifetime = 0.72
	rain.preprocess = 1.0
	rain.local_coords = false
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(14.5, 0.6, 2.2)
	rain.particle_flag_align_y = true
	rain.direction = Vector3(-0.28, -1.0, 0.0)
	rain.spread = 2.0
	rain.gravity = Vector3.ZERO
	rain.initial_velocity_min = 17.5
	rain.initial_velocity_max = 22.5
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.emitting = true
	add_child(rain)
	_rain_mm = rain

	var sp_mat := StandardMaterial3D.new()
	sp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sp_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sp_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sp_mat.albedo_texture = _make_splash_ellipse_texture()
	sp_mat.albedo_color = Color(0.82, 0.90, 1.0, 0.30)
	sp_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var sp_qm := QuadMesh.new()
	sp_qm.size = Vector2(0.18, 0.06)
	sp_qm.material = sp_mat
	var splashes := CPUParticles3D.new()
	splashes.name = "HarborRainSplashes"
	splashes.mesh = sp_qm
	splashes.amount = 34
	splashes.lifetime = 0.24
	splashes.local_coords = false
	splashes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	splashes.emission_box_extents = Vector3(13.0, 0.03, 1.2)
	splashes.direction = Vector3(0.0, 1.0, 0.0)
	splashes.spread = 58.0
	splashes.gravity = Vector3(0.0, -5.0, 0.0)
	splashes.initial_velocity_min = 0.8
	splashes.initial_velocity_max = 1.6
	splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	splashes.emitting = true
	add_child(splashes)
	_rain_splashes = splashes


func _build_zone_lights() -> void:
	var positions: Array[Vector3] = [
		Vector3(8.0, 4.2, 2.0),
		Vector3(38.0, 4.2, 2.0),
		Vector3(68.0, 4.5, 2.0),
		Vector3(108.0, 4.5, 2.0),
		Vector3(156.0, 4.2, 2.0),
		Vector3(198.0, 4.5, 2.0),
		Vector3(226.0, 4.2, 2.0),
	]
	for i: int in positions.size():
		var l := OmniLight3D.new()
		l.name = "DockLamp_%d" % i
		l.position = positions[i]
		l.light_color = Color(1.0, 0.68, 0.32, 1.0)
		l.light_energy = 2.0
		l.omni_range = 18.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)

	_alarm_light = OmniLight3D.new()
	_alarm_light.name = "HarborAlarmLight"
	_alarm_light.light_color = Color(1.0, 0.14, 0.14, 1.0)
	_alarm_light.light_energy = 2.4
	_alarm_light.omni_range = 18.0
	_alarm_light.shadow_enabled = false
	_alarm_light.visible = false
	add_child(_alarm_light)
	_update_active_lights()


func _build_interactables_and_triggers() -> void:
	# Framed Industrial Steel Dock Gate + mounted wrought-iron & weathered brass padlock at X = 33.8
	var gate := StaticBody3D.new()
	gate.name = "DockGate"
	gate.position = Vector3(33.8, 1.8, 0.0)
	gate.collision_layer = 1
	gate.collision_mask = 0
	var gate_cs := CollisionShape3D.new()
	var gate_box := BoxShape3D.new()
	gate_box.size = Vector3(0.45, 3.6, 2.8)
	gate_cs.shape = gate_box
	gate.add_child(gate_cs)
	# Frame posts & crossbars
	for fz: float in [-1.25, 1.25]:
		var post := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.28, 3.6, 0.20)
		post.mesh = pbm
		post.material_override = _mat_iron
		post.position = Vector3(0.0, 0.0, fz)
		gate.add_child(post)
	for fy: float in [-1.65, 0.0, 1.65]:
		var bar := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(0.24, 0.16, 2.70)
		bar.mesh = bbm
		bar.material_override = _mat_iron
		bar.position = Vector3(0.0, fy, 0.0)
		gate.add_child(bar)
	for bi: int in 6:
		var gz: float = -0.95 + float(bi) * 0.38
		var picket := MeshInstance3D.new()
		var pkm := BoxMesh.new()
		pkm.size = Vector3(0.08, 3.4, 0.08)
		picket.mesh = pkm
		picket.material_override = _mat_steel
		picket.position = Vector3(0.0, 0.0, gz)
		gate.add_child(picket)
	world_root.add_child(gate)

	# Compact wrought-iron & weathered brass padlock + chain shackle mounted directly ON gate face.
	var lock := BreakableLock.new()
	lock.name = "PadlockZ1"
	lock.position = Vector3(33.54, 1.15, 0.0)
	lock.gate_to_open = gate
	var lock_cs := CollisionShape3D.new()
	var lock_shape := BoxShape3D.new()
	lock_shape.size = Vector3(0.75, 1.1, 0.9)
	lock_cs.shape = lock_shape
	lock.add_child(lock_cs)
	var lock_body := MeshInstance3D.new()
	var lb_bm := BoxMesh.new()
	lb_bm.size = Vector3(0.16, 0.24, 0.20)
	lock_body.mesh = lb_bm
	lock_body.material_override = _mat_iron
	lock.add_child(lock_body)
	var shackle := MeshInstance3D.new()
	var sh_bm := BoxMesh.new()
	sh_bm.size = Vector3(0.10, 0.16, 0.14)
	shackle.mesh = sh_bm
	shackle.material_override = _mat_brass
	shackle.position = Vector3(0.0, 0.18, 0.0)
	lock.add_child(shackle)
	for cz: float in [-0.24, 0.24]:
		var link := MeshInstance3D.new()
		var lkm := BoxMesh.new()
		lkm.size = Vector3(0.06, 0.07, 0.22)
		link.mesh = lkm
		link.material_override = _mat_iron
		link.position = Vector3(0.06, 0.12, cz)
		lock.add_child(link)
	interactables_root.add_child(lock)

	# Hidden roof locker seated flush on SkylightLedge top (3.35 + 0.35 = 3.70)
	_spawn_loot(
		"HiddenRoofLocker",
		Vector3(64.0, 3.70, 0.0),
		150,
		0,
		0,
		"DOCK MANIFEST",
		"Crate 09, from Dahshur. Do not touch it bare-handed. Workers heard knocking inside."
	)

	# Checkpoint #1 at X = 82
	var cp := CheckpointLamp.new()
	cp.name = "Checkpoint1"
	cp.checkpoint_id = "cp_pier_82"
	cp.position = Vector3(82.0, 1.2, 0.0)
	var cp_cs := CollisionShape3D.new()
	var cp_shape := BoxShape3D.new()
	cp_shape.size = Vector3(1.8, 2.8, 2.4)
	cp_cs.shape = cp_shape
	cp.add_child(cp_cs)
	interactables_root.add_child(cp)

	# Zone 3 Supply Chest seated flush on CraneYard top (0.0 + 0.35 = 0.35)
	_spawn_loot("SupplyChestZ3", Vector3(130.0, 0.35, 0.0), 100, 12, 35, "", "")

	# Zone 4 Weathered Dark-Wood Barge Crate seated flush on BargeDeck top (0.10 + 0.55 = 0.65)
	var crate_area := Area3D.new()
	crate_area.name = "BargeCrateTrigger"
	crate_area.position = Vector3(160.0, 0.65, 0.0)
	crate_area.collision_layer = 16
	crate_area.collision_mask = 2
	var c_cs := CollisionShape3D.new()
	var c_shape := BoxShape3D.new()
	c_shape.size = Vector3(2.4, 2.2, 2.6)
	c_cs.shape = c_shape
	crate_area.add_child(c_cs)
	var c_mi := MeshInstance3D.new()
	var c_bm := BoxMesh.new()
	c_bm.size = Vector3(1.4, 1.1, 1.4)
	var c_mat := StandardMaterial3D.new()
	if ResourceLoader.exists(TEX_CRATE_PATH):
		c_mat.albedo_texture = load(TEX_CRATE_PATH)
		c_mat.albedo_color = Color(0.86, 0.80, 0.72, 1.0)
		c_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	else:
		c_mat.albedo_color = Color(0.45, 0.32, 0.18, 1.0)
	c_mat.roughness = 0.74
	c_mat.emission_enabled = true
	c_mat.emission = Color(0.92, 0.68, 0.26, 1.0)
	c_mat.emission_energy_multiplier = 0.14
	c_mi.mesh = c_bm
	c_mi.material_override = c_mat
	crate_area.add_child(c_mi)
	var prompt_lbl := Label3D.new()
	prompt_lbl.name = "InteractPrompt"
	prompt_lbl.text = "[E] INSPECT / LOOT"
	prompt_lbl.position = Vector3(0.0, 1.15, 0.0)
	prompt_lbl.font_size = 34
	prompt_lbl.pixel_size = 0.008
	prompt_lbl.modulate = Color(0.98, 0.88, 0.56, 1.0)
	prompt_lbl.outline_size = 6
	prompt_lbl.outline_modulate = Color(0.02, 0.03, 0.05, 0.92)
	prompt_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	prompt_lbl.visible = false
	crate_area.add_child(prompt_lbl)
	_barge_crate_prompt = prompt_lbl
	_barge_crate_node = crate_area
	crate_area.body_entered.connect(func(b: Node3D) -> void:
		if b is JashuPlayer:
			trigger_barge_flashback()
	)
	interactables_root.add_child(crate_area)

	# Zone 5 Van Exit at X = 228
	var van := LevelExitVan.new()
	van.name = "TariqEscapeVan"
	van.position = Vector3(228.0, 1.2, 0.0)
	var v_cs := CollisionShape3D.new()
	var v_shape := BoxShape3D.new()
	v_shape.size = Vector3(3.0, 2.6, 2.8)
	v_cs.shape = v_shape
	van.add_child(v_cs)
	var v_mi := MeshInstance3D.new()
	var v_bm := BoxMesh.new()
	v_bm.size = Vector3(3.2, 1.9, 1.8)
	var v_mat := StandardMaterial3D.new()
	v_mat.albedo_color = Color(0.18, 0.22, 0.26, 1.0)
	v_mi.mesh = v_bm
	v_mi.material_override = v_mat
	van.add_child(v_mi)
	van.exit_reached.connect(func(_p: JashuPlayer) -> void: complete_level_1())
	interactables_root.add_child(van)


func _spawn_loot(n: String, pos: Vector3, g: int, a: int, h: int, spk: String, txt: String) -> void:
	var c := LootChest.new()
	c.name = n
	c.position = pos
	c.gold_reward = g
	c.ammo_reward = a
	c.heal_reward = h
	c.note_speaker = spk
	c.note_text = txt
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(1.2, 1.2, 1.6)
	cs.shape = s
	c.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.9, 0.7, 0.9)
	var mat: StandardMaterial3D = _mat_crate
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.96, 0.74, 0.24, 1.0)
	mi.mesh = bm
	mi.material_override = mat
	c.add_child(mi)
	interactables_root.add_child(c)


func _spawn_enemies() -> void:
	var s1 := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	s1.name = "Smuggler_Z3_1"
	s1.position = Vector3(96.0, 0.3, 0.0)
	s1.attack_telegraphed.connect(_on_smuggler_telegraph)
	s1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(s1)
	s1.set_player_ref(player)
	_smuggler_z3_1 = s1

	var s2 := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	s2.name = "Smuggler_Z3_2"
	s2.position = Vector3(108.0, 0.3, 0.0)
	s2.force_red_first = true
	s2.attack_telegraphed.connect(_on_smuggler_telegraph)
	s2.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(s2)
	s2.set_player_ref(player)
	_smuggler_z3_2 = s2

	var r1 := RIFLE_SCENE.instantiate() as IronWingRifle
	r1.name = "Rifle_Z3_1"
	r1.position = Vector3(122.0, 2.336, -4.0)
	r1.laser_locked.connect(_on_rifle_laser_locked)
	r1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(r1)
	r1.set_player_ref(player)
	_rifle_z3_1 = r1

	var kf := S1LevelKit.spawn_flanker(enemies_root, "KnifeFlanker_L1_1", 156.0, 0.25, player)
	kf.defeated.connect(_on_enemy_defeated)


func _on_enemy_defeated(gold_drop: int, ammo_drop: int) -> void:
	player.add_gold(gold_drop)
	player.add_ammo(ammo_drop)
	AudioManager.play_sfx(&"gold_pickup", 0.06, -4.0)


func _on_player_wall_run_changed(active: bool) -> void:
	if active:
		_tut2_entered_wall_run = true
	elif _tut2_entered_wall_run and not _tut2_done:
		_tut2_done = true
		hud.clear_tutorial_prompt(&"tut_wall_run")


func _on_player_gun_parry_fired(_target_name: String) -> void:
	if _tut4_active:
		_tut4_active = false
		_tut4_done = true
		hud.clear_tutorial_prompt(&"tut_red_gun_parry")


func _update_level_tutorials() -> void:
	if player == null or hud == null:
		return
	var px: float = player.global_position.x

	# Tutorial 1: Zone 1 Move + Jump (appears after intro dialogue closes, clears once both performed).
	if not _tut1_done and _intro_dismissed:
		if absf(px - _tut1_spawn_x) > 1.2:
			_tut1_moved = true
		if player.velocity.y > 2.0:
			_tut1_jumped = true
		if _tut1_moved and _tut1_jumped:
			_tut1_done = true
			hud.clear_tutorial_prompt(&"tut_move_jump")
		elif hud.get_active_tutorial_id() == &"":
			hud.set_tutorial_prompt(&"tut_move_jump", TUT1_PC, TUT1_TOUCH)

	# Tutorial 2: Zone 2 Wall-Run (stays visible until a real wall-run completes).
	if not _tut2_done and px >= 38.0 and px < 68.0:
		if hud.get_active_tutorial_id() != &"tut_wall_run":
			hud.set_tutorial_prompt(&"tut_wall_run", TUT2_PC, TUT2_TOUCH)
	elif not _tut2_done and _tut2_entered_wall_run and px >= 62.0:
		_tut2_done = true
		hud.clear_tutorial_prompt(&"tut_wall_run")

	# Tutorial 3: Zone 3 First Dock Smuggler (stays visible until defeated).
	var s1_alive: bool = (_smuggler_z3_1 != null and is_instance_valid(_smuggler_z3_1) and not _smuggler_z3_1.is_dead)
	if not _tut3_done:
		if not s1_alive:
			_tut3_done = true
			hud.clear_tutorial_prompt(&"tut_melee_fight")
		elif px >= 84.0 and not _tut4_active and hud.get_active_tutorial_id() != &"tut_bg_sniper":
			if hud.get_active_tutorial_id() != &"tut_melee_fight":
				hud.set_tutorial_prompt(&"tut_melee_fight", TUT3_PC, TUT3_TOUCH)

	# Clear Tutorial 4 automatically if the Red-Flash Smuggler dies without a gun-parry.
	if _tut4_active and (_smuggler_z3_2 == null or not is_instance_valid(_smuggler_z3_2) or _smuggler_z3_2.is_dead):
		_tut4_active = false
		_tut4_done = true
		hud.clear_tutorial_prompt(&"tut_red_gun_parry")

	# Tutorial 5: Zone 3 Layer 2 Background Sniper + pulsing reticle beacon until killed.
	var r1_alive: bool = (_rifle_z3_1 != null and is_instance_valid(_rifle_z3_1) and not _rifle_z3_1.is_dead)
	if not r1_alive:
		if not _tut5_done:
			_tut5_done = true
			hud.clear_tutorial_prompt(&"tut_bg_sniper")
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif px >= 106.0 or _tut5_shown:
		if not _tut5_shown:
			_tut5_shown = true
		if not _tut4_active and hud.get_active_tutorial_id() != &"tut_bg_sniper":
			hud.set_tutorial_prompt(&"tut_bg_sniper", TUT5_PC, TUT5_TOUCH)
		if player.camera != null:
			var tp: Vector3 = _rifle_z3_1.global_position + Vector3(0.0, 1.25, 0.0)
			if not player.camera.is_position_behind(tp):
				hud.set_sniper_beacon(player.camera.unproject_position(tp), true)
			else:
				hud.set_sniper_beacon(Vector2.ZERO, false)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _on_smuggler_telegraph(is_red: bool, _enemy: SmugglerMelee) -> void:
	if is_red and not _tut_gun_parry_shown:
		_tut_gun_parry_shown = true
		_tut4_active = true
		hud.set_tutorial_prompt(&"tut_red_gun_parry", TUT4_PC, TUT4_TOUCH)
		_show_slow_mo_tutorial("RED FLASH! TAP [SHOOT] TO GUN-PARRY")
	elif not is_red and not _tut_deflect_shown:
		_tut_deflect_shown = true
		_show_slow_mo_tutorial("TAP [SWORD / PARRY] RIGHT BEFORE IMPACT TO DEFLECT")


func _on_rifle_laser_locked(_enemy: IronWingRifle) -> void:
	if not _tut_bg_shown:
		_tut_bg_shown = true
		_tut5_shown = true
		player.set_external_prompt("AIM AT BACKGROUND SNIPER & TAP [SHOOT] (F / RIGHT-HAND BUTTON)")
		if not _tut5_done:
			hud.set_tutorial_prompt(&"tut_bg_sniper", TUT5_PC, TUT5_TOUCH)


func _show_slow_mo_tutorial(msg: String) -> void:
	_tut_token += 1
	var my_token: int = _tut_token
	player.set_external_prompt(msg)
	Engine.time_scale = 0.25
	var timer: SceneTreeTimer = get_tree().create_timer(1.0, true, false, true)
	await timer.timeout
	if my_token == _tut_token:
		Engine.time_scale = 1.0


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Old Khaled",
			"line": "Drink your tea, Jashu. That Dahshur iron kills people. Stay away from it.",
			"vo": "res://assets/audio/vo/l1_khaled_tea.wav",
			"mode": "card",
		},
		{
			"speaker": "Dr. Tariq",
			"line": "Kareem unloaded a sealed box from Dahshur. Grab the relic inside the barge.",
			"vo": "res://assets/audio/vo/l1_tariq_lead.wav",
			"mode": "card",
		},
		{
			"speaker": "Jashu",
			"line": "Easy job. Keep the van running.",
			"vo": "res://assets/audio/vo/l1_jashu_start.wav",
			"mode": "card",
		},
	]
	dialogue.show_sequence(lines)


func trigger_barge_flashback() -> void:
	if _flashback_triggered:
		return
	_flashback_triggered = true
	player.unlock_sky_iron_dagger()
	player.adjust_lucidity(-22)
	player.add_trauma(0.6)
	DialogueManager.show_line("MEMORY FLASH", "Nesu-Nakht. Forty-seven days left.")
	flash_rect.color = Color(0.95, 0.72, 0.22, 0.75)
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(flash_rect, "color", Color(0.05, 0.22, 0.28, 0.35), 0.7)
	tw.tween_property(flash_rect, "color:a", 0.0, 1.8)
	_spawn_flashback_clues()


func _spawn_flashback_clues() -> void:
	var clue_defs: Array[Dictionary] = [
		{"name": "ClueSeal", "pos": Vector3(158.0, 1.0, 0.0), "text": "Chipped royal seal stamped on the lid."},
		{"name": "ClueShard", "pos": Vector3(162.5, 1.0, 0.0), "text": "Strange Egyptian clay shard etched with a broken crown."},
	]
	for d: Dictionary in clue_defs:
		var a := Area3D.new()
		a.name = str(d["name"])
		a.position = d["pos"]
		a.collision_layer = 16
		a.collision_mask = 2
		var cs := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(1.1, 1.8, 2.2)
		cs.shape = s
		a.add_child(cs)
		var flare: Node3D = CombatTelegraphFX.create_glint_star("ClueFlare", Color(1.0, 0.84, 0.32, 0.95), 0.78)
		flare.visible = true
		a.add_child(flare)
		var note: String = str(d["text"])
		a.body_entered.connect(func(b: Node3D) -> void:
			if b is JashuPlayer and a.visible:
				inspect_clue(a, note)
		)
		interactables_root.add_child(a)
		_clue_nodes.append(a)


func inspect_clue(clue_node: Area3D, text: String) -> void:
	if not clue_node.visible:
		return
	clue_node.visible = false
	clue_node.collision_layer = 0
	clue_node.collision_mask = 0
	_clues_inspected += 1
	DialogueManager.show_line("CLUE %d/2" % _clues_inspected, text)
	if _clues_inspected >= 2 and not _alarm_active:
		start_escape_alarm()


func start_escape_alarm() -> void:
	_alarm_active = true
	_alarm_remaining = 45.0
	_combat_music_active = true
	AudioManager.play_music(AudioManager.MUSIC_L1_COMBAT, 0.7)
	AudioManager.set_harbor_alarm(true)
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "ESCAPE PIER NINE!")


func complete_level_1() -> void:
	if _level_done:
		return
	_level_done = true
	_alarm_active = false
	AudioManager.stop_all_ambience()
	DialogueManager.show_line(
		"Dr. Tariq",
		"Run for the van! We are checking the Cairo Museum next.",
		"res://assets/audio/vo/l1_exit_van.wav"
	)
	GameManager.prepare_level_complete(
		1,
		1,
		"Rain on Pier Nine",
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
