class_name IntroSequence
extends Control
## Five-stage skippable opening: four illustrated prologue beats plus an interactive-feeling field dossier.

const SLIDES: Array[Dictionary] = [
	{
		"texture": "res://assets/sprites/intro/slide_01.png",
		"duration": 13.0,
		"subtitle": "Three thousand years ago, a solar eclipse plunged Egypt into silence.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.16, 1.16),
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-22.0, -10.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_02.png",
		"duration": 13.0,
		"subtitle": "Forty-seven days after crowning Nesu-Nakht, his court murdered him and sealed his iron box.",
		"scale_from": Vector2(1.15, 1.15),
		"scale_to": Vector2(1.06, 1.06),
		"pan_from": Vector2(18.0, 6.0),
		"pan_to": Vector2(-12.0, -6.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_03.png",
		"duration": 14.0,
		"subtitle": "Today, that sealed box surfaced on Kareem's smuggler barge at Alexandria's Pier Nine.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.15, 1.15),
		"pan_from": Vector2(-16.0, 8.0),
		"pan_to": Vector2(16.0, -8.0),
	},
	{
		"texture": "res://assets/sprites/intro/slide_04.png",
		"duration": 15.0,
		"subtitle": "Midnight. Dr. Tariq hired you to steal Crate 09 back before the eclipse hits in forty-seven days.",
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.18, 1.18),
		"pan_from": Vector2(0.0, 12.0),
		"pan_to": Vector2(0.0, -12.0),
	},
	{
		"texture": "res://assets/sprites/ui/title_bg.png",
		"duration": 20.0,
		"subtitle": "",
		"dossier": true,
		"scale_from": Vector2(1.06, 1.06),
		"scale_to": Vector2(1.10, 1.10),
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-8.0, -4.0),
	},
]

const VO_PATHS: Array[String] = [
	"res://assets/audio/vo/intro_01.wav",
	"res://assets/audio/vo/intro_02.wav",
	"res://assets/audio/vo/intro_03.wav",
	"res://assets/audio/vo/intro_04.wav",
]
const VO_TAIL_SEC: float = 2.0

var _slide_index: int = 0
var _slide_elapsed: float = 0.0
var _slide_display_dur: float = 18.0
var _finished: bool = false

@onready var slide_rect: TextureRect = $SlideClip/SlideRect
@onready var fade_rect: ColorRect = $FadeRect
@onready var safe_area: MarginContainer = $SafeArea
@onready var next_btn: Button = $SafeArea/RootVBox/TopRow/NextBtn
@onready var skip_btn: Button = $SafeArea/RootVBox/TopRow/SkipBtn
@onready var speaker_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SpeakerLabel
@onready var subtitle_label: Label = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SubtitleLabel
@onready var slide_progress: ProgressBar = $SafeArea/RootVBox/SubtitlePanel/SubVBox/SlideProgress
@onready var progress_label: Label = $SafeArea/RootVBox/TopRow/SlideCounter
@onready var subtitle_panel: PanelContainer = $SafeArea/RootVBox/SubtitlePanel

var _dossier_overlay: Control = null
var _dossier_scrim: ColorRect = null
var _dossier_grid: GridContainer = null
var _dossier_cards: Array[PanelContainer] = []
var _dossier_portraits: Array[TextureRect] = []
var _dossier_headline: Label = null
var _dossier_eyebrow: Label = null
var _dossier_subhead: Label = null
var _dossier_mission: Label = null


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(progress_label, 12, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(speaker_label, 12, EclipseAAATheme.GOLD)
	EclipseAAATheme.style_primary_button(next_btn)
	subtitle_label.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	_build_cast_dossier()

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	skip_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	next_btn.pressed.connect(advance_slide)
	skip_btn.pressed.connect(skip_intro)
	slide_rect.offset_transform_enabled = true
	slide_rect.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(_on_settings_changed)
	AudioManager.play_music(AudioManager.MUSIC_TITLE, 0.8)
	_show_slide(0)


func _exit_tree() -> void:
	AudioManager.stop_vo()
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 24.0)
	_apply_dossier_layout()


func _on_settings_changed(s: Dictionary) -> void:
	_apply_subtitle_size(str(s.get("subtitle_size", "normal")))


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"jump"):
		advance_slide()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _finished or _slide_index >= SLIDES.size():
		return
	var entry: Dictionary = SLIDES[_slide_index]
	var dur: float = maxf(_slide_display_dur, 0.1)
	_slide_elapsed += delta
	var t: float = clampf(_slide_elapsed / dur, 0.0, 1.0)
	slide_progress.value = t
	slide_rect.offset_transform_scale = (entry["scale_from"] as Vector2).lerp(entry["scale_to"] as Vector2, t)
	slide_rect.offset_transform_position = (entry["pan_from"] as Vector2).lerp(entry["pan_to"] as Vector2, t)
	var fade_alpha: float = 0.0
	if _slide_elapsed < 0.7:
		fade_alpha = 1.0 - (_slide_elapsed / 0.7)
	elif dur - _slide_elapsed < 0.7:
		fade_alpha = 1.0 - ((dur - _slide_elapsed) / 0.7)
	fade_rect.color.a = clampf(fade_alpha, 0.0, 1.0)
	if _slide_elapsed >= dur:
		_show_slide(_slide_index + 1)


func advance_slide() -> void:
	if _finished:
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	_show_slide(_slide_index + 1)


func get_total_duration() -> float:
	var total: float = 0.0
	for entry: Dictionary in SLIDES:
		total += float(entry["duration"])
	return total


func get_current_slide_index() -> int:
	return _slide_index


func _show_slide(idx: int) -> void:
	if idx >= SLIDES.size():
		skip_intro()
		return
	_slide_index = idx
	_slide_elapsed = 0.0
	slide_progress.value = 0.0
	var entry: Dictionary = SLIDES[idx]
	var is_dossier: bool = bool(entry.get("dossier", false))
	if _dossier_overlay != null:
		_dossier_overlay.visible = is_dossier
	if _dossier_scrim != null:
		_dossier_scrim.visible = is_dossier
	subtitle_panel.visible = not is_dossier
	next_btn.text = "BEGIN EXPEDITION" if is_dossier else "NEXT"
	var vo_path: String = VO_PATHS[idx] if idx < VO_PATHS.size() else ""
	var line_text: String = str(entry.get("subtitle", ""))
	var spk_text: String = "NARRATOR"
	if not vo_path.is_empty():
		var cid: String = vo_path.get_file().get_basename()
		var json_entry: Dictionary = DialogueManager.get_line(cid)
		if not json_entry.is_empty():
			line_text = str(json_entry.get("text", line_text))
			spk_text = str(json_entry.get("speaker", spk_text)).to_upper()
		AudioManager.play_vo(vo_path)
	var vo_len: float = AudioManager.last_vo_duration_sec
	_slide_display_dur = maxf(vo_len + VO_TAIL_SEC, 5.5) if vo_len > 0.1 else float(entry["duration"])
	var tex_path: String = str(entry["texture"])
	if ResourceLoader.exists(tex_path):
		slide_rect.texture = load(tex_path)
	else:
		push_warning("IntroSequence: missing slide texture '%s'" % tex_path)
	speaker_label.text = spk_text
	subtitle_label.text = line_text
	progress_label.text = "FIELD DOSSIER  •  %d / %d" % [idx + 1, SLIDES.size()] if is_dossier else "INTRO  %d / %d" % [idx + 1, SLIDES.size()]
	slide_rect.offset_transform_scale = entry["scale_from"]
	slide_rect.offset_transform_position = entry["pan_from"]


func _build_cast_dossier() -> void:
	# Built from existing portrait assets: no new image download or heavyweight scene.
	var scrim := ColorRect.new()
	scrim.name = "DossierScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.012, 0.016, 0.024, 0.80)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	move_child(scrim, 2)
	_dossier_scrim = scrim
	_dossier_scrim.visible = false

	var panel := PanelContainer.new()
	panel.name = "CastDossier"
	panel.anchor_left = 0.045
	panel.anchor_top = 0.105
	panel.anchor_right = 0.955
	panel.anchor_bottom = 0.895
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.018, 0.022, 0.030, 0.94)
	panel_style.border_color = Color(0.76, 0.59, 0.29, 0.92)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 24.0
	panel_style.content_margin_right = 24.0
	panel_style.content_margin_top = 18.0
	panel_style.content_margin_bottom = 18.0
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)
	_dossier_overlay = panel
	_dossier_overlay.visible = false

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(body)

	var eyebrow := Label.new()
	eyebrow.text = "THE EXPEDITION  /  ALEXANDRIA, 00:17"
	_dossier_eyebrow = eyebrow
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
	eyebrow.add_theme_font_size_override("font_size", 13)
	eyebrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(eyebrow)

	var headline := Label.new()
	headline.text = "FIVE PEOPLE. ONE SEALED RELIC. FORTY-SEVEN DAYS."
	_dossier_headline = headline
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	headline.add_theme_font_size_override("font_size", 24)
	headline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(headline)

	var subhead := Label.new()
	subhead.text = "You know the contract. You do not yet know what the relic remembers."
	_dossier_subhead = subhead
	subhead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subhead.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	subhead.add_theme_font_size_override("font_size", 14)
	subhead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(subhead)

	var grid := GridContainer.new()
	grid.name = "CharacterGrid"
	grid.columns = 3
	_dossier_grid = grid
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(grid)

	var cast: Array[Dictionary] = [
		{
			"name": "JASHU",
			"role": "Independent ruin scout",
			"bio": "The field operative. He takes the recovery contract because the pay is good and the trail leads to Dahshur.",
			"portrait": "res://assets/sprites/ui/jashu_portrait_normal.png",
		},
		{
			"name": "DR. TARIQ",
			"role": "Archaeologist • mentor",
			"bio": "Jashu's trusted mentor. He translated the first warning and brought the team onto the relic trail.",
			"portrait": "res://assets/sprites/ui/tariq_portrait.png",
		},
		{
			"name": "NOUR",
			"role": "Field engineer",
			"bio": "The team's scanner and mechanisms expert. She joins the investigation at the Cairo Museum.",
			"portrait": "res://assets/sprites/ui/nour_portrait.png",
		},
		{
			"name": "OLD KHALED",
			"role": "Local guide • camp cook",
			"bio": "Keeps the expedition fed, supplied and pointed toward the old routes through the desert.",
			"portrait": "res://assets/sprites/ui/khaled_portrait.png",
		},
		{
			"name": "KAREEM",
			"role": "Rival antiquities broker",
			"bio": "His Iron Wing guards control the barge. He is moving the sealed Dahshur cargo for reasons no one has explained.",
			"portrait": "res://assets/sprites/ui/kareem_portrait.png",
		},
		{
			"name": "THE CONTRACT",
			"role": "Crate 09 • Dahshur iron",
			"bio": "Recover the sealed cargo from Kareem's barge. Do not open it on the dock. Reach the van before the harbor alarm locks down Pier Nine.",
			"portrait": "res://assets/sprites/ui/icon_scarab_shard.png",
		},
	]
	for person: Dictionary in cast:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(300.0, 132.0)
		_dossier_cards.append(card)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.055, 0.060, 0.068, 0.94)
		card_style.border_color = Color(0.55, 0.43, 0.25, 0.72)
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(5)
		card_style.content_margin_left = 10.0
		card_style.content_margin_right = 10.0
		card_style.content_margin_top = 9.0
		card_style.content_margin_bottom = 9.0
		card.add_theme_stylebox_override("panel", card_style)
		grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		var portrait := TextureRect.new()
		var portrait_path: String = str(person["portrait"])
		if ResourceLoader.exists(portrait_path):
			portrait.texture = load(portrait_path) as Texture2D
		portrait.custom_minimum_size = Vector2(68.0, 68.0)
		_dossier_portraits.append(portrait)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(portrait)

		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 2)
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(copy)

		var name_label := Label.new()
		name_label.name = "DossierName"
		name_label.text = str(person["name"])
		name_label.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
		name_label.add_theme_font_size_override("font_size", 14)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		copy.add_child(name_label)

		var role_label := Label.new()
		role_label.name = "DossierRole"
		role_label.text = str(person["role"])
		role_label.add_theme_color_override("font_color", EclipseAAATheme.CYAN)
		role_label.add_theme_font_size_override("font_size", 11)
		role_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		role_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		copy.add_child(role_label)

		var bio_label := Label.new()
		bio_label.name = "DossierBio"
		bio_label.text = str(person["bio"])
		bio_label.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
		bio_label.add_theme_font_size_override("font_size", 11)
		bio_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bio_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bio_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		copy.add_child(bio_label)

	var mission := Label.new()
	mission.text = "THE COUNTDOWN  •  The next eclipse is forty-seven days away. Find out why this crate matters before the clock runs out."
	_dossier_mission = mission
	mission.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission.add_theme_color_override("font_color", EclipseAAATheme.GOLD)
	mission.add_theme_font_size_override("font_size", 13)
	mission.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(mission)
	_apply_dossier_layout()


func _apply_dossier_layout() -> void:
	if _dossier_grid == null or _dossier_overlay == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var compact: bool = vp_size.x < 1100.0 or vp_size.y < 620.0
	_dossier_grid.columns = 2 if compact else 3
	_dossier_overlay.anchor_top = 0.065 if compact else 0.105
	_dossier_overlay.anchor_bottom = 0.935 if compact else 0.895
	for card: PanelContainer in _dossier_cards:
		card.custom_minimum_size = Vector2(300.0, 80.0 if compact else 132.0)
		var name_label: Label = card.find_child("DossierName", true, false) as Label
		var role_label: Label = card.find_child("DossierRole", true, false) as Label
		var bio_label: Label = card.find_child("DossierBio", true, false) as Label
		if name_label != null:
			name_label.add_theme_font_size_override("font_size", 11 if compact else 14)
		if role_label != null:
			role_label.add_theme_font_size_override("font_size", 9 if compact else 11)
		if bio_label != null:
			bio_label.add_theme_font_size_override("font_size", 9 if compact else 11)
	for portrait: TextureRect in _dossier_portraits:
		portrait.custom_minimum_size = Vector2(52.0, 52.0) if compact else Vector2(68.0, 68.0)
	if _dossier_eyebrow != null:
		_dossier_eyebrow.add_theme_font_size_override("font_size", 10 if compact else 13)
	if _dossier_headline != null:
		_dossier_headline.add_theme_font_size_override("font_size", 17 if compact else 24)
	if _dossier_subhead != null:
		_dossier_subhead.add_theme_font_size_override("font_size", 11 if compact else 14)
	if _dossier_mission != null:
		_dossier_mission.add_theme_font_size_override("font_size", 10 if compact else 13)


func _apply_subtitle_size(mode: String) -> void:
	var px: int = 26 if mode == "large" else 19
	subtitle_label.add_theme_font_size_override("font_size", px)


func skip_intro() -> void:
	if _finished:
		return
	AudioManager.stop_vo()
	AudioManager.play_sfx(&"ui_click", 0.04)
	_finished = true
	GameManager.start_level(1)
