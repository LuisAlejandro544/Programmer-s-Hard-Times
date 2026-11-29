## Ventana emergente para gestionar Servidores/Bases de Datos o revisar Portafolio y Venta de Webs.
##
## Propósito:
## - Permitir alquilar un servidor dedicado o servidor + base de datos SQL para soportar webs.
## - Mostrar historial de juegos/webs lanzados y permitir vender una web activa por dinero inmediato.
class_name ServersPortfolioPopup
extends PanelContainer

signal updated
signal closed

var tab_mode: String = "servers" # "servers" o "portfolio"
var _content_box: VBoxContainer

func setup(p_tab: String) -> void:
	tab_mode = p_tab

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(740, 460)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 22))
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Servidores y Costes" if tab_mode == "servers" else "Portafolio y Webs Activas"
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

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_box)

	_refresh_content()

func _refresh_content() -> void:
	for ch in _content_box.get_children():
		ch.queue_free()

	if tab_mode == "servers":
		var rent := int(GameState.catalog.get("MONTHLY_GARAGE_RENT", 150))
		var info := Label.new()
		info.text = "Alquiler mensual del garaje: $%d/mes · Coste total actual: $%d/mes" % [rent, GameState.get_monthly_upkeep()]
		info.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		_content_box.add_child(info)

		for s in GameState.catalog.get("SERVER_TIERS", []):
			var sid := str(s.get("id", ""))
			var is_cur := sid == GameState.active_server_id
			var card := PanelContainer.new()
			card.add_theme_stylebox_override(
				"panel",
				ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_AMBER if is_cur else ThemeBuilder.COL_BORDER, 8, 2 if is_cur else 1, 12)
			)
			_content_box.add_child(card)

			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			card.add_child(row)

			var v := VBoxContainer.new()
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(v)

			var n := Label.new()
			n.text = "%s — $%d/mes · Cap: %d usuarios" % [str(s.get("name", "")), int(s.get("monthly_cost", 0)), int(s.get("capacity", 0))]
			n.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER if is_cur else ThemeBuilder.COL_TEXT)
			v.add_child(n)

			var d := Label.new()
			d.text = str(s.get("note", ""))
			d.add_theme_font_size_override("font_size", 13)
			d.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
			v.add_child(d)

			var btn := Button.new()
			btn.text = "En Uso" if is_cur else "Contratar"
			btn.disabled = is_cur
			if not is_cur:
				ThemeBuilder.style_primary_button(btn)
			btn.pressed.connect(func():
				GameState.active_server_id = sid
				AudioManager.play_confirm()
				GameState.save_game()
				updated.emit()
				_refresh_content()
			)
			row.add_child(btn)
	else:
		if not GameState.active_webs.is_empty():
			var w_head := Label.new()
			w_head.text = "Servicios Web Activos (generan ingresos cada mes o puedes venderlos):"
			w_head.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
			_content_box.add_child(w_head)

			for idx in range(GameState.active_webs.size()):
				var w: Dictionary = GameState.active_webs[idx]
				var card := PanelContainer.new()
				card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_PROFIT, 8, 1, 12))
				_content_box.add_child(card)

				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				card.add_child(row)

				var wlogo := TextureRect.new()
				wlogo.custom_minimum_size = Vector2(36, 36)
				wlogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				wlogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				wlogo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				wlogo.texture = GameState.get_logo_texture(str(w.get("logo_id", "weblogo_globe")))
				row.add_child(wlogo)

				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "%s (%s) · ★ %.1f · +$%d/mes" % [
					str(w.get("name", "")),
					str(w.get("category", "")),
					float(w.get("stars", 5.0)),
					int(w.get("monthly_revenue", 0))
				]
				row.add_child(lbl)

				var buyout := int(w.get("buyout_price", 500))
				var sell_b := Button.new()
				sell_b.text = "Vender ($%d)" % buyout
				ThemeBuilder.style_primary_button(sell_b)
				sell_b.pressed.connect(func():
					GameState.capital += buyout
					GameState.active_webs.remove_at(idx)
					AudioManager.play_coin()
					GameState.save_game()
					updated.emit()
					_refresh_content()
				)
				row.add_child(sell_b)

		var h_head := Label.new()
		h_head.text = "Historial de Proyectos Lanzados:"
		h_head.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT)
		_content_box.add_child(h_head)

		if GameState.projects_history.is_empty():
			var empty := Label.new()
			empty.text = "Aún no has lanzado ningún juego ni web. Toca el garaje para empezar."
			empty.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
			_content_box.add_child(empty)
		else:
			for p in GameState.projects_history:
				var item := PanelContainer.new()
				item.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL_DARK, ThemeBuilder.COL_BORDER, 6, 1, 10))
				_content_box.add_child(item)
				var hrow := HBoxContainer.new()
				hrow.add_theme_constant_override("separation", 10)
				item.add_child(hrow)

				var plogo := TextureRect.new()
				plogo.custom_minimum_size = Vector2(28, 28)
				plogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				plogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				plogo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				var def_logo := "fw_spritecore" if str(p.get("mode", "")) == "game" else "weblogo_globe"
				plogo.texture = GameState.get_logo_texture(str(p.get("logo_id", def_logo)))
				hrow.add_child(plogo)

				var l := Label.new()
				var kind := "Juego" if str(p.get("mode", "")) == "game" else "Web"
				l.text = "[%s] %s · %s / %s · ★ %.1f/10 · %s" % [
					kind,
					str(p.get("name", "")),
					str(p.get("category", "")),
					str(p.get("topic", "")),
					float(p.get("stars", 0.0)),
					str(p.get("date", ""))
				]
				hrow.add_child(l)
