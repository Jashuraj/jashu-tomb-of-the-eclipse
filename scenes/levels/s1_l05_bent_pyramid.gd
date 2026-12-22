class_name LevelBentPyramid
extends Node3D
## Season 1 Level 5: Fifty-Four Degrees (Dahshur Bent Pyramid, X = 0..192 m).
## Unlocks Weight Shift wall-run traversal across the 54° smooth limestone casing
## and culminates in Boss 1: The Sand Warden before the lower corbelled chamber.

const BOSS_SCENE: PackedScene = preload("res://scenes/enemies/boss_sand_warden.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const NOUR_SHEET_PATH: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META_PATH: String = "res://assets/sprites/npcs/nour_sheet_meta.json"

const TEX_LIMESTONE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_SAND_PATH: String = "res://assets/textures/bent_pyramid/tex_desert_sand.png"
const TEX_CORBELLED_PATH: String = "res://assets/textures/bent_pyramid/tex_corbelled_stone.png"
const BG_DESERT_PATH: String = "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)
const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

const TUT_WEIGHT_PC: String = "WEIGHT SHIFT: PRESS [2] OR [X] -> [Q] TO RUN ACROSS THE 54° WALL"
const TUT_WEIGHT_TOUCH: String = "WEIGHT SHIFT: TAP [CYCLE] -> [POWER] TO RUN ACROSS 54° WALL"

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _boss_music_active: bool = false
var _tut_weight_shown: bool = false
var _tut_weight_done: bool = false
var _arena_locked: bool = false
var _boss_defeated: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _nour_sprite: AnimatedSprite3D = null
var _arena_door_back: StaticBody3D = null
var _chamber_door_front: StaticBody3D = null
var _boss: BossSandWarden = null

var _mat_sand: StandardMaterial3D = null
var _mat_limestone: StandardMaterial3D = null
var _mat_corbelled: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_5_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 5, "FIFTY-FOUR DEGREES", "CROSS THE 54° CASING & DEFEAT THE SAND WARDEN")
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
	_build_nour()
	_build_zone_lights()
	_build_boss()
	_build_exit()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L5_EXPLORE, AudioManager.MUSIC_L2_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if hud != null and is_instance_valid(hud):
		hud.hide_boss_bar()
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_speaker_changed):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_speaker_changed)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended_npcs):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended_npcs)


func _on_settings_changed(s: Dictionary) -> void:
	GameManager.apply_graphics_preset_to_lights(self, str(s.get("graphics_preset", "medium")))


func _on_weight_shift_changed(active: bool, _stamina: float, _max_s: float) -> void:
	if active and _tut_weight_shown and not _tut_weight_done:
		_tut_weight_done = true
		hud.clear_tutorial_prompt(&"l5_weight_shift")


func _physics_process(delta: float) -> void:
	if _level_done:
		return
	_elapsed_sec += delta
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()

	_update_nour_facing()
	_update_zone_triggers()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Use Weight Shift [2 / X -> Q] to hold the 54° limestone wall.")


func _update_active_lights() -> void:
	var px: float = player.global_position.x
	var ranked: Array[Dictionary] = []
	for l: OmniLight3D in _zone_lights:
		ranked.append({"light": l, "dist": absf(l.global_position.x - px)})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	for i: int in ranked.size():
		(ranked[i]["light"] as OmniLight3D).visible = (i < 3)


func _make_material(tex_path: String, fallback_col: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.05
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.albedo_color = Color.WHITE
		mat.uv1_triplanar = true
		var inv: float = 1.0 / maxf(tile_m, 0.25)
		mat.uv1_scale = Vector3(inv, inv, inv)
	else:
		mat.albedo_color = fallback_col
	return mat


func _init_materials() -> void:
	# Use pebbly sand texture (tex_corbelled_stone.png) when tex_desert_sand.png is not yet on disk.
	var sand_src: String = TEX_SAND_PATH if ResourceLoader.exists(TEX_SAND_PATH) else TEX_CORBELLED_PATH
	_mat_sand = _make_material(sand_src, Color(0.56, 0.42, 0.28, 1.0), 4.0, 0.92)
	_mat_sand.albedo_color = Color(0.76, 0.66, 0.56, 1.0)
	_mat_limestone = _make_material(TEX_LIMESTONE_PATH, Color(0.52, 0.42, 0.32, 1.0), 3.6, 0.80)
	# Moody twilight sandstone tone (never blown-out yellow!).
	_mat_limestone.albedo_color = Color(0.56, 0.46, 0.38, 1.0)
	_mat_corbelled = _make_material(TEX_CORBELLED_PATH, Color(0.30, 0.25, 0.21, 1.0), 3.2, 0.88)
	_mat_corbelled.albedo_color = Color(0.46, 0.40, 0.34, 1.0)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"desert", player, BG_DESERT_PATH)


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
	sm.size = Vector3(sz.x, 0.24, 0.08)
	stripe.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.95, 0.80, 0.28, 0.82)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stripe.material_override = mat
	stripe.position = Vector3(0.0, 0.0, -0.05)
	stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wz.add_child(stripe)
	interactables_root.add_child(wz)
	return wz


func _build_geometry() -> void:
	# Zone 1: Desert camp approach & dune ramp (X = -6..42)
	_add_solid_box("DesertApproachFloor", Vector3(18.0, -0.5, 0.0), Vector3(48.0, 1.0, 4.4), _mat_sand)
	_add_solid_box("ApproachBoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.5, 8.0, 4.4), _mat_limestone)

	# Zone 2: Wide chasm with steep 54° smooth limestone casing (X = 42..86)
	_add_solid_box("CasingWall54", Vector3(64.0, 2.8, -1.6), Vector3(46.0, 9.0, 2.0), _mat_limestone)
	_add_wall_run_zone("WallRunCasing54", Vector3(49.5, 2.2, -0.5), Vector3(17.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunCasing54B", Vector3(64.0, 2.2, -0.5), Vector3(16.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunCasing54C", Vector3(78.5, 2.2, -0.5), Vector3(17.0, 3.6, 2.2))
	_add_solid_box("MidStepLedge", Vector3(64.0, -0.4, 0.0), Vector3(8.0, 0.8, 3.8), _mat_limestone)
	_add_solid_box("CasingStepWest", Vector3(51.5, -0.45, 0.0), Vector3(4.5, 0.9, 3.6), _mat_limestone)
	_add_solid_box("CasingStepEast", Vector3(76.5, -0.45, 0.0), Vector3(4.5, 0.9, 3.6), _mat_limestone)

	# Zone 3: North Entrance Boss Arena (X = 86..148)
	_add_solid_box("BossArenaFloor", Vector3(117.0, -0.5, 0.0), Vector3(62.0, 1.0, 4.8), _mat_sand)
	# Low broken ruined temple parapet (1.4 m) so twilight pyramid & eclipse sky shine behind the fight!
	_add_solid_box("BossArenaParapet", Vector3(117.0, 0.7, -2.5), Vector3(62.0, 1.4, 1.4), _mat_limestone)
	for cap_i: int in 14:
		var cx: float = 89.0 + float(cap_i) * 4.3
		if cap_i % 3 != 1:
			var ch: float = 0.24 + float((cap_i * 7) % 4) * 0.09
			_add_solid_box("ParapetCap_%d" % cap_i, Vector3(cx, 1.4 + ch * 0.5, -2.5), Vector3(2.4, ch, 1.3), _mat_limestone)
	# Side 54° casing wall-run panels to evade Boss Phase 2 falling sand waves
	_add_wall_run_zone("ArenaWallRunLeft", Vector3(104.0, 2.3, -0.6), Vector3(12.0, 3.2, 1.4))
	_add_wall_run_zone("ArenaWallRunRight", Vector3(132.0, 2.3, -0.6), Vector3(12.0, 3.2, 1.4))

	_arena_door_back = _add_solid_box("ArenaDoorBack", Vector3(92.0, 2.6, 0.0), Vector3(1.2, 6.2, 4.2), _mat_corbelled)
	_arena_door_back.visible = false
	_arena_door_back.collision_layer = 0

	_chamber_door_front = _add_solid_box("ChamberDoorFront", Vector3(145.0, 2.6, 0.0), Vector3(1.2, 6.2, 4.2), _mat_corbelled)

	# Zone 4: Lower Corbelled Chamber Entry (X = 148..194)
	_add_solid_box("CorbelledFloor", Vector3(171.0, -0.5, 0.0), Vector3(46.0, 1.0, 4.6), _mat_corbelled)
	_add_solid_box("CorbelledCeiling", Vector3(171.0, 6.2, 0.0), Vector3(46.0, 1.2, 4.8), _mat_corbelled)
	_add_solid_box("CorbelledBack", Vector3(171.0, 2.8, -2.2), Vector3(46.0, 6.8, 1.2), _mat_corbelled)
	_build_desert_props()


func _build_desert_props() -> void:
	var props := Node3D.new()
	props.name = "DesertProps"
	world_root.add_child(props)

	var crate_mat := StandardMaterial3D.new()
	crate_mat.albedo_color = Color(0.32, 0.22, 0.14, 1.0)
	crate_mat.roughness = 0.85
	var bronze_mat := StandardMaterial3D.new()
	bronze_mat.albedo_color = Color(0.38, 0.28, 0.16, 1.0)
	bronze_mat.metallic = 0.72
	bronze_mat.roughness = 0.45
	var flame_mat := StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(1.0, 0.56, 0.14, 0.94)
	var lantern_mat := StandardMaterial3D.new()
	lantern_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lantern_mat.albedo_color = Color(1.0, 0.82, 0.40, 1.0)

	# Zone 1 Expedition camp crates & lantern near Nour (flush on Y = 0.0).
	for c_pos: Vector3 in [Vector3(4.3, 0.36, -1.25), Vector3(6.9, 0.30, -1.22), Vector3(7.6, 0.42, -1.35)]:
		var sz: float = c_pos.y * 2.0
		var cr := MeshInstance3D.new()
		var cbm := BoxMesh.new()
		cbm.size = Vector3(sz, sz, sz)
		cr.mesh = cbm
		cr.material_override = crate_mat
		cr.position = c_pos
		props.add_child(cr)
	var lant := MeshInstance3D.new()
	var lbm := CylinderMesh.new()
	lbm.top_radius = 0.09
	lbm.bottom_radius = 0.10
	lbm.height = 0.24
	lant.mesh = lbm
	lant.material_override = lantern_mat
	lant.position = Vector3(4.3, 0.84, -1.25)
	props.add_child(lant)

	# Weathered obelisk stumps & half-buried carved sandstone blocks (Zone 1 & Boss Arena).
	for ox: float in [14.0, 29.0, 99.0, 138.0]:
		var ob := MeshInstance3D.new()
		ob.name = "ObeliskStump_%d" % int(ox)
		var om := CylinderMesh.new()
		om.top_radius = 0.42
		om.bottom_radius = 0.62
		om.height = 2.6
		om.radial_segments = 4
		ob.mesh = om
		ob.material_override = _mat_limestone
		ob.position = Vector3(ox, 1.2, -1.85)
		ob.rotation_degrees = Vector3(0.0, 45.0, -4.0 if int(ox) % 2 == 0 else 5.0)
		props.add_child(ob)

	for bx: float in [19.5, 36.0, 107.0, 124.0, 133.5]:
		var blk := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.8, 0.85, 1.1)
		blk.mesh = bm
		blk.material_override = _mat_limestone
		blk.position = Vector3(bx, 0.28, -1.65)
		blk.rotation_degrees = Vector3(0.0, 12.0 if int(bx) % 2 == 0 else -9.0, 6.0)
		props.add_child(blk)

	# Cracked temple pillars framing the Boss Arena (never blocking background sky vista).
	for px: float in [94.0, 110.0, 127.0, 141.0]:
		var ph: float = 3.2 if px > 100.0 and px < 135.0 else 4.6
		var pil := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.48
		pm.bottom_radius = 0.56
		pm.height = ph
		pm.radial_segments = 8
		pil.mesh = pm
		pil.material_override = _mat_limestone
		pil.position = Vector3(px, ph * 0.5, -2.1)
		props.add_child(pil)

	# Flickering bronze fire braziers with warm spark CPUParticles3D (zero extra OmniLight3D).
	var spark_mesh := BoxMesh.new()
	spark_mesh.size = Vector3(0.09, 0.09, 0.09)
	spark_mesh.material = flame_mat
	for brx: float in [10.5, 97.0, 117.0, 136.0]:
		var br := Node3D.new()
		br.name = "FireBrazier_%d" % int(brx)
		br.position = Vector3(brx, 0.0, -1.55)
		var stand := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.36
		sm.bottom_radius = 0.24
		sm.height = 0.92
		sm.radial_segments = 6
		stand.mesh = sm
		stand.material_override = bronze_mat
		stand.position = Vector3(0.0, 0.46, 0.0)
		br.add_child(stand)
		var bowl := MeshInstance3D.new()
		var bwm := CylinderMesh.new()
		bwm.top_radius = 0.54
		bwm.bottom_radius = 0.28
		bwm.height = 0.34
		bwm.radial_segments = 8
		bowl.mesh = bwm
		bowl.material_override = bronze_mat
		bowl.position = Vector3(0.0, 1.04, 0.0)
		br.add_child(bowl)
		var fire := CPUParticles3D.new()
		fire.amount = 14
		fire.lifetime = 0.75
		fire.position = Vector3(0.0, 1.24, 0.0)
		fire.mesh = spark_mesh
		fire.direction = Vector3(0.0, 1.0, 0.0)
		fire.spread = 22.0
		fire.gravity = Vector3(0.0, 2.2, 0.0)
		fire.initial_velocity_min = 0.6
		fire.initial_velocity_max = 1.6
		fire.scale_amount_min = 0.6
		fire.scale_amount_max = 1.4
		fire.emitting = true
		br.add_child(fire)
		props.add_child(br)

	# Drifting desert sand wisps across Boss Arena.
	var sand_wisp := CPUParticles3D.new()
	sand_wisp.name = "ArenaSandWisps"
	sand_wisp.position = Vector3(117.0, 0.9, -0.8)
	sand_wisp.amount = 28
	sand_wisp.lifetime = 3.2
	sand_wisp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sand_wisp.emission_box_extents = Vector3(24.0, 1.1, 0.8)
	var sw_mesh := BoxMesh.new()
	sw_mesh.size = Vector3(0.18, 0.03, 0.03)
	var sw_mat := StandardMaterial3D.new()
	sw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sw_mat.albedo_color = Color(0.82, 0.66, 0.44, 0.42)
	sw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sw_mesh.material = sw_mat
	sand_wisp.mesh = sw_mesh
	sand_wisp.direction = Vector3(-1.0, 0.06, 0.0)
	sand_wisp.spread = 8.0
	sand_wisp.gravity = Vector3.ZERO
	sand_wisp.initial_velocity_min = 1.8
	sand_wisp.initial_velocity_max = 3.6
	sand_wisp.emitting = true
	# Real packed obelisk & boulder cutout props grounded flush on Y = 0.0.
	S1LevelKit.add_prop_sprite(props, "PropObelisk_1", S1LevelKit.PROP_OBELISK, 22.0, 0.0, -1.9, 3.8)
	S1LevelKit.add_prop_sprite(props, "PropObelisk_2", S1LevelKit.PROP_OBELISK, 102.0, 0.0, -2.0, 4.1)
	S1LevelKit.add_prop_sprite(props, "PropBoulder_1", S1LevelKit.PROP_BOULDER, 33.0, 0.0, -1.8, 1.8)
	S1LevelKit.add_prop_sprite(props, "PropBoulder_2", S1LevelKit.PROP_BOULDER, 134.0, 0.0, -1.9, 2.0)
	props.add_child(sand_wisp)


func _build_nour() -> void:
	if not (ResourceLoader.exists(NOUR_SHEET_PATH) and FileAccess.file_exists(NOUR_META_PATH)):
		return
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var sheet: Texture2D = load(NOUR_SHEET_PATH)
	var meta: Dictionary = {}
	var mf: FileAccess = FileAccess.open(NOUR_META_PATH, FileAccess.READ)
	if mf != null:
		var parsed: Variant = JSON.parse_string(mf.get_as_text())
		mf.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			meta = parsed
	var anims: Dictionary = meta.get("animations", {})
	for pair_cfg: Array in [[&"idle", "nour_idle", NPC_IDLE_FPS], [&"talk", "nour_talk", NPC_TALK_FPS]]:
		var aname: StringName = pair_cfg[0]
		var mkey: String = str(pair_cfg[1])
		sf.add_animation(aname)
		sf.set_animation_speed(aname, float(pair_cfg[2]))
		sf.set_animation_loop(aname, true)
		var cells: Array = anims.get(mkey, {}).get("frames", [])
		for c: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(c[0]) * 256, int(c[1]) * 256, 256, 256)
			sf.add_frame(aname, atlas)
	_nour_sprite = AnimatedSprite3D.new()
	_nour_sprite.name = "Nour"
	_nour_sprite.sprite_frames = sf
	_nour_sprite.pixel_size = 0.008
	_nour_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_nour_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_nour_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_nour_sprite.shaded = true
	_nour_sprite.position = Vector3(5.6, 1.02, -0.3)
	_nour_sprite.flip_h = true
	_nour_sprite.play(&"idle")
	world_root.add_child(_nour_sprite)
	DialogueManager.dialogue_started.connect(_on_dialogue_speaker_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended_npcs)


func _on_dialogue_speaker_changed(speaker: String, _line: String) -> void:
	if _nour_sprite == null:
		return
	_nour_sprite.play(&"talk" if speaker.to_lower().contains("nour") else &"idle")


func _on_dialogue_ended_npcs() -> void:
	if _nour_sprite != null:
		_nour_sprite.play(&"idle")


func _update_nour_facing() -> void:
	if _nour_sprite == null:
		return
	var dx: float = player.global_position.x - _nour_sprite.global_position.x
	if dx > NPC_FLIP_DEADZONE:
		_nour_sprite.flip_h = false
	elif dx < -NPC_FLIP_DEADZONE:
		_nour_sprite.flip_h = true


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(8.0, 4.2, 2.2), Color(1.0, 0.78, 0.44, 1.0), 2.8, 18.0],
		[Vector3(64.0, 4.4, 2.0), Color(0.95, 0.74, 0.40, 1.0), 2.4, 20.0],
		[Vector3(117.0, 5.2, 2.5), Color(1.0, 0.66, 0.28, 1.0), 3.0, 22.0],
		[Vector3(168.0, 4.2, 1.8), Color(0.32, 0.85, 0.96, 1.0), 2.5, 18.0],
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


func _build_boss() -> void:
	_boss = BOSS_SCENE.instantiate() as BossSandWarden
	_boss.name = "BossSandWarden"
	_boss.position = Vector3(126.0, 0.2, 0.0)
	_boss.arena_min_x = 95.0
	_boss.arena_max_x = 141.0
	enemies_root.add_child(_boss)
	_boss.engaged.connect(_on_boss_engaged)
	_boss.stats_changed.connect(_on_boss_stats_changed)
	_boss.defeated.connect(_on_boss_defeated)
	# Desert approach beat: 5 regulars + Boss 1 Sand Warden.
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L5_1", 26.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L5_1", 34.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L5_1", 74.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L5_1", 80.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L5_2", 86.0, 0.0, player)


func _on_boss_engaged() -> void:
	if dialogue != null and is_instance_valid(dialogue):
		dialogue.dismiss_all()
	else:
		DialogueManager.hide_line()
	AudioManager.stop_vo()
	if not _arena_locked:
		_arena_locked = true
		_arena_door_back.visible = true
		_arena_door_back.collision_layer = 1
	if not _boss_music_active:
		_boss_music_active = true
		AudioManager.play_music_with_fallback(AudioManager.MUSIC_BOSS_SAND_WARDEN, AudioManager.MUSIC_L4_COMBAT, 0.9)
	hud.show_boss_bar("THE SAND WARDEN", 1.0, 0.0, false)


func _on_boss_stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool) -> void:
	if _boss_defeated:
		hud.hide_boss_bar()
		return
	hud.show_boss_bar("THE SAND WARDEN", hp_ratio, posture_ratio, staggered)


func _on_boss_defeated(gold_drop: int) -> void:
	_boss_defeated = true
	hud.hide_boss_bar()
	player.add_gold(gold_drop)
	_arena_door_back.visible = false
	_arena_door_back.collision_layer = 0
	_chamber_door_front.visible = false
	_chamber_door_front.collision_layer = 0
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L5_EXPLORE, AudioManager.MUSIC_L2_EXPLORE, 1.2)
	DialogueManager.show_line(
		"Nour",
		"The north shaft is open. Step down into the corbelled chamber, and watch for double doors.",
		VO_DIR + "l5_nour_exit.wav"
	)
	GameManager.set_level_info(1, 5, "FIFTY-FOUR DEGREES", "DESCEND INTO THE CORBELLED CHAMBER")


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "ChamberExit"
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
	bm.albedo_color = Color(0.24, 0.88, 1.0, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player and _boss_defeated:
			complete_level_5()
	)
	interactables_root.add_child(exit_area)


func _update_zone_triggers() -> void:
	var px: float = player.global_position.x
	if not _tut_weight_shown and px >= 32.0 and px < 84.0:
		_tut_weight_shown = true
		hud.set_tutorial_prompt(&"l5_weight_shift", TUT_WEIGHT_PC, TUT_WEIGHT_TOUCH)
		DialogueManager.show_line(
			"Nour",
			"Cycle to Weight Shift and trigger it mid-leap. It holds your boots on that steep fifty-four degree casing.",
			VO_DIR + "l5_nour_weight_hint.wav"
		)
	elif not _tut_weight_done and px >= 84.0:
		_tut_weight_done = true
		hud.clear_tutorial_prompt(&"l5_weight_shift")

	if _boss != null and not _boss.is_engaged and not _boss.is_dead and px >= 96.0:
		_boss.engage()


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Jashu",
			"line": "Fifty-four degrees of sheer casing stone. No wonder the ancients built it bent halfway up.",
			"vo": VO_DIR + "l5_jashu_brief.wav",
		},
		{
			"speaker": "Nour",
			"line": "Thermal scan shows a sealed north chamber past that broken ramp. You will need Weight Shift to cross the slick limestone wall.",
			"vo": VO_DIR + "l5_nour_brief.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_5() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(
		1,
		5,
		"Fifty-Four Degrees",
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
