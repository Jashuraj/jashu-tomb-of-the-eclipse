class_name PendulumBladeTrap
extends Node3D
## Prince of Persia inspired swinging bronze crescent razor blade.
## Clears bottom gap so Jashu can dodge-roll under or sprint between swing arcs.

@export var damage: int = 26
@export var swing_period_sec: float = 2.6
@export var max_angle_deg: float = 52.0
@export var arm_length_m: float = 3.2
@export var phase_offset: float = 0.0

var _time: float = 0.0
var _enabled: bool = true
var _hit_cooldown: float = 0.0
var _last_sign: float = 1.0
var _pivot: Node3D = null
var _blade_area: Area3D = null


func _ready() -> void:
	_time = phase_offset
	_build_visuals()


func _build_visuals() -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.18, 0.16, 0.14, 1.0)
	iron.metallic = 0.80
	iron.roughness = 0.42

	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.84, 0.76, 0.62, 1.0)
	steel.metallic = 0.94
	steel.roughness = 0.18

	var edge_warn := StandardMaterial3D.new()
	edge_warn.albedo_color = Color(0.95, 0.28, 0.14, 1.0)
	edge_warn.emission_enabled = true
	edge_warn.emission = Color(1.0, 0.24, 0.08, 1.0)
	edge_warn.emission_energy_multiplier = 1.15

	# Sculpted iron overhead axle housing + mounting crossbar (sits at pivot local Y=0).
	var mount := MeshInstance3D.new()
	var mm := CylinderMesh.new()
	mm.top_radius = 0.14
	mm.bottom_radius = 0.14
	mm.height = 0.52
	mount.mesh = mm
	mount.material_override = iron
	mount.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	add_child(mount)

	var cross_beam := MeshInstance3D.new()
	var cbm := BoxMesh.new()
	cbm.size = Vector3(3.4, 0.24, 0.36)
	cross_beam.mesh = cbm
	cross_beam.material_override = iron
	cross_beam.position = Vector3(0.0, 0.16, -0.18)
	add_child(cross_beam)

	var rear_anchor := MeshInstance3D.new()
	var ram := BoxMesh.new()
	ram.size = Vector3(0.32, 4.4, 0.28)
	rear_anchor.mesh = ram
	rear_anchor.material_override = iron
	rear_anchor.position = Vector3(0.0, -1.9, -1.15)
	add_child(rear_anchor)

	var strut := MeshInstance3D.new()
	var stm := BoxMesh.new()
	stm.size = Vector3(0.22, 0.20, 1.15)
	strut.mesh = stm
	strut.material_override = iron
	strut.position = Vector3(0.0, 0.16, -0.62)
	add_child(strut)

	_pivot = Node3D.new()
	add_child(_pivot)

	const BLADE_TEX := "res://assets/sprites/props/prop_pendulum_blade.png"
	if ResourceLoader.exists(BLADE_TEX):
		var sp := Sprite3D.new()
		var tex: Texture2D = load(BLADE_TEX) as Texture2D
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = true
		var h_px: float = maxf(float(tex.get_height()), 1.0)
		sp.pixel_size = (arm_length_m + 0.18) / h_px
		sp.centered = false
		sp.offset = Vector2(-float(tex.get_width()) * 0.5, -h_px)
		sp.position = Vector3(0.0, 0.12, 0.02)
		_pivot.add_child(sp)
	else:
		var rod := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.055
		rm.bottom_radius = 0.055
		rm.height = arm_length_m
		rod.mesh = rm
		rod.material_override = iron
		rod.position = Vector3(0.0, -arm_length_m * 0.5, 0.0)
		_pivot.add_child(rod)

		var blade := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 0.78, 1.75)
		blade.mesh = bm
		blade.material_override = steel
		blade.position = Vector3(0.0, -arm_length_m, 0.0)
		_pivot.add_child(blade)

		var edge_strip := MeshInstance3D.new()
		var em := BoxMesh.new()
		em.size = Vector3(0.16, 0.08, 1.78)
		edge_strip.mesh = em
		edge_strip.material_override = edge_warn
		edge_strip.position = Vector3(0.0, -arm_length_m - 0.36, 0.0)
		_pivot.add_child(edge_strip)

	_blade_area = Area3D.new()
	_blade_area.collision_layer = 0
	_blade_area.collision_mask = 2
	_blade_area.monitoring = true
	_blade_area.monitorable = false
	_blade_area.position = Vector3(0.0, -arm_length_m * 0.78, 0.0)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.55, 0.85, 1.4)
	cs.shape = sh
	_blade_area.add_child(cs)
	_pivot.add_child(_blade_area)


func set_trap_enabled(on: bool) -> void:
	_enabled = on


func reset_trap() -> void:
	_time = phase_offset
	_hit_cooldown = 0.0


func _physics_process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(_hit_cooldown - delta, 0.0)
	if not _enabled:
		return
	_time += delta
	var omega: float = TAU / maxf(swing_period_sec, 0.8)
	var s: float = sin(_time * omega)
	_pivot.rotation.z = deg_to_rad(max_angle_deg) * s
	# Subtle swoosh cue as blade sweeps through the bottom kill arc.
	if signf(s) != _last_sign:
		_last_sign = signf(s)
		AudioManager.play_sfx_near(global_position, &"sfx_trap_blade_swoosh", 14.0, 0.06, -8.0)

	if _hit_cooldown <= 0.0:
		for b: Node3D in _blade_area.get_overlapping_bodies():
			if b is JashuPlayer:
				var p: JashuPlayer = b as JashuPlayer
				if p.current_state != &"death" and p.hp > 0 and p.current_state != &"dodge":
					p.apply_damage(damage, "Tip: Dodge-roll [K/Shift] underneath swinging blades.")
					var dir: float = -1.0 if p.global_position.x < global_position.x else 1.0
					p.velocity.x = dir * 6.8
					p.velocity.y = 4.2
					_hit_cooldown = 0.80
					break
