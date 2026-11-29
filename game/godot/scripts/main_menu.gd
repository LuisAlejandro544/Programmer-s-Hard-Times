## Menú principal de "Programmer's Hard Times".
##
## Propósito:
## - Presentar el título, emblema pixel art generado por Rust y contexto de la era 1984.
## - Ofrecer navegación limpia hacia "Nueva partida", "Cargar partida guardada", "Opciones" y "Salir".
extends Control

var _overlay: ColorRect
var _load_btn: Button
var _status_label: Label

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = ThemeBuilder.COL_BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Banda decorativa superior retro
	var top_bar := ColorRect.new()
	top_bar.color = ThemeBuilder.COL_PANEL_DARK
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 56)
	add_child(top_bar)

	var top_lbl := Label.new()
	top_lbl.text = "  SISTEMA DE GESTIÓN Y DESARROLLO · ERA 1984 (COMMOBOX 64)"
	top_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	top_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	top_lbl.add_theme_font_size_override("font_size", 14)
	top_bar.add_child(top_lbl)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 48
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(820, 470)
	card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_BORDER, 14, 2, 28))
	center.add_child(card)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 32)
	card.add_child(hbox)

	# Columna izquierda: Identidad visual Pixel Art
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 14)
	hbox.add_child(left)

	var emblem_frame := PanelContainer.new()
	emblem_frame.custom_minimum_size = Vector2(180, 180)
	emblem_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	emblem_frame.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_AMBER, 12, 2, 16))
	left.add_child(emblem_frame)

	var emblem_tex := TextureRect.new()
	emblem_tex.texture = GameState.get_emblem_texture()
	emblem_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emblem_frame.add_child(emblem_tex)

	var title := Label.new()
	title.text = "Programmer's\nHard Times"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	left.add_child(title)

	var tagline := Label.new()
	tagline.text = "Empieza en un garaje. Domina los 80,\nlanza juegos o webs y vence a la competencia."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	tagline.add_theme_font_size_override("font_size", 15)
	left.add_child(tagline)

	# Columna derecha: Botones principales
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(320, 0)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 16)
	hbox.add_child(right)

	var new_btn := Button.new()
	new_btn.text = "Nueva Partida"
	new_btn.custom_minimum_size = Vector2(0, 56)
	new_btn.add_theme_font_size_override("font_size", 20)
	ThemeBuilder.style_primary_button(new_btn)
	new_btn.pressed.connect(_on_new_game)
	right.add_child(new_btn)

	_load_btn = Button.new()
	_load_btn.text = "Cargar Partida Guardada"
	_load_btn.custom_minimum_size = Vector2(0, 54)
	_load_btn.add_theme_font_size_override("font_size", 18)
	_load_btn.disabled = not GameState.has_save()
	_load_btn.pressed.connect(_on_load_game)
	right.add_child(_load_btn)

	var opt_btn := Button.new()
	opt_btn.text = "Opciones"
	opt_btn.custom_minimum_size = Vector2(0, 52)
	opt_btn.add_theme_font_size_override("font_size", 18)
	opt_btn.pressed.connect(_on_options)
	right.add_child(opt_btn)

	var quit_btn := Button.new()
	quit_btn.text = "Salir"
	quit_btn.custom_minimum_size = Vector2(0, 48)
	quit_btn.pressed.connect(_on_quit)
	right.add_child(quit_btn)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	if GameState.has_save():
		_status_label.text = "Partida guardada lista para continuar."
	else:
		_status_label.text = "Aún no hay partida guardada."
	right.add_child(_status_label)

	# Capa modal oscura para Opciones
	_overlay = ColorRect.new()
	_overlay.color = Color(0, 0, 0, 0.65)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)

func _on_new_game() -> void:
	AudioManager.play_confirm()
	GameState.go_to_scene("res://scenes/character_creator.tscn", "Preparando creador de personaje...")

func _on_load_game() -> void:
	if GameState.load_game():
		AudioManager.play_confirm()
		GameState.go_to_scene("res://scenes/garage_world.tscn", "Cargando tu garaje de %d..." % GameState.year)
	else:
		AudioManager.play_error()
		_status_label.text = "No se pudo leer el archivo guardado."

func _on_options() -> void:
	AudioManager.play_open()
	_overlay.visible = true
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var popup := OptionsPopup.new()
	popup.closed.connect(func():
		_overlay.visible = false
		center.queue_free()
	)
	center.add_child(popup)

func _on_quit() -> void:
	AudioManager.play_back()
	get_tree().quit()
