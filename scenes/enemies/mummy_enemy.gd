class_name MummyEnemy
extends CharacterBody3D
## Season 1 animated horror Mummy archetype (L17-L20).
## Uses real packed atlases: linen_husk_sheet, tomb_crawler_sheet, khopesh_guardian_sheet.
## ALPHA_CUT_DISCARD, SHADOW_CASTING_SETTING_ON, pixel_size=0.008, chunk finishers, CombatDirector.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: MummyEnemy)
signal posture_broken(enemy: MummyEnemy)

const UNIT_ATLAS: Dictionary = {
	&"linen_husk": {
		"sheet": "res://assets/sprites/enemies/linen_husk_sheet.png",
		"meta": "res://assets/sprites/enemies/linen_husk_sheet_meta.json",
		"cell": 256,
		"pos_y": 0.96,
		"idle": "idle",
		"walk": "walk",
		"attack": "lunge",
		"stagger": "stagger",
		"death": "death",
	},
	&"tomb_crawler": {
		"sheet": "res://assets/sprites/enemies/tomb_crawler_sheet.png",
		"meta": "res://assets/sprites/enemies/tomb_crawler_sheet_meta.json",
		"cell": 256,
		"pos_y": 0.96,
		"idle": "crawl",
		"walk": "crawl",
		"attack": "leap",
		"stagger": "hurt",
		"death": "death",
	},
	&"khopesh_guardian": {
		"sheet": "res://assets/sprites/enemies/khopesh_guardian_sheet.png",
		"meta": "res://assets/sprites/enemies/khopesh_guardian_sheet_meta.json",
		"cell": 320,
		"pos_y": 1.22,
		"idle": "idle",
		"walk": "walk",
		"attack": "swing",
		"stagger": "stagger",
		"death": "death",
	},
}
const GRAVITY: float = 24.0

@export var variant: StringName = &"linen_husk"
@export var max_hp: int = 100
@export var max_posture: int = 65
@export var move_speed: float = 3.4
@export var attack_damage: int = 16
@export var aggro_range: float = 13.0
@export var attack_range: float = 2.15
@export var gold_drop: int = 45
@export var ammo_drop: int = 4
@export var force_red_first: bool = false

var hp: int = 100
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
var _aggro_sfx_played: bool = false
var _emergence_tween: Tween = null
var _bars: EnemyBars = null
var _amber_glint: Node3D = null
var _crimson_glint: Node3D = null
var _execute_label: Label3D = null
var _base_tint: Color = Color.WHITE
var _home_z: float = 0.0
var _audio: EnemyAudioComponent = null

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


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
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(variant, false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	if _emergence_tween != null and _emergence_tween.is_valid():
		_emergence_tween.kill()
		_emergence_tween = null
	CombatDirector.unregister_enemy(self)


func _apply_variant_stats() -> void:
	match variant:
		&"tomb_crawler":
			max_hp = 70
			max_posture = 45
			move_speed = 4.9
			attack_damage = 14
			_base_tint = Color.WHITE
		&"khopesh_guardian":
			max_hp = 145
			max_posture = 90
			move_speed = 3.1
			attack_damage = 22
			gold_drop = 85
			_base_tint = Color.WHITE
		_:
			max_hp = 100
			max_posture = 65
			move_speed = 3.4
			attack_damage = 16
			_base_tint = Color.WHITE


func _attack_windup_duration(is_red: bool) -> float:
	match variant:
		&"tomb_crawler":
			return 0.30
		&"khopesh_guardian":
			return 0.72 if is_red else 0.58
		_:
			return 0.58 if is_red else 0.44


func _attack_lunge_duration() -> float:
	match variant:
		&"tomb_crawler":
			return 0.38
		&"khopesh_guardian":
			return 0.30
		_:
			return 0.22


func _attack_lunge_speed() -> float:
	match variant:
		&"tomb_crawler":
			return 8.6
		&"khopesh_guardian":
			return 5.2
		_:
			return 6.5


func _attack_vertical_impulse() -> float:
	return 5.0 if variant == &"tomb_crawler" else 0.0


func _attack_reach_bonus() -> float:
	match variant:
		&"tomb_crawler":
			return 0.65
		&"khopesh_guardian":
			return 0.45
		_:
			return 0.0


func _should_use_red_attack() -> bool:
	if force_red_first and _attack_count == 0:
		return true
	match variant:
		&"tomb_crawler":
			return _attack_count > 0 and _attack_count % 3 == 2
		&"khopesh_guardian":
			return _attack_count > 0 and _attack_count % 3 == 0
		_:
			return _attack_count % 2 == 1


func begin_emergence(duration: float = 0.72) -> void:
	if is_dead or sprite == null:
		return
	if _emergence_tween != null and _emergence_tween.is_valid():
		_emergence_tween.kill()
	_state = &"wake"
	_state_timer = maxf(duration, 0.2)
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	sprite.scale = Vector3(0.74, 0.74, 0.74)
	sprite.modulate = Color(0.48, 0.42, 0.34, 0.0)
	sprite.position.y = float(UNIT_ATLAS.get(variant, UNIT_ATLAS[&"linen_husk"]).get("pos_y", 0.96)) - 0.12
	_emergence_tween = create_tween()
	_emergence_tween.set_parallel(true)
	_emergence_tween.tween_property(sprite, "scale", Vector3.ONE, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_emergence_tween.tween_property(sprite, "modulate", _base_tint, duration * 0.78).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_emergence_tween.tween_property(sprite, "position:y", float(UNIT_ATLAS.get(variant, UNIT_ATLAS[&"linen_husk"]).get("pos_y", 0.96)), duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_emergence_tween.chain().tween_callback(func() -> void:
		if not is_inside_tree() or is_dead:
			return
		_state = &"idle"
		_state_timer = 0.0
		collision_layer = 8 if absf(_home_z) > 1.5 else 4
		collision_mask = 1
		_sync_bars()
	)


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	var cfg: Dictionary = UNIT_ATLAS.get(variant, UNIT_ATLAS[&"linen_husk"])
	var sheet_p: String = str(cfg["sheet"])
	var meta_p: String = str(cfg["meta"])
	var cell: int = int(cfg["cell"])
	sprite.position.y = float(cfg["pos_y"])
	sprite.scale = Vector3.ONE
	sprite.modulate = _base_tint
	if ResourceLoader.exists(sheet_p) and FileAccess.file_exists(meta_p):
		var sheet: Texture2D = load(sheet_p) as Texture2D
		var sf := SpriteFrames.new()
		if sf.has_animation(&"default"):
			sf.remove_animation(&"default")
		var mf: FileAccess = FileAccess.open(meta_p, FileAccess.READ)
		var meta: Dictionary = {}
		if mf != null:
			var parsed: Variant = JSON.parse_string(mf.get_as_text())
			mf.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				meta = parsed
		var anims: Dictionary = meta.get("animations", {})
		for role_pair: Array in [
			[&"idle", str(cfg["idle"]), 5.5, true],
			[&"walk", str(cfg["walk"]), 8.5 if variant == &"tomb_crawler" else 7.5, true],
			[&"attack", str(cfg["attack"]), 10.0, false],
			[&"stagger", str(cfg["stagger"]), 6.0, false],
			[&"death", str(cfg["death"]), 6.0, false],
		]:
			var aname: StringName = role_pair[0]
			var mkey: String = str(role_pair[1])
			sf.add_animation(aname)
			sf.set_animation_speed(aname, float(role_pair[2]))
			sf.set_animation_loop(aname, bool(role_pair[3]))
			var cells: Array = anims.get(mkey, {}).get("frames", [])
			for c: Variant in cells:
				var at := AtlasTexture.new()
				at.atlas = sheet
				at.region = Rect2(int(c[0]) * cell, int(c[1]) * cell, cell, cell)
				sf.add_frame(aname, at)
		sprite.sprite_frames = sf
		sprite.play(&"idle")


func _play_anim(anim_name: StringName) -> void:
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)


func _setup_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.55 if variant == &"khopesh_guardian" else (1.55 if variant == &"tomb_crawler" else 2.25), 0.15)
	add_child(_bars)
	_sync_bars()


func _setup_telegraph_fx() -> void:
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 0.96, 0.09)
	_amber_glint.position = Vector3(float(_facing) * 0.72, 1.55 if variant != &"tomb_crawler" else 0.78, 0.18)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.22, 0.11)
	_crimson_glint.position = Vector3(float(_facing) * 0.74, 1.62 if variant != &"tomb_crawler" else 0.85, 0.18)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.75 if variant != &"tomb_crawler" else 1.95)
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
	_play_anim(&"idle")
	_sync_bars()
	return true


func force_start_attack(is_red: bool) -> void:
	if is_dead or _state == &"wake":
		return
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = _attack_windup_duration(is_red)
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_glint_phase = 0.0
	_steel_cue_played = false
	CombatDirector.request_attack_token(self)
	_play_anim(&"attack")
	if is_red:
		if _crimson_glint != null:
			_crimson_glint.visible = true
			_crimson_glint.position.x = float(_facing) * 0.74
		if _amber_glint != null:
			_amber_glint.visible = false
		if _audio != null:
			_audio.play_event(&"windup")
	attack_telegraphed.emit(is_red, self)


func _try_lunge_hit() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player):
		return
	var dx: float = _player.global_position.x - global_position.x
	var dy: float = absf(_player.global_position.y - global_position.y)
	var dz: float = absf(_player.global_position.z - global_position.z)
	var vertical_limit: float = 2.2 if variant == &"tomb_crawler" else 1.45
	if absf(dx) <= attack_range + _attack_reach_bonus() and dx * float(_facing) >= -0.35 and dy <= vertical_limit and dz < 1.2:
		_has_dealt_hit = true
		_player.apply_damage(attack_damage, "Tip: Parry the amber glint or Gun-Parry the crimson attack. Watch the crawler's leap!")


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
	_play_anim(&"stagger")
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
	_knockback_vx = -float(_facing) * 5.0
	_play_anim(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_sync_bars()
	posture_broken.emit(self)


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var posture_open: bool = posture >= max_posture or _state == &"stagger"
	var armor_mult: float = 1.0
	if variant == &"khopesh_guardian" and not posture_open:
		armor_mult = 0.82
	var mult: int = 2 if posture_open else 1
	hp = maxi(0, hp - maxi(1, int(round(float(dmg * mult) * armor_mult))))
	posture = mini(max_posture, posture + posture_dmg)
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
		_play_anim(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	var armor_mult: float = 0.88 if variant == &"khopesh_guardian" and _state != &"stagger" else 1.0
	hp = maxi(0, hp - maxi(1, int(round(float(dmg) * armor_mult))))
	posture = mini(max_posture, posture + 10)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.5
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
		_play_anim(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func _die() -> void:
	if is_dead:
		return
	if _emergence_tween != null and _emergence_tween.is_valid():
		_emergence_tween.kill()
		_emergence_tween = null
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
	_play_anim(&"death")
	if _audio != null:
		_audio.play_event(&"death")
	sprite.rotation_degrees = Vector3.ZERO
	sprite.modulate = Color(0.75, 0.72, 0.68, 0.95)
	_sync_bars()
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 16.0)
	_glint_phase += delta

	if _state == &"wake":
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		global_position.z = _home_z
		return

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
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"idle"
			posture = maxi(0, posture - 40)
			_play_anim(&"idle")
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
			_state_timer = _attack_lunge_duration()
			velocity.x = float(_facing) * _attack_lunge_speed()
			velocity.y = _attack_vertical_impulse()
			if _audio != null:
				_audio.play_event(&"attack")
	elif _state == &"lunge":
		_state_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, delta * (13.0 if variant == &"tomb_crawler" else 20.0))
		_try_lunge_hit()
		if _state_timer <= 0.0:
			_red_window_open = false
			_deflect_window_open = false
			_hide_all_glints()
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = DifficultyConfig.scale_recovery(self, 1.18 if variant == &"khopesh_guardian" else (0.82 if variant == &"tomb_crawler" else 1.0))
			_play_anim(&"idle")
	else:
		var sep_vx: float = CombatDirector.get_separation_push(self)
		var pursued: bool = false
		if _player != null and is_instance_valid(_player) and absf(_player.global_position.z - global_position.z) < 1.2:
			var dx: float = _player.global_position.x - global_position.x
			var dist: float = absf(dx)
			if dist <= attack_range + 0.2 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 13.5) and CombatDirector.request_attack_token(self):
				_facing = 1 if dx >= 0.0 else -1
				var is_red: bool = _should_use_red_attack()
				_attack_count += 1
				force_start_attack(is_red)
				pursued = true
			elif PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
				if not _aggro_sfx_played and CombatDirector.is_visible_in_camera(self, 13.5):
					_aggro_sfx_played = true
					if _audio != null:
						_audio.play_event(&"aggro")
				_facing = 1 if dx >= 0.0 else -1
				var slot_x: float = CombatDirector.get_assigned_slot_x(self, _player.global_position.x)
				var sdx: float = slot_x - global_position.x
				velocity.x = (signf(sdx) * move_speed if absf(sdx) > 0.25 else 0.0) + sep_vx + _knockback_vx
				_play_anim(&"walk" if absf(velocity.x) > 0.25 else &"idle")
				pursued = true
		if not pursued:
			velocity.x = sep_vx + _knockback_vx
			_play_anim(&"idle")

	# All 3 newly packed mummy sheets naturally face RIGHT -> flip when facing LEFT.
	sprite.flip_h = (_facing < 0)
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.85)
	move_and_slide()
	global_position.z = _home_z
