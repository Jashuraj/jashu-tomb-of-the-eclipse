class_name CrumblingSlab
extends StaticBody3D
## Prince of Persia inspired loose crumbling stone tile.
## Shakes and sheds dust on foot contact, drops after 0.65 s, reforms after 3.8 s.

@export var size_m: Vector3 = Vector3(3.0, 0.65, 3.6)
@export var crumble_delay_sec: float = 0.65
@export var reform_delay_sec: float = 3.8

var _state: StringName = &"solid"
var _timer: float = 0.0
var _base_pos: Vector3 = Vector3.ZERO
var _mesh: MeshInstance3D = null
var _col: CollisionShape3D = null
var _sensor: Area3D = null


func _ready() -> void:
	_base_pos = position
	collision_layer = 1
	collision_mask = 0
	_build_visuals()


func _build_visuals() -> void:
	_col = CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size_m
	_col.shape = sh
	add_child(_col)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.56, 0.44, 0.30, 1.0)
	mat.roughness = 0.90

	_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size_m
	_mesh.mesh = bm
	_mesh.material_override = mat
	add_child(_mesh)

	const SLAB_TEX := "res://assets/sprites/props/prop_crumbling_slab.png"
	if ResourceLoader.exists(SLAB_TEX):
		var sp := Sprite3D.new()
		var tex: Texture2D = load(SLAB_TEX) as Texture2D
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = true
		sp.pixel_size = (size_m.x * 1.12) / maxf(float(tex.get_width()), 1.0)
		sp.position = Vector3(0.0, 0.08, size_m.z * 0.28)
		_mesh.add_child(sp)
		_mesh.transparency = 1.0

	_sensor = Area3D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = 2
	_sensor.monitoring = true
	_sensor.monitorable = false
	var scs := CollisionShape3D.new()
	var ssh := BoxShape3D.new()
	ssh.size = Vector3(size_m.x * 0.95, 0.45, size_m.z)
	scs.shape = ssh
	scs.position = Vector3(0.0, size_m.y * 0.5 + 0.20, 0.0)
	_sensor.add_child(scs)
	add_child(_sensor)


func get_state() -> StringName:
	return _state


func _physics_process(delta: float) -> void:
	match _state:
		&"solid":
			for b: Node3D in _sensor.get_overlapping_bodies():
				if b is JashuPlayer:
					_state = &"shaking"
					_timer = 0.0
					AudioManager.play_sfx(&"sfx_trap_slab_crack", 0.08, -6.0)
					break
		&"shaking":
			_timer += delta
			var j: float = sin(_timer * 62.0) * 0.045
			_mesh.position = Vector3(j, -_timer * 0.14, 0.0)
			if _timer >= crumble_delay_sec:
				_state = &"fallen"
				_timer = 0.0
				_col.disabled = true
				_mesh.visible = false
				AudioManager.play_sfx(&"sfx_mummy_death_crumble", 0.06, -9.0)
		&"fallen":
			_timer += delta
			if _timer >= reform_delay_sec:
				_state = &"solid"
				_timer = 0.0
				_col.disabled = false
				_mesh.position = Vector3.ZERO
				_mesh.visible = true
