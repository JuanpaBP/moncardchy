class_name AudioManager
extends Node

const DEFAULT_TRACK_PATH := "res://assets/audio/By the Fire.mp3"
const MUSIC_BUS := "Master"

var _player: AudioStreamPlayer

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = MUSIC_BUS
	_player.volume_db = -10.0
	_player.finished.connect(_on_player_finished)
	add_child(_player)

	if ResourceLoader.exists(DEFAULT_TRACK_PATH):
		var stream: AudioStream = load(DEFAULT_TRACK_PATH)
		play_loop(stream)
	else:
		push_warning("AudioManager: music file not found at %s" % DEFAULT_TRACK_PATH)

func play_loop(stream: AudioStream) -> void:
	if stream == null:
		return

	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif "loop" in stream:
		stream.set("loop", true)

	_player.stream = stream
	if not _player.playing:
		_player.play()

func _on_player_finished() -> void:
	if _player.stream != null:
		_player.play()

func set_muted(muted: bool) -> void:
	var bus_idx: int = AudioServer.get_bus_index(MUSIC_BUS)
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, muted)

func is_muted() -> bool:
	var bus_idx: int = AudioServer.get_bus_index(MUSIC_BUS)
	return AudioServer.is_bus_mute(bus_idx) if bus_idx >= 0 else false
