extends "res://tests/test_music_support.gd"
## Which track plays, what follows it, and what happens when one cannot be read.
## T-numbers and R-numbers are those of hub/specs/music.md. Nothing is heard: the
## players record, except in T21 and in the tests of sounding players that leave the
## tree or lose their Output, which play silence at volume 0.

## The least a wait of RELEASE_WAIT_MSEC can measure: 1 ms is lost to rounding.
const FULL_WAIT_MSEC := MusicPlayer.RELEASE_WAIT_MSEC - 1
## Leaving without a wait takes less than this, in the fastest of three tries: a busy
## machine may hold up any of them. Well below a full wait, which can measure 99 ms.
const NO_WAIT_MSEC := MusicPlayer.RELEASE_WAIT_MSEC - 50


func test_t5_the_real_tracks() -> String:
	return with_files(func() -> String:
		var player := new_player("res://audio/music/tracks.json")
		var problem := check_steps(player, [
			["title", "title_robotic_dreams.mp3"], ["end", "title_robotic_dreams.mp3"],
			["gameplay", "track_1_desolate_world.mp3"], ["end", "track_2_deep_space_barrier.mp3"],
			["end", "track_3_crossed_stars.mp3"], ["end", "track_1_desolate_world.mp3"],
			["end", "track_2_deep_space_barrier.mp3"], ["title", "title_robotic_dreams.mp3"],
		])
		if problem != "":
			return problem
		if player.start_number() != 8:
			return "the start number is %d, expected 8" % player.start_number()
		return check_warnings("")
	)


func test_t6_gameplay_again_starts_at_the_first() -> String:
	return with_files(func() -> String:
		return check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "b.tres"], ["gameplay", "a.tres"], ["gameplay", "a.tres"],
		])
	)


func test_t7_between_title_and_gameplay() -> String:
	return with_files(func() -> String:
		return check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "b.tres"], ["title", "t.tres"], ["end", "t.tres"],
			["gameplay", "a.tres"],
		])
	)


func test_t8_a_late_end_report() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.play_gameplay()
		var old_number := player.start_number()
		player.play_title()
		player.track_ended(old_number)
		var problem := check_heard(player, ["a.tres", "t.tres"])
		return problem if problem != "" else check_steps(player, [["end", "t.tres"]])
	)


func test_t9_a_late_end_report_of_the_same_file() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.play_gameplay()
		var old_number := player.start_number()
		player.play_gameplay()
		player.track_ended(old_number)
		return check_heard(player, ["a.tres", "a.tres"])
	)


func test_t10_a_file_twice_in_the_list() -> String:
	return with_files(func() -> String:
		write(LIST_PATH, list_text("t.tres", ["a.tres", "b.tres", "a.tres", "c.tres"]))
		var problem := check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "b.tres"], ["end", "a.tres"], ["end", "c.tres"],
			["end", "a.tres"], ["end", "b.tres"],
		])
		if problem != "":
			return problem
		write(LIST_PATH, list_text("t.tres", ["a.tres", "a.tres", "b.tres"]))
		return check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "a.tres"], ["end", "b.tres"], ["end", "a.tres"],
		])
	)


func test_t11_a_list_of_one() -> String:
	return with_files(func() -> String:
		write(LIST_PATH, list_text("t.tres", ["a.tres"]))
		return check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "a.tres"], ["end", "a.tres"],
		])
	)


func test_t12_output_reports_the_end() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.play_gameplay()
		output_of(player).finished.emit()
		return check_heard(player, ["a.tres", "b.tres"])
	)


func test_t13_broken_tracks() -> String:
	return with_files(func() -> String:
		write(FOLDER.path_join("bad.tres"), "not a resource")
		write(FOLDER.path_join("junk.mp3"), "junk")
		ResourceSaver.save(Gradient.new(), FOLDER.path_join("gradient.tres"))
		save_track("zero.tres", 0)
		# none.tres is not made.
		for broken in ["none.tres", "bad.tres", "junk.mp3", "gradient.tres", "zero.tres"]:
			if FileAccess.file_exists(FOLDER.path_join(broken)) != (broken != "none.tres"):
				return "%s is not as the test needs it" % broken
			write(LIST_PATH, list_text(broken, ["a.tres", broken, "b.tres"]))
			var player := new_player()
			var problem := check_steps(player, [
				["title", STOPPED], ["gameplay", "a.tres"], ["end", STOPPED], ["end", ""],
				["gameplay", "a.tres"], ["title", STOPPED],
			])
			if problem == "" and player.start_number() != 2:
				problem = "the start number is %d, expected 2" % player.start_number()
			if problem == "":
				problem = check_warnings("Music: cannot play user://music_test/" + broken)
			if problem != "":
				return "%s: %s" % [broken, problem]
		return ""
	)


func test_t14_broken_lists() -> String:
	return with_files(func() -> String:
		for broken in BROKEN_LISTS:
			write(LIST_PATH, USUAL_LIST)
			var player := new_player()
			var problem := check_steps(player, [["title", "t.tres"]])
			write(LIST_PATH, BROKEN_LISTS[broken])
			if problem == "":
				problem = check_steps(player, [["gameplay", STOPPED], ["title", STOPPED], ["end", ""]])
			write(LIST_PATH, USUAL_LIST)
			if problem == "":
				problem = check_steps(player, [["gameplay", "a.tres"]])
			if problem == "":
				problem = check_warnings("Music: cannot read user://music_test/tracks.json")
			if problem != "":
				return "%s: %s" % [broken, problem]
		return ""
	)


# R6
func test_a_path_is_logged_once_also_if_it_worked_in_between() -> String:
	return with_files(func() -> String:
		var player := new_player()
		for i in 2:
			write(LIST_PATH, null)
			player.play_title()
			write(LIST_PATH, USUAL_LIST)
			player.play_title()
		var problem := check_heard(player, [STOPPED, "t.tres", STOPPED, "t.tres"])
		return problem if problem != "" else check_warnings("Music: cannot read " + LIST_PATH)
	)


# R2, edge case 9
func test_the_list_is_not_read_when_a_track_ends() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.play_gameplay()
		write(LIST_PATH, null)
		var problem := check_steps(player, [["end", "b.tres"]])
		return problem if problem != "" else check_warnings("")
	)


# R5
func test_the_track_and_the_number_are_set_before_the_output() -> String:
	return with_files(func() -> String:
		var player := new_player()
		var seen := []
		player.output_step = func(_stream: AudioStream) -> void:
			seen.append([player.current_track(), player.start_number()])
		player.play_title()
		player.play_gameplay()
		write(LIST_PATH, null)
		player.play_title()
		var expected := [["t.tres", 1], ["a.tres", 2], ["", 2]]
		return "" if seen == expected else "seen %s, expected %s" % [seen, expected]
	)


# R1
func test_the_player_has_one_output_on_the_master_bus() -> String:
	return with_files(func() -> String:
		var player := new_player()
		if player.get_child_count() != 1 or not player.get_child(0) is AudioStreamPlayer:
			return "its children are %s" % [player.get_children()]
		var output := player.get_child(0) as AudioStreamPlayer
		if output.name != &"Output" or output.bus != &"Master":
			return "the child is %s on the bus %s" % [output.name, output.bus]
		return check_heard(player, [])
	)


func test_t21_the_default_output_step() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var player := new_sounding_player()
		var problem := check_volume(player, 0, -INF)
		if problem != "":
			return problem
		player.play_title()
		var output := output_of(player)
		if not output.playing:
			return "it does not play"
		if output.stream == null or not output.stream.resource_path.ends_with("t.tres"):
			return "it plays %s" % output.stream
		if player.current_track() != "t.tres":
			return "the current track is '%s'" % player.current_track()
		problem = check_volume(player, 0, -INF)
		if problem != "":
			return problem
		player.output_step.call(null)
		return "it still plays after null" if output.playing else ""
	)


# R5
func test_a_player_that_records_leaves_the_tree_unchanged() -> String:
	return with_files(func() -> String:
		var silent := new_player()
		silent.get_parent().remove_child(silent)
		var problem := check_heard(silent, [])
		if problem != "":
			return "silent: " + problem
		var player := new_player()
		player.play_gameplay()
		player.get_parent().remove_child(player)
		problem = check_heard(player, ["a.tres"])
		if problem != "":
			return problem
		return "" if player.start_number() == 1 else "the start number is %d" % player.start_number()
	)


# R5
func test_a_player_that_sounds_is_stopped_when_it_leaves_the_tree() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var player := new_sounding_player()
		player.play_gameplay()
		var output := output_of(player)
		if not output.playing:
			return "it does not play"
		# Leaving the tree ends playing in any case. Only a stop before that lets go of
		# the track in time, so this looks at the moment just before Output has left.
		var seen: Array[bool] = []
		output.tree_exiting.connect(func() -> void: seen.append(output.playing))
		player.get_parent().remove_child(player)
		if seen != [false]:
			return "playing while it leaves the tree: %s, expected [false]" % [seen]
		if output.playing:
			return "it still plays after it has left the tree"
		if player.current_track() != "a.tres" or player.start_number() != 1:
			return "the track is '%s', number %d" % [player.current_track(), player.start_number()]
		return ""
	)


# R5
func test_a_paused_player_is_stopped_when_it_leaves_the_tree() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var player := new_sounding_player()
		player.play_gameplay()
		var output := output_of(player)
		output.stream_paused = true
		if output.playing or not output.stream_paused or not output.has_stream_playback():
			return "it does not hold a paused track"
		leave_tree(player)
		if output.playing or output.has_stream_playback():
			return "it still holds its track after it has left the tree"
		if player.current_track() != "a.tres" or player.start_number() != 1:
			return "the track is '%s', number %d" % [player.current_track(), player.start_number()]
		return ""
	)


# R5
func test_leaving_the_tree_waits_until_the_track_is_let_go() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		for case in ["playing", "paused", "just stopped"]:
			var player := new_sounding_player()
			player.play_title()
			if not output_of(player).playing:
				return "%s: it does not play" % case
			if case == "paused":
				output_of(player).stream_paused = true
			var start := Time.get_ticks_msec()
			if case == "just stopped":
				player.output_step.call(null)
			leave_tree(player)
			var msec := Time.get_ticks_msec() - start
			if msec < FULL_WAIT_MSEC:
				return "%s: it has left after %d ms" % [case, msec]
		return ""
	)


# R5
func test_leaving_the_tree_waits_only_for_the_rest_of_the_time() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var times: Array[int] = []
		for i in 3:
			var player := new_sounding_player()
			player.play_title()
			var start := Time.get_ticks_msec()
			player.output_step.call(null)
			OS.delay_msec(50)
			times.append(leave_tree(player))
			var msec := Time.get_ticks_msec() - start
			if msec < FULL_WAIT_MSEC:
				return "it has left %d ms after the stop" % msec
		return "" if times.min() < FULL_WAIT_MSEC else "leaving took %s ms" % [times]
	)


# R5
func test_leaving_the_tree_does_not_wait_without_a_track() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		for case in ["never started", "told to stop", "paused without a track", "replaced"]:
			var times: Array[int] = []
			# Each has left before the next begins: a wait after a stop would run out for all at once.
			for i in 3:
				var player := new_player() if case == "replaced" else new_sounding_player()
				match case:
					"told to stop":
						player.output_step.call(null)
					"paused without a track":
						output_of(player).stream_paused = true
					"replaced":
						player.play_title()
				times.append(leave_tree(player))
			if times.min() >= NO_WAIT_MSEC:
				return "%s: leaving took %s ms" % [case, times]
		return ""
	)


# R5
func test_leaving_the_tree_does_not_wait_long_after_the_stop() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var players: Array[MusicPlayer] = []
		for i in 3:
			var player := new_sounding_player()
			player.play_title()
			if not output_of(player).playing:
				return "it does not play"
			player.output_step.call(null)
			players.append(player)
		OS.delay_msec(MusicPlayer.RELEASE_WAIT_MSEC + 10)
		var times := players.map(leave_tree)
		return "" if times.min() < NO_WAIT_MSEC else "leaving took %s ms" % [times]
	)


# T26, R5
func test_a_player_paused_with_the_tree_is_stopped_when_it_leaves_the_tree() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var player := new_sounding_player()
		player.play_gameplay()
		var tree := player.get_tree()
		tree.paused = true
		# On its own, so that the tree goes on also if a script error ends it.
		var problem: Variant = _leave_while_paused(player)
		tree.paused = false
		return problem if problem is String else "the test was aborted"
	)


func _leave_while_paused(player: MusicPlayer) -> String:
	var output := output_of(player)
	if output.playing or not output.stream_paused or not output.has_stream_playback():
		return "it does not hold a paused track"
	var seen := []
	output.tree_exiting.connect(func() -> void:
		seen.append([output.playing, output.has_stream_playback()]))
	var msec := leave_tree(player)
	if seen != [[false, false]]:
		return "playing and holding a track while it leaves: %s, expected both false, once" % [seen]
	if msec < FULL_WAIT_MSEC:
		return "it has left after %d ms" % msec
	if output.playing:
		return "it plays after it has left the tree"
	return _check_first_gameplay_track(player)


# T27 d, R5
func test_leaving_the_tree_waits_after_a_paused_track_was_stopped() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var player := new_sounding_player()
		player.play_gameplay()
		var output := output_of(player)
		output.stream_paused = true
		if output.playing or not output.has_stream_playback():
			return "it does not hold a paused track"
		var start := Time.get_ticks_msec()
		player.output_step.call(null)
		leave_tree(player)
		var msec := Time.get_ticks_msec() - start
		if msec < FULL_WAIT_MSEC:
			return "it has left %d ms after the stop" % msec
		return _check_first_gameplay_track(player)
	)


# R5
func test_freeing_only_the_output_waits_until_the_track_is_let_go() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		for case in ["playing", "paused"]:
			var player := new_sounding_player()
			player.play_gameplay()
			var output := output_of(player)
			output.stream_paused = case == "paused"
			if output.playing != (case == "playing") or not output.has_stream_playback():
				return "%s: it does not hold such a track" % case
			var msec := free_output(player)
			if msec < FULL_WAIT_MSEC:
				return "%s: Output was freed after %d ms" % [case, msec]
			var problem := _check_first_gameplay_track(player)
			if problem != "":
				return "%s: %s" % [case, problem]
			# with_files frees the player.
			leave_tree(player)
		return ""
	)


# R5
func test_freeing_only_the_output_does_not_wait_without_a_track() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		for case in ["never started", "stopped long ago", "replaced"]:
			var players: Array[MusicPlayer] = []
			for i in 3:
				var player := new_player() if case == "replaced" else new_sounding_player()
				if case != "never started":
					player.play_gameplay()
				if case == "stopped long ago":
					if not output_of(player).playing:
						return "%s: it does not play" % case
					player.output_step.call(null)
				players.append(player)
			if case == "stopped long ago":
				OS.delay_msec(MusicPlayer.RELEASE_WAIT_MSEC + 10)
			var times := players.map(free_output)
			if times.min() >= NO_WAIT_MSEC:
				return "%s: freeing Output took %s ms" % [case, times]
		return ""
	)


# R5. Output's report of the end is sent by hand, so no track has to end.
func test_freeing_only_the_output_after_the_end_of_a_track() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var times: Array[int] = []
		for i in 3:
			var player := new_sounding_player()
			player.play_title()
			if not output_of(player).playing:
				return "it does not play"
			# The next track is started on nothing, so none follows on Output.
			player.output_step = func(_stream: AudioStream) -> void: pass
			output_of(player).finished.emit()
			times.append(free_output(player))
		if times.min() >= NO_WAIT_MSEC:
			return "nothing follows: freeing Output took %s ms" % [times]
		var followed := new_sounding_player()
		followed.play_title()
		output_of(followed).finished.emit()
		if followed.start_number() != 2 or not output_of(followed).playing:
			return "no track follows"
		var msec := free_output(followed)
		return "" if msec >= FULL_WAIT_MSEC else "a track follows: Output was freed after %d ms" % msec
	)


# T33, R5
func test_freeing_only_the_output_waits_only_for_the_rest_of_the_time() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var times: Array[int] = []
		for i in 3:
			var player := new_sounding_player()
			player.play_gameplay()
			if not output_of(player).playing:
				return "it does not play"
			var start := Time.get_ticks_msec()
			player.output_step.call(null)
			OS.delay_msec(60)
			times.append(free_output(player))
			var msec := Time.get_ticks_msec() - start
			if msec < FULL_WAIT_MSEC:
				return "Output was freed %d ms after the stop" % msec
			var problem := _check_first_gameplay_track(player)
			if problem != "":
				return problem
		return "" if times.min() < FULL_WAIT_MSEC else "freeing Output took %s ms" % [times]
	)


# T34, R5. Godot prints its own error, "Playback can only happen when a node is inside the
# scene tree", once for each of the three players. It is expected and fails no test.
func test_freeing_only_the_output_does_not_wait_after_a_start_that_failed() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nvolume=0\n")
		var times: Array[int] = []
		for i in 3:
			var player := new_sounding_player()
			var root := player.get_parent()
			player.play_gameplay()
			var output := output_of(player)
			if not output.playing:
				return "it does not play"
			# This waits until the first track is let go, so no rest of that time is left.
			leave_tree(player)
			player.play_gameplay()
			if output.has_stream_playback():
				return "it holds a track that was started outside the tree"
			root.add_child(player)
			if output.playing or output.has_stream_playback():
				return "it plays or holds a track after it was put back in the tree"
			times.append(free_output(player))
			# The number is counted before output_step is called, so the failed start counts.
			var problem := _check_first_gameplay_track(player, 2)
			if problem != "":
				return problem
		return "" if times.min() < NO_WAIT_MSEC else "freeing Output took %s ms" % [times]
	)


## That a sounding player still names the track of play_gameplay, and has logged nothing.
func _check_first_gameplay_track(player: MusicPlayer, start_number := 1) -> String:
	if player.current_track() != "a.tres" or player.start_number() != start_number:
		return "the track is '%s', number %d" % [player.current_track(), player.start_number()]
	return check_warnings("")


func test_t22_constants_and_paths() -> String:
	var player := MusicPlayer.new()
	var actual := [
		Balance.DEFAULT_MUSIC_VOLUME, Balance.MUSIC_VOLUME_MIN, Balance.MUSIC_VOLUME_MAX,
		MusicPlayer.TRACK_LIST_PATH, MusicPlayer.SETTINGS_PATH,
		MusicSettings.SECTION, MusicSettings.KEY,
		player.track_list_path, player.settings_path, player.start_number(),
	]
	player.free()
	var expected := [
		55, 0, 100, "res://audio/music/tracks.json", "user://settings.cfg", "music", "volume",
		"res://audio/music/tracks.json", "user://settings.cfg", 0,
	]
	return "" if actual == expected else "they are %s" % [actual]


func test_t23_the_game_is_not_touched() -> String:
	return with_files(func() -> String:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1
		var game := Game.new(rng)
		game.new_game()
		var snapshot := game.state.snapshot()
		var rng_state := rng.state
		var problem := check_steps(new_player(), [
			["gameplay", "a.tres"], ["end", "b.tres"], ["end", "c.tres"], ["end", "a.tres"],
		])
		if problem != "":
			return problem
		if game.state.snapshot() != snapshot:
			return "the state changed"
		return "" if rng.state == rng_state else "the generator was used"
	)
