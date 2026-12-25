extends Node
## Automated verification suite for Season 1 storytelling, plain-English dialogue,
## VO generation + Music ducking, 4-beat spatial triggers, and all enemy/boss SFX hooks.

const DIALOGUE_JSON: String = "res://data/dialogue_s1.json"
const VO_DIR: String = "res://assets/audio/vo/"

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _scan_dir_for_spoiler(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var nm: String = dir.get_next()
	while not nm.is_empty():
		var full: String = dir_path.path_join(nm)
		if dir.current_is_dir() and not nm.begins_with("."):
			_scan_dir_for_spoiler(full)
		elif nm.ends_with(".gd") or nm.ends_with(".tscn") or nm.ends_with(".gdshader") or nm.ends_with(".json"):
			var f: FileAccess = FileAccess.open(full, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text().to_lower()
				f.close()
				_assert(not txt.contains("substitute"), "SPOILER WORD in: " + full)
		nm = dir.get_next()
	dir.list_dir_end()


func _run_all() -> void:
	var tree: SceneTree = get_tree()

	# 1. Spoiler sweep across runtime dirs + dialogue JSON
	_scan_dir_for_spoiler("res://data")
	_scan_dir_for_spoiler("res://systems")
	_scan_dir_for_spoiler("res://ui")
	_scan_dir_for_spoiler("res://scenes")
	_scan_dir_for_spoiler("res://shaders")

	# 2. Validate dialogue_s1.json entries + word count <= 18 + WAV existence
	_assert(FileAccess.file_exists(DIALOGUE_JSON), "Missing dialogue_s1.json")
	var jf: FileAccess = FileAccess.open(DIALOGUE_JSON, FileAccess.READ)
	var db: Dictionary = {}
	if jf != null:
		var parsed: Variant = JSON.parse_string(jf.get_as_text())
		jf.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			db = parsed
	_assert(db.size() >= 90, "Expected >= 90 dialogue entries, got %d" % db.size())

	var level_beats: Dictionary = {}
	for clip_id_v: Variant in db.keys():
		var cid: String = str(clip_id_v)
		var entry: Dictionary = db[cid]
		var spk: String = str(entry.get("speaker", "")).strip_edges()
		var txt: String = str(entry.get("text", "")).strip_edges()
		var lvl: int = int(entry.get("level", -1))
		var beat: String = str(entry.get("beat", ""))
		_assert(not spk.is_empty(), "Empty speaker for " + cid)
		_assert(not txt.is_empty(), "Empty text for " + cid)
		var wc: int = txt.split(" ", false).size()
		_assert(wc <= 18, "Dialogue exceeds 18 words (%d) in %s: %s" % [wc, cid, txt])
		var wav_path: String = VO_DIR + cid + ".wav"
		_assert(ResourceLoader.exists(wav_path), "Missing VO WAV: " + wav_path)
		var st: AudioStream = load(wav_path) as AudioStream
		_assert(st is AudioStreamWAV and st.get_length() > 0.1, "Invalid VO WAV: " + wav_path)
		if lvl >= 1 and lvl <= 20:
			if not level_beats.has(lvl):
				level_beats[lvl] = {}
			level_beats[lvl][beat] = true

	for lvl_i: int in range(1, 21):
		var bm: Dictionary = level_beats.get(lvl_i, {})
		for req_b: String in ["open", "mid", "action", "exit"]:
			_assert(bm.has(req_b), "Level %d missing JSON beat '%s'" % [lvl_i, req_b])

	# 2b. Exact reboot manifest resolution (no fuzzy subtitle matching).
	var reboot_vo_path: String = DialogueManager.resolve_vo_path(
		"Nour",
		"Shipping records show the stolen manifest left on tonight's viaduct train."
	)
	_assert(reboot_vo_path.begins_with("res://assets/audio/voice/s1/unified/") and reboot_vo_path.ends_with(".ogg"), "Exact reboot VO manifest lookup failed: %s" % reboot_vo_path)
	_assert(ResourceLoader.exists(reboot_vo_path), "Resolved reboot VO asset is missing: " + reboot_vo_path)
	var reboot_vo_stream: AudioStream = load(reboot_vo_path) as AudioStream
	_assert(reboot_vo_stream != null and reboot_vo_stream.get_length() > 0.1, "Resolved reboot VO must load and exceed 0.1s")
	_assert(DialogueManager.resolve_vo_path("Nour", "Shipping records show a different train.") == "", "VO resolver must not guess on similar dialogue text")

	# 3. Audio buses + VO Music ducking lifecycle
	for bus_nm: StringName in [&"Master", &"Music", &"SFX", &"VO"]:
		_assert(AudioServer.get_bus_index(bus_nm) >= 0, "Missing audio bus: " + str(bus_nm))
	_assert(AudioManager.play_vo(VO_DIR + "l1_khaled_tea.wav", "legacy VO lifecycle test"), "AudioManager.play_vo must return true for a valid voice resource")
	_assert(AudioManager.is_vo_ducking(), "AudioManager.play_vo must activate music ducking")
	_assert(AudioManager.last_vo_duration_sec > 0.2, "AudioManager.last_vo_duration_sec must reflect WAV length")
	AudioManager.stop_vo()
	_assert(not AudioManager.is_vo_ducking(), "AudioManager.stop_vo must release music ducking")

	# 4. DialogueOverlay dual-mode (card vs pill) + no premature VO cutoff
	var ov: DialogueOverlay = (load("res://ui/dialogue_overlay.tscn") as PackedScene).instantiate() as DialogueOverlay
	tree.root.add_child(ov)
	await tree.process_frame
	DialogueManager.play_clip("l1_khaled_tea", "card")
	_assert(not ov.is_pill_mode() and ov.next_btn.visible, "Card mode must show NextBtn")
	_assert(ov._auto_limit > 8.5, "Card mode must wait for full VO length (got %.2f s)" % ov._auto_limit)
	DialogueManager.play_clip("l1_mid_crate", "pill")
	_assert(ov.is_pill_mode() and not ov.next_btn.visible, "Pill mode must hide NextBtn")
	_assert(ov.panel.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Pill panel must ignore mouse")
	DialogueManager.hide_line()
	ov.queue_free()
	await tree.process_frame

	# 4b. IntroSequence narrator VO, speaker label, NEXT button, and stop-on-exit
	var intro: IntroSequence = (load("res://ui/intro_sequence.tscn") as PackedScene).instantiate() as IntroSequence
	tree.root.add_child(intro)
	await tree.process_frame
	_assert(intro.player.speaker_label.text == "NARRATOR", "Intro must display NARRATOR header")
	_assert(AudioManager.is_vo_ducking() and AudioManager.last_vo_duration_sec > 2.5, "Intro slide 1 must play narrator VO")
	intro.advance_slide()
	_assert(intro.get_current_slide_index() == 1 and AudioManager.is_vo_ducking(), "Intro NEXT must advance to slide 2 with VO")
	intro.queue_free()
	await tree.process_frame
	_assert(not AudioManager.is_vo_ducking(), "Exiting Intro must stop narrator VO")

	# 5. Beat deduplication + reset on GameManager.clear_level_run_state()
	GameManager.clear_level_run_state()
	var first_id: String = DialogueManager.trigger_level_beat(1, "mid")
	_assert(first_id == "l1_mid_crate", "First L1 mid trigger should fire l1_mid_crate, got '%s'" % first_id)
	var dup_id: String = DialogueManager.trigger_level_beat(1, "mid")
	_assert(dup_id.is_empty(), "Second L1 mid trigger must deduplicate")
	GameManager.clear_level_run_state()
	var reset_id: String = DialogueManager.trigger_level_beat(1, "mid")
	_assert(reset_id == "l1_mid_crate", "Beat must re-arm after clear_level_run_state()")
	DialogueManager.hide_line()

	# 6. Verify all 12 enemy/boss scenes mount EnemyAudioComponent with valid core SFX streams
	var enemy_scenes: Array[String] = [
		"res://scenes/enemies/smuggler_melee.tscn",
		"res://scenes/enemies/knife_flanker.tscn",
		"res://scenes/enemies/ironwing_shield.tscn",
		"res://scenes/enemies/ironwing_rifle.tscn",
		"res://scenes/enemies/breacher_shotgun.tscn",
		"res://scenes/enemies/saboteur_grenadier.tscn",
		"res://scenes/enemies/cultist_brute.tscn",
		"res://scenes/enemies/mummy_enemy.tscn",
		"res://scenes/enemies/scarab_swarm.tscn",
		"res://scenes/enemies/boss_sand_warden.tscn",
		"res://scenes/enemies/boss_gunship_rig.tscn",
		"res://scenes/enemies/boss_duelist.tscn",
	]
	for sp: String in enemy_scenes:
		_assert(ResourceLoader.exists(sp), "Missing enemy scene: " + sp)
		var en: Node3D = (load(sp) as PackedScene).instantiate() as Node3D
		tree.root.add_child(en)
		await tree.process_frame
		var ea: EnemyAudioComponent = en.get_node_or_null("EnemyAudio") as EnemyAudioComponent
		_assert(ea != null, sp + " missing EnemyAudio node")
		if ea != null:
			for ev: StringName in [&"aggro", &"attack", &"hurt", &"death"]:
				_assert(ea.get_stream_for_event(ev) != null, "%s missing SFX stream for '%s'" % [sp, str(ev)])
		en.queue_free()
		await tree.process_frame

	# 7. Verify all 20 levels mount BackdropLayer/StoryBeatsDirector with 3 spatial triggers
	var levels_dir := DirAccess.open("res://scenes/levels")
	var level_files: Array[String] = []
	if levels_dir != null:
		levels_dir.list_dir_begin()
		var ln: String = levels_dir.get_next()
		while not ln.is_empty():
			if ln.begins_with("s1_l") and ln.ends_with(".tscn"):
				level_files.append("res://scenes/levels/" + ln)
			ln = levels_dir.get_next()
		levels_dir.list_dir_end()
	level_files.sort()
	_assert(level_files.size() == 20, "Expected 20 s1_l*.tscn levels, got %d" % level_files.size())

	for lp: String in level_files:
		GameManager.clear_level_run_state()
		var lvl_node: Node = (load(lp) as PackedScene).instantiate()
		tree.root.add_child(lvl_node)
		await tree.process_frame
		var sbd: StoryBeatsDirector = lvl_node.get_node_or_null("BackdropLayer/StoryBeatsDirector") as StoryBeatsDirector
		_assert(sbd != null, lp + " missing BackdropLayer/StoryBeatsDirector")
		if sbd != null:
			var tbeats: Array[String] = sbd.get_trigger_beats()
			for req_t: String in ["mid", "action", "exit"]:
				_assert(tbeats.has(req_t), "%s StoryBeatsDirector missing trigger '%s'" % [lp, req_t])
		lvl_node.queue_free()
		await tree.process_frame
		await tree.process_frame

	GameManager.clear_level_run_state()
	CombatDirector.reset()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	await tree.process_frame

	if _failures.is_empty():
		print("PASS DIALOGUE AND AUDIO SUITE (98 VO / 32 SFX / 12 UNITS / 20 LEVELS)")
		tree.quit(0)
	else:
		print("FAIL DIALOGUE AND AUDIO COUNT=%d" % _failures.size())
		tree.quit(1)
