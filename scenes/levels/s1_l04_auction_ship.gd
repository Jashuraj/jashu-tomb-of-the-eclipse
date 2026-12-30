class_name LevelAuctionShip
extends Node3D
## Season 1 Level 4: The Auction Ship (Nile Cargo Freighter Hold, X = 0..192 m — Milestone 2 Finale).
## Features stealth catwalk, combined Shield/Rifle combat, Kareem PA cameo, Heart Scarab Shard #1,
## and the broken clay curse fragment stamped "Nesu-Nakht".

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"

const NOUR_SHEET_PATH: String = "res://assets/sprites/npcs/nour_sheet.png"
const NOUR_META_PATH: String = "res://assets/sprites/npcs/nour_sheet_meta.json"
const TEX_DECK_PATH: String = "res://assets/textures/auction_ship/tex_ship_steel_deck.png"
const TEX_HULL_PATH: String = "res://assets/textures/auction_ship/tex_ship_hull_panel.png"
const TEX_CARPET_PATH: String = "res://assets/textures/auction_ship/tex_auction_carpet.png"
const FALLBACK_CONCRETE_PATH: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const FALLBACK_CONTAINER_PATH: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const VO_DIR: String = "res://assets/audio/vo/"

const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)
const NPC_IDLE_FPS: float = 4.5
const NPC_TALK_FPS: float = 5.5
const NPC_FLIP_DEADZONE: float = 0.6

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_check_timer: float = 0.0
var _combat_music_active: bool = false
var _combat_cooldown: float = 0.0
var _kareem_pa_played: bool = false
var _shard_collected: bool = false
var _clay_clue_inspected: bool = false

var _zone_lights: Array[OmniLight3D] = []
var _nour_sprite: AnimatedSprite3D = null
var _rifle_l4_1: IronWingRifle = null
var _shard_node: Area3D = null
var _clay_node: Area3D = null

var _mat_deck: StandardMaterial3D = null
var _mat_hull: StandardMaterial3D = null
var _mat_carpet: StandardMaterial3D = null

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
	var current_path: String = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_4_SCENE_PATH
	GameManager.checkpoint_scene_path = current_path

	GameManager.set_level_info(1, 4, "THE AUCTION SHIP", "STEAL HEART SCARAB SHARD #1 FROM THE HOLD")
	hud.bind_player(player)
	player.global_position = SPAWN_POS
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	_init_materials()
	_build_backdrop()
	_build_geometry()
	_build_nour()
	_build_zone_lights()
	_build_interactables()
	_spawn_enemies()
	_play_opening_dialogue()
	AudioManager.stop_all_ambience()
	AudioManager.play_music(AudioManager.MUSIC_L4_EXPLORE, 1.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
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
	_light_check_timer += delta
	if _light_check_timer >= 0.10:
		_light_check_timer = 0.0
		_update_active_lights()
		_update_combat_music(0.10)

	_update_nour_facing()
	_update_zone_triggers_and_beacon()

	if player.global_position.y < -10.0 and not _death_shown:
		player.apply_damage(999, "Tip: Wall-run across the open cargo hatch and flank Shield guards.")


func _update_active_lights() -> void:
	S1LevelKit.cull_lights(_zone_lights, player.global_position.x, 4, get_tree())


func _update_combat_music(step_sec: float) -> void:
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
			AudioManager.play_music(AudioManager.MUSIC_L4_COMBAT, 1.0)
	elif _combat_music_active:
		_combat_cooldown -= step_sec
		if _combat_cooldown <= 0.0:
			_combat_music_active = false
			AudioManager.play_music(AudioManager.MUSIC_L4_EXPLORE, 1.4)


func _make_material(tex_path: String, fallback_path: String, fallback_col: Color, tile_m: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = rough
	mat.metallic = 0.14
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


func _init_materials() -> void:
	_mat_deck = _make_material(TEX_DECK_PATH, FALLBACK_CONCRETE_PATH, Color(0.24, 0.27, 0.30, 1.0), 3.4, 0.42)
	_mat_hull = _make_material(TEX_HULL_PATH, FALLBACK_CONTAINER_PATH, Color(0.22, 0.25, 0.29, 1.0), 3.6, 0.52)
	_mat_carpet = _make_material(TEX_CARPET_PATH, FALLBACK_CONTAINER_PATH, Color(0.48, 0.14, 0.14, 1.0), 2.8, 0.78)


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"ship", player, "res://assets/textures/backgrounds/bg_l4_auction_ship.png")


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


func _build_geometry() -> void:
	# Zone 1: Boarding Deck (X = -4..46)
	_add_box(world_root, "BoardingDeck", Vector3(21.0, -0.5, 0.0), Vector3(50.0, 1.0, 3.6), 1, _mat_deck)
	_add_box(world_root, "HullBackZ1", Vector3(21.0, 3.2, -5.8), Vector3(50.0, 7.6, 0.6), 0, _mat_hull)

	# Zone 2: Open Cargo Bay Hatch (46..56) with WallRunShip1 + Cargo Hold (56..108)
	var wr_wall := _add_box(world_root, "WallRunShip1_Wall", Vector3(51.0, 2.3, -0.95), Vector3(11.0, 3.4, 0.4), 32, _mat_hull)
	var chalk_mat := StandardMaterial3D.new()
	chalk_mat.albedo_color = Color(0.84, 0.81, 0.74, 0.44)
	chalk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_mat.roughness = 0.95
	for i: int in 6:
		var t: float = float(i) / 5.0 - 0.5
		var s := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9 if i % 2 == 0 else 0.52, 0.055, 0.025)
		s.mesh = bm
		s.material_override = chalk_mat
		s.position = Vector3(t * 9.0, -0.25 + float((i * 3) % 5) * 0.24 - 0.25, 0.22)
		s.rotation_degrees = Vector3(0.0, 0.0, -4.0 if i % 2 == 0 else 3.5)
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wr_wall.add_child(s)
	var wr_z := WallRunZone.new()
	wr_z.name = "WallRunShip1"
	wr_z.position = Vector3(51.0, 2.3, -0.45)
	var wr_cs := CollisionShape3D.new()
	var wr_sh := BoxShape3D.new()
	wr_sh.size = Vector3(11.4, 2.8, 2.2)
	wr_cs.shape = wr_sh
	wr_z.add_child(wr_cs)
	interactables_root.add_child(wr_z)

	_add_box(world_root, "CargoHoldDeck", Vector3(82.0, -0.5, 0.0), Vector3(52.0, 1.0, 3.6), 1, _mat_deck)
	_add_box(world_root, "StealthCatwalkL2", Vector3(58.0, 1.8, -4.0), Vector3(80.0, 0.7, 2.6), 1, _mat_hull)
	_add_box(world_root, "HullBackZ2", Vector3(82.0, 3.2, -5.8), Vector3(52.0, 7.6, 0.6), 0, _mat_hull)

	# Zone 3: Luxury Auction Vault (108..164) with crimson-gold scarab carpet
	_add_box(world_root, "AuctionCarpetFloor", Vector3(136.0, -0.5, 0.0), Vector3(56.0, 1.0, 3.8), 1, _mat_carpet)
	_add_box(world_root, "HullBackZ3", Vector3(136.0, 3.2, -4.4), Vector3(56.0, 7.6, 0.6), 0, _mat_hull)

	# Zone 4: Stern Zodiac Exit Deck (164..192)
	_add_box(world_root, "SternDeck", Vector3(178.0, -0.5, 0.0), Vector3(28.0, 1.0, 3.6), 1, _mat_deck)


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
	s.position = Vector3(6.8, 1.024, -0.7)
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
		Vector3(10.0, 4.4, 2.2),
		Vector3(33.0, 4.4, 2.2),
		Vector3(56.0, 4.4, 2.2),
		Vector3(74.0, 4.4, 2.2),
		Vector3(92.0, 4.4, 2.2),
		Vector3(110.0, 4.4, 2.2),
		Vector3(128.0, 4.4, 2.2),
		Vector3(142.0, 4.4, 2.2),
		Vector3(154.0, 4.4, 2.2),
		Vector3(166.0, 4.4, 2.2),
		Vector3(178.0, 4.4, 2.2),
	]
	for i: int in positions.size():
		var l := OmniLight3D.new()
		l.name = "ShipLamp_%d" % i
		l.position = positions[i]
		l.light_color = Color(1.0, 0.72, 0.36, 1.0)
		l.light_energy = 2.1
		l.omni_range = 20.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
	_update_active_lights()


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


func _build_interactables() -> void:
	# Stealth catwalk portals (X = 22 and X = 96)
	for px: float in [22.0, 96.0]:
		interactables_root.add_child(_make_lane_portal("PortalFront_%d" % int(px), Vector3(px, 1.5, 0.0)))
		interactables_root.add_child(_make_lane_portal("PortalBack_%d" % int(px), Vector3(px, 1.5, -4.0)))

	# Hold Supply Crate
	var chest := LootChest.new()
	chest.name = "HoldSupplyChest"
	chest.position = Vector3(102.0, 0.35, 0.0)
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
	cmi.material_override = _mat_hull
	chest.add_child(cmi)
	interactables_root.add_child(chest)

	# Zone 3 Vault Gate + Breakable padlock
	var v_gate: StaticBody3D = _add_box(world_root, "AuctionVaultGate", Vector3(141.0, 2.0, 0.0), Vector3(0.7, 4.0, 3.2), 1, _mat_hull)
	var lock := BreakableLock.new()
	lock.name = "PadlockVault"
	lock.position = Vector3(140.0, 1.1, 0.0)
	lock.gate_to_open = v_gate
	var lcs := CollisionShape3D.new()
	var lsh := BoxShape3D.new()
	lsh.size = Vector3(0.8, 1.2, 1.0)
	lcs.shape = lsh
	lock.add_child(lcs)
	var lmi := MeshInstance3D.new()
	var lbm := BoxMesh.new()
	lbm.size = Vector3(0.5, 0.6, 0.5)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.95, 0.72, 0.22, 1.0)
	lmi.mesh = lbm
	lmi.material_override = lmat
	lock.add_child(lmi)
	interactables_root.add_child(lock)

	# Heart Scarab Shard #1 Pickup
	_shard_node = Area3D.new()
	_shard_node.name = "ScarabShard1"
	_shard_node.position = Vector3(149.0, 1.0, 0.0)
	_shard_node.collision_layer = 16
	_shard_node.collision_mask = 2
	var scs := CollisionShape3D.new()
	var ssh := BoxShape3D.new()
	ssh.size = Vector3(1.6, 2.0, 2.2)
	scs.shape = ssh
	_shard_node.add_child(scs)
	if ResourceLoader.exists("res://assets/sprites/props/prop_shard_1.png"):
		var ssp := Sprite3D.new()
		var stex: Texture2D = load("res://assets/sprites/props/prop_shard_1.png") as Texture2D
		ssp.texture = stex
		ssp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		ssp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		ssp.pixel_size = 0.92 / maxf(float(stex.get_height()), 1.0)
		_shard_node.add_child(ssp)
	_shard_node.body_entered.connect(func(b: Node3D) -> void:
		if b is JashuPlayer:
			collect_shard_1()
	)
	interactables_root.add_child(_shard_node)

	# Broken Clay Curse Fragment bearing "Nesu-Nakht"
	_clay_node = Area3D.new()
	_clay_node.name = "ClayCurseClue"
	_clay_node.position = Vector3(155.0, 0.9, 0.0)
	_clay_node.collision_layer = 16
	_clay_node.collision_mask = 2
	var kcs := CollisionShape3D.new()
	var ksh := BoxShape3D.new()
	ksh.size = Vector3(1.5, 2.0, 2.2)
	kcs.shape = ksh
	_clay_node.add_child(kcs)
	if ResourceLoader.exists("res://assets/sprites/props/prop_stela.png"):
		var ksp := Sprite3D.new()
		var ktex: Texture2D = load("res://assets/sprites/props/prop_stela.png") as Texture2D
		ksp.texture = ktex
		ksp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		ksp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		ksp.shaded = true
		ksp.pixel_size = 1.05 / maxf(float(ktex.get_height()), 1.0)
		ksp.position = Vector3(0.0, -0.38, 0.0)
		_clay_node.add_child(ksp)
	_clay_node.body_entered.connect(func(b: Node3D) -> void:
		if b is JashuPlayer:
			inspect_clay_clue()
	)
	interactables_root.add_child(_clay_node)

	# Zone 4 Stern Zodiac Exit
	var exit_zone := LevelExitVan.new()
	exit_zone.name = "ZodiacExit"
	exit_zone.position = Vector3(178.0, 1.2, 0.0)
	var ecs := CollisionShape3D.new()
	var esh := BoxShape3D.new()
	esh.size = Vector3(3.0, 2.8, 2.8)
	ecs.shape = esh
	exit_zone.add_child(ecs)
	var emi := MeshInstance3D.new()
	var ebm := BoxMesh.new()
	ebm.size = Vector3(3.2, 1.6, 1.8)
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(0.23, 0.91, 1.0, 0.78)
	emat.emission_enabled = true
	emat.emission = Color(0.23, 0.91, 1.0, 1.0)
	emat.emission_energy_multiplier = 0.65
	emi.mesh = ebm
	emi.material_override = emat
	exit_zone.add_child(emi)
	exit_zone.exit_reached.connect(func(_p: JashuPlayer) -> void: complete_level_4())
	interactables_root.add_child(exit_zone)


func _spawn_enemies() -> void:
	var sh1 := SHIELD_SCENE.instantiate() as IronWingShield
	sh1.name = "Shield_L4_1"
	sh1.position = Vector3(72.0, 0.3, 0.0)
	sh1.force_red_first = true
	sh1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(sh1)
	sh1.set_player_ref(player)

	var sm := SMUGGLER_SCENE.instantiate() as SmugglerMelee
	sm.name = "Smuggler_L4_1"
	sm.position = Vector3(86.0, 0.3, 0.0)
	sm.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(sm)
	sm.set_player_ref(player)

	_rifle_l4_1 = RIFLE_SCENE.instantiate() as IronWingRifle
	_rifle_l4_1.name = "Rifle_L4_1"
	_rifle_l4_1.position = Vector3(94.0, 2.086, -4.0)
	_rifle_l4_1.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(_rifle_l4_1)
	_rifle_l4_1.set_player_ref(player)

	var cap := SHIELD_SCENE.instantiate() as IronWingShield
	cap.name = "VaultCaptain"
	cap.position = Vector3(126.0, 0.3, 0.0)
	cap.max_hp = 90
	cap.hp = 90
	cap.force_red_first = true
	cap.gold_drop = 120
	cap.defeated.connect(_on_enemy_defeated)
	enemies_root.add_child(cap)
	cap.set_player_ref(player)

	# Saboteur Grenadier debut + Breacher Shotgunner + Flanker deck support (8 enemies).
	S1LevelKit.spawn_breacher(enemies_root, "Breacher_L4_1", 64.0, 0.0, player)
	S1LevelKit.spawn_flanker(enemies_root, "Flanker_L4_1", 108.0, 0.0, player)
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L4_1", 116.0, 0.0, player)
	S1LevelKit.spawn_smuggler(enemies_root, "Smuggler_L4_2", 136.0, 0.0, player, true)


func _on_enemy_defeated(gold_drop: int, ammo_drop: int) -> void:
	player.add_gold(gold_drop)
	player.add_ammo(ammo_drop)
	AudioManager.play_sfx(&"gold_pickup", 0.06, -4.0)


func _update_zone_triggers_and_beacon() -> void:
	var px: float = player.global_position.x
	if not _kareem_pa_played and px >= 110.0:
		_kareem_pa_played = true
		DialogueManager.show_line(
			"Kareem",
			"Welcome aboard, little thief. That iron shard is sold to the highest bidder at midnight. Lock down the vault!",
			VO_DIR + "l4_kareem_pa.wav"
		)

	var r_alive: bool = (_rifle_l4_1 != null and is_instance_valid(_rifle_l4_1) and not _rifle_l4_1.is_dead)
	if not r_alive:
		hud.set_sniper_beacon(Vector2.ZERO, false)
	elif px >= 76.0 and player.camera != null:
		var tp: Vector3 = _rifle_l4_1.global_position + Vector3(0.0, 1.25, 0.0)
		hud.set_sniper_beacon(
			player.camera.unproject_position(tp) if not player.camera.is_position_behind(tp) else Vector2.ZERO,
			not player.camera.is_position_behind(tp)
		)
	else:
		hud.set_sniper_beacon(Vector2.ZERO, false)


func collect_shard_1() -> void:
	if _shard_collected:
		return
	_shard_collected = true
	if _shard_node != null:
		_shard_node.visible = false
		_shard_node.collision_layer = 0
		_shard_node.collision_mask = 0
	player.add_shard()
	player.add_gold(250)
	AudioManager.play_sfx(&"stone_recall_chime", 0.03, -2.0)
	DialogueManager.show_line(
		"Jashu",
		"Got Shard number one. Wait... this clay fragment beside it is stamped with Nesu-Nakht.",
		VO_DIR + "l4_jashu_shard.wav"
	)
	GameManager.set_level_info(1, 4, "THE AUCTION SHIP", "ESCAPE TO THE STERN ZODIAC")


func inspect_clay_clue() -> void:
	if _clay_clue_inspected:
		return
	_clay_clue_inspected = true
	if _clay_node != null:
		_clay_node.visible = false
		_clay_node.collision_layer = 0
		_clay_node.collision_mask = 0
	DialogueManager.show_line(
		"CLAY CURSE PIECE",
		"Broken royal clay seal stamped Nesu-Nakht beside forty-seven hash marks."
	)


func _play_opening_dialogue() -> void:
	var lines: Array[Dictionary] = [
		{
			"speaker": "Jashu",
			"line": "Quiet deck. Heart Scarab Shard number one has to be inside that lower hold.",
			"vo": VO_DIR + "l4_jashu_brief.wav",
		},
		{
			"speaker": "Nour",
			"line": "You can slip up to the upper catwalk or push straight through the steel cargo bay. Watch for shield guards.",
			"vo": VO_DIR + "l4_nour_brief.wav",
		},
	]
	dialogue.show_sequence(lines)


func complete_level_4() -> void:
	if _level_done:
		return
	_level_done = true
	DialogueManager.show_line(
		"Nour",
		"Zodiac engine is hot at the stern! Next stop: Dahshur and the Bent Pyramid.",
		VO_DIR + "l4_nour_exit.wav"
	)
	GameManager.prepare_level_complete(
		1,
		4,
		"The Auction Ship",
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
