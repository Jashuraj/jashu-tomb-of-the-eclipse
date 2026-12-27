extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: " + msg)

func _ready() -> void:
	call_deferred("_run")

func _wait_frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame

func _run() -> void:
	# 1. Lever & Statue grounding
	var lev := LeverMechanism.new()
	lev.persist_state = false
	add_child(lev)
	await _wait_frames(2)
	var lev_sp: Sprite3D = lev._base_sprite
	_check(lev_sp != null and lev_sp.texture != null, "Lever sprite missing texture")
	if lev_sp != null and lev_sp.texture != null:
		var lev_bot: float = lev_sp.position.y - float(lev_sp.texture.get_height()) * lev_sp.pixel_size * 0.5
		_check(absf(lev_bot) <= 0.02, "Lever bottom not grounded (bot=%.4f)" % lev_bot)
	lev.queue_free()

	var st := KeeperFlameStatue.new()
	st.skin = KeeperFlameStatue.CheckpointSkin.ANCIENT_STATUE
	st.checkpoint_id = "test_bf_cp"
	add_child(st)
	await _wait_frames(2)
	var st_sp: Sprite3D = st._sprite
	_check(st_sp != null and st_sp.texture != null, "Statue sprite missing texture")
	if st_sp != null and st_sp.texture != null:
		var st_bot: float = st_sp.position.y - float(st_sp.texture.get_height()) * st_sp.pixel_size * 0.5
		_check(absf(st_bot) <= 0.02, "Statue bottom not grounded (bot=%.4f)" % st_bot)
	st.queue_free()

	# 2. L03 Nour near train
	var l03: Node = (load("res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn") as PackedScene).instantiate()
	add_child(l03)
	await _wait_frames(4)
	if l03.has_method(&"skip_active_comic"):
		l03.call(&"skip_active_comic")
	await _wait_frames(2)
	var nour_found: Node3D = null
	for c: Node in l03.get_node("NPCs").get_children():
		if c.name.contains("Nour"):
			nour_found = c as Node3D
	_check(nour_found != null, "L03 missing Nour NPC near train")
	if nour_found != null:
		_check(absf(nour_found.position.x - 193.0) < 0.5 and absf(nour_found.position.y - 0.8) < 0.1, "L03 Nour misplaced: %s" % str(nour_found.position))
	l03.queue_free()
	await _wait_frames(2)

	# 2b. L05 statue before arch & L11 sniper perch base
	var l05_chk: Node = (load("res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn") as PackedScene).instantiate()
	add_child(l05_chk)
	await _wait_frames(3)
	if l05_chk.has_method(&"skip_active_comic"):
		l05_chk.call(&"skip_active_comic")
	var cp1_l05: Node3D = l05_chk.find_child("s1r_l05_cp_1", true, false) as Node3D
	_check(cp1_l05 != null and cp1_l05.position.x <= 12.0, "L05 cp_1 should sit before arch (x=%.1f)" % (cp1_l05.position.x if cp1_l05 != null else -1.0))
	l05_chk.queue_free()
	await _wait_frames(2)

	var l11_chk: Node = (load("res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn") as PackedScene).instantiate()
	add_child(l11_chk)
	await _wait_frames(3)
	if l11_chk.has_method(&"skip_active_comic"):
		l11_chk.call(&"skip_active_comic")
	var perch_n: Node3D = l11_chk.find_child("l11_rifle_1_Perch", true, false) as Node3D
	_check(perch_n != null and absf(perch_n.position.z - (-4.0)) < 0.2, "L11 l11_rifle_1 missing steel perch at z=-4.0")
	l11_chk.queue_free()
	await _wait_frames(2)

	# 2c. L15 Nour follower & sparing Kareem + L16 expanded Tariq reveal
	var l15_chk: Node = (load("res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn") as PackedScene).instantiate()
	add_child(l15_chk)
	await _wait_frames(3)
	if l15_chk.has_method(&"skip_active_comic"):
		l15_chk.call(&"skip_active_comic")
	_check((l15_chk.get("_companions") as Array).size() >= 1, "L15 missing Nour companion follower")
	var l15_allies: Array = l15_chk.get("_allies") as Array
	_check(not l15_allies.is_empty() and bool((l15_allies[0] as Dictionary).get("ranged_assist", false)), "L15 Kareem missing sparing ranged_assist")
	l15_chk.queue_free()
	await _wait_frames(2)

	var l16_chk: Node = (load("res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn") as PackedScene).instantiate()
	add_child(l16_chk)
	await _wait_frames(3)
	if l16_chk.has_method(&"skip_active_comic"):
		l16_chk.call(&"skip_active_comic")
	_check(float(l16_chk.get("exit_x")) >= 240.0, "L16 should be expanded (>=240m)")
	l16_chk.call("trigger_oath_stone_echo")
	var t_npcs: Array = l16_chk.get("_oath_reveal_npcs") as Array
	_check(not t_npcs.is_empty() and ((t_npcs[0] as Dictionary)["node"] as Node3D).visible, "L16 Dr. Tariq did not appear visibly at Oath Stone finale")
	l16_chk.queue_free()
	await _wait_frames(2)

	# 3. L04 single boat + Kareem flee
	var l04: Node = (load("res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn") as PackedScene).instantiate()
	add_child(l04)
	await _wait_frames(4)
	if l04.has_method(&"skip_active_comic"):
		l04.call(&"skip_active_comic")
	await _wait_frames(2)
	var boat_count: int = 0
	for n: Node in l04.find_children("*", "Sprite3D", true, false):
		var sp: Sprite3D = n as Sprite3D
		if sp.texture != null and sp.texture.resource_path.ends_with("prop_exit_zodiac_boat.png"):
			boat_count += 1
	_check(boat_count == 1, "L04 expected 1 zodiac boat, got %d" % boat_count)
	var f_list: Array = l04.get("_fleeing_npcs")
	_check(f_list.size() >= 1, "L04 missing fleeing Kareem NPC entry")
	if not f_list.is_empty():
		var fn: Dictionary = f_list[0]
		var kn: Node3D = fn["node"] as Node3D
		var start_x: float = kn.position.x
		(l04.get_node("Jashu") as Node3D).global_position = Vector3(282.0, 0.9, 0.0)
		l04.call("_update_story_beats")
		_check(bool(fn["active"]), "L04 l04_flee beat did not activate Kareem fleeing")
		l04.call("_update_fleeing_npcs", 0.5)
		_check(kn.position.x > start_x + 1.0, "L04 Kareem did not move rightward (start=%.2f cur=%.2f)" % [start_x, kn.position.x])
	l04.queue_free()
	await _wait_frames(2)

	# 4. L05 fallen enemy sweep prevents "1 hostile left" softlock
	var l05: Node = (load("res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn") as PackedScene).instantiate()
	add_child(l05)
	await _wait_frames(4)
	if l05.has_method(&"skip_active_comic"):
		l05.call(&"skip_active_comic")
	await _wait_frames(2)
	var before_alive: int = int(l05.call("get_alive_enemy_count"))
	var victim: Node3D = null
	for en_raw: Node in l05.get_node("Enemies").get_children():
		if en_raw != l05.get("_boss_node") and not bool(en_raw.get("is_dead")):
			victim = en_raw as Node3D
			break
	_check(victim != null, "L05 needs at least 1 non-boss enemy for fall sweep test")
	if victim != null:
		victim.global_position.y = float(l05.get("kill_y")) - 2.0
		var during_alive: int = int(l05.call("get_alive_enemy_count"))
		_check(during_alive == before_alive - 1, "get_alive_enemy_count did not ignore fallen enemy (%d vs %d)" % [during_alive, before_alive - 1])
		l05.call("_sweep_fallen_enemies")
		_check(bool(victim.get("is_dead")), "Fallen enemy was not marked dead by sweep")
	l05.queue_free()
	await _wait_frames(2)

	# 5. Android touch HUD rectangles do not overlap
	var hud_node: Node = (load("res://ui/hud_main.tscn") as PackedScene).instantiate()
	add_child(hud_node)
	await _wait_frames(3)
	var arc: Control = hud_node.get_node("SafeAreaHUD/RootVBox/BottomArea/TouchControls/ActionArc") as Control
	var btns: Array[Control] = []
	for ch: Node in arc.get_children():
		if ch is Control:
			btns.append(ch as Control)
	var overlaps: int = 0
	for i: int in btns.size():
		var ri: Rect2 = btns[i].get_rect()
		for j: int in range(i + 1, btns.size()):
			var rj: Rect2 = btns[j].get_rect()
			if ri.intersects(rj):
				overlaps += 1
				printerr("HUD_OVERLAP: %s %s <-> %s %s" % [btns[i].name, str(ri), btns[j].name, str(rj)])
	_check(overlaps == 0, "Android ActionArc has %d overlapping button pairs" % overlaps)
	var rel_btn: TouchActionButton = hud_node.find_child("BtnReload", true, false) as TouchActionButton
	_check(rel_btn != null and rel_btn.icon_texture != null, "BtnReload missing custom gold icon_texture")
	_check(hud_node.find_child("BtnTargetPrev", true, false) == null and hud_node.find_child("BtnTargetNext", true, false) == null, "Removed < TGT / TGT > buttons still present")
	hud_node.queue_free()

	# 6. ComicSequencePlayer VO hold logic exists
	var cp_src: String = FileAccess.get_file_as_string("res://ui/comic_player/comic_sequence_player.gd")
	_check(cp_src.contains("vo_holding") and cp_src.contains("_vo_tail_elapsed"), "ComicSequencePlayer missing VO cutoff hold logic")

	print("TEST_BATCH_FIXES: passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
