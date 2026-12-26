class_name FloorSpikeTrap
extends Area3D
## Prince of Persia inspired rhythmic floor spike trap.
## Cycles: retracted -> metallic rattle warning (tips peek) -> sharp bronze spikes snap up!

@export var damage: int = 22
@export var retracted_sec: float = 1.65
@export var warning_sec: float = 0.55
@export var extended_sec: float = 1.10
@export var phase_offset_sec: float = 0.0
@export var width_m: float = 2.6

var _timer: float = 0.0
var _phase: StringName = &"retracted"
var _enabled: bool = true
var _hit_cooldown: float = 0.0
var _spike_rig: Node3D = null
var _spike_sprite: Sprite3D = null
var _tip_glow_mat: StandardMaterial3D = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	_timer = maxf(phase_offset_sec, 0.0)
	_build_visuals()


func _build_visuals() -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(width_m * 0.88, 1.05, 1.8)
	cs.shape = sh
	cs.position = Vector3(0.0, 0.45, 0.0)
	add_child(cs)

	var grate_mat := StandardMaterial3D.new()
	grate_mat.albedo_color = Color(0.14, 0.12, 0.10, 1.0)
	grate_mat.metallic = 0.72
	grate_mat.roughness = 0.55

	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.72, 0.62, 0.44, 1.0)
	blade_mat.metallic = 0.85
	blade_mat.roughness = 0.28

	_tip_glow_mat = StandardMaterial3D.new()
	_tip_glow_mat.albedo_color = Color(0.95, 0.36, 0.14, 1.0)
	_tip_glow_mat.emission_enabled = true
	_tip_glow_mat.emission = Color(1.0, 0.28, 0.08, 1.0)
	_tip_glow_mat.emission_energy_multiplier = 0.0

	# Thin steel floor slot flush at floor_top_y = 0.0 (replaces bulky 1.85m black box under sprite).
	var slot := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(width_m * 0.90, 0.018, 0.36)
	slot.mesh = sm
	slot.material_override = grate_mat
	slot.position = Vector3(0.0, 0.008, 0.0)
	add_child(slot)

	_spike_rig = Node3D.new()
	_spike_rig.position = Vector3(0.0, -0.78, 0.0)
	add_child(_spike_rig)

	const SPIKE_TEX := "res://assets/sprites/props/prop_spike_trap.png"
	if ResourceLoader.exists(SPIKE_TEX):
		var sp := Sprite3D.new()
		var tex: Texture2D = load(SPIKE_TEX) as Texture2D
		sp.texture = tex
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sp.shaded = true
		sp.pixel_size = (width_m * 0.96) / maxf(float(tex.get_width()), 1.0)
		sp.region_enabled = true
		sp.region_rect = Rect2(0, 0, tex.get_width(), tex.get_height())
		sp.centered = false
		sp.offset = Vector2(-float(tex.get_width()) * 0.5, 0.0)
		sp.position = Vector3(0.0, 0.0, 0.06)
		_spike_rig.position = Vector3(0.0, 0.0, 0.0)
		_spike_rig.add_child(sp)
		_spike_sprite = sp
		_update_sprite_crop(0.0)
	else:
		var cols: int = maxi(3, int(round(width_m / 0.55)))
		for i: int in cols:
			var t: float = (float(i) / maxf(1.0, float(cols - 1))) - 0.5
			var sx: float = t * (width_m - 0.52)
			for sz: float in [-0.45, 0.45]:
				var cone := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.012
				cm.bottom_radius = 0.075
				cm.height = 0.92
				cm.radial_segments = 6
				cone.mesh = cm
				cone.material_override = blade_mat
				cone.position = Vector3(sx, 0.46, sz)
				_spike_rig.add_child(cone)

				var warn_ring := MeshInstance3D.new()
				var wm := SphereMesh.new()
				wm.radius = 0.045
				wm.height = 0.09
				warn_ring.mesh = wm
				warn_ring.material_override = _tip_glow_mat
				warn_ring.position = Vector3(sx, 0.88, sz)
				_spike_rig.add_child(warn_ring)


func get_phase() -> StringName:
	return _phase


func set_trap_enabled(on: bool) -> void:
	_enabled = on
	if not on:
		_phase = &"retracted"
		_timer = 0.0


func reset_trap() -> void:
	_phase = &"retracted"
	_timer = 0.0
	_hit_cooldown = 0.0


func _update_sprite_crop(reveal_frac: float) -> void:
	if _spike_sprite == null or _spike_sprite.texture == null:
		return
	var tex: Texture2D = _spike_sprite.texture
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	var f: float = clampf(reveal_frac, 0.0, 1.0)
	if f <= 0.02:
		_spike_sprite.visible = false
		return
	_spike_sprite.visible = true
	var show_h: float = maxf(6.0, th * f)
	_spike_sprite.region_rect = Rect2(0.0, 0.0, tw, show_h)


func _physics_process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(_hit_cooldown - delta, 0.0)
	if not _enabled:
		if _spike_sprite != null:
			_update_sprite_crop(0.0)
		elif _spike_rig != null:
			_spike_rig.position.y = lerpf(_spike_rig.position.y, -0.78, minf(1.0, delta * 12.0))
		if _tip_glow_mat != null:
			_tip_glow_mat.emission_energy_multiplier = 0.0
		return
	_timer += delta
	match _phase:
		&"retracted":
			if _spike_sprite != null:
				var cur_f: float = _spike_sprite.region_rect.size.y / maxf(float(_spike_sprite.texture.get_height()), 1.0) if _spike_sprite.visible else 0.0
				_update_sprite_crop(lerpf(cur_f, 0.0, minf(1.0, delta * 14.0)))
				_spike_sprite.modulate = Color.WHITE
			else:
				_spike_rig.position.y = lerpf(_spike_rig.position.y, -0.78, minf(1.0, delta * 12.0))
			_tip_glow_mat.emission_energy_multiplier = 0.0
			if _timer >= retracted_sec:
				_timer = 0.0
				_phase = &"warning"
				AudioManager.play_sfx_near(global_position, &"sfx_trap_spike_warn", 14.0, 0.08, -8.0)
		&"warning":
			# Tips peek cleanly through floor slot with subtle rattle warning.
			var rattle: float = sin(_timer * 55.0) * 0.025
			var pulse_w: float = 0.5 + 0.5 * sin(_timer * 26.0)
			if _spike_sprite != null:
				_update_sprite_crop(clampf(0.24 + rattle, 0.16, 0.30))
				_spike_sprite.modulate = Color(1.0 + 0.45 * pulse_w, 0.72, 0.44, 1.0)
			else:
				_spike_rig.position.y = lerpf(_spike_rig.position.y, -0.58 + rattle, minf(1.0, delta * 16.0))
			_tip_glow_mat.emission_energy_multiplier = 1.1 + 0.6 * pulse_w
			if _timer >= warning_sec:
				_timer = 0.0
				_phase = &"extended"
				AudioManager.play_sfx_near(global_position, &"sfx_trap_spike_snap", 14.0, 0.05, -4.0)
		&"extended":
			if _spike_sprite != null:
				var cur_e: float = _spike_sprite.region_rect.size.y / maxf(float(_spike_sprite.texture.get_height()), 1.0) if _spike_sprite.visible else 0.24
				# Full reveal now that prop_spike_trap.png is a strict flat orthographic side-view spike row.
				_update_sprite_crop(lerpf(cur_e, 1.0, minf(1.0, delta * 26.0)))
				_spike_sprite.modulate = Color.WHITE
			else:
				_spike_rig.position.y = lerpf(_spike_rig.position.y, 0.02, minf(1.0, delta * 28.0))
			_tip_glow_mat.emission_energy_multiplier = 0.7
			_check_player_hit()
			if _timer >= extended_sec:
				_timer = 0.0
				_phase = &"retracted"


func _check_player_hit() -> void:
	if _hit_cooldown > 0.0:
		return
	for b: Node3D in get_overlapping_bodies():
		if b is JashuPlayer:
			var p: JashuPlayer = b as JashuPlayer
			if p.current_state != &"death" and p.hp > 0:
				p.apply_damage(damage, "Tip: Wait for the floor grate rattle to pass or jump over spikes.")
				p.velocity.y = maxf(p.velocity.y, 6.2)
				_hit_cooldown = 0.75
				break
