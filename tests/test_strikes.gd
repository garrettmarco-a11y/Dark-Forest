extends RefCounted
## Checks strikes and the failed-strike choice against hub/specs/weapons.md (W),
## hunters.md (H) and archive.md (A). T-numbers are those specs' tests.
## Nothing here starts a turn. Where a spec's test does so to reach an ending, the
## ending check is called directly instead, and the test says so.
##
## Every action goes through _act, which checks the outcome, every field of the
## state, the exact log lines, and that the action made the listed draws and no
## others. A field that is not named in "changes" must be as it was before.

const StrikesScript := preload("res://scripts/sim/strikes.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const RELATIVISTIC := &"RELATIVISTIC_STRIKE"
const DIMENSIONAL := &"DIMENSIONAL_COLLAPSE"
const EMERGENCY := &"EMERGENCY_COLLAPSE"
const SPY := &"QUANTUM_SPY"
const WAIT := &"WAIT_IT_OUT"

const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const SILENT := [&"RELATIVISTIC_STRIKE", &"SILENT"]
const STRIKE_LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const VOID := [&"DIMENSIONAL_COLLAPSE", &"VOID"]
const OBLIVION := [&"DIMENSIONAL_COLLAPSE", &"OBLIVION"]
const COLLAPSE_LOGISTICS := [&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"]
const CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]
const ADVANCED_DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]

const NOT_ENOUGH := {
	RELATIVISTIC: "Not enough resources for Relativistic strike.",
	DIMENSIONAL: "Not enough resources for Dimensional collapse.",
}
const NEUTRALIZED := {
	RELATIVISTIC: "Strike confirmed technosignature. Relativistic strike neutralized a hostile civilization.",
	DIMENSIONAL: "Strike confirmed technosignature. Dimensional collapse neutralized a hostile civilization.",
}
const FAILURE := {
	RELATIVISTIC: "Failure! Relativistic strike did not neutralize the signal.",
	DIMENSIONAL: "Failure! Dimensional collapse did not neutralize the signal.",
}
const DECISION := "Command demands a decision: authorize emergency dimensional collapse or hold position and wait it out."
const LIMITED_VALUE := "Strike confirmed technosignature, but post-action review suggests limited strategic value."
const SEEN_LINE := "The strike was seen by unknown observers — strategic risk has increased."
const NATURAL_SOURCE := "Action completed. No technosignature confirmed — likely natural source."
const INSUFFICIENT := "Insufficient resources for emergency dimensional collapse."
const AUTHORIZED := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const COLLAPSE_FAILED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."
const HOLD_FIRE := "You hold fire. The signal remains on scope — unresolved."
const MATRIX := "The threat matrix worsens while you hesitate."
const MOMENTUM := "An uncatalogued technosignature gains strategic momentum."
const DESTROYED := "HUNTER DESTROYED! You are safe... for now."
const TRACED := "Strike traced: sector %s was still warm. Detection +%d."
const DISASTER := "DISASTER! A powerful civilization has detected you!"

# Draws, for tests/helpers.gd.
const RAISES := {"randf": [0.0, 0.3]}  # The detection roll of R6.
const QUIET := {"randf": [0.3, 1.0]}
const ANY_RANDF := {"randf": [0.0, 1.1]}
const ANY_HIT_ROLL := {"randi": [1, 100], "in": [1, 100]}
const ANY_DAMAGE := {"randi": [5, 15], "in": [5, 15]}
const THREAT_ADDED := {"randf": [0.0, 0.55]}  # The rolls of Wait It Out.
const NO_THREAT_ADDED := {"randf": [0.55, 1.0]}
const CIV_ADDED := {"randf": [0.0, 0.35]}
const NO_CIV_ADDED := {"randf": [0.35, 1.0]}
const WAS_SEEN := {"randf": [0.0, 0.5]}  # The last roll of a hit on a harmless civilization.
const NOT_SEEN := {"randf": [0.5, 1.0]}

const NO_HUNTER := {"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0}

## The messages seen by _act, for T53.
var _seen := {}


# --- Draws and lines ---

func _hit_roll(low: int, high := -1) -> Dictionary:
	return {"randi": [1, 100], "in": [low, low if high == -1 else high]}


func _damage_roll(value: int) -> Dictionary:
	return {"randi": [5, 15], "in": [value, value]}


## The one salvage roll of a weapon.
func _salvage_roll(weapon: StringName, resources: int) -> Dictionary:
	return {"randi": [28, 50] if weapon == RELATIVISTIC else [45, 75], "in": [resources, resources]}


func _salvage(resources: int) -> String:
	return "Salvage from confirmed civilization: +%d resources." % resources


func _damaged(amount: int) -> String:
	return "Universe stability decreased by %d" % amount


# --- Signals and states ---

func _natural(powerful := false, traits := []) -> SignalData:
	var target := SignalDataScript.new()
	target.phase = &"RED_SHIFT"
	target.source = &"GAS_GIANT"
	target.signal_type = &"NATURAL"
	target.distance = 50
	target.is_powerful = powerful
	target.traits.assign(traits)
	return target


func _harmless(powerful := false, traits := []) -> SignalData:
	var target := _natural(powerful, traits)
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"MATHEMATICAL"
	target.is_civilization = true
	return target


func _hostile(powerful := false, traits := []) -> SignalData:
	var target := _harmless(powerful, traits)
	target.is_threat = true
	return target


## "The set Hunter" of hunters.md, or the same as a civilization.
func _hunter(is_civilization := false) -> SignalData:
	var target := _natural(true, [&"AGGRESSIVE", &"TECHNOLOGICALLY_ADVANCED"])
	target.phase = &"NEUTRAL"
	target.signal_type = &"SIMPLE"
	target.is_hunter = true
	target.is_threat = true
	if is_civilization:
		target.source = &"HABITABLE_PLANET"
		target.signal_type = &"COMPLEX"
		target.is_civilization = true
	return target


func _anomaly() -> SignalData:
	var target := SignalDataScript.new()
	target.is_event = true
	target.is_powerful = true
	target.anomaly_type = &"SPY_PROBE"
	target.phase = &"NEUTRAL"
	target.source = &"NEAR_SYSTEM"
	target.signal_type = &"SIMPLE"
	target.distance = 3
	return target


## A run on turn 12 with the signal on the scope, then the given fields.
func _state(target: SignalData, fields := {}, upgrades := []) -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.resources = 5000.0
	state.detection = 10.0
	state.threats_remaining = 10
	state.current_signal = target
	if target != null and target.is_hunter:
		state.detection = 60.0
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	for field in fields:
		state.set(field, fields[field])
	for upgrade in upgrades:
		state.owned_upgrades[upgrade] = true
	return state


## The same after a missed Relativistic Strike.
func _pending(target: SignalData, fields := {}, upgrades := []) -> GameState:
	var state := _state(target, fields, upgrades)
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	state.archive[target.signature()] = true
	return state


# --- Checks ---

## Makes the draws on a generator, and returns the results.
func _make_draws(rng: RandomNumberGenerator, draws: Array) -> Array:
	var results := []
	for draw in draws:
		if draw.has("randf"):
			results.append(rng.randf())
		else:
			results.append(rng.randi_range(draw["randi"][0], draw["randi"][1]))
	return results


## What the draws will be in an action that is given them.
func _results_of(draws: Array) -> Array:
	var rng := Helpers.rng_for(draws)
	return [] if rng == null else _make_draws(rng, draws)


func _same(a: Variant, b: Variant) -> bool:
	if a is float and (b is float or b is int):
		return absf(a - b) < 0.001
	return a == b


## The first field that is not as expected, or "".
func _difference(before: Dictionary, after: Dictionary, changes: Dictionary) -> String:
	for field in changes:
		if not before.has(field):
			return "the state has no field %s" % field
	for field in after:
		var expected = changes[field] if changes.has(field) else before[field]
		if not _same(after[field], expected):
			return "%s is %s, not %s" % [field, after[field], expected]
	return ""


## Calls action(rng) with a generator that will make the draws. Returns "" or what
## is not as expected.
func _act(state: GameState, action: Callable, draws: Array, outcome: StringName,
		changes: Dictionary, lines: Array) -> String:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		return "no seed gives the draws %s" % [draws]
	var by_hand := RandomNumberGenerator.new()
	by_hand.seed = rng.seed
	_make_draws(by_hand, draws)

	var before := state.snapshot()
	var target := state.current_signal
	var hunter := state.hunter_signal
	var expected := changes.duplicate()
	expected["log_entries"] = before["log_entries"].duplicate()
	for line in lines:
		expected["log_entries"].append({"turn": state.turn, "message": line})
	var returned = action.call(rng)
	for i in range(before["log_entries"].size(), state.log_entries.size()):
		_seen[state.log_entries[i]["message"]] = true

	if returned != outcome:
		return "returned %s, not %s" % [returned, outcome]
	var difference := _difference(before, state.snapshot(), expected)
	if difference != "":
		return difference
	if state.current_signal != target:
		return "another object is on the scope"
	if not changes.has("hunter_signal") and state.hunter_signal != hunter:
		return "the Hunter is another object"
	if rng.state != by_hand.state:
		return "did not make exactly the draws %s" % [draws]
	return ""


## A strike that is carried out, so the signature must end up in the archive.
func _strike(state: GameState, weapon: StringName, draws: Array, outcome: StringName,
		changes: Dictionary, lines: Array) -> String:
	var all := changes.duplicate()
	all["archive"] = state.archive.duplicate()
	all["archive"][state.current_signal.signature()] = true
	var reason := StrikesScript.strike_refusal(state, weapon)
	if reason != &"":
		return "%s would be refused: %s" % [weapon, reason]
	return _act(state, func(rng): return StrikesScript.strike(state, weapon, rng),
			draws, outcome, all, lines)


## A strike that misses.
func _miss(state: GameState, weapon: StringName, draws: Array, changes: Dictionary,
		lines_before := []) -> String:
	var all := changes.duplicate()
	all["failure_choice_pending"] = true
	all["failed_weapon"] = weapon
	return _strike(state, weapon, draws, &"CHOICE_PENDING", all,
			lines_before + [FAILURE[weapon], DECISION])


## A choice that is carried out, so none is pending after it. The only ending that
## these tests reach in this way is "Detected".
func _choose(state: GameState, choice: StringName, draws: Array, outcome: StringName,
		changes: Dictionary, lines: Array) -> String:
	var all := changes.duplicate()
	all["failure_choice_pending"] = false
	all["failed_weapon"] = &""
	if outcome == &"GAME_OVER":
		all["game_over"] = true
		all["ending"] = &"DETECTED"
		all["ending_title"] = "Detected"
		all["ending_body"] = "A superior civilization has fixed your coordinates. There is no second chance in the dark."
		all["ending_victory"] = false
	var reason := StrikesScript.failure_choice_refusal(state, choice)
	if reason != &"":
		return "%s would be refused: %s" % [choice, reason]
	return _act(state, func(rng): return StrikesScript.choose_after_failure(state, choice, rng),
			draws, outcome, all, lines)


## The change to the list of known worlds when the first civilization is left alone by a
## choice: one record of it (known_worlds.md R2, R3). No range is verified in these tests.
func _added(target: SignalData) -> Dictionary:
	return {"known_worlds": [{
		"number": 1, "signal_data": target.to_dict(), "first_turn": 12, "last_seen_turn": 12,
		"stage": &"EMERGING", "seen_stage": &"EMERGING", "destroyed_turn": 0,
		"read_distance": maxi(target.distance + target.range_error, 1),
	}]}


## The change to the list of struck worlds when a strike hits this civilization, the first
## in the game (known_worlds.md R16).
func _struck(target: SignalData) -> Dictionary:
	return {"struck_worlds": [{
		"bearing": target.bearing(), "distance": maxi(target.distance + target.range_error, 1),
		"turn": 12,
	}]}


## The change to the traces when a strike hits this target, the first that leaves one
## (weapons.md R17).
func _traced(target: SignalData) -> Dictionary:
	return {"sector_traces": [{"sector": target.sector(), "turn": 12}]}


## Both, for a hit on a civilization that is not suppressed.
func _struck_and_traced(target: SignalData) -> Dictionary:
	return _struck(target).merged(_traced(target))


func _strike_refused(state: GameState, weapon: StringName, reason: StringName, lines := []) -> String:
	var before := state.snapshot()
	var given := StrikesScript.strike_refusal(state, weapon)
	if given != reason:
		return "%s: the reason is %s, not %s" % [weapon, given, reason]
	var difference := _difference(before, state.snapshot(), {})
	if difference != "":
		return "the query changed the state: %s" % difference
	return _act(state, func(rng): return StrikesScript.strike(state, weapon, rng),
			[], &"PLAYER_ACTS", {}, lines)


func _choice_refused(state: GameState, choice: StringName, reason: StringName,
		outcome := &"PLAYER_ACTS", lines := []) -> String:
	var before := state.snapshot()
	var given := StrikesScript.failure_choice_refusal(state, choice)
	if given != reason:
		return "%s: the reason is %s, not %s" % [choice, given, reason]
	var difference := _difference(before, state.snapshot(), {})
	if difference != "":
		return "the query changed the state: %s" % difference
	return _act(state, func(rng): return StrikesScript.choose_after_failure(state, choice, rng),
			[], outcome, {}, lines)


## Checks for an ending directly, in place of starting the next turn.
func _ends_as(state: GameState, ending: StringName) -> String:
	if state.game_over:
		return "over before the ending check"
	Endings.check(state)
	return "" if state.ending == ending else "the ending is '%s', not %s" % [state.ending, ending]


func _expect(condition: bool, message: String) -> String:
	return "" if condition else message


## The first problem in a list of results, or "".
func _first(results: Array) -> String:
	for i in results.size():
		if results[i] != "":
			return "check %d: %s" % [i + 1, results[i]]
	return ""


# --- Worked runs (weapons.md) ---

# W T25, T48
func test_worked_run_a_a_hit() -> String:
	var state := _state(_hostile(true), {"resources": 850.0}, [PRECISION, CLOAKING])
	return _strike(state, RELATIVISTIC, [_hit_roll(72), _salvage_roll(RELATIVISTIC, 28)],
			&"NEXT_TURN",
			{"resources": 798, "threats_remaining": 9, "detection": 32, "confirmed_strikes": 1}
					.merged(_struck_and_traced(state.current_signal)),
			[_salvage(28), NEUTRALIZED[RELATIVISTIC]])


func _run_b_state() -> GameState:
	var target := _hostile(true, [&"TECHNOLOGICALLY_ADVANCED"])
	target.distance = 100
	return _state(target, {"resources": 850.0, "detection": 20.0})


# W T42
func test_worked_run_b_two_misses() -> String:
	var state := _run_b_state()
	return _first([
		_miss(state, RELATIVISTIC, [_hit_roll(41)], {"resources": 730, "detection": 40}),
		_choose(state, EMERGENCY, [_damage_roll(10), _hit_roll(86)], &"NEXT_TURN",
				{"resources": 130, "universe_stability": 90, "detection": 65, "threats_remaining": 11}
						.merged(_added(state.current_signal)),
				[AUTHORIZED, _damaged(10), COLLAPSE_FAILED]),
	])


func test_worked_run_c_a_miss_then_waiting() -> String:
	var state := _run_b_state()
	return _first([
		_miss(state, RELATIVISTIC, [_hit_roll(41)], {"resources": 730, "detection": 40}),
		_choose(state, WAIT, [NO_THREAT_ADDED, CIV_ADDED], &"NEXT_TURN",
				{"detection": 52, "threats_remaining": 11}.merged(_added(state.current_signal)),
				[HOLD_FIRE, MOMENTUM]),
	])


# --- Refusals (R7) ---

# W T14
func test_strike_refused_when_over_pending_or_too_poor() -> String:
	var results := []
	for weapon in [RELATIVISTIC, DIMENSIONAL]:
		var target := _hostile()
		var cost := WeaponMath.cost(_state(target), weapon, target)
		results.append(_strike_refused(_state(target, {"game_over": true}), weapon, &"GAME_OVER"))
		results.append(_strike_refused(_pending(target), weapon, &"CHOICE_PENDING"))
		results.append(_strike_refused(_state(target, {"resources": cost - 0.01}), weapon,
				&"NOT_ENOUGH_RESOURCES", [NOT_ENOUGH[weapon]]))
	return _first(results)


func test_strike_refused_without_a_signal() -> String:
	return _first([
		_strike_refused(_state(null), RELATIVISTIC, &"NO_SIGNAL"),
		_strike_refused(_state(null), DIMENSIONAL, &"NO_SIGNAL"),
	])


# H R4, and the strikes of H T11
func test_strike_refused_on_a_hunter_while_an_anomaly_waits() -> String:
	var fields := {"active_event": _anomaly()}
	return _first([
		_strike_refused(_state(_hunter(), fields), RELATIVISTIC, &"ANOMALY_WAITING"),
		_strike_refused(_state(_hunter(), fields), DIMENSIONAL, &"ANOMALY_WAITING"),
	])


func test_only_the_two_strikes_are_strikes() -> String:
	var results := []
	for weapon in [&"STEALTH_PROBE", &"QUANTUM_SPY", &"EMERGENCY_COLLAPSE", &"NONE", &""]:
		results.append(_strike_refused(_state(_hostile()), weapon, &"NOT_A_STRIKE"))
	return _first(results)


# No strike can be at 0% with the game's data (R5), so only the line is checked.
func test_line_of_an_ineffective_strike() -> String:
	var line: String = StrikesScript.STRIKE_REFUSAL_LINES[&"INEFFECTIVE"] % "Relativistic strike"
	return _expect(line == "Relativistic strike is ineffective against this target's traits.", line)


func test_the_first_reason_that_applies_is_given() -> String:
	var event := {"active_event": _anomaly(), "resources": 0.0}
	var over := _pending(_hunter(), event)
	over.game_over = true
	var no_signal := _pending(_hunter(), event)
	no_signal.current_signal = null
	return _first([
		_strike_refused(over, RELATIVISTIC, &"GAME_OVER"),
		_strike_refused(no_signal, RELATIVISTIC, &"NO_SIGNAL"),
		_strike_refused(_pending(_hunter(), event), RELATIVISTIC, &"CHOICE_PENDING"),
		_strike_refused(_state(_hunter(), event), RELATIVISTIC, &"ANOMALY_WAITING"),
	])


# W T16, and edge case 2: the cost is not rounded
func test_resources_equal_to_the_cost_are_enough() -> String:
	var results := []
	for weapon in [RELATIVISTIC, DIMENSIONAL]:
		var target := _natural()
		var state := _state(target)
		state.resources = WeaponMath.cost(state, weapon, target)
		var draws := [QUIET, _hit_roll(1)]
		var changes := {"resources": 0}.merged(_traced(target))
		var lines := [NATURAL_SOURCE]
		if weapon == DIMENSIONAL:
			draws.push_front(_damage_roll(5))
			changes["universe_stability"] = 95
			lines.push_front(_damaged(5))
		results.append(_strike(state, weapon, draws, &"NEXT_TURN", changes, lines))
		results.append(_expect(state.resources == 0.0, "resources are not exactly 0"))
	var far := _natural()
	far.distance = 100
	results.append(_strike_refused(_state(far, {"resources": 492.0}, [COLLAPSE_LOGISTICS]),
			DIMENSIONAL, &"NOT_ENOUGH_RESOURCES", [NOT_ENOUGH[DIMENSIONAL]]))
	return _first(results)


# W T17
func test_an_anomaly_cannot_be_struck() -> String:
	var results := []
	for weapon in [RELATIVISTIC, DIMENSIONAL]:
		var target := _anomaly()
		var state := _state(target, {"resources": 1000000.0, "active_event": target})
		for upgrade in Balance.UPGRADE_TREE:
			state.owned_upgrades[[upgrade["group"], upgrade["id"]]] = true
		results.append(_strike_refused(state, weapon, &"NOT_ENOUGH_RESOURCES", [NOT_ENOUGH[weapon]]))
	return _first(results)


func test_nothing_is_possible_before_turn_1() -> String:
	var results := []
	for target in [null, _hostile()]:
		for pending in [false, true]:
			for id in [RELATIVISTIC, DIMENSIONAL, &"NONE"]:
				var state := GameStateScript.new()
				state.current_signal = target
				state.failure_choice_pending = pending
				results.append(_strike_refused(state, id, &"GAME_OVER"))
			for id in [EMERGENCY, WAIT, &"NONE"]:
				var state := GameStateScript.new()
				state.current_signal = target
				state.failure_choice_pending = pending
				results.append(_choice_refused(state, id, &"GAME_OVER"))
	return _first(results)


func test_queries_of_allowed_actions_change_nothing() -> String:
	for target in [_natural(), _hostile(true), _hunter()]:
		var state := _state(target)
		var pending := _pending(target)
		var before := state.snapshot()
		var pending_before := pending.snapshot()
		for i in 3:
			for weapon in [RELATIVISTIC, DIMENSIONAL]:
				if StrikesScript.strike_refusal(state, weapon) != &"":
					return "%s is refused" % weapon
			for choice in [EMERGENCY, WAIT]:
				if StrikesScript.failure_choice_refusal(pending, choice) != &"":
					return "%s is refused" % choice
		if state.snapshot() != before or pending.snapshot() != pending_before:
			return "a query changed the state"
	return ""


# --- Carrying out a strike (R8) ---

# W T18
func test_universe_damage_at_each_upgrade_level() -> String:
	var levels := [
		[[], [5, 10, 15]],
		[[VOID], [4, 8, 12]],
		[[VOID, OBLIVION], [2, 5, 8]],
	]
	var results := []
	for level in levels:
		for i in 3:
			var damage: int = level[1][i]
			results.append(_strike(_state(_natural(), {}, level[0]), DIMENSIONAL,
					[_damage_roll([5, 10, 15][i]), QUIET, ANY_HIT_ROLL], &"NEXT_TURN",
					{"resources": 4600, "universe_stability": 100 - damage}.merged(_traced(_natural())),
					[_damaged(damage), NATURAL_SOURCE]))
	return _first(results)


# W T20
func test_a_collapse_that_misses_is_still_paid_for() -> String:
	return _miss(_state(_natural(true)), DIMENSIONAL, [_damage_roll(10), _hit_roll(71)],
			{"resources": 4600, "universe_stability": 90}, [_damaged(10)])


# W T21, T22, T23, A T3: _act finds any change of universe stability
func test_a_roll_equal_to_the_effectiveness_hits_and_both_catalogue() -> String:
	var target := _natural(true)
	var hit := _state(target)
	var miss := _state(target)
	return _first([
		_strike(hit, RELATIVISTIC, [_hit_roll(60)], &"NEXT_TURN",
				{"resources": 4920, "detection": 40}.merged(_traced(target)), [NATURAL_SOURCE]),
		_expect(Archive.is_catalogued(hit, target), "not catalogued after a hit"),
		_miss(miss, RELATIVISTIC, [_hit_roll(61)], {"resources": 4920}),
		_expect(Archive.is_catalogued(miss, target), "not catalogued after a miss"),
		_expect(miss.failure_choice_pending, "no choice is pending after a miss"),
	])


# W T24. The draws are written out as in the table of R8, and _act makes them on a
# second generator. An advanced signal lets the collapse miss after a detection roll.
func test_rolls_of_a_hit_and_a_miss_of_each_strike() -> String:
	var target := _hostile(false, [&"TECHNOLOGICALLY_ADVANCED"])
	return _first([
		_strike(_state(target), RELATIVISTIC,
				[RAISES, _hit_roll(1, 70), _salvage_roll(RELATIVISTIC, 50)], &"NEXT_TURN",
				{"resources": 4970, "detection": 20, "threats_remaining": 9, "confirmed_strikes": 1}
						.merged(_struck_and_traced(target)),
				[_salvage(50), NEUTRALIZED[RELATIVISTIC]]),
		_miss(_state(target), RELATIVISTIC, [RAISES, _hit_roll(71, 100)],
				{"resources": 4920, "detection": 30}),
		_strike(_state(target), DIMENSIONAL,
				[_damage_roll(7), QUIET, _hit_roll(1, 80), _salvage_roll(DIMENSIONAL, 75)], &"NEXT_TURN",
				{"resources": 4675, "universe_stability": 93, "threats_remaining": 9, "confirmed_strikes": 1}
						.merged(_struck_and_traced(target)),
				[_damaged(7), _salvage(75), NEUTRALIZED[DIMENSIONAL]]),
		_miss(_state(target), DIMENSIONAL, [_damage_roll(7), QUIET, _hit_roll(81, 100)],
				{"resources": 4600, "detection": 30, "universe_stability": 93}, [_damaged(7)]),
	])


# --- Hits (R9) ---

# W T26, edge case 14. _strike finds any change of internal stability.
func test_hitting_a_harmless_civilization_costs_no_stability() -> String:
	var results := []
	for case in [[80, true], [80, false], [3, true], [0, false]]:
		var was_seen: bool = case[1]
		results.append(_strike(_state(_harmless(), {"internal_stability": case[0]}), RELATIVISTIC,
				[QUIET, _hit_roll(1, 90), _salvage_roll(RELATIVISTIC, 30), WAS_SEEN if was_seen else NOT_SEEN],
				&"NEXT_TURN",
				{"resources": 4950, "threats_remaining": 11 if was_seen else 10, "confirmed_strikes": 1}
						.merged(_struck_and_traced(_harmless())),
				[_salvage(30), LIMITED_VALUE] + ([SEEN_LINE] if was_seen else [])))
	return _first(results)


# W T27
func test_hitting_a_natural_source_brings_nothing() -> String:
	return _strike(_state(_natural()), RELATIVISTIC, [RAISES, _hit_roll(1, 90)], &"NEXT_TURN",
			{"resources": 4920, "detection": 20}.merged(_traced(_natural())), [NATURAL_SOURCE])


# W T28
func test_salvage_stays_in_its_ranges_and_reaches_both_ends() -> String:
	var cases := [
		[RELATIVISTIC, 920.0, [28, 50]],
		[DIMENSIONAL, 600.0, [45, 75]],
	]
	for case in cases:
		var state := _state(_hostile(false, [&"FRAGILE"]))
		var rng := RandomNumberGenerator.new()
		rng.seed = 26
		var resources := {}
		for i in 20000:
			state.resources = 1000.0
			state.log_entries.clear()
			# All would stay live on the one turn, and each strike counts them.
			state.sector_traces.clear()
			if StrikesScript.strike(state, case[0], rng) != &"NEXT_TURN":
				return "%s number %d did not hit" % [case[0], i]
			resources[int(state.resources - case[1])] = true
		if [resources.keys().min(), resources.keys().max()] != case[2]:
			return "%s brings %s resources" % [case[0], resources.keys()]
	return ""


# W T59. _strike finds any other field that changes: the owned set, the item in
# progress, its progress and the queue among them.
func test_a_kill_changes_no_currency_other_than_resources() -> String:
	var results := []
	for case in [[RELATIVISTIC, 28, 80], [RELATIVISTIC, 50, 80], [DIMENSIONAL, 45, 400], [DIMENSIONAL, 75, 400]]:
		var state := _state(_hostile(), {
			"current_research": VOID.duplicate(), "research_progress": 1,
			"research_queue": [STRIKE_LOGISTICS.duplicate()],
		}, [CLOAKING])
		var draws := [QUIET, _hit_roll(1, 90), _salvage_roll(case[0], case[1])]
		var changes := {"resources": 5000 - case[2] + case[1], "threats_remaining": 9, "confirmed_strikes": 1}
		changes.merge(_struck_and_traced(state.current_signal))
		var lines := [_salvage(case[1]), NEUTRALIZED[case[0]]]
		if case[0] == DIMENSIONAL:
			draws.push_front(_damage_roll(5))
			changes["universe_stability"] = 95
			lines.push_front(_damaged(5))
		results.append(_strike(state, case[0], draws, &"NEXT_TURN", changes, lines))
	return _first(results)


# W T49
func test_detection_stops_at_100() -> String:
	return _strike(_state(_natural(true), {"detection": 95.0}), RELATIVISTIC, [_hit_roll(60)],
			&"NEXT_TURN", {"resources": 4920, "detection": 100}.merged(_traced(_natural(true))),
			[NATURAL_SOURCE])


# A T26
func test_confirmed_strikes_count_civilizations_but_no_hunter() -> String:
	var state := _state(_hostile())
	var counts := []
	for target in [_hostile(), _harmless(), _natural(), _hunter(true)]:
		state.current_signal = target
		var rng := Helpers.rng_for(
				[_hit_roll(1, 40)] if target.is_powerful else [QUIET, _hit_roll(1, 90)])
		if StrikesScript.strike(state, RELATIVISTIC, rng) != &"NEXT_TURN":
			return "strike %d did not hit" % (counts.size() + 1)
		counts.append(state.confirmed_strikes)
	return _expect(counts == [1, 2, 2, 2], "the counts are %s" % [counts])


# A T27, the strikes and the emergency collapse
func test_confirmed_strikes_after_a_miss_and_an_emergency_collapse() -> String:
	var state := _state(_harmless())
	return _first([
		_miss(state, RELATIVISTIC, [QUIET, _hit_roll(91, 100)], {"resources": 4920}),
		_expect(state.confirmed_strikes == 0, "a miss was counted"),
		_choose(state, EMERGENCY,
				[_damage_roll(5), QUIET, ANY_HIT_ROLL, _salvage_roll(DIMENSIONAL, 45), NOT_SEEN], &"NEXT_TURN",
				{"resources": 4565, "universe_stability": 95, "confirmed_strikes": 1}
						.merged(_struck_and_traced(state.current_signal)),
				[AUTHORIZED, _damaged(5), _salvage(45), LIMITED_VALUE]),
	])


# --- Misses (R10) ---

# W T30
func test_missing_a_threat_raises_detection_by_20() -> String:
	return _miss(_state(_hostile(true)), RELATIVISTIC, [_hit_roll(61, 100)],
			{"resources": 4920, "detection": 30})


# W T31
func test_missing_anything_else_raises_no_detection() -> String:
	return _first([
		_miss(_state(_harmless()), RELATIVISTIC, [RAISES, _hit_roll(91, 100)], {"resources": 4920}),
		_miss(_state(_natural()), RELATIVISTIC, [RAISES, _hit_roll(91, 100)], {"resources": 4920}),
	])


# W T32
func test_upgrades_do_not_soften_a_miss() -> String:
	return _miss(_state(_hostile(true), {}, [PRECISION, SILENT, CLOAKING]), RELATIVISTIC,
			[_hit_roll(78, 100)], {"resources": 4920, "detection": 30})


# --- The pending choice (R11) ---

# W T33, for the strikes and Do Nothing
func test_a_pending_choice_blocks_other_actions() -> String:
	var state := _pending(_hostile())
	return _first([
		_strike_refused(state, RELATIVISTIC, &"CHOICE_PENDING"),
		_strike_refused(state, DIMENSIONAL, &"CHOICE_PENDING"),
		_act(state, func(rng): return Archive.take_no_action(state, rng), [], &"PLAYER_ACTS", {}, []),
	])


# W T34
func test_choices_refused_when_none_is_pending_or_the_game_is_over() -> String:
	var results := []
	for choice in [EMERGENCY, WAIT]:
		results.append(_choice_refused(_state(_hostile()), choice, &"NO_CHOICE_PENDING"))
		results.append(_choice_refused(_pending(_hostile(), {"game_over": true}), choice, &"GAME_OVER"))
	return _first(results)


func test_unknown_choices_and_a_missing_signal_are_refused() -> String:
	var state := _pending(_hostile())
	var empty := _pending(_hostile())
	empty.current_signal = null
	return _first([
		_choice_refused(state, DIMENSIONAL, &"UNKNOWN_CHOICE"),
		_choice_refused(state, &"", &"UNKNOWN_CHOICE"),
		_choice_refused(_state(_hostile()), &"", &"NO_CHOICE_PENDING"),
		_choice_refused(empty, EMERGENCY, &"NO_SIGNAL"),
		_choice_refused(empty, WAIT, &"NO_SIGNAL"),
	])


# W T35
func test_an_unaffordable_emergency_collapse_can_be_tried_again() -> String:
	var state := _pending(_hostile(), {"resources": 0.0})
	var results := [
		_choice_refused(state, EMERGENCY, &"NOT_ENOUGH_RESOURCES", &"CHOICE_PENDING", [INSUFFICIENT]),
		_choice_refused(state, EMERGENCY, &"NOT_ENOUGH_RESOURCES", &"CHOICE_PENDING", [INSUFFICIENT]),
	]
	state.resources = 850.0
	results.append(_choose(state, EMERGENCY,
			[_damage_roll(10), QUIET, ANY_HIT_ROLL, _salvage_roll(DIMENSIONAL, 45)], &"NEXT_TURN",
			{"resources": 495, "universe_stability": 90, "threats_remaining": 9, "confirmed_strikes": 1}
					.merged(_struck_and_traced(state.current_signal)),
			[AUTHORIZED, _damaged(10), _salvage(45), NEUTRALIZED[DIMENSIONAL]]))
	return _first(results)


# W T37
func test_an_emergency_collapse_hits_at_85() -> String:
	var draws := [
		_damage_roll(10), _hit_roll(85), {"randi": [45, 75], "in": [45, 75]},
	]
	var rolled := _results_of(draws)
	if rolled.is_empty():
		return "no seed gives the draws"
	var target := _hostile(true, [&"TECHNOLOGICALLY_ADVANCED"])
	return _choose(_pending(target), EMERGENCY, draws, &"NEXT_TURN",
			{"resources": 4600 + rolled[2], "universe_stability": 90,
				"threats_remaining": 9, "detection": 40, "confirmed_strikes": 1}.merged(_struck_and_traced(target)),
			[AUTHORIZED, _damaged(10), _salvage(rolled[2]), NEUTRALIZED[DIMENSIONAL]])


# W T38
func test_logistics_owned_while_pending_lowers_the_price() -> String:
	var target := _natural()
	target.distance = 100
	var state := _pending(target, {"resources": 450.0})
	var results := [
		_choice_refused(state, EMERGENCY, &"NOT_ENOUGH_RESOURCES", &"CHOICE_PENDING", [INSUFFICIENT]),
	]
	state.owned_upgrades[COLLAPSE_LOGISTICS] = true
	state.resources = 500.0
	results.append(_choose(state, EMERGENCY, [_damage_roll(5), QUIET, ANY_HIT_ROLL], &"NEXT_TURN",
			{"resources": 8, "universe_stability": 95}.merged(_traced(target)),
			[AUTHORIZED, _damaged(5), NATURAL_SOURCE]))
	return _first(results)


# Edge cases 9 and 11: after a missed collapse, with Void owned since (97%)
func test_an_emergency_collapse_after_a_missed_collapse() -> String:
	var results := []
	for roll in [97, 98]:
		var state := _state(_natural(true, [&"TECHNOLOGICALLY_ADVANCED"]))
		results.append(_miss(state, DIMENSIONAL, [_damage_roll(10), _hit_roll(51, 100)],
				{"resources": 4600, "universe_stability": 90}, [_damaged(10)]))
		state.owned_upgrades[VOID] = true
		var hit: bool = roll == 97
		results.append(_choose(state, EMERGENCY, [_damage_roll(15), _hit_roll(roll)], &"NEXT_TURN",
				{"resources": 4200, "universe_stability": 78, "detection": 40 if hit else 35}
						.merged(_traced(state.current_signal) if hit else {}),
				[AUTHORIZED, _damaged(12), NATURAL_SOURCE if hit else COLLAPSE_FAILED]))
	return _first(results)


# W T39, T40: every row of the Wait It Out table, with exactly its rolls
func test_wait_it_out_for_each_kind_of_signal() -> String:
	var cases := [
		# signal, draws, threats added, line
		[_hostile(), [THREAT_ADDED], 1, MATRIX],
		[_hostile(), [NO_THREAT_ADDED, CIV_ADDED], 1, MOMENTUM],
		[_hostile(), [NO_THREAT_ADDED, NO_CIV_ADDED], 0, ""],
		[_hunter(true), [THREAT_ADDED], 1, MATRIX],
		[_hunter(true), [NO_THREAT_ADDED, CIV_ADDED], 1, MOMENTUM],
		[_hunter(true), [NO_THREAT_ADDED, NO_CIV_ADDED], 0, ""],
		[_hunter(), [THREAT_ADDED], 1, MATRIX],
		[_hunter(), [NO_THREAT_ADDED], 0, ""],
		[_harmless(), [CIV_ADDED], 1, MOMENTUM],
		[_harmless(), [NO_CIV_ADDED], 0, ""],
		[_natural(), [], 0, ""],
	]
	var results := []
	for case in cases:
		var state := _pending(case[0])
		var lines := [HOLD_FIRE]
		if case[3] != "":
			lines.append(case[3])
		var changes := {"detection": state.detection + 12, "threats_remaining": 10 + case[2]}
		if case[0].is_civilization and not case[0].is_hunter:
			changes.merge(_added(case[0]))
		results.append(_choose(state, WAIT, case[1], &"NEXT_TURN", changes, lines))
	return _first(results)


# W T41
func test_share_of_waits_that_add_a_threat() -> String:
	for case in [[_hostile(), 0.7075], [_harmless(), 0.35]]:
		var state := _pending(case[0])
		var rng := RandomNumberGenerator.new()
		rng.seed = 41
		var added := 0
		for i in 20000:
			state.failure_choice_pending = true
			state.threats_remaining = 10
			state.detection = 0.0
			state.log_entries.clear()
			StrikesScript.choose_after_failure(state, WAIT, rng)
			added += state.threats_remaining - 10
		if not Helpers.share_ok(added, 20000, case[1]):
			return "%d of 20000 added a threat, expected %s" % [added, case[1]]
	return ""


# W T43
func test_an_emergency_collapse_that_misses_a_natural_source() -> String:
	return _choose(_pending(_natural(true, [&"TECHNOLOGICALLY_ADVANCED"])), EMERGENCY,
			[_damage_roll(10), _hit_roll(86, 100)], &"NEXT_TURN",
			{"resources": 4600, "universe_stability": 90, "detection": 35},
			[AUTHORIZED, _damaged(10), COLLAPSE_FAILED])


# W T54, edge case 16
func test_a_carried_over_choice_is_about_the_new_signal() -> String:
	var state := _state(_hunter())
	var results := [_miss(state, RELATIVISTIC, [_hit_roll(41, 100)], {"resources": 4920, "detection": 80})]
	# As the emergency teleport and the next turn leave it.
	for field in NO_HUNTER:
		state.set(field, NO_HUNTER[field])
	state.current_signal = _harmless()
	results.append(_choose(state, WAIT, [CIV_ADDED], &"NEXT_TURN",
			{"detection": 92, "threats_remaining": 11}.merged(_added(state.current_signal)),
			[HOLD_FIRE, MOMENTUM]))
	return _first(results)


# Edge case 16, when the new signal is an anomaly
func test_a_carried_over_choice_with_an_anomaly_on_the_scope() -> String:
	var target := _anomaly()
	var state := _pending(target, {"resources": 1000000.0, "active_event": target})
	return _first([
		_choice_refused(state, EMERGENCY, &"NOT_ENOUGH_RESOURCES", &"CHOICE_PENDING", [INSUFFICIENT]),
		_choose(state, WAIT, [], &"NEXT_TURN", {"detection": 22}, [HOLD_FIRE]),
	])


# hunters.md, edge case 10: the pending choice comes before the anomaly's
func test_a_waiting_anomaly_does_not_block_the_choice() -> String:
	var fields := {"active_event": _anomaly(), "detection": 20.0}
	return _first([
		_choose(_pending(_hunter(), fields), WAIT, [NO_THREAT_ADDED], &"NEXT_TURN",
				{"detection": 32}, [HOLD_FIRE]),
		_choose(_pending(_hunter(), fields), EMERGENCY, [_damage_roll(10), _hit_roll(85)], &"NEXT_TURN",
				{"resources": 4600, "universe_stability": 90, "detection": 50}.merged(NO_HUNTER),
				[AUTHORIZED, _damaged(10), DESTROYED]),
	])


# --- When endings are checked (R13) ---

# W T44
func test_detection_100_on_a_first_miss_ends_nothing_until_the_choice() -> String:
	var state := _state(_hostile(true), {"detection": 85.0, "threats_remaining": 5})
	return _first([
		_miss(state, RELATIVISTIC, [_hit_roll(61, 100)], {"resources": 4920, "detection": 100}),
		_choose(state, WAIT, [THREAT_ADDED], &"GAME_OVER",
				{"threats_remaining": 6}.merged(_added(state.current_signal)),
				[HOLD_FIRE, MATRIX, DISASTER]),
	])


# W T45
func test_a_missed_emergency_collapse_can_end_the_game() -> String:
	var state := _pending(_hostile(true, [&"TECHNOLOGICALLY_ADVANCED"]),
			{"detection": 80.0, "threats_remaining": 5})
	return _choose(state, EMERGENCY, [_damage_roll(10), _hit_roll(86, 100)], &"GAME_OVER",
			{"resources": 4600, "universe_stability": 90, "detection": 100, "threats_remaining": 6}
					.merged(_added(state.current_signal)),
			[AUTHORIZED, _damaged(10), COLLAPSE_FAILED, DISASTER])


# W T46, with Endings.check in place of starting the next turn
func test_destroying_the_last_threat_wins_even_at_detection_100() -> String:
	var state := _state(_hostile(true), {"detection": 85.0, "threats_remaining": 1})
	return _first([
		_miss(state, RELATIVISTIC, [_hit_roll(61, 100)], {"resources": 4920, "detection": 100}),
		_choose(state, EMERGENCY,
				[_damage_roll(10), ANY_HIT_ROLL, _salvage_roll(DIMENSIONAL, 45)], &"NEXT_TURN",
				{"resources": 4565, "universe_stability": 90, "threats_remaining": 0, "confirmed_strikes": 1}
						.merged(_struck_and_traced(state.current_signal)),
				[AUTHORIZED, _damaged(10), _salvage(45), NEUTRALIZED[DIMENSIONAL]]),
		_ends_as(state, &"MISSION_COMPLETE"),
	])


# W T47, with Endings.check in place of starting the next turn
func test_a_hit_that_collapses_the_universe_ends_nothing_yet() -> String:
	var results := []
	for roll in [5, 15]:
		var state := _state(_natural(), {"universe_stability": 5})
		results.append(_strike(state, DIMENSIONAL, [_damage_roll(roll), QUIET, ANY_HIT_ROLL], &"NEXT_TURN",
				{"resources": 4600, "universe_stability": 5 - roll}.merged(_traced(_natural())),
				[_damaged(roll), NATURAL_SOURCE]))
		results.append(_ends_as(state, &"UNIVERSE_COLLAPSE"))
	return _first(results)


# --- Hunters (hunters.md R8, R9) ---

# H T21, T22, W T29
func test_a_hit_without_a_decoy_destroys_the_hunter() -> String:
	var results := []
	for is_civilization in [false, true]:
		results.append(_strike(_state(_hunter(is_civilization)), RELATIVISTIC, [_hit_roll(1)], &"NEXT_TURN",
				{"resources": 4920, "detection": 90}.merged(NO_HUNTER), [DESTROYED]))
		results.append(_strike(_state(_hunter(is_civilization)), DIMENSIONAL,
				[_damage_roll(10), _hit_roll(1)], &"NEXT_TURN",
				{"resources": 4600, "detection": 90, "universe_stability": 90}.merged(NO_HUNTER),
				[_damaged(10), DESTROYED]))
	return _first(results)


# H T23, T46, without the next turn. _act checks that nothing else changes, the decoys
# included, and that each number of decoys has the same seed and makes the same draws.
func test_a_hit_destroys_the_hunter_and_spends_no_decoy() -> String:
	var results := []
	for is_civilization in [false, true]:
		for decoys in [0, 1, 2]:
			var fields := {"decoys": decoys}
			results.append(_strike(_state(_hunter(is_civilization), fields), RELATIVISTIC,
					[_hit_roll(1)], &"NEXT_TURN",
					{"resources": 4920, "detection": 90}.merged(NO_HUNTER), [DESTROYED]))
			results.append(_strike(_state(_hunter(is_civilization), fields), DIMENSIONAL,
					[_damage_roll(10), _hit_roll(1)], &"NEXT_TURN",
					{"resources": 4600, "detection": 90, "universe_stability": 90}.merged(NO_HUNTER),
					[_damaged(10), DESTROYED]))
			var missed := _state(_hunter(is_civilization), {"decoys": decoys, "detection": 30.0})
			results.append(_miss(missed, RELATIVISTIC, [_hit_roll(41)],
					{"resources": 4920, "detection": 50}))
			results.append(_choose(missed, EMERGENCY, [_damage_roll(10), _hit_roll(1)], &"NEXT_TURN",
					{"resources": 4520, "detection": 80, "universe_stability": 90}.merged(NO_HUNTER),
					[AUTHORIZED, _damaged(10), DESTROYED]))
	return _first(results)


# H T25
func test_a_decoy_built_while_the_hunter_is_here_is_kept_after_a_hit() -> String:
	var state := _state(_hunter(), {}, [ADVANCED_DECOYS])
	InternalSecurity.build_decoy(state)
	return _first([
		_expect(state.decoys == 1, "no decoy was built"),
		_strike(state, RELATIVISTIC, [_hit_roll(1)], &"NEXT_TURN",
				{"resources": 4820, "detection": 90}.merged(NO_HUNTER), [DESTROYED]),
		_expect(state.decoys == 1, "the decoy was not kept"),
	])


# H T26, T27, without the pending title and the next turn
func test_missing_a_hunter_then_waiting_keeps_the_decoy() -> String:
	var results := []
	for case in [[THREAT_ADDED, 11, [HOLD_FIRE, MATRIX]], [NO_THREAT_ADDED, 10, [HOLD_FIRE]]]:
		var state := _state(_hunter(), {"decoys": 1})
		results.append(_miss(state, RELATIVISTIC, [_hit_roll(41)], {"resources": 4920, "detection": 80}))
		results.append(_choose(state, WAIT, [case[0]], &"NEXT_TURN",
				{"detection": 92, "threats_remaining": case[1]}, case[2]))
	return _first(results)


# H T28, T29, without the next turn
func test_an_emergency_collapse_on_a_hunter() -> String:
	var results := []
	for case in [
		# decoys, hit roll, changes, line
		[0, 85, {"detection": 80}.merged(NO_HUNTER), DESTROYED],
		[1, 85, {"detection": 80}.merged(NO_HUNTER), DESTROYED],
		[0, 86, {"detection": 75, "threats_remaining": 11}, COLLAPSE_FAILED],
		[1, 86, {"detection": 75, "threats_remaining": 11}, COLLAPSE_FAILED],
	]:
		var state := _state(_hunter(), {"decoys": case[0], "detection": 30.0})
		results.append(_miss(state, RELATIVISTIC, [_hit_roll(41)], {"resources": 4920, "detection": 50}))
		results.append(_choose(state, EMERGENCY, [_damage_roll(10), _hit_roll(case[1])], &"NEXT_TURN",
				{"resources": 4520, "universe_stability": 90}.merged(case[2]),
				[AUTHORIZED, _damaged(10), case[3]]))
	return _first(results)


# H T37, with Endings.check in place of the next turns
func test_after_missing_a_hunter_every_way_leads_to_detection() -> String:
	var fields := {"detection": 55.0}
	var upgrades := [STRIKE_LOGISTICS, PRECISION, SILENT, CLOAKING]
	var missed := {"resources": 4934.4, "detection": 75}
	var a := _state(_hunter(), fields, upgrades)
	var b := _state(_hunter(), fields, upgrades)
	var c := _state(_hunter(), fields, upgrades)
	return _first([
		_miss(a, RELATIVISTIC, [_hit_roll(58)], missed),
		_choose(a, EMERGENCY, [_damage_roll(10), _hit_roll(85)], &"NEXT_TURN",
				{"resources": 4534.4, "universe_stability": 90, "detection": 100}.merged(NO_HUNTER),
				[AUTHORIZED, _damaged(10), DESTROYED]),
		_ends_as(a, &"DETECTED"),

		_miss(b, RELATIVISTIC, [_hit_roll(58)], missed),
		_choose(b, EMERGENCY, [_damage_roll(10), _hit_roll(86)], &"GAME_OVER",
				{"resources": 4534.4, "universe_stability": 90, "detection": 100, "threats_remaining": 11},
				[AUTHORIZED, _damaged(10), COLLAPSE_FAILED, DISASTER]),

		_miss(c, RELATIVISTIC, [_hit_roll(58)], missed),
		_choose(c, WAIT, [NO_THREAT_ADDED], &"NEXT_TURN", {"detection": 87}, [HOLD_FIRE]),
		_strike(c, RELATIVISTIC, [_hit_roll(57)], &"NEXT_TURN",
				{"resources": 4868.8, "detection": 100}.merged(NO_HUNTER), [DESTROYED]),
		_ends_as(c, &"DETECTED"),
	])


# --- The frequency analyzer (weapons.md R3 to R5 and R11) ---

## Submits an answer through the game's own action, on the generator that _act checks.
func _answer(state: GameState, answer: StringName, changes := {}, lines := []) -> String:
	return _act(state, func(rng):
			var game := Game.new(rng)
			game.state = state
			return game.submit_analyzer_answer(answer),
			[], &"PLAYER_ACTS", changes, lines)


## "" if the Relativistic Strike has this cost, effectiveness and detection multiplier.
func _strike_numbers(state: GameState, expected: Array) -> String:
	var got := [
		WeaponMath.cost(state, RELATIVISTIC, state.current_signal),
		WeaponMath.effectiveness(state, RELATIVISTIC, state.current_signal),
		WeaponMath.detection_multiplier(RELATIVISTIC, state.owned_upgrades),
	]
	for i in got.size():
		if not _same(got[i], expected[i]):
			return "the strike's numbers are %s, not %s" % [got, expected]
	return ""


# W T64
func test_an_upgrade_from_a_right_answer_counts_for_the_same_signal() -> String:
	var results := []
	for case in [
		[PRECISION, "Research complete: Precision.", [80.0, 72, 0.85]],
		[STRIKE_LOGISTICS, "Research complete: Logistics.", [65.6, 60, 1.0]],
	]:
		var state := _state(_hostile(true), {
			"resources": 850.0, "current_research": case[0].duplicate(), "research_progress": 2,
		})
		results.append(_strike_numbers(state, [80.0, 60, 1.0]))
		# _act finds a change of the turn or of the signal.
		results.append(_answer(state, &"MATHEMATICAL", {
			"analyzer_verified": true, "current_research": [], "research_progress": 0,
			"owned_upgrades": {case[0]: true},
		}, [
			"Decipher success. Pattern matches Mathematical sequences.",
			"Verified technosignature — artificial origin confirmed.",
			case[1],
		]))
		results.append(_strike_numbers(state, case[2]))
	return _first(results)


# W T65
func test_no_answer_is_taken_while_a_choice_is_pending() -> String:
	var results := []
	for hunted in [false, true]:
		var target := _hostile(true, [&"TECHNOLOGICALLY_ADVANCED"])
		target.is_hunter = hunted
		var state := _pending(target, {
			"current_research": VOID.duplicate(), "research_progress": 2, "analyzer_attempts_left": 2,
		})
		for answer in [&"MATHEMATICAL", &"SIMPLE"]:
			results.append(_expect(Analyzer.answer_refusal(state, answer) == &"CHOICE_PENDING",
					"%s is not refused with CHOICE_PENDING" % answer))
			results.append(_answer(state, answer))
		results.append(_expect(state.failure_choice_pending, "the choice is no longer pending"))
		results.append(_expect(state.current_research == VOID and state.research_progress == 2
				and state.owned_upgrades.is_empty(), "Void has moved"))
		results.append(_expect(_same(WeaponMath.cost(state, DIMENSIONAL, target), 400.0)
				and WeaponMath.emergency_effectiveness(state, target) == 85,
				"the emergency collapse is not 400 at 85%"))
	return _first(results)


# --- After a Quantum Spy (W T70 to T78, but for T76, which is in test_rules_together.gd) ---

## The start of these tests.
func _spy_state(target: SignalData, upgrades := []) -> GameState:
	return _state(target, {"resources": 850.0}, upgrades)


## A Quantum Spy on the signal, which makes one draw and leaves detection alone. A hit
## roll of 1 to 10 succeeds, one of 86 to 100 fails.
func _spy(state: GameState, succeeds: bool, traits := "none observed") -> String:
	var states := state.recon_states.duplicate()
	states[SPY] = &"SUCCEEDED" if succeeds else &"FAILED"
	var archive := state.archive.duplicate()
	archive[state.current_signal.signature()] = true
	var lines := ["Failure! Quantum spy device returned no usable intelligence."]
	if succeeds:
		lines = ["Intel confirm: Threat profile: %s" % (
				"HOSTILE indicators" if state.current_signal.is_threat else "no hostile indicators"),
				"Observed traits: " + traits]
	return _act(state, func(rng): return Reconnaissance.use(state, SPY, rng),
			[_hit_roll(1, 10) if succeeds else _hit_roll(86, 100)], &"PLAYER_ACTS",
			{"resources": 748, "recon_states": states, "archive": archive}, lines)


## (a), (b) and (c) of W T71 to T73 on a hostile signal. `spy` is "none", "hit" or "miss".
## `roll` holds the detection roll that each strike makes before its hit roll, if any.
## `detection` is that after (a), (b), the miss of (c) and its collapse; `resources` are
## those after the same four.
func _three_ways(powerful: bool, spy: String, roll: Array, detection: Array, resources: Array) -> String:
	var states := []
	var results := []
	for i in 3:
		var state := _spy_state(_hostile(powerful))
		states.append(state)
		if spy != "none":
			results.append(_spy(state, spy == "hit"))
	var hit := {"threats_remaining": 9, "confirmed_strikes": 1}.merged(_struck(_hostile(powerful)))
	if spy != "hit":
		hit.merge(_traced(_hostile(powerful)))
	var collapse_draws := [_damage_roll(10)] + roll + [_hit_roll(1, 70), _salvage_roll(DIMENSIONAL, 45)]
	var collapse_lines := [_damaged(10), _salvage(45), NEUTRALIZED[DIMENSIONAL]]
	results.append_array([
		_strike(states[0], RELATIVISTIC, roll + [_hit_roll(1, 60), _salvage_roll(RELATIVISTIC, 28)],
				&"NEXT_TURN", hit.merged({"resources": resources[0], "detection": detection[0]}),
				[_salvage(28), NEUTRALIZED[RELATIVISTIC]]),
		_strike(states[1], DIMENSIONAL, collapse_draws, &"NEXT_TURN", hit.merged({
			"resources": resources[1], "detection": detection[1], "universe_stability": 90,
		}), collapse_lines),
		_miss(states[2], RELATIVISTIC, ([] if roll.is_empty() else [ANY_RANDF]) + [_hit_roll(91, 100)],
				{"resources": resources[2], "detection": detection[2]}),
		_choose(states[2], EMERGENCY, collapse_draws, &"NEXT_TURN", hit.merged({
			"resources": resources[3], "detection": detection[3], "universe_stability": 90,
		}), [AUTHORIZED] + collapse_lines),
	])
	var problem := _first(results)
	return problem if problem == "" else "powerful %s, spy %s, roll %s: %s" % [powerful, spy, roll, problem]


# W T70, the whole strike. The rest is in test_weapon_math.gd.
func test_a_hit_on_a_suppressed_target_leaves_detection_95() -> String:
	var state := _state(_hostile(true), {
		"detection": 95.0, "recon_states": {&"STEALTH_PROBE": &"UNUSED", SPY: &"SUCCEEDED"},
	})
	return _strike(state, RELATIVISTIC, [_hit_roll(1, 60), _salvage_roll(RELATIVISTIC, 28)], &"NEXT_TURN",
			{"resources": 4948, "threats_remaining": 9, "confirmed_strikes": 1, "detection": 95.0}
					.merged(_struck(state.current_signal)),
			[_salvage(28), NEUTRALIZED[RELATIVISTIC]])


# W T71. _act checks that no detection roll is made.
func test_a_strike_on_a_suppressed_target_is_silent() -> String:
	var results := []
	for powerful in [false, true]:
		results.append(_three_ways(powerful, "hit", [], [10, 10, 30, 30], [696, 393, 668, 313]))
		var state := _spy_state(_natural(powerful))
		results.append(_spy(state, true))
		results.append(_strike(state, RELATIVISTIC, [_hit_roll(1, 60)], &"NEXT_TURN",
				{"resources": 668, "detection": 10}, [NATURAL_SOURCE]))
	return _first(results)


# W T72
func test_a_strike_without_a_spy_adds_detection() -> String:
	const RESOURCES := [798, 495, 770, 415]
	return _first([
		_three_ways(true, "none", [], [40, 40, 30, 60], RESOURCES),
		_three_ways(false, "none", [RAISES], [20, 20, 30, 40], RESOURCES),
		_three_ways(false, "none", [QUIET], [10, 10, 30, 30], RESOURCES),
	])


# W T73
func test_a_failed_spy_suppresses_nothing() -> String:
	const RESOURCES := [696, 393, 668, 313]
	return _first([
		_three_ways(true, "miss", [], [40, 40, 30, 60], RESOURCES),
		_three_ways(false, "miss", [RAISES], [20, 20, 30, 40], RESOURCES),
		_three_ways(false, "miss", [QUIET], [10, 10, 30, 30], RESOURCES),
	])


# W T74
func test_a_miss_costs_the_same_on_a_suppressed_target() -> String:
	var plain := _spy_state(_hostile())
	var powerful := _spy_state(_hostile(true))
	var advanced := _spy_state(_hostile(true, [&"TECHNOLOGICALLY_ADVANCED"]))
	var harmless := _spy_state(_harmless())
	return _first([
		# (a)
		_spy(plain, true),
		_miss(plain, RELATIVISTIC, [_hit_roll(91, 100)], {"resources": 668, "detection": 30}),
		_choose(plain, WAIT, [NO_THREAT_ADDED, NO_CIV_ADDED], &"NEXT_TURN",
				{"detection": 42}.merged(_added(plain.current_signal)), [HOLD_FIRE]),
		# (b)
		_spy(powerful, true),
		_miss(powerful, DIMENSIONAL, [_damage_roll(10), _hit_roll(71, 100)],
				{"resources": 348, "detection": 30, "universe_stability": 90}, [_damaged(10)]),
		# (c)
		_spy(advanced, true, "Technologically Advanced"),
		_miss(advanced, RELATIVISTIC, [_hit_roll(41, 100)], {"resources": 668, "detection": 30}),
		_choose(advanced, EMERGENCY, [_damage_roll(10), _hit_roll(86, 100)], &"NEXT_TURN", {
			"resources": 268, "detection": 55, "threats_remaining": 11, "universe_stability": 90,
		}.merged(_added(advanced.current_signal)), [AUTHORIZED, _damaged(10), COLLAPSE_FAILED]),
		# (d)
		_spy(harmless, true),
		_miss(harmless, RELATIVISTIC, [_hit_roll(91, 100)], {"resources": 668, "detection": 10}),
		_choose(harmless, WAIT, [NO_CIV_ADDED], &"NEXT_TURN",
				{"detection": 22}.merged(_added(harmless.current_signal)), [HOLD_FIRE]),
	])


# W T75. The texts of W R14 are not in the build, so the values behind them are read: the
# cost, the effectiveness, the cost reduction, the bonus and the detection multiplier.
func test_suppression_changes_nothing_else_about_a_strike() -> String:
	var results := []
	for case in [
		[[false, []], 90, 100, 100], [[true, []], 60, 70, 100],
		[[true, [&"TECHNOLOGICALLY_ADVANCED"]], 40, 50, 85],
	]:
		for spy_state: StringName in [&"UNUSED", &"SUCCEEDED"]:
			var target := _hostile(case[0][0], case[0][1])
			var state := _spy_state(target)
			state.recon_states[SPY] = spy_state
			var got := [
				WeaponMath.cost(state, RELATIVISTIC, target), WeaponMath.cost(state, DIMENSIONAL, target),
				WeaponMath.effectiveness(state, RELATIVISTIC, target),
				WeaponMath.effectiveness(state, DIMENSIONAL, target),
				WeaponMath.emergency_effectiveness(state, target),
			]
			for weapon in [RELATIVISTIC, DIMENSIONAL]:
				got.append_array([
					WeaponMath.cost_reduction(weapon, state.owned_upgrades),
					WeaponMath.effectiveness_bonus(weapon, state.owned_upgrades),
					WeaponMath.detection_multiplier(weapon, state.owned_upgrades),
				])
			var expected := [80.0, 400.0, case[1], case[2], case[3], 0.0, 0, 1.0, 0.0, 0, 1.0]
			results.append(_expect(got == expected, "%s, %s: %s" % [case, spy_state, got]))

	# The damage of a collapse on a plain, natural signal.
	for level in [[[], [5, 10, 15]], [[VOID, OBLIVION], [2, 5, 8]]]:
		for i in 3:
			for spy_state: StringName in [&"UNUSED", &"SUCCEEDED"]:
				var state := _spy_state(_natural(), level[0])
				state.recon_states[SPY] = spy_state
				var roll := [QUIET] if spy_state == &"UNUSED" else []
				results.append(_strike(state, DIMENSIONAL,
						[_damage_roll([5, 10, 15][i])] + roll + [ANY_HIT_ROLL], &"NEXT_TURN",
						{"resources": 450, "universe_stability": 100 - level[1][i]}
								.merged(_traced(_natural()) if spy_state == &"UNUSED" else {}),
						[_damaged(level[1][i]), NATURAL_SOURCE]))

	# The same hit with and without suppression, which also leaves no trace.
	for weapon: StringName in [RELATIVISTIC, DIMENSIONAL]:
		var after := []
		for spy_state: StringName in [&"UNUSED", &"SUCCEEDED"]:
			var state := _spy_state(_hostile(true))
			state.recon_states[SPY] = spy_state
			var draws := [_hit_roll(1, 60)] if weapon == RELATIVISTIC else [ANY_DAMAGE, _hit_roll(1, 70)]
			var rng := Helpers.rng_for(draws)
			var outcome := StrikesScript.strike(state, weapon, rng)
			results.append(_expect(outcome == &"NEXT_TURN", "%s missed" % weapon))
			results.append(_expect(state.detection == (40.0 if spy_state == &"UNUSED" else 10.0),
					"%s, %s: detection is %s" % [weapon, spy_state, state.detection]))
			var traces: Array = _traced(state.current_signal)["sector_traces"]
			results.append(_expect(state.sector_traces == (traces if spy_state == &"UNUSED" else []),
					"%s, %s: the traces are %s" % [weapon, spy_state, state.sector_traces]))
			var fields := state.snapshot()
			fields.erase("sector_traces")
			fields.erase("detection")
			fields.erase("recon_states")
			after.append([fields, rng.state])
		results.append(_expect(after[0] == after[1], "%s differs: %s" % [weapon, after]))
	return _first(results)


# W T77
func test_a_strike_on_a_hive_mind_adds_detection_after_a_spy() -> String:
	var results := []
	# Powerful, the draws before the salvage, detection afterwards.
	for case in [[false, [RAISES, _hit_roll(1, 90)], 20], [true, [_hit_roll(1, 60)], 40]]:
		var state := _spy_state(_hostile(case[0], [&"HIVE_MIND"]), [[SPY, &"ADVANCED"]])
		results.append_array([
			_spy(state, true, "Hive Mind"),
			_strike(state, RELATIVISTIC, case[1] + [_salvage_roll(RELATIVISTIC, 28)], &"NEXT_TURN", {
				"resources": 696, "detection": case[2], "threats_remaining": 9, "confirmed_strikes": 1,
			}.merged(_struck_and_traced(state.current_signal)), [_salvage(28), NEUTRALIZED[RELATIVISTIC]]),
		])
	return _first(results)


# W T78. Play cannot bring the second game's state about.
func test_a_strike_on_a_hunter_adds_detection_after_a_spy() -> String:
	var fields := {"resources": 850.0, "detection": 10.0}
	var spied := _state(_hunter(), fields)
	var set_directly := _state(_hunter(), fields)
	set_directly.recon_states[SPY] = &"SUCCEEDED"
	return _first([
		_act(spied, func(rng): return Reconnaissance.use(spied, SPY, rng), [], &"PLAYER_ACTS", {
			"resources": 748, "recon_states": {&"STEALTH_PROBE": &"UNUSED", SPY: &"FAILED"},
			"archive": {_hunter().signature(): true},
		}, ["Quantum spy device returned nothing from the Hunter."]),
		_strike(spied, RELATIVISTIC, [_hit_roll(1, 40)], &"NEXT_TURN",
				{"resources": 668, "detection": 40}.merged(NO_HUNTER), [DESTROYED]),
		_strike(set_directly, RELATIVISTIC, [_hit_roll(1, 40)], &"NEXT_TURN",
				{"resources": 770, "detection": 40}.merged(NO_HUNTER), [DESTROYED]),
	])


# --- Messages ---

# W T53, and H T40 for strikes. The tests named here log every message there is,
# except that of an ineffective strike. No strike logs the decoy's line: that comes
# from a turn, and test_hunters.gd and test_rules_together.gd check it.
func test_every_message_is_plain_and_word_for_word() -> String:
	_seen.clear()
	var warm := _state(_natural())
	warm.sector_traces.assign(_traced(_natural())["sector_traces"])
	var problem := _first([
		_strike(warm, RELATIVISTIC, [QUIET, _hit_roll(1, 90)], &"NEXT_TURN", {
			"resources": 4920, "detection": 20,
			"sector_traces": warm.sector_traces + _traced(_natural())["sector_traces"],
		}, [NATURAL_SOURCE, TRACED % [_natural().sector(), 10]]),
		test_strike_refused_when_over_pending_or_too_poor(),
		test_an_unaffordable_emergency_collapse_can_be_tried_again(),
		test_rolls_of_a_hit_and_a_miss_of_each_strike(),
		test_hitting_a_harmless_civilization_costs_no_stability(),
		test_hitting_a_natural_source_brings_nothing(),
		test_wait_it_out_for_each_kind_of_signal(),
		test_a_missed_emergency_collapse_can_end_the_game(),
		test_a_hit_without_a_decoy_destroys_the_hunter(),
		test_a_hit_destroys_the_hunter_and_spends_no_decoy(),
	])
	if problem != "":
		return problem
	var numbers := RegEx.create_from_string("\\d+")
	var texts := {}
	for message: String in _seen:
		if message.contains("<") or message.contains("["):
			return "markup in: %s" % message
		texts[numbers.sub(message, "N", true)] = true
	var expected := [
		NOT_ENOUGH[RELATIVISTIC], NOT_ENOUGH[DIMENSIONAL], "Universe stability decreased by N",
		"Salvage from confirmed civilization: +N resources.",
		NEUTRALIZED[RELATIVISTIC], NEUTRALIZED[DIMENSIONAL], LIMITED_VALUE, SEEN_LINE,
		NATURAL_SOURCE, FAILURE[RELATIVISTIC], FAILURE[DIMENSIONAL], DECISION, INSUFFICIENT,
		AUTHORIZED, COLLAPSE_FAILED, HOLD_FIRE, MATRIX, MOMENTUM, DESTROYED, DISASTER,
		"Strike traced: sector %s was still warm. Detection +N." % _natural().sector(),
	]
	for text in expected:
		if not texts.erase(text):
			return "never logged: %s" % text
	return _expect(texts.is_empty(), "unexpected messages: %s" % [texts.keys()])
