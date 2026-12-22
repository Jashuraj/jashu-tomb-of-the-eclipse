class_name MindRoomOverlay
extends CanvasLayer
## 3-Step Mind Room scene reconstruction overlay with timeline scrubber, Echo silhouettes,
## clue hotspot inspection, and Mind Lie shattering (GL Compatibility safe).

signal closed()
signal step_changed(step_index: int)
signal clue_inspected(clue_id: StringName)
signal wrong_accusation(clue_id: StringName, lucidity_after: int)
signal mind_lie_shattered(echo_id: StringName, clue_id: StringName, reveal_note: String)

const LOW_LUCIDITY_THRESHOLD: int = 25
const ECHO_SPRITE_SHEETS: Dictionary = {
	"smuggler": "res://assets/sprites/enemies/smuggler_sheet.png",
	"jashu": "res://assets/sprites/player/jashu_sheet.png",
	"npc": "res://assets/sprites/npcs/tariq_khaled_sheet.png",
}

var _player: JashuPlayer = null
var _zone: StoneRecallZone = null
var _echo_data: Dictionary = {}
var _steps: Array = []
var _current_step: int = 0
var _selected_clue_id: StringName = &""
var _inspected_clues: Dictionary = {}
var _echo_world_root: Node3D = null
var _hotspot_buttons: Array[Dictionary] = []
var _lie_sprites: Array[Sprite3D] = []
var _time_sec: float = 0.0
var _grade_mat: ShaderMaterial = null
var _closing: bool = false
var _music_pushed: bool = false

@onready var grade_rect: ColorRect = $GradeRect
@onready var flash_rect: ColorRect = $FlashRect
@onready var hotspot_layer: Control = $HotspotLayer
@onready var safe_area: MarginContainer = $SafeArea
@onready var title_label: Label = $SafeArea/RootVBox/TopRow/HeaderPanel/HeaderVBox/TitleLabel
@onready var status_label: Label = $SafeArea/RootVBox/TopRow/HeaderPanel/HeaderVBox/StatusLabel
@onready var glitch_warn: Label = $SafeArea/RootVBox/TopRow/HeaderPanel/HeaderVBox/GlitchWarn
@onready var exit_btn: Button = $SafeArea/RootVBox/TopRow/ExitBtn
@onready var clue_panel: PanelContainer = $SafeArea/RootVBox/MidRow/CluePanel
@onready var clue_tag: Label = $SafeArea/RootVBox/MidRow/CluePanel/ClueVBox/ClueTag
@onready var clue_title: Label = $SafeArea/RootVBox/MidRow/CluePanel/ClueVBox/ClueTitle
@onready var clue_body: Label = $SafeArea/RootVBox/MidRow/CluePanel/ClueVBox/ClueBody
@onready var feedback_label: Label = $SafeArea/RootVBox/MidRow/CluePanel/ClueVBox/FeedbackLabel
@onready var shatter_btn: Button = $SafeArea/RootVBox/MidRow/CluePanel/ClueVBox/ShatterBtn
@onready var step_summary: Label = $SafeArea/RootVBox/BottomPanel/BottomVBox/StepSummary
@onready var step_0_btn: Button = $SafeArea/RootVBox/BottomPanel/BottomVBox/StepButtonsRow/Step0Btn
@onready var step_1_btn: Button = $SafeArea/RootVBox/BottomPanel/BottomVBox/StepButtonsRow/Step1Btn
@onready var step_2_btn: Button = $SafeArea/RootVBox/BottomPanel/BottomVBox/StepButtonsRow/Step2Btn
@onready var timeline_slider: HSlider = $SafeArea/RootVBox/BottomPanel/BottomVBox/TimelineSlider


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	EclipseAAATheme.apply_to(safe_area)
	EclipseAAATheme.style_header(title_label, 18, EclipseAAATheme.CYAN)
	EclipseAAATheme.style_header(clue_title, 16, EclipseAAATheme.IVORY)
	EclipseAAATheme.style_danger_button(shatter_btn)
	_grade_mat = grade_rect.material as ShaderMaterial
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	hotspot_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ctrl: Control in [exit_btn, shatter_btn, step_0_btn, step_1_btn, step_2_btn, timeline_slider]:
		ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)

	exit_btn.pressed.connect(close)
	shatter_btn.pressed.connect(func() -> void: attempt_shatter_selected())
	step_0_btn.pressed.connect(func() -> void: set_step(0))
	step_1_btn.pressed.connect(func() -> void: set_step(1))
	step_2_btn.pressed.connect(func() -> void: set_step(2))
	timeline_slider.value_changed.connect(func(v: float) -> void:
		var idx: int = clampi(int(round(v)), 0, maxi(0, _steps.size() - 1))
		if idx != _current_step:
			set_step(idx)
	)

	get_tree().paused = true


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 20.0, 14.0, 20.0, 14.0)


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)
	_cleanup_world_echoes()
	if _music_pushed:
		_music_pushed = false
		AudioManager.pop_music_override(0.7)
	if _player != null and is_instance_valid(_player):
		_player.set_mind_room_active(false)
		if _player.lucidity_changed.is_connected(_on_lucidity_changed):
			_player.lucidity_changed.disconnect(_on_lucidity_changed)
	if get_tree() != null and get_tree().paused:
		get_tree().paused = false


func setup(player: JashuPlayer, zone: StoneRecallZone) -> void:
	_player = player
	_zone = zone
	_echo_data = zone.get_echo_data() if zone != null else {}
	_steps = _echo_data.get("steps", [])
	title_label.text = "MIND ROOM  •  %s" % str(_echo_data.get("title", "MEMORY ECHO")).to_upper()

	if _player != null:
		_player.set_mind_room_active(true)
		if not _player.lucidity_changed.is_connected(_on_lucidity_changed):
			_player.lucidity_changed.connect(_on_lucidity_changed)
		_on_lucidity_changed(_player.lucidity, _player.max_lucidity)

	_ensure_echo_world_root()
	if not _music_pushed:
		_music_pushed = true
		AudioManager.push_music_override(AudioManager.MUSIC_MIND_ROOM, 0.7)
	timeline_slider.max_value = float(maxi(0, _steps.size() - 1))
	set_step(0)
	if _zone != null:
		_zone.notify_activated()


func _ensure_echo_world_root() -> void:
	if _echo_world_root != null and is_instance_valid(_echo_world_root):
		return
	var host: Node = get_parent() if get_parent() != null else get_tree().root
	_echo_world_root = Node3D.new()
	_echo_world_root.name = "MindRoomEchoWorld"
	_echo_world_root.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(_echo_world_root)


func _cleanup_world_echoes() -> void:
	_lie_sprites.clear()
	if _echo_world_root != null and is_instance_valid(_echo_world_root):
		_echo_world_root.queue_free()
	_echo_world_root = null
	for entry: Dictionary in _hotspot_buttons:
		var btn: Button = entry.get("button") as Button
		if btn != null and is_instance_valid(btn):
			btn.queue_free()
	_hotspot_buttons.clear()


func _on_lucidity_changed(current: int, max_val: int) -> void:
	status_label.text = "LUCIDITY: %d/%d  |  LIES BROKEN: %d" % [current, max_val, GameManager.current_mind_lies_broken]
	var low_luc: bool = current <= LOW_LUCIDITY_THRESHOLD
	glitch_warn.visible = low_luc
	if _grade_mat != null:
		_grade_mat.set_shader_parameter("glitch_amount", 0.65 if low_luc else 0.0)


func _process(delta: float) -> void:
	_time_sec += delta
	if _grade_mat != null:
		_grade_mat.set_shader_parameter("time_sec", _time_sec)

	# Flicker crimson/cyan on Mind Lie Echo silhouettes and hotspot buttons when unshattered.
	var lie_broken: bool = _zone != null and _zone.is_lie_broken
	var flicker_red: bool = (not lie_broken) and fmod(_time_sec * 4.2, 1.0) > 0.66
	for s: Sprite3D in _lie_sprites:
		if s != null and is_instance_valid(s):
			s.modulate = Color(1.0, 0.24, 0.30, 1.0) if flicker_red else Color(0.26, 0.94, 1.0, 1.0)

	# Re-project 3D clue hotspot world positions to screen buttons (handles camera & aspect changes).
	var cam: Camera3D = _player.camera if (_player != null and is_instance_valid(_player)) else get_viewport().get_camera_3d()
	for entry: Dictionary in _hotspot_buttons:
		var btn: Button = entry["button"] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		var wpos: Vector3 = entry["world_pos"]
		if cam != null and not cam.is_position_behind(wpos):
			var sp: Vector2 = cam.unproject_position(wpos)
			btn.position = sp - btn.size * 0.5
			btn.visible = true
		else:
			btn.visible = false
		var clue: Dictionary = entry["clue"]
		var is_lie: bool = bool(clue.get("is_mind_lie", false))
		var cid: StringName = StringName(str(clue.get("id", "")))
		var inspected: bool = _inspected_clues.has(cid)
		if is_lie and lie_broken:
			btn.modulate = Color(0.25, 1.0, 0.55, 1.0)
		elif is_lie and inspected and flicker_red:
			btn.modulate = Color(1.0, 0.26, 0.30, 1.0)
		elif cid == _selected_clue_id:
			btn.modulate = Color(1.0, 0.90, 0.36, 1.0)
		elif inspected:
			btn.modulate = Color(0.32, 0.92, 0.98, 1.0)
		else:
			btn.modulate = Color(0.95, 0.78, 0.32, 1.0)


func set_step(step_index: int) -> void:
	if _steps.is_empty():
		return
	var clamped: int = clampi(step_index, 0, _steps.size() - 1)
	_current_step = clamped
	timeline_slider.set_value_no_signal(float(clamped))
	var step_data: Dictionary = _steps[clamped]
	step_summary.text = "STEP %d / %d  —  %s:  %s" % [
		clamped + 1,
		_steps.size(),
		str(step_data.get("label", "ECHO")).to_upper(),
		str(step_data.get("summary", "")),
	]
	_update_step_button_labels(clamped)
	_rebuild_step_visuals(step_data)
	_selected_clue_id = &""
	clue_panel.visible = false
	feedback_label.visible = false
	step_changed.emit(clamped)


func _update_step_button_labels(active_idx: int) -> void:
	var btns: Array[Button] = [step_0_btn, step_1_btn, step_2_btn]
	for i: int in btns.size():
		if i < _steps.size():
			var lbl: String = str((_steps[i] as Dictionary).get("label", "STEP %d" % (i + 1))).to_upper()
			btns[i].text = "> %d: %s <" % [i + 1, lbl] if i == active_idx else "%d: %s" % [i + 1, lbl]
			btns[i].modulate = Color(0.28, 0.96, 1.0, 1.0) if i == active_idx else Color(0.82, 0.85, 0.90, 0.9)
			btns[i].visible = true
		else:
			btns[i].visible = false


func _rebuild_step_visuals(step_data: Dictionary) -> void:
	_lie_sprites.clear()
	if _echo_world_root != null:
		for c: Node in _echo_world_root.get_children():
			c.queue_free()
	for entry: Dictionary in _hotspot_buttons:
		var old_btn: Button = entry.get("button") as Button
		if old_btn != null and is_instance_valid(old_btn):
			old_btn.queue_free()
	_hotspot_buttons.clear()

	# Spawn translucent-style glowing Echo Sprite3D silhouettes (strictly ALPHA_CUT_DISCARD).
	var echoes: Array = step_data.get("echoes", [])
	var lie_broken: bool = _zone != null and _zone.is_lie_broken
	for e_raw: Variant in echoes:
		var ed: Dictionary = e_raw as Dictionary
		var s := Sprite3D.new()
		s.name = "Echo_%s" % str(ed.get("id", "actor"))
		s.position = ed.get("world_pos", Vector3(2.5, 1.024, 0.0))
		s.pixel_size = 0.008
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.shaded = false
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var sheet_key: String = str(ed.get("sheet", "smuggler"))
		var sheet_path: String = str(ECHO_SPRITE_SHEETS.get(sheet_key, ECHO_SPRITE_SHEETS["smuggler"]))
		if ResourceLoader.exists(sheet_path):
			var atlas := AtlasTexture.new()
			atlas.atlas = load(sheet_path)
			var cell: Vector2i = ed.get("cell", Vector2i(0, 0))
			atlas.region = Rect2(cell.x * 256, cell.y * 256, 256, 256)
			s.texture = atlas
		s.flip_h = bool(ed.get("flip_h", false))
		var is_lie_echo: bool = bool(ed.get("is_lie_flicker", false))
		if is_lie_echo and lie_broken:
			s.flip_h = not s.flip_h
			s.modulate = Color(0.95, 0.80, 0.34, 1.0)
		else:
			s.modulate = ed.get("tint", Color(0.26, 0.94, 1.0, 1.0))
		_echo_world_root.add_child(s)
		if is_lie_echo and not lie_broken:
			_lie_sprites.append(s)

		# Simple glowing ground disc ring marker beneath each echo.
		var ring := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(1.15, 0.05, 0.7)
		ring.mesh = rm
		ring.position = Vector3(s.position.x, 0.04, s.position.z)
		var rmat := StandardMaterial3D.new()
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.albedo_color = Color(1.0, 0.25, 0.30, 0.85) if (is_lie_echo and not lie_broken) else Color(0.23, 0.91, 1.0, 0.72)
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring.material_override = rmat
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_echo_world_root.add_child(ring)

	# Build clickable/tappable 2D projected Clue Hotspot buttons (>= 56x56 dp).
	var clues: Array = step_data.get("clues", [])
	for c_raw: Variant in clues:
		var cd: Dictionary = c_raw as Dictionary
		var cid := StringName(str(cd.get("id", "")))
		var btn := Button.new()
		btn.name = "Hotspot_%s" % str(cid)
		btn.custom_minimum_size = Vector2(60, 60)
		btn.size = Vector2(60, 60)
		btn.text = "!" if bool(cd.get("is_mind_lie", false)) and lie_broken else "?"
		btn.tooltip_text = str(cd.get("title", "Inspect Clue"))
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.pressed.connect(func() -> void: select_clue(cid))
		hotspot_layer.add_child(btn)
		_hotspot_buttons.append({
			"button": btn,
			"clue": cd,
			"world_pos": cd.get("world_pos", Vector3(2.5, 1.6, 0.0)),
		})


func _find_clue_in_current_step(clue_id: StringName) -> Dictionary:
	if _current_step < 0 or _current_step >= _steps.size():
		return {}
	for c_raw: Variant in (_steps[_current_step] as Dictionary).get("clues", []):
		var cd: Dictionary = c_raw as Dictionary
		if StringName(str(cd.get("id", ""))) == clue_id:
			return cd
	return {}


func select_clue(clue_id: StringName) -> void:
	var cd: Dictionary = _find_clue_in_current_step(clue_id)
	if cd.is_empty():
		return
	AudioManager.play_sfx(&"ui_click", 0.04)
	_selected_clue_id = clue_id
	_inspected_clues[clue_id] = true
	var is_lie: bool = bool(cd.get("is_mind_lie", false))
	var lie_broken: bool = _zone != null and _zone.is_lie_broken
	clue_title.text = str(cd.get("title", "Clue"))
	if is_lie and lie_broken:
		clue_tag.text = "EXPOSED CONTRADICTION"
		clue_body.text = str(cd.get("reveal_note", cd.get("note", "")))
		shatter_btn.visible = false
	elif is_lie:
		clue_tag.text = "EVIDENCE CLUE  •  CHECK CLOSELY"
		clue_body.text = str(cd.get("note", ""))
		shatter_btn.visible = not lie_broken
	else:
		clue_tag.text = "EVIDENCE CLUE"
		clue_body.text = str(cd.get("note", ""))
		shatter_btn.visible = not lie_broken
	feedback_label.visible = false
	clue_panel.visible = true
	clue_inspected.emit(clue_id)


func attempt_shatter_selected() -> bool:
	if _zone == null or _zone.is_lie_broken:
		return false
	if _selected_clue_id == &"":
		# Auto-select first clue in the current step if player hits [E] immediately.
		var cur_clues: Array = (_steps[_current_step] as Dictionary).get("clues", [])
		if not cur_clues.is_empty():
			select_clue(StringName(str((cur_clues[0] as Dictionary).get("id", ""))))
		else:
			return false
	var cd: Dictionary = _find_clue_in_current_step(_selected_clue_id)
	if cd.is_empty():
		return false

	var is_lie: bool = bool(cd.get("is_mind_lie", false))
	if is_lie:
		var reveal_text: String = str(cd.get("reveal_note", "CONTRADICTION SHATTERED."))
		AudioManager.play_sfx(&"mind_lie_shatter", 0.03)
		_trigger_flash(Color(0.32, 0.96, 1.0, 0.72), 0.55)
		GameManager.trigger_hit_stop(0.08, 0.1)
		if _player != null:
			var reward: int = _player.tuning.mind_lie_shatter_lucidity
			_player.adjust_lucidity(reward)
			_player.add_mind_lie_broken()
		GameManager.record_mind_lie_broken(str(_zone.echo_id))
		_zone.mark_lie_broken(_selected_clue_id, reveal_text)
		clue_tag.text = "EXPOSED CONTRADICTION (+12 LUCIDITY)"
		clue_body.text = reveal_text
		feedback_label.text = "SECRET UNLOCKED!"
		feedback_label.add_theme_color_override("font_color", Color(0.28, 0.98, 0.65, 1.0))
		feedback_label.visible = true
		shatter_btn.visible = false
		if _player != null:
			_on_lucidity_changed(_player.lucidity, _player.max_lucidity)
		_rebuild_step_visuals(_steps[_current_step])
		mind_lie_shattered.emit(_zone.echo_id, _selected_clue_id, reveal_text)
		return true

	# Wrong accusation drains Lucidity with whisper glitch feedback.
	AudioManager.play_sfx(&"mind_lie_wrong", 0.06)
	_trigger_flash(Color(0.96, 0.16, 0.20, 0.45), 0.42)
	var penalty: int = _player.tuning.mind_lie_wrong_lucidity if _player != null else 10
	if _player != null:
		_player.adjust_lucidity(-penalty)
	var hint: String = str(cd.get("lie_hint", "This memory holds true. Compare hands and shadows across steps."))
	feedback_label.text = "MEMORY HOLDS TRUE (-%d LUCIDITY): %s" % [penalty, hint]
	feedback_label.add_theme_color_override("font_color", Color(1.0, 0.46, 0.40, 1.0))
	feedback_label.visible = true
	wrong_accusation.emit(_selected_clue_id, _player.lucidity if _player != null else 0)
	return false


func _trigger_flash(col: Color, dur: float) -> void:
	flash_rect.color = col
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(flash_rect, "color:a", 0.0, dur)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"power_activate"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_left"):
		set_step(_current_step - 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_right"):
		set_step(_current_step + 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact"):
		attempt_shatter_selected()
		get_viewport().set_input_as_handled()


func close() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play_sfx(&"ui_click", 0.04)
	_cleanup_world_echoes()
	if _music_pushed:
		_music_pushed = false
		AudioManager.pop_music_override(0.7)
	if _player != null and is_instance_valid(_player):
		_player.set_mind_room_active(false)
	if get_tree() != null:
		get_tree().paused = false
	closed.emit()
	queue_free()
