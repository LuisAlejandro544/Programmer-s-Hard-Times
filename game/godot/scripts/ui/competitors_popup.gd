## Ventana modular de Competidores, Hardware por Época y Noticias del Mercado.
##
## Propósito:
## - Mostrar las empresas rivales (nombres inventados + logos Pixel Art) con su especialidad,
##   su CAPITAL ESTIMADO (nunca el capital real exacto) y su último lanzamiento (con logo si es web).
## - Mostrar todas las plataformas/PCs del mercado con sus especificaciones detalladas:
##   CPU, GPU, RAM común y máxima, y Almacenamiento común y máximo.
## - Mostrar el boletín reciente de lanzamientos rivales y apariciones de nuevo hardware.
class_name CompetitorsPopup
extends PanelContainer

signal closed

var _tab: String = "companies" # "companies", "hardware", "news"
var _content_box: VBoxContainer
var _tab_btns: Dictionary = {}

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(860, 520)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 20))
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Mercado, Competencia y Hardware"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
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

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	root.add_child(tabs)

	for t_def in [
		{"id": "companies", "label": "Empresas Competidoras"},
		{"id": "hardware", "label": "PCs, Consolas y Specs"},
		{"id": "news", "label": "Noticias del Sector"}
	]:
		var b := Button.new()
		b.text = t_def["label"]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tid: String = t_def["id"]
		b.pressed.connect(func():
			AudioManager.play_select()
			_tab = tid
			_refresh()
		)
		tabs.add_child(b)
		_tab_btns[tid] = b

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_box)

	_refresh()

func _refresh() -> void:
	for tid in _tab_btns.keys():
		var b: Button = _tab_btns[tid]
		if tid == _tab:
			ThemeBuilder.style_primary_button(b)
		else:
			b.remove_theme_color_override("font_color")
			b.remove_theme_stylebox_override("normal")

	for ch in _content_box.get_children():
		ch.queue_free()

	if _tab == "companies":
		_render_companies()
	elif _tab == "hardware":
		_render_hardware()
	else:
		_render_news()

func _render_companies() -> void:
	var note := Label.new()
	note.text = "Nota: El capital mostrado es una estimación de mercado aproximada, no el saldo real de cada empresa."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	_content_box.add_child(note)

	for comp in GameState.competitors_state:
		var active := bool(comp.get("active", false))
		var card := PanelContainer.new()
		card.add_theme_stylebox_override(
			"panel",
			ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_AMBER if active else ThemeBuilder.COL_BORDER, 8, 1, 12)
		)
		_content_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var logo := TextureRect.new()
		logo.custom_minimum_size = Vector2(48, 48)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logo.texture = GameState.get_logo_texture(str(comp.get("logo_id", "")))
		row.add_child(logo)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 4)
		row.add_child(v)

		var spec_txt := "Videojuegos" if str(comp.get("specialty", "game")) == "game" else "Servicios Web"
		var head := Label.new()
		if active:
			head.text = "%s · [%s] · Capital estimado: ~$%d" % [
				str(comp.get("name", "")),
				spec_txt,
				int(comp.get("estimated_capital", 0))
			]
		else:
			head.text = "%s · [%s] · Se fundará en %d" % [
				str(comp.get("name", "")),
				spec_txt,
				int(comp.get("founded_year", 1990))
			]
		head.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER if active else ThemeBuilder.COL_TEXT_MUTED)
		v.add_child(head)

		var desc := Label.new()
		desc.text = str(comp.get("desc", ""))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		v.add_child(desc)

		if active:
			var rel = comp.get("last_release", null)
			if typeof(rel) == TYPE_DICTIONARY and not rel.is_empty():
				var rel_row := HBoxContainer.new()
				rel_row.add_theme_constant_override("separation", 8)
				v.add_child(rel_row)

				if str(rel.get("mode", "")) == "web":
					var wlogo := TextureRect.new()
					wlogo.custom_minimum_size = Vector2(24, 24)
					wlogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					wlogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					wlogo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					wlogo.texture = GameState.get_logo_texture(str(rel.get("logo_id", "weblogo_globe")))
					rel_row.add_child(wlogo)

				var rel_lbl := Label.new()
				rel_lbl.text = "Último lanzamiento (%d totales): \"%s\" · ★ %.1f/10 (%d)" % [
					int(comp.get("releases_count", 0)),
					str(rel.get("title", "")),
					float(rel.get("stars", 5.0)),
					int(rel.get("year", GameState.year))
				]
				rel_lbl.add_theme_font_size_override("font_size", 13)
				rel_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT)
				rel_row.add_child(rel_lbl)
			else:
				var prep := Label.new()
				prep.text = "Lanzamientos: 0 (En desarrollo inicial...)"
				prep.add_theme_font_size_override("font_size", 13)
				prep.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
				v.add_child(prep)

func _render_hardware() -> void:
	for p in GameState.catalog.get("PLATFORMS", []):
		var ryear := int(p.get("release_year", 1984))
		var released := ryear <= GameState.year
		var card := PanelContainer.new()
		card.add_theme_stylebox_override(
			"panel",
			ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_PROFIT if released else ThemeBuilder.COL_BORDER, 8, 1, 12)
		)
		_content_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var logo := TextureRect.new()
		logo.custom_minimum_size = Vector2(48, 48)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logo.texture = GameState.get_logo_texture(str(p.get("logo_id", "plat_commobox64")))
		row.add_child(logo)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 3)
		row.add_child(v)

		var h := Label.new()
		h.text = "%s (%d) · %s · %s" % [
			str(p.get("name", "")),
			ryear,
			str(p.get("category", "")),
			"DISPONIBLE" if released else "Llega en %d" % ryear
		]
		h.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER if released else ThemeBuilder.COL_TEXT_MUTED)
		v.add_child(h)

		var specs := Label.new()
		specs.text = "CPU: %s (Pot. máx %d) · GPU: %s (Pot. máx %d)" % [
			str(p.get("cpu_label", "")),
			int(p.get("cpu_max_power", 0)),
			str(p.get("gpu_label", "")),
			int(p.get("gpu_max_power", 0))
		]
		specs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		specs.add_theme_font_size_override("font_size", 13)
		v.add_child(specs)

		var mem := Label.new()
		mem.text = "RAM común: %s (Máx: %s) · Almacenamiento común: %s (Máx: %s) · Licencia: $%d" % [
			GameState.format_kb(int(p.get("ram_common_kb", 64))),
			GameState.format_kb(int(p.get("ram_max_kb", 64))),
			GameState.format_kb(int(p.get("storage_common_kb", 170))),
			GameState.format_kb(int(p.get("storage_max_kb", 340))),
			int(p.get("license_cost", 0))
		]
		mem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mem.add_theme_font_size_override("font_size", 13)
		mem.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		v.add_child(mem)

func _render_news() -> void:
	if GameState.market_news.is_empty():
		var empty := Label.new()
		empty.text = "Aún no hay novedades recientes. Desarrolla o investiga para que avance el mercado."
		empty.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		_content_box.add_child(empty)
		return
	for n in GameState.market_news:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_BORDER, 6, 1, 10))
		_content_box.add_child(card)
		var l := Label.new()
		l.text = str(n)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 14)
		card.add_child(l)
