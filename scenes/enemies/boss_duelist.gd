class_name BossDuelist
extends CharacterBody3D
## Reusable fast sword-and-pistol Boss Duelist (Boss 3 Captain Rashid in L15 & Boss 4 Kareem in L20).
## Uses real packed 320x320 AnimatedSprite3D atlases: boss_rashid_sheet & boss_kareem_sheet.

signal engaged()
signal stats_changed(hp_ratio: float, posture_ratio: float, staggered: bool)
signal phase_changed(new_phase: int)
signal surrendered(gold_drop: int)
signal defeated(gold_drop: int)

const GRAVITY: float = 24.0
const BOSS_ATLAS: Dictionary = {
	&"rashid": {
		"sheet": "res://assets/sprites/enemies/boss_rashid_sheet.png",
		"meta": "res://assets/sprites/enemies/boss_rashid_sheet_meta.json",
		"surrender_sheet": "res://assets/sprites/enemies/boss_rashid_surrender_strip.png",
		"surrender_meta": "res://assets/sprites/enemies/boss_rashid_surrender_meta.json",
		"idle": "idle",
		"walk": "walk",
		"slash": "sword_combo",
		"red": "pistol_shot",
		"stagger": "stagger",
		"death": "death",
	},
	&"kareem": {
		"sheet": "res://assets/sprites/enemies/boss_kareem_sheet.png",
		"meta": "res://assets/sprites/enemies/boss_kareem_sheet_meta.json",
		"walk_sheet": "res://assets/sprites/enemies/boss_kareem_walk_strip.png",
		"walk_meta": "res://assets/sprites/enemies/boss_kareem_walk_strip_meta.json",
		"surrender_sheet": "res://assets/sprites/enemies/boss_kareem_surrender_strip.png",
		"surrender_meta": "res://assets/sprites/enemies/boss_kareem_surrender_meta.json",
		"idle": "ally_idle",
		"walk": "ally_idle",
		"slash": "boss_attack",
		"red": "boss_attack",
		"stagger": "stagger",
		"death": "death",
	},
}

@export var unit_id: StringName = &"rashid"
@export var boss_title: String = "CAPTAIN RASHID"
@export var max_hp: int = 260
@export var max_posture: int = 90
@export var move_speed: float = 4.5
@export var attack_damage: int = 18
@export var gold_drop: int = 350
@export var arena_min_x: float = 96.0
@export var arena_max_x: float = 148.0
@export var boss_tint: Color = Color.WHITE
@export var fallback_vo_path: String = ""
@export var non_lethal_defeat: bool = false

var hp: int = 260
var posture: int = 0
var phase: int = 1
var is_engaged: bool = false
var is_dead: bool = false
var is_surrendered: bool = false
var is_defeated: bool = false
var _facing: int = -1
var _player: JashuPlayer = null
var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.0
var _attack_count: int = 0
var _current_attack_is_red: bool = false
var _deflect_window_open: bool = false
var _red_window_open: bool = false
var _has_dealt_hit: bool = false
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _steel_cue_played: bool = false
var _amber_glint: Node3D = null
var _crimson_glint: Node3D = null
var _execute_label: Label3D = null
var _audio: EnemyAudioComponent = null
var _base_max_hp: int = 260
var _base_max_posture: int = 90
var _base_damage: int = 18
var _attack_speed_mult: float = 1.0
var _parry_window_scale: float = 1.0
var _stagger_duration_s: float = 2.0
var _finisher_damage_cap_pct: float = 0.35
var _phase2_hp_ratio: float = 0.50
var _phase3_hp_ratio: float = 0.25
var _counter_parry_chance: float = 0.0
var _pistol_feint_enabled: bool = false
var _quickdraw_punish_enabled: bool = false
var _heal_punish_dash: bool = false
var _enrage_combo_chain: int = 1
var _combo_remaining: int = 0
var _feint_swapped: bool = false
var _light_hit_counter: int = 0
var _p2_adds: Array[Node3D] = []
var _p2_adds_activated: bool = false
var _tuning_applied: bool = false
var _surrender_tween: Tween = null
var _dropped_weapon: Node3D = null
var _base_sprite_y: float = 1.24
var _used_death_path: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	_base_max_hp = max_hp
	_base_max_posture = max_posture
	_base_damage = attack_damage
	hp = max_hp
	if boss_title.to_lower().contains("kareem"):
		unit_id = &"kareem"
	# Canon lock (D04 + L16 non-lethal duel): Rashid and Kareem always surrender alive instead of dying.
	if unit_id == &"rashid" or unit_id == &"kareem":
		non_lethal_defeat = true
	var lvl_key: String = "s1_l20" if unit_id == &"kareem" else "s1_l15"
	var fb: Dictionary = LevelJsonApplier.get_boss_tuning_fallback(lvl_key)
	if not fb.is_empty() and not _tuning_applied:
		apply_boss_tuning(fb)
	DifficultyConfig.apply_to_enemy(self)
	_configure_sprite()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"boss_duelist", true)
	_amber_glint = CombatTelegraphFX.create_glint_star("AmberParryGlint", Color(1.0, 0.82, 0.24, 0.96), 1.05, 0.10)
	_amber_glint.position = Vector3(float(_facing) * 0.78, 1.55, 0.18)
	add_child(_amber_glint)
	_crimson_glint = CombatTelegraphFX.create_glint_star("CrimsonRedGlint", Color(1.0, 0.22, 0.14, 0.98), 1.32, 0.12)
	_crimson_glint.position = Vector3(float(_facing) * 0.82, 1.62, 0.18)
	add_child(_crimson_glint)
	_execute_label = CombatTelegraphFX.create_execute_label(2.75)
	add_child(_execute_label)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	sprite.position.y = 1.24
	_base_sprite_y = sprite.position.y
	sprite.scale = Vector3.ONE
	sprite.modulate = Color.WHITE
	var cfg: Dictionary = BOSS_ATLAS.get(unit_id, BOSS_ATLAS[&"rashid"])
	var sheet_p: String = str(cfg["sheet"])
	var meta_p: String = str(cfg["meta"])
	if ResourceLoader.exists(sheet_p) and FileAccess.file_exists(meta_p):
		var sheet: Texture2D = load(sheet_p) as Texture2D
		var sf := SpriteFrames.new()
		if sf.has_animation(&"default"):
			sf.remove_animation(&"default")
		var mf: FileAccess = FileAccess.open(meta_p, FileAccess.READ)
		var meta: Dictionary = {}
		if mf != null:
			var parsed: Variant = JSON.parse_string(mf.get_as_text())
			mf.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				meta = parsed
		var anims: Dictionary = meta.get("animations", {})
		for rp: Array in [
			[&"idle", str(cfg["idle"]), 5.0, true],
			[&"walk", str(cfg["walk"]), 8.0, true],
			[&"slash", str(cfg["slash"]), 10.5, false],
			[&"red", str(cfg["red"]), 9.0, false],
			[&"stagger", str(cfg["stagger"]), 6.0, false],
			[&"death", str(cfg["death"]), 6.0, false],
		]:
			var aname: StringName = rp[0]
			var mkey: String = str(rp[1])
			sf.add_animation(aname)
			sf.set_animation_speed(aname, float(rp[2]))
			sf.set_animation_loop(aname, bool(rp[3]))
			for c: Variant in anims.get(mkey, {}).get("frames", []):
				var at := AtlasTexture.new()
				at.atlas = sheet
				at.region = Rect2(int(c[0]) * 320, int(c[1]) * 320, 320, 320)
				sf.add_frame(aname, at)
		var walk_p: String = str(cfg.get("walk_sheet", ""))
		var walk_m: String = str(cfg.get("walk_meta", ""))
		if not walk_p.is_empty() and ResourceLoader.exists(walk_p) and FileAccess.file_exists(walk_m):
			var w_tex: Texture2D = load(walk_p) as Texture2D
			var wmf: FileAccess = FileAccess.open(walk_m, FileAccess.READ)
			if w_tex != null and wmf != null:
				var wp_parsed: Variant = JSON.parse_string(wmf.get_as_text())
				wmf.close()
				if typeof(wp_parsed) == TYPE_DICTIONARY:
					var wd: Dictionary = wp_parsed as Dictionary
					var w_cell: int = int(wd.get("cell_size", 320))
					var w_entry: Dictionary = wd.get("animations", {}).get("walk", {})
					var w_frames: Array = w_entry.get("frames", [])
					if not w_frames.is_empty():
						if sf.has_animation(&"walk"):
							sf.remove_animation(&"walk")
						sf.add_animation(&"walk")
						sf.set_animation_speed(&"walk", float(w_entry.get("fps", 7.5)))
						sf.set_animation_loop(&"walk", bool(w_entry.get("loop", true)))
						for wc: Variant in w_frames:
							var wat := AtlasTexture.new()
							wat.atlas = w_tex
							wat.region = Rect2(int(wc[0]) * w_cell, int(wc[1]) * w_cell, w_cell, w_cell)
							sf.add_frame(&"walk", wat)
		var sur_p: String = str(cfg.get("surrender_sheet", ""))
		var sur_m: String = str(cfg.get("surrender_meta", ""))
		if not sur_p.is_empty() and ResourceLoader.exists(sur_p) and FileAccess.file_exists(sur_m):
			var sur_tex: Texture2D = load(sur_p) as Texture2D
			var smf: FileAccess = FileAccess.open(sur_m, FileAccess.READ)
			if sur_tex != null and smf != null:
				var sp_parsed: Variant = JSON.parse_string(smf.get_as_text())
				smf.close()
				if typeof(sp_parsed) == TYPE_DICTIONARY:
					var sd: Dictionary = sp_parsed as Dictionary
					var s_cell: int = int(sd.get("cell_size", 320))
					var s_entry: Dictionary = sd.get("animations", {}).get("surrender", {})
					var s_frames: Array = s_entry.get("frames", [])
					if not s_frames.is_empty():
						if sf.has_animation(&"surrender"):
							sf.remove_animation(&"surrender")
						sf.add_animation(&"surrender")
						sf.set_animation_speed(&"surrender", float(s_entry.get("fps", 5.5)))
						sf.set_animation_loop(&"surrender", bool(s_entry.get("loop", false)))
						for sc: Variant in s_frames:
							var sat := AtlasTexture.new()
							sat.atlas = sur_tex
							sat.region = Rect2(int(sc[0]) * s_cell, int(sc[1]) * s_cell, s_cell, s_cell)
							sf.add_frame(&"surrender", sat)
		sprite.sprite_frames = sf
		sprite.play(&"idle")


func _play_anim(anim_name: StringName) -> void:
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)


func engage() -> void:
	if is_engaged or is_dead or is_surrendered:
		return
	is_engaged = true
	_state = &"idle"
	_attack_cooldown = 0.9
	_play_anim(&"idle")
	if _audio != null:
		_audio.play_event(&"aggro")
	engaged.emit()
	_emit_stats()


func apply_boss_tuning(tuning: Dictionary) -> void:
	if _tuning_applied or tuning.is_empty():
		return
	_tuning_applied = true
	if tuning.has("hp_mult"):
		max_hp = maxi(1, int(roundf(float(_base_max_hp) * float(tuning["hp_mult"]))))
		hp = max_hp
	if tuning.has("posture_mult"):
		max_posture = maxi(1, int(roundf(float(_base_max_posture) * float(tuning["posture_mult"]))))
	if tuning.has("damage_mult"):
		attack_damage = maxi(1, int(roundf(float(_base_damage) * float(tuning["damage_mult"]))))
	if tuning.has("attack_speed_mult"):
		_attack_speed_mult = clampf(float(tuning["attack_speed_mult"]), 0.5, 2.5)
	if tuning.has("parry_window_scale"):
		_parry_window_scale = clampf(float(tuning["parry_window_scale"]), 0.4, 1.5)
	if tuning.has("stagger_duration_s"):
		_stagger_duration_s = clampf(float(tuning["stagger_duration_s"]), 0.6, 4.0)
	if tuning.has("finisher_damage_cap_pct"):
		_finisher_damage_cap_pct = clampf(float(tuning["finisher_damage_cap_pct"]), 0.05, 0.5)
	if tuning.has("phase2_hp_ratio"):
		_phase2_hp_ratio = clampf(float(tuning["phase2_hp_ratio"]), 0.35, 0.85)
	if tuning.has("phase3_hp_ratio"):
		_phase3_hp_ratio = clampf(float(tuning["phase3_hp_ratio"]), 0.10, 0.45)
	if tuning.has("counter_parry_chance"):
		_counter_parry_chance = clampf(float(tuning["counter_parry_chance"]), 0.0, 0.75)
	_pistol_feint_enabled = bool(tuning.get("pistol_feint_enabled", false))
	_quickdraw_punish_enabled = bool(tuning.get("quickdraw_punish_enabled", false))
	_heal_punish_dash = bool(tuning.get("heal_punish_dash", false))
	if tuning.has("enrage_combo_chain"):
		_enrage_combo_chain = maxi(1, int(tuning["enrage_combo_chain"]))
	if tuning.has("arena_bounds") and (tuning["arena_bounds"] as Array).size() >= 2:
		var ab: Array = tuning["arena_bounds"] as Array
		arena_min_x = float(ab[0])
		arena_max_x = float(ab[1])


func register_p2_add(add_node: Node3D) -> void:
	if add_node == null or _p2_adds.has(add_node):
		return
	_p2_adds.append(add_node)
	if add_node is CollisionObject3D:
		add_node.set_meta(&"orig_col_layer", (add_node as CollisionObject3D).collision_layer)
	_set_add_active(add_node, false)


func _set_add_active(add_node: Node3D, active: bool) -> void:
	if add_node == null or not is_instance_valid(add_node):
		return
	add_node.visible = active
	add_node.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if add_node is CollisionObject3D:
		var orig_l: int = int(add_node.get_meta(&"orig_col_layer", 4))
		(add_node as CollisionObject3D).collision_layer = orig_l if active else 0


func _activate_p2_adds() -> void:
	if _p2_adds_activated:
		return
	_p2_adds_activated = true
	for add_n: Node3D in _p2_adds:
		if add_n != null and is_instance_valid(add_n):
			_set_add_active(add_n, true)
			CombatTelegraphFX.spawn_death_dust_puff(self, add_n.global_position)


func _hide_p2_adds() -> void:
	_p2_adds_activated = false
	for add_n: Node3D in _p2_adds:
		if add_n != null and is_instance_valid(add_n):
			_set_add_active(add_n, false)


func reset_boss(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	velocity = Vector3.ZERO
	hp = max_hp
	posture = 0
	phase = 1
	is_engaged = false
	is_dead = false
	is_surrendered = false
	is_defeated = false
	collision_layer = 4
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 1.0
	_combo_remaining = 0
	_light_hit_counter = 0
	_deflect_window_open = false
	_red_window_open = false
	_amber_glint.visible = false
	_crimson_glint.visible = false
	_execute_label.visible = false
	_hide_p2_adds()
	if _surrender_tween != null and _surrender_tween.is_valid():
		_surrender_tween.kill()
		_surrender_tween = null
	if _dropped_weapon != null and is_instance_valid(_dropped_weapon):
		_dropped_weapon.queue_free()
		_dropped_weapon = null
	_used_death_path = false
	sprite.position.y = _base_sprite_y
	sprite.scale = Vector3.ONE
	sprite.rotation_degrees = Vector3.ZERO
	sprite.modulate = Color.WHITE
	_play_anim(&"idle")
	_emit_stats()


func is_red_unblockable_active() -> bool:
	return (not is_dead) and (not is_surrendered) and _red_window_open


func is_staggered_executable() -> bool:
	return (not is_dead) and (not is_surrendered) and _state == &"stagger" and posture >= max_posture


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	posture = 0
	var capped: int = mini(85, maxi(20, int(roundf(float(max_hp) * _finisher_damage_cap_pct))))
	take_melee_hit(capped, 0)
	if not is_dead and not is_surrendered:
		_state = &"idle"
		_attack_cooldown = maxf(0.45, 0.85 / _attack_speed_mult)
		_play_anim(&"idle")
	return true


func force_attack(is_red: bool) -> void:
	if is_dead or is_surrendered:
		return
	is_engaged = true
	if _player != null and is_instance_valid(_player):
		var dx: float = _player.global_position.x - global_position.x
		if absf(dx) > 0.1:
			_facing = -1 if dx < 0.0 else 1
			sprite.flip_h = (_facing < 0)
	_current_attack_is_red = is_red
	_state = &"windup"
	var base_w: float = 0.62 if is_red else (0.45 * _parry_window_scale)
	_state_timer = maxf(0.24, base_w / _attack_speed_mult)
	_feint_swapped = false
	_red_window_open = is_red
	_deflect_window_open = not is_red
	_has_dealt_hit = false
	_steel_cue_played = false
	_amber_glint.visible = false
	_crimson_glint.visible = is_red
	_play_anim(&"red" if is_red else &"slash")
	if is_red:
		AudioManager.play_sfx(&"gun_parry_boom", 0.05, -5.0)
		if _audio != null:
			_audio.play_event(&"windup")


func try_sword_deflect() -> bool:
	if is_dead or is_surrendered or not _deflect_window_open or _current_attack_is_red:
		return false
	_deflect_window_open = false
	_amber_glint.visible = false
	_enter_stagger(_stagger_duration_s)
	return true


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead or is_surrendered:
		return
	_red_window_open = false
	_deflect_window_open = false
	_crimson_glint.visible = false
	_amber_glint.visible = false
	_enter_stagger(minf(maxf(stun_duration, 1.0), _stagger_duration_s))


func take_melee_hit(dmg: int, posture_dmg: int = 14) -> void:
	if is_dead or is_surrendered or dmg <= 0:
		return
	is_engaged = true
	# Fair counter-parry on raw frontal light-attack spam while healthy & idle/walk (heavy hits/finishers bypass).
	if _counter_parry_chance > 0.0 and dmg <= 45 and hp > int(float(max_hp) * 0.25) and (_state == &"idle" or _state == &"walk"):
		_light_hit_counter += 1
		var stride: int = maxi(4, int(roundf(1.0 / _counter_parry_chance)))
		if _light_hit_counter % stride == 0:
			AudioManager.play_sfx(&"sword_parry_clang", 0.08, -3.0)
			if _amber_glint != null:
				_amber_glint.visible = true
				get_tree().create_timer(0.16, true, false, true).timeout.connect(func() -> void:
					if is_instance_valid(_amber_glint) and not _deflect_window_open:
						_amber_glint.visible = false
				)
			if _player != null and is_instance_valid(_player):
				_knockback_vx = -signf(_player.global_position.x - global_position.x) * 1.1
				_player.set_external_prompt("COUNTER-PARRIED — USE HEAVY OR PARRY!")
			_attack_cooldown = minf(_attack_cooldown, 0.28)
			return
	var mult: float = 1.6 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(dmg) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 1.3
	posture = mini(max_posture, posture + posture_dmg)
	_check_phase_or_death()


func take_bullet_hit(dmg: int, _is_headshot: bool = false) -> void:
	if is_dead or is_surrendered or dmg <= 0:
		return
	is_engaged = true
	var mult: float = 1.4 if _state == &"stagger" else 1.0
	hp = maxi(0, hp - int(round(float(dmg) * mult)))
	_hit_flash_timer = 0.08
	if hp > 0 and _audio != null:
		_audio.play_event(&"hurt")
	posture = mini(max_posture, posture + 12)
	_check_phase_or_death()


func _enter_stagger(dur: float) -> void:
	_state = &"stagger"
	_state_timer = dur
	posture = max_posture
	_play_anim(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_emit_stats()


func _check_phase_or_death() -> void:
	if hp <= 0:
		if non_lethal_defeat or unit_id == &"rashid" or unit_id == &"kareem":
			_surrender()
		else:
			_die()
		return
	if posture >= max_posture and _state != &"stagger":
		_enter_stagger(_stagger_duration_s)
		return
	if phase == 1 and hp <= int(max_hp * _phase2_hp_ratio):
		phase = 2
		AudioManager.play_sfx(&"gun_parry_boom", 0.06, -2.0)
		if _audio != null:
			_audio.play_event(&"phase2")
		_activate_p2_adds()
		phase_changed.emit(2)
	if phase == 2 and hp <= int(max_hp * _phase3_hp_ratio):
		phase = 3
		AudioManager.play_sfx(&"gun_parry_boom", 0.12, -1.0)
		if _audio != null:
			_audio.play_event(&"phase2")
		phase_changed.emit(3)
	_emit_stats()


func _spawn_dropped_weapon() -> void:
	if _dropped_weapon != null and is_instance_valid(_dropped_weapon):
		_dropped_weapon.queue_free()
	var prop := Node3D.new()
	prop.name = "DroppedWeapon_" + ("Kareem" if unit_id == &"kareem" else "Rashid")
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.35
	mat.metallic = 0.72
	if unit_id == &"kareem":
		mat.albedo_color = Color(0.24, 0.26, 0.30, 1.0)
		var slide := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.40, 0.10, 0.07)
		slide.mesh = sm
		slide.material_override = mat
		prop.add_child(slide)
		var grip := MeshInstance3D.new()
		var gm := BoxMesh.new()
		gm.size = Vector3(0.11, 0.17, 0.06)
		grip.mesh = gm
		grip.position = Vector3(-0.12, -0.09, 0.0)
		grip.rotation_degrees = Vector3(0.0, 0.0, 16.0)
		grip.material_override = mat
		prop.add_child(grip)
	else:
		mat.albedo_color = Color(0.76, 0.80, 0.86, 1.0)
		var blade := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.86, 0.06, 0.04)
		blade.mesh = bm
		blade.position = Vector3(0.14, 0.0, 0.0)
		blade.material_override = mat
		prop.add_child(blade)
		var guard := MeshInstance3D.new()
		var gmat := StandardMaterial3D.new()
		gmat.albedo_color = Color(0.82, 0.64, 0.24, 1.0)
		gmat.metallic = 0.80
		gmat.roughness = 0.30
		var cgm := BoxMesh.new()
		cgm.size = Vector3(0.07, 0.22, 0.06)
		guard.mesh = cgm
		guard.position = Vector3(-0.28, 0.0, 0.0)
		guard.material_override = gmat
		prop.add_child(guard)
		var hilt := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(0.22, 0.06, 0.05)
		hilt.mesh = hm
		hilt.position = Vector3(-0.40, 0.0, 0.0)
		hilt.material_override = gmat
		prop.add_child(hilt)
	var fdir: float = float(_facing) if _facing != 0 else -1.0
	prop.position = Vector3(fdir * 0.48, 1.02, 0.16)
	prop.rotation_degrees = Vector3(0.0, 0.0, fdir * 38.0)
	add_child(prop)
	_dropped_weapon = prop
	var land_tw: Tween = create_tween()
	land_tw.set_parallel(true)
	land_tw.tween_property(prop, "position:x", fdir * 0.92, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	land_tw.tween_property(prop, "position:y", 0.06, 0.40).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	land_tw.tween_property(prop, "rotation_degrees:z", 0.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _surrender() -> void:
	if is_surrendered or is_dead:
		return
	# Non-lethal disarm/surrender: character stays ALIVE (is_dead remains false, hp clamped to 1).
	is_dead = false
	is_surrendered = true
	is_defeated = true
	is_engaged = false
	_used_death_path = false
	hp = 1
	posture = 0
	collision_layer = 0
	_state = &"surrendered"
	_red_window_open = false
	_deflect_window_open = false
	_amber_glint.visible = false
	_crimson_glint.visible = false
	_execute_label.visible = false
	_hide_p2_adds()
	AudioManager.play_sfx(&"sword_parry_clang", 0.04, -2.0)
	if _audio != null:
		_audio.play_event(&"stagger")
	var has_dedicated_surrender: bool = sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"surrender")
	if has_dedicated_surrender:
		sprite.play(&"surrender")
		sprite.position.y = _base_sprite_y
		sprite.scale = Vector3.ONE
		sprite.rotation_degrees = Vector3.ZERO
	elif sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"stagger"):
		sprite.play(&"stagger")
		sprite.pause()
		sprite.frame = 0
	sprite.modulate = Color(0.92, 0.90, 0.86, 1.0)
	_spawn_dropped_weapon()
	if not has_dedicated_surrender:
		if _surrender_tween != null and _surrender_tween.is_valid():
			_surrender_tween.kill()
		var bow_deg: float = -11.0 * float(_facing if _facing != 0 else -1)
		_surrender_tween = create_tween()
		_surrender_tween.set_parallel(true)
		_surrender_tween.tween_property(sprite, "position:y", _base_sprite_y - 0.18, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_surrender_tween.tween_property(sprite, "scale", Vector3(1.02, 0.87, 1.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_surrender_tween.tween_property(sprite, "rotation_degrees:z", bow_deg, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_emit_stats()
	surrendered.emit(gold_drop)
	defeated.emit(gold_drop)


func _die() -> void:
	_used_death_path = true
	is_dead = true
	is_defeated = true
	hp = 0
	collision_layer = 0
	_red_window_open = false
	_deflect_window_open = false
	_amber_glint.visible = false
	_crimson_glint.visible = false
	_execute_label.visible = false
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	AudioManager.play_sfx(&"mind_lie_shatter", 0.05, -2.0)
	if _audio != null:
		_audio.play_event(&"death")
	_play_anim(&"death")
	sprite.rotation_degrees = Vector3.ZERO
	_emit_stats()
	defeated.emit(gold_drop)


func _emit_stats() -> void:
	stats_changed.emit(float(hp) / float(maxi(1, max_hp)), float(posture) / float(maxi(1, max_posture)), _state == &"stagger")


func _physics_process(delta: float) -> void:
	_glint_phase += delta
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 16.0)
	if not is_on_floor():
		velocity.y = maxf(velocity.y - GRAVITY * delta, -22.0)

	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _red_window_open:
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.28, 0.54, rp), lerpf(0.24, 0.36, rp), 1.0)
		CombatTelegraphFX.pulse_glint(_crimson_glint, Color(1.0, 0.24, 0.14, 1.0), _glint_phase, 22.0)
	elif _deflect_window_open:
		sprite.modulate = Color(1.0, 0.90, 0.58, 1.0)
		CombatTelegraphFX.pulse_glint(_amber_glint, Color(1.0, 0.82, 0.24, 1.0), _glint_phase, 24.0)
	elif is_surrendered:
		sprite.modulate = Color(0.90, 0.88, 0.84, 1.0)
	else:
		sprite.modulate = Color.WHITE
	_execute_label.visible = is_staggered_executable()

	if is_dead or is_surrendered or not is_engaged or _player == null or not is_instance_valid(_player):
		velocity.x = 0.0
		move_and_slide()
		return

	var dx: float = _player.global_position.x - global_position.x
	if _state != &"stagger" and _state != &"strike" and absf(dx) > 0.12:
		_facing = -1 if dx < 0.0 else 1
	sprite.flip_h = (_facing < 0)
	_amber_glint.position.x = float(_facing) * 0.78
	_crimson_glint.position.x = float(_facing) * 0.82

	if _state == &"stagger":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			posture = 0
			_state = &"idle"
			_attack_cooldown = 0.75
			_play_anim(&"idle")
			_emit_stats()
	elif _state == &"windup":
		velocity.x = _knockback_vx
		_state_timer -= delta
		# L15 Rashid pistol feint: swaps an amber windup mid-swing into a crimson shot in Phase 2/3.
		if _pistol_feint_enabled and phase >= 2 and not _current_attack_is_red and not _feint_swapped and _state_timer <= 0.24:
			_feint_swapped = true
			_current_attack_is_red = true
			_deflect_window_open = false
			_red_window_open = true
			_amber_glint.visible = false
			_crimson_glint.visible = true
			_state_timer = 0.42
			_play_anim(&"red")
			AudioManager.play_sfx(&"gun_parry_boom", 0.05, -5.0)
		elif not _current_attack_is_red and _state_timer <= 0.28 and not _steel_cue_played:
			_steel_cue_played = true
			_amber_glint.visible = true
			AudioManager.play_sfx(&"sword_parry_clang", 0.20, -9.0)
		if _state_timer <= 0.0:
			_amber_glint.visible = false
			_crimson_glint.visible = false
			_state = &"strike"
			_state_timer = 0.22
			if _audio != null:
				_audio.play_event(&"attack")
			var in_front: bool = (dx * float(_facing) >= -0.60) and absf(dx) <= 3.0
			var same_lane: bool = absf(_player.global_position.z - global_position.z) <= 1.2
			if not _has_dealt_hit and in_front and same_lane and absf(_player.global_position.y - global_position.y) <= 2.2:
				_has_dealt_hit = true
				_player.apply_damage(attack_damage + (6 if _current_attack_is_red else 0), "Tip: Parry amber slashes [Right Click] or Gun-Parry [F] crimson shots!")
			_red_window_open = false
			_deflect_window_open = false
	elif _state == &"strike":
		velocity.x = 0.0
		_state_timer -= delta
		if _state_timer <= 0.0:
			if phase >= 3 and _combo_remaining > 0:
				_combo_remaining -= 1
				force_attack(_combo_remaining % 2 == 0)
			else:
				_state = &"idle"
				var base_cd: float = 0.90 if phase == 1 else (0.62 if phase == 2 else 0.46)
				_attack_cooldown = DifficultyConfig.scale_recovery(self, base_cd / _attack_speed_mult)
				_play_anim(&"idle")
	else:
		_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
		var spd_mult: float = 1.0 if phase == 1 else (1.22 if phase == 2 else 1.38)
		var punishing_dist: bool = (_heal_punish_dash or _quickdraw_punish_enabled) and phase >= 2 and absf(dx) > 5.0
		velocity.x = signf(dx) * move_speed * (spd_mult * 1.45 if punishing_dist else spd_mult) if absf(dx) > 2.2 else 0.0
		_play_anim(&"walk" if absf(velocity.x) > 0.25 else &"idle")
		if _quickdraw_punish_enabled and phase >= 2 and absf(dx) > 5.5 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 16.0):
			force_attack(true)
		elif absf(dx) <= 3.1 and _attack_cooldown <= 0.0 and CombatDirector.is_visible_in_camera(self, 15.0):
			_attack_count += 1
			if phase >= 3:
				_combo_remaining = maxi(0, _enrage_combo_chain - 1)
			force_attack(_attack_count % 2 == 0)

	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.88)
	move_and_slide()
	global_position.z = 0.0
	global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
