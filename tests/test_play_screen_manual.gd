extends RefCounted
## Tests of the Field Manual button on the play screen, and of the run behind the open
## manual: T62 to T67 and T69 of hub/specs/main_screen.md, whose numbers these are. The
## parts of T62 and T69 about the Main Menu button, and the code of T69, are in
## test_play_screen.gd. T67 sends real input through the root window.

const Helpers := preload("res://tests/helpers.gd")
const PlayTests := preload("res://tests/test_play_screen.gd")
const SignalTests := preload("res://tests/test_signal_view.gd")
const Fixture := PlayTests.Fixture

const SIZES: Array[Vector2] = [Vector2(1280, 720), Vector2(1920, 1080)]
const ONE_LEFT := "Attempts remaining: 1 · Wrong match raises detection"
const PROBE_HEADING := "── STEALTH PROBE INTEL ──"
## How far the scope moves in a second, with a plain signal.
const ONE_STEP := 0.545455

## What is opened over Content: its button and its node. The tests of the galactic map set
## these to their own, for the rules that hold for both.
var opener := "FieldManualButton"
var opened := "FieldManual"

## Its helpers put signals on the scope.
var _play := PlayTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

func _frames(count := 2) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Opens a counting screen at 1280x720, gives it to the body, which may wait and returns
## "" or a problem, and frees it.
func _on_screen(body: Callable) -> String:
	var fixture := Fixture.new(_play._rng(1), true)
	var problem: String = await body.call(fixture)
	fixture.close()
	return problem


## The body gets each situation of T34 in turn, already entered, and its name.
func _in_each_situation(body: Callable, with_endings := false) -> String:
	var modes := _play._modes()
	var tried := 0
	for mode: String in modes:
		if mode.begins_with("game over") and not with_endings:
			continue
		tried += 1
		var problem := await _on_screen(func(f: Fixture) -> String:
			var found := _play._enter_mode(f, mode, modes[mode])
			await _frames()
			return found if found != "" else await body.call(f, mode))
		if problem != "":
			return "%s: %s" % [mode, problem]
	return "" if tried >= 10 else "only %d situations were tried" % tried


## A plain signal, Special Projects shown and 60 log entries.
func _fill_screen(f: Fixture) -> void:
	_play._put_plain_signal(f.state)
	Research.reveal_ghost_project(f.state)
	while f.state.log_entries.size() < 60:
		f.state.add_log("Entry %d" % f.state.log_entries.size())
	f.screen.redraw()


func _close_button(f: Fixture) -> Button:
	return f.screen.get_node(opened).get_node("%Close")


## "" if the manual is open and Content hidden, or the reverse, and the map is closed. With
## the map as what is opened it is the other way round.
func _check_open(f: Fixture, open: bool) -> String:
	for view: Control in [f.screen.field_manual, f.screen.galactic_map]:
		if view.is_visible_in_tree() != (open and view.name == opened):
			return "%s is shown: %s" % [view.name, view.is_visible_in_tree()]
	return "" if f.screen.content.visible != open else "Content is shown: %s" % open


## Everything that T63 notes, by what it is.
func _noted(f: Fixture) -> Dictionary:
	var texts := []
	var bars := []
	for node in f.screen.content.find_children("*", "Control", true, false) \
			+ f.screen.game_over.find_children("*", "Control", true, false):
		if node is Label or node is Button or node is RichTextLabel:
			texts.append([String(node.name), node.text, node.is_visible_in_tree()])
		elif node is ProgressBar:
			bars.append(node.value)
	return {
		"snapshot": f.state.snapshot(),
		"number of log entries": f.state.log_entries.size(),
		"log": f.screen.log_text.text,
		"generator": f.screen.generator.state,
		"texts": texts,
		"bars": bars,
		"shown buttons": f.shown(),
		"enabled buttons": f.enabled(),
		"analyzer panel": f.screen.analyzer_panel.visible,
		"spectrum": f.screen.spectrum.get_levels(),
		"number of redraws": f.screen.redraws,
	}


func _compare(before: Dictionary, after: Dictionary) -> String:
	for part in before:
		if after[part] != before[part]:
			return "the %s changed from %s to %s" % [part, before[part], after[part]]
	return ""


func _at_end(area: RichTextLabel) -> bool:
	var bar := area.get_v_scroll_bar()
	return bar.max_value > bar.page and bar.value + bar.page >= bar.max_value


# --- The button ---

## T62, the part of the Field Manual button.
func test_t62_field_manual_is_enabled_until_an_ending() -> String:
	return await _in_each_situation(func(f: Fixture, mode: String) -> String:
		var button := f.screen.field_manual_button
		var over := mode.begins_with("game over")
		if button.text != "Field Manual":
			return "it says '%s'" % button.text
		if not button.is_visible_in_tree() or button.disabled != over:
			return "it is shown: %s, disabled: %s" % [button.is_visible_in_tree(), button.disabled]
		if not over:
			return ""
		button.pressed.emit()
		return _check_open(f, false), true)


# --- Opening and closing ---

func test_t63_opening_and_closing_change_nothing() -> String:
	return await _in_each_situation(func(f: Fixture, _mode: String) -> String:
		var before := _noted(f)
		var problem := _check_open(f, false)
		if problem == "":
			problem = f.press("FieldManualButton")
		await _frames()
		if problem == "":
			problem = _check_open(f, true)
		if problem == "":
			problem = Helpers.press(_close_button(f))
		await _frames()
		if problem == "":
			problem = _check_open(f, false)
		if problem != "":
			return problem
		if not f.screen.field_manual_button.has_focus():
			return "FieldManualButton does not have the focus"
		return _compare(before, _noted(f)))


func test_t64_positions_stay() -> String:
	var problem := await _on_screen(_check_positions.bind(false))
	if problem != "":
		return problem
	problem = await _on_screen(_check_positions.bind(true))
	return "" if problem == "" else "with the panel open: " + problem


func _check_positions(f: Fixture, with_panel: bool) -> String:
	_fill_screen(f)
	f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
	f.screen.redraw()
	await _frames(3)
	var readout := f.screen.readout.get_v_scroll_bar()
	var log_bar := f.screen.log_text.get_v_scroll_bar()
	var scope := f.screen.scope
	readout.value = 40
	if with_panel:
		var found := f.press_all(["OpenAnalyzer", "SIMPLE"])
		if found != "":
			return found
		await _frames(3)
	log_bar.value = 300
	await _frames()
	if readout.value != 40 or log_bar.value != 300:
		return "at first the readout is at %s and the log at %s" % [readout.value, log_bar.value]
	var bars := f.screen.spectrum.get_levels()

	scope.advance(1.0)
	var places := [scope.scroll_value()]
	var problem := f.press(opener)
	await _frames()
	scope.advance(1.0)
	places.append(scope.scroll_value())
	if problem == "":
		problem = Helpers.press(_close_button(f))
	await _frames()
	places.append(scope.scroll_value())
	if problem != "":
		return problem
	for place: float in places:
		if absf(place - ONE_STEP) > 0.0001 or place != places[0]:
			return "the scope is at %s" % [places]
	scope.advance(1.0)
	if absf(scope.scroll_value() - 1.090909) > 0.0001:
		return "after the last step the scope is at %s" % scope.scroll_value()
	if log_bar.value != 300:
		return "the log is at %s" % log_bar.value
	if with_panel:
		if not f.screen.analyzer_panel.is_visible_in_tree() or f.text("AttemptsLabel") != ONE_LEFT:
			return "the panel is closed, or says '%s'" % f.text("AttemptsLabel")
		if bars.size() != 10 or f.screen.spectrum.get_levels() != bars:
			return "the bars changed"
		problem = f.press("CloseAnalyzer")
		await _frames()
		if problem != "":
			return problem
	if not f.screen.readout.is_visible_in_tree() or readout.value != 40:
		return "the readout is at %s" % readout.value
	return ""


# --- Behind the open manual ---

func test_t65_no_button_works_behind_the_manual() -> String:
	return await _in_each_situation(func(f: Fixture, _mode: String) -> String:
		var sent := []
		f.screen.main_menu_requested.connect(func(): sent.append(true))
		var panel := [f.screen.analyzer_panel.visible, f.text("AttemptsLabel"),
				f.screen.spectrum.get_levels()]
		var problem := f.press(opener)
		if problem != "":
			return problem
		var names := []
		# Again after a redraw, which makes new choice buttons.
		for redrawn in [false, true]:
			if redrawn:
				f.screen.redraw()
				problem = _check_open(f, true)
				if problem != "":
					return "after a redraw: " + problem
			var before := _noted(f)
			for button: BaseButton in f.buttons():
				names.append(String(button.name))
				button.pressed.emit()
				problem = _compare(before, _noted(f))
				if problem == "":
					problem = _check_open(f, true)
				if problem == "" and not sent.is_empty():
					problem = "Main Menu was requested"
				if problem != "":
					return "after %s, redrawn: %s: %s" % [button.name, redrawn, problem]
		for wanted in ["MapButton", "FieldManualButton", "NewGameButton", "MainMenuButton",
				"OpenAnalyzer", "CloseAnalyzer", "COMPLEX", "DoNothing", "Scramblers", "QUANTUM_SPY_LOGISTICS"]:
			if not names.has(wanted):
				return "%s was not tried" % wanted
		problem = Helpers.press(_close_button(f))
		if problem == "":
			problem = _check_open(f, false)
		# A redraw would bring out a panel that was opened or closed unseen.
		f.screen.redraw()
		if problem == "" and panel != [f.screen.analyzer_panel.visible, f.text("AttemptsLabel"),
				f.screen.spectrum.get_levels()]:
			problem = "the analyzer panel changed"
		# The two buttons of the panel work again.
		if problem == "" and f.can_press("OpenAnalyzer"):
			problem = f.press_all(["OpenAnalyzer", "CloseAnalyzer", "OpenAnalyzer"])
			if problem == "" and not f.screen.analyzer_panel.is_visible_in_tree():
				problem = "the panel cannot be opened any more"
		return problem)


## Presses these, opens the manual or the map in the same frame, closes it after `wait` frames, and
## gives the screen to the check two frames later. `blocks` puts the probe's and the spy's
## block in the readout first, so that it can be scrolled; without any it fits.
## SPEC GAP: T66. The spec asks for all three blocks. The right answer needs a signal that is
## not verified yet, so the third comes with the press.
func _open_straight_after(presses: Array, wait: int, check: Callable, blocks := false) -> String:
	return await _on_screen(func(f: Fixture) -> String:
		if blocks:
			f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
		_fill_screen(f)
		await _frames(3)
		f.screen.readout.get_v_scroll_bar().value = 5
		f.screen.log_text.get_v_scroll_bar().value = 0
		await _frames()
		f.screen.generator.seed = Helpers.seed_for([PlayTests.HIT])
		var problem := f.press_all(presses + [opener])
		if wait > 0:
			await _frames(wait)
		if problem == "":
			problem = Helpers.press(_close_button(f))
		await _frames()
		if problem == "" and not _at_end(f.screen.log_text):
			problem = "the log is not at its end"
		if problem == "":
			problem = check.call(f)
		return "" if problem == "" else "closed after %d frames: %s" % [wait, problem])


func test_t66_opened_straight_after_a_new_block() -> String:
	for wait in [0, 3]:
		var problem := await _open_straight_after(["StealthProbe"], wait, func(f: Fixture) -> String:
			if not f.screen.readout.get_parsed_text().contains(PROBE_HEADING):
				return "the readout has no block of the probe"
			return "" if _at_end(f.screen.readout) else "the readout is not at its end")
		if problem != "":
			return problem
	return ""


## Edge case 33 with the verified block, and with a press that only adds a log line.
func test_t66_opened_straight_after_other_presses() -> String:
	for wait in [0, 3]:
		var problem := await _open_straight_after(["OpenAnalyzer", "COMPLEX"], wait,
				func(f: Fixture) -> String: return SignalTests.verified_block_problem(f.screen.readout),
				true)
		if problem != "":
			return "a right answer, " + problem
		problem = await _open_straight_after(["Scramblers"], wait, func(f: Fixture) -> String:
			var place := f.screen.readout.get_v_scroll_bar().value
			return "" if place == 5 else "the readout is at %s" % place, true)
		if problem != "":
			return "Scramblers, " + problem
	return ""


# --- Real input ---

## Headless the window is 100x100, too small to be clicked in.
func _with_input(body: Callable) -> String:
	var old_size := _root.size
	_root.size = Vector2i(1280, 720)
	var problem := await _on_screen(func(f: Fixture) -> String:
		_play._put_plain_signal(f.state)
		f.screen.redraw()
		await _frames()
		return await body.call(f, f.screen.field_manual_button.get_global_rect().get_center()))
	_root.size = old_size
	return problem


func _click(place: Vector2, double := false, button := MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.position = place
		event.global_position = place
		event.pressed = pressed
		event.double_click = double and pressed
		_root.push_input(event)
	await _frames()


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		_root.push_input(event)
	await _frames()


func test_t67_double_clicks_and_keys() -> String:
	return await _with_input(func(f: Fixture, place: Vector2) -> String:
		var before := f.state.snapshot()
		var generator_state := f.screen.generator.state
		var step := 0
		# Whether the click is marked as a double click, and whether the manual is open after it.
		for click in [[false, true], [true, true], [false, false], [true, false]]:
			step += 1
			await _click(place, click[0])
			var problem := _check_open(f, click[1])
			if problem != "":
				return "after click %d %s" % [step, problem]
		await _key(KEY_ENTER)
		var problem := _check_open(f, true)
		if problem != "":
			return "after the first Enter " + problem
		for i in 20:
			await _key(KEY_TAB)
			var focus := _root.gui_get_focus_owner()
			if focus == null or f.screen.content.is_ancestor_of(focus):
				return "after Tab %d the focus is on %s" % [i + 1, focus]
		await _key(KEY_ENTER)
		problem = _check_open(f, false)
		if problem != "":
			return "after the last Enter " + problem
		if f.state.snapshot() != before or f.screen.generator.state != generator_state:
			return "the run changed"
		return "")


## R18: only a double click that comes first is dropped, and the wheel is no press.
func test_t67_every_other_press_goes_through() -> String:
	return await _with_input(func(f: Fixture, place: Vector2) -> String:
		# Before the manual was ever opened.
		await _click(place, true)
		var problem := _check_open(f, true)
		if problem != "":
			return "a double click before any opening: " + problem
		await _click(place, false, MOUSE_BUTTON_WHEEL_DOWN)
		await _click(place, true)
		problem = _check_open(f, true)
		if problem != "":
			return "a double click after the wheel: " + problem
		await _click(place, true)
		problem = _check_open(f, false)
		return "" if problem == "" else "a second double click: " + problem)


# --- Places ---

## T69, the places of the button and the manual.
func test_t69_places_of_the_button_and_the_manual() -> String:
	for size in SIZES:
		var problem := await _on_screen(func(f: Fixture) -> String:
			f.window.size = size
			_play._put_plain_signal(f.state)
			f.screen.redraw()
			await _frames(3)
			var found := _check_header(f)
			if found == "":
				found = f.press("FieldManualButton")
			await _frames()
			var manual := f.screen.field_manual.get_global_rect()
			if found == "" and (manual != f.screen.get_global_rect() or manual.size != size):
				found = "the open manual is at %s" % manual
			if found == "":
				found = Helpers.press(_close_button(f))
			if found == "":
				found = _play._end_by_press(f)
			await _frames(3)
			return found if found != "" else _check_header(f))
		if problem != "":
			return "%s: %s" % [size, problem]
	return ""


func _check_header(f: Fixture) -> String:
	var header: Rect2 = f.find("Header").get_global_rect()
	var button := f.screen.field_manual_button.get_global_rect()
	if header.size.y != 28 or button.end.x != header.end.x or not header.encloses(button):
		return "Header is at %s, FieldManualButton at %s" % [header, button]
	return ""
