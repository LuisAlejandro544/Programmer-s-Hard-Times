## Pantalla de creación y personalización del programador.
##
## Propósito:
## - Personalizar visualmente al personaje en Pixel Art (piel, peinado, color, camisa, accesorio).
## - Asignar los puntos iniciales en 7 atributos (Diseño, Programación, Velocidad,
##   Investigación, Arreglo de bugs, Sistemas y Producto), con tope máximo de 50 por atributo.
## - Elegir el lenguaje de programación experto (determina si inicia creando videojuegos o webs).
## - Usar contenedores con scroll para garantizar lectura cómoda sin superposiciones al escalar la UI.
extends Control

const STAT_DEFS := [
	{"key": "design", "label": "Diseño", "desc": "Calidad de mecánicas, interfaz y experiencia."},
	{"key": "programming", "label": "Programación", "desc": "Solidez técnica y menor generación de bugs."},
	{"key": "speed", "label": "Velocidad", "desc": "Rapidez al escribir código y avanzar semanas."},
	{"key": "research", "label": "Investigación", "desc": "Aprovechamiento de combinaciones y nuevas ideas."},
	{"key": "bugfix", "label": "Arreglo de bugs", "desc": "Eficacia al depurar errores antes de lanzar."},
	{"key": "systems", "label": "Sistemas", "desc": "Optimización de memoria, motores, redes y bases de datos."},
	{"key": "product", "label": "Producto", "desc": "Sonido, presentación comercial y alcance del proyecto."},
]

const SKIN_NAMES := ["Claro", "Trigueño", "Moreno", "Oscuro"]
const HAIR_STYLE_NAMES := ["Corto clásico", "Despeinado", "Largo", "Bajo"]
const HAIR_COLOR_NAMES := ["Negro", "Castaño", "Rubio", "Cobrizo", "Plata"]
const SHIRT_NAMES := ["Azul pizarra", "Terracota", "Verde salvia", "Ámbar", "Violeta"]
const ACCESSORY_NAMES := ["Ninguno", "Gafas", "Gorra retro", "Audífonos"]

var _name_input: LineEdit
var _lang_option: OptionButton
var _lang_desc_label: Label
var _preview_tex: TextureRect
var _points_label: Label
var _error_label: Label
var _stat_bars: Dictionary = {}
var _stat_val_labels: Dictionary = {}

var _appearance: Dictionary = {
	"skin": 0,
	"hair_style": 1,
	"hair_color": 0,
	"shirt_color": 0,
	"accessory": 1
}
var _stats: Dictionary = {}
var _points_left: int = 24
var _max_stat: int = 50
var _base_stat: int = 3
var _languages: Array = []
var _anim_timer: float = 0.0
var _anim_frame: int = 0

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	_max_stat = int(GameState.catalog.get("MAX_STAT_CAP", 50))
	_base_stat = int(GameState.catalog.get("INITIAL_STAT_BASE", 3))
	_points_left = int(GameState.catalog.get("INITIAL_STAT_POINTS", 24))
	_languages = GameState.catalog.get("LANGUAGES", [])

	for s in STAT_DEFS:
		_stats[s["key"]] = _base_stat

	_build_ui()
	_refresh_preview()
	_refresh_stats_ui()
	_on_lang_selected(0)

func _process(delta: float) -> void:
	_anim_timer += delta
	if _anim_timer >= 0.25:
		_anim_timer = 0.0
		_anim_frame = (_anim_frame + 1) % 3
		_refresh_preview()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = ThemeBuilder.COL_BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(main_vbox)

	# Encabezado
	var header := HBoxContainer.new()
	main_vbox.add_child(header)

	var back_btn := Button.new()
	back_btn.text = "← Menú Principal"
	back_btn.pressed.connect(func():
		AudioManager.play_back()
		GameState.go_to_scene("res://scenes/main_menu.tscn", "Volviendo al menú principal...")
	)
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "  Crear Programador · Año 1984"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	header.add_child(title)

	var start_cap := Label.new()
	start_cap.text = "Capital Inicial: $2,500"
	start_cap.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT)
	start_cap.add_theme_font_size_override("font_size", 18)
	header.add_child(start_cap)

	# Cuerpo dividido en dos columnas (horizontal)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 18)
	main_vbox.add_child(columns)

	# COLUMNA IZQUIERDA: Apariencia y Lenguaje Experto (con ScrollContainer interno)
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_child(left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	var left_vbox := VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 10)
	left_scroll.add_child(left_vbox)

	var top_profile := HBoxContainer.new()
	top_profile.add_theme_constant_override("separation", 14)
	left_vbox.add_child(top_profile)

	var sprite_box := PanelContainer.new()
	sprite_box.custom_minimum_size = Vector2(118, 118)
	sprite_box.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_AMBER, 10, 2, 10))
	top_profile.add_child(sprite_box)

	_preview_tex = TextureRect.new()
	_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite_box.add_child(_preview_tex)

	var identity_vbox := VBoxContainer.new()
	identity_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_vbox.add_theme_constant_override("separation", 6)
	top_profile.add_child(identity_vbox)

	var name_lbl := Label.new()
	name_lbl.text = "Nombre del Programador:"
	identity_vbox.add_child(name_lbl)

	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Ej. Elena Vance"
	_name_input.text = "Alex"
	_name_input.max_length = 22
	identity_vbox.add_child(_name_input)

	var lang_lbl := Label.new()
	lang_lbl.text = "Lenguaje Experto (Especialidad inicial):"
	identity_vbox.add_child(lang_lbl)

	_lang_option = OptionButton.new()
	for l in _languages:
		var spec_tag := "[Juegos]" if str(l.get("specialty", "")) == "game" else "[Web]"
		_lang_option.add_item("%s %s" % [str(l.get("name", "")), spec_tag])
	_lang_option.item_selected.connect(_on_lang_selected)
	identity_vbox.add_child(_lang_option)

	var lang_card := PanelContainer.new()
	lang_card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_BORDER, 8, 1, 10))
	left_vbox.add_child(lang_card)

	_lang_desc_label = Label.new()
	_lang_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lang_desc_label.add_theme_font_size_override("font_size", 14)
	_lang_desc_label.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	lang_card.add_child(_lang_desc_label)

	var custom_lbl := Label.new()
	custom_lbl.text = "Personalización Visual (Pixel Art):"
	custom_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	left_vbox.add_child(custom_lbl)

	left_vbox.add_child(_make_cycle_row("Tono de piel", "skin", SKIN_NAMES))
	left_vbox.add_child(_make_cycle_row("Peinado", "hair_style", HAIR_STYLE_NAMES))
	left_vbox.add_child(_make_cycle_row("Color de pelo", "hair_color", HAIR_COLOR_NAMES))
	left_vbox.add_child(_make_cycle_row("Camisa", "shirt_color", SHIRT_NAMES))
	left_vbox.add_child(_make_cycle_row("Accesorio", "accessory", ACCESSORY_NAMES))

	# COLUMNA DERECHA: 7 Atributos en ScrollContainer + barra inferior fija sin solapamientos
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_vbox)

	var stat_header := HBoxContainer.new()
	right_vbox.add_child(stat_header)

	var st_title := Label.new()
	st_title.text = "Atributos (Tope Máximo: 50)"
	st_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_title.add_theme_font_size_override("font_size", 19)
	st_title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	stat_header.add_child(st_title)

	_points_label = Label.new()
	_points_label.add_theme_font_size_override("font_size", 17)
	stat_header.add_child(_points_label)

	var stats_scroll := ScrollContainer.new()
	stats_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stats_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(stats_scroll)

	var stats_list := VBoxContainer.new()
	stats_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_list.add_theme_constant_override("separation", 8)
	stats_scroll.add_child(stats_list)

	for s in STAT_DEFS:
		var key: String = s["key"]
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		stats_list.add_child(row)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 8)
		row.add_child(top_r)

		var lbl := Label.new()
		lbl.text = s["label"]
		lbl.custom_minimum_size = Vector2(145, 0)
		top_r.add_child(lbl)

		var minus_btn := Button.new()
		minus_btn.text = "-"
		minus_btn.custom_minimum_size = Vector2(38, 32)
		minus_btn.pressed.connect(_adjust_stat.bind(key, -1))
		top_r.add_child(minus_btn)

		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = _max_stat
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 22)
		top_r.add_child(bar)
		_stat_bars[key] = bar

		var plus_btn := Button.new()
		plus_btn.text = "+"
		plus_btn.custom_minimum_size = Vector2(38, 32)
		plus_btn.pressed.connect(_adjust_stat.bind(key, 1))
		top_r.add_child(plus_btn)

		var val_lbl := Label.new()
		val_lbl.custom_minimum_size = Vector2(58, 0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		top_r.add_child(val_lbl)
		_stat_val_labels[key] = val_lbl

		var desc := Label.new()
		desc.text = s["desc"]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		row.add_child(desc)

	var sep := HSeparator.new()
	right_vbox.add_child(sep)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 12)
	right_vbox.add_child(bottom_row)

	_error_label = Label.new()
	_error_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error_label.add_theme_color_override("font_color", ThemeBuilder.COL_ALERT)
	bottom_row.add_child(_error_label)

	var confirm_btn := Button.new()
	confirm_btn.text = "Comenzar en el Garaje →"
	confirm_btn.custom_minimum_size = Vector2(250, 46)
	ThemeBuilder.style_primary_button(confirm_btn)
	confirm_btn.pressed.connect(_on_confirm)
	bottom_row.add_child(confirm_btn)

func _make_cycle_row(title_txt: String, key: String, options: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var lbl := Label.new()
	lbl.text = title_txt
	lbl.custom_minimum_size = Vector2(128, 0)
	row.add_child(lbl)

	var val_lbl := Label.new()
	val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_lbl.text = options[int(_appearance[key]) % options.size()]

	var prev_btn := Button.new()
	prev_btn.text = "<"
	prev_btn.custom_minimum_size = Vector2(40, 32)
	prev_btn.pressed.connect(func():
		AudioManager.play_select()
		_appearance[key] = (int(_appearance[key]) - 1 + options.size()) % options.size()
		val_lbl.text = options[int(_appearance[key])]
		_refresh_preview()
	)
	row.add_child(prev_btn)
	row.add_child(val_lbl)

	var next_btn := Button.new()
	next_btn.text = ">"
	next_btn.custom_minimum_size = Vector2(40, 32)
	next_btn.pressed.connect(func():
		AudioManager.play_select()
		_appearance[key] = (int(_appearance[key]) + 1) % options.size()
		val_lbl.text = options[int(_appearance[key])]
		_refresh_preview()
	)
	row.add_child(next_btn)
	return row

func _refresh_preview() -> void:
	if GameState.sprite_factory == null:
		return
	var bytes: PackedByteArray = GameState.sprite_factory.call(
		"generate_character_bytes",
		int(_appearance["skin"]),
		int(_appearance["hair_style"]),
		int(_appearance["hair_color"]),
		int(_appearance["shirt_color"]),
		int(_appearance["accessory"]),
		_anim_frame
	)
	_preview_tex.texture = GameState.make_texture_from_bytes(bytes, 32, 32)

func _adjust_stat(key: String, delta: int) -> void:
	var cur := int(_stats[key])
	if delta > 0:
		if _points_left <= 0 or cur >= _max_stat:
			AudioManager.play_error()
			return
		_stats[key] = cur + 1
		_points_left -= 1
		AudioManager.play_tick()
	else:
		if cur <= _base_stat:
			AudioManager.play_error()
			return
		_stats[key] = cur - 1
		_points_left += 1
		AudioManager.play_tick()
	_refresh_stats_ui()

func _refresh_stats_ui() -> void:
	_points_label.text = "Puntos libres: %d" % _points_left
	_points_label.add_theme_color_override(
		"font_color",
		ThemeBuilder.COL_AMBER if _points_left > 0 else ThemeBuilder.COL_PROFIT
	)
	for s in STAT_DEFS:
		var key: String = s["key"]
		var v := int(_stats[key])
		_stat_bars[key].value = v
		_stat_val_labels[key].text = "%d / %d" % [v, _max_stat]

func _on_lang_selected(idx: int) -> void:
	if idx < 0 or idx >= _languages.size():
		return
	AudioManager.play_select()
	var lang: Dictionary = _languages[idx]
	var spec_txt := "VIDEOJUEGOS" if str(lang.get("specialty", "")) == "game" else "SERVICIOS WEB"
	_lang_desc_label.text = "Especialidad: %s · Framework desbloqueado: %s\n%s" % [
		spec_txt,
		str(lang.get("framework_name", "")),
		str(lang.get("desc", ""))
	]

func _on_confirm() -> void:
	var p_name := _name_input.text.strip_edges()
	if p_name.is_empty():
		AudioManager.play_error()
		_error_label.text = "Escribe un nombre para tu programador."
		return
	if _languages.is_empty():
		AudioManager.play_error()
		_error_label.text = "Error: catálogo Lua no cargado."
		return

	if GameState.sim_core != null:
		var valid: bool = GameState.sim_core.call(
			"validate_initial_stats",
			int(_stats["design"]),
			int(_stats["programming"]),
			int(_stats["speed"]),
			int(_stats["research"]),
			int(_stats["bugfix"]),
			int(_stats["systems"]),
			int(_stats["product"])
		)
		if not valid:
			AudioManager.play_error()
			_error_label.text = "Distribución de puntos inválida."
			return

	var lang: Dictionary = _languages[_lang_option.selected]
	AudioManager.play_confirm()
	GameState.start_new_game(p_name, _appearance, _stats, lang)
	GameState.go_to_scene("res://scenes/garage_world.tscn", "Instalando tu equipo en el garaje de 1984...")
