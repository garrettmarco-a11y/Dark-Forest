extends "res://tests/test_play_screen_map_support.gd"
## The Map button, and the run behind the open map: T109 to T113, T116, T117, T119 and T120
## of hub/specs/main_screen.md, whose numbers these are. T114, T115, T118 and T124 are in
## test_play_screen_map_keys.gd, T123 and T125 in test_play_screen_map_places.gd.


func test_t109_map_is_enabled_until_an_ending() -> String:
	return await _in_each_situation(func(f: Fixture, mode: String) -> String:
		var button := f.screen.map_button
		var over := mode.begins_with("game over")
		if button.text != "Map":
			return "it says '%s'" % button.text
		if not button.is_visible_in_tree() or button.disabled != over:
			return "it is shown: %s, disabled: %s" % [button.is_visible_in_tree(), button.disabled]
		if not over:
			return ""
		button.pressed.emit()
		return _check_open(f, false), true)


# --- Opening and closing ---

func test_t110_opening_and_closing_six_ways() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var manual_changes := []
		f.screen.field_manual.visibility_changed.connect(func() -> void: manual_changes.append(true))
		for opening in ["a click", "M"]:
			for closing in ["a click", "M", "Escape"]:
				f.screen.stealth_probe.grab_focus()
				if not f.screen.stealth_probe.has_focus():
					return "StealthProbe cannot have the focus"
				var problem := await _open_and_close(f, opening, closing)
				if problem != "":
					return "opened by %s, closed by %s: %s" % [opening, closing, problem]
		return "" if manual_changes.is_empty() else "the manual was shown")


func _open_and_close(f: Fixture, opening: String, closing: String) -> String:
	var handled := true
	if opening == "M":
		handled = _key(KEY_M)
	else:
		await _click(f.screen.map_button)
	await _frames()
	var problem := _check_open(f, true)
	if problem != "":
		return problem
	if not handled:
		return "the press that opens it is not marked as handled"
	if f.screen.galactic_map.get_global_rect() != Rect2(0, 0, 1280, 720) \
			or f.screen.get_global_rect() != Rect2(0, 0, 1280, 720):
		return "the map is at %s" % f.screen.galactic_map.get_global_rect()
	if not _close_button(f).has_focus():
		return "Close does not have the focus"
	match closing:
		"M": _key(KEY_M)
		"Escape": _key(KEY_ESCAPE)
		_: await _click(_close_button(f))
	await _frames()
	problem = _check_open(f, false)
	if problem != "":
		return problem
	return "" if f.screen.map_button.has_focus() else "the focus is on %s" % _root.gui_get_focus_owner()


func test_t111_nothing_changes() -> String:
	for by_key: bool in [true, false]:
		var problem := await _in_each_situation(func(f: Fixture, _mode: String) -> String:
			var before := _noted(f)
			var log_before := f.state.log_entries.duplicate(true)
			if by_key:
				_key(KEY_M)
			else:
				await _click(f.screen.map_button)
			await _frames()
			var found := _check_open(f, true)
			if found != "":
				return found
			if by_key:
				_key(KEY_ESCAPE)
			else:
				await _click(_close_button(f))
			await _frames()
			found = _check_open(f, false)
			if found == "" and f.state.log_entries != log_before:
				found = "the log changed"
			return found if found != "" else _compare(before, _noted(f)))
		if problem != "":
			return "%s, %s" % ["by M and Escape" if by_key else "by clicks", problem]
	return ""


# --- When it cannot be opened ---

func test_t112_after_an_ending() -> String:
	for ending: StringName in [&"MISSION_COMPLETE", &"DETECTED"]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			f.screen.stealth_probe.grab_focus()
			Endings.finish(f.state, ending)
			f.screen.redraw()
			await _frames()
			if f.state.ending_victory != (ending == &"MISSION_COMPLETE"):
				return "it is the wrong kind of ending"
			var before := _noted(f)
			for step: Array in [
				["M", func() -> void: _key(KEY_M)],
				["a click", func() -> void: await _click(f.screen.map_button)],
				["the signal by code", func() -> void: f.screen.map_button.pressed.emit()],
				["Escape", func() -> void: _key(KEY_ESCAPE)],
			]:
				await step[1].call()
				await _frames()
				var found := _check_open(f, false)
				if found == "":
					found = _compare(before, _noted(f))
				if found == "" and not (f.screen.content.is_visible_in_tree()
						and f.screen.game_over.is_visible_in_tree()):
					found = "Content or GameOver is hidden"
				if found == "" and _root.gui_get_focus_owner() != null:
					found = "%s has the focus" % _root.gui_get_focus_owner().name
				if found != "":
					return "after %s: %s" % [step[0], found]
			return "")
		if problem != "":
			return "%s: %s" % [ending, problem]
	return ""


func test_t113_never_both() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var before := f.state.snapshot()
		var steps := [
			["a click on Field Manual", func() -> void: await _click(f.screen.field_manual_button), "FieldManual"],
			["M", func() -> void: _key(KEY_M), "FieldManual"],
			["Escape", func() -> void: _key(KEY_ESCAPE), "FieldManual"],
			["Map by code", func() -> void: f.screen.map_button.pressed.emit(), "FieldManual"],
			["Enter", func() -> void: _key(KEY_ENTER), ""],
			["the second M", func() -> void: _key(KEY_M), "GalacticMap"],
			["Field Manual by code", func() -> void: f.screen.field_manual_button.pressed.emit(), "GalacticMap"],
			["the second Escape", func() -> void: _key(KEY_ESCAPE), ""],
		]
		for step: Array in steps:
			await step[1].call()
			await _frames()
			var open := [f.screen.field_manual, f.screen.galactic_map].filter(
					func(view: Control) -> bool: return view.is_visible_in_tree()).map(
					func(view: Control) -> String: return view.name)
			if open != ([] if step[2] == "" else [step[2]]) or f.screen.content.visible != open.is_empty():
				return "after %s open are %s, and Content is shown: %s" % [
						step[0], open, f.screen.content.visible]
		if not f.screen.map_button.has_focus():
			return "MapButton does not have the focus"
		return "" if f.state.snapshot() == before else "the run changed")


## Edge case 55.
func test_edge_55_m_in_the_frame_in_which_the_manual_closes() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("FieldManualButton")
		f.screen.field_manual.close()
		_key(KEY_M)
		return problem if problem != "" else _check_open(f, true))


# --- Behind the open map ---

## With MapButton among the buttons. The manual's test does the same behind the manual.
func test_t116_no_button_works_behind_the_map() -> String:
	return await _behind_map.test_t65_no_button_works_behind_the_manual()


func test_t119_positions_stay() -> String:
	return await _behind_map.test_t64_positions_stay()


func test_t119_opened_straight_after_a_press() -> String:
	var problem := await _behind_map.test_t66_opened_straight_after_a_new_block()
	return problem if problem != "" else await _behind_map.test_t66_opened_straight_after_other_presses()


func test_t120_m_while_an_action_is_held_down() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var place := _panel._middle(f.screen.do_nothing)
		var before := f.state.snapshot()
		_panel._mouse(place, true)
		if not f.screen.do_nothing.button_pressed and f.screen.do_nothing.get_draw_mode() != BaseButton.DRAW_PRESSED:
			return "DoNothing is not held down"
		_key(KEY_M)
		await _frames()
		var problem := _check_open(f, true)
		if problem != "":
			return problem
		_panel._mouse(place, false)
		await _frames()
		problem = _check_open(f, true)
		if problem != "":
			return "after the button was let go: " + problem
		_key(KEY_M)
		await _frames()
		_panel._mouse(place, false)
		await _frames()
		problem = _check_open(f, false)
		if problem == "" and (f.state.turn != 1 or f.state.snapshot() != before):
			problem = "the action was taken, turn %d" % f.state.turn
		return problem)


# --- Double clicks ---

func test_t117_double_clicks() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var manual_changes := []
		f.screen.field_manual.visibility_changed.connect(func() -> void: manual_changes.append(true))
		var before := f.state.snapshot()
		var generator_state := f.screen.generator.state
		var close := _close_button(f)
		var manual_place := f.screen.field_manual_button.get_global_rect()
		# Where, whether marked as a double click, and whether the map is open afterwards.
		for click: Array in [[f.screen.map_button, false, true], [f.screen.map_button, true, true],
				[close, false, false], [close, true, false]]:
			await _click(click[0], click[1])
			var problem := _check_open(f, click[2])
			if problem == "" and not manual_changes.is_empty():
				problem = "the manual was opened"
			if problem == "" and (f.state.snapshot() != before or f.screen.generator.state != generator_state):
				problem = "the run changed"
			# Close has its place only once the map was shown.
			if problem == "" and not manual_place.has_point(_panel._middle(close)):
				problem = "the middle of Close, %s, is not inside FieldManualButton" % _panel._middle(close)
			if problem != "":
				return "after a click on %s, double: %s: %s" % [click[0].name, click[1], problem]
		return "")


## R18a: it makes no difference whether a key or the button opened or closed the map. Only
## the first press is dropped.
func test_t117_double_clicks_after_the_key() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		for step: Array in [["M opens it", null, true], ["the first double click", _close_button(f), true],
				["the second double click", _close_button(f), false], ["M opens it again", null, true],
				["M closes it", null, false], ["a double click on Map", f.screen.map_button, false],
				["another one on Map", f.screen.map_button, true]]:
			if step[1] == null:
				_key(KEY_M)
			else:
				await _click(step[1], true)
			await _frames()
			var problem := _check_open(f, step[2])
			if problem != "":
				return "%s: %s" % [step[0], problem]
		return "")
