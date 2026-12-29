extends "res://tests/test_known_worlds_support.gd"
## Growth, broadcasting, returning and the draws of a turn: K12 to K33, K55
## and K58 to K66 of hub/specs/known_worlds.md.

const SAMPLES := 20000
const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const VICTORY := "VICTORY! All imminent threats neutralized."
const DISASTER := "DISASTER! A powerful civilization has detected you!"

## Every line logged in the tests K55 names, as a set. K55, the last test here, reads it.
var _seen := {}


func _note(state: GameState) -> void:
	for line in _lines(state):
		_seen[line] = true


## Step 2a alone. Checks that it makes this many calls of randf() and no other.
func _grow(problems: Array, state: GameState, rng: RandomNumberGenerator, rolls: int) -> void:
	var by_hand := RandomNumberGenerator.new()
	by_hand.seed = rng.seed
	by_hand.state = rng.state
	for i in rolls:
		by_hand.randf()
	KnownWorlds.grow_and_broadcast(state, rng)
	_same(problems, "rng.state after %d rolls" % rolls, rng.state, by_hand.state)
	_note(state)


func _start(state: GameState, draws: Array) -> GameState:
	Turn.start(state, Helpers.rng_for(draws))
	_note(state)
	return state


func _stages(state: GameState) -> Array:
	return state.known_worlds.map(func(world: KnownWorld) -> StringName: return world.stage)


## What the turn brought: "HUNTER", "ANOMALY", "RETURN" or "NEW".
func _kind(state: GameState) -> String:
	if state.current_signal.is_hunter:
		return "HUNTER"
	if state.current_signal.is_event:
		return "ANOMALY"
	return "RETURN" if state.current_signal.known_world > 0 else "NEW"


# --- Growth ---

# K12
func test_only_living_threats_grow() -> String:
	var problems := []
	var state := _state()
	_add(state, _threat())
	_add(state, _threat(), &"DEVELOPING")
	_add(state, _threat(), &"ADVANCED")
	_add(state, _harmless())
	_add_destroyed(state)
	_add(state, _threat())
	_grow(problems, state, Helpers.rng_for([GROW, STAY, GROW]), 3)
	_same(problems, "stages", _stages(state), [
		&"DEVELOPING", &"DEVELOPING", &"ADVANCED", &"EMERGING", &"EMERGING", &"DEVELOPING"])
	for world: KnownWorld in state.known_worlds:
		_same(problems, "seen stage of %d" % world.number, world.seen_stage, &"EMERGING")
	_same(problems, "lines", _lines(state), [BROADCAST % [1, 1]])
	return _report(problems)


# K13
func test_growth_rolls_are_in_list_order() -> String:
	var problems := []
	for case in [
		[[GROW, STAY], [&"DEVELOPING", &"EMERGING"]], [[STAY, GROW], [&"EMERGING", &"DEVELOPING"]],
	]:
		var state := _state()
		_add(state, _threat())
		_add(state, _threat())
		_grow(problems, state, Helpers.rng_for(case[0]), 2)
		_same(problems, "stages", _stages(state), case[1])
	return _report(problems)


# K14
func test_one_stage_at_a_time() -> String:
	var problems := []
	var state := _state()
	_add(state, _threat())
	var rng := Helpers.rng_for([GROW, GROW])
	_grow(problems, state, rng, 1)
	_same(problems, "after one", _stages(state), [&"DEVELOPING"])
	_same(problems, "lines after one", _lines(state), [])
	_grow(problems, state, rng, 1)
	_same(problems, "after two", _stages(state), [&"ADVANCED"])
	return _report(problems)


# K15
func test_share_that_grows() -> String:
	var problems := []
	var state := _state()
	for i in SAMPLES:
		_add(state, _threat())
	KnownWorlds.grow_and_broadcast(state, _rng(1))
	var stages := _stages(state)
	if not Helpers.share_ok(stages.count(&"DEVELOPING"), SAMPLES, 0.10, 0.01):
		problems.append("%d of %d grew" % [stages.count(&"DEVELOPING"), SAMPLES])
	_same(problems, "advanced", stages.count(&"ADVANCED"), 0)
	return _report(problems)


# --- Broadcasting ---

# K16
func test_broadcast() -> String:
	var problems := []
	var state := _state()
	state.turn = 13
	state.detection = 10.0
	_add(state, _threat(), &"ADVANCED")
	_add(state, _threat(), &"DEVELOPING")
	_add_destroyed(state, &"ADVANCED")
	_add(state, _threat(), &"DEVELOPING")
	_add(state, _harmless())
	_grow(problems, state, Helpers.rng_for([GROW, STAY]), 2)
	_same(problems, "detection", state.detection, 12.0)
	_same(problems, "log", state.log_entries, [{
		"turn": 13, "message": "Known worlds broadcasting: 2. Detection increased by 2."}])
	return _report(problems)


# K17
func test_no_broadcast_without_an_advanced_threat() -> String:
	var problems := []
	var state := _state()
	state.detection = 10.0
	_add(state, _threat(), &"DEVELOPING")
	_add(state, _harmless())
	_add_destroyed(state, &"ADVANCED")
	_grow(problems, state, Helpers.rng_for([STAY]), 1)
	_same(problems, "detection", state.detection, 10.0)
	_same(problems, "log", state.log_entries, [])
	return _report(problems)


# K18, K19
func test_broadcast_to_the_limit_ends_the_game_only_in_step_12() -> String:
	var problems := []
	for case in [[5, &"DETECTED", DISASTER], [0, &"MISSION_COMPLETE", VICTORY]]:
		for seed_value in range(1, 21):
			var old := _natural()
			var state := _state(old)
			_add(state, _threat(), &"ADVANCED")
			_add(state, _threat(), &"ADVANCED")
			state.detection = 99.5
			state.threats_remaining = case[0]
			Turn.start(state, _rng(seed_value))
			_note(state)
			var label := "%s, seed %d" % [case[1], seed_value]
			_fields(problems, label, state, {
				"detection": 100.0, "resources": 857.0, "game_over": true, "ending": case[1], "turn": 13,
			})
			_same(problems, "%s: something new" % label,
					state.current_signal != null and state.current_signal != old, true)
			_same(problems, "%s: first line" % label, _lines(state, 13).front(), BROADCAST % [2, 2])
			_same(problems, "%s: last line" % label, _lines(state, 13).back(), case[2])
			_same(problems, "%s: entries" % label, KnownWorlds.panel_entries(state).size(), 2)
	return _report(problems)


# K20
func test_broadcast_can_bring_a_hunter() -> String:
	var problems := []
	var hunters := {false: 0, true: 0}
	for destroyed in hunters:
		for seed_value in range(1, 101):
			var state := _state()
			state.detection = 54.0
			if destroyed:
				_add_destroyed(state, &"ADVANCED")
			else:
				_add(state, _threat(), &"ADVANCED")
			Turn.start(state, _rng(seed_value))
			_note(state)
			_same(problems, "seed %d: at least 55" % seed_value, state.detection >= 55.0, not destroyed)
			hunters[destroyed] += 1 if state.hunter_active else 0
	_same(problems, "Hunters with the living world", hunters[false] > 0, true)
	_same(problems, "Hunters with the destroyed one", hunters[true], 0)
	return _report(problems)


# K21
func test_worlds_do_not_wait_for_a_hunter() -> String:
	var problems := []
	var hunter := _hunter()
	var state := _state(hunter)
	state.detection = 10.0
	_add(state, _threat())
	_add(state, _threat(), &"ADVANCED")
	var rng := Helpers.rng_for([GROW])
	var by_hand := _rng(rng.seed)
	Turn.start(state, rng)
	_note(state)
	by_hand.randf()
	by_hand.randi_range(0, 1)
	_same(problems, "stages", _stages(state), [&"DEVELOPING", &"ADVANCED"])
	_fields(problems, "state", state, {
		"detection": 11.0, "current_signal": hunter, "hunter_turns_remaining": 4,
	})
	_same(problems, "lines", _lines(state), [BROADCAST % [1, 1]])
	_same(problems, "rng.state", rng.state, by_hand.state)
	return _report(problems)


# --- Returning ---

func _one_world(target: SignalData = null, stage := &"EMERGING") -> GameState:
	var state := _state()
	_add(state, _threat() if target == null else target, stage)
	return state


# K22
func test_a_world_returns() -> String:
	var problems := []
	var state := _one_world(_threat(false, [&"FRAGILE"]), &"DEVELOPING")
	var world: KnownWorld = state.known_worlds[0]
	var recorded := world.signal_data.to_dict()
	_start(state, [STAY, PLAIN, BACK])
	var target: SignalData = state.current_signal
	_same(problems, "the record's own signal", target == world.signal_data, false)
	_fields(problems, "signal", target, {
		"known_world": 1, "is_powerful": false, "is_hunter": false, "is_event": false,
		"anomaly_type": &"", "stage": 0,
	})
	for field in ["threat_level", "phase", "source", "signal_type", "distance", "traits",
			"is_civilization", "is_threat"]:
		_same(problems, field, target.get(field), recorded[field])
	_fields(problems, "record", world,
			{"last_seen_turn": 13, "first_turn": 5, "seen_stage": &"DEVELOPING"})
	_same(problems, "return lines", _world_lines(state), ["Known world KW-01 has returned to the scope."])
	_same(problems, "on turn 13", _lines(state, 13).has(RETURNED % "KW-01"), true)
	target.traits.append(&"AGGRESSIVE")
	_same(problems, "the record's signal", world.signal_data.to_dict(), recorded)
	return _report(problems)


# K23
func test_no_return() -> String:
	var problems := []
	for case in [[[STAY, PLAIN, AWAY], "NEW"], [[STAY, EVENT], "ANOMALY"]]:
		var state := _start(_one_world(null, &"DEVELOPING"), case[0])
		_same(problems, "what came", _kind(state), case[1])
		_same(problems, "known_world", state.current_signal.known_world, 0)
		_fields(problems, "record", state.known_worlds[0],
				{"last_seen_turn": 5, "stage": &"DEVELOPING", "seen_stage": &"EMERGING"})
		_same(problems, "return lines", _world_lines(state), [])
	return _report(problems)


# K24
func test_the_pick_counts_due_worlds() -> String:
	var problems := []
	var expected := [2, 5, 7]
	for i in 3:
		var state := _state()
		_add(state, _harmless())
		_add(state, _threat(), &"DEVELOPING")
		_add_destroyed(state, &"ADVANCED")
		_add_seen(state, &"DEVELOPING")
		_add(state, _threat(), &"ADVANCED")
		_add(state, _threat())
		_add(state, _threat(), &"ADVANCED")
		_start(state, [STAY, STAY, STAY, PLAIN, BACK, _pick(i, 3)])
		_same(problems, "pick %d" % i, state.current_signal.known_world, expected[i])
	return _report(problems)


## Starts turn 13 many times with worlds T, H, T, T, each T made by the function, which is
## given the state. Compares the share of returns among all turns, that among those without
## an anomaly, and that of each world.
func _check_shares(add_threat: Callable, of_all: float, without_anomaly: float) -> String:
	var problems := []
	var rng := _rng(1)
	var anomalies := 0
	var returns := {1: 0, 2: 0, 3: 0, 4: 0}
	for i in SAMPLES:
		var state := _state()
		add_threat.call(state)
		_add(state, _harmless())
		add_threat.call(state)
		add_threat.call(state)
		Turn.start(state, rng)
		if state.current_signal.is_event:
			anomalies += 1
		elif state.current_signal.known_world > 0:
			returns[state.current_signal.known_world] += 1
	var total: int = returns[1] + returns[2] + returns[3] + returns[4]
	_same(problems, "share of all turns", Helpers.share_ok(total, SAMPLES, of_all, 0.01), true)
	_same(problems, "share without an anomaly",
			Helpers.share_ok(total, SAMPLES - anomalies, without_anomaly, 0.01), true)
	for number in [1, 3, 4]:
		_same(problems, "share of world %d" % number,
				Helpers.share_ok(returns[number], total, 1.0 / 3.0, 0.03), true)
	_same(problems, "returns of world 2", returns[2], 0)
	return "" if problems.is_empty() else "%s: %d anomalies, returns %s" % [
		_report(problems), anomalies, returns]


# K25
func test_share_of_returns() -> String:
	return _check_shares(func(state: GameState) -> void:
		_add(state, _threat(), &"DEVELOPING"), 0.44, 0.50)


# K26
func test_harmless_and_destroyed_worlds_never_return() -> String:
	var problems := []
	for seed_value in range(1, 501):
		var state := _state()
		_add(state, _harmless())
		_add_destroyed(state, &"ADVANCED")
		_add(state, _harmless())
		Turn.start(state, _rng(seed_value))
		_note(state)
		_same(problems, "seed %d: known_world" % seed_value, state.current_signal.known_world, 0)
		_same(problems, "seed %d: lines" % seed_value, _world_lines(state), [])
	return _report(problems)


# K27
func test_a_return_on_the_turn_of_a_decoy() -> String:
	var problems := []
	var state := _state(_hunter())
	state.hunter_turns_remaining = 1
	state.decoys = 1
	_add(state, _threat(), &"DEVELOPING")
	_start(state, [STAY, PLAIN, BACK])
	_same(problems, "lines", _lines(state), [DECOY_LOST, RETURNED % "KW-01"])
	_same(problems, "decoys", state.decoys, 0)
	_same(problems, "known_world", state.current_signal.known_world, 1)
	return _report(problems)


# K28. Only turns on which the world has not grown count. No turn brings back an emerging
# world, so its signal is made from the record directly.
func test_an_advanced_world_is_powerful() -> String:
	var problems := []
	for powerful in [false, true]:
		var emerging := _add(_state(), _threat(powerful))
		_same(problems, "EMERGING, powerful %s" % powerful,
				Signals.generate_returning(emerging, _rng(1)).is_powerful, powerful)
		_same(problems, "EMERGING, powerful %s: record" % powerful,
				emerging.signal_data.is_powerful, powerful)
		for stage in [&"DEVELOPING", &"ADVANCED"]:
			var state := _find(func() -> GameState: return _one_world(_threat(powerful), stage),
					Turn.start, func(tried: GameState) -> bool:
						return _kind(tried) == "RETURN" and tried.known_worlds[0].stage == stage)
			_note(state)
			var label := "%s, powerful %s" % [stage, powerful]
			_same(problems, label, state.current_signal.is_powerful, powerful or stage == &"ADVANCED")
			_same(problems, "%s: record" % label,
					state.known_worlds[0].signal_data.is_powerful, powerful)
	return _report(problems)


# K29
func test_the_reading_is_new() -> String:
	var problems := []
	var seen := {"range_error": {}, "confidence": {}, "estimate": {}}
	for seed_value in range(1, 501):
		var state := _one_world(null, &"DEVELOPING")
		var expected := _replay(state, _rng(seed_value))
		Turn.start(state, _rng(seed_value))
		_note(state)
		_same(problems, "seed %d: kind" % seed_value, _kind(state), expected["kind"])
		if expected["kind"] != "RETURN":
			continue
		var got := {
			"range_error": state.current_signal.range_error,
			"confidence": state.current_signal.confidence, "estimate": state.current_estimate,
		}
		for field in got:
			_same(problems, "seed %d: %s" % [seed_value, field], got[field], expected[field])
			seen[field][got[field]] = true
	for field in seen:
		_same(problems, "more than one %s" % field, seen[field].size() > 1, true)
	return _report(problems)


# K30
func test_grown_and_back_on_the_next_turn() -> String:
	var problems := []
	# Draws, what comes, last seen on, the stage and the seen stage.
	for case in [
		[[GROW, PLAIN, BACK], "RETURN", 13, &"DEVELOPING"], [[STAY, PLAIN], "NEW", 12, &"EMERGING"],
	]:
		var state := _state(_threat())
		var outcome := Archive.take_no_action(state, _rng(1))
		Turn.after_action(state, outcome, Helpers.rng_for(case[0]))
		_note(state)
		_same(problems, "what came", _kind(state), case[1])
		_fields(problems, "record", state.known_worlds[0], {
			"first_turn": 12, "last_seen_turn": case[2], "stage": case[3], "seen_stage": case[3],
		})
		if case[1] == "RETURN":
			_same(problems, "known_world", state.current_signal.known_world, 1)
			_same(problems, "cost", WeaponMath.cost(state, RELATIVISTIC, state.current_signal), 100.0)
	return _report(problems)


# K31
func test_a_hunter_replaces_a_returning_world() -> String:
	var problems := []
	var set_up := func() -> GameState:
		var state := _one_world(null, &"ADVANCED")
		state.detection = 54.0
		return state
	var state := _find(set_up, Turn.start, func(tried: GameState) -> bool:
		return tried.hunter_active and _lines(tried).has(RETURNED % "KW-01"))
	_note(state)
	_same(problems, "lines", _lines(state, 13), [BROADCAST % [1, 1], RETURNED % "KW-01", WARNING])
	_same(problems, "kind", _kind(state), "HUNTER")
	_same(problems, "known_world", state.current_signal.known_world, 0)
	_same(problems, "readout", KnownWorlds.readout_values(state), {})
	_fields(problems, "record", state.known_worlds[0], {"last_seen_turn": 13, "seen_stage": &"ADVANCED"})
	_same(problems, "entries", KnownWorlds.panel_entries(state), [{
		"designation": "KW-01", "first_turn": 5, "status": &"RETURNED", "status_turn": 13,
		"stage_name": "advanced",
	}])
	return _report(problems)


# --- The draws ---

## Makes the calls of R14 for the turn that is about to start, from the list alone.
## Changes nothing in the state. "kind" is what step 3 brings, "world" the number of the
## world that returns, 0 for none. Never asks the rules which worlds can return.
func _replay(state: GameState, rng: RandomNumberGenerator) -> Dictionary:
	var due: Array[KnownWorld] = []
	var advanced: Array[KnownWorld] = []
	var detection := state.detection
	for world: KnownWorld in state.known_worlds:
		if not world.signal_data.is_threat or world.destroyed_turn > 0:
			continue
		var stage := world.stage
		if stage != &"ADVANCED" and rng.randf() < 0.10:
			stage = STAGES[STAGES.find(stage) + 1]
		if stage != world.seen_stage:
			due.append(world)
		if stage == &"ADVANCED":
			advanced.append(world)
			detection += 1.0
	var can_return := advanced if due.is_empty() else due
	var chance := 0.20 if due.is_empty() else 0.50
	var result := {"kind": "HUNTER", "world": 0}
	if not state.hunter_active:
		if rng.randf() < 0.12:
			result["kind"] = "ANOMALY"
			Anomalies.create(Anomalies.roll_type(rng), rng)
		elif not can_return.is_empty() and rng.randf() < chance:
			result["kind"] = "RETURN"
			var world := can_return[rng.randi_range(0, can_return.size() - 1)]
			result["world"] = world.number
			result["range_error"] = rng.randi_range(-8, 8)
			result["confidence"] = &"HIGH" if rng.randf() > 0.25 else &"MODERATE"
			result["estimate"] = Signals.estimate(world.signal_data, rng)
		else:
			result["kind"] = "NEW"
			Signals.estimate(Signals.generate(rng), rng)
		if detection >= 55.0 and rng.randf() < 0.2:
			Signals.generate_hunter(rng)
	rng.randi_range(0, 1)
	return result


func _mixed_list(state: GameState) -> GameState:
	_add(state, _threat())
	_add(state, _harmless())
	_add(state, _threat(), &"DEVELOPING")
	_add(state, _threat(), &"ADVANCED")
	return state


func _all_seen(stages: Array) -> GameState:
	var state := _state()
	for stage in stages:
		_add_seen(state, stage)
	return state


func _return_lines(state: GameState) -> Array:
	return _lines(state).filter(
			func(line: String) -> bool: return line.ends_with("has returned to the scope."))


# K32
func test_the_draws_of_a_turn() -> String:
	var problems := []
	var cases := {
		"a": func() -> GameState: return _one_world(),
		"b": func() -> GameState: return _all_seen([&"ADVANCED"]),
		"c": func() -> GameState: return _mixed_list(_state()),
		"d": func() -> GameState: return _mixed_list(_state(_hunter())),
		"e": func() -> GameState:
			var state := _mixed_list(_state())
			state.detection = 60.0
			return state,
		"f": func() -> GameState:
			return _all_seen([&"EMERGING", &"DEVELOPING", &"ADVANCED", &"ADVANCED"]),
	}
	var returns := {"a": 6, "b": 40, "c": 80, "d": 0, "e": 80, "f": 48}
	for case in cases:
		var kinds := {}
		var returned := 0
		for seed_value in range(1, 201):
			var state: GameState = cases[case].call()
			var rng := _rng(seed_value)
			var by_hand := _rng(seed_value)
			var replayed := _replay(state, by_hand)
			kinds[replayed["kind"]] = true
			Turn.start(state, rng)
			var expected_lines := []
			if replayed["world"] > 0:
				returned += 1
				expected_lines.append(RETURNED % ("KW-%02d" % replayed["world"]))
			_same(problems, "%s, seed %d: return lines" % [case, seed_value],
					_return_lines(state), expected_lines)
			_same(problems, "%s, seed %d: rng.state" % [case, seed_value], rng.state, by_hand.state)
		var expected := ["HUNTER"] if case == "d" else ["ANOMALY", "NEW", "RETURN"]
		var got := kinds.keys()
		got.sort()
		_same(problems, "%s: kinds" % case, got, expected)
		_same(problems, "%s: returns" % case, returned, returns[case])
	return _report(problems)


# K33
func test_without_a_living_threat_nothing_is_drawn() -> String:
	var problems := []
	for seed_value in range(1, 201):
		var state := _state()
		_add(state, _harmless())
		_add(state, _harmless())
		_add_destroyed(state, &"ADVANCED")
		var empty := _state()
		var rng := _rng(seed_value)
		var empty_rng := _rng(seed_value)
		for i in 3:
			Turn.start(state, rng)
			Turn.start(empty, empty_rng)
			var label := "seed %d, turn %d" % [seed_value, state.turn]
			_same(problems, "%s: rng.state" % label, rng.state, empty_rng.state)
			var got := state.snapshot()
			var expected := empty.snapshot()
			got.erase("known_worlds")
			expected.erase("known_worlds")
			_same(problems, "%s: state" % label, got, expected)
	return _report(problems)


# --- When a world is due ---

## Starts turn 13 with each seed from 1 up to the last on a fresh state. Returns which
## kinds came while world 1 was at the stage given, and which when it was at another.
func _kinds_by_stage(set_up: Callable, last_seed: int, stage: StringName) -> Array[Dictionary]:
	var at_stage := {}
	var otherwise := {}
	for seed_value in range(1, last_seed + 1):
		var state: GameState = set_up.call()
		Turn.start(state, _rng(seed_value))
		_note(state)
		var kinds := at_stage if state.known_worlds[0].stage == stage else otherwise
		kinds[_kind(state)] = true
	return [at_stage, otherwise]


# K58
func test_a_world_just_added_does_not_return() -> String:
	var problems := []
	var kinds := _kinds_by_stage(_one_world, 500, &"EMERGING")
	_same(problems, "a return while emerging", kinds[0].has("RETURN"), false)
	_same(problems, "a new signal while emerging", kinds[0].has("NEW"), true)
	_same(problems, "a return after growth", kinds[1].has("RETURN"), true)
	_same(problems, "a new signal after growth", kinds[1].has("NEW"), true)
	return _report(problems)


# K59
func test_a_due_world_returns_at_50_percent() -> String:
	var problems := []
	for case in [
		[&"DEVELOPING", [STAY, PLAIN, {"randf": [0.45, 0.50]}], "RETURN"],
		[&"DEVELOPING", [STAY, PLAIN, {"randf": [0.50, 0.55]}], "NEW"],
		[&"ADVANCED", [PLAIN, {"randf": [0.45, 0.50]}], "RETURN"],
	]:
		var state := _start(_one_world(null, case[0]), case[1])
		_same(problems, "%s, %s" % [case[0], case[1]], _kind(state), case[2])
	return _report(problems)


# K60
func test_a_world_seen_at_its_stage_waits() -> String:
	var problems := []
	var set_up := _all_seen.bind([&"DEVELOPING"])
	var kinds := _kinds_by_stage(set_up, 500, &"DEVELOPING")
	_same(problems, "a return while developing", kinds[0].has("RETURN"), false)
	_same(problems, "a return after growth", kinds[1].has("RETURN"), true)
	var state := _start(set_up.call(), [GROW, PLAIN, BACK])
	_same(problems, "what came", _kind(state), "RETURN")
	_fields(problems, "record", state.known_worlds[0],
			{"last_seen_turn": 13, "seen_stage": &"ADVANCED"})
	return _report(problems)


# K61
func test_an_advanced_world_already_seen_returns_at_20_percent() -> String:
	var problems := []
	for case in [[[0.15, 0.20], "RETURN"], [[0.20, 0.25], "NEW"]]:
		var state := _start(_all_seen([&"ADVANCED"]), [PLAIN, {"randf": case[0]}])
		_same(problems, "%s" % [case[0]], _kind(state), case[1])
	var shares := _check_shares(func(state: GameState) -> void:
		_add_seen(state, &"ADVANCED"), 0.176, 0.20)
	if shares != "":
		problems.append(shares)
	return _report(problems)


# K62
func test_due_and_seen_together_make_one_roll() -> String:
	var problems := []
	var set_up := func() -> GameState:
		var made := _state()
		_add_seen(made, &"ADVANCED")
		_add(made, _threat(), &"DEVELOPING")
		_add_seen(made, &"ADVANCED")
		_add(made, _threat(), &"ADVANCED")
		return made
	for i in 2:
		var state := _start(set_up.call(), [STAY, PLAIN, BACK, _pick(i, 2)])
		_same(problems, "pick %d" % i, state.current_signal.known_world, [2, 4][i])
	# A second return roll would succeed with the last of these.
	var rng := Helpers.rng_for([STAY, PLAIN, AWAY, {"randf": [0.0, 0.20]}])
	var by_hand := _rng(rng.seed)
	var none: GameState = set_up.call()
	_replay(none, by_hand)
	Turn.start(none, rng)
	_note(none)
	_same(problems, "after a failed roll", _kind(none), "NEW")
	_same(problems, "return lines", _return_lines(none), [])
	_same(problems, "rng.state", rng.state, by_hand.state)
	return _report(problems)


# K63
func test_no_return_roll_when_nothing_can_return() -> String:
	var problems := []
	var kept := 0
	for seed_value in range(1, 201):
		var empty_rng := _rng(seed_value)
		var growth := [empty_rng.randf(), empty_rng.randf()]
		if growth.min() < 0.10:
			continue
		kept += 1
		var state := _all_seen([&"EMERGING", &"DEVELOPING"])
		_add(state, _harmless())
		_add_destroyed(state, &"ADVANCED")
		var empty := _state()
		var rng := _rng(seed_value)
		Turn.start(state, rng)
		Turn.start(empty, empty_rng)
		_note(state)
		_same(problems, "seed %d: rng.state" % seed_value, rng.state, empty_rng.state)
		var got := state.snapshot()
		var expected := empty.snapshot()
		got.erase("known_worlds")
		expected.erase("known_worlds")
		_same(problems, "seed %d: state" % seed_value, got, expected)
	_same(problems, "seeds kept", kept, 165)
	return _report(problems)


# K64
func test_a_return_counts_also_if_a_hunter_replaces_it() -> String:
	var problems := []
	var set_up := func() -> GameState:
		var made := _one_world(null, &"DEVELOPING")
		made.detection = 60.0
		return made
	var used := []
	var found := _find(set_up,
			func(tried: GameState, rng: RandomNumberGenerator) -> void:
				used.assign([rng.seed])
				Turn.start(tried, rng),
			func(tried: GameState) -> bool:
				return tried.hunter_active and not _return_lines(tried).is_empty() \
						and tried.known_worlds[0].stage == &"DEVELOPING")
	if found == null:
		return "no seed brings a return and a Hunter on one turn"
	_same(problems, "seen stage after turn 13", found.known_worlds[0].seen_stage, &"DEVELOPING")
	var advanced := 0
	for seed_value in range(1, 201):
		var state: GameState = set_up.call()
		Turn.start(state, _rng(used[0]))
		state.hunter_active = false
		state.hunter_signal = null
		state.hunter_turns_remaining = 0
		state.detection = 0.0
		Turn.start(state, _rng(seed_value))
		_note(state)
		if state.known_worlds[0].stage == &"ADVANCED":
			advanced += 1
		else:
			_same(problems, "seed %d: a return while developing" % seed_value,
					_kind(state) == "RETURN", false)
	_same(problems, "advanced on some seeds", advanced > 0, true)
	return _report(problems)


# K65
func test_from_turn_to_turn() -> String:
	var problems := []
	var state := _one_world()
	# Draws, what comes, then status_turn and stage_name of the entry.
	for case in [
		[[GROW, PLAIN, BACK], "RETURN", 13, "developing"], [[STAY, PLAIN], "NEW", 13, "developing"],
		[[GROW, PLAIN, BACK], "RETURN", 15, "advanced"], [[PLAIN, REST], "NEW", 15, "advanced"],
		[[PLAIN, AGAIN], "RETURN", 17, "advanced"],
	]:
		_start(state, case[0])
		var label := "turn %d" % state.turn
		_same(problems, label, _kind(state), case[1])
		_same(problems, "%s: entries" % label, KnownWorlds.panel_entries(state), [{
			"designation": "KW-01", "first_turn": 5, "status": &"RETURNED", "status_turn": case[2],
			"stage_name": case[3],
		}])
	_same(problems, "the last turn", state.turn, 17)
	return _report(problems)


# K66
func test_two_stages_without_a_return() -> String:
	var problems := []
	var state := _one_world()
	for case in [[[GROW, PLAIN, AWAY], "NEW"], [[GROW, PLAIN, BACK], "RETURN"], [[PLAIN, REST], "NEW"]]:
		_start(state, case[0])
		_same(problems, "turn %d" % state.turn, _kind(state), case[1])
		if case[1] == "RETURN":
			_same(problems, "stage shown", KnownWorlds.readout_values(state).get("stage_name"), "advanced")
	_same(problems, "return lines", _return_lines(state), [RETURNED % "KW-01"])
	return _report(problems)


# K55. Reads what the tests of K12 to K31 and K58 to K66 have logged, so it must stay
# after them.
func test_lines_are_plain_and_word_for_word() -> String:
	var problems := []
	var numbers := RegEx.create_from_string("\\d+")
	var texts := {}
	for line: String in _seen:
		if line.contains("<") or line.contains("["):
			problems.append("markup in '%s'" % line)
		if line.begins_with("Known world"):
			texts[numbers.sub(line, "N", true)] = true
	var got := texts.keys()
	got.sort()
	_same(problems, "texts", got, [
		"Known world KW-N has returned to the scope.",
		"Known worlds broadcasting: N. Detection increased by N.",
	])
	return _report(problems)
