class_name KeeperFlameStatue
extends Node3D
## Reusable Checkpoint visual & activation node backed by CheckpointManager (D14).
## Ancient sites show twin-bowl Keeper Statue; modern sites use signal relay / winch / brazier skins.
## Either shooting the marked chest ignition point OR melee-striking either bowl ignites BOTH together.

signal ignited(level_id: int, checkpoint_id: String, method: StringName)

enum CheckpointSkin {
	ANCIENT_STATUE,
	MUSEUM_STATUE,
	PORT_RELAY,
	METRO_RELAY,
	WINCH_STATION,
	CAMP_BRAZIER,
}

const TEX_STATUE: String = "res://assets/sprites/props/prop_keeper_flame_statue.png"
const TEX_RELAY: String = "res://assets/sprites/props/prop_signal_relay.png"
const TEX_BRAZIER: String = "res://assets/sprites/props/prop_brazier.png"

@export var level_id: int = 1
@export var checkpoint_id: String = "cp_1"
@export var skin: CheckpointSkin = CheckpointSkin.ANCIENT_STATUE
@export var respawn_offset: Vector3 = Vector3(-1.4, 0.4, 0.0)
@export var safe_facing: int = 1
@export var max_activation_distance: float = 13.0
@export var hud_label_override: String = ""

var is_lit: bool = false
var _is_modern_relay: bool = false
var _sprite: Sprite3D = null
var _flames: Array[CPUParticles3D] = []
var _beacon_mats: Array[StandardMaterial3D] = []
var _light: OmniLight3D = null
var _chest_glow: MeshInstance3D = null
var _chest_mat: StandardMaterial3D = null
var _prompt_label: Label3D = null


func _ready() -> void:
	_build_visuals()
	_build_hitboxes()
	var spawn_world: Vector3 = global_position + respawn_offset
	spawn_world.z = 0.0
	CheckpointManager.register_checkpoint_anchor(level_id, checkpoint_id, spawn_world, safe_facing)
	# Restore persisted lit state across death, reload, and re-entry.
	if CheckpointManager.is_checkpoint_lit(level_id, checkpoint_id):
		_apply_lit_visuals(false)


func _build_visuals() -> void:
	var tex_path: String = TEX_STATUE
	var ps: float = 0.0052
	var sprite_y: float = 1.56
	var flame_offsets: Array[Vector3] = [Vector3(-0.99, 2.727, 0.14), Vector3(1.008, 2.724, 0.14)]
	var chest_pos := Vector3(-0.028, 2.055, 0.18)

	_is_modern_relay = skin in [CheckpointSkin.PORT_RELAY, CheckpointSkin.METRO_RELAY, CheckpointSkin.WINCH_STATION]
	match skin:
		CheckpointSkin.PORT_RELAY, CheckpointSkin.METRO_RELAY, CheckpointSkin.WINCH_STATION:
			tex_path = TEX_RELAY
			ps = 0.0052
			sprite_y = 1.40
			flame_offsets = [Vector3(-0.65, 2.49, 0.14), Vector3(0.67, 2.50, 0.14)]
			chest_pos = Vector3(0.0, 1.43, 0.16)
		CheckpointSkin.CAMP_BRAZIER:
			tex_path = TEX_BRAZIER
			ps = 0.0038
			sprite_y = 0.92
			flame_offsets = [Vector3(-0.22, 1.62, 0.12), Vector3(0.22, 1.62, 0.12)]
			chest_pos = Vector3(0.0, 1.25, 0.16)
		_:
			tex_path = TEX_STATUE
			ps = 0.0052
			sprite_y = 1.56
			flame_offsets = [Vector3(-0.99, 2.727, 0.14), Vector3(1.008, 2.724, 0.14)]
			chest_pos = Vector3(-0.028, 2.055, 0.18)

	_sprite = Sprite3D.new()
	_sprite.name = "CheckpointVisual"
	if ResourceLoader.exists(tex_path):
		_sprite.texture = load(tex_path) as Texture2D
	_sprite.pixel_size = ps
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_sprite.position = Vector3(0.0, sprite_y, -0.35)
	add_child(_sprite)

	# Subtle halo cue over the painted chest scarab / relay button.
	_chest_glow = MeshInstance3D.new()
	_chest_glow.name = "IgnitionCue"
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	_chest_glow.mesh = sm
	_chest_mat = StandardMaterial3D.new()
	_chest_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_chest_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_chest_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_chest_mat.albedo_color = Color(0.95, 0.68, 0.22, 0.34) if _is_modern_relay else Color(1.0, 0.78, 0.28, 0.38)
	_chest_glow.material_override = _chest_mat
	_chest_glow.position = chest_pos + Vector3(0.0, 0.0, -0.30)
	add_child(_chest_glow)

	if _is_modern_relay:
		# Soft additive status halos placed flush over the two painted relay lamp lenses (no floating 3D housings).
		var lgrad := Gradient.new()
		lgrad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		lgrad.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.92),
			Color(1.0, 1.0, 1.0, 0.34),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		var ltex := GradientTexture2D.new()
		ltex.gradient = lgrad
		ltex.fill = GradientTexture2D.FILL_RADIAL
		ltex.fill_from = Vector2(0.5, 0.5)
		ltex.fill_to = Vector2(0.5, 0.0)
		ltex.width = 64
		ltex.height = 64
		for i: int in 2:
			var bmat := StandardMaterial3D.new()
			bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			bmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			bmat.albedo_texture = ltex
			bmat.albedo_color = Color(1.0, 0.72, 0.24, 0.28)
			var halo := MeshInstance3D.new()
			halo.name = "RelayLampHalo%d" % (i + 1)
			var qm_r := QuadMesh.new()
			qm_r.size = Vector2(0.56, 0.56)
			halo.mesh = qm_r
			halo.material_override = bmat
			halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			halo.position = flame_offsets[i] + Vector3(0.0, 0.0, -0.35)
			add_child(halo)
			_beacon_mats.append(bmat)
	else:
		# Soft radial additive flame texture (no flat orange square quads).
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.28, 0.62, 1.0])
		grad.colors = PackedColorArray([
			Color(1.0, 0.96, 0.72, 1.0),
			Color(1.0, 0.62, 0.18, 0.88),
			Color(0.92, 0.24, 0.04, 0.42),
			Color(0.18, 0.04, 0.0, 0.0),
		])
		var gtex := GradientTexture2D.new()
		gtex.gradient = grad
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(0.5, 0.0)
		gtex.width = 64
		gtex.height = 64

		var qm := QuadMesh.new()
		qm.size = Vector2(0.52, 0.68)
		var fmat := StandardMaterial3D.new()
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		fmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		fmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		fmat.albedo_texture = gtex
		qm.material = fmat

		for i: int in 2:
			var fl := CPUParticles3D.new()
			fl.name = "FlameBowl%d" % (i + 1)
			fl.mesh = qm
			fl.amount = 18
			fl.lifetime = 0.52
			fl.preprocess = 0.35
			fl.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			fl.emission_sphere_radius = 0.12
			fl.direction = Vector3(0.0, 1.0, 0.0)
			fl.spread = 14.0
			fl.gravity = Vector3(0.0, 2.6, 0.0)
			fl.initial_velocity_min = 0.55
			fl.initial_velocity_max = 1.25
			fl.scale_amount_min = 0.55
			fl.scale_amount_max = 1.10
			fl.position = flame_offsets[i] + Vector3(0.0, 0.04, -0.35)
			fl.emitting = false
			fl.visible = false
			fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(fl)
			_flames.append(fl)

	_light = OmniLight3D.new()
	_light.light_color = Color(0.28, 0.92, 0.78) if _is_modern_relay else Color(1.0, 0.68, 0.26)
	_light.omni_range = 5.5 if _is_modern_relay else 10.0
	_light.light_energy = 0.0
	_light.position = Vector3(0.0, 2.65 if _is_modern_relay else 2.2, 0.9)
	_light.visible = false
	_light.add_to_group(&"dynamic_scene_lights")
	add_child(_light)

	_prompt_label = Label3D.new()
	_prompt_label.name = "CheckpointHint"
	_prompt_label.text = "SHOOT OR HIT RELAY" if _is_modern_relay else "SHOOT SEAL OR HIT BOWL"
	_prompt_label.font_size = 24
	_prompt_label.pixel_size = 0.0046
	_prompt_label.position = Vector3(0.0, 3.30, -0.10)
	EclipseAAATheme.style_label_3d(_prompt_label, false, Color(0.96, 0.86, 0.52, 0.96))
	add_child(_prompt_label)


func _build_hitboxes() -> void:
	# Ranged ignition hitbox (chest seal / relay core).
	var core := _IgnitionTarget.new()
	core.name = "ChestIgnitionTarget"
	core.statue = self
	core.mode = &"ranged"
	core.position = Vector3(0.0, 1.40, 0.0)
	core.collision_layer = 16
	core.collision_mask = 0
	var ccs := CollisionShape3D.new()
	var csh := BoxShape3D.new()
	csh.size = Vector3(0.85, 0.95, 1.8)
	ccs.shape = csh
	core.add_child(ccs)
	add_child(core)

	# Melee hitboxes for left & right hand-held fire bowls.
	var offsets_x: Array[float] = [-1.08, 1.08]
	if skin != CheckpointSkin.ANCIENT_STATUE and skin != CheckpointSkin.MUSEUM_STATUE:
		offsets_x = [-0.55, 0.55]
	for idx: int in 2:
		var bowl := _IgnitionTarget.new()
		bowl.name = "BowlHitbox%d" % (idx + 1)
		bowl.statue = self
		bowl.mode = &"melee"
		bowl.position = Vector3(offsets_x[idx], 1.55, 0.0)
		bowl.collision_layer = 16
		bowl.collision_mask = 0
		var bcs := CollisionShape3D.new()
		var bsh := BoxShape3D.new()
		bsh.size = Vector3(0.85, 1.15, 2.0)
		bcs.shape = bsh
		bowl.add_child(bcs)
		add_child(bowl)


func activate_by_player(method: StringName) -> bool:
	var p: JashuPlayer = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	# Guard against stray combat shots from far across the arena.
	if p != null and is_instance_valid(p):
		var dist: float = p.global_position.distance_to(global_position)
		if dist > max_activation_distance:
			return false
	if is_lit:
		return false
	var spawn_world: Vector3 = global_position + respawn_offset
	spawn_world.z = 0.0
	var label_txt: String = hud_label_override
	if label_txt.is_empty():
		label_txt = "KEEPER FLAME LIT" if (skin == CheckpointSkin.ANCIENT_STATUE or skin == CheckpointSkin.MUSEUM_STATUE) else "CHECKPOINT ACTIVATED"
	CheckpointManager.activate_checkpoint(level_id, checkpoint_id, spawn_world, safe_facing, label_txt, true)
	_apply_lit_visuals(true)
	if p != null and is_instance_valid(p):
		p.set_external_prompt(label_txt)
		p.add_trauma(0.10)
	ignited.emit(level_id, checkpoint_id, method)
	return true


func _apply_lit_visuals(play_fx: bool) -> void:
	is_lit = true
	for fl: CPUParticles3D in _flames:
		fl.visible = true
		fl.emitting = true
	for bmat: StandardMaterial3D in _beacon_mats:
		bmat.albedo_color = Color(0.28, 1.0, 0.78, 0.86)
	if _light != null:
		_light.visible = true
		var target_e: float = 1.05 if _is_modern_relay else 2.8
		if play_fx:
			_light.light_energy = 0.0
			var tw: Tween = create_tween()
			tw.tween_property(_light, "light_energy", target_e, 0.35).set_trans(Tween.TRANS_BACK)
		else:
			_light.light_energy = target_e * 0.86
	if _chest_mat != null:
		_chest_mat.albedo_color = Color(0.28, 1.0, 0.76, 0.72) if _is_modern_relay else Color(1.0, 0.90, 0.48, 0.65)
	if _prompt_label != null:
		_prompt_label.text = "CHECKPOINT SAVED" if _is_modern_relay else "SAVED"
		_prompt_label.modulate = Color(0.46, 1.0, 0.82, 0.92) if _is_modern_relay else Color(1.0, 0.88, 0.48, 0.85)
	if play_fx:
		AudioManager.play_sfx(&"statue_ignite", 0.04, -1.0)


class _IgnitionTarget extends StaticBody3D:
	var statue: KeeperFlameStatue = null
	var mode: StringName = &"ranged"

	func take_bullet_hit(_dmg: int, _is_head: bool = false) -> void:
		if statue != null and (mode == &"ranged" or mode == &"melee"):
			statue.activate_by_player(&"ranged")

	func take_melee_hit(_dmg: int, _posture: int = 0) -> void:
		if statue != null:
			statue.activate_by_player(&"melee")
