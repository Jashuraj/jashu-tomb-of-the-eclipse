extends Node
## Stub audio manager for crossfading OGG music and pooled WAV SFX (Step 1 stub).

signal music_changed(track_path: String)

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0


func play_music(track_path: String, _fade_sec: float = 1.0) -> void:
	if track_path.is_empty():
		return
	music_changed.emit(track_path)


func stop_music(_fade_sec: float = 0.5) -> void:
	music_changed.emit("")


func play_sfx(_sfx_id: StringName, _pitch_jitter: float = 0.0) -> void:
	pass
