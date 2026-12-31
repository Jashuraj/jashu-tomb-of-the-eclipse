class_name IronWingShield
extends CharacterBody3D
## Armored Iron Wing Shield Enforcer (Layer 1, 70 HP / 50 Posture / 16 dmg).
## Blocks frontal pistol shots & slashes; counter by flanking behind, parrying baton, or Gun-Parrying Red bash.

signal defeated(gold_drop: int, ammo_drop: int)
signal shield_blocked(is_bullet: bool)
signal attack_telegraphed(is_red_unblockable: bool, enemy: IronWingShield)
signal posture_broken(enemy: IronWingShield)

const SHEET_PATH: String = "res://assets/sprites/enemies/ironwing_shield_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/ironwing_shield_sheet_meta.json"
const BARK_VO_PATH: String = "res://assets/audio/vo/l3_shield_bark.wav"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0

@export var max_hp: int = 115
@export var max_posture: int = 80
@export var move_speed: float = 3.2
@export var attack_damage: int = 16
@export var aggro_range: float = 12.0
@export var attack_range: float = 2.2
@export var gold_drop: int = 60
@export var ammo_drop: int = 6
@export var force_red_first: bool = false

var hp: int = 115
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.8
var _hit_flash_timer: float = 0.0
var _shield_flash_timer: float = 0.0
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _current_attack_is_red: bool = false
var _has_dealt_hit: bool = false
var _attack_count: int = 0
var _bark_played: bool = false
var _bars: EnemyBars = null
var _amber_glint: Node3D = null
var _crimson_glint: Node3D = null
var _execute_label: Label3D = null
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _steel_cue_played: bool = false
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
	_setup_telegraph_fx()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"ironwing_shield", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_telegraph_fx() -> void:
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 0.96, 0.09)
	_amber_glint.position = Vector3(float(_facing) * 0.76, 1.62, 0.16)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.25, 0.11)
	_crimson_glint.position = Vector3(float(_facing) * 0.78, 1.48, 0.18)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.70)
	add_child(_execute_label)


func _hide_all_glints() -> void:
	if _amber_glint != null:
		_amber_glint.visible = false
	if _crimson_glint != null:
		_crimson_glint.visible = false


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


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.38, 0.15)
	add_child(_bars)
	_sync_bars()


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


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(SHEET_PATH) and FileAccess.file_exists(META_PATH):
		var sheet: Texture2D = load(SHEET_PATH)
		sprite.sprite_frames = _build_packed_frames(sheet)
		sprite.play(&"idle")
	else:
		push_warning("IronWingShield: missing sheet/meta at '%s'" % SHEET_PATH)


func _build_packed_frames(sheet: Texture2D) -> SpriteFrames:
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
		if sf.has_animation(anim_name):
			sf.remove_animation(anim_name)
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop_flag)
		for pair: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(pair[0]) * FRAME_SIZE, int(pair[1]) * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(anim_name, atlas)

	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 5.0, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 8.0, true)
	if anims.has("baton_attack"):
		var b_frames: Array = anims["baton_attack"]["frames"]
		add_cells.call(&"baton_attack", b_frames, 10.0, false)
		if b_frames.size() >= 5:
			add_cells.call(&"windup", [b_frames[0], b_frames[1]], 7.0, false)
			add_cells.call(&"hit", [b_frames[2], b_frames[3], b_frames[4]], 12.0, false)
	if anims.has("shield_bash_red"):
		add_cells.call(&"shield_bash_red", anims["shield_bash_red"]["frames"], 7.5, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return not is_dead and _red_window_open


func is_attack_from_front() -> bool:
	if _state == &"stagger" or _red_window_open:
		return false
	if _player == null or not is_instance_valid(_player):
		return true
	var dx: float = _player.global_position.x - global_position.x
	if absf(dx) < 0.05:
		return true
	return (1 if dx > 0.0 else -1) == _facing


func force_start_attack(is_red: bool) -> void:
	if is_dead:
		return
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = 0.65 if is_red else 0.50
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_glint_phase = 0.0
	_steel_cue_played = false
	CombatDirector.request_attack_token(self)
	if is_red:
		if _crimson_glint != null:
			_crimson_glint.visible = true
			_crimson_glint.position.x = float(_facing) * 0.78
		if _amber_glint != null:
			_amber_glint.visible = false
		AudioManager.play_sfx(&"gun_parry_boom", 0.05, -6.0)
		if _audio != null:
			_audio.play_event(&"windup")
	elif _crimson_glint != null:
		_crimson_glint.visible = false
	sprite.play(&"shield_bash_red" if is_red else &"windup")
	attack_telegraphed.emit(is_red, self)


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open:
		return false
	_deflect_window_open = false
	_hide_all_glints()
	CombatDirector.release_attack_token(self)
	# Require 2 parries (or follow-up hits) to break full Shield Enforcer posture!
	posture = mini(max_posture, posture + 40)
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 3.2
	if posture >= max_posture:
		_state = &"stagger"
		_state_timer = 2.4
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	else:
		_state = &"idle"
		_attack_cooldown = 0.65
		if _audio != null:
			_audio.play_event(&"armor")
	_sync_bars()
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_deflect_window_open = false
	_hide_all_glints()
	CombatDirector.release_attack_token(self)
	posture = mini(max_posture, posture + 60)
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.5
	if posture >= max_posture:
		_state = &"stagger"
		_state_timer = maxf(stun_duration, 2.4)
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	else:
		_state = &"stagger"
		_state_timer = maxf(stun_duration * 0.65, 1.3)
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
	_sync_bars()


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	if is_attack_from_front():
		# Shield blocks basic frontal slashes with light posture chip & clang.
		_shield_flash_timer = 0.12
		hp = maxi(0, hp - 2)
		posture = mini(max_posture, posture + 6)
		_knockback_vx = -float(_facing) * 1.4
		AudioManager.play_sfx(&"sword_parry_clang", 0.08, -4.0)
		if _audio != null:
			_audio.play_event(&"armor")
		shield_blocked.emit(false)
		if _player != null and is_instance_valid(_player) and _player.has_method(&"set_external_prompt"):
			_player.set_external_prompt("SHIELD BLOCKED — DODGE BEHIND OR PARRY RED FLASH")
		if hp <= 0:
			_die()
			return
		_sync_bars()
		return

	var mult: int = 2 if (_state == &"stagger" or posture >= max_posture) else 1
	hp = maxi(0, hp - dmg * mult)
	posture = mini(max_posture, posture + maxi(posture_dmg, 20))
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.4
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 2.4
		_red_window_open = false
		_deflect_window_open = false
		_hide_all_glints()
		CombatDirector.release_attack_token(self)
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	if is_attack_from_front():
		# Ballistic shield absorbs frontal rounds completely with spark clang.
		_shield_flash_timer = 0.12
		posture = mini(max_posture, posture + 5)
		AudioManager.play_sfx(&"sword_parry_clang", 0.10, -2.0)
		if _audio != null:
			_audio.play_event(&"armor")
		shield_blocked.emit(true)
		if _player != null and is_instance_valid(_player) and _player.has_method(&"set_external_prompt"):
			_player.set_external_prompt("SHIELD BLOCKED — DODGE BEHIND OR PARRY RED FLASH")
		_sync_bars()
		return

	var mult: int = 2 if (_state == &"stagger" or posture >= max_posture) else 1
	hp = maxi(0, hp - dmg * mult)
	posture = mini(max_posture, posture + 15)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.4
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 2.4
		_red_window_open = false
		_deflect_window_open = false
		_hide_all_glints()
		CombatDirector.release_attack_token(self)
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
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
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	collision_layer = 0
	collision_mask = 0
	_sync_bars()
	sprite.play(&"death")
	if _audio != null:
		_audio.play_event(&"death")
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	_shield_flash_timer = maxf(0.0, _shield_flash_timer - delta)
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 16.0)
	_glint_phase += delta
	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _shield_flash_timer > 0.0:
		sprite.modulate = Color(0.68, 0.92, 1.0, 1.0)
	elif _red_window_open:
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.28, 0.54, rp), lerpf(0.24, 0.36, rp), 1.0)
		CombatTelegraphFX.pulse_glint(_crimson_glint, Color(1.0, 0.24, 0.14, 1.0), _glint_phase, 22.0)
	elif _deflect_window_open:
		sprite.modulate = Color(1.0, 0.90, 0.58, 1.0)
		CombatTelegraphFX.pulse_glint(_amber_glint, Color(1.0, 0.82, 0.24, 1.0), _glint_phase, 24.0)
	else:
		sprite.modulate = Color.WHITE

	if _execute_label != null:
		var show_exec: bool = is_staggered_executable()
		_execute_label.visible = show_exec
		if show_exec:
			var ep: float = 0.5 + 0.5 * sin(_glint_phase * 14.0)
			_execute_label.modulate = Color(1.0, lerpf(0.76, 0.96, ep), lerpf(0.20, 0.48, ep), 1.0)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if _state == &"stagger":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"idle"
			posture = maxi(0, posture - 45)
			_sync_bars()
			sprite.play(&"idle")
	elif _state == &"windup":
		if _player != null and is_instance_valid(_player):
			var dx_w: float = _player.global_position.x - global_position.x
			if _state_timer > 0.30 and absf(dx_w) > 0.45:
				_facing = 1 if dx_w > 0.0 else -1
		if _amber_glint != null:
			_amber_glint.position.x = float(_facing) * 0.76
		if _crimson_glint != null:
			_crimson_glint.position.x = float(_facing) * 0.78
		velocity.x = _knockback_vx
		_state_timer -= delta
		if not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			if _amber_glint != null:
				_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.22, -10.0)
		if _state_timer <= 0.0:
			_hide_all_glints()
			_state = &"hit"
			_state_timer = 0.22
			AudioManager.play_sfx(&"crowbar_swing", 0.06, -1.0)
			if _audio != null:
				_audio.play_event(&"attack")
			if not _current_attack_is_red:
				sprite.play(&"hit")
			_try_hit_player()
	elif _state == &"hit":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_red_window_open = false
			_deflect_window_open = false
			_hide_all_glints()
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = DifficultyConfig.scale_recovery(self, 1.2)
			sprite.play(&"idle")
	else:
		_process_guard_or_advance()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.88)
	move_and_slide()
	global_position.z = 0.0


func _process_guard_or_advance() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
		if dist <= attack_range + 0.25 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
			_facing = 1 if dx >= 0.0 else -1
			var is_red: bool = (force_red_first and _attack_count == 0) or (_attack_count % 2 == 1)
			_attack_count += 1
			force_start_attack(is_red)
			return
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			if not _bark_played and ResourceLoader.exists(BARK_VO_PATH):
				_bark_played = true
				AudioManager.play_vo(BARK_VO_PATH)
			# Slow deliberate turn rate gives players time to dodge-roll behind for a flank!
			if dist > 1.2:
				_facing = 1 if dx >= 0.0 else -1
			var slot_x: float = CombatDirector.get_assigned_slot_x(self, _player.global_position.x)
			var slot_dx: float = slot_x - global_position.x
			var desired_vx: float = signf(slot_dx) * move_speed if absf(slot_dx) > 0.22 else 0.0
			var safe_vx: float = CombatDirector.clamp_vx_to_edges(self, desired_vx + sep_vx, 0.88)
			velocity.x = safe_vx + _knockback_vx
			sprite.play(&"walk" if absf(velocity.x) > 0.3 else &"idle")
			return
	velocity.x = CombatDirector.clamp_vx_to_edges(self, sep_vx, 0.88) + _knockback_vx
	sprite.play(&"idle")


func _try_hit_player() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player) or _player.active_lane != 0:
		return
	var dx: float = _player.global_position.x - global_position.x
	var in_front: bool = (dx * float(_facing) >= -0.45) and absf(dx) <= (attack_range + 0.75)
	if in_front and absf(_player.global_position.y - global_position.y) <= 1.8:
		_has_dealt_hit = true
		var tip: String = (
			"Tip: Fire [F] during the red shield bash to break his guard!"
			if _current_attack_is_red
			else "Tip: Dodge-roll [Shift] behind shielded foes to flank!"
		)
		_player.apply_damage(attack_damage, tip)
