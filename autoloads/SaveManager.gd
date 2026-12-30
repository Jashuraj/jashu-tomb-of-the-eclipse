extends Node
## JSON save/load manager v2 persisting campaign progress, single Expedition Coins currency,
## checkpoints, pickup IDs, puzzle states, upgrades, Cold-Weld bonds, and settings.

signal save_completed(slot_path: String)
signal save_loaded(data: Dictionary)
signal save_failed(reason: String)
signal settings_changed(settings: Dictionary)
signal coins_changed(new_total: int)
signal runtime_perf_downgraded(new_preset: String, reason: String)

const DEFAULT_SLOT_PATH: String = "user://save_slot_1.json"
const SCHEMA_VERSION: int = 2
const MEMORY_BUDGET_BYTES: int = 2048 * 1024 * 1024
const MEMORY_SOFT_LIMIT_BYTES: int = 1536 * 1024 * 1024
const LOW_RAM_ANDROID_BYTES: int = 4 * 1024 * 1024 * 1024
const PERF_CHECK_INTERVAL_SEC: float = 2.0
const LOW_FPS_THRESHOLD: float = 35.0
const LOW_FPS_STRIKES_REQUIRED: int = 3

var current_data: Dictionary = {}
var _runtime_effective_preset: String = ""
var _runtime_downgrade_reason: String = ""
var _runtime_render_scale_cap: float = 1.0
var _perf_accum_sec: float = 0.0
var _low_fps_strikes: int = 0


func _ready() -> void:
	current_data = load_or_default()
	_emit_and_apply_settings()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_perf_accum_sec += delta
	if _perf_accum_sec < PERF_CHECK_INTERVAL_SEC:
		return
	_perf_accum_sec = 0.0
	evaluate_runtime_budget()


static func detect_default_graphics_preset() -> String:
	var os_name: String = OS.get_name()
	if os_name == "Web":
		return "medium"
	if os_name == "Android":
		var mem_info: Dictionary = OS.get_memory_info()
		var phys: int = int(mem_info.get("physical", 0))
		if phys > 0 and phys < LOW_RAM_ANDROID_BYTES:
			return "medium"
		return "high"
	if os_name in ["Windows", "macOS", "Linux"]:
		return "high"
	return "medium"


func create_default_settings() -> Dictionary:
	return {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"vo_volume": 1.0,
		"subtitle_enabled": true,
		"graphics_preset": detect_default_graphics_preset(),
		"touch_opacity": 0.78,
		"touch_scale": 1.0,
		"subtitle_size": "normal",
		"hud_style": "egyptian",
		"touch_mode": "auto",
		"touch_layout": {},
		"difficulty": "medium",
	}


func create_default_upgrade_tiers() -> Dictionary:
	return {
		"vitality": 0,
		"combat_training": 0,
		"sidearm_handling": 0,
		"explorers_grip": 0,
	}


func create_default_save_data() -> Dictionary:
	return {
		"version": SCHEMA_VERSION,
		"campaign_started": false,
		"current_season": 1,
		"current_level": 1,
		"checkpoint_id": "start",
		"unlocked_levels": [1],
		"expedition_coins": 0,
		"collected_coin_ids": [],
		"activated_checkpoints": {},
		"active_checkpoint_id": {},
		"persisted_puzzle_flags": {},
		"upgrade_tiers": create_default_upgrade_tiers(),
		"cold_welded_bonds": [],
		"scrap_count": 0,
		"scarab_shards": 0,
		"unlocked_powers": [],
		"equipped_gun_build": {
			"frame": "compact_pistol",
			"core": "powder_bullet",
			"barrel": "standard",
			"relic_weld": "none",
		},
		"mind_lies_broken": [],
		"best_ranks": {},
		"settings": create_default_settings(),
	}


func has_save(slot_path: String = DEFAULT_SLOT_PATH) -> bool:
	return FileAccess.file_exists(slot_path)


func has_campaign_progress(slot_path: String = DEFAULT_SLOT_PATH) -> bool:
	var data: Dictionary = current_data if slot_path == DEFAULT_SLOT_PATH else load_game(slot_path)
	return bool(data.get("campaign_started", false))


func load_or_default(slot_path: String = DEFAULT_SLOT_PATH) -> Dictionary:
	var base: Dictionary = create_default_save_data()
	if not has_save(slot_path):
		return base
	var loaded: Dictionary = load_game(slot_path)
	if loaded.is_empty():
		return base
	return _merge_defaults(base, loaded)


func _merge_defaults(base: Dictionary, loaded: Dictionary) -> Dictionary:
	var out: Dictionary = base.duplicate(true)
	var has_v2_coins: bool = loaded.has("expedition_coins")
	var migrated_coins: int = 0
	if not has_v2_coins:
		migrated_coins = maxi(0, int(loaded.get("gold_banked", 0))) + maxi(0, int(loaded.get("gold_carried", 0)))

	for key: Variant in loaded.keys():
		if key == "gold_banked" or key == "gold_carried":
			# Single canonical balance: never carry duplicate legacy keys forward in current_data.
			continue
		if key == "settings" and typeof(loaded[key]) == TYPE_DICTIONARY:
			var s: Dictionary = out["settings"]
			for sk: Variant in (loaded[key] as Dictionary).keys():
				s[sk] = (loaded[key] as Dictionary)[sk]
			out["settings"] = s
		elif key == "equipped_gun_build" and typeof(loaded[key]) == TYPE_DICTIONARY:
			var g: Dictionary = out["equipped_gun_build"]
			for gk: Variant in (loaded[key] as Dictionary).keys():
				g[gk] = (loaded[key] as Dictionary)[gk]
			out["equipped_gun_build"] = g
		elif key == "upgrade_tiers" and typeof(loaded[key]) == TYPE_DICTIONARY:
			var u: Dictionary = out["upgrade_tiers"]
			for uk: Variant in (loaded[key] as Dictionary).keys():
				u[uk] = clampi(int((loaded[key] as Dictionary)[uk]), 0, 3)
			out["upgrade_tiers"] = u
		else:
			out[key] = loaded[key]

	if not has_v2_coins:
		out["expedition_coins"] = migrated_coins
	out["expedition_coins"] = maxi(0, int(out.get("expedition_coins", 0)))
	out["version"] = SCHEMA_VERSION
	return out


func get_coins() -> int:
	return maxi(0, int(current_data.get("expedition_coins", 0)))


func add_coins(delta: int, slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = false) -> int:
	var next_val: int = maxi(0, get_coins() + delta)
	current_data["expedition_coins"] = next_val
	coins_changed.emit(next_val)
	if persist_now:
		save_game(current_data, slot_path)
	return next_val


func has_collected_coin(pickup_id: String) -> bool:
	if pickup_id.is_empty():
		return false
	var arr: Variant = current_data.get("collected_coin_ids", [])
	return typeof(arr) == TYPE_ARRAY and (arr as Array).has(pickup_id)


func mark_coin_collected(pickup_id: String, value: int, slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = false) -> bool:
	if pickup_id.is_empty() or has_collected_coin(pickup_id):
		return false
	var arr: Array = current_data.get("collected_coin_ids", [])
	if typeof(arr) != TYPE_ARRAY:
		arr = []
	arr.append(pickup_id)
	current_data["collected_coin_ids"] = arr
	if value > 0:
		add_coins(value, slot_path, false)
	if persist_now:
		save_game(current_data, slot_path)
	return true


func is_checkpoint_activated(level_id: int, cp_id: String) -> bool:
	var all_cp: Variant = current_data.get("activated_checkpoints", {})
	if typeof(all_cp) != TYPE_DICTIONARY:
		return false
	var k: String = str(level_id)
	var list_v: Variant = (all_cp as Dictionary).get(k, [])
	return typeof(list_v) == TYPE_ARRAY and (list_v as Array).has(cp_id)


func mark_checkpoint_activated(level_id: int, cp_id: String, slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = true) -> void:
	var all_cp: Dictionary = current_data.get("activated_checkpoints", {})
	var k: String = str(level_id)
	var arr: Array = all_cp.get(k, [])
	if not arr.has(cp_id):
		arr.append(cp_id)
	all_cp[k] = arr
	current_data["activated_checkpoints"] = all_cp
	var active_map: Dictionary = current_data.get("active_checkpoint_id", {})
	active_map[k] = cp_id
	current_data["active_checkpoint_id"] = active_map
	current_data["checkpoint_id"] = cp_id
	if persist_now:
		save_game(current_data, slot_path)


func get_active_checkpoint_id(level_id: int) -> String:
	var active_map: Variant = current_data.get("active_checkpoint_id", {})
	if typeof(active_map) != TYPE_DICTIONARY:
		return ""
	return str((active_map as Dictionary).get(str(level_id), ""))


func clear_level_checkpoints(level_id: int, slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = true) -> void:
	var k: String = str(level_id)
	var all_cp: Dictionary = current_data.get("activated_checkpoints", {}) if typeof(current_data.get("activated_checkpoints", {})) == TYPE_DICTIONARY else {}
	var active_map: Dictionary = current_data.get("active_checkpoint_id", {}) if typeof(current_data.get("active_checkpoint_id", {})) == TYPE_DICTIONARY else {}
	all_cp.erase(k)
	active_map.erase(k)
	current_data["activated_checkpoints"] = all_cp
	current_data["active_checkpoint_id"] = active_map
	if int(current_data.get("current_level", 0)) == level_id:
		current_data["checkpoint_id"] = "start"
	if persist_now:
		save_game(current_data, slot_path)


func clear_all_checkpoints(slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = true) -> void:
	current_data["activated_checkpoints"] = {}
	current_data["active_checkpoint_id"] = {}
	current_data["checkpoint_id"] = "start"
	if persist_now:
		save_game(current_data, slot_path)


func set_puzzle_flag(level_id: int, flag_key: String, value: Variant, slot_path: String = DEFAULT_SLOT_PATH, persist_now: bool = true) -> void:
	var all_p: Dictionary = current_data.get("persisted_puzzle_flags", {})
	var lk: String = str(level_id)
	var lvl_map: Dictionary = all_p.get(lk, {})
	lvl_map[flag_key] = value
	all_p[lk] = lvl_map
	current_data["persisted_puzzle_flags"] = all_p
	if persist_now:
		save_game(current_data, slot_path)


func get_puzzle_flag(level_id: int, flag_key: String, default_val: Variant = false) -> Variant:
	var all_p: Variant = current_data.get("persisted_puzzle_flags", {})
	if typeof(all_p) != TYPE_DICTIONARY:
		return default_val
	var lvl_map: Variant = (all_p as Dictionary).get(str(level_id), {})
	if typeof(lvl_map) != TYPE_DICTIONARY:
		return default_val
	return (lvl_map as Dictionary).get(flag_key, default_val)


func get_upgrade_tier(category: String) -> int:
	var u: Variant = current_data.get("upgrade_tiers", {})
	if typeof(u) != TYPE_DICTIONARY:
		return 0
	return clampi(int((u as Dictionary).get(category, 0)), 0, 3)


func set_upgrade_tier(category: String, tier: int, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var u: Dictionary = current_data.get("upgrade_tiers", create_default_upgrade_tiers())
	u[category] = clampi(tier, 0, 3)
	current_data["upgrade_tiers"] = u
	return save_game(current_data, slot_path)


func get_welded_bonds() -> Array:
	var arr: Variant = current_data.get("cold_welded_bonds", [])
	return (arr as Array).duplicate() if typeof(arr) == TYPE_ARRAY else []


func add_welded_bond(bond_id: String, slot_path: String = DEFAULT_SLOT_PATH) -> void:
	var arr: Array = current_data.get("cold_welded_bonds", [])
	if typeof(arr) != TYPE_ARRAY:
		arr = []
	if not arr.has(bond_id):
		arr.append(bond_id)
	current_data["cold_welded_bonds"] = arr
	save_game(current_data, slot_path)


func get_settings() -> Dictionary:
	var s: Variant = current_data.get("settings", {})
	if typeof(s) != TYPE_DICTIONARY or (s as Dictionary).is_empty():
		current_data["settings"] = create_default_settings()
	return (current_data["settings"] as Dictionary).duplicate()


func update_settings(new_settings: Dictionary, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var merged: Dictionary = create_default_settings()
	for k: Variant in new_settings.keys():
		merged[k] = new_settings[k]
	merged["master_volume"] = clampf(float(merged["master_volume"]), 0.0, 1.0)
	merged["music_volume"] = clampf(float(merged["music_volume"]), 0.0, 1.0)
	merged["sfx_volume"] = clampf(float(merged["sfx_volume"]), 0.0, 1.0)
	merged["vo_volume"] = clampf(float(merged["vo_volume"]), 0.0, 1.0)
	merged["subtitle_enabled"] = bool(merged["subtitle_enabled"])
	merged["touch_opacity"] = clampf(float(merged["touch_opacity"]), 0.30, 1.0)
	merged["touch_scale"] = clampf(float(merged["touch_scale"]), 0.75, 1.35)
	if merged["graphics_preset"] != "low" and merged["graphics_preset"] != "medium" and merged["graphics_preset"] != "high":
		merged["graphics_preset"] = detect_default_graphics_preset()
	_runtime_effective_preset = ""
	_runtime_downgrade_reason = ""
	_runtime_render_scale_cap = 1.0
	_low_fps_strikes = 0
	if merged["subtitle_size"] != "normal" and merged["subtitle_size"] != "large":
		merged["subtitle_size"] = "normal"
	if merged["hud_style"] != "noir" and merged["hud_style"] != "minimal" and merged["hud_style"] != "egyptian":
		merged["hud_style"] = "egyptian"
	if merged["touch_mode"] != "auto" and merged["touch_mode"] != "on" and merged["touch_mode"] != "off":
		merged["touch_mode"] = "auto"
	merged["difficulty"] = DifficultyConfig.normalize_id(str(merged.get("difficulty", "medium")))
	merged["touch_layout"] = sanitize_touch_layout(merged.get("touch_layout", {}))

	current_data["settings"] = merged
	var err: Error = save_game(current_data, slot_path)
	_emit_and_apply_settings()
	return err


func get_difficulty() -> String:
	return DifficultyConfig.normalize_id(str(get_settings().get("difficulty", DifficultyConfig.DEFAULT_ID)))


func set_difficulty(diff_id: String, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var s: Dictionary = get_settings()
	s["difficulty"] = DifficultyConfig.normalize_id(diff_id)
	return update_settings(s, slot_path)


static func sanitize_touch_layout(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for k: Variant in (raw as Dictionary).keys():
		var cid: String = str(k)
		var v: Variant = (raw as Dictionary)[k]
		if typeof(v) != TYPE_DICTIONARY:
			continue
		var vd: Dictionary = v
		out[cid] = {
			"nx": clampf(float(vd.get("nx", 0.5)), 0.05, 0.95),
			"ny": clampf(float(vd.get("ny", 0.5)), 0.08, 0.95),
			"scale": clampf(float(vd.get("scale", 1.0)), 0.60, 1.60),
			"opacity": clampf(float(vd.get("opacity", 0.78)), 0.25, 1.0),
		}
	return out


func reset_for_new_game(slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var preserved_settings: Dictionary = get_settings()
	var preserved_online: Variant = current_data.get("online_profile", null)
	current_data = create_default_save_data()
	current_data["campaign_started"] = true
	current_data["settings"] = preserved_settings
	if typeof(preserved_online) == TYPE_DICTIONARY:
		var op: Dictionary = (preserved_online as Dictionary).duplicate(true)
		op["active_run_id"] = ""
		current_data["online_profile"] = op
	return save_game(current_data, slot_path)


func is_level_unlocked(level_num: int) -> bool:
	var arr: Variant = current_data.get("unlocked_levels", [1])
	if typeof(arr) != TYPE_ARRAY:
		return level_num == 1
	for item: Variant in arr:
		if int(item) == level_num:
			return true
	return false


func record_level_complete(
	season: int,
	level_num: int,
	coins_earned: int,
	shards_total: int,
	mind_lies_ids: Array,
	rank: String,
	slot_path: String = DEFAULT_SLOT_PATH
) -> Error:
	current_data["campaign_started"] = true
	current_data["current_season"] = season
	current_data["current_level"] = level_num
	current_data["expedition_coins"] = get_coins() + maxi(0, coins_earned)
	current_data.erase("gold_banked")
	current_data.erase("gold_carried")
	current_data["scarab_shards"] = maxi(int(current_data.get("scarab_shards", 0)), shards_total)
	var unlocked: Array = []
	for item: Variant in current_data.get("unlocked_levels", [1]):
		var iv: int = int(item)
		if not unlocked.has(iv):
			unlocked.append(iv)
	if not unlocked.has(level_num):
		unlocked.append(level_num)
	var next_lvl: int = level_num + 1
	if next_lvl <= 60 and not unlocked.has(next_lvl):
		unlocked.append(next_lvl)
	current_data["unlocked_levels"] = unlocked
	var lies: Array = current_data.get("mind_lies_broken", [])
	for id: Variant in mind_lies_ids:
		if not lies.has(id):
			lies.append(id)
	current_data["mind_lies_broken"] = lies
	var ranks: Dictionary = current_data.get("best_ranks", {})
	ranks[str(level_num)] = rank
	current_data["best_ranks"] = ranks
	current_data["version"] = SCHEMA_VERSION
	coins_changed.emit(get_coins())
	return save_game(current_data, slot_path)


func get_effective_graphics_preset() -> String:
	if not _runtime_effective_preset.is_empty():
		return _runtime_effective_preset
	return str(get_settings().get("graphics_preset", detect_default_graphics_preset()))


func get_runtime_perf_snapshot() -> Dictionary:
	var static_bytes: int = int(OS.get_static_memory_usage())
	var vram_bytes: int = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
	var tracked_total: int = static_bytes + vram_bytes
	return {
		"os_name": OS.get_name(),
		"saved_preset": str(get_settings().get("graphics_preset", detect_default_graphics_preset())),
		"effective_preset": get_effective_graphics_preset(),
		"downgrade_reason": _runtime_downgrade_reason,
		"render_scale_cap": _runtime_render_scale_cap,
		"static_mem_mb": snappedf(float(static_bytes) / 1048576.0, 0.1),
		"vram_mb": snappedf(float(vram_bytes) / 1048576.0, 0.1),
		"tracked_total_mb": snappedf(float(tracked_total) / 1048576.0, 0.1),
		"budget_mb": 2048.0,
		"within_budget": tracked_total <= MEMORY_BUDGET_BYTES,
		"fps": snappedf(Engine.get_frames_per_second(), 0.1),
	}


func evaluate_runtime_budget(override_tracked_bytes: int = -1, override_fps: float = -1.0) -> bool:
	var cur: String = get_effective_graphics_preset()
	if cur == "low":
		return false
	var static_bytes: int = int(OS.get_static_memory_usage())
	var vram_bytes: int = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
	var tracked: int = override_tracked_bytes if override_tracked_bytes >= 0 else (static_bytes + vram_bytes)
	var fps: float = override_fps if override_fps >= 0.0 else Engine.get_frames_per_second()
	var reason: String = ""
	if tracked >= MEMORY_SOFT_LIMIT_BYTES:
		reason = "memory_pressure"
	elif fps > 1.0 and fps < LOW_FPS_THRESHOLD:
		_low_fps_strikes += 1
		if _low_fps_strikes >= LOW_FPS_STRIKES_REQUIRED:
			reason = "sustained_low_fps"
	else:
		_low_fps_strikes = 0
	if reason.is_empty():
		return false
	_low_fps_strikes = 0
	var next_preset: String = "medium" if cur == "high" else "low"
	_runtime_effective_preset = next_preset
	_runtime_downgrade_reason = reason
	_runtime_render_scale_cap = 0.85 if next_preset == "medium" else 0.75
	var tree: SceneTree = get_tree()
	if tree != null:
		var we: WorldEnvironment = tree.current_scene.find_child("WorldEnvironment", true, false) as WorldEnvironment if tree.current_scene != null else null
		apply_graphics_profile(tree.root, we)
		if tree.current_scene != null:
			GameManager.apply_graphics_preset_to_lights(tree.current_scene, next_preset)
	runtime_perf_downgraded.emit(next_preset, reason)
	return true


func apply_graphics_profile(vp: Viewport = null, world_env: WorldEnvironment = null) -> void:
	var preset: String = get_effective_graphics_preset()
	var is_web: bool = OS.get_name() == "Web"
	if vp != null:
		var target_scale: float = 0.85 if preset == "low" else 1.0
		if is_web:
			target_scale = 0.72 if preset == "low" else (0.85 if preset == "medium" else 1.0)
		vp.scaling_3d_scale = minf(target_scale, _runtime_render_scale_cap)
	if world_env != null and world_env.environment != null:
		var env: Environment = world_env.environment
		if preset == "high":
			env.tonemap_mode = Environment.TONE_MAPPER_ACES
			env.tonemap_exposure = 1.0
			env.tonemap_white = 6.0
			env.glow_enabled = not is_web
			env.glow_intensity = 0.14
			env.glow_strength = 0.50
			env.glow_bloom = 0.01
			env.adjustment_enabled = not is_web
			env.adjustment_brightness = 1.0
			env.adjustment_contrast = 1.02
			env.adjustment_saturation = 0.96
		elif preset == "low":
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			env.tonemap_exposure = 1.0
			env.glow_enabled = false
			env.adjustment_enabled = false
		else:
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if is_web else Environment.TONE_MAPPER_FILMIC
			env.tonemap_exposure = 1.0
			env.glow_enabled = not is_web
			env.glow_intensity = 0.24
			env.glow_bloom = 0.04
			env.adjustment_enabled = false


func _emit_and_apply_settings() -> void:
	var s: Dictionary = get_settings()
	AudioManager.apply_volume_settings(
		float(s.get("master_volume", 1.0)),
		float(s.get("music_volume", 0.8)),
		float(s.get("sfx_volume", 1.0))
	)
	var tree: SceneTree = get_tree()
	if tree != null:
		var we: WorldEnvironment = tree.current_scene.find_child("WorldEnvironment", true, false) as WorldEnvironment if tree.current_scene != null else null
		apply_graphics_profile(tree.root, we)
	settings_changed.emit(s)


func save_game(data: Dictionary, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var to_write: Dictionary = data.duplicate(true)
	if not to_write.has("version"):
		to_write["version"] = SCHEMA_VERSION
	var file: FileAccess = FileAccess.open(slot_path, FileAccess.WRITE)
	if file == null:
		var err: Error = FileAccess.get_open_error()
		save_failed.emit("Cannot open '%s' for write (err=%d)" % [slot_path, err])
		return err
	file.store_string(JSON.stringify(to_write, "\t"))
	file.close()
	if slot_path == DEFAULT_SLOT_PATH:
		current_data = _merge_defaults(create_default_save_data(), to_write)
	save_completed.emit(slot_path)
	return OK


func load_game(slot_path: String = DEFAULT_SLOT_PATH) -> Dictionary:
	if not FileAccess.file_exists(slot_path):
		return {}
	var file: FileAccess = FileAccess.open(slot_path, FileAccess.READ)
	if file == null:
		save_failed.emit("Cannot open '%s' for read" % [slot_path])
		return {}
	var raw: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		save_failed.emit("Save file '%s' is not a valid JSON object" % [slot_path])
		return {}
	var result: Dictionary = parsed
	if slot_path == DEFAULT_SLOT_PATH:
		current_data = _merge_defaults(create_default_save_data(), result)
	save_loaded.emit(result)
	# Return raw parsed object so legacy round-trip tests inspecting raw keys still pass.
	return result
