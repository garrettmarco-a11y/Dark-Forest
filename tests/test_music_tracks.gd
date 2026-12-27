extends "res://tests/test_music_support.gd"
## The track list, the next track, and what the code of the music may not call.
## T-numbers are those of hub/specs/music.md.

const Sources := preload("res://tests/test_sources.gd")

const AUDIO_FOLDER := "res://scripts/audio"
const CHANCE := "(?i)rand|shuffle|(?<![a-z])seed(?![a-z])"
const PLAYBACK := "(?<!\\w)(?:play|stop)\\s*\\(|(?<!\\w)playing\\s*=(?!=)"


func test_t1_the_real_list() -> String:
	var expected := {
		"title": "title_robotic_dreams.mp3",
		"gameplay": [
			"track_1_desolate_world.mp3", "track_2_deep_space_barrier.mp3",
			"track_3_crossed_stars.mp3",
		],
	}
	var list := TrackList.read("res://audio/music/tracks.json")
	return "" if list == expected else "read %s" % list


func test_t2_broken_lists_and_an_extra_key() -> String:
	return with_files(func() -> String:
		for broken in BROKEN_LISTS:
			write(LIST_PATH, BROKEN_LISTS[broken])
			var list := TrackList.read(LIST_PATH)
			if not list.is_empty():
				return "%s gives %s" % [broken, list]
		write(LIST_PATH, '{"title":"t.tres","gameplay":["a.tres","b.tres","c.tres"],"x": 1}')
		var good := TrackList.read(LIST_PATH)
		if good != {"title": "t.tres", "gameplay": ["a.tres", "b.tres", "c.tres"]}:
			return "with an extra key it gives %s" % good
		return ""
	)


func test_t3_the_next_position() -> String:
	# A list, a position and the result.
	for case in [
		[["a", "b", "c"], -1, 0], [["a", "b", "c"], 0, 1], [["a", "b", "c"], 1, 2],
		[["a", "b", "c"], 2, 0], [["a", "b", "c"], 3, 0], [["a", "b", "c"], -2, 0],
		[["a"], 0, 0], [[], 0, -1], [[], -1, -1],
	]:
		var tracks: Array = case[0].duplicate()
		var result := TrackList.next_position(tracks, case[1])
		if result != case[2]:
			return "%s at %d gives %d, expected %d" % [case[0], case[1], result, case[2]]
		if tracks != case[0]:
			return "%s at %d was changed to %s" % [case[0], case[1], tracks]
	return ""


func test_t4_no_chance_is_used() -> String:
	for sample in ["randi()", "a.pick_random()", "a.shuffle()", "RandomNumberGenerator.new()", "seed(1)"]:
		if RegEx.create_from_string(CHANCE).search(sample) == null:
			return "the check does not find %s" % sample
	var found := _find_in_code(CHANCE)
	return "" if found.is_empty() else "found %s" % [found]


# R5
func test_only_the_default_output_step_plays_and_stops() -> String:
	var found := _find_in_code(PLAYBACK)
	if found != ["music_player.gd: stop(", "music_player.gd: play("]:
		return "found %s" % [found]
	var text := FileAccess.get_file_as_string(AUDIO_FOLDER.path_join("music_player.gd"))
	var step := text.get_slice("func _play_on_output(", 1).get_slice("\n\n\n", 0)
	if not (step.contains("_output.play()") and step.contains("_output.stop()")):
		return "they are not in _play_on_output"
	return ""


## What the pattern finds in the code of the music, without comments and strings.
func _find_in_code(pattern: String) -> Array[String]:
	var sources := Sources.new()
	var result: Array[String] = []
	var paths := sources._files_in(AUDIO_FOLDER, ".gd")
	if paths.size() < 3:
		result.append("only %d files" % paths.size())
	for path in paths:
		var code := sources._code_only(FileAccess.get_file_as_string(path))
		for found in RegEx.create_from_string(pattern).search_all(code):
			result.append("%s: %s" % [path.get_file(), found.get_string()])
	return result
