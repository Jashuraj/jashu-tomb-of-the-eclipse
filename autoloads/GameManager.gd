extends Node
## Global game state, spoiler-free public titles, pause, scene routing, and level stats.

signal pause_changed(is_paused: bool)
signal level_changed(season: int, level: int, title: String, objective: String)
signal touch_hud_override_changed(forced_visible: bool)
signal active_power_changed(power_id: StringName)
signal mind_lie_broken(lie_id: String, total_broken: int)
signal lives_changed(new_lives: int, max_lives: int)

const MAX_LIVES: int = 3

const GAME_TITLE: String = "JASHU: TOMB OF THE ECLIPSE"
const TAGLINE: String = "Forty-seven days to break the curse."
const ANDROID_PACKAGE_ID: String = "com.jashuraj.tomboftheeclipse"
const WEB_EXPORT_TITLE: String = "Jashu: Tomb of the Eclipse — Play Free"

const TITLE_SCENE_PATH: String = "res://ui/title_screen.tscn"
const INTRO_SCENE_PATH: String = "res://ui/intro_sequence.tscn"
const TEST_ROOM_SCENE_PATH: String = "res://scenes/levels/test_room.tscn"
const LEVEL_1_SCENE_PATH: String = "res://scenes/levels/s1_l01_pier_nine.tscn"
const LEVEL_2_SCENE_PATH: String = "res://scenes/levels/s1_l02_cairo_museum.tscn"
const LEVEL_3_SCENE_PATH: String = "res://scenes/levels/s1_l03_viaduct_chase.tscn"
const LEVEL_4_SCENE_PATH: String = "res://scenes/levels/s1_l04_auction_ship.tscn"
const LEVEL_5_SCENE_PATH: String = "res://scenes/levels/s1_l05_bent_pyramid.tscn"
const LEVEL_6_SCENE_PATH: String = "res://scenes/levels/s1_l06_two_doors.tscn"
const LEVEL_7_SCENE_PATH: String = "res://scenes/levels/s1_l07_the_angle_breaks.tscn"
const LEVEL_8_SCENE_PATH: String = "res://scenes/levels/s1_l08_red_dust_workbench.tscn"
const LEVEL_9_SCENE_PATH: String = "res://scenes/levels/s1_l09_red_pyramid.tscn"
const LEVEL_10_SCENE_PATH: String = "res://scenes/levels/s1_l10_aswan_quarry.tscn"
const LEVEL_11_SCENE_PATH: String = "res://scenes/levels/s1_l11_pink_stone_echo.tscn"
const LEVEL_12_SCENE_PATH: String = "res://scenes/levels/s1_l12_barge_on_nile.tscn"
const LEVEL_13_SCENE_PATH: String = "res://scenes/levels/s1_l13_quarry_kiln.tscn"
const LEVEL_14_SCENE_PATH: String = "res://scenes/levels/s1_l14_granite_cage.tscn"
const LEVEL_15_SCENE_PATH: String = "res://scenes/levels/s1_l15_climb_to_mefkat.tscn"
const LEVEL_16_SCENE_PATH: String = "res://scenes/levels/s1_l16_forest_of_stones.tscn"
const LEVEL_17_SCENE_PATH: String = "res://scenes/levels/s1_l17_first_alphabet.tscn"
const LEVEL_18_SCENE_PATH: String = "res://scenes/levels/s1_l18_turquoise_cave.tscn"
const LEVEL_19_SCENE_PATH: String = "res://scenes/levels/s1_l19_broken_seal.tscn"
const LEVEL_20_SCENE_PATH: String = "res://scenes/levels/s1_l20_oath_stone.tscn"

## Public spoiler-free season titles ONLY.
const SEASON_TITLES: Dictionary = {
	1: "The Second Crown",
	2: "Forty-Seven Days",
	3: "Twelve Hours of Silence",
}

const LEVEL_SCENES: Dictionary = {
	1: LEVEL_1_SCENE_PATH,
	2: LEVEL_2_SCENE_PATH,
	3: LEVEL_3_SCENE_PATH,
	4: LEVEL_4_SCENE_PATH,
	5: LEVEL_5_SCENE_PATH,
	6: LEVEL_6_SCENE_PATH,
	7: LEVEL_7_SCENE_PATH,
	8: LEVEL_8_SCENE_PATH,
	9: LEVEL_9_SCENE_PATH,
	10: LEVEL_10_SCENE_PATH,
	11: LEVEL_11_SCENE_PATH,
	12: LEVEL_12_SCENE_PATH,
	13: LEVEL_13_SCENE_PATH,
	14: LEVEL_14_SCENE_PATH,
	15: LEVEL_15_SCENE_PATH,
	16: LEVEL_16_SCENE_PATH,
	17: LEVEL_17_SCENE_PATH,
	18: LEVEL_18_SCENE_PATH,
	19: LEVEL_19_SCENE_PATH,
	20: LEVEL_20_SCENE_PATH,
}

const REBOOT_LEVEL_SCENES: Dictionary = {
	1: "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn",
	2: "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn",
	3: "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn",
	4: "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn",
	5: "res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn",
	6: "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn",
	7: "res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn",
	8: "res://scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn",
	9: "res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn",
	10: "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn",
	11: "res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn",
	12: "res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn",
	13: "res://scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn",
	14: "res://scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn",
	15: "res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn",
	16: "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn",
}

const POWER_ORDER: Array[StringName] = [
	&"stone_recall",
	&"weight_shift",
]

var current_season: int = 1
var current_level: int = 0
var current_level_title: String = "TEST ROOM"
var current_objective: String = "TEST MOVEMENT, WALL-RUN, LANE HOP, AND PARRY"
var active_power: StringName = &"stone_recall"
var touch_hud_forced: bool = false
var checkpoint_scene_path: String = TEST_ROOM_SCENE_PATH
var checkpoint_position: Vector3 = Vector3.ZERO
var active_checkpoint_pos: Vector3 = Vector3.ZERO
var has_active_checkpoint: bool = false
var current_zone_index: int = 0
var defeated_enemy_ids: Array[String] = []
var opened_gate_ids: Array[String] = []
var lives: int = MAX_LIVES
var _life_death_lock: bool = false
var triggered_flags: Dictionary = {}
var last_death_tip: String = "Tip: Fire your pistol when a foe flashes red."
var pending_level_summary: Dictionary = {}
var current_mind_lies_broken: int = 0
var current_mind_lie_ids: Array[String] = []
var current_level_meta: Dictionary = {}
var current_gate_status: String = ""
var collected_evidence: Array[Dictionary] = []
var played_beat_ids: Dictionary = {}
var _hit_stop_token: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Engine.time_scale = 1.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func get_season_public_title(season: int) -> String:
	return str(SEASON_TITLES.get(season, "Unknown Season"))


func get_season_for_level(level_num: int) -> int:
	if level_num <= 20:
		return 1
	if level_num <= 40:
		return 2
	return 3


func should_show_exit_button() -> bool:
	return not OS.has_feature("web")


func set_paused(paused: bool) -> void:
	if get_tree().paused == paused:
		return
	get_tree().paused = paused
	pause_changed.emit(paused)


func toggle_pause() -> void:
	set_paused(not get_tree().paused)


func toggle_touch_hud_override() -> void:
	touch_hud_forced = not touch_hud_forced
	touch_hud_override_changed.emit(touch_hud_forced)


func set_active_power(power_id: StringName) -> void:
	if not POWER_ORDER.has(power_id):
		push_warning("GameManager: unknown power_id '%s'" % [power_id])
		return
	if active_power == power_id:
		return
	active_power = power_id
	active_power_changed.emit(active_power)


func cycle_power() -> void:
	var idx: int = POWER_ORDER.find(active_power)
	if idx < 0:
		idx = 0
	var next_idx: int = (idx + 1) % POWER_ORDER.size()
	set_active_power(POWER_ORDER[next_idx])


func set_level_info(season: int, level: int, title: String, objective: String) -> void:
	current_season = season
	current_level = level
	current_level_title = title
	current_objective = objective
	level_changed.emit(season, level, title, objective)


func set_checkpoint(scene_path: String, spawn_pos: Vector3) -> void:
	checkpoint_scene_path = scene_path
	checkpoint_position = spawn_pos
	active_checkpoint_pos = spawn_pos
	has_active_checkpoint = true


func reset_lives() -> void:
	lives = MAX_LIVES
	_life_death_lock = false
	lives_changed.emit(lives, MAX_LIVES)


func consume_life() -> int:
	if _life_death_lock:
		return lives
	_life_death_lock = true
	lives = maxi(0, lives - 1)
	lives_changed.emit(lives, MAX_LIVES)
	return lives


func unlock_death_lock() -> void:
	_life_death_lock = false


func record_enemy_defeated(enemy_id: String) -> bool:
	if enemy_id.is_empty() or defeated_enemy_ids.has(enemy_id):
		return false
	defeated_enemy_ids.append(enemy_id)
	return true


func is_enemy_defeated(enemy_id: String) -> bool:
	return not enemy_id.is_empty() and defeated_enemy_ids.has(enemy_id)


func record_gate_opened(gate_id: String) -> void:
	if not gate_id.is_empty() and not opened_gate_ids.has(gate_id):
		opened_gate_ids.append(gate_id)


func is_gate_opened(gate_id: String) -> bool:
	return not gate_id.is_empty() and opened_gate_ids.has(gate_id)


func _clear_checkpoints_for_scene(scene_path: String) -> void:
	var cp_mgr: Node = get_node_or_null("/root/CheckpointManager")
	if cp_mgr == null:
		return
	for lvl_k: Variant in REBOOT_LEVEL_SCENES.keys():
		if str(REBOOT_LEVEL_SCENES[lvl_k]) == scene_path:
			cp_mgr.call(&"clear_level_checkpoints", int(lvl_k), false)
			return
	for lvl_k: Variant in LEVEL_SCENES.keys():
		if str(LEVEL_SCENES[lvl_k]) == scene_path:
			cp_mgr.call(&"clear_level_checkpoints", int(lvl_k), false)
			return
	if current_level > 0:
		cp_mgr.call(&"clear_level_checkpoints", current_level, false)


func clear_level_run_state() -> void:
	active_checkpoint_pos = Vector3.ZERO
	checkpoint_position = Vector3.ZERO
	has_active_checkpoint = false
	current_zone_index = 0
	defeated_enemy_ids.clear()
	opened_gate_ids.clear()
	triggered_flags.clear()
	reset_lives()
	reset_level_mind_lies()
	current_level_meta.clear()
	current_gate_status = ""
	collected_evidence.clear()
	played_beat_ids.clear()
	var cd: Node = get_node_or_null("/root/CombatDirector")
	if cd != null:
		cd.call(&"reset")
	# Reset any active boss & gated wave_boss_p2 adds cleanly if cleared mid-scene.
	var cur: Node = get_tree().current_scene if is_inside_tree() else null
	if cur != null:
		for b: Node in cur.find_children("Boss*", "CharacterBody3D", true, false):
			if b.has_method(&"_hide_p2_adds"):
				b.call(&"_hide_p2_adds")


func reset_level_mind_lies() -> void:
	current_mind_lies_broken = 0
	current_mind_lie_ids.clear()


func set_level_meta(meta: Dictionary) -> void:
	current_level_meta = meta.duplicate(true)


func set_gate_status(status_text: String) -> void:
	current_gate_status = status_text


func has_beat_played(beat_id: String) -> bool:
	return played_beat_ids.has(beat_id)


func mark_beat_played(beat_id: String) -> bool:
	if beat_id.is_empty() or played_beat_ids.has(beat_id):
		return false
	played_beat_ids[beat_id] = true
	return true


func record_evidence(title: String, body: String, kind: String = "NOTE") -> void:
	var t_clean: String = title.strip_edges()
	var b_clean: String = body.strip_edges()
	if b_clean.is_empty():
		return
	for item: Dictionary in collected_evidence:
		if str(item.get("body", "")) == b_clean:
			return
	collected_evidence.append({
		"kind": kind.to_upper(),
		"title": t_clean if not t_clean.is_empty() else kind.to_upper(),
		"body": b_clean,
	})


func record_mind_lie_broken(lie_id: String, reveal_note: String = "") -> bool:
	if lie_id.is_empty() or current_mind_lie_ids.has(lie_id):
		return false
	current_mind_lie_ids.append(lie_id)
	current_mind_lies_broken = current_mind_lie_ids.size()
	var note_txt: String = reveal_note if not reveal_note.is_empty() else ("Shattered Mind Lie: %s" % lie_id)
	record_evidence("MIND LIE #%d" % current_mind_lies_broken, note_txt, "MIND LIE")
	mind_lie_broken.emit(lie_id, current_mind_lies_broken)
	return true


func get_difficulty() -> String:
	return SaveManager.get_difficulty()


func set_difficulty(diff_id: String) -> Error:
	var err: Error = SaveManager.set_difficulty(diff_id)
	var cur: Node = get_tree().current_scene if is_inside_tree() else null
	if cur != null:
		for en: Node in get_tree().get_nodes_in_group(&"enemy"):
			DifficultyConfig.apply_to_enemy(en, diff_id)
	return err


func start_new_game(diff_id: String = "") -> Error:
	if not diff_id.is_empty():
		SaveManager.set_difficulty(diff_id)
	var cp_mgr: Node = get_node_or_null("/root/CheckpointManager")
	if cp_mgr != null:
		cp_mgr.call(&"clear_all_checkpoints", false)
	clear_level_run_state()
	SaveManager.reset_for_new_game()
	var ols: Node = get_node_or_null("/root/OnlineLeaderboardService")
	if ols != null:
		ols.call(&"start_campaign_run", SaveManager.get_difficulty())
	return load_scene(INTRO_SCENE_PATH)


func continue_game() -> Error:
	var reboot_target: String = str(SaveManager.current_data.get("reboot_resume_scene", ""))
	if not reboot_target.is_empty() and ResourceLoader.exists(reboot_target):
		_clear_checkpoints_for_scene(reboot_target)
		clear_level_run_state()
		checkpoint_scene_path = reboot_target
		return load_scene(reboot_target)
	var lvl: int = int(SaveManager.current_data.get("current_level", 1))
	return start_level(lvl)


func start_reboot_level(level_num: int) -> Error:
	var target: String = str(REBOOT_LEVEL_SCENES.get(level_num, ""))
	if target.is_empty() or not ResourceLoader.exists(target):
		return start_level(level_num)
	_clear_checkpoints_for_scene(target)
	clear_level_run_state()
	checkpoint_scene_path = target
	SaveManager.current_data["current_level"] = level_num
	SaveManager.current_data["reboot_resume_scene"] = target
	return load_scene(target)


func start_level(level_num: int) -> Error:
	var target: String = str(LEVEL_SCENES.get(level_num, ""))
	if target.is_empty() or not ResourceLoader.exists(target):
		# Clean fallback until level scene is built.
		push_warning("GameManager: level %d scene not built yet; loading Test Room fallback" % level_num)
		set_level_info(
			get_season_for_level(level_num),
			0,
			"TEST ROOM",
			"LEVEL %d NOT BUILT YET - EXPLORE TEST ROOM" % level_num
		)
		return load_scene(TEST_ROOM_SCENE_PATH)
	_clear_checkpoints_for_scene(target)
	clear_level_run_state()
	checkpoint_scene_path = target
	return load_scene(target)


func start_test_room() -> Error:
	clear_level_run_state()
	checkpoint_scene_path = TEST_ROOM_SCENE_PATH
	return load_scene(TEST_ROOM_SCENE_PATH)


func restart_level() -> Error:
	var target: String = checkpoint_scene_path if ResourceLoader.exists(checkpoint_scene_path) else TEST_ROOM_SCENE_PATH
	_clear_checkpoints_for_scene(target)
	SaveManager.save_game(SaveManager.current_data)
	clear_level_run_state()
	checkpoint_scene_path = target
	triggered_flags["online_is_retry"] = true
	return load_scene(target)


func restart_checkpoint() -> Error:
	# Always restart cleanly at Zone 1 SpawnPoint on Retry / Restart.
	return restart_level()


func compute_rank(time_sec: float, gold_earned: int, mind_lies_broken: int, mind_lies_total: int) -> String:
	var score: int = 0
	if time_sec <= 360.0:
		score += 2
	elif time_sec <= 540.0:
		score += 1
	if gold_earned >= 300:
		score += 2
	elif gold_earned >= 150:
		score += 1
	if mind_lies_total > 0 and mind_lies_broken >= mind_lies_total:
		score += 2
	elif mind_lies_total == 0:
		score += 1
	if score >= 5:
		return "S"
	if score >= 4:
		return "A"
	if score >= 2:
		return "B"
	return "C"


func prepare_level_complete(
	season: int,
	level_num: int,
	title: String,
	time_sec: float,
	gold_earned: int,
	shards_count: int,
	mind_lies_broken: int,
	mind_lies_total: int,
	mind_lie_ids: Array = []
) -> Dictionary:
	var rank: String = compute_rank(time_sec, gold_earned, mind_lies_broken, mind_lies_total)
	pending_level_summary = {
		"season": season,
		"level": level_num,
		"title": title,
		"time_sec": time_sec,
		"gold": gold_earned,
		"shards": shards_count,
		"mind_lies_broken": mind_lies_broken,
		"mind_lies_total": mind_lies_total,
		"rank": rank,
	}
	if level_num > 0:
		SaveManager.record_level_complete(season, level_num, gold_earned, shards_count, mind_lie_ids, rank)
		var ols: Node = get_node_or_null("/root/OnlineLeaderboardService")
		if ols != null and level_num <= 16:
			ols.call(&"notify_level_completed", level_num, shards_count > 0)
	return pending_level_summary


func apply_graphics_preset_to_lights(root_node: Node, preset: String) -> void:
	var enable_shadows: bool = (preset != "low")
	for child: Node in root_node.find_children("*", "DirectionalLight3D", true, false):
		(child as DirectionalLight3D).shadow_enabled = enable_shadows


## Brief impact freeze using ignore_time_scale = true so Engine.time_scale can never get stuck.
func trigger_hit_stop(duration_sec: float, scale: float = 0.05) -> void:
	if duration_sec <= 0.0:
		return
	_hit_stop_token += 1
	var my_token: int = _hit_stop_token
	Engine.time_scale = clampf(scale, 0.01, 1.0)
	var timer: SceneTreeTimer = get_tree().create_timer(duration_sec, true, false, true)
	await timer.timeout
	if my_token == _hit_stop_token:
		Engine.time_scale = 1.0


func cancel_time_scale_effects() -> void:
	_hit_stop_token += 1
	Engine.time_scale = 1.0


func load_scene(path: String) -> Error:
	if path.is_empty():
		push_error("GameManager.load_scene: empty scene path")
		return ERR_INVALID_PARAMETER
	if not ResourceLoader.exists(path):
		push_error("GameManager.load_scene: missing scene '%s'" % path)
		return ERR_DOES_NOT_EXIST
	cancel_time_scale_effects()
	get_tree().paused = false
	var tm: Node = get_node_or_null("/root/TransitionManager")
	if tm != null and DisplayServer.get_name() != "headless":
		return tm.call(&"transition_to_scene", path, 0.30) as Error
	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("GameManager.load_scene: failed to load '%s' (err=%d)" % [path, err])
	return err
