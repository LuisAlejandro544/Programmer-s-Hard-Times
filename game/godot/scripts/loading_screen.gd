## Pantalla de carga animada entre transiciones de "Programmer's Hard Times".
##
## Propósito:
## - Mostrar una barra de progreso real/suave junto al sprite pixel art animado del programador.
## - Mostrar consejos históricos y mecánicos cargados directamente desde Lua 5.5.1.
extends Control

var _progress_bar: ProgressBar
var _sprite_preview: TextureRect
var _tip_label: Label
var _elapsed: float = 0.0
var _duration: float = 0.85
var _anim_timer: float = 0.0
var _frame_idx: int = 0
var _switched: bool = false

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = ThemeBuilder.COL_BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(680, 290)
	box.add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_BORDER, 12, 2, 28))
	center.add_child(box)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	box.add_child(vbox)

	_sprite_preview = TextureRect.new()
	_sprite_preview.custom_minimum_size = Vector2(72, 72)
	_sprite_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sprite_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sprite_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite_preview.texture = GameState.get_character_texture(0)
	vbox.add_child(_sprite_preview)

	var title := Label.new()
	title.text = GameState.loading_subtitle
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	vbox.add_child(title)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.custom_minimum_size = Vector2(560, 26)
	_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(_progress_bar)

	_tip_label = Label.new()
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	_tip_label.add_theme_font_size_override("font_size", 15)

	var tips: Array = GameState.catalog.get("LOADING_TIPS", [])
	if bool(GameState.options.get("show_tips", true)) and not tips.is_empty():
		var idx := int(Time.get_ticks_msec() / 100) % tips.size()
		_tip_label.text = "Consejo: " + str(tips[idx])
	else:
		_tip_label.text = "Inicializando memoria del sistema..."
	vbox.add_child(_tip_label)

func _process(delta: float) -> void:
	_elapsed += delta
	_anim_timer += delta
	if _anim_timer >= 0.18:
		_anim_timer = 0.0
		_frame_idx = (_frame_idx + 1) % 3
		_sprite_preview.texture = GameState.get_character_texture(_frame_idx)

	_progress_bar.value = clampf((_elapsed / _duration) * 100.0, 0.0, 100.0)
	if _elapsed >= _duration and not _switched:
		_switched = true
		get_tree().change_scene_to_file(GameState.next_scene_path)
