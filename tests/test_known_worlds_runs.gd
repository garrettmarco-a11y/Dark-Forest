extends "res://tests/test_known_worlds_support.gd"
## Whole games: K34, K56 and K78 of hub/specs/known_worlds.md.

## The two policies of hub/specs/turn_and_endings.md R10.
const FullRun := preload("res://tests/test_full_run.gd")

## K34. Measured on the build that brought in the rule of Stage 8, which changes all six
## games. Not to be changed unless the owner changes a rule: if a game differs, a rule is
## wrong. Policy, seed, turn, ending, resources, detection, threats, universe stability,
## internal stability, catalogued, confirmed, log entries, rng.state.
const GAMES_THAT_SPARE_NOTHING := [
	[&"fixed", 1, 12, &"DETECTED", 280.8, 100.0, 7, 93, 48, 9, 3, 35, -1210433449768061765],
	[&"fixed", 11, 24, &"DETECTED", 397.0, 100.0, 3, 93, 20, 14, 7, 71, -6611976916512183231],
	[&"fixed", 27, 21, &"DETECTED", 426.6, 100.0, 3, 89, 41, 16, 7, 61, -6953017898437780131],
	[&"sensible", 1, 16, &"DETECTED", 84.648, 100.0, 5, 100, 79, 11, 6, 42, -7186962123479944615],
	[&"sensible", 5, 77, &"DETECTED", 202.248, 100.0, 2, 100, 25, 38, 14, 197, 5175949903883303383],
	[&"sensible", 27, 28, &"MISSION_COMPLETE", 179.12, 68.25, 0, 100, 66, 19, 12, 62, -3664290529151520870],
]


# K34
func test_a_game_that_spares_nothing_plays_as_measured() -> String:
	var problems := []
	var full_run := FullRun.new()
	for row in GAMES_THAT_SPARE_NOTHING:
		var label := "%s, seed %d" % [row[0], row[1]]
		var rng := _rng(row[1])
		var state := GameState.new()
		Turn.new_game(state, rng)
		_same(problems, "%s: problem" % label, full_run._play_to_end(row[0], state, rng), "")
		_fields(problems, label, state, {
			"known_worlds": [], "turn": row[2], "ending": row[3], "resources": row[4],
			"detection": row[5], "threats_remaining": row[6], "universe_stability": row[7],
			"internal_stability": row[8], "confirmed_strikes": row[10],
		})
		_same(problems, "%s: catalogued" % label, Archive.catalogued_count(state), row[9])
		_same(problems, "%s: log entries" % label, state.log_entries.size(), row[11])
		_same(problems, "%s: rng.state" % label, rng.state, row[12])
	return _report(problems)


## What must hold after every action of K56. "before" has the stage and the seen stage of
## each world before it.
func _check_worlds(problems: Array, label: String, state: GameState, before: Array) -> void:
	var entries := KnownWorlds.panel_entries(state)
	var by_designation := {}
	for i in entries.size():
		by_designation[entries[i]["designation"]] = entries[i]
		if i > 0:
			_same(problems, "%s: entry %d is older than the one before" % [label, i],
					entries[i]["status_turn"] < entries[i - 1]["status_turn"], true)
	_same(problems, "%s: entries" % label, by_designation.size(), state.known_worlds.size())
	var advanced := 0
	var due := []
	var returned := []
	for i in state.known_worlds.size():
		var world: KnownWorld = state.known_worlds[i]
		_same(problems, "%s: number" % label, world.number, i + 1)
		# A world that this action has added was seen as emerging.
		var old: Array = before[i] if i < before.size() else [&"EMERGING", &"EMERGING"]
		var steps := STAGES.find(world.stage) - STAGES.find(old[0])
		_same(problems, "%s: steps of %d are 0 or 1" % [label, i + 1], steps in [0, 1], true)
		if world.signal_data.is_threat:
			advanced += 1 if world.stage == &"ADVANCED" else 0
			if world.stage != old[1]:
				due.append(world)
			if world.last_seen_turn == state.turn:
				returned.append(world)
		else:
			_same(problems, "%s: harmless stage" % label, world.stage, &"EMERGING")
			_same(problems, "%s: harmless status" % label,
					by_designation[world.designation()]["status"], &"QUIET")
	_same(problems, "%s: returns" % label, returned.size(), _lines(state, state.turn).filter(
			func(line: String) -> bool: return line.ends_with("has returned to the scope.")).size())
	for world: KnownWorld in returned:
		_same(problems, "%s: %s could return" % [label, world.designation()],
				world in due or (due.is_empty() and world.stage == &"ADVANCED"), true)
	var broadcasts := _lines(state, state.turn).filter(
			func(line: String) -> bool: return line.begins_with("Known worlds broadcasting"))
	_same(problems, "%s: broadcast" % label, broadcasts,
			[] if advanced == 0 else [BROADCAST % [advanced, advanced]])


# K56
func test_a_player_who_spares_everything() -> String:
	var problems := []
	var with_return := 0
	var with_broadcast := 0
	for seed_value in range(1, 51):
		var rng := _rng(seed_value)
		var state := GameState.new()
		Turn.new_game(state, rng)
		while not state.game_over and state.turn <= 100:
			var turn := state.turn
			var before := state.known_worlds.map(
					func(world: KnownWorld) -> Array: return [world.stage, world.seen_stage])
			var outcome := Archive.take_no_action(state, rng) if state.active_event == null \
					else Anomalies.choose(state, &"IGNORE", rng)
			Turn.after_action(state, outcome, rng)
			# An ignored probe can end the game, and then no turn follows.
			if state.turn == turn and not state.game_over:
				return "seed %d: refused on turn %d" % [seed_value, turn]
			if state.turn > turn:
				_check_worlds(problems, "seed %d, turn %d" % [seed_value, state.turn], state, before)
		_same(problems, "seed %d: over by turn 100" % seed_value,
				state.game_over and state.turn <= 100, true)
		var lines := "\n".join(_lines(state))
		with_return += 1 if lines.contains("has returned to the scope.") else 0
		with_broadcast += 1 if lines.contains("Known worlds broadcasting") else 0
	_same(problems, "games with a return and with a broadcast",
			with_return > 0 and with_broadcast > 0, true)
	return _report(problems)


## K78. Starts the next turn after nothing was done about what is on the scope.
func _pass(problems: Array, label: String, state: GameState, rng: RandomNumberGenerator) -> void:
	_same(problems, "%s: outcome" % label, Archive.take_no_action(state, rng), &"NEXT_TURN")
	Turn.start(state, rng)


## The 49 steps after the first turn: puts N on the scope of a run that cannot end, and
## passes the turn.
func _pass_with_natural(problems: Array, label: String, state: GameState,
		rng: RandomNumberGenerator) -> void:
	state.detection = 0.0
	state.threats_remaining = 10
	state.active_event = null
	state.current_signal = _natural()
	_pass(problems, label, state, rng)


# K78
func test_a_spared_harmless_world_for_50_turns() -> String:
	var problems := []
	for seed_value in range(1, 21):
		for catalogued in [false, true]:
			var label := "seed %d, catalogued %s" % [seed_value, catalogued]
			var state := _state(_harmless())
			var beside := _state(_natural())
			if catalogued:
				Archive.catalogue(state, state.current_signal)
			var rng := _rng(seed_value)
			var rng_beside := _rng(seed_value)
			var rolls := rng.state
			_same(problems, "%s: outcome" % label, Archive.take_no_action(state, rng), &"NEXT_TURN")
			_same(problems, "%s: rng.state after sparing it" % label, rng.state, rolls)
			_same(problems, "%s: threats after sparing it" % label, state.threats_remaining, 10)
			var added := _records(state)
			_same(problems, "%s: number of records" % label, added.size(), 1)
			if added.size() != 1:
				return _report(problems)
			_fields(problems, label, state.known_worlds[0],
					{"stage": &"EMERGING", "seen_stage": &"EMERGING", "last_seen_turn": 12})
			Turn.start(state, rng)
			_pass(problems, "%s, beside" % label, beside, rng_beside)
			for turn in range(13, 63):
				if turn > 13:
					_pass_with_natural(problems, label, state, rng)
					_pass_with_natural(problems, "%s, beside" % label, beside, rng_beside)
				var now := "%s, turn %d" % [label, turn]
				_same(problems, "%s: turn number" % now, state.turn, turn)
				_same(problems, "%s: over" % now, state.game_over, false)
				_same(problems, "%s: records" % now, _records(state), added)
				var entry: Dictionary = KnownWorlds.panel_entries(state)[0]
				_same(problems, "%s: entry" % now,
						[entry["status"], entry["status_turn"], entry["stage_name"]], [&"QUIET", 12, ""])
				_same(problems, "%s: lines" % now, _world_lines(state), [])
				_same(problems, "%s: Hunter" % now, state.hunter_active, false)
				_same(problems, "%s: rng.state" % now, rng.state, rng_beside.state)
	return _report(problems)


# K78, the last part: the same turns do bring a threat back.
func test_a_spared_threat_for_50_turns() -> String:
	var problems := []
	var with_return := 0
	var with_advanced := 0
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _state(_threat())
		var rng := _rng(seed_value)
		_pass(problems, label, state, rng)
		for i in 49:
			_pass_with_natural(problems, label, state, rng)
		_same(problems, "%s: turn number" % label, state.turn, 62)
		_same(problems, "%s: number of records" % label, state.known_worlds.size(), 1)
		with_return += 1 if "\n".join(_lines(state)).contains("has returned to the scope.") else 0
		with_advanced += 1 if state.known_worlds[0].stage == &"ADVANCED" else 0
	print("a spared threat for 50 turns: %d of 20 returned, %d became advanced" % [
			with_return, with_advanced])
	_same(problems, "some return and some become advanced",
			with_return > 0 and with_advanced > 0, true)
	return _report(problems)
