extends RefCounted
## Checks the stability step and the five security actions against
## hub/specs/internal_security.md. T-numbers are that spec's tests. Nothing here
## starts the next turn, so a teleport is checked up to that point.

const Security := preload("res://scripts/sim/internal_security.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

const PENALTY := "Low internal stability increased detection level by %s!"
const UPGRADED := "Signal scramblers upgraded."
const MAXIMUM := "Signal scramblers are at maximum level."
const ESTABLISHED := "Secret police established. Internal stability increased."
const ALREADY := "Secret police are already active."
const POOR := "Not enough resources."
const FOUND := "Retrieval team recovered materials worth %d resources!"
const NOTHING_FOUND := "Retrieval team found nothing of value."
const DECOY_BUILT := "Constructed one high-energy decoy."
const DECOY_POOR := "Not enough resources to build a decoy."
const TELEPORTED := "Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society."
const NO_TELEPORT := "Cannot activate teleport. Check resources or if it has already been used."

const ACTIONS := ["scramblers", "police", "retrieval", "decoy", "teleport"]
const NOTHING := [{"randf": [0.6, 1.0]}]

## Made with the prototype's expression in Python (T44). One list for each
## scrambler level, for stability 79, 69, 59 and 49 down to 0.
const PENALTY_TENTHS := [
	[1, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 11, 11, 11, 12, 12, 13, 14, 14, 14, 15, 16, 16, 16, 17, 18, 18, 19, 19, 19, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30, 30, 31, 31, 32, 32, 33, 34, 34, 35, 35, 35, 36, 36, 37, 38, 38, 39, 39, 40, 40],
	[1, 1, 2, 2, 2, 3, 3, 4, 4, 5, 6, 6, 6, 7, 8, 8, 9, 9, 9, 10, 11, 11, 11, 12, 12, 13, 14, 14, 14, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30, 30, 31, 31, 32, 32, 33, 34, 34, 35, 35],
	[1, 1, 1, 2, 2, 3, 4, 4, 4, 5, 6, 6, 6, 7, 8, 8, 9, 9, 9, 10, 10, 11, 11, 12, 12, 13, 14, 14, 15, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30],
	[1, 1, 1, 2, 2, 3, 4, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 10, 11, 11, 12, 12, 13, 14, 14, 15, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25],
]


# --- Set-up ---

## The start the spec gives for its tests.
func _state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 6
	state.resources = 850.0
	state.detection = 10.0
	state.threats_remaining = 10
	state.current_signal = _signal()
	return state


func _signal() -> SignalData:
	var target := SignalDataScript.new()
	target.phase = &"RED_SHIFT"
	target.source = &"GAS_GIANT"
	target.signal_type = &"NATURAL"
	target.distance = 40
	return target


func _with_upgrades() -> GameState:
	var state := _state()
	state.owned_upgrades[DECOYS_UPGRADE] = true
	state.owned_upgrades[TELEPORT_UPGRADE] = true
	return state


## The spec's HUNTER state.
func _hunter_state() -> GameState:
	var state := _with_upgrades()
	state.secret_police_active = true
	_add_hunter(state)
	return state


func _add_hunter(state: GameState) -> void:
	var hunter := _signal()
	hunter.is_hunter = true
	hunter.is_threat = true
	state.current_signal = hunter
	state.hunter_signal = hunter
	state.hunter_active = true
	state.hunter_turns_remaining = 5


func _anomaly(type: StringName) -> SignalData:
	var anomaly := SignalDataScript.new()
	anomaly.is_event = true
	anomaly.anomaly_type = type
	return anomaly


## Sets fields by name and returns the state.
func _with(state: GameState, values: Dictionary) -> GameState:
	for field in values:
		state.set(field, values[field])
	return state


func _decay(amount: int) -> Array:
	return [{"randi": [1, 3], "in": [amount, amount]}]


## The decay with the secret police active. "POLICE-n" in the spec.
func _police(amount: int) -> Array:
	return [{"randi": [0, 1], "in": [amount, amount]}]


func _found(amount: int) -> Array:
	return [{"randf": [0.0, 0.6]}, {"randi": [20, 80], "in": [amount, amount]}]


# --- Checks. Each returns "" or what is wrong. ---

func _ask(action: String, state: GameState) -> StringName:
	match action:
		"scramblers":
			return Security.scrambler_refusal(state)
		"police":
			return Security.secret_police_refusal(state)
		"retrieval":
			return Security.retrieval_refusal(state)
		"decoy":
			return Security.decoy_refusal(state)
	return Security.teleport_refusal(state)


func _do(action: String, state: GameState, rng: RandomNumberGenerator) -> StringName:
	match action:
		"scramblers":
			return Security.upgrade_scramblers(state)
		"police":
			return Security.establish_secret_police(state)
		"retrieval":
			return Security.deploy_retrieval_team(state, rng)
		"decoy":
			return Security.build_decoy(state)
	return Security.emergency_teleport(state)


## The action is allowed, makes exactly these draws, changes exactly these fields
## and logs exactly these lines.
func _accept(state: GameState, action: String, changes: Dictionary, lines: Array, draws := []) -> String:
	return _act(state, action, &"", changes, lines, draws)


## The action is refused for this reason, makes no draw and changes nothing. The
## line is "" if none is logged.
func _refuse(state: GameState, action: String, reason: StringName, line := "") -> String:
	return _act(state, action, reason, {}, [] if line == "" else [line], [])


func _act(state: GameState, action: String, reason: StringName, changes: Dictionary,
		lines: Array, draws: Array) -> String:
	var before := state.snapshot()
	var asked := _ask(action, state)
	if asked != reason:
		return "%s: the reason is '%s', not '%s'" % [action, asked, reason]
	if state.snapshot() != before:
		return "%s: asking changed the state" % action
	var rng := Helpers.rng_for(draws)
	if rng == null:
		return "no seed gives the draws %s" % [draws]
	var outcome := _do(action, state, rng)
	var expected := &"NEXT_TURN" if action == "teleport" and reason == &"" else &"PLAYER_ACTS"
	if outcome != expected:
		return "%s: returned %s" % [action, outcome]
	var problem := _compare(state, before, changes, lines)
	if problem == "":
		problem = _check_draws(rng, draws)
	return "" if problem == "" else "%s: %s" % [action, problem]


## The same for a stability step.
func _step(state: GameState, changes: Dictionary, lines: Array, draws := []) -> String:
	var before := state.snapshot()
	var rng := Helpers.rng_for(draws)
	if rng == null:
		return "no seed gives the draws %s" % [draws]
	Security.stability_step(state, rng)
	var problem := _compare(state, before, changes, lines)
	return problem if problem != "" else _check_draws(rng, draws)


## Every field is as before, apart from the changes and the lines added to the log.
func _compare(state: GameState, before: Dictionary, changes: Dictionary, lines: Array) -> String:
	var expected := before.duplicate()
	expected.merge(changes, true)
	expected["log_entries"] = before["log_entries"].duplicate()
	for line in lines:
		expected["log_entries"].append({"turn": before["turn"], "message": line})
	var after := state.snapshot()
	for field in expected:
		var same: bool
		if after[field] is float:
			same = is_equal_approx(after[field], expected[field])
		else:
			same = after[field] == expected[field]
		if not same:
			return "%s is %s, not %s" % [field, after[field], expected[field]]
	return ""


## The generator is where a second one is after just these draws.
func _check_draws(rng: RandomNumberGenerator, draws: Array) -> String:
	var other := Helpers.rng_for(draws)
	for draw in draws:
		if draw.has("randf"):
			other.randf()
		else:
			other.randi_range(draw["randi"][0], draw["randi"][1])
	return "" if rng.state == other.state else "did not make exactly the draws %s" % [draws]


## The first problem in a list, with its position from 1, or "".
func _first_problem(results: Array) -> String:
	for i in results.size():
		if results[i] != "":
			return "check %d: %s" % [i + 1, results[i]]
	return ""


# --- The stability step ---

# T2. The decay comes after the penalty, so detection does not depend on its roll.
func test_penalty_table() -> String:
	var table := {
		100: [0.0, 0.0, 0.0, 0.0],
		80: [0.0, 0.0, 0.0, 0.0],
		79: [0.05, 0.0, 0.0, 0.0],
		60: [1.0, 0.5, 0.0, 0.0],
		40: [2.0, 1.5, 1.0, 0.5],
		20: [3.0, 2.5, 2.0, 1.5],
		0: [4.0, 3.5, 3.0, 2.5],
	}
	for stability in table:
		for level in 4:
			var penalty: float = table[stability][level]
			var state := _with(_state(), {
				"secret_police_active": true, "internal_stability": stability, "scrambler_level": level,
			})
			if absf(Security.detection_penalty(state) - penalty) > 0.0001:
				return "stability %d, level %d: penalty %s" % [stability, level, Security.detection_penalty(state)]
			var rng := RandomNumberGenerator.new()
			rng.seed = stability + level
			var second := RandomNumberGenerator.new()
			second.seed = stability + level
			Security.stability_step(state, rng)
			if absf(state.detection - 10.0 - penalty) > 0.0001:
				return "stability %d, level %d: detection %s" % [stability, level, state.detection]
			if state.internal_stability != maxi(stability - second.randi_range(0, 1), 0):
				return "stability %d, level %d: stability is %d after the decay" \
						% [stability, level, state.internal_stability]
			if state.log_entries.size() != (1 if penalty > 0.0 else 0):
				return "stability %d, level %d: logged %s" % [stability, level, state.log_entries]
	return ""


# T3
func test_penalty_line() -> String:
	var results := []
	for case in [[79, 0, 10.05, "0.1"], [60, 0, 11.0, "1"], [40, 0, 12.0, "2"], [40, 3, 10.5, "0.5"]]:
		for fall in [0, 1]:
			var state := _with(_state(), {
				"secret_police_active": true, "internal_stability": case[0], "scrambler_level": case[1],
			})
			results.append(_step(state, {"detection": case[2], "internal_stability": case[0] - fall},
					[PENALTY % case[3]], _police(fall)))
	return _first_problem(results)


# T4
func test_penalty_stops_at_the_maximum() -> String:
	for fall in [0, 1]:
		var values := {"secret_police_active": true, "internal_stability": 60, "detection": 99.5}
		var high := _with(_state(), values)
		values["detection"] = 98.5
		var problem := _first_problem([
			_step(high, {"detection": 100.0, "internal_stability": 60 - fall},
					[PENALTY % "1"], _police(fall)),
			_step(_with(_state(), values), {"detection": 99.5, "internal_stability": 60 - fall},
					[PENALTY % "1"], _police(fall)),
		])
		if problem != "":
			return "decay %d: %s" % [fall, problem]
		if high.detection != 100.0:
			return "detection is not exactly 100"
	return ""


# T5
func test_each_scrambler_level_is_worth_ten_stability() -> String:
	var results := []
	for case in [[70, 1], [60, 2], [50, 3]]:
		for fall in [0, 1]:
			var values := {
				"secret_police_active": true, "internal_stability": case[0], "scrambler_level": case[1],
			}
			results.append(_step(_with(_state(), values),
					{"internal_stability": case[0] - fall}, [], _police(fall)))
			values["internal_stability"] = case[0] - 1
			results.append(_step(_with(_state(), values),
					{"internal_stability": case[0] - 1 - fall, "detection": 10.05},
					[PENALTY % "0.1"], _police(fall)))
	return _first_problem(results)


# T6
func test_penalty_comes_before_decay() -> String:
	var state := _state()
	return _first_problem([
		_step(state, {"internal_stability": 77}, [], _decay(3)),
		# From 77, not from 74. The float is just under 0.15, so it reads 0.1.
		_step(state, {"internal_stability": 74, "detection": 10.15}, [PENALTY % "0.1"], _decay(3)),
	])


# T7, T8
func test_decay_starts_on_turn_2() -> String:
	return _first_problem([
		_step(_with(_state(), {"turn": 1}), {}, []),
		_step(_with(_state(), {"turn": 2}), {"internal_stability": 79}, [], _decay(1)),
		_step(_with(_state(), {"turn": 2}), {"internal_stability": 78}, [], _decay(2)),
		_step(_with(_state(), {"turn": 2}), {"internal_stability": 77}, [], _decay(3)),
	])


# R5: the penalty has no turn condition.
func test_penalty_on_turn_1() -> String:
	return _step(_with(_state(), {"turn": 1, "internal_stability": 60}), {"detection": 11.0}, [PENALTY % "1"])


# T9
func test_secret_police_slow_the_decay() -> String:
	for seed_value in range(1, 6):
		var state := _with(_state(), {"secret_police_active": true})
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var second := RandomNumberGenerator.new()
		second.seed = seed_value
		var expected := 80
		for i in 50:
			Security.stability_step(state, rng)
			expected -= second.randi_range(0, 1)
			if state.internal_stability != expected:
				return "seed %d, step %d: stability is %d, not %d" \
						% [seed_value, i + 1, state.internal_stability, expected]
		if expected < 30 or expected > 80:
			return "seed %d: stability ends at %d" % [seed_value, expected]
		if rng.state != second.state:
			return "seed %d: not exactly one roll a step" % seed_value
	return ""


# T45, T46. _step also checks that this one roll was made.
func test_police_decay_from_turn_2() -> String:
	var results := []
	for turn in [2, 6]:
		for case in [[0, 80], [1, 79]]:
			results.append(_step(_with(_state(), {"turn": turn, "secret_police_active": true}),
					{"internal_stability": case[1]}, [], _police(case[0])))
	return _first_problem(results)


# T47. Without draws _step expects an untouched generator.
func test_no_police_decay_on_turn_1() -> String:
	var results := []
	for stability in [80, 100]:
		results.append(_step(_with(_state(), {
			"turn": 1, "secret_police_active": true, "internal_stability": stability,
		}), {}, []))
	return _first_problem(results)


# T48
func test_police_decay_stops_at_zero() -> String:
	return _step(_with(_state(), {"secret_police_active": true, "internal_stability": 0}),
			{"internal_stability": 0, "detection": 14.0}, [PENALTY % "4"], _police(1))


# T49
func test_share_of_each_police_decay() -> String:
	const TOTAL := 2000
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var state := _with(_state(), {"secret_police_active": true})
	var counts := {0: 0, 1: 0}
	for i in TOTAL:
		state.internal_stability = 100
		Security.stability_step(state, rng)
		var fall := 100 - state.internal_stability
		if not counts.has(fall):
			return "stability fell by %d" % fall
		counts[fall] += 1
	for fall in counts:
		if not Helpers.share_ok(counts[fall], TOTAL, 0.5, 0.05):
			return "falls: %s" % counts
	return ""


# T51
func test_penalty_comes_before_the_police_decay() -> String:
	var state := _with(_state(), {"secret_police_active": true})
	return _first_problem([
		_step(state, {"internal_stability": 79}, [], _police(1)),
		# From 79, not from 78.
		_step(state, {"internal_stability": 78, "detection": 10.05}, [PENALTY % "0.1"], _police(1)),
	])


# T10
func test_decay_stops_at_zero() -> String:
	return _first_problem([
		_step(_with(_state(), {"internal_stability": 2}),
				{"internal_stability": 0, "detection": 13.9}, [PENALTY % "3.9"], _decay(3)),
		_step(_with(_state(), {"internal_stability": 0}),
				{"detection": 14.0}, [PENALTY % "4"], [{"randi": [1, 3], "in": [1, 3]}]),
	])


# T11
func test_share_of_each_decay() -> String:
	const TOTAL := 20000
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var state := _state()
	var counts := {1: 0, 2: 0, 3: 0}
	for i in TOTAL:
		state.internal_stability = 80
		Security.stability_step(state, rng)
		var fall := 80 - state.internal_stability
		if not counts.has(fall):
			return "stability fell by %d" % fall
		counts[fall] += 1
	for fall in counts:
		if not Helpers.share_ok(counts[fall], TOTAL, 0.333):
			return "falls: %s" % counts
	return ""


# T44
func test_penalty_text_in_all_260_cases() -> String:
	var checked := 0
	var whole := 0
	for level in 4:
		var highest := 79 - 10 * level
		if PENALTY_TENTHS[level].size() != highest + 1:
			return "level %d has %d entries" % [level, PENALTY_TENTHS[level].size()]
		for i in PENALTY_TENTHS[level].size():
			var tenths: int = PENALTY_TENTHS[level][i]
			@warning_ignore("integer_division")
			var text := "%d" % (tenths / 10) if tenths % 10 == 0 else "%d.%d" % [tenths / 10, tenths % 10]
			whole += 0 if text.contains(".") else 1
			var state := _with(_state(), {
				"secret_police_active": true, "internal_stability": highest - i, "scrambler_level": level,
			})
			var rng := RandomNumberGenerator.new()
			rng.seed = i
			var second := RandomNumberGenerator.new()
			second.seed = i
			second.randi_range(0, 1)
			Security.stability_step(state, rng)
			if state.log_entries != [{"turn": 6, "message": PENALTY % text}]:
				return "stability %d, level %d: logged %s, not %s" % [highest - i, level, state.log_entries, text]
			if rng.state != second.state:
				return "stability %d, level %d: not exactly one roll" % [highest - i, level]
			checked += 1
	return "" if checked == 260 and whole == 28 else "checked %d cases, %d without a decimal" % [checked, whole]


func test_penalty_text_of_zero() -> String:
	return "" if Security.penalty_text(0.0) == "0" else Security.penalty_text(0.0)


# --- Scramblers, secret police, retrieval team, decoy ---

# T12
func test_scramblers() -> String:
	var state := _state()
	return _first_problem([
		_accept(state, "scramblers", {"scrambler_level": 1, "resources": 775.0}, [UPGRADED]),
		_accept(state, "scramblers", {"scrambler_level": 2, "resources": 700.0}, [UPGRADED]),
		_accept(state, "scramblers", {"scrambler_level": 3, "resources": 625.0}, [UPGRADED]),
		_refuse(state, "scramblers", &"MAXIMUM_LEVEL", MAXIMUM),
	])


# T13, T32
func test_scramblers_resources() -> String:
	return _first_problem([
		_accept(_with(_state(), {"resources": 75.0}), "scramblers",
				{"scrambler_level": 1, "resources": 0.0}, [UPGRADED]),
		_refuse(_with(_state(), {"resources": 74.9}), "scramblers", &"NOT_ENOUGH_RESOURCES", POOR),
		_refuse(_with(_state(), {"resources": 0.0, "scrambler_level": 3}), "scramblers",
				&"MAXIMUM_LEVEL", MAXIMUM),
	])


# T14
func test_secret_police() -> String:
	var state := _with(_state(), {"internal_stability": 50})
	return _first_problem([
		_accept(state, "police",
				{"internal_stability": 70, "resources": 700.0, "secret_police_active": true}, [ESTABLISHED]),
		_refuse(state, "police", &"ALREADY_ACTIVE", ALREADY),
	])


# T15, T32
func test_secret_police_limits() -> String:
	return _first_problem([
		_accept(_state(), "police",
				{"internal_stability": 100, "resources": 700.0, "secret_police_active": true}, [ESTABLISHED]),
		_accept(_with(_state(), {"internal_stability": 90}), "police",
				{"internal_stability": 100, "resources": 700.0, "secret_police_active": true}, [ESTABLISHED]),
		_refuse(_with(_state(), {"resources": 149.9}), "police", &"NOT_ENOUGH_RESOURCES", POOR),
		_accept(_with(_state(), {"resources": 150.0}), "police",
				{"internal_stability": 100, "resources": 0.0, "secret_police_active": true}, [ESTABLISHED]),
		_refuse(_with(_state(), {"resources": 0.0, "secret_police_active": true}), "police",
				&"ALREADY_ACTIVE", ALREADY),
	])


# T16, T17
func test_retrieval() -> String:
	return _first_problem([
		_accept(_state(), "retrieval", {"resources": 820.0}, [FOUND % 20], _found(20)),
		_accept(_state(), "retrieval", {"resources": 880.0}, [FOUND % 80], _found(80)),
		_accept(_state(), "retrieval", {"resources": 837.0}, [FOUND % 37], _found(37)),
		_accept(_state(), "retrieval", {"resources": 800.0}, [NOTHING_FOUND], NOTHING),
	])


# T18
func test_retrieval_chance_limit() -> String:
	return _first_problem([
		_accept(_state(), "retrieval", {"resources": 850.0}, [FOUND % 50],
				[{"randf": [0.55, 0.6]}, {"randi": [20, 80], "in": [50, 50]}]),
		_accept(_state(), "retrieval", {"resources": 800.0}, [NOTHING_FOUND], [{"randf": [0.6, 0.65]}]),
	])


# T19, T32
func test_retrieval_resources() -> String:
	return _first_problem([
		_accept(_with(_state(), {"resources": 50.0}), "retrieval", {"resources": 0.0}, [NOTHING_FOUND], NOTHING),
		_refuse(_with(_state(), {"resources": 49.9}), "retrieval", &"NOT_ENOUGH_RESOURCES", POOR),
	])


# T20
func test_retrieval_five_times_in_one_turn() -> String:
	var state := _state()
	var results := []
	for i in 5:
		results.append(_accept(state, "retrieval", {"resources": 800.0 - 50.0 * i}, [NOTHING_FOUND], NOTHING))
	if state.resources != 600.0 or state.turn != 6 or state.retrieval_teams != 1:
		results.append("resources %s, turn %d, teams %d" % [state.resources, state.turn, state.retrieval_teams])
	return _first_problem(results)


# T21
func test_retrieval_shares() -> String:
	const TOTAL := 20000
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var state := _state()
	var amounts := []
	for i in TOTAL:
		state.resources = 850.0
		Security.deploy_retrieval_team(state, rng)
		if state.resources != 800.0:
			amounts.append(state.resources - 800.0)
	if not Helpers.share_ok(amounts.size(), TOTAL, 0.6):
		return "%d successes in %d" % [amounts.size(), TOTAL]
	var sum := 0.0
	for amount in amounts:
		sum += amount
	if absf(sum / amounts.size() - 50.0) > 1.0:
		return "the mean is %s" % (sum / amounts.size())
	if amounts.min() != 20.0 or amounts.max() != 80.0:
		return "amounts from %s to %s" % [amounts.min(), amounts.max()]
	return ""


# T22, T32
func test_decoy_needs_the_upgrade() -> String:
	var state := _state()
	var results := [_refuse(state, "decoy", &"NOT_OWNED")]
	# A project does not count until it is finished.
	_with(state, {"current_research": DECOYS_UPGRADE.duplicate(), "research_progress": 2})
	results.append(_refuse(state, "decoy", &"NOT_OWNED"))
	_with(state, {"current_research": [], "research_progress": 0})
	state.owned_upgrades[DECOYS_UPGRADE] = true
	results.append(_accept(state, "decoy", {"decoys": 1, "resources": 750.0}, [DECOY_BUILT]))
	return _first_problem(results)


# T23, T32
func test_ten_decoys() -> String:
	var state := _with(_state(), {"resources": 1000.0})
	state.owned_upgrades[DECOYS_UPGRADE] = true
	var results := []
	for i in 10:
		results.append(_accept(state, "decoy",
				{"decoys": i + 1, "resources": 900.0 - 100.0 * i}, [DECOY_BUILT]))
	results.append(_refuse(state, "decoy", &"NOT_ENOUGH_RESOURCES", DECOY_POOR))
	results.append(_refuse(_with(_state(), {"resources": 0.0}), "decoy", &"NOT_OWNED"))
	return _first_problem(results)


# --- Emergency teleport ---

## What an accepted teleport changes, besides resources and stability.
func _teleport_changes(resources: float, stability: int) -> Dictionary:
	return {
		"resources": resources, "internal_stability": stability, "teleport_used": true,
		"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0,
	}


# T25, without the next turn
func test_teleport_works_once() -> String:
	var state := _with(_hunter_state(), {"decoys": 2})
	var results := [_accept(state, "teleport", _teleport_changes(600.0, 60), [TELEPORTED])]
	_add_hunter(state)
	state.resources = 850.0
	results.append(_refuse(state, "teleport", &"ALREADY_USED", NO_TELEPORT))
	_with(state, {"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0})
	results.append(_refuse(state, "teleport", &"ALREADY_USED", NO_TELEPORT))
	return _first_problem(results)


# T26, T32
func test_teleport_refusals() -> String:
	var not_owned := _hunter_state()
	not_owned.owned_upgrades.erase(TELEPORT_UPGRADE)
	_with(not_owned, {"current_research": TELEPORT_UPGRADE.duplicate(), "research_progress": 2})
	return _first_problem([
		_refuse(not_owned, "teleport", &"NOT_OWNED"),
		_refuse(_with_upgrades(), "teleport", &"NO_HUNTER"),
		_refuse(_with(_hunter_state(), {"resources": 249.9}), "teleport", &"NOT_ENOUGH_RESOURCES", NO_TELEPORT),
		_refuse(_with(_with_upgrades(), {"resources": 0.0}), "teleport", &"NO_HUNTER"),
	])


# T27, as far as the action itself
func test_teleport_with_the_last_resources_and_low_stability() -> String:
	return _accept(_with(_hunter_state(), {"resources": 250.0, "internal_stability": 15}),
			"teleport", _teleport_changes(0.0, 0), [TELEPORTED])


# R13 and edge cases 9 and 11: all of this is left for the next turn.
func test_teleport_leaves_the_choice_and_the_anomaly() -> String:
	var state := _with(_hunter_state(), {
		"detection": 100.0, "failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
		"active_event": _anomaly(&"SPY_PROBE"),
	})
	var on_scope := state.current_signal
	var problem := _accept(state, "teleport", _teleport_changes(600.0, 60), [TELEPORTED])
	if problem == "" and state.current_signal != on_scope:
		return "the signal on the scope was replaced"
	return problem


# --- When the actions are allowed (R7) ---

func _four_accepted(state: GameState) -> Array:
	return [
		_accept(state, "scramblers", {"scrambler_level": 1, "resources": 775.0}, [UPGRADED]),
		_accept(state, "police",
				{"internal_stability": 100, "resources": 625.0, "secret_police_active": true}, [ESTABLISHED]),
		_accept(state, "retrieval", {"resources": 575.0}, [NOTHING_FOUND], NOTHING),
		_accept(state, "decoy", {"decoys": 1, "resources": 475.0}, [DECOY_BUILT]),
	]


# T30
func test_actions_with_a_choice_or_an_anomaly_waiting() -> String:
	var states := [_with(_with_upgrades(), {
		"failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
	})]
	for type in Ids.ANOMALY_TYPES:
		var anomaly := _anomaly(type)
		states.append(_with(_with_upgrades(), {"current_signal": anomaly, "active_event": anomaly}))
	var results := []
	for state in states:
		results.append_array(_four_accepted(state))
		results.append(_refuse(state, "teleport", &"NO_HUNTER"))
	return _first_problem(results)


# T43. That the Hunter, the turn and the teleport are unchanged is part of _accept.
func test_actions_with_a_hunter() -> String:
	return _first_problem(_four_accepted(_with(_hunter_state(), {"secret_police_active": false})))


# T31, T32. Turn 0 is a state before the first New Game.
func test_no_action_without_a_run() -> String:
	var over := _with(_hunter_state(), {"secret_police_active": false, "game_over": true})
	# Every later check would fail too, so this shows that the first one decides.
	var over_and_poor := _with(_state(), {
		"game_over": true, "resources": 0.0, "scrambler_level": 3,
		"secret_police_active": true, "teleport_used": true,
	})
	var turn_zero := _with(_hunter_state(), {"secret_police_active": false, "turn": 0})
	var results := []
	for state in [over, over_and_poor, turn_zero, GameStateScript.new()]:
		for action in ACTIONS:
			results.append(_refuse(state, action, &"GAME_OVER"))
	return _first_problem(results)
