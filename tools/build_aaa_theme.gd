extends SceneTree
## One-shot headless generator saving res://ui/themes/eclipse_aaa_theme.tres.

func _init() -> void:
	var theme: Theme = EclipseAAATheme.build_theme()
	var err: Error = ResourceSaver.save(theme, EclipseAAATheme.THEME_RES_PATH)
	print("THEME_SAVE_ERR=%d path=%s" % [err, EclipseAAATheme.THEME_RES_PATH])
	quit(0 if err == OK else 1)
