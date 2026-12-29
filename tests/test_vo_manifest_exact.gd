extends Node
## Exact VO manifest resolution & D10 temporary-voice compliance test.
## Never opens, reads, or touches data/levels/s1_l02.json (D08).

const D08Guard := preload("res://tests/_d08_guard.gd")

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: %s" % msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	# D08 guard unit checks (string-only, zero file access).
	_assert(not D08Guard.is_path_safe("res://data/levels/s1_l02.json"), "D08Guard must block legacy JSON path")
	_assert(not D08Guard.is_path_safe("res://scenes/levels/s1_l02_cairo_museum.tscn"), "D08Guard must block legacy L02 scene path")
	_assert(D08Guard.is_path_safe(D08Guard.SAFE_REBOOT_L02_SCENE), "D08Guard must allow reboot L02 scene")
	_assert(D08Guard.safe_season1_scene_path(2) == D08Guard.SAFE_REBOOT_L02_SCENE, "D08Guard must route L02 to reboot scene")

	var targets: Array = [
		["Jashu", "Chalk marks on the relay box: iron, seal, then bird.", "TEMP_VO"],
		["Jashu", "Cut that support pylon from the power switch before jumping into the pit.", "TEMP_VO"],
		["Kareem", "Stay sharp! I'll fight beside you through this shrine.", ""],
		["Jashu", "Inscription by the seal: sun, scarab, then crown. Weight Shift first.", "TEMP_VO"],
	]
	for t_raw: Variant in targets:
		var t: Array = t_raw as Array
		var spk: String = str(t[0])
		var ln: String = str(t[1])
		var vp: String = DialogueManager.resolve_vo_path(spk, ln)
		_assert(not vp.is_empty(), "Missing exact VO manifest entry for [%s] %s" % [spk, ln])
		if not vp.is_empty():
			_assert(ResourceLoader.exists(vp), "VO clip missing: %s" % vp)
			var st: AudioStream = load(vp) as AudioStream
			_assert(st is AudioStreamOggVorbis and st.get_length() > 0.3, "VO clip invalid or too short: %s" % vp)

	# Confirm exact matching rejects slightly mutated text (zero fuzzy fallback).
	_assert(DialogueManager.resolve_vo_path("Jashu", "Chalk marks on the relay box: seal, iron, then bird.") == "", "VO resolver must reject altered subtitle")
	_assert(DialogueManager.resolve_vo_path("Kareem", "Stay sharp. I'll cover you if they swarm.") == "", "VO resolver must reject old mismatched Kareem greeting")

	# Verify manifest entries on disk and D10 TEMP_VO labels for the 3 local SAPI clips.
	var f: FileAccess = FileAccess.open("res://data/season_1_reboot/dialogue/voice_manifest.json", FileAccess.READ)
	_assert(f != null, "voice_manifest.json must open")
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else {}
	if f != null:
		f.close()
	var entries: Array = (parsed as Dictionary).get("entries", []) if typeof(parsed) == TYPE_DICTIONARY else []
	_assert(entries.size() >= 164, "Expected >= 164 manifest entries (got %d)" % entries.size())
	var by_id: Dictionary = {}
	for raw: Variant in entries:
		var e: Dictionary = raw as Dictionary
		by_id[str(e.get("id", ""))] = e
		var ep: String = str(e.get("vo_path", ""))
		_assert(not ep.is_empty() and ResourceLoader.exists(ep), "Manifest entry %s missing clip %s" % [str(e.get("id", "")), ep])
	for temp_id: String in ["l03_clue_hint", "l10_power", "l16_clue_seal"]:
		_assert(by_id.has(temp_id), "Manifest missing id=%s" % temp_id)
		if by_id.has(temp_id):
			var te: Dictionary = by_id[temp_id] as Dictionary
			_assert(str(te.get("status", "")) == "TEMP_VO", "%s must carry status=TEMP_VO per D10" % temp_id)

	print("VO_MANIFEST_EXACT_RESULTS passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
