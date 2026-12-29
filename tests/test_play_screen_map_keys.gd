extends "res://tests/test_play_screen_map_support.gd"
## The key M on the play screen, and the turn report before the map: T114, T115, T118 and
## T124 of hub/specs/main_screen.md, whose numbers these are.

const LAYOUT := "res://scenes/main_screen.tscn"


# --- A held key ---

func test_t114_a_held_key() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		for open: bool in [true, false]:
			_send(KEY_M, true)
			await _frames()
			var problem := _check_open(f, open)
			for i in 5:
				if problem != "":
					return "before repeat %d: %s" % [i + 1, problem]
				_send(KEY_M, true, true)
				await _frames()
				problem = _check_open(f, open)
			_send(KEY_M, false)
			await _frames()
			if problem == "":
				problem = _check_open(f, open)
			if problem != "":
				return "after the repeats: " + problem
		_send(KEY_M, true, true)
		await _frames()
		var problem := _check_open(f, false)
		return "" if problem == "" else "a repeat alone: " + problem)


## Edge case 54: M held down while the manual is closed and while the run ends.
func test_t114_held_while_something_else_happens() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("FieldManualButton")
		_send(KEY_M, true)
		f.screen.field_manual.close()
		_send(KEY_M, true, true)
		if problem == "":
			problem = _check_open(f, false)
		if problem == "":
			problem = _play._end_by_press(f)
		_send(KEY_M, true, true)
		if problem == "":
			problem = _check_open(f, false)
		if problem == "":
			problem = f.press("NewGameButton")
		_send(KEY_M, true, true)
		if problem == "":
			problem = _check_open(f, false)
		_send(KEY_M, false)
		_key(KEY_M)
		return problem if problem != "" else _check_open(f, true))


# --- Which key ---

func test_t115_modifier_keys() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		for held in ["ctrl_pressed", "alt_pressed", "meta_pressed", "shift_pressed"]:
			var opens: bool = held == "shift_pressed"
			var handled := _key(KEY_M, held)
			await _frames()
			var problem := _check_open(f, opens)
			if problem != "" or handled != opens:
				return "with %s it was handled: %s; %s" % [held, handled, problem]
		return "")


func test_t115_whichever_control_has_the_focus() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("OpenAnalyzer")
		if problem != "":
			return problem
		await _frames()
		var before := _noted(f)
		var controls := f.screen.content.find_children("*", "Control", true, false).filter(
				func(node: Control) -> bool: return node.is_visible_in_tree() \
						and node.focus_mode in [Control.FOCUS_CLICK, Control.FOCUS_ALL])
		if controls.size() < 20:
			return "only %d controls can take the focus" % controls.size()
		# At the end none has it.
		for control: Control in controls + [null]:
			var name := "no control" if control == null else String(control.name)
			if control == null:
				_root.gui_release_focus()
			else:
				control.grab_focus()
			if _root.gui_get_focus_owner() != control:
				return "%s does not take the focus" % name
			_key(KEY_ESCAPE)
			problem = _check_open(f, false)
			if problem == "":
				problem = _compare(before, _noted(f))
			if problem != "":
				return "%s has the focus, Escape: %s" % [name, problem]
			for open: bool in [true, false]:
				_key(KEY_M)
				await _frames(1)
				problem = _check_open(f, open)
				if problem != "":
					return "%s had the focus, M: %s" % [name, problem]
		return _compare(before, _noted(f)))


# --- The turn report ---

func test_t118_the_turn_report() -> String:
	# What is done, and whether it opens the map.
	var steps := {
		"M": [func(_f: Fixture) -> void: _key(KEY_M), true],
		"a click": [func(f: Fixture) -> void: await _click(f.screen.map_button), true],
		"the signal by code": [func(f: Fixture) -> void: f.screen.map_button.pressed.emit(), true],
		"Ctrl and M": [func(_f: Fixture) -> void: _key(KEY_M, "ctrl_pressed"), false],
		"Escape": [func(_f: Fixture) -> void: _key(KEY_ESCAPE), false],
	}
	return await _on_plain(func(f: Fixture) -> String:
		var map := f.screen.galactic_map
		# Whether the report or Content was shown whenever the map was shown or hidden.
		var seen: Array[Array] = []
		map.visibility_changed.connect(func() -> void:
			seen.append([map.visible, f.screen.turn_report.visible, f.screen.content.visible]))
		# Whether the report was shown when Content was hidden.
		var behind: Array[bool] = []
		f.screen.content.visibility_changed.connect(func() -> void:
			if not f.screen.content.visible:
				behind.append(f.screen.turn_report.visible))
		for step: String in steps:
			seen.clear()
			behind.clear()
			_panel._prepare_quiet_turn(f)
			var problem := f.press("DoNothing")
			if problem == "":
				problem = _panel._check_quiet_report(f)
			if problem != "":
				return "before %s: %s" % [step, problem]
			await _frames()
			var opens: bool = steps[step][1]
			await steps[step][0].call(f)
			problem = _panel._check(f, false)
			if problem == "":
				problem = _check_open(f, opens)
			if problem == "" and opens:
				map.close()
				await _frames()
				problem = _check_open(f, false)
			if problem == "":
				problem = _panel._check(f, false)
			if problem == "" and seen != ([[true, false, false], [false, false, false]] if opens else []):
				problem = "the map, the report and Content were shown: %s" % [seen]
			if problem == "" and behind != ([false] if opens else []):
				problem = "the report was shown as Content was hidden: %s" % [behind]
			if problem != "":
				return "%s: %s" % [step, problem]
		return "")


# --- The layout scene by itself ---

func test_t124_the_layout_scene_opens_nothing() -> String:
	var old_size := _root.size
	_root.size = SIZES[0]
	var screen: MainScreen = load(LAYOUT).instantiate()
	_root.add_child(screen)
	await _frames()
	var problem := await _check_layout_scene(screen)
	screen.free()
	_root.size = old_size
	return problem


func _check_layout_scene(screen: MainScreen) -> String:
	var presses := []
	screen.map_button.pressed.connect(func() -> void: presses.append(true))
	var before := _texts_and_visible(screen)
	await _click(screen.map_button)
	if presses.size() != 1:
		return "the click pressed MapButton %d times" % presses.size()
	if _texts_and_visible(screen) != before:
		return "a click changed the scene"
	for code: Key in [KEY_M, KEY_ESCAPE]:
		_key(code)
		await _frames()
		if _texts_and_visible(screen) != before:
			return "%s changed the scene" % OS.get_keycode_string(code)
	return ""


func _texts_and_visible(screen: MainScreen) -> Array:
	return ([screen] + screen.find_children("*", "CanvasItem", true, false)).map(
			func(node: CanvasItem) -> Array: return [node, node.visible, node.get("text")])
