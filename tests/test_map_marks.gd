extends "res://tests/test_map_marks_support.gd"
## What is on the galactic map: T1 to T13 of hub/specs/galactic_map.md (R1 to R4). What a
## mark must never show is tested in test_map_marks_secrets.gd.


func test_t1_no_signal_a_signal_and_the_anomalies() -> String:
	var problems := []
	_check_entries(problems, "a new state", GameState.new(), [])
	_check_entries(problems, "no signal", _state(), [])
	var target := _threat()
	_check_entries(problems, "T", _state(target), [_stretched(target, 48, 58)])
	for type in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		_check_entries(problems, type, _state(Anomalies.create(type, _rng(1))), [])
	return _report(problems)


func test_t2_all_kinds_have_the_same_keys_and_their_order() -> String:
	var problems := []
	var entries := MapMarks.entries(_all_kinds())
	_same(problems, "kinds", _kinds(entries), [&"STRUCK", &"STRUCK", &"DESTROYED", &"QUIET",
			&"QUIET", &"RETURNED", &"SIGNAL", &"HUNTER"])
	for entry in entries:
		var kind: StringName = entry["kind"]
		_same(problems, "%s: number of keys" % kind, entry.size(), 12)
		_same(problems, "%s: has all keys" % kind, entry.has_all(KEY_TYPES.keys()), true)
		for key in KEY_TYPES:
			var type: int = KEY_TYPES[key]
			if key == "distance" and kind == &"HUNTER":
				type = TYPE_FLOAT
			_same(problems, "%s: type of %s" % [kind, key], typeof(entry.get(key)), type)
	if not problems.is_empty():
		return _report(problems)
	_same(problems, "struck", [entries[0]["turn"], entries[1]["turn"]], [3, 4])
	_same(problems, "worlds", entries.slice(2, 6).map(func(entry: Dictionary) -> String:
		return entry["world"]["designation"]), ["KW-03", "KW-01", "KW-04", "KW-02"])
	_same(problems, "on the scope", entries[6]["designation"], "KW-05")
	return _report(problems)


func test_t3_struck() -> String:
	var problems := []
	var state := _state()
	state.struck_worlds = [{"bearing": 200, "distance": 65, "turn": 3}]
	_check_entries(problems, "struck", state,
			[_entry(&"STRUCK", 200, &"S", {"distance": 65, "turn": 3})])
	return _report(problems)


func test_t4_quiet() -> String:
	var problems := []
	var state := _state()
	var target := _threat()
	_add(state, target)
	var panel := KnownWorlds.panel_entries(state)
	_same(problems, "panel", [panel[0]["designation"], panel[0]["first_turn"], panel[0]["status"]],
			["KW-01", 5, &"QUIET"])
	_check_entries(problems, "quiet", state,
			[_entry_of(&"QUIET", target, {"distance": 53, "world": panel[0]})])
	return _report(problems)


func test_t5_returned_has_the_stage_as_last_seen() -> String:
	var problems := []
	for seen in STAGES:
		var state := _state()
		var target := _threat()
		var world := _add(state, target, &"ADVANCED")
		world.last_seen_turn = 9
		world.seen_stage = seen
		_check_entries(problems, seen, state, [_entry_of(&"RETURNED", target,
				{"distance": 53, "stage": seen, "world": _panel_entry(state, "KW-01")})])
	return _report(problems)


func test_t6_destroyed() -> String:
	var problems := []
	var state := _state()
	var world := _add_destroyed(state, &"DEVELOPING")
	# As after a return, so that there is a stage it could wrongly show.
	world.seen_stage = &"DEVELOPING"
	world.last_seen_turn = 7
	world.read_distance = 46
	_check_entries(problems, "destroyed", state, [_entry_of(&"DESTROYED", world.signal_data,
			{"distance": 46, "world": _panel_entry(state, "KW-01")})])
	return _report(problems)


func test_t7_a_world_on_the_scope_has_only_the_mark_of_the_signal() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING")
	var world: KnownWorld = state.known_worlds[0]
	state.current_signal.range_error = -4
	world.read_distance = 46
	_check_entries(problems, "on the scope", state,
			[_stretched(state.current_signal, 41, 51, "KW-01")])
	state.analyzer_verified = true
	_check_entries(problems, "verified", state, [_entry_of(&"SIGNAL", state.current_signal,
			{"distance": 50, "designation": "KW-01"})])
	state.analyzer_verified = false
	var next := _threat_at(60, 4)
	state.current_signal = next
	_check_entries(problems, "the next signal", state, [
		_entry_of(&"RETURNED", world.signal_data, {"distance": 46, "stage": &"DEVELOPING",
				"world": _panel_entry(state, "KW-01")}),
		_stretched(next, 59, 69),
	])
	return _report(problems)


func test_t8_a_hunter_takes_the_place_on_the_scope() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING")
	var world: KnownWorld = state.known_worlds[0]
	world.read_distance = 46
	var hunter := _hunter()
	_put_hunter(state, hunter, 10)
	var mark := _entry_of(&"HUNTER", hunter, {"distance": 53.0, "turns_left": 10})
	var panel := _panel_entry(state, "KW-01")
	_same(problems, "the turn of the return", panel["status_turn"], 12)
	_check_entries(problems, "a returning world", state, [
		_entry_of(&"RETURNED", world.signal_data,
				{"distance": 46, "stage": &"DEVELOPING", "world": panel}),
		mark,
	])
	var waiting := _state(_anomaly())
	_put_hunter(waiting, hunter, 10)
	_same(problems, "the anomaly waits", waiting.active_event != null, true)
	_check_entries(problems, "an anomaly", waiting, [mark])
	# R2: after it has found the post it is still on the scope.
	waiting.hunter_active = false
	_check_entries(problems, "no longer active", waiting, [])
	return _report(problems)


func test_t9_a_natural_signal_is_gone_when_it_leaves_the_scope() -> String:
	var problems := []
	for way in ["no action", "strike"]:
		var target := _natural()
		var state := _state(target)
		_check_entries(problems, "%s: on the scope" % way, state, [_stretched(target, 48, 58)])
		var outcome: StringName
		if way == "no action":
			outcome = Archive.take_no_action(state, _rng(1))
		else:
			# The first roll is for detection, the second for the hit.
			outcome = Strikes.strike(state, RELATIVISTIC,
					_giving(problems, [{"randf": [0.0, 1.1]}, _hit_roll(1, 40)]))
		_same(problems, "%s: outcome" % way, outcome, &"NEXT_TURN")
		var anomaly := _anomaly()
		state.current_signal = anomaly
		state.active_event = anomaly
		_check_entries(problems, "%s: afterwards" % way, state, [])
	return _report(problems)


func test_t10_what_makes_the_mark_sharp() -> String:
	var problems := []
	for case in [
		# the probe's state, the spy's, analyzer_verified, and whether the mark is then sharp
		[&"UNUSED", &"UNUSED", false, false], [&"FAILED", &"UNUSED", false, false],
		[&"UNUSED", &"SUCCEEDED", false, false], [&"SUCCEEDED", &"UNUSED", false, true],
		[&"UNUSED", &"UNUSED", true, true],
	]:
		var target := _threat_at(60, 4)
		var state := _state(target)
		state.recon_states = {PROBE: case[0], SPY: case[1]}
		state.analyzer_verified = case[2]
		_check_entries(problems, str(case), state, [_sharp_or_stretched(target, case[3])])
	for case in [[_hit_roll(1, 60), &"SUCCEEDED", true], [_hit_roll(61, 100), &"FAILED", false]]:
		var target := _threat_at(60, 4)
		var state := _state(target)
		Reconnaissance.use(state, PROBE, _giving(problems, [case[0]]))
		_same(problems, "the probe", state.recon_states[PROBE], case[1])
		_check_entries(problems, "used, %s" % case[1], state, [_sharp_or_stretched(target, case[2])])
	return _report(problems)


## The entry of the signal of T10.
func _sharp_or_stretched(target: SignalData, sharp: bool) -> Dictionary:
	return _entry_of(&"SIGNAL", target, {"distance": 60}) if sharp else _stretched(target, 59, 69)


func test_t11_the_range_is_that_of_the_readout() -> String:
	var problems := []
	for case in [[60, 0, 55, 65], [1, -8, 1, -2], [100, 8, 103, 113]]:
		var target := _threat_at(case[0], case[1])
		_check_entries(problems, str(case), _state(target), [_stretched(target, case[2], case[3])])
		var readout := Signals.readout(target, false, &"MODERATE", false)
		_same(problems, "%s: readout" % [case], [readout["range_low"], readout["range_high"]],
				[case[2], case[3]])
	return _report(problems)


## A Hunter with this distance and range error, alone on the map.
func _hunter_state(distance: int, range_error: int, turns_left: int) -> GameState:
	var target := _threat_at(distance, range_error)
	target.is_hunter = true
	var state := _state()
	_put_hunter(state, target, turns_left)
	return state


func test_t12_the_hunter_comes_nearer() -> String:
	var problems := []
	for case in [[50, 3, 10, 53.0], [50, 3, 5, 26.5], [50, 3, 1, 5.3], [1, -8, 10, 1.0]]:
		var state := _hunter_state(case[0], case[1], case[2])
		_check_entries(problems, str(case), state, [_entry_of(&"HUNTER", state.hunter_signal,
				{"distance": case[3], "turns_left": case[2]})])
	return _report(problems)


func test_t13_a_hunter_is_never_verified() -> String:
	var problems := []
	for turns_left in [10, 5, 1]:
		var state := _hunter_state(50, 3, turns_left)
		var before := MapMarks.entries(state)
		state.recon_states[PROBE] = &"SUCCEEDED"
		state.analyzer_verified = true
		_same(problems, "%d turns left" % turns_left, MapMarks.entries(state), before)
		_same(problems, "%d turns left: marks" % turns_left, _kinds(before), [&"HUNTER"])
	return _report(problems)
