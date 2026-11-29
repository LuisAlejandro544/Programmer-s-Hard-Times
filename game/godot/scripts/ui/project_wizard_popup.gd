## Asistente de creación de proyectos (Videojuego o Servicio Web).
##
## Propósito:
## - Paso 1: Elegir nombre, motor/stack (con logo Pixel Art), plataforma disponible o servidor,
##   género/categoría, tema investigado y logo del sitio web (si es web).
## - Paso 2: Repartir 24 puntos entre 4 áreas clave y, en videojuegos, visualizar en tiempo real
##   el peso estimado, RAM requerida y optimización frente al equipo común de los usuarios.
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
var _weblogo_opt: OptionButton
var _fw_logo_tex: TextureRect
var _srv_logo_tex: TextureRect
var _info_lbl: Label
var _footprint_lbl: Label
var _error_lbl: Label

var _fw_list: Array = []
var _cat_list: Array = []
var _topic_list: Array = []
var _srv_list: Array = []
var _weblogo_list: Array = []

var _slider_values: Array[int] = [6, 6, 6, 6]
var _slider_labels: Array[Label] = []
var _slider_budget: int = 24
var _budget_lbl: Label

func setup(p_mode: String) -> void:
	mode = p_mode

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(820, 520)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 20))
	_slider_budget = int(GameState.catalog.get("SLIDER_BUDGET", 24))
	_load_options()
	_build_ui()

func _load_options() -> void:
	if mode == "game":
		for f in GameState.catalog.get("GAME_FRAMEWORKS", []):
			if GameState.unlocked_game_frameworks.has(str(f.get("id", ""))):
				_fw_list.append(f)
		_cat_list = GameState.catalog.get("GAME_GENRES", [])
		for t in GameState.catalog.get("GAME_TOPICS", []):
			if GameState.unlocked_game_topics.has(str(t.get("id", ""))):
				_topic_list.append(t)
		_srv_list = GameState.get_available_platforms()
	else:
		for w in GameState.catalog.get("WEB_STACKS", []):
			if GameState.unlocked_web_stacks.has(str(w.get("id", ""))):
				_fw_list.append(w)
		_cat_list = GameState.catalog.get("WEB_CATEGORIES", [])
		for wt in GameState.catalog.get("WEB_TOPICS", []):
			if GameState.unlocked_web_topics.has(str(wt.get("id", ""))):
				_topic_list.append(wt)
		_srv_list = GameState.catalog.get("SERVER_TIERS", [])
		_weblogo_list = GameState.catalog.get("WEB_LOGOS", [])

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Nuevo Videojuego (%d)" % GameState.year if mode == "game" else "Nuevo Servicio Web (%d)" % GameState.year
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

	# PASO 1 dentro de ScrollContainer para soportar escala 80%-125%
	_step1_box = VBoxContainer.new()
	_step1_box.add_theme_constant_override("separation", 10)
	_step1_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_step1_box)

	var s1_scroll := ScrollContainer.new()
	s1_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s1_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step1_box.add_child(s1_scroll)

	var s1_inner := VBoxContainer.new()
	s1_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s1_inner.add_theme_constant_override("separation", 10)
	s1_scroll.add_child(s1_inner)

	s1_inner.add_child(_make_label("Nombre del Proyecto:"))
	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Ej. Galaxia 64" if mode == "game" else "Ej. RedForo 84"
	_name_input.max_length = 28
	s1_inner.add_child(_name_input)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	s1_inner.add_child(grid)

	# Motor o Stack con su logo Pixel Art
	var fw_box := VBoxContainer.new()
	fw_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fw_box.add_child(_make_label("Motor / Framework:" if mode == "game" else "Stack Web:"))
	var fw_row := HBoxContainer.new()
	fw_row.add_theme_constant_override("separation", 8)
	_fw_logo_tex = _make_logo_rect(36)
	fw_row.add_child(_fw_logo_tex)
	_fw_opt = OptionButton.new()
	_fw_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for f in _fw_list:
		var eq_count := GameState.get_equipped_techs(str(f.get("id", ""))).size()
		_fw_opt.add_item("%s (%d tech)" % [str(f.get("name", "")), eq_count])
	_fw_opt.item_selected.connect(func(_i): AudioManager.play_select(); _update_info())
	fw_row.add_child(_fw_opt)
	fw_box.add_child(fw_row)
	grid.add_child(fw_box)

	# Plataforma o Servidor con logo Pixel Art
	var srv_box := VBoxContainer.new()
	srv_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srv_box.add_child(_make_label("Plataforma Objetivo:" if mode == "game" else "Servidor y Base de Datos:"))
	var srv_row := HBoxContainer.new()
	srv_row.add_theme_constant_override("separation", 8)
	_srv_logo_tex = _make_logo_rect(36)
	srv_row.add_child(_srv_logo_tex)
	_srv_opt = OptionButton.new()
	_srv_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for s in _srv_list:
		if mode == "game":
			var cost := int(s.get("license_cost", 0))
			_srv_opt.add_item("%s ($%d lic.)" % [str(s.get("name", "")), cost])
		else:
			var mcost := int(s.get("monthly_cost", 0))
			_srv_opt.add_item("%s ($%d/mes)" % [str(s.get("name", "")), mcost])
	_srv_opt.item_selected.connect(func(_i): AudioManager.play_select(); _update_info())
	srv_row.add_child(_srv_opt)
	srv_box.add_child(srv_row)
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

	# Selector de Logo para Webs
	if mode == "web":
		var wl_box := HBoxContainer.new()
		wl_box.add_theme_constant_override("separation", 10)
		s1_inner.add_child(wl_box)
		wl_box.add_child(_make_label("Logo de tu Web:"))
		_weblogo_opt = OptionButton.new()
		_weblogo_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for wl in _weblogo_list:
			_weblogo_opt.add_item(str(wl.get("name", "")))
		_weblogo_opt.item_selected.connect(func(_i): AudioManager.play_select(); _update_info())
		wl_box.add_child(_weblogo_opt)

	var info_card := PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_BORDER, 8, 1, 10))
	s1_inner.add_child(info_card)

	_info_lbl = Label.new()
	_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	_info_lbl.add_theme_font_size_override("font_size", 13)
	info_card.add_child(_info_lbl)
	_update_info()

	var next_btn := Button.new()
	next_btn.text = "Siguiente: Enfoque Técnico y Peso/Optimización →" if mode == "game" else "Siguiente: Enfoque Técnico y Diseño →"
	next_btn.custom_minimum_size = Vector2(0, 44)
	ThemeBuilder.style_primary_button(next_btn)
	next_btn.pressed.connect(_go_step2)
	_step1_box.add_child(next_btn)

	# PASO 2: Distribución detallada de puntos + Estimación en tiempo real de Peso y Optimización
	_step2_box = VBoxContainer.new()
	_step2_box.add_theme_constant_override("separation", 8)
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

	var s2_scroll := ScrollContainer.new()
	s2_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s2_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step2_box.add_child(s2_scroll)

	var s2_list := VBoxContainer.new()
	s2_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s2_list.add_theme_constant_override("separation", 8)
	s2_scroll.add_child(s2_list)

	var slider_defs := _get_slider_defs()
	for i in range(4):
		var sd: Dictionary = slider_defs[i]
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		s2_list.add_child(box)

		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 10)
		box.add_child(r)

		var l := Label.new()
		l.text = sd["label"]
		l.custom_minimum_size = Vector2(220, 0)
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

	if mode == "game":
		var fp_card := PanelContainer.new()
		fp_card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_BORDER, 8, 1, 10))
		s2_list.add_child(fp_card)
		_footprint_lbl = Label.new()
		_footprint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_footprint_lbl.add_theme_font_size_override("font_size", 13)
		fp_card.add_child(_footprint_lbl)

	_refresh_sliders()

	var nav2 := HBoxContainer.new()
	nav2.add_theme_constant_override("separation", 12)
	_step2_box.add_child(nav2)

	var back_s2 := Button.new()
	back_s2.text = "← Atrás"
	back_s2.custom_minimum_size = Vector2(130, 44)
	back_s2.pressed.connect(func():
		AudioManager.play_back()
		_step2_box.visible = false
		_step1_box.visible = true
	)
	nav2.add_child(back_s2)

	var build_btn := Button.new()
	build_btn.text = "Comenzar Desarrollo"
	build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_btn.custom_minimum_size = Vector2(0, 44)
	ThemeBuilder.style_primary_button(build_btn)
	build_btn.pressed.connect(_on_finish)
	nav2.add_child(build_btn)

	_error_lbl = Label.new()
	_error_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_ALERT)
	root.add_child(_error_lbl)

func _make_logo_rect(sz: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return tr

func _get_slider_defs() -> Array:
	if mode == "game":
		return [
			{"label": "Diseño y Mecánicas", "desc": "Reglas, ritmo, niveles y profundidad jugable."},
			{"label": "Motor y Programación", "desc": "Lógica, IA de enemigos y uso de CPU."},
			{"label": "Gráficos, Mundo y Sonido", "desc": "Pixel art, audio y consumo de memoria/peso."},
			{"label": "Pulido y Optimización", "desc": "Compresión de peso, RAM eficiente y estabilidad."},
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
	if not _fw_list.is_empty() and _fw_opt != null:
		var fw: Dictionary = _fw_list[_fw_opt.selected]
		_fw_logo_tex.texture = GameState.get_logo_texture(str(fw.get("logo_id", "fw_spritecore")))

	if _srv_list.is_empty() or _srv_opt == null:
		return
	var s: Dictionary = _srv_list[_srv_opt.selected]
	if mode == "game":
		_srv_logo_tex.texture = GameState.get_logo_texture(str(s.get("logo_id", "plat_commobox64")))
		_info_lbl.text = "%s\nCPU: %s (Pot. máx %d) · GPU: %s (Pot. máx %d)\nRAM común usuarios: %s (Máx: %s) · Almacenamiento común: %s (Máx: %s)" % [
			str(s.get("note", "")),
			str(s.get("cpu_label", "")),
			int(s.get("cpu_max_power", 28)),
			str(s.get("gpu_label", "")),
			int(s.get("gpu_max_power", 22)),
			GameState.format_kb(int(s.get("ram_common_kb", 64))),
			GameState.format_kb(int(s.get("ram_max_kb", 64))),
			GameState.format_kb(int(s.get("storage_common_kb", 170))),
			GameState.format_kb(int(s.get("storage_max_kb", 340)))
		]
	else:
		if _weblogo_opt != null and not _weblogo_list.is_empty():
			var wl: Dictionary = _weblogo_list[_weblogo_opt.selected]
			_srv_logo_tex.texture = GameState.get_logo_texture(str(wl.get("id", "weblogo_globe")))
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
	_refresh_sliders()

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
	_update_footprint_preview()

func _update_footprint_preview() -> void:
	if mode != "game" or _footprint_lbl == null or _fw_list.is_empty() or _srv_list.is_empty() or GameState.sim_core == null:
		return
	var fw: Dictionary = _fw_list[_fw_opt.selected]
	var plat: Dictionary = _srv_list[_srv_opt.selected]
	var fw_id := str(fw.get("id", ""))
	var payload := {
		"framework_id": fw_id,
		"platform_id": str(plat.get("id", "commobox_64")),
		"slider_tech": _slider_values[1],
		"slider_sound_art": _slider_values[2],
		"slider_polish": _slider_values[3],
		"equipped_techs": GameState.get_equipped_techs(fw_id),
		"stats": GameState.stats
	}
	var raw: String = GameState.sim_core.call("call_lua_rule_json", "estimate_game_footprint", JSON.stringify(payload))
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var ok_common := bool(parsed.get("fits_common_ram", true)) and bool(parsed.get("fits_common_storage", true)) and bool(parsed.get("fits_cpu", true)) and bool(parsed.get("fits_gpu", true))
	_footprint_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if ok_common else ThemeBuilder.COL_AMBER)
	_footprint_lbl.text = "Estimación técnica: Peso %s (Común: %s) · RAM %s (Común: %s) · Optimización: %d%%\n%s" % [
		GameState.format_kb(int(parsed.get("size_kb", 48))),
		GameState.format_kb(int(plat.get("storage_common_kb", 170))),
		GameState.format_kb(int(parsed.get("ram_kb", 32))),
		GameState.format_kb(int(plat.get("ram_common_kb", 64))),
		int(parsed.get("optimization_pct", 50)),
		str(parsed.get("fit_summary", ""))
	]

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

	var extra_cost := int(fw.get("cost", 0))
	if mode == "game":
		var lic := int(srv.get("license_cost", 0)) + extra_cost
		if GameState.capital < lic:
			AudioManager.play_error()
			_error_lbl.text = "No tienes capital suficiente para licencia y motor ($%d)." % lic
			return
		GameState.capital -= lic
	else:
		if extra_cost > 0 and GameState.capital < extra_cost:
			AudioManager.play_error()
			_error_lbl.text = "No tienes capital suficiente para ese stack ($%d)." % extra_cost
			return
		GameState.capital -= extra_cost
		GameState.active_server_id = str(srv.get("id", "garage_local"))

	var chosen_logo := str(fw.get("logo_id", "fw_spritecore"))
	if mode == "web" and _weblogo_opt != null and not _weblogo_list.is_empty():
		chosen_logo = str(_weblogo_list[_weblogo_opt.selected].get("id", "weblogo_globe"))

	AudioManager.play_confirm()
	project_started.emit({
		"mode": mode,
		"name": _name_input.text.strip_edges(),
		"framework_id": str(fw.get("id", "")),
		"framework_name": str(fw.get("name", "")),
		"logo_id": chosen_logo,
		"category_id": str(cat.get("id", "")),
		"category_name": str(cat.get("name", "")),
		"topic_id": str(top.get("id", "")),
		"topic_name": str(top.get("name", "")),
		"platform_or_server_id": str(srv.get("id", "")),
		"platform_or_server_name": str(srv.get("name", "")),
		"sliders": _slider_values.duplicate()
	})
	queue_free()
