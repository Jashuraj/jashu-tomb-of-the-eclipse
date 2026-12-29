class_name D08Guard
extends RefCounted
## Central D08 safety guard for migrated test suites.
## Pure string/path check — NEVER opens, reads, hashes, or probes data/levels/s1_l02.json.

const BLOCKED_LEGACY_SCENE: String = "s1_l02_cairo_museum.tscn"
const BLOCKED_LEGACY_DATA: String = "data/levels/s1_l02.json"
const SAFE_REBOOT_L02_SCENE: String = "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn"


static func is_path_safe(path: String) -> bool:
	var norm: String = path.replace("\\", "/").to_lower()
	if norm.contains(BLOCKED_LEGACY_SCENE):
		return false
	if norm.contains(BLOCKED_LEGACY_DATA):
		return false
	return true


static func assert_safe_path(path: String) -> bool:
	if is_path_safe(path):
		return true
	push_error("D08_GUARD BLOCKED protected legacy L02 path: %s" % path)
	return false


static func safe_season1_scene_path(lvl_num: int) -> String:
	if lvl_num == 2:
		return SAFE_REBOOT_L02_SCENE
	return str(GameManager.LEVEL_SCENES.get(lvl_num, ""))
