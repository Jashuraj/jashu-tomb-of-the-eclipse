extends Node
## Global game state, season public titles (spoiler-free), pause, and scene routing.

signal pause_changed(is_paused: bool)
signal level_changed(season: int, level: int, title: String, objective: String)
signal touch_hud_override_changed(forced_visible: bool)
signal active_power_changed(power_id: StringName)

const GAME_TITLE: String = "JASHU: TOMB OF THE ECLIPSE"
const TAGLINE: String = "Forty-seven days to break the curse."
const ANDROID_PACKAGE_ID: String = "com.jashuraj.tomboftheeclipse"
const WEB_EXPORT_TITLE: String = "Jashu: Tomb of the Eclipse — Play Free"

## Public spoiler-free season titles ONLY. Never put dev twist titles here.
const SEASON_TITLES: Dictionary = {
	1: "The Second Crown",
	2: "Forty-Seven Days",
	3: "Twelve Hours of Silence",
}

const POWER_ORDER: Array[StringName] = [
	&"stone_recall",
	&"weight_shift",
	&"self_blind",
	&"cold_weld",
]

var current_season: int = 1
var current_level: int = 0
var current_level_title: String = "TEST ROOM"
var current_objective: String = "TEST MOVEMENT, WALL-RUN, LANE HOP, AND PARRY"
var active_power: StringName = &"stone_recall"
var touch_hud_forced: bool = false
var _hit_stop_token: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Engine.time_scale = 1.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func get_season_public_title(season: int) -> String:
	return str(SEASON_TITLES.get(season, "Unknown Season"))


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


func load_scene(path: String) -> Error:
	if path.is_empty():
		push_error("GameManager.load_scene: empty scene path")
		return ERR_INVALID_PARAMETER
	Engine.time_scale = 1.0
	get_tree().paused = false
	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("GameManager.load_scene: failed to load '%s' (err=%d)" % [path, err])
	return err
