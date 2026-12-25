extends Node
## Automated manifest-load, bus, crossfade, 3D SFX pool, and D02 Oath Stone L16-only guard test
## for the generated Season 1 original audio pack (assets/audio/generated_s1/).

var _failures: Array[String] = []
var _passed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	# 1. Verify required buses exist.
	for bus_name: StringName in [&"Master", &"Music", &"SFX", &"VO", &"Ambience"]:
		_assert(AudioServer.get_bus_index(bus_name) >= 0, "Missing audio bus: %s" % String(bus_name))

	# 2. Verify ALL 64 entries in AUDIO_MANIFEST.json exist and load cleanly.
	var mf_path: String = "res://assets/audio/generated_s1/AUDIO_MANIFEST.json"
	_assert(FileAccess.file_exists(mf_path), "Missing AUDIO_MANIFEST.json")
	var f: FileAccess = FileAccess.open(mf_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else {}
	if f != null:
		f.close()
	var assets: Array = (parsed as Dictionary).get("assets", []) if typeof(parsed) == TYPE_DICTIONARY else []
	_assert(assets.size() == 64, "Expected 64 generated S1 audio entries (got %d)" % assets.size())

	var amb_cnt: int = 0
	var sfx_cnt: int = 0
	for entry_raw: Variant in assets:
		var ed: Dictionary = entry_raw as Dictionary
		var rel: String = str(ed.get("path", ""))
		var full_p: String = "res://assets/audio/generated_s1/" + rel
		_assert(ResourceLoader.exists(full_p), "Missing audio resource: %s" % full_p)
		var st: AudioStream = load(full_p) as AudioStream
		_assert(st != null, "Failed to load audio stream: %s" % full_p)
		if str(ed.get("type", "")) == "looping_ambience":
			amb_cnt += 1
		else:
			sfx_cnt += 1
			var stem: String = rel.get_file().get_basename()
			var key := StringName("s1_" + stem)
			_assert(AudioManager.SFX_PATHS.has(key), "SFX key missing from AudioManager.SFX_PATHS: %s" % String(key))
	_assert(amb_cnt == 14 and sfx_cnt == 50, "Expected 14 ambience + 50 SFX (got %d + %d)" % [amb_cnt, sfx_cnt])

	# 3. Verify ambience switching & non-restart behavior + 3D SFX pool.
	var l03_amb: String = "res://assets/audio/generated_s1/ambience/l03_metro_viaduct_night.ogg"
	var l10_amb: String = "res://assets/audio/generated_s1/ambience/l10_gunship_rig_arena.ogg"
	AudioManager.play_ambience(l03_amb, 0.2, -15.0)
	_assert(AudioManager.current_ambience_path == l03_amb, "Ambience path did not update to L03")
	var player_before: AudioStreamPlayer = AudioManager._active_amb_player
	AudioManager.play_ambience(l03_amb, 0.2, -15.0)
	_assert(AudioManager._active_amb_player == player_before, "Same ambience track must not restart/swap player")
	AudioManager.play_ambience(l10_amb, 0.2, -15.0)
	_assert(AudioManager.current_ambience_path == l10_amb and AudioManager._active_amb_player != player_before, "New ambience track must crossfade on alternate player")
	AudioManager.play_sfx_3d(&"s1_mechanism_lever_pull", Vector3(4.0, 0.0, 0.0), 0.04, -2.0)
	_assert(AudioManager.last_sfx3d_id == &"s1_mechanism_lever_pull", "play_sfx_3d did not dispatch lever SFX")

	# 4. Verify D02 Oath Stone 3-knock SFX is strictly L16 ONLY.
	var prev_lvl: int = GameManager.current_level
	var prev_cnt: int = AudioManager.oath_knocks_play_count
	GameManager.current_level = 11
	AudioManager.play_sfx(&"s1_story_oath_stone_three_knocks", 0.0, 0.0)
	_assert(AudioManager.oath_knocks_play_count == prev_cnt, "Oath Stone 3-knock SFX must be blocked outside L16")
	GameManager.current_level = 16
	AudioManager.play_sfx(&"s1_story_oath_stone_three_knocks", 0.0, 0.0)
	_assert(AudioManager.oath_knocks_play_count == prev_cnt + 1, "Oath Stone 3-knock SFX must play in L16")
	GameManager.current_level = prev_lvl

	# 5. Verify unique ambience assignment across L03-L16 in S1RebootLevelBase.
	var seen_amb: Dictionary = {}
	for ln: int in range(3, 17):
		var ap: String = str(S1RebootLevelBase.LEVEL_AMBIENCE_PATHS.get(ln, ""))
		_assert(not ap.is_empty() and ResourceLoader.exists(ap), "L%02d missing valid ambience mapping" % ln)
		_assert(not seen_amb.has(ap), "Duplicate ambience bed assigned on L%02d: %s" % [ln, ap])
		seen_amb[ap] = true

	AudioManager.play_ambience(l03_amb, 0.2, -15.0)
	_assert(AudioManager.current_ambience_path == l03_amb, "Ambience path did not update to L03")
	AudioManager.stop_all_ambience(false)
	_assert(AudioManager.current_ambience_path == l03_amb, "stop_all_ambience(false) must preserve ambience bed across same-level retry")
	AudioManager.stop_all_ambience()
	_assert(AudioManager.current_ambience_path.is_empty(), "stop_all_ambience() must clear ambience bed on scene leave")
	AudioManager.stop_all_sfx_3d()
	for p3: AudioStreamPlayer3D in AudioManager._sfx3d_pool:
		_assert(not p3.playing, "3D SFX pool player still playing after stop_all_sfx_3d()")
	var test_vo_path: String = "res://assets/audio/voice/s1/l01/S1_L01_COMIC_02.ogg"
	var test_vo_started: bool = AudioManager.play_vo(test_vo_path, "test_s1_audio_pack | playback smoke test")
	_assert(test_vo_started, "play_vo() must accept a valid loaded voice clip")
	_assert(AudioManager.last_vo_duration_sec > 0.1, "play_vo() must expose the actual clip duration")
	_assert(AudioManager._vo_player != null and AudioManager._vo_player.stream != null, "play_vo() must assign the audio stream to VoiceOverPlayer")
	if AudioManager._can_submit_playback():
		_assert(AudioManager._vo_player.playing, "VoiceOverPlayer must start on a real audio driver")
	else:
		print("AUDIBLE DEVICE PLAYBACK SKIPPED: headless Dummy audio driver; use PC/Android audition for audibility.")
	_assert(AudioManager.is_vo_ducking(), "play_vo() must enable ducking")
	AudioManager.stop_vo()
	_assert(not AudioManager.is_vo_ducking(), "stop_vo() must disable ducking")
	AudioManager.stop_ambience_bed(0.0)
	if _failures.is_empty():
		print("ALL S1 AUDIO PACK TESTS PASSED (%d checks)" % _passed)
		get_tree().quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for msg: String in _failures:
			print("  - " + msg)
		get_tree().quit(1)
