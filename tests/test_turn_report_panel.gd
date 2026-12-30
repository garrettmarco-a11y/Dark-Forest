extends RefCounted
## Tests of the turn report as a node of the play screen: T11, T13 to T15 and T17 of
## hub/specs/turn_report.md and T108 of hub/specs/main_screen.md, whose numbers these are.
## Its texts are in test_turn_report.gd, and the reports of a run in
## test_turn_report_in_play.gd. Reports are shown by code, but for those that follow a turn
## in T14 and T15. The clicks and keys are real input, sent through the root window.

const PlayTests := preload("res://tests/test_play_screen.gd")
const TextTests := preload("res://tests/test_turn_report.gd")
const FactsTests := preload("res://tests/test_turn_facts.gd")
const Fixture := PlayTests.Fixture

const SMALL := Vector2i(1280, 720)
const SIZES: Array[Vector2i] = [SMALL, Vector2i(1920, 1080)]
const WHEEL := [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT,
	MOUSE_BUTTON_WHEEL_RIGHT]
const OTHER_BUTTONS := [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1,
	MOUSE_BUTTON_XBUTTON2]

const PANEL_WIDTH := 351.0
const TEXT_WIDTH_MAX := 339.0
## The longest text: two lines, the second the widest of R2, and all five changes.
const LONGEST := "Relativistic Strike missed.\nDimensional Collapse hit: the Hunter is destroyed."
const ALL_CHANGES := "Resources: −1000.5 res\nDetection: +100%\n" \
		+ "of which sector traces (NW): +40%\nLatent threats: +10\n" \
		+ "Known worlds broadcasting: 100"

## Its helpers put signals on the scope.
var _play := PlayTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

func _frames(count := 2) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Gives the body, which may wait, a counting screen with a plain signal, whose scope and
## report are stopped, in a root window of this size. Sets the size back.
func _on_plain(body: Callable, size := SMALL) -> String:
	var old_size := _root.size
	_root.size = size
	var fixture := Fixture.new(_play._rng(_play._ordinary_seed(3)), true)
	fixture.window.size = size
	fixture.screen.turn_report.set_process(false)
	_play._put_plain_signal(fixture.state)
	fixture.screen.redraw()
	await _frames(3)
	var result: Variant = await body.call(fixture)
	fixture.close()
	_root.size = old_size
	return result if result is String else "the test was aborted"


func _show(f: Fixture) -> void:
	f.screen.turn_report.show_report("No action taken.", "Resources: +7 res\nLatent threats: +1")


## Puts the plain signal on the scope for a turn without an action in which nothing happens.
func _prepare_quiet_turn(f: Fixture) -> void:
	_play._put_plain_signal(f.state)
	f.screen.game.mark_turn_start()
	f.screen.redraw()
	f.screen.generator.seed = PlayTests.Helpers.seed_for(
			[TextTests.NOTHING_ESCALATES, FactsTests.NO_ANOMALY])


## "" if the report of that turn is shown, at full opacity. Its changes are not those of
## _show().
func _check_quiet_report(f: Fixture) -> String:
	var problem := _check(f, true)
	var texts := [f.text("ReportOutcome"), f.text("ReportChanges")]
	if problem == "" and texts != ["No action taken.", "Resources: +7 res"]:
		problem = "the report says %s" % [texts]
	return problem


func _panel(f: Fixture) -> Control:
	return f.find("TurnReportPanel")


## Lays the panel over the control, where it stays until the next step.
func _move_panel_over(f: Fixture, control: Control) -> String:
	var panel := _panel(f)
	panel.global_position = (_middle(control) - panel.size / 2.0).floor()
	return "" if panel.get_global_rect().has_point(_middle(control)) \
			else "the panel is not over %s" % control.name


func _middle(control: Control) -> Vector2:
	return control.get_global_rect().get_center().round()


func _move(place: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = place
	event.global_position = place
	_root.push_input(event)


func _mouse(place: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = place
	event.global_position = place
	event.pressed = pressed
	_root.push_input(event)


func _key(keycode: Key, pressed: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	event.echo = echo
	_root.push_input(event)


## "" if the report is shown as wanted, at this opacity if it is.
func _check(f: Fixture, wanted: bool, opacity := 1.0) -> String:
	var report := f.screen.turn_report
	if report.is_visible_in_tree() != wanted:
		return "the report is shown: %s" % (not wanted)
	if wanted and not is_equal_approx(report.modulate.a, opacity):
		return "the opacity is %s, not %s" % [report.modulate.a, opacity]
	return ""


func _report_nodes(screen: MainScreen) -> Array:
	return [screen.turn_report] + screen.turn_report.find_children("*", "", true, false)


## The rectangle of every region and of all that is in them, by path.
func _regions(screen: PlayScreen) -> Dictionary:
	var ours := _report_nodes(screen)
	var result := {}
	for node: Control in screen.find_children("*", "Control", true, false):
		if not node in ours:
			result[screen.get_path_to(node)] = node.get_global_rect()
	return result


# --- What is shown ---

func test_t11_no_changes_hide_their_label() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var report := f.screen.turn_report
		var changes: Label = f.find("ReportChanges")
		var facts := TextTests.new()._plain_facts()
		_show(f)
		var with_changes := _panel(f).size.y
		if not changes.is_visible_in_tree():
			return "the changes are hidden"
		report.show_report(TurnReportFormat.outcome(facts), TurnReportFormat.changes(facts))
		if changes.visible or changes.text != "" or f.text("ReportOutcome") != "No action taken.":
			return "the changes are shown: %s, '%s'" % [changes.visible, changes.text]
		if _panel(f).size.y >= with_changes:
			return "the panel is still %s high" % _panel(f).size.y
		_show(f)
		return "" if changes.is_visible_in_tree() and _panel(f).size.y == with_changes \
				else "the changes do not come back")


# --- T13: time ---

func test_t13_time() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var report := f.screen.turn_report
		_show(f)
		var problem := _check(f, true)
		# The step, whether it is then shown, and the opacity.
		for step: Array in [[3.9, true, 1.0], [0.35, true, 0.5], [0.25, false, 0.0]]:
			if problem != "":
				return problem
			report.advance(step[0])
			problem = _check(f, step[1], step[2])
			if problem != "":
				problem = "after a step of %s: %s" % [step[0], problem]
		if problem != "":
			return problem
		# A second report while the first fades.
		_show(f)
		report.advance(4.25)
		problem = _check(f, true, 0.5)
		if problem != "":
			return "at 4.25 seconds: " + problem
		report.show_report("Spy Probe destroyed.", "")
		problem = _check(f, true)
		if problem == "" and f.text("ReportOutcome") != "Spy Probe destroyed.":
			problem = "it says '%s'" % f.text("ReportOutcome")
		if problem != "":
			return "the second report: " + problem
		report.advance(4.0)
		problem = _check(f, true)
		if problem != "":
			return "the second report after 4 seconds: " + problem
		report.advance(0.5)
		return _check(f, false))


## In frames of a sixtieth, by _process, and closed by code.
func test_t13_the_frames_do_the_waiting() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var report := f.screen.turn_report
		_show(f)
		for i in 255:
			report._process(1.0 / 60.0)
		var problem := _check(f, true, 0.5)
		if problem != "":
			return "after 255 frames: " + problem
		for i in 15:
			report._process(1.0 / 60.0)
		problem = _check(f, false)
		if problem != "":
			return "after 270 frames: " + problem
		_show(f)
		report.close()
		if _check(f, false) != "":
			return "close() does not close it"
		_show(f)
		report.set_process(true)
		await _frames(4)
		return "" if report._shown_for > 0.0 else "the frames do not reach it")


# --- T14: the mouse ---

func test_t14_mouse_over_do_nothing() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		for age: float in [0.0, 4.25]:
			var opacity := 1.0 if age == 0.0 else 0.5
			var button := f.screen.do_nothing
			var turn := f.state.turn
			_prepare_quiet_turn(f)
			_show(f)
			f.screen.turn_report.advance(age)
			await _frames()
			var problem := _move_panel_over(f, button)
			if problem != "":
				return problem
			var place := _middle(button)
			_move(place)
			problem = _check(f, true, opacity)
			if problem == "" and _root.gui_get_hovered_control() != button:
				problem = "the pointer is over %s" % _root.gui_get_hovered_control()
			if problem != "":
				return "at %s, after a movement: %s" % [age, problem]
			for wheel: MouseButton in WHEEL:
				for pressed: bool in [true, false]:
					_mouse(place, pressed, wheel)
				problem = _check(f, true, opacity)
				if problem != "":
					return "at %s, after wheel %d: %s" % [age, wheel, problem]
			_mouse(place, true)
			problem = _check(f, false)
			if problem == "" and f.state.turn != turn:
				problem = "the turn is %d" % f.state.turn
			if problem != "":
				return "at %s, after the press: %s" % [age, problem]
			_mouse(place, false)
			if f.state.turn != turn + 1:
				return "at %s, after the release the turn is %d" % [age, f.state.turn]
			problem = _check_quiet_report(f)
			if problem != "":
				return "at %s, after the release: %s" % [age, problem]
			await _frames()
		return "")


func test_t14_other_buttons_close_and_a_release_does_not() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var before := [f.state.snapshot(), f.screen.generator.state, f.screen.redraws]
		var place := _middle(f.screen.signal_title)
		for button: MouseButton in OTHER_BUTTONS + [MOUSE_BUTTON_LEFT]:
			_show(f)
			_mouse(place, false, button)
			var problem := _check(f, true)
			if problem != "":
				return "after the release of button %d: %s" % [button, problem]
			_mouse(place, true, button)
			problem = _check(f, false)
			_mouse(place, false, button)
			if problem != "":
				return "after the press of button %d: %s" % [button, problem]
		return "" if [f.state.snapshot(), f.screen.generator.state, f.screen.redraws] == before \
				else "the clicks changed the run or redrew the screen")


## Edge case 2: the click goes through to the scope, but not beside it.
func test_t14_click_on_the_panel_is_a_click_on_the_scope() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_show(f)
		await _frames()
		var area := _panel(f).get_global_rect()
		for case: Array in [[Vector2(area.position.x + 2, area.get_center().y).round(), false],
				[area.get_center().round(), true]]:
			_show(f)
			_mouse(case[0], true)
			var problem := _check(f, false)
			_mouse(case[0], false)
			if problem == "" and f.screen.analyzer_panel.visible != case[1]:
				problem = "the analyzer is open: %s" % (not case[1])
			if problem != "":
				return "at %s: %s" % [case[0], problem]
		return "")


# --- T15: the keys ---

func test_t15_keys() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var button := f.screen.do_nothing
		var turn := f.state.turn
		_prepare_quiet_turn(f)
		button.grab_focus()
		_show(f)
		if not button.has_focus():
			return "the report takes the focus"
		_key(KEY_ENTER, true)
		var problem := _check(f, false)
		_key(KEY_ENTER, false)
		if problem == "" and f.state.turn != turn + 1:
			problem = "the turn went from %d to %d" % [turn, f.state.turn]
		if problem == "":
			problem = _check_quiet_report(f)
		if problem != "":
			return "Enter: " + problem
		var after_enter := [f.state.snapshot(), f.screen.generator.state, f.screen.redraws]
		_key(KEY_A, true)
		problem = _check(f, false)
		_key(KEY_A, false)
		if problem == "" and [f.state.snapshot(), f.screen.generator.state,
				f.screen.redraws] != after_enter:
			problem = "it did something else"
		if problem != "":
			return "A after Enter: " + problem
		await _frames()
		button.grab_focus()
		_show(f)
		var before := [_play._picture(f), f.screen.redraws]
		# A release and repeats first, which leave it open.
		_key(KEY_A, false)
		for key: Key in [KEY_A, KEY_ENTER]:
			_key(key, true, true)
			problem = _check(f, true)
			if problem != "":
				return "a repeat of %s: %s" % [OS.get_keycode_string(key), problem]
		_key(KEY_A, true)
		problem = _check(f, false)
		_key(KEY_A, false)
		if problem != "":
			return "A: " + problem
		# The picture has the texts of the report too, with whether they are shown.
		_show(f)
		if [_play._picture(f), f.screen.redraws] != before or not button.has_focus():
			return "A or a repeat did something else"
		f.screen.turn_report.advance(4.25)
		_key(KEY_A, true)
		problem = _check(f, false)
		_key(KEY_A, false)
		return "" if problem == "" else "A while it fades: " + problem)


# --- T17 and T108: the place ---

## Prints the rectangles of the scope and of the panel.
func test_t17_t108_place_with_the_longest_text() -> String:
	for size in SIZES:
		for special: bool in [false, true]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				if special:
					Research.reveal_ghost_project(f.state)
					f.screen.redraw()
					await _frames(3)
				if f.screen.special_projects.is_visible_in_tree() != special:
					return "Special Projects are shown: %s" % (not special)
				return await _check_place(f, size, "shown" if special else "hidden"), size)
			if problem != "":
				return "%s, Special Projects %s: %s" % [size, "shown" if special else "hidden", problem]
	return ""


func _check_place(f: Fixture, size: Vector2i, special: String) -> String:
	var screen := f.screen
	var regions := _regions(screen)
	var least := screen.get_combined_minimum_size()
	screen.turn_report.show_report(LONGEST, ALL_CHANGES)
	var at_once := _panel(f).get_global_rect()
	await _frames(3)
	var place := _panel(f).get_global_rect()
	var scope := screen.scope.get_global_rect()
	print("  turn report, %s, Special Projects %s: scope %s, panel %s" % [size, special, scope, place])
	if _regions(screen) != regions or regions.size() < 50:
		return "the report moved something of %d parts" % regions.size()
	if screen.get_combined_minimum_size() != least:
		return "the least size went from %s to %s" % [least, screen.get_combined_minimum_size()]
	if place != at_once:
		return "the panel was first at %s, then at %s" % [at_once, place]
	if place.size.x != PANEL_WIDTH:
		return "the panel is %s wide" % place.size.x
	if place.position != ((scope.get_center() - place.size / 2.0).floor()):
		return "the panel at %s is not centred on the scope at %s" % [place, scope]
	if not Rect2(Vector2.ZERO, size).encloses(place):
		return "the panel at %s is not inside the window" % place
	for other: String in ["ActionsPanel", "Readout"]:
		if place.intersects(f.find(other).get_global_rect()):
			return "the panel at %s overlaps %s at %s" % [
					place, other, f.find(other).get_global_rect()]
	for case: Array in [["ReportOutcome", 2], ["ReportChanges", 5]]:
		var label: Label = f.find(case[0])
		if label.get_line_count() != case[1] or not place.encloses(label.get_global_rect()):
			return "%s has %d lines and is at %s" % [
					case[0], label.get_line_count(), label.get_global_rect()]
	return ""


## Prints the widest text of R2, and its width.
func test_t17_no_text_is_too_wide() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var label: Label = f.find("ReportOutcome")
		var widest := 0.0
		var widest_text := ""
		for row: Array in TextTests.ROWS:
			for missed: String in TextTests.MISSED_LINES.values():
				var text: String = missed + row[3].replace("KW-01", "KW-100")
				f.screen.turn_report.show_report(text, ALL_CHANGES)
				var width := label.get_minimum_size().x
				if width > widest:
					widest = width
					widest_text = text
				if _panel(f).size.x != PANEL_WIDTH:
					return "with '%s' the panel is %s wide" % [text, _panel(f).size.x]
		print("  turn report, widest outcome: %s, '%s'" % [widest, widest_text])
		return "" if widest > 0.0 and widest <= TEXT_WIDTH_MAX else "it is %s wide" % widest)


## Prints the widest line of the traces, for any of the eight sectors.
func test_t17_no_line_of_the_traces_is_too_wide() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var label: Label = f.find("ReportChanges")
		var facts := TextTests.new()._plain_facts()
		facts.trace_detection = 40
		var widest := 0.0
		for sector: StringName in [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]:
			facts.trace_sector = sector
			var text := TurnReportFormat.changes(facts)
			if text != "of which sector traces (%s): +40%%" % sector:
				return "for %s it is '%s'" % [sector, text]
			f.screen.turn_report.show_report("No action taken.", text)
			widest = maxf(widest, label.get_minimum_size().x)
			if _panel(f).size.x != PANEL_WIDTH:
				return "with '%s' the panel is %s wide" % [text, _panel(f).size.x]
		print("  turn report, widest line of the traces: %s" % widest)
		return "" if widest > 0.0 and widest <= TEXT_WIDTH_MAX else "it is %s wide" % widest)


func test_t17_the_panel_follows_the_window() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_show(f)
		var before := _panel(f).get_global_rect()
		f.window.size = Vector2(1600, 900)
		await _frames(3)
		f.screen.turn_report.advance(0.1)
		var place := _panel(f).get_global_rect()
		var wanted := (f.screen.scope.get_global_rect().get_center() - place.size / 2.0).floor()
		if place.position == before.position:
			return "it stayed at %s" % before
		return "" if place.position == wanted and place.size == before.size \
				else "it is at %s, not at %s" % [place, wanted])


func test_t108_it_lies_between_and_lets_the_mouse_through() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var report := f.screen.turn_report
		if report.visible:
			return "it is shown at the start"
		if report.get_index() != f.screen.content.get_index() + 1 \
				or f.screen.game_over.get_index() != report.get_index() + 1:
			return "it is not between Content and GameOver"
		var nodes := _report_nodes(f.screen)
		if nodes.size() < 6:
			return "it has only %d nodes" % nodes.size()
		for node: Control in nodes:
			if node.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				return "%s has the mouse filter %d" % [node.name, node.mouse_filter]
			if node.focus_mode != Control.FOCUS_NONE:
				return "%s can take the focus" % node.name
		_show(f)
		await _frames()
		if report.get_global_rect() != Rect2(Vector2.ZERO, SMALL):
			return "it is at %s" % report.get_global_rect()
		return "" if report.get_combined_minimum_size() == Vector2.ZERO else "it has a least size")
