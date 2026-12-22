class_name EclipseIntroController
extends RefCounted
## Lightweight 6.0 s skippable cinematic opening sequence for the main menu.
## Keeps menu buttons valid on frame 1 so automated tests never stall.

signal intro_finished()

const DURATION_SEC: float = 6.0

var elapsed: float = 0.0
var active: bool = false
var completed: bool = false


func begin(run_live: bool) -> void:
	elapsed = 0.0
	if not run_live:
		active = false
		completed = true
		return
	active = true
	completed = false


func skip() -> void:
	if not active:
		return
	elapsed = DURATION_SEC
	active = false
	completed = true
	intro_finished.emit()


func step(dt: float) -> Dictionary:
	if not active:
		return {
			"veil_alpha": 0.0,
			"veil_time": 0.0,
			"zoom_bias": 0.0,
			"menu_alpha": 1.0,
			"logo_alpha": 1.0,
			"eye_pulse": 0.0,
			"torch_boost": 0.0,
		}
	elapsed += dt
	if elapsed >= DURATION_SEC:
		skip()
		return {
			"veil_alpha": 0.0,
			"veil_time": 0.0,
			"zoom_bias": 0.0,
			"menu_alpha": 1.0,
			"logo_alpha": 1.0,
			"eye_pulse": 0.0,
			"torch_boost": 0.0,
		}
	var t: float = elapsed
	var veil_a: float = 1.0 - smoothstep(0.15, 2.25, t)
	var zoom_b: float = (1.0 - smoothstep(0.0, 4.4, t)) * 0.08
	var eye_p: float = sin(smoothstep(1.8, 4.0, t) * PI) * 0.55 if (t >= 1.8 and t <= 4.0) else 0.0
	var torch_b: float = smoothstep(0.6, 2.4, t) * (1.0 - smoothstep(3.8, 5.8, t)) * 0.45
	var logo_a: float = smoothstep(2.4, 4.1, t)
	var menu_a: float = smoothstep(3.3, 5.1, t)
	return {
		"veil_alpha": veil_a,
		"veil_time": t * 0.65,
		"zoom_bias": zoom_b,
		"menu_alpha": menu_a,
		"logo_alpha": logo_a,
		"eye_pulse": eye_p,
		"torch_boost": torch_b,
	}
