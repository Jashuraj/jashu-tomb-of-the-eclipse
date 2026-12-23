extends Node
## JSON save/load manager persisting campaign progress and settings (Section 11.4).

signal save_completed(slot_path: String)
signal save_loaded(data: Dictionary)
signal save_failed(reason: String)
signal settings_changed(settings: Dictionary)

const DEFAULT_SLOT_PATH: String = "user://save_slot_1.json"

var current_data: Dictionary = {}


func _ready() -> void:
	current_data = load_or_default()
	_emit_and_apply_settings()


func create_default_settings() -> Dictionary:
	return {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"graphics_preset": "medium",
		"touch_opacity": 0.78,
		"touch_scale": 1.0,
		"subtitle_size": "normal",
		"hud_style": "noir",
		"touch_mode": "auto",
	}


func create_default_save_data() -> Dictionary:
	return {
		"version": 1,
		"campaign_started": false,
		"current_season": 1,
		"current_level": 1,
		"checkpoint_id": "start",
		"unlocked_levels": [1],
		"gold_banked": 0,
		"gold_carried": 0,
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
	for key: Variant in loaded.keys():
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
		else:
			out[key] = loaded[key]
	return out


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
	merged["touch_opacity"] = clampf(float(merged["touch_opacity"]), 0.30, 1.0)
	merged["touch_scale"] = clampf(float(merged["touch_scale"]), 0.75, 1.35)
	if merged["graphics_preset"] != "low" and merged["graphics_preset"] != "medium" and merged["graphics_preset"] != "high":
		merged["graphics_preset"] = "medium"
	if merged["subtitle_size"] != "normal" and merged["subtitle_size"] != "large":
		merged["subtitle_size"] = "normal"
	if merged["hud_style"] != "noir" and merged["hud_style"] != "minimal" and merged["hud_style"] != "egyptian":
		merged["hud_style"] = "noir"
	if merged["touch_mode"] != "auto" and merged["touch_mode"] != "on" and merged["touch_mode"] != "off":
		merged["touch_mode"] = "auto"

	current_data["settings"] = merged
	var err: Error = save_game(current_data, slot_path)
	_emit_and_apply_settings()
	return err


func reset_for_new_game(slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var preserved_settings: Dictionary = get_settings()
	current_data = create_default_save_data()
	current_data["campaign_started"] = true
	current_data["settings"] = preserved_settings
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
	gold_earned: int,
	shards_total: int,
	mind_lies_ids: Array,
	rank: String,
	slot_path: String = DEFAULT_SLOT_PATH
) -> Error:
	current_data["campaign_started"] = true
	current_data["current_season"] = season
	current_data["current_level"] = level_num
	current_data["gold_banked"] = int(current_data.get("gold_banked", 0)) + maxi(0, gold_earned)
	current_data["gold_carried"] = 0
	current_data["scarab_shards"] = maxi(int(current_data.get("scarab_shards", 0)), shards_total)
	var unlocked: Array = current_data.get("unlocked_levels", [1])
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
	return save_game(current_data, slot_path)


func _emit_and_apply_settings() -> void:
	var s: Dictionary = get_settings()
	AudioManager.apply_volume_settings(
		float(s.get("master_volume", 1.0)),
		float(s.get("music_volume", 0.8)),
		float(s.get("sfx_volume", 1.0))
	)
	settings_changed.emit(s)


func save_game(data: Dictionary, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var file: FileAccess = FileAccess.open(slot_path, FileAccess.WRITE)
	if file == null:
		var err: Error = FileAccess.get_open_error()
		save_failed.emit("Cannot open '%s' for write (err=%d)" % [slot_path, err])
		return err
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if slot_path == DEFAULT_SLOT_PATH:
		current_data = data.duplicate(true)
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
	return result
