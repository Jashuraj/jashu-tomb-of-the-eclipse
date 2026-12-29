class_name CrusherGate
extends Node3D
## Reusable overhead stone crusher trap with telegraph rumble and lever disable hook (D15).

const TEX_CRUSHER: String = "res://assets/sprites/props/prop_crusher_gate.png"

@export var damage: int = 30
@export var open_y: float = 4.6
@export var closed_y: float = 1.65
@export var open_sec: float = 1.8
@export var warn_sec: float = 0.55
@export var hold_closed_sec: float = 0.75
@export var enabled: bool = true

var _phase: StringName = &"open"
var _timer: float = 0.0
var _slab: Node3D = null
var _area: Area3D = null
var _hit_cd: float = 0.0


func _ready() -> void:
	_slab = Node3D.new()
	_slab.position = Vector3(0.0, open_y, 0.0)
	add_child(_slab)
	var sp := Sprite3D.new()
	if ResourceLoader.exists(TEX_CRUSHER):
		sp.texture = load(TEX_CRUSHER) as Texture2D
	sp.pixel_size = 0.0056
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_slab.add_child(sp)
	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.1, 2.8, 1.8)
	cs.shape = sh
	_area.add_child(cs)
	_slab.add_child(_area)


func set_trap_enabled(on: bool) -> void:
	enabled = on
	if not on:
		_phase = &"open"
		_timer = 0.0
		if _slab != null:
			_slab.position.y = open_y


func reset_trap() -> void:
	_phase = &"open"
	_timer = 0.0
	if _slab != null:
		_slab.position.y = open_y


func _physics_process(delta: float) -> void:
	_hit_cd = maxf(0.0, _hit_cd - delta)
	if not enabled:
		return
	_timer += delta
	match _phase:
		&"open":
			_slab.position.y = lerpf(_slab.position.y, open_y, minf(1.0, delta * 6.0))
			if _timer >= open_sec:
				_timer = 0.0
				_phase = &"warn"
				AudioManager.play_sfx_near(global_position, &"sfx_trap_slab_crack", 15.0, 0.05, -7.0)
		&"warn":
			_slab.position.x = sin(_timer * 60.0) * 0.05
			if _timer >= warn_sec:
				_timer = 0.0
				_slab.position.x = 0.0
				_phase = &"slam"
				AudioManager.play_sfx_near(global_position, &"crusher_slam", 15.0, 0.04, -2.0)
		&"slam":
			_slab.position.y = lerpf(_slab.position.y, closed_y, minf(1.0, delta * 24.0))
			if _hit_cd <= 0.0:
				for b: Node3D in _area.get_overlapping_bodies():
					if b is JashuPlayer:
						_hit_cd = 0.85
						(b as JashuPlayer).apply_damage(damage, "Tip: Wait for the crusher slam to lift before crossing.")
						break
			if _timer >= hold_closed_sec:
				_timer = 0.0
				_phase = &"open"
