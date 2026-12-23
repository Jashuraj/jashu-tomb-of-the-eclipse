extends Node
## Automated verification suite for Milestone 1, Step 2D (Batch 2B + scale lock + hole fix).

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
	var room: Node = (load("res://scenes/levels/test_room.tscn") as PackedScene).instantiate()
	tree.root.add_child(room)
	await tree.process_frame

	var player: JashuPlayer = room.get_node("Jashu")
	var sprite: AnimatedSprite3D = player.get_node("AnimatedSprite3D")
	var frames: SpriteFrames = sprite.sprite_frames

	# 1. All Batch 2A+2B animations exist with exact counts and ZERO placeholder frames
	var expected: Dictionary = {
		&"idle": [4, true],
		&"walk": [8, true],
		&"run": [8, true],
		&"jump": [3, false],
		&"fall": [3, false],
		&"lane_hop": [3, false],
		&"wall_run": [6, true],
		&"dodge": [6, false],
		&"shoot_aim": [4, false],
		&"slash_1": [4, false],
		&"slash_2": [4, false],
		&"slash_3": [4, false],
		&"parry": [4, false],
		&"stone_recall_kneel": [2, false],
		&"mind_cast": [2, false],
		&"hurt": [3, false],
		&"death": [6, false],
	}
	for anim_name: StringName in expected.keys():
		var spec: Array = expected[anim_name]
		_assert(frames.has_animation(anim_name), "Missing animation: " + String(anim_name))
		_assert(frames.get_frame_count(anim_name) == int(spec[0]), "%s frame count mismatch (got %d)" % [anim_name, frames.get_frame_count(anim_name)])
		_assert(frames.get_animation_loop(anim_name) == bool(spec[1]), "%s loop flag mismatch" % anim_name)
		for fi: int in frames.get_frame_count(anim_name):
			var tex: AtlasTexture = frames.get_frame_texture(anim_name, fi) as AtlasTexture
			_assert(tex != null and tex.atlas.resource_path == "res://assets/sprites/player/jashu_sheet.png", "%s frame %d uses non-packed atlas" % [anim_name, fi])

	# 2. Check uniform body scale (crouched/rolled/lying frames must NOT be stretched)
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/player/jashu_sheet.png"))
	_assert(img.get_width() == 2048 and img.get_height() == 2048, "jashu_sheet.png must be 2048x2048")
	var idle_h: int = _measure_alpha_height(img, 0, 0)
	var dodge_roll_h: int = _measure_alpha_height(img, 3, 6)
	var dodge_stand_h: int = _measure_alpha_height(img, 5, 6)
	var death_flat_h: int = _measure_alpha_height(img, 5, 7)
	_assert(idle_h >= 210 and idle_h <= 220, "idle ref height expected ~215 px, got %d" % idle_h)
	_assert(dodge_roll_h < int(float(dodge_stand_h) * 0.86), "dodge roll frame looks stretched: %d vs %d" % [dodge_roll_h, dodge_stand_h])
	_assert(death_flat_h < int(float(idle_h) * 0.45), "death flat frame looks stretched: %d vs %d" % [death_flat_h, idle_h])

	# 3. Verify state machine triggers every combat/power/hurt/death animation cleanly
	player.request_slash()
	_assert(sprite.animation == &"slash_1", "slash combo 1 failed: " + String(sprite.animation))
	player._slash_timer = 0.0
	player.request_slash()
	_assert(sprite.animation == &"slash_2", "slash combo 2 failed: " + String(sprite.animation))
	player._slash_timer = 0.0
	player.request_slash()
	_assert(sprite.animation == &"slash_3", "slash combo 3 failed: " + String(sprite.animation))
	player.request_shoot()
	_assert(sprite.animation == &"shoot_aim", "shoot_aim failed: " + String(sprite.animation))
	GameManager.set_active_power(&"stone_recall")
	player.trigger_power_action()
	_assert(sprite.animation == &"stone_recall_kneel", "stone_recall_kneel failed: " + String(sprite.animation))
	GameManager.set_active_power(&"weight_shift")
	player.trigger_power_action()
	_assert(sprite.animation == &"mind_cast", "mind_cast failed: " + String(sprite.animation))
	player.apply_damage(10)
	_assert(sprite.animation == &"hurt", "hurt failed: " + String(sprite.animation))
	player.apply_damage(200)
	_assert(sprite.animation == &"death", "death failed: " + String(sprite.animation))

	room.queue_free()
	await tree.process_frame

	if _failures.is_empty():
		print("ALL STEP 2D TESTS PASSED (idle_h=%d roll_h=%d flat_h=%d)" % [idle_h, dodge_roll_h, death_flat_h])
		tree.quit(0)
	else:
		print("FAILURES: %d" % _failures.size())
		tree.quit(1)
