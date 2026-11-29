## Estado global, persistencia de partida y puente hacia el núcleo Rust + Lua 5.5.1.
##
## Propósito:
## - Instanciar `SimulationCore` y `PixelSpriteFactory` (GDExtension en Rust).
## - Leer los scripts Lua (`res://lua/*.lua`) vía `FileAccess` (compatible con APK Android)
##   y pasarlos a Rust para poblar el catálogo y las reglas deterministas.
## - Mantener el estado del jugador (personaje, 7 atributos hasta máx. 50, lenguaje experto,
##   capital inicial, fecha, servidores, historial de juegos y webs activas) y guardar/cargar JSON.
extends Node

const SAVE_PATH := "user://savegame.json"
const OPTIONS_PATH := "user://options.json"

var sim_core: Node = null
var sprite_factory: RefCounted = null
var catalog: Dictionary = {}

# Ruta destino para la pantalla de carga entre escenas
var next_scene_path: String = "res://scenes/main_menu.tscn"
var loading_subtitle: String = "Preparando entorno de 1984..."

# Opciones persistentes
var options: Dictionary = {
	"sfx_volume": 0.85,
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
var expert_language_id: String = "asm6502"
var expert_language_name: String = "Ensamblador 6502"
var specialty: String = "game" # "game" o "web"
var unlocked_game_frameworks: Array = ["spritecore_64"]
var unlocked_web_stacks: Array = []

var capital: int = 2500
var year: int = 1984
var month: int = 1
var week: int = 1
var active_server_id: String = "garage_local"
var projects_history: Array = []
var active_webs: Array = []

func _ready() -> void:
	_load_options()
	_init_rust_bridge()

func _init_rust_bridge() -> void:
	if ClassDB.class_exists(&"SimulationCore"):
		sim_core = ClassDB.instantiate(&"SimulationCore")
		add_child(sim_core)
	if ClassDB.class_exists(&"PixelSpriteFactory"):
		sprite_factory = ClassDB.instantiate(&"PixelSpriteFactory")

	var cat_src := FileAccess.get_file_as_string("res://lua/catalog_1980s.lua")
	var rules_src := FileAccess.get_file_as_string("res://lua/simulation_rules.lua")
	if sim_core != null and not cat_src.is_empty() and not rules_src.is_empty():
		var ok: bool = sim_core.call("load_lua_scripts", cat_src, rules_src)
		if ok:
			var raw_json: String = sim_core.call("get_catalog_json")
			var parsed = JSON.parse_string(raw_json)
			if typeof(parsed) == TYPE_DICTIONARY:
				catalog = parsed

## Convierte bytes RGBA8 generados por Rust en una ImageTexture nítida de Pixel Art.
func make_texture_from_bytes(bytes: PackedByteArray, width: int, height: int) -> ImageTexture:
	if bytes.is_empty():
		return ImageTexture.new()
	var img := Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, bytes)
	return ImageTexture.create_from_image(img)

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

	capital = int(catalog.get("STARTING_CAPITAL", 2500))
	year = 1984
	month = 1
	week = 1
	active_server_id = "garage_local"
	projects_history = []
	active_webs = []
	save_game()

func can_create_game() -> bool:
	return not unlocked_game_frameworks.is_empty()

func can_create_web() -> bool:
	return not unlocked_web_stacks.is_empty()

func get_server_info(server_id: String) -> Dictionary:
	for s in catalog.get("SERVER_TIERS", []):
		if str(s.get("id", "")) == server_id:
			return s
	return {"id": "garage_local", "name": "Servidor Casero (Garaje)", "monthly_cost": 0, "capacity": 180}

func get_monthly_upkeep() -> int:
	var rent := int(catalog.get("MONTHLY_GARAGE_RENT", 150))
	var srv := get_server_info(active_server_id)
	return rent + int(srv.get("monthly_cost", 0))

## Avanza N semanas en el calendario y cobra/paga balances mensuales si cambia el mes.
func advance_weeks(weeks_count: int) -> Dictionary:
	var monthly_report := {"month_closed": false, "web_income": 0, "upkeep": 0}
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
		"expert_language_id": expert_language_id,
		"expert_language_name": expert_language_name,
		"specialty": specialty,
		"unlocked_game_frameworks": unlocked_game_frameworks,
		"unlocked_web_stacks": unlocked_web_stacks,
		"capital": capital,
		"year": year,
		"month": month,
		"week": week,
		"active_server_id": active_server_id,
		"projects_history": projects_history,
		"active_webs": active_webs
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
	expert_language_id = str(parsed.get("expert_language_id", "asm6502"))
	expert_language_name = str(parsed.get("expert_language_name", "Ensamblador 6502"))
	specialty = str(parsed.get("specialty", "game"))
	unlocked_game_frameworks = parsed.get("unlocked_game_frameworks", [])
	unlocked_web_stacks = parsed.get("unlocked_web_stacks", [])
	capital = int(parsed.get("capital", 2500))
	year = int(parsed.get("year", 1984))
	month = int(parsed.get("month", 1))
	week = int(parsed.get("week", 1))
	active_server_id = str(parsed.get("active_server_id", "garage_local"))
	projects_history = parsed.get("projects_history", [])
	active_webs = parsed.get("active_webs", [])
	return true

func save_options() -> void:
	AudioManager.set_volume_linear(float(options.get("sfx_volume", 0.85)))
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
