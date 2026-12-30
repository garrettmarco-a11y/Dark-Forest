extends RefCounted
## Checks the Hunter's arrival and countdown, alone and within whole turns, against
## hub/specs/hunters.md. T-numbers are that spec's tests. Expected numbers and texts
## are literals copied from it. Strikes and reconnaissance are not covered here.

const HuntersScript := preload("res://scripts/sim/hunters.gd")
const TurnScript := preload("res://scripts/sim/turn.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const SEED_LIMIT := 100000
const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const WEAPONS := [&"STEALTH_PROBE", &"QUANTUM_SPY", &"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE"]

const WARNING := "WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns."
const FAILURE := "FAILURE! The Hunter tracked you down!"
const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const DETECTED := "DISASTER! A powerful civilization has detected you!"
const VICTORY := "VICTORY! All imminent threats neutralized."
const NO_ACTION := "No action taken."
const ESCALATED := "Inaction has allowed a latent threat to escalate!"
const IGNORED := "You cannot ignore a Hunter! It continues its approach."
const ANOMALY_LINES := {
	&"GHOST_SIGNAL": "Anomalous signal detected: Ghost Signal",
	&"SPY_PROBE": "Anomalous signal detected: Spy Probe",
	&"TOMB_WORLD": "Anomalous signal detected: Tomb World",
}

const ARRIVES := [{"randf": [0.0, 0.2]}]
const STAYS_AWAY := [{"randf": [0.2, 1.0]}]

## Every text seen by _note, as a set. The last test reads it.
var _texts := {}


# --- Set-up ---

## The start the spec gives for its tests: no Hunter. A turn takes 0 or 1
## from internal stability, which brings no penalty from 100.
func _state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.detection = 60.0
	state.threats_remaining = 10
	state.resources = 5000.0
	state.internal_stability = 100
	state.secret_police_active = true
	state.current_signal = _natural_signal()
	return state


func _natural_signal() -> SignalData:
	var result := SignalDataScript.new()
	result.phase = &"RED_SHIFT"
	result.source = &"GAS_GIANT"
	result.signal_type = &"NATURAL"
	result.distance = 40
	result.confidence = &"HIGH"
	return result


## The start with "the set Hunter" active and on the scope.
func _hunted(remaining := 5) -> GameState:
	var hunter := SignalDataScript.new()
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.is_powerful = true
	hunter.threat_level = 80
	hunter.phase = &"NEUTRAL"
	hunter.source = &"GAS_GIANT"
	hunter.signal_type = &"SIMPLE"
	hunter.distance = 50
	hunter.traits.assign([&"AGGRESSIVE", &"TECHNOLOGICALLY_ADVANCED"])
	hunter.confidence = &"HIGH"
	var state := _state()
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = remaining
	state.current_signal = hunter
	return state


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## Runs the action on a fresh state with each seed, from the first given, until the
## result is wanted. Returns {"state", "rng", "seed"}, or {} if no seed fits.
func _find(set_up: Callable, action: Callable, wanted: Callable, first := 1) -> Dictionary:
	for candidate in range(first, SEED_LIMIT):
		var state: GameState = set_up.call()
		var rng := _rng(candidate)
		action.call(state, rng)
		if wanted.call(state):
			_note(state)
			return {"state": state, "rng": rng, "seed": candidate}
	return {}


## A turn on which a Hunter replaces what the turn brought: an anomaly of the type,
## or an ordinary signal for &"".
func _arrival(type: StringName, set_up := _state, first := 1) -> Dictionary:
	return _find(set_up, TurnScript.start, func(state: GameState) -> bool:
		if not state.hunter_active:
			return false
		var brought: StringName = &"" if state.active_event == null else state.active_event.anomaly_type
		return brought == type, first)


func _start(state: GameState, rng: RandomNumberGenerator) -> void:
	TurnScript.start(state, rng)
	_note(state)


## Takes no action, with the turn that follows. Returns whether it was accepted.
func _pass_turn(state: GameState, rng: RandomNumberGenerator) -> bool:
	var outcome := Archive.take_no_action(state, rng)
	TurnScript.after_action(state, outcome, rng)
	_note(state)
	return outcome == &"NEXT_TURN"


func _choose(state: GameState, choice: StringName, rng: RandomNumberGenerator) -> void:
	TurnScript.after_action(state, Anomalies.choose(state, choice, rng), rng)
	_note(state)


# --- Checks ---

func _note(state: GameState) -> void:
	for entry in state.log_entries:
		_texts[entry["message"]] = true
	_texts[state.ending_title] = true
	_texts[state.ending_body] = true


## The messages of one turn, or of all turns for -1.
func _lines(state: GameState, turn := -1) -> Array:
	var result := []
	for entry in state.log_entries:
		if turn == -1 or entry["turn"] == turn:
			result.append(entry["message"])
	return result


func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	var equal: bool = is_equal_approx(got, expected) if got is float else got == expected
	if not equal:
		problems.append("%s is %s, expected %s" % [what, got, expected])


## Compares the named fields of the state.
func _fields(problems: Array, label: String, state: GameState, expected: Dictionary) -> void:
	for field in expected:
		_same(problems, "%s: %s" % [label, field], state.get(field), expected[field])


# --- Arrival (R3) ---

# T1
func test_new_game_has_no_hunter() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _hunted()
		TurnScript.new_game(state, _rng(seed_value))
		_note(state)
		_fields(problems, "seed %d" % seed_value, state, {
			"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0,
		})
		_same(problems, "a signal is on the scope", state.current_signal != null, true)
		_same(problems, "a Hunter is on the scope", state.current_signal.is_hunter, false)
	return "; ".join(problems)


# T2
func test_arrival_needs_enough_detection() -> String:
	var problems := []
	for detection in [55.0, 100.0]:
		var state := _state()
		state.detection = detection
		HuntersScript.maybe_arrive(state, Helpers.rng_for(ARRIVES))
		_note(state)
		_fields(problems, "detection %s" % detection, state, {
			"hunter_active": true, "hunter_turns_remaining": 10,
		})
		_same(problems, "lines", _lines(state), [WARNING])
	var below := _state()
	below.detection = 54.9
	var before := below.snapshot()
	var rng: RandomNumberGenerator = Helpers.rng_for(ARRIVES)
	var rolls := rng.state
	HuntersScript.maybe_arrive(below, rng)
	_same(problems, "state at 54.9", below.snapshot(), before)
	_same(problems, "rng.state at 54.9", rng.state, rolls)
	return "; ".join(problems)


# T3
func test_failed_arrival_makes_one_roll() -> String:
	var problems := []
	var state := _state()
	state.detection = 55.0
	var before := state.snapshot()
	var rng: RandomNumberGenerator = Helpers.rng_for(STAYS_AWAY)
	var second: RandomNumberGenerator = Helpers.rng_for(STAYS_AWAY)
	HuntersScript.maybe_arrive(state, rng)
	second.randf()
	_same(problems, "state", state.snapshot(), before)
	_same(problems, "rng.state", rng.state, second.state)
	return "; ".join(problems)


# T4
func test_arrival_share() -> String:
	var rng := _rng(1)
	var state := _state()
	var arrived := 0
	for i in 20000:
		state.hunter_active = false
		HuntersScript.maybe_arrive(state, rng)
		if state.hunter_active:
			arrived += 1
	return "" if Helpers.share_ok(arrived, 20000, 0.2) else "%d of 20000 arrived" % arrived


# T5
func test_hunter_replaces_an_ordinary_signal() -> String:
	var found := _arrival(&"")
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	_fields(problems, "arrival", state, {
		"turn": 13, "hunter_active": true, "hunter_turns_remaining": 10,
		"archive": {}, "game_over": false, "detection": 60.0,
	})
	_same(problems, "lines", _lines(state), [WARNING])
	_same(problems, "the Hunter is on the scope", state.current_signal == state.hunter_signal, true)
	for field in ["is_hunter", "is_threat", "is_powerful"]:
		_same(problems, field, state.current_signal.get(field), true)
	_same(problems, "no action refused", Archive.no_action_refusal(state), &"")
	_same(problems, "scramblers refused", InternalSecurity.scrambler_refusal(state), &"")
	return "; ".join(problems)


# T6. The same seed at detection 0 makes the same rolls up to the arrival, which it
# skips, and so shows the signal and the estimate that were replaced.
func test_arrival_keeps_the_replaced_estimate() -> String:
	var problems := []
	for estimate: StringName in [&"LOW", &"MODERATE", &"ELEVATED"]:
		var found := _find(_state, TurnScript.start, func(state: GameState) -> bool:
			return state.hunter_active and state.current_estimate == estimate)
		if found.is_empty():
			return "no seed found for %s" % estimate
		var unhunted := _state()
		unhunted.detection = 0.0
		_start(unhunted, _rng(found["seed"]))
		_same(problems, "replaced signal is a Hunter", unhunted.current_signal.is_hunter, false)
		_same(problems, "replaced estimate", unhunted.current_estimate, estimate)
		var state: GameState = found["state"]
		_same(problems, "accepted", _pass_turn(state, found["rng"]), true)
		_same(problems, "estimate on the next turn", state.current_estimate, &"HUNTER")
		_same(problems, "its words", Ids.ESTIMATE_NAMES[state.current_estimate],
				"anomalous — priority track")
	return "; ".join(problems)


# T7
func test_stability_penalty_comes_after_arrival() -> String:
	var problems := []
	var arrived := 0
	for seed_value in range(1, 201):
		var state := _state()
		state.detection = 54.0
		state.internal_stability = 0
		var rng := _rng(seed_value)
		_start(state, rng)
		_fields(problems, "seed %d" % seed_value, state, {
			"hunter_active": false, "detection": 58.0, "internal_stability": 0,
		})
		_start(state, rng)
		if state.hunter_active:
			arrived += 1
	_same(problems, "a Hunter came for some seeds on the next turn", arrived > 0 and arrived < 200, true)
	return "; ".join(problems)


# T8
func test_no_second_hunter() -> String:
	var problems := []
	var state := _hunted()
	state.detection = 100.0
	var before := state.snapshot()
	var hunter := state.hunter_signal
	var rng: RandomNumberGenerator = Helpers.rng_for(ARRIVES)
	var rolls := rng.state
	HuntersScript.maybe_arrive(state, rng)
	_same(problems, "state", state.snapshot(), before)
	_same(problems, "same Hunter", state.hunter_signal == hunter, true)
	_same(problems, "rng.state", rng.state, rolls)
	return "; ".join(problems)


# T9
func test_tracked_turn_rolls_only_for_the_decay() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _hunted()
		var rng := _rng(seed_value)
		var second := _rng(seed_value)
		var fall := second.randi_range(0, 1)
		_start(state, rng)
		_same(problems, "rng.state", rng.state, second.state)
		_fields(problems, "seed %d" % seed_value, state, {
			"turn": 13, "hunter_turns_remaining": 4, "active_event": null,
			"internal_stability": 100 - fall,
		})
	return "; ".join(problems)


## The first step alone: it does nothing when no Hunter is active.
func test_continue_tracking() -> String:
	var problems := []
	var state := _hunted()
	state.current_signal = _natural_signal()
	HuntersScript.continue_tracking(state)
	_same(problems, "the Hunter is on the scope", state.current_signal == state.hunter_signal, true)
	_same(problems, "countdown", state.hunter_turns_remaining, 4)
	var free := _state()
	var before := free.snapshot()
	HuntersScript.continue_tracking(free)
	_same(problems, "state without a Hunter", free.snapshot(), before)
	return "; ".join(problems)


# --- Arrival on an anomaly's turn (R4) ---

# T10
func test_hunter_on_an_anomalys_turn() -> String:
	var problems := []
	var choices := {
		&"GHOST_SIGNAL": [&"INVESTIGATE", &"IGNORE"],
		&"SPY_PROBE": [&"ATTACK", &"IGNORE", &"CONTACT"],
		&"TOMB_WORLD": [&"DESTROY", &"IGNORE", &"INVESTIGATE"],
	}
	for type: StringName in choices:
		var found := _arrival(type)
		if found.is_empty():
			return "no seed found for %s" % type
		var state: GameState = found["state"]
		_same(problems, "lines", _lines(state), [ANOMALY_LINES[type], WARNING])
		_same(problems, "the Hunter is on the scope", state.current_signal == state.hunter_signal, true)
		_fields(problems, type, state, {"current_estimate": &"EVENT", "hunter_turns_remaining": 10})
		_same(problems, "choices", Anomalies.offered_choices(state), choices[type])
		_same(problems, "no action refused", Archive.no_action_refusal(state), &"ANOMALY_WAITING")
	_same(problems, "words", Ids.ESTIMATE_NAMES[&"EVENT"], "non-standard — manual review advised")
	return "; ".join(problems)


# T12, without the strike
func test_attacking_the_probe_leaves_the_hunter() -> String:
	var found := _arrival(&"SPY_PROBE")
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	var hunter := state.hunter_signal
	_choose(state, &"ATTACK", found["rng"])
	_fields(problems, "after Attack", state, {
		"detection": 75.0, "turn": 14, "hunter_active": true, "hunter_turns_remaining": 9,
		"active_event": null, "current_estimate": &"HUNTER", "game_over": false,
	})
	_same(problems, "same Hunter on the scope",
			state.current_signal == hunter and state.hunter_signal == hunter, true)
	_same(problems, "no action refused", Archive.no_action_refusal(state), &"")
	return "; ".join(problems)


# T13
func test_new_path_with_a_hunter_active() -> String:
	var found := _arrival(&"TOMB_WORLD")
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	_choose(state, &"INVESTIGATE", found["rng"])
	_fields(problems, "after Investigate", state, {
		"game_over": true, "ending_victory": true, "ending_title": "A New Path",
		"hunter_active": true, "turn": 13,
	})
	return "; ".join(problems)


# --- The countdown and its end (R5 to R7) ---

# T14, and T20 on every turn of it
func test_whole_countdown() -> String:
	var problems := []
	var first := 1
	for run in 5:
		var found := _arrival(&"", _state, first)
		if found.is_empty():
			return "no seed found"
		first = found["seed"] + 1
		var state: GameState = found["state"]
		var hunter := state.hunter_signal
		var looks := _looks(state)
		for remaining in range(10, 0, -1):
			_fields(problems, "seed %d" % found["seed"], state, {
				"turn": 23 - remaining, "hunter_turns_remaining": remaining,
				"hunter_active": true, "game_over": false, "detection": 60.0,
			})
			_same(problems, "same Hunter", state.current_signal == hunter, true)
			_same(problems, "its fields and weapon numbers", _looks(state), looks)
			_same(problems, "accepted", _pass_turn(state, found["rng"]), true)
		_fields(problems, "the end", state, {
			"turn": 23, "game_over": true, "ending": &"DETECTED", "detection": 100.0,
		})
		_same(problems, "failure lines", _lines(state, 23).count(FAILURE), 1)
		_same(problems, "last line", _lines(state).back(), DETECTED)
	return "; ".join(problems)


## Everything about the signal on the scope that must stay the same.
func _looks(state: GameState) -> Array:
	var result := [state.current_signal.to_dict()]
	for weapon in WEAPONS:
		result.append(WeaponMath.cost(state, weapon, state.current_signal))
		result.append(WeaponMath.effectiveness(state, weapon, state.current_signal))
	return result


# T15
func test_hunter_not_dealt_with_in_time_ends_the_game() -> String:
	var found := _find(_hunted.bind(1), _pass_turn, func(state: GameState) -> bool:
		return not state.hunter_active)
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	var rng: RandomNumberGenerator = found["rng"]
	_fields(problems, "the end", state, {
		"turn": 13, "game_over": true, "ending": &"DETECTED", "ending_title": "Detected",
		"ending_victory": false, "detection": 100.0,
	})
	_same(problems, "lines of turn 13", _lines(state, 13), [FAILURE, DETECTED])
	_same(problems, "the Hunter is still on the scope", state.current_signal == state.hunter_signal, true)
	var before := state.snapshot()
	var rolls := rng.state
	_same(problems, "accepted after the end", _pass_turn(state, rng), false)
	InternalSecurity.upgrade_scramblers(state)
	_same(problems, "state after the end", state.snapshot(), before)
	_same(problems, "rng.state after the end", rng.state, rolls)
	return "; ".join(problems)


# T16
func test_one_turn_left_is_not_the_end() -> String:
	var problems := []
	var state := _hunted(2)
	_start(state, _rng(1))
	_fields(problems, "2 remaining", state, {
		"game_over": false, "hunter_active": true, "hunter_turns_remaining": 1,
		"detection": 60.0, "log_entries": [],
	})
	return "; ".join(problems)


# T17. Ordinary play cannot reach this: the threats are set directly.
func test_out_of_time_with_no_threats_left() -> String:
	var found := _find(func() -> GameState:
		var state := _hunted(1)
		state.threats_remaining = 0
		return state, TurnScript.start, func(state: GameState) -> bool:
			return not state.hunter_active)
	if found.is_empty():
		return "no seed found"
	var problems := []
	_same(problems, "lines", _lines(found["state"]), [FAILURE, VICTORY])
	_fields(problems, "the end", found["state"], {
		"detection": 100.0, "ending": &"MISSION_COMPLETE", "ending_title": "Mission Complete",
		"ending_victory": true,
	})
	return "; ".join(problems)


# T18
func test_another_hunter_on_the_last_turn() -> String:
	var problems := []
	for another in [true, false]:
		var state := _hunted(0)
		var old := state.hunter_signal
		var rng: RandomNumberGenerator = Helpers.rng_for(ARRIVES if another else STAYS_AWAY)
		HuntersScript.run_out_of_time(state)
		_fields(problems, "out of time", state, {"hunter_active": false, "detection": 100.0})
		_same(problems, "on the scope", state.current_signal == old, true)
		HuntersScript.maybe_arrive(state, rng)
		_same(problems, "lines", _lines(state), [FAILURE, WARNING] if another else [FAILURE])
		_same(problems, "active", state.hunter_active, another)
		_same(problems, "a different Hunter", state.current_signal != old, another)
		if another:
			_same(problems, "countdown", state.hunter_turns_remaining, 10)
		Endings.check(state)
		_note(state)
		_same(problems, "ending", state.ending, &"DETECTED")
	return "; ".join(problems)


# --- Out of time with a decoy (R7) ---

## The set Hunter with that many turns remaining, and decoys.
func _hunted_with_decoys(remaining: int, decoys: int) -> GameState:
	var state := _hunted(remaining)
	state.decoys = decoys
	return state


# T43
func test_a_decoy_saves_the_player_when_time_runs_out() -> String:
	var problems := []
	for decoys: int in [1, 3]:
		for wants_anomaly in [false, true]:
			var label := "%d decoys, anomaly %s" % [decoys, wants_anomaly]
			var found := _find(_hunted_with_decoys.bind(1, decoys), TurnScript.start,
					func(state: GameState) -> bool:
						return not state.game_over and not state.hunter_active \
								and (state.active_event != null) == wants_anomaly)
			if found.is_empty():
				return "%s: no seed found" % label
			var state: GameState = found["state"]
			_fields(problems, label, state, {
				"decoys": decoys - 1, "hunter_active": false, "hunter_signal": null,
				"hunter_turns_remaining": 0, "detection": 60.0, "game_over": false, "turn": 13,
				"threats_remaining": 10, "confirmed_strikes": 0, "archive": {},
			})
			_same(problems, label + ": a Hunter is on the scope", state.current_signal.is_hunter, false)
			_same(problems, label + ": title", ReadoutFormat.panel_title(state.failure_choice_pending,
					state.hunter_active, state.hunter_turns_remaining)["text"], "Signal Analysis")
			if wants_anomaly:
				_same(problems, label + ": lines", _lines(state),
						[DECOY_LOST, ANOMALY_LINES[state.active_event.anomaly_type]])
				_same(problems, label + ": on the scope", state.current_signal == state.active_event, true)
				_same(problems, label + ": choices offered",
						Anomalies.offered_choices(state).is_empty(), false)
			else:
				_same(problems, label + ": lines", _lines(state), [DECOY_LOST])
				_same(problems, label + ": accepted", _pass_turn(state, found["rng"]), true)
	return "; ".join(problems)


# T44
func test_no_decoy_when_time_runs_out() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _hunted(1)
		state.owned_upgrades[DECOYS_UPGRADE] = true
		_start(state, _rng(seed_value))
		var label := "seed %d" % seed_value
		_fields(problems, label, state, {
			"game_over": true, "ending": &"DETECTED", "detection": 100.0, "decoys": 0,
		})
		_same(problems, label + ": failure lines", _lines(state).count(FAILURE), 1)
		_same(problems, label + ": decoy lines", _lines(state).count(DECOY_LOST), 0)
	return "; ".join(problems)


# T45
func test_a_countdown_still_running_spends_no_decoy() -> String:
	var problems := []
	for remaining: int in [10, 2]:
		for decoys: int in [1, 3]:
			for seed_value in range(1, 21):
				var label := "%d remaining, %d decoys, seed %d" % [remaining, decoys, seed_value]
				var state := _hunted_with_decoys(remaining, decoys)
				var hunter := state.hunter_signal
				var rng := _rng(seed_value)
				var second := _rng(seed_value)
				second.randi_range(0, 1)
				_start(state, rng)
				_fields(problems, label, state, {
					"hunter_turns_remaining": remaining - 1, "decoys": decoys, "hunter_active": true,
					"detection": 60.0, "log_entries": [],
				})
				_same(problems, label + ": same Hunter on the scope",
						state.hunter_signal == hunter and state.current_signal == hunter, true)
				_same(problems, label + ": rng.state", rng.state, second.state)
	return "; ".join(problems)


# T47. The snapshots hold every field of the signal, the anomaly and a new Hunter.
func test_spending_a_decoy_draws_nothing() -> String:
	var problems := []
	var seen := {}
	for seed_value in range(1, 201):
		var label := "seed %d" % seed_value
		var hunted := _hunted_with_decoys(1, 1)
		var free := _state()
		free.decoys = 1
		var hunted_rng := _rng(seed_value)
		var free_rng := _rng(seed_value)
		_start(hunted, hunted_rng)
		_start(free, free_rng)
		_same(problems, label + ": rng.state", hunted_rng.state, free_rng.state)
		_same(problems, label + ": decoys", [hunted.decoys, free.decoys], [0, 1])
		_same(problems, label + ": lines", _lines(hunted), [DECOY_LOST] + _lines(free))
		var with_hunter := hunted.snapshot()
		var without := free.snapshot()
		for field in without:
			if not field in ["decoys", "log_entries"]:
				_same(problems, "%s: %s" % [label, field], with_hunter[field], without[field])
		seen["anomaly" if free.active_event != null else "signal"] = true
		seen["a new Hunter" if free.hunter_active else "no new Hunter"] = true
	_same(problems, "kinds of turn seen", seen.size(), 4)
	return "; ".join(problems)


# T48
func test_a_new_hunter_on_the_turn_a_decoy_was_spent() -> String:
	var problems := []
	for decoys: int in [1, 3]:
		var label := "%d decoys" % decoys
		var old := []
		var found := _find(func() -> GameState:
			var state := _hunted_with_decoys(1, decoys)
			old.assign([state.hunter_signal])
			return state, TurnScript.start, func(state: GameState) -> bool:
				return state.hunter_active and state.active_event == null)
		if found.is_empty():
			return "%s: no seed found" % label
		var state: GameState = found["state"]
		var hunter := state.hunter_signal
		_fields(problems, label, state, {
			"turn": 13, "decoys": decoys - 1, "hunter_turns_remaining": 10, "detection": 60.0,
			"game_over": false,
		})
		_same(problems, label + ": another Hunter", hunter != old[0], true)
		_same(problems, label + ": on the scope", state.current_signal == hunter, true)
		_same(problems, label + ": lines", _lines(state), [DECOY_LOST, WARNING])
		_start(state, found["rng"])
		_fields(problems, label + ", next turn", state, {
			"turn": 14, "decoys": decoys - 1, "hunter_active": true, "hunter_turns_remaining": 9,
		})
		_same(problems, label + ": still the new Hunter", state.current_signal == hunter, true)
	return "; ".join(problems)


# T50
func test_a_decoy_does_not_stop_the_stability_penalty() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _hunted_with_decoys(1, 1)
		state.detection = 97.0
		state.internal_stability = 0
		_start(state, _rng(seed_value))
		_fields(problems, label, state, {
			"decoys": 0, "detection": 100.0, "game_over": true, "ending": &"DETECTED",
		})
		_same(problems, label + ": first line", _lines(state).front(), DECOY_LOST)
		_same(problems, label + ": last lines", _lines(state).slice(-2),
				["Low internal stability increased detection level by 4!", DETECTED])
		_same(problems, label + ": failure lines", _lines(state).count(FAILURE), 0)
	return "; ".join(problems)


# T51
func test_a_decoy_built_on_the_last_turn_is_in_time() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _hunted(1)
		state.owned_upgrades[DECOYS_UPGRADE] = true
		InternalSecurity.build_decoy(state)
		_fields(problems, label + ", built", state, {
			"decoys": 1, "turn": 12, "hunter_turns_remaining": 1,
		})
		_same(problems, label + ": accepted", _pass_turn(state, _rng(seed_value)), true)
		_fields(problems, label + ", next turn", state, {"decoys": 0, "turn": 13, "game_over": false})
		_same(problems, label + ": first line", _lines(state, 13).front(), DECOY_LOST)
		_same(problems, label + ": failure lines", _lines(state).count(FAILURE), 0)
	return "; ".join(problems)


# --- The same Hunter (R6) ---

# T20. The fields of a Hunter that arrived are checked in test_whole_countdown.
func test_set_hunter_stays_the_same() -> String:
	var problems := []
	var state := _hunted(10)
	var looks := _looks(state)
	_same(problems, "strike cost and effectiveness", looks.slice(5, 7), [80.0, 40])
	_same(problems, "collapse cost and effectiveness", looks.slice(7, 9), [400.0, 50])
	var rng := _rng(1)
	for i in 9:
		_same(problems, "accepted", _pass_turn(state, rng), true)
		_same(problems, "turn %d" % state.turn, _looks(state), looks)
	return "; ".join(problems)


# --- Actions against a Hunter (R10, R11) ---

# T30
func test_taking_no_action() -> String:
	var problems := []
	for escalates in [true, false]:
		var state := _hunted()
		_pass_turn(state, Helpers.rng_for([{"randf": [0.0, 0.35] if escalates else [0.35, 1.0]}]))
		_same(problems, "lines of turn 12", _lines(state, 12),
				[NO_ACTION, ESCALATED, IGNORED] if escalates else [NO_ACTION, IGNORED])
		_fields(problems, "after", state, {
			"threats_remaining": 11 if escalates else 10, "turn": 13, "hunter_turns_remaining": 4,
		})
	return "; ".join(problems)


## Uses the emergency teleport, with the turn that follows.
func _teleport(state: GameState, rng: RandomNumberGenerator) -> void:
	TurnScript.after_action(state, InternalSecurity.emergency_teleport(state), rng)
	_note(state)


# T31. The teleport leaves 80, and the decay of the new turn takes 0 or 1 of it.
func test_teleport_escapes_the_hunter() -> String:
	var problems := []
	for stability in [80, 79]:
		var found := _find(func() -> GameState:
			var state := _hunted()
			state.decoys = 1
			state.owned_upgrades[TELEPORT_UPGRADE] = true
			return state, _teleport, func(state: GameState) -> bool:
				return not state.hunter_active and state.internal_stability == stability)
		if found.is_empty():
			return "no seed found for stability %d" % stability
		var state: GameState = found["state"]
		_fields(problems, "stability %d" % stability, state, {
			"decoys": 1, "turn": 13, "archive": {}, "detection": 60.0,
			"teleport_used": true, "hunter_signal": null,
		})
		_same(problems, "a Hunter is on the scope", state.current_signal.is_hunter, false)
		_same(problems, "decoy line", _lines(state).has(DECOY_LOST), false)
	return "; ".join(problems)


# T32. Stability is set to 100 again after the arrival turn, so that the teleport leaves
# 80 and the turn after it has no penalty.
func test_teleport_on_an_anomalys_turn() -> String:
	var found := _arrival(&"SPY_PROBE", func() -> GameState:
		var state := _state()
		state.owned_upgrades[TELEPORT_UPGRADE] = true
		return state)
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	var hunter := state.hunter_signal
	var probe := state.active_event
	state.internal_stability = 100
	_teleport(state, found["rng"])
	_fields(problems, "after", state, {"turn": 14, "detection": 60.0, "teleport_used": true})
	_same(problems, "the old Hunter is gone",
			state.hunter_signal != hunter and state.current_signal != hunter, true)
	_same(problems, "the probe is gone", state.active_event != probe, true)
	return "; ".join(problems)


# --- Edge cases ---

# T38
func test_arrival_just_before_a_victory() -> String:
	var found := _arrival(&"", func() -> GameState:
		var state := _state()
		state.threats_remaining = 0
		return state)
	if found.is_empty():
		return "no seed found"
	var problems := []
	_same(problems, "lines", _lines(found["state"]), [WARNING, VICTORY])
	_same(problems, "ending", found["state"].ending, &"MISSION_COMPLETE")
	return "; ".join(problems)


# --- The frequency analyzer (R3, R4, R6) ---

## With a project in progress that a right answer would move on.
func _researching(state: GameState) -> GameState:
	state.current_research = [&"RELATIVISTIC_STRIKE", &"PRECISION"]
	state.research_progress = 0
	return state


## Submits the Hunter's own signal type through the game, then another answer. Each must
## be refused for the reason and leave the whole state and the generator as they were.
func _answers_refused(problems: Array, label: String, state: GameState,
		rng: RandomNumberGenerator, reason: StringName) -> void:
	var game := Game.new(rng)
	game.state = state
	var hunter := state.current_signal
	var event := state.active_event
	_same(problems, label + ": a Hunter is on the scope", hunter.is_hunter, true)
	_fields(problems, label, state, {"analyzer_attempts_left": 2, "analyzer_verified": false})
	var own: StringName = hunter.signal_type
	for answer: StringName in [own, &"NATURAL" if own != &"NATURAL" else &"COMPLEX"]:
		var what := "%s: %s" % [label, answer]
		var before := state.snapshot()
		var rolls := rng.state
		_same(problems, what + ": refusal", Analyzer.answer_refusal(state, answer), reason)
		_same(problems, what + ": outcome", game.submit_analyzer_answer(answer), &"PLAYER_ACTS")
		_same(problems, what + ": state", state.snapshot(), before)
		_same(problems, what + ": rng.state", rng.state, rolls)
	_same(problems, label + ": same signal and anomaly",
			state.current_signal == hunter and state.active_event == event, true)
	_same(problems, label + ": modulation family", Signals.readout(hunter,
			Archive.is_catalogued(state, hunter), state.current_estimate,
			state.analyzer_verified)["modulation_family"], "unresolved")


# T41
func test_the_analyzer_is_closed_on_a_hunter() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _researching(_hunted())
		state.current_estimate = &"HUNTER"
		var rng := _rng(seed_value)
		_answers_refused(problems, "turn 12", state, rng, &"HUNTER")
		_same(problems, "progress on turn 12", state.research_progress, 0)
		_same(problems, "accepted", _pass_turn(state, rng), true)
		_answers_refused(problems, "turn 13", state, rng, &"HUNTER")
		# From the research step alone.
		_fields(problems, "turn 13", state, {"turn": 13, "research_progress": 1})
	var found := _arrival(&"", func() -> GameState: return _researching(_state()))
	if found.is_empty():
		return "no seed found"
	var arrived: GameState = found["state"]
	_answers_refused(problems, "arrival", arrived, found["rng"], &"HUNTER")
	_fields(problems, "arrival", arrived, {"turn": 13, "research_progress": 1})
	_same(problems, "accepted after the arrival", _pass_turn(arrived, found["rng"]), true)
	_answers_refused(problems, "after the arrival", arrived, found["rng"], &"HUNTER")
	_fields(problems, "after the arrival", arrived, {"turn": 14, "research_progress": 2})
	return "; ".join(problems)


# T42
func test_the_analyzer_is_closed_on_an_anomalys_turn_with_a_hunter() -> String:
	var problems := []
	for type: StringName in ANOMALY_LINES:
		var found := _arrival(type)
		if found.is_empty():
			return "no seed found for %s" % type
		var state: GameState = found["state"]
		_answers_refused(problems, type, state, found["rng"], &"ANOMALY_WAITING")
		_same(problems, "%s: still waiting" % type,
				state.active_event != null and not Anomalies.offered_choices(state).is_empty(), true)
		if type == &"GHOST_SIGNAL":
			_choose(state, &"IGNORE", found["rng"])
			_fields(problems, "after Ignore", state, {"turn": 14, "active_event": null})
			_answers_refused(problems, "after Ignore", state, found["rng"], &"HUNTER")
	return "; ".join(problems)


## Must stay last: it reads what the tests above collected.
func test_texts_are_plain() -> String:
	for expected in [WARNING, FAILURE, IGNORED, DECOY_LOST]:
		if not _texts.has(expected):
			return "never seen: %s" % expected
	for text: String in _texts:
		if text.contains("<") or text.contains("["):
			return "markup in: %s" % text
	return ""
