class_name ScarabSwarm
extends CharacterBody3D
## Low skittering tomb hazard (45 HP, no posture bar — direct HP clear, 5.0 m/s, 9 dmg).
## Ignores blocks; clear with wide slashes, pistol shots, or jump/wall-run over it.

signal defeated(gold_drop: int, ammo_drop: int)

const SHEET_PATH: String = "res://assets/sprites/enemies/scarab_swarm_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/scarab_swarm_sheet_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0

@export var max_hp: int = 45
@export var max_posture: int = 0
@export var move_speed: float = 5.0
@export var attack_damage: int = 9
@export var aggro_range: float = 12.5
@export var gold_drop: int = 25
@export var ammo_drop: int = 2

var hp: int = 45
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null

var _state: StringName = &"scurry"
var _attack_cooldown: float = 0.0
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _bars: EnemyBars = null
var _audio: EnemyAudioComponent = null
var _aggro_audio_played: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_configure_sprite()
	_setup_overhead_bars()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"scarab_swarm", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 1.05, 0.15)
	add_child(_bars)
	_bars.set_posture_visible(false)
	_sync_bars()


func _sync_bars() -> void:
	if _bars == null:
		return
	if is_dead:
		_bars.fade_out_death()
		return
	var in_aggro: bool = (_player != null and is_instance_valid(_player) and absf(global_position.x - _player.global_position.x) <= aggro_range)
	_bars.visible = in_aggro or hp < max_hp
	_bars.update_bars(float(hp) / float(maxi(1, max_hp)), 0.0, false)


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(SHEET_PATH) and FileAccess.file_exists(META_PATH):
		sprite.sprite_frames = _build_frames(load(SHEET_PATH))
		sprite.play(&"scurry")


func _build_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var meta: Dictionary = {}
	var mf: FileAccess = FileAccess.open(META_PATH, FileAccess.READ)
	if mf != null:
		var parsed: Variant = JSON.parse_string(mf.get_as_text())
		mf.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			meta = parsed
	var anims: Dictionary = meta.get("animations", {})
	var add_cells := func(anim_name: StringName, cells: Array, fps: float, loop_flag: bool) -> void:
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop_flag)
		for pair: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(pair[0]) * FRAME_SIZE, int(pair[1]) * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(anim_name, atlas)
	if anims.has("scurry"):
		add_cells.call(&"scurry", anims["scurry"]["frames"], 12.0, true)
	if anims.has("surge"):
		add_cells.call(&"surge", anims["surge"]["frames"], 14.0, true)
	if anims.has("scatter_death"):
		add_cells.call(&"scatter_death", anims["scatter_death"]["frames"], 10.0, false)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return false


func is_staggered_executable() -> bool:
	return false


func execute_finisher() -> bool:
	return false


func try_sword_deflect() -> bool:
	return false


func apply_gun_parry(_stun_duration: float) -> void:
	take_bullet_hit(20, false)


func take_melee_hit(dmg: int, _posture_dmg: int) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 4.5
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	_hit_flash_timer = 0.08
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	_sync_bars()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	CombatDirector.unregister_enemy(self)
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position, Color(0.58, 0.50, 0.34, 0.58))
	AudioManager.play_sfx(&"sfx_crawler_hiss", 0.35, -6.0)
	collision_layer = 0
	collision_mask = 0
	_sync_bars()
	sprite.play(&"scatter_death")
	if _audio != null:
		_audio.play_event(&"death")
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 22.0)
	sprite.modulate = Color(2.4, 2.4, 2.4, 1.0) if _hit_flash_timer > 0.0 else Color.WHITE

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		if absf(dx) > 0.08:
			_facing = 1 if dx > 0.0 else -1
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			if not _aggro_audio_played and CombatDirector.is_visible_in_camera(self, 13.5) and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			var surging: bool = dist <= 3.4
			var spd: float = move_speed * (1.25 if surging else 1.0)
			var desired_vx: float = signf(dx) * spd + sep_vx
			velocity.x = CombatDirector.clamp_vx_to_edges(self, desired_vx, 0.85) + _knockback_vx
			sprite.play(&"surge" if surging else &"scurry")
			if dist <= 1.05 and absf(_player.global_position.y - global_position.y) <= 0.85 and _attack_cooldown <= 0.0:
				if CombatDirector.is_visible_in_camera(self, 13.5):
					_attack_cooldown = DifficultyConfig.scale_recovery(self, 0.90)
					if _audio != null:
						_audio.play_event(&"attack")
					_player.apply_damage(attack_damage, "Tip: Jump over or slash wide to scatter Scarab Swarms.")
		else:
			velocity.x = sep_vx + _knockback_vx
			sprite.play(&"scurry")
	else:
		velocity.x = sep_vx + _knockback_vx
		sprite.play(&"scurry")

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.85)
	move_and_slide()
	global_position.z = 0.0
