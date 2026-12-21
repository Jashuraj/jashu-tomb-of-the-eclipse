extends Node3D
## Greybox test room verifying movement, wall-run, lane hop, 360 aim, gun parry, and HUD signals.

@onready var player: JashuPlayer = $Jashu
@onready var hud: HudMain = $HudMain
@onready var l1_dummy: TestTargetDummy = $FrontDummy
@onready var l2_dummy: TestTargetDummy = $BackLaneDummy


func _ready() -> void:
	GameManager.set_level_info(
		1,
		0,
		"TEST ROOM",
		"A/D MOVE | SPACE JUMP | F SHOOT | LMB/RMB SLASH/PARRY | V LANE | F3 DBG | F4 TOUCH"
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


func _physics_process(_delta: float) -> void:
	# Simple safety respawn if player drops off the greybox gap test.
	if player.global_position.y < -10.0:
		player.global_position = Vector3(0.0, 1.2, player.get_active_lane_z())
		player.velocity = Vector3.ZERO
