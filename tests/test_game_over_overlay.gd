extends RefCounted
## Tests of the game-over overlay on the play screen: T79 to T84 of
## hub/specs/main_screen.md, whose numbers these are, and T2 for the order of the layers.
## T80, T81 and T84 send real input through the root window.

const PlayTests := preload("res://tests/test_play_screen.gd")
const AnalyzerTests := preload("res://tests/test_analyzer_on_screen.gd")
const Fixture := PlayTests.Fixture

const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
## Whether each ending is a victory.
const ENDINGS := {
	&"MISSION_COMPLETE": true, &"DETECTED": false, &"UNIVERSE_COLLAPSE": false,
	&"FIRST_CONTACT": true, &"NEW_PATH": true,
}
const SUMMARY := ["SummaryTurn", "SummaryDetection", "SummaryInternal", "SummaryResources"]

## Its helpers put signals on the scope.
var _play := PlayTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

func _frames(count := 2) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Opens a counting screen with a plain signal and 60 log entries at each size, in a root
## window of that size, since the headless one is too small to be clicked in. Gives it to
## the body, which may wait and returns "" or a problem, and frees it.
func _at_each_size(body: Callable) -> String:
	for size in SIZES:
		var old_size := _root.size
		_root.size = size
		var fixture := Fixture.new(_play._rng(1), true)
		fixture.window.size = size
		_play._put_plain_signal(fixture.state)
		while fixture.state.log_entries.size() < 60:
			fixture.state.add_log("Entry %d" % fixture.state.log_entries.size())
		fixture.screen.redraw()
		await _frames(3)
		var problem: String = await body.call(fixture)
		fixture.close()
		_root.size = old_size
		if problem != "":
			return "%s: %s" % [size, problem]
	return ""


func _end(f: Fixture, ending: StringName) -> void:
	Endings.finish(f.state, ending)
	f.screen.redraw()
	await _frames()


func _middle(control: Control) -> Vector2:
	return control.get_global_rect().get_center().round()


func _move(place: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = place
	event.global_position = place
	_root.push_input(event)
	await _frames()


func _click(place: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.position = place
		event.global_position = place
		event.pressed = pressed
		_root.push_input(event)
	await _frames()


func _tab() -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_TAB
		event.physical_keycode = KEY_TAB
		event.pressed = pressed
		_root.push_input(event)
	await _frames()


func _overlay_nodes(f: Fixture) -> Array:
	return [f.screen.game_over] + f.screen.game_over.find_children("*", "Control", true, false)


## What T80 notes, by what it is.
func _noted(f: Fixture) -> Dictionary:
	return {
		"snapshot": f.state.snapshot(),
		"generator": f.screen.generator.state,
		"number of redraws": f.screen.redraws,
		"place of the log": f.screen.log_text.get_v_scroll_bar().value,
		"place of the readout": f.screen.readout.get_v_scroll_bar().value,
		"overlay": f.screen.game_over.is_visible_in_tree(),
	}


func _compare(before: Dictionary, after: Dictionary) -> String:
	for part in before:
		if after[part] != before[part]:
			return "the %s changed from %s to %s" % [part, before[part], after[part]]
	return ""


# --- Places ---

## T2, the layers of the play scene. The rest is in test_main_screen_layout.gd.
func test_t2_order_of_the_layers() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var children := f.screen.get_children().map(func(node): return String(node.name))
		return "" if children == ["Background", "Content", "TurnReport", "GameOver", "FieldManual",
				"GalacticMap"] else "they are %s" % [children])


func test_t79_the_overlay_covers_the_screen() -> String:
	return await _at_each_size(func(f: Fixture) -> String:
		for node: Control in _overlay_nodes(f):
			if node.is_visible_in_tree():
				return "%s is visible during the run" % node.name
		for ending: StringName in [&"MISSION_COMPLETE", &"DETECTED"]:
			await _end(f, ending)
			var problem := _check_overlay(f)
			if problem != "":
				return "%s: %s" % [ending, problem]
			f.screen.game.new_game()
			f.screen.redraw()
		return "")


func _check_overlay(f: Fixture) -> String:
	var whole := f.screen.get_global_rect()
	var shade := f.find("GameOverShade") as Panel
	for layer: Control in [f.screen.game_over, shade]:
		if not layer.is_visible_in_tree() or layer.get_global_rect() != whole:
			return "%s is at %s, the screen at %s" % [layer.name, layer.get_global_rect(), whole]
	if whole != Rect2(Vector2.ZERO, f.window.size):
		return "the screen is at %s" % whole
	if shade.theme_type_variation != &"ShadePanel":
		return "the shade has the variation '%s'" % shade.theme_type_variation
	var shade_style := shade.get_theme_stylebox("panel") as StyleBoxFlat
	if shade_style == null or shade_style.bg_color != ConsolePalette.SHADE:
		return "the shade does not have the color SHADE"
	var panel: Control = f.find("GameOverPanel")
	var place := panel.get_global_rect()
	var off := (place.get_center() - whole.get_center()).abs()
	if off.x > 1.0 or off.y > 1.0 or place.size.x > 560.0:
		return "the panel is at %s" % place
	var style := panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style == null or style.bg_color.a != 1.0:
		return "the panel is not opaque"
	for node: Control in panel.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree() or not place.encloses(node.get_global_rect()):
			return "%s is hidden or outside the panel, at %s" % [node.name, node.get_global_rect()]
	if f.screen.game_over.get_index() <= f.screen.content.get_index():
		return "GameOver does not come after Content"
	return ""


# --- Real input ---

func test_t80_nothing_behind_the_shade_can_be_used() -> String:
	return await _at_each_size(func(f: Fixture) -> String:
		var button := f.screen.do_nothing
		var place := _middle(button)
		await _move(place)
		button.grab_focus()
		if not button.is_hovered() or not button.has_focus():
			return "before the ending DoNothing is not hovered or has no focus"
		await _end(f, &"DETECTED")
		if not f.screen.game_over.is_visible_in_tree():
			return "the overlay is not shown"
		var before := _noted(f)
		await _move(place + Vector2.RIGHT)
		if button.is_hovered():
			return "DoNothing is still hovered"
		await _click(place + Vector2.RIGHT)
		var problem := _compare(before, _noted(f))
		if problem != "":
			return "after a click: " + problem
		# SPEC GAP: T80 clicks where DoNothing was during the run. At an ending the costs under
		# the weapons go, and the button moves down by a line, away from the pointer. So the
		# pointer follows it, or the clicks would miss it even without a shade.
		place = _middle(button)
		await _move(place)
		if button.is_hovered():
			return "DoNothing is hovered at its new place"
		await _click(place)
		problem = _compare(before, _noted(f))
		if problem != "":
			return "after a click at its new place: " + problem
		button.disabled = false
		await _click(place)
		problem = _compare(before, _noted(f))
		if problem != "":
			return "after a click on the enabled button: " + problem
		for area: Control in [f.screen.log_text, f.screen.readout]:
			for i in 2:
				await _click(_middle(area), MOUSE_BUTTON_WHEEL_UP)
			problem = _compare(before, _noted(f))
			if problem != "":
				return "after the wheel over %s: %s" % [area.name, problem]
		await _click(Vector2(3, 3))
		problem = _compare(before, _noted(f))
		if problem != "":
			return "after a click in the corner: " + problem
		if _root.gui_get_focus_owner() != null:
			return "before the first Tab the focus is on %s" % _root.gui_get_focus_owner().name
		for wanted: Button in [f.screen.new_game_button, f.screen.main_menu_button,
				f.screen.new_game_button, f.screen.main_menu_button]:
			await _tab()
			if not wanted.has_focus():
				return "the focus is on %s, not on %s" % [_root.gui_get_focus_owner(), wanted.name]
		return _compare(before, _noted(f)))


## R11: also those that Tab does not reach, such as a text area that takes the focus by a click.
func test_t80_no_control_of_content_can_take_the_focus() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var focusable := func() -> int: return f.screen.content.find_children(
				"*", "Control", true, false).filter(func(node: Control):
					return node.get_focus_mode_with_override() != Control.FOCUS_NONE).size()
		var during_the_run: int = focusable.call()
		if during_the_run == 0:
			return "nothing can take the focus during the run"
		Endings.finish(f.state, &"DETECTED")
		f.screen.redraw()
		if focusable.call() != 0:
			return "%d can take it after the ending" % focusable.call()
		f.screen.game.new_game()
		f.screen.redraw()
		return "" if focusable.call() > 0 else "nothing can take it after New Game")


func test_t81_the_hidden_overlay_takes_no_click() -> String:
	return await _at_each_size(func(f: Fixture) -> String:
		# The turns of the wheel in T80 are aimed right too.
		var log_bar := f.screen.log_text.get_v_scroll_bar()
		var at_the_end := log_bar.value
		await _click(_middle(f.screen.log_text), MOUSE_BUTTON_WHEEL_UP)
		if log_bar.value >= at_the_end:
			return "the wheel does not scroll the log"
		var turn := f.state.turn
		await _click(_middle(f.screen.do_nothing))
		return "" if f.state.turn == turn + 1 else "the turn went from %d to %d" % [turn, f.state.turn])


# --- The message ---

func test_t82_sizes_and_colors_of_the_message() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		for ending: StringName in ENDINGS:
			f.screen.game.new_game()
			Endings.finish(f.state, ending)
			f.screen.redraw()
			var sizes := [f.screen.game_over_title.get_theme_font_size("font_size"),
					f.screen.game_over_text.get_theme_font_size("font_size")]
			if sizes != [32, 14]:
				return "%s: the sizes are %s" % [ending, sizes]
			var color := f.screen.game_over_title.get_theme_color("font_color")
			if color != (Color("#88ff88") if ENDINGS[ending] else Color("#ff8888")):
				return "%s: the title has the color %s" % [ending, color]
		return "")


func test_t83_summary() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		# Turn, resources, detection, internal stability, ending, and the four lines.
		for case: Array in [
			[37, 123.44, 64.95, 41, &"MISSION_COMPLETE",
				["Turn: 37", "Detection Level: 64%", "Internal Stability: 41%", "Resources: 123.4"]],
			[12, 0.0, 99.95, -3, &"UNIVERSE_COLLAPSE",
				["Turn: 12", "Detection Level: 99%", "Internal Stability: 0%", "Resources: 0"]],
		]:
			f.screen.game.new_game()
			f.state.turn = case[0]
			f.state.resources = case[1]
			f.state.detection = case[2]
			f.state.internal_stability = case[3]
			Endings.finish(f.state, case[4])
			f.screen.redraw()
			var problem := _check_summary(f, case[5])
			if problem != "":
				return "%s: %s" % [case[4], problem]
		# Detected, by play as in T60.
		f.screen.game.new_game()
		AnalyzerTests.new()._put_hunted_run(f.state, 1, 0, 60.0)
		f.screen.redraw()
		f.screen.generator.seed = 1
		var problem := f.press("DoNothing")
		if problem == "":
			problem = f.compare_texts({"GameOverTitle": "Detected"})
		if problem == "":
			problem = _check_summary(f, ["Turn: 13", "Detection Level: 100%",
					"Internal Stability: %d%%" % f.state.internal_stability,
					"Resources: 857"])
		return "" if problem == "" else "Detected by play: " + problem)


## The four lines in their order on the screen, and the same figures behind the shade.
func _check_summary(f: Fixture, expected: Array) -> String:
	var labels := f.find("GameOverSummary").get_children()
	if labels.map(func(node): return String(node.name)) != SUMMARY:
		return "the summary has %s" % [labels]
	var lines := labels.map(func(node): return node.text)
	if lines != expected:
		return "the lines are %s, not %s" % [lines, expected]
	return f.compare_texts({
		"TurnLabel": lines[0],
		"DetectionMeter/ValueLabel": lines[1].trim_prefix("Detection Level: "),
		"InternalMeter/ValueLabel": lines[2].trim_prefix("Internal Stability: "),
		"ResourcesLabel": lines[3] + " (+7)",
	})


func test_t84_new_game_gives_the_screen_back() -> String:
	return await _at_each_size(func(f: Fixture) -> String:
		await _end(f, &"DETECTED")
		f.screen.generator.seed = _play._ordinary_seed()
		await _click(_middle(f.screen.new_game_button))
		if f.screen.game_over.is_visible_in_tree() or f.text("TurnLabel") != "Turn: 1":
			return "the overlay is shown: %s, '%s'" % [
					f.screen.game_over.is_visible_in_tree(), f.text("TurnLabel")]
		await _tab()
		var focus := _root.gui_get_focus_owner()
		if focus == null or not f.screen.content.is_ancestor_of(focus):
			return "after Tab the focus is on %s" % focus
		await _click(_middle(f.screen.do_nothing))
		if f.text("TurnLabel") != "Turn: 2":
			return "after the click on DoNothing: '%s'" % f.text("TurnLabel")
		var before := _play._picture(f)
		var redraws: int = f.screen.redraws
		f.screen.new_game_button.pressed.emit()
		if _play._picture(f) != before or f.screen.redraws != redraws:
			return "the hidden New Game changed something"
		return "")
