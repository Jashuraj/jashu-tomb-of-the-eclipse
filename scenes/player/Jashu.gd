class_name JashuPlayer
extends CharacterBody3D
## 2.5D player controller locked to Z = 0.0 (Layer 1) and Z = -4.0 (Layer 2).

signal health_changed(current: int, max_val: int)
signal lucidity_changed(current: int, max_val: int)
signal gold_changed(amount: int)
signal shards_changed(current: int, total: int)
signal ammo_changed(mag: int, reserve: int, reloading: bool)
signal context_prompt_changed(text: String)
signal parry_triggered(perfect: bool)
signal gun_parry_fired(target_name: String)
signal wall_run_state_changed(active: bool)
signal lane_changed(lane_index: int, lane_z: float)
signal active_state_changed(state_name: StringName)
signal weapon_changed(weapon_name: String)
signal died(killer_tip: String)

const SPRITE_SHEET_PATH: String = "res://assets/sprites/player/jashu_sheet.png"
const SPRITE_META_PATH: String = "res://assets/sprites/player/jashu_sheet_meta.json"
const FALLBACK_SHEET_PATH: String = "res://assets/sprites/player/jashu_placeholder_sheet.png"
const FRAME_SIZE: int = 256
const TOTAL_SHARDS: int = 4
const TRACER_POOL_SIZE: int = 8

const MASK_WORLD: int = 1
const MASK_ENEMY_L1: int = 4
const MASK_ENEMY_L2: int = 8
const MASK_INTERACTABLES: int = 16
const MASK_WALL_RUN: int = 32

@export var tuning: TuningConfig = preload("res://resources/tuning_config.tres")

var hp: int = 100
var max_hp: int = 100
var lucidity: int = 100
var max_lucidity: int = 100
var gold: int = 0
var shards: int = 0
var stone_recall_energy: float = 0.0
var ammo_mag: int = 12
var ammo_reserve: int = 36
var melee_weapon_name: String = "Rusted Knife"
var has_sky_iron_dagger: bool = false
var _is_dead: bool = false
var _last_killer_tip: String = "Tip: Fire your pistol when a foe flashes red."

var active_lane: int = 0
var facing: int = 1
var current_state: StringName = &"idle"

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _wall_run_timer: float = 0.0
var _is_wall_running: bool = false
var _wall_run_cooldown: float = 0.0
var _wall_run_surface_available: bool = false
var _weight_shift_active: bool = false

var _dodge_timer: float = 0.0
var _dodge_cooldown: float = 0.0
var _iframe_timer: float = 0.0

var _lane_hop_timer: float = 0.0
var _lane_hop_start_z: float = 0.0
var _lane_hop_target_z: float = 0.0
var _lane_hop_pending_lane: int = 0
var _is_lane_hopping: bool = false
var _overlapping_portals: Array[Node] = []

var _slash_timer: float = 0.0
var _combo_step: int = 0
var _combo_reset_timer: float = 0.0

var _parry_timer: float = 0.0
var _parry_cooldown: float = 0.0

var _shoot_anim_timer: float = 0.0
var _hurt_anim_timer: float = 0.0
var _power_anim_timer: float = 0.0
var _power_anim_name: StringName = &"mind_cast"

var _fire_cooldown: float = 0.0
var _reload_timer: float = 0.0
var _is_reloading: bool = false

var _hit_flash_timer: float = 0.0
var _trauma: float = 0.0
var _aim_dir: Vector2 = Vector2.RIGHT
var _touch_aim_active: bool = false
var _touch_aim_dir: Vector2 = Vector2.RIGHT
var _context_prompt: String = ""
var _jump_held: bool = false
var _last_mouse_aim_world: Vector3 = Vector3.RIGHT

var _tracers: Array[MeshInstance3D] = []
var _tracer_timers: PackedFloat32Array = PackedFloat32Array()
var _tracer_cursor: int = 0

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var muzzle_marker: Marker3D = $MuzzleMarker
@onready var aim_line: MeshInstance3D = $AimLine


func _ready() -> void:
	add_to_group(&"player")
	if tuning == null:
		tuning = TuningConfig.new()
	max_hp = tuning.max_hp
	hp = max_hp
	max_lucidity = tuning.max_lucidity
	lucidity = max_lucidity
	ammo_mag = tuning.pistol_mag_size
	ammo_reserve = tuning.pistol_max_reserve
	active_lane = 0
	var z_pos: float = tuning.lane_front_z
	global_position.z = z_pos

	_configure_sprite()
	_configure_camera()
	_init_tracer_pool()
	_init_aim_line()
	emit_all_hud_signals()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	sprite.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	if ResourceLoader.exists(SPRITE_SHEET_PATH) and FileAccess.file_exists(SPRITE_META_PATH):
		var sheet: Texture2D = load(SPRITE_SHEET_PATH)
		sprite.sprite_frames = _build_packed_frames(sheet)
		sprite.play(&"idle")
	elif ResourceLoader.exists(FALLBACK_SHEET_PATH):
		var fb_sheet: Texture2D = load(FALLBACK_SHEET_PATH)
		sprite.sprite_frames = _build_placeholder_frames(fb_sheet)
		sprite.play(&"idle")
	else:
		push_warning("JashuPlayer: missing sprite sheets at '%s' and '%s'" % [SPRITE_SHEET_PATH, FALLBACK_SHEET_PATH])


func _build_packed_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var meta: Dictionary = {}
	var mf: FileAccess = FileAccess.open(SPRITE_META_PATH, FileAccess.READ)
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
	if anims.has("run"):
		add_cells.call(&"walk", anims["run"]["frames"], 8.0, true)
		add_cells.call(&"run", anims["run"]["frames"], 12.0, true)
	if anims.has("jump"):
		var j_frames: Array = anims["jump"]["frames"]
		if j_frames.size() >= 4:
			add_cells.call(&"jump", [j_frames[0], j_frames[1]], 10.0, false)
			add_cells.call(&"fall", [j_frames[2], j_frames[3]], 10.0, false)
			add_cells.call(&"lane_hop", [j_frames[1], j_frames[2]], 8.0, false)
	if anims.has("wall_run"):
		add_cells.call(&"wall_run", anims["wall_run"]["frames"], 11.0, true)
	if anims.has("dodge"):
		add_cells.call(&"dodge", anims["dodge"]["frames"], 12.0, false)
	if anims.has("shoot_aim"):
		add_cells.call(&"shoot_aim", anims["shoot_aim"]["frames"], 14.0, false)
	if anims.has("slash_combo"):
		var s_frames: Array = anims["slash_combo"]["frames"]
		add_cells.call(&"slash_combo", s_frames, 12.0, false)
		if s_frames.size() >= 6:
			add_cells.call(&"slash_1", [s_frames[0], s_frames[1]], 12.0, false)
			add_cells.call(&"slash_2", [s_frames[2], s_frames[3]], 12.0, false)
			add_cells.call(&"slash_3", [s_frames[4], s_frames[5]], 12.0, false)
	if anims.has("parry"):
		add_cells.call(&"parry", anims["parry"]["frames"], 10.0, false)
	if anims.has("stone_recall_kneel"):
		add_cells.call(&"stone_recall_kneel", anims["stone_recall_kneel"]["frames"], 6.0, false)
	if anims.has("mind_cast"):
		add_cells.call(&"mind_cast", anims["mind_cast"]["frames"], 6.0, false)
	if anims.has("hurt"):
		add_cells.call(&"hurt", anims["hurt"]["frames"], 10.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func _build_placeholder_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var mapping: Dictionary = {
		&"idle": Vector2i(0, 0),
		&"walk": Vector2i(1, 0),
		&"run": Vector2i(1, 0),
		&"jump": Vector2i(2, 0),
		&"fall": Vector2i(2, 0),
		&"wall_run": Vector2i(3, 0),
		&"dodge": Vector2i(0, 1),
		&"lane_hop": Vector2i(2, 0),
		&"slash": Vector2i(1, 1),
		&"parry": Vector2i(2, 1),
		&"shoot": Vector2i(3, 1),
	}
	for anim_name: StringName in mapping.keys():
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, 8.0)
		var cell: Vector2i = mapping[anim_name]
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(cell.x * FRAME_SIZE, cell.y * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
		sf.add_frame(anim_name, atlas)
	return sf


func _configure_camera() -> void:
	camera_rig.top_level = true
	camera.fov = tuning.camera_fov
	camera.rotation_degrees = Vector3(tuning.camera_pitch_degrees, 0.0, 0.0)
	camera_rig.global_position = Vector3(
		global_position.x + facing * tuning.camera_look_ahead_x,
		global_position.y + tuning.camera_y_offset,
		get_active_lane_z() + tuning.camera_z_offset
	)


func _init_tracer_pool() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.72, 0.25, 1.0)
	_tracer_timers.resize(TRACER_POOL_SIZE)
	for i: int in TRACER_POOL_SIZE:
		var m := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.0, 0.045, 0.045)
		m.mesh = box
		m.material_override = mat
		m.top_level = true
		m.visible = false
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_tracers.append(m)
		_tracer_timers[i] = 0.0


func _init_aim_line() -> void:
	if aim_line == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.62, 0.24, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 0.025, 0.025)
	aim_line.mesh = box
	aim_line.material_override = mat
	aim_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func emit_all_hud_signals() -> void:
	health_changed.emit(hp, max_hp)
	lucidity_changed.emit(lucidity, max_lucidity)
	gold_changed.emit(gold)
	shards_changed.emit(shards, TOTAL_SHARDS)
	ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)
	context_prompt_changed.emit(_context_prompt)
	lane_changed.emit(active_lane, get_active_lane_z())
	active_state_changed.emit(current_state)


func get_active_lane_z() -> float:
	return tuning.lane_front_z if active_lane == 0 else tuning.lane_back_z


func set_touch_aim_vector(dir: Vector2, active: bool) -> void:
	_touch_aim_active = active
	if active and dir.length_squared() > 0.04:
		_touch_aim_dir = dir.normalized()
		_aim_dir = _touch_aim_dir


func register_lane_portal(portal: Node) -> void:
	if not _overlapping_portals.has(portal):
		_overlapping_portals.append(portal)
	_refresh_context_prompt()


func unregister_lane_portal(portal: Node) -> void:
	_overlapping_portals.erase(portal)
	_refresh_context_prompt()


func apply_damage(amount: int, killer_tip: String = "") -> void:
	if _is_dead or _iframe_timer > 0.0 or amount <= 0:
		return
	if not killer_tip.is_empty():
		_last_killer_tip = killer_tip
	hp = clampi(hp - amount, 0, max_hp)
	_hit_flash_timer = tuning.hit_flash_duration
	add_trauma(0.45)
	health_changed.emit(hp, max_hp)
	if hp <= 0:
		_is_dead = true
		_set_state(&"death")
		GameManager.last_death_tip = _last_killer_tip
		died.emit(_last_killer_tip)
	else:
		_hurt_anim_timer = 0.24
		_set_state(&"hurt")


func heal(amount: int) -> void:
	if amount <= 0:
		return
	hp = clampi(hp + amount, 0, max_hp)
	health_changed.emit(hp, max_hp)


func add_ammo(reserve_delta: int) -> void:
	if reserve_delta == 0:
		return
	ammo_reserve = clampi(ammo_reserve + reserve_delta, 0, tuning.pistol_max_reserve)
	ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)


func unlock_sky_iron_dagger() -> void:
	has_sky_iron_dagger = true
	melee_weapon_name = "Sky-Iron Dagger"
	weapon_changed.emit(melee_weapon_name)


func respawn_at(pos: Vector3, new_hp: int, new_lucidity: int) -> void:
	_is_dead = false
	global_position = pos
	velocity = Vector3.ZERO
	active_lane = 1 if absf(pos.z - tuning.lane_back_z) < absf(pos.z - tuning.lane_front_z) else 0
	global_position.z = get_active_lane_z()
	hp = clampi(new_hp, 1, max_hp)
	lucidity = clampi(new_lucidity, 0, max_lucidity)
	_iframe_timer = 0.6
	_is_lane_hopping = false
	_end_wall_run()
	emit_all_hud_signals()


func set_external_prompt(text: String) -> void:
	_set_context_prompt(text)


func adjust_lucidity(delta_val: int) -> void:
	var next_val: int = clampi(lucidity + delta_val, 0, max_lucidity)
	if next_val == lucidity:
		return
	lucidity = next_val
	lucidity_changed.emit(lucidity, max_lucidity)


func add_gold(amount: int) -> void:
	if amount == 0:
		return
	gold = maxi(0, gold + amount)
	gold_changed.emit(gold)


func add_shard() -> void:
	shards = clampi(shards + 1, 0, TOTAL_SHARDS)
	shards_changed.emit(shards, TOTAL_SHARDS)


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func trigger_power_action() -> void:
	match GameManager.active_power:
		&"weight_shift":
			_weight_shift_active = not _weight_shift_active
			_power_anim_name = &"mind_cast"
			_power_anim_timer = 0.35
			_set_state(_power_anim_name)
			_set_context_prompt("WEIGHT SHIFT ACTIVE" if _weight_shift_active else "")
		&"self_blind":
			if lucidity >= tuning.self_blind_lucidity_cost:
				adjust_lucidity(-tuning.self_blind_lucidity_cost)
				_power_anim_name = &"mind_cast"
				_power_anim_timer = 0.35
				_set_state(_power_anim_name)
				_set_context_prompt("SELF-BLIND PULSE (-%d LUCIDITY)" % tuning.self_blind_lucidity_cost)
		&"stone_recall":
			_power_anim_name = &"stone_recall_kneel"
			_power_anim_timer = 0.40
			_set_state(_power_anim_name)
			_set_context_prompt("STONE RECALL PULSE (14m QUARTZ)")
		&"cold_weld":
			_power_anim_name = &"stone_recall_kneel"
			_power_anim_timer = 0.35
			_set_state(_power_anim_name)
			_set_context_prompt("COLD WELD READY (2m CONTACT)")


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed(&"slash"):
		request_slash()
	elif event.is_action_pressed(&"parry"):
		request_parry()
	elif event.is_action_pressed(&"shoot"):
		request_shoot()
	elif event.is_action_pressed(&"reload"):
		request_reload()
	elif event.is_action_pressed(&"dodge"):
		request_dodge()
	elif event.is_action_pressed(&"jump"):
		if Input.is_action_pressed(&"move_down") and not _overlapping_portals.is_empty():
			request_lane_hop()
		else:
			request_jump()
	elif event.is_action_released(&"jump"):
		_jump_held = false
	elif event.is_action_pressed(&"lane_hop"):
		request_lane_hop()
	elif event.is_action_pressed(&"power_activate"):
		trigger_power_action()
	elif event.is_action_pressed(&"power_cycle"):
		GameManager.cycle_power()
	elif event.is_action_pressed(&"power_1"):
		GameManager.set_active_power(&"stone_recall")
	elif event.is_action_pressed(&"power_2"):
		GameManager.set_active_power(&"weight_shift")
	elif event.is_action_pressed(&"power_3"):
		GameManager.set_active_power(&"self_blind")
	elif event.is_action_pressed(&"power_4"):
		GameManager.set_active_power(&"cold_weld")


func request_jump() -> void:
	_jump_held = true
	_jump_buffer_timer = tuning.jump_buffer


func release_jump() -> void:
	_jump_held = false


func request_dodge() -> void:
	if _is_lane_hopping or _dodge_timer > 0.0 or _dodge_cooldown > 0.0:
		return
	_end_wall_run()
	_dodge_timer = tuning.dodge_duration
	_iframe_timer = tuning.dodge_iframes
	_dodge_cooldown = tuning.dodge_duration + tuning.dodge_cooldown
	velocity.x = float(facing) * tuning.dodge_speed
	velocity.y = minf(velocity.y, 0.0)
	_set_state(&"dodge")


func request_slash() -> void:
	if _is_lane_hopping or _dodge_timer > 0.0:
		return
	if _combo_reset_timer > 0.0:
		_combo_step = (_combo_step % 3) + 1
	else:
		_combo_step = 1
	_combo_reset_timer = tuning.slash_combo_reset
	_slash_timer = tuning.slash_duration
	_set_state(StringName("slash_%d" % _combo_step))
	_perform_slash_hit()


func request_parry() -> void:
	if _is_lane_hopping or _parry_cooldown > 0.0:
		return
	_parry_timer = tuning.parry_window
	_parry_cooldown = tuning.parry_window + tuning.parry_cooldown
	_set_state(&"parry")
	_check_parry_deflect()


func request_shoot() -> void:
	if _is_reloading or _fire_cooldown > 0.0:
		return
	if ammo_mag <= 0:
		request_reload()
		return
	ammo_mag -= 1
	_fire_cooldown = tuning.pistol_fire_interval
	_shoot_anim_timer = 0.28
	_set_state(&"shoot_aim")
	ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)
	_fire_pistol_ray()
	if ammo_mag == 0 and ammo_reserve > 0:
		request_reload()


func request_reload() -> void:
	if _is_reloading or ammo_mag >= tuning.pistol_mag_size or ammo_reserve <= 0:
		return
	_is_reloading = true
	_reload_timer = tuning.pistol_reload_duration
	ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)


func request_lane_hop() -> void:
	if _is_lane_hopping or _overlapping_portals.is_empty():
		return
	var target_lane: int = 1 if active_lane == 0 else 0
	var target_z: float = tuning.lane_front_z if target_lane == 0 else tuning.lane_back_z
	if not _is_lane_destination_clear(target_z):
		_set_context_prompt("LANE BLOCKED")
		return
	_end_wall_run()
	_is_lane_hopping = true
	_lane_hop_timer = 0.0
	_lane_hop_start_z = global_position.z
	_lane_hop_target_z = target_z
	_lane_hop_pending_lane = target_lane
	velocity.x = 0.0
	_set_state(&"lane_hop")


func _is_lane_destination_clear(target_z: float) -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var from := Vector3(global_position.x, global_position.y + 0.9, global_position.z)
	var to := Vector3(global_position.x, global_position.y + 0.9, target_z)
	var query := PhysicsRayQueryParameters3D.create(from, to, MASK_WORLD)
	query.exclude = [get_rid()]
	return space.intersect_ray(query).is_empty()


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	_update_aim_direction()
	_update_tracers(delta)

	if _is_dead:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y = maxf(velocity.y - tuning.gravity * delta, -tuning.max_fall_speed)
		move_and_slide()
		global_position.z = get_active_lane_z()
		_set_state(&"death")
		_update_camera(delta)
		return

	if _is_lane_hopping:
		_process_lane_hop(delta)
		_update_camera(delta)
		return

	if is_on_floor():
		_coyote_timer = tuning.coyote_time
		if _is_wall_running:
			_end_wall_run()
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var input_axis: float = Input.get_axis(&"move_left", &"move_right")
	if absf(input_axis) > 0.08:
		facing = 1 if input_axis > 0.0 else -1
	sprite.flip_h = facing < 0

	_wall_run_surface_available = _detect_wall_run_panel()

	if _dodge_timer > 0.0:
		velocity.y = maxf(velocity.y - tuning.gravity * delta, -tuning.max_fall_speed)
	else:
		_process_horizontal_and_wall_run(delta, input_axis)
		_process_jump_and_gravity(delta)

	if _parry_timer > 0.0:
		_check_parry_deflect()

	var pre_vel_y: float = velocity.y
	move_and_slide()
	if pre_vel_y > 0.0 and is_on_ceiling():
		_apply_ceiling_corner_nudge()

	# Strictly enforce active Z-plane lock outside lane hops.
	global_position.z = get_active_lane_z()

	_update_animation_state(input_axis)
	_refresh_context_prompt()
	_update_camera(delta)
	_update_aim_line_visual()


func _tick_timers(delta: float) -> void:
	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	_wall_run_cooldown = maxf(0.0, _wall_run_cooldown - delta)
	_dodge_timer = maxf(0.0, _dodge_timer - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_iframe_timer = maxf(0.0, _iframe_timer - delta)
	_slash_timer = maxf(0.0, _slash_timer - delta)
	_combo_reset_timer = maxf(0.0, _combo_reset_timer - delta)
	_parry_timer = maxf(0.0, _parry_timer - delta)
	_parry_cooldown = maxf(0.0, _parry_cooldown - delta)
	_shoot_anim_timer = maxf(0.0, _shoot_anim_timer - delta)
	_hurt_anim_timer = maxf(0.0, _hurt_anim_timer - delta)
	_power_anim_timer = maxf(0.0, _power_anim_timer - delta)
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	_trauma = maxf(0.0, _trauma - delta / maxf(tuning.shake_decay_duration, 0.05))

	if _is_reloading:
		_reload_timer -= delta
		if _reload_timer <= 0.0:
			var needed: int = tuning.pistol_mag_size - ammo_mag
			var loaded: int = mini(needed, ammo_reserve)
			ammo_mag += loaded
			ammo_reserve -= loaded
			_is_reloading = false
			ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)

	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		sprite.modulate = Color(1.0, 0.45, 0.45, 1.0)
	elif _parry_timer > 0.0:
		sprite.modulate = Color(0.75, 1.0, 1.0, 1.0)
	else:
		sprite.modulate = Color.WHITE


func _process_lane_hop(delta: float) -> void:
	_lane_hop_timer += delta
	var t: float = clampf(_lane_hop_timer / maxf(tuning.lane_hop_duration, 0.05), 0.0, 1.0)
	global_position.z = lerpf(_lane_hop_start_z, _lane_hop_target_z, t)
	if t >= 1.0:
		active_lane = _lane_hop_pending_lane
		global_position.z = get_active_lane_z()
		_is_lane_hopping = false
		lane_changed.emit(active_lane, get_active_lane_z())
		_refresh_context_prompt()


func _detect_wall_run_panel() -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin := Vector3(global_position.x, global_position.y + 1.0, global_position.z + 0.2)
	var target := Vector3(global_position.x, global_position.y + 1.0, global_position.z - 1.5)
	var query := PhysicsRayQueryParameters3D.create(origin, target, MASK_WALL_RUN)
	query.exclude = [get_rid()]
	return not space.intersect_ray(query).is_empty()


func _process_horizontal_and_wall_run(delta: float, input_axis: float) -> void:
	var wants_wall_run: bool = (
		not is_on_floor()
		and _wall_run_surface_available
		and absf(input_axis) > 0.2
		and _wall_run_cooldown <= 0.0
	)
	if wants_wall_run and not _is_wall_running:
		_is_wall_running = true
		_wall_run_timer = (
			tuning.wall_run_duration_weight_shift
			if _weight_shift_active
			else tuning.wall_run_duration_base
		)
		velocity.y = maxf(velocity.y, 0.5)
		wall_run_state_changed.emit(true)
	elif _is_wall_running:
		_wall_run_timer -= delta
		if not _wall_run_surface_available or absf(input_axis) < 0.15 or _wall_run_timer <= 0.0:
			_end_wall_run()

	if _is_wall_running:
		velocity.x = signf(input_axis) * tuning.wall_run_speed
		return

	var target_speed: float = 0.0
	if absf(input_axis) > 0.05:
		var speed_cap: float = tuning.sprint_speed if absf(input_axis) >= 0.65 else tuning.walk_speed
		target_speed = input_axis * speed_cap
	var accel: float = tuning.ground_accel if is_on_floor() else tuning.air_accel
	var decel: float = tuning.ground_decel if is_on_floor() else tuning.air_decel
	var rate: float = accel if absf(target_speed) > absf(velocity.x) else decel
	velocity.x = move_toward(velocity.x, target_speed, rate * delta)


func _end_wall_run() -> void:
	if not _is_wall_running:
		return
	_is_wall_running = false
	_wall_run_cooldown = 0.18
	wall_run_state_changed.emit(false)


func _process_jump_and_gravity(delta: float) -> void:
	var jump_vel: float = sqrt(2.0 * tuning.gravity * tuning.jump_height)
	if _jump_buffer_timer > 0.0:
		if _coyote_timer > 0.0:
			velocity.y = jump_vel
			_coyote_timer = 0.0
			_jump_buffer_timer = 0.0
		elif _is_wall_running:
			velocity.y = tuning.wall_kick_up_speed
			velocity.x = float(facing) * tuning.wall_kick_away_speed
			_end_wall_run()
			_jump_buffer_timer = 0.0
		elif is_on_wall():
			var n: Vector3 = get_wall_normal()
			var away_x: float = signf(n.x) if absf(n.x) > 0.1 else float(-facing)
			velocity.y = tuning.wall_kick_up_speed
			velocity.x = away_x * tuning.wall_kick_away_speed
			facing = 1 if away_x > 0.0 else -1
			_jump_buffer_timer = 0.0

	if not is_on_floor():
		var g_scale: float = 1.0
		if _is_wall_running:
			g_scale = tuning.wall_run_gravity_scale
		elif absf(velocity.y) <= tuning.apex_velocity_threshold:
			g_scale = tuning.apex_gravity_scale
		elif velocity.y > 0.0 and not _jump_held:
			g_scale = tuning.release_gravity_scale
		velocity.y = maxf(velocity.y - tuning.gravity * g_scale * delta, -tuning.max_fall_speed)


func _apply_ceiling_corner_nudge() -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var top_y: float = global_position.y + 1.92
	var hit_center: bool = not space.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			Vector3(global_position.x, top_y - 0.12, global_position.z),
			Vector3(global_position.x, top_y + 0.14, global_position.z),
			MASK_WORLD
		)
	).is_empty()
	if not hit_center:
		return
	var d: float = tuning.corner_nudge_distance
	var left_clear: bool = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			Vector3(global_position.x - d, top_y - 0.12, global_position.z),
			Vector3(global_position.x - d, top_y + 0.14, global_position.z),
			MASK_WORLD
		)
	).is_empty()
	var right_clear: bool = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			Vector3(global_position.x + d, top_y - 0.12, global_position.z),
			Vector3(global_position.x + d, top_y + 0.14, global_position.z),
			MASK_WORLD
		)
	).is_empty()
	if left_clear and not right_clear:
		global_position.x -= d
	elif right_clear and not left_clear:
		global_position.x += d


func _update_aim_direction() -> void:
	if _touch_aim_active:
		_aim_dir = _touch_aim_dir
		return
	var rx: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var stick := Vector2(rx, -ry)
	if stick.length() > 0.25:
		_aim_dir = stick.normalized()
		return
	if camera != null:
		var mpos: Vector2 = get_viewport().get_mouse_position()
		var ray_origin: Vector3 = camera.project_ray_origin(mpos)
		var ray_dir: Vector3 = camera.project_ray_normal(mpos)
		if absf(ray_dir.z) > 0.0001:
			var plane_z: float = get_active_lane_z()
			var t: float = (plane_z - ray_origin.z) / ray_dir.z
			if t > 0.0:
				_last_mouse_aim_world = ray_origin + ray_dir * t
				var delta_v: Vector3 = _last_mouse_aim_world - muzzle_marker.global_position
				var v2 := Vector2(delta_v.x, delta_v.y)
				if v2.length_squared() > 0.01:
					_aim_dir = v2.normalized()


func _perform_slash_hit() -> void:
	var dmg: int = tuning.slash_damage_1
	var posture: int = tuning.slash_posture_1
	if _combo_step == 2:
		dmg = tuning.slash_damage_2
		posture = tuning.slash_posture_2
	elif _combo_step == 3:
		dmg = tuning.slash_damage_3
		posture = tuning.slash_posture_3
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 1.0, 0.0)
	var target: Vector3 = origin + Vector3(float(facing) * tuning.slash_reach, 0.0, 0.0)
	var query := PhysicsRayQueryParameters3D.create(
		origin, target, MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
	)
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method(&"take_melee_hit"):
			collider.call(&"take_melee_hit", dmg, posture)
		add_trauma(0.22 if _combo_step == 3 else 0.12)
		if _combo_step == 3:
			GameManager.trigger_hit_stop(tuning.hit_stop_heavy)


func _check_parry_deflect() -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 1.0, 0.0)
	var target: Vector3 = origin + Vector3(float(facing) * (tuning.slash_reach + 0.35), 0.0, 0.0)
	var query := PhysicsRayQueryParameters3D.create(
		origin, target, MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
	)
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.get("collider")
	if collider != null and collider.has_method(&"try_sword_deflect"):
		if bool(collider.call(&"try_sword_deflect")):
			stone_recall_energy = minf(100.0, stone_recall_energy + tuning.parry_stone_recall_refill)
			adjust_lucidity(tuning.parry_lucidity_finisher)
			add_trauma(0.32)
			parry_triggered.emit(true)
			GameManager.trigger_hit_stop(tuning.hit_stop_heavy)


func _fire_pistol_ray() -> void:
	var start: Vector3 = muzzle_marker.global_position
	var end_plane: Vector3 = start + Vector3(_aim_dir.x, _aim_dir.y, 0.0) * tuning.pistol_range
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var hit: Dictionary = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			start, end_plane, MASK_WORLD | MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
		)
	)
	var tracer_end: Vector3 = end_plane
	if hit.is_empty() and camera != null and not _touch_aim_active:
		# Snap-aim check into Layer 2 background lane using camera ray.
		var mpos: Vector2 = get_viewport().get_mouse_position()
		var c_orig: Vector3 = camera.project_ray_origin(mpos)
		var c_end: Vector3 = c_orig + camera.project_ray_normal(mpos) * 40.0
		var bg_hit: Dictionary = space.intersect_ray(
			PhysicsRayQueryParameters3D.create(c_orig, c_end, MASK_ENEMY_L2 | MASK_INTERACTABLES)
		)
		if not bg_hit.is_empty():
			hit = bg_hit
	if not hit.is_empty():
		tracer_end = hit.get("position", end_plane)
		var collider: Object = hit.get("collider")
		if collider != null:
			if collider.has_method(&"is_red_unblockable_active") and bool(collider.call(&"is_red_unblockable_active")):
				if collider.has_method(&"apply_gun_parry"):
					collider.call(&"apply_gun_parry", tuning.gun_parry_stun_duration)
				gun_parry_fired.emit(str(collider.name))
				add_trauma(0.40)
				GameManager.trigger_hit_stop(tuning.hit_stop_finisher)
			elif collider.has_method(&"take_bullet_hit"):
				var is_head: bool = (hit.get("position", start) as Vector3).y > (collider as Node3D).global_position.y + 1.45
				var dmg: int = tuning.pistol_damage_headshot if is_head else tuning.pistol_damage_body
				collider.call(&"take_bullet_hit", dmg, is_head)
	_spawn_tracer(start, tracer_end)
	add_trauma(0.10)


func _spawn_tracer(from_pos: Vector3, to_pos: Vector3) -> void:
	var idx: int = _tracer_cursor
	_tracer_cursor = (_tracer_cursor + 1) % TRACER_POOL_SIZE
	var mesh_node: MeshInstance3D = _tracers[idx]
	var diff: Vector3 = to_pos - from_pos
	var dist: float = maxf(diff.length(), 0.25)
	mesh_node.global_position = from_pos + diff * 0.5
	mesh_node.scale = Vector3(dist, 1.0, 1.0)
	if absf(diff.z) < 0.01:
		mesh_node.rotation = Vector3(0.0, 0.0, atan2(diff.y, diff.x))
	else:
		mesh_node.look_at(to_pos, Vector3.UP)
		mesh_node.rotate_object_local(Vector3.UP, PI * 0.5)
	mesh_node.visible = true
	_tracer_timers[idx] = 0.07


func _update_tracers(delta: float) -> void:
	for i: int in TRACER_POOL_SIZE:
		if _tracer_timers[i] > 0.0:
			_tracer_timers[i] -= delta
			if _tracer_timers[i] <= 0.0:
				_tracers[i].visible = false


func _update_aim_line_visual() -> void:
	if aim_line == null:
		return
	aim_line.position = Vector3(0.0, 1.15, 0.05) + Vector3(_aim_dir.x, _aim_dir.y, 0.0) * 0.95
	aim_line.rotation = Vector3(0.0, 0.0, atan2(_aim_dir.y, _aim_dir.x))


func _update_camera(delta: float) -> void:
	var target_z: float = get_active_lane_z() + (
		tuning.camera_wall_run_z_offset if _is_wall_running else tuning.camera_z_offset
	)
	var target_pos := Vector3(
		global_position.x + float(facing) * tuning.camera_look_ahead_x,
		global_position.y + tuning.camera_y_offset,
		target_z
	)
	var w: float = clampf(tuning.camera_damp_weight * delta, 0.0, 1.0)
	camera_rig.global_position = camera_rig.global_position.lerp(target_pos, w)
	var shake: float = _trauma * _trauma * tuning.shake_max_offset
	if shake > 0.001:
		var t_ms: float = float(Time.get_ticks_msec()) * 0.045
		camera.h_offset = sin(t_ms * 1.7) * shake
		camera.v_offset = cos(t_ms * 2.3) * shake
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func _update_animation_state(input_axis: float) -> void:
	if _is_dead:
		_set_state(&"death")
	elif _hurt_anim_timer > 0.0:
		_set_state(&"hurt")
	elif _dodge_timer > 0.0:
		_set_state(&"dodge")
	elif _parry_timer > 0.0:
		_set_state(&"parry")
	elif _slash_timer > 0.0:
		_set_state(StringName("slash_%d" % clampi(_combo_step, 1, 3)))
	elif _shoot_anim_timer > 0.0:
		_set_state(&"shoot_aim")
	elif _power_anim_timer > 0.0:
		_set_state(_power_anim_name)
	elif _is_wall_running:
		_set_state(&"wall_run")
	elif not is_on_floor():
		_set_state(&"jump" if velocity.y > 0.0 else &"fall")
	elif absf(input_axis) > 0.08:
		_set_state(&"run" if absf(input_axis) >= 0.65 else &"walk")
	else:
		_set_state(&"idle")


func _set_state(next_state: StringName) -> void:
	if current_state == next_state:
		return
	current_state = next_state
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(next_state):
		sprite.play(next_state)
	active_state_changed.emit(current_state)


func _refresh_context_prompt() -> void:
	var next_prompt: String = ""
	if _is_wall_running:
		next_prompt = "WALL-RUNNING • TAP [JUMP] TO LEAP"
	elif not _overlapping_portals.is_empty():
		var dest_label: String = "LAYER 2 (BACK)" if active_lane == 0 else "LAYER 1 (FRONT)"
		next_prompt = "LANE PORTAL • [V / S+SPACE] TO %s" % dest_label
	elif _wall_run_surface_available and not is_on_floor():
		next_prompt = "MOVE INTO WALL TO WALL-RUN"
	_set_context_prompt(next_prompt)


func _set_context_prompt(text: String) -> void:
	if _context_prompt == text:
		return
	_context_prompt = text
	context_prompt_changed.emit(_context_prompt)
