extends Node

const MUSIC_FILE = "res://assets/sound/tatamusic-cute-cute-music-579417.mp3"
var music_enabled := true
var music_volume := 0.5

var music_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	add_child(music_player)

	music_player.stream = load(MUSIC_FILE)
	music_player.stream.loop = true
	music_player.volume_db = linear_to_db(music_volume)
	music_player.play()

func set_music_enabled(enabled: bool):
	music_enabled = enabled
	music_player.stream_paused = not enabled

func set_music_volume(value: float):
	music_volume = value / 100.0

	if music_volume <= 0:
		music_player.volume_db = -80.0
	else:
		music_player.volume_db = linear_to_db(music_volume)
