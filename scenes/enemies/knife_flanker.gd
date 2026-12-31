class_name KnifeFlanker
extends CharacterBody3D
## Fast dual-blade flanker (75 HP / 55 Posture / 6.2 m/s / 11 dmg x2).
## Actively claims opposite flank slot behind Jashu with quick amber-glint double slash.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: KnifeFlanker)
signal posture_broken(enemy: KnifeFlanker)

const SHEET_PATH: String = "res://assets/sprites/enemies/knife_flanker_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/knife_flanker_sheet_meta.json"
const WINDUP_SHEET_PATH: String = "res://assets/sprites/enemies/knife_flanker_windup_strip.png"
const WINDUP_META_PATH: String = "res://assets/sprites/enemies/knife_flanker_windup_strip_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0

@export var max_hp: int = 75
@export var max_posture: int = 55
@export var move_speed: float = 6.2
@export var attack_damage: int = 11
@export var aggro_range: float = 13.0
@export var attack_range: float = 2.0
@export var gold_drop: int = 45
@export var ammo_drop: int = 4
@export var patrol_half_width: float = 3.2

var hp: int = 75
var posture: int = 0
var is_dead: bool = false
var _spawn_x: float = 0.0
var _facing: int = -1
var _player: JashuPlayer = null

var _state: StringName = &"patrol"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.65
var _hit_flash_timer: float = 0.0
var _deflect_window_open: bool = false
var _second_strike_pending: bool = false
var _has_dealt_hit: bool = false
var _bars: EnemyBars = null
var _amber_glint: Node3D = null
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
	_audio.configure(&"knife_flanker", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_telegraph_fx() -> void:
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.84, 0.26, 0.96), 0.95, 0.085)
	_amber_glint.position = Vector3(float(_facing) * 0.72, 1.48, 0.16)
	add_child(_amber_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.55)
	add_child(_execute_label)


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.22, 0.15)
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
		sprite.sprite_frames = _build_frames(load(SHEET_PATH))
		sprite.play(&"idle")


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
	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 7.0, true)
	if anims.has("run"):
		add_cells.call(&"run", anims["run"]["frames"], 12.0, true)
	if anims.has("slash_combo"):
		var sfs: Array = anims["slash_combo"]["frames"]
		add_cells.call(&"slash_combo", sfs, 14.0, false)
		if sfs.size() >= 5:
			add_cells.call(&"windup", [sfs[0]], 6.0, false)
			add_cells.call(&"hit1", [sfs[1], sfs[2]], 15.0, false)
			add_cells.call(&"hit2", [sfs[3], sfs[4]], 15.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 7.0, false)
	if ResourceLoader.exists(WINDUP_SHEET_PATH) and FileAccess.file_exists(WINDUP_META_PATH):
		var wtex: Texture2D = load(WINDUP_SHEET_PATH) as Texture2D
		var wf: FileAccess = FileAccess.open(WINDUP_META_PATH, FileAccess.READ)
		if wtex != null and wf != null:
			var wp_parsed: Variant = JSON.parse_string(wf.get_as_text())
			wf.close()
			if typeof(wp_parsed) == TYPE_DICTIONARY:
				var wd: Dictionary = wp_parsed as Dictionary
				var wcell: int = int(wd.get("cell_size", FRAME_SIZE))
				var wentry: Dictionary = wd.get("animations", {}).get("windup", {})
				var wframes: Array = wentry.get("frames", [])
				if not wframes.is_empty():
					if sf.has_animation(&"windup"):
						sf.remove_animation(&"windup")
					sf.add_animation(&"windup")
					sf.set_animation_speed(&"windup", float(wentry.get("fps", 9.0)))
					sf.set_animation_loop(&"windup", bool(wentry.get("loop", false)))
					for wpair: Variant in wframes:
						var wat := AtlasTexture.new()
						wat.atlas = wtex
						wat.region = Rect2(int(wpair[0]) * wcell, int(wpair[1]) * wcell, wcell, wcell)
						sf.add_frame(&"windup", wat)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return false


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
	_knockback_vx = -float(_facing) * 4.8
	if _amber_glint != null:
		_amber_glint.visible = false
	_sync_bars()
	return true


func force_start_attack(_is_red: bool = false) -> void:
	if is_dead:
		return
	_state = &"windup"
	_state_timer = 0.38
	_deflect_window_open = true
	_second_strike_pending = true
	_has_dealt_hit = false
	_glint_phase = 0.0
	_steel_cue_played = false
	CombatDirector.request_attack_token(self)
	sprite.play(&"windup" if sprite.sprite_frames.has_animation(&"windup") else &"slash_combo")
	attack_telegraphed.emit(false, self)


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open:
		return false
	_deflect_window_open = false
	_second_strike_pending = false
	if _amber_glint != null:
		_amber_glint.visible = false
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = 2.4
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.4
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_sync_bars()
	posture_broken.emit(self)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_deflect_window_open = false
	_second_strike_pending = false
	if _amber_glint != null:
		_amber_glint.visible = false
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = maxf(stun_duration, 2.2)
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.8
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
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.8
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if _state == &"windup" or _state == &"hit1" or _state == &"hit2":
		# Light interruption opens quick retaliate window if posture breaks.
		if posture >= max_posture:
			_enter_stagger()
	elif posture >= max_posture and _state != &"stagger":
		_enter_stagger()
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 12)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.8
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_enter_stagger()
	_sync_bars()


func _enter_stagger() -> void:
	_state = &"stagger"
	_state_timer = 2.4
	_deflect_window_open = false
	_second_strike_pending = false
	if _amber_glint != null:
		_amber_glint.visible = false
	CombatDirector.release_attack_token(self)
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	posture_broken.emit(self)


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	_deflect_window_open = false
	_second_strike_pending = false
	if _amber_glint != null:
		_amber_glint.visible = false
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
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 20.0)
	_glint_phase += delta

	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _deflect_window_open:
		sprite.modulate = Color(1.0, 0.90, 0.56, 1.0)
		CombatTelegraphFX.pulse_glint(_amber_glint, Color(1.0, 0.84, 0.26, 1.0), _glint_phase, 26.0)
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
			posture = maxi(0, posture - 45)
			sprite.play(&"idle")
	elif _state == &"windup":
		_face_player()
		if _amber_glint != null:
			_amber_glint.position.x = float(_facing) * 0.72
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			if _amber_glint != null:
				_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.35, -10.0)
			if _audio != null:
				_audio.play_event(&"windup")
		if _state_timer <= 0.0:
			if _amber_glint != null:
				_amber_glint.visible = false
			_state = &"hit1"
			_state_timer = 0.17
			_has_dealt_hit = false
			sprite.play(&"hit1" if sprite.sprite_frames.has_animation(&"hit1") else &"slash_combo")
			AudioManager.play_sfx(&"dagger_slash", 0.22, -4.0)
			if _audio != null:
				_audio.play_event(&"attack")
			_try_hit_player()
	elif _state == &"hit1":
		velocity.x = CombatDirector.clamp_vx_to_edges(self, float(_facing) * 2.4, 0.78) + _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			if _second_strike_pending:
				_second_strike_pending = false
				_state = &"hit2"
				_state_timer = 0.20
				_has_dealt_hit = false
				_deflect_window_open = true
				sprite.play(&"hit2" if sprite.sprite_frames.has_animation(&"hit2") else &"slash_combo")
				AudioManager.play_sfx(&"dagger_slash", 0.35, -3.5)
				if _audio != null:
					_audio.play_event(&"attack")
				_try_hit_player()
			else:
				_finish_attack()
	elif _state == &"hit2":
		velocity.x = CombatDirector.clamp_vx_to_edges(self, float(_facing) * 2.0, 0.78) + _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_finish_attack()
	else:
		_process_flank_ai()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.85)
	move_and_slide()
	global_position.z = 0.0


func _finish_attack() -> void:
	_deflect_window_open = false
	if _amber_glint != null:
		_amber_glint.visible = false
	CombatDirector.release_attack_token(self)
	_state = &"patrol"
	_attack_cooldown = DifficultyConfig.scale_recovery(self, 0.85)
	sprite.play(&"idle")


func _face_player() -> void:
	if _player != null and is_instance_valid(_player):
		var dx: float = _player.global_position.x - global_position.x
		if absf(dx) > 0.12:
			_facing = 1 if dx > 0.0 else -1


func _process_flank_ai() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
		if dist <= attack_range + 0.25 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
			_facing = 1 if dx >= 0.0 else -1
			force_start_attack(false)
			return
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			# Actively seek opposite flank behind Jashu's current facing direction.
			var flank_x: float = _player.global_position.x - float(_player.facing) * CombatDirector.SLOT_INNER_DIST
			var slot_dx: float = flank_x - global_position.x
			var desired_vx: float = signf(slot_dx) * move_speed if absf(slot_dx) > 0.28 else 0.0
			var safe_vx: float = CombatDirector.clamp_vx_to_edges(self, desired_vx + sep_vx, 0.85)
			velocity.x = safe_vx + _knockback_vx
			_facing = 1 if dx >= 0.0 else -1
			sprite.play(&"run" if absf(velocity.x) > 0.35 else &"idle")
			return
	if global_position.x > _spawn_x + patrol_half_width or (is_on_floor() and not CombatDirector.has_floor_ahead(self, 1.0, 0.85)):
		_facing = -1
	elif global_position.x < _spawn_x - patrol_half_width or (is_on_floor() and not CombatDirector.has_floor_ahead(self, -1.0, 0.85)):
		_facing = 1
	var patrol_vx: float = CombatDirector.clamp_vx_to_edges(self, float(_facing) * (move_speed * 0.42) + sep_vx, 0.85)
	velocity.x = patrol_vx + _knockback_vx
	sprite.play(&"run" if absf(patrol_vx) > 0.1 else &"idle")


func _try_hit_player() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player):
		return
	if _player.active_lane != 0:
		return
	var dx: float = _player.global_position.x - global_position.x
	var in_front: bool = (dx * float(_facing) >= -0.45) and absf(dx) <= (attack_range + 0.75)
	if in_front and absf(_player.global_position.y - global_position.y) <= 1.8:
		_has_dealt_hit = true
		_player.apply_damage(attack_damage, "Tip: Watch your back! Parry the Knife Flanker's amber glint.")
