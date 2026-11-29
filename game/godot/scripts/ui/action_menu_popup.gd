## Menú emergente de acciones al tocar la pantalla del garaje.
##
## Propósito:
## - Ofrecer acceso modular a: Crear Videojuego, Crear Web, Investigación (Temas/Tecnologías/Motores),
##   Competidores y Hardware del Mercado, Servidores y Portafolio/Venta de Webs.
## - Usar ScrollContainer para mantener la interfaz cómoda en escala 80%-125%.
class_name ActionMenuPopup
extends PanelContainer

signal action_chosen(action_id: String)
signal closed

var _notice_label: Label

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(580, 460)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 20))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Acciones del Garaje"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Cerrar"
	close_btn.pressed.connect(func():
		AudioManager.play_close()
		closed.emit()
		queue_free()
	)
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 9)
	scroll.add_child(list)

	# Botón Crear Videojuego
	var game_ok := GameState.can_create_game()
	var game_btn := Button.new()
	game_btn.text = "Crear Videojuego" if game_ok else "Crear Videojuego (Investiga un motor de juegos primero)"
	game_btn.custom_minimum_size = Vector2(0, 46)
	if game_ok:
		ThemeBuilder.style_primary_button(game_btn)
	game_btn.pressed.connect(func():
		if game_ok:
			AudioManager.play_confirm()
			action_chosen.emit("create_game")
			queue_free()
		else:
			AudioManager.play_error()
			_notice_label.text = "Aún no dominas un motor de juegos. Entra a 'Investigación' → pestaña 'Motores, Stacks y Equipar' para aprender uno."
	)
	list.add_child(game_btn)

	# Botón Crear Servicio Web
	var web_ok := GameState.can_create_web()
	var web_btn := Button.new()
	web_btn.text = "Crear Web / Servicio Online" if web_ok else "Crear Web (Investiga un stack web primero)"
	web_btn.custom_minimum_size = Vector2(0, 46)
	if web_ok:
		ThemeBuilder.style_primary_button(web_btn)
	web_btn.pressed.connect(func():
		if web_ok:
			AudioManager.play_confirm()
			action_chosen.emit("create_web")
			queue_free()
		else:
			AudioManager.play_error()
			_notice_label.text = "Aún no dominas un stack web. Entra a 'Investigación' → pestaña 'Motores, Stacks y Equipar' para aprender uno."
	)
	list.add_child(web_btn)

	# Botón Investigación de Temas, Tecnologías y Motores
	var res_btn := Button.new()
	res_btn.text = "Investigación: Temas, Tecnologías y Motores"
	res_btn.custom_minimum_size = Vector2(0, 44)
	res_btn.pressed.connect(func():
		AudioManager.play_click()
		action_chosen.emit("research")
		queue_free()
	)
	list.add_child(res_btn)

	# Botón Competidores, PCs y Mercado
	var comp_btn := Button.new()
	comp_btn.text = "Competidores, Hardware y Noticias (%d empresas)" % GameState.competitors_state.size()
	comp_btn.custom_minimum_size = Vector2(0, 44)
	comp_btn.pressed.connect(func():
		AudioManager.play_click()
		action_chosen.emit("competitors")
		queue_free()
	)
	list.add_child(comp_btn)

	# Botón Servidores y Bases de Datos
	var srv_btn := Button.new()
	srv_btn.text = "Servidores, Bases de Datos y Costes"
	srv_btn.custom_minimum_size = Vector2(0, 44)
	srv_btn.pressed.connect(func():
		AudioManager.play_click()
		action_chosen.emit("servers")
		queue_free()
	)
	list.add_child(srv_btn)

	# Botón Historial / Vender Webs
	var hist_btn := Button.new()
	hist_btn.text = "Portafolio y Venta de Webs (%d proyectos)" % GameState.projects_history.size()
	hist_btn.custom_minimum_size = Vector2(0, 44)
	hist_btn.pressed.connect(func():
		AudioManager.play_click()
		action_chosen.emit("portfolio")
		queue_free()
	)
	list.add_child(hist_btn)

	_notice_label = Label.new()
	_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_label.add_theme_font_size_override("font_size", 14)
	_notice_label.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	_notice_label.text = "Especialidad inicial: %s · Año %d." % [GameState.expert_language_name, GameState.year]
	root.add_child(_notice_label)
