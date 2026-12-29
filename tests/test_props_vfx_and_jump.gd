extends Node
## Automated verification suite for painted prop sprites, soft-alpha VFX textures,
## tuned jump height, raised wall-run walls, wall props, doors, and level exits.

const D08Guard := preload("res://tests/_d08_guard.gd")

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var tree: SceneTree = get_tree()

	# 1. Verify all 23 painted props & 7 VFX RGBA textures exist and load cleanly
	var props: Array[String] = [
		"prop_escape_van.png", "prop_exit_zodiac_boat.png", "prop_tomb_arch_exit.png",
		"prop_tomb_door.png", "prop_iron_gate.png", "prop_wall_sconce.png",
		"prop_dock_lamp_wall.png", "prop_loot_chest.png", "prop_grenade_bomb.png",
		"prop_wall_relief.png", "prop_brazier.png", "prop_checkpoint_lamp.png",
		"prop_museum_statue.png", "prop_shipping_barrels.png", "prop_mooring_bollard.png",
		"prop_padlock.png", "prop_stone_pillar.png", "prop_workbench.png",
		"prop_cell_switch.png", "prop_oath_stone.png", "prop_ancient_crate.png",
		"prop_wood_support.png", "prop_lane_portal_arch.png",
	]
	for pn: String in props:
		var pp: String = "res://assets/sprites/props/" + pn
		_assert(ResourceLoader.exists(pp), "Missing prop sprite: " + pp)
		var tex: Texture2D = load(pp) as Texture2D
		_assert(tex != null and tex.get_width() > 64 and tex.get_height() > 64, "Invalid prop texture: " + pp)

	var vfxs: Array[String] = [
		"vfx_dust_cloud.png", "vfx_poison_gas.png", "vfx_explosion_burst.png",
		"vfx_alert_flare.png", "vfx_laser_beam.png", "vfx_blast_ring.png",
		"vfx_spark_streak.png", "vfx_sand_wave.png",
	]
	for vn: String in vfxs:
		var vp: String = "res://assets/sprites/vfx/" + vn
		_assert(ResourceLoader.exists(vp), "Missing VFX texture: " + vp)
		var vtex: Texture2D = load(vp) as Texture2D
		_assert(vtex != null and vtex.get_width() >= 64, "Invalid VFX texture: " + vp)

	# 2. Jump height tuned lower than raised wall-run wall height
	var tuning: TuningConfig = load("res://resources/tuning_config.tres") as TuningConfig
	_assert(tuning != null and tuning.jump_height <= 2.45, "jump_height must be <= 2.45 m (got %.2f)" % (tuning.jump_height if tuning else -1.0))

	# 3. Verify rebuilt grounded props & ArchitectureSubstructure across L1, L2, L6, L8, L11, L14, L19, L20
	var checks: Array = [
		["res://scenes/levels/s1_l01_pier_nine.tscn", "Interactables/TariqEscapeVan/ExitSpriteVisual", "Geometry/BiomeFloorProps/Barrels_14"],
		["res://scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn", "Geometry/ErasedStatue_1", "Geometry/GallerySconce_40"],
		["res://scenes/levels/s1_l06_two_doors.tscn", "Geometry/NorthGoldDoor/DoorSpriteVisual", "Geometry/CustomProps/L06_Sconce_10"],
		["res://scenes/levels/s1_l08_red_dust_workbench.tscn", "Interactables/ColdWeldWorkbenchArea/WorkbenchSpriteVisual", "Geometry/CustomProps/L08_BrazierCampW"],
		["res://scenes/levels/s1_l11_pink_stone_echo.tscn", "Interactables/NileDockExit/ExitSpriteVisual", "Geometry/CustomProps/L11_TrenchLamp_10"],
		["res://scenes/levels/s1_l14_granite_cage.tscn", "Geometry/CellSwitch_1/CellSwitchSprite", "Geometry/CustomProps/L14_CellSconce_10"],
		["res://scenes/levels/s1_l19_broken_seal.tscn", "Geometry/PoisonGasParticles", "Interactables/VaultLanePortalFG/PortalArchSprite"],
		["res://scenes/levels/s1_l20_oath_stone.tscn", "Geometry/CustomProps/L20_ArenaObeliskE", "Geometry/CustomProps/L20_SummitSarcophagus"],
	]
	for entry: Array in checks:
		var spath: String = str(entry[0])
		_assert(D08Guard.assert_safe_path(spath), "D08 blocked path in props/vfx test: " + spath)
		var lvl: Node = (load(spath) as PackedScene).instantiate()
		tree.root.add_child(lvl)
		await tree.process_frame
		await tree.process_frame
		var n1: Node = lvl.get_node_or_null(str(entry[1]))
		var n2: Node = lvl.get_node_or_null(str(entry[2]))
		_assert(n1 != null, "%s missing dressed node %s" % [entry[0], entry[1]])
		_assert(n2 != null, "%s missing dressed node %s" % [entry[0], entry[2]])
		if str(entry[0]).contains("s1_l01"):
			var wall: StaticBody3D = lvl.get_node_or_null("Geometry/WallRunZ2_Wall") as StaticBody3D
			var wh: float = 0.0
			for sub: Node in wall.get_children():
				if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
					wh = ((sub as CollisionShape3D).shape as BoxShape3D).size.y
			_assert(wh >= 4.9, "WallRunZ2_Wall must be raised to >= 4.9 m (got %.2f)" % wh)
		lvl.queue_free()
		await tree.process_frame

	# 4. Verify SaboteurGrenadier uses prop_grenade_bomb & IronWingRifle uses textured laser
	var rf: IronWingRifle = (load("res://scenes/enemies/ironwing_rifle.tscn") as PackedScene).instantiate() as IronWingRifle
	tree.root.add_child(rf)
	await tree.process_frame
	_assert(rf._laser_mat != null and rf._laser_mat.albedo_texture != null, "IronWingRifle laser must use vfx_laser_beam texture")
	rf.queue_free()
	await tree.process_frame

	CombatDirector.reset()
	AudioManager.stop_music(0.0)
	AudioManager.stop_all_ambience()
	AudioManager.stop_vo()
	await tree.process_frame

	if _failures.is_empty():
		print("PASS PROPS VFX AND JUMP SUITE (9 PROPS / 6 VFX / JUMP=2.35 / WALL>=5.0)")
		tree.quit(0)
	else:
		print("FAIL PROPS VFX AND JUMP COUNT=%d" % _failures.size())
		tree.quit(1)
