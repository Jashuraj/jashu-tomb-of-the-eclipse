class_name UpgradeBenchUI
extends Control
## Sculpted Egyptian Expedition Upgrade Bench using ONE currency: EXPEDITION COINS (D11/D12).
## Zero microtransactions, earned-only, 4 relic tracks x 3 optional tiers.

signal closed()

const TRACK_STYLE: Dictionary = {
	"vitality": {
		"accent": Color(0.28, 0.88, 0.62, 1.0),
		"icon": "res://assets/textures/title_menu/menu_icon_ankh.png",
		"epithet": "BLESSING OF LIFE",
	},
	"combat_training": {
		"accent": Color(0.94, 0.44, 0.28, 1.0),
		"icon": "res://assets/textures/title_menu/menu_icon_pyramid.png",
		"epithet": "WARRIOR DISCIPLINE",
	},
	"sidearm_handling": {
		"accent": Color(0.38, 0.80, 0.96, 1.0),
		"icon": "res://assets/textures/title_menu/menu_icon_gear.png",
		"epithet": "PRECISION & SPEED",
	},
	"explorers_grip": {
		"accent": Color(0.96, 0.78, 0.34, 1.0),
		"icon": "res://assets/sprites/ui/egyptian_hud/hud_icon_shard.png",
		"epithet": "CLIMBER'S RESOLVE",
	},
}

var _player: JashuPlayer = null

@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var crest_rect: TextureRect = $SafeArea/Center/Panel/VBox/CrestRow/CrestRect
@onready var title_label: Label = $SafeArea/Center/Panel/VBox/TopRow/Title
@onready var coin_pill: PanelContainer = $SafeArea/Center/Panel/VBox/TopRow/CoinPill
@onready var coin_icon: TextureRect = $SafeArea/Center/Panel/VBox/TopRow/CoinPill/CoinHBox/CoinIcon
@onready var coins_label: Label = $SafeArea/Center/Panel/VBox/TopRow/CoinPill/CoinHBox/CoinsLabel
@onready var rows_box: Container = $SafeArea/Center/Panel/VBox/TracksVBox
@onready var close_btn: Button = $SafeArea/Center/Panel/VBox/CloseBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var embers := EgyptianTempleUI.TempleEmbers.new()
	embers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(embers)
	move_child(embers, 1)

	panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	# Wrap direct content in MarginContainer so TempleOrnament hugs outer border while buttons stay cleanly inside.
	var vb: VBoxContainer = $SafeArea/Center/Panel/VBox as VBoxContainer
	if vb != null and vb.get_parent() == panel:
		var inner_pad := MarginContainer.new()
		inner_pad.name = "InnerPad"
		inner_pad.add_theme_constant_override("margin_left", 42)
		inner_pad.add_theme_constant_override("margin_right", 42)
		inner_pad.add_theme_constant_override("margin_top", 28)
		inner_pad.add_theme_constant_override("margin_bottom", 30)
		panel.remove_child(vb)
		inner_pad.add_child(vb)
		panel.add_child(inner_pad)
	EgyptianTempleUI.attach_panel_ornament(panel, EgyptianTempleUI.GOLD_BORDER)
	if ResourceLoader.exists(EgyptianTempleUI.TEX_CREST):
		crest_rect.texture = load(EgyptianTempleUI.TEX_CREST) as Texture2D
	if ResourceLoader.exists(EgyptianTempleUI.TEX_GOLD):
		coin_icon.texture = load(EgyptianTempleUI.TEX_GOLD) as Texture2D
	coin_pill.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.10, 0.072, 0.028, 0.96), EgyptianTempleUI.GOLD_BRIGHT, 1, 0.16))

	EclipseAAATheme.style_header(title_label, 19, EgyptianTempleUI.GOLD_BRIGHT)
	EclipseAAATheme.style_header(coins_label, 14, Color(1.0, 0.94, 0.72, 1.0))
	EgyptianTempleUI.style_temple_btn(close_btn, 13)
	close_btn.pressed.connect(close_bench)

	if vb != null and vb.find_child("BenchDivider", false, false) == null:
		var div := EgyptianTempleUI.TempleDivider.new(12.0)
		div.name = "BenchDivider"
		vb.add_child(div)
		vb.move_child(div, 2)

	SaveManager.coins_changed.connect(func(_v: int) -> void: refresh())
	refresh()


func open_bench(p: JashuPlayer = null) -> void:
	_player = p
	visible = true
	refresh()
	if panel != null:
		panel.scale = Vector2(0.95, 0.95)
		panel.modulate.a = 0.0
		var tw: Tween = create_tween().set_parallel(true)
		tw.tween_property(panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_bench() -> void:
	visible = false
	closed.emit()


func refresh() -> void:
	if coins_label == null or rows_box == null:
		return
	var balance: int = SaveManager.get_coins()
	coins_label.text = "COINS: %d" % balance
	for ch: Node in rows_box.get_children():
		ch.queue_free()

	for track_id: String in ["vitality", "combat_training", "sidearm_handling", "explorers_grip"]:
		var meta: Dictionary = CraftingDB.UPGRADE_TRACKS[track_id]
		var st: Dictionary = TRACK_STYLE.get(track_id, {})
		var accent: Color = st.get("accent", EgyptianTempleUI.GOLD_BRIGHT)
		var icon_path: String = str(st.get("icon", ""))
		var epithet: String = str(st.get("epithet", ""))
		var tier: int = CraftingDB.get_upgrade_tier(track_id)
		var cost: int = CraftingDB.get_next_upgrade_cost(track_id)
		var maxed: bool = (tier >= 3)
		var can_afford: bool = (not maxed and balance >= cost)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(376.0, 152.0)
		var border_col: Color = Color(accent.r, accent.g, accent.b, 0.78 if (can_afford or maxed) else 0.36)
		card.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(18.0, 14.0, border_col, EgyptianTempleUI.CARD_BG))

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 10)
		card.add_child(cv)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 12)
		var ring_holder := Control.new()
		ring_holder.custom_minimum_size = Vector2(46.0, 46.0)
		var ring := EgyptianTempleUI.MedallionRing.new()
		ring.accent = accent
		ring.active = (tier > 0 or can_afford)
		ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ring_holder.add_child(ring)
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			var ic := TextureRect.new()
			ic.texture = load(icon_path) as Texture2D
			ic.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			ic.offset_left = 10.0
			ic.offset_top = 10.0
			ic.offset_right = -10.0
			ic.offset_bottom = -10.0
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring_holder.add_child(ic)
		top.add_child(ring_holder)

		var head_v := VBoxContainer.new()
		head_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head_v.add_theme_constant_override("separation", 2)
		var title := Label.new()
		title.text = str(meta["label"]).to_upper()
		EclipseAAATheme.style_header(title, 14, EgyptianTempleUI.GOLD_BRIGHT if can_afford else EclipseAAATheme.IVORY)
		head_v.add_child(title)
		var ep := Label.new()
		ep.text = epithet
		ep.add_theme_color_override("font_color", Color(accent.r, accent.g, accent.b, 0.85))
		ep.add_theme_font_size_override("font_size", 10)
		head_v.add_child(ep)
		top.add_child(head_v)

		var pips := EgyptianTempleUI.TierDiamonds.new()
		pips.tier = tier
		pips.max_tier = 3
		pips.accent = accent
		pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(pips)
		cv.add_child(top)

		var desc := Label.new()
		var descs: Array = meta["descs"]
		desc.text = str(descs[tier]) if tier < descs.size() else "MASTERED — ALL THREE TIERS UNLOCKED"
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desc.add_theme_color_override("font_color", Color(0.88, 0.82, 0.68, 0.92))
		desc.add_theme_font_size_override("font_size", 12)
		cv.add_child(desc)

		var bot := HBoxContainer.new()
		var tier_lbl := Label.new()
		tier_lbl.text = "TIER %d / 3" % tier
		tier_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tier_lbl.add_theme_color_override("font_color", Color(0.76, 0.68, 0.52, 0.85))
		tier_lbl.add_theme_font_size_override("font_size", 11)
		bot.add_child(tier_lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(146.0, 38.0)
		if maxed:
			btn.text = "MAXED"
			btn.disabled = true
			EgyptianTempleUI.style_maxed_badge_btn(btn)
		else:
			btn.text = "BUY  •  %d" % cost
			btn.disabled = not can_afford
			if can_afford:
				EgyptianTempleUI.style_gold_cta(btn, 12)
			else:
				EgyptianTempleUI.style_temple_btn(btn, 12)
			var tid: String = track_id
			btn.pressed.connect(func() -> void:
				AudioManager.play_sfx(&"ui_click", 0.02, -4.0)
				CraftingDB.purchase_upgrade(tid, _player)
				refresh()
			)
		bot.add_child(btn)
		cv.add_child(bot)

		rows_box.add_child(card)
