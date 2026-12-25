class_name IntroSequence
extends Control
## Prologue wrapper backed by the ONE reusable ComicSequencePlayer (D16).

const PROLOGUE_JSON_PATH: String = "res://data/season_1_reboot/prologue_sequence.json"
const PILOT_L1_SCENE: String = "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn"

@onready var player: ComicSequencePlayer = $ComicSequencePlayer
var slide_rect: TextureRect = null
var subtitle_label: Label = null
var _finished: bool = false


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	slide_rect = player.slide_rect
	subtitle_label = player.subtitle_label
	player.sequence_finished.connect(_on_finished)
	player.load_sequence(PROLOGUE_JSON_PATH, {
		"sequence_type": "prologue",
		"final_cta_text": "PLAY LEVEL 1",
		"auto_play": true,
		"replay_mode": true,
	})


func _on_finished(_seq_type: String, _completed: bool) -> void:
	skip_intro()


func advance_slide() -> void:
	player.advance_slide()


func prev_slide() -> void:
	player.prev_slide()


func toggle_pause() -> void:
	player.toggle_pause()


func get_scene_count() -> int:
	return player.get_scene_count()


func get_total_duration() -> float:
	return player.get_total_duration()


func get_current_slide_index() -> int:
	return player.get_current_slide_index()


func skip_intro() -> void:
	if _finished:
		return
	_finished = true
	AudioManager.stop_vo()
	AudioManager.play_sfx(&"ui_click", 0.04)
	if ResourceLoader.exists(PILOT_L1_SCENE):
		TransitionManager.transition_to_scene(PILOT_L1_SCENE)
	else:
		GameManager.start_level(1)
