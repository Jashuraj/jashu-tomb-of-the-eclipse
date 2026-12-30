class_name LevelViaductChase
extends Node3D
## Season 1 Level 3: Viaduct Chase (Cairo Rainy Metro Viaducts, X = 0..196 m).
## Features Nour's wrist-cuff plant, chained wall-runs, passing background metro train,
## and the armored Iron Wing Shield Enforcer.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const NOUR_SHEET_PATH: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META_PATH: String = "res://assets/sprites/npcs/nour_sheet_meta.json"
const TEX_CONCRETE_PATH: String = "res://assets/textures/viaduct/tex_metro_concrete.png"
const TEX_PILLAR_PATH: String = "res://assets/textures/viaduct/tex_metro_pillar.png"
const TEX_TRAIN_PATH: String = "res://assets/textures/viaduct/tex_metro_train.png"
const PROP_TRAIN_PATH: String = "res://assets/sprites/props/prop_metro_train.png"
const FALLBACK_CONCRETE_PATH: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const FALLBACK_CONTAINER_PATH: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const VO_DIR: String = "res://assets/audio/vo/"

const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

const TUT_SHIELD_PC: String = "ARMORED SHIELD! [K / SHIFT] DODGE BEHIND TO FLANK  •  [F / L] GUN-PARRY RED BASH"
const TUT_SHIELD_TOUCH: String = "ARMORED SHIELD! [DODGE] BEHIND TO FLANK  •  [SHOOT] RED BASH"

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _train_x: float = 40.0
var _train_telegraph_active: bool = false
var _train_group: Node3D = null
var _rain_mm: Node3D = null
var _zone_lights: Array[OmniLight3D] = []
var _nour_sprite: AnimatedSprite3D = null
var _shield_v3_1: IronWingShield = null
var _rifle_v3_1: IronWingRifle = null
var _tut_shield_done: bool = false
var _tut_sniper_done: bool = false

var _mat_concrete: StandardMaterial3D = null
var _mat_pillar: StandardMaterial3D = null
var _mat_train: StandardMaterial3D = null
var _mat_steel: StandardMaterial3D = null
var _mat_iron: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_3_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path
	GameManager.set_level_info(1, 3, "VIADUCT CHASE", "RACE TO THE NILE FREIGHTER PIER")
	hud.bind_player(player)
	player.global_position = Vector3(2.0, 0.5, 0.0)
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_metro_train()
	_build_rain_multimesh()
	_build_nour()
	_build_zone_lights()
	_build_interactables()
	_spawn_enemies()
	_play_opening_dialogue()
	var chase_track: String = AudioManager.MUSIC_L3_CHASE if ResourceLoader.exists(AudioManager.MUSIC_L3_CHASE) else AudioManager.MUSIC_L1_COMBAT
	AudioManager.play_music(chase_track, 0.9)
	AudioManager.set_rain_ambience(true)
	AudioManager.set_harbor_alarm(false)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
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

	if _rain_mm != null:
		_rain_mm.global_position = Vector3(player.global_position.x, player.global_position.y + 8.5, 0.8)

	# Passing background metro train stays strictly on Layer 2 track (Z = -5.6), never instant-kills Layer 1.
	_train_x += 16.0 * delta
	if _train_x > 165.0:
		_train_x = 18.0
	if _train_group != null:
		_train_group.position.x = _train_x
	_train_telegraph_active = (_train_x >= 32.0 and _train_x <= 145.0)

	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()

	_update_nour_facing()
	_update_tutorials()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Chain wall-runs across the hazard-striped metro panels.")


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _make_material(tex_path: String, fallback_path: String, fallback_col: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.12
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var chosen: String = tex_path if ResourceLoader.exists(tex_path) else (fallback_path if ResourceLoader.exists(fallback_path) else "")
	if not chosen.is_empty():
		mat.albedo_texture = load(chosen)
		mat.albedo_color = Color.WHITE
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	else:
		mat.albedo_color = fallback_col
	return mat


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"viaduct", player, "res://assets/textures/backgrounds/bg_l3_viaduct_chase.png")


func _init_materials() -> void:
	_mat_concrete = _make_material(TEX_CONCRETE_PATH, FALLBACK_CONCRETE_PATH, Color(0.28, 0.30, 0.32, 1.0), 3.6, 0.34)
	_mat_pillar = _make_material(TEX_PILLAR_PATH, FALLBACK_CONTAINER_PATH, Color(0.36, 0.34, 0.28, 1.0), 3.2, 0.68)
	_mat_train = _make_material(TEX_TRAIN_PATH, FALLBACK_CONTAINER_PATH, Color(0.25, 0.28, 0.34, 1.0), 3.2, 0.42)
	_mat_steel = StandardMaterial3D.new()
	_mat_steel.albedo_color = Color(0.14, 0.16, 0.19, 1.0)
	_mat_steel.metallic = 0.65
	_mat_steel.roughness = 0.42
	_mat_iron = StandardMaterial3D.new()
	_mat_iron.albedo_color = Color(0.09, 0.10, 0.12, 1.0)
	_mat_iron.metallic = 0.78
	_mat_iron.roughness = 0.50


func _add_box(parent: Node3D, node_name: String, pos: Vector3, sz: Vector3, layer: int, mat: StandardMaterial3D) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = node_name
	b.position = pos
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = sz
	cs.shape = sh
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	b.add_child(mi)
	parent.add_child(b)
	return b


func _add_wall_run_panel(node_name: String, center_x: float, span_w: float) -> void:
	var wall := _add_box(world_root, node_name + "_Wall", Vector3(center_x, 2.3, -0.95), Vector3(span_w, 3.4, 0.4), 32, _mat_pillar)
	# Solid concrete foundation reaching down off screen so wall never floats over empty void.
	for px_off: float in [-span_w * 0.42, 0.0, span_w * 0.42]:
		var fnd := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(1.25, 7.6, 0.62)
		fnd.mesh = fm
		fnd.material_override = _mat_concrete
		fnd.position = Vector3(px_off, -5.2, -0.04)
		wall.add_child(fnd)

	# Subtle distressed pale-chalk grip marks & ochre scuff streaks (ZERO neon cyan laser bars).
	var chalk_mat := StandardMaterial3D.new()
	chalk_mat.albedo_color = Color(0.84, 0.81, 0.74, 0.44)
	chalk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_mat.roughness = 0.95
	var ochre_mat := StandardMaterial3D.new()
	ochre_mat.albedo_color = Color(0.76, 0.68, 0.52, 0.32)
	ochre_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ochre_mat.roughness = 0.96
	var marks: int = maxi(4, int(span_w / 1.8))
	for i: int in marks:
		var t: float = float(i) / float(maxi(1, marks - 1)) - 0.5
		var is_long: bool = (i % 2 == 0)
		var mark := MeshInstance3D.new()
		var mb := BoxMesh.new()
		mb.size = Vector3(0.92 if is_long else 0.52, 0.055 if is_long else 0.04, 0.025)
		mark.mesh = mb
		mark.material_override = chalk_mat if is_long else ochre_mat
		mark.position = Vector3(t * (span_w - 1.6), -0.15 + float((i * 3) % 5) * 0.24 - 0.32, 0.22)
		mark.rotation_degrees = Vector3(0.0, 0.0, -4.0 if is_long else 3.5)
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall.add_child(mark)
	var z := WallRunZone.new()
	z.name = node_name
	z.position = Vector3(center_x, 2.3, -0.45)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(span_w + 0.6, 2.8, 2.2)
	cs.shape = sh
	z.add_child(cs)
	interactables_root.add_child(z)


func _add_viaduct_supports(x_start: float, x_end: float, step_m: float, deck_z: float) -> void:
	var x: float = x_start
	while x <= x_end + 0.1:
		var pier := MeshInstance3D.new()
		pier.name = "ViaductSupportPier_%d" % int(x)
		var pm := BoxMesh.new()
		pm.size = Vector3(1.8, 8.6, 2.8)
		pier.mesh = pm
		pier.material_override = _mat_concrete
		pier.position = Vector3(x, -5.2, deck_z)
		pier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(pier)
		# Arched underside cross-beam cap.
		var cap := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(step_m * 0.65, 0.65, 3.0)
		cap.mesh = cm
		cap.material_override = _mat_pillar
		cap.position = Vector3(x, -1.25, deck_z)
		cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(cap)
		x += step_m


func _add_deck_parapet(x_center: float, length_m: float, deck_z: float) -> void:
	var rail_z: float = deck_z - 1.55
	var top_rail := MeshInstance3D.new()
	var trm := BoxMesh.new()
	trm.size = Vector3(length_m, 0.06, 0.08)
	top_rail.mesh = trm
	top_rail.material_override = _mat_iron
	top_rail.position = Vector3(x_center, 0.92, rail_z)
	top_rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(top_rail)
	var mid_rail := MeshInstance3D.new()
	var mrm := BoxMesh.new()
	mrm.size = Vector3(length_m, 0.045, 0.06)
	mid_rail.mesh = mrm
	mid_rail.material_override = _mat_iron
	mid_rail.position = Vector3(x_center, 0.48, rail_z)
	mid_rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(mid_rail)
	var post_cnt: int = maxi(2, int(length_m / 4.0))
	for i: int in post_cnt:
		var t: float = float(i) / float(maxi(1, post_cnt - 1)) - 0.5
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.08, 0.96, 0.08)
		post.mesh = pm
		post.material_override = _mat_iron
		post.position = Vector3(x_center + t * (length_m - 0.6), 0.48, rail_z)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(post)


func _build_industrial_catwalk(node_name: String, center_x: float, top_y: float, span_w: float, depth_z: float) -> StaticBody3D:
	var deck_h: float = 0.24
	var deck_center_y: float = top_y - deck_h * 0.5
	var body := _add_box(world_root, node_name, Vector3(center_x, deck_center_y, -4.0), Vector3(span_w, deck_h, depth_z), 1, _mat_steel)
	var pillar_h: float = (deck_center_y - deck_h * 0.5) - (-3.0)
	for px_off: float in [-span_w * 0.44, 0.0, span_w * 0.44]:
		for pz_off: float in [-depth_z * 0.42, depth_z * 0.42]:
			var pil := MeshInstance3D.new()
			var pm := BoxMesh.new()
			pm.size = Vector3(0.24, pillar_h, 0.24)
			pil.mesh = pm
			pil.material_override = _mat_iron
			pil.position = Vector3(px_off, -deck_h * 0.5 - pillar_h * 0.5, pz_off)
			body.add_child(pil)
	var rail_z: float = -depth_z * 0.5 + 0.08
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
	# Zone 1: Rooftop Entry (X = -4..40) with engineered piers & steel parapet
	_add_box(world_root, "ViaductDeckA", Vector3(18.0, -0.5, 0.0), Vector3(44.0, 1.0, 3.4), 1, _mat_concrete)
	_add_viaduct_supports(0.0, 36.0, 12.0, 0.0)
	_add_deck_parapet(18.0, 44.0, 0.0)

	# Zone 2: Wall-Run Gauntlet (40..92) with two 10 m gaps
	_add_wall_run_panel("WallRunV1", 45.5, 11.2)
	_add_box(world_root, "ViaductDeckB", Vector3(60.5, -0.5, 0.0), Vector3(19.0, 1.0, 3.4), 1, _mat_concrete)
	_add_viaduct_supports(54.0, 68.0, 14.0, 0.0)
	_add_deck_parapet(60.5, 19.0, 0.0)
	_add_wall_run_panel("WallRunV2", 75.5, 11.2)

	# Zone 3 & 4: Shield Ambush + Pier Exit (81..196)
	_add_box(world_root, "ViaductDeckC", Vector3(138.5, -0.5, 0.0), Vector3(115.0, 1.0, 3.6), 1, _mat_concrete)
	_add_viaduct_supports(88.0, 188.0, 16.0, 0.0)
	_add_deck_parapet(138.5, 115.0, 0.0)
	_build_industrial_catwalk("SniperCatwalkV3", 136.0, 2.4, 10.0, 2.6)

	# Distant viaduct track bed + steel rails + massive concrete viaduct piers
	var track_mi := MeshInstance3D.new()
	track_mi.name = "BackgroundTrack"
	var tm := BoxMesh.new()
	tm.size = Vector3(205.0, 0.7, 2.4)
	track_mi.mesh = tm
	track_mi.material_override = _mat_concrete
	track_mi.position = Vector3(95.0, -0.9, -6.4)
	world_root.add_child(track_mi)
	_add_viaduct_supports(10.0, 182.0, 22.0, -6.4)
	for rz: float in [-5.85, -6.95]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(205.0, 0.12, 0.12)
		rail.mesh = rm
		rail.material_override = _mat_steel
		rail.position = Vector3(95.0, -0.50, rz)
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world_root.add_child(rail)


func _build_metro_train() -> void:
	_train_group = Node3D.new()
	_train_group.name = "MetroTrain"
	_train_group.position = Vector3(_train_x, -0.44, -6.4)

	var window_mat := StandardMaterial3D.new()
	window_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	window_mat.albedo_color = Color(1.0, 0.80, 0.36, 1.0)
	var head_mat := StandardMaterial3D.new()
	head_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	head_mat.albedo_color = Color(1.0, 0.90, 0.56, 0.34)
	head_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	head_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	head_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tail_mat := StandardMaterial3D.new()
	tail_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tail_mat.albedo_color = Color(1.0, 0.16, 0.14, 0.95)

	if ResourceLoader.exists(PROP_TRAIN_PATH):
		var train_tex: Texture2D = load(PROP_TRAIN_PATH) as Texture2D
		var car_w: float = 1536.0 * 0.0085 # ~13.05 m
		var car_h: float = 390.0 * 0.0085  # ~3.31 m
		for car_i: int in 2:
			var sp := Sprite3D.new()
			sp.name = "MetroCar_%d" % car_i
			sp.texture = train_tex
			sp.pixel_size = 0.0085
			sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			sp.shaded = false
			sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sp.flip_h = (car_i == 0)
			sp.position = Vector3(float(car_i) * (car_w + 0.35), car_h * 0.5, 0.0)
			_train_group.add_child(sp)
			# Dark recessed rubber gangway connector between cars.
			if car_i == 0:
				var gw := MeshInstance3D.new()
				var gbm := BoxMesh.new()
				gbm.size = Vector3(0.55, car_h * 0.66, 1.4)
				gw.mesh = gbm
				gw.material_override = _mat_iron
				gw.position = Vector3(car_w * 0.5 + 0.18, car_h * 0.44, -0.05)
				gw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_train_group.add_child(gw)
		# Forward warm headlight beam + red rear tail lamps.
		var beam := MeshInstance3D.new()
		beam.name = "TrainHeadlightCone"
		var bqm := QuadMesh.new()
		bqm.size = Vector2(7.5, 2.2)
		beam.mesh = bqm
		beam.material_override = head_mat
		beam.position = Vector3(car_w * 1.5 + 3.7, 1.05, 0.08)
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_train_group.add_child(beam)

		var tail := MeshInstance3D.new()
		tail.name = "TrainTailLamp"
		var tbm := BoxMesh.new()
		tbm.size = Vector3(0.28, 0.28, 0.3)
		tail.mesh = tbm
		tail.material_override = tail_mat
		tail.position = Vector3(-car_w * 0.5 - 0.1, 1.05, 0.15)
		tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_train_group.add_child(tail)
	else:
		# Detailed multi-part Cairo Metro Train fallback (zero flat bare boxes).
		for car_i: int in 2:
			var cx: float = float(car_i) * 12.6
			var body := MeshInstance3D.new()
			body.name = "MetroBody_%d" % car_i
			var bm := BoxMesh.new()
			bm.size = Vector3(11.8, 2.75, 2.0)
			body.mesh = bm
			body.material_override = _mat_train
			body.position = Vector3(cx, 1.75, 0.0)
			body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_train_group.add_child(body)
			# Illuminated passenger windows.
			for wi: int in 5:
				var win := MeshInstance3D.new()
				win.name = "MetroWindow_%d_%d" % [car_i, wi]
				var wm := BoxMesh.new()
				wm.size = Vector3(1.65, 0.92, 0.08)
				win.mesh = wm
				win.material_override = window_mat
				win.position = Vector3(cx - 4.2 + float(wi) * 2.1, 1.95, 1.02)
				win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_train_group.add_child(win)
			# Bogie wheels on steel rails.
			for wx: float in [-3.8, 3.8]:
				var bogie := MeshInstance3D.new()
				var bgm := BoxMesh.new()
				bgm.size = Vector3(2.2, 0.48, 1.5)
				bogie.mesh = bgm
				bogie.material_override = _mat_iron
				bogie.position = Vector3(cx + wx, 0.24, 0.0)
				_train_group.add_child(bogie)

	# Subtle rail-spark MultiMesh under bogies.
	var spark_mm := MultiMesh.new()
	spark_mm.transform_format = MultiMesh.TRANSFORM_3D
	spark_mm.instance_count = 10
	var spk := BoxMesh.new()
	spk.size = Vector3(0.24, 0.05, 0.05)
	spark_mm.mesh = spk
	var spk_mat := StandardMaterial3D.new()
	spk_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spk_mat.albedo_color = Color(1.0, 0.78, 0.28, 0.9)
	for si: int in 10:
		spark_mm.set_instance_transform(si, Transform3D(Basis.IDENTITY, Vector3(-4.0 + float(si) * 2.2, 0.08 + float(si % 3) * 0.07, 0.55)))
	var sparks := MultiMeshInstance3D.new()
	sparks.name = "TrainRailSparks"
	sparks.multimesh = spark_mm
	sparks.material_override = spk_mat
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_train_group.add_child(sparks)
	world_root.add_child(_train_group)


func _build_rain_multimesh() -> void:
	var img := Image.create(4, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		var vy: float = float(y) / 31.0
		var v_fade: float = pow(sin(vy * PI), 1.35)
		for x: int in 4:
			var hx: float = sin((float(x) + 0.5) / 4.0 * PI)
			img.set_pixel(x, y, Color(0.76, 0.86, 0.98, clampf(v_fade * hx * 0.55, 0.0, 1.0)))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.albedo_color = Color(0.80, 0.90, 1.0, 0.56)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	var qm := QuadMesh.new()
	qm.size = Vector2(0.030, 1.25)
	qm.material = mat
	var rain := CPUParticles3D.new()
	rain.name = "ViaductRainParticles"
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


func _build_nour() -> void:
	if not ResourceLoader.exists(NOUR_SHEET_PATH) or not FileAccess.file_exists(NOUR_META_PATH):
		return
	var sheet: Texture2D = load(NOUR_SHEET_PATH)
	var mf: FileAccess = FileAccess.open(NOUR_META_PATH, FileAccess.READ)
	if mf == null:
		return
	var parsed: Variant = JSON.parse_string(mf.get_as_text())
	mf.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var anims: Dictionary = (parsed as Dictionary).get("animations", {})
	var s := AnimatedSprite3D.new()
	s.name = "Nour"
	s.position = Vector3(7.4, 1.024, -0.7)
	s.pixel_size = 0.008
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.shaded = true
	s.flip_h = true
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for pair_def: Array in [[&"idle", "nour_idle", NPC_IDLE_FPS], [&"talk", "nour_talk", NPC_TALK_FPS]]:
		var tn: StringName = pair_def[0]
		var mk: String = pair_def[1]
		if anims.has(mk):
			sf.add_animation(tn)
			sf.set_animation_speed(tn, float(pair_def[2]))
			sf.set_animation_loop(tn, true)
			for cell: Variant in anims[mk]["frames"]:
				var at := AtlasTexture.new()
				at.atlas = sheet
				at.region = Rect2(int(cell[0]) * 256, int(cell[1]) * 256, 256, 256)
				sf.add_frame(tn, at)
	s.sprite_frames = sf
	s.play(&"idle")
	world_root.add_child(s)
	_nour_sprite = s
	DialogueManager.dialogue_started.connect(_on_dialogue_speaker_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended_npcs)


func _update_nour_facing() -> void:
	if _nour_sprite == null or not is_instance_valid(_nour_sprite):
		return
	var dx: float = player.global_position.x - _nour_sprite.global_position.x
	if dx > NPC_FLIP_DEADZONE:
		_nour_sprite.flip_h = false
	elif dx < -NPC_FLIP_DEADZONE:
		_nour_sprite.flip_h = true


func _on_dialogue_speaker_changed(speaker: String, _line: String) -> void:
	if _nour_sprite != null and is_instance_valid(_nour_sprite):
		var want: StringName = &"talk" if speaker.to_lower().contains("nour") else &"idle"
		if _nour_sprite.animation != want:
			_nour_sprite.play(want)


func _on_dialogue_ended_npcs() -> void:
	if _nour_sprite != null and is_instance_valid(_nour_sprite) and _nour_sprite.animation != &"idle":
		_nour_sprite.play(&"idle")


func _build_zone_lights() -> void:
	var positions: Array[Vector3] = [
		Vector3(10.0, 4.5, 2.2),
		Vector3(30.0, 4.5, 2.2),
		Vector3(48.0, 4.5, 2.2),
		Vector3(68.0, 4.5, 2.2),
		Vector3(88.0, 4.5, 2.2),
		Vector3(106.0, 4.5, 2.2),
		Vector3(122.0, 4.5, 2.2),
		Vector3(140.0, 4.5, 2.2),
		Vector3(156.0, 4.5, 2.2),
		Vector3(170.0, 4.5, 2.2),
		Vector3(182.0, 4.5, 2.2),
	]
	for i: int in positions.size():
		var l := OmniLight3D.new()
		l.name = "ViaductLamp_%d" % i
		l.position = positions[i]
		l.light_color = Color(1.0, 0.72, 0.34, 1.0)
		l.light_energy = 2.0
		l.omni_range = 20.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	_update_active_lights()


func _build_interactables() -> void:
	var cp := CheckpointLamp.new()
	cp.name = "CheckpointViaduct94"
	cp.checkpoint_id = "cp_viaduct_94"
	cp.position = Vector3(94.0, 1.2, 0.0)
	var cp_cs := CollisionShape3D.new()
	var cp_sh := BoxShape3D.new()
	cp_sh.size = Vector3(1.8, 2.8, 2.4)
	cp_cs.shape = cp_sh
	cp.add_child(cp_cs)
	interactables_root.add_child(cp)

	var chest := LootChest.new()
	chest.name = "ViaductSupplyChest"
	chest.position = Vector3(148.0, 0.35, 0.0)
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
	cmi.material_override = _mat_pillar
	chest.add_child(cmi)
	interactables_root.add_child(chest)

	var exit_zone := LevelExitVan.new()
	exit_zone.name = "FreighterPierExit"
	exit_zone.position = Vector3(184.0, 1.2, 0.0)
	var ecs := CollisionShape3D.new()
	var esh := BoxShape3D.new()
	esh.size = Vector3(3.0, 2.8, 2.8)
	ecs.shape = esh
	exit_zone.add_child(ecs)
	var emi := MeshInstance3D.new()
	var ebm := BoxMesh.new()
	ebm.size = Vector3(2.8, 2.6, 1.6)
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(0.23, 0.91, 1.0, 0.72)
	emat.emission_enabled = true
	emat.emission = Color(0.23, 0.91, 1.0, 1.0)
	emat.emission_energy_multiplier = 0.65
	emi.mesh = ebm
	emi.material_override = emat
	exit_zone.add_child(emi)
	exit_zone.exit_reached.connect(func(_p: JashuPlayer) -> void: complete_level_3())
	interactables_root.add_child(exit_zone)


func _spawn_enemies() -> void:
	_shield_v3_1 = SHIELD_SCENE.instantiate() as IronWingShield
	_shield_v3_1.name = "Shield_V3_1"
	_shield_v3_1.position = Vector3(112.0, 0.3, 0.0)
	_shield_v3_1.force_red_first = true
	_shield_v3_1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(_shield_v3_1)
	_shield_v3_1.set_player_ref(player)

	var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	sm.name = "Smuggler_V3_1"
	sm.position = Vector3(126.0, 0.3, 0.0)
	sm.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(sm)
	sm.set_player_ref(player)

	_rifle_v3_1 = RIFLE_SCENE.instantiate() as IronWingRifle
	_rifle_v3_1.name = "Rifle_V3_1"
	_rifle_v3_1.position = Vector3(136.0, 2.336, -4.0)
	_rifle_v3_1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(_rifle_v3_1)
	_rifle_v3_1.set_player_ref(player)

	var sh2 := SHIELD_SCENE.instantiate() as IronWingShield
	sh2.name = "Shield_V3_2"
	sh2.position = Vector3(154.0, 0.3, 0.0)
	sh2.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(sh2)
	sh2.set_player_ref(player)

	# Breacher Shotgun debut + Knife Flanker + Saboteur on viaduct decks (7 enemies).
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_V3_1", 118.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_V3_1", 145.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_V3_1", 162.0, 0.0, player)


func _on_enemy_defeated(gold_drop: int, ammo_drop: int) -> void:
	player.add_gold(gold_drop)
	player.add_ammo(ammo_drop)
	AudioManager.play_sfx(&"gold_pickup", 0.06, -4.0)


func _update_tutorials() -> void:
	var px: float = player.global_position.x
	var sh_alive: bool = (_shield_v3_1 != null and is_instance_valid(_shield_v3_1) and not _shield_v3_1.is_dead)
	if not sh_alive:
		if not _tut_shield_done:
			_tut_shield_done = true
			hud.clear_tutorial_prompt(&"l3_shield_tut")
	elif px >= 98.0:
		if hud.get_active_tutorial_id() != &"l3_shield_tut":
			hud.set_tutorial_prompt(&"l3_shield_tut", TUT_SHIELD_PC, TUT_SHIELD_TOUCH)

	var r_alive: bool = (_rifle_v3_1 != null and is_instance_valid(_rifle_v3_1) and not _rifle_v3_1.is_dead)
	if not r_alive:
		_tut_sniper_done = true
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif px >= 120.0 and player.camera != null:
		var tp: Vector3 = _rifle_v3_1.global_position + Vector3(0.0, 1.25, 0.0)
		hud.set_sniper_beacon(
			player.camera.unproject_position(tp) if not player.camera.is_position_behind(tp) else Vector2.ZERO,
			not player.camera.is_position_behind(tp)
		)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Nour",
			"line": "Keep those antique gold wrist cuffs in the bag. Metal bands on my wrists always make me feel tied up.",
			"vo": VO_DIR + "l3_nour_cuff_plant.wav",
		},
		{
			"speaker": "Jashu",
			"line": "Fair enough. Stay behind the concrete arch when the express train rolls past.",
			"vo": VO_DIR + "l3_jashu_cuff_reply.wav",
		},
		{
			"speaker": "Nour",
			"line": "Iron Wing snipers are riding the night train! Dodge-roll behind the shield guards and stay moving.",
			"vo": VO_DIR + "l3_nour_train_warn.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_3() -> void:
	if _level_done:
		return
	_level_done = true
	AudioManager.stop_all_ambience()
	DialogueManager.show_line(
		"Nour",
		"There is the Nile freighter pier ahead. Kareem's auction ship is still docked!",
		VO_DIR + "l3_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		3,
		"Viaduct Chase",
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
