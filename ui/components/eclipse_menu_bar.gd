class_name EclipseMenuBar
extends Control
## Sculpted AAA Egyptian arrow selection bar powered by menu_bar_active.png.
## Smoothly fades the hammered-gold ember-lit arrow frame on active/hover states;
## inactive rows display subtle smoked obsidian backing with hairline gold dividers.

const ACTIVE_BAR_PATH: String = "res://assets/textures/title_menu/menu_bar_active.png"

@export var is_active: bool = false:
	set(v):
		is_active = v
		_sync_bar()
		queue_redraw()

@export var glow_amount: float = 0.0:
	set(v):
		glow_amount = clampf(v, 0.0, 1.0)
		_sync_bar()
		queue_redraw()

@export var show_top_divider: bool = false:
	set(v):
		show_top_divider = v
		queue_redraw()

@export var show_bottom_divider: bool = true:
	set(v):
		show_bottom_divider = v
		queue_redraw()

static var _bar_tex: Texture2D = null
var _bar_rect: TextureRect = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _bar_tex == null and ResourceLoader.exists(ACTIVE_BAR_PATH):
		_bar_tex = load(ACTIVE_BAR_PATH) as Texture2D
	_bar_rect = TextureRect.new()
	_bar_rect.name = "SculptedBar"
	_bar_rect.texture = _bar_tex
	_bar_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar_rect.offset_left = -8.0
	_bar_rect.offset_top = -10.0
	_bar_rect.offset_right = 20.0
	_bar_rect.offset_bottom = 10.0
	_bar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bar_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_rect)
	_sync_bar()


func _sync_bar() -> void:
	if _bar_rect == null:
		return
	var g: float = maxf(glow_amount, 1.0 if is_active else 0.0)
	_bar_rect.visible = g > 0.01 and _bar_tex != null
	_bar_rect.modulate = Color(1.0, 1.0, 1.0, g)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return
	var g: float = maxf(glow_amount, 1.0 if is_active else 0.0)
	if g < 0.85:
		draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(w - 14.0, h)), Color(0.022, 0.016, 0.012, 0.28 * (1.0 - g)))
	if show_top_divider and g < 0.45:
		draw_line(Vector2(2.0, 0.5), Vector2(w - 22.0, 0.5), Color(0.84, 0.68, 0.38, 0.28), 1.0, true)
	if show_bottom_divider and g < 0.45:
		draw_line(Vector2(2.0, h - 0.5), Vector2(w - 22.0, h - 0.5), Color(0.84, 0.68, 0.38, 0.28), 1.0, true)
