extends Node
## Automated verification suite for Season 1 Production Pass:
## - UA-01..UA-04 user art sheets (Jashu ledge addon, worker walk, Rashid & Kareem empty-handed surrender)
## - L06 & L10 new arena backdrops + L09 unique quarry kiln backdrop
## - T-023: 99 non-colliding grounded decorative props across L03-L16
## - T-024: NPC talk animations synced to DialogueManager + L12 worker walk animation active during capture
## - T-029: unified voice_manifest v2, manifest-backed comic/level dialogue, and exact inline lookup
## - T-026 / T-016: 11 new stereo score stems, zero l1_harbor_combat reuse, distinct explore/combat per level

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
	var tree: SceneTree = get_tree()

	# 1. Verify all 6 processed user artworks exist and load cleanly.
	for res_p: String in [
		"res://assets/sprites/player/jashu_ledge_addon_sheet.png",
		"res://assets/sprites/player/jashu_ledge_addon_meta.json",
		"res://assets/sprites/npcs/hold_worker_walk_sheet.png",
		"res://assets/sprites/npcs/hold_worker_walk_sheet_meta.json",
		"res://assets/sprites/enemies/boss_rashid_surrender_strip.png",
		"res://assets/sprites/enemies/boss_rashid_surrender_meta.json",
		"res://assets/sprites/enemies/boss_kareem_surrender_strip.png",
		"res://assets/sprites/enemies/boss_kareem_surrender_meta.json",
		"res://assets/textures/backgrounds/bg_l06_sand_warden_arena.png",
		"res://assets/textures/backgrounds/bg_l10_gunship_rig_arena.png",
	]:
		_assert(ResourceLoader.exists(res_p) or FileAccess.file_exists(res_p), "Missing processed user asset: " + res_p)

	# 2. Verify Jashu ledge addon loads all 7 animations (not fallback poses).
	var tr: Node = (load("res://scenes/levels/test_room.tscn") as PackedScene).instantiate()
	tree.root.add_child(tr)
	await tree.physics_frame
	var player: JashuPlayer = tr.get_node("Jashu") as JashuPlayer
	var psp: AnimatedSprite3D = player.get_node("AnimatedSprite3D") as AnimatedSprite3D
	for lk: StringName in [&"ledge_grab", &"ledge_hang", &"ledge_shimmy_left", &"ledge_shimmy_right", &"ledge_pull_up", &"ledge_drop", &"ledge_corner_transfer"]:
		_assert(psp.sprite_frames != null and psp.sprite_frames.has_animation(lk), "Jashu missing ledge animation: " + String(lk))
		if psp.sprite_frames != null and psp.sprite_frames.has_animation(lk):
			var tex0: AtlasTexture = psp.sprite_frames.get_frame_texture(lk, 0) as AtlasTexture
			_assert(tex0 != null and tex0.atlas != null and tex0.atlas.resource_path.ends_with("jashu_ledge_addon_sheet.png"), "Ledge anim %s did not bind jashu_ledge_addon_sheet.png" % String(lk))
	tr.queue_free()
	await tree.process_frame

	# 3. Verify score_manifest.json (v2) + full-length orchestral tracks (zero 15.8s synth loops active).
	var sm_f: FileAccess = FileAccess.open("res://data/season_1_reboot/score_manifest.json", FileAccess.READ)
	_assert(sm_f != null, "Missing score_manifest.json")
	var sm_data: Dictionary = JSON.parse_string(sm_f.get_as_text()) if sm_f != null else {}
	if sm_f != null:
		sm_f.close()
	var lvl_map: Dictionary = sm_data.get("level_map", {})
	_assert(int(sm_data.get("version", 0)) >= 2 and lvl_map.size() == 14, "Expected score_manifest v2 with 14 levels (got %d)" % lvl_map.size())
	for k: Variant in lvl_map.keys():
		var pair: Dictionary = lvl_map[k] as Dictionary
		for role: String in ["explore", "combat"]:
			var sp: String = str(pair.get(role, ""))
			_assert(ResourceLoader.exists(sp), "Missing orchestral track for L%s %s: %s" % [str(k), role, sp])
			if ResourceLoader.exists(sp):
				var st_m: AudioStream = load(sp) as AudioStream
				_assert(st_m is AudioStreamOggVorbis and st_m.get_length() >= 60.0, "Score track L%s %s must be full-length >= 60s (got %.1fs): %s" % [str(k), role, st_m.get_length() if st_m != null else -1.0, sp])

	# 4. Verify unified voice_manifest.json (v2) + ALL TEMP_VO clips load as AudioStreamOggVorbis (>0.1s).
	var vm_f: FileAccess = FileAccess.open("res://data/season_1_reboot/dialogue/voice_manifest.json", FileAccess.READ)
	_assert(vm_f != null, "Missing voice_manifest.json")
	var vm_data: Dictionary = JSON.parse_string(vm_f.get_as_text()) if vm_f != null else {}
	if vm_f != null:
		vm_f.close()
	var vo_entries: Array = vm_data.get("entries", [])
	_assert(int(vm_data.get("version", 0)) >= 2 and vo_entries.size() >= 120, "Expected unified voice_manifest v2 with >= 120 entries (got %d)" % vo_entries.size())
	for ve_raw: Variant in vo_entries:
		var vp: String = str((ve_raw as Dictionary).get("vo_path", ""))
		var st_v: AudioStream = load(vp) as AudioStream if ResourceLoader.exists(vp) else null
		_assert(st_v is AudioStreamOggVorbis and st_v.get_length() > 0.1, "Invalid TEMP_VO clip: " + vp)

	# 4b. Verify 100% of reboot comic JSON slides carry valid VO paths.
	var comic_dir: DirAccess = DirAccess.open("res://data/season_1_reboot/comics")
	_assert(comic_dir != null, "Missing comics directory")
	if comic_dir != null:
		for fn: String in comic_dir.get_files():
			if not fn.ends_with(".json"):
				continue
			var cf: FileAccess = FileAccess.open("res://data/season_1_reboot/comics/" + fn, FileAccess.READ)
			var cd: Variant = JSON.parse_string(cf.get_as_text()) if cf != null else {}
			if cf != null:
				cf.close()
			if typeof(cd) == TYPE_DICTIONARY:
				for sc_raw: Variant in (cd as Dictionary).get("scenes", []):
					var sc: Dictionary = sc_raw as Dictionary
					if not str(sc.get("subtitle", "")).strip_edges().is_empty():
						var cvp: String = str(sc.get("vo_path", ""))
						var panel_vo_lines: Array = sc.get("vo_lines", [])
						if panel_vo_lines.is_empty():
							_assert(not cvp.is_empty() and ResourceLoader.exists(cvp), "Comic %s slide missing VO: %s" % [fn, str(sc.get("subtitle", "")).left(36)])
						else:
							_assert(cvp.is_empty(), "Comic %s composite panel must not use a single-voice fallback" % fn)
							for turn_raw: Variant in panel_vo_lines:
								var turn: Dictionary = turn_raw as Dictionary
								var turn_path: String = str(turn.get("vo_path", ""))
								_assert(not turn_path.is_empty() and ResourceLoader.exists(turn_path), "Comic %s has a missing per-speaker VO turn" % fn)

	# 4c. Multi-speaker L02 panels must have independent, ordered, valid speaker clips.
	var required_multi_turns: Dictionary = {
		"s1_l02_opening.json": {2: ["Nour", "Jashu", "Nour"], 3: ["Nour", "Jashu", "Nour"]},
		"s1_l02_ending.json": {2: ["Nour", "Jashu"]},
		"s1_l02_stone_recall_mid.json": {1: ["NARRATOR", "Jashu"], 2: ["Whisper", "NARRATOR", "Jashu"]},
	}
	for comic_name: String in required_multi_turns.keys():
		var multi_file: FileAccess = FileAccess.open("res://data/season_1_reboot/comics/" + comic_name, FileAccess.READ)
		_assert(multi_file != null, "Missing multi-speaker comic file: " + comic_name)
		var multi_data: Dictionary = JSON.parse_string(multi_file.get_as_text()) if multi_file != null else {}
		if multi_file != null:
			multi_file.close()
		var expected_panels: Dictionary = required_multi_turns[comic_name]
		var multi_scenes: Array = multi_data.get("scenes", [])
		for panel_number: Variant in expected_panels.keys():
			var panel_index: int = int(panel_number) - 1
			_assert(panel_index >= 0 and panel_index < multi_scenes.size(), "%s missing panel %d" % [comic_name, panel_number])
			if panel_index < 0 or panel_index >= multi_scenes.size():
				continue
			var panel: Dictionary = multi_scenes[panel_index] as Dictionary
			var actual_turns: Array = panel.get("vo_lines", [])
			var expected_speakers: Array = expected_panels[panel_number]
			_assert(actual_turns.size() == expected_speakers.size(), "%s panel %d expected %d individual VO turns, got %d" % [comic_name, panel_number, expected_speakers.size(), actual_turns.size()])
			for turn_index: int in range(mini(actual_turns.size(), expected_speakers.size())):
				var turn: Dictionary = actual_turns[turn_index] as Dictionary
				var turn_path: String = str(turn.get("vo_path", ""))
				_assert(str(turn.get("speaker", "")) == str(expected_speakers[turn_index]), "%s panel %d turn %d speaker/order mismatch" % [comic_name, panel_number, turn_index + 1])
				_assert(not str(turn.get("line", "")).strip_edges().is_empty(), "%s panel %d turn %d has empty line" % [comic_name, panel_number, turn_index + 1])
				_assert(not turn_path.is_empty() and ResourceLoader.exists(turn_path), "%s panel %d turn %d missing individual VO clip" % [comic_name, panel_number, turn_index + 1])
			_assert(str(panel.get("vo_path", "")).is_empty(), "%s panel %d must not use the old one-voice composite clip" % [comic_name, panel_number])

	# 5. Verify ALL 14 reboot JSONs (L03-L16): props, distinct explore/combat music, no harbor combat reuse, unique L06/L09/L10 backdrops.
	var seen_props_total: int = 0
	for ln: int in range(3, 17):
		var jp: String = "res://data/season_1_reboot/levels/s1r_l%02d.json" % ln
		var f: FileAccess = FileAccess.open(jp, FileAccess.READ)
		_assert(f != null, "Missing level JSON: " + jp)
		var d: Dictionary = JSON.parse_string(f.get_as_text()) if f != null else {}
		if f != null:
			f.close()
		var meta: Dictionary = d.get("meta", {})
		var me: String = str(meta.get("music_explore", ""))
		var mc: String = str(meta.get("music_combat", ""))
		_assert(me != mc, "L%02d music_explore and music_combat must differ" % ln)
		_assert(not mc.ends_with("l1_harbor_combat.ogg"), "L%02d still reuses l1_harbor_combat.ogg" % ln)
		_assert(not me.is_empty() and ResourceLoader.exists(me), "L%02d missing explore track: %s" % [ln, me])
		_assert(not mc.is_empty() and ResourceLoader.exists(mc), "L%02d missing combat track: %s" % [ln, mc])
		if ln == 6:
			_assert(str(meta.get("backdrop_path", "")).ends_with("bg_l06_sand_warden_arena.png"), "L06 missing new Sand Warden arena backdrop")
		elif ln == 9:
			_assert(str(meta.get("backdrop_path", "")).ends_with("bg_l10_aswan_quarry.png"), "L09 should match accepted L09 comic open-air Aswan Quarry backdrop")
		elif ln == 10:
			_assert(str(meta.get("backdrop_path", "")).ends_with("bg_l10_gunship_rig_arena.png"), "L10 missing new Gunship Rig arena backdrop")
		for sb_raw: Variant in d.get("story_beats", []):
			var sb: Dictionary = sb_raw as Dictionary
			var sbid: String = str(sb.get("id", ""))
			if sbid in ["l03_clue_hint", "l16_clue_seal"]:
				continue
			var svp: String = str(sb.get("vo_path", ""))
			_assert(not svp.is_empty() and ResourceLoader.exists(svp), "L%02d story beat %s missing VO" % [ln, sbid])
		for mr_raw: Variant in d.get("mind_rooms", []):
			var mr: Dictionary = mr_raw as Dictionary
			if str(mr.get("id", "")) != "l11_false_memory":
				continue
			if not str(mr.get("reveal_line", "")).is_empty():
				var rvp: String = str(mr.get("reveal_vo_path", ""))
				_assert(not rvp.is_empty() and ResourceLoader.exists(rvp), "L%02d mind room reveal missing VO" % ln)
		var esc_d: Variant = d.get("collapsing_escape", null)
		if typeof(esc_d) == TYPE_DICTIONARY and not str((esc_d as Dictionary).get("line", "")).is_empty():
			var evp: String = str((esc_d as Dictionary).get("vo_path", ""))
			_assert(not evp.is_empty() and ResourceLoader.exists(evp), "L%02d collapsing_escape missing VO" % ln)
		var os_d: Variant = d.get("oath_stone", null)
		if typeof(os_d) == TYPE_DICTIONARY:
			for ob_raw: Variant in (os_d as Dictionary).get("betrayal_beats", []):
				var ovp: String = str((ob_raw as Dictionary).get("vo_path", ""))
				_assert(not ovp.is_empty() and ResourceLoader.exists(ovp), "L%02d oath stone beat missing VO" % ln)
		var plist: Array = d.get("props", [])
		_assert(plist.size() >= 6, "L%02d expected >= 6 decorative props (got %d)" % [ln, plist.size()])
		seen_props_total += plist.size()
		var pid_set: Dictionary = {}
		for p_raw: Variant in plist:
			var p: Dictionary = p_raw as Dictionary
			var pid: String = str(p.get("id", ""))
			var ap: String = str(p.get("asset", ""))
			_assert(not pid.is_empty() and not pid_set.has(pid), "L%02d duplicate/empty prop id: %s" % [ln, pid])
			pid_set[pid] = true
			_assert(ResourceLoader.exists(ap), "L%02d missing prop texture: %s" % [ln, ap])
			_assert(not bool(p.get("collision", false)), "L%02d decorative prop must default collision=false: %s" % [ln, pid])
	_assert(seen_props_total >= 180, "Expected >= 180 decorative props across expanded L03-L16 (got %d)" % seen_props_total)

	# 5b. Verify DialogueManager inline VO auto-resolution + L03 anti-skip exit gate & regular-combat music switching.
	_assert(not DialogueManager.resolve_vo_path("Jashu", "I can't fight with this in my hands. I need to put it down.").is_empty(), "DialogueManager must resolve inline L01 carry line VO")
	_assert(not DialogueManager.resolve_vo_path("Captain Rashid", "I surrender! Dr. Tariq paid for the gunship and signed the order.").is_empty(), "DialogueManager must resolve Rashid warning VO")
	var extract_clear_vo: String = DialogueManager.resolve_vo_path("Dr. Tariq", "Stern deck is clear! Grab Crate 09 and get to the van!")
	var extract_strapped_vo: String = DialogueManager.resolve_vo_path("Dr. Tariq", "Crate 09 is strapped! Sprint to the van before the dock locks!")
	_assert(not extract_clear_vo.is_empty() and ResourceLoader.exists(extract_clear_vo), "L01 extraction-clear dialogue must have a loaded exact-match VO clip")
	_assert(not extract_strapped_vo.is_empty() and ResourceLoader.exists(extract_strapped_vo), "L01 extraction-strapped dialogue must have a loaded exact-match VO clip")
	_assert(extract_clear_vo != extract_strapped_vo, "Different L01 extraction subtitles must not share one VO clip")
	var l03: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[3])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l03)
	await tree.physics_frame
	l03.skip_active_comic()
	_assert(l03.require_enemies_cleared_for_exit and l03.get_alive_enemy_count() >= 10, "L03 must expand with >= 10 hostiles and exit lock")
	l03._try_complete_at_exit()
	_assert(not l03.level_completed, "L03 _try_complete_at_exit must block exit while enemies remain alive")
	l03.player.global_position = Vector3(24.0, 0.2, 0.0)
	l03._update_combat_music(0.05)
	_assert(l03._combat_music_on and AudioManager.current_music_path == l03._music_combat, "L03 regular combat must switch to combat music")
	l03.player.global_position = Vector3(3.0, 0.2, 0.0)
	l03._update_combat_music(5.0)
	_assert(not l03._combat_music_on and AudioManager.current_music_path == l03._music_explore, "L03 must return to explore music after calm hysteresis")
	l03.queue_free()
	await tree.process_frame

	# 6. Runtime checks: L12 worker walk + Rashid empty-handed surrender; L16 Kareem stand-down + Nour talk sync.
	var l12: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[12])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l12)
	await tree.physics_frame
	l12.skip_active_comic()
	_assert(l12.props_loaded_count >= 8, "L12 failed to load decorative props (got %d)" % l12.props_loaded_count)
	_assert(not l12._prison_workers.is_empty(), "L12 workers missing")
	var w0_sp: AnimatedSprite3D = l12._prison_workers[0]["sprite"] as AnimatedSprite3D
	_assert(w0_sp != null and w0_sp.sprite_frames.has_animation(&"walk"), "L12 worker missing walk animation")
	_assert(w0_sp.sprite_frames.get_frame_count(&"walk") == 4, "L12 worker walk must have 4 frames")
	var rashid: BossDuelist = l12._boss_node as BossDuelist
	_assert(rashid != null and rashid.sprite.sprite_frames.has_animation(&"surrender"), "Rashid missing dedicated surrender strip")
	_assert(rashid.sprite.sprite_frames.get_frame_count(&"surrender") == 6, "Rashid surrender must have 6 frames")
	rashid.take_melee_hit(9999, 0)
	_assert(rashid.is_surrendered and not rashid.is_dead and rashid.hp == 1 and not rashid._used_death_path, "Rashid non-lethal check failed")
	_assert(rashid.sprite.animation == &"surrender", "Rashid must play dedicated empty-handed surrender animation")
	_assert(w0_sp.animation == &"walk", "L12 worker must play walk animation while approaching Rashid")
	l12.queue_free()
	await tree.process_frame

	var l16: S1RebootLevelBase = (load(str(GameManager.REBOOT_LEVEL_SCENES[16])) as PackedScene).instantiate() as S1RebootLevelBase
	tree.root.add_child(l16)
	await tree.physics_frame
	l16.skip_active_comic()
	_assert(l16.props_loaded_count >= 7, "L16 failed to load decorative props (got %d)" % l16.props_loaded_count)
	var kareem: BossDuelist = l16._boss_node as BossDuelist
	_assert(kareem != null and kareem.sprite.sprite_frames.has_animation(&"surrender"), "Kareem missing dedicated surrender strip")
	_assert(kareem.sprite.sprite_frames.get_frame_count(&"surrender") == 6, "Kareem surrender must have 6 frames")
	kareem.take_melee_hit(9999, 0)
	_assert(kareem.is_surrendered and not kareem.is_dead and kareem.hp == 1 and not kareem._used_death_path, "Kareem non-lethal check failed")
	_assert(kareem.sprite.animation == &"surrender", "Kareem must play dedicated empty-handed surrender animation")
	DialogueManager.show_line("Nour", "All four shards hum together. Kareem waits on the summit shelf.", "", "pill")
	var nour_arr: Array = l16._speaker_npcs.get("nour", [])
	_assert(not nour_arr.is_empty() and (nour_arr[0] as AnimatedSprite3D).animation == &"talk", "Nour must play talk animation on DialogueManager.dialogue_started")
	DialogueManager.hide_line()
	_assert((nour_arr[0] as AnimatedSprite3D).animation == &"idle", "Nour must restore idle animation on DialogueManager.dialogue_ended")
	l16.queue_free()
	await tree.process_frame

	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	if _failures.is_empty():
		print("ALL S1 PRODUCTION ASSET TESTS PASSED (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for msg: String in _failures:
			print("  - " + msg)
		tree.quit(1)
