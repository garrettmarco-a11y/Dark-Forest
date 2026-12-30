extends RefCounted
## The pointer on the galactic map and what the chart draws: T34, T35 and T37 of
## hub/specs/galactic_map.md, whose numbers these are, and the order of drawing in R5 and
## R7. Input goes through the root window.

const Support := preload("res://tests/test_galactic_map_support.gd")
const MarksSupport := preload("res://tests/test_map_marks_support.gd")
const Fixture := Support.Fixture
const ErrorLog := preload("res://tests/test_map_shapes.gd").ErrorLog

## From the centre of the chart, far from every mark of Support.entries().
const EMPTY_PLACE := Vector2(40, 60)


func _with_open_map(entries: Array[Dictionary], body: Callable) -> String:
	var fixture := Fixture.new()
	fixture.map.open_with(entries)
	await Support.frames()
	var problem: String = await body.call(fixture)
	fixture.free_all()
	return problem


# --- T34 ---

func test_t34_nothing_can_be_done_from_the_map() -> String:
	var entries := Support.entries()
	var before := entries.duplicate(true)
	var problem := await _with_open_map(entries, _click_everywhere.bind(entries))
	return problem if problem != "" or entries == before else "the entries have changed"


## The same with open(state): the run and its generator stay as they are.
func test_t34_the_run_does_not_change() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var game := Game.new(rng)
	game.new_game()
	game.state = MarksSupport.new()._all_kinds()
	game.state.add_log("An entry.")
	var before := game.state.snapshot()
	var log_before := game.state.log_entries.duplicate(true)
	var generator_state := rng.state
	var fixture := Fixture.new()
	fixture.map.open(game.state)
	await Support.frames()
	var problem := await _click_everywhere(fixture, MapMarks.entries(game.state))
	fixture.free_all()
	if problem != "":
		return problem
	if game.state.snapshot() != before or game.state.log_entries != log_before:
		return "the state or its log has changed"
	return "" if rng.state == generator_state else "the generator was used"


## Moves the pointer over every mark and clicks on it with every button, then beside the
## chart, and closes the map.
func _click_everywhere(f: Fixture, entries: Array[Dictionary]) -> String:
	for entry in entries:
		var place := f.place_of(entry)
		f.move_to(place)
		var line := f.line()
		if line == "":
			return "the pointer does not find %s" % entry["kind"]
		for button in Support.BUTTONS:
			f.click(button, place)
			await Support.frames(1)
			if not f.map.visible or not f.closings.is_empty():
				return "a click with button %d on %s closes it" % [button, entry["kind"]]
			if f.line() != line or not f.close_button().has_focus():
				return "a click with button %d on %s changes the line or the focus" % [
						button, entry["kind"]]
	# Beside the chart too: the title, the margin, the legend and the hover line.
	for place in [Vector2(300, 30), Vector2(4, 4), f.find("LegendPanel").get_global_rect().get_center(),
			f.find("HoverLine").get_global_rect().get_center()]:
		for button in Support.BUTTONS:
			f.click(button, place)
	f.map.close()
	if f.presses != 0 or f.mouse_events != 0:
		return "the button behind had %d presses and %d events" % [f.presses, f.mouse_events]
	# The clicks do reach the button when the map is closed.
	await Support.frames()
	f.click(MOUSE_BUTTON_LEFT, f.place_of(entries[0]))
	return "" if f.presses == 1 else "with the map closed it had %d presses" % f.presses


# --- T35 ---

func test_t35_the_line_of_the_mark_under_the_pointer() -> String:
	for verified in [false, true]:
		var entries := Support.entries(verified)
		var problem := await _with_open_map(entries, func(f: Fixture) -> String:
			for entry in entries:
				var expected := GalacticMap.hover_text(entry)
				f.move_to(f.place_of(entry))
				if f.line() != expected or expected == "":
					return "it says '%s', not '%s'" % [f.line(), expected]
			f.move_to(f.chart.get_global_rect().get_center() + EMPTY_PLACE)
			if f.line() != "":
				return "on an empty place it says '%s'" % f.line()
			f.move_to(f.place_of(entries[0]))
			if f.line() == "":
				return "the first mark is not found again"
			f.move_to(f.find("LegendPanel").get_global_rect().get_center())
			return "" if f.line() == "" else "on the legend it says '%s'" % f.line())
		if problem != "":
			return problem
	return ""


## R8: the line is empty until the pointer moves, also if it rests on a mark.
func test_t35_empty_until_the_pointer_moves() -> String:
	var entries := Support.entries()
	return await _with_open_map(entries, func(f: Fixture) -> String:
		var place := f.place_of(entries[0])
		f.map.close()
		await Support.frames()
		f.move_to(place)
		f.map.open_with(entries)
		await Support.frames()
		if f.line() != "":
			return "it opens with '%s'" % f.line()
		f.move_to(place + Vector2(1, 0))
		return "" if f.line() != "" else "it stays empty after a move")


# --- T37 ---

func test_t37_a_new_size_of_the_window() -> String:
	var entries := Support.entries()
	var before := entries.duplicate(true)
	return await _with_open_map(entries, func(f: Fixture) -> String:
		var drawn := f.chart.drawings.size()
		if f.drawn_rings() != [Vector2(466, 310), 282.0]:
			return "at first the rings were drawn with %s" % [f.drawn_rings()]
		f.root.size = Vector2i(Support.LARGE)
		await Support.frames(2)
		if f.chart.drawings.size() <= drawn:
			return "it was not drawn again"
		if f.drawn_rings() != [Vector2(786, 490), 462.0]:
			return "at the new size the rings were drawn with %s" % [f.drawn_rings()]
		for entry in entries:
			f.move_to(f.place_of(entry))
			if f.line() != GalacticMap.hover_text(entry):
				return "%s is not found at its new place, but '%s'" % [entry["kind"], f.line()]
		return "" if is_same(f.chart._entries, entries) and entries == before \
				else "the entries are not the same")


# --- What is drawn (R5, R7) ---

## Under the marks the parts in the order of R5, then the marks in the order given. Errors
## of Godot itself count here.
func test_r5_order_of_the_drawing() -> String:
	var log := ErrorLog.new()
	OS.add_logger(log)
	var problem := ""
	for verified in [false, true]:
		var entries := Support.entries(verified)
		problem = await _with_open_map(entries, func(f: Fixture) -> String:
			if f.chart.drawings.is_empty():
				return "nothing was drawn"
			var steps: Array = f.chart.drawings[-1]
			var names := steps.map(func(step: Array) -> String: return step[0])
			if names.slice(0, 5) != ["rings", "lines", "names", "distances", "post"]:
				return "it draws %s" % [names]
			var marks := steps.slice(5).map(func(step: Array) -> Dictionary: return step[3])
			return "" if marks == Array(entries) else "it draws the marks %s" % [marks])
		if problem != "":
			break
	OS.remove_logger(log)
	return problem if problem != "" or log.errors.is_empty() else "; ".join(log.errors)


func test_r7_side_of_the_hunters_number() -> String:
	var centre := Vector2(466, 310)
	for case in [[0, true], [180, true], [270, true], [359, true], [181, true],
			[1, false], [90, false], [179, false]]:
		var place := MapChart.point(case[0], 50, centre, 282)
		if MapCanvas.number_at_right(place, centre) != case[1]:
			return "wrong at bearing %d" % case[0]
	return "" if MapCanvas.number_at_right(centre, centre) else "wrong on the centre"


## The marks and the listening post come from MapShapes, and the places from MapChart.
func test_r7_the_chart_draws_through_map_shapes() -> String:
	var sources = load("res://tests/test_sources.gd").new()
	var code: String = sources._code_only(FileAccess.get_file_as_string("res://scripts/ui/map_canvas.gd"))
	if sources._matches("\\bMapShapes\\.draw_mark\\(self,", code).size() != 4:
		return "the shading, the post and the two forms of a mark are not drawn by MapShapes.draw_mark()"
	var own: Array = sources._matches("(?<!\\w)(?:sin|cos|deg_to_rad|draw_polyline|draw_colored_polygon)\\(", code)
	return "" if own.is_empty() else "it works out by itself: %s" % "; ".join(own)
