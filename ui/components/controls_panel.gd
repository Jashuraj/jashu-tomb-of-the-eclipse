class_name ControlsPanel
extends Control
## AAA Controls reference overlay listing PC Keyboard/Mouse and Touch actions.

signal closed()

const ROWS: Array = [
	["ACTION", "PC KEYBOARD / MOUSE", "TOUCH / ANDROID"],
	["Move", "A / D  or  Arrow Keys", "LEFT / RIGHT Buttons (Slide)"],
	["Jump / Wall-Kick", "SPACE  or  W", "JUMP Button"],
	["Wall-Run", "Jump at Chalked Wall + Hold A/D", "JUMP + Hold LEFT / RIGHT"],
	["Dagger Slash", "J  or  Left Click", "SLASH Button"],
	["Parry / Deflect", "I  or  Right Click", "PARRY Button"],
	["Dodge Roll", "K  or  Shift", "DODGE Button"],
	["Shoot / Gun-Parry", "F  or  L  (Aim w/ Mouse)", "SHOOT Button (Auto-Aim)"],
	["Reload Pistol", "R", "Auto on Empty"],
	["Lane Hop", "V  or  S + SPACE", "Context Prompt"],
	["Stone Recall / Weight Shift", "Q", "POWER Button"],
	["Cycle Power", "X  or  1-4", "CYCLE Button"],
	["Inspect / Shatter Mind Lie", "E  or  C", "Tap Hotspot / Button"],
	["Expedition Map / Journal", "M", "Map Icon"],
	["Controls / Pause", "F1  /  Esc", "OPT / Pause Icon"],
	["Toggle Touch HUD", "F4 (PC Preview)", "Auto on Mobile"],
]

var _open_tween: Tween = null

@onready var dim_rect: ColorRect = $Dim
@onready var safe_area: MarginContainer = $SafeArea
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var grid: GridContainer = $SafeArea/Center/Panel/VBox/Grid
@onready var close_btn: Button = $SafeArea/Center/Panel/VBox/CloseBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EclipseAAATheme.apply_to(self)
	var header: Label = get_node_or_null("SafeArea/Center/Panel/VBox/Header") as Label
	if header != null:
		header.text = EclipseAAATheme.format_tracked("CONTROLS")
		EclipseAAATheme.style_header(header, 22, EclipseAAATheme.GOLD_BRIGHT)
	EclipseAAATheme.style_primary_button(close_btn)
	SafeAreaHelper.set_tree_mouse_ignore(safe_area)
	close_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_safe()
	get_viewport().size_changed.connect(_apply_safe)
	_populate_grid()
	close_btn.pressed.connect(_on_close)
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


func _populate_grid() -> void:
	for c: Node in grid.get_children():
		c.queue_free()
	for r_idx: int in ROWS.size():
		var row: Array = ROWS[r_idx]
		var is_header: bool = (r_idx == 0)
		for col_idx: int in 3:
			var lbl := Label.new()
			lbl.text = str(row[col_idx])
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if is_header:
				lbl.add_theme_font_override("font", EclipseAAATheme.get_header_font())
				lbl.add_theme_color_override("font_color", EclipseAAATheme.GOLD_BRIGHT)
				lbl.add_theme_font_size_override("font_size", 12)
			elif col_idx == 0:
				lbl.add_theme_color_override("font_color", EclipseAAATheme.IVORY)
				lbl.add_theme_font_size_override("font_size", 13)
			else:
				lbl.add_theme_color_override("font_color", EclipseAAATheme.PARCHMENT if col_idx == 1 else Color(0.76, 0.88, 0.80, 1.0))
				lbl.add_theme_font_size_override("font_size", 13)
			grid.add_child(lbl)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event
		if ke.pressed and not ke.echo and (ke.keycode == KEY_F1 or ke.keycode == KEY_ESCAPE):
			_on_close()
			get_viewport().set_input_as_handled()


func _on_close() -> void:
	AudioManager.play_sfx(&"ui_click", 0.04)
	closed.emit()
	queue_free()
