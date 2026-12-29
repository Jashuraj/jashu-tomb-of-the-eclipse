class_name BossSandWarden
extends CharacterBody3D
## Boss 1: The Sand Warden (240 HP / 100 Posture, 2 phases).
## Phase 1: Pillar Thrust (Sword Parry) & Red Sweeping Sand Slam (Gun-Parry).
## Phase 2 (<= 50% HP): Roar transition + telegraphed vertical falling sand-wave hazard lanes.

signal engaged()
signal stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool)
signal phase_changed(new_phase: int)
signal sand_slam_telegraphed(is_red: bool)
signal defeated(gold_drop: int)

const SHEET_PATH: String = "res://assets/sprites/enemies/boss_sand_warden_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/boss_sand_warden_sheet_meta.json"
const ROAR_VO_PATH: String = "res://assets/audio/vo/l5_warden_roar.wav"
const FRAME_SIZE: int = 320
const GRAVITY: float = 24.0

@export var max_hp: int = 240
@export var max_posture: int = 100
@export var move_speed: float = 3.0
@export var attack_damage: int = 20
@export var gold_drop: int = 300
@export var arena_min_x: float = 96.0
@export var arena_max_x: float = 140.0

var hp: int = 240
var posture: int = 0
var phase: int = 1
var is_engaged: bool = false
var is_dead: bool = false

var _facing: int = -1
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.2
var _attack_count: int = 0
var _current_attack_is_red: bool = false
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _has_dealt_hit: bool = false
var _hit_flash_timer: float = 0.0
var _sand_wave_cooldown: float = 3.6
var _spawn_pos: Vector3 = Vector3.ZERO
var _hazards: Array[Dictionary] = []
var _hazard_root: Node3D = null
var _danger_floor_strip: MeshInstance3D = null
var _danger_floor_mat: StandardMaterial3D = null
var _maul_flare_root: Node3D = null
var _maul_flare_mat: StandardMaterial3D = null
var _amber_glint: Node3D = null
var _execute_label: Label3D = null
var _knockback_vx: float = 0.0
var _steel_cue_played: bool = false
var _flare_pulse: float = 0.0
var _audio: EnemyAudioComponent = null
var _base_max_hp: int = 240
var _base_max_posture: int = 100
var _base_damage: int = 20
var _attack_speed_mult: float = 1.0
var _parry_window_scale: float = 1.0
var _stagger_duration_s: float = 2.0
var _finisher_damage_cap_pct: float = 0.35
var _phase2_hp_ratio: float = 0.50
var _phase3_hp_ratio: float = 0.25
var _unblockable_frequency: float = 0.50
var _enrage_combo_chain: int = 1
var _combo_remaining: int = 0
var _p2_adds: Array[Node3D] = []
var _p2_adds_activated: bool = false
var _tuning_applied: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	_spawn_pos = global_position
	_base_max_hp = max_hp
	_base_max_posture = max_posture
	_base_damage = attack_damage
	hp = max_hp
	var fb: Dictionary = LevelJsonApplier.get_boss_tuning_fallback("s1_l05")
	if not fb.is_empty() and not _tuning_applied:
		apply_boss_tuning(fb)
	DifficultyConfig.apply_to_enemy(self)
	_configure_sprite()
	_build_telegraph_cues()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"boss_sand_warden", true)
	_hazard_root = Node3D.new()
	_hazard_root.name = "SandWaveHazards"
	_hazard_root.top_level = true
	add_child(_hazard_root)
	_hazard_root.global_transform = Transform3D.IDENTITY
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	_clear_hazards()


func _build_telegraph_cues() -> void:
	# Flush glowing crimson floor danger zone strip (NO translucent red square wall!).
	_danger_floor_mat = StandardMaterial3D.new()
	_danger_floor_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_danger_floor_mat.albedo_color = Color(0.96, 0.14, 0.10, 0.56)
	_danger_floor_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_danger_floor_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_danger_floor_strip = MeshInstance3D.new()
	_danger_floor_strip.name = "SlamDangerZoneFloor"
	var fbm := PlaneMesh.new()
	fbm.size = Vector2(3.6, 1.8)
	_danger_floor_strip.mesh = fbm
	_danger_floor_strip.material_override = _danger_floor_mat
	_danger_floor_strip.position = Vector3(_facing * 1.55, 0.05, 0.0)
	_danger_floor_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_danger_floor_strip.visible = false
	add_child(_danger_floor_strip)

	# Sharp 4-point crimson-gold glint flare positioned at the raised obelisk maul tip.
	_maul_flare_root = Node3D.new()
	_maul_flare_root.name = "MaulTipFlare"
	_maul_flare_root.position = Vector3(_facing * 0.95, 2.38, 0.14)
	_maul_flare_root.visible = false
	_maul_flare_mat = StandardMaterial3D.new()
	_maul_flare_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_maul_flare_mat.albedo_color = Color(1.0, 0.42, 0.16, 0.96)
	_maul_flare_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_maul_flare_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_maul_flare_mat.no_depth_test = true
	var qh := QuadMesh.new()
	qh.size = Vector2(1.45, 0.14)
	var fh := MeshInstance3D.new()
	fh.mesh = qh
	fh.material_override = _maul_flare_mat
	fh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_maul_flare_root.add_child(fh)
	var qv := QuadMesh.new()
	qv.size = Vector2(0.14, 1.25)
	var fv := MeshInstance3D.new()
	fv.mesh = qv
	fv.material_override = _maul_flare_mat
	fv.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_maul_flare_root.add_child(fv)
	var qcore := QuadMesh.new()
	qcore.size = Vector2(0.32, 0.32)
	var fc := MeshInstance3D.new()
	fc.mesh = qcore
	fc.rotation_degrees = Vector3(0.0, 0.0, 45.0)
	fc.material_override = _maul_flare_mat
	fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_maul_flare_root.add_child(fc)
	add_child(_maul_flare_root)

	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 1.15, 0.11)
	_amber_glint.position = Vector3(float(_facing) * 0.95, 1.95, 0.16)
	add_child(_amber_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(3.05)
	add_child(_execute_label)


func is_staggered_executable() -> bool:
	return (not is_dead) and _state == &"stagger" and posture >= max_posture


func apply_boss_tuning(tuning: Dictionary) -> void:
	if _tuning_applied or tuning.is_empty():
		return
	_tuning_applied = true
	if tuning.has("hp_mult"):
		max_hp = maxi(1, int(roundf(float(_base_max_hp) * float(tuning["hp_mult"]))))
		hp = max_hp
	if tuning.has("posture_mult"):
		max_posture = maxi(1, int(roundf(float(_base_max_posture) * float(tuning["posture_mult"]))))
	if tuning.has("damage_mult"):
		attack_damage = maxi(1, int(roundf(float(_base_damage) * float(tuning["damage_mult"]))))
	if tuning.has("attack_speed_mult"):
		_attack_speed_mult = clampf(float(tuning["attack_speed_mult"]), 0.5, 2.5)
	if tuning.has("parry_window_scale"):
		_parry_window_scale = clampf(float(tuning["parry_window_scale"]), 0.4, 1.5)
	if tuning.has("stagger_duration_s"):
		_stagger_duration_s = clampf(float(tuning["stagger_duration_s"]), 0.6, 4.0)
	if tuning.has("finisher_damage_cap_pct"):
		_finisher_damage_cap_pct = clampf(float(tuning["finisher_damage_cap_pct"]), 0.05, 0.5)
	if tuning.has("phase2_hp_ratio"):
		_phase2_hp_ratio = clampf(float(tuning["phase2_hp_ratio"]), 0.35, 0.85)
	if tuning.has("phase3_hp_ratio"):
		_phase3_hp_ratio = clampf(float(tuning["phase3_hp_ratio"]), 0.10, 0.45)
	if tuning.has("unblockable_frequency"):
		_unblockable_frequency = clampf(float(tuning["unblockable_frequency"]), 0.1, 0.9)
	if tuning.has("enrage_combo_chain"):
		_enrage_combo_chain = maxi(1, int(tuning["enrage_combo_chain"]))
	if tuning.has("arena_bounds") and (tuning["arena_bounds"] as Array).size() >= 2:
		var ab: Array = tuning["arena_bounds"] as Array
		arena_min_x = float(ab[0])
		arena_max_x = float(ab[1])


func register_p2_add(add_node: Node3D) -> void:
	if add_node == null or _p2_adds.has(add_node):
		return
	_p2_adds.append(add_node)
	if add_node is CollisionObject3D:
		add_node.set_meta(&"orig_col_layer", (add_node as CollisionObject3D).collision_layer)
	_set_add_active(add_node, false)


func _set_add_active(add_node: Node3D, active: bool) -> void:
	if add_node == null or not is_instance_valid(add_node):
		return
	add_node.visible = active
	add_node.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if add_node is CollisionObject3D:
		var orig_l: int = int(add_node.get_meta(&"orig_col_layer", 4))
		(add_node as CollisionObject3D).collision_layer = orig_l if active else 0


func _activate_p2_adds() -> void:
	if _p2_adds_activated:
		return
	_p2_adds_activated = true
	for add_n: Node3D in _p2_adds:
		if add_n != null and is_instance_valid(add_n):
			_set_add_active(add_n, true)
			CombatTelegraphFX.spawn_death_dust_puff(self, add_n.global_position)


func _hide_p2_adds() -> void:
	_p2_adds_activated = false
	for add_n: Node3D in _p2_adds:
		if add_n != null and is_instance_valid(add_n):
			_set_add_active(add_n, false)


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	posture = 0
	var capped: int = mini(85, maxi(20, int(roundf(float(max_hp) * _finisher_damage_cap_pct))))
	take_melee_hit(capped, 0)
	if not is_dead:
		_state = &"idle"
		_attack_cooldown = maxf(0.45, 0.9 / _attack_speed_mult)
		sprite.play(&"idle")
	return true


func _set_red_telegraph_visible(show: bool) -> void:
	if _danger_floor_strip != null:
		_danger_floor_strip.visible = show
		_danger_floor_strip.position.x = float(_facing) * 1.55
	if _maul_flare_root != null:
		_maul_flare_root.visible = show
		_maul_flare_root.position.x = float(_facing) * 0.95
	if not show and _amber_glint != null:
		_amber_glint.visible = false


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.scale = Vector3.ONE
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(SHEET_PATH) and FileAccess.file_exists(META_PATH):
		var sheet: Texture2D = load(SHEET_PATH)
		sprite.sprite_frames = _build_packed_frames(sheet)
	else:
		sprite.sprite_frames = _build_procedural_frames()
	sprite.play(&"idle")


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
	var cell_px: int = int(meta.get("frame_size", FRAME_SIZE))
	var anims: Dictionary = meta.get("animations", {})
	var anim_defs: Array = [
		["idle", "idle", 6.0, true],
		["walk", "walk", 8.0, true],
		["thrust", "thrust", 10.0, false],
		["slam_red", "slam_red", 7.5, false],
		["red_slam", "slam_red", 7.5, false],
		["stagger", "stagger", 5.0, true],
		["roar", "stagger", 4.0, false],
		["death", "death", 6.0, false],
	]
	for entry: Array in anim_defs:
		var anim_name: StringName = StringName(str(entry[0]))
		var src_key: String = str(entry[1])
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(entry[2]))
		sf.set_animation_loop(anim_name, bool(entry[3]))
		var cells: Array = anims.get(src_key, {}).get("frames", [])
		if cells.is_empty():
			cells = anims.get("idle", {}).get("frames", [[0, 0]])
		for pair: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(pair[0]) * cell_px, int(pair[1]) * cell_px, cell_px, cell_px)
			sf.add_frame(anim_name, atlas)
	const ROAR_STRIP := "res://assets/sprites/enemies/boss_sand_warden_roar_strip.png"
	const ROAR_META := "res://assets/sprites/enemies/boss_sand_warden_roar_strip_meta.json"
	if ResourceLoader.exists(ROAR_STRIP) and FileAccess.file_exists(ROAR_META):
		var rtex: Texture2D = load(ROAR_STRIP) as Texture2D
		var rf: FileAccess = FileAccess.open(ROAR_META, FileAccess.READ)
		if rtex != null and rf != null:
			var rp: Variant = JSON.parse_string(rf.get_as_text())
			rf.close()
			if typeof(rp) == TYPE_DICTIONARY:
				var rd: Dictionary = rp as Dictionary
				var rcell: int = int(rd.get("cell_size", cell_px))
				var rframes: Array = rd.get("animations", {}).get("roar", {}).get("frames", [])
				if not rframes.is_empty():
					if sf.has_animation(&"roar"):
						sf.remove_animation(&"roar")
					sf.add_animation(&"roar")
					sf.set_animation_speed(&"roar", 6.0)
					sf.set_animation_loop(&"roar", false)
					for pair: Variant in rframes:
						var rat := AtlasTexture.new()
						rat.atlas = rtex
						rat.region = Rect2(int(pair[0]) * rcell, int(pair[1]) * rcell, rcell, rcell)
						sf.add_frame(&"roar", rat)
	return sf


func _paint_rect(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	for y: int in range(maxi(0, y0), mini(FRAME_SIZE, y1)):
		for x: int in range(maxi(0, x0), mini(FRAME_SIZE, x1)):
			img.set_pixel(x, y, col)


func _make_pose_tex(eye_col: Color, body_col: Color, trim_col: Color, pose: StringName) -> ImageTexture:
	var img: Image = Image.create(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if pose == &"death":
		_paint_rect(img, 36, 204, 220, 248, body_col.darkened(0.35))
		_paint_rect(img, 58, 194, 196, 206, trim_col.darkened(0.25))
		return ImageTexture.create_from_image(img)
	var crouch: int = 20 if pose == &"stagger" else (0 if pose != &"roar" else -8)
	# Legs & sandstone plinth boots
	_paint_rect(img, 86, 178 + crouch, 118, 248, body_col.darkened(0.18))
	_paint_rect(img, 138, 178 + crouch, 170, 248, body_col.darkened(0.18))
	# Heavy armored kilt & torso
	_paint_rect(img, 76, 118 + crouch, 180, 186 + crouch, body_col)
	_paint_rect(img, 72, 112 + crouch, 184, 126 + crouch, trim_col)
	_paint_rect(img, 62, 62 + crouch, 194, 118 + crouch, body_col.lightened(0.06))
	# Broad sculpted shoulders
	_paint_rect(img, 42, 66 + crouch, 76, 108 + crouch, trim_col)
	_paint_rect(img, 180, 66 + crouch, 214, 108 + crouch, trim_col)
	# Nemes jackal/warden crown & head
	_paint_rect(img, 96, 22 + crouch, 160, 68 + crouch, trim_col.lightened(0.08))
	_paint_rect(img, 106, 32 + crouch, 150, 64 + crouch, body_col.darkened(0.28))
	_paint_rect(img, 112, 42 + crouch, 126, 50 + crouch, eye_col)
	_paint_rect(img, 132, 42 + crouch, 146, 50 + crouch, eye_col)
	# Chest scarab core
	_paint_rect(img, 116, 80 + crouch, 140, 104 + crouch, eye_col)
	# Weapon / sand gauntlet pose
	if pose == &"thrust":
		_paint_rect(img, 18, 86, 92, 108, trim_col.lightened(0.12))
		_paint_rect(img, 6, 82, 24, 112, Color(0.95, 0.85, 0.50, 1.0))
	elif pose == &"red_slam":
		_paint_rect(img, 24, 24, 70, 96, Color(1.0, 0.22, 0.16, 1.0))
		_paint_rect(img, 182, 28, 226, 98, Color(1.0, 0.22, 0.16, 1.0))
	elif pose == &"roar":
		_paint_rect(img, 36, 18, 66, 78, trim_col)
		_paint_rect(img, 190, 18, 220, 78, trim_col)
	else:
		_paint_rect(img, 42, 104 + crouch, 64, 166 + crouch, body_col.darkened(0.1))
		_paint_rect(img, 192, 104 + crouch, 214, 166 + crouch, body_col.darkened(0.1))
	return ImageTexture.create_from_image(img)


func _build_procedural_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var sand_body := Color(0.66, 0.50, 0.30, 1.0)
	var bronze_trim := Color(0.84, 0.65, 0.26, 1.0)
	var defs: Dictionary = {
		&"idle": _make_pose_tex(Color(0.28, 0.90, 1.0, 1.0), sand_body, bronze_trim, &"idle"),
		&"thrust": _make_pose_tex(Color(1.0, 0.82, 0.28, 1.0), sand_body, bronze_trim, &"thrust"),
		&"red_slam": _make_pose_tex(Color(1.0, 0.18, 0.14, 1.0), sand_body.lerp(Color(0.75, 0.18, 0.12, 1.0), 0.35), bronze_trim, &"red_slam"),
		&"stagger": _make_pose_tex(Color(0.95, 0.92, 0.35, 1.0), sand_body.darkened(0.15), Color(0.42, 0.90, 1.0, 1.0), &"stagger"),
		&"roar": _make_pose_tex(Color(1.0, 0.45, 0.12, 1.0), sand_body.lightened(0.08), bronze_trim, &"roar"),
		&"death": _make_pose_tex(Color(0.2, 0.2, 0.2, 1.0), sand_body, bronze_trim, &"death"),
	}
	for k: StringName in defs.keys():
		sf.add_animation(k)
		sf.set_animation_speed(k, 4.0)
		sf.set_animation_loop(k, k == &"idle")
		sf.add_frame(k, defs[k] as Texture2D)
	return sf


func engage() -> void:
	if is_engaged or is_dead:
		return
	is_engaged = true
	_state = &"idle"
	_attack_cooldown = 1.0
	engaged.emit()
	if _audio != null:
		_audio.play_event(&"aggro")
	_emit_stats()


func reset_boss(spawn_pos: Vector3) -> void:
	_clear_hazards()
	global_position = spawn_pos
	_spawn_pos = spawn_pos
	velocity = Vector3.ZERO
	hp = max_hp
	posture = 0
	phase = 1
	is_engaged = false
	is_dead = false
	collision_layer = 4
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 1.2
	_attack_count = 0
	_deflect_window_open = false
	_red_window_open = false
	_has_dealt_hit = false
	_sand_wave_cooldown = 3.6
	_combo_remaining = 0
	_hide_p2_adds()
	_set_red_telegraph_visible(false)
	sprite.modulate = Color.WHITE
	sprite.play(&"idle")
	_emit_stats()


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _red_window_open


func force_attack(is_red: bool) -> void:
	if is_dead:
		return
	is_engaged = true
	if _player != null and is_instance_valid(_player):
		var dx: float = _player.global_position.x - global_position.x
		if absf(dx) > 0.1:
			_facing = -1 if dx < 0.0 else 1
			sprite.flip_h = (_facing < 0)
	_start_attack(is_red)


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open or _current_attack_is_red:
		return false
	_deflect_window_open = false
	_add_posture(38)
	_enter_stagger(_stagger_duration_s * 0.85)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_deflect_window_open = false
	_set_red_telegraph_visible(false)
	_add_posture(60)
	_enter_stagger(minf(maxf(stun_duration, 1.0), _stagger_duration_s))


func take_melee_hit(amount: int, posture_gain: int = 12) -> void:
	if is_dead or amount <= 0:
		return
	is_engaged = true
	var mult: float = 1.6 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(amount) * mult)))
	_hit_flash_timer = 0.10
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	_add_posture(posture_gain)
	_check_phase_or_death()


func take_bullet_hit(amount: int, _is_headshot: bool = false) -> void:
	if is_dead or amount <= 0:
		return
	is_engaged = true
	var mult: float = 1.4 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(amount) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	_add_posture(10)
	_check_phase_or_death()


func _add_posture(amount: int) -> void:
	if is_dead or _state == &"stagger" or amount <= 0:
		return
	posture = mini(max_posture, posture + amount)
	if posture >= max_posture:
		_enter_stagger(_stagger_duration_s)


func _enter_stagger(duration: float) -> void:
	_state = &"stagger"
	_state_timer = duration
	_deflect_window_open = false
	_red_window_open = false
	_set_red_telegraph_visible(false)
	posture = max_posture
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_emit_stats()


func _check_phase_or_death() -> void:
	if hp <= 0:
		_die()
		return
	if phase == 1 and hp <= int(max_hp * _phase2_hp_ratio):
		_trigger_phase_2()
	if phase == 2 and hp <= int(max_hp * _phase3_hp_ratio):
		_trigger_phase_3()
	_emit_stats()


func _trigger_phase_2() -> void:
	phase = 2
	_state = &"roar"
	_state_timer = 0.85
	_deflect_window_open = false
	_red_window_open = false
	_set_red_telegraph_visible(false)
	sprite.play(&"roar")
	if _player != null:
		_player.add_trauma(0.55)
	DialogueManager.show_line("The Sand Warden", "Trespasser of Dahshur! Kneel beneath the weight of sand!", ROAR_VO_PATH)
	AudioManager.play_sfx(&"gun_parry_boom", 0.08, -2.0)
	if _audio != null:
		_audio.play_event(&"phase2")
	_activate_p2_adds()
	phase_changed.emit(2)
	spawn_sand_wave_now([arena_min_x + 8.0, arena_min_x + 22.0, arena_min_x + 36.0])


func _trigger_phase_3() -> void:
	phase = 3
	_state = &"roar"
	_state_timer = 0.65
	_deflect_window_open = false
	_red_window_open = false
	_set_red_telegraph_visible(false)
	sprite.play(&"roar")
	if _player != null:
		_player.add_trauma(0.75)
	AudioManager.play_sfx(&"gun_parry_boom", 0.12, -1.0)
	if _audio != null:
		_audio.play_event(&"phase2")
	phase_changed.emit(3)
	spawn_sand_wave_now([arena_min_x + 6.0, arena_min_x + 16.0, arena_min_x + 26.0, arena_min_x + 36.0])


func _die() -> void:
	is_dead = true
	hp = 0
	collision_layer = 0
	_deflect_window_open = false
	_red_window_open = false
	_set_red_telegraph_visible(false)
	_clear_hazards()
	if _execute_label != null:
		_execute_label.visible = false
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	_state = &"death"
	sprite.play(&"death")
	AudioManager.play_sfx(&"mind_lie_shatter", 0.05, -2.0)
	if _audio != null:
		_audio.play_event(&"death")
	_emit_stats()
	defeated.emit(gold_drop)


var _sand_warn_mesh: PlaneMesh = null
var _sand_warn_mat: StandardMaterial3D = null
var _sand_col_mesh: QuadMesh = null
var _sand_col_mat: StandardMaterial3D = null


func spawn_sand_wave_now(x_positions: Array) -> void:
	if _sand_warn_mesh == null:
		_sand_warn_mesh = PlaneMesh.new()
		_sand_warn_mesh.size = Vector2(4.4, 4.4)
		_sand_warn_mat = StandardMaterial3D.new()
		_sand_warn_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sand_warn_mat.albedo_color = Color(1.0, 0.42, 0.14, 0.86)
		_sand_warn_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sand_warn_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if ResourceLoader.exists(CombatTelegraphFX.TEX_BLAST_RING):
			_sand_warn_mat.albedo_texture = load(CombatTelegraphFX.TEX_BLAST_RING) as Texture2D
		_sand_col_mesh = QuadMesh.new()
		_sand_col_mesh.size = Vector2(4.8, 11.0)
		_sand_col_mat = StandardMaterial3D.new()
		_sand_col_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sand_col_mat.albedo_color = Color(1.0, 0.88, 0.62, 0.90)
		_sand_col_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sand_col_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		const SAND_WAVE_TEX := "res://assets/sprites/vfx/vfx_sand_wave.png"
		if ResourceLoader.exists(SAND_WAVE_TEX):
			_sand_col_mat.albedo_texture = load(SAND_WAVE_TEX) as Texture2D
	for x_val: Variant in x_positions:
		var wx: float = float(x_val)
		var warn := MeshInstance3D.new()
		warn.mesh = _sand_warn_mesh
		warn.material_override = _sand_warn_mat
		warn.position = Vector3(wx, 0.06, 0.0)
		warn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_hazard_root.add_child(warn)

		var col := MeshInstance3D.new()
		col.mesh = _sand_col_mesh
		col.material_override = _sand_col_mat
		col.position = Vector3(wx, 5.4, 0.15)
		col.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		col.visible = false
		_hazard_root.add_child(col)

		_hazards.append({
			"x": wx,
			"timer": 1.35,
			"active": false,
			"damaged": false,
			"warn": warn,
			"col": col,
		})


func _clear_hazards() -> void:
	for h: Dictionary in _hazards:
		for k: String in ["warn", "col"]:
			var n: Node = h.get(k) as Node
			if n != null and is_instance_valid(n):
				n.queue_free()
	_hazards.clear()


func _update_hazards(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for h: Dictionary in _hazards:
		var t: float = float(h["timer"]) - delta
		h["timer"] = t
		var warn: MeshInstance3D = h["warn"] as MeshInstance3D
		var col: MeshInstance3D = h["col"] as MeshInstance3D
		if t > 0.35:
			# Telegraph warning phase (1.0 s)
			if warn != null and is_instance_valid(warn):
				var blink: bool = int(Time.get_ticks_msec() / 110) % 2 == 0
				warn.visible = blink
			kept.append(h)
		elif t > 0.0:
			# Active falling sand-wave column impact (0.35 s)
			if warn != null and is_instance_valid(warn):
				warn.visible = true
			if col != null and is_instance_valid(col):
				col.visible = true
			if not bool(h["damaged"]) and _player != null and is_instance_valid(_player):
				var wx: float = float(h["x"])
				if absf(_player.global_position.x - wx) <= 2.1 and _player.global_position.y < 3.2 and absf(_player.global_position.z) < 1.2:
					h["damaged"] = true
					_player.apply_damage(18, "Tip: Use Weight Shift wall-runs or Dodge Roll to evade falling sand waves.")
			kept.append(h)
		else:
			if warn != null and is_instance_valid(warn):
				warn.queue_free()
			if col != null and is_instance_valid(col):
				col.queue_free()
	_hazards = kept


func _start_attack(is_red: bool) -> void:
	_current_attack_is_red = is_red
	_state = &"windup"
	var base_wind: float = 0.72 if is_red else (0.50 * _parry_window_scale)
	_state_timer = maxf(0.28, base_wind / _attack_speed_mult)
	_has_dealt_hit = false
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_flare_pulse = 0.0
	_steel_cue_played = false
	_set_red_telegraph_visible(is_red)
	sprite.play(&"slam_red" if is_red else &"thrust")
	if is_red:
		AudioManager.play_sfx(&"gun_parry_boom", 0.05, -4.0)
		if _audio != null:
			_audio.play_event(&"windup")
	else:
		AudioManager.play_sfx(&"crowbar_swing", 0.08, -2.0)
	sand_slam_telegraphed.emit(is_red)


func _emit_stats() -> void:
	stats_changed.emit(
		float(hp) / float(maxi(1, max_hp)),
		float(posture) / float(maxi(1, max_posture)),
		_state == &"stagger"
	)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = maxf(velocity.y - GRAVITY * delta, -22.0)

	_update_hazards(delta)

	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 14.0)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _red_window_open:
		_flare_pulse += delta * 18.0
		var p: float = 0.5 + 0.5 * sin(_flare_pulse)
		sprite.modulate = Color(1.0, lerpf(0.32, 0.58, p), lerpf(0.28, 0.42, p), 1.0)
		if _danger_floor_mat != null:
			_danger_floor_mat.albedo_color.a = lerpf(0.36, 0.72, p)
		if _maul_flare_root != null:
			var fs: float = lerpf(0.88, 1.28, p)
			_maul_flare_root.scale = Vector3(fs, fs, 1.0)
	elif _deflect_window_open:
		_flare_pulse += delta * 22.0
		sprite.modulate = Color(1.0, 0.92, 0.62, 1.0)
		CombatTelegraphFX.pulse_glint(_amber_glint, Color(1.0, 0.82, 0.24, 1.0), _flare_pulse, 1.0)
	elif _state == &"stagger":
		sprite.modulate = Color(0.85, 1.0, 1.0, 1.0)
	else:
		sprite.modulate = Color.WHITE

	if _execute_label != null:
		_execute_label.visible = is_staggered_executable()

	if is_dead:
		velocity.x = 0.0
		move_and_slide()
		return

	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	if not is_engaged or _player == null:
		velocity.x = 0.0
		move_and_slide()
		return

	var dx: float = _player.global_position.x - global_position.x
	# Continuously track player X in idle, chase, and windup so boss always faces Jashu.
	if _state != &"stagger" and _state != &"roar" and _state != &"strike" and absf(dx) > 0.12:
		_facing = -1 if dx < 0.0 else 1
	sprite.flip_h = (_facing < 0)
	if _danger_floor_strip != null:
		_danger_floor_strip.position.x = float(_facing) * 1.55
	if _maul_flare_root != null:
		_maul_flare_root.position.x = float(_facing) * 0.95

	if phase >= 2 and _state != &"roar" and _state != &"stagger":
		_sand_wave_cooldown -= delta
		if _sand_wave_cooldown <= 0.0:
			_sand_wave_cooldown = 4.2
			var px: float = clampf(_player.global_position.x, arena_min_x + 4.0, arena_max_x - 4.0)
			spawn_sand_wave_now([px, clampf(px - 10.0, arena_min_x + 3.0, arena_max_x - 3.0), clampf(px + 10.0, arena_min_x + 3.0, arena_max_x - 3.0)])

	if _state == &"stagger":
		_state_timer -= delta
		velocity.x = 0.0
		if _state_timer <= 0.0:
			posture = 0
			_state = &"idle"
			_attack_cooldown = 0.8
			sprite.play(&"idle")
			_emit_stats()
	elif _state == &"roar":
		_state_timer -= delta
		velocity.x = 0.0
		if _state_timer <= 0.0:
			_state = &"idle"
			_attack_cooldown = 0.7
			sprite.play(&"idle")
	elif _state == &"windup":
		_state_timer -= delta
		velocity.x = _knockback_vx
		if _amber_glint != null:
			_amber_glint.position.x = float(_facing) * 0.95
		if not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			if _amber_glint != null:
				_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.18, -9.0)
		if _state_timer <= 0.0:
			_state = &"strike"
			_state_timer = 0.25
			if _audio != null:
				_audio.play_event(&"attack")
			# Mirror melee/slam hitbox X offset strictly in facing direction.
			var in_front: bool = (dx * float(_facing) >= -0.65) and (absf(dx) <= 3.35)
			if not _has_dealt_hit and in_front and _player.global_position.y < 2.5 and absf(_player.global_position.z) < 1.2:
				_has_dealt_hit = true
				_player.apply_damage(
					attack_damage + (6 if _current_attack_is_red else 0),
					"Tip: Gun-Parry [F] the Warden's red slam or Parry [Right Click] his thrust."
				)
			_red_window_open = false
			_deflect_window_open = false
			_set_red_telegraph_visible(false)
	elif _state == &"strike":
		_state_timer -= delta
		velocity.x = 0.0
		if _state_timer <= 0.0:
			if phase >= 3 and _combo_remaining > 0:
				_combo_remaining -= 1
				var red_next: bool = (float(_combo_remaining % 2) < _unblockable_frequency * 2.0)
				_start_attack(red_next)
			else:
				_state = &"idle"
				var base_cd: float = 1.05 if phase == 1 else (0.76 if phase == 2 else 0.56)
				_attack_cooldown = DifficultyConfig.scale_recovery(self, base_cd / _attack_speed_mult)
				sprite.play(&"idle")
	else:
		_attack_cooldown -= delta
		if absf(dx) > 2.6:
			var p_spd: float = 1.0 if phase == 1 else (1.18 if phase == 2 else 1.32)
			velocity.x = signf(dx) * move_speed * p_spd
			if sprite.animation != &"walk" and sprite.sprite_frames.has_animation(&"walk"):
				sprite.play(&"walk")
		else:
			velocity.x = 0.0
			if sprite.animation != &"idle":
				sprite.play(&"idle")
		if absf(dx) <= 3.2 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 15.0):
			_attack_count += 1
			if phase >= 3:
				_combo_remaining = maxi(0, _enrage_combo_chain - 1)
			var is_red_atk: bool = (_attack_count % 2 == 0) or (phase >= 2 and (_attack_count % 3 == 0) and _unblockable_frequency >= 0.4)
			_start_attack(is_red_atk)

	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.96)
	move_and_slide()
	global_position.z = 0.0
	global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
