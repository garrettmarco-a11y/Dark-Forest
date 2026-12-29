extends "res://tests/test_known_worlds_support.gd"
## Known worlds in the turn: T75 to T88 and T90 to T94 of hub/specs/turn_and_endings.md, whose numbers
## these are. The rolls of a turn are replayed from the table in its R4 and from the specs
## of what is rolled, never by calling the rules. Expected numbers and texts are literals
## copied from the specs.

## Its replays of an ordinary signal, a Hunter and the estimate are written from signals.md.
const TurnTests := preload("res://tests/test_turn.gd")
const FullRun := preload("res://tests/test_full_run.gd")

const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

const INCOME := "Income: +7 res."
const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const VICTORY := "VICTORY! All imminent threats neutralized."
const DISASTER := "DISASTER! A powerful civilization has detected you!"
const COLLAPSE_MISSED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."

## The detection roll of a strike that then adds no detection.
const QUIET_STRIKE := {"randf": [0.3, 1.0]}
## A return roll below 0.20: it succeeds for a due world and for one seen advanced.
const BELOW_20 := {"randf": [0.0, 0.20]}
## The first and the last twentieth of randf(), for the choices of an anomaly.
const LOW := {"randf": [0.0, 0.05]}
const HIGH := {"randf": [0.95, 1.0]}

## No game of T88 comes near this. It only keeps a fault from hanging the test.
const T88_TURN_LIMIT := 300

var _turn_tests := TurnTests.new()


# --- Set-up ---

## Puts "a threat", or "a harmless world", on the list as it is described above T75.
## With a stage it has not been seen at, a threat is due.
func _put(state: GameState, stage := &"EMERGING", threat := true, destroyed_turn := 0,
		seen_stage := &"EMERGING") -> KnownWorld:
	var target := SignalData.new()
	target.phase = &"RED_SHIFT"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.distance = 40
	target.confidence = &"HIGH"
	target.is_civilization = true
	target.is_threat = threat
	target.is_powerful = stage == &"ADVANCED"
	var world := KnownWorld.new()
	world.number = state.known_worlds.size() + 1
	world.signal_data = target
	world.first_turn = 5
	world.last_seen_turn = 5
	world.stage = stage
	world.seen_stage = seen_stage
	world.destroyed_turn = destroyed_turn
	world.read_distance = _reading(target)
	state.known_worlds.append(world)
	return world


## A threat "seen" at its stage, which is not due.
func _put_seen(state: GameState, stage: StringName) -> KnownWorld:
	return _put(state, stage, true, 0, stage)


## The start of turn_and_endings.md with this detection and one advanced threat.
func _with_advanced(detection: float) -> GameState:
	var state := _state(_natural())
	state.detection = detection
	_put(state, &"ADVANCED")
	return state


## The start of T16: a strike on the signal hits at 100% and takes one threat away.
func _before_the_strike(threats: int, detection: float) -> GameState:
	var state := _state(_threat(false, [&"FRAGILE"]))
	state.threats_remaining = threats
	state.detection = detection
	return state


## The state without its list of known worlds.
func _without_worlds(state: GameState) -> Dictionary:
	var result := state.snapshot()
	result.erase("known_worlds")
	return result


func _hunter_arrived(state: GameState) -> bool:
	return _lines(state).has(WARNING)


func _return_lines(state: GameState) -> Array:
	return _lines(state).filter(func(line: String) -> bool: return line.begins_with("Known world "))


func _world_returned(state: GameState) -> bool:
	return _lines(state).any(func(line: String) -> bool: return line.ends_with("returned to the scope."))


# --- Replaying the rolls ---

## Rolls D, E and 3 for a returning world: its reading, then the estimate of a
## civilization (signals.md R4, steps 10 and 11, and R11).
func _replay_return(rng: RandomNumberGenerator) -> Dictionary:
	var result := {"range_error": rng.randi_range(-8, 8)}
	result["confidence"] = &"HIGH" if rng.randf() > 0.25 else &"MODERATE"
	var estimate: StringName = [&"LOW", &"MODERATE", &"ELEVATED"][
			rng.rand_weighted(PackedFloat32Array([0.0, 0.35, 0.65]))]
	if rng.randf() < 0.18:
		if estimate == &"ELEVATED":
			estimate = &"LOW"
		else:
			estimate = [&"LOW", &"ELEVATED"][rng.randi_range(0, 1)]
	result["estimate"] = estimate
	return result


## The rolls of T78's turn, by the table in R4, worked out from the list as it is before the
## turn. No Hunter is active and the secret police are. "stages" is the stage of each world
## after the growth, "pick" the index of the one that returns, "rolled" whether roll B is made.
func _replay_turn(rng: RandomNumberGenerator, worlds: Array, exposed: bool) -> Dictionary:
	var stages := []
	var due := []
	var advanced := []
	for i in worlds.size():
		var stage: StringName = worlds[i].stage
		if worlds[i].signal_data.is_threat and worlds[i].destroyed_turn == 0:
			if stage != &"ADVANCED" and rng.randf() < 0.10:  # A
				stage = &"DEVELOPING" if stage == &"EMERGING" else &"ADVANCED"
			if stage != worlds[i].seen_stage:
				due.append(i)
			if stage == &"ADVANCED":
				advanced.append(i)
		stages.append(stage)
	var result := {"stages": stages, "rolled": false}
	var can_return := advanced if due.is_empty() else due
	if rng.randf() < 0.12:  # 1
		result["kind"] = "ANOMALY"
		# 2, from anomalies.md R3 and R4. A tomb world has a fixed distance.
		match rng.rand_weighted(PackedFloat32Array([0.5, 0.4, 0.02])):
			0: rng.randi_range(80, 150)
			1: rng.randi_range(1, 5)
	else:
		result["rolled"] = not can_return.is_empty()
		if result["rolled"] and rng.randf() < (0.20 if due.is_empty() else 0.50):  # B
			result["kind"] = "RETURN"
			result["pick"] = can_return[rng.randi_range(0, can_return.size() - 1)]  # C
			result.merge(_replay_return(rng))  # D, E, 3
		else:
			result["kind"] = "NEW"
			_turn_tests._replay_estimate(rng, _turn_tests._replay_signal(rng, false))  # 2, 3
	result["hunter"] = exposed and rng.randf() < 0.2  # 4
	if result["hunter"]:
		_turn_tests._replay_signal(rng, true)  # 5
	result["fall"] = rng.randi_range(0, 1)  # 6
	return result


# --- The order and the rolls (R4) ---

# T75
func test_t75_broadcast_then_decoy_then_return() -> String:
	var problems := []
	var state := _state(_hunter())
	state.turn = 19
	state.hunter_turns_remaining = 1
	state.decoys = 1
	state.detection = 40.0
	_put(state, &"ADVANCED")
	Turn.start(state, Helpers.rng_for([PLAIN, BACK]))
	_fields(problems, "state", state, {
		"turn": 20, "detection": 41.0, "decoys": 0, "hunter_active": false, "hunter_signal": null,
		"game_over": false,
	})
	_same(problems, "log", state.log_entries, [
		{"turn": 20, "message": "Known worlds broadcasting: 1. Detection increased by 1."},
		{"turn": 20, "message": DECOY_LOST},
		{"turn": 20, "message": "Known world KW-01 has returned to the scope."},
		{"turn": 20, "message": INCOME},
	])
	_same(problems, "world on the scope", state.current_signal.known_world, 1)
	_same(problems, "last seen", state.known_worlds[0].last_seen_turn, 20)
	return _report(problems)


# T76
func test_t76_growth_with_a_hunter_active() -> String:
	var problems := []
	var grew := [0, 0]
	for seed_value in range(1, 201):
		var label := "seed %d" % seed_value
		var hunter := _hunter()
		var state := _state(hunter)
		var first := _put(state)
		var middle := _put(state, &"ADVANCED")
		var last := _put(state)
		var rng := _rng(seed_value)
		var second := _rng(seed_value)
		var rolls := [second.randf(), second.randf()]
		second.randi_range(0, 1)
		Turn.start(state, rng)
		_same(problems, label + ": rng.state", rng.state, second.state)
		for i in 2:
			var grows: bool = rolls[i] < 0.10
			grew[i] += 1 if grows else 0
			_same(problems, "%s: emerging world %d" % [label, i], [first, last][i].stage,
					&"DEVELOPING" if grows else &"EMERGING")
		_same(problems, label + ": advanced world", middle.stage, &"ADVANCED")
		_fields(problems, label, state, {
			"detection": 1.0, "current_signal": hunter, "hunter_active": true,
			"hunter_turns_remaining": 4,
		})
		_same(problems, label + ": lines", _lines(state), [BROADCAST % [1, 1]])
	for i in 2:
		_same(problems, "world %d grew on some seeds only" % i, grew[i] > 0 and grew[i] < 200, true)
	return _report(problems)


# T77
func test_t77_no_living_threat_no_new_roll() -> String:
	var problems := []
	for hunted in [false, true]:
		for detection in [0.0, 60.0]:
			for seed_value in range(1, 101):
				var label := "Hunter %s, detection %d, seed %d" % [hunted, detection, seed_value]
				var states: Array[GameState] = []
				var rngs: Array[RandomNumberGenerator] = []
				for i in 2:
					var state := _state(_hunter() if hunted else _natural())
					state.detection = detection
					states.append(state)
					rngs.append(_rng(seed_value))
				_put(states[0], &"EMERGING", false)
				_put(states[0], &"ADVANCED", true, 8)
				var before := _records(states[0])
				for i in 2:
					Turn.start(states[i], rngs[i])
				_same(problems, label + ": rng.state", rngs[0].state, rngs[1].state)
				# The table without rolls A to E, or a roll too many in both would go unseen.
				var second := _rng(seed_value)
				_turn_tests._replay_turn(second, hunted, detection == 60.0, true)
				_same(problems, label + ": rng.state by the table", rngs[0].state, second.state)
				_same(problems, label + ": state",
						_without_worlds(states[0]), _without_worlds(states[1]))
				_same(problems, label + ": records", _records(states[0]), before)
				_same(problems, label + ": lines of known worlds", _world_lines(states[0]), [])
	return _report(problems)


## The three lists of T78, by name.
func _put_list(state: GameState, list: String) -> void:
	match list:
		"i":
			_put(state)
			_put(state, &"EMERGING", false)
			_put(state, &"DEVELOPING")
			_put(state, &"EMERGING", true, 8)
			_put_seen(state, &"ADVANCED")
		"ii":
			_put_seen(state, &"ADVANCED")
			_put(state, &"EMERGING", false)
			_put_seen(state, &"DEVELOPING")
			_put(state, &"ADVANCED", true, 8)
			_put_seen(state, &"ADVANCED")
		"iii":
			_put(state)
			_put(state, &"EMERGING", false)
			_put_seen(state, &"DEVELOPING")
			_put(state, &"ADVANCED", true, 8)


# T78
func test_t78_every_roll_of_a_turn_with_known_worlds() -> String:
	var problems := []
	# The worlds that may return, each with the world it depends on and whether that one must
	# have grown on this turn, or must not. Every one of them is to be seen.
	var may_return := {
		"i": {1: [1, true], 3: []},
		"ii": {1: [3, false], 5: [3, false], 3: [3, true]},
		"iii": {1: [1, true], 3: [3, true]},
	}
	for list: String in may_return:
		var seen := {}
		for detection in [0.0, 60.0]:
			for seed_value in range(1, 401):
				var label := "list %s, detection %d, seed %d" % [list, detection, seed_value]
				var state := _state(_natural())
				state.detection = detection
				_put_list(state, list)
				var before := _records(state)
				var rng := _rng(seed_value)
				var second := _rng(seed_value)
				var replayed := _replay_turn(second, state.known_worlds, detection == 60.0)
				Turn.start(state, rng)
				_same(problems, label + ": rng.state", rng.state, second.state)
				_check_replayed(problems, label, state, before, replayed)
				seen[replayed["kind"]] = true
				if replayed["kind"] == "NEW" and not replayed["rolled"]:
					seen["NEW without a return roll"] = true
				if not _world_returned(state):
					continue
				# From the log, not from the replay.
				var number: int = _return_lines(state)[0].get_slice("KW-", 1).to_int()
				seen["world %d" % number] = true
				if _hunter_arrived(state):
					seen["Hunter after a return"] = true
				if not may_return[list].has(number):
					problems.append("%s: world %d returned" % [label, number])
				elif not may_return[list][number].is_empty():
					var index: int = may_return[list][number][0] - 1
					_same(problems, "%s: world %d returned, and world %d has grown" % [
							label, number, index + 1],
							state.known_worlds[index].stage != before[index]["stage"],
							may_return[list][number][1])
		var wanted := ["ANOMALY", "NEW", "RETURN", "Hunter after a return"]
		if list == "iii":
			wanted.append("NEW without a return roll")
		for number in may_return[list]:
			wanted.append("world %d" % number)
		for what in wanted:
			_same(problems, "list %s: %s seen" % [list, what], seen.has(what), true)
	return _report(problems)


## Whether the turn of T78 brought what the replay says. "before" is the list before it.
func _check_replayed(problems: Array, label: String, state: GameState, before: Array,
		replayed: Dictionary) -> void:
	_same(problems, label + ": fall of stability", 100 - state.internal_stability, replayed["fall"])
	_same(problems, label + ": Hunter", state.hunter_active, replayed["hunter"])
	_same(problems, label + ": Hunter on the scope", state.current_signal.is_hunter, replayed["hunter"])
	_same(problems, label + ": anomaly", state.active_event != null, replayed["kind"] == "ANOMALY")
	# The log and the records tell a return also when a Hunter has taken its place.
	var expected := before.duplicate(true)
	for i in expected.size():
		expected[i]["stage"] = replayed["stages"][i]
	var returned := []
	if replayed["kind"] == "RETURN":
		var index: int = replayed["pick"]
		returned.append(RETURNED % ("KW-0%d" % (index + 1)))
		expected[index]["last_seen_turn"] = 13
		expected[index]["seen_stage"] = expected[index]["stage"]
		expected[index]["read_distance"] = maxi(
				expected[index]["signal_data"]["distance"] + replayed["range_error"], 1)
		_same(problems, label + ": estimate", state.current_estimate, replayed["estimate"])
		if not replayed["hunter"]:
			_fields(problems, label, state.current_signal, {
				"known_world": index + 1, "range_error": replayed["range_error"],
				"confidence": replayed["confidence"],
			})
	elif not replayed["hunter"]:
		_same(problems, label + ": known_world", state.current_signal.known_world, 0)
	_same(problems, label + ": return lines", _return_lines(state), returned)
	_same(problems, label + ": records", _records(state), expected)


# T79
# In Godot 4.8 randi_range(0, 0) leaves the generator as it was. So this test makes the call
# where the table has it, but would also pass if the rules left it out. Any roll that does
# move the generator is noticed.
func test_t79_the_rolls_of_a_single_world() -> String:
	var problems := []
	# It is due, or it has been seen advanced.
	for case in [["a", &"EMERGING", BACK], ["b", &"ADVANCED", BELOW_20]]:
		var label := "(%s) " % case[0]
		var state := _state(_natural())
		_put(state, &"ADVANCED", true, 0, case[1])
		var rng := Helpers.rng_for([PLAIN, case[2]])
		var second := _rng(rng.seed)
		second.randf()
		second.randf()
		second.randi_range(0, 0)
		var reading := _replay_return(second)
		var fall := second.randi_range(0, 1)
		Turn.start(state, rng)
		_same(problems, label + "rng.state", rng.state, second.state)
		_fields(problems, label + "signal", state.current_signal, {
			"known_world": 1, "range_error": reading["range_error"],
			"confidence": reading["confidence"],
		})
		_fields(problems, label + "state", state, {
			"current_estimate": reading["estimate"], "internal_stability": 100 - fall,
		})
	return _report(problems)


# T80
func test_t80_broadcasting_makes_a_hunter_possible() -> String:
	var problems := []
	var state := _find(_with_advanced.bind(54.0), Turn.start, _hunter_arrived)
	if state == null:
		return "no seed brings a Hunter from detection 54"
	_fields(problems, "after", state, {
		"turn": 13, "hunter_active": true, "hunter_turns_remaining": 10, "detection": 55.0,
	})
	_same(problems, "Hunter on the scope", state.current_signal == state.hunter_signal, true)
	var lines := _lines(state, 13)
	_same(problems, "first line", lines.front(), BROADCAST % [1, 1])
	_same(problems, "the warning comes after it", lines.find(WARNING) > 0, true)
	for seed_value in range(1, 201):
		var short := _with_advanced(53.9)
		Turn.start(short, _rng(seed_value))
		_fields(problems, "from 53.9, seed %d" % seed_value, short,
				{"hunter_active": false, "detection": 54.9})
		var quiet := _state(_natural())
		quiet.detection = 54.0
		_put(quiet, &"EMERGING", false)
		Turn.start(quiet, _rng(seed_value))
		_fields(problems, "harmless, seed %d" % seed_value, quiet,
				{"hunter_active": false, "detection": 54.0})
	return _report(problems)


# T86
func test_t86_a_hunter_replaces_a_returning_world() -> String:
	var problems := []
	var used := []
	var state := _find(_with_advanced.bind(60.0),
			func(tried: GameState, rng: RandomNumberGenerator) -> void:
				used.assign([rng, rng.seed])
				Turn.start(tried, rng),
			func(tried: GameState) -> bool: return _world_returned(tried) and _hunter_arrived(tried))
	if state == null:
		return "no seed brings a return and a Hunter on one turn"
	_same(problems, "lines", _lines(state, 13), [BROADCAST % [1, 1], RETURNED % "KW-01", WARNING])
	_same(problems, "Hunter on the scope",
			state.current_signal.is_hunter and state.current_signal == state.hunter_signal, true)
	_same(problems, "worlds", state.known_worlds.size(), 1)
	_fields(problems, "record", state.known_worlds[0],
			{"last_seen_turn": 13, "seen_stage": &"ADVANCED", "destroyed_turn": 0})
	var second := _rng(used[1])
	second.randf()
	second.randf()
	second.randi_range(0, 0)
	_same(problems, "one of the three estimates",
			state.current_estimate in [&"LOW", &"MODERATE", &"ELEVATED"], true)
	_same(problems, "estimate", state.current_estimate, _replay_return(second)["estimate"])
	Turn.start(state, used[0])
	_fields(problems, "next turn", state, {"turn": 14, "current_estimate": &"HUNTER"})
	return _report(problems)


# --- The endings (R5, R6) ---

# T81
func test_t81_broadcasting_to_the_limit() -> String:
	var problems := []
	# Advanced threats, detection, detection afterwards, whether that ends the game.
	var cases := {
		"a": [1, 99.0, 100.0, true], "b": [1, 98.5, 99.5, false],
		"c": [2, 98.5, 100.0, true], "d": [1, 100.0, 100.0, true],
	}
	for name in cases:
		var case: Array = cases[name]
		for seed_value in range(1, 21):
			var label := "(%s), seed %d" % [name, seed_value]
			var state := _state(_natural())
			state.threats_remaining = 5
			state.detection = case[1]
			for i in case[0]:
				_put(state, &"ADVANCED")
			Turn.start(state, _rng(seed_value))
			_fields(problems, label, state, {
				"turn": 13, "detection": case[2], "resources": 857.0, "game_over": case[3],
				"ending": &"DETECTED" if case[3] else &"", "ending_victory": false,
			})
			var lines := _lines(state, 13)
			_same(problems, label + ": first line", lines.front(), BROADCAST % [case[0], case[0]])
			_same(problems, label + ": the ending is the last line", lines.back() == DISASTER, case[3])
	return _report(problems)


# T82
func test_t82_victory_while_a_world_broadcasts() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _before_the_strike(1, 99.5)
		_put(state, &"ADVANCED")
		var rng := _rng(seed_value)
		var outcome := Strikes.strike(state, RELATIVISTIC, rng)
		_same(problems, label + ": outcome", outcome, &"NEXT_TURN")
		_fields(problems, label + ", after the strike", state,
				{"threats_remaining": 0, "game_over": false, "turn": 12})
		Turn.after_action(state, outcome, rng)
		_fields(problems, label, state, {
			"game_over": true, "ending": &"MISSION_COMPLETE", "ending_victory": true, "turn": 13,
			"detection": 100.0,
		})
		_same(problems, label + ": first line", _lines(state, 13).front(), BROADCAST % [1, 1])
		_same(problems, label + ": last line", _lines(state).back(), VICTORY)
		_same(problems, label + ": destroyed", state.known_worlds[0].destroyed_turn, 0)
	return _report(problems)


# T83
func test_t83_a_strike_that_is_not_the_last() -> String:
	var problems := []
	for broadcasting in [true, false]:
		var label := "broadcasting %s" % broadcasting
		var state := _before_the_strike(5, 99.0)
		if broadcasting:
			_put(state, &"ADVANCED")
		var rng := Helpers.rng_for([QUIET_STRIKE])
		var outcome := Strikes.strike(state, RELATIVISTIC, rng)
		_same(problems, label + ": outcome", outcome, &"NEXT_TURN")
		_fields(problems, label + ", after the strike", state,
				{"detection": 99.0, "threats_remaining": 4, "game_over": false})
		Turn.after_action(state, outcome, rng)
		_fields(problems, label, state, {
			"turn": 13, "game_over": broadcasting, "ending": &"DETECTED" if broadcasting else &"",
			"detection": 100.0 if broadcasting else 99.0,
		})
	return _report(problems)


# T84
func test_t84_the_ghost_project_and_a_broadcast() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _before_the_strike(1, 0.0)
		_put(state, &"ADVANCED")
		Research.reveal_ghost_project(state)
		state.current_research = GHOST_PROJECT.duplicate()
		state.research_progress = 2
		var rng := _rng(seed_value)
		var outcome := Strikes.strike(state, RELATIVISTIC, rng)
		_fields(problems, label + ", after the strike", state,
				{"threats_remaining": 0, "game_over": false})
		state.detection = 99.0
		Turn.after_action(state, outcome, rng)
		_fields(problems, label, state, {
			"turn": 13, "threats_remaining": 1, "game_over": true, "ending": &"DETECTED",
		})
	return _report(problems)


# --- What puts a world on the list (R5) ---

## Resolves the action on a fresh state without the next turn, and checks its outcome and
## the records on the list afterwards. The action is given the state and the generator.
func _check_list(problems: Array, label: String, state: GameState, action: Callable, draws: Array,
		outcome: StringName, expected: Array) -> void:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("%s: no seed gives its rolls" % label)
		return
	_same(problems, label + ": outcome", action.call(state, rng), outcome)
	_same(problems, label + ": turn", state.turn, 12)
	_same(problems, label + ": records", _records(state), expected)
	_same(problems, label + ": lines about the list", _lines(state).filter(
			func(line: String) -> bool: return line.contains("KW-") or line.contains("nown world")), [])


## Makes the choice after a miss, on a state in which none is pending yet.
func _choose_after_a_miss(state: GameState, rng: RandomNumberGenerator, choice: StringName) -> StringName:
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	return Strikes.choose_after_failure(state, choice, rng)


func _strike(state: GameState, rng: RandomNumberGenerator) -> StringName:
	return Strikes.strike(state, RELATIVISTIC, rng)


func _probe(state: GameState, rng: RandomNumberGenerator) -> StringName:
	return Reconnaissance.use(state, &"STEALTH_PROBE", rng)


# T85, the first group
func test_t85_a_civilization_left_alone_is_added() -> String:
	var problems := []
	for hostile in [false, true]:
		# Action, detection before it, draws, outcome.
		for case in [
			[Archive.take_no_action, 0.0, [], &"NEXT_TURN"],
			[_choose_after_a_miss.bind(WAIT), 0.0, [], &"NEXT_TURN"],
			[_choose_after_a_miss.bind(WAIT), 90.0, [], &"GAME_OVER"],
			[_choose_after_a_miss.bind(EMERGENCY), 0.0, [ANY_DAMAGE, _hit_roll(86, 100)], &"NEXT_TURN"],
			[_choose_after_a_miss.bind(EMERGENCY), 90.0, [ANY_DAMAGE, _hit_roll(86, 100)], &"GAME_OVER"],
		]:
			var label := "hostile %s, %s, detection %d" % [hostile, case[0], case[1]]
			# Powerful and advanced, so that the emergency collapse has 85% and can miss.
			var target := _threat() if hostile else _harmless()
			target.is_powerful = true
			target.traits.assign([TECHNOLOGICALLY_ADVANCED])
			var state := _state(target)
			state.detection = case[1]
			_check_list(problems, label, state, case[0], case[2], case[3], [{
				"number": 1, "signal_data": target.to_dict(), "first_turn": 12, "last_seen_turn": 12,
				"stage": &"EMERGING", "seen_stage": &"EMERGING", "destroyed_turn": 0,
				"read_distance": 53 if hostile else 83,
			}])
			_same(problems, label + ": over", state.game_over, case[3] == &"GAME_OVER")
			_same(problems, label + ": a missed collapse",
					_lines(state).has(COLLAPSE_MISSED), not case[2].is_empty())
	return _report(problems)


# T85, the other actions on a civilization
func test_t85_other_actions_on_a_civilization_add_nothing() -> String:
	var problems := []
	for hostile in [false, true]:
		for case in [
			[_strike, [QUIET_STRIKE, _hit_roll(1, 90)], &"NEXT_TURN"],
			[_strike, [QUIET_STRIKE, _hit_roll(91, 100)], &"CHOICE_PENDING"],
			[_choose_after_a_miss.bind(EMERGENCY), [ANY_DAMAGE], &"NEXT_TURN"],
			[_probe, [], &"PLAYER_ACTS"],
		]:
			var label := "hostile %s, %s, %s" % [hostile, case[0], case[2]]
			var state := _state(_threat() if hostile else _harmless())
			_check_list(problems, label, state, case[0], case[1], case[2], [])
			# Every one of them costs something, so it was not refused.
			_same(problems, label + ": accepted", state.log_entries.size() > 0
					and state.resources != 850.0, true)
			_same(problems, label + ": missed collapse", _lines(state).has(COLLAPSE_MISSED), false)
	return _report(problems)


# T85, what is never added when it is left alone
func test_t85_other_signals_left_alone_add_nothing() -> String:
	var problems := []
	for action in [Archive.take_no_action, _choose_after_a_miss.bind(WAIT)]:
		var states := {
			"natural source": _state(_natural()), "Hunter": _state(_hunter()),
			"returning world": _returned(&"DEVELOPING"),
		}
		_same(problems, "the Hunter is a civilization",
				states["Hunter"].current_signal.is_civilization, true)
		for name in states:
			var state: GameState = states[name]
			var before := _records(state)
			_same(problems, "%s: records before" % name, before.size(),
					1 if name == "returning world" else 0)
			_check_list(problems, "%s, %s" % [name, action], state, action, [], &"NEXT_TURN", before)
	return _report(problems)


# T85, the teleport and the anomalies
func test_t85_the_teleport_and_anomalies_add_nothing() -> String:
	var problems := []
	var hunted := _state(_hunter())
	hunted.owned_upgrades = {TELEPORT: true}
	_check_list(problems, "teleport", hunted,
			func(state: GameState, _rng_unused: RandomNumberGenerator) -> StringName:
				return InternalSecurity.emergency_teleport(state),
			[], &"NEXT_TURN", [])
	# Anomaly, choice, outcome of a low roll and of a high one (anomalies.md R8 to R10).
	for case in [
		[&"GHOST_SIGNAL", &"INVESTIGATE", &"NEXT_TURN", &"NEXT_TURN"],
		[&"GHOST_SIGNAL", &"IGNORE", &"NEXT_TURN", &"NEXT_TURN"],
		[&"SPY_PROBE", &"ATTACK", &"NEXT_TURN", &"NEXT_TURN"],
		[&"SPY_PROBE", &"IGNORE", &"GAME_OVER", &"NEXT_TURN"],
		[&"SPY_PROBE", &"CONTACT", &"NEXT_TURN", &"GAME_OVER"],
		[&"TOMB_WORLD", &"DESTROY", &"NEXT_TURN", &"NEXT_TURN"],
		[&"TOMB_WORLD", &"IGNORE", &"NEXT_TURN", &"NEXT_TURN"],
		[&"TOMB_WORLD", &"INVESTIGATE", &"GAME_OVER", &"GAME_OVER"],
	]:
		for high in [false, true]:
			var choose := func(state: GameState, rng: RandomNumberGenerator) -> StringName:
				return Anomalies.choose(state, case[1], rng)
			_check_list(problems, "%s, %s, high %s" % [case[0], case[1], high],
					_state(Anomalies.create(case[0], _rng(1))), choose, [HIGH if high else LOW],
					case[3] if high else case[2], [])
	return _report(problems)


# T87
func test_t87_back_on_the_next_turn_only_if_it_has_developed() -> String:
	var problems := []
	var returned := []
	for seed_value in range(1, 1001):
		var state := _state(_threat())
		var rng := _rng(seed_value)
		Turn.after_action(state, Archive.take_no_action(state, rng), rng)
		if not _world_returned(state):
			continue
		returned.append(seed_value)
		var label := "seed %d" % seed_value
		_same(problems, label + ": turn", state.turn, 13)
		_same(problems, label + ": worlds", state.known_worlds.size(), 1)
		_fields(problems, label + ": record", state.known_worlds[0], {
			"first_turn": 12, "last_seen_turn": 13, "stage": &"DEVELOPING", "seen_stage": &"DEVELOPING",
		})
		_same(problems, label + ": world on the scope", state.current_signal.known_world, 1)
	_same(problems, "seeds with a return", returned.size(), 54)
	_same(problems, "the first of them", returned.front(), 29)
	return _report(problems)


# --- Which worlds can return (R4, step 3) ---

## Starts the next turn, whose first rolls are these. Adds a problem if no seed gives them.
func _start_with(problems: Array, state: GameState, draws: Array) -> void:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed gives %s" % [draws])
		return
	Turn.start(state, rng)


## Nothing came back: an ordinary signal, no line of a return.
func _check_ordinary(problems: Array, label: String, state: GameState) -> void:
	_fields(problems, label, state.current_signal,
			{"known_world": 0, "is_event": false, "is_hunter": false})
	_same(problems, label + ": return lines", _return_lines(state), [])


# T90
func test_t90_a_due_world_beside_one_seen_advanced() -> String:
	var problems := []
	for draws in [[PLAIN, BACK], [PLAIN, AWAY, BELOW_20]]:
		var returns: bool = draws.size() == 2
		var label := "(a)" if returns else "(b)"
		var state := _state(_natural())
		_put_seen(state, &"ADVANCED")
		# The seed of (a) reads the true distance, 40, so the world starts with another one.
		_put(state, &"ADVANCED").read_distance = 47
		var expected := _records(state)
		_start_with(problems, state, draws)
		if returns:
			expected[1]["last_seen_turn"] = 13
			expected[1]["seen_stage"] = &"ADVANCED"
			expected[1]["read_distance"] = _reading(state.current_signal)
			_same(problems, label + " world on the scope", state.current_signal.known_world, 2)
		else:
			_check_ordinary(problems, label, state)
		_same(problems, label + " records", _records(state), expected)
		_same(problems, label + " detection", state.detection, 2.0)
	return _report(problems)


# T91
func test_t91_none_due_some_advanced() -> String:
	var problems := []
	# Draws after the anomaly's, and the world that returns.
	for case in [[[BELOW_20, _pick(0, 2)], 1], [[BELOW_20, _pick(1, 2)], 4], [[REST], 0]]:
		var label := "world %d" % case[1]
		var state := _state(_natural())
		_put_seen(state, &"ADVANCED")
		_put_seen(state, &"DEVELOPING")
		_put(state, &"EMERGING", false)
		_put_seen(state, &"ADVANCED")
		_start_with(problems, state, [STAY, PLAIN] + case[0])
		if case[1] == 0:
			_check_ordinary(problems, label, state)
		else:
			_same(problems, label, state.current_signal.known_world, case[1])
			_same(problems, label + ": return lines", _return_lines(state), [RETURNED % ("KW-0%d" % case[1])])
	return _report(problems)


func _put_undeveloped(state: GameState) -> void:
	_put(state)
	_put_seen(state, &"DEVELOPING")


# T92
func test_t92_no_return_draw_while_threats_are_undeveloped() -> String:
	var problems := []
	var state := _state(_natural())
	_put_undeveloped(state)
	var before := _records(state)
	_start_with(problems, state, [STAY, STAY, PLAIN, BELOW_20])
	_check_ordinary(problems, "(a)", state)
	_same(problems, "(a) records", _records(state), before)
	var kept := 0
	for seed_value in range(1, 401):
		var empty_rng := _rng(seed_value)
		var growth := [empty_rng.randf(), empty_rng.randf()]
		if growth.min() < 0.10:
			continue
		kept += 1
		var label := "(b) seed %d" % seed_value
		var full := _state(_natural())
		_put_undeveloped(full)
		var empty := _state(_natural())
		var rng := _rng(seed_value)
		Turn.start(full, rng)
		Turn.start(empty, empty_rng)
		_same(problems, label + ": rng.state", rng.state, empty_rng.state)
		_same(problems, label + ": state", _without_worlds(full), _without_worlds(empty))
	_same(problems, "(b) seeds kept", kept, 322)
	return _report(problems)


# T93
func test_t93_the_pick_among_several_due_worlds() -> String:
	var problems := []
	for i in 2:
		var state := _state(_natural())
		_put(state, &"DEVELOPING")
		_put_seen(state, &"ADVANCED")
		_put(state, &"ADVANCED", true, 0, &"DEVELOPING")
		_start_with(problems, state, [STAY, PLAIN, BACK, _pick(i, 2)])
		_same(problems, "pick %d" % i, state.current_signal.known_world, [1, 3][i])
	return _report(problems)


# T94
func test_t94_once_for_each_new_stage() -> String:
	var problems := []
	var state := _state(_natural())
	_put(state)
	# Draws, whether the world returns, its stage and its seen stage after the turn.
	for case in [
		[[GROW, PLAIN, BACK], true, &"DEVELOPING"],
		[[STAY, PLAIN, BELOW_20], false, &"DEVELOPING"],
		[[GROW, PLAIN, BACK], true, &"ADVANCED"],
		[[PLAIN, REST], false, &"ADVANCED"],
		[[PLAIN, BELOW_20], true, &"ADVANCED"],
	]:
		var before := _return_lines(state).size()
		_start_with(problems, state, case[0])
		var label := "turn %d" % state.turn
		_same(problems, label + ": known_world", state.current_signal.known_world, 1 if case[1] else 0)
		_same(problems, label + ": anomaly", state.active_event, null)
		_same(problems, label + ": new return lines", _return_lines(state).size() - before,
				1 if case[1] else 0)
		_fields(problems, label, state.known_worlds[0], {"stage": case[2], "seen_stage": case[2]})
		if case[1]:
			_same(problems, label + ": last seen", state.known_worlds[0].last_seen_turn, state.turn)
	_same(problems, "last turn", state.turn, 17)
	_same(problems, "detection", state.detection, 3.0)
	return _report(problems)


# --- Whole runs (R9) ---

## The policy of T88, with the turn that follows. Returns whether it was accepted.
func _spare(state: GameState, rng: RandomNumberGenerator) -> bool:
	var outcome: StringName
	if state.active_event != null:
		outcome = Anomalies.choose(state, &"IGNORE", rng)
	else:
		outcome = Archive.take_no_action(state, rng)
	Turn.after_action(state, outcome, rng)
	return outcome != &"PLAYER_ACTS"


# T88. As in T33, the second game is read between the actions.
func test_t88_same_seed_same_run_with_sparing() -> String:
	var full_run := FullRun.new()
	var returns := 0
	var logs := {}
	for seed_value in range(1, 11):
		var rngs: Array[RandomNumberGenerator] = [_rng(seed_value), _rng(seed_value)]
		var states: Array[GameState] = [GameState.new(), GameState.new()]
		for i in 2:
			Turn.new_game(states[i], rngs[i])
		while true:
			var label := "seed %d, turn %d" % [seed_value, states[0].turn]
			var snapshot := states[0].snapshot()
			if not snapshot.has("known_worlds"):
				return "the snapshot has no known worlds"
			if snapshot != states[1].snapshot():
				return "%s: the states differ" % label
			if rngs[0].state != rngs[1].state:
				return "%s: the generators differ" % label
			if states[0].game_over:
				break
			if states[0].turn > T88_TURN_LIMIT:
				return "%s: the game does not end" % label
			full_run._read_everything(states[1])
			KnownWorlds.panel_entries(states[1])
			KnownWorlds.readout_values(states[1])
			for i in 2:
				if not _spare(states[i], rngs[i]):
					return "%s: the action was refused" % label
		returns += 1 if _world_returned(states[0]) else 0
		logs[str(states[0].log_entries)] = true
	if returns == 0:
		return "no known world returned in any of the runs"
	return "" if logs.size() > 1 else "all ten runs have the same log"
