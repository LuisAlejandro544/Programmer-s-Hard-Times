## Gestor centralizado de efectos de sonido CC0 para "Programmer's Hard Times".
##
## Propósito:
## - Cargar los archivos .wav importados en `res://assets/sfx/`.
## - Proveer un pool de reproductores `AudioStreamPlayer` para evitar cortes al sonar
##   varios clics o efectos seguidos en dispositivos móviles.
## - Aplicar el volumen configurado en Opciones.
extends Node

const SFX_PATHS := {
	"click": "res://assets/sfx/click_001.wav",
	"tick": "res://assets/sfx/tick_001.wav",
	"confirm": "res://assets/sfx/confirmation_001.wav",
	"launch": "res://assets/sfx/confirmation_002.wav",
	"back": "res://assets/sfx/back_001.wav",
	"error": "res://assets/sfx/error_002.wav",
	"bug_fix": "res://assets/sfx/glitch_001.wav",
	"open": "res://assets/sfx/open_001.wav",
	"close": "res://assets/sfx/close_001.wav",
	"select": "res://assets/sfx/select_001.wav",
	"coin": "res://assets/sfx/drop_002.wav",
	"alert": "res://assets/sfx/bong_001.wav",
}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0
var _volume_linear: float = 0.85

func _ready() -> void:
	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_streams[key] = load(path)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	set_volume_linear(_volume_linear)

func set_volume_linear(vol: float) -> void:
	_volume_linear = clampf(vol, 0.0, 1.0)
	var db := -80.0 if _volume_linear <= 0.01 else linear_to_db(_volume_linear)
	for p in _players:
		p.volume_db = db

func get_volume_linear() -> float:
	return _volume_linear

func play_sfx(key: String) -> void:
	if not _streams.has(key) or _players.is_empty():
		return
	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = _streams[key]
	p.play()

func play_click() -> void: play_sfx("click")
func play_tick() -> void: play_sfx("tick")
func play_confirm() -> void: play_sfx("confirm")
func play_launch() -> void: play_sfx("launch")
func play_back() -> void: play_sfx("back")
func play_error() -> void: play_sfx("error")
func play_bug_fix() -> void: play_sfx("bug_fix")
func play_open() -> void: play_sfx("open")
func play_close() -> void: play_sfx("close")
func play_select() -> void: play_sfx("select")
func play_coin() -> void: play_sfx("coin")
func play_alert() -> void: play_sfx("alert")
