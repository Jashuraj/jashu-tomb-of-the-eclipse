class_name DifficultySelectOverlay
extends Control
## Sculpted Egyptian New Game difficulty picker (EASY / MEDIUM default / HARD).
## Cancelling leaves existing save data untouched.

signal difficulty_confirmed(diff_id: String)
signal cancelled()

var _selected_id: String = DifficultyConfig.DEFAULT_ID
var _card_buttons: Dictionary = {} # diff_id -> Button
var _card_badges: Dictionary = {} # diff_id -> Label
var _card_titles: Dictionary = {} # diff_id -> Label
var _open_tween: Tween = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var header: Label = $SafeArea/Center/Panel/VBox/Header
@onready var sub_header: Label = $SafeArea/Center/Panel/VBox/SubHeader
@onready var cards_row: HBoxContainer = $SafeArea/Center/Panel/VBox/CardsRow
@onready var start_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/StartBtn
@onready var back_btn: Button = $SafeArea/Center/Panel/VBox/BtnRow/BackBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var temple_sb := StyleBoxFlat.new()
	temple_sb.bg_color = Color(0.032, 0.024, 0.018, 0.96)
	temple_sb.set_border_width_all(2)
	temple_sb.border_color = Color(0.86, 0.66, 0.30, 0.88)
	temple_sb.set_corner_radius_all(5)
	temple_sb.content_margin_left = 32.0
	temple_sb.content_margin_right = 32.0
	temple_sb.content_margin_top = 24.0
	temple_sb.content_margin_bottom = 24.0
	temple_sb.shadow_color = Color(1.0, 0.58, 0.12, 0.18)
	temple_sb.shadow_size = 28
	panel.add_theme_stylebox_override("panel", temple_sb)

	header.text = EclipseAAATheme.format_tracked("CHOOSE DIFFICULTY")
	EclipseAAATheme.style_header(header, 26, EclipseAAATheme.GOLD_BRIGHT)
	sub_header.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	sub_header.add_theme_font_size_override("font_size", 12)

	EclipseAAATheme.style_primary_button(start_btn)
	EclipseAAATheme.style_danger_button(back_btn)

	_build_cards()
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in _card_buttons.values():
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	start_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	back_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	start_btn.pressed.connect(_on_start_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	select_difficulty(DifficultyConfig.DEFAULT_ID)
	_open_tween = EclipseAAATheme.animate_modal_open(panel, dim_rect)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)


func _build_cards() -> void:
	for c: Node in cards_row.get_children():
		c.queue_free()
	_card_buttons.clear()
	_card_badges.clear()
	_card_titles.clear()

	for diff_id: String in DifficultyConfig.DIFFICULTY_IDS:
		var prof: Dictionary = DifficultyConfig.get_profile(diff_id)
		var btn := Button.new()
		btn.name = "Card_" + diff_id
		btn.custom_minimum_size = Vector2(268.0, 246.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.flat = false
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx(&"ui_click", 0.04)
			select_difficulty(diff_id)
		)
		cards_row.add_child(btn)

		var pad := MarginContainer.new()
		pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pad.add_theme_constant_override("margin_left", 16)
		pad.add_theme_constant_override("margin_right", 16)
		pad.add_theme_constant_override("margin_top", 14)
		pad.add_theme_constant_override("margin_bottom", 14)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(pad)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_child(vb)

		var top_row := HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(top_row)

		var title := Label.new()
		title.text = str(prof["label"])
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		EclipseAAATheme.style_header(title, 20, EclipseAAATheme.IVORY)
		top_row.add_child(title)

		var badge := Label.new()
		badge.text = "DEFAULT" if diff_id == DifficultyConfig.DEFAULT_ID else ""
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		EclipseAAATheme.style_header(badge, 10, EclipseAAATheme.GOLD_BRIGHT)
		top_row.add_child(badge)

		var desc := Label.new()
		desc.text = str(prof["short_desc"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(0.0, 44.0)
		desc.add_theme_font_size_override("font_size", 11)
		desc.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(desc)

		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0.0, 1.0)
		div.color = Color(0.84, 0.66, 0.30, 0.35)
		div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(div)

		var stats: Array[String] = [
			"Enemy Health: %.2fx" % float(prof["enemy_hp_mult"]),
			"Enemy Damage: %.2fx" % float(prof["enemy_damage_mult"]),
			"Detection: %.2fx" % float(prof["detection_mult"]),
			"Attack Recovery: %.2fx" % float(prof["attack_recovery_mult"]),
			"Resource Drops: %.2fx" % float(prof["resource_drop_mult"]),
		]
		for line_txt: String in stats:
			var sl := Label.new()
			sl.text = line_txt
			sl.add_theme_font_size_override("font_size", 11)
			sl.add_theme_color_override("font_color", Color(0.88, 0.82, 0.70, 0.94))
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_child(sl)

		_card_buttons[diff_id] = btn
		_card_badges[diff_id] = badge
		_card_titles[diff_id] = title


func select_difficulty(diff_id: String) -> void:
	_selected_id = DifficultyConfig.normalize_id(diff_id)
	for id: String in DifficultyConfig.DIFFICULTY_IDS:
		var btn: Button = _card_buttons.get(id, null) as Button
		if btn == null:
			continue
		var active: bool = (id == _selected_id)
		var sb := StyleBoxFlat.new()
		if active:
			sb.bg_color = Color(0.14, 0.095, 0.04, 0.96)
			sb.set_border_width_all(2)
			sb.border_color = Color(1.0, 0.80, 0.32, 0.98)
			sb.shadow_color = Color(1.0, 0.62, 0.14, 0.34)
			sb.shadow_size = 16
		else:
			sb.bg_color = Color(0.055, 0.045, 0.036, 0.90)
			sb.set_border_width_all(1)
			sb.border_color = Color(0.62, 0.50, 0.28, 0.48)
		sb.set_corner_radius_all(5)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)
		var title: Label = _card_titles.get(id, null) as Label
		if title != null:
			title.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT if active else EclipseAAATheme.IVORY)
		var badge: Label = _card_badges.get(id, null) as Label
		if badge != null:
			if active:
				badge.text = "SELECTED"
				badge.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58, 1.0))
			elif id == DifficultyConfig.DEFAULT_ID:
				badge.text = "DEFAULT"
				badge.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
			else:
				badge.text = ""
	start_btn.text = "START (%s)" % DifficultyConfig.get_label(_selected_id)


func get_selected_difficulty() -> String:
	return _selected_id


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			_on_back_pressed()
			get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	var chosen: String = _selected_id
	difficulty_confirmed.emit(chosen)
	queue_free()
	GameManager.start_new_game(chosen)


func _on_back_pressed() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	cancelled.emit()
	queue_free()
