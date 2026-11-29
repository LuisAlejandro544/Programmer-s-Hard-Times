## Ventana emergente modular de Opciones.
##
## Propósito:
## - Ajustar el volumen de efectos de sonido CC0 en tiempo real y probar el audio.
## - Permitir hacer más grande o más pequeña toda la interfaz (80% a 125%) con botón
##   para restaurar el tamaño cómodo por defecto (100%), ignorando el tamaño de letra del sistema.
## - Activar o desactivar consejos en pantalla de carga y modo de escritura rápida.
class_name OptionsPopup
extends PanelContainer

signal closed

var _vol_slider: HSlider
var _vol_label: Label
var _scale_slider: HSlider
var _scale_label: Label
var _tips_check: CheckButton
var _fast_check: CheckButton

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(560, 410)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 20))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "Opciones del Sistema"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Cerrar"
	close_btn.pressed.connect(_on_close)
	header.add_child(close_btn)

	# Volumen SFX
	var vol_row := HBoxContainer.new()
	vol_row.add_theme_constant_override("separation", 12)
	root.add_child(vol_row)

	var vol_title := Label.new()
	vol_title.text = "Volumen Efectos:"
	vol_title.custom_minimum_size = Vector2(180, 0)
	vol_row.add_child(vol_title)

	_vol_slider = HSlider.new()
	_vol_slider.min_value = 0.0
	_vol_slider.max_value = 1.0
	_vol_slider.step = 0.05
	_vol_slider.value = float(GameState.options.get("sfx_volume", 0.85))
	_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vol_slider.value_changed.connect(_on_volume_changed)
	vol_row.add_child(_vol_slider)

	_vol_label = Label.new()
	_vol_label.custom_minimum_size = Vector2(56, 0)
	_vol_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_vol_label.text = "%d%%" % int(round(_vol_slider.value * 100))
	vol_row.add_child(_vol_label)

	var test_btn := Button.new()
	test_btn.text = "Probar Sonido"
	test_btn.pressed.connect(func():
		AudioManager.play_confirm()
	)
	root.add_child(test_btn)

	# Escala de interfaz (grande / pequeña, por defecto 100% cómoda e independiente del sistema)
	var scale_row := HBoxContainer.new()
	scale_row.add_theme_constant_override("separation", 12)
	root.add_child(scale_row)

	var scale_title := Label.new()
	scale_title.text = "Tamaño Interfaz:"
	scale_title.custom_minimum_size = Vector2(180, 0)
	scale_row.add_child(scale_title)

	_scale_slider = HSlider.new()
	_scale_slider.min_value = 0.80
	_scale_slider.max_value = 1.25
	_scale_slider.step = 0.05
	_scale_slider.value = float(GameState.options.get("ui_scale", 1.0))
	_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scale_slider.value_changed.connect(_on_scale_changed)
	scale_row.add_child(_scale_slider)

	_scale_label = Label.new()
	_scale_label.custom_minimum_size = Vector2(56, 0)
	_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_scale_label.text = "%d%%" % int(round(_scale_slider.value * 100))
	scale_row.add_child(_scale_label)

	var scale_presets := HBoxContainer.new()
	scale_presets.add_theme_constant_override("separation", 8)
	root.add_child(scale_presets)

	for preset in [
		{"label": "Pequeña (85%)", "val": 0.85},
		{"label": "Cómoda (100%)", "val": 1.0},
		{"label": "Grande (115%)", "val": 1.15},
	]:
		var pb := Button.new()
		pb.text = preset["label"]
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var target_val: float = preset["val"]
		pb.pressed.connect(func():
			AudioManager.play_select()
			_scale_slider.value = target_val
		)
		scale_presets.add_child(pb)

	# Mostrar consejos
	_tips_check = CheckButton.new()
	_tips_check.text = "Mostrar consejos de 1984 en pantallas de carga"
	_tips_check.button_pressed = bool(GameState.options.get("show_tips", true))
	_tips_check.toggled.connect(func(v: bool):
		AudioManager.play_tick()
		GameState.options["show_tips"] = v
	)
	root.add_child(_tips_check)

	# Velocidad de desarrollo
	_fast_check = CheckButton.new()
	_fast_check.text = "Animación rápida de programación en el garaje"
	_fast_check.button_pressed = bool(GameState.options.get("fast_typing", false))
	_fast_check.toggled.connect(func(v: bool):
		AudioManager.play_tick()
		GameState.options["fast_typing"] = v
	)
	root.add_child(_fast_check)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var save_btn := Button.new()
	save_btn.text = "Guardar Opciones"
	ThemeBuilder.style_primary_button(save_btn)
	save_btn.pressed.connect(_on_close)
	root.add_child(save_btn)

func _on_volume_changed(val: float) -> void:
	GameState.options["sfx_volume"] = val
	AudioManager.set_volume_linear(val)
	_vol_label.text = "%d%%" % int(round(val * 100))

func _on_scale_changed(val: float) -> void:
	GameState.options["ui_scale"] = val
	GameState.apply_ui_scale()
	_scale_label.text = "%d%%" % int(round(val * 100))

func _on_close() -> void:
	AudioManager.play_close()
	GameState.save_options()
	closed.emit()
	queue_free()
