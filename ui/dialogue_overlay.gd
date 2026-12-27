class_name DialogueOverlay
extends CanvasLayer
## Dual-mode AAA dialogue display clear of Android touch zones:
##   - "card" (Zone 1 NPC briefings): obsidian briefing frame + NEXT button + auto-dismiss on walk-away.
##   - "pill" (Zones 2-4 radio/boss callouts): sleek borderless cinema subtitle strip, zero click required.

signal line_dismissed()

const AUTO_DISMISS_SEC: float = 4.5
const AUTO_DISMISS_DIST_M: float = 4.5
const PILL_VO_TAIL_SEC: float = 0.85
const PILL_FALLBACK_SEC: float = 3.8
const CARD_VO_TAIL_SEC: float = 1.2

var _queue: Array[Dictionary] = []
var _dispatching_from_queue: bool = false
var _active: bool = false
var _is_auto_dismiss_line: bool = false
var _is_pill_mode: bool = false
var _auto_timer: float = 0.0
var _auto_limit: float = AUTO_DISMISS_SEC
var _origin_x: float = 0.0
var _has_origin: bool = false
var _card_style: StyleBox = null
var _card_minimal_style: StyleBoxFlat = null
var _card_noir_style: StyleBox = null
var _card_egypt_style: StyleBox = null
var _portrait_ring_noir: StyleBoxFlat = null
var _pill_style: StyleBox = null
var _fade_tween: Tween = null
var _gold_ring_overlay: TextureRect = null
var _pyramid_spacer: Control = null
var _hud_style: String = "noir"

@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/VBox/BottomRow/Panel
@onready var portrait_frame: PanelContainer = $SafeArea/VBox/BottomRow/Panel/Inner/PortraitFrame
@onready var portrait_rect: TextureRect = $SafeArea/VBox/BottomRow/Panel/Inner/PortraitFrame/Portrait
@onready var speaker_label: Label = $SafeArea/VBox/BottomRow/Panel/Inner/TextVBox/SpeakerLabel
@onready var body_label: Label = $SafeArea/VBox/BottomRow/Panel/Inner/TextVBox/BodyLabel
@onready var next_btn: Button = $SafeArea/VBox/BottomRow/Panel/Inner/NextBtn


func _ready() -> void:
	layer = 15
	EclipseAAATheme.apply_to(safe_area)
	EclipseAAATheme.style_header(speaker_label, 12, EgyptianTempleUI.GOLD_BRIGHT)
	EgyptianTempleUI.style_gold_cta(next_btn, 12)
	_card_minimal_style = EgyptianTempleUI.make_panel_style(18.0, 12.0, EgyptianTempleUI.GOLD_BORDER, EgyptianTempleUI.OBSIDIAN_BG)
	var noir_dlg_path: String = "res://assets/sprites/ui/noir_hud/noir_dialogue_frame.png"
	if ResourceLoader.exists(noir_dlg_path):
		var nd_sb := StyleBoxTexture.new()
		nd_sb.texture = load(noir_dlg_path) as Texture2D
		nd_sb.content_margin_left = 26.0
		nd_sb.content_margin_right = 26.0
		nd_sb.content_margin_top = 18.0
		nd_sb.content_margin_bottom = 18.0
		_card_noir_style = nd_sb
	else:
		_card_noir_style = _card_minimal_style
	_portrait_ring_noir = StyleBoxFlat.new()
	_portrait_ring_noir.bg_color = Color(0.04, 0.05, 0.08, 1.0)
	_portrait_ring_noir.set_border_width_all(2)
	_portrait_ring_noir.border_color = Color(0.784, 0.643, 0.365, 0.90)
	_portrait_ring_noir.set_corner_radius_all(34)
	_portrait_ring_noir.set_content_margin_all(0.0)
	var dlg_tex_path: String = "res://assets/sprites/ui/egyptian_hud/hud_dialogue_frame.png"
	if ResourceLoader.exists(dlg_tex_path):
		var d_tex: Texture2D = load(dlg_tex_path) as Texture2D
		var d_sb := StyleBoxTexture.new()
		d_sb.texture = d_tex
		d_sb.texture_margin_left = 48.0
		d_sb.texture_margin_right = 48.0
		d_sb.texture_margin_top = 24.0
		d_sb.texture_margin_bottom = 24.0
		d_sb.content_margin_left = 34.0
		d_sb.content_margin_right = 32.0
		d_sb.content_margin_top = 14.0
		d_sb.content_margin_bottom = 14.0
		_card_egypt_style = d_sb
		var p_sb := StyleBoxTexture.new()
		p_sb.texture = d_tex
		p_sb.texture_margin_left = 42.0
		p_sb.texture_margin_right = 42.0
		p_sb.texture_margin_top = 20.0
		p_sb.texture_margin_bottom = 20.0
		p_sb.content_margin_left = 36.0
		p_sb.content_margin_right = 36.0
		p_sb.content_margin_top = 18.0
		p_sb.content_margin_bottom = 18.0
		_pill_style = p_sb as StyleBox
	else:
		_card_egypt_style = _card_minimal_style
	_hud_style = str(SaveManager.get_settings().get("hud_style", "noir"))
	_card_style = _card_egypt_style if _hud_style == "egyptian" else (_card_minimal_style if _hud_style == "minimal" else _card_noir_style)
	if _pill_style == null:
		_pill_style = EclipseAAATheme.make_pill_subtitle_style()
	var clip_sh_path: String = "res://shaders/circle_clip.gdshader"
	if ResourceLoader.exists(clip_sh_path):
		var cmat := ShaderMaterial.new()
		cmat.shader = load(clip_sh_path) as Shader
		portrait_rect.material = cmat
	var ring_tex_path: String = "res://assets/sprites/ui/egyptian_hud/hud_portrait_ring.png"
	if ResourceLoader.exists(ring_tex_path) and not portrait_frame.has_node("GoldRingPivot"):
		# PanelContainer resets direct children to its inner rect, so nest the ring inside a Control pivot.
		var pivot := Control.new()
		pivot.name = "GoldRingPivot"
		pivot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait_frame.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED
		portrait_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		portrait_frame.add_child(pivot)
		var ring_ov := TextureRect.new()
		ring_ov.name = "GoldRingOverlay"
		ring_ov.texture = load(ring_tex_path) as Texture2D
		ring_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		# Measured hole of hud_portrait_ring.png (192x199) is x=[39..176], y=[16..154].
		ring_ov.offset_left = -18.0
		ring_ov.offset_top = -7.0
		ring_ov.offset_right = 8.0
		ring_ov.offset_bottom = 21.0
		ring_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ring_ov.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ring_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pivot.add_child(ring_ov)
		_gold_ring_overlay = ring_ov
	else:
		_gold_ring_overlay = portrait_frame.find_child("GoldRingOverlay", true, false) as TextureRect
	var inner_row: HBoxContainer = next_btn.get_parent() as HBoxContainer
	if inner_row != null and not inner_row.has_node("PyramidClearSpacer"):
		var sp := Control.new()
		sp.name = "PyramidClearSpacer"
		sp.custom_minimum_size = Vector2(144.0, 0.0)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_row.add_child(sp)
		inner_row.move_child(sp, next_btn.get_index())
		_pyramid_spacer = sp

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(_on_settings_changed)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	next_btn.pressed.connect(advance)
	panel.visible = false


func _exit_tree() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
		_fade_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_started):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_started)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 16.0, 12.0, 16.0, 14.0)
	if _pyramid_spacer != null:
		var vp_w: float = get_viewport().get_visible_rect().size.x
		_pyramid_spacer.custom_minimum_size.x = clampf((vp_w - 960.0) * 0.42, 0.0, 132.0)


func _on_settings_changed(s: Dictionary) -> void:
	_apply_subtitle_size(str(s.get("subtitle_size", "normal")))
	var hs: String = str(s.get("hud_style", "noir"))
	_hud_style = hs if (hs == "egyptian" or hs == "minimal" or hs == "noir") else "noir"
	_card_style = _card_egypt_style if _hud_style == "egyptian" else (_card_minimal_style if _hud_style == "minimal" else _card_noir_style)
	if _active and not _is_pill_mode:
		panel.add_theme_stylebox_override("panel", _card_style)
		panel.custom_minimum_size = Vector2(560, 104 if _hud_style == "egyptian" else (100 if _hud_style == "noir" else 88))
		portrait_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if _hud_style == "egyptian" else _portrait_ring_noir)
		if _gold_ring_overlay != null:
			_gold_ring_overlay.visible = (_hud_style == "egyptian")
		if _pyramid_spacer != null:
			_pyramid_spacer.visible = (_hud_style == "egyptian")


func show_sequence(lines: Array[Dictionary]) -> void:
	_queue.clear()
	for item: Dictionary in lines:
		_queue.append(item)
	_show_next()


func advance() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	if not _queue.is_empty():
		_show_next()
	else:
		_active = false
		panel.visible = false
		DialogueManager.hide_line()
		line_dismissed.emit()


func _show_next() -> void:
	if _queue.is_empty():
		_active = false
		panel.visible = false
		DialogueManager.hide_line()
		return
	var entry: Dictionary = _queue.pop_front()
	_dispatching_from_queue = true
	DialogueManager.show_line(
		str(entry.get("speaker", "")),
		str(entry.get("line", "")),
		str(entry.get("vo", "")),
		str(entry.get("mode", "card"))
	)
	_dispatching_from_queue = false


func is_pill_mode() -> bool:
	return _is_pill_mode


func _process(delta: float) -> void:
	if not _active or not _is_auto_dismiss_line:
		return
	_auto_timer += delta
	var p: Node3D = get_tree().get_first_node_in_group(&"player") as Node3D
	var moved_far: bool = false
	if (not _is_pill_mode) and p != null and _has_origin:
		moved_far = absf(p.global_position.x - _origin_x) > AUTO_DISMISS_DIST_M
	if _auto_timer >= _auto_limit or moved_far:
		# Never cut off an actively playing story voice line early (especially end-of-level narrator).
		if AudioManager.is_vo_playing():
			return
		_queue.clear()
		_active = false
		_is_auto_dismiss_line = false
		panel.visible = false
		DialogueManager.hide_line()
		line_dismissed.emit()


func _on_dialogue_started(speaker: String, line: String) -> void:
	if not _dispatching_from_queue:
		_queue.clear()
	_active = true
	_auto_timer = 0.0
	_is_pill_mode = (DialogueManager.current_mode == "pill")
	if _is_pill_mode:
		_is_auto_dismiss_line = true
		var vo_len: float = AudioManager.last_vo_duration_sec
		_auto_limit = (vo_len + PILL_VO_TAIL_SEC) if vo_len > 0.1 else PILL_FALLBACK_SEC
		next_btn.visible = false
		next_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.custom_minimum_size = Vector2(460, 82)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel", _pill_style)
		portrait_frame.custom_minimum_size = Vector2(50, 50)
		if _gold_ring_overlay != null:
			_gold_ring_overlay.visible = false
		if _pyramid_spacer != null:
			_pyramid_spacer.visible = false
	else:
		_is_auto_dismiss_line = _queue.is_empty()
		var card_vo_len: float = AudioManager.last_vo_duration_sec
		_auto_limit = maxf(AUTO_DISMISS_SEC, card_vo_len + CARD_VO_TAIL_SEC) if card_vo_len > 0.1 else AUTO_DISMISS_SEC
		next_btn.visible = true
		next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.custom_minimum_size = Vector2(560, 104 if _hud_style == "egyptian" else (100 if _hud_style == "noir" else 88))
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel", _card_style)
		portrait_frame.custom_minimum_size = Vector2(64, 64)
		portrait_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if _hud_style == "egyptian" else _portrait_ring_noir)
		if _gold_ring_overlay != null:
			_gold_ring_overlay.visible = (_hud_style == "egyptian")
		if _pyramid_spacer != null:
			_pyramid_spacer.visible = (_hud_style == "egyptian")

	var p: Node3D = get_tree().get_first_node_in_group(&"player") as Node3D
	if p != null:
		_origin_x = p.global_position.x
		_has_origin = true
	else:
		_has_origin = false
	speaker_label.text = speaker.to_upper()
	body_label.text = line
	var tex: Texture2D = DialogueManager.get_portrait_for_speaker(speaker)
	portrait_rect.texture = tex
	portrait_frame.visible = (tex != null)
	panel.visible = true
	if DisplayServer.get_name() != "headless":
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		panel.modulate.a = 0.0
		_fade_tween = create_tween()
		_fade_tween.set_ignore_time_scale(true)
		_fade_tween.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_CUBIC)


func dismiss_all() -> void:
	_queue.clear()
	_active = false
	_is_auto_dismiss_line = false
	panel.visible = false
	DialogueManager.hide_line()


func _on_dialogue_ended() -> void:
	_active = false
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _active and (not _is_pill_mode) and event.is_action_pressed(&"interact"):
		advance()
		get_viewport().set_input_as_handled()


func _apply_subtitle_size(mode: String) -> void:
	body_label.add_theme_font_override("font", EclipseAAATheme.get_body_font())
	body_label.add_theme_font_size_override("font_size", 22 if mode == "large" else 18)
