extends RefCounted

const ICONS = {
	"Close settings": preload("res://brand/ui_close.svg"),
	"Settings": preload("res://brand/ui_settings.svg"),
	"Pause": preload("res://brand/ui_pause.svg"),
	"Back": preload("res://brand/ui_back.svg"),
	"Return home": preload("res://brand/ui_home.svg"),
}

static func set_action(button: Button, label: String) -> void:
	button.icon = ICONS.get(label)
	if button.icon != null:
		button.add_theme_constant_override("icon_max_width", 24)
		button.add_theme_color_override("icon_normal_color", Color("#f2d5a9"))
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	else:
		button.remove_theme_constant_override("icon_max_width")
		button.remove_theme_color_override("icon_normal_color")
	button.text = "" if button.icon else label
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.accessibility_name = label
	button.tooltip_text = label
