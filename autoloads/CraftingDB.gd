extends Node
## 4-slot Cold-Weld crafting database + Blueprint v2.0 Expedition Upgrade Tracks (D11/D12).
## Uses ONE canonical currency: SaveManager.expedition_coins (synced with player.gold).

signal gun_build_changed(build: Dictionary)
signal weld_completed(part_id: StringName, weapon_name: String)
signal upgrade_purchased(track_id: String, new_tier: int)

const RECIPES: Dictionary = {
	&"air_dart_core": {
		"slot": "core",
		"label": "Air-Dart Core",
		"cost": 100,
		"desc": "Quiet tomb dart core. Preserves reserve ammo.",
	},
	&"sky_iron_bayonet": {
		"slot": "relic_weld",
		"label": "Sky-Iron Bayonet",
		"cost": 150,
		"desc": "Permanent bare-steel weld boosting close strikes.",
	},
	&"extended_barrel": {
		"slot": "barrel",
		"label": "Extended Barrel",
		"cost": 120,
		"desc": "Long-sight rifled tube for Layer 2 snipers.",
	},
}

## Proposed Blueprint v2.0 upgrade tracks (3 tiers each, optional, earned-only).
const UPGRADE_TRACKS: Dictionary = {
	"vitality": {
		"label": "VITALITY",
		"costs": [110, 220, 360],
		"descs": ["+15 Max HP (115)", "+30 Max HP (130)", "+50 Max HP (150)"],
		"hp_bonus": [15, 30, 50],
	},
	"combat_training": {
		"label": "COMBAT TRAINING",
		"costs": [120, 240, 380],
		"descs": ["+2 Slash Damage", "+4 Slash Damage", "+6 Slash Damage, faster swing"],
		"slash_bonus": [2, 4, 6],
	},
	"sidearm_handling": {
		"label": "SIDEARM HANDLING",
		"costs": [110, 230, 360],
		"descs": ["+2 Mag / +6 Reserve", "+4 Mag / +12 Res / Faster Reload", "+6 Mag / +18 Res / Quick Reload"],
		"mag_bonus": [2, 4, 6],
		"reserve_bonus": [6, 12, 18],
		"reload_cut": [0.0, 0.15, 0.28],
	},
	"explorers_grip": {
		"label": "EXPLORER'S GRIP",
		"costs": [90, 190, 310],
		"descs": ["+15% Chain Grab / +0.03s Coyote", "+25% Grab / +10% Climb Speed", "+35% Grab / +18% Climb Speed"],
		"coyote_bonus": [0.03, 0.05, 0.07],
		"grab_mult": [1.15, 1.25, 1.35],
		"climb_mult": [1.0, 1.10, 1.18],
	},
}

const SUPPLY_AMMO_COST: int = 50
const SUPPLY_MEDKIT_COST: int = 60

var equipped_build: Dictionary = {
	"frame": &"compact_pistol",
	"core": &"powder_bullet",
	"barrel": &"standard",
	"relic_weld": &"none",
}
var cold_welded_bonds: Array[StringName] = []


func _ready() -> void:
	_sync_from_save()


func _sync_from_save() -> void:
	cold_welded_bonds.clear()
	for b: Variant in SaveManager.get_welded_bonds():
		cold_welded_bonds.append(StringName(str(b)))
	var saved_build: Variant = SaveManager.current_data.get("equipped_gun_build", {})
	if typeof(saved_build) == TYPE_DICTIONARY:
		for k: Variant in equipped_build.keys():
			if (saved_build as Dictionary).has(k):
				equipped_build[k] = StringName(str((saved_build as Dictionary)[k]))


func get_equipped_build() -> Dictionary:
	return equipped_build.duplicate()


func reset_run_defaults() -> void:
	equipped_build = {
		"frame": &"compact_pistol",
		"core": &"powder_bullet",
		"barrel": &"standard",
		"relic_weld": &"none",
	}
	cold_welded_bonds.clear()
	gun_build_changed.emit(get_equipped_build())


func is_part_welded(part_id: StringName) -> bool:
	if cold_welded_bonds.has(part_id):
		return true
	return SaveManager.get_welded_bonds().has(str(part_id))


func set_slot_part(slot: String, part_id: StringName) -> void:
	if not equipped_build.has(slot):
		push_warning("CraftingDB: invalid slot '%s'" % [slot])
		return
	equipped_build[slot] = part_id
	var saved: Dictionary = SaveManager.current_data.get("equipped_gun_build", {})
	saved[slot] = str(part_id)
	SaveManager.current_data["equipped_gun_build"] = saved
	gun_build_changed.emit(get_equipped_build())


func weld_part(part_id: StringName, player: JashuPlayer) -> bool:
	if player == null or not RECIPES.has(part_id):
		return false
	if is_part_welded(part_id):
		return false
	var recipe: Dictionary = RECIPES[part_id]
	var cost: int = int(recipe["cost"])
	if player.gold < cost:
		return false
	player.add_gold(-cost)
	cold_welded_bonds.append(part_id)
	set_slot_part(str(recipe["slot"]), part_id)
	SaveManager.add_welded_bond(str(part_id))
	AudioManager.play_sfx(&"sword_parry_clang", 0.05, -2.0)
	weld_completed.emit(part_id, get_weapon_display_name())
	return true


func get_upgrade_tier(track_id: String) -> int:
	return SaveManager.get_upgrade_tier(track_id)


func get_next_upgrade_cost(track_id: String) -> int:
	if not UPGRADE_TRACKS.has(track_id):
		return -1
	var tier: int = get_upgrade_tier(track_id)
	var costs: Array = UPGRADE_TRACKS[track_id]["costs"]
	return int(costs[tier]) if tier < costs.size() else -1


func purchase_upgrade(track_id: String, player: JashuPlayer = null) -> bool:
	if not UPGRADE_TRACKS.has(track_id):
		return false
	var cur: int = get_upgrade_tier(track_id)
	if cur >= 3:
		return false
	var cost: int = get_next_upgrade_cost(track_id)
	if SaveManager.get_coins() < cost:
		return false
	SaveManager.add_coins(-cost, SaveManager.DEFAULT_SLOT_PATH, false)
	SaveManager.set_upgrade_tier(track_id, cur + 1)
	if player != null and is_instance_valid(player):
		apply_upgrades_to_player(player)
	AudioManager.play_sfx(&"coin_pickup", 0.04, -2.0)
	upgrade_purchased.emit(track_id, cur + 1)
	return true


func get_grip_grab_multiplier() -> float:
	var t: int = get_upgrade_tier("explorers_grip")
	if t <= 0:
		return 1.0
	return float(UPGRADE_TRACKS["explorers_grip"]["grab_mult"][t - 1])


func get_grip_climb_multiplier() -> float:
	var t: int = get_upgrade_tier("explorers_grip")
	if t <= 0:
		return 1.0
	return float(UPGRADE_TRACKS["explorers_grip"]["climb_mult"][t - 1])


func apply_upgrades_to_player(player: JashuPlayer) -> void:
	if player == null or player.tuning == null:
		return
	# Always derive from the base TuningConfig resource so upgrades never compound!
	var base: TuningConfig = load("res://resources/tuning_config.tres") as TuningConfig
	if base == null:
		return
	var cfg: TuningConfig = base.duplicate() as TuningConfig
	var vt: int = get_upgrade_tier("vitality")
	if vt > 0:
		cfg.max_hp = base.max_hp + int(UPGRADE_TRACKS["vitality"]["hp_bonus"][vt - 1])
	var ct: int = get_upgrade_tier("combat_training")
	if ct > 0:
		var sb: int = int(UPGRADE_TRACKS["combat_training"]["slash_bonus"][ct - 1])
		cfg.slash_damage_1 = base.slash_damage_1 + sb
		cfg.slash_damage_2 = base.slash_damage_2 + sb
		cfg.slash_damage_3 = base.slash_damage_3 + sb
		if ct >= 3:
			cfg.slash_duration = base.slash_duration * 0.88
	var st: int = get_upgrade_tier("sidearm_handling")
	if st > 0:
		cfg.pistol_mag_size = base.pistol_mag_size + int(UPGRADE_TRACKS["sidearm_handling"]["mag_bonus"][st - 1])
		cfg.pistol_max_reserve = base.pistol_max_reserve + int(UPGRADE_TRACKS["sidearm_handling"]["reserve_bonus"][st - 1])
		cfg.pistol_reload_duration = maxf(0.55, base.pistol_reload_duration - float(UPGRADE_TRACKS["sidearm_handling"]["reload_cut"][st - 1]))
	var gt: int = get_upgrade_tier("explorers_grip")
	if gt > 0:
		cfg.coyote_time = base.coyote_time + float(UPGRADE_TRACKS["explorers_grip"]["coyote_bonus"][gt - 1])

	player.tuning = cfg
	player.max_hp = cfg.max_hp
	player.hp = mini(player.hp, player.max_hp)
	player.ammo_mag = mini(maxi(player.ammo_mag, cfg.pistol_mag_size), cfg.pistol_mag_size)
	player.health_changed.emit(player.hp, player.max_hp)


func buy_camp_supply(kind: StringName, player: JashuPlayer) -> bool:
	if player == null:
		return false
	if kind == &"ammo":
		if player.gold < SUPPLY_AMMO_COST:
			return false
		player.add_gold(-SUPPLY_AMMO_COST)
		player.add_ammo(12)
		AudioManager.play_sfx(&"pistol_reload", 0.04, -3.0)
		return true
	if kind == &"medkit":
		if player.gold < SUPPLY_MEDKIT_COST:
			return false
		player.add_gold(-SUPPLY_MEDKIT_COST)
		player.heal(50)
		AudioManager.play_sfx(&"gold_pickup", 0.05, -3.0)
		return true
	return false


func get_weapon_display_name() -> String:
	var has_dart: bool = equipped_build.get("core") == &"air_dart_core"
	var has_bayonet: bool = equipped_build.get("relic_weld") == &"sky_iron_bayonet"
	if has_dart and has_bayonet:
		return "AIR-DART + SKY-IRON BAYONET"
	if has_dart:
		return "AIR-DART PISTOL"
	if has_bayonet:
		return "SKY-IRON BAYONET PISTOL"
	return "CRAFTED PISTOL"
