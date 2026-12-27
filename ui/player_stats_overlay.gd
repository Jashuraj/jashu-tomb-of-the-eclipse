class_name PlayerStatsOverlay
extends Control
## Egyptian-themed Player Statistics screen showing live or clearly-labeled OFFLINE L01-L16 stats.

signal closed()

var _safe: MarginContainer = null
var _panel: PanelContainer = null
var _source_badge: Label = null
var _summary_grid: GridContainer = null
var _table_rows: VBoxContainer = null
var _status_lbl: Label = null
var _close_btn: Button = null
var _refresh_btn: Button = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	OnlineLeaderboardService.stats_loaded.connect(_on_stats_loaded)
	OnlineLeaderboardService.set_pause_reason("stats", true)
	refresh_stats()


func _exit_tree() -> void:
	OnlineLeaderboardService.set_pause_reason("stats", false)
	if OnlineLeaderboardService.stats_loaded.is_connected(_on_stats_loaded):
		OnlineLeaderboardService.stats_loaded.disconnect(_on_stats_loaded)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		_on_close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.014, 0.010, 0.008, 0.86)
	add_child(dim)
	EgyptianTempleUI.add_temple_embers_behind(self, dim)

	_safe = MarginContainer.new()
	_safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(920.0, 560.0)
	_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(_panel)

	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.add_theme_constant_override("margin_left", 28)
	pad.add_theme_constant_override("margin_right", 28)
	pad.add_theme_constant_override("margin_top", 20)
	pad.add_theme_constant_override("margin_bottom", 20)
	_panel.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(vb, "EXPLORER CHRONICLE", "Campaign Progress & Level Telemetry (L01 - L16)", 32.0)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	vb.add_child(top_bar)

	_source_badge = Label.new()
	_source_badge.text = "LOADING..."
	_source_badge.add_theme_font_size_override("font_size", 11)
	_source_badge.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
	top_bar.add_child(_source_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_refresh_btn = Button.new()
	_refresh_btn.text = "REFRESH"
	_refresh_btn.custom_minimum_size = Vector2(110.0, 34.0)
	EgyptianTempleUI.style_temple_btn(_refresh_btn, 11)
	_refresh_btn.pressed.connect(refresh_stats)
	top_bar.add_child(_refresh_btn)

	_close_btn = Button.new()
	_close_btn.text = "CLOSE"
	_close_btn.custom_minimum_size = Vector2(110.0, 34.0)
	EgyptianTempleUI.style_danger_btn(_close_btn, 11)
	_close_btn.pressed.connect(_on_close)
	top_bar.add_child(_close_btn)

	_summary_grid = GridContainer.new()
	_summary_grid.columns = 4
	_summary_grid.add_theme_constant_override("h_separation", 10)
	_summary_grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(_summary_grid)

	var hdr := _make_level_row("LEVEL", "STATUS", "BEST TIME", "ATTEMPTS", "DEATHS", true)
	vb.add_child(hdr)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_table_rows = VBoxContainer.new()
	_table_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_table_rows.add_theme_constant_override("separation", 4)
	scroll.add_child(_table_rows)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vb.add_child(_status_lbl)

	EgyptianTempleUI.attach_panel_ornament(_panel, EgyptianTempleUI.GOLD_BORDER)


func _apply_safe() -> void:
	if _safe == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	SafeAreaHelper.apply_margins(_safe, get_viewport(), 20.0, 14.0, 20.0, 14.0)
	if _panel != null:
		_panel.custom_minimum_size = Vector2(clampf(vp.x - 52.0, 320.0, 980.0), clampf(vp.y - 44.0, 320.0, 620.0))
	if _summary_grid != null:
		_summary_grid.columns = 2 if vp.x < 760.0 else 4


func refresh_stats() -> void:
	_status_lbl.text = "Refreshing explorer telemetry..."
	OnlineLeaderboardService.fetch_player_stats()


func _fmt_time(v: Variant) -> String:
	if v == null:
		return "--:--"
	var sec: float = float(v)
	var m: int = int(floor(sec / 60.0))
	var s: int = int(floor(fmod(sec, 60.0)))
	var h: int = int(floor(float(m) / 60.0))
	if h > 0:
		return "%d:%02d:%02d" % [h, m % 60, s]
	return "%02d:%02d" % [m, s]


func _fmt_lvl_ref(v: Variant) -> String:
	if typeof(v) != TYPE_DICTIONARY:
		return "--"
	var d: Dictionary = v as Dictionary
	return "L%02d (%s)" % [int(d.get("level_number", 0)), _fmt_time(d.get("seconds", null))]


func _add_stat_cell(k: String, val: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(EgyptianTempleUI.CARD_BG, Color(0.76, 0.56, 0.24, 0.45), 1))
	var vbc := VBoxContainer.new()
	vbc.add_theme_constant_override("separation", 2)
	card.add_child(vbc)
	var kl := Label.new()
	kl.text = k
	kl.add_theme_font_size_override("font_size", 9)
	kl.add_theme_color_override("font_color", Color(0.80, 0.70, 0.52, 0.85))
	vbc.add_child(kl)
	var vl := Label.new()
	vl.text = val
	vl.clip_text = true
	EclipseAAATheme.style_header(vl, 13, EgyptianTempleUI.GOLD_BRIGHT)
	vbc.add_child(vl)
	_summary_grid.add_child(card)


func _make_level_row(c1: String, c2: String, c3: String, c4: String, c5: String, is_hdr: bool) -> PanelContainer:
	var row := PanelContainer.new()
	var bg: Color = Color(0.11, 0.082, 0.044, 0.96) if is_hdr else Color(0.052, 0.040, 0.030, 0.90)
	var brd: Color = EgyptianTempleUI.GOLD_BORDER if is_hdr else Color(0.62, 0.48, 0.24, 0.30)
	row.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(bg, brd, 1))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	row.add_child(hb)
	var cols: Array = [[c1, 0.22], [c2, 0.24], [c3, 0.20], [c4, 0.17], [c5, 0.17]]
	for col_spec: Array in cols:
		var lbl := Label.new()
		lbl.text = str(col_spec[0])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.size_flags_stretch_ratio = float(col_spec[1])
		lbl.add_theme_font_size_override("font_size", 11 if is_hdr else 12)
		lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT if is_hdr else EclipseAAATheme.IVORY)
		hb.add_child(lbl)
	return row


func _on_stats_loaded(payload: Dictionary) -> void:
	apply_stats_payload(payload)


func apply_stats_payload(payload: Dictionary) -> void:
	for ch: Node in _summary_grid.get_children():
		ch.queue_free()
	for ch2: Node in _table_rows.get_children():
		ch2.queue_free()

	var src: String = str(payload.get("source", "OFFLINE"))
	var reg_st: String = OnlineLeaderboardService.get_registration_status()
	_source_badge.text = "SOURCE: %s  •  PROFILE: %s" % [src, reg_st]
	_source_badge.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT if src == "LIVE" else EgyptianTempleUI.GOLD_BRIGHT)

	var st: Dictionary = payload.get("stats", {}) as Dictionary
	var g_rank: Variant = st.get("global_rank", null)
	var b_rank: Variant = st.get("best_campaign_rank", null)
	var c_date: Variant = st.get("completion_date", null)
	_add_stat_cell("NICKNAME", str(st.get("display_name", "UNREGISTERED")))
	_add_stat_cell("GLOBAL RANK", ("#%d" % int(g_rank)) if g_rank != null else "UNRANKED")
	_add_stat_cell("STARTED", "%d / 16" % int(st.get("levels_started", 0)))
	_add_stat_cell("COMPLETED", "%d / 16 (%.1f%%)" % [int(st.get("levels_completed", 0)), float(st.get("completion_pct", 0.0))])
	_add_stat_cell("ACTIVE TIME", _fmt_time(st.get("total_active_seconds", 0.0)))
	_add_stat_cell("DEATHS", str(int(st.get("total_deaths", 0))))
	_add_stat_cell("RETRIES", str(int(st.get("total_retries", 0))))
	_add_stat_cell("SESSIONS", str(int(st.get("total_sessions", 0))))
	_add_stat_cell("DIFFICULTY", str(st.get("difficulty", "medium")).to_upper())
	_add_stat_cell("SCARAB SHARDS", "%d / 4" % int(st.get("shards_collected", 0)))
	_add_stat_cell("BEST CAMPAIGN", _fmt_time(st.get("best_campaign_time", null)))
	_add_stat_cell("BEST RANK", ("#%d" % int(b_rank)) if b_rank != null else "--")
	_add_stat_cell("COMPLETED AT", str(c_date).substr(0, 10) if c_date != null else "--")
	_add_stat_cell("FASTEST LEVEL", _fmt_lvl_ref(st.get("fastest_level", null)))
	_add_stat_cell("SLOWEST LEVEL", _fmt_lvl_ref(st.get("slowest_level", null)))
	_add_stat_cell("FIRST FINISHER", ("#%d" % int(st["first_finisher_rank"])) if st.get("first_finisher_rank", null) != null else "--")

	var lvls: Array = st.get("levels", []) as Array
	for item: Variant in lvls:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = item as Dictionary
		_table_rows.add_child(_make_level_row(
			"L%02d" % int(r.get("level_number", 0)),
			str(r.get("status", "NOT_STARTED")),
			_fmt_time(r.get("best_time_seconds", null)),
			str(int(r.get("attempts", 0))),
			str(int(r.get("deaths", 0))),
			false
		))
	_status_lbl.text = "Live server data." if src == "LIVE" else ("Local telemetry — " + OnlineLeaderboardService.get_sync_status_explanation())


func _on_close() -> void:
	closed.emit()
	queue_free()
