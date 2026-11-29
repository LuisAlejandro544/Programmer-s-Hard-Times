## Ventana modular de Investigación de Temas, Tecnologías y Configuración de Motores/Stacks.
##
## Propósito:
## - Investigar nuevos temas para videojuegos y webs gastando dinero y semanas.
## - Investigar tecnologías de motor (compresión, audio FM, 2.5D, física) y web (caché, GZIP, SQL, AJAX).
## - Desbloquear motores populares de la época y stacks web (incluyendo cambiar/ampliar de rama).
## - Equipar tecnologías investigadas dentro de cada motor o stack para mejorar calidad u optimización.
class_name ResearchPopup
extends PanelContainer

signal updated
signal closed

var _tab: String = "topics" # "topics", "techs", "engines"
var _content_box: VBoxContainer
var _status_lbl: Label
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
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)

	var title := Label.new()
	title.text = "Investigación, Temas y Motores"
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

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	root.add_child(_status_lbl)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	root.add_child(tabs)

	for t_def in [
		{"id": "topics", "label": "1. Investigar Temas"},
		{"id": "techs", "label": "2. Tecnologías (Motor y Web)"},
		{"id": "engines", "label": "3. Motores, Stacks y Equipar"}
	]:
		var btn := Button.new()
		btn.text = t_def["label"]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tid: String = t_def["id"]
		btn.pressed.connect(func():
			AudioManager.play_select()
			_tab = tid
			_refresh()
		)
		tabs.add_child(btn)
		_tab_btns[tid] = btn

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_content_box)

	_refresh()

func _refresh() -> void:
	var r_stat := int(GameState.stats.get("research", 3))
	var disc_pct := int(round(clampf(float(r_stat - 3) * 0.8, 0.0, 30.0)))
	_status_lbl.text = "Capital: $%d · %s · Investigación: %d (%d%% descuento en costes)" % [
		GameState.capital, GameState.format_date(), r_stat, disc_pct
	]

	for tid in _tab_btns.keys():
		var b: Button = _tab_btns[tid]
		if tid == _tab:
			ThemeBuilder.style_primary_button(b)
		else:
			b.remove_theme_color_override("font_color")
			b.remove_theme_stylebox_override("normal")

	for ch in _content_box.get_children():
		ch.queue_free()

	if _tab == "topics":
		_build_topics_tab()
	elif _tab == "techs":
		_build_techs_tab()
	else:
		_build_engines_tab()

func _build_topics_tab() -> void:
	_add_section_header("Temas para Videojuegos")
	for t in GameState.catalog.get("GAME_TOPICS", []):
		var tid := str(t.get("id", ""))
		var unlocked := GameState.unlocked_game_topics.has(tid)
		var era := int(t.get("era_year", 1984))
		_add_research_card(
			str(t.get("name", "")),
			"Tema de videojuegos (Disponible desde %d)" % era,
			"",
			unlocked,
			era,
			int(t.get("research_cost", 250)),
			int(t.get("research_weeks", 1)),
			func(): _do_research("game_topic", t)
		)

	_add_section_header("Temas para Servicios Web")
	for wt in GameState.catalog.get("WEB_TOPICS", []):
		var wid := str(wt.get("id", ""))
		var unlocked := GameState.unlocked_web_topics.has(wid)
		var era := int(wt.get("era_year", 1984))
		_add_research_card(
			str(wt.get("name", "")),
			"Tema web (Disponible desde %d)" % era,
			"",
			unlocked,
			era,
			int(wt.get("research_cost", 350)),
			int(wt.get("research_weeks", 2)),
			func(): _do_research("web_topic", wt)
		)

func _build_techs_tab() -> void:
	_add_section_header("Tecnologías para Motores de Videojuegos")
	for tech in GameState.catalog.get("TECHNOLOGIES", []):
		if str(tech.get("branch", "")) != "game":
			continue
		var tid := str(tech.get("id", ""))
		var unlocked := GameState.unlocked_technologies.has(tid)
		var era := int(tech.get("era_year", 1984))
		var extra := "Calidad +%.2f · Peso %+d KB · RAM %+d KB" % [
			float(tech.get("quality_bonus", 0.0)),
			int(tech.get("size_kb", 0)),
			int(tech.get("ram_kb", 0))
		]
		if float(tech.get("opt_bonus", 0.0)) > 0.0:
			extra += " · Optimización +%d%%" % int(round(float(tech.get("opt_bonus", 0.0)) * 100.0))
		_add_research_card(
			str(tech.get("name", "")),
			"%s (%s)" % [str(tech.get("desc", "")), extra],
			"",
			unlocked,
			era,
			int(tech.get("research_cost", 400)),
			int(tech.get("research_weeks", 2)),
			func(): _do_research("tech", tech)
		)

	_add_section_header("Tecnologías para Stacks Web y Servidores")
	for wtech in GameState.catalog.get("TECHNOLOGIES", []):
		if str(wtech.get("branch", "")) != "web":
			continue
		var tid := str(wtech.get("id", ""))
		var unlocked := GameState.unlocked_technologies.has(tid)
		var era := int(wtech.get("era_year", 1984))
		var extra := "Calidad +%.2f · Capacidad/Opt +%d%%" % [
			float(wtech.get("quality_bonus", 0.0)),
			int(round(float(wtech.get("opt_bonus", 0.0)) * 100.0))
		]
		_add_research_card(
			str(wtech.get("name", "")),
			"%s (%s)" % [str(wtech.get("desc", "")), extra],
			"",
			unlocked,
			era,
			int(wtech.get("research_cost", 400)),
			int(wtech.get("research_weeks", 2)),
			func(): _do_research("tech", wtech)
		)

func _build_engines_tab() -> void:
	_add_section_header("Motores de Videojuegos (Desbloquear y Equipar Tecnologías)")
	var unlocked_game_techs: Array = []
	var unlocked_web_techs: Array = []
	for t in GameState.catalog.get("TECHNOLOGIES", []):
		if GameState.unlocked_technologies.has(str(t.get("id", ""))):
			if str(t.get("branch", "")) == "game":
				unlocked_game_techs.append(t)
			else:
				unlocked_web_techs.append(t)

	for fw in GameState.catalog.get("GAME_FRAMEWORKS", []):
		var fid := str(fw.get("id", ""))
		var unlocked := GameState.unlocked_game_frameworks.has(fid)
		var era := int(fw.get("unlock_year", 1984))
		var logo_id := str(fw.get("logo_id", "fw_spritecore"))
		var subtitle := "%s · Base: %s / RAM %s · Slots tech: %d" % [
			str(fw.get("note", "")),
			GameState.format_kb(int(fw.get("base_size_kb", 48))),
			GameState.format_kb(int(fw.get("base_ram_kb", 32))),
			int(fw.get("tech_slots", 3))
		]
		var card := _add_research_card(
			str(fw.get("name", "")),
			subtitle,
			logo_id,
			unlocked,
			era,
			int(fw.get("research_cost", 400)),
			int(fw.get("research_weeks", 2)),
			func(): _do_research("game_framework", fw)
		)
		if unlocked:
			_append_equip_strip(card, fid, int(fw.get("tech_slots", 3)), unlocked_game_techs)

	_add_section_header("Stacks Web (Desbloquear y Equipar Tecnologías)")
	for ws in GameState.catalog.get("WEB_STACKS", []):
		var wid := str(ws.get("id", ""))
		var unlocked := GameState.unlocked_web_stacks.has(wid)
		var era := int(ws.get("unlock_year", 1984))
		var logo_id := str(ws.get("logo_id", "web_hyperserve"))
		var subtitle := "%s · Slots tech: %d" % [str(ws.get("note", "")), int(ws.get("tech_slots", 3))]
		var card := _add_research_card(
			str(ws.get("name", "")),
			subtitle,
			logo_id,
			unlocked,
			era,
			int(ws.get("research_cost", 350)),
			int(ws.get("research_weeks", 2)),
			func(): _do_research("web_stack", ws)
		)
		if unlocked:
			_append_equip_strip(card, wid, int(ws.get("tech_slots", 3)), unlocked_web_techs)

func _append_equip_strip(card: PanelContainer, fw_id: String, max_slots: int, available_techs: Array) -> void:
	var outer := card.get_child(0)
	if not (outer is VBoxContainer):
		return
	var equip_lbl := Label.new()
	var equipped := GameState.get_equipped_techs(fw_id)
	equip_lbl.text = "Tecnologías equipadas (%d / %d):" % [equipped.size(), max_slots]
	equip_lbl.add_theme_font_size_override("font_size", 13)
	equip_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	outer.add_child(equip_lbl)

	if available_techs.is_empty():
		var none_lbl := Label.new()
		none_lbl.text = "Investiga tecnologías en la pestaña 2 para instalarlas en este motor/stack."
		none_lbl.add_theme_font_size_override("font_size", 12)
		none_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		outer.add_child(none_lbl)
		return

	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	outer.add_child(flow)

	for t in available_techs:
		var tid := str(t.get("id", ""))
		var is_on := equipped.has(tid)
		var tb := Button.new()
		tb.text = ("✓ " if is_on else "+ ") + str(t.get("name", ""))
		tb.add_theme_font_size_override("font_size", 12)
		if is_on:
			ThemeBuilder.style_primary_button(tb)
		tb.pressed.connect(func():
			var res := GameState.toggle_engine_tech(fw_id, tid, max_slots)
			if bool(res.get("ok", false)):
				AudioManager.play_select()
				_refresh()
			else:
				AudioManager.play_error()
				_status_lbl.text = str(res.get("reason", "No se pudo equipar."))
		)
		flow.add_child(tb)

func _add_section_header(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	_content_box.add_child(l)

func _add_research_card(
	title_txt: String,
	desc_txt: String,
	logo_id: String,
	unlocked: bool,
	era_year: int,
	base_cost: int,
	weeks: int,
	on_press: Callable
) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel",
		ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_PROFIT if unlocked else ThemeBuilder.COL_BORDER, 8, 1, 10)
	)
	_content_box.add_child(card)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	card.add_child(outer)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	outer.add_child(row)

	if not logo_id.is_empty():
		var logo := TextureRect.new()
		logo.custom_minimum_size = Vector2(40, 40)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logo.texture = GameState.get_logo_texture(logo_id)
		row.add_child(logo)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)

	var name_l := Label.new()
	name_l.text = title_txt
	name_l.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if unlocked else ThemeBuilder.COL_TEXT)
	info.add_child(name_l)

	var desc_l := Label.new()
	desc_l.text = desc_txt
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_l.add_theme_font_size_override("font_size", 13)
	desc_l.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	info.add_child(desc_l)

	var btn := Button.new()
	if unlocked:
		btn.text = "Investigado"
		btn.disabled = true
	elif era_year > GameState.year:
		btn.text = "Año %d" % era_year
		btn.disabled = true
	else:
		var adj_cost := GameState.get_research_adjusted_cost(base_cost)
		btn.text = "Investigar ($%d · %d sem)" % [adj_cost, weeks]
		ThemeBuilder.style_primary_button(btn)
		btn.pressed.connect(on_press)
	row.add_child(btn)
	return card

func _do_research(kind: String, item: Dictionary) -> void:
	var res := GameState.perform_research(kind, item)
	if bool(res.get("ok", false)):
		AudioManager.play_confirm()
		updated.emit()
		_refresh()
	else:
		AudioManager.play_error()
		_status_lbl.text = str(res.get("error", "No se pudo investigar."))
