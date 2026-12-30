extends RefCounted
## The galactic map's view: the legend, opening and closing, the keys and the focus. T29 to
## T33 of hub/specs/galactic_map.md, whose numbers these are. Input goes through the root
## window. Names and texts are copied from the spec.
## `open` is mostly open_with() here, with entries written by hand. open(state) has tests of
## its own under T31.

const Support := preload("res://tests/test_galactic_map_support.gd")
const MarksSupport := preload("res://tests/test_map_marks_support.gd")
const Fixture := Support.Fixture

const LEGEND := [
	["LegendPost", "Listening post"],
	["LegendQuiet", "Known world, quiet"],
	["LegendEmerging", "Known world, returned: emerging when last seen"],
	["LegendDeveloping", "Known world, returned: developing when last seen"],
	["LegendAdvanced", "Known world, returned: advanced when last seen"],
	["LegendDestroyed", "Known world, destroyed"],
	["LegendStruck", "World struck on first contact"],
	["LegendStretched", "Current signal, range not verified: the mark covers the estimated range"],
	["LegendSharp", "Current signal, range verified"],
	["LegendHunter", "Hunter closing in, with the turns left"],
	["LegendWarm", "Warm sector, stronger for more live traces"],
]


## Gives the body a map that is not opened yet.
func _with_map(body: Callable) -> String:
	var fixture := Fixture.new()
	await Support.frames()
	var problem: String = await body.call(fixture)
	fixture.free_all()
	return problem


# --- T29 ---

func test_t29_the_eleven_rows_of_the_legend() -> String:
	return await _with_map(func(f: Fixture) -> String:
		f.map.open_with(Support.entries())
		var rows := f.find("Legend").get_children()
		var found := rows.map(func(row: Node) -> Array:
			return [String(row.name), (row.get_node("LegendText") as Label).text])
		if found != LEGEND:
			return "the legend has %s" % [found]
		for row in rows:
			if row.get_children().map(func(part: Node) -> String: return part.name) \
					!= ["LegendSample", "LegendText"]:
				return "%s holds %s" % [row.name, row.get_children()]
		return "")


## Every shape of T23 and every stage's color, as the chart draws them.
func test_t29_the_samples_show_every_mark() -> String:
	return await _with_map(func(f: Fixture) -> String:
		f.map.open_with([])
		var expected := {
			"LegendPost": [{"kind": MapShapes.POST}, 0.0],
			"LegendQuiet": [Support.entry(&"QUIET", &"N", {}), 0.0],
			"LegendEmerging": [Support.entry(&"RETURNED", &"N", {"stage": &"EMERGING"}), 0.0],
			"LegendDeveloping": [Support.entry(&"RETURNED", &"N", {"stage": &"DEVELOPING"}), 0.0],
			"LegendAdvanced": [Support.entry(&"RETURNED", &"N", {"stage": &"ADVANCED"}), 0.0],
			"LegendDestroyed": [Support.entry(&"DESTROYED", &"N", {}), 0.0],
			"LegendStruck": [Support.entry(&"STRUCK", &"N", {}), 0.0],
			# Lying across, 28 between its ends.
			"LegendStretched": [Support.entry(&"SIGNAL", &"E", {"bearing": 90, "sharp": false}), 28.0],
			"LegendSharp": [Support.entry(&"SIGNAL", &"N", {}), 0.0],
			# At bearing 0 the post is below, so the dart points down.
			"LegendHunter": [Support.entry(&"HUNTER", &"N", {}), 0.0],
			# The strength for 4 traces, 28 from its point to its rim.
			"LegendWarm": [{"kind": MapShapes.WARM, "sector": &"E", "count": 4}, 28.0],
		}
		for name: String in expected:
			var sample := f.find(name).get_node("LegendSample") as MapSample
			if sample == null:
				return "%s has no MapSample" % name
			var look := MapShapes.look(sample._entry, sample._length)
			if look != MapShapes.look(expected[name][0], expected[name][1]):
				return "the sample of %s is %s" % [name, look]
		var hunter: MapSample = f.find("LegendHunter").get_node("LegendSample")
		if hunter._entry["turns_left"] != Balance.HUNTER_DURATION_TURNS:
			return "the Hunter's number is %s" % hunter._entry["turns_left"]
		await Support.frames()
		for name: String in expected:
			var size: Vector2 = f.find(name).get_node("LegendSample").size
			if size != Vector2(48, 24):
				return "the sample of %s is %s" % [name, size]
		return "")


func test_t29_the_legend_does_not_depend_on_the_marks() -> String:
	var legends := []
	for entries: Array[Dictionary] in [[] as Array[Dictionary], Support.entries(true)]:
		var f := Fixture.new()
		f.map.open_with(entries)
		legends.append(Support.texts(f.find("Legend")))
		f.free_all()
	return "" if legends[0] == legends[1] and legends[0].size() == 11 else "they are %s" % [legends]


# --- T30 ---

func test_t30_before_opening() -> String:
	return await _with_map(func(f: Fixture) -> String:
		if f.map.visible:
			return "it is visible"
		var texts := Support.texts(f.map)
		if texts != ["Galactic Map", "Close"]:
			return "it has the texts %s" % [texts]
		var rows := f.find("Legend").get_child_count()
		return "" if rows == 0 else "the legend has %d rows" % rows)


## As the file has it, before any script ran in the tree.
func test_t30_hidden_in_the_scene_file() -> String:
	var map: GalacticMap = load(Support.SCENE).instantiate()
	var visible := map.visible
	map.free()
	return "it is visible" if visible else ""


# --- T31 ---

func test_t31_opens_and_closes() -> String:
	return await _with_map(func(f: Fixture) -> String:
		var ways := {
			"the button": func() -> void:
				f.click(MOUSE_BUTTON_LEFT, f.close_button().get_global_rect().get_center()),
			"M": func() -> void: f.key(KEY_M),
			"Escape": func() -> void: f.key(KEY_ESCAPE),
			"Enter": func() -> void: f.key(KEY_ENTER),
			# Beyond the spec's list.
			"M with Shift": func() -> void: f.key(KEY_M, false, "shift_pressed"),
			"Space": func() -> void: f.key(KEY_SPACE),
			"close()": func() -> void: f.map.close(),
		}
		var expected := 0
		for way: String in ways:
			f.map.open_with(Support.entries())
			if not f.map.visible or not f.close_button().has_focus():
				return "opened before %s, it is visible: %s, Close has the focus: %s" % [
						way, f.map.visible, f.close_button().has_focus()]
			await Support.frames()
			ways[way].call()
			await Support.frames()
			expected += 1
			if f.map.visible:
				return "%s does not close it" % way
			if f.closings.size() != expected:
				return "after %s closed was sent %d times, not %d" % [way, f.closings.size(), expected]
			if f.closings[-1]["visible"]:
				return "with %s closed was sent before the map was hidden" % way
			if way in ["M", "Escape", "M with Shift"] and not f.closings[-1]["handled"]:
				return "%s was not handled before the closing" % way
			var rows := f.find("Legend").get_child_count()
			if rows != 11:
				return "after opening number %d the legend has %d rows" % [expected, rows]
		return "" if f.presses == 0 else "the button behind was pressed")


func test_t31_twice_does_nothing() -> String:
	return await _with_map(func(f: Fixture) -> String:
		f.map.close()
		if not f.closings.is_empty() or f.map.visible:
			return "closing a closed map does something"
		var first := Support.entries()
		f.map.open_with(first)
		await Support.frames()
		f.move_to(f.place_of(first[0]))
		var line := f.line()
		f.map.open_with([])
		if not f.map.visible or not is_same(f.chart._entries, first) or f.line() != line or line == "":
			return "opening an open map does something"
		f.map.close()
		f.map.close()
		return "" if f.closings.size() == 1 else "closed was sent %d times" % f.closings.size())


## The keys are the map's only while it is open.
func test_t31_a_closed_map_takes_no_key() -> String:
	return await _with_map(func(f: Fixture) -> String:
		for code: Key in [KEY_M, KEY_ESCAPE]:
			if f.key(code) or f.map.visible:
				return "%s is taken" % OS.get_keycode_string(code)
		return "" if f.closings.is_empty() else "closed was sent")


## The new entries of a later opening are shown, with an empty hover line.
func test_t31_each_opening_shows_its_own_entries() -> String:
	return await _with_map(func(f: Fixture) -> String:
		var first := Support.entries()
		f.map.open_with(first)
		await Support.frames()
		var place := f.place_of(first[0])
		f.move_to(place)
		if f.line() == "":
			return "the first mark is not found"
		f.map.close()
		f.map.open_with([])
		if f.line() != "":
			return "it opens with the line '%s'" % f.line()
		await Support.frames()
		f.move_to(place)
		return "" if f.line() == "" else "a mark of the first opening is still found")


## R11: exactly the entries of the state at the opening. The state is not kept.
func test_t31_open_shows_the_marks_of_the_state() -> String:
	return await _with_map(func(f: Fixture) -> String:
		var state: GameState = MarksSupport.new()._all_kinds()
		var expected := MapMarks.entries(state)
		if expected.size() < 8:
			return "the state has only %d marks" % expected.size()
		f.map.open(state)
		if not f.map.visible or not f.close_button().has_focus():
			return "it is not open with the focus on Close"
		state.struck_worlds.clear()
		state.hunter_active = false
		await Support.frames()
		var drawn := f.chart.drawings[-1].filter(func(step: Array) -> bool: return step[0] == "mark").map(
				func(step: Array) -> Dictionary: return step[3])
		if drawn != Array(expected):
			return "it draws %s" % [drawn]
		f.map.close()
		f.map.open(state)
		return "" if f.chart._entries == MapMarks.entries(state) and f.chart._entries != expected \
				else "the second opening does not show the marks of its own time")


func test_t31_open_while_open_changes_nothing() -> String:
	return await _with_map(func(f: Fixture) -> String:
		var state: GameState = MarksSupport.new()._all_kinds()
		f.map.open(state)
		await Support.frames()
		var shown := f.chart._entries
		var copy := shown.duplicate(true)
		f.move_to(f.place_of(shown[0]))
		var line := f.line()
		var drawings := f.chart.drawings.size()
		f.map.open(GameState.new())
		await Support.frames()
		if not is_same(f.chart._entries, shown) or shown != copy:
			return "the entries have changed"
		if line == "" or f.line() != line or f.chart.drawings.size() != drawings:
			return "the line was '%s' and is '%s', or it was drawn again" % [line, f.line()]
		return "" if f.map.visible and f.close_button().has_focus() and f.closings.is_empty() \
				else "it is not open as before")


# --- T32 ---

func test_t32_repeats_and_ctrl_leave_it_open() -> String:
	return await _with_map(func(f: Fixture) -> String:
		f.map.open_with(Support.entries())
		await Support.frames()
		for code: Key in [KEY_M, KEY_ESCAPE]:
			var name := OS.get_keycode_string(code)
			if not f.key(code, true):
				return "a repeated %s is not handled" % name
			if not f.map.visible:
				return "a repeated %s closes it" % name
			for held in ["ctrl_pressed", "alt_pressed", "meta_pressed"]:
				f.key(code, false, held)
				if not f.map.visible:
					return "%s with %s closes it" % [name, held]
		return "" if f.closings.is_empty() else "closed was sent")


# --- T33 ---

func test_t33_the_focus_stays_on_close() -> String:
	return await _with_map(func(f: Fixture) -> String:
		f.map.open_with(Support.entries())
		await Support.frames()
		for code: Key in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			f.key(code)
			await Support.frames(1)
			if not f.close_button().has_focus() or not f.map.visible:
				return "not after %s" % OS.get_keycode_string(code)
		for node: Control in f.map.find_children("*", "Control", true, false):
			if node != f.close_button() and node.focus_mode in [Control.FOCUS_CLICK, Control.FOCUS_ALL]:
				return "%s can have the focus" % node.name
		return "")
