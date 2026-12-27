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
		_check(absf(nour_found.position.x - 41.5) < 0.5 and absf(nour_found.position.y) < 0.1, "L03 Nour misplaced: %s" % str(nour_found.position))
	l03.queue_free()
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
	hud_node.queue_free()

	# 6. ComicSequencePlayer VO hold logic exists
	var cp_src: String = FileAccess.get_file_as_string("res://ui/comic_player/comic_sequence_player.gd")
	_check(cp_src.contains("vo_holding") and cp_src.contains("_vo_tail_elapsed"), "ComicSequencePlayer missing VO cutoff hold logic")

	print("TEST_BATCH_FIXES: passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
