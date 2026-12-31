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


func _verify_surrendered_untargetable(lvl: S1RebootLevelBase, boss: BossDuelist, tag: String) -> void:
	var p: JashuPlayer = lvl.player
	p.global_position = Vector3(boss.global_position.x - 2.0, 0.2, 0.0)
	p.facing = 1
	p.ammo_mag = 12
	p._fire_cooldown = 0.0
	p._is_reloading = false
	boss.is_engaged = true
	await get_tree().physics_frame
	_assert(p.get_valid_lock_targets().has(boss), "%s must be targetable before surrender" % tag)
	for _ci: int in maxi(1, p.get_valid_lock_targets().size()):
		p.cycle_target(1)
		if p.get_locked_target() == boss:
			break
	p._update_aim_direction()
	_assert(p.get_locked_target() == boss, "%s must lock before surrender" % tag)

	# Trigger non-lethal surrender.
	boss.take_melee_hit(9999, 0)
	_assert(boss.is_surrendered and not boss.is_dead and boss.hp >= 1, "%s must surrender ALIVE" % tag)
	_assert(not boss._used_death_path, "%s must never enter _die()" % tag)
	_assert(boss.sprite.animation in [&"surrender", &"stagger"] and boss.sprite.animation != &"death", "%s must play dedicated surrender (or stagger fallback), never death" % tag)
	_assert(boss._dropped_weapon != null and is_instance_valid(boss._dropped_weapon), "%s must drop provisional weapon prop" % tag)

	# Stale lock/snap references must clear immediately.
	p._locked_target = boss
	p._aim_snap_target = boss
	_assert(p.get_locked_target() == null, "%s get_locked_target() must clear stale surrendered ref" % tag)
	p._locked_target = boss
	p._aim_snap_target = boss
	p._update_aim_direction()
	_assert(p._locked_target != boss and p._aim_snap_target != boss, "%s _update_aim_direction() must clear surrendered refs" % tag)
	_assert(not p.get_valid_lock_targets().has(boss), "%s must be excluded from get_valid_lock_targets()" % tag)
	p._try_snap_target_by_ray_dir(p.global_position + Vector3(0.0, 1.15, 0.0), Vector2(1.0, 0.0))
	_assert(p._aim_snap_target != boss, "%s must be excluded from _try_snap_target_by_ray_dir()" % tag)
	_assert(p._find_auto_aim_target() != boss, "%s must be excluded from _find_auto_aim_target()" % tag)
	_assert(p._find_quick_tap_bg_target() != boss, "%s must be excluded from _find_quick_tap_bg_target()" % tag)
	_assert(p._find_point_blank_enemy() != boss, "%s must be excluded from _find_point_blank_enemy()" % tag)
	_assert(p._find_executable_target() != boss, "%s must be excluded from _find_executable_target()" % tag)
	if p.camera != null and not p.camera.is_position_behind(boss.global_position + Vector3(0.0, 1.15, 0.0)):
		var sp: Vector2 = p.camera.unproject_position(boss.global_position + Vector3(0.0, 1.15, 0.0))
		_assert(p._find_screen_snap_enemy(sp) != boss, "%s must be excluded from _find_screen_snap_enemy()" % tag)

	# Direct damage & gun shots must leave surrendered boss alive at HP == 1.
	boss.take_melee_hit(50, 50)
	boss.take_bullet_hit(50, true)
	p._apply_pistol_hit_on_collider(boss, boss.global_position + Vector3(0.0, 1.2, 0.0), p.global_position, true)
	p._aim_snap_target = boss
	p.request_shoot()
	_assert(boss.hp == 1 and not boss.is_dead and boss.is_surrendered, "%s must stay alive at hp=1 after post-surrender hits" % tag)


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

		# Pit fall decrements a life, opens DeathScreen, and recovers cleanly at checkpoint.
		var lives_before_pit: int = GameManager.lives
		lvl.player.global_position = Vector3(lvl.default_spawn.x, -12.0, 0.0)
		await tree.physics_frame
		_assert(GameManager.lives == lives_before_pit - 1, "L%02d pit fall did not decrement lives (%d -> %d)" % [num, lives_before_pit, GameManager.lives])
		for ch: Node in lvl.get_children():
			if ch is DeathScreen:
				ch.queue_free()
		lvl.respawn_at_active_checkpoint()
		await tree.physics_frame
		_assert(lvl.player.global_position.y >= -1.0, "L%02d pit fall respawn did not recover player" % num)
		GameManager.reset_lives()

		# Interactable trigger sanity (levers, puzzles, shards, Oath Stone).
		# Skip l12_cell_lever and mind_room entries here so dedicated L11/L12 blocks test their full flows cleanly.
		for t: Dictionary in lvl._interact_targets:
			var t_id: String = str(t.get("id", ""))
			if num == 12 and t_id == "l12_cell_lever":
				continue
			if t.get("kind", &"") == &"mind_room":
				continue
			if num == 10 and t_id == "l10_power_lever":
				continue
			if t.get("kind", &"") == &"puzzle":
				var pz_kit: PuzzleComponentKit = t.get("kit", null) as PuzzleComponentKit
				var req_pwr: String = str(t.get("requires_power", ""))
				if not req_pwr.is_empty():
					GameManager.set_active_power(StringName(req_pwr))
				var req_key: String = str(t.get("requires_key_item", ""))
				if not req_key.is_empty() and not lvl.has_key_item(req_key):
					continue
				lvl.player.global_position = Vector3(float(t["x"]), 0.5, 0.0)
				lvl._refresh_contextual_prompt()
				lvl.trigger_active_interaction()
				if pz_kit != null and not pz_kit.is_solved:
					_assert(lvl.is_puzzle_overlay_open(), "L%02d puzzle '%s' must open GlyphPuzzleOverlay instead of one-press auto-solving" % [num, t_id])
					var ov: GlyphPuzzleOverlay = lvl.get_active_puzzle_overlay()
					if ov != null:
						for step_s: Variant in (t.get("seq", []) as Array):
							ov.submit_symbol(str(step_s))
						if lvl.is_puzzle_overlay_open():
							ov.close()
				continue
			lvl.player.global_position = Vector3(float(t["x"]), 0.5, 0.0)
			lvl._refresh_contextual_prompt()
			lvl.trigger_active_interaction()
		if num == 16:
			_assert(lvl._oath_stone_echoed and lvl._oath_knock_count == 3, "L16 Oath Stone must echo exact 3 knocks (D02)")
			_assert(lvl.oath_betrayal_beats_recorded == 5, "L16 Oath Stone must record all 5 Tariq betrayal revelations (got %d)" % lvl.oath_betrayal_beats_recorded)
			_assert(lvl.cave_sealed, "L16 Oath Stone must trigger cave collapse seal-in")
			var seal_blk: StaticBody3D = lvl.find_child("CaveSealBlock", true, false) as StaticBody3D
			_assert(seal_blk != null and seal_blk.collision_layer == 1, "L16 CaveSealBlock must physically seal cavern")
			var end_f: FileAccess = FileAccess.open("res://data/season_1_reboot/comics/s1_l16_ending.json", FileAccess.READ)
			var end_j: Variant = JSON.parse_string(end_f.get_as_text()) if end_f != null else {}
			if end_f != null:
				end_f.close()
			var end_scenes: Array = (end_j as Dictionary).get("scenes", []) if typeof(end_j) == TYPE_DICTIONARY else []
			_assert(end_scenes.size() == 6, "L16 ending comic must present 6 betrayal/seal/rescue scenes (got %d)" % end_scenes.size())

		# T-013 checks: >= 2 checkpoints, zero non-colliding BoxMesh wall slabs, zero capsule NPCs across L03-L16.
		_assert(lvl.spawned_checkpoint_count >= 2, "L%02d must have >= 2 checkpoints (got %d)" % [num, lvl.spawned_checkpoint_count])
		for w_raw: Variant in (lvl.level_data.get("walls", []) as Array):
			_assert(int((w_raw as Dictionary).get("layer", 0)) != 0, "L%02d must not contain decorative layer=0 BoxMesh wall slabs" % num)
		for npc_node: Node in lvl.npcs_root.get_children():
			var has_anim_sp: bool = false
			for nc: Node in npc_node.get_children():
				if nc is AnimatedSprite3D:
					has_anim_sp = true
			_assert(has_anim_sp, "L%02d NPC '%s' must use AnimatedSprite3D, not capsule" % [num, npc_node.name])

		# D06 / T-012 checks: L10 has zero quarry turrets, active power pylon disabled via lever, Gunship intact, and post-boss collapsing escape.
		if num == 10:
			_assert(lvl.spawned_chain_count >= 1 and lvl.spawned_ledge_count >= 1 and lvl.spawned_wall_run_count >= 1, "L10 must include quarry chain, ledge, and wall-run")
			_assert(lvl.spawned_unstable_count >= 5, "L10 must include collapsing gantry bridge slabs")
			_assert(lvl._turrets.is_empty(), "L10 must NOT contain quarry turrets (D06)")
			_assert(lvl._pylons.has("ArenaPylon_1") and not bool((lvl._pylons["ArenaPylon_1"] as Dictionary)["disabled"]), "L10 ArenaPylon_1 must start powered")
			_assert(lvl._boss_node != null and not bool(lvl._boss_node.get("is_dead")) and bool(lvl._boss_node.get("pylon_support_active")), "L10 Gunship must start alive with pylon support active")
			lvl.player.global_position = Vector3(20.5, 0.2, 0.0)
			lvl._refresh_contextual_prompt()
			lvl.trigger_active_interaction()
			_assert(bool((lvl._pylons["ArenaPylon_1"] as Dictionary)["disabled"]), "L10 l10_power_lever must disable ArenaPylon_1")
			_assert(lvl._boss_node != null and not bool(lvl._boss_node.get("is_dead")) and not bool(lvl._boss_node.get("pylon_support_active")), "Disabling pylon must keep Gunship alive and disable its pylon boost")
			_assert(not lvl.escape_sequence_active, "L10 collapsing escape must wait until gunship falls")
			if lvl._boss_node != null and lvl._boss_node.has_method(&"take_bullet_hit"):
				lvl._on_boss_defeated()
			_assert(lvl.escape_sequence_active, "L10 gunship defeat must trigger collapsing crane escape")
			_assert(lvl.find_child("CollapseStone_105", true, false) != null, "L10 collapsing escape must spawn falling stone hazards")

		# T-010 checks: L11 full 3-step Mind Room Lie Breaker false-memory reveal (D05).
		if num == 11:
			var echo_gate: StaticBody3D = lvl._gates.get("EchoSealGate", null) as StaticBody3D
			_assert(echo_gate != null and echo_gate.collision_layer != 0, "L11 EchoSealGate must start locked")
			var mr: MindRoomOverlay = lvl.open_mind_room_by_id("l11_false_memory")
			_assert(mr != null and mr._steps.size() == 3, "L11 Mind Room must open with 3 steps (BEFORE/EVENT/AFTER)")
			if mr != null:
				mr.set_step(1)
				mr.select_clue(&"clue_winch_cut_lie")
				var shattered: bool = mr.attempt_shatter_selected()
				_assert(shattered, "L11 EVENT lie clue must shatter inside Mind Room")
				_assert(lvl.mind_lies_broken_here >= 1, "L11 mind_lies_broken_here must increment")
				_assert(GameManager.current_mind_lie_ids.has("clue_winch_cut_lie"), "L11 shattered lie must record in GameManager")
				_assert(echo_gate != null and echo_gate.collision_layer == 0, "L11 EchoSealGate must unlock after shattering false memory")
				mr.close()
				await tree.process_frame
				_assert(not tree.paused, "L11 closing Mind Room must unpause tree")

		# T-022 checks: deep foundation skirts, optional caches, and real L05/L08/L15 puzzle gates.
		_assert((lvl.level_data.get("pickups", {}).get("chests", []) as Array).size() >= 2, "L%02d must include >= 2 chests (main + optional discovery)" % num)
		var first_floor_id: String = str((lvl.level_data.get("floors", [{}])[0] as Dictionary).get("id", ""))
		_assert(lvl.world_root.has_node(first_floor_id + "_Skirt"), "L%02d missing deep foundation skirt under %s" % [num, first_floor_id])
		if num == 5:
			_assert(lvl._gates.has("CounterweightGate") and bool(lvl._gate_open_state.get("CounterweightGate", false)), "L05 CounterweightGate must exist and unlock via l05_counterweight_puzzle")
		elif num == 8:
			_assert(lvl._gates.has("MuralSealGate") and bool(lvl._gate_open_state.get("MuralSealGate", false)), "L08 MuralSealGate must exist and unlock via l08_reversed_puzzle")
		elif num == 15:
			_assert(lvl.has_key_item("l15_tariq_keycard"), "L15 Tariq keycard must be collectible before shrine lock")
			# Ensure keycard-gated shrine lock is solved only after keycard collection.
			var l15_lock_t: Dictionary = {}
			for lt: Dictionary in lvl._interact_targets:
				if str(lt.get("id", "")) == "l15_shrine_lock":
					l15_lock_t = lt
			if not l15_lock_t.is_empty() and not (l15_lock_t["kit"] as PuzzleComponentKit).is_solved:
				lvl.player.global_position = Vector3(float(l15_lock_t["x"]), 0.5, 0.0)
				lvl._refresh_contextual_prompt()
				lvl.trigger_active_interaction()
				var ov15: GlyphPuzzleOverlay = lvl.get_active_puzzle_overlay()
				if ov15 != null:
					for s15: Variant in (l15_lock_t.get("seq", []) as Array):
						ov15.submit_symbol(str(s15))
			_assert(lvl._gates.has("ShrineVaultGate") and bool(lvl._gate_open_state.get("ShrineVaultGate", false)), "L15 ShrineVaultGate must exist and unlock via l15_shrine_lock")
		elif num == 10:
			_assert(lvl.world_root.has_node("QuarryFlankWall_SupportL") and lvl.world_root.has_node("QuarryFlankWall_SupportR"), "L10 QuarryFlankWall must have grounded support posts")

		if spec.has("shard"):
			var sh_num: int = int(spec["shard"])
			_assert(lvl._shard_collected and int(SaveManager.current_data.get("scarab_shards", 0)) >= sh_num, "L%02d shard %d did not collect/persist" % [num, sh_num])

		# Verify boss stays inside its reboot arena bounds at the final deck!
		if bool(spec.get("boss", false)):
			_assert(lvl._boss_node != null, "L%02d boss node missing" % num)
			if lvl._boss_node != null:
				var bmin: float = float(lvl._boss_node.get("arena_min_x")) - 2.0 if "arena_min_x" in lvl._boss_node else 25.0
				var bmax: float = float(lvl._boss_node.get("arena_max_x")) + 2.0 if "arena_max_x" in lvl._boss_node else lvl.exit_x
				_assert(lvl._boss_node.global_position.x >= bmin and lvl._boss_node.global_position.x <= bmax, "L%02d boss escaped arena bounds (x=%.1f, [%.1f..%.1f])" % [num, lvl._boss_node.global_position.x, bmin, bmax])
				_assert(lvl._boss_node.global_position.x >= lvl.exit_x - 80.0, "L%02d boss should sit in final arena near exit (x=%.1f exit=%.1f)" % [num, lvl._boss_node.global_position.x, lvl.exit_x])

		# Canon review checks: L12 lever->workers->approach capture + Rashid non-lethal surrender,
		# L15 Kareem follow/attack/no-block/no-friendly-dmg, L16 Kareem non-lethal surrender + OathGate.
		if num == 12:
			_assert(lvl._prison_workers.size() == 3, "L12 must include 3 quarry worker NPCs (got %d)" % lvl._prison_workers.size())
			var w0: Dictionary = lvl._prison_workers[0]
			_assert(w0.get("sprite") is AnimatedSprite3D, "L12 quarry workers must use AnimatedSprite3D")
			var cell_gate: StaticBody3D = lvl._gates.get("CellGate", null) as StaticBody3D
			_assert(cell_gate != null and cell_gate.collision_layer != 0, "L12 CellGate must start locked")
			# Pull the real lever through the interaction path.
			lvl.player.global_position = Vector3(22.0, 0.2, 0.0)
			lvl._refresh_contextual_prompt()
			lvl.trigger_active_interaction()
			_assert(lvl.workers_freed, "L12 pulling l12_cell_lever must free workers")
			_assert(cell_gate != null and cell_gate.collision_layer == 0, "L12 CellGate must open after lever pull")
			await tree.create_timer(1.1).timeout
			for wi: int in lvl._prison_workers.size():
				var wn: Node3D = lvl._prison_workers[wi]["node"] as Node3D
				_assert(wn != null and wn.position.x >= 38.0, "L12 worker %d must move into yard after lever pull (x=%.2f)" % [wi, wn.position.x if wn != null else -1.0])
			var rashid: BossDuelist = lvl._boss_node as BossDuelist
			_assert(rashid != null and rashid.non_lethal_defeat, "L12 Rashid must have non_lethal_defeat enabled")
			if rashid != null:
				await _verify_surrendered_untargetable(lvl, rashid, "L12 Rashid")
				# Confirm workers visibly approach over time (no instant frame-0 teleport).
				var w0_node: Node3D = w0.get("node") as Node3D
				_assert(w0_node != null and absf(w0_node.position.x - (rashid.global_position.x - 1.55)) > 1.0, "L12 workers must approach instead of teleporting on frame 0")
				_assert(not lvl.workers_capture_arrived, "L12 capture arrival flag must wait until tween finishes")
				_assert(DialogueManager.current_speaker == "Captain Rashid", "L12 Rashid surrender must emit his Tariq warning line")
				var found_tariq_warn: bool = false
				for ev: Dictionary in GameManager.collected_evidence:
					if str(ev.get("body", "")).contains("Dr. Tariq paid for the gunship"):
						found_tariq_warn = true
						break
				_assert(found_tariq_warn, "L12 Rashid warning about Dr. Tariq must be preserved")
				await tree.create_timer(1.75).timeout
				_assert(lvl.workers_capture_arrived and lvl.rashid_captured_by_workers, "L12 workers must reach capture formation around Rashid")
				var cap_offsets: Array[float] = [-1.55, 1.55, 2.85]
				for wi: int in lvl._prison_workers.size():
					var wn: Node3D = lvl._prison_workers[wi]["node"] as Node3D
					var expected_x: float = rashid.global_position.x + cap_offsets[wi]
					_assert(wn != null and absf(wn.position.x - expected_x) <= 0.35, "L12 worker %d missed capture formation (x=%.2f expected=%.2f)" % [wi, wn.position.x if wn != null else -1.0, expected_x])
				_assert(rashid.sprite.animation == &"surrender" or rashid.sprite.position.y < rashid._base_sprite_y - 0.10, "L12 Rashid must show dedicated surrender animation or lowered posture")
				_assert(rashid._dropped_weapon.position.y <= 0.25, "L12 Rashid dropped sabre must rest on floor")
				_assert(rashid.hp >= 1 and not rashid.is_dead and not rashid._used_death_path and rashid.sprite.animation != &"death", "L12 Rashid must remain alive without death path")
		elif num == 15:
			_assert(lvl._allies.size() == 1, "L15 must include Kareem as a fighting ally")
			var k_ally: Dictionary = lvl._allies[0]
			_assert(k_ally.get("sprite") is AnimatedSprite3D, "L15 Kareem must use real AnimatedSprite3D, not capsule")
			var k_node: Node3D = k_ally.get("node") as Node3D
			_assert(k_node != null, "L15 Kareem node missing")
			if k_node != null:
				var blocking_cols: Array[Node] = k_node.find_children("*", "CollisionObject3D", true, false)
				var has_blocker: bool = false
				for bc: Node in blocking_cols:
					if (bc as CollisionObject3D).collision_layer != 0:
						has_blocker = true
				_assert(not has_blocker, "L15 Kareem must not physically block Jashu")
				# Follow test (no enemy within 8.5 m).
				k_node.position.x = 14.0
				lvl.player.global_position = Vector3(26.0, 0.2, 0.0)
				lvl.player.facing = 1
				var start_kx: float = k_node.position.x
				for _step: int in 10:
					lvl._update_allies(0.05)
				_assert(k_node.position.x > start_kx + 0.8, "L15 Kareem must follow Jashu (start=%.2f end=%.2f)" % [start_kx, k_node.position.x])
			var first_en: Node3D = lvl.enemies_root.get_child(0) as Node3D if lvl.enemies_root.get_child_count() > 0 else null
			if k_node != null and first_en != null:
				var en_hp_before: int = int(first_en.get("hp")) if "hp" in first_en else 0
				var p_hp_before: int = lvl.player.hp
				lvl.player.global_position = Vector3(first_en.global_position.x - 1.5, 0.2, 0.0)
				k_node.global_position = Vector3(first_en.global_position.x - 1.8, 0.0, 0.0)
				k_ally["cooldown"] = 0.0
				lvl._update_allies(0.05)
				var en_hp_after: int = int(first_en.get("hp")) if "hp" in first_en else en_hp_before
				_assert(lvl.ally_attacks_landed >= 1 and en_hp_after < en_hp_before, "L15 Kareem ally must actively attack and damage intended enemies")
				_assert(lvl.player.hp == p_hp_before, "L15 Kareem ally must never damage Jashu")
		elif num == 16:
			var oath_gate: StaticBody3D = lvl._gates.get("OathGate", null) as StaticBody3D
			_assert(oath_gate != null and oath_gate.collision_layer != 0, "L16 OathGate must start locked")
			var kareem_b: BossDuelist = lvl._boss_node as BossDuelist
			_assert(kareem_b != null and kareem_b.non_lethal_defeat, "L16 Kareem must have non_lethal_defeat enabled")
			if kareem_b != null:
				await _verify_surrendered_untargetable(lvl, kareem_b, "L16 Kareem")
				_assert(oath_gate != null and oath_gate.collision_layer == 0 and bool(lvl._gate_open_state.get("OathGate", false)), "L16 OathGate must open after Kareem surrenders")
				await tree.create_timer(0.55).timeout
				_assert(kareem_b.sprite.animation == &"surrender" or kareem_b.sprite.position.y < kareem_b._base_sprite_y - 0.10, "L16 Kareem must show dedicated surrender animation or lowered posture")
				_assert(kareem_b._dropped_weapon.position.y <= 0.25, "L16 Kareem dropped pistol must rest on floor")
				_assert(lvl.find_child("KareemStandDownSign", true, false) != null, "L16 Kareem stand-down sign missing")
				_assert(kareem_b.hp >= 1 and not kareem_b.is_dead and not kareem_b._used_death_path and kareem_b.sprite.animation != &"death", "L16 Kareem must stay alive without death path")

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
