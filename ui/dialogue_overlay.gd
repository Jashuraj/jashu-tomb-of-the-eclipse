class_name DialogueOverlay
extends CanvasLayer
## Minimal speaker portrait + plain-English subtitle bubble clear of Android touch zones.

signal line_dismissed()

var _queue: Array[Dictionary] = []
var _active: bool = false

@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/VBox/BottomRow/Panel
@onready var portrait_frame: PanelContainer = $SafeArea/VBox/BottomRow/Panel/Inner/PortraitFrame
@onready var portrait_rect: TextureRect = $SafeArea/VBox/BottomRow/Panel/Inner/PortraitFrame/Portrait
@onready var speaker_label: Label = $SafeArea/VBox/BottomRow/Panel/Inner/TextVBox/SpeakerLabel
@onready var body_label: Label = $SafeArea/VBox/BottomRow/Panel/Inner/TextVBox/BodyLabel
@onready var next_btn: Button = $SafeArea/VBox/BottomRow/Panel/Inner/NextBtn


func _ready() -> void:
	layer = 15
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 16.0, 12.0, 16.0, 14.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 16.0, 12.0, 16.0, 14.0)
	)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(func(s: Dictionary) -> void:
		_apply_subtitle_size(str(s.get("subtitle_size", "normal")))
	)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	next_btn.pressed.connect(advance)
	panel.visible = false


func _exit_tree() -> void:
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_started):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_started)
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)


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
	DialogueManager.show_line(
		str(entry.get("speaker", "")),
		str(entry.get("line", "")),
		str(entry.get("vo", ""))
	)


func _on_dialogue_started(speaker: String, line: String) -> void:
	_active = true
	speaker_label.text = speaker.to_upper()
	body_label.text = line
	var tex: Texture2D = DialogueManager.get_portrait_for_speaker(speaker)
	portrait_rect.texture = tex
	portrait_frame.visible = (tex != null)
	panel.visible = true


func _on_dialogue_ended() -> void:
	_active = false
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _active and event.is_action_pressed(&"interact"):
		advance()
		get_viewport().set_input_as_handled()


func _apply_subtitle_size(mode: String) -> void:
	body_label.add_theme_font_size_override("font_size", 20 if mode == "large" else 15)
