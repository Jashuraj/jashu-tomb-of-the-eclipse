class_name SmugglerMelee
extends CharacterBody3D
## Layer 1 dock smuggler (45 HP / 40 Posture / 4.2 m/s / 12 dmg) with deflect and Red Unblockable swings.

signal defeated(gold_drop: int, ammo_drop: int)
signal attack_telegraphed(is_red_unblockable: bool, enemy: SmugglerMelee)
signal posture_broken(enemy: SmugglerMelee)

const SHEET_PATH: String = "res://assets/sprites/enemies/smuggler_sheet.png"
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

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_spawn_x = global_position.x
	_configure_sprite()
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(SHEET_PATH):
		var sheet: Texture2D = load(SHEET_PATH)
		var sf := SpriteFrames.new()
		if sf.has_animation(&"default"):
			sf.remove_animation(&"default")
		var map: Dictionary = {
			&"idle": Vector2i(0, 0),
			&"walk": Vector2i(1, 0),
			&"windup": Vector2i(2, 0),
			&"hit": Vector2i(3, 0),
			&"red": Vector2i(0, 1),
			&"stagger": Vector2i(1, 1),
			&"death": Vector2i(2, 1),
		}
		for k: StringName in map.keys():
			sf.add_animation(k)
			var cell: Vector2i = map[k]
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(cell.x * FRAME_SIZE, cell.y * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(k, atlas)
		sprite.sprite_frames = sf
		sprite.play(&"idle")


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
	posture_broken.emit(self)


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var final_dmg: int = dmg * 2 if posture >= max_posture else dmg
	hp -= final_dmg
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.08
	if posture >= max_posture and _state != &"stagger":
		_state = &"stagger"
		_state_timer = 1.0
		_red_window_open = false
		_deflect_window_open = false
		sprite.play(&"stagger")
		posture_broken.emit(self)
	if hp <= 0:
		_die()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp -= dmg
	_hit_flash_timer = 0.08
	if hp <= 0:
		_die()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	_state = &"death"
	_red_window_open = false
	_deflect_window_open = false
	collision_layer = 0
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
			sprite.play(&"idle")
	elif _state == &"windup":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"hit"
			_state_timer = 0.20
			sprite.play(&"hit")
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
