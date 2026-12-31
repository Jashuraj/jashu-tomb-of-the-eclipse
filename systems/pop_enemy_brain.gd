class_name PopEnemyBrain
extends Node
## Prince of Persia style tactics layered on top of each regular enemy's own state machine:
## pack alert + pursuit memory, raised guard with instant riposte, backstep evasion,
## delayed-strike feints and aggression that ramps with campaign level.
## Bosses are excluded; they keep their authored patterns.

const SIGHT_DY: float = 3.0
const SHOUT_RADIUS: float = 16.0
const BUSY_STATES: Array[StringName] = [&"windup", &"hit", &"stagger", &"death"]

var enemy: CharacterBody3D = null
var tier: float = 0.0
var alerted_time: float = 0.0
var _base_aggro: float = -1.0
var _guard_cd: float = 0.0
var _evade_cd: float = 0.0
var _memory: float = 0.0
var _last_state: StringName = &""
var _player_was_slashing: bool = false
var _rng := RandomNumberGenerator.new()


static func attach(target: Node3D) -> void:
	if not (target is CharacterBody3D) or target.has_node(^"PopBrain"):
		return
	var script: Script = target.get_script() as Script
	if script == null or script.resource_path.get_file().begins_with("boss_"):
		return
	var brain := PopEnemyBrain.new()
	brain.name = "PopBrain"
	brain.enemy = target as CharacterBody3D
	target.add_child.call_deferred(brain)


static func tier_for_level(level: int) -> float:
	return clampf(float(level - 2) / 14.0, 0.0, 1.0)


func _ready() -> void:
	process_physics_priority = 10
	tier = tier_for_level(GameManager.current_level)
	_rng.seed = hash(enemy.name) + GameManager.current_level


## Called by the player's sword before damage. True means the blade was stopped.
func try_guard(attacker_x: float) -> bool:
	if tier <= 0.0 or _guard_cd > 0.0 or alerted_time < 0.6 or not _can_duel():
		return false
	if (&"_state" in enemy) and BUSY_STATES.has(enemy.get(&"_state")):
		return false
	# A blow from behind always lands: rolling past a guard stays rewarding.
	if &"_facing" in enemy and (attacker_x - enemy.global_position.x) * float(enemy.get(&"_facing")) < 0.0:
		return false
	_guard_cd = lerpf(3.4, 1.5, tier)
	# Riposte: the parry turns straight into a counter-attack.
	if &"_attack_cooldown" in enemy:
		enemy.set(&"_attack_cooldown", minf(float(enemy.get(&"_attack_cooldown")), lerpf(0.45, 0.15, tier)))
	AudioManager.play_sfx(&"sword_parry_clang", 0.12, -5.0)
	return true


func _can_duel() -> bool:
	return enemy is SmugglerMelee or enemy is KnifeFlanker or enemy is MummyEnemy


func on_ally_alert() -> void:
	_memory = 8.0


func _physics_process(delta: float) -> void:
	if enemy == null or not is_instance_valid(enemy) or bool(enemy.get(&"is_dead")):
		return
	_guard_cd = maxf(0.0, _guard_cd - delta)
	_evade_cd = maxf(0.0, _evade_cd - delta)
	_memory = maxf(0.0, _memory - delta)
	if _base_aggro < 0.0 and &"aggro_range" in enemy:
		_base_aggro = float(enemy.get(&"aggro_range"))

	var player: JashuPlayer = get_tree().get_first_node_in_group(&"player") as JashuPlayer
	if player == null or _base_aggro < 0.0:
		return
	var dx: float = player.global_position.x - enemy.global_position.x
	var sees: bool = (player.active_lane == 0 and absf(dx) <= float(enemy.get(&"aggro_range"))
		and absf(player.global_position.y - enemy.global_position.y) <= SIGHT_DY)
	if sees:
		if alerted_time <= 0.0:
			_shout()
		alerted_time += delta
		_memory = 5.0
	elif _memory <= 0.0:
		alerted_time = 0.0
	# Once provoked, guards hunt further than they can first spot.
	enemy.set(&"aggro_range", _base_aggro * (1.0 + 0.45 * tier) if _memory > 0.0 else _base_aggro)

	var state: StringName = enemy.get(&"_state") if &"_state" in enemy else &""
	if sees and &"_attack_cooldown" in enemy and not BUSY_STATES.has(state):
		var wounded: bool = float(enemy.get(&"hp")) < float(enemy.get(&"max_hp")) * 0.35
		var extra: float = delta * (0.55 * tier + (0.35 if wounded else 0.0))
		enemy.set(&"_attack_cooldown", maxf(0.0, float(enemy.get(&"_attack_cooldown")) - extra))

	# Feint: vary the strike timing so parries cannot be memorised.
	if state == &"windup" and _last_state != &"windup" and alerted_time > 0.6 and &"_state_timer" in enemy:
		enemy.set(&"_state_timer", float(enemy.get(&"_state_timer")) + _rng.randf_range(0.0, 0.18) * tier)
	_last_state = state

	var slashing: bool = player.get(&"_slash_timer") > 0.0
	if (slashing and not _player_was_slashing and tier >= 0.25 and _evade_cd <= 0.0 and sees and _can_duel()
			and absf(dx) < 3.0 and absf(dx) > 1.9 and not BUSY_STATES.has(state) and &"_knockback_vx" in enemy):
		# Backstep out of reach (the enemy's own edge clamp keeps it on the platform).
		enemy.set(&"_knockback_vx", -signf(dx) * lerpf(4.0, 6.0, tier))
		_evade_cd = lerpf(4.0, 2.0, tier)
	_player_was_slashing = slashing


func _shout() -> void:
	for other: Node in get_tree().get_nodes_in_group(&"enemy"):
		if other == enemy or not (other is Node3D):
			continue
		if (other as Node3D).global_position.distance_to(enemy.global_position) > SHOUT_RADIUS:
			continue
		var brain: PopEnemyBrain = other.get_node_or_null(^"PopBrain") as PopEnemyBrain
		if brain != null:
			brain.on_ally_alert()
