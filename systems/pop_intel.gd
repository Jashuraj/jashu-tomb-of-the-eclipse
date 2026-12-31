class_name PopIntel
extends RefCounted
## Prince of Persia (Sands of Time) intelligence + difficulty brain.
##
## Two jobs:
##  1. Campaign curve (apply_to_enemy): per-level HP/damage/speed/aggro scaling,
##     reaction time, search memory, attack-token concurrency controls. PoP
##     enemies stay fragile — pressure escalates via damage, reaction speed,
##     coordination and trap density, never via sponge HP.
##  2. Perception (has_engaged): vision cone + peripheral sense, hearing
##     (sprint / dodge / slash noise), line-of-sight occlusion against world
##     geometry and cover blockers, a reaction delay on first contact, and a
##     last-known-area search memory. Fresh engagements propagate an alert to
##     nearby allies through CombatDirector (pack behaviour).
##
## Wiring: LevelJsonApplier sets json_* metadata from data/levels/s1_lXX.json
## (aggro_range becomes designer-authoritative) then calls apply_to_enemy().
## Every ground enemy calls has_engaged() instead of a raw distance check.
## Bosses are excluded from stat scaling — data/levels/boss_difficulty_tuning.json
## owns boss tuning (pattern difficulty, not HP sponges).

## tier / hp / dmg / speed / range multipliers, reaction + memory seconds,
## simultaneous attackers, token stagger, checkpoint budget (metres).
const CURVES: Dictionary = {
	1: {"tier": "INTRO", "hp_mult": 0.80, "dmg_mult": 0.70, "speed_mult": 0.95, "range_mult": 0.95, "reaction_sec": 0.55, "memory_sec": 1.0, "max_attackers": 1, "stagger_sec": 0.60, "checkpoint_spacing_m": 48.0},
	2: {"tier": "EASY", "hp_mult": 0.85, "dmg_mult": 0.75, "speed_mult": 0.96, "range_mult": 0.96, "reaction_sec": 0.50, "memory_sec": 1.2, "max_attackers": 1, "stagger_sec": 0.55, "checkpoint_spacing_m": 48.0},
	3: {"tier": "EASY", "hp_mult": 0.90, "dmg_mult": 0.80, "speed_mult": 0.98, "range_mult": 0.98, "reaction_sec": 0.48, "memory_sec": 1.4, "max_attackers": 1, "stagger_sec": 0.50, "checkpoint_spacing_m": 46.0},
	4: {"tier": "STANDARD", "hp_mult": 0.95, "dmg_mult": 0.85, "speed_mult": 1.00, "range_mult": 1.00, "reaction_sec": 0.45, "memory_sec": 1.5, "max_attackers": 2, "stagger_sec": 0.45, "checkpoint_spacing_m": 46.0},
	5: {"tier": "STANDARD", "hp_mult": 0.95, "dmg_mult": 0.90, "speed_mult": 1.00, "range_mult": 1.00, "reaction_sec": 0.42, "memory_sec": 1.6, "max_attackers": 2, "stagger_sec": 0.45, "checkpoint_spacing_m": 44.0},
	6: {"tier": "STANDARD", "hp_mult": 1.00, "dmg_mult": 0.90, "speed_mult": 1.01, "range_mult": 1.01, "reaction_sec": 0.40, "memory_sec": 1.7, "max_attackers": 2, "stagger_sec": 0.42, "checkpoint_spacing_m": 44.0},
	7: {"tier": "HARD", "hp_mult": 1.00, "dmg_mult": 0.95, "speed_mult": 1.02, "range_mult": 1.02, "reaction_sec": 0.38, "memory_sec": 1.8, "max_attackers": 2, "stagger_sec": 0.40, "checkpoint_spacing_m": 44.0},
	8: {"tier": "HARD", "hp_mult": 1.05, "dmg_mult": 1.00, "speed_mult": 1.03, "range_mult": 1.03, "reaction_sec": 0.36, "memory_sec": 1.9, "max_attackers": 2, "stagger_sec": 0.38, "checkpoint_spacing_m": 42.0},
	9: {"tier": "HARD", "hp_mult": 1.05, "dmg_mult": 1.00, "speed_mult": 1.04, "range_mult": 1.04, "reaction_sec": 0.34, "memory_sec": 2.0, "max_attackers": 2, "stagger_sec": 0.36, "checkpoint_spacing_m": 42.0},
	10: {"tier": "HARD+", "hp_mult": 1.05, "dmg_mult": 1.05, "speed_mult": 1.05, "range_mult": 1.05, "reaction_sec": 0.32, "memory_sec": 2.1, "max_attackers": 2, "stagger_sec": 0.34, "checkpoint_spacing_m": 42.0},
	11: {"tier": "HARD+", "hp_mult": 1.10, "dmg_mult": 1.05, "speed_mult": 1.06, "range_mult": 1.06, "reaction_sec": 0.30, "memory_sec": 2.2, "max_attackers": 2, "stagger_sec": 0.32, "checkpoint_spacing_m": 42.0},
	12: {"tier": "HARD+", "hp_mult": 1.10, "dmg_mult": 1.10, "speed_mult": 1.07, "range_mult": 1.07, "reaction_sec": 0.30, "memory_sec": 2.3, "max_attackers": 2, "stagger_sec": 0.30, "checkpoint_spacing_m": 40.0},
	13: {"tier": "HARD+", "hp_mult": 1.10, "dmg_mult": 1.10, "speed_mult": 1.08, "range_mult": 1.08, "reaction_sec": 0.28, "memory_sec": 2.4, "max_attackers": 2, "stagger_sec": 0.30, "checkpoint_spacing_m": 40.0},
	14: {"tier": "ELITE", "hp_mult": 1.15, "dmg_mult": 1.15, "speed_mult": 1.08, "range_mult": 1.08, "reaction_sec": 0.26, "memory_sec": 2.5, "max_attackers": 2, "stagger_sec": 0.28, "checkpoint_spacing_m": 40.0},
	15: {"tier": "ELITE", "hp_mult": 1.15, "dmg_mult": 1.15, "speed_mult": 1.09, "range_mult": 1.09, "reaction_sec": 0.25, "memory_sec": 2.5, "max_attackers": 2, "stagger_sec": 0.26, "checkpoint_spacing_m": 40.0},
	16: {"tier": "ELITE", "hp_mult": 1.15, "dmg_mult": 1.20, "speed_mult": 1.10, "range_mult": 1.10, "reaction_sec": 0.24, "memory_sec": 2.6, "max_attackers": 2, "stagger_sec": 0.25, "checkpoint_spacing_m": 40.0},
	17: {"tier": "ELITE", "hp_mult": 1.20, "dmg_mult": 1.20, "speed_mult": 1.10, "range_mult": 1.10, "reaction_sec": 0.22, "memory_sec": 2.7, "max_attackers": 2, "stagger_sec": 0.24, "checkpoint_spacing_m": 38.0},
	18: {"tier": "ELITE+", "hp_mult": 1.20, "dmg_mult": 1.25, "speed_mult": 1.11, "range_mult": 1.11, "reaction_sec": 0.22, "memory_sec": 2.8, "max_attackers": 2, "stagger_sec": 0.22, "checkpoint_spacing_m": 38.0},
	19: {"tier": "ELITE+", "hp_mult": 1.25, "dmg_mult": 1.25, "speed_mult": 1.12, "range_mult": 1.12, "reaction_sec": 0.20, "memory_sec": 2.8, "max_attackers": 2, "stagger_sec": 0.22, "checkpoint_spacing_m": 38.0},
	20: {"tier": "FINALE", "hp_mult": 1.25, "dmg_mult": 1.30, "speed_mult": 1.12, "range_mult": 1.12, "reaction_sec": 0.20, "memory_sec": 3.0, "max_attackers": 3, "stagger_sec": 0.20, "checkpoint_spacing_m": 38.0},
}

## Per-archetype temperament. flank: nearest | behind | left | right.
## preferred_range > 0 makes CombatDirector hold a ranged standoff slot.
const ARCHETYPES: Dictionary = {
	"smuggler_melee": {"reaction_add": 0.00, "memory_add": 0.0, "peripheral_mult": 0.45, "hearing_mult": 1.0, "preferred_range": 0.0, "flank": "nearest"},
	"knife_flanker": {"reaction_add": -0.06, "memory_add": 0.2, "peripheral_mult": 0.55, "hearing_mult": 1.1, "preferred_range": 0.0, "flank": "behind"},
	"ironwing_shield": {"reaction_add": 0.10, "memory_add": 0.2, "peripheral_mult": 0.40, "hearing_mult": 0.9, "preferred_range": 0.0, "flank": "nearest"},
	"breacher_shotgun": {"reaction_add": 0.05, "memory_add": 0.0, "peripheral_mult": 0.50, "hearing_mult": 1.0, "preferred_range": 5.5, "flank": "nearest"},
	"saboteur_grenadier": {"reaction_add": 0.05, "memory_add": 0.3, "peripheral_mult": 0.50, "hearing_mult": 1.0, "preferred_range": 7.0, "flank": "nearest"},
	"ironwing_rifle": {"reaction_add": 0.18, "memory_add": 0.0, "peripheral_mult": 0.35, "hearing_mult": 0.8, "preferred_range": 0.0, "flank": "nearest"},
	"cultist_brute": {"reaction_add": 0.12, "memory_add": 0.7, "peripheral_mult": 0.45, "hearing_mult": 1.0, "preferred_range": 0.0, "flank": "nearest"},
	"scarab_swarm": {"reaction_add": -0.08, "memory_add": -0.2, "peripheral_mult": 0.80, "hearing_mult": 1.5, "preferred_range": 0.0, "flank": "nearest"},
	"mummy_enemy": {"reaction_add": 0.20, "memory_add": 0.4, "peripheral_mult": 0.40, "hearing_mult": 0.9, "preferred_range": 0.0, "flank": "nearest"},
}

## Perception memory per enemy instance id:
## {seen_at: float, react: float, last_call: float} in wall-clock seconds.
static var _sight_state: Dictionary = {}


static func curve_for(level_num: int) -> Dictionary:
	var lvl: int = clampi(level_num, 1, 20)
	var c: Dictionary = CURVES.get(lvl, CURVES[10]) as Dictionary
	return c.duplicate()


static func level_checkpoint_spacing(level_num: int) -> float:
	return float(curve_for(level_num).get("checkpoint_spacing_m", 42.0))


static func intel_for(archetype: String, level_num: int, overrides: Dictionary = {}) -> Dictionary:
	var curve: Dictionary = curve_for(level_num)
	var arch: Dictionary = (ARCHETYPES.get(archetype, {}) as Dictionary).duplicate()
	var out: Dictionary = {
		"reaction_sec": clampf(float(curve.get("reaction_sec", 0.35)) + float(arch.get("reaction_add", 0.0)), 0.08, 1.2),
		"memory_sec": clampf(float(curve.get("memory_sec", 1.6)) + float(arch.get("memory_add", 0.0)), 0.4, 4.0),
		"peripheral_mult": float(arch.get("peripheral_mult", 0.45)),
		"hearing_mult": float(arch.get("hearing_mult", 1.0)),
		"preferred_range": float(arch.get("preferred_range", 0.0)),
		"flank": str(arch.get("flank", "nearest")),
		"perception_mult": 1.0,
		"tier": str(curve.get("tier", "STANDARD")),
		"max_attackers": int(curve.get("max_attackers", 2)),
		"stagger_sec": float(curve.get("stagger_sec", 0.45)),
	}
	for k: Variant in overrides.keys():
		out[k] = overrides[k]
	if not ["nearest", "behind", "left", "right"].has(str(out.get("flank", "nearest"))):
		out["flank"] = "nearest"
	out["reaction_sec"] = clampf(float(out.get("reaction_sec", 0.35)), 0.05, 1.2)
	out["memory_sec"] = clampf(float(out.get("memory_sec", 1.6)), 0.3, 4.0)
	out["perception_mult"] = clampf(float(out.get("perception_mult", 1.0)), 0.4, 1.6)
	return out


## Applies the campaign curve + archetype temperament + JSON intel overrides.
## Stat scaling happens exactly once, from post-DifficultyConfig values, so the
## player-selected EASY/MEDIUM/HARD profile and the PoP level curve stack
## multiplicatively without compounding on reapply.
static func apply_to_enemy(enemy: Node, archetype: String, level_num: int, overrides: Dictionary = {}) -> Dictionary:
	if enemy == null or not is_instance_valid(enemy):
		return intel_for(archetype, level_num, overrides)
	if bool(enemy.get_meta(&"pop_intel_applied", false)):
		return (enemy.get_meta(&"pop_intel", {}) as Dictionary).duplicate()
	var out: Dictionary = intel_for(archetype, level_num, overrides)
	enemy.set_meta(&"pop_intel", out.duplicate(true))
	enemy.set_meta(&"pop_intel_applied", true)
	if archetype.begins_with("boss_"):
		return out
	var curve: Dictionary = curve_for(level_num)
	# HP: preserve current ratio so partial damage is never healed by tuning.
	var hp_mult: float = float(curve.get("hp_mult", 1.0))
	if "max_hp" in enemy and not is_equal_approx(hp_mult, 1.0):
		var prev_max: int = maxi(1, int(enemy.get("max_hp")))
		var new_max: int = maxi(1, int(roundf(float(prev_max) * hp_mult)))
		enemy.set("max_hp", new_max)
		if "hp" in enemy:
			var cur_hp: int = int(enemy.get("hp"))
			if cur_hp >= prev_max:
				enemy.set("hp", new_max)
			else:
				var ratio: float = clampf(float(cur_hp) / float(prev_max), 0.0, 1.0)
				enemy.set("hp", maxi(1, int(roundf(float(new_max) * ratio))))
	# Damage: every damage export every archetype actually uses.
	var dmg_mult: float = float(curve.get("dmg_mult", 1.0))
	for prop_name: String in [&"attack_damage", &"_attack_damage", &"shot_damage", &"blast_damage"]:
		if prop_name in enemy:
			enemy.set(prop_name, maxi(1, int(roundf(float(int(enemy.get(prop_name))) * dmg_mult))))
	if "move_speed" in enemy:
		var spd_mult: float = clampf(float(curve.get("speed_mult", 1.0)), 0.8, 1.25)
		enemy.set("move_speed", snappedf(float(enemy.get("move_speed")) * spd_mult, 0.01))
	# Aggro range: JSON-authored value is authoritative, then curve growth.
	var base_range: float = -1.0
	if enemy.has_meta(&"json_aggro_range"):
		base_range = float(enemy.get_meta(&"json_aggro_range"))
	elif "aggro_range" in enemy:
		base_range = float(enemy.get("aggro_range"))
	if base_range > 0.0 and "aggro_range" in enemy:
		enemy.set("aggro_range", snappedf(base_range * float(curve.get("range_mult", 1.0)), 0.01))
	# Patrol: centre on the JSON span so teleported guards patrol their
	# redesigned beat instead of their script-authored spawn point.
	if enemy.has_meta(&"json_patrol"):
		var span: Vector2 = enemy.get_meta(&"json_patrol") as Vector2
		var centre: float = (span.x + span.y) * 0.5
		var half: float = clampf((span.y - span.x) * 0.5 * 0.92, 1.0, 7.0)
		if "_spawn_x" in enemy:
			enemy.set("_spawn_x", centre)
		if "patrol_half_width" in enemy:
			enemy.set("patrol_half_width", half)
	if enemy.has_meta(&"json_facing") and "_facing" in enemy:
		enemy.set("_facing", int(enemy.get_meta(&"json_facing")))
	if enemy.has_method(&"_sync_bars"):
		enemy.call(&"_sync_bars")
	return out


## Perception gate replacing raw `dist <= aggro_range` checks.
## base_range must be the enemy's (already curve-scaled) aggro_range export.
static func has_engaged(enemy: Node3D, player: Node3D, facing: int, base_range: float) -> bool:
	if enemy == null or player == null or not is_instance_valid(enemy) or not is_instance_valid(player):
		return false
	if not enemy.has_meta(&"pop_intel"):
		return _raw_in_range(enemy, player, base_range)
	var intel: Dictionary = enemy.get_meta(&"pop_intel") as Dictionary
	var now: float = float(Time.get_ticks_msec()) * 0.001
	var eid: int = enemy.get_instance_id()
	var st: Dictionary = _sight_state.get(eid, {}) as Dictionary
	if st.is_empty():
		st = {"seen_at": -100.0, "react": 0.0, "last_call": now}
	var dt: float = clampf(now - float(st.get("last_call", now)), 0.0, 0.1)
	st["last_call"] = now
	var dx: float = player.global_position.x - enemy.global_position.x
	var dy: float = player.global_position.y - enemy.global_position.y
	var dist: float = Vector2(dx, dy).length()
	var eff_range: float = base_range * float(intel.get("perception_mult", 1.0))
	var memory_sec: float = float(intel.get("memory_sec", 1.6))
	var alerted: bool = enemy.has_meta(&"pop_alert_until") and now <= float(enemy.get_meta(&"pop_alert_until"))
	var memory_active: bool = alerted or (now - float(st.get("seen_at", -100.0))) <= memory_sec
	# --- senses: facing cone, peripheral proximity, hearing ---
	var facing_sign: float = 1.0 if facing >= 0 else -1.0
	var ahead: bool = dx * facing_sign >= -0.30
	var peripheral_range: float = minf(eff_range * float(intel.get("peripheral_mult", 0.45)), 3.4)
	var hearing_range: float = eff_range * 0.62 * float(intel.get("hearing_mult", 1.0))
	var noisy: bool = _is_player_noisy(player)
	var can_sense: bool = dist <= eff_range and (ahead or dist <= peripheral_range or (noisy and dist <= hearing_range))
	if can_sense and not _los_blocked(enemy, player, dist):
		if not memory_active:
			# Fresh contact: the guard needs reaction time before fully engaging.
			var react: float = float(st.get("react", 0.0)) + dt
			st["react"] = react
			_sight_state[eid] = st
			if react < float(intel.get("reaction_sec", 0.35)):
				return false
			st["react"] = 0.0
			st["seen_at"] = now
			_sight_state[eid] = st
			_propagate_alert(enemy)
			return true
		st["seen_at"] = now
		_sight_state[eid] = st
		return true
	# --- search memory: keep hunting the last known area briefly ---
	if memory_active and dist <= eff_range * 1.45:
		_sight_state[eid] = st
		return true
	st["react"] = 0.0
	_sight_state[eid] = st
	return false


static func _raw_in_range(enemy: Node3D, player: Node3D, base_range: float) -> bool:
	var dx: float = player.global_position.x - enemy.global_position.x
	var dy: float = player.global_position.y - enemy.global_position.y
	return Vector2(dx, dy).length() <= base_range


static func _is_player_noisy(player: Node3D) -> bool:
	var body: CharacterBody3D = player as CharacterBody3D
	if body != null and Vector2(body.velocity.x, body.velocity.y).length() > 6.6:
		return true
	if "current_state" in player:
		var s: String = str(player.get("current_state"))
		if s == "dodge" or s == "shoot_aim" or s.begins_with("slash_"):
			return true
	return false


## Same-lane line of sight against world geometry (mask 1) plus dedicated
## cover blockers (layer 8, used for L16 stelae). Cross-lane targets use the
## elevated back-lane sightline and are never LOS-checked.
static func _los_blocked(enemy: Node3D, player: Node3D, dist: float) -> bool:
	if dist <= 2.6:
		return false
	if absf(player.global_position.z - enemy.global_position.z) > 1.4:
		return false
	if not enemy.is_inside_tree():
		return false
	var space: PhysicsDirectSpaceState3D = enemy.get_world_3d().direct_space_state
	if space == null:
		return false
	var from: Vector3 = enemy.global_position + Vector3(0.0, 1.35, 0.0)
	var to: Vector3 = player.global_position + Vector3(0.0, 1.05, 0.0)
	var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, 9)
	q.exclude = [enemy.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return false
	var hit_pos: Vector3 = hit.get("position", to) as Vector3
	return from.distance_to(hit_pos) < from.distance_to(to) - 0.45


static func _propagate_alert(source: Node3D) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	var cd: Node = tree.root.get_node_or_null("CombatDirector")
	if cd != null and cd.has_method("propagate_alert"):
		cd.call("propagate_alert", source)


## Drops perception state for freed enemies and stale contacts. Called
## once per second from CombatDirector's physics tick.
static func prune_stale() -> void:
	if _sight_state.is_empty():
		return
	var now: float = float(Time.get_ticks_msec()) * 0.001
	var dead: Array = []
	var keys: Array = _sight_state.keys()
	for k: Variant in keys:
		var obj: Object = instance_from_id(int(k))
		var st: Dictionary = _sight_state[k] as Dictionary
		if obj == null or not is_instance_valid(obj) or now - float(st.get("last_call", now)) > 12.0:
			dead.append(k)
	for k: Variant in dead:
		_sight_state.erase(k)
