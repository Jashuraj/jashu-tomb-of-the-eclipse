extends Node
## Stub 4-slot Cold-Weld weapon crafting database (Step 1 stub).

signal gun_build_changed(build: Dictionary)

var equipped_build: Dictionary = {
	"frame": &"compact_pistol",
	"core": &"powder_bullet",
	"barrel": &"standard",
	"relic_weld": &"none",
}


func get_equipped_build() -> Dictionary:
	return equipped_build.duplicate()


func set_slot_part(slot: String, part_id: StringName) -> void:
	if not equipped_build.has(slot):
		push_warning("CraftingDB: invalid slot '%s'" % [slot])
		return
	equipped_build[slot] = part_id
	gun_build_changed.emit(get_equipped_build())
