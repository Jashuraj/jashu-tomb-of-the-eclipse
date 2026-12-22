class_name ColdWeldWorkbench
extends Control
## AAA Cold-Weld Gun Crafting & Camp Quartermaster overlay (Level 8).

signal closed()

var _player: JashuPlayer = null
var _open_tween: Tween = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var header_lbl: Label = $SafeArea/Center/Panel/VBox/Header
@onready var weapon_label: Label = $SafeArea/Center/Panel/VBox/StatusRow/WeaponLabel
@onready var gold_label: Label = $SafeArea/Center/Panel/VBox/StatusRow/GoldLabel
@onready var dart_btn: Button = $SafeArea/Center/Panel/VBox/RecipesVBox/DartBtn
@onready var bayonet_btn: Button = $SafeArea/Center/Panel/VBox/RecipesVBox/BayonetBtn
@onready var barrel_btn: Button = $SafeArea/Center/Panel/VBox/RecipesVBox/BarrelBtn
@onready var ammo_btn: Button = $SafeArea/Center/Panel/VBox/SupplyRow/AmmoBtn
@onready var med_btn: Button = $SafeArea/Center/Panel/VBox/SupplyRow/MedBtn
@onready var close_btn: Button = $SafeArea/Center/Panel/VBox/CloseBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	header_lbl.text = EclipseAAATheme.format_tracked("COLD-WELD WORKBENCH")
	EclipseAAATheme.style_header(header_lbl, 22, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(weapon_label, 14, EclipseAAATheme.CYAN)
	EclipseAAATheme.style_header(gold_label, 14, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_primary_button(close_btn)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	for b: Button in [dart_btn, bayonet_btn, barrel_btn, ammo_btn, med_btn, close_btn]:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	dart_btn.pressed.connect(func() -> void: _try_weld(&"air_dart_core"))
	bayonet_btn.pressed.connect(func() -> void: _try_weld(&"sky_iron_bayonet"))
	barrel_btn.pressed.connect(func() -> void: _try_weld(&"extended_barrel"))
	ammo_btn.pressed.connect(func() -> void:
		if CraftingDB.buy_camp_supply(&"ammo", _player):
			AudioManager.play_sfx(&"ui_click", 0.04)
			refresh_ui()
	)
	med_btn.pressed.connect(func() -> void:
		if CraftingDB.buy_camp_supply(&"medkit", _player):
			AudioManager.play_sfx(&"ui_click", 0.04)
			refresh_ui()
	)
	close_btn.pressed.connect(close)
	refresh_ui()
	_open_tween = EclipseAAATheme.animate_modal_open(panel, dim_rect)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 20.0, 24.0, 20.0)


func setup(p: JashuPlayer) -> void:
	_player = p
	refresh_ui()


func _try_weld(part_id: StringName) -> void:
	if CraftingDB.weld_part(part_id, _player):
		AudioManager.play_sfx(&"sword_parry_clang", 0.04, -6.0)
		refresh_ui()


func refresh_ui() -> void:
	weapon_label.text = "EQUIPPED: %s" % CraftingDB.get_weapon_display_name()
	var g: int = _player.gold if _player != null else 0
	gold_label.text = "CAMP GOLD: %d" % g
	dart_btn.disabled = CraftingDB.is_part_welded(&"air_dart_core") or g < 100
	dart_btn.text = "✓ WELDED: AIR-DART CORE" if CraftingDB.is_part_welded(&"air_dart_core") else "WELD AIR-DART CORE (100 GOLD)  •  +ARMOR PIERCE"
	bayonet_btn.disabled = CraftingDB.is_part_welded(&"sky_iron_bayonet") or g < 150
	bayonet_btn.text = "✓ WELDED: SKY-IRON BAYONET" if CraftingDB.is_part_welded(&"sky_iron_bayonet") else "WELD SKY-IRON BAYONET (150 GOLD)  •  +MELEE REACH"
	barrel_btn.disabled = CraftingDB.is_part_welded(&"extended_barrel") or g < 120
	barrel_btn.text = "✓ WELDED: EXTENDED BARREL" if CraftingDB.is_part_welded(&"extended_barrel") else "WELD EXTENDED BARREL (120 GOLD)  •  +RANGE & CRIT"
	ammo_btn.disabled = g < CraftingDB.SUPPLY_AMMO_COST
	med_btn.disabled = g < CraftingDB.SUPPLY_MEDKIT_COST


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()


func close() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()
