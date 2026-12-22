class_name BossGunshipRig
extends CharacterBody3D
## Boss 2: Iron Wing Gunship Rig (280 HP / 100 Posture, 2 phases, Layer 2 aerial rig).
## Phase 1: Sweeping red searchlight + minigun burst + exposed rotor weak-point window.
## Phase 2 (<=50% HP): Faster strafe, reinforcements request, and red missile Gun-Parry stun.

signal engaged()
signal stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool)
signal phase_changed(new_phase: int)
signal reinforcement_requested()
signal defeated(gold_drop: int)

const SHEET_PATH: String = "res://assets/sprites/enemies/boss_gunship_rig_sheet.png"
const SINGLE_SPRITE_PATH: String = "res://assets/sprites/enemies/boss_gunship_rig.png"
const HOVER_Y: float = 4.2
const STUNNED_Y: float = 1.4
const FRAME_W: int = 320
const FRAME_H: int = 200

@export var max_hp: int = 280
@export var max_posture: int = 100
@export var arena_min_x: float = 106.0
@export var arena_max_x: float = 152.0
@export var gold_drop: int = 400

var hp: int = 280
var posture: int = 0
var phase: int = 1
var is_engaged: bool = false
var is_dead: bool = false

var _player: JashuPlayer = null
var _state: StringName = &"hover"
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.6
var _strafe_dir: float = 1.0
var _missile_red_open: bool = false
var _hit_flash_timer: float = 0.0
var _searchlight: MeshInstance3D = null
var _searchlight_mat: StandardMaterial3D = null
var _missile_glint: Node3D = null
var _glint_phase: float = 0.0
var _audio: EnemyAudioComponent = null

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 8
	collision_mask = 1
	hp = max_hp
	global_position.z = -4.0
	_configure_sprite()
	_build_searchlight()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"boss_gunship_rig", true)
	_missile_glint = CombatTelegraphFX.create_glint_star("MissileRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.65, 0.14)
	_missile_glint.position = Vector3(1.15, -0.35, 0.22)
	add_child(_missile_glint)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _paint_rect(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	for y: int in range(maxi(0, y0), mini(FRAME_H, y1)):
		for x: int in range(maxi(0, x0), mini(FRAME_W, x1)):
			img.set_pixel(x, y, col)


func _make_gunship_tex(rotor_glow: Color, eye_red: bool, crashed: bool) -> ImageTexture:
	var img: Image = Image.create(FRAME_W, FRAME_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hull := Color(0.16, 0.19, 0.23, 1.0)
	var trim := Color(0.46, 0.42, 0.34, 1.0)
	if crashed:
		_paint_rect(img, 40, 120, 280, 182, hull.darkened(0.35))
		_paint_rect(img, 80, 108, 220, 124, Color(0.95, 0.38, 0.12, 1.0))
		return ImageTexture.create_from_image(img)
	# Twin rotor blades + mast
	_paint_rect(img, 18, 22, 302, 34, Color(0.68, 0.74, 0.80, 1.0))
	_paint_rect(img, 148, 32, 172, 62, trim)
	# Heavy armored fuselage + tail boom
	_paint_rect(img, 26, 78, 104, 102, hull)
	_paint_rect(img, 20, 56, 38, 102, trim)
	_paint_rect(img, 88, 62, 248, 128, hull)
	_paint_rect(img, 104, 72, 232, 82, trim)
	# Glowing cockpit & spotlight nose
	_paint_rect(img, 224, 76, 268, 110, Color(1.0, 0.18, 0.14, 1.0) if eye_red else Color(0.98, 0.76, 0.30, 1.0))
	# Vulnerable rotor/engine weak-point core
	_paint_rect(img, 134, 52, 186, 86, rotor_glow)
	# Underbelly gun pod & missile rack
	_paint_rect(img, 118, 128, 212, 148, trim.darkened(0.2))
	_paint_rect(img, 212, 132, 256, 144, Color(0.95, 0.25, 0.18, 1.0) if eye_red else trim)
	return ImageTexture.create_from_image(img)


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.scale = Vector3(1.5, 1.5, 1.5)
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	if ResourceLoader.exists(SHEET_PATH):
		var tex: Texture2D = load(SHEET_PATH)
		for k: StringName in [&"hover", &"red_missile", &"stunned", &"death"]:
			sf.add_animation(k)
			sf.add_frame(k, tex)
	elif ResourceLoader.exists(SINGLE_SPRITE_PATH):
		var tex_s: Texture2D = load(SINGLE_SPRITE_PATH)
		# Keep ~5.5 m wingspan for oversized 1536x684 painted gunship cutout.
		var w_px: float = maxf(float(tex_s.get_width()), 1.0)
		var fit_s: float = clampf(5.5 / (w_px * sprite.pixel_size), 0.25, 1.6)
		sprite.scale = Vector3(fit_s, fit_s, fit_s)
		for k: StringName in [&"hover", &"red_missile", &"stunned", &"death"]:
			sf.add_animation(k)
			sf.add_frame(k, tex_s)
	else:
		var map: Dictionary = {
			&"hover": _make_gunship_tex(Color(0.24, 0.92, 1.0, 1.0), false, false),
			&"red_missile": _make_gunship_tex(Color(1.0, 0.20, 0.16, 1.0), true, false),
			&"stunned": _make_gunship_tex(Color(1.0, 0.88, 0.28, 1.0), false, false),
			&"death": _make_gunship_tex(Color(0.2, 0.2, 0.2, 1.0), false, true),
		}
		for k: StringName in map.keys():
			sf.add_animation(k)
			sf.set_animation_loop(k, k == &"hover")
			sf.add_frame(k, map[k] as Texture2D)
	sprite.sprite_frames = sf
	sprite.play(&"hover")


func _build_searchlight() -> void:
	_searchlight_mat = StandardMaterial3D.new()
	_searchlight_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_searchlight_mat.albedo_color = Color(1.0, 0.18, 0.14, 0.26)
	_searchlight_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_searchlight_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bm := BoxMesh.new()
	bm.size = Vector3(1.6, 5.2, 0.3)
	_searchlight = MeshInstance3D.new()
	_searchlight.name = "SearchlightSweep"
	_searchlight.mesh = bm
	_searchlight.position = Vector3(0.0, -2.0, 2.0)
	_searchlight.material_override = _searchlight_mat
	_searchlight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_searchlight.visible = false
	add_child(_searchlight)


func engage() -> void:
	if is_engaged or is_dead:
		return
	is_engaged = true
	_state = &"hover"
	_attack_cooldown = 1.4
	_searchlight.visible = true
	if _audio != null:
		_audio.play_event(&"aggro")
	engaged.emit()
	_emit_stats()


func reset_boss(spawn_pos: Vector3) -> void:
	global_position = Vector3(spawn_pos.x, HOVER_Y, -4.0)
	hp = max_hp
	posture = 0
	phase = 1
	is_engaged = false
	is_dead = false
	collision_layer = 8
	_state = &"hover"
	_state_timer = 0.0
	_attack_cooldown = 1.6
	_missile_red_open = false
	_searchlight.visible = false
	sprite.modulate = Color.WHITE
	sprite.play(&"hover")
	_emit_stats()


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _missile_red_open


func force_red_missile_telegraph() -> void:
	if is_dead:
		return
	is_engaged = true
	_state = &"red_missile"
	_state_timer = 1.0
	_missile_red_open = true
	if _missile_glint != null:
		_missile_glint.visible = true
	sprite.play(&"red_missile")
	AudioManager.play_sfx(&"gun_parry_boom", 0.04, -5.0)
	if _audio != null:
		_audio.play_event(&"windup")


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_missile_red_open = false
	if _missile_glint != null:
		_missile_glint.visible = false
	_state = &"stunned"
	_state_timer = maxf(stun_duration, 2.6)
	posture = max_posture
	global_position.y = STUNNED_Y
	sprite.play(&"stunned")
	if _audio != null:
		_audio.play_event(&"stagger")
	_emit_stats()


func take_bullet_hit(amount: int, _is_headshot: bool = false) -> void:
	if is_dead or amount <= 0:
		return
	is_engaged = true
	var mult: float = 1.6 if _state == &"stunned" else 1.25
	hp = maxi(0, hp - int(round(float(amount) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	_add_posture(14)
	_check_phase_or_death()


func take_melee_hit(amount: int, posture_gain: int = 16) -> void:
	if is_dead or amount <= 0:
		return
	is_engaged = true
	var mult: float = 1.8 if _state == &"stunned" else 1.0
	hp = maxi(0, hp - int(round(float(amount) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	_add_posture(posture_gain)
	_check_phase_or_death()


func _add_posture(gain: int) -> void:
	if is_dead or _state == &"stunned" or gain <= 0:
		return
	posture = mini(max_posture, posture + gain)
	if posture >= max_posture:
		apply_gun_parry(2.6)


func _check_phase_or_death() -> void:
	if hp <= 0:
		_die()
		return
	if phase == 1 and hp <= int(max_hp * 0.5):
		phase = 2
		AudioManager.play_sfx(&"gun_parry_boom", 0.06, -2.0)
		if _audio != null:
			_audio.play_event(&"phase2")
		phase_changed.emit(2)
		reinforcement_requested.emit()
	_emit_stats()


func _die() -> void:
	is_dead = true
	hp = 0
	collision_layer = 0
	_missile_red_open = false
	if _missile_glint != null:
		_missile_glint.visible = false
	_searchlight.visible = false
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	global_position.y = STUNNED_Y
	_state = &"death"
	sprite.play(&"death")
	AudioManager.play_sfx(&"mind_lie_shatter", 0.06, -2.0)
	if _audio != null:
		_audio.play_event(&"death")
	_emit_stats()
	defeated.emit(gold_drop)


func _emit_stats() -> void:
	stats_changed.emit(
		float(hp) / float(maxi(1, max_hp)),
		float(posture) / float(maxi(1, max_posture)),
		_state == &"stunned"
	)


func _physics_process(delta: float) -> void:
	_glint_phase += delta
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _missile_red_open:
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.32, 0.58, rp), lerpf(0.28, 0.42, rp), 1.0)
		CombatTelegraphFX.pulse_glint(_missile_glint, Color(1.0, 0.24, 0.14, 1.0), _glint_phase, 22.0)
	elif _state == &"stunned":
		sprite.modulate = Color(0.85, 1.0, 1.0, 1.0)
	else:
		sprite.modulate = Color.WHITE

	if is_dead or not is_engaged:
		return

	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer

	if _state == &"stunned":
		_state_timer -= delta
		global_position.y = move_toward(global_position.y, STUNNED_Y, 8.0 * delta)
		if _state_timer <= 0.0:
			posture = 0
			_state = &"hover"
			sprite.play(&"hover")
			_emit_stats()
		return

	# Hover strafe patrol across quarry airspace
	global_position.y = move_toward(global_position.y, HOVER_Y + sin(float(Time.get_ticks_msec()) * 0.004) * 0.35, 6.0 * delta)
	var spd: float = 3.8 if phase == 1 else 6.2
	global_position.x += _strafe_dir * spd * delta
	if global_position.x >= arena_max_x:
		global_position.x = arena_max_x
		_strafe_dir = -1.0
	elif global_position.x <= arena_min_x:
		global_position.x = arena_min_x
		_strafe_dir = 1.0
	sprite.flip_h = _strafe_dir < 0.0

	if _state == &"red_missile":
		if _missile_glint != null:
			_missile_glint.position.x = -1.15 if sprite.flip_h else 1.15
		_state_timer -= delta
		if _state_timer <= 0.0:
			_missile_red_open = false
			if _missile_glint != null:
				_missile_glint.visible = false
			_state = &"hover"
			_attack_cooldown = 2.0
			sprite.play(&"hover")
			AudioManager.play_sfx(&"gun_parry_boom", 0.08, -2.0)
			if _player != null and absf(_player.global_position.x - global_position.x) <= 4.5 and absf(_player.global_position.z) < 1.2:
				_player.apply_damage(20, "Tip: Shoot the Gunship during its red missile flash to stun it low!")
	else:
		_attack_cooldown -= delta
		if _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 16.0):
			if phase == 2:
				force_red_missile_telegraph()
			else:
				_attack_cooldown = 2.8
				if _audio != null:
					_audio.play_event(&"attack")
				if _player != null and absf(_player.global_position.x - global_position.x) <= 2.6:
					_player.apply_damage(12, "Tip: Keep moving between cover and shoot the pulsing rotor weak point.")
