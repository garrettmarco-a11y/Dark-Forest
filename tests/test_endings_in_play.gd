extends RefCounted
## Reaches each of the five endings through the rules: an action or a turn, with the
## next turn started where the rules start it (hub/specs/turn_and_endings.md R5, R6).
## T-numbers without a file name are those of turn_and_endings.md, "W" is weapons.md.
## Expected numbers and texts are literals copied from the specs.
##
## Each test resolves the action alone, checks the state, and only then passes the
## action's outcome to Turn.after_action. The same generator goes on into the turn.

const GameScript := preload("res://scripts/sim/game.gd")
const TurnScript := preload("res://scripts/sim/turn.gd")
const StrikesScript := preload("res://scripts/sim/strikes.gd")
const AnomaliesScript := preload("res://scripts/sim/anomalies.gd")
const EndingsScript := preload("res://scripts/sim/endings.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const RELATIVISTIC := &"RELATIVISTIC_STRIKE"
const DIMENSIONAL := &"DIMENSIONAL_COLLAPSE"

## Where the specs say "any seed", this many are tried, from 0, so that some of the turns
## bring an anomaly.
const ANY_SEEDS := 30
const NO_SEED := "no seed found for the wanted rolls"

## Id: title, victory, body, log line.
const ENDINGS := {
	&"MISSION_COMPLETE": ["Mission Complete", true,
		"All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
		"VICTORY! All imminent threats neutralized."],
	&"DETECTED": ["Detected", false,
		"A superior civilization has fixed your coordinates. There is no second chance in the dark.",
		"DISASTER! A powerful civilization has detected you!"],
	&"UNIVERSE_COLLAPSE": ["Universe Collapse", false,
		"Too many dimensional wounds. Reality unraveled — everyone loses.",
		"UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone."],
	&"FIRST_CONTACT": ["First Contact", true,
		"The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
		"FIRST CONTACT! The probe responds with a message of peace."],
	&"NEW_PATH": ["A New Path", true,
		"The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
		"A NEW PATH... Your teams retrieve the data core."],
}
const TRACED := "Strike traced: sector %s was still warm. Detection +%d."
const PENALTY_2 := "Low internal stability increased detection level by 2!"


# --- Set-up ---

## The start turn_and_endings.md gives under "How to test", with other values for the
## given fields.
func _state(target: SignalData, fields := {}) -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.detection = 0.0
	state.threats_remaining = 10
	state.resources = 850.0
	state.universe_stability = 100
	state.internal_stability = 100
	state.secret_police_active = true
	state.current_signal = target
	for field in fields:
		state.set(field, fields[field])
	return state


func _natural(traits: Array[StringName] = []) -> SignalData:
	var result := SignalDataScript.new()
	result.phase = &"RED_SHIFT"
	result.source = &"GAS_GIANT"
	result.signal_type = &"NATURAL"
	result.distance = 50
	result.confidence = &"HIGH"
	result.traits = traits
	return result


func _hostile(powerful: bool, traits: Array[StringName] = []) -> SignalData:
	var result := _natural(traits)
	result.phase = &"BLUE_SHIFT"
	result.source = &"HABITABLE_PLANET"
	result.signal_type = &"BROADCAST"
	result.is_civilization = true
	result.is_threat = true
	result.is_powerful = powerful
	return result


## The anomaly on the scope with its choice waiting.
func _with_anomaly(type: StringName) -> GameState:
	var state := _state(AnomaliesScript.create(type, _rng(1)))
	state.active_event = state.current_signal
	return state


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _hit_roll(low: int, high: int) -> Dictionary:
	return {"randi": [1, 100], "in": [low, high]}


func _damage_roll(low := 5, high := 15) -> Dictionary:
	return {"randi": [5, 15], "in": [low, high]}


# --- Checks. Each adds what is wrong to problems. ---

func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		problems.append("%s is %s, not %s" % [what, got, expected])


func _between(problems: Array, what: String, got: float, low: float, high: float) -> void:
	if got < low or got > high:
		problems.append("%s is %s, not %s to %s" % [what, got, low, high])


func _result(problems: Array) -> String:
	return "; ".join(problems)


## The action is done, on turn 12, and nothing has been judged yet.
func _not_over(problems: Array, label: String, state: GameState) -> void:
	_same(problems, label + ": game over after the action", state.game_over, false)
	_same(problems, label + ": ending after the action", state.ending, &"")
	_same(problems, label + ": turn after the action", state.turn, 12)
	for id in ENDINGS:
		_same(problems, "%s: lines of %s after the action" % [label, id],
				_count(state, ENDINGS[id][3]), 0)


## Passes on the outcome of an action that ends the turn: turn 13 comes, with one
## income and a new signal.
func _next_turn(problems: Array, label: String, state: GameState, outcome: StringName,
		rng: RandomNumberGenerator) -> void:
	_same(problems, label + ": outcome", outcome, &"NEXT_TURN")
	var old_signal := state.current_signal
	var resources := state.resources
	TurnScript.after_action(state, outcome, rng)
	_same(problems, label + ": turn", state.turn, 13)
	_same(problems, label + ": resources", state.resources, resources + 7.0)
	if state.current_signal == null or state.current_signal == old_signal:
		problems.append(label + ": no new signal on the scope")


## Passes on an outcome that starts no turn: nothing at all changes.
func _no_turn(problems: Array, label: String, state: GameState, outcome: StringName,
		expected: StringName, rng: RandomNumberGenerator) -> void:
	_same(problems, label + ": outcome", outcome, expected)
	var before := state.snapshot()
	var rolls := rng.state
	TurnScript.after_action(state, outcome, rng)
	_same(problems, label + ": state after the outcome is passed on", state.snapshot(), before)
	_same(problems, label + ": generator after the outcome is passed on", rng.state, rolls)
	_same(problems, label + ": turn", state.turn, 12)


## The game ended as given, on the given turn, and a further turn changes nothing.
func _ended(problems: Array, label: String, state: GameState, id: StringName, turn: int,
		rng: RandomNumberGenerator) -> void:
	var expected: Array = ENDINGS[id]
	_same(problems, label + ": game over", state.game_over, true)
	_same(problems, label + ": ending", state.ending, id)
	_same(problems, label + ": title", state.ending_title, expected[0])
	_same(problems, label + ": victory", state.ending_victory, expected[1])
	_same(problems, label + ": body", state.ending_body, expected[2])
	_same(problems, label + ": choice pending", state.failure_choice_pending, false)
	_same(problems, label + ": turn at the end", state.turn, turn)
	if state.log_entries.is_empty():
		problems.append(label + ": the log is empty")
	else:
		_same(problems, label + ": last log entry", state.log_entries.back(),
				{"turn": turn, "message": expected[3]})
	for other in ENDINGS:
		_same(problems, "%s: lines of %s" % [label, other], _count(state, ENDINGS[other][3]),
				1 if other == id else 0)

	var before := state.snapshot()
	var rolls := rng.state
	TurnScript.start(state, rng)
	_same(problems, label + ": state after a further turn", state.snapshot(), before)
	_same(problems, label + ": generator after a further turn", rng.state, rolls)


func _count(state: GameState, message: String) -> int:
	var count := 0
	for entry in state.log_entries:
		if entry["message"] == message:
			count += 1
	return count


# --- The five endings ---

# T16
func test_mission_complete() -> String:
	var problems := []
	for seed_value in ANY_SEEDS:
		var label := "seed %d" % seed_value
		var state := _state(_hostile(false, [&"FRAGILE"]), {"threats_remaining": 1})
		var rng := _rng(seed_value)
		var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
		_not_over(problems, label, state)
		_same(problems, label + ": threats", state.threats_remaining, 0)
		# 850, less the cost of 80, and salvage of 28 to 50.
		_between(problems, label + ": resources after the strike", state.resources, 798.0, 820.0)
		_next_turn(problems, label, state, outcome, rng)
		_ended(problems, label, state, &"MISSION_COMPLETE", 13, rng)
	return _result(problems)


# T106. The target of T16, but harmless.
func test_a_strike_on_a_harmless_civilization() -> String:
	var problems := []
	_same(problems, "STRIKE_HARMLESS_THREAT_CHANCE", Balance.STRIKE_HARMLESS_THREAT_CHANCE, 0.5)
	var threats := {}
	for seed_value in range(1, 201):
		var label := "seed %d" % seed_value
		var target := _hostile(false, [&"FRAGILE"])
		target.is_threat = false
		var state := _state(target)
		_same(problems, label + ": outcome",
				StrikesScript.strike(state, RELATIVISTIC, _rng(seed_value)), &"NEXT_TURN")
		_not_over(problems, label, state)
		_same(problems, label + ": internal stability", state.internal_stability, 100)
		threats[state.threats_remaining] = true
	var counts := threats.keys()
	counts.sort()
	_same(problems, "the threats remaining that occur", counts, [10, 11])
	return _result(problems)


# T17
func test_detected_by_a_strike() -> String:
	var problems := []
	var rng := Helpers.rng_for([_hit_roll(1, 85)])
	if rng == null:
		return NO_SEED
	var state := _state(_hostile(true, [&"FRAGILE"]), {"detection": 75.0, "threats_remaining": 5})
	var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
	_not_over(problems, "strike", state)
	_same(problems, "detection", state.detection, 100.0)
	_same(problems, "threats", state.threats_remaining, 4)
	_next_turn(problems, "strike", state, outcome, rng)
	_ended(problems, "strike", state, &"DETECTED", 13, rng)
	return _result(problems)


# T18
func test_detected_by_waiting_it_out() -> String:
	var problems := []
	for seed_value in ANY_SEEDS:
		var label := "seed %d" % seed_value
		var state := _state(_natural(), {
			"detection": 90.0, "failure_choice_pending": true, "failed_weapon": RELATIVISTIC,
		})
		var rng := _rng(seed_value)
		var outcome := StrikesScript.choose_after_failure(state, &"WAIT_IT_OUT", rng)
		_no_turn(problems, label, state, outcome, &"GAME_OVER", rng)
		_same(problems, label + ": detection", state.detection, 100.0)
		_same(problems, label + ": resources", state.resources, 850.0)
		_ended(problems, label, state, &"DETECTED", 12, rng)
	return _result(problems)


# T21 and W T47. Universe stability is set directly to 5, because bringing it there
# from 100 takes many collapses.
func test_universe_collapse() -> String:
	var problems := []
	# The least damage leaves exactly 0.
	var least := Helpers.rng_for([_damage_roll(5, 5)])
	if least == null:
		return NO_SEED
	var generators := {"least damage": least}
	for seed_value in ANY_SEEDS:
		generators["seed %d" % seed_value] = _rng(seed_value)
	for label: String in generators:
		var rng: RandomNumberGenerator = generators[label]
		var state := _state(_natural(), {"universe_stability": 5})
		var outcome := StrikesScript.strike(state, DIMENSIONAL, rng)
		_not_over(problems, label, state)
		_between(problems, label + ": universe stability", state.universe_stability,
				0 if rng == least else -10, 0)
		_same(problems, label + ": resources after the strike", state.resources, 450.0)
		_next_turn(problems, label, state, outcome, rng)
		_ended(problems, label, state, &"UNIVERSE_COLLAPSE", 13, rng)
	return _result(problems)


# T22. The spy probe is set directly, because a turn brings one only by a small chance.
func test_first_contact() -> String:
	var problems := []
	var rng := Helpers.rng_for([{"randf": [0.7, 1.0]}])
	if rng == null:
		return NO_SEED
	var state := _with_anomaly(&"SPY_PROBE")
	var outcome := AnomaliesScript.choose(state, &"CONTACT", rng)
	_no_turn(problems, "contact", state, outcome, &"GAME_OVER", rng)
	_no_income(problems, "contact", state)
	_ended(problems, "contact", state, &"FIRST_CONTACT", 12, rng)
	return _result(problems)


# T23. The tomb world is set directly, because it is by far the rarest anomaly: about
# one turn in 380 brings one.
func test_a_new_path() -> String:
	var problems := []
	for seed_value in ANY_SEEDS:
		var label := "seed %d" % seed_value
		var state := _with_anomaly(&"TOMB_WORLD")
		var rng := _rng(seed_value)
		var outcome := AnomaliesScript.choose(state, &"INVESTIGATE", rng)
		_no_turn(problems, label, state, outcome, &"GAME_OVER", rng)
		_no_income(problems, label, state)
		_ended(problems, label, state, &"NEW_PATH", 12, rng)
	return _result(problems)


## The amounts are still those of _state.
func _no_income(problems: Array, label: String, state: GameState) -> void:
	_same(problems, label + ": resources", state.resources, 850.0)


# --- Resources, which end nothing ---

## The purchases of T19 (a): name, price, the call of Game, its arguments, and the fields
## that must be set for only the price to stand in the way.
const PURCHASES := [
	["Relativistic Strike", 80.0, "use_weapon", [&"RELATIVISTIC_STRIKE"], {}],
	["Dimensional Collapse", 400.0, "use_weapon", [&"DIMENSIONAL_COLLAPSE"], {}],
	["Stealth Probe", 60.0, "use_weapon", [&"STEALTH_PROBE"], {}],
	["Quantum Spy", 102.0, "use_weapon", [&"QUANTUM_SPY"], {}],
	["Precision", 80.0, "queue_research", [[&"RELATIVISTIC_STRIKE", &"PRECISION"]], {}],
	["scramblers", 75.0, "upgrade_scramblers", [], {}],
	["secret police", 150.0, "establish_secret_police", [], {"secret_police_active": false}],
	["retrieval team", 50.0, "deploy_retrieval_team", [], {}],
	["decoy", 100.0, "build_decoy", [],
		{"owned_upgrades": {[&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]: true}}],
]


func _game(fields: Dictionary) -> Game:
	var game := GameScript.new(_rng(1))
	game.state = _state(_natural(), fields)
	return game


## Everything but the log, where a refusal may add a line, with the generator's state.
func _all_but_the_log(game: Game) -> Dictionary:
	var result := game.state.snapshot()
	result.erase("log_entries")
	result["rng.state"] = game.rng.state
	return result


# T19 (a)
func test_t19_each_purchase_is_refused_just_below_its_price() -> String:
	var problems := []
	for purchase in PURCHASES:
		var label: String = purchase[0]
		var price: float = purchase[1]
		var game := _game(purchase[4].merged({"resources": price - 0.01}))
		var before := _all_but_the_log(game)
		_same(problems, label + ": outcome", game.callv(purchase[2], purchase[3]), &"PLAYER_ACTS")
		_same(problems, label + ": resources", game.state.resources, price - 0.01)
		_not_over(problems, label, game.state)
		# So nothing was bought either.
		_same(problems, label + ": the state", _all_but_the_log(game), before)

		# With the price in hand it is accepted, so only the price stood in the way.
		game = _game(purchase[4].merged({"resources": price}))
		before = _all_but_the_log(game)
		game.callv(purchase[2], purchase[3])
		if _all_but_the_log(game) == before:
			problems.append(label + ": refused with the price in hand")
	return _result(problems)


# T19 (b)
func test_t19_the_emergency_collapse_is_refused_just_below_its_price() -> String:
	var problems := []
	var game := _game({
		"resources": 399.99, "failure_choice_pending": true, "failed_weapon": RELATIVISTIC,
	})
	var before := _all_but_the_log(game)
	_same(problems, "outcome", game.choose_after_failure(&"EMERGENCY_COLLAPSE"), &"CHOICE_PENDING")
	_same(problems, "resources", game.state.resources, 399.99)
	_same(problems, "choice pending", game.state.failure_choice_pending, true)
	_not_over(problems, "collapse", game.state)
	_same(problems, "the state", _all_but_the_log(game), before)
	return _result(problems)


# --- Limits, and two results at once ---

# T20
func test_resources_of_exactly_0_do_not_end_the_game() -> String:
	var problems := []
	for seed_value in ANY_SEEDS:
		var label := "seed %d" % seed_value
		# The cost of a Relativistic Strike at distance 50.
		var state := _state(_natural([&"FRAGILE"]), {"resources": 80.0})
		var rng := _rng(seed_value)
		var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
		_same(problems, label + ": outcome", outcome, &"NEXT_TURN")
		_same(problems, label + ": resources", state.resources, 0.0)
		_same(problems, label + ": the check", EndingsScript.check(state), false)
		_not_over(problems, label, state)
	return _result(problems)


# T26
func test_last_threat_and_detection_100_together_are_a_victory() -> String:
	var problems := []
	var rng := Helpers.rng_for([_hit_roll(1, 85)])
	if rng == null:
		return NO_SEED
	var state := _state(_hostile(true, [&"FRAGILE"]), {"detection": 75.0, "threats_remaining": 1})
	var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
	_not_over(problems, "strike", state)
	_same(problems, "threats", state.threats_remaining, 0)
	_same(problems, "detection", state.detection, 100.0)
	_next_turn(problems, "strike", state, outcome, rng)
	_ended(problems, "strike", state, &"MISSION_COMPLETE", 13, rng)
	return _result(problems)


# W T46
func test_emergency_collapse_on_the_last_threat_at_detection_100_is_a_victory() -> String:
	var problems := []
	# The miss at 60%, then the collapse, which hits at 100%.
	var rng := Helpers.rng_for([_hit_roll(61, 100), _damage_roll(), _hit_roll(1, 100)])
	if rng == null:
		return NO_SEED
	var state := _state(_hostile(true), {"detection": 85.0, "threats_remaining": 1})
	var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
	_no_turn(problems, "miss", state, outcome, &"CHOICE_PENDING", rng)
	_not_over(problems, "miss", state)
	_same(problems, "detection after the miss", state.detection, 100.0)
	_same(problems, "threats after the miss", state.threats_remaining, 1)
	_same(problems, "choice pending after the miss", state.failure_choice_pending, true)

	outcome = StrikesScript.choose_after_failure(state, &"EMERGENCY_COLLAPSE", rng)
	_not_over(problems, "collapse", state)
	_same(problems, "detection after the collapse", state.detection, 100.0)
	_same(problems, "threats after the collapse", state.threats_remaining, 0)
	_next_turn(problems, "collapse", state, outcome, rng)
	_ended(problems, "collapse", state, &"MISSION_COMPLETE", 13, rng)
	return _result(problems)


## The entries of sector_traces for a sector that was struck on these turns.
func _traces(sector: StringName, turns: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for turn: int in turns:
		result.append({"sector": sector, "turn": turn})
	return result


# T100. The T100 of weapons.md is another test, in test_sector_traces.gd.
func test_trace_detection_ends_nothing_before_the_next_turn() -> String:
	var problems := []
	for case in [
		# Detection and threats before the strike, detection after it, the ending.
		[80.0, 5, 100.0, &"DETECTED"], [80.0, 1, 100.0, &"MISSION_COMPLETE"], [79.9, 5, 99.9, &""],
	]:
		var label := "detection %s, threats %d" % [case[0], case[1]]
		# The strike itself raises no detection.
		var rng := Helpers.rng_for([{"randf": [0.3, 1.0]}])
		if rng == null:
			return NO_SEED
		var target := _hostile(false, [&"FRAGILE"])
		var state := _state(target, {
			"detection": case[0], "threats_remaining": case[1],
			"sector_traces": _traces(target.sector(), [10, 11]),
		})
		var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
		_not_over(problems, label, state)
		_same(problems, label + ": traces", state.sector_traces,
				_traces(target.sector(), [10, 11, 12]))
		_same(problems, label + ": last line", state.log_entries.back(),
				{"turn": 12, "message": TRACED % [target.sector(), 20]})
		_between(problems, label + ": detection", state.detection, case[2] - 0.001, case[2] + 0.001)
		_same(problems, label + ": threats", state.threats_remaining, case[1] - 1)
		_next_turn(problems, label, state, outcome, rng)
		if case[3] == &"":
			_same(problems, label + ": game over", state.game_over, false)
		else:
			_ended(problems, label, state, case[3], 13, rng)
			_same(problems, label + ": detection at the end", state.detection, 100.0)
	return _result(problems)


# T102. The T102 of weapons.md is another test, in test_sector_traces.gd.
func test_an_emergency_collapse_in_a_warm_sector_at_detection_100() -> String:
	var problems := []
	for case in [[1, &"MISSION_COMPLETE"], [5, &"DETECTED"]]:
		var label := "threats %d" % case[0]
		# The miss at 60%, then the collapse, which hits at 100%.
		var rng := Helpers.rng_for([_hit_roll(61, 100), _damage_roll(), _hit_roll(1, 100)])
		if rng == null:
			return NO_SEED
		var target := _hostile(true)
		var state := _state(target, {
			"detection": 85.0, "threats_remaining": case[0],
			"sector_traces": _traces(target.sector(), [8]),
		})
		var outcome := StrikesScript.strike(state, RELATIVISTIC, rng)
		_no_turn(problems, label + ", miss", state, outcome, &"CHOICE_PENDING", rng)
		_same(problems, label + ": detection after the miss", state.detection, 100.0)
		_same(problems, label + ": traces after the miss", state.sector_traces,
				_traces(target.sector(), [8]))

		outcome = StrikesScript.choose_after_failure(state, &"EMERGENCY_COLLAPSE", rng)
		_not_over(problems, label, state)
		_same(problems, label + ": detection after the collapse", state.detection, 100.0)
		_same(problems, label + ": traces after the collapse", state.sector_traces,
				_traces(target.sector(), [8, 12]))
		_same(problems, label + ": last line", state.log_entries.back(),
				{"turn": 12, "message": TRACED % [target.sector(), 10]})
		_next_turn(problems, label, state, outcome, rng)
		_ended(problems, label, state, case[1], 13, rng)
	return _result(problems)


# R5: an emergency collapse that misses is judged directly. The state is that of W T45.
func test_missed_emergency_collapse_ends_the_game_with_no_new_turn() -> String:
	var problems := []
	# It hits at 85%.
	var rng := Helpers.rng_for([_damage_roll(), _hit_roll(86, 100)])
	if rng == null:
		return NO_SEED
	var state := _state(_hostile(true, [&"TECHNOLOGICALLY_ADVANCED"]), {
		"detection": 80.0, "threats_remaining": 5,
		"failure_choice_pending": true, "failed_weapon": RELATIVISTIC,
	})
	var outcome := StrikesScript.choose_after_failure(state, &"EMERGENCY_COLLAPSE", rng)
	_no_turn(problems, "collapse", state, outcome, &"GAME_OVER", rng)
	_same(problems, "detection", state.detection, 100.0)
	_same(problems, "threats", state.threats_remaining, 6)
	# Only the cost of 400 is gone.
	_same(problems, "resources", state.resources, 450.0)
	_ended(problems, "collapse", state, &"DETECTED", 12, rng)
	return _result(problems)


# R5, "The turn can add to the result". Universe stability is set directly, as in
# test_universe_collapse. Without the penalty the same strike ends in the collapse.
func test_penalty_of_the_new_turn_turns_a_collapse_into_detected() -> String:
	var problems := []
	for case in [[40, 100.0, &"DETECTED"], [100, 98.0, &"UNIVERSE_COLLAPSE"]]:
		var label := "internal stability %d" % case[0]
		# The strike itself raises no detection.
		var rng := Helpers.rng_for([_damage_roll(), {"randf": [0.3, 1.0]}, _hit_roll(1, 100)])
		if rng == null:
			return NO_SEED
		var state := _state(_natural(), {
			"universe_stability": 5, "detection": 98.0, "internal_stability": case[0],
		})
		var outcome := StrikesScript.strike(state, DIMENSIONAL, rng)
		_not_over(problems, label, state)
		_between(problems, label + ": universe stability", state.universe_stability, -10, 0)
		_same(problems, label + ": detection after the strike", state.detection, 98.0)
		_next_turn(problems, label, state, outcome, rng)
		_same(problems, label + ": detection", state.detection, case[1])
		_same(problems, label + ": penalty lines", _count(state, PENALTY_2),
				1 if case[0] == 40 else 0)
		_ended(problems, label, state, case[2], 13, rng)
	return _result(problems)
