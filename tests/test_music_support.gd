extends RefCounted
## What the tests of the music share: the setup of hub/specs/music.md, "How to test".
## Holds no tests. Only new_player and new_sounding_player put a MusicPlayer in the
## tree, and both set its settings_path first.

const FOLDER := "user://music_test"
const LIST_PATH := FOLDER + "/tracks.json"
const SETTINGS_PATH := FOLDER + "/settings.cfg"
const USUAL_LIST := '{"title":"t.tres","gameplay":["a.tres","b.tres","c.tres"]}'
const GOOD_TRACKS: Array[String] = ["t.tres", "a.tres", "b.tres", "c.tres"]
## What is recorded when the music is stopped.
const STOPPED := "-"
const DB_TOLERANCE := 0.001

## L1 to L12, each the whole text of the list. Null is no file.
const BROKEN_LISTS := {
	"L1": null,
	"L2": "",
	"L3": "{not json",
	"L4": '["t.tres"]',
	"L5": '{"gameplay":["a.tres"]}',
	"L6": '{"title":"t.tres"}',
	"L7": '{"title":5,"gameplay":["a.tres"]}',
	"L8": '{"title":"","gameplay":["a.tres"]}',
	"L9": '{"title":"t.tres","gameplay":"a.tres"}',
	"L10": '{"title":"t.tres","gameplay":[]}',
	"L11": '{"title":"t.tres","gameplay":["a.tres",5]}',
	"L12": '{"title":"t.tres","gameplay":["a.tres",""]}',
}


## Keeps the warnings of the music. Godot may call it from any thread.
class WarningLog extends Logger:
	var _mutex := Mutex.new()
	var _warnings: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String,
			_rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING or not code.begins_with("Music: "):
			return
		_mutex.lock()
		_warnings.append(code)
		_mutex.unlock()

	## Returns what was collected since the last call, and forgets it.
	func take() -> Array[String]:
		_mutex.lock()
		var result := _warnings
		_warnings = []
		_mutex.unlock()
		return result


var warnings: WarningLog
## What the newest player was told to play, by file name.
var heard: Array[String] = []

var _players: Array[MusicPlayer] = []


## Runs a test with the good tracks and the usual list in an otherwise empty folder,
## and clears up after it.
func with_files(check: Callable) -> String:
	_empty_folder()
	DirAccess.make_dir_recursive_absolute(FOLDER)
	for file_name in GOOD_TRACKS:
		save_track(file_name)
	write(LIST_PATH, USUAL_LIST)
	warnings = WarningLog.new()
	OS.add_logger(warnings)
	var result: Variant = check.call()
	OS.remove_logger(warnings)
	for player in _players:
		player.free()
	_players.clear()
	_empty_folder()
	DirAccess.remove_absolute(FOLDER)
	return result if result is String else "the test was aborted"


## A player in the tree that records in heard and plays nothing.
func new_player(list_path := LIST_PATH, settings_path := SETTINGS_PATH) -> MusicPlayer:
	var recorded: Array[String] = []
	heard = recorded
	var player := MusicPlayer.new()
	player.output_step = func(stream: AudioStream) -> void:
		recorded.append(STOPPED if stream == null else stream.resource_path.get_file())
	return _enter_tree(player, list_path, settings_path)


## A player that keeps its own output_step. Its tests set the volume to 0.
func new_sounding_player() -> MusicPlayer:
	return _enter_tree(MusicPlayer.new(), LIST_PATH, SETTINGS_PATH)


## Takes the player out of the tree, and returns how many milliseconds that took.
func leave_tree(player: MusicPlayer) -> int:
	var start := Time.get_ticks_msec()
	player.get_parent().remove_child(player)
	return Time.get_ticks_msec() - start


## Frees Output and not the player, and returns how many milliseconds that took.
func free_output(player: MusicPlayer) -> int:
	var start := Time.get_ticks_msec()
	output_of(player).free()
	return Time.get_ticks_msec() - start


func _enter_tree(player: MusicPlayer, list_path: String, settings_path: String) -> MusicPlayer:
	player.track_list_path = list_path
	player.settings_path = settings_path
	_players.append(player)
	(Engine.get_main_loop() as SceneTree).root.add_child(player)
	return player


## Takes steps with the newest player. Each is [what is done, what is then recorded],
## "" for nothing. After each the current track must be what was recorded last.
func check_steps(player: MusicPlayer, steps: Array) -> String:
	var expected := heard.duplicate()
	for i in steps.size():
		match steps[i][0]:
			"title":
				player.play_title()
			"gameplay":
				player.play_gameplay()
			"end":
				player.track_ended(player.start_number())
			_:
				return "unknown step %s" % steps[i][0]
		if steps[i][1] != "":
			expected.append(steps[i][1])
		var problem := check_heard(player, expected)
		if problem != "":
			return "step %d, %s: %s" % [i + 1, steps[i][0], problem]
	return ""


func check_heard(player: MusicPlayer, expected: Array) -> String:
	if heard != expected:
		return "recorded %s, expected %s" % [heard, expected]
	var current := "" if expected.is_empty() or expected[-1] == STOPPED else str(expected[-1])
	if player.current_track() != current:
		return "the current track is '%s', expected '%s'" % [player.current_track(), current]
	return ""


## Expects one warning with this beginning since the last look, or none for "".
func check_warnings(beginning: String) -> String:
	var found := warnings.take()
	if beginning == "":
		return "" if found.is_empty() else "unexpected warnings: %s" % [found]
	if found.size() != 1 or not found[0].begins_with(beginning):
		return "warnings %s, expected one that begins '%s'" % [found, beginning]
	return ""


func check_volume(player: MusicPlayer, percent: int, db: float) -> String:
	if player.volume() != percent:
		return "the volume is %d, expected %d" % [player.volume(), percent]
	var actual := output_of(player).volume_db
	# The difference of two infinities is not a number.
	if actual != db and not absf(actual - db) <= DB_TOLERANCE:
		return "the loudness at %d is %s dB, expected %s" % [percent, actual, db]
	return ""


func output_of(player: MusicPlayer) -> AudioStreamPlayer:
	return player.get_node("Output")


func list_text(title: Variant, gameplay: Array) -> String:
	return JSON.stringify({"title": title, "gameplay": gameplay})


## 0.1 seconds of silence, or no length at all.
func save_track(file_name: String, bytes := 800) -> void:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(bytes)
	stream.data = data
	ResourceSaver.save(stream, FOLDER.path_join(file_name))


## Null removes the file.
func write(path: String, text: Variant) -> void:
	if text == null:
		DirAccess.remove_absolute(path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _empty_folder() -> void:
	if not DirAccess.dir_exists_absolute(FOLDER):
		return
	for file_name in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(file_name))
