extends "res://tests/test_main_known_worlds_support.gd"
## Live traces in the sector line of the readout, and the log line of a strike that paid for
## them: T126 to T130 and T132 of hub/specs/main_screen.md (R1, R4, R10). T131, the place it
## takes, is in test_main_sector_fit.gd. Texts and numbers are literals copied from the spec.

const SignalTests := preload("res://tests/test_signal_view.gd")
const SourceTests := preload("res://tests/test_sources.gd")

const SECTOR_NAMES := [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]
const TWO := ["NW10", "NW11"]
const TWO_LINE := "NW · 2 live traces (+20 detection on a hit)"
const TRACED := "Strike traced: sector NW was still warm. Detection +20."

const NO_RISE := {"randf": [0.3, 1.0]}
const STRIKE_HIT := {"randi": [1, 100], "in": [1, 90]}
const RECON_MISS := {"randi": [1, 100], "in": [91, 100]}
const ANY_ROLL := {"randi": [1, 100], "in": [1, 100]}

## T132.
const FILES := ["main_screen.gd", "play_screen.gd", "signal_view.gd", "readout_format.gd"]
const NAMES := "\\b(?:sector_traces|SECTOR_TRACE\\w*|warm_sectors)\\b"
const RULE := "\\bSectorTraces\\b"


# --- Helpers ---

## "NW10" is a trace in NW of turn 10.
func _set_traces(state: GameState, names: Array) -> void:
	state.sector_traces.clear()
	for name: String in names:
		var turn := name.lstrip("NESW")
		state.sector_traces.append(
				{"sector": StringName(name.trim_suffix(turn)), "turn": turn.to_int()})


## Turn 12, the plain signal in NW, and these traces.
func _put(f: Fixture, traces: Array) -> void:
	f.state.turn = 12
	_play._put_plain_signal(f.state)
	f.state.current_signal.threat_level = 57
	_set_traces(f.state, traces)
	f.screen.redraw()


## "" if the raw text has this sector line once, directly after the range.
func _line_problem(f: Fixture, wanted: String) -> String:
	var raw := f.text("Readout")
	var lines := raw.split("\n")
	var place := lines.find("[b]Sector:[/b] " + wanted)
	if place < 1 or raw.count("Sector:") != 1:
		return "the line '%s' is not there once: '%s'" % [wanted, raw]
	if not lines[place - 1].begins_with("[b]Range estimate:[/b] "):
		return "the line before it is '%s'" % lines[place - 1]
	return ""


func _seed(f: Fixture, draws: Array) -> String:
	var found := Helpers.seed_for(draws)
	f.screen.generator.seed = found
	return "" if found != -1 else "no seed fits"


# --- The line ---

func test_t126_the_count_and_the_amount() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var others := PackedStringArray()
		for case: Array in [
			[[], "NW"],
			[["NW11"], "NW · 1 live trace (+10 detection on a hit)"],
			[TWO, TWO_LINE],
			[["NW9", "NW10", "NW11"], "NW · 3 live traces (+30 detection on a hit)"],
			[["NW8", "NW9", "NW10", "NW11"], "NW · 4 live traces (+40 detection on a hit)"],
			[["NW7", "NE11"], "NW"],
		]:
			_put(f, case[0])
			var problem := _line_problem(f, case[1])
			if problem != "":
				return "%s: %s" % [case[0], problem]
			var lines := f.text("Readout").split("\n")
			lines.remove_at(5)
			if others.is_empty():
				others = lines
			if lines.size() != 7 or lines != others:
				return "%s: the other lines are %s" % [case[0], lines]
		return "")


func test_t127_a_spy_and_a_probe() -> String:
	for case: Array in [
		["QuantumSpy", PlayTests.HIT, &"SUCCEEDED", "NW · 2 live traces (+0 detection on a hit)"],
		["QuantumSpy", RECON_MISS, &"FAILED", TWO_LINE],
		["StealthProbe", PlayTests.HIT, &"SUCCEEDED", TWO_LINE],
		["StealthProbe", RECON_MISS, &"FAILED", TWO_LINE],
	]:
		var problem: String = await _analyzer._on_plain(func(f: Fixture) -> String:
			_put(f, TWO)
			var traces := f.state.sector_traces.duplicate(true)
			var found := _line_problem(f, TWO_LINE)
			if found == "":
				found = _seed(f, [case[1]])
			if found != "":
				return "before the press: " + found
			var redraws: int = f.screen.redraws
			found = f.press(case[0])
			if found != "":
				return found
			var weapon := &"QUANTUM_SPY" if case[0] == "QuantumSpy" else &"STEALTH_PROBE"
			if f.state.recon_states[weapon] != case[2]:
				return "it is %s" % f.state.recon_states[weapon]
			if f.screen.redraws != redraws + 1:
				return "it redrew %d times" % (f.screen.redraws - redraws)
			if f.state.sector_traces != traces:
				return "the traces are %s" % [f.state.sector_traces]
			var suppressed := f.screen.readout.get_parsed_text().ends_with(
					"\nTech suppression: target suppressed — strikes on this signal add no detection")
			if suppressed != (case[3] != TWO_LINE):
				return "the suppression line is there: %s" % suppressed
			return _line_problem(f, case[3]), true)
		if problem != "":
			return "%s, %s: %s" % [case[0], case[2], problem]
	return ""


func test_t127_a_hive_mind() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_put(f, TWO)
		f.state.current_signal.traits.append(&"HIVE_MIND")
		f.state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED"
		f.screen.redraw()
		if not f.text("Readout").contains("QUANTUM SPY INTEL"):
			return "the spy's block is not shown"
		return _line_problem(f, TWO_LINE))


func test_t128_who_has_the_line() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.turn = 14
		_put_returning(f.state, &"DEVELOPING")
		f.state.current_signal.threat_level = 30
		f.state.known_worlds[0].signal_data.threat_level = 30
		_set_traces(f.state, ["NE12"])
		f.screen.redraw()
		var problem := _line_problem(f, "NE · 1 live trace (+10 detection on a hit)")
		if problem != "":
			return "(a) " + problem

		_play._put_hunter(f.state)
		f.state.current_signal.source = &"GAS_GIANT"
		f.state.current_signal.signal_type = &"SIMPLE"
		f.state.current_signal.threat_level = 20
		_set_traces(f.state, ["S12", "S13"])
		f.screen.redraw()
		problem = _line_problem(f, "S")
		if problem == "" and f.text("Readout").contains("live trace"):
			problem = "it names traces: '%s'" % f.text("Readout")
		if problem != "":
			return "(b) " + problem

		f.state.hunter_active = false
		f.state.hunter_signal = null
		_set_traces(f.state, SECTOR_NAMES.map(func(sector: StringName) -> String:
			return "%s13" % sector))
		for case: Array in SignalTests.ANOMALIES:
			var anomaly := SignalTests.new()._anomaly(case[0], case[1])
			f.state.current_signal = anomaly
			f.state.active_event = anomaly
			f.state.current_estimate = &"EVENT"
			f.screen.redraw()
			var raw := f.text("Readout")
			if f.screen.readout.get_parsed_text() != case[2] or raw.contains("Sector:") \
					or raw.contains("live trace"):
				return "(c) %s %d: '%s'" % [case[0], case[1], raw]
		return "")


# --- T129 and T130: strikes ---

## T129 up to the hit of the emergency collapse.
func _miss_and_hit(f: Fixture) -> String:
	_put(f, TWO)
	var problem := _seed(f, [NO_RISE, PlayTests.STRIKE_MISS, PlayTests.DAMAGE_10, NO_RISE, ANY_ROLL])
	if problem == "":
		problem = f.press("RelativisticStrike")
	if problem == "" and not (f.can_press("EmergencyCollapse") and f.can_press("WaitItOut")):
		problem = "the choice is not shown"
	if problem == "":
		problem = _line_problem(f, TWO_LINE)
	if problem != "":
		return "after the miss: " + problem
	problem = f.press("EmergencyCollapse")
	if problem == "" and f.state.turn != 13:
		problem = "the turn is %d" % f.state.turn
	return "" if problem == "" else "after the hit: " + problem


func test_t129_a_miss_and_then_a_hit() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := _miss_and_hit(f)
		if problem != "":
			return problem
		# The same signal again, whatever the new turn brought.
		_play._put_plain_signal(f.state)
		f.state.current_signal.threat_level = 57
		f.state.hunter_active = false
		f.state.hunter_signal = null
		f.screen.redraw()
		return _line_problem(f, "NW · 3 live traces (+30 detection on a hit)"))


func test_t130_the_line_in_the_log() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := _miss_and_hit(f)
		if problem != "":
			return problem
		var lines := f.log_under(12)
		if f.log_lines().count(TRACED) != 1 or lines.is_empty() or lines[-1] != TRACED:
			return "the log is %s" % [f.log_lines()]
		return "")


func test_t130_no_line_in_the_log() -> String:
	for case: Array in [[[], false, [NO_RISE, STRIKE_HIT]], [TWO, true, [STRIKE_HIT]]]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			_put(f, case[0])
			if case[1]:
				f.state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED"
				f.screen.redraw()
			var found := _seed(f, case[2])
			if found == "":
				found = f.press("RelativisticStrike")
			if found == "" and (f.state.turn != 13 or f.log_under(12).is_empty()):
				found = "the strike did not hit"
			if found == "" and f.screen.log_text.text.contains("Strike traced"):
				found = "the log is %s" % [f.log_lines()]
			return found)
		if problem != "":
			return "traces %s: %s" % [case[0], problem]
	return ""


# --- T132: the source ---

## What a text holds of this pattern. Strings count, comments do not.
func _named(pattern: String, text: String) -> Array[String]:
	var sources := SourceTests.new()
	return sources._matches(pattern, sources._without_comments(text))


func test_t132_the_screen_only_asks_the_rule() -> String:
	for file: String in FILES:
		var text := FileAccess.get_file_as_string("res://scripts/ui/" + file)
		if text == "":
			return "%s cannot be read" % file
		var found := _named(NAMES, text)
		if not found.is_empty():
			return "%s: %s" % [file, "; ".join(found)]
		if _named(RULE, text).is_empty() == (file == "signal_view.gd"):
			return "%s names SectorTraces: %s" % [file, _named(RULE, text)]
	return ""


func test_t132_the_check_finds_violations() -> String:
	for bad in ["state.sector_traces", "state.get(\"sector_traces\")", "Balance.SECTOR_TRACE_TURNS",
			"Balance.SECTOR_TRACE_DETECTION", "SectorTraces.warm_sectors(state)"]:
		if _named(NAMES, "\tvar a = %s\n" % bad).size() != 1:
			return "it does not find %s" % bad
	return "" if _named(NAMES, "\t# sector_traces\n\t_trace_values(state)\n").is_empty() \
			else "it finds what is allowed"
