## Estado global, persistencia de partida y puente hacia el núcleo Rust + Lua 5.5.1.
##
## Propósito:
## - Instanciar `SimulationCore` y `PixelSpriteFactory` (GDExtension en Rust).
## - Leer los scripts Lua (`res://lua/*.lua`) vía `FileAccess` (compatible con APK Android)
##   y pasarlos a Rust para poblar el catálogo y las reglas deterministas.
## - Mantener el estado del jugador (personaje, 7 atributos hasta máx. 50 con XP gradual,
##   temas/tecnologías investigadas, motores equipados, competidores, plataformas liberadas
##   y webs activas) con guardado/carga JSON retrocompatible.
extends Node

const SAVE_PATH := "user://savegame.json"
const OPTIONS_PATH := "user://options.json"

var sim_core: Node = null
var sprite_factory: RefCounted = null
var catalog: Dictionary = {}
var _logo_cache: Dictionary = {}

# Ruta destino para la pantalla de carga entre escenas
var next_scene_path: String = "res://scenes/main_menu.tscn"
var loading_subtitle: String = "Preparando entorno de 1984..."

# Opciones persistentes
var options: Dictionary = {
	"sfx_volume": 0.85,
	"ui_scale": 1.0,
	"show_tips": true,
	"fast_typing": false
}

# Estado de la partida actual
var player_name: String = "Alex"
var appearance: Dictionary = {
	"skin": 0,
	"hair_style": 1,
	"hair_color": 0,
	"shirt_color": 0,
	"accessory": 1
}
var stats: Dictionary = {
	"design": 6,
	"programming": 7,
	"speed": 6,
	"research": 6,
	"bugfix": 7,
	"systems": 6,
	"product": 7
}
var stat_xp: Dictionary = {
	"design": 0.0,
	"programming": 0.0,
	"speed": 0.0,
	"research": 0.0,
	"bugfix": 0.0,
	"systems": 0.0,
	"product": 0.0
}

var expert_language_id: String = "asm6502"
var expert_language_name: String = "Ensamblador 6502"
var specialty: String = "game" # "game" o "web"
var unlocked_game_frameworks: Array = ["spritecore_64"]
var unlocked_web_stacks: Array = []
var unlocked_game_topics: Array = []
var unlocked_web_topics: Array = []
var unlocked_technologies: Array = []
var engine_equipped_techs: Dictionary = {}

var capital: int = 2500
var year: int = 1984
var month: int = 1
var week: int = 1
var active_server_id: String = "garage_local"
var projects_history: Array = []
var active_webs: Array = []
var competitors_state: Array = []
var announced_platforms: Array = ["commobox_64", "pc88_classic"]
var market_news: Array = []

func _ready() -> void:
	_load_options()
	apply_ui_scale()
	_init_rust_bridge()
	_ensure_defaults_from_catalog()

## Aplica la escala de interfaz elegida por el jugador e ignora el tamaño de letra del sistema operativo.
func apply_ui_scale() -> void:
	ThemeDB.fallback_font_size = 16
	var scale_val := clampf(float(options.get("ui_scale", 1.0)), 0.80, 1.25)
	options["ui_scale"] = scale_val
	if get_tree() != null and get_tree().root != null:
		get_tree().root.content_scale_factor = scale_val

func _init_rust_bridge() -> void:
	if ClassDB.class_exists(&"SimulationCore"):
		sim_core = ClassDB.instantiate(&"SimulationCore")
		add_child(sim_core)
	if ClassDB.class_exists(&"PixelSpriteFactory"):
		sprite_factory = ClassDB.instantiate(&"PixelSpriteFactory")

	var cat_src := FileAccess.get_file_as_string("res://lua/catalog_1980s.lua")
	var rules_src := FileAccess.get_file_as_string("res://lua/simulation_rules.lua")
	if sim_core != null:
		if not cat_src.is_empty() and not rules_src.is_empty():
			sim_core.call("load_lua_scripts", cat_src, rules_src)
		var raw_json: String = sim_core.call("get_catalog_json")
		var parsed = JSON.parse_string(raw_json)
		if typeof(parsed) == TYPE_DICTIONARY:
			catalog = parsed

func _ensure_defaults_from_catalog() -> void:
	if unlocked_game_topics.is_empty():
		for t in catalog.get("GAME_TOPICS", []):
			if bool(t.get("unlocked", false)):
				unlocked_game_topics.append(str(t.get("id", "")))
	if unlocked_web_topics.is_empty():
		for wt in catalog.get("WEB_TOPICS", []):
			if bool(wt.get("unlocked", false)):
				unlocked_web_topics.append(str(wt.get("id", "")))
	for k in ["design", "programming", "speed", "research", "bugfix", "systems", "product"]:
		if not stat_xp.has(k):
			stat_xp[k] = 0.0
	if competitors_state.is_empty() and sim_core != null:
		_step_competitors(0)

## Convierte bytes RGBA8 generados por Rust en una ImageTexture nítida de Pixel Art.
func make_texture_from_bytes(bytes: PackedByteArray, width: int, height: int) -> ImageTexture:
	if bytes.is_empty():
		return ImageTexture.new()
	var img := Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, bytes)
	return ImageTexture.create_from_image(img)

## Obtiene (con caché) el logo Pixel Art 24x24 generado en Rust para empresas, motores, hardware y webs.
func get_logo_texture(logo_id: String) -> ImageTexture:
	if _logo_cache.has(logo_id):
		return _logo_cache[logo_id]
	if sprite_factory == null:
		return ImageTexture.new()
	var bytes: PackedByteArray = sprite_factory.call("generate_logo_bytes", logo_id)
	var tex := make_texture_from_bytes(bytes, 24, 24)
	_logo_cache[logo_id] = tex
	return tex

func get_character_texture(frame: int = 0) -> ImageTexture:
	if sprite_factory == null:
		return ImageTexture.new()
	var bytes: PackedByteArray = sprite_factory.call(
		"generate_character_bytes",
		int(appearance.get("skin", 0)),
		int(appearance.get("hair_style", 0)),
		int(appearance.get("hair_color", 0)),
		int(appearance.get("shirt_color", 0)),
		int(appearance.get("accessory", 0)),
		frame
	)
	return make_texture_from_bytes(bytes, 32, 32)

func get_garage_texture(anim_tick: int = 0) -> ImageTexture:
	if sprite_factory == null:
		return ImageTexture.new()
	var has_rack: bool = active_server_id != "garage_local" or not active_webs.is_empty()
	var bytes: PackedByteArray = sprite_factory.call("generate_garage_bytes", has_rack, anim_tick)
	return make_texture_from_bytes(bytes, 320, 180)

func get_emblem_texture() -> ImageTexture:
	if sprite_factory == null:
		return ImageTexture.new()
	var bytes: PackedByteArray = sprite_factory.call("generate_emblem_bytes")
	return make_texture_from_bytes(bytes, 48, 48)

func get_bug_texture(frame: int = 0) -> ImageTexture:
	if sprite_factory == null:
		return ImageTexture.new()
	var bytes: PackedByteArray = sprite_factory.call("generate_bug_bytes", frame)
	return make_texture_from_bytes(bytes, 16, 16)

## Formatea tamaños en KB a texto legible (KB / MB / GB).
func format_kb(kb: int) -> String:
	if kb >= 1048576:
		return "%.1f GB" % (float(kb) / 1048576.0)
	if kb >= 1024:
		return "%.1f MB" % (float(kb) / 1024.0)
	return "%d KB" % kb

## Navega a otra pantalla pasando siempre por la pantalla de carga.
func go_to_scene(scene_path: String, subtitle: String = "Cargando...") -> void:
	next_scene_path = scene_path
	loading_subtitle = subtitle
	get_tree().change_scene_to_file("res://scenes/loading_screen.tscn")

func start_new_game(
	p_name: String,
	p_appearance: Dictionary,
	p_stats: Dictionary,
	lang_dict: Dictionary
) -> void:
	player_name = p_name.strip_edges()
	appearance = p_appearance.duplicate(true)
	stats = p_stats.duplicate(true)
	stat_xp = {
		"design": 0.0,
		"programming": 0.0,
		"speed": 0.0,
		"research": 0.0,
		"bugfix": 0.0,
		"systems": 0.0,
		"product": 0.0
	}
	expert_language_id = str(lang_dict.get("id", "asm6502"))
	expert_language_name = str(lang_dict.get("name", "Ensamblador 6502"))
	specialty = str(lang_dict.get("specialty", "game"))
	unlocked_game_frameworks = []
	unlocked_web_stacks = []
	var fw_id := str(lang_dict.get("framework_id", ""))
	if specialty == "game" and not fw_id.is_empty():
		unlocked_game_frameworks.append(fw_id)
	elif specialty == "web" and not fw_id.is_empty():
		unlocked_web_stacks.append(fw_id)

	unlocked_game_topics = []
	unlocked_web_topics = []
	unlocked_technologies = []
	engine_equipped_techs = {}
	competitors_state = []
	announced_platforms = ["commobox_64", "pc88_classic"]
	market_news = []

	capital = int(catalog.get("STARTING_CAPITAL", 2500))
	year = 1984
	month = 1
	week = 1
	active_server_id = "garage_local"
	projects_history = []
	active_webs = []
	_ensure_defaults_from_catalog()
	save_game()

func can_create_game() -> bool:
	return not unlocked_game_frameworks.is_empty()

func can_create_web() -> bool:
	return not unlocked_web_stacks.is_empty()

func get_available_platforms() -> Array:
	var out: Array = []
	for p in catalog.get("PLATFORMS", []):
		if int(p.get("release_year", 1984)) <= year:
			out.append(p)
	return out

func get_equipped_techs(fw_id: String) -> Array:
	var arr = engine_equipped_techs.get(fw_id, [])
	return arr if typeof(arr) == TYPE_ARRAY else []

func toggle_engine_tech(fw_id: String, tech_id: String, max_slots: int) -> Dictionary:
	var cur: Array = get_equipped_techs(fw_id).duplicate()
	if cur.has(tech_id):
		cur.erase(tech_id)
		engine_equipped_techs[fw_id] = cur
		save_game()
		return {"ok": true, "equipped": false}
	if cur.size() >= max_slots:
		return {"ok": false, "reason": "Este motor alcanzó su límite de %d tecnologías equipadas." % max_slots}
	cur.append(tech_id)
	engine_equipped_techs[fw_id] = cur
	save_game()
	return {"ok": true, "equipped": true}

## Aplica ganancias lentas y graduales de XP sobre los 7 atributos (máximo 50).
func apply_stat_xp_gains(gains: Dictionary) -> Array:
	var cap := int(catalog.get("MAX_STAT_CAP", 50))
	var summary: Array = []
	for k in ["design", "programming", "speed", "research", "bugfix", "systems", "product"]:
		var gain := float(gains.get(k, 0.0))
		if gain <= 0.0:
			continue
		var cur_val := int(stats.get(k, 3))
		if cur_val >= cap:
			continue
		var new_xp := float(stat_xp.get(k, 0.0)) + gain
		var leveled := 0
		while new_xp >= 1.0 and cur_val < cap:
			new_xp -= 1.0
			cur_val += 1
			leveled += 1
		stats[k] = cur_val
		stat_xp[k] = 0.0 if cur_val >= cap else new_xp
		summary.append({
			"key": k,
			"gain": gain,
			"leveled": leveled,
			"new_val": cur_val,
			"xp_pct": int(round(float(stat_xp[k]) * 100.0))
		})
	return summary

## Calcula el costo ajustado por el atributo Investigación.
func get_research_adjusted_cost(base_cost: int) -> int:
	var r := int(stats.get("research", 5))
	var discount := clampf(float(r - 3) * 0.008, 0.0, 0.30)
	return maxi(50, int(round(float(base_cost) * (1.0 - discount))))

## Investiga un tema, tecnología o motor/stack y avanza las semanas correspondientes.
func perform_research(kind: String, item: Dictionary) -> Dictionary:
	var item_id := str(item.get("id", ""))
	var cost := get_research_adjusted_cost(int(item.get("research_cost", 300)))
	var weeks := maxi(1, int(item.get("research_weeks", 1)))
	if capital < cost:
		return {"ok": false, "error": "Capital insuficiente (necesitas $%d)." % cost}

	capital -= cost
	match kind:
		"game_topic":
			if not unlocked_game_topics.has(item_id):
				unlocked_game_topics.append(item_id)
		"web_topic":
			if not unlocked_web_topics.has(item_id):
				unlocked_web_topics.append(item_id)
		"tech":
			if not unlocked_technologies.has(item_id):
				unlocked_technologies.append(item_id)
		"game_framework":
			if not unlocked_game_frameworks.has(item_id):
				unlocked_game_frameworks.append(item_id)
		"web_stack":
			if not unlocked_web_stacks.has(item_id):
				unlocked_web_stacks.append(item_id)

	# Investigar también entrena ligeramente el atributo Investigación
	apply_stat_xp_gains({"research": 0.25 * float(weeks)})
	var adv_rep := advance_weeks(weeks)
	save_game()
	return {"ok": true, "cost": cost, "weeks": weeks, "advance_report": adv_rep}

func get_server_info(server_id: String) -> Dictionary:
	for s in catalog.get("SERVER_TIERS", []):
		if str(s.get("id", "")) == server_id:
			return s
	return {"id": "garage_local", "name": "Servidor Casero (Garaje)", "monthly_cost": 0, "capacity": 180}

func get_monthly_upkeep() -> int:
	var rent := int(catalog.get("MONTHLY_GARAGE_RENT", 150))
	var srv := get_server_info(active_server_id)
	return rent + int(srv.get("monthly_cost", 0))

func _step_competitors(weeks_count: int) -> Array:
	if sim_core == null:
		return []
	var payload := {
		"year": year,
		"weeks_passed": weeks_count,
		"competitors": competitors_state
	}
	var raw: String = sim_core.call("call_lua_rule_json", "simulate_competitors_step", JSON.stringify(payload))
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	if parsed.has("competitors") and typeof(parsed["competitors"]) == TYPE_ARRAY:
		competitors_state = parsed["competitors"]
	var raw_releases = parsed.get("new_releases", [])
	var releases: Array = raw_releases if typeof(raw_releases) == TYPE_ARRAY else []
	for r in releases:
		var rel: Dictionary = r.get("release", {})
		var kind_txt := "videojuego" if str(rel.get("mode", "game")) == "game" else "servicio web"
		_push_news("%s lanzó %s \"%s\" (★ %.1f)." % [
			str(r.get("company_name", "")),
			kind_txt,
			str(rel.get("title", "")),
			float(rel.get("stars", 5.0))
		])
	return releases

func _check_new_hardware_releases() -> Array:
	var newly_released: Array = []
	for p in catalog.get("PLATFORMS", []):
		var pid := str(p.get("id", ""))
		var ryear := int(p.get("release_year", 1984))
		if ryear <= year and not announced_platforms.has(pid):
			announced_platforms.append(pid)
			newly_released.append(p)
			_push_news("¡Nuevo hardware en el mercado (%d): %s (%s)!" % [
				ryear,
				str(p.get("name", "")),
				str(p.get("cpu_label", ""))
			])
	return newly_released

func _push_news(text: String) -> void:
	market_news.push_front("[%s] %s" % [format_date(), text])
	if market_news.size() > 24:
		market_news.resize(24)

## Avanza N semanas en el calendario, liquida meses, actualiza competidores y detecta nuevo hardware.
func advance_weeks(weeks_count: int) -> Dictionary:
	var monthly_report := {
		"month_closed": false,
		"web_income": 0,
		"upkeep": 0,
		"competitor_releases": [],
		"new_platforms": []
	}
	for _i in range(weeks_count):
		week += 1
		if week > 4:
			week = 1
			month += 1
			monthly_report["month_closed"] = true
			var web_inc := 0
			for w in active_webs:
				web_inc += int(w.get("monthly_revenue", 0))
			var upkeep := get_monthly_upkeep()
			capital += web_inc - upkeep
			monthly_report["web_income"] = int(monthly_report["web_income"]) + web_inc
			monthly_report["upkeep"] = int(monthly_report["upkeep"]) + upkeep
			if month > 12:
				month = 1
				year += 1

	var comp_rels := _step_competitors(weeks_count)
	var new_plats := _check_new_hardware_releases()
	monthly_report["competitor_releases"] = comp_rels
	monthly_report["new_platforms"] = new_plats
	return monthly_report

func format_date() -> String:
	return "Año %d · Mes %d · Sem %d" % [year, month, week]

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var data := {
		"player_name": player_name,
		"appearance": appearance,
		"stats": stats,
		"stat_xp": stat_xp,
		"expert_language_id": expert_language_id,
		"expert_language_name": expert_language_name,
		"specialty": specialty,
		"unlocked_game_frameworks": unlocked_game_frameworks,
		"unlocked_web_stacks": unlocked_web_stacks,
		"unlocked_game_topics": unlocked_game_topics,
		"unlocked_web_topics": unlocked_web_topics,
		"unlocked_technologies": unlocked_technologies,
		"engine_equipped_techs": engine_equipped_techs,
		"capital": capital,
		"year": year,
		"month": month,
		"week": week,
		"active_server_id": active_server_id,
		"projects_history": projects_history,
		"active_webs": active_webs,
		"competitors_state": competitors_state,
		"announced_platforms": announced_platforms,
		"market_news": market_news
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true

func load_game() -> bool:
	if not has_save():
		return false
	var raw := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	player_name = str(parsed.get("player_name", "Alex"))
	appearance = parsed.get("appearance", appearance)
	stats = parsed.get("stats", stats)
	stat_xp = parsed.get("stat_xp", stat_xp)
	expert_language_id = str(parsed.get("expert_language_id", "asm6502"))
	expert_language_name = str(parsed.get("expert_language_name", "Ensamblador 6502"))
	specialty = str(parsed.get("specialty", "game"))
	unlocked_game_frameworks = parsed.get("unlocked_game_frameworks", [])
	unlocked_web_stacks = parsed.get("unlocked_web_stacks", [])
	unlocked_game_topics = parsed.get("unlocked_game_topics", [])
	unlocked_web_topics = parsed.get("unlocked_web_topics", [])
	unlocked_technologies = parsed.get("unlocked_technologies", [])
	engine_equipped_techs = parsed.get("engine_equipped_techs", {})
	capital = int(parsed.get("capital", 2500))
	year = int(parsed.get("year", 1984))
	month = int(parsed.get("month", 1))
	week = int(parsed.get("week", 1))
	active_server_id = str(parsed.get("active_server_id", "garage_local"))
	projects_history = parsed.get("projects_history", [])
	active_webs = parsed.get("active_webs", [])
	competitors_state = parsed.get("competitors_state", [])
	announced_platforms = parsed.get("announced_platforms", ["commobox_64", "pc88_classic"])
	market_news = parsed.get("market_news", [])
	_ensure_defaults_from_catalog()
	return true

func save_options() -> void:
	AudioManager.set_volume_linear(float(options.get("sfx_volume", 0.85)))
	apply_ui_scale()
	var file := FileAccess.open(OPTIONS_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(options))

func _load_options() -> void:
	if FileAccess.file_exists(OPTIONS_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(OPTIONS_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			for k in parsed.keys():
				options[k] = parsed[k]
	AudioManager.set_volume_linear(float(options.get("sfx_volume", 0.85)))
	apply_ui_scale()
