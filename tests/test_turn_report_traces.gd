extends RefCounted
## Tests of the line of the turn report about live traces: T20 to T27 of
## hub/specs/turn_report.md, whose numbers these are. All but T27 are played by the buttons
## of the play screen. The texts are literals copied from the spec, "−" is U+2212.

const PlayedTests := preload("res://tests/test_turn_report_in_play.gd")
const FactsTests := preload("res://tests/test_turn_facts.gd")
const TextTests := preload("res://tests/test_turn_report.gd")
const Fixture := PlayedTests.Fixture

const HIT := PlayedTests.HIT
const MISS := PlayedTests.MISS
const RISE := {"randf": [0.0, 0.3]}
const ANY_ROLL := {"randi": [1, 100], "in": [1, 100]}
const SALVAGE_60 := {"randi": [45, 75], "in": [60, 60]}
const QUIET_HIT := [FactsTests.NO_RISE, HIT, FactsTests.SALVAGE_40, FactsTests.NO_ANOMALY]

const TWO := ["NE10", "NE11"]
const HIT_THREAT := "Relativistic Strike hit: a threat was destroyed."
const HIT_HARMLESS := "Relativistic Strike hit: a harmless civilization."
const MISSED := "Relativistic Strike missed.\n"

## Their helpers play turns on the screen and compare the report.
var _played := PlayedTests.new()
var _facts := FactsTests.new()


# --- Helpers ---

## The warm signal: in NE, on turn 12.
func _warm(threat: bool) -> SignalData:
	var target := _facts._signal(threat)
	target.phase = &"BLUE_SHIFT"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.threat_level = 23
	return target


## Turn 12 with these traces, "NE10" being one in NE of turn 10, and then a further change.
func _start(state: GameState, traces: Array, change: Callable) -> void:
	state.turn = 12
	state.sector_traces.clear()
	for name: String in traces:
		var turn := name.lstrip("NESW")
		state.sector_traces.append(
				{"sector": StringName(name.trim_suffix(turn)), "turn": turn.to_int()})
	if change.is_valid():
		change.call(state)


## Plays a turn on the target by these buttons, of which only the last ends it, and compares
## the report and the two fields of the facts.
func _play(target: SignalData, traces: Array, draws: Array, buttons: Array, outcome: String,
		changes: String, trace_detection: int, change := Callable()) -> String:
	return await _played._on_screen(func(f: Fixture) -> String:
		if target.sector() != &"NE":
			return "the signal is in %s" % target.sector()
		var problem := _played._begin(f, target, draws, _start.bind(traces, change))
		for button: String in buttons.slice(0, -1):
			if problem == "":
				problem = _played._stay_in_turn(f, button)
		if problem == "":
			problem = _played._end_turn(f, buttons[-1], outcome, changes)
		if problem != "":
			return problem
		var facts := f.screen.game.turn_facts
		var got := [facts.trace_detection, facts.trace_sector]
		return "" if got == [trace_detection, &"NE" if trace_detection > 0 else &""] \
				else "the facts are %s" % [got])


func _strike(target: SignalData, traces: Array, draws: Array, changes: String,
		trace_detection: int, change := Callable()) -> String:
	return await _play(target, traces, draws, ["RelativisticStrike"],
			HIT_THREAT if target.is_threat else HIT_HARMLESS, changes, trace_detection, change)


func _add_two_broadcasting(state: GameState) -> void:
	_facts._add_world(state, true, &"ADVANCED")
	_facts._add_world(state, true, &"ADVANCED")


# --- By play ---

func test_t20_a_cold_sector() -> String:
	for traces: Array in [[], ["NE7", "S11"]]:
		var problem := await _strike(_warm(true), traces, QUIET_HIT,
				"Resources: −33 res\nLatent threats: −1", 0)
		if problem != "":
			return "%s: %s" % [traces, problem]
	return ""


func test_t21_one_live_trace() -> String:
	for traces: Array in [["NE11"], ["NE8"]]:
		var problem := await _strike(_warm(true), traces, QUIET_HIT, "Resources: −33 res\n"
				+ "Detection: +10%\nof which sector traces (NE): +10%\nLatent threats: −1", 10)
		if problem != "":
			return "%s: %s" % [traces, problem]
	return ""


func test_t22_two_live_traces_and_the_strikes_own() -> String:
	var problem := await _strike(_warm(true), TWO, [RISE] + QUIET_HIT.slice(1),
			"Resources: −33 res\nDetection: +30%\nof which sector traces (NE): +20%\n"
			+ "Latent threats: −1", 20)
	if problem != "":
		return "a threat: " + problem
	problem = await _strike(_warm(false), TWO,
			QUIET_HIT.slice(0, -1) + [FactsTests.NOT_SEEN, FactsTests.NO_ANOMALY],
			"Resources: −33 res\nDetection: +20%\nof which sector traces (NE): +20%", 20)
	return "" if problem == "" else "a harmless one: " + problem


## A suppressed strike has no detection roll.
func test_t23_a_suppressed_target() -> String:
	return await _strike(_warm(true), TWO, QUIET_HIT.slice(1),
			"Resources: −33 res\nLatent threats: −1", 0,
			func(state: GameState) -> void: state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED")


func test_t24_the_emergency_collapse_after_a_miss() -> String:
	var draws := [FactsTests.NO_RISE, MISS, FactsTests.DAMAGE, FactsTests.NO_RISE, ANY_ROLL,
			SALVAGE_60]
	var buttons := ["RelativisticStrike", "EmergencyCollapse"]
	var outcome := MISSED + "Emergency collapse hit: a threat was destroyed."
	var problem := await _play(_warm(true), TWO, draws + [FactsTests.NO_ANOMALY], buttons, outcome,
			"Resources: −413 res\nDetection: +40%\nof which sector traces (NE): +20%\n"
			+ "Latent threats: −1", 20)
	if problem != "":
		return "without known worlds: " + problem
	problem = await _play(_warm(true), TWO, draws + [FactsTests.AN_ANOMALY], buttons, outcome,
			"Resources: −413 res\nDetection: +42%\nof which sector traces (NE): +20%\n"
			+ "Latent threats: −1\nKnown worlds broadcasting: 2", 20, _add_two_broadcasting)
	return "" if problem == "" else "with a broadcast: " + problem


func test_t25_what_does_not_hit() -> String:
	var problem := await _play(_warm(true), TWO, [FactsTests.NO_RISE, MISS, {"randf": [0.0, 0.55]},
			FactsTests.NO_GROWTH, FactsTests.NO_ANOMALY], ["RelativisticStrike", "WaitItOut"],
			MISSED + "You held fire. The signal is unresolved.",
			"Resources: −73 res\nDetection: +32%\nLatent threats: +1", 0)
	if problem != "":
		return "T3: " + problem
	problem = await _play(_facts._hard(_warm(true)), TWO, [MISS, FactsTests.DAMAGE,
			{"randi": [1, 100], "in": [86, 100]}, FactsTests.NO_GROWTH, FactsTests.NO_ANOMALY],
			["RelativisticStrike", "EmergencyCollapse"],
			MISSED + "Emergency collapse missed. The target endures.",
			"Resources: −473 res\nDetection: +45%\nLatent threats: +1", 0)
	return "" if problem == "" else "T4: " + problem


func test_t26_the_part_and_the_whole() -> String:
	# Detection and stability before, and the change in detection.
	for case: Array in [[79.9, 80, 20], [49.9, 70, 21]]:
		var problem := await _strike(_warm(true), TWO, QUIET_HIT,
				"Resources: −33 res\nDetection: +%d%%\n" % case[2]
				+ "of which sector traces (NE): +20%\nLatent threats: −1", 20,
				func(state: GameState) -> void:
					state.detection = case[0]
					state.internal_stability = case[1])
		if problem != "":
			return "from %s: %s" % [case[0], problem]
	return ""


func test_t26_at_100_the_run_ends_without_a_report() -> String:
	for before: float in [80.0, 85.0]:
		var problem := await _played._on_screen(func(f: Fixture) -> String:
			var found := _played._begin(f, _warm(true), QUIET_HIT, _start.bind(TWO,
					func(state: GameState) -> void: state.detection = before))
			if found == "":
				found = f.press("RelativisticStrike")
			if found == "" and not (f.state.game_over and f.state.detection == 100.0):
				found = "detection is %s and the run is over: %s" % [
						f.state.detection, f.state.game_over]
			return found if found != "" else _played._check_none(f))
		if problem != "":
			return "from %s: %s" % [before, problem]
	return ""


# --- By hand ---

func test_t27_each_line_shows_its_own_value() -> String:
	# The part, detection before and after, and the changes.
	for case: Array in [
		[20, 95.0, 100.0, "Detection: +5%\nof which sector traces (NE): +20%"],
		[20, 100.0, 100.0, "of which sector traces (NE): +20%"],
		[0, 10.0, 20.0, "Detection: +10%"],
	]:
		var facts := TextTests.new()._plain_facts()
		facts.trace_detection = case[0]
		facts.trace_sector = &"NE"
		facts.detection_before = case[1]
		facts.detection_after = case[2]
		if TurnReportFormat.changes(facts) != case[3]:
			return "%s: '%s'" % [case, TurnReportFormat.changes(facts)]
	return ""
