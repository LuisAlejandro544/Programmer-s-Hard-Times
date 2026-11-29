## Asistente de creación de proyectos (Videojuego o Servicio Web).
##
## Propósito:
## - Paso 1: Elegir nombre, motor/stack, plataforma/categoría, tema y servidor (si es web).
## - Paso 2: Repartir 24 puntos entre 4 áreas clave (Diseño/Sonido/Código/Pulido o Backend/UX/BD/SEO)
##   que impactan directamente en la evaluación determinista de Lua 5.5.1.
class_name ProjectWizardPopup
extends PanelContainer

signal project_started(config: Dictionary)
signal cancelled

var mode: String = "game" # "game" o "web"

var _step1_box: VBoxContainer
var _step2_box: VBoxContainer
var _name_input: LineEdit
var _fw_opt: OptionButton
var _cat_opt: OptionButton
var _topic_opt: OptionButton
var _srv_opt: OptionButton
var _info_lbl: Label
var _error_lbl: Label

var _fw_list: Array = []
var _cat_list: Array = []
var _topic_list: Array = []
var _srv_list: Array = []

var _slider_values: Array[int] = [6, 6, 6, 6]
var _slider_labels: Array[Label] = []
var _slider_budget: int = 24
var _budget_lbl: Label

func setup(p_mode: String) -> void:
	mode = p_mode

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(740, 480)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 22))
	_slider_budget = int(GameState.catalog.get("SLIDER_BUDGET", 24))
	_load_options()
	_build_ui()

func _load_options() -> void:
	if mode == "game":
		for f in GameState.catalog.get("GAME_FRAMEWORKS", []):
			if not bool(f.get("locked", false)) and GameState.unlocked_game_frameworks.has(str(f.get("id", ""))):
				_fw_list.append(f)
		_cat_list = GameState.catalog.get("GAME_GENRES", [])
		_topic_list = GameState.catalog.get("GAME_TOPICS", [])
		_srv_list = GameState.catalog.get("PLATFORMS", [])
	else:
		for w in GameState.catalog.get("WEB_STACKS", []):
			if not bool(w.get("locked", false)) and GameState.unlocked_web_stacks.has(str(w.get("id", ""))):
				_fw_list.append(w)
		_cat_list = GameState.catalog.get("WEB_CATEGORIES", [])
		_topic_list = GameState.catalog.get("WEB_TOPICS", [])
		_srv_list = GameState.catalog.get("SERVER_TIERS", [])

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Nuevo Videojuego (1984)" if mode == "game" else "Nuevo Servicio Web (1984)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Cancelar"
	close_btn.pressed.connect(func():
		AudioManager.play_back()
		cancelled.emit()
		queue_free()
	)
	header.add_child(close_btn)

	# PASO 1: Datos estructurales
	_step1_box = VBoxContainer.new()
	_step1_box.add_theme_constant_override("separation", 10)
	_step1_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_step1_box)

	_step1_box.add_child(_make_label("Nombre del Proyecto:"))
	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Ej. Galaxia 64" if mode == "game" else "Ej. RedForo 84"
	_name_input.max_length = 28
	_step1_box.add_child(_name_input)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	_step1_box.add_child(grid)

	# Motor o Stack
	var fw_box := VBoxContainer.new()
	fw_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fw_box.add_child(_make_label("Motor / Framework:" if mode == "game" else "Stack Web:"))
	_fw_opt = OptionButton.new()
	for f in _fw_list:
		_fw_opt.add_item(str(f.get("name", "")))
	fw_box.add_child(_fw_opt)
	grid.add_child(fw_box)

	# Plataforma o Servidor
	var srv_box := VBoxContainer.new()
	srv_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srv_box.add_child(_make_label("Plataforma Objetivo:" if mode == "game" else "Servidor y Base de Datos:"))
	_srv_opt = OptionButton.new()
	for s in _srv_list:
		if mode == "game":
			var cost := int(s.get("license_cost", 0))
			_srv_opt.add_item("%s ($%d licencia)" % [str(s.get("name", "")), cost])
		else:
			var mcost := int(s.get("monthly_cost", 0))
			_srv_opt.add_item("%s ($%d/mes)" % [str(s.get("name", "")), mcost])
	_srv_opt.item_selected.connect(func(_i): AudioManager.play_select(); _update_info())
	srv_box.add_child(_srv_opt)
	grid.add_child(srv_box)

	# Género o Categoría Web
	var cat_box := VBoxContainer.new()
	cat_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_box.add_child(_make_label("Género:" if mode == "game" else "Tipo de Servicio Web:"))
	_cat_opt = OptionButton.new()
	for c in _cat_list:
		_cat_opt.add_item(str(c.get("name", "")))
	_cat_opt.item_selected.connect(func(_i): AudioManager.play_select())
	cat_box.add_child(_cat_opt)
	grid.add_child(cat_box)

	# Tema
	var top_box := VBoxContainer.new()
	top_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_box.add_child(_make_label("Tema:"))
	_topic_opt = OptionButton.new()
	for t in _topic_list:
		_topic_opt.add_item(str(t.get("name", "")))
	_topic_opt.item_selected.connect(func(_i): AudioManager.play_select())
	top_box.add_child(_topic_opt)
	grid.add_child(top_box)

	_info_lbl = Label.new()
	_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	_info_lbl.add_theme_font_size_override("font_size", 14)
	_step1_box.add_child(_info_lbl)
	_update_info()

	var next_btn := Button.new()
	next_btn.text = "Siguiente: Enfoque Técnico y Diseño →"
	next_btn.custom_minimum_size = Vector2(0, 46)
	ThemeBuilder.style_primary_button(next_btn)
	next_btn.pressed.connect(_go_step2)
	_step1_box.add_child(next_btn)

	# PASO 2: Distribución detallada de puntos
	_step2_box = VBoxContainer.new()
	_step2_box.add_theme_constant_override("separation", 10)
	_step2_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step2_box.visible = false
	root.add_child(_step2_box)

	var s2_head := HBoxContainer.new()
	_step2_box.add_child(s2_head)

	var s2_title := Label.new()
	s2_title.text = "Asigna los 24 puntos de prioridad (1 a 10 por área)"
	s2_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s2_head.add_child(s2_title)

	_budget_lbl = Label.new()
	_budget_lbl.add_theme_font_size_override("font_size", 17)
	s2_head.add_child(_budget_lbl)

	var slider_defs := _get_slider_defs()
	for i in range(4):
		var sd: Dictionary = slider_defs[i]
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		_step2_box.add_child(box)

		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 10)
		box.add_child(r)

		var l := Label.new()
		l.text = sd["label"]
		l.custom_minimum_size = Vector2(210, 0)
		r.add_child(l)

		var minus_b := Button.new()
		minus_b.text = "-"
		minus_b.custom_minimum_size = Vector2(36, 32)
		minus_b.pressed.connect(_change_slider.bind(i, -1))
		r.add_child(minus_b)

		var val_l := Label.new()
		val_l.custom_minimum_size = Vector2(46, 0)
		val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_child(val_l)
		_slider_labels.append(val_l)

		var plus_b := Button.new()
		plus_b.text = "+"
		plus_b.custom_minimum_size = Vector2(36, 32)
		plus_b.pressed.connect(_change_slider.bind(i, 1))
		r.add_child(plus_b)

		var desc := Label.new()
		desc.text = sd["desc"]
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		box.add_child(desc)

	_refresh_sliders()

	var nav2 := HBoxContainer.new()
	nav2.add_theme_constant_override("separation", 12)
	_step2_box.add_child(nav2)

	var back_s2 := Button.new()
	back_s2.text = "← Atrás"
	back_s2.custom_minimum_size = Vector2(130, 46)
	back_s2.pressed.connect(func():
		AudioManager.play_back()
		_step2_box.visible = false
		_step1_box.visible = true
	)
	nav2.add_child(back_s2)

	var build_btn := Button.new()
	build_btn.text = "Comenzar Desarrollo"
	build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_btn.custom_minimum_size = Vector2(0, 46)
	ThemeBuilder.style_primary_button(build_btn)
	build_btn.pressed.connect(_on_finish)
	nav2.add_child(build_btn)

	_error_lbl = Label.new()
	_error_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_ALERT)
	root.add_child(_error_lbl)

func _get_slider_defs() -> Array:
	if mode == "game":
		return [
			{"label": "Diseño y Mecánicas", "desc": "Reglas, ritmo, niveles y profundidad jugable."},
			{"label": "Motor y Programación", "desc": "Lógica, IA de enemigos y arquitectura del motor."},
			{"label": "Gráficos, Mundo y Sonido", "desc": "Pixel art, ambientación, efectos y música."},
			{"label": "Pulido y Optimización", "desc": "Fluidez de cuadros, controles y estabilidad."},
		]
	return [
		{"label": "Arquitectura Backend", "desc": "Rutas CGI/servidor, lógica de negocio y escalado."},
		{"label": "Interfaz y Diseño UX", "desc": "Navegación clara, estructura visual y usabilidad."},
		{"label": "Base de Datos y Seguridad", "desc": "Consultas seguras, protección de cuentas y datos."},
		{"label": "Rendimiento y SEO", "desc": "Velocidad de respuesta, compresión y alcance."},
	]

func _make_label(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	return l

func _update_info() -> void:
	if _srv_list.is_empty():
		return
	var s: Dictionary = _srv_list[_srv_opt.selected]
	_info_lbl.text = str(s.get("note", ""))

func _go_step2() -> void:
	if _name_input.text.strip_edges().is_empty():
		AudioManager.play_error()
		_error_lbl.text = "Asigna un nombre antes de continuar."
		return
	if _fw_list.is_empty():
		AudioManager.play_error()
		_error_lbl.text = "No tienes ningún framework desbloqueado para esta categoría."
		return
	_error_lbl.text = ""
	AudioManager.play_click()
	_step1_box.visible = false
	_step2_box.visible = true

func _change_slider(idx: int, delta: int) -> void:
	var used := _slider_values[0] + _slider_values[1] + _slider_values[2] + _slider_values[3]
	var cur := _slider_values[idx]
	if delta > 0:
		if used >= _slider_budget or cur >= 10:
			AudioManager.play_error()
			return
		_slider_values[idx] = cur + 1
	else:
		if cur <= 1:
			AudioManager.play_error()
			return
		_slider_values[idx] = cur - 1
	AudioManager.play_tick()
	_refresh_sliders()

func _refresh_sliders() -> void:
	var used := _slider_values[0] + _slider_values[1] + _slider_values[2] + _slider_values[3]
	var rem := _slider_budget - used
	_budget_lbl.text = "Puntos restantes: %d / %d" % [rem, _slider_budget]
	_budget_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if rem == 0 else ThemeBuilder.COL_AMBER)
	for i in range(4):
		_slider_labels[i].text = "%d / 10" % _slider_values[i]

func _on_finish() -> void:
	var used := _slider_values[0] + _slider_values[1] + _slider_values[2] + _slider_values[3]
	if used != _slider_budget:
		AudioManager.play_error()
		_error_lbl.text = "Asigna exactamente los %d puntos antes de empezar." % _slider_budget
		return

	var fw: Dictionary = _fw_list[_fw_opt.selected]
	var cat: Dictionary = _cat_list[_cat_opt.selected]
	var top: Dictionary = _topic_list[_topic_opt.selected]
	var srv: Dictionary = _srv_list[_srv_opt.selected]

	if mode == "game":
		var lic := int(srv.get("license_cost", 0))
		if GameState.capital < lic:
			AudioManager.play_error()
			_error_lbl.text = "No tienes capital suficiente para esa licencia ($%d)." % lic
			return
		GameState.capital -= lic
	else:
		GameState.active_server_id = str(srv.get("id", "garage_local"))

	AudioManager.play_confirm()
	project_started.emit({
		"mode": mode,
		"name": _name_input.text.strip_edges(),
		"framework_id": str(fw.get("id", "")),
		"framework_name": str(fw.get("name", "")),
		"category_id": str(cat.get("id", "")),
		"category_name": str(cat.get("name", "")),
		"topic_id": str(top.get("id", "")),
		"topic_name": str(top.get("name", "")),
		"platform_or_server_id": str(srv.get("id", "")),
		"platform_or_server_name": str(srv.get("name", "")),
		"sliders": _slider_values.duplicate()
	})
	queue_free()
