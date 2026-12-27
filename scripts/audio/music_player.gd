class_name MusicPlayer
extends Node
## Plays the title track or the gameplay tracks, one after the other, and keeps the
## volume (hub/specs/music.md). A track or a list that cannot be read is logged once,
## and the music is silent until the next call of play_title or play_gameplay.

const TRACK_LIST_PATH := "res://audio/music/tracks.json"
const SETTINGS_PATH := "user://settings.cfg"
## How long after the stop of a playing or paused track Output may leave the tree, with
## the player or freed by itself.
## Leaving stops such a track and waits this long; if it was stopped shortly before,
## leaving waits for the rest of this time. Otherwise there is no wait. The audio thread
## lets go of a stopped track only when it mixes next. If the engine shuts down before
## that, Godot reports the track as leaked. The Dummy audio driver was measured to mix
## every 92 to 94 ms, and shorter waits did leak with it.
const RELEASE_WAIT_MSEC := 100

## These three may be set before the player enters the tree. The tracks are looked for
## in the folder of the list.
var track_list_path := TRACK_LIST_PATH
var settings_path := SETTINGS_PATH
## Takes an AudioStream to play from its beginning, or null to stop.
var output_step: Callable = _play_on_output

var _output := AudioStreamPlayer.new()
var _volume := Balance.DEFAULT_MUSIC_VOLUME
var _playlist: Array = []
var _position := -1
var _current_track := ""
var _start_number := 0
var _logged_paths := {}
## When a playing or paused track was last stopped, in Time.get_ticks_msec().
var _stopped_at_msec := -RELEASE_WAIT_MSEC
## Whether _output was given a track that has neither ended nor been stopped here. When
## only Output is freed, Godot has already stopped it by the time it leaves the tree.
var _holds_track := false


func _init() -> void:
	_output.name = "Output"
	_output.bus = &"Master"
	_output.finished.connect(_on_output_finished)
	# Not _exit_tree: Output leaves before its parent, and its track must be stopped by then.
	_output.tree_exiting.connect(_release_output)
	add_child(_output)


func _ready() -> void:
	_volume = MusicSettings.read_volume(settings_path)
	_apply_volume()


func play_title() -> void:
	var list := _read_list()
	if not list.is_empty():
		_play_from_first([list["title"]])


func play_gameplay() -> void:
	var list := _read_list()
	if not list.is_empty():
		_play_from_first(list["gameplay"])


## In percent. Never starts, stops or restarts a track.
func set_volume(percent: int) -> void:
	var clamped := clampi(percent, Balance.MUSIC_VOLUME_MIN, Balance.MUSIC_VOLUME_MAX)
	if clamped == _volume:
		return
	_volume = clamped
	_apply_volume()
	if not MusicSettings.write_volume(settings_path, _volume):
		_warn_once("Music: cannot save the volume to ", settings_path)


func volume() -> int:
	return _volume


## The file name as it stands in the list, or "" when silent.
func current_track() -> String:
	return _current_track


## How many tracks have been started.
func start_number() -> int:
	return _start_number


## Goes on to the next track, unless the start with this number has been replaced.
func track_ended(number: int) -> void:
	if _current_track == "" or number != _start_number:
		return
	_start_track(TrackList.next_position(_playlist, _position))


func _on_output_finished() -> void:
	# Before the next track starts, which sets it again.
	_holds_track = false
	track_ended(start_number())


## Falls silent and returns an empty dictionary if the list is unreadable.
func _read_list() -> Dictionary:
	var list := TrackList.read(track_list_path)
	if list.is_empty():
		_warn_once("Music: cannot read ", track_list_path)
		_fall_silent()
	return list


func _play_from_first(playlist: Array) -> void:
	_playlist = playlist
	_start_track(0)


func _start_track(position: int) -> void:
	var file_name: String = _playlist[position]
	var path := track_list_path.get_base_dir().path_join(file_name)
	var stream := _load_stream(path)
	if stream == null:
		_warn_once("Music: cannot play ", path)
		_fall_silent()
		return
	_position = position
	_start_number += 1
	_current_track = file_name
	output_step.call(stream)


## Returns null if the track is unreadable. Asks ResourceLoader, not FileAccess: an
## exported game holds only the imported form of an mp3.
func _load_stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	# A track without length would end and restart without pause.
	if stream == null or stream.get_length() <= 0.0:
		return null
	return stream


func _fall_silent() -> void:
	_current_track = ""
	output_step.call(null)


## The default output_step, and the only place that plays or stops anything.
func _play_on_output(stream: AudioStream) -> void:
	if stream == null:
		# True for a paused track too, unlike playing.
		if _output.has_stream_playback():
			_stopped_at_msec = Time.get_ticks_msec()
		_holds_track = false
		_output.stop()
		return
	_output.stream = stream
	_output.play()
	# False if the start failed.
	_holds_track = _output.has_stream_playback()


## Not through output_step: the music is not falling silent, its output is going away.
func _release_output() -> void:
	if _output.has_stream_playback():
		_play_on_output(null)
	elif _holds_track:
		# Only Output is being freed, and Godot stopped its track just now.
		_stopped_at_msec = Time.get_ticks_msec()
		_holds_track = false
	var wait_msec := _stopped_at_msec + RELEASE_WAIT_MSEC - Time.get_ticks_msec()
	if wait_msec > 0:
		OS.delay_msec(wait_msec)


## At 0 this is -INF, which is exactly silent.
func _apply_volume() -> void:
	_output.volume_db = linear_to_db(_volume / 100.0)


func _warn_once(message: String, path: String) -> void:
	if _logged_paths.has(path):
		return
	_logged_paths[path] = true
	push_warning(message + path)
