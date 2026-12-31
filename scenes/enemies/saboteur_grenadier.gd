class_name SaboteurGrenadier
extends CharacterBody3D
## Ranged demolition specialist (80 HP / 50 Posture / 20 blast dmg) holding 6-9 m distance.
## Lobs high-arc canisters with 1.15 s ground blast ring; shooting mid-throw drops it at his feet!

signal defeated(gold_drop: int, ammo_drop: int)
signal canister_thrown(target_x: float, dropped_at_feet: bool)
signal posture_broken(enemy: SaboteurGrenadier)

const SHEET_PATH: String = "res://assets/sprites/enemies/saboteur_grenadier_sheet.png"
const META_PATH: String = "res://assets/sprites/enemies/saboteur_grenadier_sheet_meta.json"
const WINDUP_SHEET_PATH: String = "res://assets/sprites/enemies/saboteur_grenadier_windup_strip.png"
const WINDUP_META_PATH: String = "res://assets/sprites/enemies/saboteur_grenadier_windup_strip_meta.json"
const FRAME_SIZE: int = 256
const GRAVITY: float = 24.0
const MIN_RANGE_M: float = 6.0
const MAX_RANGE_M: float = 9.0
const THROW_WINDUP_SEC: float = 0.55
const CANISTER_FUSE_SEC: float = 1.15
const BLAST_RADIUS_M: float = 2.6

@export var max_hp: int = 80
@export var max_posture: int = 50
@export var move_speed: float = 3.6
@export var blast_damage: int = 20
@export var aggro_range: float = 15.0
@export var gold_drop: int = 55
@export var ammo_drop: int = 6

var hp: int = 80
var posture: int = 0
var is_dead: bool = false
var _facing: int = -1
var _player: JashuPlayer = null

var _state: StringName = &"idle"
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.2
var _hit_flash_timer: float = 0.0
var _knockback_vx: float = 0.0
var _glint_phase: float = 0.0
var _throw_target_x: float = 0.0
var _bars: EnemyBars = null
var _execute_label: Label3D = null
var _active_canisters: Array[Dictionary] = []
var _audio: EnemyAudioComponent = null
var _aggro_audio_played: bool = false

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D


func _ready() -> void:
	add_to_group(&"enemy")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_configure_sprite()
	_setup_overhead_bars()
	_audio = EnemyAudioComponent.new()
	_audio.name = "EnemyAudio"
	add_child(_audio)
	_audio.configure(&"saboteur_grenadier", false)
	CombatDirector.register_enemy(self)
	DifficultyConfig.apply_to_enemy(self)
	_player = get_tree().get_first_node_in_group(&"player") as JashuPlayer


func _exit_tree() -> void:
	CombatDirector.unregister_enemy(self)
	for c: Dictionary in _active_canisters:
		var root_n: Node = c.get("node", null) as Node
		if root_n != null and is_instance_valid(root_n):
			root_n.queue_free()
	_active_canisters.clear()


func _setup_overhead_bars() -> void:
	_bars = EnemyBars.new()
	_bars.name = "OverheadBars"
	_bars.position = Vector3(0.0, 2.24, 0.15)
	add_child(_bars)
	_execute_label = CombatTelegraphFX.create_execute_label(2.58)
	add_child(_execute_label)
	_sync_bars()


func _sync_bars() -> void:
	if _bars == null:
		return
	if is_dead:
		_bars.fade_out_death()
		return
	var in_aggro: bool = (_player != null and is_instance_valid(_player) and absf(global_position.x - _player.global_position.x) <= aggro_range)
	var damaged: bool = (hp < max_hp) or (posture > 0) or (_state == &"stagger")
	_bars.visible = in_aggro or damaged
	_bars.update_bars(
		float(hp) / float(maxi(1, max_hp)),
		float(posture) / float(maxi(1, max_posture)),
		posture >= max_posture or _state == &"stagger"
	)


func _configure_sprite() -> void:
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	sprite.pixel_size = 0.008
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.shaded = true
	if ResourceLoader.exists(SHEET_PATH) and FileAccess.file_exists(META_PATH):
		sprite.sprite_frames = _build_frames(load(SHEET_PATH))
		sprite.play(&"idle")


func _build_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var meta: Dictionary = {}
	var mf: FileAccess = FileAccess.open(META_PATH, FileAccess.READ)
	if mf != null:
		var parsed: Variant = JSON.parse_string(mf.get_as_text())
		mf.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			meta = parsed
	var anims: Dictionary = meta.get("animations", {})
	var add_cells := func(anim_name: StringName, cells: Array, fps: float, loop_flag: bool) -> void:
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop_flag)
		for pair: Variant in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(int(pair[0]) * FRAME_SIZE, int(pair[1]) * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(anim_name, atlas)
	if anims.has("idle"):
		add_cells.call(&"idle", anims["idle"]["frames"], 5.0, true)
	if anims.has("walk"):
		add_cells.call(&"walk", anims["walk"]["frames"], 8.0, true)
	if anims.has("throw"):
		var tfs: Array = anims["throw"]["frames"]
		add_cells.call(&"throw", tfs, 9.0, false)
		if tfs.size() >= 5:
			add_cells.call(&"throw_windup", [tfs[0], tfs[1], tfs[2]], 5.5, false)
			add_cells.call(&"throw_release", [tfs[3], tfs[4]], 10.0, false)
	if anims.has("stagger"):
		add_cells.call(&"stagger", anims["stagger"]["frames"], 6.0, false)
	if anims.has("death"):
		add_cells.call(&"death", anims["death"]["frames"], 6.0, false)
	if ResourceLoader.exists(WINDUP_SHEET_PATH) and FileAccess.file_exists(WINDUP_META_PATH):
		var wtex: Texture2D = load(WINDUP_SHEET_PATH) as Texture2D
		var wf: FileAccess = FileAccess.open(WINDUP_META_PATH, FileAccess.READ)
		if wtex != null and wf != null:
			var wp_parsed: Variant = JSON.parse_string(wf.get_as_text())
			wf.close()
			if typeof(wp_parsed) == TYPE_DICTIONARY:
				var wd: Dictionary = wp_parsed as Dictionary
				var wcell: int = int(wd.get("cell_size", FRAME_SIZE))
				var wentry: Dictionary = wd.get("animations", {}).get("windup", {})
				var wframes: Array = wentry.get("frames", [])
				if not wframes.is_empty():
					if sf.has_animation(&"throw_windup"):
						sf.remove_animation(&"throw_windup")
					sf.add_animation(&"throw_windup")
					sf.set_animation_speed(&"throw_windup", float(wentry.get("fps", 9.0)))
					sf.set_animation_loop(&"throw_windup", bool(wentry.get("loop", false)))
					for wpair: Variant in wframes:
						var wat := AtlasTexture.new()
						wat.atlas = wtex
						wat.region = Rect2(int(wpair[0]) * wcell, int(wpair[1]) * wcell, wcell, wcell)
						sf.add_frame(&"throw_windup", wat)
	return sf


func set_player_ref(p: JashuPlayer) -> void:
	_player = p


func is_red_unblockable_active() -> bool:
	return (not is_dead) and _state == &"throw_windup"


func is_staggered_executable() -> bool:
	return (not is_dead) and _state == &"stagger" and posture >= max_posture


func execute_finisher() -> bool:
	if not is_staggered_executable():
		return false
	CombatDirector.release_attack_token(self)
	if hp <= int(round(float(max_hp) * 0.40)):
		_die()
		return true
	var chunk: int = maxi(1, int(round(float(max_hp) * 0.55)))
	hp = maxi(1, hp - chunk)
	posture = 0
	_state = &"idle"
	_state_timer = 0.0
	_attack_cooldown = 1.2
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.0
	_sync_bars()
	return true


func try_sword_deflect() -> bool:
	return false


func apply_gun_parry(stun_duration: float) -> void:
	if is_dead:
		return
	if _state == &"throw_windup":
		_spawn_canister(global_position.x, true)
	CombatDirector.release_attack_token(self)
	_state = &"stagger"
	_state_timer = maxf(stun_duration, 2.4)
	posture = max_posture
	_hit_flash_timer = 0.08
	_knockback_vx = -float(_facing) * 4.0
	sprite.play(&"stagger")
	if _audio != null:
		_audio.play_event(&"stagger")
	_sync_bars()
	posture_broken.emit(self)


func force_start_throw() -> void:
	if is_dead:
		return
	_state = &"throw_windup"
	_state_timer = THROW_WINDUP_SEC
	_throw_target_x = _player.global_position.x if (_player != null and is_instance_valid(_player)) else (global_position.x + float(_facing) * 6.5)
	sprite.play(&"throw_windup" if sprite.sprite_frames.has_animation(&"throw_windup") else &"throw")
	if _audio != null:
		_audio.play_event(&"windup")


func take_melee_hit(dmg: int, posture_dmg: int) -> void:
	if is_dead:
		return
	var final_dmg: int = dmg * 2 if posture >= max_posture else dmg
	hp = maxi(0, hp - final_dmg)
	posture = mini(max_posture, posture + posture_dmg)
	_hit_flash_timer = 0.08
	if _state == &"throw_windup":
		_spawn_canister(global_position.x, true)
		_state = &"stagger"
		_state_timer = 1.4
		CombatDirector.release_attack_token(self)
		sprite.play(&"stagger")
	if _player != null and is_instance_valid(_player):
		_knockback_vx = signf(global_position.x - _player.global_position.x) * 3.4
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.4
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func take_bullet_hit(dmg: int, _is_headshot: bool) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - dmg)
	posture = mini(max_posture, posture + 12)
	_hit_flash_timer = 0.08
	# Shooting mid-throw drops the live canister at the grenadier's feet!
	if _state == &"throw_windup":
		_spawn_canister(global_position.x, true)
		_state = &"stagger"
		_state_timer = 1.6
		CombatDirector.release_attack_token(self)
		sprite.play(&"stagger")
	if hp <= 0:
		_die()
		return
	if _audio != null:
		_audio.play_event(&"hurt")
	if posture >= max_posture and _state != &"stagger":
		CombatDirector.release_attack_token(self)
		_state = &"stagger"
		_state_timer = 2.4
		sprite.play(&"stagger")
		if _audio != null:
			_audio.play_event(&"stagger")
		posture_broken.emit(self)
	_sync_bars()


func _spawn_canister(target_x: float, self_drop: bool) -> void:
	var host: Node = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	if host == null:
		return
	var root := Node3D.new()
	root.name = "GrenadeCanister"
	root.top_level = true
	host.add_child(root)

	# Painted demolition grenade canister sprite
	var can_sp := Sprite3D.new()
	can_sp.name = "GrenadeSprite"
	const GRENADE_TEX := "res://assets/sprites/props/prop_grenade_bomb.png"
	if ResourceLoader.exists(GRENADE_TEX):
		var gtex: Texture2D = load(GRENADE_TEX) as Texture2D
		can_sp.texture = gtex
		can_sp.pixel_size = 0.56 / maxf(float(gtex.get_height()), 1.0)
	can_sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	can_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(can_sp)

	# Textured ground warning blast ring (flush on floor, zero solid boxes!)
	var ring := MeshInstance3D.new()
	var rm := PlaneMesh.new()
	rm.size = Vector2(BLAST_RADIUS_M * 2.1, BLAST_RADIUS_M * 2.1)
	ring.mesh = rm
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = Color(1.0, 0.36, 0.16, 0.88)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(CombatTelegraphFX.TEX_BLAST_RING):
		rmat.albedo_texture = load(CombatTelegraphFX.TEX_BLAST_RING) as Texture2D
	ring.material_override = rmat
	ring.position = Vector3(0.0, 0.05, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)

	var inner := MeshInstance3D.new()
	var im := PlaneMesh.new()
	im.size = Vector2(0.52, 0.52)
	inner.mesh = im
	var imat := StandardMaterial3D.new()
	imat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	imat.albedo_color = Color(1.0, 0.45, 0.18, 0.34)
	imat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	imat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(CombatTelegraphFX.TEX_DUST_CLOUD):
		imat.albedo_texture = load(CombatTelegraphFX.TEX_DUST_CLOUD) as Texture2D
	inner.material_override = imat
	inner.position = Vector3(0.0, 0.04, 0.0)
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inner)

	var floor_y: float = global_position.y
	root.global_position = Vector3(target_x, floor_y, 0.0)
	_active_canisters.append({
		"node": root,
		"can": can_sp,
		"inner": inner,
		"rmat": rmat,
		"start_x": global_position.x,
		"target_x": target_x,
		"floor_y": floor_y,
		"fuse": CANISTER_FUSE_SEC,
		"age": 0.0,
		"self_drop": self_drop,
	})
	canister_thrown.emit(target_x, self_drop)
	if not self_drop and _audio != null:
		_audio.play_event(&"attack")


func _update_canisters(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for c: Dictionary in _active_canisters:
		var root: Node3D = c["node"] as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var age: float = float(c["age"]) + delta
		var fuse: float = float(c["fuse"])
		c["age"] = age
		var t: float = clampf(age / fuse, 0.0, 1.0)
		var can: Node3D = c["can"] as Node3D
		var inner: MeshInstance3D = c["inner"] as MeshInstance3D
		var rmat: StandardMaterial3D = c["rmat"] as StandardMaterial3D
		if bool(c["self_drop"]):
			can.position = Vector3(0.0, 0.28, 0.0)
			can.rotation.z = sin(age * 20.0) * 0.18
		else:
			var flight_t: float = clampf(age / 0.45, 0.0, 1.0)
			var cur_x: float = lerpf(float(c["start_x"]), float(c["target_x"]), flight_t)
			var arc_y: float = sin(flight_t * PI) * 2.8 + 0.28
			can.position = Vector3(cur_x - float(c["target_x"]), arc_y, 0.0)
			can.rotation.z = -flight_t * TAU * 1.4
		var expand: float = lerpf(1.0, BLAST_RADIUS_M / 0.25, t)
		inner.scale = Vector3(expand, 1.0, expand)
		rmat.albedo_color.a = lerpf(0.55, 0.98, 0.5 + 0.5 * sin(age * 24.0))
		if age >= fuse:
			_detonate_canister(c)
			root.queue_free()
		else:
			kept.append(c)
	_active_canisters = kept


func _detonate_canister(c: Dictionary) -> void:
	var tx: float = float(c["target_x"])
	var fy: float = float(c["floor_y"])
	var blast_pos := Vector3(tx, fy, 0.0)
	AudioManager.play_sfx(&"gun_parry_boom", -0.1, 2.0)
	if _audio != null:
		_audio.play_event(&"blast")
	CombatTelegraphFX.spawn_explosion_burst(self, blast_pos, 3.8)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		if absf(_player.global_position.x - tx) <= BLAST_RADIUS_M and absf(_player.global_position.y - fy) <= 2.2:
			_player.apply_damage(blast_damage, "Tip: Shoot the Saboteur mid-throw to drop the canister at his feet.")
	if (not is_dead) and absf(global_position.x - tx) <= BLAST_RADIUS_M and absf(global_position.y - fy) <= 2.2:
		take_bullet_hit(45, false)


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	_state = &"death"
	if _execute_label != null:
		_execute_label.visible = false
	CombatDirector.unregister_enemy(self)
	CombatTelegraphFX.spawn_death_dust_puff(self, global_position)
	collision_layer = 0
	collision_mask = 0
	_sync_bars()
	sprite.play(&"death")
	if _audio != null:
		_audio.play_event(&"death")
	defeated.emit(gold_drop, ammo_drop)


func _physics_process(delta: float) -> void:
	_update_canisters(delta)
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	_knockback_vx = move_toward(_knockback_vx, 0.0, delta * 18.0)
	_glint_phase += delta

	if _hit_flash_timer > 0.0:
		sprite.modulate = Color(2.4, 2.4, 2.4, 1.0)
	elif _state == &"throw_windup":
		var rp: float = 0.5 + 0.5 * sin(_glint_phase * 22.0)
		sprite.modulate = Color(1.0, lerpf(0.36, 0.65, rp), lerpf(0.24, 0.42, rp), 1.0)
	else:
		sprite.modulate = Color.WHITE

	if _execute_label != null:
		var show_exec: bool = is_staggered_executable()
		_execute_label.visible = show_exec
		if show_exec:
			var ep: float = 0.5 + 0.5 * sin(_glint_phase * 14.0)
			_execute_label.modulate = Color(1.0, lerpf(0.76, 0.96, ep), lerpf(0.20, 0.48, ep), 1.0)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if _state == &"stagger":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			_state = &"idle"
			posture = maxi(0, posture - 35)
			sprite.play(&"idle")
	elif _state == &"throw_windup":
		velocity.x = _knockback_vx * 0.5
		if not CombatDirector.is_visible_in_camera(self, 13.5):
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = 0.7
		else:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_spawn_canister(_throw_target_x, false)
				_state = &"throw_recover"
				_state_timer = 0.35
				sprite.play(&"throw_release" if sprite.sprite_frames.has_animation(&"throw_release") else &"throw")
	elif _state == &"throw_recover":
		velocity.x = _knockback_vx
		_state_timer -= delta
		if _state_timer <= 0.0:
			CombatDirector.release_attack_token(self)
			_state = &"idle"
			_attack_cooldown = DifficultyConfig.scale_recovery(self, 2.6)
			sprite.play(&"idle")
	else:
		_process_spacing_ai()

	sprite.flip_h = _facing < 0
	_sync_bars()
	velocity.x = CombatDirector.clamp_vx_to_edges(self, velocity.x, 0.88)
	move_and_slide()
	global_position.z = 0.0


func _process_spacing_ai() -> void:
	var sep_vx: float = CombatDirector.get_separation_push(self)
	if _player != null and is_instance_valid(_player) and _player.active_lane == 0:
		var dx: float = _player.global_position.x - global_position.x
		var dist: float = absf(dx)
		if absf(dx) > 0.12:
			_facing = 1 if dx > 0.0 else -1
		if PopIntel.has_engaged(self, _player, _facing, aggro_range):  # PoP perception: cone/hearing/LOS/memory
			var on_cam: bool = CombatDirector.is_visible_in_camera(self, 13.5)
			if not _aggro_audio_played and on_cam and _audio != null:
				_aggro_audio_played = true
				_audio.play_event(&"aggro")
			if dist >= 4.0 and dist <= 10.5 and _attack_cooldown <= 0.0 and on_cam and CombatDirector.request_attack_token(self):
				force_start_throw()
				return
			var desired_vx: float = 0.0
			if dist < MIN_RANGE_M:
				desired_vx = -signf(dx) * move_speed
			elif dist > MAX_RANGE_M:
				desired_vx = signf(dx) * move_speed
			velocity.x = desired_vx + sep_vx + _knockback_vx
			sprite.play(&"walk" if absf(velocity.x) > 0.35 else &"idle")
			return
	velocity.x = sep_vx + _knockback_vx
	sprite.play(&"idle")
