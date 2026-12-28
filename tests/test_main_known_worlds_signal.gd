extends "res://tests/test_main_known_worlds_support.gd"
## A returning world on the play screen, in the readout, on the buttons and in the log:
## T91 to T95 of hub/specs/main_screen.md.

const SignalTests := preload("res://tests/test_signal_view.gd")

const BANNER := "TRACK CLASS: HOSTILE INTERCEPT — respond immediately"
const SEED_LIMIT := 10000


# --- The readout ---

func test_t91_line_of_a_returning_world() -> String:
	for stage: StringName in STAGE_NAMES:
		for blocks: bool in [false, true]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				f.state.turn = 14
				_put_returning(f.state, stage)
				if blocks:
					f.state.analyzer_verified = true
					f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
				f.screen.redraw()
				var raw := f.text("Readout")
				var line := "[b]Known world:[/b] KW-01 · first logged turn 6 · stage: %s" % STAGE_NAMES[stage]
				var title := f.screen.signal_title
				if title.text != "Signal Analysis" or title.has_theme_color_override(&"font_color"):
					return "the title is '%s', or has a color" % title.text
				f.state.current_signal.known_world = 0
				f.screen.redraw()
				var plain := f.text("Readout")
				if plain.count("──") != (6 if blocks else 0) or not plain.begins_with("[b]Archive status:[/b]"):
					return "as a new signal it says '%s'" % plain
				return "" if raw == line + "\n" + plain else "the readout is '%s'" % raw)
			if problem != "":
				return "%s, blocks %s: %s" % [stage, blocks, problem]
	return ""


## The rest of T91: what may stand in its place.
func test_t91_no_such_line_for_anything_else() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.turn = 14
		var cases := {
			"a plain signal": _play._put_plain_signal.bind(f.state),
			"a Hunter": _play._put_hunter.bind(f.state),
		}
		for case: String in cases:
			cases[case].call()
			f.state.known_worlds.clear()
			f.screen.redraw()
			var expected := f.text("Readout")
			_add_seen(f.state, 6, 14, &"DEVELOPING")
			f.screen.redraw()
			var text := f.screen.readout.get_parsed_text()
			if f.text("Readout") != expected or text.contains("Known world") or text.contains("KW-"):
				return "%s: the readout is '%s'" % [case, text]
			var start := BANNER + "\n" if case == "a Hunter" else "Archive status: "
			if not text.begins_with(start):
				return "%s: it begins otherwise: '%s'" % [case, text]
			var problem := _panel_problem(f, ["KW-01 · turn 6 · returned turn 14, developing"])
			if problem != "":
				return "%s: %s" % [case, problem]
		f.state.hunter_active = false
		f.state.hunter_signal = null
		for case: Array in SignalTests.ANOMALIES:
			var anomaly := SignalTests.new()._anomaly(case[0], case[1])
			f.state.current_signal = anomaly
			f.state.active_event = anomaly
			f.state.current_estimate = &"EVENT"
			f.screen.redraw()
			if f.screen.readout.get_parsed_text() != case[2]:
				return "%s: the readout is '%s'" % [case[0], f.screen.readout.get_parsed_text()]
		return "")


func test_t92_longest_line_fits() -> String:
	# How many lines the first one takes, by the size of the window.
	for case: Array in [[Vector2(1280, 720), 2], [Vector2(1920, 1080), 1]]:
		for special: bool in [true, false]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				f.window.size = case[0]
				f.state.turn = 130
				if special:
					Research.reveal_ghost_project(f.state)
				_add_many(f.state, 99)
				_put_returning(f.state, &"DEVELOPING", 123)
				f.screen.redraw()
				await _frames()
				var readout := f.screen.readout
				var bar := _bar(readout)
				var line := "Known world: KW-100 · first logged turn 123 · stage: developing"
				if readout.get_parsed_text().get_slice("\n", 0) != line:
					return "the first line is '%s'" % readout.get_parsed_text().get_slice("\n", 0)
				if readout.get_character_line(line.length() - 1) + 1 != case[1] \
						or readout.get_character_line(line.length() + 1) != case[1]:
					return "the first line takes %d lines" % (readout.get_character_line(line.length() - 1) + 1)
				if bar.value != 0 or bar.max_value > bar.page:
					return "the readout can be scrolled, and is at %s" % bar.value
				return "" if _whole_lines(readout) == readout.get_line_count() \
						else "only %d of %d lines are whole" % [_whole_lines(readout), readout.get_line_count()])
			if problem != "":
				return "%s, Special Projects %s: %s" % [case[0], special, problem]
	return ""


# --- The buttons ---

func test_t93_costs_of_a_returning_world() -> String:
	var table := {
		&"EMERGING": ["102.0, 80", "60.0, 60", "80.0, 90", "400.0, 100"],
		&"DEVELOPING": ["102.0, 80", "60.0, 60", "100.0, 90", "500.0, 100"],
		&"ADVANCED": ["102.0, 50", "60.0, 30", "100.0, 60", "500.0, 70"],
	}
	var weapons := ["QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]
	for stage: StringName in table:
		var problem := await _on_plain(func(f: Fixture) -> String:
			_put_returning(f.state, stage)
			f.screen.redraw()
			for i in weapons.size():
				var values: PackedStringArray = table[stage][i].split(", ")
				var expected := "Cost: %s resources\nEffectiveness: %s%%" % [values[0], values[1]]
				if f.text(weapons[i] + "Detail") != expected or not f.can_press(weapons[i]):
					return "%s says '%s'" % [weapons[i], f.text(weapons[i] + "Detail")]
			return "")
		if problem != "":
			return "%s: %s" % [stage, problem]
	return await _on_plain(func(f: Fixture) -> String:
		_put_returning(f.state, &"DEVELOPING")
		for case: Array in [[100.0, "RelativisticStrike", true], [99.9, "RelativisticStrike", false],
				[500.0, "DimensionalCollapse", true], [499.9, "DimensionalCollapse", false]]:
			f.state.resources = case[0]
			f.screen.redraw()
			if f.can_press(case[1]) != case[2]:
				return "with %s resources %s can be pressed: %s" % [case[0], case[1], not case[2]]
		f.state.failure_choice_pending = true
		f.state.failed_weapon = &"RELATIVISTIC_STRIKE"
		for resources: float in [500.0, 499.9]:
			f.state.resources = resources
			f.screen.redraw()
			if f.text("EmergencyCollapseDetail").get_slice("\n", 0) != "Cost: 500.0 resources":
				return "the emergency collapse says '%s'" % f.text("EmergencyCollapseDetail")
			if f.can_press("EmergencyCollapse") != (resources == 500.0) or not f.can_press("WaitItOut"):
				return "with %s resources the wrong choices can be pressed" % resources
			# Edge case 41.
			if not f.screen.readout.get_parsed_text().begins_with("Known world: KW-01 "):
				return "the line is gone while the choice is pending"
		return "")


# --- By play ---

## The state for T59 to T61, but with no Hunter and this on the scope.
func _put_run(state: GameState, detection: float, target: SignalData) -> void:
	_analyzer._put_hunted_run(state, 0, 0, detection)
	state.hunter_active = false
	state.hunter_signal = null
	_play._put_plain_signal(state)
	state.current_signal = target


## The first seed with which the action leaves a run that is wanted, or -1. `set_up` and
## `action` get a game without a scene, `wanted` its state.
func _seed_for(set_up: Callable, action: Callable, wanted: Callable) -> int:
	for candidate in range(1, SEED_LIMIT + 1):
		var game := Game.new(_play._rng(1))
		set_up.call(game)
		game.rng.seed = candidate
		action.call(game)
		if wanted.call(game.state):
			return candidate
	return -1


## Presses the button with the generator at this seed.
func _press_with(f: Fixture, button: String, candidate: int) -> String:
	if candidate == -1:
		return "no seed was found for %s" % button
	f.screen.generator.seed = candidate
	return f.press(button)


## The spared world has developed, so it is due, and something natural is on the scope.
func _make_due(state: GameState) -> void:
	state.known_worlds[0].stage = &"DEVELOPING"
	state.current_signal = _natural()


func test_t94_spared_returned_and_destroyed_by_play() -> String:
	var start := func(game: Game) -> void: _put_run(game.state, 0.0, _threat())
	var wait := func(game: Game) -> void: game.take_no_action()
	var first := _seed_for(start, wait, func(state: GameState) -> bool:
		var target := state.current_signal
		return not (target.is_event or target.is_hunter or target.known_world > 0 or state.game_over))
	var spared := func(game: Game) -> void:
		start.call(game)
		game.rng.seed = first
		game.take_no_action()
		_make_due(game.state)
	var second := _seed_for(spared, wait, func(state: GameState) -> bool:
		return state.current_signal.known_world == 1 and state.known_worlds[0].stage == &"DEVELOPING")
	var returned := func(game: Game) -> void:
		spared.call(game)
		game.rng.seed = second
		game.take_no_action()
	var third := _seed_for(returned,
			func(game: Game) -> void: game.use_weapon(&"RELATIVISTIC_STRIKE"),
			func(state: GameState) -> bool: return state.known_worlds[0].destroyed_turn > 0)

	return await _on_plain(func(f: Fixture) -> String:
		start.call(f.screen.game)
		f.screen.redraw()
		var problem := _panel_problem(f, [NO_WORLDS])
		if problem == "":
			problem = _press_with(f, "DoNothing", first)
		if problem == "" and f.text("TurnLabel") != "Turn: 13":
			problem = f.text("TurnLabel")
		if problem == "":
			problem = _panel_problem(f, ["KW-01 · turn 12 · quiet"])
		if problem != "":
			return "(a) " + problem

		_make_due(f.state)
		f.screen.redraw()
		problem = _press_with(f, "DoNothing", second)
		if problem == "" and f.text("TurnLabel") != "Turn: 14":
			problem = f.text("TurnLabel")
		if problem == "":
			problem = _panel_problem(f, ["KW-01 · turn 12 · returned turn 14, developing"])
		var line := f.screen.readout.get_parsed_text().get_slice("\n", 0)
		if problem == "" and line != "Known world: KW-01 · first logged turn 12 · stage: developing":
			problem = "the readout begins with '%s'" % line
		# LATER ORDER: the turn becomes a heading over the lines of the log.
		if problem == "" and f.log_lines().count("Turn 14: Known world KW-01 has returned to the scope.") != 1:
			problem = "the log is %s" % [f.log_lines()]
		if problem != "":
			return "(b) " + problem

		problem = _press_with(f, "RelativisticStrike", third)
		if problem == "" and f.text("TurnLabel") != "Turn: 15":
			problem = f.text("TurnLabel")
		if problem == "":
			problem = _panel_problem(f, ["KW-01 · turn 12 · destroyed turn 14"])
		if problem == "" and f.screen.readout.get_parsed_text().contains("Known world"):
			problem = "the readout still names the world"
		return "" if problem == "" else "(c) " + problem)


func test_t95_a_broadcast() -> String:
	var start := func(game: Game) -> void:
		_put_run(game.state, 20.0, _natural())
		_add_seen(game.state, 6, 6, &"EMERGING", &"ADVANCED")
	var found := _seed_for(start, func(game: Game) -> void: game.take_no_action(),
			func(state: GameState) -> bool: return state.known_worlds[0].last_seen_turn == 6)
	return await _on_plain(func(f: Fixture) -> String:
		start.call(f.screen.game)
		f.screen.redraw()
		var list := f.text("KnownWorldsText")
		var problem := _panel_problem(f, ["KW-01 · turn 6 · quiet"])
		if problem == "":
			problem = _press_with(f, "DoNothing", found)
		if problem != "":
			return problem
		if f.text("DetectionMeter/ValueLabel") != "21%":
			return "detection is %s" % f.text("DetectionMeter/ValueLabel")
		var lines := Array(f.log_lines()).filter(func(line: String) -> bool:
			return line.begins_with("Turn 13: "))
		if lines.is_empty() \
				or lines[0] != "Turn 13: Known worlds broadcasting: 1. Detection increased by 1.":
			return "the lines of turn 13 are %s" % [lines]
		if f.text("KnownWorldsText") != list:
			return "the panel now says '%s'" % f.text("KnownWorldsText")
		if f.text("LogText").to_lower().count("broadcast") != 1:
			return "the log speaks of broadcasting more than once"
		for item: Array in _analyzer._all_texts(f):
			# One of the analyzer's answers is called Broadcast, after a modulation.
			var node := String(item[0]).get_file()
			if node != "LogText" and node != "BROADCAST" and item[2].to_lower().contains("broadcast"):
				return "%s of %s is '%s'" % [item[1], item[0], item[2]]
		return "")
