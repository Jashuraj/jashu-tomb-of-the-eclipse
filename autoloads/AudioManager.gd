extends Node
## Audio manager for crossfading OGG music, looping ambience, pooled WAV SFX, and bus settings.

signal music_changed(track_path: String)
signal volumes_changed(master: float, music: float, sfx: float)

const SFX_POOL_SIZE: int = 10
const SFX_DIR: String = "res://assets/audio/sfx/"

const MUSIC_TITLE: String = "res://assets/audio/music/theme_title.ogg"
const MUSIC_L1_EXPLORE: String = "res://assets/audio/music/l1_harbor_explore.ogg"
const MUSIC_L1_COMBAT: String = "res://assets/audio/music/l1_harbor_combat.ogg"
const MUSIC_MIND_ROOM: String = "res://assets/audio/music/theme_mind_room.ogg"
const MUSIC_L2_EXPLORE: String = "res://assets/audio/music/l2_museum_explore.ogg"
const MUSIC_L2_COMBAT: String = "res://assets/audio/music/l2_museum_combat.ogg"
const MUSIC_L3_CHASE: String = "res://assets/audio/music/l3_viaduct_chase.ogg"
const MUSIC_L4_EXPLORE: String = "res://assets/audio/music/l4_auction_explore.ogg"
const MUSIC_L4_COMBAT: String = "res://assets/audio/music/l4_auction_combat.ogg"
const MUSIC_L5_EXPLORE: String = "res://assets/audio/music/l5_pyramid_explore.ogg"
const MUSIC_BOSS_SAND_WARDEN: String = "res://assets/audio/music/boss_sand_warden.ogg"
const MUSIC_L6_EXPLORE: String = "res://assets/audio/music/l6_crypt_explore.ogg"
const MUSIC_L7_EXPLORE: String = "res://assets/audio/music/l7_bent_interior.ogg"
const MUSIC_L8_CAMP: String = "res://assets/audio/music/l7_bent_interior.ogg"
const MUSIC_L9_EXPLORE: String = "res://assets/audio/music/l9_red_kiln.ogg"
const MUSIC_L10_BOSS: String = "res://assets/audio/music/l10_aswan_quarry.ogg"
const MUSIC_L12_BARGE: String = "res://assets/audio/music/l12_nile_barge.ogg"
const MUSIC_L15_CLIFF: String = "res://assets/audio/music/l15_sinai_cliff.ogg"
const MUSIC_L17_TOMBS: String = "res://assets/audio/music/l17_turquoise_tombs.ogg"
const MUSIC_BOSS_DUEL_FINALE: String = "res://assets/audio/music/boss_duel_finale.ogg"

const SFX_PATHS: Dictionary = {
	&"pistol_shot": SFX_DIR + "pistol_shot.wav",
	&"pistol_reload": SFX_DIR + "pistol_reload.wav",
	&"dagger_slash": SFX_DIR + "dagger_slash.wav",
	&"sword_parry_clang": SFX_DIR + "sword_parry_clang.wav",
	&"gun_parry_boom": SFX_DIR + "gun_parry_boom.wav",
	&"footstep_wet": SFX_DIR + "footstep_wet.wav",
	&"dodge_swoosh": SFX_DIR + "dodge_swoosh.wav",
	&"crowbar_swing": SFX_DIR + "crowbar_swing.wav",
	&"hit_thud": SFX_DIR + "hit_thud.wav",
	&"laser_lock_beep": SFX_DIR + "laser_lock_beep.wav",
	&"gold_pickup": SFX_DIR + "gold_pickup.wav",
	&"ui_click": SFX_DIR + "ui_click.wav",
	&"rain_ambience_loop": SFX_DIR + "rain_ambience_loop.wav",
	&"harbor_alarm_loop": SFX_DIR + "harbor_alarm_loop.wav",
	&"stone_recall_chime": SFX_DIR + "stone_recall_chime.wav",
	&"mind_lie_shatter": SFX_DIR + "mind_lie_shatter.wav",
	&"mind_lie_wrong": SFX_DIR + "mind_lie_wrong.wav",
	&"menu_gunshot": SFX_DIR + "menu_gunshot.wav",
	&"menu_mummy_rise": SFX_DIR + "menu_mummy_rise.wav",
	&"menu_mummy_scream": SFX_DIR + "menu_mummy_scream.wav",
	&"sfx_mummy_groan": SFX_DIR + "sfx_mummy_groan.ogg",
	&"sfx_crawler_hiss": SFX_DIR + "sfx_crawler_hiss.ogg",
	&"sfx_turret_jam": SFX_DIR + "sfx_turret_jam.ogg",
	&"sfx_sword_swing": SFX_DIR + "sfx_sword_swing.ogg",
	&"sfx_hit_flesh": SFX_DIR + "sfx_hit_flesh.ogg",
	&"sfx_hit_armor_clang": SFX_DIR + "sfx_hit_armor_clang.ogg",
	&"sfx_parry_perfect": SFX_DIR + "sfx_parry_perfect.ogg",
	&"sfx_gun_parry_flash": SFX_DIR + "sfx_gun_parry_flash.ogg",
	&"sfx_finisher_impact": SFX_DIR + "sfx_finisher_impact.ogg",
	&"sfx_player_hurt": SFX_DIR + "sfx_player_hurt.ogg",
	&"sfx_enemy_aggro_male": SFX_DIR + "sfx_enemy_aggro_male.ogg",
	&"sfx_knife_slash": SFX_DIR + "sfx_knife_slash.ogg",
	&"sfx_shield_bash": SFX_DIR + "sfx_shield_bash.ogg",
	&"sfx_enemy_rifle_lock": SFX_DIR + "sfx_enemy_rifle_lock.ogg",
	&"sfx_enemy_rifle_shot": SFX_DIR + "sfx_enemy_rifle_shot.ogg",
	&"sfx_shotgun_blast": SFX_DIR + "sfx_shotgun_blast.ogg",
	&"sfx_shotgun_pump": SFX_DIR + "sfx_shotgun_pump.ogg",
	&"sfx_grenade_throw": SFX_DIR + "sfx_grenade_throw.ogg",
	&"sfx_grenade_boom": SFX_DIR + "sfx_grenade_boom.ogg",
	&"sfx_brute_slam": SFX_DIR + "sfx_brute_slam.ogg",
	&"sfx_enemy_hurt": SFX_DIR + "sfx_enemy_hurt.ogg",
	&"sfx_enemy_death_thud": SFX_DIR + "sfx_enemy_death_thud.ogg",
	&"sfx_mummy_lunge": SFX_DIR + "sfx_mummy_lunge.ogg",
	&"sfx_mummy_death_crumble": SFX_DIR + "sfx_mummy_death_crumble.ogg",
	&"sfx_khopesh_cleave": SFX_DIR + "sfx_khopesh_cleave.ogg",
	&"sfx_scarab_scurry": SFX_DIR + "sfx_scarab_scurry.ogg",
	&"sfx_scarab_crush": SFX_DIR + "sfx_scarab_crush.ogg",
	&"sfx_boss_roar_stone": SFX_DIR + "sfx_boss_roar_stone.ogg",
	&"sfx_gunship_burst": SFX_DIR + "sfx_gunship_burst.ogg",
	&"sfx_gunship_missile_warn": SFX_DIR + "sfx_gunship_missile_warn.ogg",
	&"sfx_boss_stagger": SFX_DIR + "sfx_boss_stagger.ogg",
	&"sfx_boss_defeat": SFX_DIR + "sfx_boss_defeat.ogg",
	&"sfx_trap_spike_warn": SFX_DIR + "sfx_trap_spike_warn.wav",
	&"sfx_trap_spike_snap": SFX_DIR + "sfx_trap_spike_snap.wav",
	&"sfx_trap_blade_swoosh": SFX_DIR + "sfx_trap_blade_swoosh.wav",
	&"sfx_trap_boulder_rumble": SFX_DIR + "sfx_trap_boulder_rumble.wav",
	&"sfx_trap_slab_crack": SFX_DIR + "sfx_trap_slab_crack.wav",
	&"sfx_mummy_taunt_orig": SFX_DIR + "sfx_mummy_taunt_orig.wav",
	&"sfx_priest_wail_orig": SFX_DIR + "sfx_priest_wail_orig.wav",
	&"crate_knock_three": SFX_DIR + "crate_knock_three.wav",
	&"crate_knock_single": SFX_DIR + "crate_knock_single.wav",
	&"statue_ignite": SFX_DIR + "statue_ignite.wav",
	&"coin_pickup": SFX_DIR + "coin_pickup.wav",
	&"lever_pull": SFX_DIR + "lever_pull.wav",
	&"chain_grab": SFX_DIR + "chain_grab.wav",
	&"comic_page_turn": SFX_DIR + "comic_page_turn.wav",
	&"comic_panel_hit": SFX_DIR + "comic_panel_hit.wav",
	&"crusher_slam": SFX_DIR + "crusher_slam.wav",
}

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var current_music_path: String = ""

var _music_a: AudioStreamPlayer = null
var _music_b: AudioStreamPlayer = null
var _active_music_player: AudioStreamPlayer = null
var _music_tween: Tween = null
var _music_cache: Dictionary = {}
var _sfx_cache: Dictionary = {}
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _rain_player: AudioStreamPlayer = null
var _alarm_player: AudioStreamPlayer = null
var _vo_player: AudioStreamPlayer = null
var _vo_cache: Dictionary = {}
var _music_override_prev: String = ""
var _music_override_active: bool = false
var _vo_duck_tween: Tween = null
var _vo_duck_db: float = 0.0
var _vo_duck_active: bool = false
var last_vo_duration_sec: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_ensure_buses()
	_init_players()
	apply_volume_settings(master_volume, music_volume, sfx_volume)


func _exit_tree() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
		_music_tween = null
	if _vo_duck_tween != null and _vo_duck_tween.is_valid():
		_vo_duck_tween.kill()
		_vo_duck_tween = null
	for p: AudioStreamPlayer in [_music_a, _music_b, _rain_player, _alarm_player, _vo_player]:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
			p.free()
	for p: AudioStreamPlayer in _sfx_pool:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
			p.free()
	_music_a = null
	_music_b = null
	_active_music_player = null
	_rain_player = null
	_alarm_player = null
	_vo_player = null
	_sfx_pool.clear()
	_music_cache.clear()
	_sfx_cache.clear()
	_vo_cache.clear()
	EclipseAAATheme.clear_cache()


func _can_submit_playback() -> bool:
	return AudioServer.get_driver_name() != "Dummy"


func _ensure_buses() -> void:
	if AudioServer.get_bus_index(&"Music") < 0:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, &"Music")
		AudioServer.set_bus_send(idx, &"Master")
	if AudioServer.get_bus_index(&"SFX") < 0:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, &"SFX")
		AudioServer.set_bus_send(idx, &"Master")
	if AudioServer.get_bus_index(&"VO") < 0:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, &"VO")
		AudioServer.set_bus_send(idx, &"Master")


func _init_players() -> void:
	_music_a = AudioStreamPlayer.new()
	_music_a.name = "MusicPlayerA"
	_music_a.bus = &"Music"
	_music_a.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.name = "MusicPlayerB"
	_music_b.bus = &"Music"
	_music_b.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_b)
	_active_music_player = _music_a

	_rain_player = AudioStreamPlayer.new()
	_rain_player.name = "RainAmbiencePlayer"
	_rain_player.bus = &"SFX"
	_rain_player.volume_db = -12.0
	add_child(_rain_player)

	_alarm_player = AudioStreamPlayer.new()
	_alarm_player.name = "HarborAlarmPlayer"
	_alarm_player.bus = &"SFX"
	_alarm_player.volume_db = -14.0
	add_child(_alarm_player)

	_vo_player = AudioStreamPlayer.new()
	_vo_player.name = "VoiceOverPlayer"
	_vo_player.bus = &"VO"
	_vo_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_vo_player.volume_db = 0.0
	_vo_player.finished.connect(func() -> void: _set_vo_duck(false))
	add_child(_vo_player)

	for i: int in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		p.bus = &"SFX"
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_sfx_pool.append(p)


func apply_volume_settings(master: float, music: float, sfx: float) -> void:
	master_volume = clampf(master, 0.0, 1.0)
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	_set_bus_linear(&"Master", master_volume)
	_set_bus_linear(&"SFX", sfx_volume)
	_set_bus_linear(&"VO", sfx_volume)
	_apply_music_bus_db()
	volumes_changed.emit(master_volume, music_volume, sfx_volume)


func _apply_music_bus_db() -> void:
	var idx: int = AudioServer.get_bus_index(&"Music")
	if idx < 0:
		return
	var clamped: float = clampf(music_volume, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped) + _vo_duck_db)


func _set_vo_duck(active: bool) -> void:
	_vo_duck_active = active
	var target_db: float = -5.5 if active else 0.0
	var dur: float = 0.18 if active else 0.35
	if _vo_duck_tween != null and _vo_duck_tween.is_valid():
		_vo_duck_tween.kill()
	if not is_inside_tree():
		_vo_duck_db = target_db
		_apply_music_bus_db()
		return
	_vo_duck_tween = create_tween()
	_vo_duck_tween.set_ignore_time_scale(true)
	_vo_duck_tween.tween_method(func(v: float) -> void:
		_vo_duck_db = v
		_apply_music_bus_db()
	, _vo_duck_db, target_db, dur)


func is_vo_ducking() -> bool:
	return _vo_duck_active


func get_vo_duck_db() -> float:
	return _vo_duck_db


func _set_bus_linear(bus_name: StringName, linear_val: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var clamped: float = clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))


func _load_music_stream(track_path: String) -> AudioStream:
	if _music_cache.has(track_path):
		return _music_cache[track_path] as AudioStream
	if not ResourceLoader.exists(track_path):
		return null
	var stream: AudioStream = load(track_path) as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	_music_cache[track_path] = stream
	return stream


func play_music_with_fallback(primary_path: String, fallback_path: String, fade_sec: float = 1.0) -> void:
	var chosen: String = primary_path if ResourceLoader.exists(primary_path) else fallback_path
	play_music(chosen, fade_sec)


func play_music(track_path: String, fade_sec: float = 1.0) -> void:
	if track_path.is_empty():
		return
	if track_path == current_music_path and _active_music_player != null and _active_music_player.playing:
		return
	current_music_path = track_path
	music_changed.emit(track_path)

	var stream: AudioStream = _load_music_stream(track_path)
	if stream == null or _music_a == null or _music_b == null:
		return

	var old_player: AudioStreamPlayer = _active_music_player
	var new_player: AudioStreamPlayer = _music_b if old_player == _music_a else _music_a
	_active_music_player = new_player

	new_player.stream = stream
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()

	var dur: float = maxf(fade_sec, 0.0)
	if dur <= 0.01:
		new_player.volume_db = 0.0
		if _can_submit_playback():
			new_player.play()
		if old_player != null and old_player != new_player:
			old_player.stop()
		return

	new_player.volume_db = -36.0
	if _can_submit_playback():
		new_player.play()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	_music_tween.set_ignore_time_scale(true)
	_music_tween.tween_property(new_player, "volume_db", 0.0, dur)
	if old_player != null and old_player.playing and old_player != new_player:
		_music_tween.tween_property(old_player, "volume_db", -40.0, dur)
		_music_tween.chain().tween_callback(func() -> void:
			if old_player != _active_music_player:
				old_player.stop()
		)


func stop_music(fade_sec: float = 0.5) -> void:
	current_music_path = ""
	music_changed.emit("")
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if fade_sec <= 0.01:
		if _music_a != null:
			_music_a.stop()
		if _music_b != null:
			_music_b.stop()
		return
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	_music_tween.set_ignore_time_scale(true)
	for p: AudioStreamPlayer in [_music_a, _music_b]:
		if p != null and p.playing:
			_music_tween.tween_property(p, "volume_db", -40.0, fade_sec)
	_music_tween.chain().tween_callback(func() -> void:
		if _music_a != null and current_music_path.is_empty():
			_music_a.stop()
		if _music_b != null and current_music_path.is_empty():
			_music_b.stop()
	)


func _load_sfx_stream(sfx_id: StringName, make_loop: bool = false) -> AudioStream:
	if _sfx_cache.has(sfx_id):
		return _sfx_cache[sfx_id] as AudioStream
	var path: String = str(SFX_PATHS.get(sfx_id, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	if make_loop and stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		# Approximate sample frames for 16-bit mono PCM looping.
		wav.loop_end = int(wav.data.size() / 2)
	_sfx_cache[sfx_id] = stream
	return stream


func play_sfx(sfx_id: StringName, pitch_jitter: float = 0.0, volume_db: float = 0.0) -> void:
	if _sfx_pool.is_empty():
		return
	var stream: AudioStream = _load_sfx_stream(sfx_id, false)
	if stream == null:
		return
	var p: AudioStreamPlayer = _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + (_rng.randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 0.0)
	if _can_submit_playback():
		p.play()


func set_rain_ambience(active: bool) -> void:
	if _rain_player == null:
		return
	if active:
		var stream: AudioStream = _load_sfx_stream(&"rain_ambience_loop", true)
		if stream != null and (not _rain_player.playing or _rain_player.stream != stream):
			_rain_player.stream = stream
			if _can_submit_playback():
				_rain_player.play()
	else:
		_rain_player.stop()


func set_harbor_alarm(active: bool) -> void:
	if _alarm_player == null:
		return
	if active:
		var stream: AudioStream = _load_sfx_stream(&"harbor_alarm_loop", true)
		if stream != null and (not _alarm_player.playing or _alarm_player.stream != stream):
			_alarm_player.stream = stream
			if _can_submit_playback():
				_alarm_player.play()
	else:
		_alarm_player.stop()


func stop_all_ambience() -> void:
	set_rain_ambience(false)
	set_harbor_alarm(false)


func push_music_override(track_path: String, fade_sec: float = 0.7) -> void:
	if track_path.is_empty():
		return
	if not _music_override_active:
		_music_override_prev = current_music_path
		_music_override_active = true
	play_music(track_path, fade_sec)


func pop_music_override(fade_sec: float = 0.7) -> void:
	if not _music_override_active:
		return
	_music_override_active = false
	var restore_path: String = _music_override_prev
	_music_override_prev = ""
	if not restore_path.is_empty():
		play_music(restore_path, fade_sec)


func play_vo(vo_path: String) -> void:
	if _vo_player == null:
		return
	_vo_player.stop()
	last_vo_duration_sec = 0.0
	if vo_path.is_empty() or not ResourceLoader.exists(vo_path):
		_set_vo_duck(false)
		return
	var stream: AudioStream = null
	if _vo_cache.has(vo_path):
		stream = _vo_cache[vo_path] as AudioStream
	else:
		stream = load(vo_path) as AudioStream
		_vo_cache[vo_path] = stream
	if stream != null:
		_vo_player.stream = stream
		last_vo_duration_sec = maxf(0.0, stream.get_length())
		_set_vo_duck(true)
		if _can_submit_playback():
			_vo_player.play()


func stop_vo() -> void:
	if _vo_player != null:
		_vo_player.stop()
	last_vo_duration_sec = 0.0
	_set_vo_duck(false)
