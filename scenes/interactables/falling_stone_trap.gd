class_name FallingStoneTrap
extends Node3D
## Reusable telegraphed falling rock trap reusing prop_boulder.png (D15).

const TEX_BOULDER: String = "res://assets/sprites/props/prop_boulder.png"

@export var drop_height_m: float = 7.0
@export var warn_sec: float = 0.65
@export var damage: int = 24
@export var trigger_range_x: float = 3.2
@export var enabled: bool = true

var _state: StringName = &"armed"
var _timer: float = 0.0
var _rock: Node3D = null
var _vel_y: float = 0.0
var _area: Area3D = null
var _dust: CPUParticles3D = null


func _ready() -> void:
	_rock = Node3D.new()
	_rock.position = Vector3(0.0, drop_height_m, 0.0)
	_rock.visible = false
	add_child(_rock)
	var sp := Sprite3D.new()
	if ResourceLoader.exists(TEX_BOULDER):
		sp.texture = load(TEX_BOULDER) as Texture2D
	sp.pixel_size = 0.0024
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_rock.add_child(sp)
	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.72
	cs.shape = sh
	_area.add_child(cs)
	_rock.add_child(_area)

	_dust = CPUParticles3D.new()
	_dust.amount = 10
	_dust.lifetime = 0.6
	_dust.emitting = false
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = Color(0.76, 0.66, 0.48, 0.78)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var qm := QuadMesh.new()
	qm.size = Vector2(0.22, 0.22)
	qm.material = dmat
	_dust.mesh = qm
	_dust.direction = Vector3(0.0, -1.0, 0.0)
	_dust.gravity = Vector3(0.0, -5.0, 0.0)
	_dust.position = Vector3(0.0, drop_height_m - 0.5, 0.0)
	add_child(_dust)


func set_trap_enabled(on: bool) -> void:
	enabled = on
	if not on:
		reset_trap()


func reset_trap() -> void:
	_state = &"armed"
	_timer = 0.0
	_vel_y = 0.0
	if _rock != null:
		_rock.visible = false
		_rock.position = Vector3(0.0, drop_height_m, 0.0)
	if _dust != null:
		_dust.emitting = false


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var p: JashuPlayer = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	match _state:
		&"armed":
			if p != null and absf(p.global_position.x - global_position.x) <= trigger_range_x:
				_state = &"warning"
				_timer = 0.0
				_dust.emitting = true
				AudioManager.play_sfx_near(global_position, &"sfx_trap_slab_crack", 16.0, 0.08, -6.0)
		&"warning":
			_timer += delta
			if _timer >= warn_sec:
				_state = &"falling"
				_rock.visible = true
				_dust.emitting = false
		&"falling":
			_vel_y += 22.0 * delta
			_rock.position.y -= _vel_y * delta
			for b: Node3D in _area.get_overlapping_bodies():
				if b is JashuPlayer:
					(b as JashuPlayer).apply_damage(damage, "Tip: Watch for falling dust before stones drop.")
					_state = &"done"
					_rock.visible = false
					AudioManager.play_sfx_near(global_position, &"crusher_slam", 16.0, 0.06, -3.0)
					return
			if _rock.position.y <= 0.6:
				_state = &"done"
				_rock.visible = false
				AudioManager.play_sfx_near(global_position, &"crusher_slam", 16.0, 0.06, -4.0)
