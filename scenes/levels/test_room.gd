extends Node3D
## Greybox test room verifying movement, wall-run, lane hop, 360 aim, gun parry,
## HUD signals, and the M2 Step 1 Stone Recall / Mind Room sandbox echo.

const MIND_ROOM_SCENE: PackedScene = preload("res://ui/mind_room_overlay.tscn")

var _recall_zone: StoneRecallZone = null
var _secret_hatch: MeshInstance3D = null
var _secret_hatch_open: bool = false
var _active_mind_room: MindRoomOverlay = null

@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var l1_dummy: TestTargetDummy = $FrontDummy
@onready var l2_dummy: TestTargetDummy = $BackLaneDummy


func _ready() -> void:
	GameManager.set_level_info(
		1,
		0,
		"TEST ROOM",
		"A/D MOVE | SPACE JUMP | Q STONE RECALL | E INSPECT/SHATTER | F SHOOT | F1 CONTROLS | F4 TOUCH"
	)
	hud.bind_player(player)
	l1_dummy.dummy_hit.connect(func(dmg: int, _h: bool) -> void:
		player.add_gold(dmg)
	)
	l2_dummy.dummy_gun_parried.connect(func() -> void:
		player.add_gold(100)
		player.adjust_lucidity(5)
	)
	l1_dummy.dummy_deflected.connect(func() -> void:
		player.add_gold(50)
	)
	player.stone_recall_requested.connect(_open_mind_room)
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())
	if not SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.connect(_on_settings_changed)
	_build_sandbox_echo()


func _exit_tree() -> void:
	if SaveManager.settings_changed.is_connected(_on_settings_changed):
		SaveManager.settings_changed.disconnect(_on_settings_changed)
	if player != null and is_instance_valid(player) and player.stone_recall_requested.is_connected(_open_mind_room):
		player.stone_recall_requested.disconnect(_open_mind_room)


func _on_settings_changed(_s: Dictionary) -> void:
	SaveManager.apply_graphics_profile(get_viewport(), get_node_or_null("WorldEnvironment") as WorldEnvironment)
	GameManager.apply_graphics_preset_to_lights(self, SaveManager.get_effective_graphics_preset())


func _build_sandbox_echo() -> void:
	_recall_zone = StoneRecallZone.new()
	_recall_zone.name = "SmugglersDropZone"
	_recall_zone.position = Vector3(2.8, 0.0, 0.0)
	_recall_zone.lucidity_cost = 6
	_recall_zone.set_echo_data({
		"echo_id": "test_smugglers_drop",
		"title": "The Smuggler's Drop",
		"steps": [
			{
				"label": "BEFORE",
				"summary": "A dock smuggler waits beside the crates gripping a brass key in his LEFT hand.",
				"echoes": [
					{
						"id": "smuggler_before",
						"sheet": "smuggler",
						"cell": Vector2i(0, 0),
						"world_pos": Vector3(2.4, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_smuggler_entry",
						"title": "Brass Key in Left Hand",
						"note": "He clutches the brass hatch key firmly in his LEFT hand before anyone arrives.",
						"world_pos": Vector3(2.4, 1.85, -0.4),
						"is_mind_lie": false,
						"lie_hint": "This matches the floor scuffs by the crate. Check Step 2 closely.",
					},
				],
			},
			{
				"label": "EVENT",
				"summary": "A hooded courier meets him. The hatch opens as a shadowed key turns the lock.",
				"echoes": [
					{
						"id": "smuggler_event",
						"sheet": "smuggler",
						"cell": Vector2i(2, 2),
						"world_pos": Vector3(3.1, 1.024, -0.8),
						"flip_h": false,
						"tint": Color(0.26, 0.94, 1.0, 1.0),
						"is_lie_flicker": true,
					},
					{
						"id": "courier_event",
						"sheet": "npc",
						"cell": Vector2i(4, 0),
						"world_pos": Vector3(4.5, 1.024, -1.0),
						"flip_h": true,
						"tint": Color(0.20, 0.78, 0.95, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_handedness_lie",
						"title": "Key in Right Hand (No Shadow)",
						"note": "The memory shows the smuggler unlocking the hatch with his RIGHT hand and casting NO shadow at all.",
						"world_pos": Vector3(3.1, 1.90, -0.4),
						"is_mind_lie": true,
						"reveal_note": "TRUTH EXPOSED: A left-handed courier swapped the brass key and hid the drop beneath the floor hatch! Code: 4-7-2.",
					},
				],
			},
			{
				"label": "AFTER",
				"summary": "The courier vanishes into the fog. A torn shipping tag rests beside the hatch.",
				"echoes": [
					{
						"id": "after_silhouette",
						"sheet": "smuggler",
						"cell": Vector2i(0, 4),
						"world_pos": Vector3(3.8, 1.024, -0.8),
						"flip_h": true,
						"tint": Color(0.24, 0.88, 1.0, 1.0),
					},
				],
				"clues": [
					{
						"id": "clue_torn_tag",
						"title": "Torn Shipping Tag",
						"note": "Stamped 'CODE: 4-7-2 — PIER HATCH'. Only the courier knew the latch.",
						"world_pos": Vector3(3.8, 1.45, -0.4),
						"is_mind_lie": false,
						"lie_hint": "The ink is real. The contradiction happens during the EVENT step.",
					},
				],
			},
		],
	})
	_recall_zone.mind_lie_broken.connect(_on_mind_lie_broken)
	add_child(_recall_zone)

	# Secret Hatch unlocked by shattering the Mind Lie.
	_secret_hatch = MeshInstance3D.new()
	_secret_hatch.name = "SecretHatch"
	var hbox := BoxMesh.new()
	hbox.size = Vector3(1.8, 0.25, 1.6)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.28, 0.22, 0.16, 1.0)
	hmat.emission_enabled = true
	hmat.emission = Color(0.95, 0.55, 0.18, 1.0)
	hmat.emission_energy_multiplier = 0.25
	_secret_hatch.mesh = hbox
	_secret_hatch.material_override = hmat
	_secret_hatch.position = Vector3(7.8, 0.14, -1.0)
	add_child(_secret_hatch)


func _open_mind_room(zone: Node) -> void:
	if _active_mind_room != null and is_instance_valid(_active_mind_room):
		return
	var rz: StoneRecallZone = zone as StoneRecallZone
	if rz == null:
		return
	_active_mind_room = MIND_ROOM_SCENE.instantiate() as MindRoomOverlay
	add_child(_active_mind_room)
	_active_mind_room.setup(player, rz)
	_active_mind_room.closed.connect(func() -> void:
		_active_mind_room = null
	)


func _on_mind_lie_broken(_echo_id: StringName, _clue_id: StringName, _secret_note: String) -> void:
	if _secret_hatch_open:
		return
	_secret_hatch_open = true
	player.add_gold(200)
	AudioManager.play_sfx(&"gold_pickup", 0.04, -2.0)
	if _secret_hatch != null:
		var mat: StandardMaterial3D = _secret_hatch.material_override as StandardMaterial3D
		if mat != null:
			mat.emission = Color(0.23, 0.91, 1.0, 1.0)
			mat.emission_energy_multiplier = 1.2
		var tw: Tween = create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_secret_hatch, "position:x", 9.6, 0.65)
	player.set_external_prompt("SECRET HATCH UNLOCKED! CODE 4-7-2  •  +200 GOLD")


func _physics_process(_delta: float) -> void:
	# Simple safety respawn if player drops off the greybox gap test.
	if player.global_position.y < -10.0:
		player.global_position = Vector3(0.0, 1.2, player.get_active_lane_z())
		player.velocity = Vector3.ZERO
