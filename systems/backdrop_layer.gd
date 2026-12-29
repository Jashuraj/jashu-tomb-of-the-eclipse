class_name BackdropLayer
extends Node3D
## Lightweight 2.5D parallax backdrop system (gl_compatibility safe, zero extra dynamic lights).
## Supports painted 1920x1080 panoramas via auto-swap plus rich 3D atmospheric fallback layers.

const SKY_SHADER: Shader = preload("res://shaders/sky_gradient.gdshader")
const HARBOR_WATER_SHADER: Shader = preload("res://shaders/harbor_water.gdshader")
const PARALLAX_STRIP_SHADER: Shader = preload("res://shaders/parallax_strip.gdshader")
const PARALLAX_SKY_SHADER: Shader = preload("res://shaders/parallax_sky.gdshader")
const PANORAMA_Z: float = -28.0
const PARALLAX_MID_Z: float = -18.0
const PARALLAX_FG_Z: float = 2.35
const PARALLAX_RATE: float = 0.14
const PARALLAX_SKY_RATE: float = 0.04
const PARALLAX_MID_RATE: float = 0.24
const PARALLAX_FG_RATE: float = 1.28
const PARALLAX_MAX_SHIFT: float = 12.0
const LEVEL_MID_X: float = 96.0
const HARBOR_HORIZON_UV_Y: float = 0.64
const PX_DIR: String = "res://assets/textures/parallax/"
const MID_TILE_W: float = 39.2
const MID_TILE_H: float = 16.8
const FG_TILE_W: float = 28.4
const FG_TILE_H: float = 7.1

const PARALLAX_KITS: Dictionary = {
	"res://assets/textures/backgrounds/bg_l1_pier_nine.png": {
		"sky": PX_DIR + "px_sky_cairo_night.png",
		"mid": PX_DIR + "px_l01_harbor_mid.png",
		"fg": "",
		"mid_y": 2.1,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l01_cargo_hold_interior.png": {
		"sky": "",
		"mid": "",
		"fg": "",
	},
	"res://assets/textures/backgrounds/bg_l2_cairo_museum.png": {
		"sky": PX_DIR + "px_sky_cairo_night.png",
		"mid": PX_DIR + "px_l02_museum_mid.png",
		"fg": "",
		"mid_y": 3.4,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.62, 0.66, 0.76, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l3_viaduct_chase.png": {
		"sky": PX_DIR + "px_sky_cairo_night.png",
		"mid": PX_DIR + "px_l03_viaduct_mid.png",
		"fg": "",
		"mid_y": 1.4,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l4_auction_ship.png": {
		"sky": PX_DIR + "px_sky_cairo_night.png",
		"mid": PX_DIR + "px_l04_ship_mid.png",
		"fg": "",
		"mid_y": 2.0,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l04_ship_vault_interior.png": {
		"sky": "",
		"mid": "",
		"fg": "",
	},
	"res://assets/textures/backgrounds/bg_l5_bent_pyramid.png": {
		"sky": PX_DIR + "px_sky_dahshur_dusk.png",
		"mid": PX_DIR + "px_l05_bent_exterior_mid.png",
		"fg": "",
		"mid_y": 2.2,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l7_the_angle_breaks.png": {
		"sky": PX_DIR + "px_sky_dahshur_dusk.png",
		"mid": PX_DIR + "px_l05_crypt_interior_mid.png",
		"fg": "",
		"mid_y": 3.0,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.24, 0.19, 0.15, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l6_two_doors.png": {
		"sky": PX_DIR + "px_sky_dahshur_dusk.png",
		"mid": PX_DIR + "px_l05_crypt_interior_mid.png",
		"fg": "",
		"mid_y": 3.0,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.24, 0.19, 0.15, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l06_sand_warden_arena.png": {
		"sky": "",
		"mid": "",
		"fg": "",
	},
	"res://assets/textures/backgrounds/bg_l8_red_dust_workbench.png": {
		"sky": PX_DIR + "px_sky_dahshur_day.png",
		"mid": PX_DIR + "px_l07_red_camp_mid.png",
		"fg": "",
		"mid_y": 2.0,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png": {
		"sky": "",
		"mid": "",
		"fg": "",
	},
	"res://assets/textures/backgrounds/bg_l9_red_pyramid.png": {
		"sky": PX_DIR + "px_sky_dahshur_day.png",
		"mid": PX_DIR + "px_l08_red_interior_mid.png",
		"fg": "",
		"mid_y": 3.0,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.45, 0.40, 0.36, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l10_aswan_quarry.png": {
		"sky": PX_DIR + "px_sky_dahshur_dusk.png",
		"mid": PX_DIR + "px_l09_quarry_mid.png",
		"fg": "",
		"mid_y": 2.0,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l10_gunship_rig_arena.png": {
		"sky": "",
		"mid": "",
		"fg": "",
	},
	"res://assets/textures/backgrounds/bg_l11_nile_barge_day.png": {
		"sky": PX_DIR + "px_sky_nile_day.png",
		"mid": PX_DIR + "px_l11_nile_day_mid.png",
		"fg": "",
		"mid_y": 2.0,
		"mid_alpha": 1.0,
	},
	"res://assets/textures/backgrounds/bg_l14_granite_cage.png": {
		"sky": PX_DIR + "px_sky_cairo_night.png",
		"mid": PX_DIR + "px_l12_prison_mid.png",
		"fg": "",
		"mid_y": 2.2,
		"mid_alpha": 0.96,
		"mid_tint": Color(0.84, 0.86, 0.90, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l16_forest_of_stones.png": {
		"sky": PX_DIR + "px_sky_sinai_night.png",
		"mid": PX_DIR + "px_l13_sinai_mid.png",
		"fg": "",
		"mid_y": 1.9,
		"mid_alpha": 1.0,
		"mid_tint": Color(0.76, 0.72, 0.82, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l17_first_alphabet.png": {
		"sky": PX_DIR + "px_sky_sinai_night.png",
		"mid": PX_DIR + "px_l14_turquoise_mine_mid.png",
		"fg": "",
		"mid_y": 3.0,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.24, 0.30, 0.34, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l18_turquoise_cave.png": {
		"sky": PX_DIR + "px_sky_sinai_night.png",
		"mid": PX_DIR + "px_l14_turquoise_mine_mid.png",
		"fg": "",
		"mid_y": 3.0,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.22, 0.30, 0.34, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l19_broken_seal.png": {
		"sky": PX_DIR + "px_sky_sinai_night.png",
		"mid": PX_DIR + "px_l15_shrine_mid.png",
		"fg": "",
		"mid_y": 3.2,
		"mid_alpha": 1.0,
		"sky_tint": Color(0.26, 0.34, 0.38, 1.0),
	},
	"res://assets/textures/backgrounds/bg_l20_oath_stone.png": {
		"sky": PX_DIR + "px_sky_eclipse_summit.png",
		"mid": PX_DIR + "px_l16_summit_mid.png",
		"fg": "",
		"mid_y": 2.4,
		"mid_alpha": 1.0,
		"sky_y_bias": -10.5,
	},
}

var _mode: StringName = &"harbor"
var _target: Node3D = null
var _sky_quad: MeshInstance3D = null
var _mid_quad: MeshInstance3D = null
var _fg_quad: MeshInstance3D = null
var _mid_mat: ShaderMaterial = null
var _fg_mat: StandardMaterial3D = null
var _sky_mat_scrolling: ShaderMaterial = null
var _cached_cam: Camera3D = null
var _last_sky_off: float = -1.0
var _last_mid_off: float = -1.0
var _active_kit: Dictionary = {}
var _active_panorama_path: String = ""
var _mid_y_bias: float = 3.6
var _fg_h: float = FG_TILE_H
var _fg_tile_w: float = FG_TILE_W
var _skyline_root: Node3D = null
var _water_plane: MeshInstance3D = null
var _water_mat: StandardMaterial3D = null
var _water_time: float = 0.0
var _has_panorama: bool = false
var _panorama_y_offset: float = 0.0
var _panorama_scale_mult: float = 1.0
var _panorama_tint: Color = Color.WHITE
var _foreground_layer: ForegroundParallaxLayer = null
var _story_beats: StoryBeatsDirector = null


func configure_visual_parity(y_offset: float = 0.0, scale_mult: float = 1.0, tint: Color = Color.WHITE) -> void:
	_panorama_y_offset = y_offset
	_panorama_scale_mult = clampf(scale_mult, 0.55, 1.35)
	_panorama_tint = tint
	if _sky_quad != null and _has_panorama:
		if _sky_quad.mesh is QuadMesh:
			# Preserve 120x68 floor coverage when multi-plane scrolling sky strip is active.
			var eff_scale: float = 1.0 if _sky_mat_scrolling != null else _panorama_scale_mult
			(_sky_quad.mesh as QuadMesh).size = Vector2(120.0 * eff_scale, 68.0 * eff_scale)
		if _sky_quad.material_override is StandardMaterial3D:
			var st: Color = _active_kit.get("sky_tint", Color.WHITE) if _sky_mat_scrolling == null else Color.WHITE
			(_sky_quad.material_override as StandardMaterial3D).albedo_color = _panorama_tint * st
		elif _sky_quad.material_override is ShaderMaterial:
			(_sky_quad.material_override as ShaderMaterial).set_shader_parameter(&"tint_color", _panorama_tint)
	_sync_parallax()


func set_zone_backdrop(mode: StringName, panorama_path: String, y_offset: float = 0.0, scale_mult: float = 1.0, tint: Color = Color.WHITE) -> void:
	_mode = mode
	_panorama_y_offset = y_offset
	_panorama_scale_mult = clampf(scale_mult, 0.55, 1.35)
	_panorama_tint = tint
	_apply_parallax_kit(panorama_path)
	if _water_plane != null:
		_water_plane.visible = (mode == &"harbor" or mode == &"ship")
	if _foreground_layer != null:
		_foreground_layer.switch_mode(mode)
	_sync_parallax()


func _ensure_parallax_planes() -> void:
	if _mid_quad == null:
		_mid_quad = MeshInstance3D.new()
		_mid_quad.name = "ParallaxMidPlane"
		var mq := QuadMesh.new()
		mq.size = Vector2(MID_TILE_W * 3.0, MID_TILE_H)
		_mid_quad.mesh = mq
		_mid_quad.position = Vector3(0.0, _mid_y_bias, PARALLAX_MID_Z)
		_mid_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mid_quad.visible = false
		add_child(_mid_quad)
	if _fg_quad == null:
		_fg_quad = MeshInstance3D.new()
		_fg_quad.name = "ParallaxFgPlane"
		var fq := QuadMesh.new()
		fq.size = Vector2(FG_TILE_W * 1.5, FG_TILE_H)
		_fg_quad.mesh = fq
		_fg_quad.position = Vector3(0.0, 1.08, PARALLAX_FG_Z)
		_fg_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fg_quad.visible = false
		add_child(_fg_quad)


func _make_seamless_strip_mat(tex_path: String, alpha: float, tiles_x: float, tint: Color, is_sky: bool) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = PARALLAX_SKY_SHADER if is_sky else PARALLAX_STRIP_SHADER
	sm.set_shader_parameter(&"strip_tex", load(tex_path) as Texture2D)
	sm.set_shader_parameter(&"tiles_x", tiles_x)
	sm.set_shader_parameter(&"uv_x_offset", 0.0)
	sm.set_shader_parameter(&"uv_y_scale", 0.992)
	sm.set_shader_parameter(&"uv_y_offset", 0.004)
	sm.set_shader_parameter(&"blend_width", 0.14)
	sm.set_shader_parameter(&"tint_color", Color(tint.r, tint.g, tint.b, alpha))
	return sm


func _make_strip_mat(tex_path: String, alpha: float, tiles_x: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if alpha < 0.999 or tex_path.ends_with("_mid.png") or tex_path.ends_with("_fg.png") else BaseMaterial3D.TRANSPARENCY_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED if m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA else BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	m.albedo_texture = load(tex_path) as Texture2D
	m.albedo_color = Color(tint.r, tint.g, tint.b, alpha)
	var is_high: bool = SaveManager.get_effective_graphics_preset() == "high"
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC if is_high else BaseMaterial3D.TEXTURE_FILTER_LINEAR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.uv1_scale = Vector3(tiles_x, 0.992, 1.0)
	m.uv1_offset = Vector3(0.0, 0.004, 0.0)
	return m


func _apply_parallax_kit(panorama_path: String) -> void:
	_ensure_parallax_planes()
	_active_panorama_path = panorama_path
	_active_kit = PARALLAX_KITS.get(panorama_path, {}) as Dictionary
	var sky_path: String = str(_active_kit.get("sky", ""))
	var mid_path: String = str(_active_kit.get("mid", ""))
	var fg_path: String = str(_active_kit.get("fg", ""))
	var use_sky_strip: bool = (not sky_path.is_empty() and ResourceLoader.exists(sky_path))
	var chosen_plane0: String = sky_path if use_sky_strip else panorama_path

	if _sky_quad != null and not chosen_plane0.is_empty() and ResourceLoader.exists(chosen_plane0):
		_has_panorama = true
		var eff_scale: float = 1.0 if use_sky_strip else _panorama_scale_mult
		if _sky_quad.mesh is QuadMesh:
			(_sky_quad.mesh as QuadMesh).size = Vector2(120.0 * eff_scale, 68.0 * eff_scale)
		if use_sky_strip:
			var st_s: Color = _active_kit.get("sky_tint", Color.WHITE)
			_sky_mat_scrolling = _make_seamless_strip_mat(chosen_plane0, 1.0, 1.4, _panorama_tint * st_s, true)
			_last_sky_off = -1.0
			_sky_quad.material_override = _sky_mat_scrolling
		else:
			_sky_mat_scrolling = null
			var pm := StandardMaterial3D.new()
			pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			pm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
			pm.albedo_texture = load(chosen_plane0) as Texture2D
			var st: Color = _active_kit.get("sky_tint", Color.WHITE)
			pm.albedo_color = _panorama_tint * st
			pm.cull_mode = BaseMaterial3D.CULL_DISABLED
			_sky_quad.material_override = pm

	if _mid_quad != null:
		if not mid_path.is_empty() and ResourceLoader.exists(mid_path):
			_mid_y_bias = float(_active_kit.get("mid_y", 3.6))
			var ma: float = float(_active_kit.get("mid_alpha", 0.96))
			var mt: Color = _active_kit.get("mid_tint", Color.WHITE)
			_mid_mat = _make_seamless_strip_mat(mid_path, ma, 3.0, mt, false)
			_last_mid_off = -1.0
			_mid_quad.material_override = _mid_mat
			_mid_quad.visible = true
		else:
			_mid_mat = null
			_mid_quad.visible = false

	if _fg_quad != null:
		if not fg_path.is_empty() and ResourceLoader.exists(fg_path):
			_fg_h = float(_active_kit.get("fg_h", FG_TILE_H))
			_fg_tile_w = _fg_h * 4.0
			if _fg_quad.mesh is QuadMesh:
				(_fg_quad.mesh as QuadMesh).size = Vector2(_fg_tile_w * 1.5, _fg_h)
			_fg_mat = _make_strip_mat(fg_path, 1.0, 1.5, Color.WHITE)
			_fg_mat.render_priority = 4
			_fg_quad.material_override = _fg_mat
			_fg_quad.visible = true
		else:
			_fg_mat = null
			_fg_quad.visible = false


func get_active_mode() -> StringName:
	return _mode


func setup(mode: StringName, track_target: Node3D, panorama_path: String = "") -> void:
	_mode = mode
	_target = track_target
	_build_sky_backdrop(panorama_path)
	match mode:
		&"harbor":
			if not _has_panorama:
				_build_harbor_skyline()
			_build_animated_harbor_water(-0.92)
		&"museum":
			if not _has_panorama:
				_build_museum_arches()
		&"viaduct":
			if not _has_panorama:
				_build_cairo_skyline()
		&"ship":
			if not _has_panorama:
				_build_cairo_skyline()
			_build_animated_harbor_water(-1.25)
		&"desert":
			if not _has_panorama:
				_build_desert_pyramids()
		&"tomb":
			if not _has_panorama:
				_build_tomb_vaults()
	# Automatically mount 2.5D ForegroundParallaxLayer + standardized biome particles across Levels 1-10.
	if _foreground_layer == null:
		_foreground_layer = ForegroundParallaxLayer.new()
		_foreground_layer.name = "ForegroundParallaxLayer"
		add_child(_foreground_layer)
		_foreground_layer.setup(mode, track_target)
	# Auto-mount non-blocking spatial 4-beat story triggers (mid, action, exit) across legacy Levels 1-20.
	var owner_check: Node = get_parent()
	var is_reboot_pilot: bool = (owner_check != null and owner_check.has_meta(&"skip_legacy_dressing"))
	var resolved_lvl: int = _infer_level_num()
	if not is_reboot_pilot and _story_beats == null and resolved_lvl >= 1 and resolved_lvl <= 20:
		_story_beats = StoryBeatsDirector.new()
		_story_beats.name = "StoryBeatsDirector"
		add_child(_story_beats)
		_story_beats.setup(track_target, resolved_lvl)
	if not is_reboot_pilot:
		call_deferred("_apply_world_sprite_dresser", resolved_lvl)
	_sync_parallax()


func _apply_world_sprite_dresser(resolved_lvl: int) -> void:
	if not is_inside_tree():
		return
	var owner_node: Node = get_parent()
	if owner_node != null and resolved_lvl >= 1 and resolved_lvl <= 20:
		WorldSpriteDresser.dress_level(owner_node, _mode, resolved_lvl)
		LevelJsonApplier.apply_for_level(owner_node, resolved_lvl)
	var editor: Node = get_node_or_null("/root/LiveLevelEditor")
	if editor != null and owner_node != null:
		editor.call(&"apply_layout_for_node", owner_node, resolved_lvl)


func _infer_level_num() -> int:
	var owner_node: Node = get_parent()
	if owner_node != null and not owner_node.scene_file_path.is_empty():
		var fn: String = owner_node.scene_file_path.get_file()
		if fn.begins_with("s1_l") and fn.length() >= 6:
			var num_str: String = fn.substr(4, 2)
			if num_str.is_valid_int():
				return int(num_str)
	return GameManager.current_level


func _process(delta: float) -> void:
	_water_time += delta
	_sync_parallax()
	if _water_mat != null:
		_water_mat.uv1_offset = Vector3(_water_time * 0.04, sin(_water_time * 0.7) * 0.03, 0.0)


func _sync_parallax() -> void:
	if _target == null or not is_instance_valid(_target):
		return
	if _cached_cam == null or not is_instance_valid(_cached_cam) or not _cached_cam.current:
		_cached_cam = get_viewport().get_camera_3d() if is_inside_tree() else null
	var cam: Camera3D = _cached_cam
	var cx: float = cam.global_position.x if cam != null else _target.global_position.x
	var cy: float = cam.global_position.y if cam != null else (_target.global_position.y + 2.2)
	var px: float = _target.global_position.x
	if _sky_quad != null:
		if _sky_mat_scrolling != null:
			_sky_quad.position.x = cx
			_sky_quad.position.y = maxf(cy + 3.0, 4.4) + float(_active_kit.get("sky_y_bias", 0.0))
			# Sky drifts slowly at 0.04x across seamless crossfaded repeating 85.7 m tile.
			var sky_off: float = fposmod((cx * PARALLAX_SKY_RATE) / (120.0 / 1.4), 1.0)
			if absf(sky_off - _last_sky_off) > 0.0001:
				_last_sky_off = sky_off
				_sky_mat_scrolling.set_shader_parameter(&"uv_x_offset", sky_off)
		else:
			# Enormous 120x68 camera-tracking vista guarantees 100% viewport fill (zero black voids top/bottom/behind).
			var drift_x: float = clampf((cx - LEVEL_MID_X) * PARALLAX_RATE, -PARALLAX_MAX_SHIFT, PARALLAX_MAX_SHIFT)
			_sky_quad.position.x = cx - drift_x
			if _mode == &"harbor" and _has_panorama:
				var quad_h: float = (_sky_quad.mesh as QuadMesh).size.y if _sky_quad.mesh is QuadMesh else 68.0
				var horizon_center_y: float = 0.05 + (HARBOR_HORIZON_UV_Y - 0.5) * quad_h
				_sky_quad.position.y = horizon_center_y + _panorama_y_offset
			elif _mode == &"desert":
				_sky_quad.position.y = maxf(cy + 4.5, 6.0) + _panorama_y_offset
			else:
				var y_bias: float = -1.6 if _mode == &"ship" else (1.8 if _mode == &"viaduct" else 0.4)
				_sky_quad.position.y = cy + y_bias + _panorama_y_offset
	if _mid_quad != null and _mid_quad.visible and _mid_mat != null:
		_mid_quad.position.x = cx
		_mid_quad.position.y = _mid_y_bias
		var mid_off: float = fposmod((cx * PARALLAX_MID_RATE) / MID_TILE_W, 1.0)
		if absf(mid_off - _last_mid_off) > 0.0001:
			_last_mid_off = mid_off
			_mid_mat.set_shader_parameter(&"uv_x_offset", mid_off)
	if _fg_quad != null and _fg_quad.visible and _fg_mat != null:
		_fg_quad.position.x = cx
		var bot_off: float = float(_active_kit.get("fg_bottom_off", 3.58))
		_fg_quad.position.y = (cy - bot_off) + _fg_h * 0.5
		_fg_mat.uv1_offset.x = fposmod((cx * PARALLAX_FG_RATE) / maxf(1.0, _fg_tile_w), 1.0)
	if _skyline_root != null:
		_skyline_root.position.x = px * 0.55
	if _water_plane != null:
		_water_plane.position.x = cx


func _make_unshaded_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	return m


func _build_sky_backdrop(panorama_path: String) -> void:
	_sky_quad = MeshInstance3D.new()
	_sky_quad.name = "BackdropPlane"
	var qm := QuadMesh.new()
	_sky_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if not panorama_path.is_empty() and ResourceLoader.exists(panorama_path):
		_has_panorama = true
		qm.size = Vector2(120.0, 68.0)
		_sky_quad.position = Vector3(0.0, 0.0, PANORAMA_Z)
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		pm.albedo_texture = load(panorama_path)
		pm.cull_mode = BaseMaterial3D.CULL_DISABLED
		_sky_quad.material_override = pm
	else:
		_has_panorama = false
		qm.size = Vector2(120.0, 68.0)
		_sky_quad.position = Vector3(0.0, 2.0, -28.0)
		var sm := ShaderMaterial.new()
		sm.shader = SKY_SHADER
		match _mode:
			&"harbor":
				sm.set_shader_parameter("top_color", Color(0.02, 0.04, 0.09, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.06, 0.10, 0.18, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.24, 0.17, 0.13, 1.0))
				sm.set_shader_parameter("show_moon", 1.0)
			&"museum":
				sm.set_shader_parameter("top_color", Color(0.03, 0.03, 0.07, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.08, 0.07, 0.12, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.22, 0.16, 0.10, 1.0))
				sm.set_shader_parameter("show_moon", 0.0)
			&"viaduct":
				sm.set_shader_parameter("top_color", Color(0.02, 0.04, 0.10, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.07, 0.09, 0.17, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.20, 0.14, 0.16, 1.0))
				sm.set_shader_parameter("show_moon", 1.0)
			&"ship":
				sm.set_shader_parameter("top_color", Color(0.02, 0.03, 0.08, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.05, 0.09, 0.16, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.26, 0.15, 0.12, 1.0))
				sm.set_shader_parameter("show_moon", 1.0)
			&"desert":
				sm.set_shader_parameter("top_color", Color(0.06, 0.05, 0.12, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.28, 0.16, 0.12, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.62, 0.36, 0.16, 1.0))
				sm.set_shader_parameter("show_moon", 1.0)
			&"tomb":
				sm.set_shader_parameter("top_color", Color(0.02, 0.02, 0.04, 1.0))
				sm.set_shader_parameter("mid_color", Color(0.07, 0.05, 0.05, 1.0))
				sm.set_shader_parameter("horizon_color", Color(0.16, 0.11, 0.07, 1.0))
				sm.set_shader_parameter("show_moon", 0.0)
		_sky_quad.material_override = sm
	_sky_quad.mesh = qm
	add_child(_sky_quad)
	if _has_panorama:
		_apply_parallax_kit(panorama_path)


func _build_animated_harbor_water(y_level: float) -> void:
	_water_plane = MeshInstance3D.new()
	_water_plane.name = "HarborWaterPlane"
	var pm := PlaneMesh.new()
	pm.size = Vector2(260.0, 34.0)
	pm.subdivide_width = 8
	pm.subdivide_depth = 4
	_water_plane.mesh = pm
	# Spans Z = -26.0..+8.0 m (centered at -9.0), width 260 m, directly beneath & behind pier deck.
	_water_plane.position = Vector3(0.0, y_level, -9.0)
	_water_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := ShaderMaterial.new()
	sm.shader = HARBOR_WATER_SHADER
	_water_plane.material_override = sm
	_water_mat = null
	add_child(_water_plane)


func _build_water_plane(y_level: float, water_col: Color) -> void:
	_water_plane = MeshInstance3D.new()
	_water_plane.name = "HarborWaterPlane"
	var bm := BoxMesh.new()
	bm.size = Vector3(180.0, 0.30, 52.0)
	_water_plane.mesh = bm
	_water_plane.position = Vector3(0.0, y_level, -14.0)
	_water_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wm := StandardMaterial3D.new()
	wm.albedo_color = water_col
	wm.roughness = 0.14
	wm.metallic = 0.52
	# Subtle procedural sheen texture for scrolling rain-rippled night water shimmer.
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py: int in 64:
		for px: int in 64:
			var wv: float = 0.5 + 0.5 * sin(float(py) * 0.42 + float(px) * 0.20)
			var c: float = 0.72 + wv * 0.28
			img.set_pixel(px, py, Color(c * 0.55, c * 0.78, c * 1.0, 1.0))
	wm.albedo_texture = ImageTexture.create_from_image(img)
	wm.uv1_scale = Vector3(14.0, 6.0, 1.0)
	_water_mat = wm
	_water_plane.material_override = wm
	add_child(_water_plane)


func _add_silhouette(name_str: String, pos: Vector3, sz: Vector3, mat: StandardMaterial3D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = name_str
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_skyline_root.add_child(mi)


func _build_harbor_skyline() -> void:
	_skyline_root = Node3D.new()
	_skyline_root.name = "HarborSkyline"
	add_child(_skyline_root)

	var dark_hull := _make_unshaded_mat(Color(0.05, 0.07, 0.11, 1.0))
	var dark_crane := _make_unshaded_mat(Color(0.07, 0.09, 0.13, 1.0))
	var amber_dot := _make_unshaded_mat(Color(1.0, 0.68, 0.22, 1.0))
	var red_dot := _make_unshaded_mat(Color(1.0, 0.20, 0.18, 1.0))

	# Repeating silhouette strip of warehouses, cargo cranes, freighter ships & warning lights.
	for i: int in 7:
		var bx: float = -24.0 + float(i) * 24.0
		# Port warehouse roofline
		_add_silhouette("Warehouse_%d" % i, Vector3(bx, 1.8, -21.0), Vector3(13.0, 6.2, 2.0), dark_hull)
		# Cargo crane tower + jib boom + warning beacon
		_add_silhouette("CraneTower_%d" % i, Vector3(bx + 9.0, 5.2, -19.0), Vector3(1.1, 12.5, 1.1), dark_crane)
		_add_silhouette("CraneBoom_%d" % i, Vector3(bx + 13.5, 10.6, -19.0), Vector3(10.5, 0.7, 0.9), dark_crane)
		_add_silhouette("CraneRedDot_%d" % i, Vector3(bx + 9.0, 11.7, -18.3), Vector3(0.45, 0.45, 0.25), red_dot)
		_add_silhouette("PortLamp_%d" % i, Vector3(bx - 3.5, 2.1, -19.8), Vector3(0.42, 0.42, 0.25), amber_dot)
		# Distant moored freighter silhouette
		if i % 2 == 0:
			_add_silhouette("FreighterHull_%d" % i, Vector3(bx + 16.0, 0.4, -22.5), Vector3(16.0, 3.6, 2.5), dark_hull)
			_add_silhouette("FreighterBridge_%d" % i, Vector3(bx + 21.0, 3.8, -22.5), Vector3(4.2, 3.6, 2.0), dark_crane)
			_add_silhouette("ShipMastLight_%d" % i, Vector3(bx + 21.0, 6.0, -21.4), Vector3(0.38, 0.38, 0.25), amber_dot)


func _build_museum_arches() -> void:
	_skyline_root = Node3D.new()
	_skyline_root.name = "MuseumArches"
	add_child(_skyline_root)

	var arch_dark := _make_unshaded_mat(Color(0.08, 0.06, 0.08, 1.0))
	var glow_dot := _make_unshaded_mat(Color(0.95, 0.76, 0.36, 1.0))
	for i: int in 8:
		var ax: float = -20.0 + float(i) * 18.0
		_add_silhouette("ArchPillar_%d" % i, Vector3(ax, 5.5, -14.0), Vector3(2.2, 13.0, 1.4), arch_dark)
		_add_silhouette("ArchLintel_%d" % i, Vector3(ax + 9.0, 11.2, -14.0), Vector3(18.0, 2.0, 1.6), arch_dark)
		_add_silhouette("ArchSconce_%d" % i, Vector3(ax, 4.2, -13.1), Vector3(0.45, 0.55, 0.2), glow_dot)


func _build_cairo_skyline() -> void:
	_skyline_root = Node3D.new()
	_skyline_root.name = "CairoSkyline"
	add_child(_skyline_root)

	var tower_dark := _make_unshaded_mat(Color(0.05, 0.06, 0.11, 1.0))
	var win_amber := _make_unshaded_mat(Color(0.98, 0.74, 0.30, 1.0))
	var win_cyan := _make_unshaded_mat(Color(0.28, 0.86, 0.98, 1.0))

	for i: int in 10:
		var tx: float = -30.0 + float(i) * 16.0
		var th: float = 7.0 + float((i * 5) % 9)
		_add_silhouette("Tower_%d" % i, Vector3(tx, th * 0.5 - 2.0, -20.0), Vector3(9.5, th, 2.2), tower_dark)
		_add_silhouette("WinA_%d" % i, Vector3(tx - 2.0, th * 0.55, -18.8), Vector3(0.55, 0.45, 0.2), win_amber)
		_add_silhouette("WinB_%d" % i, Vector3(tx + 2.1, th * 0.35, -18.8), Vector3(0.55, 0.45, 0.2), win_cyan if i % 3 == 0 else win_amber)
		if _mode == &"viaduct":
			_add_silhouette("ViaductPier_%d" % i, Vector3(tx + 4.0, -4.5, -12.0), Vector3(2.4, 8.0, 2.2), tower_dark)


func _build_desert_pyramids() -> void:
	_skyline_root = Node3D.new()
	_skyline_root.name = "DesertPyramids"
	add_child(_skyline_root)

	var dune_mat := _make_unshaded_mat(Color(0.26, 0.15, 0.08, 1.0))
	var pyr_far_mat := _make_unshaded_mat(Color(0.20, 0.12, 0.09, 1.0))
	var pyr_bent_mat := _make_unshaded_mat(Color(0.32, 0.19, 0.10, 1.0))

	# Rolling dune horizon ridge
	_add_silhouette("DuneHorizon", Vector3(36.0, -3.5, -20.5), Vector3(240.0, 7.0, 3.0), dune_mat)

	# Distant Red Pyramid silhouette (4-sided cone)
	var red_pyr := MeshInstance3D.new()
	red_pyr.name = "RedPyramidSilhouette"
	var red_mesh := CylinderMesh.new()
	red_mesh.top_radius = 0.0
	red_mesh.bottom_radius = 18.0
	red_mesh.height = 19.0
	red_mesh.radial_segments = 4
	red_pyr.mesh = red_mesh
	red_pyr.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	red_pyr.position = Vector3(-12.0, 8.5, -23.0)
	red_pyr.material_override = pyr_far_mat
	red_pyr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_skyline_root.add_child(red_pyr)

	# Iconic Bent Pyramid silhouette (steep 54 deg lower base + gentler 43 deg upper cap)
	var bent_base := MeshInstance3D.new()
	bent_base.name = "BentPyramidBase"
	var bb_mesh := CylinderMesh.new()
	bb_mesh.top_radius = 12.0
	bb_mesh.bottom_radius = 22.0
	bb_mesh.height = 14.0
	bb_mesh.radial_segments = 4
	bent_base.mesh = bb_mesh
	bent_base.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	bent_base.position = Vector3(44.0, 5.5, -22.0)
	bent_base.material_override = pyr_bent_mat
	bent_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_skyline_root.add_child(bent_base)

	var bent_cap := MeshInstance3D.new()
	bent_cap.name = "BentPyramidCap"
	var bc_mesh := CylinderMesh.new()
	bc_mesh.top_radius = 0.0
	bc_mesh.bottom_radius = 12.0
	bc_mesh.height = 11.0
	bc_mesh.radial_segments = 4
	bent_cap.mesh = bc_mesh
	bent_cap.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	bent_cap.position = Vector3(44.0, 18.0, -22.0)
	bent_cap.material_override = pyr_bent_mat
	bent_cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_skyline_root.add_child(bent_cap)


func _build_tomb_vaults() -> void:
	_skyline_root = Node3D.new()
	_skyline_root.name = "TombVaults"
	add_child(_skyline_root)

	var stone_dark := _make_unshaded_mat(Color(0.08, 0.07, 0.06, 1.0))
	var torch_amber := _make_unshaded_mat(Color(0.95, 0.62, 0.22, 1.0))
	for i: int in 9:
		var tx: float = -24.0 + float(i) * 16.0
		_add_silhouette("CorbelPillar_%d" % i, Vector3(tx, 4.8, -14.0), Vector3(2.4, 12.0, 1.8), stone_dark)
		_add_silhouette("CorbelStep1_%d" % i, Vector3(tx + 8.0, 8.6, -14.0), Vector3(14.0, 1.8, 1.8), stone_dark)
		_add_silhouette("CorbelStep2_%d" % i, Vector3(tx + 8.0, 10.6, -14.0), Vector3(10.0, 2.0, 1.8), stone_dark)
		_add_silhouette("VaultSconce_%d" % i, Vector3(tx, 3.6, -13.0), Vector3(0.45, 0.60, 0.2), torch_amber)
