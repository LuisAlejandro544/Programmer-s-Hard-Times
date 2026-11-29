## Escena principal del Garaje (Año 1984) en vista cenital inclinada 2.5D Pixel Art.
##
## Propósito:
## - Renderizar el escenario pixel art del garaje generado por Rust junto al personaje
##   personalizado tecleando en su CommoBox 64.
## - Mostrar la barra superior con Capital, Fecha, Especialidad y Costes mensuales.
## - Desplegar el menú de acciones al tocar cualquier zona de la pantalla del garaje.
## - Orquestar el asistente de proyectos, el panel de desarrollo/bugs y las críticas.
extends Control

const ResearchPopupScript := preload("res://scripts/ui/research_popup.gd")
const CompetitorsPopupScript := preload("res://scripts/ui/competitors_popup.gd")

var _garage_tex: TextureRect
var _char_sprite: TextureRect
var _capital_lbl: Label
var _date_lbl: Label
var _spec_lbl: Label
var _upkeep_lbl: Label
var _hint_lbl: Label
var _toast_lbl: Label
var _modal_layer: ColorRect
var _dev_slot: Control

var _anim_timer: float = 0.0
var _anim_tick: int = 0
var _is_developing: bool = false
var _modal_open: bool = false
var _week_timer: float = 0.0

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	_build_ui()
	_refresh_hud()
	_refresh_pixel_world()

func _process(delta: float) -> void:
	_anim_timer += delta
	var rate := 0.16 if _is_developing else 0.45
	if _anim_timer >= rate:
		_anim_timer = 0.0
		_anim_tick += 1
		_refresh_pixel_world()

	if _is_developing:
		_week_timer += delta
		if _week_timer >= 1.6:
			_week_timer = 0.0
			var rep := GameState.advance_weeks(1)
			_handle_advance_notifications(rep)
			_refresh_hud()

func _build_ui() -> void:
	# Fondo Pixel Art 320x180 escalado nítidamente en horizontal
	_garage_tex = TextureRect.new()
	_garage_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_garage_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_garage_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_garage_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_garage_tex.mouse_filter = Control.MOUSE_FILTER_STOP
	_garage_tex.gui_input.connect(_on_world_gui_input)
	add_child(_garage_tex)

	# Personaje sentado frente al escritorio de la CommoBox 64
	_char_sprite = TextureRect.new()
	_char_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_char_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_char_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_char_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_char_sprite.set_anchors_preset(Control.PRESET_CENTER)
	_char_sprite.offset_left = -64
	_char_sprite.offset_right = 64
	_char_sprite.offset_top = 8
	_char_sprite.offset_bottom = 136
	add_child(_char_sprite)

	# Barra HUD superior
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 60)
	top_bar.add_theme_stylebox_override("panel", ThemeBuilder.make_box(Color("#1A2026E6"), ThemeBuilder.COL_BORDER, 0, 2, 10))
	add_child(top_bar)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 16)
	top_bar.add_child(hud)

	_capital_lbl = Label.new()
	_capital_lbl.add_theme_font_size_override("font_size", 20)
	_capital_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT)
	hud.add_child(_capital_lbl)

	_date_lbl = Label.new()
	_date_lbl.add_theme_font_size_override("font_size", 18)
	_date_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	hud.add_child(_date_lbl)

	_spec_lbl = Label.new()
	_spec_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spec_lbl.add_theme_font_size_override("font_size", 15)
	_spec_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT)
	hud.add_child(_spec_lbl)

	_upkeep_lbl = Label.new()
	_upkeep_lbl.add_theme_font_size_override("font_size", 14)
	_upkeep_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	hud.add_child(_upkeep_lbl)

	var act_btn := Button.new()
	act_btn.text = "Acciones"
	ThemeBuilder.style_primary_button(act_btn)
	act_btn.pressed.connect(_open_action_menu)
	hud.add_child(act_btn)

	var save_btn := Button.new()
	save_btn.text = "Guardar"
	save_btn.pressed.connect(func():
		if GameState.save_game():
			AudioManager.play_confirm()
			_show_toast("Partida guardada correctamente.")
		else:
			AudioManager.play_error()
	)
	hud.add_child(save_btn)

	var opt_btn := Button.new()
	opt_btn.text = "Opciones"
	opt_btn.pressed.connect(_open_options)
	hud.add_child(opt_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Menú"
	menu_btn.pressed.connect(func():
		AudioManager.play_back()
		GameState.save_game()
		GameState.go_to_scene("res://scenes/main_menu.tscn", "Guardando y volviendo al menú...")
	)
	hud.add_child(menu_btn)

	# Contenedor inferior izquierdo para el progreso de desarrollo
	_dev_slot = Control.new()
	_dev_slot.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dev_slot.offset_left = 20
	_dev_slot.offset_bottom = -20
	_dev_slot.offset_top = -300
	_dev_slot.offset_right = 450
	_dev_slot.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_dev_slot)

	# Aviso inferior interactivo
	var hint_bar := PanelContainer.new()
	hint_bar.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint_bar.offset_right = -20
	hint_bar.offset_bottom = -20
	hint_bar.offset_left = -560
	hint_bar.offset_top = -68
	hint_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_bar.add_theme_stylebox_override("panel", ThemeBuilder.make_box(Color("#1A2026DD"), ThemeBuilder.COL_BORDER, 8, 1, 10))
	add_child(hint_bar)

	_hint_lbl = Label.new()
	_hint_lbl.text = "Toca cualquier parte del garaje para crear un juego o servicio web."
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT)
	hint_bar.add_child(_hint_lbl)

	# Toast flotante
	_toast_lbl = Label.new()
	_toast_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_toast_lbl.offset_top = 70
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	_toast_lbl.visible = false
	add_child(_toast_lbl)

	# Capa modal para popups
	_modal_layer = ColorRect.new()
	_modal_layer.color = Color(0, 0, 0, 0.62)
	_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

func _on_world_gui_input(event: InputEvent) -> void:
	if _modal_open or _is_developing:
		return
	var clicked := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked = true
	elif event is InputEventScreenTouch and event.pressed:
		clicked = true
	if clicked:
		_open_action_menu()

func _refresh_hud() -> void:
	_capital_lbl.text = "Capital: $%d" % GameState.capital
	_capital_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_PROFIT if GameState.capital >= 0 else ThemeBuilder.COL_ALERT)
	_date_lbl.text = GameState.format_date()
	var branch := "Videojuegos" if GameState.specialty == "game" else "Servicios Web"
	_spec_lbl.text = "%s · %s (%s)" % [GameState.player_name, GameState.expert_language_name, branch]
	_upkeep_lbl.text = "Gastos: -$%d/mes" % GameState.get_monthly_upkeep()

func _refresh_pixel_world() -> void:
	_garage_tex.texture = GameState.get_garage_texture(_anim_tick)
	var char_frame := 0
	if _is_developing:
		char_frame = 1 if (_anim_tick % 2 == 0) else 2
	_char_sprite.texture = GameState.get_character_texture(char_frame)

func _show_modal(popup: Control) -> void:
	_modal_open = true
	_modal_layer.visible = true
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)
	center.add_child(popup)
	popup.tree_exited.connect(func():
		center.queue_free()
		_modal_layer.visible = false
		_modal_open = false
		_refresh_hud()
		_refresh_pixel_world()
	)

func _open_action_menu() -> void:
	if _is_developing:
		_show_toast("Termina el proyecto actual antes de iniciar otro.")
		return
	AudioManager.play_open()
	var menu := ActionMenuPopup.new()
	menu.action_chosen.connect(_on_action_chosen)
	_show_modal(menu)

func _on_action_chosen(action_id: String) -> void:
	call_deferred("_handle_action_deferred", action_id)

func _handle_action_deferred(action_id: String) -> void:
	match action_id:
		"create_game":
			var wiz := ProjectWizardPopup.new()
			wiz.setup("game")
			wiz.project_started.connect(_start_project_dev)
			_show_modal(wiz)
		"create_web":
			var wiz := ProjectWizardPopup.new()
			wiz.setup("web")
			wiz.project_started.connect(_start_project_dev)
			_show_modal(wiz)
		"research":
			var rp := ResearchPopupScript.new()
			rp.updated.connect(func(): _refresh_hud(); _refresh_pixel_world())
			_show_modal(rp)
		"competitors":
			var cp := CompetitorsPopupScript.new()
			_show_modal(cp)
		"servers":
			var sp := ServersPortfolioPopup.new()
			sp.setup("servers")
			sp.updated.connect(func(): _refresh_hud(); _refresh_pixel_world())
			_show_modal(sp)
		"portfolio":
			var sp := ServersPortfolioPopup.new()
			sp.setup("portfolio")
			sp.updated.connect(func(): _refresh_hud(); _refresh_pixel_world())
			_show_modal(sp)

func _open_options() -> void:
	AudioManager.play_open()
	var opt := OptionsPopup.new()
	_show_modal(opt)

func _start_project_dev(cfg: Dictionary) -> void:
	_is_developing = true
	_hint_lbl.text = "Desarrollando... ¡Arregla los bugs antes de lanzar!"
	var panel := DevProgressPanel.new()
	panel.setup(cfg)
	panel.development_finished.connect(_on_dev_finished)
	_dev_slot.add_child(panel)

func _on_dev_finished(summary: Dictionary) -> void:
	_is_developing = false
	_hint_lbl.text = "Toca cualquier parte del garaje para crear un juego o servicio web."
	var cfg: Dictionary = summary["project"]
	var mode := str(cfg.get("mode", "game"))
	var sliders: Array = cfg.get("sliders", [6, 6, 6, 6])

	var fw_id := str(cfg.get("framework_id", ""))
	var payload := {
		"framework_id": fw_id,
		"stack_id": fw_id,
		"platform_id": str(cfg.get("platform_or_server_id", "commobox_64")),
		"server_id": str(cfg.get("platform_or_server_id", "garage_local")),
		"genre_id": str(cfg.get("category_id", "")),
		"category_id": str(cfg.get("category_id", "")),
		"topic_id": str(cfg.get("topic_id", "")),
		"unfixed_bugs": int(summary.get("unfixed_bugs", 0)),
		"fixed_bugs": int(summary.get("fixed_bugs", 0)),
		"equipped_techs": GameState.get_equipped_techs(fw_id),
		"stats": GameState.stats
	}

	var eval_json := "{}"
	if mode == "game":
		payload["slider_design"] = int(sliders[0])
		payload["slider_tech"] = int(sliders[1])
		payload["slider_sound_art"] = int(sliders[2])
		payload["slider_polish"] = int(sliders[3])
		if GameState.sim_core != null:
			eval_json = GameState.sim_core.call("evaluate_game_json", JSON.stringify(payload))
	else:
		payload["slider_backend"] = int(sliders[0])
		payload["slider_ux"] = int(sliders[1])
		payload["slider_security"] = int(sliders[2])
		payload["slider_perf"] = int(sliders[3])
		if GameState.sim_core != null:
			eval_json = GameState.sim_core.call("evaluate_web_json", JSON.stringify(payload))

	var parsed = JSON.parse_string(eval_json)
	var eval_dict: Dictionary = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
	var res_popup := ReviewResultsPopup.new()
	res_popup.setup(mode, cfg, eval_dict)
	_show_modal(res_popup)

func _handle_advance_notifications(rep: Dictionary) -> void:
	var new_plats: Array = rep.get("new_platforms", [])
	if not new_plats.is_empty():
		var p: Dictionary = new_plats[0]
		_show_toast("¡Nuevo hardware (%d): %s disponible!" % [int(p.get("release_year", GameState.year)), str(p.get("name", ""))])
		return
	var comp_rels: Array = rep.get("competitor_releases", [])
	if not comp_rels.is_empty():
		var r: Dictionary = comp_rels[0]
		var rel: Dictionary = r.get("release", {})
		_show_toast("%s lanzó \"%s\" (★ %.1f)" % [str(r.get("company_name", "")), str(rel.get("title", "")), float(rel.get("stars", 5.0))])
		return
	if bool(rep.get("month_closed", false)):
		var net := int(rep.get("web_income", 0)) - int(rep.get("upkeep", 0))
		_show_toast("Cierre de mes: balance %s$%d" % ["+" if net >= 0 else "", net])

func _show_toast(msg: String) -> void:
	_toast_lbl.text = msg
	_toast_lbl.visible = true
	get_tree().create_timer(2.8).timeout.connect(func():
		if is_instance_valid(_toast_lbl):
			_toast_lbl.visible = false
	)
