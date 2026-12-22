class_name ExpeditionMapOverlay
extends Control
## AAA 3-panel Expedition Strip & Evidence Journal with live horizontal progress rail,
## zone schematic cards, active gate status, and styled dossier cards.

signal closed()


class _ProgressRail extends Control:
	var progress_ratio: float = 0.0
	var zone_count: int = 4
	var has_shard: bool = false
	var has_boss: bool = false
	var has_mind_room: bool = false

	func _draw() -> void:
		if size.x <= 24.0:
			return
		var pad: float = 12.0
		var y: float = size.y * 0.5
		var w: float = size.x - pad * 2.0
		# Obsidian track rail
		draw_rect(Rect2(pad, y - 3.0, w, 6.0), Color(0.05, 0.06, 0.09, 0.96))
		draw_rect(Rect2(pad, y - 3.0, w, 6.0), Color(0.784, 0.643, 0.365, 0.42), false, 1.0)
		# Antique-gold progress fill
		var fill_w: float = w * clampf(progress_ratio, 0.0, 1.0)
		if fill_w > 1.0:
			draw_rect(Rect2(pad, y - 2.0, fill_w, 4.0), Color(0.925, 0.804, 0.494, 0.94))
		# Zone milestone ticks
		var segs: int = maxi(1, zone_count)
		for i: int in range(segs + 1):
			var tx: float = pad + w * (float(i) / float(segs))
			var passed: bool = (float(i) / float(segs)) <= progress_ratio + 0.005
			draw_line(Vector2(tx, y - 7.0), Vector2(tx, y + 7.0), Color(0.925, 0.804, 0.494, 0.90) if passed else Color(0.45, 0.43, 0.39, 0.55), 1.6)
		# Landmark icons along rail
		if has_mind_room:
			var mx: float = pad + w * 0.42
			draw_circle(Vector2(mx, y), 4.5, Color(0.23, 0.91, 1.0, 0.92))
		if has_shard:
			var sx: float = pad + w * 0.72
			draw_circle(Vector2(sx, y), 4.5, Color(0.23, 0.91, 1.0, 0.95))
		if has_boss:
			var bx: float = pad + w * 0.82
			draw_circle(Vector2(bx, y), 5.0, Color(0.92, 0.24, 0.24, 0.96))
		# Glowing gold Jashu player pin
		var px: float = pad + fill_w
		draw_circle(Vector2(px, y), 8.5, Color(0.925, 0.804, 0.494, 0.24))
		var pin := PackedVector2Array([
			Vector2(px, y - 7.5),
			Vector2(px + 6.5, y),
			Vector2(px, y + 7.5),
			Vector2(px - 6.5, y),
		])
		draw_colored_polygon(pin, Color(1.0, 0.94, 0.72, 1.0))


var _was_paused: bool = false
var _built_meta: Dictionary = {}
var _open_tween: Tween = null
var _progress_rail: _ProgressRail = null

@onready var backdrop: ColorRect = $Backdrop
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var header_lbl: Label = $SafeArea/Center/Panel/VBox/HeaderRow/Header
@onready var close_btn: Button = $SafeArea/Center/Panel/VBox/HeaderRow/CloseBtn
@onready var strip_panel: PanelContainer = $SafeArea/Center/Panel/VBox/StripPanel
@onready var strip_vbox: VBoxContainer = $SafeArea/Center/Panel/VBox/StripPanel/StripVBox
@onready var strip_title: Label = $SafeArea/Center/Panel/VBox/StripPanel/StripVBox/StripTitle
@onready var zones_row: HBoxContainer = $SafeArea/Center/Panel/VBox/StripPanel/StripVBox/ZonesRow
@onready var markers_label: Label = $SafeArea/Center/Panel/VBox/StripPanel/StripVBox/MarkersLabel
@onready var obj_panel: PanelContainer = $SafeArea/Center/Panel/VBox/ObjectivePanel
@onready var obj_header: Label = $SafeArea/Center/Panel/VBox/ObjectivePanel/ObjVBox/ObjHeader
@onready var obj_text: Label = $SafeArea/Center/Panel/VBox/ObjectivePanel/ObjVBox/ObjText
@onready var gate_rules_text: Label = $SafeArea/Center/Panel/VBox/ObjectivePanel/ObjVBox/GateRulesText
@onready var journal_panel: PanelContainer = $SafeArea/Center/Panel/VBox/JournalPanel
@onready var journal_header: Label = $SafeArea/Center/Panel/VBox/JournalPanel/JournalVBox/JournalHeader
@onready var entries_vbox: VBoxContainer = $SafeArea/Center/Panel/VBox/JournalPanel/JournalVBox/JournalScroll/EntriesVBox


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	EclipseAAATheme.style_header(header_lbl, 20, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_header(obj_header, 12, EclipseAAATheme.GOLD)
	EclipseAAATheme.style_header(journal_header, 12, EclipseAAATheme.GOLD)
	panel.remove_theme_stylebox_override("panel")
	var sub_style: StyleBoxFlat = EclipseAAATheme.make_panel_style(EclipseAAATheme.GOLD_MUTED, 1, 16.0, 12.0, EclipseAAATheme.OBSIDIAN_DEEP)
	strip_panel.add_theme_stylebox_override("panel", sub_style)
	obj_panel.add_theme_stylebox_override("panel", sub_style)
	journal_panel.add_theme_stylebox_override("panel", sub_style)

	# Insert live horizontal progress rail right beneath StripTitle
	_progress_rail = _ProgressRail.new()
	_progress_rail.name = "ProgressRail"
	_progress_rail.custom_minimum_size = Vector2(0.0, 22.0)
	_progress_rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip_vbox.add_child(_progress_rail)
	strip_vbox.move_child(_progress_rail, 1)

	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	close_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	$SafeArea/Center/Panel/VBox/JournalPanel/JournalVBox/JournalScroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	close_btn.pressed.connect(close)
	_was_paused = get_tree().paused
	get_tree().paused = true
	refresh_from_world(get_tree().current_scene, get_tree().get_first_node_in_group(&"player") as JashuPlayer)
	_open_tween = EclipseAAATheme.animate_modal_open(panel, backdrop)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _apply_safe() -> void:
	SafeAreaHelper.apply_margins(safe_area, get_viewport(), 24.0, 18.0, 24.0, 18.0)
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	panel.custom_minimum_size = Vector2(minf(960.0, vp_sz.x - 56.0), minf(540.0, vp_sz.y - 44.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"map") or event.is_action_pressed(&"pause"):
		close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and (ke.keycode == KEY_M or ke.keycode == KEY_ESCAPE):
			close()
			get_viewport().set_input_as_handled()


func close() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	get_tree().paused = _was_paused
	closed.emit()
	queue_free()


func get_built_meta() -> Dictionary:
	return _built_meta


func refresh_from_world(level_node: Node, player: JashuPlayer) -> void:
	_built_meta = build_live_meta(level_node, player)
	var lvl_num: int = int(_built_meta.get("level", GameManager.current_level))
	var lvl_title: String = str(_built_meta.get("title", GameManager.current_level_title))
	header_lbl.text = EclipseAAATheme.format_tracked("L%02d %s  —  EXPEDITION JOURNAL" % [lvl_num, lvl_title.to_upper()])

	var zones: Array = _built_meta.get("zones", [])
	var max_x: float = maxf(20.0, float(_built_meta.get("max_x", 180.0)))
	var px: float = float(_built_meta.get("player_x", 0.0))
	var ratio: float = clampf(px / max_x, 0.0, 1.0)
	strip_title.text = "PROGRESS: %.0f / %.0f m (%d%%)  |  ZONE %d OF %d" % [
		clampf(px, 0.0, max_x), max_x, int(round(ratio * 100.0)),
		int(_built_meta.get("active_zone", 1)), maxi(1, zones.size()),
	]
	strip_title.add_theme_font_override("font", EclipseAAATheme.get_header_font())
	strip_title.add_theme_font_size_override("font_size", 12)
	strip_title.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)

	if _progress_rail != null:
		_progress_rail.progress_ratio = ratio
		_progress_rail.zone_count = maxi(1, zones.size())
		_progress_rail.has_shard = bool(_built_meta.get("has_shard", false))
		_progress_rail.has_boss = bool(_built_meta.get("has_boss", false))
		_progress_rail.has_mind_room = bool(_built_meta.get("has_mind_room", false))
		_progress_rail.queue_redraw()

	for c: Node in zones_row.get_children():
		c.queue_free()
	var active_zone: int = int(_built_meta.get("active_zone", 1))
	for i: int in zones.size():
		var z: Dictionary = zones[i]
		var z_idx: int = i + 1
		var is_here: bool = (z_idx == active_zone)
		var is_cleared: bool = (z_idx < active_zone)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", EclipseAAATheme.make_panel_style(
			EclipseAAATheme.GOLD_BRIGHT if is_here else (EclipseAAATheme.GOLD if is_cleared else EclipseAAATheme.GOLD_MUTED),
			2 if is_here else 1,
			10.0,
			8.0,
			Color(0.12, 0.10, 0.065, 0.94) if is_here else EclipseAAATheme.OBSIDIAN_CARD
		))
		var zv := VBoxContainer.new()
		zv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lbl_name := Label.new()
		var prefix: String = "▶ " if is_here else ("✓ " if is_cleared else "")
		lbl_name.text = "%sZ%d: %s" % [prefix, z_idx, str(z.get("label", "Zone %d" % z_idx))]
		lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl_name.add_theme_font_override("font", EclipseAAATheme.get_header_font())
		lbl_name.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT if is_here else (EclipseAAATheme.IVORY if is_cleared else EclipseAAATheme.PARCHMENT))
		lbl_name.add_theme_font_size_override("font_size", 12)
		var lbl_tag := Label.new()
		lbl_tag.text = str(z.get("tag", "%.0f–%.0f m" % [float(z.get("x0", 0.0)), float(z.get("x1", 0.0))]))
		lbl_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl_tag.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
		lbl_tag.add_theme_font_size_override("font_size", 11)
		zv.add_child(lbl_name)
		zv.add_child(lbl_tag)
		card.add_child(zv)
		zones_row.add_child(card)

	var markers: Array[String] = []
	if bool(_built_meta.get("has_shard", false)):
		markers.append("◆ SHARD")
	if bool(_built_meta.get("has_mind_room", false)):
		markers.append("◆ MIND ROOM")
	if int(_built_meta.get("checkpoints", 0)) > 0:
		markers.append("CHECKPOINT x%d" % int(_built_meta["checkpoints"]))
	if bool(_built_meta.get("has_boss", false)):
		markers.append("BOSS: %s" % str(_built_meta.get("boss_name", "ACTIVE")))
	var gate_st: String = str(_built_meta.get("gate_state", "OPEN"))
	markers.append("GATE: %s" % gate_st)
	markers_label.text = "MARKERS: " + "  •  ".join(markers)
	markers_label.add_theme_font_size_override("font_size", 12)
	markers_label.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)

	obj_text.text = "OBJECTIVE: %s" % GameManager.current_objective
	obj_text.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
	gate_rules_text.text = str(_built_meta.get("gate_rules", "HOSTILES: 0 LEFT"))
	gate_rules_text.add_theme_color_override("font_color", EclipseAAATheme.CRIMSON_BRIGHT if gate_st == "LOCKED" else EclipseAAATheme.GOLD_BRIGHT)

	for c: Node in entries_vbox.get_children():
		c.queue_free()
	var evs: Array = GameManager.collected_evidence
	if evs.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No manifests, notes, or shattered Mind Lies recorded yet in this level."
		empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		empty_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
		entries_vbox.add_child(empty_lbl)
	else:
		for item: Dictionary in evs:
			var kind: String = str(item.get("kind", "NOTE"))
			var is_lie: bool = (kind == "MIND LIE")
			var card := PanelContainer.new()
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_theme_stylebox_override("panel", EclipseAAATheme.make_dossier_card_style(
				EclipseAAATheme.CYAN if is_lie else EclipseAAATheme.GOLD_MUTED
			))
			var row_v := VBoxContainer.new()
			row_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row_v.add_theme_constant_override("separation", 2)
			var title_lbl := Label.new()
			title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			title_lbl.text = "[%s]  %s" % [kind, str(item.get("title", "Entry")).to_upper()]
			title_lbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
			title_lbl.add_theme_font_size_override("font_size", 12)
			title_lbl.add_theme_color_override("font_color", EclipseAAATheme.CYAN if is_lie else EclipseAAATheme.GOLD_BRIGHT)
			var body_lbl := Label.new()
			body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			body_lbl.text = str(item.get("body", ""))
			body_lbl.add_theme_font_size_override("font_size", 13)
			body_lbl.add_theme_color_override("font_color", EclipseAAATheme.IVORY if is_lie else EclipseAAATheme.PARCHMENT)
			row_v.add_child(title_lbl)
			row_v.add_child(body_lbl)
			card.add_child(row_v)
			entries_vbox.add_child(card)


static func build_live_meta(level_node: Node, player: JashuPlayer) -> Dictionary:
	var meta: Dictionary = {}
	if not GameManager.current_level_meta.is_empty():
		meta = GameManager.current_level_meta.duplicate(true)
	elif level_node != null and "level_meta" in level_node:
		var lm: Variant = level_node.get("level_meta")
		if typeof(lm) == TYPE_DICTIONARY:
			meta = (lm as Dictionary).duplicate(true)

	var max_x: float = float(meta.get("max_x", 0.0))
	if max_x <= 10.0 and level_node != null:
		max_x = 120.0
		var geom: Node = level_node.get_node_or_null("Geometry")
		if geom != null:
			for ch: Node in geom.get_children():
				if ch is StaticBody3D:
					for s: Node in ch.get_children():
						if s is CollisionShape3D and (s as CollisionShape3D).shape is BoxShape3D:
							var bs: BoxShape3D = (s as CollisionShape3D).shape as BoxShape3D
							if bs.size.x >= 4.0:
								max_x = maxf(max_x, (ch as StaticBody3D).global_position.x + bs.size.x * 0.5)

	var px: float = player.global_position.x if player != null else 0.0
	var zones: Array = meta.get("zones", [])
	if zones.is_empty():
		var seg: float = max_x / 4.0
		zones = [
			{"label": "Approach", "x0": 0.0, "x1": seg, "tag": "ENTRY"},
			{"label": "Crossing", "x0": seg, "x1": seg * 2.0, "tag": "TRAVERSAL"},
			{"label": "Encounter", "x0": seg * 2.0, "x1": seg * 3.0, "tag": "COMBAT / CLUE"},
			{"label": "Exit", "x0": seg * 3.0, "x1": max_x, "tag": "EXTRACTION"},
		]

	var active_zone: int = 1
	for i: int in zones.size():
		if px >= float(zones[i].get("x0", 0.0)):
			active_zone = i + 1

	var alive_enemies: int = 0
	var has_boss: bool = false
	var boss_name: String = ""
	var has_shard: bool = bool(meta.get("has_shard", false))
	var has_mind_room: bool = bool(meta.get("has_mind_room", false))
	var checkpoints: int = 0
	var gates_locked: int = 0
	var gate_labels: Array[String] = []

	if level_node != null:
		var enemies_n: Node = level_node.get_node_or_null("Enemies")
		if enemies_n != null:
			for en: Node in enemies_n.get_children():
				if "is_dead" in en and not bool(en.get("is_dead")):
					alive_enemies += 1
				var nlow: String = en.name.to_lower()
				if nlow.contains("boss"):
					has_boss = true
					boss_name = str(en.get("boss_title")) if "boss_title" in en else en.name
		if not level_node.find_children("*", "StoneRecallZone", true, false).is_empty():
			has_mind_room = true
		checkpoints = level_node.find_children("*", "CheckpointLamp", true, false).size()
		for gi: Node in level_node.find_children("GateIndicator", "Node3D", true, false):
			var lock_lbl: Label3D = gi.get_node_or_null("LockLabel") as Label3D
			var parent_sb: StaticBody3D = gi.get_parent() as StaticBody3D
			if parent_sb != null and parent_sb.collision_layer != 0:
				gates_locked += 1
			if lock_lbl != null:
				gate_labels.append(lock_lbl.text)
		if not has_shard:
			var inter: Node = level_node.get_node_or_null("Interactables")
			if inter != null:
				for it: Node in inter.get_children():
					if it.name.to_lower().contains("shard") or (it is LootChest and (it as LootChest).grants_shard):
						has_shard = true
						break

	var rules_parts: Array[String] = []
	if not GameManager.current_gate_status.is_empty():
		rules_parts.append(GameManager.current_gate_status)
	for gl: String in gate_labels:
		rules_parts.append(gl)
	rules_parts.append("HOSTILES: %d LEFT" % alive_enemies)

	meta["level"] = GameManager.current_level
	meta["title"] = GameManager.current_level_title
	meta["max_x"] = max_x
	meta["player_x"] = px
	meta["zones"] = zones
	meta["active_zone"] = active_zone
	meta["has_shard"] = has_shard
	meta["has_mind_room"] = has_mind_room
	meta["checkpoints"] = checkpoints
	meta["has_boss"] = has_boss
	meta["boss_name"] = boss_name
	meta["gate_state"] = "LOCKED" if gates_locked > 0 else "OPEN"
	meta["gate_rules"] = "  |  ".join(rules_parts)
	return meta
