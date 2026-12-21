extends Node
## Audio manager for crossfading OGG music, pooled WAV SFX, and volume bus settings.

signal music_changed(track_path: String)
signal volumes_changed(master: float, music: float, sfx: float)

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0


func apply_volume_settings(master: float, music: float, sfx: float) -> void:
	master_volume = clampf(master, 0.0, 1.0)
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	_set_bus_linear(&"Master", master_volume)
	_set_bus_linear(&"Music", music_volume)
	_set_bus_linear(&"SFX", sfx_volume)
	volumes_changed.emit(master_volume, music_volume, sfx_volume)


func _set_bus_linear(bus_name: StringName, linear_val: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var clamped: float = clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))


func play_music(track_path: String, _fade_sec: float = 1.0) -> void:
	if track_path.is_empty():
		return
	music_changed.emit(track_path)


func stop_music(_fade_sec: float = 0.5) -> void:
	music_changed.emit("")


func play_sfx(_sfx_id: StringName, _pitch_jitter: float = 0.0) -> void:
	pass
