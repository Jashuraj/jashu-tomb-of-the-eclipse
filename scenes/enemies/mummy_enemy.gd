class_name MummyEnemy
extends CharacterBody3D
## Reusable Season 1 horror Mummy archetype (L17-L20).
## Supports Linen Husk, Tomb Crawler, and armored Khopesh Guardian variants.
## Uses clean packed menu_mummy.png (ALPHA_CUT_DISCARD) with seamless drop-in strip upgrade hook.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: MummyEnemy)
signal posture_broken(enemy: MummyEnemy)

const MUMMY_TEX_PATH: String = "res://assets/textures/title_menu/menu_mummy.png"
const GRAVITY: float = 24.0

@export var variant: StringName = &"linen_husk"
@export var max_hp: int = 58
@export var max_posture: int = 45
@export var move_speed: float = 3.4
@export var attack_damage: int = 16
@export var aggro_range: float = 13.0
@export var attack_range: float = 2.15
@export var gold_drop: int = 45
@export var ammo_drop: int = 4
@export var force_red_first: bool = false

var hp: int = 58
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.75
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _current_attack_is_red: bool = false
var _has_dealt_hit: bool = false
var _attack_count: int = 0
var _glint_phase: float = 0.0
var _steel_cue_played: bool = false
var _bars: EnemyBars = null
var _amber_glint: Node3D = null
var _crimson_glint: Node3D = null
var _execute_label: Label3D = null
var _base_tint: Color = Color.WHITE
var _home_z: float = 0.0

@onready var sprite: Sprite3D = $Sprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	_home_z = global_position.z
	collision_layer = 8 if absf(_home_z) > 1.5 else 4
	collision_mask = 1
	_apply_variant_stats()
	hp = max_hp
	_configure_sprite()
	_setup_bars()
	_setup_telegraph_fx()
	CombatDirector.register_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _apply_variant_stats() -> void:
	match variant:
		&"tomb_crawler":
			max_hp = 70
			max_posture = 45
			move_speed = 4.9
			attack_damage = 14
			_base_tint = Color(0.84, 0.94, 0.80, 1.0)
		&"khopesh_guardian":
			max_hp = 145
			max_posture = 90
			move_speed = 3.1
			attack_damage = 22
			gold_drop = 85
			_base_tint = Color(1.0, 0.86, 0.62, 1.0)
		_:
			max_hp = 100
			max_posture = 65
			move_speed = 3.4
			attack_damage = 16
			_base_tint = Color(0.96, 0.92, 0.86, 1.0)


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(MUMMY_TEX_PATH):
		sprite.texture = load(MUMMY_TEX_PATH) as Texture2D
		# Scale 1024 px tall cutout cleanly to ~2.05 m (Crawler lower, Khopesh taller).
		var sc: float = 0.255
		if variant == &"tomb_crawler":
			sc = 0.205
			sprite.position.y = 0.78
		elif variant == &"khopesh_guardian":
			sc = 0.295
			sprite.position.y = 1.18
		else:
			sprite.position.y = 1.02
		sprite.scale = Vector3(sc, sc, 1.0)
	sprite.modulate = _base_tint


func _setup_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.55 if variant == &"khopesh_guardian" else 2.25, 0.15)
	add_child(_bars)
	_sync_bars()


func _setup_telegraph_fx() -> void:
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 0.96, 0.09)
	_amber_glint.position = Vector3(float(_facing) * 0.72, 1.55, 0.18)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.22, 0.11)
	_crimson_glint.position = Vector3(float(_facing) * 0.74, 1.62, 0.18)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.75)
	add_child(_execute_label)


func _sync_bars() -> void:
	if _bars == null:
		return
	if is_dead:
		_bars.fade_out_death()
		return
	var in_aggro: bool = (_player != null and is_instance_valid(_player) and absf(global_position.x - _player.global_position.x) <= aggro_range)
	var damaged: bool = (hp < max_hp) or (posture > 0) or (_state == &"stagger")
	_bars.visible = in_aggro or damaged
	_bars.update_bars(
		float(hp) / float(maxi(1, max_hp)),
		float(posture) / float(maxi(1, max_posture)),
		posture >= max_posture or _state == &"stagger"
	)


func _hide_all_glints() -> void:
	if _amber_glint != null:
		_amber_glint.visible = false
	if _crimson_glint != null:
		_crimson_glint.visible = false


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _red_window_open


func is_staggered_executable() -> bool:
	return (not is_dead) and _state == &"stagger" and posture >= max_posture


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	CombatDirector.release_attack_token(self)
	if hp <= int(round(float(max_hp) * 0.40)):
		_die()
		return true
	var chunk: int = maxi(1, int(round(float(max_hp) * 0.38)))
	hp = maxi(1, hp - chunk)
	posture = 0
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 0.90
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 3.8
	_hide_all_glints()
	_sync_bars()
	return true


func force_start_attack(is_red: bool) -> void:
	if is_dead:
		return
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = 0.58 if is_red else 0.44
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_glint_phase = 0.0
	_steel_cue_played = false
	CombatDirector.request_attack_token(self)
	if is_red:
		if _crimson_glint != null:
			_crimson_glint.visible = true
			_crimson_glint.position.x = float(_facing) * 0.74
		if _amber_glint != null:
			_amber_glint.visible = false
		AudioManager.play_sfx(&"menu_mummy_rise", 0.08, -7.0)
	attack_telegraphed.emit(is_red, self)


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open:
		return false
	_deflect_window_open = false
	_hide_all_glints()
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = 2.4
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 3.8
	_sync_bars()
	posture_broken.emit(self)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_deflect_window_open = false
	_hide_all_glints()
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = maxf(stun_duration, 2.4)
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 5.0
	_sync_bars()
	posture_broken.emit(self)


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var mult: int = 2 if posture >= max_posture else 1
	hp = maxi(0, hp - dmg * mult)
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.4
	if hp <= 0:
		_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 2.4
		_red_window_open = false
		_deflect_window_open = false
		_hide_all_glints()
		CombatDirector.release_attack_token(self)
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 10)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.5
	if hp <= 0:
		_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 2.4
		_red_window_open = false
		_deflect_window_open = false
		_hide_all_glints()
		CombatDirector.release_attack_token(self)
		posture_broken.emit(self)
	_sync_bars()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	_red_window_open = false
	_deflect_window_open = false
	_hide_all_glints()
	if _execute_label != null:
		_execute_label.visible = false
	CombatDirector.unregister_enemy(self)
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position, Color(0.62, 0.56, 0.44, 0.72))
	AudioManager.play_sfx(&"hit_thud", 0.14, -2.0)
	collision_layer = 0
	collision_mask = 0
	sprite.rotation_degrees = Vector3(0.0, 0.0, -82.0 if _facing > 0 else 82.0)
	sprite.position.y = 0.34
	sprite.modulate = Color(0.45, 0.42, 0.38, 0.85)
	_sync_bars()
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 16.0)
	_glint_phase += delta

	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _red_window_open:
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.28, 0.54, rp), lerpf(0.24, 0.36, rp), 1.0)
		CombatTelegraphFX.pulse_glint(_crimson_glint, Color(1.0, 0.24, 0.14, 1.0), _glint_phase, 22.0)
	elif _deflect_window_open:
		sprite.modulate = Color(1.0, 0.90, 0.58, 1.0)
		CombatTelegraphFX.pulse_glint(_amber_glint, Color(1.0, 0.82, 0.24, 1.0), _glint_phase, 24.0)
	else:
		sprite.modulate = _base_tint

	if _execute_label != null:
		_execute_label.visible = is_staggered_executable()

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if _state == &"stagger":
		velocity.x = _knockback_vx
		sprite.rotation_degrees.z = sin(_glint_phase * 14.0) * 6.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			sprite.rotation_degrees.z = 0.0
			_state = &"idle"
			posture = maxi(0, posture - 40)
			_sync_bars()
	elif _state == &"windup":
		if _player != null and is_instance_valid(_player):
			var dx_w: float = _player.global_position.x - global_position.x
			if absf(dx_w) > 0.15:
				_facing = 1 if dx_w > 0.0 else -1
		if _amber_glint != null:
			_amber_glint.position.x = float(_facing) * 0.72
		if _crimson_glint != null:
			_crimson_glint.position.x = float(_facing) * 0.74
		velocity.x = _knockback_vx
		_state_timer -= delta
		if not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			if _amber_glint != null:
				_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.22, -10.0)
		if _state_timer <= 0.0:
			_hide_all_glints()
			_state = &"lunge"
			_state_timer = 0.20
			velocity.x = float(_facing) * 6.5
			if _player != null and is_instance_valid(_player):
				var dx_h: float = _player.global_position.x - global_position.x
				if absf(dx_h) <= attack_range + 0.8 and dx_h * float(_facing) >= -0.45 and absf(_player.global_position.z - global_position.z) < 1.2:
					_has_dealt_hit = true
					_player.apply_damage(attack_damage, "Tip: Parry [Right Click] the amber lunge or Gun-Parry [F] the crimson grab!")
	elif _state == &"lunge":
		_state_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, delta * 20.0)
		if _state_timer <= 0.0:
			_red_window_open = false
			_deflect_window_open = false
			_hide_all_glints()
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = 1.0
	else:
		# Shambling pursuit sway locked smoothly to boots.
		var sep_vx: float = CombatDirector.get_separation_push(self)
		var pursued: bool = false
		if _player != null and is_instance_valid(_player) and absf(_player.global_position.z - global_position.z) < 1.2:
			var dx: float = _player.global_position.x - global_position.x
			var dist: float = absf(dx)
			if dist <= attack_range + 0.2 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 13.5) and CombatDirector.request_attack_token(self):
				_facing = 1 if dx >= 0.0 else -1
				var is_red: bool = (force_red_first and _attack_count == 0) or (_attack_count % 2 == 1)
				_attack_count += 1
				force_start_attack(is_red)
				pursued = true
			elif dist <= aggro_range:
				_facing = 1 if dx >= 0.0 else -1
				var slot_x: float = CombatDirector.get_assigned_slot_x(self, _player.global_position.x)
				var sdx: float = slot_x - global_position.x
				velocity.x = (signf(sdx) * move_speed if absf(sdx) > 0.25 else 0.0) + sep_vx + _knockback_vx
				sprite.rotation_degrees.z = sin(_glint_phase * 7.5) * 4.5
				pursued = true
		if not pursued:
			velocity.x = sep_vx + _knockback_vx
			sprite.rotation_degrees.z = sin(_glint_phase * 2.2) * 1.5

	# Packed menu_mummy.png naturally faces LEFT, so flip when facing RIGHT.
	sprite.flip_h = (_facing > 0)
	_sync_bars()
	move_and_slide()
	global_position.z = _home_z
