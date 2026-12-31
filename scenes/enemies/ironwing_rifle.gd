class_name IronWingRifle
extends CharacterBody3D
## Layer 2 background sniper (40 HP / 30 Posture / 16 dmg) with 0.6 s solid red laser telegraph.

signal defeated(gold_drop: int, ammo_drop: int)
signal laser_locked(enemy: IronWingRifle)
signal shot_fired(enemy: IronWingRifle)

const SHEET_PATH: String = "res://assets/sprites/enemies/ironwing_rifle_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/ironwing_rifle_sheet_meta.json"
const FRAME_SIZE: int = 256
const AMBER_SWEEP_SEC: float = 0.75
const CRIMSON_LOCK_SEC: float = 0.30
const LASER_LOCK_DURATION: float = 1.05
const BOOT_BASELINE_OFFSET_Y: float = 0.064

@export var max_hp: int = 68
@export var max_posture: int = 40
@export var move_speed: float = 3.5
@export var shot_damage: int = 16
@export var aggro_range: float = 22.0
@export var fire_cooldown_sec: float = 2.4
@export var gold_drop: int = 40
@export var ammo_drop: int = 6

var hp: int = 68
var posture: int = 0
var is_dead: bool = false
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _lock_timer: float = 0.0
var _cooldown_timer: float = 0.9
var _hit_flash_timer: float = 0.0
var _laser_mat: StandardMaterial3D
var _bullet_tracer: MeshInstance3D = null
var _muzzle_flash: Node3D = null
var _tracer_timer: float = 0.0
var _crimson_ping_played: bool = false
var _bars: EnemyBars = null
var _stagger_timer: float = 0.0
var _audio: EnemyAudioComponent = null
var _aggro_audio_played: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var laser_beam: MeshInstance3D = $LaserBeam


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 8
	collision_mask = 1
	hp = max_hp
	global_position.z = -4.0
	_configure_sprite()
	_configure_laser()
	_setup_overhead_bars()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"ironwing_rifle", false)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	call_deferred("_snap_to_ground")


func _snap_to_ground() -> void:
	if not is_inside_tree():
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 0.85, 0.0)
	var dest: Vector3 = global_position + Vector3(0.0, -5.0, 0.0)
	var q := PhysicsRayQueryParameters3D.create(origin, dest, 1)
	q.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var hit_y: float = (hit.get("position", global_position) as Vector3).y
		global_position.y = hit_y - BOOT_BASELINE_OFFSET_Y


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
	var damaged: bool = (hp < max_hp) or (posture > 0) or (_stagger_timer > 0.0)
	_bars.visible = in_aggro or damaged
	_bars.update_bars(
		float(hp) / float(maxi(1, max_hp)),
		float(posture) / float(maxi(1, max_posture)),
		posture >= max_posture or _stagger_timer > 0.0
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
		push_warning("IronWingRifle: missing metadata at '%s'" % [META_PATH])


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

	if anims.has("idle_cover"):
		add_cells.call(&"idle", anims["idle_cover"]["frames"], 4.0, true)
		add_cells.call(&"idle_cover", anims["idle_cover"]["frames"], 4.0, true)
	if anims.has("aim"):
		add_cells.call(&"aim", anims["aim"]["frames"], 6.0, false)
	if anims.has("fire"):
		add_cells.call(&"fire", anims["fire"]["frames"], 12.0, false)
	if anims.has("hurt"):
		add_cells.call(&"hurt", anims["hurt"]["frames"], 10.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func _configure_laser() -> void:
	_laser_mat = CombatTelegraphFX.create_laser_material(Color(1.0, 0.72, 0.22, 0.86))
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 0.055)
	laser_beam.mesh = quad
	laser_beam.material_override = _laser_mat
	laser_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	laser_beam.top_level = true
	laser_beam.visible = false
	var cross_beam := MeshInstance3D.new()
	cross_beam.name = "LaserCrossRibbon"
	cross_beam.mesh = quad
	cross_beam.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	cross_beam.material_override = _laser_mat
	cross_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	laser_beam.add_child(cross_beam)

	_bullet_tracer = MeshInstance3D.new()
	_bullet_tracer.name = "SniperBulletTracer"
	var tq := QuadMesh.new()
	tq.size = Vector2(1.0, 0.036)
	_bullet_tracer.mesh = tq
	var tm := StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED
	tm.albedo_color = Color(1.0, 0.90, 0.48, 0.98)
	_bullet_tracer.material_override = tm
	_bullet_tracer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bullet_tracer.top_level = true
	_bullet_tracer.visible = false
	add_child(_bullet_tracer)

	_muzzle_flash = CombatTelegraphFX.create_glint_star("SniperMuzzleFlash", Color(1.0, 0.84, 0.36, 1.0), 0.72)
	_muzzle_flash.top_level = true
	_muzzle_flash.visible = false
	add_child(_muzzle_flash)


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return false


func is_laser_locking() -> bool:
	return not is_dead and _state == &"locking"


func get_lock_duration() -> float:
	return LASER_LOCK_DURATION


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.08
	if hp <= 0:
		_die()
		return
	_stagger_timer = 1.6 if posture >= max_posture else 0.25
	sprite.play(&"hurt")
	if _audio != null:
		_audio.play_event(&"hurt")
	_sync_bars()


func execute_finisher() -> void:
	if is_dead:
		return
	hp = 0
	_die()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 10)
	_hit_flash_timer = 0.08
	if hp <= 0:
		_die()
		return
	_stagger_timer = 0.22
	sprite.play(&"hurt")
	if _audio != null:
		_audio.play_event(&"hurt")
	_sync_bars()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	collision_layer = 0
	collision_mask = 0
	laser_beam.visible = false
	if _bullet_tracer != null:
		_bullet_tracer.visible = false
	if _muzzle_flash != null:
		_muzzle_flash.visible = false
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	_sync_bars()
	_snap_to_ground()
	sprite.play(&"death")
	if _audio != null:
		_audio.play_event(&"death")
	defeated.emit(gold_drop, ammo_drop)


func _is_visible_to_camera() -> bool:
	return CombatDirector.is_visible_in_camera(self, 13.5)


func _physics_process(delta: float) -> void:
	if _tracer_timer > 0.0:
		_tracer_timer = maxf(0.0, _tracer_timer - delta)
		if _tracer_timer <= 0.0:
			if _bullet_tracer != null:
				_bullet_tracer.visible = false
			if _muzzle_flash != null:
				_muzzle_flash.visible = false
	if is_dead:
		return
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	sprite.modulate = Color.WHITE if _hit_flash_timer <= 0.0 else Color(2.4, 2.4, 2.4, 1.0)
	_cooldown_timer = maxf(0.0, _cooldown_timer - delta)
	if _stagger_timer > 0.0:
		_stagger_timer = maxf(0.0, _stagger_timer - delta)
		laser_beam.visible = false
		_crimson_ping_played = false
		_state = &"idle"
		return

	if _player == null or not is_instance_valid(_player):
		laser_beam.visible = false
		return

	var dist_sq: float = global_position.distance_squared_to(_player.global_position)
	var dx: float = _player.global_position.x - global_position.x
	sprite.flip_h = dx < 0.0
	var on_screen: bool = _is_visible_to_camera()
	_sync_bars()

	if not on_screen:
		if _state == &"locking":
			_state = &"idle"
			_lock_timer = 0.0
			_crimson_ping_played = false
			sprite.play(&"idle")
		laser_beam.visible = false
		return

	if _state == &"locking":
		_lock_timer += delta
		var in_crimson: bool = _lock_timer >= AMBER_SWEEP_SEC
		if in_crimson and not _crimson_ping_played:
			_crimson_ping_played = true
			if _audio != null:
				_audio.play_event(&"windup")
		_update_laser(in_crimson)
		if _lock_timer >= LASER_LOCK_DURATION:
			_fire_shot()
	elif PopIntel.has_engaged(self, _player, -1 if sprite.flip_h else 1, aggro_range) and _cooldown_timer <= 0.0:  # PoP perception gate
		if not _aggro_audio_played and _audio != null:
			_aggro_audio_played = true
			_audio.play_event(&"aggro")
		_state = &"locking"
		_lock_timer = 0.0
		_crimson_ping_played = false
		sprite.play(&"aim")
		_update_laser(false)
		laser_locked.emit(self)
	else:
		laser_beam.visible = false


func _get_barrel_origin() -> Vector3:
	var dir_x: float = -0.58 if sprite.flip_h else 0.58
	return global_position + Vector3(dir_x, 1.32, 0.14)


func _update_laser(solid_crimson: bool) -> void:
	var start: Vector3 = _get_barrel_origin()
	var end_pos: Vector3 = _player.global_position + Vector3(0.0, 1.15, 0.0)
	var diff: Vector3 = end_pos - start
	var dist: float = maxf(diff.length(), 0.5)
	laser_beam.global_position = start + diff * 0.5
	laser_beam.scale = Vector3(dist, 1.45 if solid_crimson else 0.85, 1.0)
	laser_beam.look_at(end_pos, Vector3.UP)
	laser_beam.rotate_object_local(Vector3.UP, PI * 0.5)
	_laser_mat.albedo_color = Color(1.0, 0.08, 0.08, 0.96) if solid_crimson else Color(1.0, 0.72, 0.22, 0.62)
	laser_beam.visible = true


func _fire_shot() -> void:
	_state = &"idle"
	_cooldown_timer = fire_cooldown_sec
	_crimson_ping_played = false
	laser_beam.visible = false
	if not _is_visible_to_camera():
		return
	sprite.play(&"fire")
	if _audio != null:
		_audio.play_event(&"attack")
	shot_fired.emit(self)
	if _player != null and is_instance_valid(_player):
		var start: Vector3 = _get_barrel_origin()
		var end_pos: Vector3 = _player.global_position + Vector3(0.0, 1.15, 0.0)
		if _muzzle_flash != null:
			_muzzle_flash.global_position = start
			_muzzle_flash.visible = true
		if _bullet_tracer != null:
			var diff: Vector3 = end_pos - start
			_bullet_tracer.global_position = start + diff * 0.5
			_bullet_tracer.scale = Vector3(maxf(diff.length(), 0.5), 1.0, 1.0)
			_bullet_tracer.look_at(end_pos, Vector3.UP)
			_bullet_tracer.rotate_object_local(Vector3.UP, PI * 0.5)
			_bullet_tracer.visible = true
			_tracer_timer = 0.09
		var dist_sq: float = global_position.distance_squared_to(_player.global_position)
		if dist_sq <= (aggro_range + 2.0) * (aggro_range + 2.0):
			var sp_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var los_q := PhysicsRayQueryParameters3D.create(start, end_pos, 1)
			los_q.exclude = [get_rid()]
			if sp_state == null or sp_state.intersect_ray(los_q).is_empty():
				_player.apply_damage(shot_damage, "Tip: Dodge-roll or aim into the background lane against red lasers.")
