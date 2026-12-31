class_name CultistBrute
extends CharacterBody3D
## Towering maul bruiser (155 HP / 100 Posture / 2.6 m/s / 24 dmg, 320x320 cells).
## Resistant to light stagger; red overhead slam with pulsing rim-tint, glint star & floor line.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: CultistBrute)
signal posture_broken(enemy: CultistBrute)

const SHEET_PATH: String = "res://assets/sprites/enemies/cultist_brute_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/cultist_brute_sheet_meta.json"
const WINDUP_STRIP_PATH: String = "res://assets/sprites/enemies/cultist_brute_windup_strip.png"
const FRAME_SIZE: int = 320
const GRAVITY: float = 24.0

@export var max_hp: int = 155
@export var max_posture: int = 100
@export var move_speed: float = 2.6
@export var attack_damage: int = 24
@export var aggro_range: float = 12.0
@export var attack_range: float = 2.5
@export var gold_drop: int = 75
@export var ammo_drop: int = 6

var hp: int = 155
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null

var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.9
var _hit_flash_timer: float = 0.0
var _red_window_open: bool = false
var _has_dealt_hit: bool = false
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _bars: EnemyBars = null
var _crimson_glint: Node3D = null
var _floor_line: MeshInstance3D = null
var _floor_line_mat: StandardMaterial3D = null
var _execute_label: Label3D = null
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
	_audio.configure(&"cultist_brute", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_telegraph_fx() -> void:
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonSlamGlint", Color(1.0, 0.24, 0.14, 0.98), 1.38, 0.12)
	_crimson_glint.position = Vector3(float(_facing) * 0.95, 2.25, 0.18)
	add_child(_crimson_glint)

	_floor_line_mat = StandardMaterial3D.new()
	_floor_line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_floor_line_mat.albedo_color = Color(1.0, 0.24, 0.14, 0.85)
	_floor_line_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_floor_line_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var qm := QuadMesh.new()
	qm.size = Vector2(3.1, 0.24)
	_floor_line = MeshInstance3D.new()
	_floor_line.name = "SlamFloorLine"
	_floor_line.mesh = qm
	_floor_line.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_floor_line.position = Vector3(float(_facing) * 1.45, 0.05, 0.0)
	_floor_line.material_override = _floor_line_mat
	_floor_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_floor_line.visible = false
	add_child(_floor_line)

	_execute_label = CombatTelegraphFX.create_execute_label(3.05)
	add_child(_execute_label)


func _hide_telegraphs() -> void:
	if _crimson_glint != null:
		_crimson_glint.visible = false
	if _floor_line != null:
		_floor_line.visible = false


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.75, 0.18)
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
		add_cells.call(&"idle", anims["idle"]["frames"], 4.5, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 7.0, true)
	if anims.has("heavy_slam_red"):
		var sfs: Array = anims["heavy_slam_red"]["frames"]
		add_cells.call(&"heavy_slam_red", sfs, 7.0, false)
		if ResourceLoader.exists(WINDUP_STRIP_PATH):
			var wtex: Texture2D = load(WINDUP_STRIP_PATH) as Texture2D
			if wtex != null and wtex.get_width() >= 1024 and wtex.get_height() >= 256:
				sf.add_animation(&"slam_windup")
				sf.set_animation_speed(&"slam_windup", 5.6)
				sf.set_animation_loop(&"slam_windup", false)
				for wi: int in range(4):
					var watlas := AtlasTexture.new()
					watlas.atlas = wtex
					watlas.region = Rect2(wi * 256, 0, 256, 256)
					sf.add_frame(&"slam_windup", watlas)
		elif sfs.size() >= 5:
			add_cells.call(&"slam_windup", [sfs[0], sfs[1]], 3.5, false)
		if sfs.size() >= 5:
			add_cells.call(&"slam_hit", [sfs[2], sfs[3], sfs[4]], 10.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 5.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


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
	_attack_cooldown = 1.15
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 3.0
	_hide_telegraphs()
	_sync_bars()
	return true


func force_start_attack(_is_red: bool = true) -> void:
	if is_dead:
		return
	_state = &"windup"
	_state_timer = 0.72
	_red_window_open = true
	_has_dealt_hit = false
	_glint_phase = 0.0
	CombatDirector.request_attack_token(self)
	if _crimson_glint != null:
		_crimson_glint.visible = true
		_crimson_glint.position.x = float(_facing) * 0.95
	if _floor_line != null:
		_floor_line.visible = true
		_floor_line.position.x = float(_facing) * 1.45
	AudioManager.play_sfx(&"gun_parry_boom", -0.15, -5.0)
	if _audio != null:
		_audio.play_event(&"windup")
	sprite.play(&"slam_windup" if sprite.sprite_frames.has_animation(&"slam_windup") else &"heavy_slam_red")
	attack_telegraphed.emit(true, self)


func try_sword_deflect() -> bool:
	return false


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_hide_telegraphs()
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = maxf(stun_duration, 2.6)
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 3.8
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
	# Resistant to light stagger unless already staggered.
	var p_eff: int = maxi(1, int(round(float(posture_dmg) * 0.50)))
	posture = mini(max_posture, posture + p_eff)
	_hit_flash_timer = 0.08
	if _state != &"windup" and _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 1.4
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_red_window_open = false
		_hide_telegraphs()
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.6
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 6)
	_hit_flash_timer = 0.08
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_red_window_open = false
		_hide_telegraphs()
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.6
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
	_hide_telegraphs()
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
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 14.0)
	_glint_phase += delta

	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _red_window_open:
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.24, 0.50, rp), lerpf(0.20, 0.34, rp), 1.0)
		CombatTelegraphFX.pulse_glint(_crimson_glint, Color(1.0, 0.24, 0.14, 1.0), _glint_phase, 22.0)
		if _floor_line_mat != null:
			_floor_line_mat.albedo_color = Color(1.0, 0.24, 0.14, lerpf(0.45, 0.92, rp))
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
			sprite.play(&"idle")
	elif _state == &"windup":
		if _player != null and is_instance_valid(_player):
			var dx_w: float = _player.global_position.x - global_position.x
			if _state_timer > 0.30 and absf(dx_w) > 0.45:
				_facing = 1 if dx_w > 0.0 else -1
		if _crimson_glint != null:
			_crimson_glint.position.x = float(_facing) * 0.95
		if _floor_line != null:
			_floor_line.position.x = float(_facing) * 1.45
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_hide_telegraphs()
			_state = &"hit"
			_state_timer = 0.36
			sprite.play(&"slam_hit" if sprite.sprite_frames.has_animation(&"slam_hit") else &"heavy_slam_red")
			AudioManager.play_sfx(&"hit_thud", -0.35, 3.0)
			if _audio != null:
				_audio.play_event(&"attack")
			_try_hit_player()
	elif _state == &"hit":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_red_window_open = false
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = DifficultyConfig.scale_recovery(self, 1.45)
			sprite.play(&"idle")
	else:
		_process_chase_ai()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.92)
	move_and_slide()
	global_position.z = 0.0


func _process_chase_ai() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
		if dist <= attack_range + 0.3 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
			_facing = 1 if dx >= 0.0 else -1
			force_start_attack(true)
			return
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			_facing = 1 if dx >= 0.0 else -1
			var slot_x: float = CombatDirector.get_assigned_slot_x(self, _player.global_position.x)
			var slot_dx: float = slot_x - global_position.x
			var desired_vx: float = signf(slot_dx) * move_speed if absf(slot_dx) > 0.25 else 0.0
			velocity.x = desired_vx + sep_vx + _knockback_vx
			sprite.play(&"walk" if absf(velocity.x) > 0.30 else &"idle")
			return
	velocity.x = sep_vx + _knockback_vx
	sprite.play(&"idle")


func _try_hit_player() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player):
		return
	if _player.active_lane != 0:
		return
	var dx: float = _player.global_position.x - global_position.x
	var in_zone: bool = (dx * float(_facing) >= -0.6) and absf(dx) <= 3.1
	if in_zone and absf(_player.global_position.y - global_position.y) <= 2.0:
		_has_dealt_hit = true
		_player.apply_damage(attack_damage, "Tip: Gun-Parry [F] the Cultist Brute's red maul slam or dodge-roll through.")
