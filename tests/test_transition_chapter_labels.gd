extends Node
## Regression suite: reboot loading labels must match active chapter names and metadata.
## D08 (res://data/levels/s1_l02.json) is intentionally not referenced.

const LEVEL_CASES: Array[Dictionary] = [
	{"key": "s1r_l01_pier_nine", "path": "res://scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn", "title": "RAIN ON PIER NINE", "meta": ""},
	{"key": "s1r_l02_hall_of_erased_faces", "path": "res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn", "title": "HALL OF ERASED FACES", "meta": ""},
	{"key": "s1r_l03", "path": "res://scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn", "title": "THE NIGHT VIADUCT", "meta": "res://data/season_1_reboot/levels/s1r_l03.json"},
	{"key": "s1r_l04", "path": "res://scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn", "title": "THE AUCTION SHIP", "meta": "res://data/season_1_reboot/levels/s1r_l04.json"},
	{"key": "s1r_l05", "path": "res://scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn", "title": "THE BENT PASSAGE", "meta": "res://data/season_1_reboot/levels/s1r_l05.json"},
	{"key": "s1r_l06", "path": "res://scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn", "title": "THE SAND WARDEN", "meta": "res://data/season_1_reboot/levels/s1r_l06.json"},
	{"key": "s1r_l07", "path": "res://scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn", "title": "THE RED DUST WORKBENCH", "meta": "res://data/season_1_reboot/levels/s1r_l07.json"},
	{"key": "s1r_l08", "path": "res://scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn", "title": "FORTY-THREE DEGREES", "meta": "res://data/season_1_reboot/levels/s1r_l08.json"},
	{"key": "s1r_l09", "path": "res://scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn", "title": "THE UNFINISHED OBELISK", "meta": "res://data/season_1_reboot/levels/s1r_l09.json"},
	{"key": "s1r_l10", "path": "res://scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn", "title": "IRON WING DOWN", "meta": "res://data/season_1_reboot/levels/s1r_l10.json"},
	{"key": "s1r_l11", "path": "res://scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn", "title": "PINK STONE ECHO", "meta": "res://data/season_1_reboot/levels/s1r_l11.json"},
	{"key": "s1r_l12", "path": "res://scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn", "title": "THE CAPTAIN'S DECREE", "meta": "res://data/season_1_reboot/levels/s1r_l12.json"},
	{"key": "s1r_l13", "path": "res://scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn", "title": "THE BITTER CUP", "meta": "res://data/season_1_reboot/levels/s1r_l13.json"},
	{"key": "s1r_l14", "path": "res://scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn", "title": "THE FIRST ALPHABET", "meta": "res://data/season_1_reboot/levels/s1r_l14.json"},
	{"key": "s1r_l15", "path": "res://scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn", "title": "THE BROKEN SEAL", "meta": "res://data/season_1_reboot/levels/s1r_l15.json"},
	{"key": "s1r_l16", "path": "res://scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn", "title": "THE OATH STONE", "meta": "res://data/season_1_reboot/levels/s1r_l16.json"},
]

var _failures: Array[String] = []
var _passed: int = 0


func _assert(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failures.append(message)
		push_error("ASSERT FAILED: " + message)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	await get_tree().process_frame

	_assert(TransitionManager._chapter_title != null, "TransitionManager title label did not initialize")
	_assert(TransitionManager._chapter_eyebrow != null, "TransitionManager eyebrow label did not initialize")

	for item: Dictionary in LEVEL_CASES:
		var key: String = str(item["key"])
		var scene_path: String = str(item["path"])
		var expected_title: String = str(item["title"])
		var meta_path: String = str(item["meta"])

		_assert(ResourceLoader.exists(scene_path), "Missing reboot scene: " + scene_path)
		_assert(TransitionManager.SCENE_LABELS.has(key), "Missing SCENE_LABELS key: " + key)

		var pair: Array = TransitionManager.SCENE_LABELS.get(key, []) as Array
		_assert(pair.size() >= 2, "Invalid label pair for " + key)
		if pair.size() >= 2:
			_assert(str(pair[1]) == expected_title, "Static label mismatch for " + key + ": " + str(pair[1]))

		if not meta_path.is_empty():
			var mf: FileAccess = FileAccess.open(meta_path, FileAccess.READ)
			_assert(mf != null, "Unable to open level metadata: " + meta_path)
			if mf != null:
				var parsed: Variant = JSON.parse_string(mf.get_as_text())
				mf.close()
				_assert(typeof(parsed) == TYPE_DICTIONARY, "Invalid JSON metadata: " + meta_path)
				if typeof(parsed) == TYPE_DICTIONARY:
					var meta: Dictionary = (parsed as Dictionary).get("meta", {})
					_assert(str(meta.get("title", "")) == expected_title, "Expected title disagrees with level metadata: " + meta_path)

		TransitionManager._configure_for_target(scene_path)
		if TransitionManager._chapter_title != null:
			_assert(TransitionManager._chapter_title.text == expected_title, "Runtime destination title mismatch for " + scene_path)

	# Guard the non-level labels that must survive future campaign-map edits.
	TransitionManager._configure_for_target("res://ui/title_screen.tscn")
	_assert(TransitionManager._chapter_eyebrow.text == "SANCTUARY", "Title-screen eyebrow changed")
	_assert(TransitionManager._chapter_title.text == "MAIN MENU", "Title-screen title changed")

	TransitionManager._configure_for_target("res://ui/intro_sequence.tscn")
	_assert(TransitionManager._chapter_eyebrow.text == "PROLOGUE", "Prologue eyebrow changed")
	_assert(TransitionManager._chapter_title.text == "BEFORE PIER NINE", "Prologue title changed")

	if _failures.is_empty():
		print("TEST_TRANSITION_CHAPTER_LABELS PASS (%d checks)" % _passed)
		get_tree().quit(0)
	else:
		print("TEST_TRANSITION_CHAPTER_LABELS FAIL (%d failed, %d passed)" % [_failures.size(), _passed])
		for failure: String in _failures:
			print("  - " + failure)
		get_tree().quit(1)
