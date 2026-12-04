class_name SoundBank
extends Node
## Players separados para preservar sobreposição. Sample compatível com Web sem threads.

const NAMES := ["ui", "step", "purchase", "coins", "delivery", "wood", "news", "day", "ambient"]

var _players: Dictionary = {}
var _unlocked := false
var _settings: Dictionary = {}


func _ready() -> void:
	for sound_name in NAMES:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.wav" % sound_name)
		player.volume_db = -10 if sound_name == "step" else -4
		if sound_name == "ambient":
			player.volume_db = -14
		add_child(player)
		_players[sound_name] = player
	_players.ambient.finished.connect(_repeat_ambient)


func unlock() -> void:
	_unlocked = true
	play("ambient")


func apply_settings(prefs: Dictionary) -> void:
	_settings = prefs
	AudioServer.set_bus_mute(0, prefs.muted)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(prefs.volume))))


func play(sound_name: String) -> void:
	if _unlocked and sound_name in _players:
		_players[sound_name].play()


func _repeat_ambient() -> void:
	play("ambient")
