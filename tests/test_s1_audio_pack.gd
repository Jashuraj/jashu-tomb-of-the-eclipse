extends Node
## Regression suite for the decommissioned generated Season 1 SFX/ambience pack.
## Confirms the generated layer is absent while the original score, voice-over,
## core gameplay SFX and canon Oath Stone three-knock cue remain available.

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
	# 1. The generated S1 pack must be physically absent.
	var generated_root: String = ProjectSettings.globalize_path("res://assets/audio/generated_s1")
	_assert(not DirAccess.dir_exists_absolute(generated_root), "Generated S1 audio pack directory must be removed")
	_assert(not ResourceLoader.exists("res://assets/audio/generated_s1/AUDIO_MANIFEST.json"), "Generated S1 audio manifest must be removed")
	_assert(S1RebootLevelBase.LEVEL_AMBIENCE_PATHS.is_empty(), "No generated ambience beds may be registered")
	_assert(AudioManager.current_ambience_path.is_empty(), "No ambience bed should be active")

	# 2. No generated S1 one-shot IDs may remain registered.
	for key_raw: Variant in AudioManager.SFX_PATHS.keys():
		var key_text: String = str(key_raw)
		_assert(not key_text.begins_with("s1_"), "Generated S1 SFX key remains registered: " + key_text)
	_assert(not AudioManager.SFX_PATHS.has(&"s1_mechanism_lever_pull"), "Generated mechanism sound must not remain registered")
	_assert(not AudioManager.SFX_PATHS.has(&"s1_story_memory_reveal_stinger"), "Generated story stinger must not remain registered")
	_assert(not AudioManager.SFX_PATHS.has(&"s1_story_finale_cliffhanger_stinger"), "Generated finale stinger must not remain registered")

	# 3. Legacy core effects and music remain available.
	for legacy_id: StringName in [&"pistol_shot", &"dagger_slash", &"footstep_wet", &"crate_knock_three", &"oath_stone_three_knocks"]:
		var legacy_stream: AudioStream = AudioManager._load_sfx_stream(legacy_id)
		_assert(legacy_stream != null, "Core legacy SFX must remain loadable: " + String(legacy_id))
	_assert(
		str(AudioManager.SFX_PATHS.get(&"oath_stone_three_knocks", "")) == str(AudioManager.SFX_PATHS.get(&"crate_knock_three", "")),
		"Oath Stone three knocks must reuse the existing Pier Nine three-knock recording"
	)
	var music_stream: AudioStream = AudioManager._load_music_stream(AudioManager.MUSIC_L1_EXPLORE)
	_assert(music_stream != null, "Original orchestral music must remain loadable")

	# 4. Stale generated calls must be silent, not resolve to a substitute.
	var previous_sfx3d: StringName = AudioManager.last_sfx3d_id
	AudioManager.play_sfx_3d(&"s1_mechanism_lever_pull", Vector3(4.0, 0.0, 0.0), 0.04, -2.0)
	_assert(AudioManager.last_sfx3d_id == previous_sfx3d, "A stale generated SFX call must not play or replace the last 3D SFX")

	# 5. The Oath Stone three-knock recording is restricted to L16.
	var previous_level: int = GameManager.current_level
	var previous_knocks: int = AudioManager.oath_knocks_play_count
	GameManager.current_level = 15
	AudioManager.play_sfx(&"oath_stone_three_knocks", 0.0, 0.0)
	_assert(AudioManager.oath_knocks_play_count == previous_knocks, "Oath Stone three knocks must be blocked outside L16")
	GameManager.current_level = 16
	AudioManager.play_sfx(&"oath_stone_three_knocks", 0.0, 0.0)
	_assert(AudioManager.oath_knocks_play_count == previous_knocks + 1, "Oath Stone three knocks must play exactly through the L16-only event")
	GameManager.current_level = previous_level

	# 6. Voice-over still works and ducks music/core effects during spoken lines.
	var vo_path: String = "res://assets/audio/voice/s1/l01/S1_L01_COMIC_02.ogg"
	var vo_started: bool = AudioManager.play_vo(vo_path, "test_s1_audio_pack | voice-over preservation")
	_assert(vo_started, "Voice-over must still accept a valid clip")
	_assert(AudioManager.last_vo_duration_sec > 0.1, "Voice-over duration must remain available")
	_assert(AudioManager._vo_player != null and AudioManager._vo_player.stream != null, "VoiceOverPlayer must retain its stream")
	_assert(AudioManager.is_vo_ducking(), "Voice-over must activate ducking")
	AudioManager.stop_vo()
	_assert(not AudioManager.is_vo_ducking(), "Stopping VO must release ducking")

	AudioManager.stop_all_sfx_3d()
	AudioManager.stop_all_ambience(true)
	if _failures.is_empty():
		print("PASS AUDIO PACK REMOVAL REGRESSION (%d checks)" % _passed)
		get_tree().quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for msg: String in _failures:
			print("  - " + msg)
		get_tree().quit(1)
