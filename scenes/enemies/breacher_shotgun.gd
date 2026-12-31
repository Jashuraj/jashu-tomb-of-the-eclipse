class_name BreacherShotgun
extends CharacterBody3D
## Foreground ranged threat (105 HP / 75 Posture / 18 dmg) holding 4.5-7.5 m spacing.
## 0.50 s narrow horizontal sight-cone telegraph + click before buckshot blast; reloads after 2 shots.

signal defeated(gold_drop: int, ammo_drop: int)
signal shot_fired(enemy: BreacherShotgun)
signal posture_broken(enemy: BreacherShotgun)

const SHEET_PATH: String = "res://assets/sprites/enemies/breacher_shotgun_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/breacher_shotgun_sheet_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0
const MIN_RANGE_M: float = 4.5
const MAX_RANGE_M: float = 7.5
const TELEGRAPH_SEC: float = 0.50
const RELOAD_SEC: float = 1.60
const SHOTS_PER_MAG: int = 2

@export var max_hp: int = 105
@export var max_posture: int = 75
@export var move_speed: float = 3.2
@export var shot_damage: int = 18
@export var aggro_range: float = 14.5
@export var gold_drop: int = 55
@export var ammo_drop: int = 6

var hp: int = 105
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null

var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.9
var _shots_left: int = SHOTS_PER_MAG
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _bars: EnemyBars = null
var _execute_label: Label3D = null
var _cone_mesh: MeshInstance3D = null
var _cone_mat: StandardMaterial3D = null
var _blast_flash: MeshInstance3D = null
var _flash_timer: float = 0.0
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
	_setup_cone_fx()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"breacher_shotgun", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)


func _setup_cone_fx() -> void:
	_cone_mat = StandardMaterial3D.new()
	_cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cone_mat.albedo_color = Color(1.0, 0.72, 0.22, 0.42)
	_cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cm := QuadMesh.new()
	cm.size = Vector2(7.2, 0.28)
	_cone_mesh = MeshInstance3D.new()
	_cone_mesh.name = "ShotgunSightCone"
	_cone_mesh.mesh = cm
	_cone_mesh.position = Vector3(float(_facing) * 4.1, 1.32, 0.14)
	_cone_mesh.material_override = _cone_mat
	_cone_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cone_mesh.visible = false
	add_child(_cone_mesh)

	var bm := QuadMesh.new()
	bm.size = Vector2(2.6, 2.2)
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color(1.0, 0.92, 0.74, 0.95)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(CombatTelegraphFX.TEX_EXPLOSION):
		bmat.albedo_texture = load(CombatTelegraphFX.TEX_EXPLOSION) as Texture2D
	_blast_flash = MeshInstance3D.new()
	_blast_flash.name = "BuckshotFlash"
	_blast_flash.mesh = bm
	_blast_flash.position = Vector3(float(_facing) * 1.9, 1.32, 0.16)
	_blast_flash.material_override = bmat
	_blast_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blast_flash.visible = false
	add_child(_blast_flash)

	_execute_label = CombatTelegraphFX.create_execute_label(2.58)
	add_child(_execute_label)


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
		add_cells.call(&"idle", anims["idle"]["frames"], 5.0, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 8.0, true)
	if anims.has("fire"):
		add_cells.call(&"fire", anims["fire"]["frames"], 12.0, false)
	if anims.has("reload"):
		add_cells.call(&"reload", anims["reload"]["frames"], 4.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _state == &"telegraph"


func is_staggered_executable() -> bool:
	return (not is_dead) and _state == &"stagger" and posture >= max_posture


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	CombatDirector.release_attack_token(self)
	if hp <= int(round(float(max_hp) * 0.40)):
		_die()
		return true
	var chunk: int = maxi(1, int(round(float(max_hp) * 0.40)))
	hp = maxi(1, hp - chunk)
	posture = 0
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 1.0
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.0
	_cone_mesh.visible = false
	_sync_bars()
	return true


func try_sword_deflect() -> bool:
	return false


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_cone_mesh.visible = false
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = maxf(stun_duration, 2.4)
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.8
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_sync_bars()
	posture_broken.emit(self)


func force_start_telegraph() -> void:
	if is_dead:
		return
	_state = &"telegraph"
	_state_timer = TELEGRAPH_SEC
	_cone_mesh.visible = true
	_cone_mesh.position.x = float(_facing) * 4.1
	sprite.play(&"idle")
	if _audio != null:
		_audio.play_event(&"windup")


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var final_dmg: int = dmg * 2 if posture >= max_posture else dmg
	hp = maxi(0, hp - final_dmg)
	# Punishing mid-reload builds extra posture.
	var bonus_p: int = int(round(float(posture_dmg) * (1.35 if _state == &"reload" else 1.0)))
	posture = mini(max_posture, posture + bonus_p)
	_hit_flash_timer = 0.08
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.0
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_cone_mesh.visible = false
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.4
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
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		_cone_mesh.visible = false
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.4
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
	_cone_mesh.visible = false
	_blast_flash.visible = false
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

	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_blast_flash.visible = false

	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _state == &"telegraph":
		var p: float = 0.5 + 0.5 * sin(_glint_phase * 28.0)
		sprite.modulate = Color(1.0, lerpf(0.75, 0.96, p), lerpf(0.45, 0.65, p), 1.0)
		_cone_mat.albedo_color = Color(1.0, lerpf(0.32, 0.78, p), 0.16, lerpf(0.28, 0.68, p))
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
	elif _state == &"reload":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_shots_left = SHOTS_PER_MAG
			_state = &"idle"
			_attack_cooldown = 0.55
			sprite.play(&"idle")
	elif _state == &"telegraph":
		velocity.x = _knockback_vx * 0.5
		if _player != null and is_instance_valid(_player):
			var dx_t: float = _player.global_position.x - global_position.x
			if _state_timer > 0.30 and absf(dx_t) > 0.45:
				_facing = 1 if dx_t > 0.0 else -1
		_cone_mesh.position.x = float(_facing) * 4.1
		if not CombatDirector.is_visible_in_camera(self, 13.5):
			_cone_mesh.visible = false
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = 0.6
		else:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_fire_buckshot()
	elif _state == &"fire_recover":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			CombatDirector.release_attack_token(self)
			if _shots_left <= 0:
				_state = &"reload"
				_state_timer = RELOAD_SEC
				sprite.play(&"reload")
				if _audio != null:
					_audio.play_event(&"reload")
			else:
				_state = &"idle"
				_attack_cooldown = DifficultyConfig.scale_recovery(self, 1.05)
				sprite.play(&"idle")
	else:
		_process_spacing_ai()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.88)
	move_and_slide()
	global_position.z = 0.0


func _fire_buckshot() -> void:
	_cone_mesh.visible = false
	_shots_left -= 1
	_state = &"fire_recover"
	_state_timer = 0.36
	_blast_flash.visible = true
	_blast_flash.position.x = float(_facing) * 2.6
	_flash_timer = 0.11
	_knockback_vx = -float(_facing) * 2.4
	sprite.play(&"fire")
	if _audio != null:
		_audio.play_event(&"attack")
	shot_fired.emit(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var in_cone: bool = (dx * float(_facing) >= -0.2) and absf(dx) <= 7.8
		if in_cone and absf(_player.global_position.y - global_position.y) <= 1.25:
			_player.apply_damage(shot_damage, "Tip: Dodge-roll through the Breacher's sight cone and rush him on reload.")


func _process_spacing_ai() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		if absf(dx) > 0.12:
			_facing = 1 if dx > 0.0 else -1
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			if dist >= 3.2 and dist <= 7.9 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
				force_start_telegraph()
				return
			var desired_vx: float = 0.0
			if dist < MIN_RANGE_M:
				desired_vx = -signf(dx) * move_speed
			elif dist > MAX_RANGE_M:
				desired_vx = signf(dx) * move_speed
			velocity.x = desired_vx + sep_vx + _knockback_vx
			sprite.play(&"walk" if absf(velocity.x) > 0.35 else &"idle")
			return
	velocity.x = sep_vx + _knockback_vx
	sprite.play(&"idle")
