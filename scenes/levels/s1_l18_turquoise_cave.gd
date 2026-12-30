class_name LevelTurquoiseCave
extends Node3D
## Season 1 Level 18: Cave of the Turquoise Lady (Hathor Shrine & Sealed Crypt, X = 0..196 m).
## Orange quartz spark mood, Tomb Crawlers, Scarab Mimic chest trap, Electrum Strip reward,
## and Kareem back-to-back ally stand against waking mummies.

const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const LEVEL_COMPLETE_PATH: String = "res://ui/level_complete.tscn"
const BG_PATH: String = "res://assets/textures/backgrounds/bg_l18_turquoise_cave.png"
const BG_FALLBACK: String = "res://assets/textures/backgrounds/bg_l6_two_doors.png"
const SHEET_ALLY: String = "res://assets/sprites/enemies/boss_kareem_sheet.png"
const META_ALLY: String = "res://assets/sprites/enemies/boss_kareem_sheet_meta.json"
const VO_DIR: String = "res://assets/audio/vo/"
const SPAWN_POS: Vector3 = Vector3(2.0, 0.5, 0.0)

var _elapsed_sec: float = 0.0
var _level_done: bool = false
var _death_shown: bool = false
var _light_timer: float = 0.0
var _mimic_triggered: bool = false
var _electrum_claimed: bool = false
var _kareem_ally_fired: bool = false
var _exit_hint_fired: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _mimic_chest: LootChest = null
var _electrum_chest: LootChest = null
var _kareem_sprite: Sprite3D = null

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
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else GameManager.LEVEL_18_SCENE_PATH
	GameManager.set_level_info(1, 18, "CAVE OF THE TURQUOISE LADY", "SURVIVE CRYPT & FORGE ELECTRUM STRIP")
	hud.bind_player(player)
	hud.hide_boss_bar()
	player.global_position = SPAWN_POS
	var prior_shards: int = maxi(3, int(SaveManager.current_data.get("scarab_shards", 3)))
	player.shards = clampi(prior_shards, 0, JashuPlayer.TOTAL_SHARDS)
	player.shards_changed.emit(player.shards, JashuPlayer.TOTAL_SHARDS)
	player.died.connect(_on_player_died)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)

	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	bg.setup(&"tomb", player, BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK)

	_build_geometry()
	_build_lights()
	_spawn_enemies()
	AudioManager.stop_all_ambience()
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L17_TOMBS, AudioManager.MUSIC_L6_EXPLORE, 1.0)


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
	if not _kareem_ally_fired and player.global_position.x >= 88.0:
		trigger_kareem_ally()
	if not _exit_hint_fired and player.global_position.x >= 162.0:
		_exit_hint_fired = true
		dialogue.show_sequence([{
			"speaker": "Nour",
			"line": "Inner shrine vault ahead. Fumes are rising fast, keep climbing!",
			"vo": VO_DIR + "l18_nour_exit.wav",
		}])
	if player.global_position.y < -12.0 and not _death_shown:
		player.apply_damage(999, "Tip: Watch glowing gold chests for Scarab Mimic traps.")


func _build_geometry() -> void:
	var shrine := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.88, 0.78, 0.68, 1.0), 3.4, 0.85)
	var rock := S1LevelKit.make_mat(S1LevelKit.TEX_TURQUOISE_MINE, Color(0.95, 0.86, 0.76, 1.0), 3.6, 0.84)

	# Zone 1: Hathor Cave Shrine + Mimic Trap + Electrum Strip chest
	S1LevelKit.add_solid_box(world_root, "CaveFloorA", Vector3(28.0, -0.5, 0.0), Vector3(68.0, 1.0, 4.8), shrine)
	S1LevelKit.add_solid_box(world_root, "BoundaryLeft", Vector3(-6.0, 3.0, 0.0), Vector3(1.4, 8.0, 4.8), rock)
	S1LevelKit.add_brazier(world_root, "QuartzBrazier_1", 16.0, 0.0)
	S1LevelKit.add_brazier(world_root, "QuartzBrazier_2", 42.0, 0.0)
	_mimic_chest = S1LevelKit.add_loot_chest(interactables_root, "ScarabMimicChest", 40.0, 0.0, 0, 0, 0)
	_mimic_chest.loot_collected.connect(func(_g: int, _a: int, _h: int, _n: String) -> void:
		trigger_mimic_trap()
	)
	_electrum_chest = S1LevelKit.add_loot_chest(interactables_root, "ElectrumStripChest", 54.0, 0.0, 140, 10, 35)
	_electrum_chest.loot_collected.connect(func(_g: int, _a: int, _h: int, _n: String) -> void:
		claim_electrum_strip()
	)

	# Zone 2: Wall-run chasm (overlaps both ledges + safe mid rest stone)
	S1LevelKit.add_wall_run_slab(world_root, interactables_root, "WallRunL18", 70.0, 18.0, rock, 0.0, 2.3)
	S1LevelKit.add_solid_box(world_root, "CaveSafeStep", Vector3(70.0, -0.5, 0.0), Vector3(4.5, 1.0, 4.2), shrine)

	# Zone 3: Sealed Crypt with Kareem back-to-back ally stand
	S1LevelKit.add_solid_box(world_root, "SealedCryptFloor", Vector3(116.0, -0.5, 0.0), Vector3(76.0, 1.0, 4.8), shrine)
	S1LevelKit.add_catwalk(world_root, "CryptCatwalkL18", 128.0, 2.4, 10.0, rock, -1.6)
	S1LevelKit.add_brazier(world_root, "QuartzBrazier_3", 96.0, 0.0)
	S1LevelKit.add_brazier(world_root, "QuartzBrazier_4", 142.0, 0.0)
	_kareem_sprite = Sprite3D.new()
	_kareem_sprite.name = "KareemAllySprite"
	_kareem_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_kareem_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_kareem_sprite.pixel_size = 0.008
	_kareem_sprite.shaded = true
	_kareem_sprite.position = Vector3(102.0, 1.24, -0.8)
	_kareem_sprite.modulate = Color.WHITE
	if ResourceLoader.exists(SHEET_ALLY):
		var at := AtlasTexture.new()
		at.atlas = load(SHEET_ALLY) as Texture2D
		at.region = Rect2(0, 0, 320, 320)
		_kareem_sprite.texture = at
	world_root.add_child(_kareem_sprite)
	S1LevelKit.add_prop_sprite(world_root, "Sarcophagus_L18_1", S1LevelKit.PROP_SARCOPHAGUS, 34.0, 0.0, -1.6, 2.2)
	S1LevelKit.add_prop_sprite(world_root, "MineCart_L18_1", S1LevelKit.PROP_MINE_CART, 138.0, 0.0, -1.6, 2.0)

	# Zone 4: Exit to Broken Seal shaft
	S1LevelKit.add_solid_box(world_root, "CryptExitFloor", Vector3(174.0, -0.5, 0.0), Vector3(44.0, 1.0, 4.8), shrine)
	S1LevelKit.add_exit_area(interactables_root, "InnerVaultExit", 184.0, 0.0, Color(1.0, 0.56, 0.16, 0.56), func(b: Node3D) -> void:
		if b == player:
			complete_level_18()
	)


func _build_lights() -> void:
	for sp: Array in [
		[Vector3(18.0, 4.0, 2.2), Color(1.0, 0.56, 0.18, 1.0), 2.5, 20.0],
		[Vector3(35.0, 4.1, 2.2), Color(0.99, 0.64, 0.23, 1.0), 2.5, 20.0],
		[Vector3(52.0, 4.2, 2.2), Color(0.98, 0.72, 0.28, 1.0), 2.4, 20.0],
		[Vector3(71.0, 4.3, 2.2), Color(0.99, 0.66, 0.24, 1.0), 2.6, 20.0],
		[Vector3(90.0, 4.5, 2.2), Color(1.0, 0.60, 0.20, 1.0), 2.7, 22.0],
		[Vector3(108.0, 4.6, 2.2), Color(1.0, 0.54, 0.18, 1.0), 2.8, 22.0],
		[Vector3(132.0, 4.4, 2.1), Color(0.76, 0.64, 0.38, 1.0), 2.6, 20.0],
		[Vector3(156.0, 4.2, 2.1), Color(0.54, 0.74, 0.58, 1.0), 2.5, 20.0],
		[Vector3(180.0, 4.0, 2.0), Color(0.30, 0.84, 0.78, 1.0), 2.3, 20.0],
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
	# Wave 1 (Shrine Entry) -> Wave 2 (Crypt Stand) -> Wave 3 (Exit Tunnel) = 8 enemies (+1 Mimic Crawler).
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L18_1", 28.0, 0.0, player)
	S1LevelKit.spawn_mummy(enemies_root, "Crawler_L18_3", 48.0, 0.0, player, &"tomb_crawler")
	S1LevelKit.spawn_mummy(enemies_root, "Husk_L18_2", 104.0, 0.0, player, &"linen_husk")
	S1LevelKit.spawn_mummy(enemies_root, "Husk_L18_1", 116.0, 0.0, player, &"linen_husk")
	S1LevelKit.spawn_mummy(enemies_root, "Crawler_L18_2", 124.0, 0.0, player, &"tomb_crawler")
	S1LevelKit.spawn_saboteur(enemies_root, "Saboteur_L18_1", 136.0, 0.0, player)
	S1LevelKit.spawn_scarab(enemies_root, "Scarab_L18_2", 146.0, 0.0, player)
	S1LevelKit.spawn_brute(enemies_root, "Brute_L18_1", 156.0, 0.0, player)


func trigger_mimic_trap() -> void:
	if _mimic_triggered:
		return
	_mimic_triggered = true
	player.apply_damage(12, "Tip: Scarab Mimics lunge when opened — dodge back immediately!")
	S1LevelKit.spawn_mummy(enemies_root, "MimicCrawler_L18", 43.0, 0.0, player, &"tomb_crawler")
	AudioManager.play_sfx(&"menu_mummy_rise", 0.08, -3.0)
	player.set_external_prompt("SCARAB MIMIC TRAP!")


func claim_electrum_strip() -> void:
	if _electrum_claimed:
		return
	_electrum_claimed = true
	dialogue.show_sequence([{
		"speaker": "Jashu",
		"line": "Electrum strip welded clean. Even mimic chests are biting back down here.",
		"vo": VO_DIR + "l18_jashu_electrum.wav",
	}])


func trigger_kareem_ally() -> void:
	if _kareem_ally_fired:
		return
	_kareem_ally_fired = true
	AudioManager.play_music_with_fallback(AudioManager.MUSIC_L4_COMBAT, AudioManager.MUSIC_L1_COMBAT, 0.8)
	dialogue.show_sequence([{
		"speaker": "Kareem",
		"line": "Stop swinging at me! Back to back until these waking dead drop!",
		"vo": VO_DIR + "l18_kareem_ally.wav",
	}])


func complete_level_18() -> void:
	if _level_done:
		return
	_level_done = true
	GameManager.prepare_level_complete(1, 18, "Cave of the Turquoise Lady", _elapsed_sec, player.gold, player.shards, GameManager.current_mind_lies_broken, 0, GameManager.current_mind_lie_ids)
	GameManager.load_scene(LEVEL_COMPLETE_PATH)


func _on_player_died(tip: String) -> void:
	if _death_shown or _level_done:
		return
	_death_shown = true
	GameManager.last_death_tip = tip
	add_child(DEATH_SCENE.instantiate() as DeathScreen)
