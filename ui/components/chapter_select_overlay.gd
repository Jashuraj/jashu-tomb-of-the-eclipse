class_name ChapterSelectOverlay
extends Control
## AAA frosted-obsidian Chapter Select overlay displaying 16:9 mission cards for Levels 1-20.

signal closed()
signal chapter_selected(level_num: int)

const CHAPTERS: Array[Dictionary] = [
	{
		"level": 1,
		"title": "Rain on Pier Nine",
		"summary": "Dockside Escape • Sky-Iron Dagger",
		"bg": "res://assets/textures/backgrounds/bg_l1_pier_nine.png",
		"fallback_bg": "res://assets/sprites/ui/title_bg.png",
	},
	{
		"level": 2,
		"title": "Hall of Erased Faces",
		"summary": "Mind Room #1 • 1 Mind Lie",
		"bg": "res://assets/textures/backgrounds/bg_l2_cairo_museum.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l1_pier_nine.png",
	},
	{
		"level": 3,
		"title": "Viaduct Chase",
		"summary": "Metro Run • Shield Enforcer",
		"bg": "res://assets/textures/backgrounds/bg_l3_viaduct_chase.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l1_pier_nine.png",
	},
	{
		"level": 4,
		"title": "The Auction Ship",
		"summary": "Shard 1/4 • Nile Raid",
		"bg": "res://assets/textures/backgrounds/bg_l4_auction_ship.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l1_pier_nine.png",
	},
	{
		"level": 5,
		"title": "Fifty-Four Degrees",
		"summary": "Weight Shift • The Sand Warden",
		"bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l2_cairo_museum.png",
	},
	{
		"level": 6,
		"title": "Two Doors, One Grave",
		"summary": "Mind Room #2 • Twin-Door Crypt",
		"bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 7,
		"title": "The Angle Breaks",
		"summary": "Load-Flip Puzzle • Deep Shaft",
		"bg": "res://assets/textures/backgrounds/bg_l7_the_angle_breaks.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 8,
		"title": "Red Dust Workbench",
		"summary": "Camp Relief • Cold-Weld Craft",
		"bg": "res://assets/textures/backgrounds/bg_l8_red_dust_workbench.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 9,
		"title": "Forty-Three Degrees",
		"summary": "Shard 2/4 • Red Pyramid Halls",
		"bg": "res://assets/textures/backgrounds/bg_l9_red_pyramid.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
	},
	{
		"level": 10,
		"title": "The Unfinished Giant",
		"summary": "Aswan Quarry • Gunship Rig",
		"bg": "res://assets/textures/backgrounds/bg_l10_aswan_quarry.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 11,
		"title": "Pink Stone Echo",
		"summary": "Aswan Trench • Ricochet Ramps",
		"bg": "res://assets/textures/backgrounds/bg_l11_pink_stone_echo.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 12,
		"title": "Barge on the Nile",
		"summary": "Mind Room #3 • River Convoy",
		"bg": "res://assets/textures/backgrounds/bg_l12_barge_on_nile.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l4_auction_ship.png",
	},
	{
		"level": 13,
		"title": "The Quarry Kiln",
		"summary": "Cold-Weld Turrets • Rail Core",
		"bg": "res://assets/textures/backgrounds/bg_l13_quarry_kiln.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 14,
		"title": "Granite Cage",
		"summary": "Sound Stalkers • Stealth Shaft",
		"bg": "res://assets/textures/backgrounds/bg_l14_granite_cage.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
	},
	{
		"level": 15,
		"title": "Climb to Mefkat",
		"summary": "Sinai Cliffs • Captain Rashid",
		"bg": "res://assets/textures/backgrounds/bg_l15_climb_to_mefkat.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 16,
		"title": "Forest of Stones",
		"summary": "Stelae Field • Sniper Hunt",
		"bg": "res://assets/textures/backgrounds/bg_l16_forest_of_stones.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
	{
		"level": 17,
		"title": "The First Alphabet",
		"summary": "Shard 3/4 • Mind Room #4",
		"bg": "res://assets/textures/backgrounds/bg_l17_first_alphabet.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
	},
	{
		"level": 18,
		"title": "Cave of the Turquoise Lady",
		"summary": "Hathor Shrine • Survival Horror",
		"bg": "res://assets/textures/backgrounds/bg_l18_turquoise_cave.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
	},
	{
		"level": 19,
		"title": "Broken Seal",
		"summary": "Shard 4/4 • Inner Vault Escape",
		"bg": "res://assets/textures/backgrounds/bg_l19_broken_seal.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
	},
	{
		"level": 20,
		"title": "The Oath Stone",
		"summary": "Season I Finale • Summit Shrine",
		"bg": "res://assets/textures/backgrounds/bg_l20_oath_stone.png",
		"fallback_bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
	},
]

var card_buttons: Dictionary = {}
var _card_panels: Dictionary = {}
var _card_tweens: Dictionary = {}
var _anim_tween: Tween = null
var _is_closing: bool = false
var _grad_tex: GradientTexture2D = null

@onready var safe_area: MarginContainer = $SafeArea
@onready var content_box: VBoxContainer = $SafeArea/ContentVBox
@onready var season_label: Label = $SafeArea/ContentVBox/HeaderRow/TitleVBox/SeasonTag
@onready var header_label: Label = $SafeArea/ContentVBox/HeaderRow/TitleVBox/Header
@onready var progress_tag: Label = $SafeArea/ContentVBox/HeaderRow/ProgressTag
@onready var cards_grid: GridContainer = $SafeArea/ContentVBox/Scroll/CardsMargin/CardsGrid
@onready var test_room_btn: Button = $SafeArea/ContentVBox/FooterRow/TestRoomBtn
@onready var back_btn: Button = $SafeArea/ContentVBox/FooterRow/BackBtn


static func get_chapter_title(level_num: int) -> String:
	for entry: Dictionary in CHAPTERS:
		if int(entry["level"]) == level_num:
			return str(entry["title"])
	return "Level %02d" % level_num


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(header_label, 28, EclipseAAATheme.IVORY)
	season_label.text = EclipseAAATheme.format_tracked("SEASON I  •  %s" % GameManager.get_season_public_title(1))
	season_label.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	season_label.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
	season_label.add_theme_font_size_override("font_size", 12)
	header_label.text = EclipseAAATheme.format_tracked("CHAPTERS")
	EclipseAAATheme.style_header(progress_tag, 12, EclipseAAATheme.GOLD_BRIGHT)

	_grad_tex = _make_card_scrim_texture()
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	$SafeArea/ContentVBox/Scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	test_room_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	back_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	test_room_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx(&"ui_click", 0.04)
		GameManager.start_test_room()
	)
	back_btn.pressed.connect(_on_back_pressed)

	rebuild_cards()
	_play_open_anim()


func _exit_tree() -> void:
	if _anim_tween != null and _anim_tween.is_valid():
		_anim_tween.kill()
		_anim_tween = null
	for k: Variant in _card_tweens.keys():
		var tw: Tween = _card_tweens[k] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_card_tweens.clear()
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 44.0, 28.0, 44.0, 26.0)
	var vp_w: float = get_viewport().get_visible_rect().size.x
	cards_grid.columns = 2 if vp_w < 960.0 else 3


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _is_closing:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			_on_back_pressed()
			get_viewport().set_input_as_handled()


func get_card_button(level_num: int) -> Button:
	return card_buttons.get(level_num, null) as Button


func rebuild_cards() -> void:
	card_buttons.clear()
	_card_panels.clear()
	for child: Node in cards_grid.get_children():
		child.queue_free()

	var ranks: Dictionary = SaveManager.current_data.get("best_ranks", {})
	var unlocked_cnt: int = 0
	var s_rank_cnt: int = 0
	for entry: Dictionary in CHAPTERS:
		var lvl: int = int(entry["level"])
		var unlocked: bool = SaveManager.is_level_unlocked(lvl)
		var rank_txt: String = str(ranks.get(str(lvl), ""))
		if unlocked:
			unlocked_cnt += 1
		if rank_txt == "S":
			s_rank_cnt += 1
		var card: Control = _build_chapter_card(entry, unlocked, rank_txt)
		cards_grid.add_child(card)
	progress_tag.text = "UNLOCKED: %d / %d  •  S-RANKS: %d" % [unlocked_cnt, CHAPTERS.size(), s_rank_cnt]


func _build_chapter_card(entry: Dictionary, unlocked: bool, rank_txt: String) -> Control:
	var lvl: int = int(entry["level"])
	var wrapper := Control.new()
	wrapper.name = "ChapterCard_%02d" % lvl
	wrapper.custom_minimum_size = Vector2(320.0, 188.0)
	wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var panel := PanelContainer.new()
	panel.name = "CardFrame"
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var normal_style: StyleBoxFlat = EclipseAAATheme.make_panel_style(
		EclipseAAATheme.GOLD_MUTED if unlocked else Color(0.28, 0.27, 0.25, 0.45),
		1, 0.0, 0.0, EclipseAAATheme.OBSIDIAN_CARD
	)
	var hover_style: StyleBoxFlat = EclipseAAATheme.make_panel_style(
		EclipseAAATheme.GOLD_BRIGHT, 2, 0.0, 0.0, EclipseAAATheme.OBSIDIAN_CARD
	)
	panel.add_theme_stylebox_override("panel", normal_style)
	wrapper.add_child(panel)

	var body := Control.new()
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.clip_contents = true
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(body)

	var thumb := TextureRect.new()
	thumb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.offset_transform_enabled = true
	thumb.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	var bg_path: String = str(entry["bg"])
	if not ResourceLoader.exists(bg_path):
		bg_path = str(entry["fallback_bg"])
	if ResourceLoader.exists(bg_path):
		thumb.texture = load(bg_path) as Texture2D
	thumb.modulate = Color(0.94, 0.92, 0.88, 1.0) if unlocked else Color(0.32, 0.34, 0.38, 0.90)
	body.add_child(thumb)

	var scrim := TextureRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.texture = _grad_tex
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(scrim)

	if not unlocked:
		var lock_veil := ColorRect.new()
		lock_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lock_veil.color = Color(0.02, 0.025, 0.04, 0.58)
		lock_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(lock_veil)

	var top_bar := HBoxContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14.0
	top_bar.offset_top = 12.0
	top_bar.offset_right = -14.0
	top_bar.offset_bottom = 36.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(top_bar)

	var tag_lbl := Label.new()
	tag_lbl.text = "CHAPTER %02d" % lvl
	tag_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_lbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	tag_lbl.add_theme_font_size_override("font_size", 11)
	tag_lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT if unlocked else EclipseAAATheme.PARCHMENT_DIM)
	top_bar.add_child(tag_lbl)

	if unlocked and not rank_txt.is_empty():
		var rank_pill := PanelContainer.new()
		rank_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rstyle := EclipseAAATheme.make_button_style(Color(0.05, 0.06, 0.09, 0.90), EclipseAAATheme.GOLD, 1, 8.0, 2.0)
		rank_pill.add_theme_stylebox_override("panel", rstyle)
		var rlbl := Label.new()
		rlbl.text = "RANK %s" % rank_txt
		rlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rlbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
		rlbl.add_theme_font_size_override("font_size", 11)
		rlbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
		rank_pill.add_child(rlbl)
		top_bar.add_child(rank_pill)
	elif not unlocked:
		var lock_pill := PanelContainer.new()
		lock_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lstyle := EclipseAAATheme.make_button_style(Color(0.04, 0.045, 0.06, 0.88), EclipseAAATheme.GOLD_MUTED, 1, 8.0, 2.0)
		lock_pill.add_theme_stylebox_override("panel", lstyle)
		var llbl := Label.new()
		llbl.text = "LOCKED"
		llbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		llbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
		llbl.add_theme_font_size_override("font_size", 10)
		llbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
		lock_pill.add_child(llbl)
		top_bar.add_child(lock_pill)

	var info := VBoxContainer.new()
	info.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	info.offset_left = 14.0
	info.offset_right = -14.0
	info.offset_bottom = -12.0
	info.offset_top = -62.0
	info.alignment = BoxContainer.ALIGNMENT_END
	info.add_theme_constant_override("separation", 2)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(info)

	var title_lbl := Label.new()
	title_lbl.text = str(entry["title"]).to_upper()
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	EclipseAAATheme.style_header(title_lbl, 16, EclipseAAATheme.IVORY if unlocked else EclipseAAATheme.PARCHMENT_DIM)
	info.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = str(entry["summary"])
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT if unlocked else Color(0.55, 0.52, 0.48, 0.72))
	info.add_child(sub_lbl)

	var hit := Button.new()
	hit.name = "CardBtn_%02d" % lvl
	hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hit.flat = true
	hit.disabled = not unlocked
	hit.mouse_filter = Control.MOUSE_FILTER_STOP
	hit.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	hit.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	if unlocked:
		var on_enter := func() -> void:
			panel.add_theme_stylebox_override("panel", hover_style)
			var prev: Tween = _card_tweens.get(lvl, null) as Tween
			if prev != null and prev.is_valid():
				prev.kill()
			var tw := create_tween()
			tw.set_ignore_time_scale(true)
			tw.set_parallel(true)
			tw.tween_property(panel, "position:y", -4.0, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(thumb, "offset_transform_scale", Vector2(1.05, 1.05), 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_card_tweens[lvl] = tw
		var on_exit := func() -> void:
			panel.add_theme_stylebox_override("panel", normal_style)
			var prev: Tween = _card_tweens.get(lvl, null) as Tween
			if prev != null and prev.is_valid():
				prev.kill()
			var tw := create_tween()
			tw.set_ignore_time_scale(true)
			tw.set_parallel(true)
			tw.tween_property(panel, "position:y", 0.0, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(thumb, "offset_transform_scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_card_tweens[lvl] = tw
		hit.mouse_entered.connect(on_enter)
		hit.mouse_exited.connect(on_exit)
		hit.focus_entered.connect(on_enter)
		hit.focus_exited.connect(on_exit)
		hit.pressed.connect(func() -> void:
			AudioManager.play_sfx(&"ui_click", 0.04)
			GameManager.clear_level_run_state()
			chapter_selected.emit(lvl)
			if lvl <= 16 and GameManager.REBOOT_LEVEL_SCENES.has(lvl):
				GameManager.start_reboot_level(lvl)
			else:
				GameManager.start_level(lvl)
		)
	wrapper.add_child(hit)

	card_buttons[lvl] = hit
	_card_panels[lvl] = panel
	return wrapper


func _make_card_scrim_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.70, 1.0])
	grad.colors = PackedColorArray([
		Color(0.022, 0.028, 0.044, 0.56),
		Color(0.022, 0.028, 0.044, 0.08),
		Color(0.022, 0.028, 0.044, 0.64),
		Color(0.018, 0.024, 0.036, 0.96),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 4
	tex.height = 128
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	return tex


func _play_open_anim() -> void:
	if DisplayServer.get_name() == "headless":
		return
	modulate.a = 0.0
	content_box.offset_transform_enabled = true
	content_box.offset_transform_position = Vector2(0.0, 16.0)
	if _anim_tween != null and _anim_tween.is_valid():
		_anim_tween.kill()
	_anim_tween = create_tween()
	_anim_tween.set_ignore_time_scale(true)
	_anim_tween.set_parallel(true)
	_anim_tween.tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_anim_tween.tween_property(content_box, "offset_transform_position:y", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _on_back_pressed() -> void:
	if _is_closing:
		return
	_is_closing = true
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _anim_tween != null and _anim_tween.is_valid():
		_anim_tween.kill()
	_anim_tween = create_tween()
	_anim_tween.set_ignore_time_scale(true)
	_anim_tween.tween_property(self, "modulate:a", 0.0, 0.16)
	_anim_tween.tween_callback(func() -> void:
		closed.emit()
		queue_free()
	)
