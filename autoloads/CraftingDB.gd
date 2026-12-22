extends Node
## 4-slot Cold-Weld weapon crafting database and camp supply economy (GDD Section 4.4).

signal gun_build_changed(build: Dictionary)
signal weld_completed(part_id: StringName, weapon_name: String)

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

const SUPPLY_AMMO_COST: int = 50
const SUPPLY_MEDKIT_COST: int = 60

var equipped_build: Dictionary = {
	"frame": &"compact_pistol",
	"core": &"powder_bullet",
	"barrel": &"standard",
	"relic_weld": &"none",
}
var cold_welded_bonds: Array[StringName] = []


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
	return cold_welded_bonds.has(part_id)


func set_slot_part(slot: String, part_id: StringName) -> void:
	if not equipped_build.has(slot):
		push_warning("CraftingDB: invalid slot '%s'" % [slot])
		return
	equipped_build[slot] = part_id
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
	AudioManager.play_sfx(&"sword_parry_clang", 0.05, -2.0)
	weld_completed.emit(part_id, get_weapon_display_name())
	return true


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
