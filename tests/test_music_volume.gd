extends "res://tests/test_music_support.gd"
## The volume, its loudness and the settings file. T-numbers are those of
## hub/specs/music.md.


func test_t15_volume_and_loudness() -> String:
	return with_files(func() -> String:
		var player := new_player()
		# What is set, the volume and the loudness in dB.
		for case in [
			[100, 100, 0.0], [75, 75, -2.4988], [50, 50, -6.0206], [25, 25, -12.0412],
			[10, 10, -20.0], [1, 1, -40.0], [0, 0, -INF], [130, 100, 0.0], [-1, 0, -INF],
		]:
			player.set_volume(case[0])
			var problem := check_volume(player, case[1], case[2])
			if problem == "":
				problem = check_volume(new_player(), case[1], case[2])
				if problem != "":
					problem = "in a new player " + problem
			if problem != "":
				return "after set_volume(%d): %s" % [case[0], problem]
		return check_warnings("")
	)


func test_t16_volume_starts_and_stops_nothing() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.play_gameplay()
		var problem := ""
		for case in [[0, -INF], [80, -1.9382]]:
			player.set_volume(case[0])
			problem = check_volume(player, case[0], case[1])
			if problem == "":
				problem = check_heard(player, ["a.tres"])
			if problem != "":
				return problem
		write(LIST_PATH, list_text("none.tres", ["a.tres"]))
		player = new_player()
		player.play_title()
		player.set_volume(30)
		problem = check_volume(player, 30, -10.4576)
		return problem if problem != "" else check_heard(player, [STOPPED])
	)


func test_t17_reading_the_settings_file() -> String:
	return with_files(func() -> String:
		# The text of the file, the volume and the loudness in dB. Null is no file.
		for case in [
			[null, 55, -5.1927], ["", 55, -5.1927], ["[music]\n", 55, -5.1927],
			["[music]\nvolume=30", 30, -10.4576], ["[music]\nvolume=0", 0, -INF],
			["[music]\nvolume=100", 100, 0.0], ["[music]\nvolume=150", 100, 0.0],
			["[music]\nvolume=-5", 0, -INF], ["[music]\nvolume=40.6", 41, -7.7443],
			["[music]\nvolume=inf", 100, 0.0], ["[music]\nvolume=nan", 55, -5.1927],
			["[music]\nvolume=\"40\"", 55, -5.1927], ["[music]\nvolume=true", 55, -5.1927],
			["[music]\nvolume=abc", 55, -5.1927],
		]:
			write(SETTINGS_PATH, case[0])
			var problem := check_volume(new_player(), case[1], case[2])
			if problem == "":
				problem = check_warnings("")
			if problem == "":
				if case[0] == null:
					problem = "a file was made" if FileAccess.file_exists(SETTINGS_PATH) else ""
				elif FileAccess.get_file_as_string(SETTINGS_PATH) != case[0]:
					problem = "the file was changed"
			if problem != "":
				return "with %s: %s" % [case[0], problem]
		return ""
	)


func test_t18_writing_keeps_the_rest() -> String:
	return with_files(func() -> String:
		write(SETTINGS_PATH, "[music]\n\nother=2\n\n[video]\n\nx=1\n")
		new_player().set_volume(33)
		var problem := _check_file({"music": {"other": 2, "volume": 33}, "video": {"x": 1}})
		if problem != "":
			return problem
		write(SETTINGS_PATH, "[music]\nvolume=abc")
		new_player().set_volume(20)
		return _check_file({"music": {"volume": 20}})
	)


func test_t19_no_change_writes_nothing() -> String:
	return with_files(func() -> String:
		var player := new_player()
		player.set_volume(55)
		if FileAccess.file_exists(SETTINGS_PATH):
			return "setting the present volume made a file"
		player.set_volume(56)
		return _check_file({"music": {"volume": 56}})
	)


func test_t20_a_file_that_cannot_be_written() -> String:
	return with_files(func() -> String:
		var path := "user://music_test/no_such_folder/settings.cfg"
		var player := new_player(LIST_PATH, path)
		player.play_gameplay()
		player.set_volume(10)
		player.set_volume(11)
		var problem := check_volume(player, 11, -19.1721)
		if problem == "":
			problem = check_heard(player, ["a.tres"])
		return problem if problem != "" else check_warnings("Music: cannot save the volume to " + path)
	)


## Expects these sections, keys and values in the settings file and no others.
func _check_file(expected: Dictionary) -> String:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK:
		return "the file does not load: %s" % error_string(error)
	var actual := {}
	for section in config.get_sections():
		actual[section] = {}
		for key in config.get_section_keys(section):
			actual[section][key] = config.get_value(section, key)
	if actual != expected or not actual["music"]["volume"] is int:
		return "the file holds %s, expected %s" % [actual, expected]
	return ""
