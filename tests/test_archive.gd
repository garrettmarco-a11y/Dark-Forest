extends RefCounted
## Checks the archive and taking no action against hub/specs/archive.md.
## T-numbers are that spec's tests. Nothing here starts the next turn.

const ArchiveScript := preload("res://scripts/sim/archive.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const LOGGED := "No action taken."
const ESCALATED := "Inaction has allowed a latent threat to escalate!"
const LEFT_INTACT := "An uncatalogued technosignature was left intact — strategic risk increased."
const HUNTER_IGNORED := "You cannot ignore a Hunter! It continues its approach."

const LOW := [{"randf": [0.0, 0.35]}]
const MID := [{"randf": [0.35, 0.45]}]
const MID_MID := [{"randf": [0.35, 0.45]}, {"randf": [0.35, 0.45]}]
const LOW_LOW := [{"randf": [0.0, 0.35]}, {"randf": [0.0, 0.35]}]
const MID_HIGH := [{"randf": [0.35, 0.45]}, {"randf": [0.45, 1.0]}]

const START_THREATS := 7


func _natural() -> SignalData:
	var target := SignalDataScript.new()
	target.phase = &"RED_SHIFT"
	target.source = &"GAS_GIANT"
	target.signal_type = &"NATURAL"
	target.distance = 40
	return target


func _harmless() -> SignalData:
	var target := _natural()
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"MATHEMATICAL"
	target.is_civilization = true
	return target


func _threat() -> SignalData:
	var target := _harmless()
	target.is_threat = true
	return target


func _hunter(is_civilization: bool) -> SignalData:
	var target := _threat() if is_civilization else _natural()
	target.is_threat = true
	target.is_hunter = true
	return target


## A run on turn 6 with the signal on the scope.
func _state(target: SignalData, catalogued := false) -> GameState:
	var state := GameStateScript.new()
	state.turn = 6
	state.threats_remaining = START_THREATS
	state.current_signal = target
	if catalogued:
		ArchiveScript.catalogue(state, target)
	if target != null and target.is_hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	return state


## Takes no action with the given draws. Returns "" or what differs from the
## expected number of threats added and log lines, all stamped with turn 6.
## A test that looks at the generator afterwards makes it itself.
func _act(state: GameState, draws: Array, added: int, lines: Array,
		rng := Helpers.rng_for(draws)) -> String:
	if rng == null:
		return "no seed gives the draws %s" % [draws]
	var threats := state.threats_remaining
	state.log_entries.clear()
	var outcome := ArchiveScript.take_no_action(state, rng)
	if outcome != &"NEXT_TURN":
		return "returned %s" % outcome
	if state.threats_remaining - threats != added:
		return "added %d threats, not %d" % [state.threats_remaining - threats, added]
	var expected := []
	for line in lines:
		expected.append({"turn": 6, "message": line})
	if state.log_entries != expected:
		return "logged %s, not %s" % [state.log_entries, expected]
	if not ArchiveScript.is_catalogued(state, state.current_signal):
		return "the signature is not in the archive"
	if state.turn != 6:
		return "the turn number changed"
	return ""


## The first problem in a list of [name, problem], or "".
func _first_problem(results: Array) -> String:
	for result in results:
		if result[1] != "":
			return "%s: %s" % result
	return ""


# T1
func test_signature_is_phase_origin_and_modulation() -> String:
	var signals: Array[SignalData] = []
	for i in 5:
		signals.append(_natural())
	signals[1].distance = 90
	signals[1].traits.append(&"FRAGILE")
	signals[2].phase = &"BLUE_SHIFT"
	signals[3].source = &"NEUTRON_STAR"
	signals[4].signal_type = &"REPEATING_ECHO"
	var state := _state(null)
	var rng := RandomNumberGenerator.new()
	var counts := [ArchiveScript.catalogued_count(state)]
	for target in signals:
		state.current_signal = target
		ArchiveScript.take_no_action(state, rng)
		counts.append(ArchiveScript.catalogued_count(state))
	return "" if counts == [0, 1, 1, 2, 3, 4] else "counts were %s" % [counts]


func test_catalogue_is_a_set_and_changes_nothing_else() -> String:
	var state := _state(_natural())
	var before := state.snapshot()
	if ArchiveScript.is_catalogued(state, _natural()):
		return "a new archive already has the signature"
	ArchiveScript.catalogue(state, _natural())
	ArchiveScript.catalogue(state, _natural())
	if ArchiveScript.catalogued_count(state) != 1:
		return "count is %d after adding one signature twice" % ArchiveScript.catalogued_count(state)
	if not ArchiveScript.is_catalogued(state, _natural()):
		return "an equal signal is not catalogued"
	if ArchiveScript.is_catalogued(state, _harmless()):
		return "a different signal is catalogued"
	var after := state.snapshot()
	before.erase("archive")
	after.erase("archive")
	return "" if before == after else "something besides the archive changed"


# T8
func test_refusals_change_nothing() -> String:
	var over := _state(_threat())
	over.game_over = true
	var choice := _state(_threat())
	choice.failure_choice_pending = true
	var anomaly := _state(_threat())
	anomaly.active_event = SignalDataScript.new()
	# Edge case 9: a Hunter arrived on the same turn as the anomaly.
	var anomaly_and_hunter := _state(_hunter(true))
	anomaly_and_hunter.active_event = SignalDataScript.new()
	var before_new_game := GameStateScript.new()
	var turn_zero_with_signal := _state(_threat())
	turn_zero_with_signal.turn = 0
	for case in [
		["game over", over, &"GAME_OVER"],
		["choice pending", choice, &"CHOICE_PENDING"],
		["anomaly", anomaly, &"ANOMALY_WAITING"],
		["anomaly and Hunter", anomaly_and_hunter, &"ANOMALY_WAITING"],
		["no signal", _state(null), &"NO_SIGNAL"],
		["new GameState", before_new_game, &"GAME_OVER"],
		["turn 0 with a signal", turn_zero_with_signal, &"GAME_OVER"],
	]:
		var state: GameState = case[1]
		var rng := Helpers.rng_for(LOW)
		var before := state.snapshot()
		var rng_before := rng.state
		var reason := ArchiveScript.no_action_refusal(state)
		if reason != case[2]:
			return "%s: the reason is '%s'" % [case[0], reason]
		var outcome := ArchiveScript.take_no_action(state, rng)
		if outcome != &"PLAYER_ACTS":
			return "%s: returned %s" % [case[0], outcome]
		if state.snapshot() != before:
			return "%s: the state changed" % case[0]
		if rng.state != rng_before:
			return "%s: a roll was made" % case[0]
	return ""


func test_query_allows_and_changes_nothing() -> String:
	for target in [_natural(), _threat(), _hunter(false)]:
		var state := _state(target)
		var before := state.snapshot()
		var reason := ArchiveScript.no_action_refusal(state)
		if reason != &"":
			return "refused with %s" % reason
		if state.snapshot() != before:
			return "the query changed the state"
	return ""


# T9, up to the next turn. A threat is included, since it changes the most.
func test_costs_nothing_and_leaves_the_rest_alone() -> String:
	for target in [_natural(), _threat()]:
		var state := _state(target)
		state.resources = 0.0
		state.detection = 5.0
		state.internal_stability = 80
		state.confirmed_strikes = 3
		var before := state.snapshot()
		if ArchiveScript.take_no_action(state, Helpers.rng_for(LOW)) != &"NEXT_TURN":
			return "refused with resources 0"
		var after := state.snapshot()
		# A civilization goes on the list of known worlds, a natural source does not.
		if target.is_civilization:
			before["known_worlds"] = [{
				"number": 1, "signal_data": target.to_dict(), "first_turn": 6, "last_seen_turn": 6,
				"stage": &"EMERGING", "seen_stage": &"EMERGING", "destroyed_turn": 0,
				"read_distance": maxi(target.distance + target.range_error, 1),
			}]
		for field in before:
			if field in ["archive", "log_entries", "threats_remaining"]:
				continue
			if after[field] != before[field]:
				return "%s went from %s to %s" % [field, before[field], after[field]]
	return ""


# T10
func test_natural() -> String:
	var state := _state(_natural())
	return _first_problem([
		["uncatalogued", _act(state, LOW, 0, [LOGGED])],
		["catalogued", _act(state, LOW, 0, [LOGGED])],
	])


# T11, T12
func test_harmless() -> String:
	for catalogued in [false, true]:
		var state := _state(_harmless(), catalogued)
		var rng := Helpers.rng_for(LOW_LOW)
		var before := rng.state
		var problem := _act(state, LOW_LOW, 0, [LOGGED], rng)
		if problem == "" and rng.state != before:
			problem = "a roll was made"
		if problem != "":
			return "catalogued %s: %s" % [catalogued, problem]
	return ""


# T13 to T16, and T19 up to the next turn
func test_threat() -> String:
	return _first_problem([
		["uncatalogued LOW", _act(_state(_threat()), LOW, 1, [LOGGED, ESCALATED])],
		["uncatalogued MID-MID", _act(_state(_threat()), MID_MID, 1, [LOGGED, LEFT_INTACT])],
		["uncatalogued MID-HIGH", _act(_state(_threat()), MID_HIGH, 0, [LOGGED])],
		["catalogued LOW", _act(_state(_threat(), true), LOW, 1, [LOGGED, ESCALATED])],
		["catalogued MID-MID", _act(_state(_threat(), true), MID_MID, 0, [LOGGED])],
	])


# T17
func test_share_of_threats_added() -> String:
	const TOTAL := 20000
	for case in [
		["uncatalogued threat", _threat(), false, 0.6425],
		["catalogued threat", _threat(), true, 0.35],
		["uncatalogued harmless", _harmless(), false, 0.0],
	]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 19
		var added := 0
		for i in TOTAL:
			var state := _state(case[1], case[2])
			ArchiveScript.take_no_action(state, rng)
			added += state.threats_remaining - START_THREATS
		# A share of 0 is exact.
		if not Helpers.share_ok(added, TOTAL, case[3], 0.015 if case[3] > 0.0 else 0.0):
			return "%s: %d of %d, expected a share of %s" % [case[0], added, TOTAL, case[3]]
	return ""


# T18, up to the next turn
func test_number_of_draws() -> String:
	for case in [
		["natural", _state(_natural()), LOW, 0],
		["catalogued harmless", _state(_harmless(), true), LOW, 0],
		["uncatalogued harmless", _state(_harmless()), LOW, 0],
		["uncatalogued threat LOW", _state(_threat()), LOW, 1],
		["catalogued threat LOW", _state(_threat(), true), LOW, 1],
		["uncatalogued threat MID-MID", _state(_threat()), MID_MID, 2],
		["catalogued threat MID", _state(_threat(), true), MID, 1],
		["Hunter, not a civilization", _state(_hunter(false)), MID_MID, 1],
	]:
		var problem := _check_draws(case[1], case[2], case[3])
		if problem != "":
			return "%s: %s" % [case[0], problem]
	return ""


func _check_draws(state: GameState, draws: Array, count: int) -> String:
	var rng := Helpers.rng_for(draws)
	var other := Helpers.rng_for(draws)
	ArchiveScript.take_no_action(state, rng)
	for i in count:
		other.randf()
	return "" if rng.state == other.state else "did not make %d draws" % count


# T38
func test_sparing_a_harmless_civilization_costs_nothing() -> String:
	var rng := RandomNumberGenerator.new()
	for seed_value in range(1, 1001):
		for phase in [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"]:
			for type in [&"COMPLEX", &"MATHEMATICAL", &"BROADCAST"]:
				for target in [_harmless(), _threat()]:
					target.phase = phase
					target.signal_type = type
					var label := "seed %d, %s, %s, threat %s" % [
							seed_value, phase, type, target.is_threat]
					var state := _state(target)
					rng.seed = seed_value
					var before := rng.state
					var outcome := ArchiveScript.take_no_action(state, rng)
					if target.is_threat:
						if rng.state == before:
							return "%s: no roll was made" % label
						continue
					if rng.state != before:
						return "%s: a roll was made" % label
					if state.threats_remaining != START_THREATS:
						return "%s: a threat was added" % label
					if state.log_entries != [{"turn": 6, "message": LOGGED}]:
						return "%s: logged %s" % [label, state.log_entries]
					if outcome != &"NEXT_TURN" or state.known_worlds.size() != 1 \
							or not ArchiveScript.is_catalogued(state, target):
						return "%s: returned %s, %d known worlds, catalogued %s" % [label, outcome,
								state.known_worlds.size(), ArchiveScript.is_catalogued(state, target)]
	return ""


# R9: catalogued by something else first, as reconnaissance will do.
func test_harmless_catalogued_first_makes_no_roll() -> String:
	var state := _state(_harmless())
	ArchiveScript.catalogue(state, state.current_signal)
	var rng := Helpers.rng_for(LOW)
	var before := rng.state
	ArchiveScript.take_no_action(state, rng)
	if rng.state != before:
		return "a roll was made"
	if state.threats_remaining != START_THREATS:
		return "a threat was added"
	return ""


# T20 to T22, up to the next turn
func test_hunter() -> String:
	var ignored := _state(_hunter(false))
	var civilization := _state(_hunter(true))
	var problem := _first_problem([
		["T20", _act(ignored, MID_MID, 0, [LOGGED, HUNTER_IGNORED])],
		["T21", _act(_state(_hunter(false)), LOW, 1, [LOGGED, ESCALATED, HUNTER_IGNORED])],
		["T22 first", _act(civilization, MID_MID, 1, [LOGGED, LEFT_INTACT, HUNTER_IGNORED])],
		["T22 second", _act(civilization, MID_MID, 0, [LOGGED, HUNTER_IGNORED])],
	])
	if problem != "":
		return problem
	if not ignored.hunter_active or ignored.current_signal != ignored.hunter_signal \
			or ignored.hunter_turns_remaining != 5:
		return "ignoring the Hunter changed it"
	return ""


# T28. The exact words are checked by _act in every test above.
func test_log_lines_are_plain() -> String:
	var messages := []
	for draws in [LOW, MID_MID]:
		for is_civilization in [false, true]:
			var state := _state(_hunter(is_civilization))
			ArchiveScript.take_no_action(state, Helpers.rng_for(draws))
			for entry in state.log_entries:
				messages.append(entry["message"])
	for line in [LOGGED, ESCALATED, LEFT_INTACT, HUNTER_IGNORED]:
		if not messages.has(line):
			return "never logged: %s" % line
	for message in messages:
		if message.contains("<") or message.contains("["):
			return "markup in: %s" % message
	return ""
