class_name S1RebootL01PierNine
extends Node3D
## Season 1 Reboot — Level 01 Full Action-Adventure Vertical Slice: Rain on Pier Nine.
## Zones 1-7 (X = 0..282 m):
##   1) Opening Contract  2) Timed Dock Traversal (2:30)  3) First Combat (4 Guards)
##   4) Barge Alarm Chase & Hazards  5) Cargo Hold & Sealed Crate 09 (3 knocks)
##   6) Final Combat (Barge Security Chief + Flanker)  7) Timed Extraction (2:15) -> Ending.

const SMUGGLER_SCENE: PackedScene = preload("res://scenes/enemies/smuggler_melee.tscn")
const FLANKER_SCENE: PackedScene = preload("res://scenes/enemies/knife_flanker.tscn")
const RIFLE_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_rifle.tscn")
const SHIELD_SCENE: PackedScene = preload("res://scenes/enemies/ironwing_shield.tscn")
const DEATH_SCENE: PackedScene = preload("res://ui/death_screen.tscn")
const COMIC_PLAYER_SCENE: PackedScene = preload("res://ui/comic_player/comic_sequence_player.tscn")
const UPGRADE_BENCH_SCENE: PackedScene = preload("res://ui/upgrade_bench/upgrade_bench.tscn")
const L01_OPENING_JSON: String = "res://data/season_1_reboot/comics/s1_l01_opening.json"

const TEX_CONCRETE: String = "res://assets/textures/pier_nine/tex_dock_concrete.png"
const TEX_CONCRETE_LIGHT: String = "res://assets/textures/viaduct/tex_metro_concrete.png"
const TEX_STEEL_DECK: String = "res://assets/textures/auction_ship/tex_ship_steel_deck.png"
const TEX_BARGE_WOOD: String = "res://assets/textures/pier_nine/tex_barge_wood.png"
const TEX_BRICK: String = "res://assets/textures/pier_nine/tex_warehouse_brick.png"
const TEX_CONTAINER: String = "res://assets/textures/pier_nine/tex_container_rust.png"
const PROP_CRATE_WOOD: String = "res://assets/sprites/props/prop_ancient_crate.png"
const PROP_CRATE_09: String = "res://assets/sprites/props/prop_crate_09.png"
const PROP_VAN: String = "res://assets/sprites/props/prop_escape_van.png"
const PROP_BOLLARD: String = "res://assets/sprites/props/prop_mooring_bollard.png"
const PROP_BARRELS: String = "res://assets/sprites/props/prop_shipping_barrels.png"
const PROP_GATE: String = "res://assets/sprites/props/prop_iron_gate_side.png"
const PROP_BLAST_SHUTTER: String = "res://assets/sprites/props/prop_blast_shutter_side.png"
const PROP_CRANE_LOAD: String = "res://assets/sprites/props/prop_crane_container_load.png"
const PROP_STEAM_PIPE: String = "res://assets/sprites/props/prop_steam_vent_pipe.png"
const PROP_LAMP: String = "res://assets/sprites/props/prop_dock_lamp_wall.png"
const PROP_LANTERN: String = "res://assets/sprites/props/prop_hanging_lantern.png"
const PROP_SUPPORT: String = "res://assets/sprites/props/prop_wood_support.png"
const PROP_PADLOCK: String = "res://assets/sprites/props/prop_padlock.png"
const VFX_STEAM: String = "res://assets/sprites/vfx/vfx_dust_cloud.png"
const WORKER_SHEET: String = "res://assets/sprites/npcs/hold_worker_sheet.png"
const WORKER_META: String = "res://assets/sprites/npcs/hold_worker_sheet_meta.json"
const VO_DIR: String = "res://assets/audio/voice/s1/l01/"
const NEXT_LEVEL_SCENE: String = "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn"
const FINAL_QUESTION: String = "Why is something knocking inside the box?"

const DOCK_TIMER_SEC: float = 150.0 # 2:30
const EXTRACT_TIMER_SEC: float = 135.0 # 2:15
const DEFAULT_SPAWN: Vector3 = Vector3(3.0, 0.5, 0.0)
const COMBAT1_IDS: Array[String] = [
	"L01_Guard_Barge1",
	"L01_Flanker_Barge1",
	"L01_Guard_Barge2",
	"L01_Sniper_Barge1",
]
const FINAL_IDS: Array[String] = [
	"L01_BargeSecurityChief",
	"L01_ChiefEscortFlanker",
]

@onready var world_root: Node3D = $Geometry
@onready var interactables_root: Node3D = $Interactables
@onready var enemies_root: Node3D = $Enemies
@onready var npcs_root: Node3D = $NPCs
@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var dialogue: DialogueOverlay = $DialogueOverlay
@onready var timer_pill: PanelContainer = $PilotUI/TimerPill
@onready var timer_label: Label = $PilotUI/TimerPill/TimerLabel
@onready var interact_btn: Button = $PilotUI/InteractBtn
@onready var fade_rect: ColorRect = $PilotUI/FadeRect

var _elapsed_sec: float = 0.0
var _mat_concrete: StandardMaterial3D = null
var _mat_wood: StandardMaterial3D = null
var _mat_brick: StandardMaterial3D = null
var _mat_rust: StandardMaterial3D = null
var _mat_dark_steel: StandardMaterial3D = null
var _mat_steel_beam: StandardMaterial3D = null
var _mat_hazard: StandardMaterial3D = null
var _rain_particles: CPUParticles3D = null
var _fg_parallax: Node3D = null
var _backdrop_layer: BackdropLayer = null
var _in_hold_bg: bool = false
var _zone_lights: Array[OmniLight3D] = []
var _alarm_light: OmniLight3D = null
var _hold_lamp: OmniLight3D = null
var _light_timer: float = 0.0
var _hazard_time: float = 0.0
var _hazard_cd: float = 0.0

var _crane_loads: Array[Dictionary] = []
var _steam_vents: Array[Dictionary] = []
var _deck_combat_gate: StaticBody3D = null
var _hold_blast_shutter: StaticBody3D = null
var _hold_exit_gate: StaticBody3D = null
var _extract_gate: StaticBody3D = null
var _hold_worker_sprite: AnimatedSprite3D = null
var _crate_09_root: Node3D = null
var _crate_09_world_parent: Node3D = null
var _crate_beacon: Label3D = null
var _knock_tween: Tween = null
var crate_09_picked_up: bool = false
var crate_09_loaded_in_van: bool = false
var _crate_tutorial_shown: bool = false
var _crate_combat_warned: bool = false
var _crate_drop_warning_timer: float = 0.0
var _crate_drop_warning_text: String = ""
var _chief_enemy: IronWingShield = null
var _combat1_enemies: Array[Node] = []
var _final_enemies: Array[Node] = []
var _ending_overlay: Control = null
var _next_level_btn: Button = null
var _advancing_to_next: bool = false
var _comic_layer: CanvasLayer = null
var _opening_comic: ComicSequencePlayer = null
var _opening_comic_active: bool = false
var _upgrade_bench: UpgradeBenchUI = null
var _trap_controller: TrapSequenceController = null
var _port_relay: KeeperFlameStatue = null
var unstable_catwalk_count: int = 0
var _death_shown: bool = false
var _combat_music_on: bool = false

# Level progression & timer state.
var active_timer_mode: StringName = &"" # &"", &"dock", &"extract"
var dock_time_remaining: float = DOCK_TIMER_SEC
var extract_time_remaining: float = EXTRACT_TIMER_SEC
var timer_failures: int = 0
var dock_cleared: bool = false
var combat1_started: bool = false
var combat1_remaining: int = 0
var combat1_cleared: bool = false
var chase_started: bool = false
var chase_cleared: bool = false
var hold_worker_spoken: bool = false
var knocks_triggered: bool = false
var knock_count_played: int = 0
var seal_inspected: bool = false
var final_combat_started: bool = false
var final_remaining: int = 0
var final_combat_cleared: bool = false
var extraction_started: bool = false
var level_completed: bool = false
var _active_prompt_id: StringName = &""
var _checkpoint_pos: Vector3 = Vector3(3.0, 0.5, 0.0)


func _ready() -> void:
	set_meta(&"skip_legacy_dressing", true)
	Engine.time_scale = 1.0
	get_tree().paused = false
	var is_retry: bool = bool(GameManager.triggered_flags.get("online_is_retry", false))
	GameManager.clear_level_run_state()
	CheckpointManager.clear_level_checkpoints(1, false)
	GameManager.checkpoint_scene_path = scene_file_path if not scene_file_path.is_empty() else "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "REACH THE BARGE (2:30)")
	var ols_start: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_start != null:
		ols_start.call(&"notify_level_started", 1, is_retry)

	hud.bind_player(player)
	hud.set_coins_label_mode(true)
	player.gold = SaveManager.get_coins()
	player.gold_changed.emit(player.gold)
	_checkpoint_pos = DEFAULT_SPAWN
	player.global_position = _checkpoint_pos
	player.camera_min_x = 5.5
	player.camera_max_x = 278.5
	player.died.connect(_on_player_died)
	EclipseAAATheme.style_primary_button(interact_btn)
	interact_btn.focus_mode = Control.FOCUS_NONE
	EclipseAAATheme.style_header(timer_label, 14, EclipseAAATheme.GOLD_BRIGHT)
	interact_btn.pressed.connect(trigger_active_interaction)

	_trap_controller = TrapSequenceController.new()
	_trap_controller.name = "TrapSequenceController"
	add_child(_trap_controller)

	_init_materials()
	_build_backdrop()
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)
	_fg_parallax = find_child("ForegroundParallaxLayer", true, false) as Node3D
	_build_geometry_and_hazards()
	_build_interactables_and_crate_09()
	_build_hold_worker()
	_build_zone_lights()
	_build_rain()
	_spawn_combat_1_guards()
	_spawn_final_guards()

	AudioManager.play_music(AudioManager.MUSIC_L1_EXPLORE, 0.9)
	AudioManager.set_rain_ambience(false)
	AudioManager.set_harbor_alarm(false)
	_start_opening_comic()
	PopDepthDresser.dress.call_deferred(self, get_node_or_null(^"Geometry") as Node3D)


func _exit_tree() -> void:
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	Engine.time_scale = 1.0
	if hud != null and is_instance_valid(hud):
		hud.hide_boss_bar()


func _on_settings_changed(_s: Dictionary) -> void:
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _unhandled_input(event: InputEvent) -> void:
	if level_completed:
		return
	if event.is_action_pressed(&"interact") and _active_prompt_id != &"":
		trigger_active_interaction()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if level_completed or _death_shown or _opening_comic_active:
		return
	_elapsed_sec += delta
	_hazard_time += delta
	if _hazard_cd > 0.0:
		_hazard_cd = maxf(0.0, _hazard_cd - delta)
	if _crate_drop_warning_timer > 0.0:
		_crate_drop_warning_timer = maxf(0.0, _crate_drop_warning_timer - delta)
	if _crate_beacon != null and is_instance_valid(_crate_beacon):
		_crate_beacon.visible = seal_inspected and not is_carrying_crate_09() and not crate_09_loaded_in_van

	if _rain_particles != null:
		_rain_particles.global_position = Vector3(player.global_position.x, player.global_position.y + 8.5, 0.6)
		var in_hold: bool = player.global_position.x >= 180.5 and player.global_position.x <= 215.5
		_rain_particles.emitting = not in_hold
		_rain_particles.visible = not in_hold
		if _fg_parallax != null and is_instance_valid(_fg_parallax):
			_fg_parallax.visible = not in_hold
		if _backdrop_layer != null and in_hold != _in_hold_bg:
			_in_hold_bg = in_hold
			if in_hold:
				_backdrop_layer.set_zone_backdrop(&"tomb", "res://assets/textures/backgrounds/bg_l01_cargo_hold_interior.png", 0.6, 0.92, Color(0.96, 0.92, 0.86, 1.0))
			else:
				_backdrop_layer.set_zone_backdrop(&"harbor", "res://assets/textures/backgrounds/bg_l1_pier_nine.png", 0.0, 1.0, Color.WHITE)

	_update_hazards(delta)
	_update_timers(delta)
	_update_zone_triggers()
	_update_boss_bar()
	_refresh_contextual_prompt()

	if _hold_worker_sprite != null:
		var dx: float = player.global_position.x - _hold_worker_sprite.global_position.x
		if absf(dx) > 0.8:
			# Hold worker sheet naturally faces LEFT toward the player.
			_hold_worker_sprite.flip_h = dx > 0.0

	var alarm_on: bool = _alarm_light != null and (chase_started and not chase_cleared or extraction_started)
	if alarm_on:
		_alarm_light.global_position = Vector3(player.global_position.x + 1.5, 4.2, 2.0)
		_alarm_light.light_energy = 2.8 if fmod(_hazard_time * 3.2, 1.0) > 0.45 else 0.35
	elif _alarm_light != null:
		_alarm_light.visible = false

	_light_timer += delta
	if _light_timer >= 0.1:
		_light_timer = 0.0
		_cull_lights_to_cap(4)

	if player.global_position.y < -8.0:
		_on_player_died("Watch the wet pier edge — time your jump, ledge grab, or chain swing.")


func _update_timers(delta: float) -> void:
	if active_timer_mode == &"dock" and not dock_cleared:
		dock_time_remaining = maxf(0.0, dock_time_remaining - delta)
		timer_pill.visible = true
		timer_label.text = "REACH BARGE: %s" % _fmt_time(dock_time_remaining)
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28) if dock_time_remaining <= 25.0 else EclipseAAATheme.GOLD_BRIGHT)
		if dock_time_remaining <= 0.0:
			_on_water_or_timer_fail("Too slow! Reach the barge before it leaves.")
	elif active_timer_mode == &"extract" and extraction_started:
		extract_time_remaining = maxf(0.0, extract_time_remaining - delta)
		timer_pill.visible = true
		timer_label.text = "EXTRACT CRATE 09: %s" % _fmt_time(extract_time_remaining)
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28) if extract_time_remaining <= 25.0 else EclipseAAATheme.GOLD_BRIGHT)
		if extract_time_remaining <= 0.0:
			_on_water_or_timer_fail("Extraction failed! Sprint past the dock crane to the van.")
	else:
		timer_pill.visible = false


func _fmt_time(sec: float) -> String:
	var s: int = maxi(0, int(ceilf(sec)))
	return "%02d:%02d" % [s / 60, s % 60]


func _update_hazards(_delta: float) -> void:
	var px: float = player.global_position.x
	var py: float = player.global_position.y
	var pz: float = player.global_position.z
	var p_min_y: float = py
	var p_max_y: float = py + 1.72
	for c: Dictionary in _crane_loads:
		var node: Node3D = c["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var bx: float = float(c["base_x"])
		var by: float = float(c["base_y"])
		var amp: float = float(c["amp"])
		var spd: float = float(c["speed"])
		var ph: float = float(c["phase"])
		node.position.x = bx + sin(_hazard_time * spd + ph) * amp
		node.position.y = by + cos(_hazard_time * spd * 1.4 + ph) * 0.14
		var sh: MeshInstance3D = c.get("shadow", null) as MeshInstance3D
		if sh != null and is_instance_valid(sh):
			sh.global_position = Vector3(node.position.x, 0.04, 0.0)
			var low_t: float = clampf(1.0 - (node.position.y - 1.8) / 1.2, 0.25, 0.95)
			(sh.material_override as StandardMaterial3D).albedo_color.a = 0.22 + 0.26 * low_t
		var hit_x: bool = absf(px - node.position.x) <= (1.15 + 0.36)
		var hit_z: bool = absf(pz - node.position.z) <= 1.10
		var hit_y: bool = p_max_y >= (node.position.y - 0.82) and p_min_y <= (node.position.y + 0.68)
		if _hazard_cd <= 0.0 and hit_x and hit_y and hit_z:
			_hazard_cd = 0.85
			var hp_before_crane: int = player.hp
			player.apply_damage(12, "Tip: Dodge-roll or time jumps past swinging crane loads.")
			# An active dodge/i-frame must pass through the crane cleanly. Do not apply residual knockback or shake if damage was blocked.
			if player.hp < hp_before_crane:
				player.velocity.x = -5.5 if px < node.position.x else 5.5
				player.add_trauma(0.24)

	for sv: Dictionary in _steam_vents:
		var plume: Sprite3D = sv["plume"] as Sprite3D
		var sx: float = float(sv["x"])
		var ph2: float = float(sv["phase"])
		var cycle: float = fmod(_hazard_time + ph2, 3.6)
		var warning: bool = cycle >= 1.65 and cycle < 2.2
		var active: bool = cycle >= 2.2
		if warning and not bool(sv.get("warned", false)):
			sv["warned"] = true
			AudioManager.play_sfx_near(Vector3(sx, 0.5, 0.0), &"sfx_trap_spike_warn", 15.0, 0.16, -9.0)
		elif not warning and not active:
			sv["warned"] = false
		if plume != null:
			plume.visible = warning or active
			plume.modulate = Color(1.0, 0.84, 0.56, 0.42) if warning else Color(0.86, 0.92, 0.98, 0.92)
			plume.scale = Vector3.ONE * (1.15 if active else 0.55)
		var vent_hit_y: bool = p_max_y >= 0.0 and p_min_y <= 2.3
		if active and _hazard_cd <= 0.0 and absf(px - sx) <= 1.05 and vent_hit_y and absf(pz) <= 1.1:
			_hazard_cd = 0.75
			var hp_before_vent: int = player.hp
			player.apply_damage(12, "Tip: Jump or dodge through steam vents when the hiss stops.")
			# Same rule as crane loads: a successful dodge must not be reversed by hidden knockback.
			if player.hp < hp_before_vent:
				player.velocity.x = -4.2 if px < sx else 4.2
				player.add_trauma(0.18)


func _update_zone_triggers() -> void:
	var px: float = player.global_position.x

	# Start Zone 2 timed traversal as soon as Jashu moves out.
	if active_timer_mode == &"" and not dock_cleared and px >= 6.0:
		active_timer_mode = &"dock"

	# Complete Zone 2 timed traversal upon boarding barge.
	if not dock_cleared and px >= 84.0:
		dock_cleared = true
		active_timer_mode = &""
		_checkpoint_pos = Vector3(86.0, 0.6, 0.0)
		CheckpointManager.activate_checkpoint(1, "l01_dock_board", _checkpoint_pos, 1, "BARGE BOARDED", false)
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "DEFEAT BARGE SECURITY (0/4)")
		_set_combat_music(true)
		combat1_started = true

	# Start Zone 4 chase immediately past opened barge gate.
	if combat1_cleared and not chase_started and px >= 131.0:
		start_barge_chase()

	# Seal chase behind blast shutter upon entering Cargo Hold.
	if chase_started and not chase_cleared and px >= 180.5:
		chase_cleared = true
		AudioManager.set_harbor_alarm(false)
		_set_combat_music(false)
		if _hold_blast_shutter != null:
			var tw: Tween = create_tween()
			tw.tween_property(_hold_blast_shutter, "position:y", 2.1, 0.35).set_trans(Tween.TRANS_BOUNCE)
		_checkpoint_pos = Vector3(182.0, 0.6, 0.0)
		CheckpointManager.activate_checkpoint(1, "l01_cargo_hold", _checkpoint_pos, 1, "CARGO HOLD REACHED", false)
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "FIND CRATE 09 IN THE CARGO HOLD")

	# Exact ONE-TIME three-knock beat at Crate 09 in Zone 5.
	if not knocks_triggered and px >= 194.5 and px <= 205.0:
		trigger_crate_09_knocks()

	# Show clear crate-drop tutorial near Stern Deck combat entrance BEFORE enemies engage.
	if seal_inspected and not final_combat_cleared and is_carrying_crate_09() and not _crate_combat_warned and px >= 211.0:
		_crate_combat_warned = true
		DialogueManager.show_line("Jashu", "I can't fight with this in my hands. I need to put it down.", "", "pill")

	# Trigger Final Combat announcement when entering stern deck.
	if seal_inspected and not final_combat_started and px >= 216.5:
		final_combat_started = true
		_set_combat_music(true)
		DialogueManager.show_line("Security Chief", "Nobody leaves this barge with that box! Hold him!", VO_DIR + "S1_L01_CHIEF_BLOCK.ogg", "pill")
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "DEFEAT BARGE SECURITY CHIEF")


func _update_boss_bar() -> void:
	if final_combat_started and not final_combat_cleared and _chief_enemy != null and is_instance_valid(_chief_enemy) and not _chief_enemy.is_dead:
		var hp_r: float = float(_chief_enemy.hp) / maxf(1.0, float(_chief_enemy.max_hp))
		var pos_r: float = float(_chief_enemy.posture) / maxf(1.0, float(_chief_enemy.max_posture))
		hud.show_boss_bar("BARGE SECURITY CHIEF", hp_r, pos_r, _chief_enemy.is_staggered_executable())
	else:
		hud.hide_boss_bar()


func _set_combat_music(active: bool) -> void:
	if _combat_music_on == active:
		return
	_combat_music_on = active
	AudioManager.play_music(AudioManager.MUSIC_L1_COMBAT if active else AudioManager.MUSIC_L1_EXPLORE, 0.8)


func _cull_lights_to_cap(cap: int) -> void:
	var px: float = player.global_position.x
	var remaining_cap: int = cap
	if _alarm_light != null and is_instance_valid(_alarm_light):
		var alarm_active: bool = (chase_started and not chase_cleared) or extraction_started
		_alarm_light.visible = alarm_active
		if alarm_active:
			remaining_cap = maxi(0, cap - 1)
	var list: Array[Dictionary] = []
	for l: OmniLight3D in _zone_lights:
		if l != null and is_instance_valid(l):
			list.append({"l": l, "d": absf(l.global_position.x - px)})
	for n: Node in get_tree().get_nodes_in_group(&"dynamic_scene_lights"):
		var dl: OmniLight3D = n as OmniLight3D
		if dl != null and is_instance_valid(dl) and dl != _alarm_light and not _zone_lights.has(dl):
			if dl.light_energy > 0.01:
				list.append({"l": dl, "d": absf(dl.global_position.x - px)})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	for i: int in list.size():
		(list[i]["l"] as OmniLight3D).visible = (i < remaining_cap)


func _init_materials() -> void:
	_mat_concrete = _make_mat(TEX_CONCRETE_LIGHT, Color(0.54, 0.58, 0.64, 1.0), 3.6, 0.58, true)
	if _mat_concrete.albedo_texture != null:
		_mat_concrete.albedo_color = Color(0.62, 0.66, 0.72, 1.0)
	_mat_wood = _make_mat(TEX_BARGE_WOOD, Color(0.32, 0.22, 0.14, 1.0), 3.2, 0.72, true)
	_mat_brick = _make_mat(TEX_BRICK, Color(0.20, 0.30, 0.36, 1.0), 2.8, 0.78, true)
	_mat_rust = _make_mat(TEX_CONTAINER, Color(0.26, 0.20, 0.18, 1.0), 3.2, 0.56, true)
	_mat_dark_steel = _make_mat(TEX_STEEL_DECK, Color(0.36, 0.40, 0.46, 1.0), 2.4, 0.48, true)
	_mat_dark_steel.metallic = 0.28
	_mat_steel_beam = StandardMaterial3D.new()
	_mat_steel_beam.albedo_color = Color(0.38, 0.42, 0.48, 1.0)
	_mat_steel_beam.metallic = 0.32
	_mat_steel_beam.roughness = 0.46
	_mat_hazard = StandardMaterial3D.new()
	_mat_hazard.albedo_color = Color(0.76, 0.52, 0.14, 1.0)
	_mat_hazard.roughness = 0.5


func _make_mat(path: String, fallback: Color, tile_m: float, rough: float, triplanar: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = rough
	m.metallic = 0.08
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path) as Texture2D
		m.albedo_color = Color.WHITE
		if triplanar:
			m.uv1_triplanar = true
			var inv: float = 1.0 / maxf(tile_m, 0.25)
			m.uv1_scale = Vector3(inv, inv, inv)
	else:
		m.albedo_color = fallback
	return m


func _build_backdrop() -> void:
	var bg := BackdropLayer.new()
	bg.name = "BackdropLayer"
	add_child(bg)
	_backdrop_layer = bg
	_in_hold_bg = false
	bg.setup(&"harbor", player, "res://assets/textures/backgrounds/bg_l1_pier_nine.png")


func _add_box(node_name: String, pos: Vector3, sz: Vector3, mat: StandardMaterial3D, layer: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = layer
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = sz
	cs.shape = s
	body.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)
	world_root.add_child(body)
	return body


func _add_prop(node_name: String, path: String, pos: Vector3, pixel_size: float, tint: Color = Color.WHITE) -> Sprite3D:
	if not ResourceLoader.exists(path):
		return null
	var sp := Sprite3D.new()
	sp.name = node_name
	sp.texture = load(path) as Texture2D
	sp.pixel_size = pixel_size
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sp.modulate = tint
	sp.position = pos
	world_root.add_child(sp)
	return sp


func _add_crane_load(node_name: String, base_x: float, base_y: float, amp: float, spd: float, phase: float) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = Vector3(base_x, base_y, 0.0)
	if ResourceLoader.exists(PROP_CRANE_LOAD):
		var c_sp := Sprite3D.new()
		c_sp.texture = load(PROP_CRANE_LOAD) as Texture2D
		c_sp.pixel_size = 0.0048
		c_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		c_sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		c_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		c_sp.position = Vector3(0.0, 0.36, 0.0)
		root.add_child(c_sp)
	else:
		var box_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.2, 1.32, 1.45)
		box_mi.mesh = bm
		box_mi.material_override = _mat_rust
		root.add_child(box_mi)
	var cable := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.08, 7.6, 0.08)
	cable.mesh = cm
	cable.material_override = _mat_steel_beam
	cable.position = Vector3(0.0, 5.2, 0.0)
	root.add_child(cable)
	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shadow_mat.albedo_color = Color(1.0, 0.42, 0.14, 0.42)
	var shadow_mi := MeshInstance3D.new()
	shadow_mi.name = node_name + "_WarnShadow"
	var sqm := QuadMesh.new()
	sqm.size = Vector2(2.3, 1.45)
	shadow_mi.mesh = sqm
	shadow_mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	shadow_mi.position = Vector3(base_x, 0.04, 0.0)
	shadow_mi.material_override = shadow_mat
	shadow_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(shadow_mi)
	world_root.add_child(root)
	_crane_loads.append({"node": root, "shadow": shadow_mi, "base_x": base_x, "base_y": base_y, "amp": amp, "speed": spd, "phase": phase})


func _add_steam_vent(node_name: String, x_pos: float, phase: float) -> void:
	if ResourceLoader.exists(PROP_STEAM_PIPE):
		_add_prop(node_name + "_PipeSprite", PROP_STEAM_PIPE, Vector3(x_pos, 0.56, -0.78), 0.0024)
	else:
		_add_box(node_name + "_Pipe", Vector3(x_pos, 0.25, -1.0), Vector3(0.5, 0.5, 0.5), _mat_dark_steel, 0)
	var plume := Sprite3D.new()
	plume.name = node_name + "_Steam"
	if ResourceLoader.exists(VFX_STEAM):
		plume.texture = load(VFX_STEAM) as Texture2D
	plume.pixel_size = 0.008
	plume.modulate = Color(0.86, 0.92, 0.98, 0.85)
	plume.position = Vector3(x_pos, 1.48, -0.18)
	plume.visible = false
	world_root.add_child(plume)
	_steam_vents.append({"plume": plume, "x": x_pos, "phase": phase})


func _add_steel_brace(node_name: String, p1: Vector3, p2: Vector3, thick: float) -> void:
	var diff: Vector3 = p2 - p1
	var length: float = diff.length()
	if length < 0.05:
		return
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = Vector3(length, thick, thick)
	mi.mesh = bm
	mi.material_override = _mat_steel_beam
	mi.position = (p1 + p2) * 0.5
	mi.rotation.z = atan2(diff.y, diff.x)
	world_root.add_child(mi)


func _add_sniper_tower(prefix: String, center_x: float, deck_top_y: float, width: float, z_pos: float, floor_y: float) -> void:
	var deck_h: float = 0.26
	var deck_cy: float = deck_top_y - deck_h * 0.5
	_add_box(prefix, Vector3(center_x, deck_cy, z_pos), Vector3(width, deck_h, 2.2), _mat_dark_steel, 1)
	_add_box(prefix + "_Lip", Vector3(center_x, deck_top_y - 0.14, z_pos + 1.08), Vector3(width + 0.12, 0.14, 0.14), _mat_steel_beam, 0)
	var leg_lx: float = center_x - width * 0.5 + 0.45
	var leg_rx: float = center_x + width * 0.5 - 0.45
	var top_leg_y: float = deck_cy - deck_h * 0.5
	var base_y: float = floor_y - 0.1
	var leg_h: float = maxf(0.8, top_leg_y - base_y)
	var leg_cy: float = base_y + leg_h * 0.5
	var leg_z: float = z_pos - 0.55
	_add_box(prefix + "_LegL", Vector3(leg_lx, leg_cy, leg_z), Vector3(0.28, leg_h, 0.28), _mat_steel_beam, 0)
	_add_box(prefix + "_LegR", Vector3(leg_rx, leg_cy, leg_z), Vector3(0.28, leg_h, 0.28), _mat_steel_beam, 0)
	_add_box(prefix + "_FootL", Vector3(leg_lx, floor_y + 0.04, leg_z), Vector3(0.62, 0.10, 0.62), _mat_steel_beam, 0)
	_add_box(prefix + "_FootR", Vector3(leg_rx, floor_y + 0.04, leg_z), Vector3(0.62, 0.10, 0.62), _mat_steel_beam, 0)
	_add_steel_brace(prefix + "_BraceA", Vector3(leg_lx, base_y + 0.18, leg_z), Vector3(leg_rx, top_leg_y - 0.12, leg_z), 0.10)
	_add_steel_brace(prefix + "_BraceB", Vector3(leg_rx, base_y + 0.18, leg_z), Vector3(leg_lx, top_leg_y - 0.12, leg_z), 0.10)
	# Rear safety guardrail & stanchions.
	var rail_z: float = z_pos - 0.96
	_add_box(prefix + "_TopRail", Vector3(center_x, deck_top_y + 0.98, rail_z), Vector3(width, 0.08, 0.08), _mat_steel_beam, 0)
	_add_box(prefix + "_MidRail", Vector3(center_x, deck_top_y + 0.50, rail_z), Vector3(width, 0.06, 0.06), _mat_steel_beam, 0)
	var post_cnt: int = maxi(2, int(round(width / 2.6)) + 1)
	for pi: int in post_cnt:
		var t: float = float(pi) / float(maxi(1, post_cnt - 1))
		var px: float = lerpf(center_x - width * 0.5 + 0.18, center_x + width * 0.5 - 0.18, t)
		_add_box(prefix + "_Post_%d" % pi, Vector3(px, deck_top_y + 0.52, rail_z), Vector3(0.08, 1.04, 0.08), _mat_steel_beam, 0)


func _add_transition_plate(node_name: String, x_pos: float, y_top: float, z_depth: float) -> void:
	_add_box(node_name, Vector3(x_pos, y_top + 0.025, 0.0), Vector3(1.15, 0.05, z_depth), _mat_steel_beam, 0)


func _add_world_sign(node_name: String, text_val: String, pos: Vector3, col: Color) -> void:
	var lbl := Label3D.new()
	lbl.name = node_name
	lbl.text = text_val
	lbl.position = pos
	lbl.font_size = 34
	lbl.pixel_size = 0.0064
	EclipseAAATheme.style_label_3d(lbl, false, col)
	world_root.add_child(lbl)


func _build_geometry_and_hazards() -> void:
	# Invisible outer boundaries (no black wall slab blocking left/right vistas).
	var l_bnd := _add_box("LeftBound", Vector3(-3.8, 3.5, 0.0), Vector3(0.6, 9.0, 4.0), _mat_dark_steel)
	var r_bnd := _add_box("RightBound", Vector3(283.0, 3.5, 0.0), Vector3(0.6, 9.0, 4.0), _mat_dark_steel)
	for b_node: StaticBody3D in [l_bnd, r_bnd]:
		for ch: Node in b_node.get_children():
			if ch is MeshInstance3D:
				(ch as MeshInstance3D).visible = false

	# Zone 1 & 2: Timed Dock Traversal (X = -4..84 m) with grounded concrete pilings.
	_add_box("PierStart", Vector3(16.0, -0.5, 0.0), Vector3(40.0, 1.0, 3.8), _mat_concrete)
	for px: float in [2.0, 16.0, 30.0, 34.8]:
		_add_box("PierStartPiling", Vector3(px, -2.4, 0.0), Vector3(1.2, 3.2, 2.8), _mat_concrete, 0)
	_add_box("CrateStack1", Vector3(23.5, 0.55, 0.0), Vector3(2.8, 1.1, 2.2), _mat_rust)
	_add_box("CrateStack2", Vector3(28.0, 0.9, 0.0), Vector3(3.0, 1.8, 2.2), _mat_rust)
	_add_box("PierWarehouse", Vector3(9.0, 2.7, -1.9), Vector3(16.0, 5.4, 0.5), _mat_brick, 0)
	_add_prop("StartLamp", PROP_LAMP, Vector3(9.0, 2.65, -1.55), 0.0011)
	_add_prop("StartBarrels", PROP_BARRELS, Vector3(6.2, 0.61, -1.25), 0.00195)
	_add_prop("StartBollard", PROP_BOLLARD, Vector3(18.0, 0.41, -1.45), 0.00113)
	_add_world_sign("PierSign", "PIER NINE ->", Vector3(10.5, 3.2, -1.2), Color(0.95, 0.80, 0.45))

	# Ledge Grip & Chain Transfer demonstration catwalk (authored industrial steel gantry prop + swing gantry).
	var demo_plat := _add_box("LedgeDemoPlatform", Vector3(16.0, 2.48, -0.38), Vector3(6.4, 0.34, 1.25), _mat_dark_steel, 1)
	var ind_ledge_path: String = "res://assets/sprites/props/prop_ledge_platform_industrial.png"
	if ResourceLoader.exists(ind_ledge_path):
		for pch: Node in demo_plat.get_children():
			if pch is MeshInstance3D:
				(pch as MeshInstance3D).visible = false
		var ind_tex: Texture2D = load(ind_ledge_path) as Texture2D
		var d_sp := Sprite3D.new()
		d_sp.name = "LedgeDemoCatwalkSprite"
		d_sp.texture = ind_tex
		d_sp.pixel_size = 0.005
		d_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		d_sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		d_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var iw_px: float = maxf(1.0, float(ind_tex.get_width()))
		var ih_px: float = maxf(1.0, float(ind_tex.get_height()))
		d_sp.scale = Vector3(6.65 / (iw_px * 0.005), 2.65 / (ih_px * 0.005), 1.0)
		d_sp.position = Vector3(16.0, 1.325, -0.30)
		world_root.add_child(d_sp)
	else:
		_add_box("LedgeDemoFascia", Vector3(16.0, 2.42, 0.24), Vector3(6.48, 0.14, 0.08), _mat_steel_beam, 0)
		_add_box("LedgeDemoLegL", Vector3(13.3, 1.16, -0.88), Vector3(0.26, 2.34, 0.26), _mat_steel_beam, 0)
		_add_box("LedgeDemoLegR", Vector3(18.7, 1.16, -0.88), Vector3(0.26, 2.34, 0.26), _mat_steel_beam, 0)
		_add_box("LedgeDemoFootL", Vector3(13.3, 0.05, -0.88), Vector3(0.62, 0.10, 0.56), _mat_steel_beam, 0)
		_add_box("LedgeDemoFootR", Vector3(18.7, 0.05, -0.88), Vector3(0.62, 0.10, 0.56), _mat_steel_beam, 0)
		_add_steel_brace("LedgeDemoBraceA", Vector3(13.3, 0.20, -0.88), Vector3(18.7, 2.28, -0.88), 0.08)
		_add_steel_brace("LedgeDemoBraceB", Vector3(18.7, 0.20, -0.88), Vector3(13.3, 2.28, -0.88), 0.08)
	# Steel gantry arm with diagonal gusset brace supporting swinging LedgeDemoChain.
	_add_box("LedgeChainPost", Vector3(20.95, 3.15, -0.92), Vector3(0.26, 6.3, 0.26), _mat_steel_beam, 0)
	_add_box("LedgeChainFoot", Vector3(20.95, 0.05, -0.92), Vector3(0.64, 0.10, 0.64), _mat_steel_beam, 0)
	_add_box("LedgeChainBoom", Vector3(20.45, 6.25, -0.45), Vector3(1.5, 0.24, 0.95), _mat_steel_beam, 0)
	_add_steel_brace("LedgeChainGusset", Vector3(20.95, 5.10, -0.82), Vector3(20.08, 6.18, -0.18), 0.10)
	var demo_ledge := ClimbableLedge.new()
	demo_ledge.name = "LedgeDemoEdge"
	demo_ledge.ledge_id = "l01_demo_ledge"
	demo_ledge.position = Vector3(16.0, 2.65, 0.0)
	demo_ledge.width_m = 6.4
	demo_ledge.marker_z_offset = 0.28
	demo_ledge.hang_visual_z_offset = 0.44
	demo_ledge.approach_side = ClimbableLedge.ApproachSide.BOTH
	demo_ledge.platform_body = demo_plat
	var demo_chain := ChainTraversal.new()
	demo_chain.name = "LedgeDemoChain"
	demo_chain.position = Vector3(20.1, 6.2, 0.0)
	demo_chain.variant = ChainTraversal.ChainVariant.HANGING_SWING
	demo_chain.length_m = 4.0
	demo_chain.sway_angle_deg = 12.0
	interactables_root.add_child(demo_ledge)
	interactables_root.add_child(demo_chain)
	demo_ledge.connected_chain = demo_chain
	demo_chain.connected_ledge = demo_ledge
	var l_sign := Label3D.new()
	l_sign.name = "LedgeDemoSign"
	l_sign.text = "LEDGE GRIP"
	l_sign.position = Vector3(16.0, 3.05, -0.45)
	l_sign.font_size = 24
	l_sign.pixel_size = 0.0046
	EclipseAAATheme.style_label_3d(l_sign, false, Color(0.92, 0.80, 0.44))
	world_root.add_child(l_sign)

	# Gap 1: 36.0..40.2 (4.2 m jump) -> MidPierA: 40.2..54.0 + raised Crane Load #1.
	_add_box("MidPierA", Vector3(47.1, -0.5, 0.0), Vector3(13.8, 1.0, 3.8), _mat_concrete)
	for px2: float in [41.5, 47.0, 52.8]:
		_add_box("MidPierAPiling", Vector3(px2, -2.4, 0.0), Vector3(1.1, 3.2, 2.8), _mat_concrete, 0)
	_add_crane_load("CraneLoad1", 47.0, 2.24, 2.8, 1.55, 0.0)

	# Gap 2: 54.0..65.0 — replaced pre-L05 wall-run with grounded steel bridge ledge (canon gate: no wall-run before L05).
	_add_box("WallRunPier_Wall", Vector3(59.5, 2.4, -0.95), Vector3(12.2, 3.8, 0.42), _mat_brick, 0)
	for wx: float in [-4.5, 0.0, 4.5]:
		_add_box("WallPierLeg", Vector3(59.5 + wx, -1.35, -1.0), Vector3(1.2, 4.5, 0.65), _mat_concrete, 0)
	var pier_bridge_plat := _add_box("PierBridgePlatform", Vector3(59.5, 0.98, 0.0), Vector3(6.6, 0.34, 2.6), _mat_dark_steel, 1)
	var pier_ind_path: String = "res://assets/sprites/props/prop_ledge_platform_industrial.png"
	if ResourceLoader.exists(pier_ind_path):
		for pch2: Node in pier_bridge_plat.get_children():
			if pch2 is MeshInstance3D:
				(pch2 as MeshInstance3D).visible = false
		var p_tex: Texture2D = load(pier_ind_path) as Texture2D
		var p_sp := Sprite3D.new()
		p_sp.name = "PierBridgeCatwalkSprite"
		p_sp.texture = p_tex
		p_sp.pixel_size = 0.005
		p_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		p_sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		p_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pw_px: float = maxf(1.0, float(p_tex.get_width()))
		var ph_px: float = maxf(1.0, float(p_tex.get_height()))
		p_sp.scale = Vector3(6.85 / (pw_px * 0.005), 3.15 / (ph_px * 0.005), 1.0)
		p_sp.position = Vector3(59.5, -0.425, 0.05)
		world_root.add_child(p_sp)
	else:
		_add_box("PierBridgeFascia", Vector3(59.5, 0.92, 1.28), Vector3(6.68, 0.14, 0.10), _mat_steel_beam, 0)
		_add_box("PierBridgeLegL", Vector3(56.8, -0.65, -0.82), Vector3(0.28, 3.1, 0.28), _mat_steel_beam, 0)
		_add_box("PierBridgeLegR", Vector3(62.2, -0.65, -0.82), Vector3(0.28, 3.1, 0.28), _mat_steel_beam, 0)
		_add_steel_brace("PierBridgeBraceA", Vector3(56.8, -1.9, -0.82), Vector3(62.2, 0.82, -0.82), 0.09)
		_add_steel_brace("PierBridgeBraceB", Vector3(62.2, -1.9, -0.82), Vector3(56.8, 0.82, -0.82), 0.09)
	var pier_bridge_ledge := ClimbableLedge.new()
	pier_bridge_ledge.name = "PierBridgeLedge"
	pier_bridge_ledge.ledge_id = "l01_pier_bridge_ledge"
	pier_bridge_ledge.position = Vector3(59.5, 1.15, 0.0)
	pier_bridge_ledge.width_m = 6.6
	pier_bridge_ledge.marker_z_offset = 0.28
	pier_bridge_ledge.hang_visual_z_offset = 0.44
	pier_bridge_ledge.approach_side = ClimbableLedge.ApproachSide.BOTH
	pier_bridge_ledge.platform_body = pier_bridge_plat
	interactables_root.add_child(pier_bridge_ledge)

	# MidPierB: 65.0..84.0 + Crane Load #2 -> Gangplank to barge!
	_add_box("MidPierB", Vector3(74.5, -0.5, 0.0), Vector3(19.0, 1.0, 3.8), _mat_concrete)
	for px3: float in [66.5, 74.5, 82.0]:
		_add_box("MidPierBPiling", Vector3(px3, -2.4, 0.0), Vector3(1.1, 3.2, 2.8), _mat_concrete, 0)
	_add_crane_load("CraneLoad2", 74.0, 2.24, 3.1, 1.75, 1.4)
	_add_prop("PierBLamp", PROP_LAMP, Vector3(68.0, 2.75, -1.42), 0.0011)
	_add_box("PierBLampPost", Vector3(68.0, 1.5, -1.55), Vector3(0.14, 3.0, 0.14), _mat_steel_beam, 0)
	_add_box("Gangplank", Vector3(83.5, -0.45, 0.0), Vector3(5.0, 0.9, 3.4), _mat_wood)
	_add_transition_plate("PierToBargePlate", 81.2, 0.0, 3.55)

	# Zone 3: Barge Deck First Combat (X = 84..132 m).
	_add_box("BargeDeckCombat", Vector3(108.0, -0.45, 0.0), Vector3(48.0, 1.1, 4.2), _mat_wood)
	_add_box("BargeHullC", Vector3(108.0, -2.1, -1.8), Vector3(50.0, 2.4, 0.6), _mat_rust, 0)
	_add_box("BargeRailC", Vector3(108.0, 0.95, -1.85), Vector3(47.0, 0.16, 0.16), _mat_steel_beam, 0)
	# Layer 2 Sniper scaffolding tower at Z = -4.0 for IronWingRifle.
	_add_sniper_tower("SniperCatwalk", 113.0, 2.225, 8.5, -4.0, 0.10)
	_add_prop("BargeBollardC", PROP_BOLLARD, Vector3(95.0, 0.51, -1.5), 0.00113)
	_add_prop("BargeCrateC", PROP_CRATE_WOOD, Vector3(105.0, 0.58, -1.3), 0.00203)
	_add_box("BargeLampPostC", Vector3(100.0, 1.7, -1.52), Vector3(0.14, 3.4, 0.14), _mat_dark_steel, 0)
	_add_prop("BargeLanternC", PROP_LANTERN, Vector3(100.0, 3.05, -1.35), 0.0011)
	# Locked 3/4 side-perspective deck gate opened only after all 4 combat-1 guards fall.
	_deck_combat_gate = _add_box("BargeDeckGate", Vector3(129.0, 1.82, 0.0), Vector3(0.45, 3.5, 3.8), _mat_dark_steel, 1)
	var cg_sp := _add_prop("DeckGateSp", PROP_GATE, Vector3(129.0, 1.82, 0.0), 0.0065)
	if cg_sp != null:
		cg_sp.rotation_degrees.y = -74.0
		cg_sp.reparent(_deck_combat_gate, true)
	for c2: Node in _deck_combat_gate.get_children():
		if c2 is MeshInstance3D:
			(c2 as MeshInstance3D).visible = false

	# Zone 4: Alarm Pursuit Chase Deck (X = 132..180 m, gaps + swinging beam + UNSTABLE CATWALK + steam vents).
	_add_box("ChaseDeckA", Vector3(140.0, -0.45, 0.0), Vector3(16.0, 1.1, 4.0), _mat_wood)
	_add_crane_load("ChaseBeam1", 142.5, 2.24, 2.5, 1.95, 0.5)
	_add_steam_vent("SteamVent1", 146.5, 0.0)
	# Gap 148..152.5 (4.5 m) -> 3 connected steel UnstableFloorSegment catwalk slabs (152.5..161.5).
	for ui: int in 3:
		var seg := CrumblingSlab.new()
		seg.name = "UnstableCatwalk_%d" % (ui + 1)
		seg.position = Vector3(154.0 + float(ui) * 3.0, -0.225, 0.0)
		seg.size_m = Vector3(3.0, 0.65, 3.8)
		seg.crumble_delay_sec = 0.72
		seg.auto_reform = false
		seg.visual_skin = &"steel"
		world_root.add_child(seg)
		if _trap_controller != null:
			_trap_controller.register_unstable_segment(seg)
		unstable_catwalk_count += 1
	# Gap 161.5..166.5 (5.0 m)
	_add_box("ChaseDeckC", Vector3(173.5, -0.45, 0.0), Vector3(14.0, 1.1, 4.0), _mat_wood)
	_add_steam_vent("SteamVent2", 172.0, 1.7)
	# Second swinging load: the pursuit now asks for a timed run, not only a sprint.
	_add_crane_load("ChaseBeam2", 175.6, 2.24, 1.6, 2.2, 1.4)
	_add_box("ChaseHull", Vector3(156.0, -2.1, -1.8), Vector3(50.0, 2.4, 0.6), _mat_rust, 0)
	_add_world_sign("HoldSign", "CARGO HOLD ->", Vector3(176.5, 3.2, -1.2), Color(0.95, 0.80, 0.45))
	# 3/4 side-perspective cargo hold blast shutter drops behind Jashu to halt pursuers.
	_hold_blast_shutter = _add_box("HoldBlastShutter", Vector3(179.0, 6.2, 0.0), Vector3(0.45, 4.2, 4.0), _mat_dark_steel, 1)
	var bs_sp := _add_prop("HoldBlastShutterSp", PROP_BLAST_SHUTTER, Vector3(179.0, 6.2, 0.0), 0.0075)
	if bs_sp != null:
		bs_sp.rotation_degrees.y = -90.0
		bs_sp.reparent(_hold_blast_shutter, true)
	for bsc: Node in _hold_blast_shutter.get_children():
		if bsc is MeshInstance3D:
			(bsc as MeshInstance3D).visible = false

	# Zone 5: Dry Enclosed Cargo Hold & Sealed Crate 09 (X = 180..216 m).
	_add_box("HoldFloor", Vector3(198.0, -0.45, 0.0), Vector3(36.0, 1.1, 4.2), _mat_wood)
	_add_box("HoldHull", Vector3(198.0, -2.1, -1.8), Vector3(38.0, 2.4, 0.6), _mat_rust, 0)
	# HoldBackWall mesh omitted so bg_l01_cargo_hold_interior.png shows across full hold width.
	_add_box("HoldCeiling", Vector3(198.0, 5.75, 0.0), Vector3(36.0, 0.45, 4.4), _mat_dark_steel, 0)
	for bx: float in [182.0, 190.0, 198.0, 206.0, 214.0]:
		_add_box("HoldBeam", Vector3(bx, 2.75, -1.55), Vector3(0.42, 5.6, 0.45), _mat_dark_steel, 0)
	_add_prop("HoldCrateL", PROP_CRATE_WOOD, Vector3(183.5, 0.58, -1.25), 0.00203)
	_add_prop("HoldCrateR", PROP_CRATE_WOOD, Vector3(210.5, 0.58, -1.25), 0.00203)
	_add_box("HoldChainC", Vector3(199.5, 4.45, -0.4), Vector3(0.05, 2.4, 0.05), _mat_dark_steel, 0)
	_add_prop("HoldLanternCrate", PROP_LANTERN, Vector3(199.5, 2.95, -0.35), 0.00125)
	# Clearly marked safe drop zone before Stern Deck combat entrance.
	var drop_mat := StandardMaterial3D.new()
	drop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop_mat.albedo_color = Color(0.95, 0.78, 0.28, 0.42)
	var drop_pad := MeshInstance3D.new()
	drop_pad.name = "SafeDropPadHold"
	var dpm := BoxMesh.new()
	dpm.size = Vector3(2.8, 0.05, 2.0)
	drop_pad.mesh = dpm
	drop_pad.material_override = drop_mat
	drop_pad.position = Vector3(212.6, 0.12, -0.15)
	world_root.add_child(drop_pad)
	_add_world_sign("SafeDropSign", "DROP CRATE HERE", Vector3(212.6, 2.65, -0.95), Color(0.96, 0.84, 0.42))

	# Hold exit gate stays closed until Jashu inspects the sealed Crate 09.
	_hold_exit_gate = _add_box("HoldExitGate", Vector3(215.2, 1.82, 0.0), Vector3(0.45, 3.5, 3.8), _mat_dark_steel, 1)
	var he_sp := _add_prop("HoldExitGateSp", PROP_GATE, Vector3(215.2, 1.82, 0.0), 0.0065)
	if he_sp != null:
		he_sp.rotation_degrees.y = -74.0
		he_sp.reparent(_hold_exit_gate, true)
	for c4: Node in _hold_exit_gate.get_children():
		if c4 is MeshInstance3D:
			(c4 as MeshInstance3D).visible = false

	# Zone 6: Stern Extraction Deck — Final Combat (X = 216..248 m).
	_add_box("SternDeck", Vector3(232.0, -0.45, 0.0), Vector3(32.0, 1.1, 4.2), _mat_wood)
	_add_box("SternHull", Vector3(232.0, -2.1, -1.8), Vector3(34.0, 2.4, 0.6), _mat_rust, 0)
	_add_box("SternRail", Vector3(232.0, 0.95, -1.85), Vector3(31.0, 0.16, 0.16), _mat_dark_steel, 0)
	_extract_gate = _add_box("ExtractionGate", Vector3(246.0, 1.82, 0.0), Vector3(0.45, 3.5, 3.8), _mat_dark_steel, 1)
	var eg_sp := _add_prop("ExtractGateSp", PROP_GATE, Vector3(246.0, 1.82, 0.0), 0.0065)
	if eg_sp != null:
		eg_sp.rotation_degrees.y = -74.0
		eg_sp.reparent(_extract_gate, true)
	for c3: Node in _extract_gate.get_children():
		if c3 is MeshInstance3D:
			(c3 as MeshInstance3D).visible = false

	# Zone 7: Timed Extraction Pier -> Recovery Van (X = 248..282 m).
	_add_transition_plate("SternToPierPlate", 248.0, 0.08, 4.05)
	_add_box("ExtractPierA", Vector3(254.5, -0.5, 0.0), Vector3(13.0, 1.0, 4.0), _mat_concrete)
	for px4: float in [249.5, 259.5]:
		_add_box("ExtractPierAPiling", Vector3(px4, -2.4, 0.0), Vector3(1.1, 3.2, 2.8), _mat_concrete, 0)
	_add_crane_load("CraneLoad3", 255.0, 2.24, 2.8, 2.1, 2.2)
	# Gap 261..265.2 (4.2 m)
	_add_box("ExtractPierB", Vector3(273.6, -0.5, 0.0), Vector3(16.8, 1.0, 4.0), _mat_concrete)
	for px5: float in [266.8, 273.6, 280.4]:
		_add_box("ExtractPierBPiling", Vector3(px5, -2.4, 0.0), Vector3(1.1, 3.2, 2.8), _mat_concrete, 0)
	# Grounded Layer 2 steel scaffolding tower shifted left of Crate 09 & Van.
	_add_sniper_tower("ExtractSniperCatwalk", 268.2, 2.225, 5.4, -4.0, 0.0)
	_add_box("RecoveryFrame", Vector3(273.0, 0.14, -0.35), Vector3(2.1, 0.28, 1.8), _mat_dark_steel, 0)
	_add_box("VanLampPost", Vector3(275.3, 1.55, -1.55), Vector3(0.14, 3.1, 0.14), _mat_dark_steel, 0)
	_add_prop("VanLamp", PROP_LAMP, Vector3(275.3, 2.75, -1.42), 0.0011)


func _build_interactables_and_crate_09() -> void:
	# Sealed Hero Prop: SINGLE CRATE 09 instance resized to ~41% of Jashu's standing height (0.70 m tall x 1.17 m wide).
	_crate_09_root = _build_crate_09_visual("Crate09Hero", Vector3(199.5, 0.36, -0.15))
	_crate_09_world_parent = interactables_root

	# Supply Chests with persistent pickup IDs (total L01 coins = 60 main + 50 risk + 40 cache = 150).
	_spawn_supply_chest("SupplyChestBarge", Vector3(90.5, 0.45, 0.0), 12, 35, 40, "s1_l01_cache_01")
	_spawn_supply_chest("SupplyChestHold", Vector3(208.0, 0.45, 0.0), 12, 50, 0, "s1_l01_hold_supplies")

	# Modern Port Safety Relay Checkpoint backed by KeeperFlameStatue + CheckpointManager (D14).
	_port_relay = KeeperFlameStatue.new()
	_port_relay.name = "PortSafetyRelay"
	_port_relay.level_id = 1
	_port_relay.checkpoint_id = "l01_barge_entry"
	_port_relay.skin = KeeperFlameStatue.CheckpointSkin.PORT_RELAY
	_port_relay.position = Vector3(87.5, 0.10, -0.55)
	_port_relay.respawn_offset = Vector3(-1.2, 0.5, 0.0)
	_port_relay.safe_facing = 1
	_port_relay.hud_label_override = "CHECKPOINT ACTIVATED"
	interactables_root.add_child(_port_relay)

	# Visible main-route Expedition Coin trail (6 x 10 = 60 coins; lowered under raised crane loads).
	var main_pts: Array[Vector3] = [
		Vector3(12.0, 0.95, 0.0),
		Vector3(16.0, 0.95, 0.0),
		Vector3(20.0, 0.95, 0.0),
		Vector3(43.0, 0.72, 0.0),
		Vector3(47.0, 0.72, 0.0),
		Vector3(51.0, 0.72, 0.0),
	]
	for mi: int in main_pts.size():
		_spawn_coin("CoinMain_%02d" % (mi + 1), "s1_l01_main_%02d" % (mi + 1), main_pts[mi], 10)
	# Optional risky crane & wall-run Expedition Coin line (5 x 10 = 50 coins; clear of container sprite).
	var risk_pts: Array[Vector3] = [
		Vector3(45.5, 3.72, 0.0),
		Vector3(48.5, 3.72, 0.0),
		Vector3(57.5, 3.25, 0.0),
		Vector3(60.5, 3.25, 0.0),
		Vector3(63.5, 3.25, 0.0),
	]
	for ri: int in risk_pts.size():
		_spawn_coin("CoinRisk_%02d" % (ri + 1), "s1_l01_risk_%02d" % (ri + 1), risk_pts[ri], 10)

	# Extraction Van trigger.
	var van := LevelExitVan.new()
	van.name = "RecoveryVan"
	van.position = Vector3(277.5, 1.1, 0.0)
	var v_cs := CollisionShape3D.new()
	var v_sh := BoxShape3D.new()
	v_sh.size = Vector3(3.6, 2.4, 2.6)
	v_cs.shape = v_sh
	van.add_child(v_cs)
	_add_prop("EscapeVanSprite", PROP_VAN, Vector3(277.5, 1.18, -0.25), 0.00585)
	van.validator = func(_p: JashuPlayer, notify_reject: bool) -> bool:
		if not extraction_started or level_completed:
			return false
		var crate_near: bool = is_carrying_crate_09() or (_crate_09_root != null and _crate_09_root.global_position.distance_to(van.global_position) <= 6.0)
		if not crate_near:
			if notify_reject:
				_show_crate_warning("Retrieve Crate 09 before leaving Pier Nine!")
			return false
		return true
	van.exit_reached.connect(func(_p: JashuPlayer) -> void:
		if extraction_started and not level_completed:
			load_crate_09_into_van()
			complete_level()
	)
	interactables_root.add_child(van)


func _build_crate_09_visual(node_name: String, pos: Vector3) -> Node3D:
	var grp := StaticBody3D.new()
	grp.name = node_name
	grp.position = pos
	grp.collision_layer = 0
	grp.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	# Proportional two-handed carry size: 0.70 m tall (41% of Jashu 1.72 m) x 1.17 m wide.
	bsh.size = Vector3(1.17, 0.70, 0.65)
	cs.shape = bsh
	grp.add_child(cs)
	var sp := Sprite3D.new()
	sp.name = "IronBoxSprite"
	if ResourceLoader.exists(PROP_CRATE_09):
		sp.texture = load(PROP_CRATE_09) as Texture2D
	sp.pixel_size = 0.00188
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	grp.add_child(sp)
	var plate := Label3D.new()
	plate.name = "Crate09Plate"
	plate.text = "CRATE 09"
	plate.font_size = 20
	plate.pixel_size = 0.0020
	plate.position = Vector3(-0.14, 0.06, 0.09)
	plate.rotation_degrees = Vector3(0.0, 16.0, -3.0)
	plate.modulate = Color(0.96, 0.94, 0.86, 1.0)
	plate.outline_size = 5
	plate.outline_modulate = Color(0.03, 0.04, 0.06, 1.0)
	grp.add_child(plate)
	var beacon := Label3D.new()
	beacon.name = "Crate09Beacon"
	beacon.text = "▼ CRATE 09"
	beacon.font_size = 24
	beacon.pixel_size = 0.0046
	beacon.position = Vector3(0.0, 0.85, 0.12)
	EclipseAAATheme.style_label_3d(beacon, false, Color(1.0, 0.86, 0.36, 0.96))
	beacon.visible = false
	grp.add_child(beacon)
	_crate_beacon = beacon
	interactables_root.add_child(grp)
	return grp


func _spawn_coin(n: String, pid: String, pos: Vector3, value: int) -> void:
	var coin := CoinPickup.new()
	coin.name = n
	coin.pickup_id = pid
	coin.coin_value = value
	coin.position = pos
	interactables_root.add_child(coin)


func _spawn_supply_chest(n: String, pos: Vector3, ammo: int, heal: int, coins: int = 0, pid: String = "") -> void:
	var c := LootChest.new()
	c.name = n
	c.position = pos
	c.pickup_id = pid
	c.gold_reward = coins
	c.ammo_reward = ammo
	c.heal_reward = heal
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(1.4, 1.4, 2.0)
	cs.shape = s
	c.add_child(cs)
	interactables_root.add_child(c)


func _build_hold_worker() -> void:
	var sp := AnimatedSprite3D.new()
	sp.name = "HoldWorker"
	sp.position = Vector3(187.5, 1.04, -0.35)
	sp.pixel_size = 0.008
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.modulate = Color.WHITE
	var sf := SpriteFrames.new()
	if ResourceLoader.exists(WORKER_SHEET) and FileAccess.file_exists(WORKER_META):
		var tex: Texture2D = load(WORKER_SHEET) as Texture2D
		var f: FileAccess = FileAccess.open(WORKER_META, FileAccess.READ)
		var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
		if f != null:
			f.close()
		if typeof(parsed) == TYPE_DICTIONARY and tex != null:
			var cell: int = int((parsed as Dictionary).get("cell_size", 256))
			var arr: Array = (parsed as Dictionary).get("animations", {}).get("idle", {}).get("frames", [])
			sf.add_animation(&"idle")
			sf.set_animation_speed(&"idle", 4.0)
			sf.set_animation_loop(&"idle", true)
			for coord: Variant in arr:
				var c: Array = coord
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(int(c[0]) * cell, int(c[1]) * cell, cell, cell)
				sf.add_frame(&"idle", at)
	sp.sprite_frames = sf
	if sf.has_animation(&"idle"):
		sp.play(&"idle")
	npcs_root.add_child(sp)
	_hold_worker_sprite = sp


func _spawn_combat_1_guards() -> void:
	combat1_remaining = COMBAT1_IDS.size()
	var s1: SmugglerMelee = SMUGGLER_SCENE.instantiate() as SmugglerMelee
	s1.name = "Guard_Barge1"
	s1.set_meta(&"enemy_id", COMBAT1_IDS[0])
	s1.position = Vector3(102.0, 0.12, 0.0)
	s1.max_hp = 80
	enemies_root.add_child(s1)
	s1.defeated.connect(func(_g: int, _a: int) -> void: register_combat1_enemy_down(COMBAT1_IDS[0]))
	_combat1_enemies.append(s1)

	var f1: KnifeFlanker = FLANKER_SCENE.instantiate() as KnifeFlanker
	f1.name = "Flanker_Barge1"
	f1.set_meta(&"enemy_id", COMBAT1_IDS[1])
	f1.position = Vector3(110.0, 0.12, 0.0)
	f1.max_hp = 70
	enemies_root.add_child(f1)
	f1.defeated.connect(func(_g: int, _a: int) -> void: register_combat1_enemy_down(COMBAT1_IDS[1]))
	_combat1_enemies.append(f1)

	var s2: SmugglerMelee = SMUGGLER_SCENE.instantiate() as SmugglerMelee
	s2.name = "Guard_Barge2"
	s2.set_meta(&"enemy_id", COMBAT1_IDS[2])
	s2.position = Vector3(119.0, 0.12, 0.0)
	s2.max_hp = 85
	enemies_root.add_child(s2)
	s2.defeated.connect(func(_g: int, _a: int) -> void: register_combat1_enemy_down(COMBAT1_IDS[2]))
	_combat1_enemies.append(s2)

	var r1: IronWingRifle = RIFLE_SCENE.instantiate() as IronWingRifle
	r1.name = "Sniper_Barge1"
	r1.set_meta(&"enemy_id", COMBAT1_IDS[3])
	r1.position = Vector3(113.0, 2.30, -4.0)
	enemies_root.add_child(r1)
	r1.defeated.connect(func(_g: int, _a: int) -> void: register_combat1_enemy_down(COMBAT1_IDS[3]))
	_combat1_enemies.append(r1)


func get_combat1_remaining_count() -> int:
	var rem: int = 0
	for eid: String in COMBAT1_IDS:
		if not GameManager.is_enemy_defeated(eid):
			rem += 1
	return rem


func register_combat1_enemy_down(enemy_id: String) -> void:
	if not GameManager.record_enemy_defeated(enemy_id):
		return
	_refresh_combat1_state()


func _on_combat1_enemy_down() -> void:
	for eid: String in COMBAT1_IDS:
		if GameManager.record_enemy_defeated(eid):
			break
	_refresh_combat1_state()


func _refresh_combat1_state() -> void:
	combat1_remaining = get_combat1_remaining_count()
	var done_cnt: int = COMBAT1_IDS.size() - combat1_remaining
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "DEFEAT BARGE SECURITY (%d/%d)" % [done_cnt, COMBAT1_IDS.size()])
	if combat1_remaining == 0 and not combat1_cleared:
		combat1_cleared = true
		GameManager.record_gate_opened("deck_combat_gate")
		if _deck_combat_gate != null:
			_deck_combat_gate.collision_layer = 0
			var tw: Tween = create_tween()
			tw.tween_property(_deck_combat_gate, "position:y", 6.2, 0.8).set_trans(Tween.TRANS_CUBIC)
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "PUSH EAST — ALARM INCOMING")


func start_barge_chase() -> void:
	if chase_started:
		return
	chase_started = true
	AudioManager.set_harbor_alarm(true)
	_set_combat_music(true)
	DialogueManager.show_line("Jashu", "Alarm is loud! Guards are closing in. Reach the cargo hold!", VO_DIR + "S1_L01_ALARM_CHASE.ogg", "pill")
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "OUTRUN PURSUIT TO CARGO HOLD")
	# Spawn 2 aggressive chasing guards during the alarm sprint.
	var p1: KnifeFlanker = FLANKER_SCENE.instantiate() as KnifeFlanker
	p1.name = "Chaser_1"
	p1.position = Vector3(133.0, 0.12, 0.0)
	p1.aggro_range = 42.0
	enemies_root.add_child(p1)
	var p2: SmugglerMelee = SMUGGLER_SCENE.instantiate() as SmugglerMelee
	p2.name = "Chaser_2"
	# Spawn on solid ChaseDeckC (never on breakaway UnstableCatwalk_1).
	p2.position = Vector3(169.5, 0.12, 0.0)
	p2.aggro_range = 28.0
	enemies_root.add_child(p2)


func _spawn_final_guards() -> void:
	final_remaining = FINAL_IDS.size()
	var chief: IronWingShield = SHIELD_SCENE.instantiate() as IronWingShield
	chief.name = "BargeSecurityChief"
	chief.set_meta(&"enemy_id", FINAL_IDS[0])
	chief.position = Vector3(231.0, 0.12, 0.0)
	chief.max_hp = 180
	chief.max_posture = 95
	chief.attack_damage = 18
	chief.force_red_first = true
	enemies_root.add_child(chief)
	chief.defeated.connect(func(_g: int, _a: int) -> void: register_final_enemy_down(FINAL_IDS[0]))
	_chief_enemy = chief
	_final_enemies.append(chief)

	var flk: KnifeFlanker = FLANKER_SCENE.instantiate() as KnifeFlanker
	flk.name = "ChiefEscortFlanker"
	flk.set_meta(&"enemy_id", FINAL_IDS[1])
	flk.position = Vector3(239.0, 0.12, 0.0)
	flk.max_hp = 80
	enemies_root.add_child(flk)
	flk.defeated.connect(func(_g: int, _a: int) -> void: register_final_enemy_down(FINAL_IDS[1]))
	_final_enemies.append(flk)


func get_final_remaining_count() -> int:
	var rem: int = 0
	for eid: String in FINAL_IDS:
		if not GameManager.is_enemy_defeated(eid):
			rem += 1
	return rem


func register_final_enemy_down(enemy_id: String) -> void:
	if not GameManager.record_enemy_defeated(enemy_id):
		return
	_refresh_final_state()


func _on_final_enemy_down() -> void:
	for eid: String in FINAL_IDS:
		if GameManager.record_enemy_defeated(eid):
			break
	_refresh_final_state()


func _refresh_final_state() -> void:
	final_remaining = get_final_remaining_count()
	if final_remaining == 0 and not final_combat_cleared:
		final_combat_cleared = true
		hud.hide_boss_bar()
		start_timed_extraction()


func start_timed_extraction() -> void:
	if extraction_started:
		return
	extraction_started = true
	active_timer_mode = &"extract"
	extract_time_remaining = EXTRACT_TIMER_SEC
	if _extract_gate != null:
		GameManager.record_gate_opened("extract_gate")
		_extract_gate.collision_layer = 0
		var tw: Tween = create_tween()
		tw.tween_property(_extract_gate, "position:y", 6.2, 0.7).set_trans(Tween.TRANS_CUBIC)
	# Never teleport Crate 09! Leave the single unique instance exactly where Jashu dropped it.
	if not is_carrying_crate_09() and not crate_09_loaded_in_van:
		AudioManager.set_harbor_alarm(true)
		_set_combat_music(true)
		var extract_clear_vo: String = DialogueManager.resolve_vo_path("Dr. Tariq", "Stern deck is clear! Grab Crate 09 and get to the van!")
		if extract_clear_vo.is_empty():
			extract_clear_vo = VO_DIR + "S1_L01_EXTRACT_GO.ogg"
		DialogueManager.show_line("Dr. Tariq", "Stern deck is clear! Grab Crate 09 and get to the van!", extract_clear_vo, "pill")
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "RETRIEVE CRATE 09 & EXIT (2:15)")
	else:
		AudioManager.set_harbor_alarm(true)
		_set_combat_music(true)
		var extract_strapped_vo: String = DialogueManager.resolve_vo_path("Dr. Tariq", "Crate 09 is strapped! Sprint to the van before the dock locks!")
		if extract_strapped_vo.is_empty():
			extract_strapped_vo = VO_DIR + "S1_L01_EXTRACT_GO.ogg"
		DialogueManager.show_line("Dr. Tariq", "Crate 09 is strapped! Sprint to the van before the dock locks!", extract_strapped_vo, "pill")
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "EXTRACT TO VAN (2:15)")
	_checkpoint_pos = Vector3(244.0, 0.6, 0.0)
	CheckpointManager.activate_checkpoint(1, "l01_stern_extract", _checkpoint_pos, 1, "EXTRACTION CHECKPOINT", false)

	# Spawn final extraction interceptors!
	var ext_g: SmugglerMelee = SMUGGLER_SCENE.instantiate() as SmugglerMelee
	ext_g.name = "ExtractGuard"
	ext_g.position = Vector3(268.0, 0.05, 0.0)
	ext_g.aggro_range = 20.0
	enemies_root.add_child(ext_g)
	var ext_r: IronWingRifle = RIFLE_SCENE.instantiate() as IronWingRifle
	ext_r.name = "ExtractSniper"
	ext_r.position = Vector3(268.2, 2.30, -4.0)
	enemies_root.add_child(ext_r)


func _build_zone_lights() -> void:
	var pts: Array[Dictionary] = [
		{"pos": Vector3(12.0, 3.8, 1.8), "col": Color(1.0, 0.78, 0.48), "e": 2.1},
		{"pos": Vector3(47.0, 4.0, 1.8), "col": Color(1.0, 0.78, 0.50), "e": 2.2},
		{"pos": Vector3(76.0, 4.0, 2.0), "col": Color(1.0, 0.78, 0.50), "e": 2.2},
		{"pos": Vector3(105.0, 4.2, 2.0), "col": Color(1.0, 0.78, 0.50), "e": 2.4},
		{"pos": Vector3(130.0, 4.1, 2.0), "col": Color(1.0, 0.76, 0.48), "e": 2.3},
		{"pos": Vector3(156.0, 4.0, 2.0), "col": Color(1.0, 0.72, 0.45), "e": 2.2},
		{"pos": Vector3(178.0, 4.0, 2.0), "col": Color(1.0, 0.74, 0.44), "e": 2.3},
		{"pos": Vector3(199.5, 3.6, 1.6), "col": Color(1.0, 0.74, 0.36), "e": 2.9, "hold": true},
		{"pos": Vector3(232.0, 4.2, 2.0), "col": Color(1.0, 0.76, 0.48), "e": 2.5},
		{"pos": Vector3(254.0, 4.0, 2.0), "col": Color(0.96, 0.84, 0.64), "e": 2.4},
		{"pos": Vector3(275.0, 3.5, 2.2), "col": Color(0.90, 0.94, 1.0), "e": 2.6},
	]
	for p: Dictionary in pts:
		var l := OmniLight3D.new()
		l.position = p["pos"]
		l.light_color = p["col"]
		l.light_energy = float(p["e"])
		l.omni_range = 20.0
		l.shadow_enabled = false
		add_child(l)
		_zone_lights.append(l)
		if bool(p.get("hold", false)):
			_hold_lamp = l
	_alarm_light = OmniLight3D.new()
	_alarm_light.light_color = Color(1.0, 0.16, 0.12)
	_alarm_light.omni_range = 20.0
	_alarm_light.light_energy = 2.6
	_alarm_light.visible = false
	add_child(_alarm_light)
	_cull_lights_to_cap(4)


func _build_rain() -> void:
	var img := Image.create(4, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		var vf: float = pow(sin(float(y) / 31.0 * PI), 1.35)
		for x: int in 4:
			img.set_pixel(x, y, Color(0.76, 0.86, 0.98, clampf(vf * sin((float(x) + 0.5) / 4.0 * PI) * 0.52, 0.0, 1.0)))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = ImageTexture.create_from_image(img)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.028, 1.2)
	qm.material = mat
	var rain := CPUParticles3D.new()
	rain.mesh = qm
	rain.amount = 160
	rain.lifetime = 0.7
	rain.preprocess = 1.0
	rain.local_coords = false
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(14.0, 0.5, 2.0)
	rain.particle_flag_align_y = true
	rain.direction = Vector3(-0.26, -1.0, 0.0)
	rain.spread = 2.0
	rain.gravity = Vector3.ZERO
	rain.initial_velocity_min = 17.0
	rain.initial_velocity_max = 21.0
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	_rain_particles = rain


func _start_opening_comic() -> void:
	_opening_comic_active = true
	var ols_cm: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_cm != null:
		ols_cm.call(&"set_pause_reason", "comic", true)
	player.set_physics_process(false)
	_comic_layer = CanvasLayer.new()
	_comic_layer.name = "OpeningComicLayer"
	_comic_layer.layer = 40
	add_child(_comic_layer)
	_opening_comic = COMIC_PLAYER_SCENE.instantiate() as ComicSequencePlayer
	_comic_layer.add_child(_opening_comic)
	_opening_comic.sequence_finished.connect(_on_opening_comic_finished)
	_opening_comic.load_sequence(L01_OPENING_JSON, {
		"sequence_type": "opening",
		"final_cta_text": "START MISSION",
		"auto_play": true,
		"replay_mode": true,
	})


func _on_opening_comic_finished(_seq_type: String, _completed: bool) -> void:
	if not _opening_comic_active:
		return
	_opening_comic_active = false
	var ols_cm2: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_cm2 != null:
		ols_cm2.call(&"set_pause_reason", "comic", false)
	if _comic_layer != null and is_instance_valid(_comic_layer):
		_comic_layer.queue_free()
		_comic_layer = null
		_opening_comic = null
	player.set_physics_process(true)
	AudioManager.set_rain_ambience(true)
	AudioManager.play_music(AudioManager.MUSIC_L1_EXPLORE, 0.8)


func skip_opening_comic() -> void:
	if _opening_comic != null and is_instance_valid(_opening_comic):
		_opening_comic.skip_sequence()
	else:
		_on_opening_comic_finished("opening", false)


func is_opening_comic_active() -> bool:
	return _opening_comic_active


func _get_interact_label() -> String:
	if hud != null and hud.has_method(&"is_touch_hud_active") and bool(hud.call(&"is_touch_hud_active")):
		return "TAP"
	if InputMap.has_action(&"interact"):
		for ev: InputEvent in InputMap.action_get_events(&"interact"):
			if ev is InputEventKey:
				var ke: InputEventKey = ev
				var kcode: Key = ke.physical_keycode if ke.physical_keycode != KEY_NONE else ke.keycode
				if kcode != KEY_NONE:
					return OS.get_keycode_string(kcode).to_upper()
	return "E"


func _show_crate_warning(msg: String) -> void:
	_crate_drop_warning_text = msg
	_crate_drop_warning_timer = 2.0
	player.set_external_prompt(msg)


func _refresh_contextual_prompt() -> void:
	var px: float = player.global_position.x
	var key_lbl: String = _get_interact_label()
	var pid: StringName = &""
	var txt: String = ""
	if player.is_carrying_item():
		pid = &"drop_crate"
		txt = "PRESS [%s] — PUT DOWN CRATE 09" % key_lbl if key_lbl != "TAP" else "TAP — PUT DOWN CRATE 09"
	elif not hold_worker_spoken and absf(px - 187.5) <= 3.6:
		pid = &"hold_worker"
		txt = "[%s] TALK TO HOLD WORKER" % key_lbl
	elif knocks_triggered and not seal_inspected and absf(px - 199.5) <= 4.2:
		pid = &"check_seal"
		txt = "[%s] CHECK CRATE 09 SEAL" % key_lbl
	elif seal_inspected and not crate_09_loaded_in_van and _crate_09_root != null and absf(px - _crate_09_root.global_position.x) <= 3.4:
		pid = &"pickup_crate"
		txt = "[%s] PICK UP CRATE 09" % key_lbl
	_active_prompt_id = pid
	if _crate_drop_warning_timer > 0.0 and not _crate_drop_warning_text.is_empty():
		interact_btn.visible = true
		interact_btn.text = _crate_drop_warning_text if pid == &"" else (txt + "  •  " + _crate_drop_warning_text)
	else:
		interact_btn.visible = (pid != &"")
		interact_btn.text = txt


func is_carrying_crate_09() -> bool:
	return player != null and player.is_carrying_item() and player.get_carried_item() == _crate_09_root


func get_crate_09_world_pos() -> Vector3:
	return _crate_09_root.global_position if _crate_09_root != null and is_instance_valid(_crate_09_root) else Vector3.ZERO


func pickup_crate_09() -> bool:
	if not seal_inspected or crate_09_loaded_in_van or _crate_09_root == null or player.is_carrying_item():
		return false
	if _knock_tween != null and _knock_tween.is_valid():
		_knock_tween.kill()
		_knock_tween = null
	if player.attach_carry_item(_crate_09_root):
		crate_09_picked_up = true
		if not final_combat_cleared and not _crate_tutorial_shown:
			_crate_tutorial_shown = true
			DialogueManager.show_line("Jashu", "I can't fight with this in my hands. I need to put it down.", "", "pill")
			var key_lbl: String = _get_interact_label()
			player.set_external_prompt("PRESS [%s] — PUT DOWN CRATE 09" % key_lbl if key_lbl != "TAP" else "TAP — PUT DOWN CRATE 09")
		GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "CARRY CRATE 09 TO THE VAN" if extraction_started else "PUT DOWN CRATE BEFORE COMBAT")
		return true
	return false


func set_down_crate_09() -> bool:
	if not is_carrying_crate_09() or _crate_09_root == null:
		return false
	var drop_world_pos: Vector3 = _crate_09_root.global_position
	if not player.is_on_floor():
		_show_crate_warning("Cannot drop mid-air — stand on solid floor.")
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ray_from: Vector3 = Vector3(drop_world_pos.x, maxf(drop_world_pos.y, player.global_position.y) + 0.6, 0.0)
	var ray_to: Vector3 = Vector3(drop_world_pos.x, player.global_position.y - 1.2, 0.0)
	var q := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
	q.exclude = [player.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		_show_crate_warning("Unsafe spot — move away from gap to drop Crate 09.")
		return false
	var floor_y: float = (hit.get("position", player.global_position) as Vector3).y
	if _knock_tween != null and _knock_tween.is_valid():
		_knock_tween.kill()
		_knock_tween = null
	var item: Node3D = player.detach_carry_item()
	if item != null and _crate_09_world_parent != null:
		# Save exact carried world X position, restore onto the solid floor directly underneath (zero secret teleport!).
		item.reparent(_crate_09_world_parent, true)
		item.global_position = Vector3(drop_world_pos.x, floor_y + 0.35, -0.15)
		item.rotation = Vector3.ZERO
	_crate_drop_warning_timer = 0.0
	_crate_drop_warning_text = ""
	return true


func load_crate_09_into_van() -> void:
	if crate_09_loaded_in_van or _crate_09_root == null:
		return
	if _knock_tween != null and _knock_tween.is_valid():
		_knock_tween.kill()
		_knock_tween = null
	if is_carrying_crate_09():
		player.detach_carry_item()
	if _crate_09_root.get_parent() != _crate_09_world_parent and _crate_09_world_parent != null:
		_crate_09_root.reparent(_crate_09_world_parent, true)
	_crate_09_root.visible = true
	_crate_09_root.rotation = Vector3.ZERO
	_crate_09_root.global_position = Vector3(273.0, 0.63, -0.25)
	crate_09_loaded_in_van = true


func trigger_active_interaction() -> void:
	if _active_prompt_id == &"hold_worker":
		hold_worker_spoken = true
		DialogueManager.show_line("Hold Worker", "I heard something from inside. Three slow knocks. Stay back.", VO_DIR + "S1_L01_WORKER_HOLD.ogg", "pill")
	elif _active_prompt_id == &"check_seal":
		inspect_crate_09_seal()
	elif _active_prompt_id == &"pickup_crate":
		pickup_crate_09()
	elif _active_prompt_id == &"drop_crate":
		set_down_crate_09()


func trigger_crate_09_knocks() -> void:
	if knocks_triggered:
		return
	knocks_triggered = true
	knock_count_played = 3
	AudioManager.stop_music(0.4)
	AudioManager.play_sfx(&"crate_knock_three", 0.0, 3.0)
	player.add_trauma(0.20)
	if _crate_09_root != null:
		var bx: float = _crate_09_root.position.x
		if _knock_tween != null and _knock_tween.is_valid():
			_knock_tween.kill()
		var tw: Tween = create_tween()
		_knock_tween = tw
		for ki: int in 3:
			tw.tween_interval(0.08 if ki == 0 else 0.72)
			tw.tween_property(_crate_09_root, "position:x", bx + 0.055, 0.04)
			tw.tween_property(_crate_09_root, "position:x", bx - 0.045, 0.04)
			tw.tween_property(_crate_09_root, "position:x", bx, 0.05)
			if _hold_lamp != null:
				tw.parallel().tween_property(_hold_lamp, "light_energy", 1.1, 0.05)
				tw.tween_property(_hold_lamp, "light_energy", 2.9, 0.09)
	DialogueManager.show_line("Jashu", "Wait. Three knocks. From inside the sealed box.", VO_DIR + "S1_L01_JASHU_KNOCK.ogg", "pill")
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "CHECK CRATE 09 SEAL (DO NOT OPEN)")


func inspect_crate_09_seal() -> void:
	if not knocks_triggered or seal_inspected:
		return
	seal_inspected = true
	var seq: Array[Dictionary] = [
		{
			"speaker": "Jashu",
			"line": "No lid hinge. No crack. I am not opening this.",
			"vo": VO_DIR + "S1_L01_JASHU_SEAL.ogg",
			"mode": "pill",
		},
		{
			"speaker": "Dr. Tariq",
			"line": "Do not break the seal, no matter what you hear. Move it to the Cairo truck.",
			"vo": VO_DIR + "S1_L01_TARIQ_CALL2.ogg",
			"mode": "card",
		},
	]
	dialogue.show_sequence(seq)
	if _hold_exit_gate != null:
		GameManager.record_gate_opened("hold_exit_gate")
		_hold_exit_gate.collision_layer = 0
		var tw: Tween = create_tween()
		tw.tween_property(_hold_exit_gate, "position:y", 6.2, 0.7).set_trans(Tween.TRANS_CUBIC)
	GameManager.set_level_info(1, 1, "RAIN ON PIER NINE", "CLEAR THE STERN DECK")


func get_active_prompt_text() -> String:
	return interact_btn.text if interact_btn != null and interact_btn.visible else ""


func _on_water_or_timer_fail(tip: String) -> void:
	if _death_shown or level_completed:
		return
	timer_failures += 1
	var rem_lives: int = GameManager.consume_life()
	if rem_lives <= 0:
		_death_shown = true
		GameManager.last_death_tip = tip
		var ds: DeathScreen = DEATH_SCENE.instantiate() as DeathScreen
		add_child(ds)
		ds.configure_for_lives(0, GameManager.MAX_LIVES, Callable(self, "respawn_at_active_checkpoint"))
		return
	GameManager.unlock_death_lock()
	player.global_position = _checkpoint_pos
	player.velocity = Vector3.ZERO
	player.hp = player.max_hp
	player.health_changed.emit(player.hp, player.max_hp)
	if not is_carrying_crate_09() and not crate_09_loaded_in_van and _crate_09_root != null and _crate_09_root.global_position.y < -4.0:
		_crate_09_root.global_position = _checkpoint_pos + Vector3(0.75, -0.24, -0.15)
	if _trap_controller != null:
		_trap_controller.reset_all()
	player.set_external_prompt("%s  •  LIVES: %d/%d" % [tip, rem_lives, GameManager.MAX_LIVES])
	if active_timer_mode == &"dock":
		dock_time_remaining = DOCK_TIMER_SEC
	elif active_timer_mode == &"extract":
		extract_time_remaining = EXTRACT_TIMER_SEC


func _on_player_died(killer_tip: String) -> void:
	if _death_shown or level_completed:
		return
	_death_shown = true
	var rem_lives: int = GameManager.consume_life()
	var ols_d: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_d != null:
		ols_d.call(&"notify_player_death", 1)
		ols_d.call(&"set_pause_reason", "death_screen", true)
	GameManager.last_death_tip = killer_tip
	var ds: DeathScreen = DEATH_SCENE.instantiate() as DeathScreen
	add_child(ds)
	ds.configure_for_lives(rem_lives, GameManager.MAX_LIVES, Callable(self, "respawn_at_active_checkpoint"))


func respawn_at_active_checkpoint() -> void:
	if _trap_controller != null:
		_trap_controller.reset_all()
	var cp_info: Dictionary = CheckpointManager.get_latest_spawn(1, _checkpoint_pos, 1)
	var spawn_pos: Vector3 = cp_info["pos"] as Vector3
	if player != null and is_instance_valid(player):
		if player.has_method(&"revive_at_position") and player._is_dead:
			player.call(&"revive_at_position", spawn_pos, player.max_hp, int(cp_info.get("facing", 1)))
		else:
			player.global_position = spawn_pos
			player.velocity = Vector3.ZERO
			player.facing = int(cp_info.get("facing", 1))
			player.hp = player.max_hp
			player.health_changed.emit(player.hp, player.max_hp)
	if not is_carrying_crate_09() and not crate_09_loaded_in_van and _crate_09_root != null and _crate_09_root.global_position.y < -4.0:
		_crate_09_root.global_position = spawn_pos + Vector3(0.75, -0.24, -0.15)
	if (combat1_cleared or GameManager.is_gate_opened("deck_combat_gate")) and _deck_combat_gate != null:
		_deck_combat_gate.collision_layer = 0
		_deck_combat_gate.position.y = 6.2
	if (seal_inspected or GameManager.is_gate_opened("hold_exit_gate")) and _hold_exit_gate != null:
		_hold_exit_gate.collision_layer = 0
		_hold_exit_gate.position.y = 6.2
	if (extraction_started or GameManager.is_gate_opened("extract_gate")) and _extract_gate != null:
		_extract_gate.collision_layer = 0
		_extract_gate.position.y = 6.2
	_death_shown = false
	GameManager.unlock_death_lock()
	var ols_r: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_r != null:
		ols_r.call(&"notify_checkpoint_respawn", 1)
	player.set_external_prompt("RESPAWNED  •  LIVES: %d/%d" % [GameManager.lives, GameManager.MAX_LIVES])


func complete_level() -> void:
	if level_completed:
		return
	level_completed = true
	extraction_started = false
	active_timer_mode = &""
	timer_pill.visible = false
	interact_btn.visible = false
	CheckpointManager.clear_level_checkpoints(1, false)
	AudioManager.set_harbor_alarm(false)
	AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
	SaveManager.record_level_complete(1, 1, maxi(0, player.gold - SaveManager.get_coins()) if player != null else 0, int(SaveManager.current_data.get("scarab_shards", 0)), GameManager.current_mind_lie_ids, "S" if timer_failures == 0 else "A")
	var ols_c: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols_c != null:
		ols_c.call(&"notify_level_completed", 1, false)
	SaveManager.current_data["current_level"] = 2
	SaveManager.current_data["reboot_resume_scene"] = NEXT_LEVEL_SCENE
	SaveManager.save_game(SaveManager.current_data)

	var tw: Tween = create_tween()
	tw.tween_property(fade_rect, "color:a", 0.88, 0.75)
	_build_ending_card()
	DialogueManager.show_line(
		"Narrator",
		"Crate 09 left Pier Nine still sealed. By morning, it would reach Cairo Museum. " + FINAL_QUESTION,
		VO_DIR + "S1_L01_NARRATOR_END.ogg",
		"pill"
	)


func _build_ending_card() -> void:
	if _ending_overlay != null:
		return
	var built: Dictionary = EgyptianTempleUI.build_ending_card($PilotUI, "PilotEndingCard", {
		"title": "LEVEL 01 COMPLETE",
		"subtitle": "RAIN ON PIER NINE  •  ALEXANDRIA HARBOR",
		"body": "Crate 09 is sealed and riding north toward Cairo Museum.\nNour will scan the outside. Nobody opened the box.",
		"question": FINAL_QUESTION,
		"replay_text": "REPLAY LEVEL 01",
		"next_text": "CONTINUE TO LEVEL 02",
		"upgrades_btn_name": "UpgradeBenchBtn",
		"menu_btn_name": "MenuBtn",
		"on_replay": func() -> void: GameManager.restart_level(),
		"on_next": _on_continue_next_level,
		"on_upgrades": func() -> void:
			if _upgrade_bench == null:
				_upgrade_bench = UPGRADE_BENCH_SCENE.instantiate() as UpgradeBenchUI
				$PilotUI.add_child(_upgrade_bench)
			_upgrade_bench.open_bench(player),
		"on_menu": func() -> void: TransitionManager.transition_to_scene(GameManager.TITLE_SCENE_PATH),
	})
	_ending_overlay = built["root"] as Control
	_next_level_btn = built["next_btn"] as Button


func _on_continue_next_level() -> void:
	if _advancing_to_next:
		return
	_advancing_to_next = true
	if _next_level_btn != null and is_instance_valid(_next_level_btn):
		_next_level_btn.disabled = true
	AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
	TransitionManager.transition_to_scene(NEXT_LEVEL_SCENE)
