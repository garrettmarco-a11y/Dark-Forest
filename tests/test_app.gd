extends RefCounted
## Tests of scenes/app.tscn and scripts/ui/app.gd: the launch, the ways between the
## screens and the music that goes with them (hub/specs/title_screen.md, whose T-numbers
## these are). The title screen by itself is in test_title_screen.gd.

const Support := preload("res://tests/test_app_support.gd")
const TITLE_TRACK := "title_robotic_dreams.mp3"
const FIRST_GAMEPLAY_TRACK := "track_1_desolate_world.mp3"


## Gives the body App on a stage, and clears up after it. The body returns "" or a problem.
func _in_app(body: Callable, list_path := Support.SHIPPED_LIST) -> String:
	var stage := Support.AppStage.new(list_path)
	var result: Variant = await body.call(stage)
	stage.close()
	return result if result is String else "the test was aborted"


func _check_calls(stage: Support.AppStage, expected: Array) -> String:
	return "" if stage.music.calls == expected \
			else "the calls are %s, not %s" % [stage.music.calls, expected]


## With a track list that cannot be read there is never a track.
func _check_track(stage: Support.AppStage, expected: String) -> String:
	if stage.music.track_list_path == Support.NO_LIST:
		expected = ""
	var track := stage.music.current_track()
	return "" if track == expected else "the track is '%s', not '%s'" % [track, expected]


# --- Launch ---

func test_t1_the_game_launches_into_the_title_screen() -> String:
	if ProjectSettings.get_setting("application/run/main_scene") != "res://scenes/app.tscn":
		return "the main scene is %s" % ProjectSettings.get_setting("application/run/main_scene")
	for property in ProjectSettings.get_property_list():
		if property["name"].begins_with("autoload/"):
			return "there is an autoload: %s" % property["name"]
	return await _in_app(func(stage: Support.AppStage) -> String:
		if stage.app.scene_file_path != "res://scenes/app.tscn" or stage.title() == null:
			return "the screen is %s" % stage.app.current_screen
		if stage.app.get_children() != [stage.music, stage.title()] or stage.music.name != &"Music":
			return "App holds %s" % [stage.app.get_children()]
		var problem := _check_calls(stage, ["play_title"])
		return problem if problem != "" else _check_track(stage, TITLE_TRACK))


func test_t2_smallest_window_size() -> String:
	# The stage sets it to 0x0 first.
	return await _in_app(func(stage: Support.AppStage) -> String:
		return "" if stage.root.min_size == Vector2i(1280, 720) \
				else "it is %s" % stage.root.min_size)


# --- The slider ---

func test_t14_the_volume_outlives_a_run() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		stage.title().volume_slider.value = 30
		if stage.music.volume() != 30:
			return "the volume is %d" % stage.music.volume()
		var problem := _check_calls(stage, ["play_title", "set_volume 30"])
		if problem == "":
			problem = stage.go(["BeginMonitoring", "end", "MainMenuButton"])
		if problem != "":
			return problem
		var title := stage.title()
		if title.volume_slider.value != 30.0 or title.volume_value.text != "30%":
			return "it shows %s and '%s'" % [title.volume_slider.value, title.volume_value.text]
		return _check_calls(stage, ["play_title", "set_volume 30", "play_gameplay", "play_title"]))


# --- Keyboard ---

func test_t15_enter_starts_one_run() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		await stage.prepare_input()
		stage.key(KEY_ENTER)
		var problem := stage.check_first_run()
		if problem != "":
			return problem
		var play := stage.play()
		for i in 2:
			if stage.focus() != null:
				return "%s has the focus" % stage.focus_name()
			stage.key(KEY_ENTER)
		return stage.check_first_run() if stage.play() == play else "another run was started")


# --- The ways between the screens ---

func test_t16_two_presses_start_one_run() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		var button := stage.button("BeginMonitoring")
		button.pressed.emit()
		var play := stage.play()
		button.pressed.emit()
		if stage.play() != play:
			return "the second press changed the screen"
		var problem := stage.check_first_run()
		return problem if problem != "" else _check_calls(stage, ["play_title", "play_gameplay"]))


func test_t16_double_click_on_begin_monitoring() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		await stage.prepare_input()
		var place := stage.middle_of("BeginMonitoring")
		stage.click(place)
		var play := stage.play()
		var problem := stage.check_first_run()
		if problem != "":
			return problem
		await stage.frames(2)
		stage.click(place, true)
		return stage.check_first_run() if stage.play() == play else "the screen changed")


func test_t16_double_click_on_a_new_title_screen() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		await stage.prepare_input()
		var problem := stage.go(["BeginMonitoring", "end", "MainMenuButton"])
		if problem != "":
			return problem
		await stage.frames(2)
		var title := stage.title()
		var place := stage.middle_of("FieldManualButton")
		stage.click(place, true)
		if title.field_manual.visible or stage.focus_name() != "BeginMonitoring":
			return "the first click was not dropped: the focus is on '%s'" % stage.focus_name()
		stage.click(place, true)
		if not title.field_manual.is_visible_in_tree():
			return "the second click did not open the manual"
		return "" if stage.title() == title and stage.quits.is_empty() \
				else "the screen changed, or it quits")


## Edge case 2, by mouse from the first click on, over each button of the title screen.
func test_t16_double_click_on_main_menu() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		await stage.prepare_input()
		for wanted in ["BeginMonitoring", "Quit"]:
			var problem := stage.go(["BeginMonitoring", "end"])
			if problem != "":
				return problem
			await stage.frames(3)
			stage.click(stage.middle_of("MainMenuButton"))
			var title := stage.title()
			if title == null:
				return "the click on Main Menu did nothing"
			await stage.frames(2)
			stage.click(stage.middle_of(wanted), true)
			if stage.title() != title or not stage.quits.is_empty():
				return "the second click pressed %s" % wanted
		return "")


## R2: only a double click that comes first is dropped.
func test_t16_every_other_press_goes_through() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		await stage.prepare_input()
		var problem := stage.go(["BeginMonitoring", "end", "MainMenuButton"])
		if problem != "":
			return problem
		await stage.frames(2)
		var place := stage.middle_of("Quit")
		stage.click(place)
		if stage.quits.size() != 1:
			return "a click straight after the change was dropped"
		stage.click(place, true)
		if stage.quits.size() != 2:
			return "a double click after another press was dropped"
		problem = stage.go(["BeginMonitoring", "end", "MainMenuButton"])
		if problem != "":
			return problem
		await stage.frames(2)
		# The wheel is no press, so the double click is still the first.
		stage.click(place, false, MOUSE_BUTTON_WHEEL_UP)
		stage.click(place, true)
		return "" if stage.quits.size() == 2 else "turning the wheel counted as a press")


func test_t17_begin_monitoring() -> String:
	return await _in_app(_begin_monitoring)


func _begin_monitoring(stage: Support.AppStage) -> String:
	var old : WeakRef = weakref(stage.title())
	var problem := stage.press("BeginMonitoring")
	if problem == "":
		problem = stage.check_first_run()
	if problem != "":
		return problem
	if stage.play().scene_file_path != "res://scenes/play.tscn" \
			or stage.play().generator != stage.generator:
		return "it is %s, or has another generator" % stage.play().scene_file_path
	problem = _check_calls(stage, ["play_title", "play_gameplay"])
	if problem == "":
		problem = _check_track(stage, FIRST_GAMEPLAY_TRACK)
	await stage.frames(2)
	return "the old title screen is still there" if problem == "" and old.get_ref() != null else problem


func test_t18_new_game_stays_and_keeps_the_music() -> String:
	return await _in_app(_new_game)


func _new_game(stage: Support.AppStage) -> String:
	var problem := stage.go(["BeginMonitoring", "end"])
	if problem != "":
		return problem
	var play := stage.play()
	var track := stage.music.current_track()
	var start := stage.music.start_number()
	problem = stage.press("NewGameButton")
	if problem != "":
		return problem
	if stage.play() != play or play.turn_label.text != "Turn: 1" or play.game_over.visible:
		return "it is not the same screen at turn 1"
	if stage.music.current_track() != track or stage.music.start_number() != start:
		return "the music has changed"
	return _check_calls(stage, ["play_title", "play_gameplay"])


func test_t19_main_menu_and_another_run() -> String:
	return await _in_app(_main_menu)


func _main_menu(stage: Support.AppStage) -> String:
	var first_title := stage.title().get_instance_id()
	var problem := stage.go(["BeginMonitoring", "end"])
	if problem != "":
		return problem
	var old : WeakRef = weakref(stage.play())
	problem = stage.press("MainMenuButton")
	if problem != "":
		return problem
	if stage.title() == null or stage.title().get_instance_id() == first_title:
		return "there is no new title screen"
	if stage.focus_name() != "BeginMonitoring" or stage.title().shown_type() != &"NATURAL":
		return "the focus is on '%s', the shape is %s" % [
			stage.focus_name(), stage.title().shown_type()]
	problem = _check_calls(stage, ["play_title", "play_gameplay", "play_title"])
	if problem == "":
		problem = _check_track(stage, TITLE_TRACK)
	if problem != "":
		return problem
	await stage.frames(2)
	if old.get_ref() != null:
		return "the old play screen is still there"
	problem = stage.press("BeginMonitoring")
	if problem != "":
		return problem
	var play := stage.play()
	if play.turn_label.text != "Turn: 1" or play.game_over.visible:
		return "the second run says '%s'" % play.turn_label.text
	# The generator goes on from the first run, and brings this anomaly.
	if play.log_text.text != "Turn 1\nAnomalous signal detected: Spy Probe\nIncome: +7 res.":
		return "the log is '%s'" % play.log_text.text
	problem = _check_track(stage, FIRST_GAMEPLAY_TRACK)
	return problem if problem != "" else _check_calls(
			stage, ["play_title", "play_gameplay", "play_title", "play_gameplay"])


func test_t20_field_manual_and_back() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		var title := stage.title()
		var manual := title.field_manual
		# From here on only this test moves the cycle and the scope.
		title.set_process(false)
		title.scope.set_process(false)
		await stage.prepare_input()
		title.advance_cycle(3.0)
		title.scope.advance(1.0)
		var scroll := title.scope.scroll_value()
		if scroll <= 0.0:
			return "the scope does not scroll"
		# Whether the content was visible at each showing and hiding of the manual.
		var content_visible := []
		manual.visibility_changed.connect(func() -> void:
			content_visible.append(title.content.visible))
		var problem := stage.press("FieldManualButton")
		if problem != "":
			return problem
		if content_visible != [false]:
			return "the content was not hidden before the manual opened: %s" % [content_visible]
		for wanted in ["BeginMonitoring", "FieldManualButton", "Quit"]:
			stage.button(wanted).pressed.emit()
			problem = _check_manual_open(stage, title)
			if problem != "":
				return "after %s by code %s" % [wanted, problem]
		for i in 10:
			stage.key(KEY_TAB)
			problem = _check_manual_open(stage, title)
			if problem != "":
				return "after Tab %d %s" % [i + 1, problem]
		title.advance_cycle(100.0)
		title.scope.advance(1.0)
		if title.shown_type() != &"NATURAL" or title.scope.scroll_value() != scroll:
			return "behind the manual the shape is %s and the scroll went from %s to %s" % [
				title.shown_type(), scroll, title.scope.scroll_value()]
		manual.close()
		if stage.title() != title or not title.content.is_visible_in_tree() or manual.visible:
			return "closing does not bring the same title screen back"
		if stage.focus_name() != "FieldManualButton":
			return "after closing the focus is on '%s'" % stage.focus_name()
		if title.volume_slider.value != 55.0 or title.scope.scroll_value() != scroll:
			return "after closing the volume is %s and the scroll %s, not %s" % [
				title.volume_slider.value, title.scope.scroll_value(), scroll]
		for step in [[4.875, &"NATURAL"], [0.125, &"SIMPLE"]]:
			title.advance_cycle(step[0])
			if title.shown_type() != step[1]:
				return "%s seconds on the shape is %s" % [step[0], title.shown_type()]
		return "it quits" if not stage.quits.is_empty() else _check_calls(stage, ["play_title"]))


## Nothing but the opening of the manual has happened on this title screen.
func _check_manual_open(stage: Support.AppStage, title: TitleScreen) -> String:
	if stage.title() != title or not stage.quits.is_empty():
		return "the screen changed, or it quits"
	if title.content.visible or not title.field_manual.is_visible_in_tree():
		return "the content is visible or the manual is not"
	if stage.focus() != null and title.content.is_ancestor_of(stage.focus()):
		return "the focus is on %s, behind the manual" % stage.focus_name()
	return _check_calls(stage, ["play_title"])


func test_t21_quit() -> String:
	var code := Support.code_of("res://scripts/ui/app.gd")
	if Support.matches("\\bquit\\s*\\(", code) != 1 or not code.contains("get_tree().quit()"):
		return "app.gd does not have exactly one quit(), on the scene tree"
	return await _in_app(func(stage: Support.AppStage) -> String:
		var title := stage.title()
		var problem := stage.press("Quit")
		if problem != "":
			return problem
		if stage.quits.size() != 1 or stage.title() != title:
			return "quit_action was called %d times, or the screen is gone" % stage.quits.size()
		return _check_calls(stage, ["play_title"]))


func test_t22_nothing_is_left_after_many_runs() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		var earlier: Array[WeakRef] = []
		var nodes := 0
		for round_number in range(1, 21):
			earlier.append(weakref(stage.title()))
			var problem := stage.press("BeginMonitoring")
			earlier.append(weakref(stage.play()))
			if problem == "":
				problem = stage.go(["end", "MainMenuButton"])
			await stage.frames(2)
			var count := stage.app.find_children("*", "", true, false).size()
			if round_number == 1:
				nodes = count
			if problem == "" and (stage.app.get_child_count() != 2 or count != nodes):
				problem = "%d children, %d nodes, at first %d" % [
					stage.app.get_child_count(), count, nodes]
			if problem == "" and earlier.any(func(screen): return screen.get_ref() != null):
				problem = "an earlier screen is still there"
			if problem != "":
				return "round %d: %s" % [round_number, problem]
		return "")


func test_t23_a_replaced_screen_is_not_listened_to() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		var title := stage.title()
		var problem := stage.press("BeginMonitoring")
		if problem != "":
			return problem
		var play := stage.play()
		title.begin_requested.emit()
		title.quit_requested.emit()
		title.volume_changed.emit(5)
		if stage.play() != play or not stage.quits.is_empty():
			return "the old title screen changed the screen or quit"
		problem = _check_calls(stage, ["play_title", "play_gameplay"])
		if problem == "":
			problem = stage.go(["end", "MainMenuButton"])
		if problem != "":
			return problem
		title = stage.title()
		play.main_menu_requested.emit()
		return "" if stage.title() == title else "the old play screen changed the screen")


func test_t24_without_a_track_list() -> String:
	for body: Callable in [_begin_monitoring, _new_game, _main_menu, _move_slider_to_20]:
		var problem: String = await _in_app(body, Support.NO_LIST)
		if problem != "":
			return "%s: %s" % [body.get_method(), problem]
	return ""


func _move_slider_to_20(stage: Support.AppStage) -> String:
	stage.title().volume_slider.value = 20
	return "" if stage.music.volume() == 20 else "the volume is %d" % stage.music.volume()


# --- The look ---

## T26 in App. The title screen by itself: test_console_title_and_manual.gd.
func test_t26_the_theme_in_app() -> String:
	return await _in_app(func(stage: Support.AppStage) -> String:
		if not is_same(stage.title().theme, ConsoleTheme.shared()):
			return "at launch the theme is %s" % stage.title().theme
		var problem := stage.go(["BeginMonitoring", "end", "MainMenuButton"])
		if problem != "":
			return problem
		return "" if is_same(stage.title().theme, ConsoleTheme.shared()) \
				else "after Main Menu the theme is %s" % stage.title().theme)
