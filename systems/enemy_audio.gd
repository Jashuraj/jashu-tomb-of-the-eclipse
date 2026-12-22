class_name EnemyAudioComponent
extends Node3D
## Reusable 3D SFX component attached to every regular enemy and all 4 Season 1 bosses.
## Uses AudioStreamPlayer3D on the SFX bus with ±5% pitch jitter, global >=0.08 s per-SFX
## cooldown, and a 6-voice cap for simultaneous non-boss sounds to prevent Android clipping.

const MIN_COOLDOWN_MS: int = 80
const MAX_NON_BOSS_VOICES: int = 6

const ARCHETYPE_EVENTS: Dictionary = {
	&"smuggler": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_sword_swing",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"knife_flanker": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_parry_perfect",
		&"attack": &"sfx_knife_slash",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"ironwing_shield": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_shield_bash",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"ironwing_rifle": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_enemy_rifle_lock",
		&"attack": &"sfx_enemy_rifle_shot",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"breacher_shotgun": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_shotgun_pump",
		&"attack": &"sfx_shotgun_blast",
		&"reload": &"sfx_shotgun_pump",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"saboteur_grenadier": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_grenade_throw",
		&"blast": &"sfx_grenade_boom",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_enemy_death_thud",
	},
	&"cultist_brute": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_brute_slam",
		&"hurt": &"sfx_enemy_hurt",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_boss_stagger",
		&"death": &"sfx_enemy_death_thud",
	},
	&"linen_husk": {
		&"aggro": &"sfx_mummy_groan",
		&"windup": &"sfx_mummy_groan",
		&"attack": &"sfx_mummy_lunge",
		&"hurt": &"sfx_hit_flesh",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_mummy_death_crumble",
	},
	&"tomb_crawler": {
		&"aggro": &"sfx_crawler_hiss",
		&"windup": &"sfx_crawler_hiss",
		&"attack": &"sfx_mummy_lunge",
		&"hurt": &"sfx_hit_flesh",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_parry_perfect",
		&"death": &"sfx_mummy_death_crumble",
	},
	&"khopesh_guardian": {
		&"aggro": &"sfx_mummy_groan",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_khopesh_cleave",
		&"hurt": &"sfx_hit_flesh",
		&"armor": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_boss_stagger",
		&"death": &"sfx_mummy_death_crumble",
	},
	&"scarab_swarm": {
		&"aggro": &"sfx_scarab_scurry",
		&"windup": &"sfx_scarab_scurry",
		&"attack": &"sfx_scarab_scurry",
		&"hurt": &"sfx_scarab_crush",
		&"death": &"sfx_scarab_crush",
	},
	&"boss_sand_warden": {
		&"aggro": &"sfx_boss_roar_stone",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_brute_slam",
		&"phase2": &"sfx_boss_roar_stone",
		&"hurt": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_boss_stagger",
		&"death": &"sfx_boss_defeat",
	},
	&"boss_gunship_rig": {
		&"aggro": &"sfx_gunship_missile_warn",
		&"windup": &"sfx_gunship_missile_warn",
		&"attack": &"sfx_gunship_burst",
		&"phase2": &"sfx_gunship_missile_warn",
		&"hurt": &"sfx_hit_armor_clang",
		&"stagger": &"sfx_boss_stagger",
		&"death": &"sfx_boss_defeat",
	},
	&"boss_duelist": {
		&"aggro": &"sfx_enemy_aggro_male",
		&"windup": &"sfx_gun_parry_flash",
		&"attack": &"sfx_khopesh_cleave",
		&"phase2": &"sfx_boss_roar_stone",
		&"hurt": &"sfx_enemy_hurt",
		&"stagger": &"sfx_boss_stagger",
		&"death": &"sfx_boss_defeat",
	},
}

static var _last_played_ms: Dictionary = {}
static var _active_non_boss: int = 0
static var _stream_cache: Dictionary = {}

var archetype: StringName = &"smuggler"
var is_boss: bool = false
var _player3d: AudioStreamPlayer3D = null
var _event_map: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_player3d = AudioStreamPlayer3D.new()
	_player3d.name = "EnemySfx3D"
	_player3d.bus = &"SFX"
	_player3d.max_distance = 28.0
	_player3d.unit_size = 8.0
	_player3d.finished.connect(_on_finished)
	add_child(_player3d)
	_apply_map()


func configure(arch: StringName, boss_flag: bool = false) -> void:
	archetype = arch
	is_boss = boss_flag
	_apply_map()


func _apply_map() -> void:
	var raw: Variant = ARCHETYPE_EVENTS.get(archetype, ARCHETYPE_EVENTS[&"smuggler"])
	_event_map = (raw as Dictionary).duplicate() if typeof(raw) == TYPE_DICTIONARY else {}
	# Pre-resolve streams cleanly so zero runtime stutter and deterministic test inspection.
	for ev: Variant in _event_map.keys():
		var sfx_id: StringName = _event_map[ev] as StringName
		_get_or_load_stream(sfx_id)


func _get_or_load_stream(sfx_id: StringName) -> AudioStream:
	if _stream_cache.has(sfx_id):
		return _stream_cache[sfx_id] as AudioStream
	var path: String = str(AudioManager.SFX_PATHS.get(sfx_id, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var st: AudioStream = load(path) as AudioStream
	if st != null:
		_stream_cache[sfx_id] = st
	return st


func get_stream_for_event(event_name: StringName) -> AudioStream:
	if not _event_map.has(event_name):
		return null
	return _get_or_load_stream(_event_map[event_name] as StringName)


func play_event(event_name: StringName, volume_db: float = 0.0) -> bool:
	if _player3d == null or not _event_map.has(event_name):
		return false
	var sfx_id: StringName = _event_map[event_name] as StringName
	var stream: AudioStream = _get_or_load_stream(sfx_id)
	if stream == null:
		return false
	var now_ms: int = Time.get_ticks_msec()
	var prev_ms: int = int(_last_played_ms.get(sfx_id, -9999))
	if not is_boss and (now_ms - prev_ms) < MIN_COOLDOWN_MS:
		return false
	if (not is_boss) and _active_non_boss >= MAX_NON_BOSS_VOICES:
		return false
	_last_played_ms[sfx_id] = now_ms
	_player3d.stream = stream
	_player3d.volume_db = volume_db
	_player3d.pitch_scale = _rng.randf_range(0.95, 1.05)
	if AudioServer.get_driver_name() != "Dummy":
		if not is_boss and not _player3d.playing:
			_active_non_boss += 1
		_player3d.play()
	return true


func _on_finished() -> void:
	if not is_boss and _active_non_boss > 0:
		_active_non_boss -= 1
