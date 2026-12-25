extends Node
## Automated end-to-end verification across ALL Season 1 Reboot Levels (L02->L03 handoff + L03-L16).
## Verifies scene load, opening comic, exact ending question, Mummy Lock (<14 zero physical mummies),
## 4-light cap, pit checkpoint recovery, interactables/shards/bosses, Oath Stone 3-knock echo (D02),
## finale end card (D07), and sequential unlock/coin/upgrade persistence.

const SCENES: Array[Dictionary] = [
	{"num": 3, "path": "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn", "q": "Who is selling the king's secret tonight?", "mummies": false},
	{"num": 4, "path": "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn", "q": "Why does Kareem fear this old stone?", "mummies": false, "shard": 1},
	{"num": 5, "path": "res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn", "q": "What is hidden behind the stone wall?", "mummies": false},
	{"num": 6, "path": "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn", "q": "What is hiding deeper inside the tomb?", "mummies": false, "boss": true},
	{"num": 7, "path": "res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn", "q": "Why is Khaled so afraid of the old iron?", "mummies": false},
	{"num": 8, "path": "res://scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn", "q": "Why was this warning carved backwards?", "mummies": false, "shard": 2},
	{"num": 9, "path": "res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn", "q": "What are they building with this stone?", "mummies": false},
	{"num": 10, "path": "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn", "q": "Who sent this machine to guard the quarry?", "mummies": false, "boss": true},
	{"num": 11, "path": "res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn", "q": "Why did Kareem save the man he was chasing?", "mummies": false},
	{"num": 12, "path": "res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn", "q": "How long has Tariq been lying to Jashu?", "mummies": false, "boss": true},
	{"num": 13, "path": "res://scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn", "q": "Why did Jashu see the golden cup?", "mummies": false},
	{"num": 14, "path": "res://scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn", "q": "What else has woken up beneath the mine?", "mummies": true, "shard": 3},
	{"num": 15, "path": "res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn", "q": "What will the Oath Stone show us?", "mummies": true, "shard": 4},
	{"num": 16, "path": "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn", "q": "Can Nour and Kareem save Jashu before the mountain closes?", "mummies": true, "boss": true, "finale": true},
]

var _failures: Array[String] = []
var _passed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()
	var save_backup: Dictionary = SaveManager.current_data.duplicate(true)
	var had_save: bool = FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH)
	var raw_backup: String = ""
	if had_save:
		var bf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.READ)
		if bf != null:
			raw_backup = bf.get_as_text()
			bf.close()

	# 0. Verify Level 02 ending card now enables NextLevelBtn -> Level 03.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["expedition_coins"] = 300
	CheckpointManager.clear_runtime_cache()
	var l02: S1RebootL02HallOfErasedFaces = (load("res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn") as PackedScene).instantiate() as S1RebootL02HallOfErasedFaces
	tree.root.add_child(l02)
	for _i: int in 3:
		await tree.process_frame
	l02.skip_active_comic()
	l02.complete_level()
	await tree.process_frame
	var l02_next: Button = l02.find_child("NextLevelBtn", true, false) as Button
	_assert(l02_next != null and l02_next.visible and not l02_next.disabled, "L02 NextLevelBtn missing or disabled")
	_assert(int(SaveManager.current_data.get("current_level", 0)) == 3, "L02 did not advance current_level to 3")
	_assert(SaveManager.is_level_unlocked(3) and not SaveManager.is_level_unlocked(4), "L02 should unlock only L3")
	l02.queue_free()
	await tree.process_frame

	# 1. Verify ALL 14 new reboot levels (L03-L16).
	for spec: Dictionary in SCENES:
		var num: int = int(spec["num"])
		var path: String = str(spec["path"])
		var exp_q: String = str(spec["q"])
		var allow_mummies: bool = bool(spec.get("mummies", false))
		var is_fin: bool = bool(spec.get("finale", false))

		SaveManager.current_data = SaveManager.create_default_save_data()
		SaveManager.current_data["campaign_started"] = true
		SaveManager.current_data["expedition_coins"] = 300
		SaveManager.current_data["upgrade_tiers"]["vitality"] = 1
		SaveManager.current_data["unlocked_levels"] = range(1, num + 1)
		CheckpointManager.clear_runtime_cache()

		var packed: PackedScene = load(path) as PackedScene
		_assert(packed != null, "L%02d failed to load: %s" % [num, path])
		if packed == null:
			continue
		var lvl: S1RebootLevelBase = packed.instantiate() as S1RebootLevelBase
		_assert(lvl != null, "L%02d root script mismatch" % num)
		tree.root.add_child(lvl)
		for _i: int in 4:
			await tree.process_frame

		_assert(lvl.level_num == num, "L%02d level_num mismatch (%d)" % [num, lvl.level_num])
		_assert(lvl.ending_question == exp_q, "L%02d ending question mismatch: '%s'" % [num, lvl.ending_question])
		_assert(lvl._comic_active and lvl._active_comic_kind == &"opening", "L%02d opening comic did not start" % num)
		lvl.skip_active_comic()
		for _i: int in 2:
			await tree.physics_frame

		# Mummy Lock verification!
		var mummy_cnt: int = 0
		for en: Node in lvl.enemies_root.get_children():
			if en is MummyEnemy:
				mummy_cnt += 1
		if allow_mummies:
			_assert(mummy_cnt > 0, "L%02d should contain physical MummyEnemy nodes" % num)
		else:
			_assert(mummy_cnt == 0, "L%02d Mummy Lock violated (found %d)" % [num, mummy_cnt])

		# 4-light cap verification.
		var vis_lights: int = 0
		for l: OmniLight3D in lvl._zone_lights:
			if l.visible:
				vis_lights += 1
		_assert(vis_lights <= 4, "L%02d exceeded 4 active lights (%d)" % [num, vis_lights])

		# Pit fall checkpoint recovery.
		lvl.player.global_position = Vector3(lvl.default_spawn.x, -12.0, 0.0)
		await tree.physics_frame
		_assert(lvl.player.global_position.y >= -1.0, "L%02d pit fall did not recover player" % num)

		# Interactable trigger sanity (levers, puzzles, shards, Oath Stone).
		for t: Dictionary in lvl._interact_targets:
			lvl.player.global_position = Vector3(float(t["x"]), 0.5, 0.0)
			lvl._refresh_contextual_prompt()
			lvl.trigger_active_interaction()
		if num == 16:
			_assert(lvl._oath_stone_echoed and lvl._oath_knock_count == 3, "L16 Oath Stone must echo exact 3 knocks (D02)")

		if spec.has("shard"):
			var sh_num: int = int(spec["shard"])
			_assert(lvl._shard_collected and int(SaveManager.current_data.get("scarab_shards", 0)) >= sh_num, "L%02d shard %d did not collect/persist" % [num, sh_num])

		# Verify boss stays inside its reboot arena bounds (not snapped to legacy x=96..152!).
		if bool(spec.get("boss", false)):
			_assert(lvl._boss_node != null, "L%02d boss node missing" % num)
			if lvl._boss_node != null:
				_assert(lvl._boss_node.global_position.x >= 25.0 and lvl._boss_node.global_position.x <= 90.0, "L%02d boss escaped arena bounds (x=%.1f)" % [num, lvl._boss_node.global_position.x])

		# Canon review checks: L12 workers + Rashid non-lethal surrender, L15 Kareem fighting ally, L16 Kareem non-lethal surrender.
		if num == 12:
			_assert(lvl._prison_workers.size() == 3, "L12 must include 3 quarry worker NPCs (got %d)" % lvl._prison_workers.size())
			var w0: Dictionary = lvl._prison_workers[0]
			_assert(w0.get("sprite") is AnimatedSprite3D, "L12 quarry workers must use AnimatedSprite3D")
			var rashid: BossDuelist = lvl._boss_node as BossDuelist
			_assert(rashid != null and rashid.non_lethal_defeat, "L12 Rashid must have non_lethal_defeat enabled")
			if rashid != null:
				rashid.take_melee_hit(9999, 0)
				_assert(rashid.is_surrendered and not rashid.is_dead and rashid.hp >= 1, "L12 Rashid must surrender ALIVE (D04)")
				_assert(rashid.sprite.animation == &"stagger", "L12 Rashid must not play death animation")
				_assert(lvl.workers_freed and lvl.rashid_captured_by_workers, "L12 freed quarry workers must capture Rashid")
		elif num == 15:
			_assert(lvl._allies.size() == 1, "L15 must include Kareem as a fighting ally")
			var k_ally: Dictionary = lvl._allies[0]
			_assert(k_ally.get("sprite") is AnimatedSprite3D, "L15 Kareem must use real AnimatedSprite3D, not capsule")
			var k_node: Node3D = k_ally.get("node") as Node3D
			var first_en: Node3D = lvl.enemies_root.get_child(0) as Node3D if lvl.enemies_root.get_child_count() > 0 else null
			if k_node != null and first_en != null:
				lvl.player.global_position = Vector3(first_en.global_position.x - 1.5, 0.2, 0.0)
				k_node.global_position = Vector3(first_en.global_position.x - 1.8, 0.0, 0.0)
				k_ally["cooldown"] = 0.0
				lvl._update_allies(0.05)
				_assert(lvl.ally_attacks_landed >= 1, "L15 Kareem ally must actively attack nearby enemies")
		elif num == 16:
			var kareem_b: BossDuelist = lvl._boss_node as BossDuelist
			_assert(kareem_b != null and kareem_b.non_lethal_defeat, "L16 Kareem must have non_lethal_defeat enabled")
			if kareem_b != null:
				kareem_b.take_melee_hit(9999, 0)
				_assert(kareem_b.is_surrendered and not kareem_b.is_dead and kareem_b.hp >= 1, "L16 Kareem duel must be non-lethal")
				_assert(kareem_b.sprite.animation == &"stagger", "L16 Kareem must not play death animation")

		# Coins & upgrades loaded cleanly (puzzles may grant +30 bonus coins!).
		_assert(lvl.player.gold >= 300 and lvl.player.gold == SaveManager.get_coins() and lvl.player.max_hp == 115, "L%02d lost seeded coins/upgrades (gold=%d, save=%d)" % [num, lvl.player.gold, SaveManager.get_coins()])
		var gold_before_complete: int = SaveManager.get_coins()

		# Complete level & verify ending card + sequential unlock only.
		lvl.complete_level()
		await tree.process_frame
		var q_lbl: Label = lvl.find_child("FinalQuestionLabel", true, false) as Label
		_assert(q_lbl != null and q_lbl.text == exp_q, "L%02d ending card question missing/mismatch" % num)
		var next_btn: Button = lvl.find_child("NextLevelBtn", true, false) as Button
		if is_fin:
			_assert(next_btn == null, "L16 finale should not show NextLevelBtn")
		else:
			_assert(next_btn != null and next_btn.visible and not next_btn.disabled, "L%02d NextLevelBtn missing/disabled" % num)
			_assert(SaveManager.is_level_unlocked(num + 1), "L%02d did not unlock next level" % num)
			if num + 2 <= 16:
				_assert(not SaveManager.is_level_unlocked(num + 2), "L%02d wrongly unlocked L%02d" % [num, num + 2])
		_assert(SaveManager.get_coins() == gold_before_complete and SaveManager.get_upgrade_tier("vitality") == 1, "L%02d completion wiped coins/upgrades" % num)

		lvl.queue_free()
		await tree.process_frame

	# Restore user save.
	CheckpointManager.clear_runtime_cache()
	if had_save:
		var rf: FileAccess = FileAccess.open(SaveManager.DEFAULT_SLOT_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(raw_backup)
			rf.close()
	elif FileAccess.file_exists(SaveManager.DEFAULT_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.DEFAULT_SLOT_PATH))
	SaveManager.current_data = save_backup

	if _failures.is_empty():
		print("ALL S1 REBOOT CAMPAIGN TESTS PASSED (%d checks across L02-L16)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		for f: String in _failures:
			print("  - " + f)
		tree.quit(1)
