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

	# 2. Verify ALL 50 SFX entries in AUDIO_MANIFEST.json exist and load cleanly, and 0 static noise ambience beds remain.
	var mf_path: String = "res://assets/audio/generated_s1/AUDIO_MANIFEST.json"
	_assert(FileAccess.file_exists(mf_path), "Missing AUDIO_MANIFEST.json")
	var f: FileAccess = FileAccess.open(mf_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else {}
	if f != null:
		f.close()
	var assets: Array = (parsed as Dictionary).get("assets", []) if typeof(parsed) == TYPE_DICTIONARY else []
	_assert(assets.size() == 50, "Expected 50 clean generated S1 SFX entries with 0 ambience (got %d)" % assets.size())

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
	_assert(amb_cnt == 0 and sfx_cnt == 50, "Expected 0 ambience + 50 SFX (got %d + %d)" % [amb_cnt, sfx_cnt])

	# 3. Verify synthetic rain/alarm noise loops were physically removed and 3D SFX pool works.
	_assert(not ResourceLoader.exists("res://assets/audio/sfx/rain_ambience_loop.wav"), "rain_ambience_loop.wav must be deleted")
	_assert(not ResourceLoader.exists("res://assets/audio/sfx/harbor_alarm_loop.wav"), "harbor_alarm_loop.wav must be deleted")
	_assert(not AudioManager.SFX_PATHS.has(&"rain_ambience_loop"), "SFX_PATHS must not reference deleted rain_ambience_loop")
	_assert(not AudioManager.SFX_PATHS.has(&"harbor_alarm_loop"), "SFX_PATHS must not reference deleted harbor_alarm_loop")
	_assert(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/audio/generated_s1/ambience")), "generated_s1/ambience directory must be removed")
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

	# 5. Verify LEVEL_AMBIENCE_PATHS is empty and comic JSONs contain zero background music/sfx keys.
	_assert(S1RebootLevelBase.LEVEL_AMBIENCE_PATHS.is_empty(), "LEVEL_AMBIENCE_PATHS must stay empty (no static ambience beds)")
	var cdir: DirAccess = DirAccess.open("res://data/season_1_reboot/comics")
	if cdir != null:
		for fn: String in cdir.get_files():
			if fn.ends_with(".json"):
				var cf: FileAccess = FileAccess.open("res://data/season_1_reboot/comics/" + fn, FileAccess.READ)
				var cj: Variant = JSON.parse_string(cf.get_as_text()) if cf != null else {}
				if cf != null:
					cf.close()
				if typeof(cj) == TYPE_DICTIONARY:
					var cd: Dictionary = cj as Dictionary
					_assert(not cd.has("music"), "Comic '%s' must not define background music" % fn)
					for sc_raw: Variant in cd.get("scenes", cd.get("panels", [])):
						if typeof(sc_raw) == TYPE_DICTIONARY:
							_assert(not (sc_raw as Dictionary).has("sfx"), "Comic '%s' panel must not define background sfx" % fn)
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
