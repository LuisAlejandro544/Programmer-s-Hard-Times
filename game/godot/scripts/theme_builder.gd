## Constructor de tema visual "Terminal Hearth" para Godot 4.7.
##
## Propósito:
## - Aplicar una paleta cálida, seria y descansada para la vista (pizarra profunda,
##   papel envejecido y acentos ámbar/salvia/óxido, sin estética hacker neón).
## - Unificar botones, paneles, barras de progreso, desplegables y sliders en todas las escenas.
class_name ThemeBuilder
extends RefCounted

const COL_BG_DEEP      := Color("#1E242B")
const COL_PANEL        := Color("#2D3741")
const COL_PANEL_DARK   := Color("#232B33")
const COL_BORDER       := Color("#4A5568")
const COL_TEXT         := Color("#F3EFE6")
const COL_TEXT_MUTED   := Color("#A0AAB2")
const COL_AMBER        := Color("#FFB000")
const COL_AMBER_HOVER  := Color("#FFC740")
const COL_AMBER_DARK   := Color("#B45309")
const COL_PROFIT       := Color("#52796F")
const COL_ALERT        := Color("#9E4733")

static func make_box(bg: Color, border: Color, radius: int = 8, border_w: int = 2, pad: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

static func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16

	# Label
	t.set_color("font_color", "Label", COL_TEXT)

	# Panel & PanelContainer
	var panel_sb := make_box(COL_PANEL, COL_BORDER, 10, 2, 14)
	t.set_stylebox("panel", "PanelContainer", panel_sb)
	t.set_stylebox("panel", "Panel", panel_sb)

	# Button
	t.set_color("font_color", "Button", COL_TEXT)
	t.set_color("font_hover_color", "Button", Color("#1A1E24"))
	t.set_color("font_pressed_color", "Button", Color("#1A1E24"))
	t.set_color("font_disabled_color", "Button", Color("#6B7680"))
	t.set_stylebox("normal", "Button", make_box(Color("#36424E"), COL_BORDER, 8, 2, 10))
	t.set_stylebox("hover", "Button", make_box(COL_AMBER_HOVER, COL_AMBER, 8, 2, 10))
	t.set_stylebox("pressed", "Button", make_box(COL_AMBER, COL_AMBER_DARK, 8, 2, 10))
	t.set_stylebox("disabled", "Button", make_box(Color("#252C34"), Color("#37414C"), 8, 1, 10))
	t.set_stylebox("focus", "Button", make_box(Color("#36424E"), COL_AMBER, 8, 2, 10))

	# OptionButton
	t.set_color("font_color", "OptionButton", COL_TEXT)
	t.set_color("font_hover_color", "OptionButton", Color("#1A1E24"))
	t.set_stylebox("normal", "OptionButton", make_box(COL_PANEL_DARK, COL_BORDER, 6, 2, 8))
	t.set_stylebox("hover", "OptionButton", make_box(COL_AMBER_HOVER, COL_AMBER, 6, 2, 8))

	# LineEdit
	t.set_color("font_color", "LineEdit", COL_TEXT)
	t.set_color("font_placeholder_color", "LineEdit", COL_TEXT_MUTED)
	t.set_stylebox("normal", "LineEdit", make_box(COL_BG_DEEP, COL_BORDER, 6, 2, 8))
	t.set_stylebox("focus", "LineEdit", make_box(COL_BG_DEEP, COL_AMBER, 6, 2, 8))

	# ProgressBar
	t.set_stylebox("background", "ProgressBar", make_box(COL_BG_DEEP, COL_BORDER, 6, 1, 2))
	t.set_stylebox("fill", "ProgressBar", make_box(COL_AMBER, COL_AMBER_DARK, 5, 0, 2))

	# PopupMenu
	t.set_stylebox("panel", "PopupMenu", make_box(COL_PANEL_DARK, COL_BORDER, 6, 2, 6))
	t.set_color("font_color", "PopupMenu", COL_TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color("#1A1E24"))
	t.set_stylebox("hover", "PopupMenu", make_box(COL_AMBER, COL_AMBER_DARK, 4, 0, 4))

	return t

static func style_primary_button(btn: Button) -> void:
	btn.add_theme_color_override("font_color", Color("#1A1E24"))
	btn.add_theme_color_override("font_hover_color", Color("#1A1E24"))
	btn.add_theme_color_override("font_pressed_color", Color("#1A1E24"))
	btn.add_theme_stylebox_override("normal", make_box(COL_AMBER, COL_AMBER_DARK, 8, 2, 12))
	btn.add_theme_stylebox_override("hover", make_box(COL_AMBER_HOVER, COL_AMBER, 8, 2, 12))
	btn.add_theme_stylebox_override("pressed", make_box(COL_AMBER_DARK, COL_AMBER, 8, 2, 12))
