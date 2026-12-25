extends Node
## End-to-end progression test: Level 01 completion -> Continue button -> TransitionManager -> Level 02 comic -> save persistence -> TitleScreen resume.

const L01_PATH: String = "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"
const L02_PATH: String = "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn"

var _failures: Array[String] = []
var _passed: int = 0
var _started_paths: Array[String] = []
var _finished_paths: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _on_trans_started(path: String) -> void:
	_started_paths.append(path)


func _on_trans_finished(path: String) -> void:
	_finished_paths.append(path)


func _wait_for_scene_class(expected_path: String, max_frames: int = 420) -> Node:
	var tree: SceneTree = get_tree()
	for _i: int in max_frames:
		await tree.process_frame
		var cur: Node = tree.current_scene
		if cur != null and cur.scene_file_path == expected_path and not TransitionManager.is_transitioning:
			return cur
	return tree.current_scene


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

	TransitionManager.transition_started.connect(_on_trans_started)
	TransitionManager.transition_finished.connect(_on_trans_finished)

	# 1. Seed isolated save with coins + Vitality T1 upgrade, unlocked=[1] only.
	SaveManager.current_data = SaveManager.create_default_save_data()
	SaveManager.current_data["campaign_started"] = true
	SaveManager.current_data["expedition_coins"] = 240
	SaveManager.current_data["upgrade_tiers"]["vitality"] = 1
	SaveManager.current_data["unlocked_levels"] = [1]
	CheckpointManager.clear_runtime_cache()

	# Make L01 the active current_scene while keeping this test node alive under root.
	var l01: S1RebootL01PierNine = (load(L01_PATH) as PackedScene).instantiate() as S1RebootL01PierNine
	_assert(l01 != null, "Failed to instantiate Level 01")
	tree.root.add_child(l01)
	tree.current_scene = l01
	for _i: int in 6:
		await tree.process_frame

	_assert(l01.player.gold == 240, "L01 did not load seeded coins (got %d)" % l01.player.gold)
	_assert(l01.player.max_hp == 115, "L01 did not apply Vitality T1 max_hp=115 (got %d)" % l01.player.max_hp)
	if l01.is_opening_comic_active():
		l01.skip_opening_comic()
	for _i: int in 4:
		await tree.process_frame

	# 2. Complete Level 01 through normal gameplay flow (hold, knocks, seal, final combat, Crate 09, van).
	l01.player.global_position = Vector3(182.0, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	l01.player.global_position = Vector3(199.5, 0.6, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	_assert(l01.knocks_triggered and l01.knock_count_played == 3, "Three-knock beat did not trigger")
	l01.trigger_active_interaction()
	_assert(l01.seal_inspected, "Seal check failed")
	l01.player.global_position = Vector3(220.0, 0.8, 0.0)
	for _i: int in 4:
		await tree.physics_frame
	var chief: IronWingShield = l01.find_child("BargeSecurityChief", true, false) as IronWingShield
	var escort: KnifeFlanker = l01.find_child("ChiefEscortFlanker", true, false) as KnifeFlanker
	_assert(chief != null and escort != null, "Final combat foes missing")
	l01.player.global_position = Vector3(chief.global_position.x - float(chief._facing) * 2.0, 0.6, 0.0)
	chief.take_melee_hit(999, 999)
	escort.take_melee_hit(999, 999)
	await tree.physics_frame
	await tree.physics_frame
	_assert(l01.final_combat_cleared and l01.extraction_started, "Extraction did not start")
	_assert(l01.pickup_crate_09(), "Failed to pick up Crate 09")
	l01.player.global_position = Vector3(277.5, 0.8, 0.0)
	for _i: int in 4:
		await tree.physics_frame

	_assert(l01.level_completed, "L01 did not complete on van arrival")
	var ending_card: Control = l01.find_child("PilotEndingCard", true, false) as Control
	var next_btn: Button = l01.find_child("NextLevelBtn", true, false) as Button
	_assert(ending_card != null and ending_card.visible, "PilotEndingCard missing or hidden")
	_assert(next_btn != null and next_btn.visible and not next_btn.disabled, "NextLevelBtn must be visible and enabled")
	_assert(next_btn.mouse_filter == Control.MOUSE_FILTER_STOP, "NextLevelBtn must accept touch/click input")
	_assert(next_btn.custom_minimum_size.y >= 44.0, "NextLevelBtn touch height < 44px")
	_assert(l01.find_child("NextLockedBtn", true, false) == null, "Stale disabled NextLockedBtn still exists")

	# 3. Verify save state after L01 completion (only L1 & L2 unlocked, coins & upgrades kept).
	_assert(SaveManager.get_coins() == 240, "Coins changed on L01 complete")
	_assert(SaveManager.get_upgrade_tier("vitality") == 1, "Vitality upgrade lost on L01 complete")
	_assert(SaveManager.is_level_unlocked(1) and SaveManager.is_level_unlocked(2), "L1/L2 not unlocked after L01 complete")
	_assert(not SaveManager.is_level_unlocked(3), "L3 must stay locked after L01 complete")
	_assert(not SaveManager.is_level_unlocked(16), "L16 must stay locked after L01 complete")
	_assert(int(SaveManager.current_data.get("current_level", 0)) == 2, "current_level should advance to 2")
	_assert(str(SaveManager.current_data.get("reboot_resume_scene", "")) == L02_PATH, "reboot_resume_scene mismatch")

	# 4. Press CONTINUE / NextLevelBtn (works identically on PC mouse & Android touch).
	next_btn.pressed.emit()
	_assert(next_btn.disabled, "NextLevelBtn should guard against double tap while transitioning")
	_assert(_started_paths.has(L02_PATH), "TransitionManager did not start transition to Level 02")

	var l02_node: Node = await _wait_for_scene_class(L02_PATH)
	var l02: S1RebootL02HallOfErasedFaces = l02_node as S1RebootL02HallOfErasedFaces
	_assert(l02 != null, "Transition did not load S1RebootL02HallOfErasedFaces (got %s)" % [str(l02_node)])
	_assert(_finished_paths.has(L02_PATH), "TransitionManager did not emit transition_finished for L02")
	for _i: int in 4:
		await tree.process_frame

	# 5. Verify L02 opening comic, non-restart, coins & upgrades persistence.
	_assert(l02._comic_active and l02._active_comic_kind == &"opening", "L02 opening comic did not start on entry")
	_assert(l02._active_comic != null and l02._active_comic._scenes.size() == 4, "L02 opening comic should have 4 panels")
	_assert(l02.player.gold == 240, "Coins did not persist into L02 (got %d)" % l02.player.gold)
	_assert(l02.player.max_hp == 115, "Vitality T1 did not persist into L02 (got %d)" % l02.player.max_hp)
	_assert(SaveManager.get_coins() == 240 and SaveManager.get_upgrade_tier("vitality") == 1, "SaveManager lost coins/upgrades on L02 load")
	_assert(SaveManager.is_level_unlocked(2) and not SaveManager.is_level_unlocked(3), "Unlock state drifted in L02")
	l02.skip_active_comic()
	await tree.process_frame

	# 6. Verify TitleScreen Continue button shows Level 02 and routes to reboot L02.
	var title: TitleScreen = (load(GameManager.TITLE_SCENE_PATH) as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(title)
	tree.current_scene = title
	if is_instance_valid(l02):
		l02.queue_free()
	for _i: int in 4:
		await tree.process_frame
	_assert(title.btn_continue.visible, "TitleScreen Continue button hidden after L01 complete")
	var sub: Label = title.find_child("ContinueSub", true, false) as Label
	_assert(sub != null and sub.text.contains("LEVEL 02"), "TitleScreen Continue subtitle should reference LEVEL 02 (got '%s')" % [sub.text if sub != null else "null"])
	_assert(GameManager.LEVEL_SCENES.get(2, "") == "res://scenes/levels/s1_l02_cairo_museum.tscn", "Legacy LEVEL_SCENES[2] should stay intact")
	# Simulate Main Menu Continue via TransitionManager / GameManager.continue_game().
	var cont_err: Error = GameManager.continue_game()
	_assert(cont_err == OK, "GameManager.continue_game() failed")
	for _i: int in 4:
		await tree.process_frame
	_assert(tree.current_scene is S1RebootL02HallOfErasedFaces, "Title Continue did not route to reboot Level 02")
	if tree.current_scene is S1RebootL02HallOfErasedFaces:
		(tree.current_scene as S1RebootL02HallOfErasedFaces).skip_active_comic()
		tree.current_scene.queue_free()
	if is_instance_valid(title):
		title.queue_free()
	await tree.process_frame

	# 6b. B-002: Repeat L01 -> L02 TransitionManager swap 3 cycles (zero stale lambdas).
	for cyc: int in 3:
		var t_l1: Error = TransitionManager.transition_to_scene(L01_PATH, 0.08)
		_assert(t_l1 == OK, "Cycle %d L01 transition failed" % (cyc + 1))
		var c_l1: Node = await _wait_for_scene_class(L01_PATH)
		_assert(c_l1 != null and c_l1.scene_file_path == L01_PATH, "Cycle %d did not land on L01" % (cyc + 1))
		if c_l1 is S1RebootL01PierNine and (c_l1 as S1RebootL01PierNine).is_opening_comic_active():
			(c_l1 as S1RebootL01PierNine).skip_opening_comic()
		var t_l2: Error = TransitionManager.transition_to_scene(L02_PATH, 0.08)
		_assert(t_l2 == OK, "Cycle %d L02 transition failed" % (cyc + 1))
		var c_l2: Node = await _wait_for_scene_class(L02_PATH)
		_assert(c_l2 != null and c_l2.scene_file_path == L02_PATH, "Cycle %d did not land on L02" % (cyc + 1))
		if c_l2 is S1RebootL02HallOfErasedFaces:
			(c_l2 as S1RebootL02HallOfErasedFaces).skip_active_comic()

	# 6c. B-001 / T-019: Chapter Select launches reboot L03 when unlocked, blocks locked L04, keeps legacy intact.
	if is_instance_valid(tree.current_scene) and tree.current_scene != self:
		tree.current_scene.queue_free()
		await tree.process_frame
	var l03_path: String = str(GameManager.REBOOT_LEVEL_SCENES.get(3, ""))
	for ri: int in range(1, 17):
		var rp: String = str(GameManager.REBOOT_LEVEL_SCENES.get(ri, ""))
		_assert(not rp.is_empty() and ResourceLoader.exists(rp), "Missing reboot scene for L%02d: %s" % [ri, rp])
	SaveManager.current_data["unlocked_levels"] = [1, 2, 3]
	var cs_host: TitleScreen = (load(GameManager.TITLE_SCENE_PATH) as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(cs_host)
	tree.current_scene = cs_host
	await tree.process_frame
	var cs: ChapterSelectOverlay = cs_host.open_chapter_select()
	await tree.process_frame
	_assert(cs.cards_grid.get_child_count() == 16, "Chapter Select must render 16 reboot cards")
	var btn4: Button = cs.get_card_button(4)
	_assert(btn4 != null and btn4.disabled and btn4.pressed.get_connections().is_empty(), "Locked Chapter 4 card must be disabled with zero launch connections")
	var btn3: Button = cs.get_card_button(3)
	_assert(btn3 != null and not btn3.disabled, "Unlocked Chapter 3 card must be enabled")
	btn3.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	var cur3: Node = tree.current_scene
	_assert(cur3 != null and cur3.scene_file_path == l03_path, "Chapter Select card 3 must load reboot L03 (got %s)" % [cur3.scene_file_path if cur3 != null else "null"])
	_assert(str(SaveManager.current_data.get("reboot_resume_scene", "")) == l03_path, "Launching L03 must update reboot_resume_scene")
	_assert(GameManager.LEVEL_SCENES.get(2, "") == "res://scenes/levels/s1_l02_cairo_museum.tscn", "Legacy LEVEL_SCENES[2] must remain unchanged")
	if is_instance_valid(cur3) and cur3 != self:
		cur3.queue_free()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	await tree.process_frame
	SaveManager.current_data["unlocked_levels"] = [1, 2]
	SaveManager.current_data["reboot_resume_scene"] = L02_PATH
	SaveManager.save_game(SaveManager.current_data, SaveManager.DEFAULT_SLOT_PATH)

	# 7. Verify disk persistence across reload.
	var reloaded: Dictionary = SaveManager.load_or_default(SaveManager.DEFAULT_SLOT_PATH)
	_assert(int(reloaded.get("expedition_coins", -1)) == 240, "Disk save lost coins")
	_assert(int((reloaded.get("upgrade_tiers", {}) as Dictionary).get("vitality", -1)) == 1, "Disk save lost Vitality upgrade")
	_assert(str(reloaded.get("reboot_resume_scene", "")) == L02_PATH, "Disk save lost reboot_resume_scene")
	var raw_unlocked: Array = reloaded.get("unlocked_levels", [])
	var unlocked_ints: Array[int] = []
	for item: Variant in raw_unlocked:
		unlocked_ints.append(int(item))
	_assert(unlocked_ints.has(1) and unlocked_ints.has(2) and not unlocked_ints.has(3), "Disk save unlock list invalid (got %s)" % [str(raw_unlocked)])
	_assert(unlocked_ints.size() == 2, "Disk save unlock list should contain only L1 and L2 (got %s)" % [str(raw_unlocked)])

	# 8. Cleanup & restore real user save.
	if TransitionManager.transition_started.is_connected(_on_trans_started):
		TransitionManager.transition_started.disconnect(_on_trans_started)
	if TransitionManager.transition_finished.is_connected(_on_trans_finished):
		TransitionManager.transition_finished.disconnect(_on_trans_finished)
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
		print("ALL L01->L02 PROGRESSION TESTS PASSED (%d checks)" % _passed)
		tree.quit(0)
	else:
		print("FAILURES: %d (passed %d)" % [_failures.size(), _passed])
		tree.quit(1)
