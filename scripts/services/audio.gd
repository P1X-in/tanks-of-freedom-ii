class_name AudioManager
extends Node


const BUS_SFX: String = "SFX"
const BUS_MUSIC: String = "Music"


var samples: Dictionary[String, AudioStreamPlayer] = {}
var soundtracks: Dictionary[String, AudioStreamPlayer] = {}
var current_track: AudioStreamPlayer = null
var _last_requested_track: AudioStreamPlayer = null

var master_switch: bool = false
var sounds_enabled: bool = true
var music_enabled: bool = true


func _ready() -> void:
	register_sample("click", preload("res://assets/audio/menu.wav"))
	register_sample("menu_click", preload("res://assets/audio/menu_click.wav"))
	register_sample("menu_back", preload("res://assets/audio/menu_back.wav"))
	register_sample("explosion", preload("res://assets/audio/explosion.wav"))
	register_sample("map_click", preload("res://assets/audio/map_click.wav"))
	register_sample("fanfare", preload("res://assets/audio/fanfare.wav"))
	register_sample("failfare", preload("res://assets/audio/failfare.wav"))

	register_track("intro", preload("res://assets/audio/soundtrack/grand_beats_intro.ogg"))
	register_track("menu", preload("res://assets/audio/soundtrack/grand_beats_menu_soundtrack.ogg"))
	register_track("soundtrack_1", preload("res://assets/audio/soundtrack/grand_beats_soundtrack_1_metal.ogg"))
	register_track("soundtrack_2", preload("res://assets/audio/soundtrack/grand_beats_110.ogg"))
	register_track("soundtrack_3", preload("res://assets/audio/soundtrack/reduz_all_star_champion_sheep.ogg"))
	register_track("soundtrack_4", preload("res://assets/audio/soundtrack/reduz_like_a_whale.ogg"))
	register_track("soundtrack_5", preload("res://assets/audio/soundtrack/reduz_the_sorrows_of_a_crab.ogg"))
	register_track("soundtrack_6", preload("res://assets/audio/soundtrack/reduz_capybara_love.ogg"))


func play(sample_name: String) -> void:
	if not master_switch or not sounds_enabled:
		return

	if not samples.has(sample_name):
		return

	samples[sample_name].play()


func track(track_name: String) -> void:
	if not soundtracks.has(track_name):
		return

	_last_requested_track = soundtracks[track_name]

	if not master_switch or not music_enabled:
		return

	stop()
	soundtracks[track_name].play()
	current_track = soundtracks[track_name]


func is_playing(track_name: String) -> bool:
	if not music_enabled:
		return false

	if not soundtracks.has(track_name):
		return false

	return soundtracks[track_name].is_playing()


func stop(track_name: String = "") -> void:
	for registered_track: AudioStreamPlayer in soundtracks.values():
		registered_track.stop()

	if (track_name == null or track_name == "") and current_track != null:
		current_track.stop()
		current_track = null
	elif soundtracks.has(track_name):
		soundtracks[track_name].stop()


func pause(track_name: String = "") -> void:
	if (track_name == null or track_name == "") and current_track != null:
		current_track.set_stream_paused(true)
	elif soundtracks.has(track_name):
		soundtracks[track_name].set_stream_paused(true)


func unpause(track_name: String = "")-> void:
	if (track_name == null or track_name == "") and current_track != null:
		current_track.set_stream_paused(false)
	elif soundtracks.has(track_name):
		soundtracks[track_name].set_stream_paused(false)


func register_sample(sample_name: String, stream: Resource) -> void:
	if stream == null:
		return

	var sfx: AudioStreamPlayer = AudioStreamPlayer.new()
	get_tree().get_root().call_deferred("add_child", sfx)
	sfx.set_stream(stream)
	sfx.set_bus(BUS_SFX)

	samples[sample_name] = sfx


func register_track(track_name: String, stream: Resource) -> void:
	if stream == null:
		return

	var new_track: AudioStreamPlayer = AudioStreamPlayer.new()
	get_tree().get_root().call_deferred("add_child", new_track)
	new_track.set_stream(stream)
	new_track.set_bus(BUS_MUSIC)

	soundtracks[track_name] = new_track


func restart_track() -> void:
	if not master_switch or not music_enabled:
		return

	if _last_requested_track != null and not _last_requested_track.is_playing():
		current_track = _last_requested_track
		_last_requested_track.play()
