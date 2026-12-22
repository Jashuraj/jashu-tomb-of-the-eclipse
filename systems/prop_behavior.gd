class_name PropBehavior
extends Node
## Lightweight runtime behavior controller attached to edited or spawned props.
## Supports static, bob_float, sway_hang, patrol_x, spin_y, flicker, hazard, breakable,
## solid layer-1 collision, and hide_in_play without leaking or breaking ALPHA_CUT_DISCARD.

const BEHAVIOR_MODES: Array[String] = [
	"static",
	"bob_float",
	"sway_hang",
	"patrol_x",
	"spin_y",
	"flicker",
	"hazard",
	"breakable",
]

class PropHitBody extends StaticBody3D:
	var owner_behavior: PropBehavior = null

	func take_melee_hit(_dmg: int, _posture: int) -> void:
		if owner_behavior != null and owner_behavior.mode == "breakable":
			owner_behavior.trigger_break()

	func take_bullet_hit(_dmg: int, _is_headshot: bool) -> void:
		if owner_behavior != null and owner_behavior.mode == "breakable":
			owner_behavior.trigger_break()

var mode: String = "static"
var solid: bool = false
var hidden_in_play: bool = false
var amp: float = 0.45
var speed: float = 1.8
var damage: int = 10

var _target: Node3D = null
var _base_pos: Vector3 = Vector3.ZERO
var _base_rot_deg: Vector3 = Vector3.ZERO
var _base_modulate: Color = Color.WHITE
var _has_base: bool = false
var _time: float = 0.0
var _broken: bool = false
var _hazard_cd: float = 0.0
var _body: PropHitBody = null
var _hazard_area: Area3D = null


static func default_config() -> Dictionary:
	return {
		"mode": "static",
		"solid": false,
		"hidden_in_play": false,
		"amp": 0.45,
		"speed": 1.8,
		"damage": 10,
	}


static func is_default_config(cfg: Dictionary) -> bool:
	return (
		str(cfg.get("mode", "static")) == "static"
		and not bool(cfg.get("solid", false))
		and not bool(cfg.get("hidden_in_play", false))
	)


func configure(cfg: Dictionary, editor_open: bool = false, capture_base: bool = false) -> void:
	_target = get_parent() as Node3D
	if _target == null:
		return
	if not _has_base or capture_base:
		update_base()
	else:
		_restore_motion_base()
	mode = str(cfg.get("mode", "static"))
	if not BEHAVIOR_MODES.has(mode):
		mode = "static"
	solid = bool(cfg.get("solid", false))
	hidden_in_play = bool(cfg.get("hidden_in_play", false))
	amp = clampf(float(cfg.get("amp", 0.45)), 0.05, 10.0)
	speed = clampf(float(cfg.get("speed", 1.8)), 0.1, 10.0)
	damage = clampi(int(cfg.get("damage", 10)), 0, 100)
	_broken = false
	_time = 0.0
	_sync_colliders()
	apply_editor_visibility(editor_open)


func update_base() -> void:
	_target = get_parent() as Node3D
	if _target == null:
		return
	_base_pos = _target.position
	_base_rot_deg = _target.rotation_degrees
	var sp: SpriteBase3D = _get_sprite()
	if sp != null:
		_base_modulate = sp.modulate
	_has_base = true


func get_config() -> Dictionary:
	return {
		"mode": mode,
		"solid": solid,
		"hidden_in_play": hidden_in_play,
		"amp": snappedf(amp, 0.01),
		"speed": snappedf(speed, 0.01),
		"damage": damage,
	}


func apply_editor_visibility(editor_open: bool) -> void:
	if _target == null or not is_instance_valid(_target):
		return
	if _broken and not editor_open:
		_target.visible = false
		return
	if hidden_in_play:
		_target.visible = editor_open
		var sp: SpriteBase3D = _get_sprite()
		if sp != null:
			sp.modulate = Color(_base_modulate.r, _base_modulate.g, _base_modulate.b, 0.45 if editor_open else 1.0)
	else:
		_target.visible = true
		var sp2: SpriteBase3D = _get_sprite()
		if sp2 != null:
			sp2.modulate = _base_modulate


func trigger_break() -> void:
	if _broken or _target == null or not is_instance_valid(_target):
		return
	_broken = true
	_target.visible = false
	if _body != null:
		_body.collision_layer = 0
	if _hazard_area != null:
		_hazard_area.monitoring = false


func _process(delta: float) -> void:
	if _target == null or not is_instance_valid(_target) or _broken:
		return
	_time += delta
	if _hazard_cd > 0.0:
		_hazard_cd = maxf(0.0, _hazard_cd - delta)
	match mode:
		"bob_float":
			_target.position = _base_pos + Vector3(0.0, sin(_time * speed) * amp, 0.0)
		"sway_hang":
			_target.rotation_degrees = Vector3(_base_rot_deg.x, _base_rot_deg.y, _base_rot_deg.z + sin(_time * speed) * amp * 22.0)
		"patrol_x":
			_target.position = _base_pos + Vector3(sin(_time * speed) * amp, 0.0, 0.0)
		"spin_y":
			_target.rotation_degrees = Vector3(_base_rot_deg.x, wrapf(_base_rot_deg.y + _time * speed * 45.0, -180.0, 180.0), _base_rot_deg.z)
		"flicker":
			var sp: SpriteBase3D = _get_sprite()
			if sp != null:
				var pulse: float = 0.88 + 0.18 * sin(_time * speed * 4.5) + 0.08 * sin(_time * speed * 11.3)
				sp.modulate = Color(_base_modulate.r * pulse, _base_modulate.g * pulse, _base_modulate.b * pulse, _base_modulate.a)
		"hazard":
			if _hazard_area != null and _hazard_cd <= 0.0 and damage > 0:
				for b: Node3D in _hazard_area.get_overlapping_bodies():
					if b.has_method(&"apply_damage"):
						b.call(&"apply_damage", damage, "Watch out for arena hazards.")
						_hazard_cd = 0.85
						break


func _exit_tree() -> void:
	_restore_motion_base()


func _restore_motion_base() -> void:
	if _target == null or not is_instance_valid(_target) or not _has_base:
		return
	_target.position = _base_pos
	_target.rotation_degrees = _base_rot_deg
	var sp: SpriteBase3D = _get_sprite()
	if sp != null:
		sp.modulate = _base_modulate


func _sync_colliders() -> void:
	var need_body: bool = solid or mode == "breakable"
	var half_ext: Vector3 = _estimate_half_extents()
	if need_body:
		if _body == null or not is_instance_valid(_body):
			_body = PropHitBody.new()
			_body.name = "LivePropBody"
			_body.owner_behavior = self
			var cs := CollisionShape3D.new()
			cs.name = "Shape"
			_body.add_child(cs)
			_target.add_child(_body)
		var layer_val: int = 0
		if solid:
			layer_val |= 1
		if mode == "breakable":
			layer_val |= 16
		_body.collision_layer = layer_val
		_body.collision_mask = 0
		var box := BoxShape3D.new()
		box.size = half_ext * 2.0
		(_body.get_node("Shape") as CollisionShape3D).shape = box
	elif _body != null and is_instance_valid(_body):
		_body.queue_free()
		_body = null

	if mode == "hazard":
		if _hazard_area == null or not is_instance_valid(_hazard_area):
			_hazard_area = Area3D.new()
			_hazard_area.name = "LiveHazardArea"
			_hazard_area.collision_layer = 0
			_hazard_area.collision_mask = 2
			var hcs := CollisionShape3D.new()
			hcs.name = "Shape"
			_hazard_area.add_child(hcs)
			_target.add_child(_hazard_area)
		_hazard_area.monitoring = true
		var hbox := BoxShape3D.new()
		hbox.size = Vector3(maxf(0.6, half_ext.x * 1.9), maxf(0.6, half_ext.y * 1.9), maxf(1.2, half_ext.z * 2.0))
		(_hazard_area.get_node("Shape") as CollisionShape3D).shape = hbox
	elif _hazard_area != null and is_instance_valid(_hazard_area):
		_hazard_area.queue_free()
		_hazard_area = null


func _estimate_half_extents() -> Vector3:
	var sp: SpriteBase3D = _get_sprite()
	if sp is Sprite3D and (sp as Sprite3D).texture != null:
		var t: Texture2D = (sp as Sprite3D).texture
		var ps: float = (sp as Sprite3D).pixel_size
		var hw: float = maxf(0.25, float(t.get_width()) * ps * 0.42)
		var hh: float = maxf(0.25, float(t.get_height()) * ps * 0.48)
		return Vector3(hw, hh, 0.45)
	for ch: Node in _target.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = ch as MeshInstance3D
		if mi.mesh is BoxMesh:
			return ((mi.mesh as BoxMesh).size * 0.5).max(Vector3(0.25, 0.25, 0.25))
	if _target is MeshInstance3D and (_target as MeshInstance3D).mesh is BoxMesh:
		return (((_target as MeshInstance3D).mesh as BoxMesh).size * 0.5).max(Vector3(0.25, 0.25, 0.25))
	return Vector3(0.5, 0.6, 0.45)


func _get_sprite() -> SpriteBase3D:
	if _target is SpriteBase3D:
		return _target as SpriteBase3D
	for ch: Node in _target.get_children():
		if ch is SpriteBase3D:
			return ch as SpriteBase3D
	return null
