class_name UpgradeBenchUI
extends Control
## Between-level Expedition Upgrade Bench using ONE persistent currency: EXPEDITION COINS (D11/D12).
## Zero microtransactions, earned-only, 4 tracks x 3 optional tiers.

signal closed()

var _player: JashuPlayer = null

@onready var coins_label: Label = $SafeArea/Center/Panel/VBox/TopRow/CoinsLabel
@onready var rows_box: VBoxContainer = $SafeArea/Center/Panel/VBox/TracksVBox
@onready var close_btn: Button = $SafeArea/Center/Panel/VBox/CloseBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(coins_label, 14, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_primary_button(close_btn)
	close_btn.pressed.connect(close_bench)
	SaveManager.coins_changed.connect(func(_v: int) -> void: refresh())
	refresh()


func open_bench(p: JashuPlayer = null) -> void:
	_player = p
	visible = true
	refresh()


func close_bench() -> void:
	visible = false
	closed.emit()


func refresh() -> void:
	if coins_label == null or rows_box == null:
		return
	coins_label.text = "COINS: %d" % SaveManager.get_coins()
	for ch: Node in rows_box.get_children():
		ch.queue_free()

	for track_id: String in ["vitality", "combat_training", "sidearm_handling", "explorers_grip"]:
		var meta: Dictionary = CraftingDB.UPGRADE_TRACKS[track_id]
		var tier: int = CraftingDB.get_upgrade_tier(track_id)
		var cost: int = CraftingDB.get_next_upgrade_cost(track_id)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var title := Label.new()
		title.text = "%s  •  TIER %d / 3" % [str(meta["label"]), tier]
		EclipseAAATheme.style_header(title, 13, EclipseAAATheme.IVORY)
		info.add_child(title)
		var desc := Label.new()
		var descs: Array = meta["descs"]
		desc.text = str(descs[tier]) if tier < descs.size() else "MAX TIER REACHED"
		desc.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
		desc.add_theme_font_size_override("font_size", 12)
		info.add_child(desc)
		row.add_child(info)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(148.0, 40.0)
		if tier >= 3:
			btn.text = "MAXED"
			btn.disabled = true
		else:
			btn.text = "BUY (%d)" % cost
			btn.disabled = SaveManager.get_coins() < cost
			var tid: String = track_id
			btn.pressed.connect(func() -> void:
				CraftingDB.purchase_upgrade(tid, _player)
				refresh()
			)
		row.add_child(btn)
		rows_box.add_child(row)
