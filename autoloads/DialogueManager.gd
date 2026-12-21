extends Node
## Stub plain-English subtitle and portrait bubble manager (Step 1 stub).

signal dialogue_started(speaker: String, line: String)
signal dialogue_ended()

var is_showing: bool = false


func show_line(speaker: String, line: String) -> void:
	is_showing = true
	dialogue_started.emit(speaker, line)


func hide_line() -> void:
	if not is_showing:
		return
	is_showing = false
	dialogue_ended.emit()
