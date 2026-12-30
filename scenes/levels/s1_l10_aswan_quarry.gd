class_name LevelAswanQuarry
extends Node3D
## Season 1 Level 10: The Unfinished Giant (Aswan Rose Granite Quarry, X = 0..204 m — GDD Section 12).
## Unfinished Obelisk wall-run parkour, crane night raid, and Boss 2: Iron Wing Gunship Rig.

const GUNSHIP_SCENE: PackedScene = preload("res://scenes/enemies/boss_gunship_rig.tscn")
const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const TEX_GRANITE_PATH: String = "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png"
const TEX_CONCRETE_PATH: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const TEX_CONTAINER_PATH: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const BG_QUARRY_PATH: String = "res://assets/textures/backgrounds/bg_l10_aswan_quarry.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _arena_locked: bool = false
var _boss_defeated: bool = false
var _reinforcements_spawned: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _gate_back: StaticBody3D = null
var _gate_front: StaticBody3D = null
var _boss: BossGunshipRig = null
var _reinforcement_nodes: Array[Node] = []
var _arena_ammo_crates: Array[LootChest] = []
var _arena_crate_timers: PackedFloat32Array = PackedFloat32Array()

var _mat_granite: StandardMaterial3D = null
var _mat_concrete: StandardMaterial3D = null
var _mat_steel: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_10_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 10, "THE UNFINISHED GIANT", "CROSS THE OBELISK & DOWN THE GUNSHIP RIG")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	var prior_shards: int = int(SaveManager.current_data.get("scarab_shards", 0))
	player.shards = clampi(prior_shards, 0, JashuPlayer.TOTAL_SHARDS)
	player.shards_changed.emit(player.shards, JashuPlayer.TOTAL_SHARDS)
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_zone_lights()
	_build_boss()
	_build_supply_crates()
	_build_exit()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L5_EXPLORE, AudioManager.MUSIC_L4_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_vo()
	if hud != null and is_instance_valid(hud):
		hud.hide_boss_bar()
		hud.set_sniper_beacon(Vector2.ZERO, false)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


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
	_update_triggers_and_beacon()
	_update_arena_ammo_respawn(delta)

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Watch the red searchlight sweep and fire at the pulsing rotor weak point.")


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _make_material(tex_path: String, tint: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.10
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
	_mat_granite = _make_material(S1LevelKit.TEX_ASWAN_GRANITE, Color(0.92, 0.80, 0.74, 1.0), 3.6, 0.80)
	_mat_concrete = _make_material(TEX_CONCRETE_PATH, Color(0.62, 0.58, 0.56, 1.0), 3.8, 0.84)
	_mat_steel = _make_material(TEX_CONTAINER_PATH, Color(0.45, 0.42, 0.40, 1.0), 3.0, 0.65)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"desert", player, BG_QUARRY_PATH)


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
	interactables_root.add_child(wz)
	return wz


func _build_geometry() -> void:
	# Zone 1: Quarry entry (X = -6..46)
	_add_solid_box("QuarryFloorZ1", Vector3(20.0, -0.5, 0.0), Vector3(52.0, 1.0, 4.6), _mat_granite)
	_add_solid_box("BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.5, 8.0, 4.4), _mat_granite)

	# Zone 2: Giant Unfinished Obelisk wall-run parkour (X = 46..98)
	_add_solid_box("UnfinishedObeliskBody", Vector3(72.0, 2.2, -1.6), Vector3(56.0, 6.4, 2.0), _mat_granite)
	_add_wall_run_zone("WallRunQuarryA", Vector3(51.5, 2.2, -0.5), Vector3(14.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunQuarryA2", Vector3(62.5, 2.2, -0.5), Vector3(13.0, 3.6, 2.2))
	_add_solid_box("ObeliskSafeStepW", Vector3(56.5, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_concrete)
	_add_solid_box("ObeliskStep", Vector3(72.0, -0.4, 0.0), Vector3(10.0, 1.0, 4.4), _mat_concrete)
	_add_wall_run_zone("WallRunQuarryB", Vector3(82.0, 2.2, -0.5), Vector3(14.0, 3.6, 2.2))
	_add_wall_run_zone("WallRunQuarryB2", Vector3(93.0, 2.2, -0.5), Vector3(14.0, 3.6, 2.2))
	_add_solid_box("ObeliskSafeStepE", Vector3(87.5, -0.45, 0.0), Vector3(4.5, 1.0, 4.2), _mat_concrete)

	# Zone 3: Crane Rig Arena (Boss 2: Iron Wing Gunship Rig, X = 98..162)
	_add_solid_box("CraneArenaFloor", Vector3(130.0, -0.5, 0.0), Vector3(64.0, 1.0, 5.2), _mat_concrete)
	_add_solid_box("CoverBlockL", Vector3(114.0, 0.9, -0.9), Vector3(3.0, 1.8, 1.4), _mat_steel)
	_add_solid_box("CoverBlockR", Vector3(144.0, 0.9, -0.9), Vector3(3.0, 1.8, 1.4), _mat_steel)
	_add_wall_run_zone("ArenaCraneWallL", Vector3(122.0, 2.5, -0.6), Vector3(14.0, 3.0, 1.4))
	_add_wall_run_zone("ArenaCraneWallR", Vector3(138.0, 2.5, -0.6), Vector3(14.0, 3.0, 1.4))
	_gate_back = _add_solid_box("QuarryGateBack", Vector3(100.0, 2.8, 0.0), Vector3(1.2, 6.4, 4.6), _mat_steel)
	_gate_back.visible = false
	_gate_back.collision_layer = 0
	_gate_front = _add_solid_box("QuarryGateFront", Vector3(159.0, 2.8, 0.0), Vector3(1.2, 6.4, 4.6), _mat_steel)

	# Zone 4: Deep Trench exit (X = 162..204)
	_add_solid_box("TrenchExitFloor", Vector3(183.0, -0.5, 0.0), Vector3(42.0, 1.0, 4.8), _mat_granite)

	# Grounded quarry landmarks & stone debris flush on Y = 0.0.
	S1LevelKit.add_prop_sprite(world_root, "PropObelisk_L10", S1LevelKit.PROP_OBELISK, 14.0, 0.0, -2.2, 5.2)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L10_1", S1LevelKit.PROP_BOULDER, 42.0, 0.0, -2.0, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "PropBoulder_L10_2", S1LevelKit.PROP_BOULDER, 166.0, 0.0, -2.0, 2.4)


func _build_zone_lights() -> void:
	var specs: Array = [
		[Vector3(12.0, 4.4, 2.2), Color(0.95, 0.64, 0.56, 1.0), 2.6, 20.0],
		[Vector3(32.0, 4.5, 2.2), Color(0.74, 0.72, 0.70, 1.0), 2.6, 20.0],
		[Vector3(52.0, 4.6, 2.2), Color(0.52, 0.80, 0.86, 1.0), 2.6, 22.0],
		[Vector3(72.0, 4.6, 2.2), Color(0.32, 0.88, 1.0, 1.0), 2.6, 22.0],
		[Vector3(91.0, 4.9, 2.3), Color(0.66, 0.78, 0.66, 1.0), 2.8, 22.0],
		[Vector3(110.0, 5.2, 2.4), Color(0.88, 0.72, 0.48, 1.0), 2.9, 22.0],
		[Vector3(130.0, 5.4, 2.4), Color(1.0, 0.68, 0.34, 1.0), 3.0, 24.0],
		[Vector3(148.0, 5.0, 2.3), Color(0.98, 0.66, 0.38, 1.0), 2.8, 22.0],
		[Vector3(165.0, 4.7, 2.2), Color(0.96, 0.65, 0.40, 1.0), 2.7, 22.0],
		[Vector3(182.0, 4.4, 2.2), Color(0.95, 0.64, 0.42, 1.0), 2.6, 20.0],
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
	_boss = GUNSHIP_SCENE.instantiate() as BossGunshipRig
	_boss.name = "BossGunshipRig"
	_boss.position = Vector3(134.0, BossGunshipRig.HOVER_Y, -4.0)
	_boss.arena_min_x = 106.0
	_boss.arena_max_x = 152.0
	enemies_root.add_child(_boss)
	_boss.engaged.connect(_on_boss_engaged)
	_boss.stats_changed.connect(_on_boss_stats_changed)
	_boss.reinforcement_requested.connect(_on_boss_reinforcements)
	_boss.defeated.connect(_on_boss_defeated)
	# Wave 1 (Quarry Approach) + Wave 2 (Exit Guard) + Boss 2 = 7 regulars + Boss 2 Gunship Rig (+2 P2 reinforcements).
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L10_1", 20.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L10_1", 26.0, 0.0, player)
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L10_1", 32.0, 0.0, player)
	S1LevelKit.spawn_shield(enemies_root, "Shield_L10_1", 38.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L10_1", 42.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L10_1", 170.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L10_1", 178.0, 0.0, player)


func _on_boss_engaged() -> void:
	if not _arena_locked and player.global_position.x >= 101.2:
		_arena_locked = true
		_gate_back.visible = true
		_gate_back.collision_layer = 1
	DialogueManager.show_line(
		"Nour",
		"Heads up! Iron Wing gunship rig on radar! Watch the red searchlight and shoot the rotor weak point!",
		VO_DIR + "l10_nour_gunship.wav"
	)
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L10_BOSS, AudioManager.MUSIC_BOSS_SAND_WARDEN, 0.9)
	hud.show_boss_bar("IRON WING GUNSHIP RIG", 1.0, 0.0, false)


func _on_boss_stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool) -> void:
	if _boss_defeated:
		hud.hide_boss_bar()
		return
	hud.show_boss_bar("IRON WING GUNSHIP RIG", hp_ratio, posture_ratio, staggered)


func _on_boss_reinforcements() -> void:
	if _reinforcements_spawned:
		return
	_reinforcements_spawned = true
	var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	sm.name = "ReinforceSmuggler"
	sm.position = Vector3(118.0, 0.2, 0.0)
	enemies_root.add_child(sm)
	_reinforcement_nodes.append(sm)

	var rw := RIFLE_SCENE.instantiate() as IronWingRifle
	rw.name = "ReinforceRifle"
	rw.position = Vector3(148.0, 0.2, -4.0)
	enemies_root.add_child(rw)
	_reinforcement_nodes.append(rw)


func _on_boss_defeated(gold_drop: int) -> void:
	_boss_defeated = true
	hud.hide_boss_bar()
	hud.set_sniper_beacon(Vector2.ZERO, false)
	player.add_gold(gold_drop)
	_gate_back.visible = false
	_gate_back.collision_layer = 0
	_gate_front.visible = false
	_gate_front.collision_layer = 0
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L5_EXPLORE, AudioManager.MUSIC_L4_EXPLORE, 1.2)
	DialogueManager.show_line(
		"Jashu",
		"Gunship rig down! Time to push into the deep granite trench.",
		VO_DIR + "l10_jashu_down.wav"
	)
	GameManager.set_level_info(1, 10, "THE UNFINISHED GIANT", "PROCEED TO ASWAN DEEP TRENCH")


func _make_supply_crate(nm: String, pos: Vector3, ammo_amt: int, heal_amt: int) -> LootChest:
	var c := LootChest.new()
	c.name = nm
	c.position = pos
	c.gold_reward = 0
	c.ammo_reward = ammo_amt
	c.heal_reward = heal_amt
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.3, 1.2, 1.6)
	cs.shape = sh
	c.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.95, 0.72, 0.95)
	mi.mesh = bm
	mi.material_override = _mat_steel
	c.add_child(mi)
	interactables_root.add_child(c)
	return c


func _build_supply_crates() -> void:
	# Approach crate so Jashu enters the Quarry boss arena stocked.
	_make_supply_crate("ApproachSupplyCrate", Vector3(41.0, 0.36, 0.0), 20, 30)
	# Two respawning boss-arena crates prevent any out-of-ammo softlock vs the aerial Gunship.
	var crate_positions: Array[Vector3] = [Vector3(110.0, 0.36, 0.0), Vector3(148.0, 0.36, 0.0)]
	_arena_ammo_crates.clear()
	_arena_crate_timers.clear()
	for i: int in crate_positions.size():
		var c: LootChest = _make_supply_crate("ArenaAmmoCrate_%d" % (i + 1), crate_positions[i], 24, 25)
		var idx: int = i
		c.loot_collected.connect(func(_g: int, _a: int, _h: int, _n: String) -> void:
			if idx < _arena_crate_timers.size():
				_arena_crate_timers[idx] = 10.0
		)
		_arena_ammo_crates.append(c)
		_arena_crate_timers.append(0.0)


func _update_arena_ammo_respawn(delta: float) -> void:
	if _boss_defeated or _boss == null or _boss.is_dead:
		return
	for i: int in _arena_crate_timers.size():
		if _arena_crate_timers[i] > 0.0:
			_arena_crate_timers[i] = maxf(0.0, _arena_crate_timers[i] - delta)
			if _arena_crate_timers[i] <= 0.0 and i < _arena_ammo_crates.size():
				var c: LootChest = _arena_ammo_crates[i]
				if is_instance_valid(c):
					c.reset_chest()


func _build_exit() -> void:
	var exit_area := Area3D.new()
	exit_area.name = "DeepTrenchExit"
	exit_area.position = Vector3(190.0, 1.4, 0.0)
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
	bm.albedo_color = Color(0.98, 0.62, 0.34, 0.55)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bm
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exit_area.add_child(beacon)
	exit_area.body_entered.connect(func(body: Node3D) -> void:
		if body == player and _boss_defeated:
			complete_level_10()
	)
	interactables_root.add_child(exit_area)


func _update_triggers_and_beacon() -> void:
	var px: float = player.global_position.x
	if _boss != null and not _boss.is_dead and px >= 102.0:
		if not _boss.is_engaged:
			_boss.engage()
		elif not _arena_locked:
			_arena_locked = true
			_gate_back.visible = true
			_gate_back.collision_layer = 1
	if _boss != null and is_instance_valid(_boss) and not _boss.is_dead and _boss.is_engaged and player.camera != null:
		var tp: Vector3 = _boss.global_position + Vector3(0.0, 1.2, 0.0)
		var vis: bool = not player.camera.is_position_behind(tp)
		hud.set_sniper_beacon(player.camera.unproject_position(tp) if vis else Vector2.ZERO, vis)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func _play_opening_dialogue() -> void:
	dialogue.show_sequence([
		{
			"speaker": "Jashu",
			"line": "The Unfinished Obelisk is cracked right down the granite seam. Quartz sparks should light our way across.",
			"vo": VO_DIR + "l10_jashu_brief.wav",
		},
	])


func complete_level_10() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"I am tracking Kareem inside the lower canyon ahead. Stay low and reload before moving in.",
		VO_DIR + "l10_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		10,
		"The Unfinished Giant",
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
