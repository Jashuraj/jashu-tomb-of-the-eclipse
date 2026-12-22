extends Node
## Automated verification suite for Milestone 1, Step 2E (Batch 3B Chroma-Key NPC & Enemy Atlases).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _measure_alpha_height(img: Image, col: int, row: int) -> int:
	var min_y: int = 256
	var max_y: int = -1
	var ox: int = col * 256
	var oy: int = row * 256
	for y: int in 256:
		for x: int in 256:
			if img.get_pixel(ox + x, oy + y).a > 0.5:
				if y < min_y: min_y = y
				if y > max_y: max_y = y
	return 0 if max_y < min_y else (max_y - min_y + 1)


func _run_all() -> void:
	var tree: SceneTree = get_tree()

	# 1. Verify all 3 atlas PNGs + metadata JSONs + launcher exist
	for p: String in [
		"res://assets/sprites/npcs/tariq_khaled_sheet.png",
		"res://assets/sprites/npcs/tariq_khaled_sheet_meta.json",
		"res://assets/sprites/enemies/smuggler_sheet.png",
		"res://assets/sprites/enemies/smuggler_sheet_meta.json",
		"res://assets/sprites/enemies/ironwing_rifle_sheet.png",
		"res://assets/sprites/enemies/ironwing_rifle_sheet_meta.json",
		"res://assets/sprites/ui/tariq_portrait.png",
		"res://assets/sprites/ui/khaled_portrait.png",
		"res://PLAY_PROTOTYPE.bat",
	]:
		_assert(FileAccess.file_exists(p), "Missing required Step 2E artifact: " + p)

	# 2. Verify zero leftover bright neon-green pixels in any packed atlas
	for sheet_path: String in [
		"res://assets/sprites/npcs/tariq_khaled_sheet.png",
		"res://assets/sprites/enemies/smuggler_sheet.png",
		"res://assets/sprites/enemies/ironwing_rifle_sheet.png",
	]:
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(sheet_path))
		var green_leaks: int = 0
		for y: int in range(0, img.get_height(), 2):
			for x: int in range(0, img.get_width(), 2):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.5 and c.g >= 0.55 and (c.g - maxf(c.r, c.b)) >= 0.18:
					green_leaks += 1
		_assert(green_leaks == 0, "Neon-green leaks found in %s: %d" % [sheet_path, green_leaks])

	# 3. Verify uniform standing height (~215 px) and non-stretched flat death frames
	var sm_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/enemies/smuggler_sheet.png"))
	var sm_idle_h: int = _measure_alpha_height(sm_img, 0, 0)
	var sm_flat_h: int = _measure_alpha_height(sm_img, 5, 4)
	_assert(sm_idle_h >= 210 and sm_idle_h <= 220, "Smuggler idle height expected ~215 px, got %d" % sm_idle_h)
	_assert(sm_flat_h < int(float(sm_idle_h) * 0.45), "Smuggler flat death looks stretched: %d vs %d" % [sm_flat_h, sm_idle_h])

	var rw_img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/enemies/ironwing_rifle_sheet.png"))
	var rw_idle_h: int = _measure_alpha_height(rw_img, 0, 0)
	var rw_flat_h: int = _measure_alpha_height(rw_img, 5, 1)
	_assert(rw_idle_h >= 210 and rw_idle_h <= 220, "Rifleman idle height expected ~215 px, got %d" % rw_idle_h)
	_assert(rw_flat_h < int(float(rw_idle_h) * 0.45), "Rifleman flat death looks stretched: %d vs %d" % [rw_flat_h, rw_idle_h])

	# 4. Instantiate Level 1 and verify real AnimatedSprite3D frames on Tariq, Khaled, Smuggler, Rifleman
	var l1: LevelPierNine = (load("res://scenes/levels/s1_l01_pier_nine.tscn") as PackedScene).instantiate() as LevelPierNine
	tree.root.add_child(l1)
	await tree.process_frame

	var tariq: AnimatedSprite3D = l1.get_node("Geometry/DrTariq") as AnimatedSprite3D
	var khaled: AnimatedSprite3D = l1.get_node("Geometry/OldKhaled") as AnimatedSprite3D
	_assert(tariq != null and tariq.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "DrTariq must be AnimatedSprite3D with ALPHA_CUT_DISCARD")
	_assert(tariq.sprite_frames.get_frame_count(&"idle") == 4 and tariq.sprite_frames.get_frame_count(&"talk") == 2, "DrTariq frame counts mismatch")
	_assert(khaled != null and khaled.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "OldKhaled must be AnimatedSprite3D with ALPHA_CUT_DISCARD")
	_assert(khaled.sprite_frames.get_frame_count(&"idle") == 4 and khaled.sprite_frames.get_frame_count(&"talk") == 2, "OldKhaled frame counts mismatch")

	var sm: SmugglerMelee = l1.get_node("Enemies/Smuggler_Z3_1") as SmugglerMelee
	var sm_sf: SpriteFrames = (sm.get_node("AnimatedSprite3D") as AnimatedSprite3D).sprite_frames
	_assert(sm_sf.get_frame_count(&"idle") == 4 and sm_sf.get_frame_count(&"walk") == 6, "Smuggler idle/walk counts mismatch")
	_assert(sm_sf.get_frame_count(&"attack") == 5 and sm_sf.get_frame_count(&"red_attack") == 4, "Smuggler attack/red counts mismatch")
	_assert(sm_sf.get_frame_count(&"stagger") == 2 and sm_sf.get_frame_count(&"death") == 4, "Smuggler stagger/death counts mismatch")

	var rw: IronWingRifle = l1.get_node("Enemies/Rifle_Z3_1") as IronWingRifle
	var rw_sf: SpriteFrames = (rw.get_node("AnimatedSprite3D") as AnimatedSprite3D).sprite_frames
	_assert(rw_sf.get_frame_count(&"idle_cover") == 2 and rw_sf.get_frame_count(&"aim") == 2 and rw_sf.get_frame_count(&"fire") == 2, "Rifleman combat counts mismatch")
	_assert(rw_sf.get_frame_count(&"hurt") == 2 and rw_sf.get_frame_count(&"death") == 4, "Rifleman hurt/death counts mismatch")

	# Dialogue switches speaker to talk animation & loads matching portrait cleanly without covering touch HUD
	var dlg: DialogueOverlay = l1.get_node("DialogueOverlay") as DialogueOverlay
	var left_clear: Control = dlg.get_node("SafeArea/VBox/BottomRow/TouchClearLeft")
	var right_clear: Control = dlg.get_node("SafeArea/VBox/BottomRow/TouchClearRight")
	_assert(left_clear.custom_minimum_size.x >= 160.0 and right_clear.custom_minimum_size.x >= 316.0, "Dialogue must leave touch controls clear")
	_assert(left_clear.mouse_filter == Control.MOUSE_FILTER_IGNORE and right_clear.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Dialogue spacers must use MOUSE_FILTER_IGNORE")

	for spk_check: Array in [["Old Khaled", "khaled_portrait.png"], ["Dr. Tariq", "tariq_portrait.png"], ["Jashu", "jashu_portrait_normal.png"]]:
		DialogueManager.show_line(str(spk_check[0]), "Test line.")
		_assert(dlg.portrait_frame.visible and dlg.portrait_rect.texture != null, "Portrait missing for " + str(spk_check[0]))
		_assert(dlg.portrait_rect.texture.resource_path.ends_with(str(spk_check[1])), "Wrong portrait for " + str(spk_check[0]))

	DialogueManager.show_line("NOTE", "Plain manifest note.")
	_assert(not dlg.portrait_frame.visible, "Non-character NOTE must hide speaker portrait")

	DialogueManager.show_line("Old Khaled", "Drink it while it is hot.")
	_assert(khaled.animation == &"talk" and tariq.animation == &"idle", "Khaled must switch to talk animation")
	DialogueManager.hide_line()
	_assert(khaled.animation == &"idle" and tariq.animation == &"idle", "NPCs must return to idle on dialogue end")

	l1.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("ALL STEP 2E TESTS PASSED (sm=%d/%d rw=%d/%d)" % [sm_idle_h, sm_flat_h, rw_idle_h, rw_flat_h])
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
