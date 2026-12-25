extends Node
## Centralized plain-English dialogue, portrait lookup, VO playback, and beat deduplication.
## Reads single source of truth res://data/dialogue_s1.json so text and VO stay synced.

signal dialogue_started(speaker: String, line: String)
signal dialogue_ended()

const DIALOGUE_JSON_PATH: String = "res://data/dialogue_s1.json"
const VOICE_MANIFEST_PATH: String = "res://data/season_1_reboot/dialogue/voice_manifest.json"
const VO_DIR: String = "res://assets/audio/vo/"

const SPEAKER_PORTRAIT_PATHS: Dictionary = {
	"jashu": "res://assets/sprites/ui/jashu_portrait_normal.png",
	"tariq": "res://assets/sprites/ui/tariq_portrait.png",
	"khaled": "res://assets/sprites/ui/khaled_portrait.png",
	"nour": "res://assets/sprites/ui/nour_portrait.png",
	"kareem": "res://assets/sprites/ui/kareem_portrait.png",
}

const LORE_KEYWORDS: Array[String] = ["note", "manifest", "clue", "mural", "tablet", "journal", "fragment", "keycard", "decree", "core", "ledger"]

var is_showing: bool = false
var current_speaker: String = ""
var current_mode: String = "card"
var current_clip_id: String = ""
var _portrait_cache: Dictionary = {}
var _lines_db: Dictionary = {}
var _reboot_vo_by_text: Dictionary = {}


func _ready() -> void:
	_load_dialogue_db()
	_load_reboot_voice_manifest()


func _norm_vo_key(speaker: String, text: String) -> String:
	var sp: String = " ".join(speaker.strip_edges().to_lower().split(" ", false))
	var tx: String = " ".join(text.strip_edges().to_lower().split(" ", false))
	return sp + "|" + tx


func _load_reboot_voice_manifest() -> void:
	_reboot_vo_by_text.clear()
	if not FileAccess.file_exists(VOICE_MANIFEST_PATH):
		return
	var f: FileAccess = FileAccess.open(VOICE_MANIFEST_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var entries: Array = (parsed as Dictionary).get("entries", [])
	for e_raw: Variant in entries:
		if typeof(e_raw) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e_raw as Dictionary
		var vp: String = str(ed.get("vo_path", ""))
		if vp.is_empty():
			continue
		var nk: String = _norm_vo_key(str(ed.get("speaker", "")), str(ed.get("subtitle", "")))
		if not nk.is_empty():
			_reboot_vo_by_text[nk] = vp


func resolve_vo_path(speaker: String, line: String) -> String:
	if _reboot_vo_by_text.is_empty():
		_load_reboot_voice_manifest()
	var nk: String = _norm_vo_key(speaker, line)
	var candidate: String = str(_reboot_vo_by_text.get(nk, ""))
	if not candidate.is_empty() and ResourceLoader.exists(candidate):
		return candidate
	return ""


func _load_dialogue_db() -> void:
	_lines_db.clear()
	if not FileAccess.file_exists(DIALOGUE_JSON_PATH):
		return
	var f: FileAccess = FileAccess.open(DIALOGUE_JSON_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_lines_db = parsed


func get_dialogue_db() -> Dictionary:
	if _lines_db.is_empty():
		_load_dialogue_db()
	return _lines_db


func get_line(clip_id: String) -> Dictionary:
	var db: Dictionary = get_dialogue_db()
	var entry: Variant = db.get(clip_id, {})
	return entry if typeof(entry) == TYPE_DICTIONARY else {}


func get_level_beats(level_num: int, beat_name: String) -> Array[Dictionary]:
	var db: Dictionary = get_dialogue_db()
	var out: Array[Dictionary] = []
	for clip_id: Variant in db.keys():
		var e: Dictionary = db[clip_id]
		if int(e.get("level", -1)) == level_num and str(e.get("beat", "")) == beat_name:
			var copy: Dictionary = e.duplicate(true)
			copy["id"] = str(clip_id)
			out.append(copy)
	return out


func get_portrait_for_speaker(speaker: String) -> Texture2D:
	var key_lower: String = speaker.to_lower()
	for match_token: String in SPEAKER_PORTRAIT_PATHS.keys():
		if key_lower.contains(match_token):
			var path: String = str(SPEAKER_PORTRAIT_PATHS[match_token])
			if _portrait_cache.has(path):
				return _portrait_cache[path] as Texture2D
			if ResourceLoader.exists(path):
				var tex: Texture2D = load(path) as Texture2D
				_portrait_cache[path] = tex
				return tex
			push_warning("DialogueManager: missing portrait '%s'" % path)
			return null
	return null


func play_clip(clip_id: String, mode_override: String = "") -> bool:
	var entry: Dictionary = get_line(clip_id)
	if entry.is_empty():
		return false
	var mode_str: String = mode_override if not mode_override.is_empty() else str(entry.get("mode", "pill"))
	var vo_path: String = VO_DIR + clip_id + ".wav"
	show_line(str(entry.get("speaker", "")), str(entry.get("text", "")), vo_path, mode_str)
	return true


func trigger_level_beat(level_num: int, beat_name: String) -> String:
	var beat_key: String = "s1_l%02d_%s" % [level_num, beat_name]
	if GameManager.has_beat_played(beat_key):
		return ""
	var items: Array[Dictionary] = get_level_beats(level_num, beat_name)
	if items.is_empty():
		return ""
	GameManager.mark_beat_played(beat_key)
	var first: Dictionary = items[0]
	var cid: String = str(first.get("id", ""))
	var mode_str: String = "card" if beat_name == "open" else "pill"
	play_clip(cid, mode_str)
	return cid


func show_line(speaker: String, line: String, vo_path: String = "", mode: String = "") -> void:
	var resolved_speaker: String = speaker
	var resolved_line: String = line
	var resolved_mode: String = mode
	current_clip_id = ""
	if not vo_path.is_empty():
		var cid: String = vo_path.get_file().get_basename()
		var entry: Dictionary = get_line(cid)
		if not entry.is_empty():
			current_clip_id = cid
			resolved_speaker = str(entry.get("speaker", speaker))
			resolved_line = str(entry.get("text", line))
			if resolved_mode.is_empty():
				resolved_mode = str(entry.get("mode", "card"))
	if resolved_mode.is_empty():
		resolved_mode = "card"
	is_showing = true
	current_speaker = resolved_speaker
	current_mode = resolved_mode
	# Archive every spoken beat and lore clue inside the Expedition Journal.
	var spk_l: String = resolved_speaker.to_lower()
	var kind: String = "DIALOGUE"
	for kw: String in LORE_KEYWORDS:
		if spk_l.contains(kw):
			kind = "MANIFEST" if spk_l.contains("manifest") else "CLUE"
			break
	GameManager.record_evidence(resolved_speaker, resolved_line, kind)
	var resolved_vo: String = vo_path
	if resolved_vo.is_empty() or not ResourceLoader.exists(resolved_vo):
		var fallback_vo: String = resolve_vo_path(resolved_speaker, resolved_line)
		if not fallback_vo.is_empty():
			resolved_vo = fallback_vo
	if not resolved_vo.is_empty():
		AudioManager.play_vo(resolved_vo)
	else:
		if not resolved_line.strip_edges().is_empty():
			push_warning("DialogueManager: missing VO for [%s]: '%s'" % [resolved_speaker, resolved_line.left(64)])
		AudioManager.stop_vo()
	dialogue_started.emit(resolved_speaker, resolved_line)


func hide_line() -> void:
	if not is_showing:
		return
	is_showing = false
	current_speaker = ""
	current_clip_id = ""
	AudioManager.stop_vo()
	dialogue_ended.emit()
