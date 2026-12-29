extends "res://tests/test_known_worlds_support.gd"
## The traces of strikes in the turn: T97 to T99 and T101 of
## hub/specs/turn_and_endings.md. T100 and T102 are in test_endings_in_play.gd. The T97 to
## T102 of weapons.md are other tests, in test_sector_traces.gd.

const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const QUIET := {"randf": [0.3, 1.0]}
## How many seeds stand for "any seed".
const ANY_SEEDS := 20


## The target of T16: a Relativistic Strike hits it at 100%.
func _target() -> SignalData:
	var target := _threat(false, [&"FRAGILE"])
	target.range_error = 0
	return target


func _with_traces(state: GameState, traces: Array) -> GameState:
	state.sector_traces.assign(traces.duplicate(true))
	return state


## A hit without detection of its own, resolved without the next turn.
func _strike(problems: Array, state: GameState) -> void:
	var rng := Helpers.rng_for([QUIET])
	_same(problems, "the strike", Strikes.strike(state, RELATIVISTIC, rng), &"NEXT_TURN")


## Compares two games that may differ in their traces only.
func _same_but_for_traces(problems: Array, label: String, state: GameState,
		beside: GameState) -> void:
	var fields := state.snapshot()
	var others := beside.snapshot()
	fields.erase("sector_traces")
	others.erase("sector_traces")
	_same(problems, "%s: the other fields" % label, fields, others)


# T97 of turn_and_endings.md
func test_new_game_empties_the_traces() -> String:
	var problems := []
	_same(problems, "a new object", GameState.new().sector_traces, [])
	var state := _state(_target())
	var expected := [{"sector": _target().sector(), "turn": 12}]
	_strike(problems, state)
	_same(problems, "after the strike", state.sector_traces, expected)
	var before := state.snapshot()
	Turn.new_game(state, _rng(7))
	_same(problems, "turn", state.turn, 1)
	_same(problems, "after New Game", state.sector_traces, [])
	_same(problems, "the snapshot", before["sector_traces"], expected)
	return _report(problems)


# T98 of turn_and_endings.md
func test_only_the_turn_number_fades_a_trace() -> String:
	var problems := []
	var traces := [
		{"sector": &"N", "turn": 8}, {"sector": &"NE", "turn": 9},
		{"sector": &"N", "turn": 11}, {"sector": &"N", "turn": 12},
	]
	# By turn: sector, count and turns left.
	var warm := {
		12: [[&"N", 3, 1], [&"NE", 1, 2]], 13: [[&"N", 2, 3], [&"NE", 1, 1]],
		14: [[&"N", 2, 2]], 15: [[&"N", 2, 1]], 16: [[&"N", 1, 1]], 17: [],
	}
	for seed_value in range(1, 21):
		var state := _with_traces(_state(_natural()), traces)
		var beside := _state(_natural())
		var rng := _rng(seed_value)
		var beside_rng := _rng(seed_value)
		for turn: int in warm:
			var label := "seed %d, turn %d" % [seed_value, turn]
			if turn > 12:
				state.detection = 0.0
				beside.detection = 0.0
				Turn.start(state, rng)
				Turn.start(beside, beside_rng)
			_same(problems, "%s: turn" % label, state.turn, turn)
			_same(problems, "%s: traces" % label, state.sector_traces, traces)
			_same(problems, "%s: rng.state" % label, rng.state, beside_rng.state)
			_same_but_for_traces(problems, label, state, beside)
			_same(problems, "%s: warm" % label, SectorTraces.warm_sectors(state),
					warm[turn].map(func(row: Array) -> Dictionary:
							return {"sector": row[0], "count": row[1], "turns_left": row[2]}))
	return _report(problems)


# T99 of turn_and_endings.md
func test_the_teleport_leaves_the_traces() -> String:
	var problems := []
	var traces := [{"sector": &"N", "turn": 8}, {"sector": &"NE", "turn": 11}]
	for seed_value in range(1, ANY_SEEDS + 1):
		var label := "seed %d" % seed_value
		var states: Array[GameState] = []
		var rolls := []
		for given in [traces, []]:
			var state := _with_traces(_state(_hunter()), given)
			state.owned_upgrades = {TELEPORT_UPGRADE: true}
			var rng := _rng(seed_value)
			var outcome := InternalSecurity.emergency_teleport(state)
			_same(problems, "%s: outcome" % label, outcome, &"NEXT_TURN")
			Turn.after_action(state, outcome, rng)
			states.append(state)
			rolls.append(rng.state)
		_same(problems, "%s: turn" % label, states[0].turn, 13)
		_same(problems, "%s: traces" % label, states[0].sector_traces, traces)
		_same(problems, "%s: warm" % label, SectorTraces.warm_sectors(states[0]),
				[{"sector": &"NE", "count": 1, "turns_left": 3}])
		_same(problems, "%s: rng.state" % label, rolls[0], rolls[1])
		_same_but_for_traces(problems, label, states[0], states[1])
	return _report(problems)


# T101 of turn_and_endings.md
func test_trace_detection_counts_for_the_arrival_of_a_hunter() -> String:
	var problems := []
	for case in [[true, 55.0], [false, 45.0]]:
		var arrivals := 0
		for seed_value in range(1, 201):
			var state := _state(_target())
			state.detection = 45.0
			if case[0]:
				_with_traces(state, [{"sector": _target().sector(), "turn": 8}])
			_strike(problems, state)
			_same(problems, "with a trace %s: detection" % case[0], state.detection, case[1])
			Turn.start(state, _rng(seed_value))
			_same(problems, "turn", state.turn, 13)
			arrivals += 1 if state.hunter_active else 0
		_same(problems, "with a trace %s: a Hunter arrives on some seeds" % case[0],
				arrivals > 0, case[0])
	return _report(problems)
