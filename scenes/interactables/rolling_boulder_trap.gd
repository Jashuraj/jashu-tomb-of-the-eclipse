class_name RollingBoulderTrap
extends Node3D
## Prince of Persia inspired rolling stone boulder hazard.
## Triggers on player approach, rolls down corridor cleanly at jumpable height (1.42 m).

@export var trigger_x_offset: float = -8.0
@export var run_distance_m: float = 28.0
@export var roll_speed: float = 8.6
@export var direction: float = -1.0
@export var damage: int = 28
@export var cooldown_sec: float = 3.6
@export var boulder_radius: float = 0.71

var _active: bool = false
var _cooldown: float = 0.0
var _travel: float = 0.0
var _hit_cooldown: float = 0.0
var _boulder: Node3D = null
var _area: Area3D = null
var _player: JashuPlayer = null


func _ready() -> void:
	_build_visuals()
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _build_visuals() -> void:
	_boulder = Node3D.new()
	_boulder.visible = false
	_boulder.position = Vector3(0.0, boulder_radius, 0.0)
	add_child(_boulder)

	const BOULDER_TEX := "res://assets/sprites/props/prop_rolling_boulder.png"
	if ResourceLoader.exists(BOULDER_TEX):
		var sp := Sprite3D.new()
		var tex: Texture2D = load(BOULDER_TEX) as Texture2D
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = true
		sp.pixel_size = (boulder_radius * 2.15) / maxf(float(tex.get_height()), 1.0)
		_boulder.add_child(sp)
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.50, 0.41, 0.31, 1.0)
		mat.roughness = 0.88
		var sm := SphereMesh.new()
		sm.radius = boulder_radius
		sm.height = boulder_radius * 2.0
		sm.radial_segments = 12
		sm.rings = 8
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		_boulder.add_child(mi)

		var band := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = boulder_radius + 0.02
		bm.bottom_radius = boulder_radius + 0.02
		bm.height = 0.16
		band.mesh = bm
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.86, 0.62, 0.24, 1.0)
		bmat.metallic = 0.76
		bmat.roughness = 0.36
		band.material_override = bmat
		_boulder.add_child(band)

	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	_area.monitoring = true
	_area.monitorable = false
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = boulder_radius * 0.90
	cs.shape = sh
	_area.add_child(cs)
	_boulder.add_child(_area)


func trigger_roll() -> void:
	_active = true
	_travel = 0.0
	_boulder.position = Vector3(0.0, boulder_radius, 0.0)
	_boulder.visible = true
	AudioManager.play_sfx_near(global_position, &"sfx_trap_boulder_rumble", 18.0, 0.06, -3.0)


func is_active() -> bool:
	return _active


func _physics_process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(_hit_cooldown - delta, 0.0)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	if not _active:
		if _cooldown > 0.0:
			_cooldown = maxf(_cooldown - delta, 0.0)
			return
		if _player != null and _player.current_state != &"death" and _player.hp > 0:
			var dx: float = _player.global_position.x - (global_position.x + trigger_x_offset)
			if absf(dx) <= 4.5 and absf(_player.global_position.y - global_position.y) <= 3.0:
				trigger_roll()
		return

	var step: float = roll_speed * delta
	_travel += step
	_boulder.position.x += direction * step
	_boulder.rotation.z -= direction * (step / maxf(boulder_radius, 0.2))

	if _hit_cooldown <= 0.0:
		for b: Node3D in _area.get_overlapping_bodies():
			if b is JashuPlayer:
				var p: JashuPlayer = b as JashuPlayer
				if p.current_state != &"death" and p.hp > 0:
					p.apply_damage(damage, "Tip: Jump straight over rolling tomb boulders.")
					p.velocity.x = direction * 7.2
					p.velocity.y = 5.4
					_hit_cooldown = 0.85
					break

	if _travel >= run_distance_m:
		_active = false
		_boulder.visible = false
		_cooldown = cooldown_sec
