extends Node
## Stub JSON save/load manager matching Section 11.4 schema (Step 1 stub).

signal save_completed(slot_path: String)
signal save_loaded(data: Dictionary)
signal save_failed(reason: String)

const DEFAULT_SLOT_PATH: String = "user://save_slot_1.json"


func create_default_save_data() -> Dictionary:
	return {
		"version": 1,
		"current_season": 1,
		"current_level": 1,
		"checkpoint_id": "start",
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
		"settings": {
			"master_volume": 1.0,
			"music_volume": 0.8,
			"sfx_volume": 1.0,
			"graphics_preset": "medium",
			"touch_opacity": 0.78,
			"touch_scale": 1.0,
			"subtitle_size": "normal",
		},
	}


func has_save(slot_path: String = DEFAULT_SLOT_PATH) -> bool:
	return FileAccess.file_exists(slot_path)


func save_game(data: Dictionary, slot_path: String = DEFAULT_SLOT_PATH) -> Error:
	var file: FileAccess = FileAccess.open(slot_path, FileAccess.WRITE)
	if file == null:
		var err: Error = FileAccess.get_open_error()
		save_failed.emit("Cannot open '%s' for write (err=%d)" % [slot_path, err])
		return err
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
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
	save_loaded.emit(result)
	return result
