extends Node
## Automated contract tests for Milestone 1, Step 2C (Batch 1 UI art + Batch 2A packed sprites).

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()

	# 1. Hygiene: raw_art/.gdignore exists and raw_art/ is in .gitignore
	_assert(FileAccess.file_exists("res://raw_art/.gdignore"), "raw_art/.gdignore missing")
	var gi: FileAccess = FileAccess.open("res://.gitignore", FileAccess.READ)
	_assert(gi != null, ".gitignore unreadable")
	if gi != null:
		var gi_txt: String = gi.get_as_text()
		gi.close()
		_assert(gi_txt.contains("raw_art/"), ".gitignore must ignore raw_art/")
		_assert(gi_txt.contains("Uploads/"), ".gitignore must ignore Uploads/")

	# 2. All 7 Batch 1 PNGs exist and load cleanly
	for p: String in [
		"res://assets/sprites/ui/title_bg.png",
		"res://assets/sprites/ui/jashu_portrait_normal.png",
		"res://assets/sprites/ui/jashu_portrait_low.png",
		"res://assets/sprites/intro/slide_01.png",
		"res://assets/sprites/intro/slide_02.png",
		"res://assets/sprites/intro/slide_03.png",
		"res://assets/sprites/intro/slide_04.png",
	]:
		_assert(ResourceLoader.exists(p), "Missing Batch 1 art: " + p)

	# 3. Title Screen wires title_bg with >=1.06x base scale
	var ts: TitleScreen = (load("res://ui/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	tree.root.add_child(ts)
	await tree.process_frame
	_assert(ts.bg_art.texture != null, "TitleScreen bg_art texture missing")
	_assert(ts.bg_art.offset_transform_scale.x >= 1.0599 and ts.bg_art.offset_transform_scale.y >= 1.0599, "TitleScreen bg_art base scale must be >=1.06 (got %s)" % str(ts.bg_art.offset_transform_scale))
	ts.queue_free()
	await tree.process_frame

	# 4. Intro Sequence Ken Burns scale >=1.06 across all 4 slides
	var intro: IntroSequence = (load("res://ui/intro_sequence.tscn") as PackedScene).instantiate() as IntroSequence
	tree.root.add_child(intro)
	await tree.process_frame
	for s: Dictionary in IntroSequence.SLIDES:
		var sf: Vector2 = s["scale_from"]
		var st: Vector2 = s["scale_to"]
		_assert(sf.x >= 1.0599 and st.x >= 1.0599, "Intro slide scale must stay >=1.06 (got %s -> %s)" % [str(sf), str(st)])
	intro.queue_free()
	await tree.process_frame

	# 5. HUD circular portrait swaps normal <-> low at HP <= 35 or Lucidity <= 35
	var room: Node = (load("res://scenes/levels/test_room.tscn") as PackedScene).instantiate()
	tree.root.add_child(room)
	await tree.process_frame
	var player: JashuPlayer = room.get_node("Jashu")
	var hud: HudMain = room.get_node("HudMain")
	_assert(hud._portrait_normal != null and hud._portrait_low != null, "HUD portraits missing")
	_assert(hud._portrait_normal != hud._portrait_low, "HUD low portrait must be distinct from normal")
	_assert(not hud._is_low_portrait, "Portrait must start normal at 100/100")
	player.apply_damage(65) # HP -> 35
	await tree.process_frame
	_assert(hud._is_low_portrait, "Portrait must swap to low at HP <= 35")
	player.heal(40) # HP -> 75
	await tree.process_frame
	_assert(not hud._is_low_portrait, "Portrait must return to normal at HP 75 / Lucidity 100")
	player.adjust_lucidity(-65) # Lucidity -> 35
	await tree.process_frame
	_assert(hud._is_low_portrait, "Portrait must swap to low at Lucidity <= 35")

	# 6. Packed Batch 2A sheet & metadata wired onto Jashu AnimatedSprite3D
	var sprite: AnimatedSprite3D = player.get_node("AnimatedSprite3D")
	_assert(sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD, "Jashu alpha_cut must remain ALPHA_CUT_DISCARD")
	_assert(sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "Jashu must cast shadow")
	_assert(is_equal_approx(sprite.pixel_size, 0.008), "Jashu pixel_size must remain 0.008")
	var frames: SpriteFrames = sprite.sprite_frames
	_assert(frames.get_frame_count(&"idle") == 4, "idle must have 4 frames")
	_assert(frames.get_frame_count(&"run") == 6, "run must have 6 frames")
	_assert(frames.get_frame_count(&"jump") == 2 and frames.get_frame_count(&"fall") == 2, "jump/fall must each have 2 frames")
	_assert(frames.get_frame_count(&"wall_run") == 6, "wall_run must have 6 frames from strip_wall_run2.png")
	for anim_c: StringName in [&"dodge", &"slash_1", &"slash_2", &"slash_3", &"parry", &"shoot_aim", &"hurt", &"death"]:
		_assert(frames.has_animation(anim_c) and frames.get_frame_count(anim_c) >= 1, "Missing combat animation: " + String(anim_c))

	var mf: FileAccess = FileAccess.open("res://assets/sprites/player/jashu_sheet_meta.json", FileAccess.READ)
	_assert(mf != null, "jashu_sheet_meta.json unreadable")
	if mf != null:
		var meta: Dictionary = JSON.parse_string(mf.get_as_text())
		mf.close()
		var wr_src: String = str(meta["animations"]["wall_run"]["source_strip"])
		_assert(wr_src == "strip_wall_run2.png", "wall_run metadata must come from strip_wall_run2.png")

	room.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("ALL STEP 2C TESTS PASSED")
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
