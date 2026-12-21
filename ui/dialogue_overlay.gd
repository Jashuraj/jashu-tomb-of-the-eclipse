class_name DialogueOverlay
extends CanvasLayer
## Minimal plain-English speaker and subtitle bubble hooked to DialogueManager.

signal line_dismissed()

var _queue: Array[Dictionary] = []
var _active: bool = false

@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/VBox/Panel
@onready var speaker_label: Label = $SafeArea/VBox/Panel/Inner/SpeakerLabel
@onready var body_label: Label = $SafeArea/VBox/Panel/Inner/BodyLabel
@onready var next_btn: Button = $SafeArea/VBox/Panel/Inner/NextBtn


func _ready() -> void:
	layer = 15
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	next_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 12.0, 24.0, 18.0)
	get_viewport().size_changed.connect(func() -> void:
		SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 12.0, 24.0, 18.0)
	)
	_apply_subtitle_size(str(SaveManager.get_settings().get("subtitle_size", "normal")))
	SaveManager.settings_changed.connect(func(s: Dictionary) -> void:
		_apply_subtitle_size(str(s.get("subtitle_size", "normal")))
	)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	next_btn.pressed.connect(advance)
	panel.visible = false


func show_sequence(lines: Array[Dictionary]) -> void:
	_queue.clear()
	for item: Dictionary in lines:
		_queue.append(item)
	_show_next()


func advance() -> void:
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
	DialogueManager.show_line(str(entry.get("speaker", "")), str(entry.get("line", "")))


func _on_dialogue_started(speaker: String, line: String) -> void:
	_active = true
	speaker_label.text = speaker.to_upper()
	body_label.text = line
	panel.visible = true


func _on_dialogue_ended() -> void:
	_active = false
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _active and event.is_action_pressed(&"interact"):
		advance()
		get_viewport().set_input_as_handled()


func _apply_subtitle_size(mode: String) -> void:
	body_label.add_theme_font_size_override("font_size", 22 if mode == "large" else 16)
