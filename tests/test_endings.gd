extends RefCounted
## Checks the endings and the ending check against hub/specs/turn_and_endings.md R6.
## T-numbers are that spec's tests. Expected ids and texts are literals copied from it.

const EndingsScript := preload("res://scripts/sim/endings.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")

## [id, title, body, victory, log line]. The first four are in the order of the check.
const EXPECTED := [
	[&"MISSION_COMPLETE", "Mission Complete",
		"All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
		true, "VICTORY! All imminent threats neutralized."],
	[&"DETECTED", "Detected",
		"A superior civilization has fixed your coordinates. There is no second chance in the dark.",
		false, "DISASTER! A powerful civilization has detected you!"],
	[&"RESOURCES_EXHAUSTED", "Resources Exhausted",
		"Your empire can no longer fund the watch. The silence you kept breaks.",
		false, "GAME OVER! You have exhausted your resources."],
	[&"UNIVERSE_COLLAPSE", "Universe Collapse",
		"Too many dimensional wounds. Reality unraveled — everyone loses.",
		false, "UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone."],
	[&"FIRST_CONTACT", "First Contact",
		"The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
		true, "FIRST CONTACT! The probe responds with a message of peace."],
	[&"NEW_PATH", "A New Path",
		"The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
		true, "A NEW PATH... Your teams retrieve the data core."],
]


## Turn 12, a signal on the scope, one line in the log; none of the conditions holds.
func _state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.current_signal = SignalDataScript.new()
	state.add_log("An earlier line.")
	return state


## Makes condition 0 to 3 of the ending check hold.
func _make_hold(state: GameState, condition: int) -> void:
	match condition:
		0: state.threats_remaining = 0
		1: state.detection = 100.0
		2: state.resources = -1.0
		3: state.universe_stability = 0


## The snapshot expected after the ending, everything else being as before.
func _after(before: Dictionary, ending: Array) -> Dictionary:
	var expected := before.duplicate(true)
	expected["game_over"] = true
	expected["ending"] = ending[0]
	expected["ending_title"] = ending[1]
	expected["ending_body"] = ending[2]
	expected["ending_victory"] = ending[3]
	expected["failure_choice_pending"] = false
	expected["failed_weapon"] = &""
	expected["log_entries"].append({"turn": before["turn"], "message": ending[4]})
	return expected


## "" or the first field that differs.
func _difference(actual: Dictionary, expected: Dictionary) -> String:
	for field in expected:
		if actual[field] != expected[field]:
			return "%s is %s, not %s" % [field, actual[field], expected[field]]
	return "" if actual == expected else "the fields differ"


func test_finish_sets_each_ending_and_nothing_else() -> String:
	for ending in EXPECTED:
		for pending in [false, true]:
			var state := _state()
			if pending:
				state.failure_choice_pending = true
				state.failed_weapon = &"RELATIVISTIC_STRIKE"
			var expected := _after(state.snapshot(), ending)
			EndingsScript.finish(state, ending[0])
			var problem := _difference(state.snapshot(), expected)
			if problem != "":
				return "%s, choice pending %s: %s" % [ending[0], pending, problem]
	return ""


func test_nothing_changes_after_an_ending() -> String:
	for ending in EXPECTED:
		var state := _state()
		EndingsScript.finish(state, ending[0])
		# Every condition of the check now holds, and must not matter.
		for condition in 4:
			_make_hold(state, condition)
		var before := state.snapshot()
		for other in EXPECTED:
			EndingsScript.finish(state, other[0])
			if state.snapshot() != before:
				return "%s, then finish with %s changed the state" % [ending[0], other[0]]
		if not EndingsScript.check(state):
			return "%s: the check says the game is not over" % ending[0]
		if state.snapshot() != before:
			return "%s: the check changed the state" % ending[0]
	return ""


# T24
func test_check_takes_the_first_condition_that_holds() -> String:
	for combination in range(1, 16):
		var state := _state()
		state.failure_choice_pending = true
		state.failed_weapon = &"DIMENSIONAL_COLLAPSE"
		var first := -1
		for condition in 4:
			if combination & (1 << condition):
				_make_hold(state, condition)
				if first == -1:
					first = condition
		var expected := _after(state.snapshot(), EXPECTED[first])
		if not EndingsScript.check(state):
			return "combination %d: not over" % combination
		var problem := _difference(state.snapshot(), expected)
		if problem != "":
			return "combination %d: %s" % [combination, problem]
	return ""


# T25
func test_check_limits() -> String:
	for case in [
		["threats_remaining", 1, false],
		["threats_remaining", 0, true],
		["threats_remaining", -1, true],
		["detection", 99.95, false],
		["detection", 100.0, true],
		["resources", 0.0, false],
		["resources", -0.01, true],
		["universe_stability", 1, false],
		["universe_stability", 0, true],
		["universe_stability", -3, true],
	]:
		var state := _state()
		state.failure_choice_pending = true
		state.set(case[0], case[1])
		var before := state.snapshot()
		var over := EndingsScript.check(state)
		if over != case[2] or state.game_over != case[2]:
			return "%s %s: over is %s" % [case[0], case[1], over]
		if not over and state.snapshot() != before:
			return "%s %s: the check changed the state" % [case[0], case[1]]
	return ""
