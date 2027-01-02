extends RefCounted

## Shared button and label colors for the title screen and the pause menu.


static func apply(root: Control) -> void:
	var theme := Theme.new()
	var normal := _box(Color(0.11, 0.12, 0.15, 1.0), Color(0.45, 0.18, 0.16, 1.0))
	var hover := _box(Color(0.24, 0.12, 0.12, 1.0), Color(0.86, 0.28, 0.22, 1.0))
	var pressed := _box(Color(0.48, 0.13, 0.12, 1.0), Color(0.95, 0.45, 0.32, 1.0))
	var focus := _box(Color(0.16, 0.12, 0.13, 1.0), Color(0.77, 0.16, 0.14, 1.0))
	theme.set_stylebox("normal", "Button", normal)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", pressed)
	theme.set_stylebox("focus", "Button", focus)
	theme.set_stylebox("disabled", "Button", normal)
	theme.set_font_size("font_size", "Button", 22)
	theme.set_color("font_color", "Button", Color(0.95, 0.93, 0.88, 1.0))
	theme.set_color("font_hover_color", "Button", Color(1.0, 0.96, 0.9, 1.0))
	theme.set_color("font_pressed_color", "Button", Color(1.0, 0.94, 0.88, 1.0))
	theme.set_color("font_focus_color", "Button", Color(1.0, 0.96, 0.9, 1.0))
	theme.set_color("font_color", "Label", Color(0.95, 0.93, 0.88, 1.0))
	theme.set_color("font_outline_color", "Label", Color(0.0, 0.0, 0.0, 1.0))
	theme.set_constant("outline_size", "Label", 8)
	root.theme = theme


static func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(12)
	box.content_margin_left = 28
	box.content_margin_right = 28
	return box
