extends RefCounted
## The warm sectors on the galactic map: T42 to T51 of hub/specs/galactic_map.md, whose
## numbers these are, and T29 with and without them. Input goes through the root window.
## Texts and places are copied from the spec.

const Support := preload("res://tests/test_galactic_map_support.gd")
const MarksSupport := preload("res://tests/test_map_marks_support.gd")
const PointerTests := preload("res://tests/test_galactic_map_pointer.gd")
const Fixture := Support.Fixture
const ErrorLog := preload("res://tests/test_map_shapes.gd").ErrorLog

const SECTORS: Array[StringName] = [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]
const LINE_NE := "Sector NE · 2 live traces · next fades in 3 turns"
const LINE_E := "Sector E · 1 live trace · next fades in 4 turns"
const LINE_W := "Sector W · 3 live traces · next fades in 1 turn"

const MAP_SCRIPTS: Array[String] = [
	"res://scripts/sim/map_marks.gd", "res://scripts/ui/galactic_map.gd",
	"res://scripts/ui/map_canvas.gd", "res://scripts/ui/map_chart.gd",
	"res://scripts/ui/map_shapes.gd", "res://scripts/ui/map_sample.gd",
]


static func _warm(sector: StringName, count: int, turns_left: int) -> Dictionary:
	return {"sector": sector, "count": count, "turns_left": turns_left}


## The three warm sectors of T43.
static func _three() -> Array[Dictionary]:
	return [_warm(&"NE", 2, 3), _warm(&"E", 1, 4), _warm(&"W", 3, 1)]


## The traces of T46, for a state on turn 12.
static func _traces() -> Array[Dictionary]:
	return [
		{"sector": &"NE", "turn": 9}, {"sector": &"S", "turn": 7},
		{"sector": &"S", "turn": 8}, {"sector": &"NE", "turn": 11},
	]


func _with_open_map(entries: Array[Dictionary], warm_sectors: Array[Dictionary],
		body: Callable) -> String:
	var fixture := Fixture.new()
	fixture.map.open_with(entries, warm_sectors)
	await Support.frames()
	var problem: String = await body.call(fixture)
	fixture.free_all()
	return problem


## The line after a move of the pointer to a place given from the chart's centre.
func _line_at(f: Fixture, offset: Vector2) -> String:
	f.move_to(f.chart.get_global_rect().get_center() + offset)
	return f.line()


## A place near the centre in the middle of a sector, far from every mark used here.
func _inside(sector: StringName, length := 40.0) -> Vector2:
	var angle := deg_to_rad(SECTORS.find(sector) * 45)
	return (Vector2(sin(angle), -cos(angle)) * length).round()


# --- T29 ---

func test_t29_the_legend_does_not_depend_on_the_warm_sectors() -> String:
	var legends := []
	for warm_sectors: Array[Dictionary] in [[] as Array[Dictionary], _three()]:
		var f := Fixture.new()
		f.map.open_with([], warm_sectors)
		legends.append(Support.texts(f.find("Legend")))
		f.free_all()
	return "" if legends[0] == legends[1] and legends[0].size() == 11 else "they are %s" % [legends]


# --- T42 ---

func test_t42_the_line_of_a_warm_sector() -> String:
	for case in [
		[&"NE", 2, 3, "Sector NE · 2 live traces · next fades in 3 turns"],
		[&"NE", 2, 1, "Sector NE · 2 live traces · next fades in 1 turn"],
		[&"S", 1, 4, "Sector S · 1 live trace · next fades in 4 turns"],
		[&"S", 1, 1, "Sector S · 1 live trace · next fades in 1 turn"],
		[&"N", 12, 5, "Sector N · 12 live traces · next fades in 5 turns"],
	]:
		var line := GalacticMap.warm_text(_warm(case[0], case[1], case[2]))
		if line != case[3]:
			return "it is '%s', not '%s'" % [line, case[3]]
	return ""


# --- T43 ---

## Errors of Godot itself count here, as for a polygon that cannot be filled.
func test_t43_the_wedges_are_drawn_first() -> String:
	var log := ErrorLog.new()
	OS.add_logger(log)
	var entries := Support.entries()
	var problem := await _with_open_map(entries, _three(), func(f: Fixture) -> String:
		if f.chart.drawings.is_empty():
			return "nothing was drawn"
		var centre := Vector2(466, 310)
		var expected := []
		for warm in _three():
			expected.append(["warm", centre, 282.0, warm])
		for name in ["rings", "lines", "names", "distances"]:
			expected.append([name, centre, 282.0])
		expected.append(["post", centre])
		for entry in entries:
			expected.append(["mark", centre, 282.0, entry])
		return "" if f.chart.drawings[-1] == expected else "it draws %s" % [f.chart.drawings[-1]])
	OS.remove_logger(log)
	return problem if problem != "" or log.errors.is_empty() else "; ".join(log.errors)


# --- T44 ---

func test_t44_the_line_of_the_sector_under_the_pointer() -> String:
	return await _with_open_map(Support.entries(), _three(), func(f: Fixture) -> String:
		if f.line() != "":
			return "it opens with '%s'" % f.line()
		for case in [
			[Vector2(100, -30), LINE_E],
			# In N, which is cold.
			[Vector2(30, -200), ""],
			[Vector2(0, 0), ""],
			# On the listening post.
			[Vector2(3, 0), LINE_E],
			# On the rim, and just outside.
			[Vector2(282, 0), LINE_E],
			[Vector2(283, 0), ""],
			# Beyond the spec's list: a line before each place that has none, and the others.
			[_inside(&"NE"), LINE_NE],
			# On the names N and NE.
			[Vector2(0, -296), ""],
			[_inside(&"W"), LINE_W],
			[Vector2(209, -209), ""],
			[Vector2(100, -30), LINE_E],
		]:
			var line := _line_at(f, case[0])
			if line != case[1]:
				return "at %s it says '%s', not '%s'" % [case[0], line, case[1]]
		f.move_to(f.find("LegendPanel").get_global_rect().get_center())
		return "" if f.line() == "" else "on the legend it says '%s'" % f.line())


# --- T45 ---

func test_t45_a_mark_comes_before_its_sector() -> String:
	var entries := Support.entries()
	return await _with_open_map(entries, _three(), func(f: Fixture) -> String:
		var sent: Array[Array] = []
		f.chart.pointed.connect(func(entry: Dictionary, warm: Dictionary) -> void:
			sent.append([entry, warm]))
		for entry in entries:
			f.move_to(f.place_of(entry))
			if f.line() != GalacticMap.hover_text(entry):
				return "on %s it says '%s'" % [entry["kind"], f.line()]
			if sent[-1] != [entry, {}]:
				return "on %s it sends %s" % [entry["kind"], sent[-1]]
		var bar := f.place_of(entries[7])
		var hunter := f.place_of(entries[8])
		for case in [
			[bar + Vector2(0, 11), GalacticMap.hover_text(entries[7]), [entries[7], {}]],
			[bar + Vector2(0, 13), LINE_E, [{}, _three()[1]]],
			[hunter, GalacticMap.hover_text(entries[8]), [entries[8], {}]],
			[hunter + Vector2(20, 0), LINE_W, [{}, _three()[2]]],
		]:
			f.move_to(case[0])
			if f.line() != case[1] or sent[-1] != case[2]:
				return "at %s it says '%s' and sends %s" % [case[0], f.line(), sent[-1]]
		# Off the chart nothing is left of the sector.
		f.move_to(f.find("LegendPanel").get_global_rect().get_center())
		return "" if sent[-1] == [{}, {}] else "off the chart it sends %s" % [sent[-1]])


# --- T46 ---

func test_t46_open_reads_the_traces_once() -> String:
	var state := GameState.new()
	state.turn = 12
	state.sector_traces = _traces()
	var expected := {
		&"NE": "Sector NE · 2 live traces · next fades in 2 turns",
		&"S": "Sector S · 1 live trace · next fades in 1 turn",
		&"W": "",
	}
	var f := Fixture.new()
	f.map.open(state)
	await Support.frames()
	var problem := _lines_problem(f, expected)
	if problem == "":
		state.sector_traces.clear()
		problem = _lines_problem(f, expected)
		if problem != "":
			problem = "with the traces emptied while it is open, " + problem
	if problem == "":
		f.map.close()
		f.map.open(state)
		await Support.frames()
		problem = _cold_problem(f)
	f.free_all()
	return problem


## Whether each sector has its line on a free place.
func _lines_problem(f: Fixture, expected: Dictionary) -> String:
	for sector: StringName in expected:
		var line := _line_at(f, _inside(sector))
		if line != expected[sector]:
			return "in %s it says '%s', not '%s'" % [sector, line, expected[sector]]
	return ""


## The last drawing has no wedge, and no sector has a line.
func _cold_problem(f: Fixture) -> String:
	if f.drawn_rings().is_empty():
		return "nothing was drawn"
	if not f.last_steps("warm").is_empty():
		return "it draws %s" % [f.last_steps("warm")]
	var expected := {}
	for sector in SECTORS:
		expected[sector] = ""
	return _lines_problem(f, expected)


# --- T47 ---

func test_t47_all_eight_sectors_warm() -> String:
	var warm_sectors: Array[Dictionary] = []
	var expected := {}
	for i in SECTORS.size():
		warm_sectors.append(_warm(SECTORS[i], i + 1, 2))
		expected[SECTORS[i]] = "Sector %s · %d live %s · next fades in 2 turns" % [
				SECTORS[i], i + 1, "trace" if i == 0 else "traces"]
	return await _with_open_map(Support.entries(), warm_sectors, func(f: Fixture) -> String:
		var drawn := f.last_steps("warm").map(func(step: Array) -> Dictionary: return step[3])
		if drawn != Array(warm_sectors):
			return "it draws %s" % [drawn]
		var opacities := drawn.map(func(warm: Dictionary) -> float:
			var look := MapShapes.look(
					{"kind": MapShapes.WARM, "sector": warm["sector"], "count": warm["count"]}, 282)
			return snappedf(look["color"].a, 0.001))
		if opacities != [0.1, 0.16, 0.22, 0.28, 0.28, 0.28, 0.28, 0.28]:
			return "the opacities are %s" % [opacities]
		return _lines_problem(f, expected))


# --- T48 ---

func test_t48_a_new_run_is_cold() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var game := Game.new(rng)
	game.new_game()
	game.state.turn = 12
	game.state.sector_traces = _traces()
	var f := Fixture.new()
	f.map.open(game.state)
	await Support.frames()
	var problem := "" if f.last_steps("warm").size() == 2 else "the first run has no two wedges"
	f.map.close()
	if problem == "":
		game.new_game()
		# So that no mark is on a free place.
		game.state.current_signal = null
		f.map.open(game.state)
		await Support.frames()
		problem = _cold_problem(f)
	f.free_all()
	return problem


## The calls with one argument show no warm sector, also after an opening that had some.
func test_t48_without_the_second_argument() -> String:
	return await _with_open_map(Support.entries(), _three(), func(f: Fixture) -> String:
		if f.last_steps("warm").size() != 3:
			return "at first it draws %s" % [f.last_steps("warm")]
		f.map.close()
		f.map.open_with(Support.entries())
		await Support.frames()
		return _cold_problem(f))


# --- T49 ---

func test_t49_nothing_can_be_done_in_a_warm_sector() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var game := Game.new(rng)
	game.new_game()
	game.state = MarksSupport.new()._all_kinds()
	game.state.turn = 12
	game.state.sector_traces = _traces()
	game.state.add_log("An entry.")
	var before := game.state.snapshot()
	var traces_before := game.state.sector_traces.duplicate(true)
	var log_before := game.state.log_entries.duplicate(true)
	var generator_state := rng.state
	var f := Fixture.new()
	f.map.open(game.state)
	await Support.frames()
	var problem := await _click_in_ne(f)
	if problem == "":
		# Closes the map at its end.
		problem = await PointerTests.new()._click_everywhere(f, MapMarks.entries(game.state))
	f.free_all()
	if problem != "":
		return problem
	if game.state.snapshot() != before or game.state.log_entries != log_before \
			or game.state.sector_traces != traces_before:
		return "the state or its log has changed"
	return "" if rng.state == generator_state else "the generator was used"


func _click_in_ne(f: Fixture) -> String:
	var expected := "Sector NE · 2 live traces · next fades in 2 turns"
	var offset := _inside(&"NE", 20)
	if _line_at(f, offset) != expected:
		return "in NE it says '%s'" % f.line()
	for button in Support.BUTTONS:
		f.click(button, f.chart.get_global_rect().get_center() + offset)
		await Support.frames(1)
		if not f.map.visible or not f.closings.is_empty():
			return "a click with button %d closes it" % button
		if f.line() != expected or not f.close_button().has_focus():
			return "a click with button %d changes the line or the focus" % button
	return ""


# --- T50 ---

func test_t50_a_new_size_of_the_window() -> String:
	var place := Vector2(400, 100)
	return await _with_open_map(Support.entries(), _three(), func(f: Fixture) -> String:
		if _line_at(f, place) != "":
			return "at first there is the line '%s'" % f.line()
		var drawn := f.chart.drawings.size()
		f.root.size = Vector2i(Support.LARGE)
		await Support.frames(2)
		if f.chart.drawings.size() <= drawn:
			return "it was not drawn again"
		var expected := _three().map(func(warm: Dictionary) -> Array:
			return ["warm", Vector2(786, 490), 462.0, warm])
		if f.last_steps("warm") != expected:
			return "at the new size it draws %s" % [f.last_steps("warm")]
		return "" if _line_at(f, place) == LINE_E else "at the new size it says '%s'" % f.line())


# --- T51 ---

func test_t51_only_the_view_asks_for_the_warm_sectors() -> String:
	var sources = load("res://tests/test_sources.gd").new()
	for path in MAP_SCRIPTS:
		var code: String = sources._without_comments(FileAccess.get_file_as_string(path))
		if code == "":
			return "%s cannot be read" % path
		if not sources._matches("sector_traces|SECTOR_TRACE", code).is_empty():
			return "%s reads the traces" % path
		var expected := 1 if path.ends_with("/galactic_map.gd") else 0
		if sources._matches("SectorTraces", code).size() != expected \
				or sources._matches("\\bSectorTraces\\.warm_sectors\\(", code).size() != expected:
			return "%s does not name SectorTraces %d times, for warm_sectors" % [path, expected]
	return ""
