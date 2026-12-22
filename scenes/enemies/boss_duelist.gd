class_name BossDuelist
extends CharacterBody3D
## Reusable fast sword-and-pistol Boss Duelist (Boss 3 Captain Rashid in L15 & Boss 4 Kareem in L20).
## Uses real packed 320x320 AnimatedSprite3D atlases: boss_rashid_sheet & boss_kareem_sheet.

signal engaged()
signal stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool)
signal phase_changed(new_phase: int)
signal defeated(gold_drop: int)

const GRAVITY: float = 24.0
const BOSS_ATLAS: Dictionary = {
	&"rashid": {
		"sheet": "res://assets/sprites/enemies/boss_rashid_sheet.png",
		"meta": "res://assets/sprites/enemies/boss_rashid_sheet_meta.json",
		"idle": "idle",
		"walk": "walk",
		"slash": "sword_combo",
		"red": "pistol_shot",
		"stagger": "stagger",
		"death": "death",
	},
	&"kareem": {
		"sheet": "res://assets/sprites/enemies/boss_kareem_sheet.png",
		"meta": "res://assets/sprites/enemies/boss_kareem_sheet_meta.json",
		"idle": "ally_idle",
		"walk": "ally_idle",
		"slash": "boss_attack",
		"red": "boss_attack",
		"stagger": "stagger",
		"death": "death",
	},
}

@export var unit_id: StringName = &"rashid"
@export var boss_title: String = "CAPTAIN RASHID"
@export var max_hp: int = 260
@export var max_posture: int = 90
@export var move_speed: float = 4.5
@export var attack_damage: int = 18
@export var gold_drop: int = 350
@export var arena_min_x: float = 96.0
@export var arena_max_x: float = 148.0
@export var boss_tint: Color = Color.WHITE
@export var fallback_vo_path: String = ""

var hp: int = 260
var posture: int = 0
var phase: int = 1
var is_engaged: bool = false
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.0
var _attack_count: int = 0
var _current_attack_is_red: bool = false
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _has_dealt_hit: bool = false
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _steel_cue_played: bool = false
var _amber_glint: Node3D = null
var _crimson_glint: Node3D = null
var _execute_label: Label3D = null
var _audio: EnemyAudioComponent = null

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	if boss_title.to_lower().contains("kareem"):
		unit_id = &"kareem"
	_configure_sprite()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"boss_duelist", true)
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 1.05, 0.10)
	_amber_glint.position = Vector3(float(_facing) * 0.78, 1.55, 0.18)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.32, 0.12)
	_crimson_glint.position = Vector3(float(_facing) * 0.82, 1.62, 0.18)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.75)
	add_child(_execute_label)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	sprite.position.y = 1.24
	sprite.scale = Vector3.ONE
	sprite.modulate = Color.WHITE
	var cfg: Dictionary = BOSS_ATLAS.get(unit_id, BOSS_ATLAS[&"rashid"])
	var sheet_p: String = str(cfg["sheet"])
	var meta_p: String = str(cfg["meta"])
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
		for rp: Array in [
			[&"idle", str(cfg["idle"]), 5.0, true],
			[&"walk", str(cfg["walk"]), 8.0, true],
			[&"slash", str(cfg["slash"]), 10.5, false],
			[&"red", str(cfg["red"]), 9.0, false],
			[&"stagger", str(cfg["stagger"]), 6.0, false],
			[&"death", str(cfg["death"]), 6.0, false],
		]:
			var aname: StringName = rp[0]
			var mkey: String = str(rp[1])
			sf.add_animation(aname)
			sf.set_animation_speed(aname, float(rp[2]))
			sf.set_animation_loop(aname, bool(rp[3]))
			for c: Variant in anims.get(mkey, {}).get("frames", []):
				var at := AtlasTexture.new()
				at.atlas = sheet
				at.region = Rect2(int(c[0]) * 320, int(c[1]) * 320, 320, 320)
				sf.add_frame(aname, at)
		sprite.sprite_frames = sf
		sprite.play(&"idle")


func _play_anim(anim_name: StringName) -> void:
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)


func engage() -> void:
	if is_engaged or is_dead:
		return
	is_engaged = true
	_state = &"idle"
	_attack_cooldown = 0.9
	_play_anim(&"idle")
	if _audio != null:
		_audio.play_event(&"aggro")
	engaged.emit()
	_emit_stats()


func reset_boss(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	velocity = Vector3.ZERO
	hp = max_hp
	posture = 0
	phase = 1
	is_engaged = false
	is_dead = false
	collision_layer = 4
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 1.0
	_deflect_window_open = false
	_red_window_open = false
	_amber_glint.visible = false
	_crimson_glint.visible = false
	_execute_label.visible = false
	sprite.rotation_degrees = Vector3.ZERO
	sprite.modulate = Color.WHITE
	_play_anim(&"idle")
	_emit_stats()


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _red_window_open


func is_staggered_executable() -> bool:
	return (not is_dead) and _state == &"stagger" and posture >= max_posture


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	posture = 0
	take_melee_hit(85, 0)
	if not is_dead:
		_state = &"idle"
		_attack_cooldown = 0.85
		_play_anim(&"idle")
	return true


func force_attack(is_red: bool) -> void:
	if is_dead:
		return
	is_engaged = true
	if _player != null and is_instance_valid(_player):
		var dx: float = _player.global_position.x - global_position.x
		if absf(dx) > 0.1:
			_facing = -1 if dx < 0.0 else 1
			sprite.flip_h = (_facing < 0)
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = 0.62 if is_red else 0.45
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_steel_cue_played = false
	_amber_glint.visible = false
	_crimson_glint.visible = is_red
	_play_anim(&"red" if is_red else &"slash")
	if is_red:
		AudioManager.play_sfx(&"gun_parry_boom", 0.05, -5.0)
		if _audio != null:
			_audio.play_event(&"windup")


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open or _current_attack_is_red:
		return false
	_deflect_window_open = false
	_amber_glint.visible = false
	_enter_stagger(2.4)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_deflect_window_open = false
	_crimson_glint.visible = false
	_amber_glint.visible = false
	_enter_stagger(maxf(stun_duration, 2.4))


func take_melee_hit(dmg: int, posture_dmg: int = 14) -> void:
	if is_dead or dmg <= 0:
		return
	is_engaged = true
	var mult: float = 1.6 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(dmg) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 2.8
	posture = mini(max_posture, posture + posture_dmg)
	_check_phase_or_death()


func take_bullet_hit(dmg: int, _is_headshot: bool = false) -> void:
	if is_dead or dmg <= 0:
		return
	is_engaged = true
	var mult: float = 1.4 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(dmg) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	posture = mini(max_posture, posture + 12)
	_check_phase_or_death()


func _enter_stagger(dur: float) -> void:
	_state = &"stagger"
	_state_timer = dur
	posture = max_posture
	_play_anim(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_emit_stats()


func _check_phase_or_death() -> void:
	if hp <= 0:
		_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_enter_stagger(2.4)
		return
	if phase == 1 and hp <= int(max_hp * 0.5):
		phase = 2
		AudioManager.play_sfx(&"gun_parry_boom", 0.06, -2.0)
		if _audio != null:
			_audio.play_event(&"phase2")
		phase_changed.emit(2)
	_emit_stats()


func _die() -> void:
	is_dead = true
	hp = 0
	collision_layer = 0
	_red_window_open = false
	_deflect_window_open = false
	_amber_glint.visible = false
	_crimson_glint.visible = false
	_execute_label.visible = false
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	AudioManager.play_sfx(&"mind_lie_shatter", 0.05, -2.0)
	if _audio != null:
		_audio.play_event(&"death")
	_play_anim(&"death")
	sprite.rotation_degrees = Vector3.ZERO
	_emit_stats()
	defeated.emit(gold_drop)


func _emit_stats() -> void:
	stats_changed.emit(float(hp) / float(maxi(1, max_hp)), float(posture) / float(maxi(1, max_posture)), _state == &"stagger")


func _physics_process(delta: float) -> void:
	_glint_phase += delta
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 16.0)
	if not is_on_floor():
		velocity.y = maxf(velocity.y - GRAVITY * delta, -22.0)

	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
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
	_execute_label.visible = is_staggered_executable()

	if is_dead or not is_engaged or _player == null or not is_instance_valid(_player):
		velocity.x = 0.0
		move_and_slide()
		return

	var dx: float = _player.global_position.x - global_position.x
	if _state != &"stagger" and _state != &"strike" and absf(dx) > 0.12:
		_facing = -1 if dx < 0.0 else 1
	sprite.flip_h = (_facing < 0)
	_amber_glint.position.x = float(_facing) * 0.78
	_crimson_glint.position.x = float(_facing) * 0.82

	if _state == &"stagger":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			posture = 0
			_state = &"idle"
			_attack_cooldown = 0.75
			_play_anim(&"idle")
			_emit_stats()
	elif _state == &"windup":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.20, -9.0)
		if _state_timer <= 0.0:
			_amber_glint.visible = false
			_crimson_glint.visible = false
			_state = &"strike"
			_state_timer = 0.22
			if _audio != null:
				_audio.play_event(&"attack")
			var in_front: bool = (dx * float(_facing) >= -0.60) and absf(dx) <= 3.0
			if not _has_dealt_hit and in_front and absf(_player.global_position.y - global_position.y) <= 2.2:
				_has_dealt_hit = true
				_player.apply_damage(attack_damage + (6 if _current_attack_is_red else 0), "Tip: Parry amber slashes [Right Click] or Gun-Parry [F] crimson shots!")
			_red_window_open = false
			_deflect_window_open = false
	elif _state == &"strike":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"idle"
			_attack_cooldown = 0.90 if phase == 1 else 0.65
			_play_anim(&"idle")
	else:
		_attack_cooldown -= delta
		velocity.x = signf(dx) * (move_speed if phase == 1 else move_speed * 1.25) if absf(dx) > 2.2 else 0.0
		_play_anim(&"walk" if absf(velocity.x) > 0.25 else &"idle")
		if absf(dx) <= 2.8 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 15.0):
			_attack_count += 1
			force_attack(_attack_count % 2 == 0)

	move_and_slide()
	global_position.z = 0.0
	global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
