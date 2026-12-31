extends RefCounted
## Tests of the two texts of the turn report: T1 to T11, T19 and T28 of
## hub/specs/turn_report.md, whose numbers these are. No scene is opened here; the panel is in
## test_turn_report_panel.gd, and T20 to T27 in test_turn_report_traces.gd. The texts are literals copied from the spec, "−" is U+2212.

const FactsTests := preload("res://tests/test_turn_facts.gd")

const REL := &"RELATIVISTIC_STRIKE"
const DIM := &"DIMENSIONAL_COLLAPSE"
const EMERGENCY := &"EMERGENCY_COLLAPSE"

const NOTHING_ESCALATES := {"randf": [0.45, 1.0]}

## Every row of R2: the result, the weapon, the designation, the text.
const ROWS := [
	[&"HIT_THREAT", REL, "", "Relativistic Strike hit: a threat was destroyed."],
	[&"HIT_THREAT", DIM, "", "Dimensional Collapse hit: a threat was destroyed."],
	[&"HIT_THREAT", EMERGENCY, "", "Emergency collapse hit: a threat was destroyed."],
	[&"HIT_HARMLESS", REL, "", "Relativistic Strike hit: a harmless civilization."],
	[&"HIT_HARMLESS", DIM, "", "Dimensional Collapse hit: a harmless civilization."],
	[&"HIT_HARMLESS", EMERGENCY, "", "Emergency collapse hit: a harmless civilization."],
	[&"HIT_NATURAL", REL, "", "Relativistic Strike hit: likely a natural source."],
	[&"HIT_NATURAL", DIM, "", "Dimensional Collapse hit: likely a natural source."],
	[&"HIT_NATURAL", EMERGENCY, "", "Emergency collapse hit: likely a natural source."],
	[&"HIT_HUNTER", REL, "", "Relativistic Strike hit: the Hunter is destroyed."],
	[&"HIT_HUNTER", DIM, "", "Dimensional Collapse hit: the Hunter is destroyed."],
	[&"HIT_HUNTER", EMERGENCY, "", "Emergency collapse hit: the Hunter is destroyed."],
	[&"COLLAPSE_MISSED", EMERGENCY, "", "Emergency collapse missed. The target endures."],
	[&"WAITED", &"", "", "You held fire. The signal is unresolved."],
	[&"NO_ACTION", &"", "", "No action taken."],
	[&"NO_ACTION_RETURNED", &"", "KW-01", "No action taken. KW-01 was left alone again."],
	[&"NO_ACTION_HUNTER", &"", "", "No action taken. A Hunter cannot be ignored."],
	[&"GHOST_INVESTIGATED", &"", "", "Ghost Signal: debris salvaged, project revealed."],
	[&"GHOST_IGNORED", &"", "", "Ghost Signal dismissed."],
	[&"PROBE_ATTACKED", &"", "", "Spy Probe destroyed."],
	[&"PROBE_IGNORED", &"", "", "Spy Probe ignored. Nothing came of it."],
	[&"PROBE_CONTACTED", &"", "", "Spy Probe contacted. It vanished, no answer."],
	[&"TOMB_DESTROYED", &"", "", "Tomb World destroyed."],
	[&"TOMB_DISASTER", &"", "", "Tomb World destroyed. Your home is unstable."],
	[&"TOMB_IGNORED", &"", "", "Tomb World left undisturbed."],
	[&"TELEPORTED", &"", "", "Emergency Teleport: the Hunter lost your trail."],
]

## The line before it, by the weapon that missed.
const MISSED_LINES := {
	&"": "", REL: "Relativistic Strike missed.\n", DIM: "Dimensional Collapse missed.\n",
}

## Its helpers make games whose rolls are fixed.
var _facts := FactsTests.new()


# --- Helpers ---

## Compares both texts. Returns "" or what differs.
func _check(facts: TurnFacts, outcome: String, changes: String) -> String:
	if facts == null:
		return "turn_facts is null"
	if TurnReportFormat.outcome(facts) != outcome:
		return "the outcome is '%s', not '%s'" % [TurnReportFormat.outcome(facts), outcome]
	if TurnReportFormat.changes(facts) != changes:
		return "the changes are '%s', not '%s'" % [TurnReportFormat.changes(facts), changes]
	return ""


## Facts of a turn without an action, by hand, in which nothing changed.
func _plain_facts() -> TurnFacts:
	var facts := TurnFacts.new()
	facts.result = &"NO_ACTION"
	facts.resources_before = 850.0
	facts.resources_after = 850.0
	facts.threats_before = 10
	facts.threats_after = 10
	return facts


func _resources(before: float, after: float) -> TurnFacts:
	var facts := _plain_facts()
	facts.resources_before = before
	facts.resources_after = after
	return facts


## The number that the header shows, in tenths, by moving the point in its text.
func _header_tenths(value: float) -> int:
	var parts := NumberFormat.text(value).split(".")
	return (parts[0] + (parts[1] if parts.size() == 2 else "0")).to_int()


## The line for resources that follows from the two texts of the header.
func _resources_line(before: float, after: float) -> String:
	var tenths := _header_tenths(after) - _header_tenths(before)
	if tenths == 0:
		return ""
	var size := absi(tenths)
	return "Resources: %s%d%s res" % ["+" if tenths > 0 else "−", size / 10,
			"" if size % 10 == 0 else ".%d" % (size % 10)]


# --- Texts of turns that were played ---

func test_t1_a_strike_hits_a_threat() -> String:
	var game := _facts._game(_facts._signal(true), [_facts.NO_RISE, _facts._hit_roll(1, 90),
			_facts.SALVAGE_40, _facts.NO_ANOMALY])
	game.use_weapon(REL)
	return _check(game.turn_facts, "Relativistic Strike hit: a threat was destroyed.",
			"Resources: −33 res\nLatent threats: −1")


func test_t2_a_strike_hits_a_harmless_civilization() -> String:
	var game := _facts._game(_facts._signal(false), [_facts.NO_RISE, _facts._hit_roll(1, 90),
			_facts.SALVAGE_40, _facts.NOT_SEEN, _facts.NO_ANOMALY])
	game.use_weapon(REL)
	return _check(game.turn_facts, "Relativistic Strike hit: a harmless civilization.",
			"Resources: −33 res")


func test_t28_a_harmless_hit_seen_and_not_seen() -> String:
	for case: Array in [
		["seen", _facts.WAS_SEEN, "Resources: −33 res\nLatent threats: +1"],
		["not seen", _facts.NOT_SEEN, "Resources: −33 res"],
	]:
		var game := _facts._game(_facts._signal(false), [_facts.NO_RISE, _facts._hit_roll(1, 90),
				_facts.SALVAGE_40, case[1], _facts.NO_ANOMALY])
		game.use_weapon(REL)
		var problem := _check(game.turn_facts, "Relativistic Strike hit: a harmless civilization.",
				case[2])
		if problem != "":
			return "%s: %s" % [case[0], problem]
	return ""


func test_t3_a_miss_and_then_waiting() -> String:
	var game := _facts._game(_facts._signal(true), [_facts.NO_RISE, _facts._hit_roll(91, 100),
			{"randf": [0.0, 0.55]}, _facts.NO_GROWTH, _facts.NO_ANOMALY])
	game.use_weapon(REL)
	if game.turn_facts != null:
		return "there is a report after the miss"
	game.choose_after_failure(&"WAIT_IT_OUT")
	return _check(game.turn_facts,
			"Relativistic Strike missed.\nYou held fire. The signal is unresolved.",
			"Resources: −73 res\nDetection: +32%\nLatent threats: +1")


func test_t4_a_miss_and_an_emergency_collapse_that_misses() -> String:
	var game := _facts._game(_facts._hard(_facts._signal(true)), [_facts._hit_roll(91, 100),
			_facts.DAMAGE, _facts._hit_roll(86, 100), _facts.NO_GROWTH, _facts.NO_ANOMALY])
	game.use_weapon(REL)
	if game.turn_facts != null:
		return "there is a report after the miss"
	game.choose_after_failure(EMERGENCY)
	return _check(game.turn_facts,
			"Relativistic Strike missed.\nEmergency collapse missed. The target endures.",
			"Resources: −473 res\nDetection: +45%\nLatent threats: +1")


## By hand, each also after a miss of either strike.
func test_t5_every_row() -> String:
	var seen := {}
	for row: Array in ROWS:
		for missed: StringName in MISSED_LINES:
			var facts := _plain_facts()
			facts.result = row[0]
			facts.weapon = row[1]
			facts.designation = row[2]
			facts.missed_weapon = missed
			var problem := _check(facts, MISSED_LINES[missed] + row[3], "")
			if problem != "":
				return "%s by '%s' after '%s': %s" % [row[0], row[1], missed, problem]
		seen[row[0]] = true
	for id in Ids.TURN_RESULTS:
		if not seen.has(id):
			return "%s was not tried" % id
	return "" if seen.size() == Ids.TURN_RESULTS.size() else "tried were %s" % [seen.keys()]


## The same rows by play: each action on each target, as test_turn_facts.gd has them.
func test_t5_every_row_by_play() -> String:
	var texts := {}
	for row: Array in ROWS:
		texts[[row[0], row[1], row[2]]] = row[3]
	var tried := {}
	for case: Array in _facts._rows():
		var game := _facts._game(case[1].call(), case[2], case[3])
		game.callv(case[0][0], case[0].slice(1))
		if game.turn_facts == null:
			return "%s, expecting %s: turn_facts is null" % [case[0], case[4]]
		var key := [case[4], case[5], case[7]]
		if not texts.has(key):
			return "no text is known for %s" % [key]
		var expected: String = MISSED_LINES[case[6]] + texts[key]
		if TurnReportFormat.outcome(game.turn_facts) != expected:
			return "%s: '%s', not '%s'" % [case[0], TurnReportFormat.outcome(game.turn_facts), expected]
		tried[key] = true
	return "" if tried.size() == ROWS.size() else "%d of %d rows were tried" % [tried.size(), ROWS.size()]


func test_t6_a_spared_signal_is_not_told() -> String:
	const QUIET := "Resources: +7 res"
	# A threat makes a second roll for a rise if the first brings none, and may then grow. A
	# harmless civilization makes no roll of its own.
	# One seed for both: the threat's first roll brings the rise.
	var low := [_facts.LOW_WITHOUT_ANOMALY, _facts.NO_GROWTH, _facts.NO_ANOMALY]
	var without_a_rise := []
	for case: Array in [
		["no rise, a threat", true, [NOTHING_ESCALATES, NOTHING_ESCALATES, _facts.NO_GROWTH,
				_facts.NO_ANOMALY], QUIET],
		["no rise, harmless", false, [_facts.NO_ANOMALY], QUIET],
		["low rolls, a threat", true, low, QUIET + "\nLatent threats: +1"],
		["low rolls, harmless", false, low, QUIET],
	]:
		var game := _facts._game(_facts._signal(case[1]), case[2])
		game.take_no_action()
		var problem := _check(game.turn_facts, "No action taken.", case[3])
		if problem != "":
			return "%s: %s" % [case[0], problem]
		if case[3] == QUIET:
			without_a_rise.append(_facts._fields(game.turn_facts))
	for fields: Dictionary in without_a_rise:
		if fields != without_a_rise[0]:
			return "a threat gives %s, a harmless one %s" % [without_a_rise[0], fields]
	return "" if without_a_rise.size() == 3 else "%d turns had no rise" % without_a_rise.size()


## Uses the probe and then takes no action.
func _check_probe(change: Callable, changes: String) -> String:
	var game := _facts._game(_facts._signal(false),
			[_facts._hit_roll(1, 60), _facts.NO_ANOMALY], change)
	game.use_weapon(&"STEALTH_PROBE")
	if game.state.recon_states[&"STEALTH_PROBE"] != &"SUCCEEDED":
		return "the probe did not succeed"
	if game.turn_facts != null:
		return "there is a report after the probe"
	game.take_no_action()
	return _check(game.turn_facts, "No action taken.", changes)


func test_t7_the_cost_of_a_probe() -> String:
	return _check_probe(Callable(), "Resources: −53 res")


func test_t8_the_cost_of_a_cheaper_probe() -> String:
	return _check_probe(func(state: GameState) -> void:
		state.owned_upgrades[_facts.PROBE_LOGISTICS.duplicate()] = true, "Resources: −42.2 res")


func test_t9_worlds_that_broadcast() -> String:
	var game := _facts._game(_facts._signal(false), [_facts.AN_ANOMALY],
			func(state: GameState) -> void:
				_facts._add_world(state, true, &"ADVANCED")
				_facts._add_world(state, true, &"ADVANCED"))
	game.take_no_action()
	if game.state.active_event == null:
		return "no anomaly came"
	if not game.state.log_entries.has({"turn": 2,
			"message": "Known worlds broadcasting: 2. Detection increased by 2."}):
		return "the log does not have the same count"
	return _check(game.turn_facts, "No action taken.",
			"Resources: +7 res\nDetection: +2%\nKnown worlds broadcasting: 2")


# --- T10: differences between what the player has seen ---

func test_t10_detection_by_play() -> String:
	# Detection and stability before, detection after, the line.
	for case: Array in [[49.9, 70, 50.4, "\nDetection: +1%"], [0.0, 77, 0.15, ""]]:
		var game := _facts._game(_facts._signal(false), [_facts.NO_ANOMALY],
				func(state: GameState) -> void:
					state.detection = case[0]
					state.internal_stability = case[1])
		var before := game.state.resources
		var logged := game.state.log_entries.size()
		game.take_no_action()
		if not is_equal_approx(game.state.detection, case[2]):
			return "detection went from %s to %s" % [case[0], game.state.detection]
		var lines := game.state.log_entries.slice(logged).filter(
				func(entry: Dictionary) -> bool: return entry["message"].containsn("detection"))
		if lines.is_empty():
			return "the log does not tell of the rise from %s" % case[0]
		var problem := _check(game.turn_facts, "No action taken.",
				_resources_line(before, game.state.resources) + case[3])
		if problem == "":
			problem = _check(game.turn_facts, "No action taken.", "Resources: +7 res" + case[3])
		if problem != "":
			return "from %s: %s" % [case[0], problem]
	return ""


func test_t10_resources_by_hand() -> String:
	for case: Array in [
		[850.75, 807.04, "Resources: −43.8 res"],
		[100.04, 107.75, "Resources: +7.8 res"],
		[100.01, 100.04, ""],
	]:
		var problem := _check(_resources(case[0], case[1]), "No action taken.", case[2])
		if problem == "" and _resources_line(case[0], case[1]) != case[2]:
			problem = "the header gives '%s'" % _resources_line(case[0], case[1])
		if problem != "":
			return "from %s to %s: %s" % [case[0], case[1], problem]
	return ""


## Values with a fraction of many lengths, half tenths included.
func test_t10_resources_are_always_the_difference_of_the_header() -> String:
	for i in 400:
		var before := i * 2.35
		var after := 940.0 - i * 1.0625
		var problem := _check(_resources(before, after), "No action taken.",
				_resources_line(before, after))
		if problem != "":
			return "from %s to %s: %s" % [before, after, problem]
	return ""


## The meter drops the fraction and is held to 0 to 100. A fall has the other sign.
func test_t10_detection_by_hand() -> String:
	for case: Array in [[10.9, 11.0, "Detection: +1%"], [11.0, 10.9, "Detection: −1%"],
			[99.95, 104.0, "Detection: +1%"], [100.0, 104.0, ""], [-3.0, 0.5, ""],
			[60.2, 45.9, "Detection: −15%"]]:
		var facts := _plain_facts()
		facts.detection_before = case[0]
		facts.detection_after = case[1]
		var problem := _check(facts, "No action taken.", case[2])
		if problem != "":
			return "from %s to %s: %s" % [case[0], case[1], problem]
	return ""


## That the panel hides ReportChanges then is in test_turn_report_panel.gd.
func test_t11_nothing_changed() -> String:
	return _check(_plain_facts(), "No action taken.", "")


# --- The source ---

func test_t19_what_the_files_do_not_name() -> String:
	var ui := "res://scripts/ui/"
	for case: Array in [
		[ui + "turn_report.gd", ["log_entries", "add_log", "Game", "TurnFacts",
				"SectorTraces", "sector_traces", "SECTOR_TRACE"]],
		[ui + "turn_report_format.gd", ["log_entries", "add_log", "%.1f",
				"SectorTraces", "sector_traces", "SECTOR_TRACE"]],
	]:
		var text := FileAccess.get_file_as_string(case[0])
		if text == "":
			return "cannot read %s" % case[0]
		for word: String in case[1]:
			if text.contains(word):
				return "%s contains %s" % [case[0], word]
	var searched := 0
	for file in DirAccess.get_files_at("res://scripts/sim"):
		if not file.ends_with(".gd"):
			continue
		searched += 1
		if FileAccess.get_file_as_string("res://scripts/sim/" + file).contains("TurnReport"):
			return "%s names TurnReport" % file
	return "" if searched > 10 else "only %d rules were searched" % searched
