extends "res://tests/test_main_known_worlds_support.gd"
## The known-worlds panel of the play screen: T85 to T90 of hub/specs/main_screen.md,
## and T28 of hub/specs/galactic_map.md.

const LookTests := preload("res://tests/test_console_play_screen.gd")
const OverlayTests := preload("res://tests/test_game_over_overlay.gd")


func test_t85_a_new_run() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var panel: Control = f.find("KnownWorldsPanel")
		var list := f.screen.known_worlds_text
		if not panel.is_visible_in_tree() or not panel.is_ancestor_of(list):
			return "the panel is hidden, or the text is not in it"
		if list.bbcode_enabled or list.theme_type_variation != &"ConsoleText":
			return "BBCode is on: %s, the variation is '%s'" % [
					list.bbcode_enabled, list.theme_type_variation]
		if not is_same(list.get_theme_font("normal_font"),
				ConsoleTheme.shared().get_font("normal_font", "ConsoleText")) \
				or list.get_theme_font_size("normal_font_size") != 12:
			return "the list has another font or the size %d" % list.get_theme_font_size("normal_font_size")
		var heading: Label = panel.find_child("Heading", true, false)
		if heading.text != "Known Worlds" or heading.theme_type_variation != &"" \
				or heading.get_theme_font_size("font_size") != 14:
			return "the heading '%s' is not a plain label at 14" % heading.text
		return _panel_problem(f, [NO_WORLDS]))


func test_t86_every_status() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.turn = 30
		_add(f.state, 6)
		_add_seen(f.state, 9, 14, &"DEVELOPING", &"ADVANCED")
		_add_seen(f.state, 11, 17, &"EMERGING").destroyed_turn = 22
		_add_seen(f.state, 12, 25, &"DEVELOPING")
		_add_seen(f.state, 13, 28, &"ADVANCED")
		f.screen.redraw()
		var order := KnownWorlds.panel_entries(f.state).map(func(entry): return entry["designation"])
		if order != ["KW-05", "KW-04", "KW-03", "KW-02", "KW-01"]:
			return "the rules give the order %s" % [order]
		return _panel_problem(f, [
			"KW-05 · turn 13 · returned turn 28, advanced",
			"KW-04 · turn 12 · returned turn 25, developing",
			"KW-03 · turn 11 · destroyed turn 22",
			"KW-02 · turn 9 · returned turn 14, developing",
			"KW-01 · turn 6 · quiet",
		]))


## T28 of galactic_map.md, with the example of R19.
func test_map_t28_the_line_of_a_known_world() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.turn = 41
		_add(f.state, 4)
		_add_seen(f.state, 12, 32, &"DEVELOPING")
		_add(f.state, 14).destroyed_turn = 40
		var expected := [
			"KW-03 · turn 14 · destroyed turn 40",
			"KW-02 · turn 12 · returned turn 32, developing",
			"KW-01 · turn 4 · quiet",
		]
		var lines := KnownWorlds.panel_entries(f.state).map(StatusView.known_world_line)
		if lines != expected:
			return "the lines are %s" % [lines]
		f.screen.redraw()
		return _panel_problem(f, expected))


## Whether the list is at its top although it could be scrolled.
func _at_top(area: RichTextLabel) -> bool:
	var bar := _bar(area)
	return bar.max_value > bar.page and bar.value == 0


## The rectangles of the scope, the readout and the panel with this list. With a full list
## everything else that T87 asks is checked too. Returns [problem, rectangles].
func _measure(size: Vector2, special: bool, open: bool, full: bool) -> Array:
	var f := Fixture.new(_play._rng(1))
	f.window.size = size
	for i in 60:
		f.state.add_log("Entry %d" % i)
	if full:
		_play._put_full_list(f.state)
	var problem := await LookTests.new()._fill_to_the_widest(f, special, open)
	var places := [f.screen.scope.get_global_rect(), f.screen.readout.get_global_rect(),
			f.find("KnownWorldsPanel").get_global_rect()]
	if problem == "" and full:
		problem = _full_list_problem(f)
	f.close()
	return [problem, places]


func _full_list_problem(f: Fixture) -> String:
	var least := f.screen.get_combined_minimum_size()
	if least.x > 1280 or least.y > 720 or f.screen.size != f.window.size:
		return "it needs %s and is %s" % [least, f.screen.size]
	var list := f.screen.known_worlds_text
	if list.get_line_count() != 12 \
			or not list.text.begins_with("KW-100 · turn 123 · returned turn 234, developing\n"):
		return "the list has %d lines and says '%s'" % [list.get_line_count(), list.text]
	if not _at_top(list) or list.size.y != 142:
		return "the list is %s high and at %s" % [list.size.y, _bar(list).value]
	# The first eight worlds.
	var problem := _analyzer._block_problem(list, "KW-100", 8)
	if problem != "":
		return problem
	var log_panel: Rect2 = f.find("LogPanel").get_global_rect()
	var panel: Rect2 = f.find("KnownWorldsPanel").get_global_rect()
	if panel.size.y != 176 or panel.position.x != log_panel.position.x \
			or panel.end.x != log_panel.end.x or panel.position.y != log_panel.end.y + 6:
		return "the panel is at %s, the log at %s" % [panel, log_panel]
	var lines := _whole_lines(f.screen.log_text)
	return "" if lines >= 7 else "only %d lines of the log are whole" % lines


func test_t87_a_full_list_fits() -> String:
	for size: Vector2 in [Vector2(1280, 720), Vector2(1920, 1080)]:
		for special: bool in [true, false]:
			for open: bool in [false, true]:
				var empty := await _measure(size, special, open, false)
				var full := await _measure(size, special, open, true)
				var problem: String = empty[0] if empty[0] != "" else full[0]
				if problem == "" and empty[1] != full[1]:
					problem = "scope, readout and panel are at %s, with an empty list at %s" % [full[1], empty[1]]
				if problem != "":
					return "%s, Special Projects %s, analyzer panel %s: %s" % [size, special, open, problem]
	return ""


func test_t88_nothing_tells_a_quiet_threat() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.current_signal = _natural()
		var first := _add(f.state, 6)
		var second := _add(f.state, 9)
		second.signal_data.is_threat = false
		f.screen.redraw()
		var expected := _analyzer._all_texts(f)
		var problem := _panel_problem(f, ["KW-02 · turn 9 · quiet", "KW-01 · turn 6 · quiet"])
		if problem != "":
			return problem
		var bare := RegEx.create_from_string("KW-\\d+|\\d+").sub(f.text("KnownWorldsText"), "", true).split("\n")
		if bare.size() != 2 or bare[0] != bare[1]:
			return "the two entries differ in more than designation and turn: %s" % [bare]
		var panel: Control = f.find("KnownWorldsPanel")
		for node: Control in [panel] + panel.find_children("*", "Control", true, false):
			if node.tooltip_text + node.accessibility_name + node.accessibility_description != "":
				return "%s has a tooltip or an accessible name" % node.name
		var changes := {
			"the two change places": func() -> void:
				first.signal_data.is_threat = false
				second.signal_data.is_threat = true,
			"the threat develops": func() -> void: second.stage = &"DEVELOPING",
			"the threat is advanced": func() -> void: second.stage = &"ADVANCED",
		}
		for change: String in changes:
			changes[change].call()
			f.screen.redraw()
			var texts := _analyzer._all_texts(f)
			if texts != expected:
				for i in mini(texts.size(), expected.size()):
					if texts[i] != expected[i]:
						return "%s: %s, before %s" % [change, texts[i], expected[i]]
				return "%s: there are other texts" % change
		return "")


# --- Scrolling ---

## Moves the list, redraws, and looks whether it is at its top with these lines first.
func _top_problem(f: Fixture, change: Callable, first_lines: String) -> String:
	var list := f.screen.known_worlds_text
	_bar(list).value = 40
	await _frames()
	if _bar(list).value != 40:
		return "the list cannot be moved"
	change.call()
	f.screen.redraw()
	await _frames()
	return "" if _at_top(list) and list.text.begins_with(first_lines + "\n") \
			else "the list is at %s and says '%s', not first '%s'" % [
				_bar(list).value, list.text, first_lines]


func test_t89_scrolling() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var list := f.screen.known_worlds_text
		var bar := _bar(list)
		_add_many(f.state, 8)
		f.screen.redraw()
		await _frames()
		if bar.max_value > bar.page or bar.value != 0:
			return "a list of eight can be scrolled, and is at %s" % bar.value
		for first_turn in range(14, 18):
			_add(f.state, first_turn)
		f.screen.redraw()
		await _frames()
		if not _at_top(list) or not list.text.begins_with("KW-12 · turn 17 · quiet\n"):
			return "a list of 12 is at %s and says '%s'" % [bar.value, list.text]
		bar.value = 40
		await _frames()
		f.screen.redraw()
		await _frames()
		if bar.value != 40:
			return "a redraw moved the list to %s" % bar.value
		var back := func() -> void:
			f.state.known_worlds[0].last_seen_turn = 34
			f.state.known_worlds[0].stage = &"DEVELOPING"
			f.state.known_worlds[0].seen_stage = &"DEVELOPING"
		var destroy := func() -> void: f.state.known_worlds[1].destroyed_turn = 36
		var problem := await _top_problem(f, back,
				"KW-01 · turn 6 · returned turn 34, developing")
		if problem == "":
			problem = await _top_problem(f, _add.bind(f.state, 35),
					"KW-13 · turn 35 · quiet")
		if problem == "":
			problem = await _top_problem(f, destroy, "KW-02 · turn 7 · destroyed turn 36")
		if problem != "":
			return problem
		bar.value = 40
		f.screen.game.new_game()
		f.screen.redraw()
		await _frames()
		return _panel_problem(f, [NO_WORLDS]) if bar.value == 0 else "after New Game it is at %s" % bar.value)


## Several changes, and another redraw before the layout has followed.
func test_r19_a_new_world_is_seen_whatever_else_changes() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_add_many(f.state, 12)
		f.screen.redraw()
		await _frames()
		return await _top_problem(f, func() -> void:
			_add(f.state, 30)
			f.state.known_worlds[1].last_seen_turn = 30
			f.screen.redraw()
			f.state.known_worlds[1].destroyed_turn = 31,
			"KW-02 · turn 7 · destroyed turn 31\nKW-13 · turn 30 · quiet"))


func test_t90_behind_the_manual_and_the_shade() -> String:
	var old_size := _root.size
	_root.size = Vector2i(1280, 720)
	var problem := await _on_plain(_check_t90)
	_root.size = old_size
	return problem


func _check_t90(f: Fixture) -> String:
	var list := f.screen.known_worlds_text
	var bar := _bar(list)
	var close: Button = f.screen.field_manual.get_node("%Close")
	_add_many(f.state, 12)
	f.screen.redraw()
	await _frames()
	bar.value = 40
	var text := list.text
	var problem := f.press("FieldManualButton")
	await _frames(2)
	if problem != "" or f.find("KnownWorldsPanel").is_visible_in_tree():
		return "the panel is visible behind the manual. " + problem
	problem = Helpers.press(close)
	await _frames(2)
	if problem != "" or list.text != text or bar.value != 40:
		return "after the manual the list is at %s and says '%s'. %s" % [bar.value, list.text, problem]

	_add(f.state, 30)
	f.screen.redraw()
	problem = f.press("FieldManualButton")
	if problem == "":
		problem = Helpers.press(close)
	await _frames(2)
	if problem != "" or not _at_top(list) or not list.text.begins_with("KW-13 · turn 30 · quiet\n"):
		return "after a new world and the manual the list is at %s. %s" % [bar.value, problem]

	# The wheel does move it during the run, so it is aimed right.
	bar.value = 40
	var overlay := OverlayTests.new()
	var middle := overlay._middle(f.find("KnownWorldsPanel"))
	var before := bar.value
	await overlay._click(middle, MOUSE_BUTTON_WHEEL_UP)
	if bar.value >= before:
		return "the wheel does not scroll the list during a run"
	bar.value = 40
	text = list.text
	Endings.finish(f.state, &"DETECTED")
	f.screen.redraw()
	await _frames()
	for button: MouseButton in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if list.text != text or bar.value != 40:
			return "after the ending the list is at %s and says '%s'" % [bar.value, list.text]
		await overlay._click(middle, button)
	if bar.value != 40:
		return "after the ending the wheel moved the list to %s" % bar.value
	var shade: Control = f.find("GameOverShade")
	var panel: Control = f.find("KnownWorldsPanel")
	if not shade.is_visible_in_tree() or not panel.is_visible_in_tree() \
			or not shade.get_global_rect().encloses(panel.get_global_rect()) \
			or f.screen.game_over.get_index() < f.screen.content.get_index():
		return "the panel is not behind the shade"
	return ""


## Edge case 42: the choice that ends the run adds a world.
func test_r19_a_world_added_by_the_last_choice() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_add_many(f.state, 12)
		f.screen.redraw()
		await _frames()
		return await _top_problem(f, func() -> void:
			_add(f.state, 30)
			Endings.finish(f.state, &"DETECTED"),
			"KW-13 · turn 30 · quiet"))
