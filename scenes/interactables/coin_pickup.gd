class_name CoinPickup
extends Area3D
## Reusable persistent Expedition Coin pickup (D11/D12).
## Locks pickup_id in CheckpointManager / SaveManager so dying or reloading never duplicates coins.

signal coin_collected(pickup_id: String, value: int)

const TEX_COIN: String = "res://assets/sprites/props/prop_coin.png"

@export var pickup_id: String = ""
@export var coin_value: int = 10
@export var bob_amplitude: float = 0.14

var _collected: bool = false
var _sprite: Sprite3D = null
var _base_y: float = 0.0
var _t: float = 0.0


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	monitoring = true
	monitorable = false
	_base_y = position.y
	if not pickup_id.is_empty() and CheckpointManager.is_pickup_collected(pickup_id):
		_collected = true
		visible = false
		monitoring = false
		return
	_build_visuals()
	body_entered.connect(_on_body_entered)


func _build_visuals() -> void:
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.72
	cs.shape = sh
	add_child(cs)

	_sprite = Sprite3D.new()
	_sprite.name = "CoinSprite"
	if ResourceLoader.exists(TEX_COIN):
		_sprite.texture = load(TEX_COIN) as Texture2D
	_sprite.pixel_size = 0.0024
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sprite)


func _process(delta: float) -> void:
	if _collected or _sprite == null:
		return
	_t += delta
	_sprite.position.y = sin(_t * 3.1) * bob_amplitude
	_sprite.rotation.y = _t * 2.1


func _on_body_entered(body: Node3D) -> void:
	if body is JashuPlayer:
		collect(body as JashuPlayer)


func collect(player: JashuPlayer) -> bool:
	if _collected:
		return false
	var id_to_use: String = pickup_id if not pickup_id.is_empty() else "%s:%s" % [str(get_path()), name]
	if CheckpointManager.is_pickup_collected(id_to_use):
		_collected = true
		visible = false
		set_deferred(&"monitoring", false)
		return false
	_collected = true
	visible = false
	set_deferred(&"monitoring", false)
	set_deferred(&"collision_layer", 0)
	CheckpointManager.record_pickup(id_to_use, coin_value, false)
	if player != null and is_instance_valid(player):
		player.add_gold(coin_value)
	AudioManager.play_sfx(&"coin_pickup", 0.05, -2.5)
	coin_collected.emit(id_to_use, coin_value)
	return true
