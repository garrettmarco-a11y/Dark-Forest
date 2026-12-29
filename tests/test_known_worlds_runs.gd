extends "res://tests/test_known_worlds_support.gd"
## Whole games: K34 and K56 of hub/specs/known_worlds.md.

## The two policies of hub/specs/turn_and_endings.md R10.
const FullRun := preload("res://tests/test_full_run.gd")

## K34. Fixed seeds 1 and 11 were measured before there were known worlds and traces, which
## do not reach them; the others with the traces, which they pay for. Not to be changed: if
## a game differs, a rule is wrong. Policy, seed, turn, ending, resources, detection,
## threats, universe stability, internal stability, catalogued, confirmed, log entries,
## rng.state.
const GAMES_THAT_SPARE_NOTHING := [
	[&"fixed", 1, 12, &"DETECTED", 280.8, 100.0, 8, 93, 53, 9, 3, 34, -1210433449768061765],
	[&"fixed", 11, 27, &"DETECTED", 575.6, 100.0, 3, 93, 25, 17, 7, 74, 8432204524433088288],
	[&"fixed", 27, 28, &"DETECTED", 707.8, 100.0, 1, 100, 25, 18, 10, 74, -3664290529151520870],
	[&"sensible", 1, 16, &"DETECTED", 84.648, 100.0, 5, 100, 89, 11, 6, 37, -7186962123479944615],
	[&"sensible", 5, 64, &"MISSION_COMPLETE", 194.728, 44.3, 0, 100, 53, 36, 13, 152, 2560034869020232619],
	[&"sensible", 27, 26, &"MISSION_COMPLETE", 283.48, 51.0, 0, 100, 88, 19, 10, 50, -3702151252477562691],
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
