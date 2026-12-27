class_name LeaderboardOverlay
extends Control
## Egyptian-themed GLOBAL LEADERBOARD overlay with Fastest Campaign, First Finishers,
## L01-L16 individual level leaderboards, pagination, search, refresh, my_entry, and live/cached badge.

signal closed()

const STATS_SCENE: PackedScene = preload("res://ui/player_stats_overlay.tscn")
const PRIVACY_SCENE: PackedScene = preload("res://ui/privacy_settings_overlay.tscn")
const POLL_INTERVAL_SEC: float = 45.0

var _active_tab: String = "fastest" # fastest | first | level
var _selected_level: int = 1
var _page: int = 1
var _limit: int = 25
var _total_entries: int = 0
var _search_query: String = ""
var _stats_overlay: PlayerStatsOverlay = null
var _privacy_overlay: PrivacySettingsOverlay = null
var _poll_timer: float = 0.0
var _request_in_flight: bool = false
var _last_updated_utc: String = ""

var _safe: MarginContainer = null
var _panel: PanelContainer = null
var _btn_fastest: Button = null
var _btn_first: Button = null
var _btn_level: Button = null
var _level_select: OptionButton = null
var _search_input: LineEdit = null
var _source_badge: Label = null
var _header_row: PanelContainer = null
var _rows_box: VBoxContainer = null
var _my_rank_panel: PanelContainer = null
var _my_rank_lbl: Label = null
var _page_lbl: Label = null
var _prev_btn: Button = null
var _next_btn: Button = null
var _retry_btn: Button = null
var _state_lbl: Label = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	OnlineLeaderboardService.leaderboard_loaded.connect(_on_board_loaded)
	OnlineLeaderboardService.leaderboard_error.connect(_on_board_error)
	OnlineLeaderboardService.level_sync_acknowledged.connect(_on_sync_event)
	OnlineLeaderboardService.campaign_verified.connect(_on_campaign_event)
	OnlineLeaderboardService.connectivity_restored.connect(refresh_board)
	OnlineLeaderboardService.set_pause_reason("leaderboard", true)
	refresh_board()


func _exit_tree() -> void:
	OnlineLeaderboardService.set_pause_reason("leaderboard", false)
	if OnlineLeaderboardService.leaderboard_loaded.is_connected(_on_board_loaded):
		OnlineLeaderboardService.leaderboard_loaded.disconnect(_on_board_loaded)
	if OnlineLeaderboardService.leaderboard_error.is_connected(_on_board_error):
		OnlineLeaderboardService.leaderboard_error.disconnect(_on_board_error)
	if OnlineLeaderboardService.level_sync_acknowledged.is_connected(_on_sync_event):
		OnlineLeaderboardService.level_sync_acknowledged.disconnect(_on_sync_event)
	if OnlineLeaderboardService.campaign_verified.is_connected(_on_campaign_event):
		OnlineLeaderboardService.campaign_verified.disconnect(_on_campaign_event)
	if OnlineLeaderboardService.connectivity_restored.is_connected(refresh_board):
		OnlineLeaderboardService.connectivity_restored.disconnect(refresh_board)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply_safe):
		vp.size_changed.disconnect(_apply_safe)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _request_in_flight or OnlineLeaderboardService.api_base_url.is_empty():
		return
	_poll_timer += delta
	if _poll_timer >= POLL_INTERVAL_SEC:
		_poll_timer = 0.0
		refresh_board()


func _on_sync_event(_lvl: int, _vst: String) -> void:
	if is_visible_in_tree():
		refresh_board()


func _on_campaign_event(_run_data: Dictionary) -> void:
	if is_visible_in_tree():
		refresh_board()


func _unhandled_input(event: InputEvent) -> void:
	if _stats_overlay != null and is_instance_valid(_stats_overlay):
		return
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
	_panel.custom_minimum_size = Vector2(960.0, 580.0)
	_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_panel_style(0.0, 0.0))
	center.add_child(_panel)

	var pad := MarginContainer.new()
	pad.name = "InnerPad"
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_right", 26)
	pad.add_theme_constant_override("margin_top", 18)
	pad.add_theme_constant_override("margin_bottom", 18)
	_panel.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pad.add_child(vb)

	EgyptianTempleUI.build_crest_header(vb, "GLOBAL LEADERBOARD", "Verified Season I Expeditions  •  Top 100", 30.0)

	# Tabs + Level selector + Status pill
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	vb.add_child(tab_row)

	_btn_fastest = Button.new()
	_btn_fastest.text = "FASTEST CAMPAIGN"
	_btn_fastest.custom_minimum_size = Vector2(158.0, 36.0)
	_btn_fastest.pressed.connect(func() -> void: _switch_tab("fastest"))
	tab_row.add_child(_btn_fastest)

	_btn_first = Button.new()
	_btn_first.text = "FIRST FINISHERS"
	_btn_first.custom_minimum_size = Vector2(146.0, 36.0)
	_btn_first.pressed.connect(func() -> void: _switch_tab("first"))
	tab_row.add_child(_btn_first)

	_btn_level = Button.new()
	_btn_level.text = "LEVELS"
	_btn_level.custom_minimum_size = Vector2(96.0, 36.0)
	_btn_level.pressed.connect(func() -> void: _switch_tab("level"))
	tab_row.add_child(_btn_level)

	_level_select = OptionButton.new()
	_level_select.custom_minimum_size = Vector2(118.0, 36.0)
	for i: int in range(1, 17):
		_level_select.add_item("LEVEL %02d" % i, i)
	_level_select.item_selected.connect(func(idx: int) -> void:
		_selected_level = idx + 1
		_page = 1
		refresh_board()
	)
	_level_select.visible = false
	tab_row.add_child(_level_select)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_row.add_child(sp)

	_source_badge = Label.new()
	_source_badge.text = "CONNECTING..."
	_source_badge.add_theme_font_size_override("font_size", 11)
	_source_badge.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
	tab_row.add_child(_source_badge)

	# Search / Refresh / Stats / Close toolbar
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	vb.add_child(tools)

	_search_input = LineEdit.new()
	_search_input.name = "SearchInput"
	_search_input.placeholder_text = "Search explorer nickname..."
	_search_input.virtual_keyboard_enabled = true
	_search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_input.custom_minimum_size = Vector2(180.0, 34.0)
	_search_input.text_submitted.connect(func(_t: String) -> void: _on_search())
	tools.add_child(_search_input)

	var srch_btn := Button.new()
	srch_btn.text = "SEARCH"
	srch_btn.custom_minimum_size = Vector2(88.0, 34.0)
	EgyptianTempleUI.style_temple_btn(srch_btn, 11)
	srch_btn.pressed.connect(_on_search)
	tools.add_child(srch_btn)

	var ref_btn := Button.new()
	ref_btn.text = "REFRESH"
	ref_btn.custom_minimum_size = Vector2(92.0, 34.0)
	EgyptianTempleUI.style_temple_btn(ref_btn, 11)
	ref_btn.pressed.connect(refresh_board)
	tools.add_child(ref_btn)

	var stats_btn := Button.new()
	stats_btn.name = "PlayerStatsBtn"
	stats_btn.text = "MY STATS"
	stats_btn.custom_minimum_size = Vector2(90.0, 34.0)
	EgyptianTempleUI.style_gold_cta(stats_btn, 11)
	stats_btn.pressed.connect(_open_stats)
	tools.add_child(stats_btn)

	var priv_btn := Button.new()
	priv_btn.name = "PrivacyBtn"
	priv_btn.text = "PRIVACY"
	priv_btn.custom_minimum_size = Vector2(82.0, 34.0)
	EgyptianTempleUI.style_temple_btn(priv_btn, 11)
	priv_btn.pressed.connect(_open_privacy)
	tools.add_child(priv_btn)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(84.0, 34.0)
	EgyptianTempleUI.style_danger_btn(close_btn, 11)
	close_btn.pressed.connect(_on_close)
	tools.add_child(close_btn)

	_header_row = _make_row("RANK", "EXPLORER", "ACTIVE TIME", "DIFFICULTY", "DEATHS", true, 0)
	vb.add_child(_header_row)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 4)
	scroll.add_child(_rows_box)

	_state_lbl = Label.new()
	_state_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_state_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state_lbl.add_theme_font_size_override("font_size", 12)
	_state_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT_DIM)
	vb.add_child(_state_lbl)

	_retry_btn = Button.new()
	_retry_btn.text = "RETRY CONNECTION"
	_retry_btn.custom_minimum_size = Vector2(180.0, 34.0)
	_retry_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	EgyptianTempleUI.style_temple_btn(_retry_btn, 11)
	_retry_btn.pressed.connect(refresh_board)
	_retry_btn.visible = false
	vb.add_child(_retry_btn)

	_my_rank_panel = PanelContainer.new()
	_my_rank_panel.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(Color(0.11, 0.082, 0.040, 0.96), EgyptianTempleUI.GOLD_BRIGHT, 1))
	_my_rank_lbl = Label.new()
	_my_rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_my_rank_lbl.add_theme_font_size_override("font_size", 12)
	_my_rank_lbl.add_theme_color_override("font_color", EgyptianTempleUI.GOLD_BRIGHT)
	_my_rank_panel.add_child(_my_rank_lbl)
	vb.add_child(_my_rank_panel)

	var pager := HBoxContainer.new()
	pager.alignment = BoxContainer.ALIGNMENT_CENTER
	pager.add_theme_constant_override("separation", 14)
	vb.add_child(pager)

	_prev_btn = Button.new()
	_prev_btn.text = "PREV"
	_prev_btn.custom_minimum_size = Vector2(88.0, 32.0)
	EgyptianTempleUI.style_temple_btn(_prev_btn, 11)
	_prev_btn.pressed.connect(func() -> void:
		if _page > 1:
			_page -= 1
			refresh_board()
	)
	pager.add_child(_prev_btn)

	_page_lbl = Label.new()
	_page_lbl.text = "PAGE 1"
	_page_lbl.add_theme_font_size_override("font_size", 11)
	_page_lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT)
	pager.add_child(_page_lbl)

	_next_btn = Button.new()
	_next_btn.text = "NEXT"
	_next_btn.custom_minimum_size = Vector2(88.0, 32.0)
	EgyptianTempleUI.style_temple_btn(_next_btn, 11)
	_next_btn.pressed.connect(func() -> void:
		if _page * _limit < _total_entries:
			_page += 1
			refresh_board()
	)
	pager.add_child(_next_btn)

	_update_tab_styles()
	EgyptianTempleUI.attach_panel_ornament(_panel, EgyptianTempleUI.GOLD_BORDER)


func _apply_safe() -> void:
	if _safe == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	SafeAreaHelper.apply_margins(_safe, get_viewport(), 18.0, 12.0, 18.0, 12.0)
	if _panel != null:
		_panel.custom_minimum_size = Vector2(clampf(vp.x - 46.0, 320.0, 1020.0), clampf(vp.y - 36.0, 320.0, 650.0))


func _switch_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_page = 1
	_level_select.visible = (_active_tab == "level")
	_update_tab_styles()
	refresh_board()


func _update_tab_styles() -> void:
	if _active_tab == "fastest":
		EgyptianTempleUI.style_gold_cta(_btn_fastest, 11)
		EgyptianTempleUI.style_temple_btn(_btn_first, 11)
		EgyptianTempleUI.style_temple_btn(_btn_level, 11)
	elif _active_tab == "first":
		EgyptianTempleUI.style_temple_btn(_btn_fastest, 11)
		EgyptianTempleUI.style_gold_cta(_btn_first, 11)
		EgyptianTempleUI.style_temple_btn(_btn_level, 11)
	else:
		EgyptianTempleUI.style_temple_btn(_btn_fastest, 11)
		EgyptianTempleUI.style_temple_btn(_btn_first, 11)
		EgyptianTempleUI.style_gold_cta(_btn_level, 11)


func _on_search() -> void:
	_search_query = _search_input.text.strip_edges()
	_page = 1
	refresh_board()


func _expected_board_key() -> String:
	if _active_tab == "fastest":
		return "fastest_campaign"
	if _active_tab == "first":
		return "first_finishers"
	return "level_%d" % _selected_level


func refresh_board() -> void:
	if _request_in_flight:
		return
	_poll_timer = 0.0
	_retry_btn.visible = false
	_request_in_flight = true
	_source_badge.text = "SYNCING..."
	_state_lbl.text = "Fetching server-validated rankings..."
	_my_rank_lbl.text = "Explorer: %s  •  Status: %s" % [OnlineLeaderboardService.get_display_name() if not OnlineLeaderboardService.get_display_name().is_empty() else "OFFLINE EXPLORER", OnlineLeaderboardService.get_registration_status()]
	if _active_tab == "fastest":
		OnlineLeaderboardService.fetch_fastest_campaign(_page, _limit, _search_query)
	elif _active_tab == "first":
		OnlineLeaderboardService.fetch_first_finishers(_page, _limit, _search_query)
	else:
		OnlineLeaderboardService.fetch_level_leaderboard(_selected_level, _page, _limit, _search_query)


func _fmt_time(sec: float) -> String:
	var m: int = int(floor(sec / 60.0))
	var s: int = int(floor(fmod(sec, 60.0)))
	var h: int = int(floor(float(m) / 60.0))
	if h > 0:
		return "%d:%02d:%02d" % [h, m % 60, s]
	return "%02d:%02d" % [m, s]


func _medal_color(rank: int) -> Color:
	if rank == 1:
		return Color(1.0, 0.84, 0.28, 1.0)
	if rank == 2:
		return Color(0.84, 0.87, 0.92, 1.0)
	if rank == 3:
		return Color(0.84, 0.56, 0.34, 1.0)
	return EclipseAAATheme.IVORY


func _make_row(c1: String, c2: String, c3: String, c4: String, c5: String, is_hdr: bool, rank_num: int, can_moderate: bool = false, target_name: String = "") -> PanelContainer:
	var row := PanelContainer.new()
	var bg: Color = Color(0.11, 0.082, 0.044, 0.96) if is_hdr else (Color(0.088, 0.068, 0.036, 0.94) if rank_num in [1, 2, 3] else Color(0.052, 0.040, 0.030, 0.90))
	var brd: Color = EgyptianTempleUI.GOLD_BORDER if is_hdr else (_medal_color(rank_num) if rank_num in [1, 2, 3] else Color(0.62, 0.48, 0.24, 0.28))
	row.add_theme_stylebox_override("panel", EgyptianTempleUI.make_btn_style(bg, brd, 1))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	row.add_child(hb)
	var cols: Array = [[c1, 0.10], [c2, 0.26], [c3, 0.26], [c4, 0.14], [c5, 0.10]]
	for idx: int in cols.size():
		var col_spec: Array = cols[idx]
		var lbl := Label.new()
		lbl.text = str(col_spec[0])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.size_flags_stretch_ratio = float(col_spec[1])
		lbl.clip_text = true
		lbl.add_theme_font_size_override("font_size", 11 if is_hdr else 12)
		var col_c: Color = EgyptianTempleUI.GOLD_BRIGHT if is_hdr else (_medal_color(rank_num) if idx == 0 else EclipseAAATheme.IVORY)
		lbl.add_theme_color_override("font_color", col_c)
		hb.add_child(lbl)
	if can_moderate and not target_name.is_empty():
		var r_btn := Button.new()
		r_btn.text = "RPT"
		r_btn.tooltip_text = "Report nickname"
		r_btn.custom_minimum_size = Vector2(44.0, 24.0)
		EgyptianTempleUI.style_temple_btn(r_btn, 9)
		r_btn.pressed.connect(func() -> void:
			OnlineLeaderboardService.submit_moderation_report(target_name, "other", "reported_from_board")
			_state_lbl.text = "Reported " + target_name + "."
		)
		hb.add_child(r_btn)
		var h_btn := Button.new()
		h_btn.text = "HIDE"
		h_btn.tooltip_text = "Hide player"
		h_btn.custom_minimum_size = Vector2(46.0, 24.0)
		EgyptianTempleUI.style_danger_btn(h_btn, 9)
		h_btn.pressed.connect(func() -> void:
			OnlineLeaderboardService.block_nickname(target_name)
			refresh_board()
		)
		hb.add_child(h_btn)
	else:
		var mod_spacer := Control.new()
		mod_spacer.custom_minimum_size = Vector2(96.0, 0.0)
		hb.add_child(mod_spacer)
	return row


func _on_board_loaded(board_key: String, payload: Dictionary) -> void:
	_request_in_flight = false
	if board_key != _expected_board_key():
		return
	apply_board_payload(payload)


func apply_board_payload(payload: Dictionary) -> void:
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	var src: String = str(payload.get("source", "CACHED"))
	var upd: String = str(payload.get("updated_at", "")).replace("T", " ").substr(11, 8)
	if not upd.is_empty():
		_last_updated_utc = upd
	_source_badge.text = ("LIVE  •  %s UTC" % _last_updated_utc) if src == "LIVE" else ("CACHED  •  %s UTC" % (_last_updated_utc if not _last_updated_utc.is_empty() else "OFFLINE"))
	_source_badge.add_theme_color_override("font_color", EgyptianTempleUI.TEAL_ACCENT if src == "LIVE" else EgyptianTempleUI.GOLD_BRIGHT)
	_retry_btn.visible = (src != "LIVE")

	var blocked: Array = OnlineLeaderboardService.get_blocked_nicknames()
	var entries: Array = payload.get("entries", []) as Array
	_total_entries = int(payload.get("total", entries.size()))
	var pages: int = maxi(1, int(ceil(float(_total_entries) / float(_limit))))
	_page_lbl.text = "PAGE %d / %d" % [_page, pages]
	_prev_btn.disabled = (_page <= 1)
	_next_btn.disabled = (_page >= pages)

	var hdr_hb: HBoxContainer = _header_row.get_child(0) as HBoxContainer
	if hdr_hb != null and hdr_hb.get_child_count() >= 3:
		(hdr_hb.get_child(2) as Label).text = "COMPLETED (UTC)  /  TIME" if _active_tab == "first" else "ACTIVE TIME"

	if entries.is_empty():
		_state_lbl.text = "No server-validated rankings recorded yet."
	else:
		_state_lbl.text = ""
		for item: Variant in entries:
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var r: Dictionary = item as Dictionary
			var d_name: String = str(r.get("display_name", ""))
			if blocked.has(d_name):
				continue
			var rnk: int = int(r.get("rank", 0))
			var time_val: float = float(r.get("total_active_seconds", r.get("active_play_seconds", 0.0)))
			var col3: String = _fmt_time(time_val)
			if _active_tab == "first":
				var utc_s: String = str(r.get("completion_timestamp", "")).replace("T", " ").substr(0, 16)
				col3 = "%s UTC (%s)" % [utc_s, _fmt_time(time_val)]
			var is_self: bool = bool(r.get("is_self", false))
			_rows_box.add_child(_make_row(
				"#%d" % rnk, d_name, col3,
				str(r.get("difficulty", "medium")).to_upper(),
				str(int(r.get("deaths", 0))), false, rnk, not is_self, d_name
			))

	var my_e: Variant = payload.get("my_entry", null)
	if typeof(my_e) == TYPE_DICTIONARY:
		var md: Dictionary = my_e as Dictionary
		var mt: float = float(md.get("total_active_seconds", md.get("active_play_seconds", 0.0)))
		_my_rank_lbl.text = "YOUR RANK: #%d  •  %s  •  %s  •  %s  •  Deaths: %d" % [
			int(md.get("rank", 0)),
			str(md.get("display_name", "")),
			_fmt_time(mt),
			str(md.get("difficulty", "medium")).to_upper(),
			int(md.get("deaths", 0)),
		]
	else:
		_my_rank_lbl.text = "YOUR RANK: UNRANKED  •  Complete all 16 verified levels to enter global rankings."


func _on_board_error(board_key: String, code: String, message: String) -> void:
	_request_in_flight = false
	if board_key != _expected_board_key():
		return
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	_source_badge.text = "OFFLINE (NOT DEPLOYED)" if code == "NOT_DEPLOYED" else "OFFLINE"
	_source_badge.add_theme_color_override("font_color", EgyptianTempleUI.CRIMSON_BRIGHT)
	_state_lbl.text = message + "  " + OnlineLeaderboardService.get_sync_status_explanation()
	_retry_btn.visible = true
	_my_rank_lbl.text = "Explorer: %s  •  Status: %s" % [OnlineLeaderboardService.get_display_name() if not OnlineLeaderboardService.get_display_name().is_empty() else "OFFLINE EXPLORER", OnlineLeaderboardService.get_registration_status()]


func _open_privacy() -> void:
	if _privacy_overlay != null and is_instance_valid(_privacy_overlay):
		return
	_privacy_overlay = PRIVACY_SCENE.instantiate() as PrivacySettingsOverlay
	add_child(_privacy_overlay)
	_privacy_overlay.closed.connect(func() -> void:
		_privacy_overlay = null
		refresh_board()
	)


func _open_stats() -> void:
	if _stats_overlay != null and is_instance_valid(_stats_overlay):
		return
	_stats_overlay = STATS_SCENE.instantiate() as PlayerStatsOverlay
	add_child(_stats_overlay)
	_stats_overlay.closed.connect(func() -> void: _stats_overlay = null)


func _on_close() -> void:
	closed.emit()
	queue_free()
