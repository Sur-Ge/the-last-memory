class_name UITheme
extends RefCounted

static func panel_style(bg := Color(0.07, 0.09, 0.14, 0.92), border := Color(0.45, 0.65, 0.78, 0.75), radius := 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(8)
	return sb

static func button_style(bg := Color(0.14, 0.20, 0.29, 0.92), border := Color(0.55, 0.78, 0.92, 0.8)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb

static func style_button(btn: Button, font_sz: int = 10) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.62))
	btn.add_theme_stylebox_override("normal", button_style())
	btn.add_theme_stylebox_override("hover", button_style(Color(0.20, 0.29, 0.40, 0.95), Color(0.95, 0.82, 0.48, 0.9)))
	btn.add_theme_stylebox_override("pressed", button_style(Color(0.10, 0.14, 0.22, 0.98), Color(0.45, 0.85, 1.0, 0.95)))
	btn.add_theme_stylebox_override("disabled", button_style(Color(0.09, 0.11, 0.15, 0.5), Color(0.3, 0.35, 0.42, 0.4)))
