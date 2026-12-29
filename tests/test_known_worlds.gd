extends "res://tests/test_known_worlds_support.gd"
## The record of a known world and when one is added: K1 to K11 of
## hub/specs/known_worlds.md, and its four numbers, K57.

const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

## The three ways of K5 in which a signal is left alone.
const WAYS := ["no action", "Wait It Out", "missed collapse"]


# K1
func test_the_list_starts_empty() -> String:
	var problems := []
	_same(problems, "a new state's list", GameState.new().known_worlds, [])
	for seed_value in range(1, 21):
		var state := GameState.new()
		Turn.new_game(state, _rng(seed_value))
		_same(problems, "seed %d: list" % seed_value, state.known_worlds, [])
		_same(problems, "seed %d: known_world" % seed_value, state.current_signal.known_world, 0)
	return _report(problems)


# K2
func test_new_game_empties_the_list() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _state()
		_add(state, _threat(), &"ADVANCED")
		_add(state, _harmless())
		_add_destroyed(state)
		state.current_signal = Signals.generate_returning(state.known_worlds[0], _rng(1))
		Turn.new_game(state, _rng(seed_value))
		_same(problems, "list", state.known_worlds, [])
		_same(problems, "lines", _world_lines(state), [])
		_same(problems, "known_world", state.current_signal.known_world, 0)
		var world := _add(state, _threat())
		_same(problems, "number of worlds", state.known_worlds.size(), 1)
		_same(problems, "number", world.number, 1)
		_same(problems, "designation", world.designation(), "KW-01")
	return _report(problems)


# K3
func test_the_record_of_a_spared_threat() -> String:
	var problems := []
	var state := _state(_threat(false, [&"FRAGILE"]))
	var before: Dictionary = state.current_signal.to_dict()
	Archive.take_no_action(state, _rng(1))
	_same(problems, "the signal on the scope", state.current_signal.to_dict(), before)
	state.current_signal.distance = 1
	state.current_signal.traits.append(&"AGGRESSIVE")
	_same(problems, "records", _records(state), [{
		"number": 1, "signal_data": before, "first_turn": 12, "last_seen_turn": 12,
		"stage": &"EMERGING", "seen_stage": &"EMERGING", "destroyed_turn": 0,
		"read_distance": 53,
	}])
	_same(problems, "the same object", state.known_worlds[0].signal_data == state.current_signal, false)
	for line in _lines(state):
		_same(problems, "'%s' is a line of archive.md" % line,
				line in [NO_ACTION, ESCALATED, LEFT_INTACT], true)
	return _report(problems)


# K4
func test_designations() -> String:
	var problems := []
	var expected := {
		1: "KW-01", 9: "KW-09", 10: "KW-10", 99: "KW-99", 100: "KW-100", 101: "KW-101",
	}
	for number in expected:
		var world := KnownWorld.new()
		world.number = number
		_same(problems, str(number), world.designation(), expected[number])
	return _report(problems)


## Leaves the signal alone in one of the WAYS, without the next turn. Checks that the
## draws are those of the rules without known worlds. Returns the state.
func _leave_alone(problems: Array, way: String, state: GameState) -> GameState:
	var label := "%s, %s" % [way, state.current_signal.to_dict()]
	var target: SignalData = state.current_signal
	var is_return := target.known_world > 0
	var draws := []
	if way == "missed collapse":
		draws = [ANY_DAMAGE, _hit_roll(86, 100)]
	var rng := Helpers.rng_for(draws)
	var by_hand := _rng(rng.seed)
	var outcome: StringName
	if way == "no action":
		if not is_return and not (target.is_threat and by_hand.randf() < 0.35) and target.is_civilization:
			by_hand.randf()
		outcome = Archive.take_no_action(state, rng)
	else:
		state.failure_choice_pending = true
		state.failed_weapon = RELATIVISTIC
		if way == "Wait It Out":
			if not (target.is_threat and by_hand.randf() < 0.55) and target.is_civilization:
				by_hand.randf()
			outcome = Strikes.choose_after_failure(state, WAIT, rng)
		else:
			by_hand.randi_range(5, 15)
			by_hand.randi_range(1, 100)
			outcome = Strikes.choose_after_failure(state, EMERGENCY, rng)
			_same(problems, "%s: missed" % label, _lines(state).has("Emergency collapse failed. The target endures — the sector will not forget this energy signature."), true)
	_same(problems, "%s: outcome" % label, outcome, &"NEXT_TURN")
	_same(problems, "%s: rng.state" % label, rng.state, by_hand.state)
	return state


## With these an emergency collapse has 85%.
func _toughened(target: SignalData) -> SignalData:
	target.is_powerful = true
	target.traits.assign([TECHNOLOGICALLY_ADVANCED])
	return target


# K5
func test_the_three_ways_add_civilizations_only() -> String:
	var problems := []
	for way in WAYS:
		var sizes := []
		for target in [_threat(), _harmless(), _natural(), _hunter()]:
			var state := _leave_alone(problems, way, _state(_toughened(target)))
			sizes.append(state.known_worlds.size())
		_same(problems, "%s: worlds" % way, sizes, [1, 1, 0, 0])
	return _report(problems)


# K6
func test_an_anomaly_is_never_added() -> String:
	var problems := []
	var state := _state(_anomaly())
	_same(problems, "no action", Archive.take_no_action(state, _rng(1)), &"PLAYER_ACTS")
	_same(problems, "list", state.known_worlds, [])
	state = _pending(_anomaly())
	_same(problems, "waiting", Strikes.choose_after_failure(state, WAIT, _rng(1)), &"NEXT_TURN")
	_same(problems, "list after waiting", state.known_worlds, [])
	return _report(problems)


# K7
func test_what_does_not_add_a_world() -> String:
	var problems := []
	for hit_roll in [_hit_roll(1, 90), _hit_roll(91, 100)]:
		var state := _state(_threat())
		var outcome := Strikes.strike(state, RELATIVISTIC, Helpers.rng_for([PLAIN, hit_roll]))
		var hit: bool = hit_roll["in"][0] == 1
		_same(problems, "strike", outcome, &"NEXT_TURN" if hit else &"CHOICE_PENDING")
		_same(problems, "list after a strike", state.known_worlds, [])
		if not hit:
			state.resources = 10.0
			_same(problems, "poor collapse", Strikes.choose_after_failure(state, EMERGENCY, _rng(1)),
					&"CHOICE_PENDING")
			_same(problems, "list after a refusal", state.known_worlds, [])
	for weapon in [&"STEALTH_PROBE", &"QUANTUM_SPY"]:
		for case in [[_hit_roll(1, 1), &"SUCCEEDED"], [_hit_roll(100, 100), &"FAILED"]]:
			var state := _state(_threat())
			Reconnaissance.use(state, weapon, Helpers.rng_for([case[0]]))
			_same(problems, "%s" % weapon, state.recon_states[weapon], case[1])
			_same(problems, "list after %s" % weapon, state.known_worlds, [])
	for answer in [&"COMPLEX", &"SIMPLE"]:
		var state := _state(_threat())
		Analyzer.submit_answer(state, answer)
		_same(problems, "%s is right" % answer, state.analyzer_verified, answer == &"COMPLEX")
		_same(problems, "list after an answer", state.known_worlds, [])
	var over := _state(_threat())
	over.game_over = true
	_same(problems, "over", Archive.take_no_action(over, _rng(1)), &"PLAYER_ACTS")
	_same(problems, "list when over", over.known_worlds, [])
	return _report(problems)


# K8
func test_a_hunter_or_a_teleport_adds_nothing() -> String:
	var problems := []
	var hunters := 0
	for seed_value in range(1, 201):
		var state := _state()
		state.detection = 60.0
		Turn.start(state, _rng(seed_value))
		hunters += 1 if state.hunter_active else 0
		_same(problems, "seed %d: list" % seed_value, state.known_worlds, [])

		var hunted := _state(_hunter())
		hunted.detection = 60.0
		hunted.owned_upgrades = {TELEPORT: true}
		Turn.after_action(hunted, InternalSecurity.emergency_teleport(hunted), _rng(seed_value))
		_same(problems, "seed %d: turn after the teleport" % seed_value, hunted.turn, 13)
		_same(problems, "seed %d: list after the teleport" % seed_value, hunted.known_worlds, [])
	_same(problems, "a Hunter came on some seeds", hunters > 0 and hunters < 200, true)
	return _report(problems)


# K9
func test_the_world_is_added_before_the_ending() -> String:
	var problems := []
	for case in [[_threat(), [12]], [_natural(), []]]:
		var state := _pending(case[0])
		state.detection = 90.0
		var rng := _rng(1)
		Turn.after_action(state, Strikes.choose_after_failure(state, WAIT, rng), rng)
		_fields(problems, "after waiting", state,
				{"game_over": true, "ending": &"DETECTED", "turn": 12})
		_same(problems, "first turns", state.known_worlds.map(
				func(world: KnownWorld) -> int: return world.first_turn), case[1])
		_same(problems, "readout", KnownWorlds.readout_values(state), {})
	return _report(problems)


# K10
func test_a_returning_world_is_not_added_again() -> String:
	var problems := []
	for way in WAYS:
		var state := _returned(&"EMERGING", _toughened(_threat()))
		var before := _records(state)
		_same(problems, "%s: worlds before" % way, before.size(), 1)
		_leave_alone(problems, way, state)
		_same(problems, "%s: list" % way, _records(state), before)
	return _report(problems)


# K11
func test_two_equal_signals_are_two_worlds() -> String:
	var problems := []
	var state := _state(_threat())
	Archive.take_no_action(state, _rng(1))
	state.turn = 13
	state.current_signal = _threat()
	Archive.take_no_action(state, _rng(1))
	_same(problems, "worlds", state.known_worlds.map(
			func(world: KnownWorld) -> Array: return [world.number, world.first_turn]),
			[[1, 12], [2, 13]])
	return _report(problems)


# K57, one test for each number
func test_growth_chance() -> String:
	return "" if Balance.KNOWN_WORLD_GROWTH_CHANCE == 0.10 else "it is not 0.10"


func test_shout_detection() -> String:
	return "" if Balance.KNOWN_WORLD_SHOUT_DETECTION == 1 else "it is not 1"


func test_return_chance() -> String:
	return "" if Balance.KNOWN_WORLD_RETURN_CHANCE == 0.50 else "it is not 0.50"


func test_advanced_return_chance() -> String:
	return "" if Balance.KNOWN_WORLD_ADVANCED_RETURN_CHANCE == 0.20 else "it is not 0.20"


func test_developing_cost_multiplier() -> String:
	return "" if Balance.KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER == 1.25 else "it is not 1.25"
