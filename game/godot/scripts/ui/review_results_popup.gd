## Ventana emergente de críticas estructuradas (1 a 10 estrellas) y cierre comercial.
##
## Propósito:
## - Mostrar las reseñas deterministas calculadas por Lua 5.5.1 (sin aleatoriedad).
## - Para videojuegos: 4 medios especializados con estrellas 1-10, motivo de cada nota,
##   unidades vendidas y ganancia neta.
## - Para servicios web: auditoría técnica/UX/comercial (1-10 estrellas), usuarios activos
##   frente a capacidad del servidor, y elección entre mantenerla (ingresos/mes) o venderla.
class_name ReviewResultsPopup
extends PanelContainer

signal closed

var _mode: String = "game"
var _project_cfg: Dictionary = {}
var _eval_data: Dictionary = {}

func setup(p_mode: String, p_cfg: Dictionary, p_eval: Dictionary) -> void:
	_mode = p_mode
	_project_cfg = p_cfg
	_eval_data = p_eval

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(780, 500)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 22))
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var avg := float(_eval_data.get("average_stars", 5.0))
	var title := Label.new()
	title.text = "Resultados: %s" % str(_project_cfg.get("name", ""))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	header.add_child(title)

	var avg_lbl := Label.new()
	avg_lbl.text = "★ %.1f / 10" % avg
	avg_lbl.add_theme_font_size_override("font_size", 24)
	avg_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if avg >= 6.5 else ThemeBuilder.COL_AMBER)
	header.add_child(avg_lbl)

	# Lista de críticas estructuradas
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	var critics_vbox := VBoxContainer.new()
	critics_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	critics_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(critics_vbox)

	for c in _eval_data.get("critics", []):
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_BG_DEEP, ThemeBuilder.COL_BORDER, 8, 1, 10))
		critics_vbox.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var ch := HBoxContainer.new()
		cv.add_child(ch)

		var cname := Label.new()
		cname.text = "%s (%s)" % [str(c.get("name", "")), str(c.get("focus", ""))]
		cname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cname.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
		ch.add_child(cname)

		var stars := float(c.get("stars", 5.0))
		var cstars := Label.new()
		cstars.text = _format_stars(stars)
		cstars.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if stars >= 7.0 else ThemeBuilder.COL_TEXT)
		ch.add_child(cstars)

		var comment := Label.new()
		comment.text = str(c.get("comment", ""))
		comment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		comment.add_theme_font_size_override("font_size", 14)
		comment.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
		cv.add_child(comment)

	# Resumen financiero y botones de acción
	var footer_panel := PanelContainer.new()
	footer_panel.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL_DARK, ThemeBuilder.COL_BORDER, 8, 1, 12))
	root.add_child(footer_panel)

	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 10)
	footer_panel.add_child(fv)

	if _mode == "game":
		var units := int(_eval_data.get("units_sold", 0))
		var profit := int(_eval_data.get("net_profit", 0))
		var summary := Label.new()
		summary.text = "Copias vendidas en %s: %d · Ingreso neto recibido: +$%d" % [
			str(_project_cfg.get("platform_or_server_name", "CommoBox 64")),
			units,
			profit
		]
		summary.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT)
		fv.add_child(summary)

		var ok_btn := Button.new()
		ok_btn.text = "Cobrar y Volver al Garaje"
		ThemeBuilder.style_primary_button(ok_btn)
		ok_btn.pressed.connect(func():
			GameState.capital += profit
			_record_history(avg, profit, false, 0)
			AudioManager.play_coin()
			GameState.save_game()
			closed.emit()
			queue_free()
		)
		fv.add_child(ok_btn)
	else:
		var users := int(_eval_data.get("active_users", 0))
		var cap := int(_eval_data.get("server_capacity", 180))
		var m_rev := int(_eval_data.get("monthly_revenue", 0))
		var buyout := int(_eval_data.get("buyout_price", 500))

		var summary := Label.new()
		summary.text = "Usuarios activos: %d / %d · Ingreso estimado: $%d/mes · Oferta de compra: $%d" % [
			users, cap, m_rev, buyout
		]
		summary.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT)
		fv.add_child(summary)

		var btns := HBoxContainer.new()
		btns.add_theme_constant_override("separation", 12)
		fv.add_child(btns)

		var keep_btn := Button.new()
		keep_btn.text = "Mantener Web (+$%d/mes)" % m_rev
		keep_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ThemeBuilder.style_primary_button(keep_btn)
		keep_btn.pressed.connect(func():
			_record_history(avg, m_rev, true, buyout)
			AudioManager.play_confirm()
			GameState.save_game()
			closed.emit()
			queue_free()
		)
		btns.add_child(keep_btn)

		var sell_btn := Button.new()
		sell_btn.text = "Vender Web ahora (+$%d)" % buyout
		sell_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sell_btn.pressed.connect(func():
			GameState.capital += buyout
			_record_history(avg, buyout, false, buyout)
			AudioManager.play_coin()
			GameState.save_game()
			closed.emit()
			queue_free()
		)
		btns.add_child(sell_btn)

func _record_history(avg_stars: float, money: int, keep_web: bool, buyout: int) -> void:
	var entry := {
		"name": str(_project_cfg.get("name", "")),
		"mode": _mode,
		"category": str(_project_cfg.get("category_name", "")),
		"topic": str(_project_cfg.get("topic_name", "")),
		"stars": avg_stars,
		"money": money,
		"date": GameState.format_date()
	}
	GameState.projects_history.append(entry)
	if _mode == "web" and keep_web:
		GameState.active_webs.append({
			"name": str(_project_cfg.get("name", "")),
			"category": str(_project_cfg.get("category_name", "")),
			"stars": avg_stars,
			"monthly_revenue": money,
			"buyout_price": buyout
		})

func _format_stars(score: float) -> String:
	var full := int(floor(score))
	var txt := ""
	for i in range(10):
		txt += "★" if i < full else "☆"
	return "%s (%.1f/10)" % [txt, score]
