class_name EclipseFxController
extends Node
## Manages all 16 Google Flow flipbook layers, quality profiles, toggles, and transitions.
## Strictly gl_compatibility + WebGL2 + Android safe (zero VideoStreamPlayer MP4 decoding).

const MANIFEST_PATH: String = "res://assets/menu/eclipse/eclipse_asset_manifest.json"
const FLIPBOOK_SHADER_PATH: String = "res://shaders/eclipse_flipbook.gdshader"

# Individual default playback config per atlas ID.
const FX_CONFIG: Dictionary = {
	"eclipse_sky": {"slot": "sky_back", "fps": 6.5, "base_alpha": 0.96, "ping_pong": true, "loop": true, "additive": false, "z": 0},
	"storm_clouds": {"slot": "sky_clouds", "fps": 6.0, "base_alpha": 0.56, "ping_pong": true, "loop": true, "additive": false, "z": 1},
	"sand_vortex": {"slot": "sky_clouds", "fps": 8.0, "base_alpha": 0.34, "ping_pong": false, "loop": true, "additive": true, "z": 2, "event": true},
	"stone_collapse": {"slot": "mid_temple", "fps": 9.0, "base_alpha": 0.0, "ping_pong": false, "loop": false, "additive": false, "z": 0, "event": true},
	"hieroglyph_glow": {"slot": "mid_temple", "fps": 7.5, "base_alpha": 0.24, "ping_pong": true, "loop": true, "additive": true, "z": 1},
	"treasure_glow": {"slot": "mid_temple", "fps": 7.0, "base_alpha": 0.44, "ping_pong": true, "loop": true, "additive": true, "z": 2},
	"scarab_energy": {"slot": "mid_temple", "fps": 9.5, "base_alpha": 0.44, "ping_pong": true, "loop": true, "additive": true, "z": 3},
	"relic_sparkle": {"slot": "logo_fx", "fps": 8.5, "base_alpha": 0.34, "ping_pong": true, "loop": true, "additive": true, "z": 1},
	"ground_fog": {"slot": "mid_fog", "fps": 5.5, "base_alpha": 0.38, "ping_pong": true, "loop": true, "additive": false, "z": 0},
	"torch_flame": {"slot": "mid_temple", "fps": 12.0, "base_alpha": 0.85, "ping_pong": true, "loop": true, "additive": true, "z": 3},
	"tomb_dust": {"slot": "atmo_front", "fps": 7.5, "base_alpha": 0.36, "ping_pong": true, "loop": true, "additive": true, "z": 0},
	"sand_gust": {"slot": "atmo_front", "fps": 9.5, "base_alpha": 0.16, "ping_pong": true, "loop": true, "additive": false, "z": 1},
	"floating_embers": {"slot": "atmo_front", "fps": 8.5, "base_alpha": 0.22, "ping_pong": true, "loop": true, "additive": true, "z": 2},
	"guardian_eyes": {"slot": "eye_overlay", "fps": 8.0, "base_alpha": 0.0, "ping_pong": true, "loop": true, "additive": true, "z": 0},
	"temple_door": {"slot": "transition_top", "fps": 11.0, "base_alpha": 0.0, "ping_pong": false, "loop": false, "additive": false, "z": 0},
	"eclipse_wipe": {"slot": "transition_top", "fps": 9.5, "base_alpha": 0.0, "ping_pong": false, "loop": false, "additive": false, "z": 1},
}

const LOW_ENABLED: Array[String] = ["eclipse_sky", "torch_flame", "temple_door", "eclipse_wipe"]
const MEDIUM_ENABLED: Array[String] = [
	"eclipse_sky", "storm_clouds", "ground_fog", "torch_flame", "tomb_dust",
	"treasure_glow", "hieroglyph_glow", "floating_embers", "guardian_eyes",
	"relic_sparkle", "sand_gust", "temple_door", "eclipse_wipe",
]
const WEB_MEDIUM_ENABLED: Array[String] = [
	"eclipse_sky", "storm_clouds", "ground_fog", "torch_flame", "tomb_dust",
	"temple_door", "eclipse_wipe",
]

var _shader: Shader = null
var _add_mat: CanvasItemMaterial = null
var _manifest: Dictionary = {}
var _entries: Dictionary = {}
var _enabled: Dictionary = {}
var _clocks: Dictionary = {}
var _quality_preset: String = "medium"
var _weather_mode: int = 0
var _doorway_boost: float = 0.0
var _guardian_pulse: float = 0.0
var _event_timer: float = 8.0
var _active_collapse_t: float = -1.0
var _active_vortex_t: float = -1.0
var _torch_flame_b: TextureRect = null
var _torch_mat_b: ShaderMaterial = null
var _torch_clock_b: float = 2.7
var _transition_tween: Tween = null
var _transition_active: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _exit_tree() -> void:
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()
	_transition_tween = null
	_entries.clear()
	_torch_flame_b = null
	_torch_mat_b = null


func setup(slots: Dictionary) -> void:
	_rng.seed = 474712
	_shader = load(FLIPBOOK_SHADER_PATH) as Shader
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_load_manifest()
	var assets: Array = _manifest.get("assets", []) as Array
	for item_v: Variant in assets:
		if typeof(item_v) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = item_v as Dictionary
		var fx_id: String = str(item.get("id", ""))
		var out_path: String = str(item.get("output_path", ""))
		if fx_id.is_empty() or not FX_CONFIG.has(fx_id) or not ResourceLoader.exists(out_path):
			continue
		var cfg: Dictionary = FX_CONFIG[fx_id] as Dictionary
		var slot_key: String = str(cfg.get("slot", ""))
		var parent: Control = slots.get(slot_key, null) as Control
		if parent == null:
			continue
		var tex: Texture2D = load(out_path) as Texture2D
		if tex == null:
			continue
		_build_effect_node(fx_id, item, cfg, tex, parent)

	# Default profile synced to SaveManager.
	var preset: String = str(SaveManager.get_settings().get("graphics_preset", "medium"))
	apply_quality_profile(preset)


func _load_manifest() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var f: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) == TYPE_DICTIONARY:
		_manifest = parsed as Dictionary


func _make_flip_mat(item: Dictionary, cfg: Dictionary) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	var grid: Array = item.get("grid", [4, 4]) as Array
	mat.set_shader_parameter("cols", int(grid[0]))
	mat.set_shader_parameter("rows", int(grid[1]))
	mat.set_shader_parameter("frame_count", int(item.get("frame_count", 16)))
	mat.set_shader_parameter("fps", float(cfg.get("fps", 8.0)))
	mat.set_shader_parameter("loop_anim", bool(cfg.get("loop", true)))
	mat.set_shader_parameter("ping_pong", bool(cfg.get("ping_pong", false)))
	mat.set_shader_parameter("opacity", float(cfg.get("base_alpha", 1.0)))
	mat.set_shader_parameter("cell_pad", 0.005)
	mat.set_shader_parameter("edge_soft", 0.0)
	mat.set_shader_parameter("alpha_from_luma", false)
	return mat


func _build_effect_node(fx_id: String, item: Dictionary, cfg: Dictionary, tex: Texture2D, parent: Control) -> void:
	var rect := TextureRect.new()
	rect.name = "Fx_" + fx_id
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat: ShaderMaterial = _make_flip_mat(item, cfg)
	if bool(cfg.get("additive", false)):
		mat.set_shader_parameter("alpha_from_luma", true)
		mat.set_shader_parameter("luma_floor", 0.04)
		mat.set_shader_parameter("luma_ceil", 0.42)
		# Additive via CanvasItemMaterial cannot share slot with ShaderMaterial, so alpha_from_luma + brightness handles dark glow cleanly.
		mat.set_shader_parameter("brightness", 1.18)
	rect.material = mat
	_configure_layout(fx_id, rect, mat)
	parent.add_child(rect)

	var phase: float = _rng.randf_range(0.0, 4.5)
	_clocks[fx_id] = phase
	_enabled[fx_id] = true
	_entries[fx_id] = {
		"node": rect,
		"mat": mat,
		"cfg": cfg,
		"item": item,
	}

	# Add second doorway sconce flame on opposite side of temple entrance.
	if fx_id == "torch_flame":
		var torch_b := TextureRect.new()
		torch_b.name = "Fx_torch_flame_R"
		torch_b.texture = tex
		torch_b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		torch_b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		torch_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		torch_b.anchor_left = 0.778
		torch_b.anchor_top = 0.405
		torch_b.anchor_right = 0.852
		torch_b.anchor_bottom = 0.585
		torch_b.offset_left = 0.0
		torch_b.offset_top = 0.0
		torch_b.offset_right = 0.0
		torch_b.offset_bottom = 0.0
		_torch_mat_b = _make_flip_mat(item, cfg)
		_torch_mat_b.set_shader_parameter("alpha_from_luma", true)
		_torch_mat_b.set_shader_parameter("luma_floor", 0.05)
		_torch_mat_b.set_shader_parameter("luma_ceil", 0.40)
		_torch_mat_b.set_shader_parameter("brightness", 1.25)
		_torch_mat_b.set_shader_parameter("edge_soft", 0.14)
		torch_b.material = _torch_mat_b
		parent.add_child(torch_b)
		_torch_flame_b = torch_b


func _configure_layout(fx_id: String, rect: TextureRect, mat: ShaderMaterial) -> void:
	match fx_id:
		"eclipse_sky":
			# Align pure cropped solar eclipse + corona over menu_ruins_bg sky gap (x=0.455, y=0.115).
			rect.anchor_left = 0.06
			rect.anchor_top = -0.02
			rect.anchor_right = 0.85
			rect.anchor_bottom = 0.40
			mat.set_shader_parameter("edge_soft", 0.16)
			mat.set_shader_parameter("fade_bottom_start", 0.42)
			mat.set_shader_parameter("fade_bottom_end", 0.94)
			mat.set_shader_parameter("tint_color", Color(0.98, 0.90, 0.78))
		"storm_clouds":
			rect.anchor_left = -0.04
			rect.anchor_top = -0.04
			rect.anchor_right = 1.04
			rect.anchor_bottom = 0.50
			mat.set_shader_parameter("fade_bottom_start", 0.32)
			mat.set_shader_parameter("fade_bottom_end", 0.94)
			mat.set_shader_parameter("tint_color", Color(0.72, 0.78, 0.90))
		"ground_fog":
			rect.anchor_left = -0.06
			rect.anchor_top = 0.62
			rect.anchor_right = 1.06
			rect.anchor_bottom = 1.04
			mat.set_shader_parameter("fade_top_start", 0.0)
			mat.set_shader_parameter("fade_top_end", 0.45)
			mat.set_shader_parameter("tint_color", Color(0.78, 0.74, 0.66))
		"torch_flame":
			# Left doorway sconce pillar (paired with Fx_torch_flame_R on right side).
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.anchor_left = 0.618
			rect.anchor_top = 0.405
			rect.anchor_right = 0.692
			rect.anchor_bottom = 0.585
			mat.set_shader_parameter("edge_soft", 0.14)
			mat.set_shader_parameter("brightness", 1.25)
		"treasure_glow":
			# Pure chamber gold glow inside temple doorway opening (x=0.69..0.78, y=0.44..0.68).
			rect.anchor_left = 0.665
			rect.anchor_top = 0.425
			rect.anchor_right = 0.805
			rect.anchor_bottom = 0.695
			mat.set_shader_parameter("edge_soft", 0.22)
			mat.set_shader_parameter("tint_color", Color(1.0, 0.80, 0.38))
		"hieroglyph_glow":
			# Restrained glow mapped onto the right carved limestone pylon face.
			rect.anchor_left = 0.535
			rect.anchor_top = 0.155
			rect.anchor_right = 0.855
			rect.anchor_bottom = 0.385
			mat.set_shader_parameter("edge_soft", 0.24)
			mat.set_shader_parameter("luma_floor", 0.12)
			mat.set_shader_parameter("luma_ceil", 0.55)
			mat.set_shader_parameter("tint_color", Color(1.0, 0.76, 0.34))
		"sand_vortex":
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.anchor_left = 0.54
			rect.anchor_top = 0.04
			rect.anchor_right = 0.86
			rect.anchor_bottom = 0.48
			mat.set_shader_parameter("edge_soft", 0.22)
		"stone_collapse":
			rect.anchor_left = 0.44
			rect.anchor_top = 0.10
			rect.anchor_right = 0.96
			rect.anchor_bottom = 0.72
			mat.set_shader_parameter("edge_soft", 0.22)
			rect.visible = false
		"scarab_energy":
			# Mapped directly over the carved winged scarab lintel above the doorway!
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.anchor_left = 0.688
			rect.anchor_top = 0.352
			rect.anchor_right = 0.785
			rect.anchor_bottom = 0.455
			mat.set_shader_parameter("edge_soft", 0.24)
			mat.set_shader_parameter("luma_floor", 0.14)
			mat.set_shader_parameter("luma_ceil", 0.55)
			mat.set_shader_parameter("tint_color", Color(0.55, 0.92, 1.0))
		"relic_sparkle":
			# Filter strictly to specular highlight glints so bracelet metal never overlays logo.
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.anchor_left = 0.08
			rect.anchor_top = 0.02
			rect.anchor_right = 0.92
			rect.anchor_bottom = 0.98
			mat.set_shader_parameter("edge_soft", 0.26)
			mat.set_shader_parameter("luma_floor", 0.56)
			mat.set_shader_parameter("luma_ceil", 0.96)
			mat.set_shader_parameter("brightness", 1.55)
		"guardian_eyes":
			rect.anchor_left = 0.54
			rect.anchor_top = 0.10
			rect.anchor_right = 0.96
			rect.anchor_bottom = 0.68
			mat.set_shader_parameter("edge_soft", 0.24)
			rect.visible = false
		"temple_door", "eclipse_wipe":
			rect.visible = false
		_:
			pass
	rect.offset_left = 0.0
	rect.offset_top = 0.0
	rect.offset_right = 0.0
	rect.offset_bottom = 0.0


func get_registered_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in _entries.keys():
		out.append(str(k))
	return out


func get_effect_node(effect_id: String) -> TextureRect:
	var entry: Dictionary = _entries.get(effect_id, {}) as Dictionary
	return entry.get("node", null) as TextureRect


func get_quality_profile() -> String:
	return _quality_preset


func is_effect_enabled(effect_id: String) -> bool:
	return bool(_enabled.get(effect_id, false))


func enable_effect(effect_id: String, enabled: bool) -> void:
	if not _entries.has(effect_id):
		return
	_enabled[effect_id] = enabled
	var entry: Dictionary = _entries[effect_id] as Dictionary
	var rect: TextureRect = entry["node"] as TextureRect
	if rect != null:
		if effect_id in ["temple_door", "eclipse_wipe", "stone_collapse", "guardian_eyes"]:
			if not enabled:
				rect.visible = false
		else:
			rect.visible = enabled
	if effect_id == "torch_flame" and _torch_flame_b != null:
		_torch_flame_b.visible = enabled


func apply_quality_profile(preset: String) -> void:
	var p: String = preset.to_lower()
	if p != "low" and p != "medium" and p != "high":
		p = "medium"
	_quality_preset = p
	for fx_id_v: Variant in _entries.keys():
		var fx_id: String = str(fx_id_v)
		var allow: bool = true
		if p == "low":
			allow = LOW_ENABLED.has(fx_id)
		elif p == "medium":
			allow = WEB_MEDIUM_ENABLED.has(fx_id) if OS.get_name() == "Web" else MEDIUM_ENABLED.has(fx_id)
		enable_effect(fx_id, allow)


func set_weather_mode(mode: int) -> void:
	_weather_mode = mode


func set_doorway_boost(boost: float) -> void:
	_doorway_boost = clampf(boost, 0.0, 1.0)


func set_guardian_pulse(strength: float) -> void:
	_guardian_pulse = clampf(strength, 0.0, 1.0)


func set_intro_veil(alpha: float, play_sec: float = 0.0) -> void:
	if not _entries.has("eclipse_wipe"):
		return
	var entry: Dictionary = _entries["eclipse_wipe"] as Dictionary
	var rect: TextureRect = entry["node"] as TextureRect
	var mat: ShaderMaterial = entry["mat"] as ShaderMaterial
	var vis: bool = alpha > 0.01 and is_effect_enabled("eclipse_wipe")
	rect.visible = vis
	if vis:
		mat.set_shader_parameter("opacity", clampf(alpha, 0.0, 1.0))
		mat.set_shader_parameter("play_time", play_sec)


func is_transition_active() -> bool:
	return _transition_active


func play_transition(kind: StringName, on_mid: Callable, on_done: Callable = Callable()) -> void:
	if _transition_active:
		return
	_transition_active = true
	var use_door: bool = (kind == &"temple_door") and is_effect_enabled("temple_door")
	var use_wipe: bool = is_effect_enabled("eclipse_wipe")
	if not use_door and not use_wipe:
		if on_mid.is_valid():
			on_mid.call()
		_transition_active = false
		if on_done.is_valid():
			on_done.call()
		return

	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()
	_transition_tween = create_tween()
	_transition_tween.set_ignore_time_scale(true)

	var door_rect: TextureRect = get_effect_node("temple_door") if use_door else null
	var door_mat: ShaderMaterial = (_entries["temple_door"]["mat"] as ShaderMaterial) if use_door else null
	var wipe_rect: TextureRect = get_effect_node("eclipse_wipe") if use_wipe else null
	var wipe_mat: ShaderMaterial = (_entries["eclipse_wipe"]["mat"] as ShaderMaterial) if use_wipe else null

	if door_rect != null:
		door_rect.visible = true
		door_mat.set_shader_parameter("opacity", 0.0)
		door_mat.set_shader_parameter("play_time", 0.0)
	if wipe_rect != null:
		wipe_rect.visible = true
		wipe_mat.set_shader_parameter("opacity", 0.0)
		wipe_mat.set_shader_parameter("play_time", 0.0)

	_transition_tween.tween_method(func(t: float) -> void:
		if door_mat != null:
			door_mat.set_shader_parameter("opacity", clampf(t * 1.4, 0.0, 1.0))
			door_mat.set_shader_parameter("play_time", t * 1.45)
		if wipe_mat != null:
			wipe_mat.set_shader_parameter("opacity", clampf(t * 1.15, 0.0, 0.95))
			wipe_mat.set_shader_parameter("play_time", t * 1.25)
	, 0.0, 1.0, 0.95 if use_door else 0.55)
	_transition_tween.tween_callback(func() -> void:
		if on_mid.is_valid():
			on_mid.call()
		_transition_active = false
		if on_done.is_valid():
			on_done.call()
	)


func step(dt: float) -> void:
	# Periodic ambient cinematic events on High (and rare gusts on Medium).
	_event_timer -= dt
	if _event_timer <= 0.0:
		_event_timer = _rng.randf_range(9.0, 16.0)
		if _quality_preset == "high" and is_effect_enabled("stone_collapse"):
			_active_collapse_t = 0.0
		if (_quality_preset == "high" or _weather_mode == 1) and is_effect_enabled("sand_vortex"):
			_active_vortex_t = 0.0

	if _active_collapse_t >= 0.0:
		_active_collapse_t += dt
		if _active_collapse_t > 2.2:
			_active_collapse_t = -1.0
	if _active_vortex_t >= 0.0:
		_active_vortex_t += dt
		if _active_vortex_t > 5.0:
			_active_vortex_t = -1.0

	for fx_id_v: Variant in _entries.keys():
		var fx_id: String = str(fx_id_v)
		if fx_id in ["temple_door", "eclipse_wipe"]:
			continue
		if not is_effect_enabled(fx_id):
			continue
		var entry: Dictionary = _entries[fx_id] as Dictionary
		var rect: TextureRect = entry["node"] as TextureRect
		var mat: ShaderMaterial = entry["mat"] as ShaderMaterial
		var cfg: Dictionary = entry["cfg"] as Dictionary

		_clocks[fx_id] = float(_clocks[fx_id]) + dt
		var base_a: float = float(cfg.get("base_alpha", 0.5))
		var target_a: float = base_a

		match fx_id:
			"eclipse_sky":
				var tint: Color = Color(0.95, 0.88, 0.78)
				if _weather_mode == 1:
					tint = Color(1.0, 0.78, 0.44)
				elif _weather_mode == 2:
					tint = Color(1.0, 0.42, 0.34)
				mat.set_shader_parameter("tint_color", tint)
				target_a = 0.90 + 0.06 * sin(float(_clocks[fx_id]) * 0.55)
			"storm_clouds":
				target_a = 0.58 if _weather_mode == 0 else (0.34 if _weather_mode == 1 else 0.66)
			"sand_gust":
				var gust_wave: float = maxf(0.0, sin(float(_clocks[fx_id]) * 0.38))
				target_a = 0.56 if _weather_mode == 1 else (0.08 + gust_wave * 0.16)
			"floating_embers":
				target_a = 0.66 if _weather_mode == 2 else (0.18 + _doorway_boost * 0.28)
			"treasure_glow":
				target_a = clampf(0.26 + _doorway_boost * 0.58 + 0.06 * sin(float(_clocks[fx_id]) * 2.1), 0.10, 0.90)
			"hieroglyph_glow":
				target_a = clampf(0.14 + _doorway_boost * 0.46 + 0.09 * sin(float(_clocks[fx_id]) * 0.9), 0.06, 0.78)
			"torch_flame":
				target_a = clampf(0.76 + _doorway_boost * 0.24 + 0.08 * sin(float(_clocks[fx_id]) * 11.0), 0.55, 1.0)
			"ground_fog":
				target_a = 0.38 if _weather_mode != 1 else 0.24
			"scarab_energy":
				target_a = 0.18 + 0.12 * sin(float(_clocks[fx_id]) * 1.4)
			"relic_sparkle":
				target_a = 0.16 + 0.14 * maxf(0.0, sin(float(_clocks[fx_id]) * 1.1))
			"guardian_eyes":
				target_a = _guardian_pulse
				rect.visible = _guardian_pulse > 0.02
			"stone_collapse":
				if _active_collapse_t >= 0.0:
					var fade: float = sin(clampf(_active_collapse_t / 2.2, 0.0, 1.0) * PI)
					target_a = fade * 0.52
					rect.visible = target_a > 0.02
					mat.set_shader_parameter("play_time", _active_collapse_t)
				else:
					rect.visible = false
					continue
			"sand_vortex":
				if _weather_mode == 1:
					target_a = 0.46
					rect.visible = true
				elif _active_vortex_t >= 0.0:
					var vf: float = sin(clampf(_active_vortex_t / 5.0, 0.0, 1.0) * PI)
					target_a = vf * 0.32
					rect.visible = target_a > 0.02
				else:
					rect.visible = false
					continue

		mat.set_shader_parameter("opacity", clampf(target_a, 0.0, 1.0))
		if fx_id != "stone_collapse":
			mat.set_shader_parameter("play_time", float(_clocks[fx_id]))

	if _torch_flame_b != null and _torch_mat_b != null and is_effect_enabled("torch_flame"):
		_torch_clock_b += dt * 1.06
		_torch_mat_b.set_shader_parameter("play_time", _torch_clock_b)
		_torch_mat_b.set_shader_parameter("opacity", clampf(0.74 + _doorway_boost * 0.26 + 0.08 * cos(_torch_clock_b * 9.5), 0.55, 1.0))
