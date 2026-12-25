class_name DifficultyConfig
extends RefCounted
## Single source of truth for campaign difficulty presets (EASY / MEDIUM / HARD).
## Captures each entity's unscaled base stats once so multipliers never compound.

const DEFAULT_ID: String = "medium"
const DIFFICULTY_IDS: Array[String] = ["easy", "medium", "hard"]

const PROFILES: Dictionary = {
	"easy": {
		"id": "easy",
		"label": "EASY",
		"short_desc": "Forgiving combat, gentler foes, slower recovery, and +25% drops.",
		"enemy_hp_mult": 0.75,
		"enemy_damage_mult": 0.70,
		"detection_mult": 0.85,
		"attack_recovery_mult": 1.25,
		"resource_drop_mult": 1.25,
	},
	"medium": {
		"id": "medium",
		"label": "MEDIUM",
		"short_desc": "Balanced action-adventure challenge tuned as the default experience.",
		"enemy_hp_mult": 1.00,
		"enemy_damage_mult": 1.00,
		"detection_mult": 1.00,
		"attack_recovery_mult": 1.00,
		"resource_drop_mult": 1.00,
	},
	"hard": {
		"id": "hard",
		"label": "HARD",
		"short_desc": "Tougher foes, +35% damage, faster recovery, wider detection, scarcer drops.",
		"enemy_hp_mult": 1.25,
		"enemy_damage_mult": 1.35,
		"detection_mult": 1.15,
		"attack_recovery_mult": 0.85,
		"resource_drop_mult": 0.80,
	},
}


static func normalize_id(diff_id: String) -> String:
	var clean: String = diff_id.strip_edges().to_lower()
	return clean if PROFILES.has(clean) else DEFAULT_ID


static func get_current_id() -> String:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		var sm: Node = tree.root.get_node_or_null("SaveManager")
		if sm != null and sm.has_method(&"get_difficulty"):
			return normalize_id(str(sm.call(&"get_difficulty")))
	return DEFAULT_ID


static func get_profile(diff_id: String = "") -> Dictionary:
	var eff: String = get_current_id() if diff_id.is_empty() else normalize_id(diff_id)
	return (PROFILES[eff] as Dictionary).duplicate()


static func get_label(diff_id: String = "") -> String:
	return str(get_profile(diff_id).get("label", "MEDIUM"))


static func get_description(diff_id: String = "") -> String:
	return str(get_profile(diff_id).get("short_desc", ""))


static func get_enemy_hp_mult(diff_id: String = "") -> float:
	return float(get_profile(diff_id).get("enemy_hp_mult", 1.0))


static func get_enemy_damage_mult(diff_id: String = "") -> float:
	return float(get_profile(diff_id).get("enemy_damage_mult", 1.0))


static func get_detection_mult(diff_id: String = "") -> float:
	return float(get_profile(diff_id).get("detection_mult", 1.0))


static func get_attack_recovery_mult(diff_id: String = "") -> float:
	return float(get_profile(diff_id).get("attack_recovery_mult", 1.0))


static func get_resource_drop_mult(diff_id: String = "") -> float:
	return float(get_profile(diff_id).get("resource_drop_mult", 1.0))


static func scale_int(base_val: int, mult: float) -> int:
	if base_val <= 0:
		return 0
	return maxi(1, int(roundf(float(base_val) * mult)))


static func scale_recovery(enemy: Node, base_sec: float) -> float:
	if enemy != null and enemy.has_meta(&"_diff_recovery_mult"):
		return maxf(0.10, base_sec * float(enemy.get_meta(&"_diff_recovery_mult")))
	return maxf(0.10, base_sec * get_attack_recovery_mult())


static func apply_to_enemy(enemy: Node, diff_id: String = "") -> void:
	if enemy == null or not is_instance_valid(enemy):
		return
	var eff: String = get_current_id() if diff_id.is_empty() else normalize_id(diff_id)
	var prof: Dictionary = get_profile(eff)
	var base: Dictionary = {}
	if enemy.has_meta(&"_diff_base_stats"):
		base = enemy.get_meta(&"_diff_base_stats") as Dictionary
	else:
		if "max_hp" in enemy:
			base["max_hp"] = int(enemy.get("max_hp"))
		if "attack_damage" in enemy:
			base["attack_damage"] = int(enemy.get("attack_damage"))
		if "_attack_damage" in enemy:
			base["_attack_damage"] = int(enemy.get("_attack_damage"))
		if "blast_damage" in enemy:
			base["blast_damage"] = int(enemy.get("blast_damage"))
		if "aggro_range" in enemy:
			base["aggro_range"] = float(enemy.get("aggro_range"))
		if "fire_cooldown_sec" in enemy:
			base["fire_cooldown_sec"] = float(enemy.get("fire_cooldown_sec"))
		if "gold_drop" in enemy:
			base["gold_drop"] = int(enemy.get("gold_drop"))
		if "ammo_drop" in enemy:
			base["ammo_drop"] = int(enemy.get("ammo_drop"))
		enemy.set_meta(&"_diff_base_stats", base)

	var hp_mult: float = float(prof["enemy_hp_mult"])
	var dmg_mult: float = float(prof["enemy_damage_mult"])
	var det_mult: float = float(prof["detection_mult"])
	var rec_mult: float = float(prof["attack_recovery_mult"])
	var drop_mult: float = float(prof["resource_drop_mult"])

	if base.has("max_hp"):
		var prev_max: int = maxi(1, int(enemy.get("max_hp")))
		var new_max: int = scale_int(int(base["max_hp"]), hp_mult)
		enemy.set("max_hp", new_max)
		if "hp" in enemy:
			var cur_hp: int = int(enemy.get("hp"))
			if cur_hp >= prev_max or not enemy.has_meta(&"_diff_applied_id"):
				enemy.set("hp", new_max)
			else:
				var ratio: float = clampf(float(cur_hp) / float(prev_max), 0.0, 1.0)
				enemy.set("hp", maxi(1, int(roundf(float(new_max) * ratio))))

	if base.has("attack_damage"):
		enemy.set("attack_damage", scale_int(int(base["attack_damage"]), dmg_mult))
	if base.has("_attack_damage"):
		enemy.set("_attack_damage", scale_int(int(base["_attack_damage"]), dmg_mult))
	if base.has("blast_damage"):
		enemy.set("blast_damage", scale_int(int(base["blast_damage"]), dmg_mult))
	if base.has("aggro_range"):
		enemy.set("aggro_range", snappedf(float(base["aggro_range"]) * det_mult, 0.01))
	if base.has("fire_cooldown_sec"):
		enemy.set("fire_cooldown_sec", snappedf(maxf(0.25, float(base["fire_cooldown_sec"]) * rec_mult), 0.01))
	if base.has("gold_drop"):
		enemy.set("gold_drop", scale_int(int(base["gold_drop"]), drop_mult))
	if base.has("ammo_drop"):
		enemy.set("ammo_drop", scale_int(int(base["ammo_drop"]), drop_mult))

	enemy.set_meta(&"_diff_recovery_mult", rec_mult)
	enemy.set_meta(&"_diff_applied_id", eff)
	if enemy.has_method(&"_sync_bars"):
		enemy.call(&"_sync_bars")


static func apply_to_chest(chest: Node, diff_id: String = "") -> void:
	if chest == null or not is_instance_valid(chest):
		return
	var eff: String = get_current_id() if diff_id.is_empty() else normalize_id(diff_id)
	var drop_mult: float = get_resource_drop_mult(eff)
	var base: Dictionary = {}
	if chest.has_meta(&"_diff_base_chest"):
		base = chest.get_meta(&"_diff_base_chest") as Dictionary
	else:
		if "gold_reward" in chest:
			base["gold_reward"] = int(chest.get("gold_reward"))
		if "ammo_reward" in chest:
			base["ammo_reward"] = int(chest.get("ammo_reward"))
		chest.set_meta(&"_diff_base_chest", base)
	if base.has("gold_reward"):
		chest.set("gold_reward", scale_int(int(base["gold_reward"]), drop_mult))
	if base.has("ammo_reward"):
		chest.set("ammo_reward", scale_int(int(base["ammo_reward"]), drop_mult))
	chest.set_meta(&"_diff_applied_id", eff)
