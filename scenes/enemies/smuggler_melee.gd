class_name SmugglerMelee
extends CharacterBody3D
## Layer 1 dock smuggler (45 HP / 40 Posture / 4.2 m/s / 12 dmg) with deflect and Red Unblockable swings.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: SmugglerMelee)
signal posture_broken(enemy: SmugglerMelee)

const SHEET_PATH: String = "res://assets/sprites/enemies/smuggler_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/smuggler_sheet_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0

@export var max_hp: int = 90
@export var max_posture: int = 50
@export var move_speed: float = 4.2
@export var attack_damage: int = 12
@export var aggro_range: float = 11.0
@export var attack_range: float = 2.0
@export var gold_drop: int = 35
@export var ammo_drop: int = 4
@export var patrol_half_width: float = 3.0
@export var force_red_first: bool = false

var hp: int = 90
var posture: int = 0
var is_dead: bool = false
var _spawn_x: float = 0.0
var _facing: int = -1
var _player: JashuPlayer = null

var _attack_count: int = 0
var _state: StringName = &"patrol"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.8
var _hit_flash_timer: float = 0.0
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _current_attack_is_red: bool = false
var _has_dealt_hit: bool = false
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
	_spawn_x = global_position.x
	_configure_sprite()
	_setup_overhead_bars()
	_setup_telegraph_fx()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"smuggler", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_telegraph_fx() -> void:
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 0.92, 0.09)
	_amber_glint.position = Vector3(float(_facing) * 0.72, 1.55, 0.16)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.20, 0.11)
	_crimson_glint.position = Vector3(float(_facing) * 0.75, 1.65, 0.16)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.58)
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
	var chunk: int = maxi(1, int(round(float(max_hp) * 0.55)))
	hp = maxi(1, hp - chunk)
	posture = 0
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 0.85
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.5
	_hide_all_glints()
	_sync_bars()
	return true


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.25, 0.15)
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
	elif ResourceLoader.exists(SHEET_PATH):
		push_warning("SmugglerMelee: missing metadata at '%s'" % [META_PATH])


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
			var col_i: int = int(pair[0])
			var row_i: int = int(pair[1])
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(col_i * FRAME_SIZE, row_i * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(anim_name, atlas)

	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 6.0, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 10.0, true)
	if anims.has("attack"):
		var a_frames: Array = anims["attack"]["frames"]
		add_cells.call(&"attack", a_frames, 12.0, false)
		if a_frames.size() >= 5:
			add_cells.call(&"windup", [a_frames[0], a_frames[1]], 8.0, false)
			add_cells.call(&"hit", [a_frames[2], a_frames[3], a_frames[4]], 14.0, false)
	if anims.has("red_attack"):
		add_cells.call(&"red", anims["red_attack"]["frames"], 8.0, false)
		add_cells.call(&"red_attack", anims["red_attack"]["frames"], 8.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return not is_dead and _red_window_open


func force_start_attack(is_red: bool) -> void:
	if is_dead:
		return
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = 0.56 if is_red else 0.44
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_glint_phase = 0.0
	_steel_cue_played = false
	CombatDirector.request_attack_token(self)
	if is_red:
		if _crimson_glint != null:
			_crimson_glint.visible = true
			_crimson_glint.position.x = float(_facing) * 0.75
		if _amber_glint != null:
			_amber_glint.visible = false
		AudioManager.play_sfx(&"gun_parry_boom", 0.05, -6.5)
		if _audio != null:
			_audio.play_event(&"windup")
	else:
		if _crimson_glint != null:
			_crimson_glint.visible = false
	sprite.play(&"red" if is_red else &"windup")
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
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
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
	_knockback_vx = -float(_facing) * 5.2
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_sync_bars()
	posture_broken.emit(self)


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var final_dmg: int = dmg * 2 if posture >= max_posture else dmg
	hp = maxi(0, hp - final_dmg)
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.6
		if absf(_knockback_vx) < 0.1:
			_knockback_vx = -float(_facing) * 3.2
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
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 8)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.6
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
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 18.0)
	_glint_phase += delta
	if _hit_flash_timer > 0.0:
		# Crisp 0.08 s pure white hit-flash.
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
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
			_state = &"patrol"
			posture = maxi(0, posture - 40)
			_sync_bars()
			sprite.play(&"idle")
	elif _state == &"windup":
		if _player != null and is_instance_valid(_player):
			var dx_w: float = _player.global_position.x - global_position.x
			if absf(dx_w) > 0.15:
				_facing = 1 if dx_w > 0.0 else -1
		if _amber_glint != null:
			_amber_glint.position.x = float(_facing) * 0.72
		if _crimson_glint != null:
			_crimson_glint.position.x = float(_facing) * 0.75
		velocity.x = _knockback_vx
		_state_timer -= delta
		# Crisp amber-gold glint star + metallic steel-draw cue 0.28 s before parryable strike.
		if not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			if _amber_glint != null:
				_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.22, -10.0)
		if _state_timer <= 0.0:
			_hide_all_glints()
			_state = &"hit"
			_state_timer = 0.20
			sprite.play(&"hit")
			AudioManager.play_sfx(&"crowbar_swing", 0.08, -2.0)
			if _audio != null:
				_audio.play_event(&"attack")
			_try_hit_player()
	elif _state == &"hit":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_red_window_open = false
			_deflect_window_open = false
			_hide_all_glints()
			CombatDirector.release_attack_token(self)
			_state = &"patrol"
			_attack_cooldown = DifficultyConfig.scale_recovery(self, 1.05)
			sprite.play(&"idle")
	else:
		_process_patrol_or_chase()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.85)
	move_and_slide()
	global_position.z = 0.0


func _process_patrol_or_chase() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
		if dist <= attack_range + 0.25 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
			_facing = 1 if dx >= 0.0 else -1
			var is_red: bool = (force_red_first and _attack_count == 0) or (_attack_count % 3 == 2)
			_attack_count += 1
			force_start_attack(is_red)
			return
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			_facing = 1 if dx >= 0.0 else -1
			var slot_x: float = CombatDirector.get_assigned_slot_x(self, _player.global_position.x)
			var slot_dx: float = slot_x - global_position.x
			var desired_vx: float = 0.0
			if absf(slot_dx) > 0.22:
				desired_vx = signf(slot_dx) * move_speed
			var safe_move_vx: float = CombatDirector.clamp_vx_to_edges(self, desired_vx + sep_vx, 0.85)
			velocity.x = safe_move_vx + _knockback_vx
			if absf(velocity.x) > 0.35:
				sprite.play(&"walk")
			else:
				sprite.play(&"idle")
			return
	# Simple patrol around spawn with platform-edge reversal so guards never step off ledges.
	if global_position.x > _spawn_x + patrol_half_width or (is_on_floor() and not CombatDirector.has_floor_ahead(self, 1.0, 0.85)):
		_facing = -1
	elif global_position.x < _spawn_x - patrol_half_width or (is_on_floor() and not CombatDirector.has_floor_ahead(self, -1.0, 0.85)):
		_facing = 1
	var patrol_vx: float = CombatDirector.clamp_vx_to_edges(self, float(_facing) * (move_speed * 0.45) + sep_vx, 0.85)
	velocity.x = patrol_vx + _knockback_vx
	sprite.play(&"walk" if absf(patrol_vx) > 0.1 else &"idle")


func _try_hit_player() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player):
		return
	if _player.active_lane != 0:
		return
	var dx: float = _player.global_position.x - global_position.x
	var in_front: bool = (dx * float(_facing) >= -0.45) and absf(dx) <= (attack_range + 0.75)
	if in_front and absf(_player.global_position.y - global_position.y) <= 1.8:
		_has_dealt_hit = true
		var tip: String = (
			"Tip: Fire your pistol when a foe flashes red."
			if _current_attack_is_red
			else "Tip: Tap Right-Click or Parry right before impact to deflect."
		)
		_player.apply_damage(attack_damage, tip)
