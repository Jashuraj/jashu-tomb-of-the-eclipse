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
signal finisher_executed(target_name: String)
signal wall_run_state_changed(active: bool)
signal ledge_state_changed(state_name: StringName, active: bool)
signal lane_changed(lane_index: int, lane_z: float)
signal active_state_changed(state_name: StringName)
signal weapon_changed(weapon_name: String)
signal died(killer_tip: String)
signal reticle_updated(screen_pos: Vector2, is_visible: bool, locked: bool, is_bg: bool, is_red: bool)
signal stone_recall_requested(zone: Node)
signal mind_lie_broken_changed(total_broken: int)
signal weight_shift_changed(active: bool, stamina: float, max_stamina: float)

const SPRITE_SHEET_PATH: String = "res://assets/sprites/player/jashu_sheet.png"
const SPRITE_META_PATH: String = "res://assets/sprites/player/jashu_sheet_meta.json"
const LEDGE_ADDON_SHEET_PATH: String = "res://assets/sprites/player/jashu_ledge_addon_sheet.png"
const LEDGE_ADDON_META_PATH: String = "res://assets/sprites/player/jashu_ledge_addon_meta.json"
const FALLBACK_SHEET_PATH: String = "res://assets/sprites/player/jashu_placeholder_sheet.png"
const FRAME_SIZE: int = 256
const TOTAL_SHARDS: int = 4
const TRACER_POOL_SIZE: int = 8
const SPARK_POOL_SIZE: int = 8
const DUST_POOL_SIZE: int = 6
const AFTERIMAGE_POOL_SIZE: int = 3
const AFTERIMAGE_DURATION: float = 0.20
const BASE_SPRITE_Y: float = 0.96
const BOOT_BASELINE_OFFSET_Y: float = 0.064
const ANIM_VISUAL_SCALE_NORM: Dictionary = {
	&"idle": 1.00,
	&"walk": 1.00,
	&"run": 1.00,
	&"jump": 0.98,
	&"fall": 0.92,
	&"lane_hop": 0.95,
	&"wall_run": 1.00,
	&"dodge": 0.93,
	&"slash_1": 1.00,
	&"slash_2": 1.00,
	&"slash_3": 1.00,
	&"slash_combo": 1.00,
	&"shoot_aim": 1.00,
	&"parry": 1.00,
	&"hurt": 1.00,
	&"stone_recall_kneel": 0.95,
	&"mind_cast": 0.96,
	&"death": 0.92,
	&"ledge_grab": 1.00,
	&"ledge_hang": 1.00,
	&"ledge_shimmy_left": 1.00,
	&"ledge_shimmy_right": 1.00,
	&"ledge_pull_up": 1.00,
	&"ledge_drop": 1.00,
	&"ledge_corner_transfer": 1.00,
}
const AIM_SNAP_SCREEN_PX: float = 120.0
const AUTO_TARGET_BG_RANGE: float = 22.0
const POINT_BLANK_RANGE: float = 1.6

const MASK_WORLD: int = 1
const MASK_ENEMY_L1: int = 4
const MASK_ENEMY_L2: int = 8
const MASK_INTERACTABLES: int = 16
const MASK_WALL_RUN: int = 32
const LEDGE_SHIMMY_SPEED: float = 2.4
const LEDGE_MANTLE_DURATION: float = 0.26
const LEDGE_REGRAB_COOLDOWN: float = 0.38
const LEDGE_GRAB_SETTLE_TIME: float = 0.08
const CHAIN_REGRAB_COOLDOWN: float = 0.45

@export var tuning: TuningConfig = preload("res://resources/tuning_config.tres")

var hp: int = 100
var max_hp: int = 100
var lucidity: int = 100
var max_lucidity: int = 100
var gold: int = 0
var shards: int = 0
var mind_lies_broken: int = 0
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
var floor_surface: StringName = &"wet"

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _wall_run_timer: float = 0.0
var _is_wall_running: bool = false
var _wall_run_cooldown: float = 0.0
var _wall_run_surface_available: bool = false
var _weight_shift_active: bool = false
var weight_stamina: float = 100.0
var _weight_aura_mesh: MeshInstance3D = null
var _weight_aura_mat: StandardMaterial3D = null

var _dodge_timer: float = 0.0
var _dodge_cooldown: float = 0.0
var _iframe_timer: float = 0.0

var _lane_hop_timer: float = 0.0
var _lane_hop_start_z: float = 0.0
var _lane_hop_target_z: float = 0.0
var _lane_hop_pending_lane: int = 0
var _is_lane_hopping: bool = false
var _overlapping_portals: Array[Node] = []
var _overlapping_chains: Array[Node] = []
var _active_chain: Node = null
var _chain_regrab_cooldown: float = 0.0
var _chain_released_frame: int = -1
var _overlapping_ledges: Array[Node] = []
var _active_ledge: ClimbableLedge = null
var _is_ledge_hanging: bool = false
var _ledge_state: StringName = &""
var _ledge_hang_x: float = 0.0
var _ledge_grab_timer: float = 0.0
var _ledge_grabbed_frame: int = -1
var _ledge_regrab_cooldown: float = 0.0
var _ledge_bob_time: float = 0.0
var _ledge_blocked_prompt_timer: float = 0.0
var _ledge_visual_y_offset: float = 0.0
var _ledge_transfer_active: bool = false
var _ledge_transfer_timer: float = 0.0
var _ledge_transfer_start: Vector3 = Vector3.ZERO
var _ledge_transfer_target: Vector3 = Vector3.ZERO
var _ledge_transfer_target_ledge: ClimbableLedge = null
var _ledge_transfer_arrival_x: float = 0.0
var camera_min_x: float = -INF
var camera_max_x: float = INF
var camera_min_y: float = -INF
var camera_max_y: float = INF
var _mantle_active: bool = false
var _mantle_timer: float = 0.0
var _mantle_start: Vector3 = Vector3.ZERO
var _mantle_target: Vector3 = Vector3.ZERO
var _overlapping_wall_zones: Array[Node] = []
var _overlapping_recall_zones: Array[Node] = []
var _in_mind_room: bool = false
var _recall_token: int = 0
var _recall_ripple_mesh: MeshInstance3D = null
var _recall_ripple_mat: StandardMaterial3D = null
var _recall_ripple_timer: float = 0.0

var _slash_timer: float = 0.0
var _slash_buffer_timer: float = 0.0
var _combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _slash_arc_mesh: MeshInstance3D = null
var _slash_arc_mat: StandardMaterial3D = null
var _slash_arc_timer: float = 0.0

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
var _camera_punch_z: float = 0.0
var _aim_dir: Vector2 = Vector2.RIGHT
var _spark_burst_cpu: CPUParticles3D = null
var _context_prompt: String = ""
var _jump_held: bool = false
var _last_mouse_aim_world: Vector3 = Vector3.RIGHT

var _tracers: Array[MeshInstance3D] = []
var _tracer_timers: PackedFloat32Array = PackedFloat32Array()
var _tracer_cursor: int = 0
var _sparks: Array[MeshInstance3D] = []
var _spark_timers: PackedFloat32Array = PackedFloat32Array()
var _spark_vels: Array[Vector3] = []
var _spark_cursor: int = 0
var _dust_pool: Array[Sprite3D] = []
var _dust_timers: PackedFloat32Array = PackedFloat32Array()
var _dust_cursor: int = 0
const FOOT_DUST_TEX_PATH: String = "res://assets/sprites/vfx/vfx_foot_dust_sheet.png"
const FOOT_DUST_DURATION: float = 0.36
const FOOT_DUST_FRAMES: int = 4
var _last_run_dust_frame: int = -1
var _breath_time: float = 0.0
var _visual_scale: Vector2 = Vector2.ONE
var _visual_scale_vel: Vector2 = Vector2.ZERO
var _visual_lean_rad: float = 0.0
var _stride_phase: float = 0.0
var _was_on_floor: bool = true
var _skid_dust_cooldown: float = 0.0
var _contact_shadow: MeshInstance3D = null
var _contact_shadow_mat: StandardMaterial3D = null
var _afterimages: Array[Sprite3D] = []
var _afterimage_timers: PackedFloat32Array = PackedFloat32Array()
var _afterimage_spawn_step: int = 0
var _aim_snap_target: Node3D = null
var _locked_target: Node3D = null
var _carry_socket: Node3D = null
var _carry_item: Node3D = null
var _aim_mouse_active: bool = false
var _last_mouse_pos: Vector2 = Vector2.ZERO
var _reticle_screen_pos: Vector2 = Vector2.ZERO
var _reticle_locked: bool = false
var _reticle_is_bg: bool = false
var _reticle_is_red: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var muzzle_marker: Marker3D = $MuzzleMarker
@onready var aim_line: MeshInstance3D = $AimLine


func _ready() -> void:
	add_to_group(&"player")
	if tuning == null:
		tuning = TuningConfig.new()
	if CraftingDB != null:
		CraftingDB.apply_upgrades_to_player(self)
	max_hp = tuning.max_hp
	hp = max_hp
	max_lucidity = tuning.max_lucidity
	lucidity = max_lucidity
	weight_stamina = tuning.weight_stamina_max
	ammo_mag = tuning.pistol_mag_size
	ammo_reserve = tuning.pistol_max_reserve
	active_lane = 0
	var z_pos: float = tuning.lane_front_z
	global_position.z = z_pos

	_configure_sprite()
	_configure_camera()
	_init_tracer_pool()
	_init_vfx_pools()
	_init_contact_shadow()
	_init_afterimage_pool()
	_init_aim_line()
	_carry_socket = Node3D.new()
	_carry_socket.name = "CarrySocket"
	_carry_socket.position = Vector3(0.42, 0.90, 0.22)
	add_child(_carry_socket)
	emit_all_hud_signals()


func _process(delta: float) -> void:
	_update_visual_juice(delta)
	_update_contact_shadow()
	_update_afterimages(delta)


func _exit_tree() -> void:
	_recall_token += 1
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
		sprite.pause()
		sprite.frame = 0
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

	var atlas_cache: Dictionary = {}
	var add_cells := func(anim_name: StringName, cells: Array, fps: float, loop_flag: bool) -> void:
		if sf.has_animation(anim_name):
			sf.remove_animation(anim_name)
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop_flag)
		for pair: Variant in cells:
			if typeof(pair) != TYPE_ARRAY or (pair as Array).size() < 2:
				continue
			var col_i: int = int(pair[0])
			var row_i: int = int(pair[1])
			if col_i < 0 or col_i >= 8 or row_i < 0 or row_i >= 8:
				push_warning("JashuPlayer: out-of-bounds atlas cell [%d, %d] for '%s'" % [col_i, row_i, String(anim_name)])
				continue
			var key: Vector2i = Vector2i(col_i, row_i)
			var atlas: AtlasTexture = atlas_cache.get(key) as AtlasTexture
			if atlas == null:
				atlas = AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(col_i * FRAME_SIZE, row_i * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
				atlas_cache[key] = atlas
			sf.add_frame(anim_name, atlas)

	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 6.0, true)
	if anims.has("run"):
		var run_frames: Array = anims["run"]["frames"]
		add_cells.call(&"walk", run_frames, 8.5, true)
		add_cells.call(&"run", run_frames, 13.0 if run_frames.size() >= 8 else 12.0, true)
	if anims.has("fall") and anims.has("jump"):
		add_cells.call(&"jump", anims["jump"]["frames"], 11.0, false)
		add_cells.call(&"fall", anims["fall"]["frames"], 11.0, false)
		if anims.has("lane_hop"):
			add_cells.call(&"lane_hop", anims["lane_hop"]["frames"], 10.0, false)
		elif (anims["jump"]["frames"] as Array).size() >= 2:
			add_cells.call(&"lane_hop", [anims["jump"]["frames"][1], anims["fall"]["frames"][0]], 10.0, false)
	elif anims.has("jump"):
		var j_frames: Array = anims["jump"]["frames"]
		if j_frames.size() >= 6:
			add_cells.call(&"jump", [j_frames[0], j_frames[1], j_frames[2]], 11.0, false)
			add_cells.call(&"fall", [j_frames[3], j_frames[4], j_frames[5]], 11.0, false)
			add_cells.call(&"lane_hop", [j_frames[1], j_frames[2], j_frames[3]], 10.0, false)
		elif j_frames.size() >= 4:
			add_cells.call(&"jump", [j_frames[0], j_frames[1]], 10.0, false)
			add_cells.call(&"fall", [j_frames[2], j_frames[3]], 10.0, false)
			add_cells.call(&"lane_hop", [j_frames[1], j_frames[2]], 8.0, false)
	# Preserve existing wall_run FPS and mapping exactly as is.
	if anims.has("wall_run"):
		add_cells.call(&"wall_run", anims["wall_run"]["frames"], 11.0, true)
	if anims.has("dodge"):
		var d_frames: Array = anims["dodge"]["frames"]
		add_cells.call(&"dodge", d_frames, 15.0 if d_frames.size() >= 6 else 12.0, false)
	if anims.has("shoot_aim"):
		add_cells.call(&"shoot_aim", anims["shoot_aim"]["frames"], 15.0, false)
	if anims.has("slash_combo"):
		var s_frames: Array = anims["slash_combo"]["frames"]
		add_cells.call(&"slash_combo", s_frames, 16.0 if s_frames.size() >= 8 else 15.0, false)
		if anims.has("slash_1") and anims.has("slash_2") and anims.has("slash_3"):
			add_cells.call(&"slash_1", anims["slash_1"]["frames"], 16.0, false)
			add_cells.call(&"slash_2", anims["slash_2"]["frames"], 16.0, false)
			add_cells.call(&"slash_3", anims["slash_3"]["frames"], 16.0, false)
		elif s_frames.size() >= 8:
			add_cells.call(&"slash_1", [s_frames[0], s_frames[1], s_frames[2], s_frames[3]], 16.0, false)
			add_cells.call(&"slash_2", [s_frames[2], s_frames[3], s_frames[4], s_frames[5]], 16.0, false)
			add_cells.call(&"slash_3", [s_frames[4], s_frames[5], s_frames[6], s_frames[7]], 16.0, false)
		elif s_frames.size() >= 6:
			# Overlapping 3-frame fluid arcs at 15 FPS for legacy 6-frame strips.
			add_cells.call(&"slash_1", [s_frames[0], s_frames[1], s_frames[2]], 15.0, false)
			add_cells.call(&"slash_2", [s_frames[2], s_frames[3], s_frames[4]], 15.0, false)
			add_cells.call(&"slash_3", [s_frames[3], s_frames[4], s_frames[5]], 15.0, false)
	if anims.has("parry"):
		var p_frames: Array = anims["parry"]["frames"]
		add_cells.call(&"parry", p_frames, 13.0 if p_frames.size() >= 4 else 10.0, false)
	if anims.has("stone_recall_kneel"):
		var k_frames: Array = anims["stone_recall_kneel"]["frames"]
		add_cells.call(&"stone_recall_kneel", k_frames, 9.0 if k_frames.size() >= 2 else 6.0, false)
	if anims.has("mind_cast"):
		var m_frames: Array = anims["mind_cast"]["frames"]
		add_cells.call(&"mind_cast", m_frames, 9.0 if m_frames.size() >= 2 else 6.0, false)
	if anims.has("hurt"):
		var h_frames: Array = anims["hurt"]["frames"]
		add_cells.call(&"hurt", h_frames, 11.0 if h_frames.size() >= 3 else 10.0, false)
	if anims.has("death"):
		var dt_frames: Array = anims["death"]["frames"]
		add_cells.call(&"death", dt_frames, 9.0 if dt_frames.size() >= 6 else 6.0, false)
	_load_ledge_animations(sf, anims, add_cells)
	return sf


func _load_ledge_animations(sf: SpriteFrames, base_anims: Dictionary, add_base_cells: Callable) -> void:
	# Optional companion addon atlas; never modifies locked jashu_sheet.png.
	if ResourceLoader.exists(LEDGE_ADDON_SHEET_PATH) and FileAccess.file_exists(LEDGE_ADDON_META_PATH):
		var addon_sheet: Texture2D = load(LEDGE_ADDON_SHEET_PATH) as Texture2D
		var af: FileAccess = FileAccess.open(LEDGE_ADDON_META_PATH, FileAccess.READ)
		if addon_sheet != null and af != null:
			var parsed: Variant = JSON.parse_string(af.get_as_text())
			af.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				var a_anims: Dictionary = (parsed as Dictionary).get("animations", {})
				var cell_sz: int = int((parsed as Dictionary).get("cell_size", FRAME_SIZE))
				for key: String in ["ledge_grab", "ledge_hang", "ledge_shimmy_left", "ledge_shimmy_right", "ledge_pull_up", "ledge_drop", "ledge_corner_transfer"]:
					if not a_anims.has(key):
						continue
					var entry: Dictionary = a_anims[key]
					var frames: Array = entry.get("frames", [])
					if frames.is_empty():
						continue
					var sname := StringName(key)
					if sf.has_animation(sname):
						sf.remove_animation(sname)
					sf.add_animation(sname)
					sf.set_animation_speed(sname, float(entry.get("fps", 8.0)))
					sf.set_animation_loop(sname, bool(entry.get("loop", key in ["ledge_hang", "ledge_shimmy_left", "ledge_shimmy_right"])))
					for pair: Variant in frames:
						if typeof(pair) != TYPE_ARRAY or (pair as Array).size() < 2:
							continue
						var at := AtlasTexture.new()
						at.atlas = addon_sheet
						at.region = Rect2(int(pair[0]) * cell_sz, int(pair[1]) * cell_sz, cell_sz, cell_sz)
						sf.add_frame(sname, at)
	# Clean fallback poses reusing existing packed sheet cells when addon atlas is absent.
	if not sf.has_animation(&"ledge_grab"):
		var f_grab: Array = [base_anims["jump"]["frames"][mini(2, (base_anims["jump"]["frames"] as Array).size() - 1)]] if base_anims.has("jump") else []
		if not f_grab.is_empty():
			add_base_cells.call(&"ledge_grab", f_grab, 8.0, false)
	if not sf.has_animation(&"ledge_hang"):
		var f_hang: Array = [base_anims["fall"]["frames"][0]] if base_anims.has("fall") else []
		if not f_hang.is_empty():
			add_base_cells.call(&"ledge_hang", f_hang, 4.0, true)
	if not sf.has_animation(&"ledge_shimmy_left"):
		var f_shim: Array = [base_anims["wall_run"]["frames"][0]] if base_anims.has("wall_run") else []
		if not f_shim.is_empty():
			add_base_cells.call(&"ledge_shimmy_left", f_shim, 8.0, true)
	if not sf.has_animation(&"ledge_shimmy_right"):
		var f_shim_r: Array = [base_anims["wall_run"]["frames"][0]] if base_anims.has("wall_run") else []
		if not f_shim_r.is_empty():
			add_base_cells.call(&"ledge_shimmy_right", f_shim_r, 8.0, true)
	if not sf.has_animation(&"ledge_pull_up"):
		var f_up: Array = base_anims["stone_recall_kneel"]["frames"] if base_anims.has("stone_recall_kneel") else []
		if not f_up.is_empty():
			add_base_cells.call(&"ledge_pull_up", f_up, 8.0, false)
	if not sf.has_animation(&"ledge_drop"):
		var f_drop: Array = base_anims["fall"]["frames"] if base_anims.has("fall") else []
		if not f_drop.is_empty():
			add_base_cells.call(&"ledge_drop", f_drop, 10.0, false)
	if not sf.has_animation(&"ledge_corner_transfer"):
		var f_ct: Array = [base_anims["wall_run"]["frames"][0]] if base_anims.has("wall_run") else (base_anims["fall"]["frames"] if base_anims.has("fall") else [])
		if not f_ct.is_empty():
			add_base_cells.call(&"ledge_corner_transfer", f_ct, 10.0, false)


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
	aim_line.visible = false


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


func _is_touch_mode() -> bool:
	return OS.has_feature("mobile") or GameManager.touch_hud_forced


func _init_vfx_pools() -> void:
	# Hit-spark burst pool (unshaded cubes, Compatibility-safe).
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.albedo_color = Color(1.0, 0.90, 0.42, 1.0)
	var spark_box := BoxMesh.new()
	spark_box.size = Vector3(0.09, 0.09, 0.09)
	_spark_timers.resize(SPARK_POOL_SIZE)
	for i: int in SPARK_POOL_SIZE:
		var sm := MeshInstance3D.new()
		sm.mesh = spark_box
		sm.material_override = spark_mat
		sm.top_level = true
		sm.visible = false
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sm)
		_sparks.append(sm)
		_spark_timers[i] = 0.0
		_spark_vels.append(Vector3.ZERO)

	# Boot-contact animated 4-frame footstep dust sprite sheet pool.
	var dust_tex: Texture2D = load(FOOT_DUST_TEX_PATH) as Texture2D if ResourceLoader.exists(FOOT_DUST_TEX_PATH) else null
	_dust_timers.resize(DUST_POOL_SIZE)
	for i: int in DUST_POOL_SIZE:
		var ds := Sprite3D.new()
		ds.texture = dust_tex
		ds.hframes = FOOT_DUST_FRAMES
		ds.vframes = 1
		ds.frame = 0
		ds.pixel_size = 0.0029
		ds.centered = true
		ds.shaded = false
		ds.transparent = true
		ds.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		ds.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		ds.top_level = true
		ds.visible = false
		ds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ds)
		_dust_pool.append(ds)
		_dust_timers[i] = 0.0

	# Curved silver-white steel slash-arc VFX (0.12 s fade).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 8
	for s: int in segs:
		var t0: float = float(s) / float(segs)
		var t1: float = float(s + 1) / float(segs)
		var a0: float = lerpf(-1.05, 1.05, t0)
		var a1: float = lerpf(-1.05, 1.05, t1)
		var w0: float = sin(t0 * PI) * 0.34
		var w1: float = sin(t1 * PI) * 0.34
		var r_out: float = 1.48
		var p0_o := Vector3(cos(a0) * r_out, sin(a0) * r_out * 0.92, 0.0)
		var p0_i := Vector3(cos(a0) * (r_out - w0), sin(a0) * (r_out - w0) * 0.92, 0.0)
		var p1_o := Vector3(cos(a1) * r_out, sin(a1) * r_out * 0.92, 0.0)
		var p1_i := Vector3(cos(a1) * (r_out - w1), sin(a1) * (r_out - w1) * 0.92, 0.0)
		st.add_vertex(p0_o)
		st.add_vertex(p1_o)
		st.add_vertex(p1_i)
		st.add_vertex(p0_o)
		st.add_vertex(p1_i)
		st.add_vertex(p0_i)
	_slash_arc_mat = StandardMaterial3D.new()
	_slash_arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_slash_arc_mat.albedo_color = Color(0.92, 0.96, 1.0, 0.92)
	_slash_arc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_slash_arc_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_slash_arc_mesh = MeshInstance3D.new()
	_slash_arc_mesh.name = "SlashArcVFX"
	_slash_arc_mesh.mesh = st.commit()
	_slash_arc_mesh.material_override = _slash_arc_mat
	_slash_arc_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slash_arc_mesh.visible = false
	add_child(_slash_arc_mesh)

	# Expanding cyan Stone Recall floor ripple ring (Compatibility-safe unshaded quad).
	_recall_ripple_mat = StandardMaterial3D.new()
	_recall_ripple_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_recall_ripple_mat.albedo_color = Color(0.23, 0.91, 1.0, 0.85)
	_recall_ripple_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_recall_ripple_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rq := QuadMesh.new()
	rq.size = Vector2(1.0, 1.0)
	_recall_ripple_mesh = MeshInstance3D.new()
	_recall_ripple_mesh.name = "StoneRecallRipple"
	_recall_ripple_mesh.mesh = rq
	_recall_ripple_mesh.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_recall_ripple_mesh.position = Vector3(0.0, 0.08, 0.0)
	_recall_ripple_mesh.material_override = _recall_ripple_mat
	_recall_ripple_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_recall_ripple_mesh.visible = false
	add_child(_recall_ripple_mesh)

	# Lightweight unshaded golden-cyan Weight Shift rim aura (shown ONLY while active).
	_weight_aura_mat = StandardMaterial3D.new()
	_weight_aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_weight_aura_mat.albedo_color = Color(0.95, 0.84, 0.34, 0.36)
	_weight_aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_weight_aura_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var aura_quad := QuadMesh.new()
	aura_quad.size = Vector2(1.45, 2.05)
	_weight_aura_mesh = MeshInstance3D.new()
	_weight_aura_mesh.name = "WeightShiftAura"
	_weight_aura_mesh.mesh = aura_quad
	_weight_aura_mesh.position = Vector3(0.0, 1.02, -0.06)
	_weight_aura_mesh.material_override = _weight_aura_mat
	_weight_aura_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_weight_aura_mesh.visible = false
	add_child(_weight_aura_mesh)

	# Directional CPUParticles3D metallic spark burst for slashes, clangs, and parries.
	_spark_burst_cpu = CPUParticles3D.new()
	_spark_burst_cpu.name = "MetallicSparkBurst"
	_spark_burst_cpu.one_shot = true
	_spark_burst_cpu.explosiveness = 0.94
	_spark_burst_cpu.amount = 14
	_spark_burst_cpu.lifetime = 0.24
	_spark_burst_cpu.top_level = true
	var sp_mesh := BoxMesh.new()
	sp_mesh.size = Vector3(0.08, 0.04, 0.04)
	sp_mesh.material = spark_mat
	_spark_burst_cpu.mesh = sp_mesh
	_spark_burst_cpu.spread = 52.0
	_spark_burst_cpu.gravity = Vector3(0.0, -14.0, 0.0)
	_spark_burst_cpu.initial_velocity_min = 4.2
	_spark_burst_cpu.initial_velocity_max = 8.4
	_spark_burst_cpu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_spark_burst_cpu)


func _init_contact_shadow() -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.62),
		Color(0.0, 0.0, 0.0, 0.28),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_contact_shadow_mat = StandardMaterial3D.new()
	_contact_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_contact_shadow_mat.albedo_texture = tex
	_contact_shadow_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.72)
	_contact_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_contact_shadow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sq := QuadMesh.new()
	sq.size = Vector2(1.05, 0.44)
	_contact_shadow = MeshInstance3D.new()
	_contact_shadow.name = "ContactShadow"
	_contact_shadow.mesh = sq
	_contact_shadow.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_contact_shadow.material_override = _contact_shadow_mat
	_contact_shadow.top_level = true
	_contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_contact_shadow)


func _init_afterimage_pool() -> void:
	_afterimage_timers.resize(AFTERIMAGE_POOL_SIZE)
	for i: int in AFTERIMAGE_POOL_SIZE:
		var g := Sprite3D.new()
		g.name = "DodgeAfterimage_%d" % i
		g.pixel_size = 0.008
		g.shaded = false
		g.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		g.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.top_level = true
		g.visible = false
		add_child(g)
		_afterimages.append(g)
		_afterimage_timers[i] = 0.0


func _spawn_afterimage(slot_idx: int) -> void:
	if sprite == null or sprite.sprite_frames == null or slot_idx < 0 or slot_idx >= AFTERIMAGE_POOL_SIZE:
		return
	var tex: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return
	var g: Sprite3D = _afterimages[slot_idx]
	g.texture = tex
	g.flip_h = sprite.flip_h
	g.global_position = sprite.global_position + Vector3(0.0, 0.0, -0.02)
	g.rotation = sprite.rotation
	g.scale = sprite.scale
	g.modulate = Color(0.16, 0.72, 0.86, 0.56)
	g.visible = true
	_afterimage_timers[slot_idx] = AFTERIMAGE_DURATION


func _update_afterimages(delta: float) -> void:
	for i: int in AFTERIMAGE_POOL_SIZE:
		if _afterimage_timers[i] > 0.0:
			_afterimage_timers[i] = maxf(0.0, _afterimage_timers[i] - delta)
			var ratio: float = _afterimage_timers[i] / AFTERIMAGE_DURATION
			_afterimages[i].modulate = Color(0.14, 0.64, 0.82, ratio * 0.56)
			if _afterimage_timers[i] <= 0.0:
				_afterimages[i].visible = false


func _update_contact_shadow() -> void:
	if _contact_shadow == null or not is_inside_tree():
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin := Vector3(global_position.x, global_position.y + 0.35, global_position.z)
	var dest := Vector3(global_position.x, global_position.y - 10.0, global_position.z)
	var q := PhysicsRayQueryParameters3D.create(origin, dest, MASK_WORLD)
	q.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		_contact_shadow.visible = false
		return
	var hit_pos: Vector3 = hit.get("position", global_position)
	var height_above: float = maxf(0.0, global_position.y - hit_pos.y)
	var factor: float = clampf(1.0 - height_above / 6.0, 0.38, 1.0)
	_contact_shadow.visible = true
	_contact_shadow.global_position = Vector3(global_position.x, hit_pos.y + 0.03, global_position.z)
	_contact_shadow.scale = Vector3(factor * _visual_scale.x, factor, 1.0)
	_contact_shadow_mat.albedo_color.a = clampf(0.76 * factor * factor, 0.14, 0.76)


func get_visual_norm_scale(anim_name: StringName) -> float:
	return float(ANIM_VISUAL_SCALE_NORM.get(anim_name, 1.0))


func _pulse_squash(target_scale: Vector2) -> void:
	# Keep subtle tactile feedback without inflating or shrinking Jashu's apparent body size.
	_visual_scale = Vector2(clampf(target_scale.x, 0.985, 1.015), clampf(target_scale.y, 0.985, 1.015))
	_visual_scale_vel = Vector2.ZERO


func _update_visual_juice(delta: float) -> void:
	if sprite == null:
		return
	var dt: float = minf(delta, 0.05)
	_breath_time += dt

	# Critically damped spring returning squash-and-stretch smoothly to (1.0, 1.0).
	var stiffness: float = 190.0
	var damping: float = 27.6
	var force: Vector2 = (Vector2.ONE - _visual_scale) * stiffness - _visual_scale_vel * damping
	_visual_scale_vel += force * dt
	_visual_scale += _visual_scale_vel * dt

	var sx: float = _visual_scale.x
	var sy: float = _visual_scale.y
	var target_lean: float = 0.0
	var bob_y: float = 0.0

	if _is_dead:
		sx = 1.0
		sy = 1.0
		target_lean = 0.0
	elif current_state == &"idle":
		# Locked crisp upright pose + 60 FPS dual-sine chest breathing anchored at boots.
		sx *= 1.0 - 0.009 * sin(_breath_time * 2.3)
		sy *= 1.0 + 0.018 * sin(_breath_time * 2.3)
		target_lean = deg_to_rad(0.4 * sin(_breath_time * 1.15))
	elif current_state == &"run" or current_state == &"walk":
		var speed_ratio: float = clampf(velocity.x / maxf(tuning.sprint_speed, 1.0), -1.0, 1.0)
		target_lean = -speed_ratio * deg_to_rad(5.5)
		var input_axis: float = Input.get_axis(&"move_left", &"move_right")
		if absf(input_axis) < 0.05 and absf(velocity.x) > 1.2:
			# Brief natural lean-back on sharp deceleration stops.
			target_lean = signf(velocity.x) * deg_to_rad(2.8)
		_stride_phase += dt * (8.0 + absf(velocity.x) * 1.6)
		bob_y = absf(sin(_stride_phase)) * 0.018
	elif _is_wall_running:
		# New Jashu Wall Run art already carries forward lean, so keep extra tilt subtle.
		target_lean = -float(facing) * deg_to_rad(2.5)

	var lean_w: float = 1.0 - exp(-14.0 * dt)
	_visual_lean_rad = lerpf(_visual_lean_rad, target_lean, lean_w)

	var visual_z: float = 0.0
	if _is_ledge_hanging and _active_ledge != null and is_instance_valid(_active_ledge):
		if _mantle_active:
			var mt: float = clampf(_mantle_timer / LEDGE_MANTLE_DURATION, 0.0, 1.0)
			var meased: float = 1.0 - pow(1.0 - mt, 3.0)
			visual_z = lerpf(_active_ledge.hang_visual_z_offset, 0.0, meased)
		else:
			visual_z = _active_ledge.hang_visual_z_offset
	var norm_s: float = get_visual_norm_scale(current_state)
	var eff_sx: float = sx * norm_s
	var eff_sy: float = sy * norm_s
	# Anchor normalized scale + lean strictly at Jashu's boot baseline without moving physics collider.
	sprite.scale = Vector3(eff_sx, eff_sy, 1.0)
	sprite.rotation = Vector3(0.0, 0.0, _visual_lean_rad)
	var extra_y: float = _ledge_visual_y_offset if (_is_ledge_hanging or _mantle_active or _ledge_transfer_active) else 0.0
	sprite.position = Vector3(
		-BASE_SPRITE_Y * eff_sy * sin(_visual_lean_rad),
		BOOT_BASELINE_OFFSET_Y + BASE_SPRITE_Y * eff_sy * cos(_visual_lean_rad) + bob_y + extra_y,
		visual_z
	)
	if _carry_socket != null:
		_carry_socket.position = Vector3(float(facing) * 0.38, 0.96 + bob_y, 0.32)


func register_stone_recall_zone(zone: Node) -> void:
	if not _overlapping_recall_zones.has(zone):
		_overlapping_recall_zones.append(zone)
	_refresh_context_prompt()


func unregister_stone_recall_zone(zone: Node) -> void:
	_overlapping_recall_zones.erase(zone)
	_refresh_context_prompt()


func set_mind_room_active(active: bool) -> void:
	_in_mind_room = active
	if active:
		velocity.x = 0.0
		_power_anim_name = &"mind_cast"
		_power_anim_timer = 0.35
		_set_state(&"mind_cast")


func add_mind_lie_broken() -> void:
	mind_lies_broken += 1
	mind_lie_broken_changed.emit(mind_lies_broken)


func register_chain(chain: Node) -> void:
	if not _overlapping_chains.has(chain):
		_overlapping_chains.append(chain)
	_refresh_context_prompt()


func unregister_chain(chain: Node) -> void:
	_overlapping_chains.erase(chain)
	_refresh_context_prompt()


func clear_active_chain(chain: Node, cooldown_sec: float = CHAIN_REGRAB_COOLDOWN) -> void:
	if _active_chain == chain:
		_active_chain = null
		_chain_regrab_cooldown = maxf(_chain_regrab_cooldown, cooldown_sec)
		_chain_released_frame = Engine.get_physics_frames()
		_refresh_context_prompt()


func _prune_overlapping_chains() -> void:
	for i: int in range(_overlapping_chains.size() - 1, -1, -1):
		var ch: Node = _overlapping_chains[i]
		if ch == null or not is_instance_valid(ch):
			_overlapping_chains.remove_at(i)
		elif ch.has_method(&"is_player_in_reach") and not bool(ch.call(&"is_player_in_reach", self)):
			var still_overlapping: bool = ch is Area3D and is_inside_tree() and (ch as Area3D).is_inside_tree() and (ch as Area3D).overlaps_body(self)
			if not still_overlapping:
				_overlapping_chains.remove_at(i)


func _find_reachable_overlapping_chain() -> Node:
	_prune_overlapping_chains()
	for i: int in range(_overlapping_chains.size() - 1, -1, -1):
		var ch: Node = _overlapping_chains[i]
		if ch == null or not is_instance_valid(ch):
			continue
		if not ch.has_method(&"is_player_in_reach") or bool(ch.call(&"is_player_in_reach", self)):
			return ch
	return null


func _is_near_priority_interactable() -> bool:
	# Prevent [E] near a lever, relay, or puzzle pedestal from jumping Jashu onto an overhead chain.
	for n: Node in get_tree().get_nodes_in_group(&"lever_interactable"):
		if n is Node3D and is_instance_valid(n):
			if (n as Node3D).global_position.distance_to(global_position) <= 2.2:
				return true
	return false


func is_on_chain() -> bool:
	return _active_chain != null


func can_grab_chain() -> bool:
	if _is_dead or _in_mind_room or _active_chain != null:
		return false
	if is_carrying_item() or _is_ledge_hanging or _mantle_active or _ledge_transfer_active or _is_lane_hopping:
		return false
	if _chain_regrab_cooldown > 0.0 or Engine.get_physics_frames() == _chain_released_frame:
		return false
	if _is_near_priority_interactable():
		return false
	return _find_reachable_overlapping_chain() != null


func try_grab_overlapping_chain() -> bool:
	if not can_grab_chain():
		return false
	var ch: Node = _find_reachable_overlapping_chain()
	if ch == null or not is_instance_valid(ch) or not ch.has_method(&"grab_player"):
		return false
	_end_wall_run()
	_dodge_timer = 0.0
	_active_chain = ch
	ch.call(&"grab_player", self)
	_refresh_context_prompt()
	return true


func request_chain_drop() -> void:
	if _active_chain == null or not is_instance_valid(_active_chain):
		_active_chain = null
		_refresh_context_prompt()
		return
	if _active_chain.has_method(&"request_drop_from_player"):
		_active_chain.call(&"request_drop_from_player", self)
	elif _active_chain.has_method(&"release_player"):
		_active_chain.call(&"release_player", Vector3.ZERO)
	_refresh_context_prompt()


func register_ledge(ledge: Node) -> void:
	if not _overlapping_ledges.has(ledge):
		_overlapping_ledges.append(ledge)


func unregister_ledge(ledge: Node) -> void:
	_overlapping_ledges.erase(ledge)


func is_hanging_on_ledge() -> bool:
	return _is_ledge_hanging or _mantle_active


func is_carrying_item() -> bool:
	return _carry_item != null and is_instance_valid(_carry_item)


func get_carried_item() -> Node3D:
	return _carry_item if is_carrying_item() else null


func attach_carry_item(item: Node3D) -> bool:
	if item == null or not is_instance_valid(item) or _carry_socket == null:
		return false
	if item.get_parent() != _carry_socket:
		if item.get_parent() != null:
			item.reparent(_carry_socket, false)
		else:
			_carry_socket.add_child(item)
	item.position = Vector3.ZERO
	item.rotation = Vector3.ZERO
	_carry_item = item
	_locked_target = null
	_aim_snap_target = null
	_refresh_context_prompt()
	return true


func detach_carry_item() -> Node3D:
	var item: Node3D = _carry_item
	_carry_item = null
	_refresh_context_prompt()
	return item


func _is_enemy_targetable(en: Node3D) -> bool:
	if en == null or not is_instance_valid(en):
		return false
	if "is_dead" in en and bool(en.get("is_dead")):
		return false
	if "is_surrendered" in en and bool(en.get("is_surrendered")):
		return false
	return true


func get_locked_target() -> Node3D:
	if not _is_enemy_targetable(_locked_target):
		_locked_target = null
		if _aim_snap_target != null and not _is_enemy_targetable(_aim_snap_target):
			_aim_snap_target = null
		return null
	return _locked_target


func _has_line_of_sight_to_enemy(en: Node3D) -> bool:
	if en == null or not is_instance_valid(en):
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return true
	var from_pt: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
	var to_pt: Vector3 = en.global_position + Vector3(0.0, 1.15, 0.0)
	var q := PhysicsRayQueryParameters3D.create(from_pt, to_pt, MASK_WORLD)
	q.exclude = [get_rid()]
	if en is CollisionObject3D:
		q.exclude.append((en as CollisionObject3D).get_rid())
	return space.intersect_ray(q).is_empty()


func get_valid_lock_targets() -> Array[Node3D]:
	var valid: Array[Node3D] = []
	var max_d2: float = tuning.pistol_range * tuning.pistol_range
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en) or not en.visible:
			continue
		if global_position.distance_squared_to(en.global_position) > max_d2:
			continue
		if not _has_line_of_sight_to_enemy(en):
			continue
		valid.append(en)
	valid.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		if is_equal_approx(a.global_position.x, b.global_position.x):
			return a.get_instance_id() < b.get_instance_id()
		return a.global_position.x < b.global_position.x
	)
	return valid


func cycle_target(dir: int) -> Node3D:
	if is_carrying_item():
		return null
	var list: Array[Node3D] = get_valid_lock_targets()
	if list.is_empty():
		_locked_target = null
		return null
	var step: int = 1 if dir >= 0 else -1
	var cur_idx: int = list.find(_locked_target) if _locked_target != null else -1
	if cur_idx == -1:
		_locked_target = list[0] if step > 0 else list[list.size() - 1]
	else:
		var next_idx: int = (cur_idx + step + list.size()) % list.size()
		_locked_target = list[next_idx]
	_aim_snap_target = _locked_target
	return _locked_target


func get_active_ledge() -> ClimbableLedge:
	return _active_ledge


func attach_to_ledge(ledge: ClimbableLedge, hang_x: float = NAN) -> bool:
	if ledge == null or not is_instance_valid(ledge) or _is_dead:
		return false
	_end_wall_run()
	_dodge_timer = 0.0
	_is_lane_hopping = false
	_active_chain = null
	_active_ledge = ledge
	_is_ledge_hanging = true
	_mantle_active = false
	_ledge_grab_timer = LEDGE_GRAB_SETTLE_TIME
	_ledge_grabbed_frame = Engine.get_physics_frames()
	_ledge_bob_time = 0.0
	_ledge_blocked_prompt_timer = 0.0
	_ledge_visual_y_offset = 0.0
	_ledge_transfer_active = false
	_ledge_transfer_target_ledge = null
	active_lane = 1 if absf(ledge.safe_stand_z - tuning.lane_back_z) < absf(ledge.safe_stand_z - tuning.lane_front_z) else 0
	_ledge_hang_x = ledge.clamp_hang_x(global_position.x if is_nan(hang_x) else hang_x)
	global_position = ledge.get_hang_pos(_ledge_hang_x)
	velocity = Vector3.ZERO
	_jump_buffer_timer = 0.0
	_ledge_state = &"ledge_grab"
	_pulse_squash(Vector2(0.92, 1.08))
	_spawn_foot_dust()
	AudioManager.play_sfx(&"chain_grab", 0.08, -6.0)
	ledge.notify_grabbed()
	ledge_state_changed.emit(_ledge_state, true)
	_set_state(&"ledge_grab")
	sprite.position.z = ledge.hang_visual_z_offset
	_refresh_context_prompt()
	return true


func _try_catch_ledge() -> bool:
	if _is_ledge_hanging or _mantle_active or _ledge_transfer_active or _active_chain != null or _ledge_regrab_cooldown > 0.0 or is_carrying_item():
		return false
	if is_on_floor() or _dodge_timer > 0.0 or _overlapping_ledges.is_empty():
		return false
	# Allow catch on late jump ascent near edge or while falling.
	if velocity.y > 7.2:
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var best: ClimbableLedge = null
	var best_dist: float = INF
	for n: Node in _overlapping_ledges:
		var lg: ClimbableLedge = n as ClimbableLedge
		if lg == null or not is_instance_valid(lg):
			continue
		if not lg.can_player_grab(self, space):
			continue
		var d: float = absf(global_position.x - lg.clamp_hang_x(global_position.x)) + absf((global_position.y + ClimbableLedge.HAND_OFFSET_Y) - lg.get_top_y())
		if d < best_dist:
			best_dist = d
			best = lg
	if best == null:
		return false
	return attach_to_ledge(best, global_position.x)


func _process_ledge_hang(delta: float) -> void:
	if _ledge_transfer_active:
		_ledge_transfer_timer += delta
		var tr_t: float = clampf(_ledge_transfer_timer / 0.14, 0.0, 1.0)
		var tr_eased: float = 1.0 - pow(1.0 - tr_t, 3.0)
		global_position = _ledge_transfer_start.lerp(_ledge_transfer_target, tr_eased)
		velocity = Vector3.ZERO
		_ledge_visual_y_offset = 0.0
		_set_state(&"ledge_corner_transfer")
		if tr_t >= 1.0:
			var next_lg: ClimbableLedge = _ledge_transfer_target_ledge
			var arr_x: float = _ledge_transfer_arrival_x
			_ledge_transfer_active = false
			_ledge_transfer_target_ledge = null
			if next_lg != null and is_instance_valid(next_lg):
				attach_to_ledge(next_lg, arr_x)
			else:
				_is_ledge_hanging = false
				_active_ledge = null
				_ledge_state = &""
		return

	if _active_ledge == null or not is_instance_valid(_active_ledge):
		_is_ledge_hanging = false
		_mantle_active = false
		_ledge_visual_y_offset = 0.0
		_ledge_state = &""
		ledge_state_changed.emit(&"", false)
		return

	if _mantle_active:
		_mantle_timer += delta
		var t: float = clampf(_mantle_timer / LEDGE_MANTLE_DURATION, 0.0, 1.0)
		var eased_x: float = 1.0 - pow(1.0 - t, 3.0)
		var eased_y: float = pow(t, 1.6)
		global_position = Vector3(
			lerpf(_mantle_start.x, _mantle_target.x, eased_x),
			lerpf(_mantle_start.y, _mantle_target.y, eased_y),
			_mantle_target.z
		)
		velocity = Vector3.ZERO
		# Keep gripping hands visually anchored near the chalk bar while shoulders pull up and over.
		_ledge_visual_y_offset = -0.50 * sin(t * PI)
		var z_blend: float = smoothstep(0.75, 1.0, t)
		sprite.position.z = lerpf(_active_ledge.hang_visual_z_offset, 0.0, z_blend)
		_set_state(&"ledge_pull_up")
		if t >= 1.0:
			var finished_ledge: ClimbableLedge = _active_ledge
			global_position = _mantle_target
			_ledge_visual_y_offset = 0.0
			sprite.position.z = 0.0
			_mantle_active = false
			_is_ledge_hanging = false
			_active_ledge = null
			_ledge_state = &""
			_was_on_floor = true
			_pulse_squash(Vector2(1.12, 0.90))
			_spawn_foot_dust()
			finished_ledge.notify_mantled()
			ledge_state_changed.emit(&"ledge_pull_up", false)
			_refresh_context_prompt()
		return

	_ledge_grab_timer = maxf(0.0, _ledge_grab_timer - delta)
	_ledge_blocked_prompt_timer = maxf(0.0, _ledge_blocked_prompt_timer - delta)
	_ledge_bob_time += delta
	velocity = Vector3.ZERO

	# Chain transfer via interact when connected_chain is wired.
	var can_exit_ledge: bool = Engine.get_physics_frames() != _ledge_grabbed_frame
	if can_exit_ledge and Input.is_action_just_pressed(&"interact") and _active_ledge.connected_chain != null and is_instance_valid(_active_ledge.connected_chain):
		if _transfer_to_connected_chain():
			return

	# Controlled drop via dodge or move_down.
	if can_exit_ledge and _active_ledge.allow_drop and (Input.is_action_just_pressed(&"dodge") or Input.is_action_just_pressed(&"move_down")):
		_drop_from_ledge()
		return

	# Pull-up / mantle via jump or move_up (after brief settle).
	if can_exit_ledge and _ledge_grab_timer <= 0.0 and (_jump_buffer_timer > 0.0 or Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"move_up")):
		_jump_buffer_timer = 0.0
		_start_ledge_mantle()
		if _mantle_active:
			return

	# Shimmy left/right along the chalked ledge edge.
	var ax: float = Input.get_axis(&"move_left", &"move_right")
	var pad: float = minf(0.20, _active_ledge.width_m * 0.25)
	var min_x: float = _active_ledge.get_left_x() + pad
	var max_x: float = _active_ledge.get_right_x() - pad
	if absf(ax) > 0.12:
		var spd: float = LEDGE_SHIMMY_SPEED * (CraftingDB.get_grip_climb_multiplier() if CraftingDB != null else 1.0)
		var next_x: float = _ledge_hang_x + ax * spd * delta
		if next_x < min_x and _active_ledge.connected_ledge_left != null and is_instance_valid(_active_ledge.connected_ledge_left):
			_transfer_to_connected_ledge(_active_ledge.connected_ledge_left, _active_ledge.connected_ledge_left.get_right_x() - 0.25)
			return
		elif next_x > max_x and _active_ledge.connected_ledge_right != null and is_instance_valid(_active_ledge.connected_ledge_right):
			_transfer_to_connected_ledge(_active_ledge.connected_ledge_right, _active_ledge.connected_ledge_right.get_left_x() + 0.25)
			return
		_ledge_hang_x = clampf(next_x, min_x, max_x)
		facing = 1 if ax > 0.0 else -1
		sprite.flip_h = facing < 0
		_ledge_state = &"ledge_shimmy_right" if ax > 0.0 else &"ledge_shimmy_left"
		_set_state(_ledge_state)
	elif _ledge_grab_timer <= 0.0:
		_ledge_state = &"ledge_hang"
		_set_state(&"ledge_hang")

	global_position = _active_ledge.get_hang_pos(_ledge_hang_x)
	_ledge_visual_y_offset = sin(_ledge_bob_time * 3.2) * 0.025 if _ledge_state == &"ledge_hang" else sin(_ledge_bob_time * 12.0) * 0.03
	sprite.position.z = _active_ledge.hang_visual_z_offset
	_refresh_context_prompt()


func _start_ledge_mantle() -> void:
	if _active_ledge == null or not is_instance_valid(_active_ledge):
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if not _active_ledge.has_stand_clearance(_ledge_hang_x, space, [get_rid()]):
		_ledge_blocked_prompt_timer = 0.9
		_set_context_prompt("CEILING BLOCKED • SHIMMY CLEAR")
		add_trauma(0.06)
		return
	_mantle_active = true
	_mantle_timer = 0.0
	_mantle_start = global_position
	_mantle_target = _active_ledge.get_stand_pos(_ledge_hang_x)
	_ledge_state = &"ledge_pull_up"
	_set_state(&"ledge_pull_up")
	AudioManager.play_sfx(&"dodge_swoosh", 0.10, -6.0)


func _drop_from_ledge() -> void:
	if _active_ledge == null:
		return
	var prev: ClimbableLedge = _active_ledge
	_is_ledge_hanging = false
	_mantle_active = false
	_active_ledge = null
	_ledge_state = &"ledge_drop"
	_ledge_visual_y_offset = 0.0
	_ledge_regrab_cooldown = LEDGE_REGRAB_COOLDOWN
	velocity = Vector3(0.0, -2.2, 0.0)
	sprite.position.z = 0.0
	if is_instance_valid(prev):
		prev.notify_dropped()
	ledge_state_changed.emit(&"ledge_drop", false)
	_set_state(&"ledge_drop")
	_refresh_context_prompt()


func _transfer_to_connected_ledge(target: ClimbableLedge, arrival_x: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var prev: ClimbableLedge = _active_ledge
	if prev != null and is_instance_valid(prev):
		prev.set_active_highlight(false)
	var clamped_x: float = target.clamp_hang_x(arrival_x)
	_ledge_transfer_active = true
	_ledge_transfer_timer = 0.0
	_ledge_transfer_start = global_position
	_ledge_transfer_target = target.get_hang_pos(clamped_x)
	_ledge_transfer_target_ledge = target
	_ledge_transfer_arrival_x = clamped_x
	_ledge_state = &"ledge_corner_transfer"
	_set_state(&"ledge_corner_transfer")
	ledge_state_changed.emit(&"ledge_corner_transfer", true)


func _transfer_to_connected_chain() -> bool:
	if _active_ledge == null or _active_ledge.connected_chain == null or is_carrying_item():
		return false
	if _chain_regrab_cooldown > 0.0 or Engine.get_physics_frames() == _chain_released_frame:
		return false
	var ch: ChainTraversal = _active_ledge.connected_chain
	var hand_y: float = global_position.y + ClimbableLedge.HAND_OFFSET_Y
	if ch.variant == ChainTraversal.ChainVariant.HORIZONTAL:
		var min_cx: float = ch.global_position.x - 1.2
		var max_cx: float = ch.global_position.x + ch.length_m + 1.2
		if global_position.x < min_cx or global_position.x > max_cx or absf(hand_y - ch.global_position.y) > 2.2:
			return false
	else:
		var chain_top_y: float = ch.global_position.y
		var chain_bottom_y: float = chain_top_y - ch.length_m
		if absf(global_position.x - ch.global_position.x) > 3.2:
			return false
		if hand_y < chain_bottom_y - 1.2 or hand_y > chain_top_y + 0.6:
			return false
	var prev: ClimbableLedge = _active_ledge
	_is_ledge_hanging = false
	_mantle_active = false
	_ledge_transfer_active = false
	_ledge_visual_y_offset = 0.0
	_active_ledge = null
	_ledge_state = &""
	_ledge_regrab_cooldown = LEDGE_REGRAB_COOLDOWN
	sprite.position.z = 0.0
	if is_instance_valid(prev):
		prev.set_active_highlight(false)
	ledge_state_changed.emit(&"ledge_corner_transfer", false)
	_active_chain = ch
	ch.grab_player(self)
	_refresh_context_prompt()
	return true


func register_wall_run_zone(zone: Node) -> void:
	if not _overlapping_wall_zones.has(zone):
		_overlapping_wall_zones.append(zone)
	_refresh_context_prompt()


func unregister_wall_run_zone(zone: Node) -> void:
	_overlapping_wall_zones.erase(zone)
	_refresh_context_prompt()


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


func revive_at_position(pos: Vector3, hp_restore: int, facing_dir: int = 1) -> void:
	if _active_chain != null and is_instance_valid(_active_chain) and _active_chain.has_method(&"release_player"):
		_active_chain.call(&"release_player", Vector3.ZERO)
	_active_chain = null
	_overlapping_chains.clear()
	_overlapping_ledges.clear()
	_active_ledge = null
	_is_ledge_hanging = false
	_mantle_active = false
	_chain_regrab_cooldown = 0.0
	_ledge_regrab_cooldown = 0.0
	sprite.position.z = 0.0
	_is_dead = false
	_hurt_anim_timer = 0.0
	_iframe_timer = 1.2
	_dodge_timer = 0.0
	velocity = Vector3.ZERO
	global_position = pos
	facing = 1 if facing_dir >= 0 else -1
	sprite.flip_h = facing < 0
	hp = clampi(hp_restore, 1, max_hp)
	lucidity = maxi(lucidity, 70)
	_set_state(&"idle")
	health_changed.emit(hp, max_hp)
	lucidity_changed.emit(lucidity, max_lucidity)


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
	_weight_shift_active = false
	_visual_scale = Vector2.ONE
	_visual_scale_vel = Vector2.ZERO
	_visual_lean_rad = 0.0
	_was_on_floor = true
	weight_stamina = tuning.weight_stamina_max
	if _weight_aura_mesh != null:
		_weight_aura_mesh.visible = false
	if _active_ledge != null and is_instance_valid(_active_ledge):
		_active_ledge.set_active_highlight(false)
	_is_ledge_hanging = false
	_mantle_active = false
	_active_ledge = null
	_ledge_state = &""
	_ledge_regrab_cooldown = 0.0
	sprite.position.z = 0.0
	_end_wall_run()
	weight_shift_changed.emit(false, weight_stamina, tuning.weight_stamina_max)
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


func is_weight_shift_active() -> bool:
	return _weight_shift_active


func set_weight_shift_active(enable: bool) -> void:
	if enable:
		if weight_stamina < 10.0:
			_set_context_prompt("WEIGHT SHIFT STAMINA LOW")
			return
		_weight_shift_active = true
		if _is_wall_running:
			_wall_run_timer = maxf(_wall_run_timer, tuning.wall_run_duration_weight_shift)
		_power_anim_name = &"mind_cast"
		_power_anim_timer = 0.30
		_set_state(_power_anim_name)
		AudioManager.play_sfx(&"stone_recall_chime", 0.08, -7.0)
		_set_context_prompt("WEIGHT SHIFT ACTIVE — EXTENDED WALL GRIP (STAMINA)")
	else:
		_weight_shift_active = false
		if _context_prompt.begins_with("WEIGHT SHIFT ACTIVE"):
			_set_context_prompt("")
	if _weight_aura_mesh != null:
		_weight_aura_mesh.visible = _weight_shift_active
	weight_shift_changed.emit(_weight_shift_active, weight_stamina, tuning.weight_stamina_max)


func trigger_power_action() -> void:
	if _in_mind_room:
		return
	match GameManager.active_power:
		&"weight_shift":
			set_weight_shift_active(not _weight_shift_active)
		&"self_blind":
			if lucidity >= tuning.self_blind_lucidity_cost:
				adjust_lucidity(-tuning.self_blind_lucidity_cost)
				_power_anim_name = &"mind_cast"
				_power_anim_timer = 0.35
				_set_state(_power_anim_name)
				_set_context_prompt("SELF-BLIND PULSE (-%d LUCIDITY)" % tuning.self_blind_lucidity_cost)
		&"stone_recall":
			_trigger_stone_recall()
		&"cold_weld":
			_power_anim_name = &"stone_recall_kneel"
			_power_anim_timer = 0.35
			_set_state(_power_anim_name)
			_set_context_prompt("COLD WELD READY (2m CONTACT)")


func _trigger_stone_recall() -> void:
	if _overlapping_recall_zones.is_empty():
		_power_anim_name = &"stone_recall_kneel"
		_power_anim_timer = 0.40
		_set_state(_power_anim_name)
		_spawn_recall_ripple()
		AudioManager.play_sfx(&"stone_recall_chime", 0.04, -8.0)
		_set_context_prompt("STAND AT ECHO STONE TO REVIEW MEMORY (-LUCIDITY)")
		return
	var zone: Node = _overlapping_recall_zones[0]
	var cost: int = tuning.stone_recall_lucidity_cost
	if "lucidity_cost" in zone:
		cost = int(zone.get("lucidity_cost"))
	adjust_lucidity(-cost)
	_power_anim_name = &"stone_recall_kneel"
	_power_anim_timer = 0.45
	_set_state(&"stone_recall_kneel")
	_spawn_recall_ripple()
	AudioManager.play_sfx(&"stone_recall_chime", 0.03, -2.0)
	_recall_token += 1
	var my_token: int = _recall_token
	var timer: SceneTreeTimer = get_tree().create_timer(0.28, true, false, true)
	await timer.timeout
	if my_token != _recall_token or not is_instance_valid(zone) or _is_dead:
		return
	_power_anim_name = &"mind_cast"
	_power_anim_timer = 0.30
	_set_state(&"mind_cast")
	stone_recall_requested.emit(zone)


func _spawn_recall_ripple() -> void:
	if _recall_ripple_mesh == null:
		return
	_recall_ripple_mesh.scale = Vector3(0.5, 0.5, 1.0)
	_recall_ripple_mat.albedo_color.a = 0.85
	_recall_ripple_mesh.visible = true
	_recall_ripple_timer = 0.45


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or _in_mind_room:
		return
	if event is InputEventMouseMotion:
		_aim_mouse_active = true
		_last_mouse_pos = (event as InputEventMouseMotion).position
	elif event.is_action_pressed(&"interact"):
		if not _is_ledge_hanging and not _mantle_active and try_execute_finisher():
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"slash"):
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
	elif event.is_action_pressed(&"target_prev"):
		cycle_target(-1)
	elif event.is_action_pressed(&"target_next"):
		cycle_target(1)


func request_jump() -> void:
	_jump_held = true
	_jump_buffer_timer = tuning.jump_buffer


func release_jump() -> void:
	_jump_held = false


func request_dodge() -> void:
	if _is_dead:
		return
	if _is_ledge_hanging and not _mantle_active and not _ledge_transfer_active:
		if Engine.get_physics_frames() != _ledge_grabbed_frame and _active_ledge != null and is_instance_valid(_active_ledge) and _active_ledge.allow_drop:
			_drop_from_ledge()
		return
	if _mantle_active or _ledge_transfer_active:
		return
	if _is_lane_hopping or _dodge_timer > 0.0 or _dodge_cooldown > 0.0:
		return
	_end_wall_run()
	_dodge_timer = tuning.dodge_duration
	# Dodge invulnerability must cover the full dodge movement; shorter i-frames cause late-frame hazard hits.
	_iframe_timer = maxf(tuning.dodge_iframes, tuning.dodge_duration)
	_dodge_cooldown = tuning.dodge_duration + tuning.dodge_cooldown
	_afterimage_spawn_step = 1
	_pulse_squash(Vector2(1.12, 0.90))
	velocity.x = float(facing) * tuning.dodge_speed
	velocity.y = minf(velocity.y, 0.0)
	AudioManager.play_sfx(&"dodge_swoosh", 0.08)
	_set_state(&"dodge")
	_spawn_afterimage(0)


func _get_interact_key_hint() -> String:
	if InputMap.has_action(&"interact"):
		for ev: InputEvent in InputMap.action_get_events(&"interact"):
			if ev is InputEventKey:
				var ke: InputEventKey = ev
				var kcode: Key = ke.physical_keycode if ke.physical_keycode != KEY_NONE else ke.keycode
				if kcode != KEY_NONE:
					return OS.get_keycode_string(kcode).to_upper()
	return "E"


func request_slash() -> void:
	if _is_dead or _is_lane_hopping or _is_ledge_hanging or _mantle_active:
		return
	if is_carrying_item():
		_set_context_prompt("PRESS [%s] — PUT DOWN CRATE 09 TO FIGHT" % _get_interact_key_hint())
		return
	# 0.12 s attack input buffering so presses mid-swing or mid-dodge fire immediately on exit.
	if _slash_timer > 0.04 or _dodge_timer > 0.0:
		_slash_buffer_timer = 0.12
		return
	_execute_slash()


func _execute_slash() -> void:
	if _combo_reset_timer > 0.0:
		_combo_step = (_combo_step % 3) + 1
	else:
		_combo_step = 1
	_combo_reset_timer = tuning.slash_combo_reset
	_slash_timer = 0.19
	_slash_buffer_timer = 0.0
	_pulse_squash(Vector2(1.08, 0.95))
	# Subtle forward micro-step lunge (collision-safe against walls/gates and ledges).
	var space_sl: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var edge_ok: bool = true
	if space_sl != null and is_on_floor():
		var probe_orig: Vector3 = global_position + Vector3(float(facing) * 0.42, 0.35, 0.0)
		var eq := PhysicsRayQueryParameters3D.create(probe_orig, probe_orig + Vector3(0.0, -1.2, 0.0), MASK_WORLD)
		eq.exclude = [get_rid()]
		edge_ok = not space_sl.intersect_ray(eq).is_empty()
	if edge_ok:
		move_and_collide(Vector3(float(facing) * 0.30, 0.0, 0.0))
	global_position.z = get_active_lane_z()
	_spawn_slash_arc(_combo_step)
	AudioManager.play_sfx(&"dagger_slash", 0.10)
	var anim: StringName = StringName("slash_%d" % _combo_step)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		current_state = anim
		sprite.speed_scale = 1.0
		sprite.play(anim)
		active_state_changed.emit(anim)
	_perform_slash_hit()


func _spawn_slash_arc(step: int) -> void:
	if _slash_arc_mesh == null:
		return
	_slash_arc_mesh.position = Vector3(float(facing) * 0.28, 1.08, 0.18)
	var tilt: float = -0.28 if step == 1 else (0.35 if step == 2 else -0.58)
	_slash_arc_mesh.scale = Vector3(float(facing), 1.0 if step != 2 else -1.0, 1.0)
	_slash_arc_mesh.rotation = Vector3(0.0, 0.0, tilt * float(facing))
	_slash_arc_mat.albedo_color.a = 0.92
	_slash_arc_mesh.visible = true
	_slash_arc_timer = 0.12


func request_parry() -> void:
	if _is_dead or _is_ledge_hanging or _mantle_active or _ledge_transfer_active or _is_lane_hopping or _parry_cooldown > 0.0:
		return
	if is_carrying_item():
		_set_context_prompt("PRESS [%s] — PUT DOWN CRATE 09 TO PARRY" % _get_interact_key_hint())
		return
	_parry_timer = tuning.parry_window
	_parry_cooldown = tuning.parry_window + tuning.parry_cooldown
	_set_state(&"parry")
	_check_parry_deflect()


func request_shoot() -> void:
	if _is_dead or _in_mind_room or _is_ledge_hanging or _mantle_active or _ledge_transfer_active or _is_lane_hopping:
		return
	if is_carrying_item():
		_set_context_prompt("PRESS [%s] — PUT DOWN CRATE 09 TO SHOOT" % _get_interact_key_hint())
		return
	if _is_reloading or _fire_cooldown > 0.0:
		return
	if ammo_mag <= 0:
		request_reload()
		return
	_update_aim_direction()
	ammo_mag -= 1
	_fire_cooldown = tuning.pistol_fire_interval
	_shoot_anim_timer = 0.28
	AudioManager.play_sfx(&"pistol_shot", 0.06)
	_set_state(&"shoot_aim")
	ammo_changed.emit(ammo_mag, ammo_reserve, _is_reloading)
	_fire_pistol_ray()
	if ammo_mag == 0 and ammo_reserve > 0:
		request_reload()


func request_reload() -> void:
	if _is_dead or is_carrying_item() or _is_reloading or ammo_mag >= tuning.pistol_mag_size or ammo_reserve <= 0:
		return
	_is_reloading = true
	_reload_timer = tuning.pistol_reload_duration
	AudioManager.play_sfx(&"pistol_reload", 0.04)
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
	_update_vfx(delta)

	if _is_dead:
		_is_ledge_hanging = false
		_mantle_active = false
		_active_ledge = null
		_ledge_state = &""
		sprite.position.z = 0.0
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

	if _active_chain != null:
		if not is_instance_valid(_active_chain):
			_active_chain = null
			_refresh_context_prompt()
		else:
			_update_camera(delta)
			return
	elif Input.is_action_just_pressed(&"interact") and try_grab_overlapping_chain():
		_update_camera(delta)
		return

	if _is_ledge_hanging or _mantle_active:
		_process_ledge_hang(delta)
		_update_camera(delta)
		return

	# Fire buffered slash seamlessly once previous swing finishes.
	if not _is_dead and not is_carrying_item() and _slash_buffer_timer > 0.0 and _slash_timer <= 0.04 and _dodge_timer <= 0.0:
		_execute_slash()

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
		var elapsed: float = tuning.dodge_duration - _dodge_timer
		if _afterimage_spawn_step == 1 and elapsed >= 0.09:
			_afterimage_spawn_step = 2
			_spawn_afterimage(1)
		elif _afterimage_spawn_step == 2 and elapsed >= 0.18:
			_afterimage_spawn_step = 3
			_spawn_afterimage(2)
		velocity.y = maxf(velocity.y - tuning.gravity * delta, -tuning.max_fall_speed)
	else:
		if is_on_floor() and _skid_dust_cooldown <= 0.0 and absf(velocity.x) > 3.0 and absf(input_axis) > 0.35 and signf(input_axis) != signf(velocity.x):
			_skid_dust_cooldown = 0.18
			_spawn_foot_dust()
		_process_horizontal_and_wall_run(delta, input_axis)
		_process_jump_and_gravity(delta)

	if _parry_timer > 0.0:
		_check_parry_deflect()

	var pre_vel_y: float = velocity.y
	move_and_slide()
	if pre_vel_y > 0.0 and is_on_ceiling():
		_apply_ceiling_corner_nudge()

	if _try_catch_ledge():
		_update_camera(delta)
		return

	if not _was_on_floor and is_on_floor() and pre_vel_y < -4.0:
		_pulse_squash(Vector2(1.15, 0.85))
		_spawn_foot_dust()
		add_trauma(0.10)
	_was_on_floor = is_on_floor()

	# Strictly enforce active Z-plane lock outside lane hops.
	global_position.z = get_active_lane_z()

	_update_animation_state(input_axis)
	_refresh_context_prompt()
	_update_camera(delta)
	_update_aim_line_visual()


func _tick_timers(delta: float) -> void:
	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	_skid_dust_cooldown = maxf(0.0, _skid_dust_cooldown - delta)
	_wall_run_cooldown = maxf(0.0, _wall_run_cooldown - delta)
	_ledge_regrab_cooldown = maxf(0.0, _ledge_regrab_cooldown - delta)
	_chain_regrab_cooldown = maxf(0.0, _chain_regrab_cooldown - delta)
	_dodge_timer = maxf(0.0, _dodge_timer - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_iframe_timer = maxf(0.0, _iframe_timer - delta)
	_slash_timer = maxf(0.0, _slash_timer - delta)
	_slash_buffer_timer = maxf(0.0, _slash_buffer_timer - delta)
	_combo_reset_timer = maxf(0.0, _combo_reset_timer - delta)
	_parry_timer = maxf(0.0, _parry_timer - delta)
	_parry_cooldown = maxf(0.0, _parry_cooldown - delta)
	_shoot_anim_timer = maxf(0.0, _shoot_anim_timer - delta)
	_hurt_anim_timer = maxf(0.0, _hurt_anim_timer - delta)
	_power_anim_timer = maxf(0.0, _power_anim_timer - delta)
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	_trauma = maxf(0.0, _trauma - delta / maxf(tuning.shake_decay_duration, 0.05))
	_camera_punch_z = move_toward(_camera_punch_z, 0.0, delta * 11.5)

	if _weight_shift_active:
		weight_stamina = maxf(0.0, weight_stamina - tuning.weight_stamina_drain_per_sec * delta)
		if _weight_aura_mesh != null:
			_weight_aura_mesh.visible = true
			var pulse: float = 0.28 + 0.14 * sin(float(Time.get_ticks_msec()) * 0.012)
			_weight_aura_mat.albedo_color = Color(0.95, 0.84, 0.34, pulse) if int(Time.get_ticks_msec() / 180) % 2 == 0 else Color(0.28, 0.92, 1.0, pulse)
		if weight_stamina <= 0.0:
			_weight_shift_active = false
			if _weight_aura_mesh != null:
				_weight_aura_mesh.visible = false
			if _context_prompt.begins_with("WEIGHT SHIFT ACTIVE"):
				_set_context_prompt("")
		weight_shift_changed.emit(_weight_shift_active, weight_stamina, tuning.weight_stamina_max)
	elif weight_stamina < tuning.weight_stamina_max:
		weight_stamina = minf(tuning.weight_stamina_max, weight_stamina + tuning.weight_stamina_regen_per_sec * delta)
		weight_shift_changed.emit(false, weight_stamina, tuning.weight_stamina_max)

	if _is_reloading and not _is_dead:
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
	# Explicit state priority: active ledge, mantle, chain, carry, mind-room, or grounded block wall-run.
	if _is_ledge_hanging or _mantle_active or _active_chain != null or _carry_item != null or _in_mind_room:
		return false
	for z_raw: Variant in _overlapping_wall_zones:
		var z: Node = z_raw as Node
		if z == null or not is_instance_valid(z):
			continue
		if z.has_method(&"contains_mid_band"):
			if bool(z.call(&"contains_mid_band", global_position)):
				return true
		else:
			return true
	# Only fall back to ray detection if no overlapping WallRunZone defines strict mid-band bounds.
	if not _overlapping_wall_zones.is_empty():
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin := Vector3(global_position.x, global_position.y + 1.0, global_position.z + 0.2)
	var target := Vector3(global_position.x, global_position.y + 1.0, global_position.z - 1.5)
	var query := PhysicsRayQueryParameters3D.create(origin, target, MASK_WALL_RUN)
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return false
	var col: Object = hit.get("collider", null)
	if col is Node:
		var cn: Node = col as Node
		if cn.has_meta(&"run_band_min_y") and cn.has_meta(&"run_band_max_y"):
			var bmin: float = float(cn.get_meta(&"run_band_min_y"))
			var bmax: float = float(cn.get_meta(&"run_band_max_y"))
			var ty: float = global_position.y + 0.85
			return ty >= bmin and ty <= bmax
	return true


func _process_horizontal_and_wall_run(delta: float, input_axis: float) -> void:
	var wants_wall_run: bool = (
		not is_on_floor()
		and _wall_run_surface_available
		and absf(input_axis) > 0.15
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
			_pulse_squash(Vector2(0.88, 1.14))
		elif _is_wall_running:
			velocity.y = tuning.wall_kick_up_speed
			velocity.x = float(facing) * tuning.wall_kick_away_speed
			_end_wall_run()
			_jump_buffer_timer = 0.0
			_pulse_squash(Vector2(0.88, 1.14))
		elif is_on_wall():
			var n: Vector3 = get_wall_normal()
			var away_x: float = signf(n.x) if absf(n.x) > 0.1 else float(-facing)
			velocity.y = tuning.wall_kick_up_speed
			velocity.x = away_x * tuning.wall_kick_away_speed
			facing = 1 if away_x > 0.0 else -1
			_jump_buffer_timer = 0.0
			_pulse_squash(Vector2(0.88, 1.14))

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
	_aim_snap_target = null
	_reticle_locked = false
	_reticle_is_bg = false
	_reticle_is_red = false

	var chest_pos: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
	if is_carrying_item():
		_locked_target = null
		_aim_dir = Vector2(float(facing), 0.0)
		reticle_updated.emit(Vector2.ZERO, false, false, false, false)
		return

	# Universal automatic target lock (PC, controller, and Android) with sticky selection & LOS check.
	if _locked_target != null and not _is_enemy_targetable(_locked_target):
		_locked_target = null
	var valid_targets: Array[Node3D] = get_valid_lock_targets()
	if _locked_target == null or not valid_targets.has(_locked_target):
		_locked_target = _pick_best_initial_target(valid_targets)
	if _is_enemy_targetable(_locked_target):
		_aim_snap_target = _locked_target
		_reticle_locked = true
		_reticle_is_bg = absf(_locked_target.global_position.z - tuning.lane_back_z) < 1.0
		_reticle_is_red = _locked_target.has_method(&"is_red_unblockable_active") and bool(_locked_target.call(&"is_red_unblockable_active"))
		var tp: Vector3 = _locked_target.global_position + Vector3(0.0, 1.15, 0.0)
		var dv := Vector2(tp.x - chest_pos.x, tp.y - chest_pos.y)
		if dv.length_squared() > 0.01:
			_aim_dir = dv.normalized()
		if camera != null and not camera.is_position_behind(tp):
			_reticle_screen_pos = camera.unproject_position(tp)
			reticle_updated.emit(_reticle_screen_pos, true, true, _reticle_is_bg, _reticle_is_red)
		else:
			_emit_reticle(chest_pos)
		return

	if _is_touch_mode():
		_aim_dir = Vector2(float(facing), 0.0)
		_emit_reticle(chest_pos)
		return
	var rx: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var stick := Vector2(rx, -ry)
	if stick.length() > 0.25:
		_aim_dir = stick.normalized()
		_emit_reticle(chest_pos)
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
				var delta_v: Vector3 = _last_mouse_aim_world - chest_pos
				var v2 := Vector2(delta_v.x, delta_v.y)
				if v2.length_squared() > 0.01:
					_aim_dir = v2.normalized()
		_emit_reticle(chest_pos)


func _pick_best_initial_target(candidates: Array[Node3D]) -> Node3D:
	if candidates.is_empty():
		return null
	var best_red: Node3D = null
	var best_red_d2: float = INF
	var best_fwd: Node3D = null
	var best_fwd_d2: float = INF
	var best_any: Node3D = null
	var best_any_d2: float = INF
	for en: Node3D in candidates:
		var d2: float = global_position.distance_squared_to(en.global_position)
		if en.has_method(&"is_red_unblockable_active") and bool(en.call(&"is_red_unblockable_active")) and d2 < best_red_d2:
			best_red_d2 = d2
			best_red = en
		if d2 < best_any_d2:
			best_any_d2 = d2
			best_any = en
		var dx: float = en.global_position.x - global_position.x
		if dx * float(facing) >= -0.8 and d2 < best_fwd_d2:
			best_fwd_d2 = d2
			best_fwd = en
	if best_red != null:
		return best_red
	return best_fwd if best_fwd != null else best_any


func _find_screen_snap_enemy(screen_pt: Vector2) -> Node3D:
	if camera == null:
		return null
	var best: Node3D = null
	var best_d2: float = AIM_SNAP_SCREEN_PX * AIM_SNAP_SCREEN_PX
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		var target_pt: Vector3 = en.global_position + Vector3(0.0, 1.15, 0.0)
		if camera.is_position_behind(target_pt):
			continue
		var sp: Vector2 = camera.unproject_position(target_pt)
		var d2: float = sp.distance_squared_to(screen_pt)
		if d2 < best_d2 and chest_distance_ok(en):
			best_d2 = d2
			best = en
	return best


func _try_snap_target_by_ray_dir(chest_pos: Vector3, dir_2d: Vector2) -> void:
	var best: Node3D = null
	var best_dot: float = 0.86 # ~30 degree forgiving cone
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if not chest_distance_ok(en):
			continue
		var tp: Vector3 = en.global_position + Vector3(0.0, 1.15, 0.0)
		var v2 := Vector2(tp.x - chest_pos.x, tp.y - chest_pos.y)
		if v2.length_squared() < 0.04:
			best = en
			break
		var dot_val: float = dir_2d.normalized().dot(v2.normalized())
		if dot_val > best_dot:
			best_dot = dot_val
			best = en
	if best != null:
		_aim_snap_target = best
		_reticle_locked = true
		_reticle_is_bg = absf(best.global_position.z - tuning.lane_back_z) < 1.0
		_reticle_is_red = best.has_method(&"is_red_unblockable_active") and bool(best.call(&"is_red_unblockable_active"))


func chest_distance_ok(en: Node3D) -> bool:
	return global_position.distance_squared_to(en.global_position) <= tuning.pistol_range * tuning.pistol_range


func _emit_reticle(chest_pos: Vector3) -> void:
	if camera == null:
		return
	if _aim_snap_target != null and not _is_enemy_targetable(_aim_snap_target):
		_aim_snap_target = null
	if _aim_snap_target != null and is_instance_valid(_aim_snap_target):
		var tp: Vector3 = _aim_snap_target.global_position + Vector3(0.0, 1.15, 0.0)
		_reticle_screen_pos = camera.unproject_position(tp)
		reticle_updated.emit(_reticle_screen_pos, true, true, _reticle_is_bg, _reticle_is_red)
	elif _is_touch_mode():
		var aim_pt: Vector3 = chest_pos + Vector3(_aim_dir.x, _aim_dir.y, 0.0) * 6.0
		_reticle_screen_pos = camera.unproject_position(aim_pt)
		reticle_updated.emit(_reticle_screen_pos, false, false, false, false)
	else:
		reticle_updated.emit(get_viewport().get_mouse_position(), true, false, false, false)


func _find_auto_aim_target() -> Node3D:
	var my_z: float = get_active_lane_z()
	var max_d2: float = tuning.pistol_range * tuning.pistol_range
	# Priority 1: any live enemy flashing red (including hovering Layer 2 gunship!) for Gun-Parries.
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		var is_red: bool = en.has_method(&"is_red_unblockable_active") and bool(en.call(&"is_red_unblockable_active"))
		if is_red:
			var rdx: float = en.global_position.x - global_position.x
			if rdx * float(facing) >= -0.8 and global_position.distance_squared_to(en.global_position) <= max_d2:
				return en
	var best_fg: Node3D = null
	var best_fg_d2: float = max_d2
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - my_z) < 1.2:
			var dx: float = en.global_position.x - global_position.x
			if dx * float(facing) >= -0.45:
				var d2: float = global_position.distance_squared_to(en.global_position)
				if d2 < best_fg_d2:
					best_fg_d2 = d2
					best_fg = en
	if best_fg != null:
		return best_fg
	return _find_quick_tap_bg_target()


func _find_quick_tap_bg_target() -> Node3D:
	var my_z: float = get_active_lane_z()
	# Always prioritize a red-flashing Layer 2 enemy/boss for instant Gun-Parry.
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - tuning.lane_back_z) < 1.2:
			var is_red: bool = en.has_method(&"is_red_unblockable_active") and bool(en.call(&"is_red_unblockable_active"))
			if is_red and global_position.distance_squared_to(en.global_position) <= AUTO_TARGET_BG_RANGE * AUTO_TARGET_BG_RANGE:
				return en
	# If a live Layer 1 enemy is directly ahead within 6.5 m, prefer foreground.
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - my_z) < 1.2:
			var dx: float = en.global_position.x - global_position.x
			if absf(dx) <= 6.5 and dx * float(facing) >= -0.45:
				return null
	# Otherwise pick nearest live Layer 2 background enemy in facing direction within 22 m.
	var best: Node3D = null
	var best_d2: float = AUTO_TARGET_BG_RANGE * AUTO_TARGET_BG_RANGE
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - tuning.lane_back_z) < 1.2:
			var dx: float = en.global_position.x - global_position.x
			if dx * float(facing) >= -0.5:
				var d2: float = global_position.distance_squared_to(en.global_position)
				if d2 < best_d2:
					best_d2 = d2
					best = en
	return best


func _find_executable_target() -> Node3D:
	var best: Node3D = null
	var best_d2: float = 3.1 * 3.1
	var my_z: float = get_active_lane_z()
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - my_z) > 1.2:
			continue
		if en.has_method(&"is_staggered_executable") and bool(en.call(&"is_staggered_executable")):
			var dx: float = en.global_position.x - global_position.x
			var d2: float = dx * dx
			if d2 <= best_d2:
				best_d2 = d2
				best = en
	return best


func try_execute_finisher() -> bool:
	if _is_dead or _in_mind_room:
		return false
	var target: Node3D = _find_executable_target()
	if target == null:
		return false
	facing = 1 if target.global_position.x >= global_position.x else -1
	if not bool(target.call(&"execute_finisher")):
		return false
	_spawn_hit_sparks(target.global_position + Vector3(0.0, 1.2, 0.16), Vector3(float(facing), 0.25, 0.0))
	AudioManager.play_sfx(&"gun_parry_boom", 0.06, -1.5)
	AudioManager.play_sfx(&"sword_parry_clang", 0.08, -2.0)
	_camera_punch_z = -1.6
	add_trauma(0.35)
	heal(5)
	adjust_lucidity(4)
	finisher_executed.emit(str(target.name))
	GameManager.trigger_hit_stop(0.080, 0.04)
	return true


func _perform_slash_hit() -> void:
	# Slashing an adjacent posture-broken enemy triggers the lethal finisher immediately!
	if try_execute_finisher():
		return
	var dmg: int = tuning.slash_damage_1
	var posture: int = tuning.slash_posture_1
	if _combo_step == 2:
		dmg = tuning.slash_damage_2
		posture = tuning.slash_posture_2
	elif _combo_step == 3:
		dmg = tuning.slash_damage_3
		posture = tuning.slash_posture_3
	# Torso-centered box hitbox from X = -0.45 m to +2.0 m in facing direction (hits point-blank overlap!).
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(2.45, 2.10, 1.80)
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = box
	params.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(float(facing) * 0.775, 1.05, 0.0))
	params.collision_mask = MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
	params.exclude = [get_rid()]
	var hits: Array[Dictionary] = space.intersect_shape(params, 8)
	var hit_ids: Dictionary = {}
	var hit_any: bool = false
	var hit_heavy: bool = false
	for h: Dictionary in hits:
		var collider: Object = h.get("collider")
		if collider == null or hit_ids.has(collider.get_instance_id()):
			continue
		hit_ids[collider.get_instance_id()] = true
		if ("is_dead" in collider and bool(collider.get("is_dead"))) or ("is_surrendered" in collider and bool(collider.get("is_surrendered"))):
			continue
		if collider is Node:
			var brain: PopEnemyBrain = (collider as Node).get_node_or_null(^"PopBrain") as PopEnemyBrain
			if brain != null and brain.try_guard(global_position.x):
				_spawn_hit_sparks((collider as Node3D).global_position + Vector3(-float(facing) * 0.4, 1.25, 0.1), Vector3(-float(facing), 0.6, 0.0))
				velocity.x = -float(facing) * 3.0
				continue
		if collider.has_method(&"take_melee_hit"):
			var was_flank: bool = false
			if collider is Node3D and "_facing" in collider:
				var ef: int = int(collider.get("_facing"))
				was_flank = (global_position.x - (collider as Node3D).global_position.x) * float(ef) < 0.0
			var pre_posture: int = int(collider.get("posture")) if "posture" in collider else 0
			var max_p: int = int(collider.get("max_posture")) if "max_posture" in collider else 100
			collider.call(&"take_melee_hit", dmg, posture)
			var post_posture: int = int(collider.get("posture")) if "posture" in collider else 0
			if was_flank or (pre_posture < max_p and post_posture >= max_p):
				hit_heavy = true
			hit_any = true
			if collider is Node3D:
				_spawn_hit_sparks((collider as Node3D).global_position + Vector3(0.0, 1.15, 0.1), Vector3(float(facing), 0.25, 0.0))
	if hit_any:
		AudioManager.play_sfx(&"hit_thud", 0.08)
		add_trauma(0.14 if hit_heavy else 0.08)
		GameManager.trigger_hit_stop(0.055 if hit_heavy else 0.035)


func _check_parry_deflect() -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(2.75, 2.20, 1.90)
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = box
	params.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(float(facing) * 0.85, 1.1, 0.0))
	params.collision_mask = MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
	params.exclude = [get_rid()]
	for h: Dictionary in space.intersect_shape(params, 6):
		var collider: Object = h.get("collider")
		if collider != null and collider.has_method(&"try_sword_deflect"):
			if bool(collider.call(&"try_sword_deflect")):
				stone_recall_energy = minf(100.0, stone_recall_energy + tuning.parry_stone_recall_refill)
				adjust_lucidity(tuning.parry_lucidity_finisher)
				add_trauma(0.22)
				AudioManager.play_sfx(&"sword_parry_clang", 0.06)
				if collider is Node3D:
					_spawn_hit_sparks((collider as Node3D).global_position + Vector3(0.0, 1.15, 0.15), Vector3(float(facing), 0.4, 0.0))
				parry_triggered.emit(true)
				GameManager.trigger_hit_stop(0.080)
				return


func _find_point_blank_enemy() -> Node3D:
	var my_z: float = get_active_lane_z()
	var best: Node3D = null
	var best_d2: float = POINT_BLANK_RANGE * POINT_BLANK_RANGE
	for node: Node in get_tree().get_nodes_in_group(&"enemy"):
		var en: Node3D = node as Node3D
		if not _is_enemy_targetable(en):
			continue
		if absf(en.global_position.z - my_z) > 1.2:
			continue
		var dx: float = en.global_position.x - global_position.x
		if dx * float(facing) < -0.45:
			continue
		var d2: float = global_position.distance_squared_to(en.global_position)
		if d2 <= best_d2:
			best_d2 = d2
			best = en
	return best


func _apply_pistol_hit_on_collider(collider: Object, hit_pos: Vector3, _start_pos: Vector3, allow_headshot: bool = true) -> void:
	if collider == null:
		return
	if ("is_dead" in collider and bool(collider.get("is_dead"))) or ("is_surrendered" in collider and bool(collider.get("is_surrendered"))):
		return
	if collider.has_method(&"is_red_unblockable_active") and bool(collider.call(&"is_red_unblockable_active")):
		if collider.has_method(&"apply_gun_parry"):
			collider.call(&"apply_gun_parry", tuning.gun_parry_stun_duration)
		gun_parry_fired.emit(str(collider.name))
		AudioManager.play_sfx(&"gun_parry_boom", 0.05)
		add_trauma(0.22)
		_spawn_hit_sparks(hit_pos, Vector3(float(facing), 0.3, 0.0))
		GameManager.trigger_hit_stop(0.080)
	elif collider.has_method(&"take_bullet_hit"):
		var exposed_weak: bool = collider.has_method(&"is_staggered_executable") and bool(collider.call(&"is_staggered_executable"))
		var is_head: bool = (allow_headshot and (collider is Node3D) and (hit_pos.y > (collider as Node3D).global_position.y + 1.45)) or exposed_weak
		var dmg: int = tuning.pistol_damage_headshot if is_head else tuning.pistol_damage_body
		collider.call(&"take_bullet_hit", dmg, is_head)
		AudioManager.play_sfx(&"hit_thud", 0.08, -3.0)
		_spawn_hit_sparks(hit_pos, Vector3(float(facing), 0.2, 0.0))


func _fire_pistol_ray() -> void:
	# Start pistol shot from chest center so point-blank enemies never slip behind the muzzle.
	var start: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
	var tracer_end: Vector3 = start + Vector3(_aim_dir.x, _aim_dir.y, 0.0) * tuning.pistol_range

	# 1. Guaranteed point-blank check (< 1.6 m) for close-range Gun Parries & shots (body dmg unless staggered).
	var pb_enemy: Node3D = _find_point_blank_enemy()
	if pb_enemy != null:
		var pb_hit_pos: Vector3 = pb_enemy.global_position + Vector3(0.0, 1.15, 0.0)
		_apply_pistol_hit_on_collider(pb_enemy, pb_hit_pos, start, false)
		_spawn_tracer(start, pb_hit_pos)
		add_trauma(0.14)
		return

	# 2. Snapped Layer 1 / Layer 2 target with strict wall LOS check (never shoots through solid walls!).
	var locked_target: Node3D = _aim_snap_target if _is_enemy_targetable(_aim_snap_target) else null
	if locked_target == null and _aim_snap_target != null:
		_aim_snap_target = null
	if locked_target != null:
		if _has_line_of_sight_to_enemy(locked_target):
			var allow_hs: bool = false
			var aim_y_off: float = 1.25
			if not _is_touch_mode() and camera != null:
				var mpos_hs: Vector2 = get_viewport().get_mouse_position()
				var ro_hs: Vector3 = camera.project_ray_origin(mpos_hs)
				var rd_hs: Vector3 = camera.project_ray_normal(mpos_hs)
				if absf(rd_hs.z) > 0.0001:
					var t_hs: float = (locked_target.global_position.z - ro_hs.z) / rd_hs.z
					if t_hs > 0.0:
						var mw_hs: Vector3 = ro_hs + rd_hs * t_hs
						if absf(mw_hs.x - locked_target.global_position.x) <= 0.85 and mw_hs.y >= locked_target.global_position.y + 1.50 and mw_hs.y <= locked_target.global_position.y + 2.45:
							allow_hs = true
							aim_y_off = 1.70
			var target_pos: Vector3 = locked_target.global_position + Vector3(0.0, aim_y_off, 0.0)
			_apply_pistol_hit_on_collider(locked_target, target_pos, start, allow_hs)
			_spawn_tracer(start, target_pos)
			add_trauma(0.14)
			return

	# 3. Free-aim raycast with hit_from_inside = true + Layer 2 camera snap fallback (rewards manual 1.3x headshots!).
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(
		start, tracer_end, MASK_WORLD | MASK_ENEMY_L1 | MASK_ENEMY_L2 | MASK_INTERACTABLES
	)
	q.hit_from_inside = true
	q.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty() and camera != null and not _is_touch_mode():
		var mpos: Vector2 = get_viewport().get_mouse_position()
		var c_orig: Vector3 = camera.project_ray_origin(mpos)
		var c_end: Vector3 = c_orig + camera.project_ray_normal(mpos) * 45.0
		var bg_q := PhysicsRayQueryParameters3D.create(c_orig, c_end, MASK_ENEMY_L2 | MASK_INTERACTABLES)
		bg_q.hit_from_inside = true
		var bg_hit: Dictionary = space.intersect_ray(bg_q)
		if not bg_hit.is_empty():
			hit = bg_hit
	if not hit.is_empty():
		tracer_end = hit.get("position", tracer_end)
		_apply_pistol_hit_on_collider(hit.get("collider"), tracer_end, start, not _is_touch_mode())
	_spawn_tracer(start, tracer_end)
	add_trauma(0.14)


func _spawn_tracer(from_pos: Vector3, to_pos: Vector3) -> void:
	var idx: int = _tracer_cursor
	_tracer_cursor = (_tracer_cursor + 1) % TRACER_POOL_SIZE
	var mesh_node: MeshInstance3D = _tracers[idx]
	var diff: Vector3 = to_pos - from_pos
	var dist: float = maxf(diff.length(), 0.25)
	mesh_node.global_position = from_pos + diff * 0.5
	mesh_node.scale = Vector3(dist, 1.35, 1.35)
	if absf(diff.z) < 0.01:
		mesh_node.rotation = Vector3(0.0, 0.0, atan2(diff.y, diff.x))
	else:
		mesh_node.look_at(to_pos, Vector3.UP)
		mesh_node.rotate_object_local(Vector3.UP, PI * 0.5)
	mesh_node.visible = true
	_tracer_timers[idx] = 0.08


func _spawn_hit_sparks(pos: Vector3, dir_vec: Vector3 = Vector3(1.0, 0.25, 0.0)) -> void:
	if _spark_burst_cpu != null:
		_spark_burst_cpu.global_position = pos
		_spark_burst_cpu.direction = dir_vec.normalized()
		_spark_burst_cpu.restart()
		_spark_burst_cpu.emitting = true
	for k: int in 4:
		var idx: int = _spark_cursor
		_spark_cursor = (_spark_cursor + 1) % SPARK_POOL_SIZE
		var m: MeshInstance3D = _sparks[idx]
		m.global_position = pos
		m.visible = true
		var ang: float = float(k) * 1.57 + float(Time.get_ticks_msec() % 100) * 0.02
		_spark_vels[idx] = Vector3(cos(ang) * 4.0, sin(ang) * 3.5 + 1.2, 0.4)
		_spark_timers[idx] = 0.14


func _spawn_foot_dust() -> void:
	var idx: int = _dust_cursor
	_dust_cursor = (_dust_cursor + 1) % DUST_POOL_SIZE
	var ds: Sprite3D = _dust_pool[idx]
	if ds.texture == null:
		return
	ds.global_position = Vector3(global_position.x - float(facing) * 0.24, global_position.y + 0.34, global_position.z + 0.14)
	ds.flip_h = facing < 0
	ds.frame = 0
	ds.modulate = Color(1.0, 0.96, 0.90, 0.90)
	ds.scale = Vector3.ONE * 0.82
	ds.visible = true
	_dust_timers[idx] = FOOT_DUST_DURATION
	if is_on_floor():
		# Use the existing core footstep cue; generated material-specific pack was removed.
		AudioManager.play_sfx(&"footstep_wet", 0.14, -10.0)


func _update_vfx(delta: float) -> void:
	for i: int in SPARK_POOL_SIZE:
		if _spark_timers[i] > 0.0:
			_spark_timers[i] -= delta
			_sparks[i].global_position += _spark_vels[i] * delta
			_spark_vels[i].y -= 10.0 * delta
			if _spark_timers[i] <= 0.0:
				_sparks[i].visible = false

	for i: int in DUST_POOL_SIZE:
		if _dust_timers[i] > 0.0:
			_dust_timers[i] -= delta
			var ds: Sprite3D = _dust_pool[i]
			var prog: float = clampf(1.0 - (_dust_timers[i] / FOOT_DUST_DURATION), 0.0, 1.0)
			ds.frame = mini(int(floorf(prog * float(FOOT_DUST_FRAMES))), FOOT_DUST_FRAMES - 1)
			var sc: float = lerpf(0.82, 1.18, prog)
			ds.scale = Vector3(sc, sc, 1.0)
			ds.global_position.y += 0.22 * delta
			ds.modulate.a = 0.90 * (1.0 - pow(prog, 2.2))
			if _dust_timers[i] <= 0.0:
				ds.visible = false

	if _slash_arc_timer > 0.0 and _slash_arc_mesh != null:
		_slash_arc_timer -= delta
		_slash_arc_mat.albedo_color.a = clampf(_slash_arc_timer / 0.12, 0.0, 1.0) * 0.92
		if _slash_arc_timer <= 0.0:
			_slash_arc_mesh.visible = false

	if _recall_ripple_timer > 0.0 and _recall_ripple_mesh != null:
		_recall_ripple_timer -= delta
		var r_progress: float = 1.0 - clampf(_recall_ripple_timer / 0.45, 0.0, 1.0)
		var r_scale: float = 0.5 + r_progress * 4.5
		_recall_ripple_mesh.scale = Vector3(r_scale, r_scale, 1.0)
		_recall_ripple_mat.albedo_color.a = (1.0 - r_progress) * 0.85
		if _recall_ripple_timer <= 0.0:
			_recall_ripple_mesh.visible = false


func _update_tracers(delta: float) -> void:
	for i: int in TRACER_POOL_SIZE:
		if _tracer_timers[i] > 0.0:
			_tracer_timers[i] -= delta
			if _tracer_timers[i] <= 0.0:
				_tracers[i].visible = false


func _update_aim_line_visual() -> void:
	if aim_line == null:
		return
	aim_line.visible = false


func _update_camera(delta: float) -> void:
	var target_z: float = get_active_lane_z() + (
		tuning.camera_wall_run_z_offset if _is_wall_running else tuning.camera_z_offset
	) + _camera_punch_z
	# 2.5D framing: velocity look-ahead, vertical hop deadzone, and slight back-lane dolly-back.
	var vel_look: float = clampf(velocity.x * 0.32, -2.4, 2.4) if not _is_wall_running else 0.0
	var target_pos := Vector3(
		global_position.x + float(facing) * tuning.camera_look_ahead_x + vel_look,
		global_position.y + tuning.camera_y_offset,
		target_z
	)
	if active_lane == 1 and not _is_wall_running:
		target_pos.z += 1.15
	if absf(target_pos.y - camera_rig.global_position.y) < 0.38:
		target_pos.y = camera_rig.global_position.y
	if is_finite(camera_min_x) and is_finite(camera_max_x) and camera_max_x >= camera_min_x:
		target_pos.x = clampf(target_pos.x, camera_min_x, camera_max_x)
	if is_finite(camera_min_y) and is_finite(camera_max_y) and camera_max_y >= camera_min_y:
		target_pos.y = clampf(target_pos.y, camera_min_y, camera_max_y)
	var wx: float = 1.0 - exp(-tuning.camera_damp_weight * delta)
	var wy: float = 1.0 - exp(-4.5 * delta)
	var wz: float = 1.0 - exp(-5.5 * delta)
	camera_rig.global_position = Vector3(
		lerpf(camera_rig.global_position.x, target_pos.x, wx),
		lerpf(camera_rig.global_position.y, target_pos.y, wy),
		lerpf(camera_rig.global_position.z, target_pos.z, wz)
	)
	# Slight turn toward the direction of travel exposes the side faces of ledges (2.5D depth).
	camera_rig.rotation.y = lerpf(camera_rig.rotation.y, -float(facing) * deg_to_rad(3.0), 1.0 - exp(-2.2 * delta))
	var shake: float = _trauma * _trauma * tuning.shake_max_offset
	if shake > 0.001:
		var t_ms: float = float(Time.get_ticks_msec()) * 0.045
		camera.h_offset = sin(t_ms * 1.7) * shake
		camera.v_offset = cos(t_ms * 2.3) * shake
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func _update_animation_state(input_axis: float) -> void:
	if _is_ledge_hanging or _mantle_active:
		_set_state(_ledge_state if _ledge_state != &"" else &"ledge_hang")
	elif _is_dead:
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

	# Velocity-synced playback speed and lightweight boot-contact dust puffs.
	if current_state == &"run" or current_state == &"walk":
		sprite.speed_scale = clampf(absf(velocity.x) / maxf(tuning.sprint_speed, 1.0), 0.55, 1.25)
		var f: int = sprite.frame
		var f_count: int = sprite.sprite_frames.get_frame_count(current_state) if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(current_state) else 0
		var is_contact: bool = (f == 0 or f == 4) if f_count >= 8 else (f == 1 or f == 4)
		if is_contact and f != _last_run_dust_frame and is_on_floor():
			_last_run_dust_frame = f
			_spawn_foot_dust()
		elif not is_contact:
			_last_run_dust_frame = -1
	elif current_state == &"wall_run":
		sprite.speed_scale = 1.0
		var wf: int = sprite.frame
		if (wf == 1 or wf == 4) and wf != _last_run_dust_frame:
			_last_run_dust_frame = wf
			_spawn_foot_dust()
		elif wf != 1 and wf != 4:
			_last_run_dust_frame = -1
	elif current_state == &"idle":
		# Keep idle strictly on frame 0 so procedural breathing drives life with zero morph flicker.
		sprite.speed_scale = 0.0
		sprite.frame = 0
		_last_run_dust_frame = -1
	else:
		sprite.speed_scale = 1.0
		_last_run_dust_frame = -1


func _set_state(next_state: StringName) -> void:
	if current_state == next_state:
		return
	current_state = next_state
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(next_state):
		if next_state == &"idle":
			sprite.play(next_state)
			sprite.pause()
			sprite.frame = 0
		else:
			sprite.play(next_state)
	active_state_changed.emit(current_state)


func _refresh_context_prompt() -> void:
	var next_prompt: String = ""
	if is_carrying_item():
		next_prompt = "CARRYING CRATE 09 • [E] SET DOWN TO FIGHT"
	elif _active_chain != null and is_instance_valid(_active_chain):
		next_prompt = "[A/D] SWING  •  [W/S] CLIMB  •  [SPACE] JUMP  •  [E] DROP"
	elif _is_ledge_hanging or _mantle_active:
		if _ledge_blocked_prompt_timer > 0.0:
			next_prompt = "CEILING BLOCKED • SHIMMY CLEAR"
		elif _active_ledge != null and _active_ledge.connected_chain != null:
			next_prompt = "LEDGE • [A/D] SHIMMY • [SPACE/W] CLIMB • [S] DROP • [E] CHAIN"
		else:
			next_prompt = "LEDGE • [A/D] SHIMMY • [SPACE/W] CLIMB • [S] DROP"
	elif _is_wall_running:
		next_prompt = "WALL-RUNNING • TAP [JUMP] TO LEAP"
	elif not _overlapping_recall_zones.is_empty():
		var rz: Node = _overlapping_recall_zones[0]
		var solved: bool = ("is_lie_broken" in rz) and bool(rz.get("is_lie_broken"))
		next_prompt = (
			"STONE RECALL • [Q] REVIEW MIND ROOM"
			if solved
			else "STONE RECALL • [Q] ENTER MIND ROOM (-6 LUCIDITY)"
		)
	elif not _overlapping_portals.is_empty():
		var dest_label: String = "LAYER 2 (BACK)" if active_lane == 0 else "LAYER 1 (FRONT)"
		next_prompt = "LANE PORTAL • [V / S+SPACE] TO %s" % dest_label
	elif can_grab_chain():
		next_prompt = "[E] GRAB CHAIN"
	elif _wall_run_surface_available and not is_on_floor():
		next_prompt = "MOVE INTO WALL TO WALL-RUN"
	_set_context_prompt(next_prompt)


func _set_context_prompt(text: String) -> void:
	if _context_prompt == text:
		return
	_context_prompt = text
	context_prompt_changed.emit(_context_prompt)
