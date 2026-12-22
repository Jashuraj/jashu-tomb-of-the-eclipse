class_name SmugglerMelee
extends CharacterBody3D
## Layer 1 dock smuggler (45 HP / 40 Posture / 4.2 m/s / 12 dmg) with deflect and Red Unblockable swings.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: SmugglerMelee)
signal posture_broken(enemy: SmugglerMelee)

const SHEET_PATH: String = "res://assets/sprites/enemies/smuggler_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/smuggler_sheet_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0

@export var max_hp: int = 45
@export var max_posture: int = 40
@export var move_speed: float = 4.2
@export var attack_damage: int = 12
@export var aggro_range: float = 11.0
@export var attack_range: float = 2.0
@export var gold_drop: int = 35
@export var ammo_drop: int = 4
@export var patrol_half_width: float = 3.0
@export var force_red_first: bool = false

var hp: int = 45
var posture: int = 0
var is_dead: bool = false
var _spawn_x: float = 0.0
var _facing: int = -1
var _player: JashuPlayer = null

var _attack_count: int = 0
var _state: StringName = &"patrol"
var _state_timer: float = 0.0
var _attack_cooldown: float = 0.8
var _hit_flash_timer: float = 0.0
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _current_attack_is_red: bool = false
var _has_dealt_hit: bool = false
var _bars: EnemyBars = null

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_spawn_x = global_position.x
	_configure_sprite()
	_setup_overhead_bars()
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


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
		var sheet: Texture2D = load(SHEET_PATH)
		sprite.sprite_frames = _build_packed_frames(sheet)
		sprite.play(&"idle")
	elif ResourceLoader.exists(SHEET_PATH):
		push_warning("SmugglerMelee: missing metadata at '%s'" % [META_PATH])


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

	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 6.0, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 10.0, true)
	if anims.has("attack"):
		var a_frames: Array = anims["attack"]["frames"]
		add_cells.call(&"attack", a_frames, 12.0, false)
		if a_frames.size() >= 5:
			add_cells.call(&"windup", [a_frames[0], a_frames[1]], 8.0, false)
			add_cells.call(&"hit", [a_frames[2], a_frames[3], a_frames[4]], 14.0, false)
	if anims.has("red_attack"):
		add_cells.call(&"red", anims["red_attack"]["frames"], 8.0, false)
		add_cells.call(&"red_attack", anims["red_attack"]["frames"], 8.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return not is_dead and _red_window_open


func force_start_attack(is_red: bool) -> void:
	if is_dead:
		return
	_current_attack_is_red = is_red
	_state = &"windup"
	_state_timer = 0.55 if is_red else 0.45
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	sprite.play(&"red" if is_red else &"windup")
	attack_telegraphed.emit(is_red, self)


func try_sword_deflect() -> bool:
	if is_dead or not _deflect_window_open:
		return false
	_deflect_window_open = false
	_state = &"stagger"
	_state_timer = 0.9
	posture = mini(max_posture, posture + 20)
	_hit_flash_timer = 0.12
	sprite.play(&"stagger")
	_sync_bars()
	if posture >= max_posture:
		posture_broken.emit(self)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	_red_window_open = false
	_deflect_window_open = false
	_state = &"stagger"
	_state_timer = stun_duration
	posture = max_posture
	_hit_flash_timer = 0.16
	sprite.play(&"stagger")
	_sync_bars()
	posture_broken.emit(self)


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var final_dmg: int = dmg * 2 if posture >= max_posture else dmg
	hp = maxi(0, hp - final_dmg)
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.09
	if hp <= 0:
		_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 1.0
		_red_window_open = false
		_deflect_window_open = false
		sprite.play(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 8)
	_hit_flash_timer = 0.09
	if hp <= 0:
		_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 0.9
		_red_window_open = false
		_deflect_window_open = false
		sprite.play(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	_red_window_open = false
	_deflect_window_open = false
	collision_layer = 0
	collision_mask = 0
	_sync_bars()
	sprite.play(&"death")
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	if _hit_flash_timer > 0.0:
		sprite.modulate = Color.WHITE
	elif _red_window_open:
		sprite.modulate = Color(1.0, 0.25, 0.25, 1.0)
	elif _deflect_window_open:
		sprite.modulate = Color(1.0, 0.85, 0.35, 1.0)
	else:
		sprite.modulate = Color.WHITE

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if _state == &"stagger":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"patrol"
			posture = maxi(0, posture - 20)
			_sync_bars()
			sprite.play(&"idle")
	elif _state == &"windup":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"hit"
			_state_timer = 0.20
			sprite.play(&"hit")
			AudioManager.play_sfx(&"crowbar_swing", 0.08, -2.0)
			_try_hit_player()
	elif _state == &"hit":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_red_window_open = false
			_deflect_window_open = false
			_state = &"patrol"
			_attack_cooldown = 1.1
			sprite.play(&"idle")
	else:
		_process_patrol_or_chase()

	sprite.flip_h = _facing < 0
	_sync_bars()
	move_and_slide()
	global_position.z = 0.0


func _process_patrol_or_chase() -> void:
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		if dist <= attack_range and _attack_cooldown <= 0.0:
			_facing = 1 if dx >= 0.0 else -1
			var is_red: bool = (force_red_first and _attack_count == 0) or (_attack_count % 3 == 2)
			_attack_count += 1
			force_start_attack(is_red)
			return
		if dist <= aggro_range:
			_facing = 1 if dx >= 0.0 else -1
			velocity.x = float(_facing) * move_speed
			sprite.play(&"walk")
			return
	# Simple patrol around spawn
	if global_position.x > _spawn_x + patrol_half_width:
		_facing = -1
	elif global_position.x < _spawn_x - patrol_half_width:
		_facing = 1
	velocity.x = float(_facing) * (move_speed * 0.45)
	sprite.play(&"walk")


func _try_hit_player() -> void:
	if _has_dealt_hit or _player == null or not is_instance_valid(_player):
		return
	if _player.active_lane != 0:
		return
	var dist_sq: float = global_position.distance_squared_to(_player.global_position)
	if dist_sq <= (attack_range + 0.7) * (attack_range + 0.7):
		_has_dealt_hit = true
		var tip: String = (
			"Tip: Fire your pistol when a foe flashes red."
			if _current_attack_is_red
			else "Tip: Tap Right-Click or Parry right before impact to deflect."
		)
		_player.apply_damage(attack_damage, tip)
