## Panel superpuesto de desarrollo en progreso y depuración de bugs.
##
## Propósito:
## - Mostrar la barra de progreso mientras el personaje programa en el garaje.
## - Acumular puntos en Diseño, Tecnología y Pulido/Arte.
## - Permitir arreglar bugs en tiempo real y en fase de depuración final antes del lanzamiento.
class_name DevProgressPanel
extends PanelContainer

signal development_finished(result_summary: Dictionary)

var project_cfg: Dictionary = {}
var _progress: float = 0.0
var _design_pts: int = 0
var _tech_pts: int = 0
var _polish_pts: int = 0
var _bugs: int = 0
var _fixed_bugs: int = 0
var _tick_idx: int = 0
var _timer: float = 0.0
var _ready_to_launch: bool = false

var _title_lbl: Label
var _phase_lbl: Label
var _bar: ProgressBar
var _pts_lbl: Label
var _bugs_lbl: Label
var _bug_btn: Button
var _launch_btn: Button
var _bug_icon: TextureRect

func setup(cfg: Dictionary) -> void:
	project_cfg = cfg

func _ready() -> void:
	theme = ThemeBuilder.build_theme()
	custom_minimum_size = Vector2(410, 265)
	add_theme_stylebox_override("panel", ThemeBuilder.make_box(ThemeBuilder.COL_PANEL, ThemeBuilder.COL_AMBER, 12, 2, 16))
	_build_ui()

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	var kind := "Juego" if str(project_cfg.get("mode", "game")) == "game" else "Web"
	_title_lbl = Label.new()
	_title_lbl.text = "%s: %s" % [kind, str(project_cfg.get("name", "Proyecto"))]
	_title_lbl.add_theme_font_size_override("font_size", 19)
	_title_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_AMBER)
	vbox.add_child(_title_lbl)

	_phase_lbl = Label.new()
	_phase_lbl.text = "Fase: Programando en CommoBox 64..."
	_phase_lbl.add_theme_font_size_override("font_size", 14)
	_phase_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_TEXT_MUTED)
	vbox.add_child(_phase_lbl)

	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_bar.custom_minimum_size = Vector2(0, 24)
	vbox.add_child(_bar)

	_pts_lbl = Label.new()
	_pts_lbl.text = "Diseño: 0 · Tech: 0 · Pulido: 0"
	_pts_lbl.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_pts_lbl)

	var bug_row := HBoxContainer.new()
	bug_row.add_theme_constant_override("separation", 10)
	vbox.add_child(bug_row)

	_bug_icon = TextureRect.new()
	_bug_icon.custom_minimum_size = Vector2(28, 28)
	_bug_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bug_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bug_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bug_icon.texture = GameState.get_bug_texture(0)
	bug_row.add_child(_bug_icon)

	_bugs_lbl = Label.new()
	_bugs_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bugs_lbl.text = "Bugs detectados: 0"
	bug_row.add_child(_bugs_lbl)

	_bug_btn = Button.new()
	_bug_btn.text = "Arreglar Bug"
	_bug_btn.disabled = true
	_bug_btn.pressed.connect(_on_fix_bug)
	bug_row.add_child(_bug_btn)

	_launch_btn = Button.new()
	_launch_btn.text = "Lanzar al Mercado"
	_launch_btn.visible = false
	ThemeBuilder.style_primary_button(_launch_btn)
	_launch_btn.pressed.connect(_on_launch)
	vbox.add_child(_launch_btn)

func _process(delta: float) -> void:
	if _ready_to_launch:
		return
	var interval := 0.22 if bool(GameState.options.get("fast_typing", false)) else 0.42
	_timer += delta
	if _timer >= interval:
		_timer = 0.0
		_step_dev()

func _step_dev() -> void:
	_tick_idx += 1
	var s := GameState.stats
	var step := {"progress_delta": 5.0, "design_pts": 1, "tech_pts": 1, "polish_pts": 1, "new_bugs": 0}
	if GameState.sim_core != null:
		var raw: String = GameState.sim_core.call(
			"compute_dev_tick_json",
			int(s.get("speed", 6)),
			int(s.get("programming", 6)),
			int(s.get("design", 6)),
			int(s.get("systems", 6)),
			int(s.get("product", 6)),
			_tick_idx
		)
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) == TYPE_DICTIONARY:
			step = parsed

	_progress = minf(100.0, _progress + float(step.get("progress_delta", 5.0)))
	_design_pts += int(step.get("design_pts", 1))
	_tech_pts += int(step.get("tech_pts", 1))
	_polish_pts += int(step.get("polish_pts", 1))
	var nb := int(step.get("new_bugs", 0))
	if nb > 0:
		_bugs += nb
		AudioManager.play_alert()

	_bar.value = _progress
	if _progress < 40.0:
		_phase_lbl.text = "Fase 1/3: Diseño base y prototipo..."
	elif _progress < 80.0:
		_phase_lbl.text = "Fase 2/3: Implementación y sistemas..."
	else:
		_phase_lbl.text = "Fase 3/3: Pulido, audio y depuración..."

	_pts_lbl.text = "Diseño: %d · Tech: %d · Pulido: %d" % [_design_pts, _tech_pts, _polish_pts]
	_bug_icon.texture = GameState.get_bug_texture(_tick_idx % 2)
	_refresh_bugs_ui()

	if _progress >= 100.0:
		_ready_to_launch = true
		_phase_lbl.text = "¡Desarrollo completo! Corrige bugs antes de lanzar."
		_launch_btn.visible = true

func _refresh_bugs_ui() -> void:
	_bugs_lbl.text = "Bugs detectados: %d" % _bugs
	_bugs_lbl.add_theme_color_override("font_color", ThemeBuilder.COL_ALERT if _bugs > 0 else ThemeBuilder.COL_PROFIT)
	_bug_btn.disabled = _bugs <= 0

func _on_fix_bug() -> void:
	if _bugs <= 0:
		return
	var fix_power := 1 + int(GameState.stats.get("bugfix", 6)) / 18
	var before := _bugs
	_bugs = maxi(0, _bugs - fix_power)
	_fixed_bugs += (before - _bugs)
	AudioManager.play_bug_fix()
	_refresh_bugs_ui()

func _on_launch() -> void:
	AudioManager.play_launch()
	development_finished.emit({
		"project": project_cfg,
		"design_pts": _design_pts,
		"tech_pts": _tech_pts,
		"polish_pts": _polish_pts,
		"unfixed_bugs": _bugs,
		"fixed_bugs": _fixed_bugs
	})
	queue_free()
