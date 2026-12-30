extends "res://tests/test_known_worlds_support.gd"
## Taking no action and the known worlds: T30 to T37 of hub/specs/archive.md. A number
## here is always that spec's. No next turn follows the action, except in T37.
## Expected numbers and texts are literals copied from the spec.

const NOT_THE_HUNTER := "You cannot ignore a Hunter! It continues its approach."

# The windows of "How to test". MID passes a roll of 0.45 and fails one of 0.35.
const LOW := [{"randf": [0.0, 0.35]}]
const MID := [{"randf": [0.35, 0.45]}]
const MID_MID := [{"randf": [0.35, 0.45]}, {"randf": [0.35, 0.45]}]
const MID_HIGH := [{"randf": [0.35, 0.45]}, {"randf": [0.45, 1.0]}]
const LOW_LOW := [{"randf": [0.0, 0.35]}, {"randf": [0.0, 0.35]}]


## As in the other files, but on turn 6.
func _state(target: SignalData = null) -> GameState:
	var state := super(target)
	state.turn = 6
	return state


## "Returning": world 1, a threat first logged on turn 3, is on the scope on turn 6.
func _returning(stage: StringName, catalogued: bool) -> GameState:
	var state := _state()
	var world := _add(state, _threat(), stage, 3)
	world.last_seen_turn = 6
	world.seen_stage = stage
	state.current_signal = Signals.generate_returning(world, _rng(1))
	world.read_distance = _reading(state.current_signal)
	if catalogued:
		Archive.catalogue(state, state.current_signal)
	return state


func _hunter_without_civilization() -> SignalData:
	var target := _natural()
	target.is_threat = true
	target.is_hunter = true
	return target


## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed below %d gives the draws %s" % [Helpers.SEED_LIMIT, draws])
		return _rng(1)
	return rng


## Takes no action, which must be accepted, add this many threats, log exactly these lines
## under turn 6 and leave the signature in the archive.
func _act(problems: Array, label: String, state: GameState, rng: RandomNumberGenerator,
		threats_added: int, lines: Array) -> void:
	var threats := state.threats_remaining
	var logged := state.log_entries.size()
	_same(problems, "%s: outcome" % label, Archive.take_no_action(state, rng), &"NEXT_TURN")
	_same(problems, "%s: threats added" % label, state.threats_remaining - threats, threats_added)
	_same(problems, "%s: log" % label, state.log_entries.slice(logged), lines.map(
			func(line: String) -> Dictionary: return {"turn": 6, "message": line}))
	_same(problems, "%s: catalogued" % label, Archive.is_catalogued(state, state.current_signal), true)


## The fields of a civilization that has just been added, first in its list. Its distance
## is the reading of the signal on the scope, or the true one if that was verified.
func _check_new_record(problems: Array, label: String, state: GameState, verified := false) -> void:
	_same(problems, "%s: number of records" % label, state.known_worlds.size(), 1)
	if state.known_worlds.is_empty():
		return
	_fields(problems, label, state.known_worlds[0], {
		"number": 1, "first_turn": 6, "last_seen_turn": 6, "stage": &"EMERGING", "destroyed_turn": 0,
		"read_distance": state.current_signal.distance if verified else _reading(state.current_signal),
	})
	_same(problems, "%s: recorded signal" % label, state.known_worlds[0].signal_data.to_dict(),
			state.current_signal.to_dict())
	_same(problems, "%s: known_world on the scope" % label, state.current_signal.known_world, 0)


# archive.md T30 and T31
func test_a_returning_world_never_escalates_and_is_not_added_again() -> String:
	var problems := []
	for stage in STAGES:
		for catalogued in [false, true]:
			var label := "%s, catalogued %s" % [stage, catalogued]
			var state := _returning(stage, catalogued)
			_same(problems, "%s: catalogued before" % label,
					Archive.is_catalogued(state, state.current_signal), catalogued)
			var before := _records(state)
			var rng := _giving(problems, LOW_LOW)
			var rolls := rng.state
			_act(problems, label, state, rng, 0, [NO_ACTION])
			_same(problems, "%s: rng.state" % label, rng.state, rolls)
			_same(problems, "%s: number of records" % label, before.size(), 1)
			_same(problems, "%s: records" % label, _records(state), before)

			var beside := _state(_returning(stage, false).current_signal.copy())
			beside.current_signal.known_world = 0
			if catalogued:
				Archive.catalogue(beside, beside.current_signal)
			_act(problems, "%s, known_world 0" % label, beside, _giving(problems, LOW_LOW), 1,
					[NO_ACTION, ESCALATED])
	return _report(problems)


# archive.md T32
func test_a_civilization_left_alone_is_added_whatever_the_rolls_give() -> String:
	var problems := []
	for case in [
		# label, signal, catalogued, draws, threats added, lines
		["threat, LOW", _threat(), false, LOW, 1, [NO_ACTION, ESCALATED]],
		["threat, MID-MID", _threat(), false, MID_MID, 1, [NO_ACTION, LEFT_INTACT]],
		["threat, MID-HIGH", _threat(), false, MID_HIGH, 0, [NO_ACTION]],
		["catalogued threat, MID", _threat(), true, MID, 0, [NO_ACTION]],
		["harmless, LOW-LOW", _harmless(), false, LOW_LOW, 0, [NO_ACTION]],
		["catalogued harmless, LOW-LOW", _harmless(), true, LOW_LOW, 0, [NO_ACTION]],
	]:
		var state := _state(case[1])
		if case[2]:
			Archive.catalogue(state, case[1])
		_act(problems, case[0], state, _giving(problems, case[3]), case[4], case[5])
		_check_new_record(problems, case[0], state)
	return _report(problems)


# archive.md T33
func test_natural_sources_and_hunters_are_never_added() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var rng := _rng(seed_value)
		for catalogued in [false, true]:
			var natural := _state(_natural())
			if catalogued:
				Archive.catalogue(natural, natural.current_signal)
			_act(problems, "natural, catalogued %s" % catalogued, natural, rng, 0, [NO_ACTION])
			_same(problems, "natural, catalogued %s: list" % catalogued, natural.known_worlds, [])
		for target in [_hunter(), _hunter_without_civilization()]:
			var label := "Hunter, civilization %s" % target.is_civilization
			var state := _state(target)
			for time in 2:
				_same(problems, "%s: outcome" % label, Archive.take_no_action(state, rng), &"NEXT_TURN")
				_same(problems, "%s: last line" % label, _lines(state).back(), NOT_THE_HUNTER)
				_same(problems, "%s: list" % label, state.known_worlds, [])
	return _report(problems)


# archive.md T34
func test_a_refused_action_adds_nothing() -> String:
	var problems := []
	var game_over := func(state: GameState) -> void: state.game_over = true
	var pending := func(state: GameState) -> void:
		state.failure_choice_pending = true
		state.failed_weapon = RELATIVISTIC
	var waiting := func(state: GameState) -> void: state.active_event = _anomaly()
	for case in [
		["game over", _state(_threat()), game_over, 0],
		["choice pending", _state(_threat()), pending, 0],
		["anomaly waiting", _state(_threat()), waiting, 0],
		["anomaly on the scope", _state(_anomaly()), waiting, 0],
		["no signal", _state(), func(_state: GameState) -> void: pass, 0],
		["returning, game over", _returning(&"DEVELOPING", true), game_over, 1],
		["returning, choice pending", _returning(&"DEVELOPING", true), pending, 1],
	]:
		var state: GameState = case[1]
		case[2].call(state)
		var before := state.snapshot()
		var rng := _giving(problems, LOW_LOW)
		var rolls := rng.state
		_same(problems, "%s: outcome" % case[0], Archive.take_no_action(state, rng), &"PLAYER_ACTS")
		_same(problems, "%s: number of records" % case[0], state.known_worlds.size(), case[3])
		# Holds the log, the threats, the archive, the turn number and the records.
		_same(problems, "%s: state" % case[0], state.snapshot(), before)
		_same(problems, "%s: rng.state" % case[0], rng.state, rolls)
	return _report(problems)


# archive.md T35
func test_a_new_signal_like_a_known_world_is_a_second_world() -> String:
	var problems := []
	for destroyed_turn in [0, 5]:
		var label := "destroyed_turn %d" % destroyed_turn
		var state := _state(_threat())
		var known := _add(state, _threat(), &"EMERGING", 3)
		known.destroyed_turn = destroyed_turn
		Archive.catalogue(state, known.signal_data)
		_same(problems, "%s: the two signals" % label, state.current_signal.to_dict(),
				known.signal_data.to_dict())
		var before := known.to_dict()
		_act(problems, label, state, _giving(problems, LOW), 1, [NO_ACTION, ESCALATED])
		_same(problems, "%s: numbers" % label, state.known_worlds.map(
				func(world: KnownWorld) -> int: return world.number), [1, 2])
		_same(problems, "%s: first record" % label, known.to_dict(), before)
	return _report(problems)


## Uses the Stealth Probe, which succeeds with 60%, or 30% on a powerful signal.
func _probe(problems: Array, label: String, state: GameState, succeeds: bool) -> void:
	Reconnaissance.use(state, &"STEALTH_PROBE",
			_giving(problems, [_hit_roll(1, 30) if succeeds else _hit_roll(61, 100)]))
	_same(problems, "%s: probe" % label, state.recon_states[&"STEALTH_PROBE"],
			&"SUCCEEDED" if succeeds else &"FAILED")


# archive.md T36
func test_taking_no_action_after_a_probe() -> String:
	var problems := []
	for succeeds in [true, false]:
		for target in [_harmless(), _threat()]:
			var label := "threat %s, probe succeeds %s" % [target.is_threat, succeeds]
			var state := _state(target)
			_probe(problems, label, state, succeeds)
			_same(problems, "%s: list after the probe" % label, state.known_worlds, [])
			# The threat's second roll would succeed, but the probe has catalogued it.
			var rng := _giving(problems, MID_MID)
			var by_hand := _rng(rng.seed)
			_act(problems, label, state, rng, 0, [NO_ACTION])
			if target.is_threat:
				by_hand.randf()
			_same(problems, "%s: rng.state" % label, rng.state, by_hand.state)
			_check_new_record(problems, label, state, succeeds)
		for stage in STAGES:
			var label := "returning, %s, probe succeeds %s" % [stage, succeeds]
			var state := _returning(stage, true)
			state.confirmed_strikes = 2
			var before := _records(state)
			_same(problems, "%s: the reading is wrong" % label, before[0]["read_distance"] == 50, false)
			_probe(problems, label, state, succeeds)
			_same(problems, "%s: records after the probe" % label, _records(state), before)
			_act(problems, label, state, _giving(problems, LOW_LOW), 0, [NO_ACTION])
			if succeeds:
				before[0]["read_distance"] = 50
			_same(problems, "%s: Catalogued" % label, Archive.catalogued_count(state), 1)
			_same(problems, "%s: confirmed strikes" % label, state.confirmed_strikes, 2)
			_same(problems, "%s: number of records" % label, state.known_worlds.size(), 1)
			_same(problems, "%s: records" % label, _records(state), before)
	return _report(problems)


# archive.md T37. The whole action, as the player takes it.
func test_a_world_is_added_with_the_turn_that_ends() -> String:
	var problems := []
	for seed_value in range(1, 1001):
		var game := Game.new(_rng(seed_value))
		game.state = _state(_threat())
		game.take_no_action()
		var target: SignalData = game.state.current_signal
		if target.is_event or target.is_hunter or target.known_world != 0:
			continue
		_same(problems, "turn", game.state.turn, 7)
		_same(problems, "number of records", game.state.known_worlds.size(), 1)
		_fields(problems, "record", game.state.known_worlds[0], {"first_turn": 6, "last_seen_turn": 6})
		_same(problems, "first line", game.state.log_entries[0], {"turn": 6, "message": NO_ACTION})
		for entry in game.state.log_entries:
			var of_the_action: bool = entry["message"] in [NO_ACTION, ESCALATED, LEFT_INTACT]
			_same(problems, "turn of '%s'" % entry["message"], entry["turn"], 6 if of_the_action else 7)
		return _report(problems)
	return "none of the seeds 1 to 1000 brings an ordinary new signal"
