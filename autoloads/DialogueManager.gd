extends Node
## Plain-English subtitle and portrait bubble manager with cached speaker portraits.

signal dialogue_started(speaker: String, line: String)
signal dialogue_ended()

const SPEAKER_PORTRAIT_PATHS: Dictionary = {
	"jashu": "res://assets/sprites/ui/jashu_portrait_normal.png",
	"tariq": "res://assets/sprites/ui/tariq_portrait.png",
	"khaled": "res://assets/sprites/ui/khaled_portrait.png",
	"nour": "res://assets/sprites/ui/nour_portrait.png",
	"kareem": "res://assets/sprites/ui/kareem_portrait.png",
}

var is_showing: bool = false
var current_speaker: String = ""
var _portrait_cache: Dictionary = {}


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


const LORE_KEYWORDS: Array[String] = ["note", "manifest", "clue", "mural", "tablet", "journal", "fragment", "keycard", "decree", "core", "ledger"]


func show_line(speaker: String, line: String, vo_path: String = "") -> void:
	is_showing = true
	current_speaker = speaker
	var spk_l: String = speaker.to_lower()
	for kw: String in LORE_KEYWORDS:
		if spk_l.contains(kw):
			GameManager.record_evidence(speaker, line, "MANIFEST" if spk_l.contains("manifest") else "CLUE")
			break
	if not vo_path.is_empty():
		AudioManager.play_vo(vo_path)
	else:
		AudioManager.stop_vo()
	dialogue_started.emit(speaker, line)


func hide_line() -> void:
	if not is_showing:
		return
	is_showing = false
	current_speaker = ""
	AudioManager.stop_vo()
	dialogue_ended.emit()
