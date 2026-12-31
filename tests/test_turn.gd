extends RefCounted
## Checks New Game and the turn against hub/specs/turn_and_endings.md, and the tests
## of other specs that need a turn to start. T-numbers without a file name are those of
## turn_and_endings.md. Expected numbers and texts are literals copied from the specs.

const TurnScript := preload("res://scripts/sim/turn.gd")
const HuntersScript := preload("res://scripts/sim/hunters.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const SEED_LIMIT := 100000
const ANOMALY_TYPES := [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]
const ANOMALY_WEIGHTS := [0.5, 0.4, 0.02]
const LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

const INCOME := "Income: +7 res."
const ARRIVAL := "Anomalous signal detected: %s"
const ANOMALY_NAMES := {
	&"GHOST_SIGNAL": "Ghost Signal", &"SPY_PROBE": "Spy Probe", &"TOMB_WORLD": "Tomb World",
}
const RESEARCHED := "Research complete: Logistics."
const WARNING := "WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns."
const FAILURE := "FAILURE! The Hunter tracked you down!"
const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const PENALTY := "Low internal stability increased detection level by %s!"
const NO_ACTION := "No action taken."
const TELEPORTED := "Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society."
const PROBE_ATTACKED := "You destroy the probe. The energy signature will increase your detection level."
const PROBE_CONTACTED := "You send a simple, peaceful message to the probe..."
const TOMB_DESTROYED := "You destroy the tomb world. The resulting subspace shockwave is... concerning."
const TOMB_DISASTER := "DISASTER! A chain reaction has destabilized your home system!"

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

## Every text seen by _note, as a set. The last test reads it.
var _texts := {}


# --- Set-up ---

## The start turn_and_endings.md gives for its tests.
func _state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.threats_remaining = 10
	state.internal_stability = 100
	state.secret_police_active = true
	state.current_signal = _signal(&"GAS_GIANT", &"NATURAL")
	return state


## The start internal_security.md gives for its tests, in its "HUNTER state".
func _teleport_state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 6
	state.detection = 10.0
	state.secret_police_active = true
	state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
	_add_hunter(state, 5)
	return state


func _signal(source: StringName, type: StringName) -> SignalData:
	var result := SignalDataScript.new()
	result.phase = &"RED_SHIFT"
	result.source = source
	result.signal_type = type
	result.distance = 40
	result.confidence = &"HIGH"
	return result


func _add_hunter(state: GameState, remaining: int) -> void:
	var hunter := _signal(&"GAS_GIANT", &"SIMPLE")
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.is_powerful = true
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = remaining
	state.current_signal = hunter


## Puts an anomaly on the scope, waiting, without a roll or a log line.
func _add_anomaly(state: GameState, type: StringName) -> void:
	var anomaly := SignalDataScript.new()
	anomaly.is_event = true
	anomaly.is_powerful = true
	anomaly.anomaly_type = type
	state.active_event = anomaly
	state.current_signal = anomaly


func _with_anomaly(type: StringName) -> GameState:
	var state := _state()
	_add_anomaly(state, type)
	return state


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## A generator whose first draw is randf() in [low, high).
func _rolls(low: float, high: float) -> RandomNumberGenerator:
	return Helpers.rng_for([{"randf": [low, high]}])


## A generator that brings an anomaly of the type at the start of a turn.
func _arrival_rng(type: StringName) -> RandomNumberGenerator:
	return Helpers.rng_for([
		{"randf": [0.0, 0.12]}, {"weighted": ANOMALY_WEIGHTS, "is": ANOMALY_TYPES.find(type)},
	])


func _start(state: GameState, rng: RandomNumberGenerator) -> void:
	TurnScript.start(state, rng)
	_note(state)


func _new_game(state: GameState, rng: RandomNumberGenerator) -> void:
	TurnScript.new_game(state, rng)
	_note(state)


## Runs the action on a fresh state with each seed until the result is wanted.
## Returns {"state", "rng"}, or {} if no seed fits.
func _find(set_up: Callable, action: Callable, wanted: Callable) -> Dictionary:
	for candidate in range(1, SEED_LIMIT):
		var state: GameState = set_up.call()
		var rng := _rng(candidate)
		action.call(state, rng)
		if wanted.call(state):
			_note(state)
			return {"state": state, "rng": rng}
	return {}


## Whether an ordinary signal is on the scope.
func _is_ordinary(state: GameState) -> bool:
	return not state.current_signal.is_event and not state.current_signal.is_hunter


# --- Actions, each with the turn that follows it ---

func _finish_action(state: GameState, outcome: StringName, rng: RandomNumberGenerator) -> StringName:
	TurnScript.after_action(state, outcome, rng)
	_note(state)
	return outcome


func _choose(state: GameState, choice: StringName, rng: RandomNumberGenerator) -> StringName:
	return _finish_action(state, Anomalies.choose(state, choice, rng), rng)


func _teleport(state: GameState, rng: RandomNumberGenerator) -> StringName:
	return _finish_action(state, InternalSecurity.emergency_teleport(state), rng)


## Takes no action. An anomaly refuses that, so there it is Ignore.
func _pass_turn(state: GameState, rng: RandomNumberGenerator) -> StringName:
	if state.active_event != null:
		return _choose(state, &"IGNORE", rng)
	return _finish_action(state, Archive.take_no_action(state, rng), rng)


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


func _between(problems: Array, what: String, got: int, low: int, high: int) -> void:
	if got < low or got > high:
		problems.append("%s is %d, expected %d to %d" % [what, got, low, high])


## Checks that the game is over with the ending, word for word, its line the last.
func _ended(problems: Array, label: String, state: GameState, id: StringName) -> void:
	_fields(problems, label, state, {
		"game_over": true, "ending": id, "ending_title": ENDINGS[id][0],
		"ending_victory": ENDINGS[id][1], "ending_body": ENDINGS[id][2],
	})
	_same(problems, "%s: last line" % label, _lines(state).back(), ENDINGS[id][3])


# --- New Game (R2, R3) ---

# T1. anomalies.md T6: some of these games begin with an anomaly.
func test_first_turn() -> String:
	var problems := []
	var anomalies := 0
	for seed_value in range(1, 51):
		var state := GameStateScript.new()
		_new_game(state, _rng(seed_value))
		_fields(problems, "seed %d" % seed_value, state, {
			"turn": 1, "resources": 857.0,
			"detection": 0.0, "threats_remaining": 8, "universe_stability": 100,
			"archive": {}, "known_worlds": [], "struck_worlds": [], "sector_traces": [],
			"confirmed_strikes": 0,
			"failure_choice_pending": false, "failed_weapon": &"",
			"recon_states": {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"},
			"analyzer_attempts_left": 2, "analyzer_verified": false,
			"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0,
			"current_research": [], "research_progress": 0, "research_queue": [],
			"owned_upgrades": {}, "revealed_upgrades": {},
			"internal_stability": 80, "scrambler_level": 0, "secret_police_active": false,
			"retrieval_teams": 1, "decoys": 0, "teleport_used": false,
			"game_over": false, "ending": &"", "ending_title": "", "ending_body": "",
			"ending_victory": false,
		})
		if state.current_signal == null:
			return "seed %d: no signal on the scope" % seed_value
		var lines := [INCOME]
		if state.current_signal.is_event:
			anomalies += 1
			lines.push_front(ARRIVAL % ANOMALY_NAMES[state.current_signal.anomaly_type])
			_same(problems, "waiting", state.active_event == state.current_signal, true)
			_same(problems, "estimate", state.current_estimate, &"EVENT")
		else:
			_same(problems, "waiting", state.active_event, null)
			_same(problems, "estimate known",
					state.current_estimate in [&"LOW", &"MODERATE", &"ELEVATED"], true)
		_same(problems, "lines", _lines(state, 1), lines)
		_same(problems, "number of lines", state.log_entries.size(), lines.size())
	_same(problems, "both kinds of signal seen", anomalies > 0 and anomalies < 50, true)
	return "; ".join(problems)


# T104
func test_a_run_starts_with_8_threats() -> String:
	var problems := []
	_same(problems, "INITIAL_THREATS", Balance.INITIAL_THREATS, 8)
	for seed_value in range(1, 51):
		var state := GameStateScript.new()
		_new_game(state, _rng(seed_value))
		_same(problems, "seed %d: threats" % seed_value, state.threats_remaining, 8)
	for threats in [3, 12]:
		var state := GameStateScript.new()
		state.threats_remaining = threats
		_new_game(state, _rng(7))
		_same(problems, "threats after %d" % threats, state.threats_remaining, 8)
		_same(problems, "turn", state.turn, 1)
	return "; ".join(problems)


# T105. What the limit does is in test_signals.gd.
func test_the_limit_of_a_threat() -> String:
	return "" if Balance.THREAT_SCORE_LIMIT == 85 \
			else "THREAT_SCORE_LIMIT is %s" % Balance.THREAT_SCORE_LIMIT


## A state in which every field differs from its start value.
func _used_state() -> GameState:
	var state := GameStateScript.new()
	state.turn = 40
	state.resources = 1.0
	state.detection = 70.0
	state.threats_remaining = 4
	state.universe_stability = 60
	_add_hunter(state, 3)
	_add_anomaly(state, &"SPY_PROBE")
	state.current_estimate = &"EVENT"
	state.archive = {[&"NEUTRAL", &"GAS_GIANT", &"SIMPLE"]: true}
	state.known_worlds = [KnownWorld.new()]
	state.struck_worlds = [{"bearing": 90, "distance": 53, "turn": 12}]
	state.sector_traces = [{"sector": &"E", "turn": 12}]
	state.confirmed_strikes = 6
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"
	state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
	state.analyzer_attempts_left = 0
	state.analyzer_verified = true
	state.current_research = LOGISTICS.duplicate()
	state.research_progress = 2
	state.research_queue = [PRECISION.duplicate()]
	state.owned_upgrades = {DECOYS_UPGRADE: true}
	state.revealed_upgrades = {GHOST_PROJECT: true}
	state.internal_stability = 12
	state.scrambler_level = 2
	state.secret_police_active = true
	state.retrieval_teams = 0
	state.decoys = 2
	state.teleport_used = true
	state.game_over = true
	state.ending = &"DETECTED"
	state.ending_title = "Detected"
	state.ending_body = "A body."
	state.ending_victory = true
	state.add_log("An old line.")
	return state


# T2
func test_new_game_resets_everything() -> String:
	var problems := []
	var used := _used_state()
	var before := used.snapshot()
	var unused := GameStateScript.new().snapshot()
	for field in before:
		if before[field] == unused[field]:
			problems.append("the test leaves %s at its start value" % field)
	var fresh := GameStateScript.new()
	_new_game(used, _rng(7))
	_new_game(fresh, _rng(7))
	_same(problems, "state", used.snapshot(), fresh.snapshot())
	return "; ".join(problems)


# T3. "Actions are accepted again" uses the actions that exist so far.
func test_new_game_after_an_ending() -> String:
	var problems := []
	for ending: StringName in [&"MISSION_COMPLETE", &"DETECTED"]:
		var state := _used_state()
		state.game_over = false
		Endings.finish(state, ending)
		var fresh := GameStateScript.new()
		var rng := _rng(7)
		_new_game(state, rng)
		_new_game(fresh, _rng(7))
		_same(problems, "state after %s" % ending, state.snapshot(), fresh.snapshot())
		_fields(problems, "after %s" % ending, state, {
			"game_over": false, "ending": &"", "ending_title": "", "ending_body": "",
			"ending_victory": false,
		})
		InternalSecurity.upgrade_scramblers(state)
		_same(problems, "scrambler level", state.scrambler_level, 1)
		Research.queue_research(state, LOGISTICS)
		_same(problems, "research", state.current_research, LOGISTICS)
		_same(problems, "outcome of passing", _pass_turn(state, rng), &"NEXT_TURN")
		_same(problems, "turn", state.turn, 2)
	return "; ".join(problems)


# T4
func test_new_game_does_not_touch_the_generator() -> String:
	var problems := []
	var state := GameStateScript.new()
	var rng := _rng(1)
	var seeded := rng.state
	_new_game(state, rng)
	var first: Dictionary = state.current_signal.to_dict()
	var left := rng.state
	_same(problems, "the first game made rolls", left != seeded, true)
	_new_game(state, rng)
	_same(problems, "the first signals differ", state.current_signal.to_dict() != first, true)
	_same(problems, "rng.seed", rng.seed, 1)
	# A generator put where the first game left it gives the second game.
	var second_rng := _rng(1)
	second_rng.state = left
	var second := GameStateScript.new()
	_new_game(second, second_rng)
	_same(problems, "second game", state.snapshot(), second.snapshot())
	return "; ".join(problems)


# --- The order of a turn (R4) ---

## Turn 9 of a run in which much is about to happen on turn 10.
func _busy_state() -> GameState:
	var state := _state()
	state.turn = 9
	state.detection = 99.0
	state.internal_stability = 40
	state.secret_police_active = false
	state.current_research = LOGISTICS.duplicate()
	state.research_progress = 2
	return state


# T5
func test_order_with_an_anomaly_and_a_hunter() -> String:
	var found := _find(_busy_state, TurnScript.start, func(state: GameState) -> bool:
		return state.active_event != null and state.hunter_active)
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	_same(problems, "turn", state.turn, 10)
	_same(problems, "lines of turn 10", _lines(state, 10), [
		ARRIVAL % ANOMALY_NAMES[state.active_event.anomaly_type], INCOME, RESEARCHED, WARNING,
		PENALTY % "2", ENDINGS[&"DETECTED"][3],
	])
	_same(problems, "number of lines", state.log_entries.size(), 6)
	_between(problems, "internal stability", state.internal_stability, 37, 39)
	return "; ".join(problems)


# T6
func test_order_with_a_hunter_out_of_time() -> String:
	var found := _find(func() -> GameState:
		var state := _busy_state()
		state.detection = 60.0
		_add_hunter(state, 1)
		return state, TurnScript.start, func(state: GameState) -> bool:
			return not state.hunter_active)
	if found.is_empty():
		return "no seed found"
	var problems := []
	_same(problems, "lines", _lines(found["state"]), [
		INCOME, RESEARCHED, FAILURE, PENALTY % "2", ENDINGS[&"DETECTED"][3],
	])
	return "; ".join(problems)


# T7
func test_penalty_comes_before_decay() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _state()
		state.internal_stability = 80
		state.secret_police_active = false
		var rng := _rng(seed_value)
		_start(state, rng)
		_same(problems, "detection after turn 13", state.detection, 0.0)
		_between(problems, "stability after turn 13", state.internal_stability, 77, 79)
		var expected := (80 - state.internal_stability) / 20.0
		_start(state, rng)
		_same(problems, "detection after turn 14", state.detection, expected)
	return "; ".join(problems)


# T8
func test_decay_starts_on_turn_2() -> String:
	var problems := []
	for seed_value in range(1, 51):
		var state := GameStateScript.new()
		var rng := _rng(seed_value)
		_new_game(state, rng)
		_fields(problems, "turn 1", state, {"internal_stability": 80, "detection": 0.0})
		_start(state, rng)
		_between(problems, "stability on turn 2", state.internal_stability, 77, 79)
		_same(problems, "detection on turn 2", state.detection, 0.0)
	return "; ".join(problems)


# T9
func test_income() -> String:
	var problems := []
	for police in [true, false]:
		var state := GameStateScript.new()
		state.internal_stability = 100
		state.secret_police_active = police
		var rng := _rng(1)
		var logged := []
		for turn in range(1, 31):
			state.detection = 0.0
			state.threats_remaining = 10
			_start(state, rng)
			_fields(problems, "turn %d" % turn, state, {
				"turn": turn, "resources": 850.0 + 7 * turn,
			})
			if _lines(state, turn).has(INCOME):
				logged.append(turn)
		_same(problems, "turns with an income line", logged, [1, 2, 10, 20, 30])
	return "; ".join(problems)


# T10
func test_turn_clears_intel_anomaly_and_analyzer() -> String:
	var found := _find(func() -> GameState:
		var state := _with_anomaly(&"SPY_PROBE")
		state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
		state.analyzer_attempts_left = 1
		state.analyzer_verified = true
		return state, TurnScript.start, _is_ordinary)
	if found.is_empty():
		return "no seed found"
	var problems := []
	_fields(problems, "after", found["state"], {
		"recon_states": {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"},
		"active_event": null, "analyzer_attempts_left": 2, "analyzer_verified": false,
	})
	var after: GameState = found["state"]
	_same(problems, "probe block", Reconnaissance.probe_block(after), {})
	_same(problems, "spy block", Reconnaissance.spy_block(after), {})
	_same(problems, "suppressed", Reconnaissance.is_suppressed(after, after.current_signal), false)
	return "; ".join(problems)


# T51
func test_every_kind_of_turn_resets_the_analyzer() -> String:
	var exposed := func() -> GameState:
		var state := _state()
		state.detection = 60.0
		return state
	var hunted := func() -> GameState:
		var state := _state()
		_add_hunter(state, 5)
		return state
	# Name, set-up, and which result to look for.
	var kinds := [
		["ordinary signal", _state, _is_ordinary],
		["anomaly", _state, func(state: GameState) -> bool: return state.active_event != null],
		["Hunter after an ordinary signal", exposed, func(state: GameState) -> bool:
			return state.hunter_active and state.active_event == null],
		["Hunter after an anomaly", exposed, func(state: GameState) -> bool:
			return state.hunter_active and state.active_event != null],
		["the same Hunter", hunted, func(state: GameState) -> bool:
			return state.current_signal == state.hunter_signal],
	]
	var problems := []
	for kind in kinds:
		var set_up: Callable = kind[1]
		for before in [[0, true], [1, false]]:
			var label := "%s, from %s" % [kind[0], before]
			var found := _find(func() -> GameState:
				var state: GameState = set_up.call()
				state.analyzer_attempts_left = before[0]
				state.analyzer_verified = before[1]
				return state, TurnScript.start, kind[2])
			if found.is_empty():
				return "%s: no seed found" % label
			var state: GameState = found["state"]
			_fields(problems, label, state, {
				"turn": 13, "analyzer_attempts_left": 2, "analyzer_verified": false,
			})
			# The same turn, with nothing to reset.
			var other: GameState = set_up.call()
			var other_rng := _rng(found["rng"].seed)
			_start(other, other_rng)
			_same(problems, "%s: state" % label, state.snapshot(), other.snapshot())
			_same(problems, "%s: rng.state" % label, found["rng"].state, other_rng.state)
	return "; ".join(problems)


# T11
func test_turn_keeps_a_pending_failure_choice() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _state()
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"
		_start(state, _rng(seed_value))
		_fields(problems, "seed %d" % seed_value, state, {
			"turn": 13, "failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
		})
	return "; ".join(problems)


# T12
func test_rolls_with_a_hunter_active() -> String:
	var problems := []
	for police in [true, false]:
		for seed_value in range(1, 21):
			var state := _state()
			state.secret_police_active = police
			_add_hunter(state, 5)
			var rng := _rng(seed_value)
			var second := _rng(seed_value)
			var fall := _replay_decay(second, police)
			var label := "seed %d, secret police %s" % [seed_value, police]
			_start(state, rng)
			_same(problems, "%s: rng.state" % label, rng.state, second.state)
			_same(problems, "%s: internal stability" % label, state.internal_stability, 100 - fall)
	return "; ".join(problems)


# T65
func test_a_tracked_turn_with_the_secret_police() -> String:
	var problems := []
	# Turns remaining, decoys.
	for case in [[5, 0], [2, 1]]:
		var falls := {}
		for seed_value in range(1, 51):
			var label := "%s, seed %d" % [case, seed_value]
			var state := _state()
			state.detection = 60.0
			state.decoys = case[1]
			_add_hunter(state, case[0])
			var hunter := state.hunter_signal
			var rng := _rng(seed_value)
			var second := _rng(seed_value)
			var fall := second.randi_range(0, 1)
			falls[fall] = true
			_start(state, rng)
			_same(problems, label + ": rng.state", rng.state, second.state)
			_fields(problems, label, state, {
				"internal_stability": 100 - fall, "detection": 60.0, "hunter_active": true,
				"hunter_turns_remaining": case[0] - 1, "decoys": case[1], "log_entries": [],
			})
			_same(problems, label + ": the same Hunter",
					state.hunter_signal == hunter and state.current_signal == hunter, true)
		_same(problems, "%s: both falls are drawn" % [case], falls.size(), 2)
	return "; ".join(problems)


## The state of T62: turn 19, and a Hunter whose time runs out on the next turn.
func _last_chance(decoys: int, detection := 40.0) -> GameState:
	var state := _state()
	state.turn = 19
	state.detection = detection
	state.decoys = decoys
	_add_hunter(state, 1)
	return state


# T62
func test_time_runs_out_with_a_decoy() -> String:
	var problems := []
	for anomaly in [false, true]:
		var label := "anomaly" if anomaly else "ordinary signal"
		var state := _last_chance(2)
		_start(state, _rolls(0.0, 0.12) if anomaly else _rolls(0.12, 1.0))
		_fields(problems, label, state, {
			"turn": 20, "decoys": 1, "hunter_active": false, "hunter_signal": null,
			"hunter_turns_remaining": 0, "detection": 40.0, "threats_remaining": 10,
			"resources": 857.0, "game_over": false,
		})
		_between(problems, label + ": internal stability", state.internal_stability, 99, 100)
		_same(problems, label + ": an anomaly waits", state.active_event != null, anomaly)
		_same(problems, label + ": ordinary", _is_ordinary(state), not anomaly)
		if anomaly and state.active_event != null:
			_same(problems, "it is on the scope", state.current_signal == state.active_event, true)
			_same(problems, "its lines", _lines(state),
					[DECOY_LOST, ARRIVAL % ANOMALY_NAMES[state.active_event.anomaly_type], INCOME])
		else:
			_same(problems, label + ": lines", _lines(state), [DECOY_LOST, INCOME])
	return "; ".join(problems)


# T63
func test_a_decoy_makes_no_roll() -> String:
	var problems := []
	var arrived := 0
	for seed_value in range(1, 101):
		var label := "seed %d" % seed_value
		var state := _last_chance(2, 60.0)
		var other := _state()
		other.turn = 19
		other.detection = 60.0
		other.decoys = 1
		var rng := _rng(seed_value)
		var other_rng := _rng(seed_value)
		_start(state, rng)
		_start(other, other_rng)
		_same(problems, label + ": rng.state", rng.state, other_rng.state)
		var expected := other.snapshot()
		expected["log_entries"].push_front({"turn": 20, "message": DECOY_LOST})
		_same(problems, label + ": state", state.snapshot(), expected)
		if state.hunter_active:
			arrived += 1
			_fields(problems, label, state, {"hunter_turns_remaining": 10, "decoys": 1})
	_same(problems, "some seeds bring a new Hunter", arrived > 0, true)
	return "; ".join(problems)


# T64
func test_time_runs_out_without_a_decoy() -> String:
	var problems := []
	var state := _last_chance(0)
	var hunter := state.hunter_signal
	var rng := _rolls(0.2, 1.0)
	var second := _rng(rng.seed)
	second.randf()
	second.randi_range(0, 1)
	_start(state, rng)
	_fields(problems, "after", state, {
		"turn": 20, "decoys": 0, "detection": 100.0, "hunter_active": false, "resources": 857.0,
		"game_over": true, "ending": &"DETECTED", "ending_title": "Detected", "ending_victory": false,
	})
	_same(problems, "the old Hunter is on the scope", state.current_signal == hunter, true)
	_same(problems, "lines", _lines(state), [INCOME, FAILURE, ENDINGS[&"DETECTED"][3]])
	_same(problems, "rng.state", rng.state, second.state)
	return "; ".join(problems)


# T67
func test_a_decoy_is_spent_on_a_turn_that_ends_the_game() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var label := "seed %d" % seed_value
		var state := _last_chance(1, 100.0)
		_start(state, _rng(seed_value))
		_fields(problems, label, state, {
			"decoys": 0, "game_over": true, "ending": &"DETECTED", "turn": 20,
		})
		_same(problems, label + ": first line", _lines(state).front(), DECOY_LOST)
		_same(problems, label + ": last line", _lines(state).back(), ENDINGS[&"DETECTED"][3])
		_same(problems, label + ": failure lines", _lines(state).count(FAILURE), 0)
	return "; ".join(problems)


# T68
func test_decay_with_the_police_from_the_start() -> String:
	var problems := []
	var seen := {}
	for seed_value in range(1, 51):
		var state := GameStateScript.new()
		var rng := _rng(seed_value)
		_new_game(state, rng)
		InternalSecurity.establish_secret_police(state)
		_fields(problems, "turn 1", state, {"internal_stability": 100, "detection": 0.0})
		_start(state, rng)
		_fields(problems, "turn 2", state, {"turn": 2, "detection": 0.0})
		_between(problems, "stability on turn 2", state.internal_stability, 99, 100)
		seen[state.internal_stability] = true
	_same(problems, "both 99 and 100 occur", seen.size(), 2)
	return "; ".join(problems)


# --- Every roll of a turn (R4) ---

## Makes the rolls of one turn by hand, from the tables of the specs. Returns
## {"kind": "HUNTER", "ORDINARY" or the anomaly's type, "arrives": bool,
## "fall": what the decay takes from internal stability}.
func _replay_turn(rng: RandomNumberGenerator, hunted: bool, exposed: bool, police: bool) -> Dictionary:
	var kind := &"HUNTER"
	if not hunted:
		if rng.randf() < 0.12:
			kind = ANOMALY_TYPES[rng.rand_weighted(PackedFloat32Array(ANOMALY_WEIGHTS))]
			if kind == &"GHOST_SIGNAL":
				rng.randi_range(80, 150)
			elif kind == &"SPY_PROBE":
				rng.randi_range(1, 5)
		else:
			kind = &"ORDINARY"
			_replay_estimate(rng, _replay_signal(rng, false))
	var arrives := false
	if not hunted and exposed:
		arrives = rng.randf() < 0.2
		if arrives:
			_replay_signal(rng, true)
	return {"kind": kind, "arrives": arrives, "fall": _replay_decay(rng, police)}


## The last roll of every turn after turn 1.
func _replay_decay(rng: RandomNumberGenerator, police: bool) -> int:
	return rng.randi_range(0, 1) if police else rng.randi_range(1, 3)


## signals.md R4 and R9. Returns whether the signal is a civilization.
func _replay_signal(rng: RandomNumberGenerator, hunter: bool) -> bool:
	rng.randi_range(1, 100)
	rng.randi_range(0, 2)
	var source := rng.rand_weighted(PackedFloat32Array([4, 1, 1, 1, 1]))
	var type := rng.randi_range(0, 4)
	rng.randi_range(1, 100)
	for i in rng.rand_weighted(PackedFloat32Array([0.6, 0.3, 0.1])):
		rng.randi_range(0, 4 - i)
	rng.randf()
	if hunter:
		rng.randi_range(70, 100)
	rng.randi_range(-8, 8)
	rng.randf()
	return source == 0 and type >= 2


## signals.md R11.
func _replay_estimate(rng: RandomNumberGenerator, civilization: bool) -> void:
	var weights := [0.0, 0.35, 0.65] if civilization else [0.85, 0.15, 0.0]
	var pick := rng.rand_weighted(PackedFloat32Array(weights))
	if rng.randf() < 0.18 and pick == 1:
		rng.randi_range(0, 1)


## Starts a turn and replays it on a second generator. Returns what the replay found.
func _compare_rolls(problems: Array, state: GameState, seed_value: int) -> Dictionary:
	var rng := _rng(seed_value)
	var second := _rng(seed_value)
	var replayed := _replay_turn(second, state.hunter_active, state.detection >= 55.0,
			state.secret_police_active)
	_start(state, rng)
	_same(problems, "seed %d: rng.state after %s" % [seed_value, replayed], rng.state, second.state)
	_same(problems, "seed %d: internal stability after %s" % [seed_value, replayed],
			state.internal_stability, 100 - replayed["fall"])
	return replayed


func test_every_roll_of_a_turn() -> String:
	var problems := []
	var seen := {}
	for detection in [0.0, 60.0]:
		for police in [true, false]:
			var seeds := range(1, 201)
			for type in ANOMALY_TYPES:
				seeds.append(_arrival_rng(type).seed)
			for seed_value in seeds:
				var state := _state()
				state.detection = detection
				state.secret_police_active = police
				var replayed := _compare_rolls(problems, state, seed_value)
				var kind := &"ORDINARY"
				if state.active_event != null:
					kind = state.active_event.anomaly_type
				_same(problems, "kind", replayed["kind"], kind)
				_same(problems, "a Hunter arrived", replayed["arrives"], state.hunter_active)
				seen[[kind, state.hunter_active]] = true
	for remaining in [5, 1]:
		for police in [true, false]:
			for seed_value in range(1, 21):
				var state := _state()
				state.secret_police_active = police
				_add_hunter(state, remaining)
				if remaining > 1:
					_compare_rolls(problems, state, seed_value)
					continue
				# Out of time: another Hunter may arrive on the same turn.
				var rng := _rng(seed_value)
				var second := _rng(seed_value)
				if second.randf() < 0.2:
					_replay_signal(second, true)
				var fall := _replay_decay(second, police)
				_start(state, rng)
				_same(problems, "seed %d: rng.state out of time" % seed_value, rng.state, second.state)
				_same(problems, "seed %d: internal stability out of time" % seed_value,
						state.internal_stability, 100 - fall)
	for wanted in [
		[&"ORDINARY", false], [&"ORDINARY", true], [&"GHOST_SIGNAL", false],
		[&"SPY_PROBE", false], [&"TOMB_WORLD", false],
	]:
		_same(problems, "%s seen" % [wanted], seen.has(wanted), true)
	return "; ".join(problems)


# R9
func test_same_seed_same_run() -> String:
	var problems := []
	var logs := {}
	for seed_value in range(1, 11):
		var first := GameStateScript.new()
		var second := GameStateScript.new()
		var first_rng := _rng(seed_value)
		var second_rng := _rng(seed_value)
		_new_game(first, first_rng)
		_new_game(second, second_rng)
		for i in 20:
			_same(problems, "seed %d, turn %d" % [seed_value, first.turn],
					first.snapshot(), second.snapshot())
			_pass_turn(first, first_rng)
			_pass_turn(second, second_rng)
		_same(problems, "seed %d, the end" % seed_value, first.snapshot(), second.snapshot())
		_same(problems, "seed %d, rng.state" % seed_value, first_rng.state, second_rng.state)
		logs[str(first.log_entries)] = true
	_same(problems, "the logs differ", logs.size() > 1, true)
	return "; ".join(problems)


# --- After an action (R5, R8) ---

func test_only_next_turn_starts_a_turn() -> String:
	var problems := []
	for outcome: StringName in [&"PLAYER_ACTS", &"CHOICE_PENDING", &"GAME_OVER", &""]:
		var state := _state()
		var before := state.snapshot()
		var rng := _rng(1)
		var rolls := rng.state
		TurnScript.after_action(state, outcome, rng)
		_same(problems, "state after %s" % outcome, state.snapshot(), before)
		_same(problems, "rng.state after %s" % outcome, rng.state, rolls)
	var acted := _state()
	var started := _state()
	TurnScript.after_action(acted, &"NEXT_TURN", _rng(1))
	_start(started, _rng(1))
	_same(problems, "state after NEXT_TURN", acted.snapshot(), started.snapshot())
	_same(problems, "turn after NEXT_TURN", acted.turn, 13)
	return "; ".join(problems)


# T31
func test_log_entries_carry_their_turn() -> String:
	var found := _find(func() -> GameState:
		var state := _state()
		state.turn = 9
		return state, _pass_turn, _is_ordinary)
	if found.is_empty():
		return "no seed found"
	var problems := []
	var entries: Array = found["state"].log_entries
	_same(problems, "entries", entries, [
		{"turn": 9, "message": NO_ACTION}, {"turn": 10, "message": INCOME},
	])
	for entry in entries:
		_same(problems, "types", [typeof(entry["turn"]), typeof(entry["message"])], [TYPE_INT, TYPE_STRING])
	return "; ".join(problems)


# T34
func test_turn_is_complete_when_the_call_returns() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _state()
		var old := state.current_signal
		_pass_turn(state, _rng(seed_value))
		_same(problems, "turn", state.turn, 13)
		_same(problems, "a new signal is on the scope",
				state.current_signal != null and state.current_signal != old, true)
	return "; ".join(problems)


# archive.md T18
func test_rolls_of_taking_no_action() -> String:
	var problems := []
	var low := {"randf": [0.0, 0.35]}
	var mid := {"randf": [0.35, 0.45]}
	# Name, civilization, threat, catalogued, draws that fix the seed, number of draws.
	for case in [
		["natural", false, false, false, [mid], 0],
		["catalogued harmless", true, false, true, [mid], 0],
		["uncatalogued harmless", true, false, false, [mid], 0],
		["threat, low", true, true, false, [low], 1],
		["uncatalogued threat, mid", true, true, false, [mid, mid], 2],
		["catalogued threat, mid", true, true, true, [mid], 1],
	]:
		var states: Array[GameState] = []
		for i in 2:
			var state := _state()
			if case[1]:
				state.current_signal = _signal(&"HABITABLE_PLANET", &"COMPLEX")
				state.current_signal.is_civilization = true
				state.current_signal.is_threat = case[2]
			if case[3]:
				Archive.catalogue(state, state.current_signal)
			states.append(state)
		var rng: RandomNumberGenerator = Helpers.rng_for(case[4])
		var second: RandomNumberGenerator = Helpers.rng_for(case[4])
		_same(problems, "%s: outcome" % case[0], _pass_turn(states[0], rng), &"NEXT_TURN")
		for i in case[5]:
			second.randf()
		# A threat left alone may grow and return on the turn that follows. That turn's
		# rolls are the same with the same world on the list (known_worlds.md R14).
		if case[2]:
			var world := KnownWorld.new()
			world.number = 1
			world.signal_data = states[1].current_signal
			world.first_turn = 12
			world.last_seen_turn = 12
			states[1].known_worlds.append(world)
		_start(states[1], second)
		_same(problems, "%s: rng.state" % case[0], rng.state, second.state)
	return "; ".join(problems)


## The signals of T107. "Civilization" is red shift, a habitable planet, complex, distance 40,
## no traits.
func _state_to_leave_alone(civilization: bool, threat: bool, catalogued: bool, hunter: bool,
		returning: bool) -> GameState:
	var state := _state()
	if civilization:
		state.current_signal = _signal(&"HABITABLE_PLANET", &"COMPLEX")
	var target := state.current_signal
	target.is_civilization = civilization
	target.is_threat = threat
	target.is_hunter = hunter
	if hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	if returning:
		var world := KnownWorld.new()
		world.number = 1
		world.signal_data = target.copy()
		world.first_turn = 5
		world.last_seen_turn = 12
		world.stage = &"DEVELOPING"
		world.seen_stage = &"DEVELOPING"
		state.known_worlds.append(world)
		target.known_world = 1
	if catalogued:
		Archive.catalogue(state, target)
	return state


# T107
func test_rolls_from_taking_no_action_into_the_next_turn() -> String:
	const STAGES := [&"EMERGING", &"DEVELOPING", &"ADVANCED"]
	var problems := []
	# Name, civilization, threat, catalogued, Hunter, returning, the chances of the rolls of
	# the action, whether a growth roll follows, the outcomes as [rolls made, threats added].
	for case in [
		["natural", false, false, false, false, false, [], false, [[0, 0]]],
		["uncatalogued harmless", true, false, false, false, false, [], false, [[0, 0]]],
		["catalogued harmless", true, false, true, false, false, [], false, [[0, 0]]],
		["uncatalogued threat", true, true, false, false, false, [0.35, 0.45], true,
				[[1, 1], [2, 0], [2, 1]]],
		["catalogued threat", true, true, true, false, false, [0.35], true, [[1, 0], [1, 1]]],
		["returning", true, true, true, false, true, [], true, [[0, 0]]],
		["uncatalogued Hunter, a civilization", true, true, false, true, false, [0.35, 0.45], false,
				[[1, 1], [2, 0], [2, 1]]],
		["catalogued Hunter, a civilization", true, true, true, true, false, [0.35], false,
				[[1, 0], [1, 1]]],
		["Hunter, no civilization", false, true, false, true, false, [0.35], false,
				[[1, 0], [1, 1]]],
	]:
		var outcomes := {}
		# Whether the world grew, and what came of the last draw.
		var growths := {}
		var last_draws := {}
		for seed_value in range(1, 201):
			var label := "%s, seed %d" % [case[0], seed_value]
			var state := _state_to_leave_alone(case[1], case[2], case[3], case[4], case[5])
			var rng := _rng(seed_value)
			var by_hand := _rng(seed_value)
			var made := 0
			var added := 0
			for chance: float in case[6]:
				made += 1
				if by_hand.randf() < chance:
					added = 1
					break
			outcomes[[made, added]] = true
			_same(problems, label + ": outcome", Archive.take_no_action(state, rng), &"NEXT_TURN")
			_same(problems, label + ": rng.state after the action", rng.state, by_hand.state)
			_same(problems, label + ": threats", state.threats_remaining, 10 + added)

			var worlds := state.known_worlds.size()
			_same(problems, label + ": worlds", worlds, 1 if case[1] and not case[4] else 0)
			var stage: int = STAGES.find(state.known_worlds[0].stage) if worlds == 1 else 0
			_start(state, rng)
			var grows: bool = case[7] and by_hand.randf() < 0.10
			growths[grows] = true
			if worlds == 1:
				_same(problems, label + ": stage", state.known_worlds[0].stage,
						STAGES[stage + (1 if grows else 0)])
			if case[4]:
				var decay := by_hand.randi_range(0, 1)
				last_draws[decay] = true
				_same(problems, label + ": internal stability", state.internal_stability, 100 - decay)
				_same(problems, label + ": rng.state after the turn", rng.state, by_hand.state)
			else:
				var anomaly := by_hand.randf() < 0.12
				last_draws[anomaly] = true
				_same(problems, label + ": anomaly", state.active_event != null, anomaly)
		var seen := outcomes.keys()
		seen.sort()
		_same(problems, "%s: outcomes" % case[0], seen, case[8])
		_same(problems, "%s: growths" % case[0], growths.size(), 2 if case[7] else 1)
		_same(problems, "%s: last draws" % case[0], last_draws.size(), 2)
	return "; ".join(problems.slice(0, 5))


const ATTACKS := [&"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE", &"EMERGENCY_COLLAPSE"]


## The harmless target of T108 and T109: a civilization that every strike hits at 100%.
func _harmless_target() -> SignalData:
	var target := _signal(&"HABITABLE_PLANET", &"COMPLEX")
	target.is_civilization = true
	target.traits.assign([&"FRAGILE"])
	return target


## Strikes, or makes the emergency collapse with a choice pending, without the next turn.
func _attack(state: GameState, attack: StringName, rng: RandomNumberGenerator) -> StringName:
	if attack != &"EMERGENCY_COLLAPSE":
		return Strikes.strike(state, attack, rng)
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"
	return Strikes.choose_after_failure(state, attack, rng)


## Makes the rolls of a strike up to the hit roll, and returns that one.
func _replay_hit_roll(rng: RandomNumberGenerator, attack: StringName, detection_roll: bool) -> int:
	if attack != &"RELATIVISTIC_STRIKE":
		rng.randi_range(5, 15)
	if detection_roll:
		rng.randf()
	return rng.randi_range(1, 100)


func _replay_salvage(rng: RandomNumberGenerator, attack: StringName) -> void:
	if attack == &"RELATIVISTIC_STRIKE":
		rng.randi_range(28, 50)
	else:
		rng.randi_range(45, 75)


# T108
func test_rolls_from_a_harmless_hit_into_the_next_turn() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for with_threat in [false, true]:
			var pairs := {}
			var growths := {}
			for seed_value in range(1, 201):
				var label := "%s, a threat on the list %s, seed %d" % [attack, with_threat, seed_value]
				var state := _state()
				state.current_signal = _harmless_target()
				if with_threat:
					var world := KnownWorld.new()
					world.number = 1
					world.signal_data = _harmless_target()
					world.signal_data.is_threat = true
					world.first_turn = 5
					world.last_seen_turn = 5
					state.known_worlds.append(world)
				var rng := _rng(seed_value)
				var by_hand := _rng(seed_value)
				_replay_hit_roll(by_hand, attack, true)
				_replay_salvage(by_hand, attack)
				var was_seen := by_hand.randf() < 0.5
				_same(problems, label + ": outcome", _attack(state, attack, rng), &"NEXT_TURN")
				_same(problems, label + ": rng.state", rng.state, by_hand.state)
				_same(problems, label + ": threats", state.threats_remaining, 11 if was_seen else 10)
				_same(problems, label + ": internal stability", state.internal_stability, 100)

				_start(state, rng)
				if with_threat:
					var grows := by_hand.randf() < 0.10
					growths[grows] = true
					_same(problems, label + ": stage", state.known_worlds[0].stage,
							&"DEVELOPING" if grows else &"EMERGING")
				var anomaly := by_hand.randf() < 0.12
				_same(problems, label + ": anomaly", state.active_event != null, anomaly)
				pairs[[was_seen, anomaly]] = true
			_same(problems, "%s, %s: pairs" % [attack, with_threat], pairs.size(), 4)
			_same(problems, "%s, %s: growths" % [attack, with_threat], growths.size(),
					2 if with_threat else 0)
	return "; ".join(problems.slice(0, 5))


## The targets of T109 by name.
func _state_without_the_roll(target_name: String) -> GameState:
	var state := _state()
	var target := _harmless_target()
	state.current_signal = target
	match target_name:
		"threat":
			target.is_threat = true
		"suppressed":
			state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED"
		"natural":
			target.source = &"GAS_GIANT"
			target.signal_type = &"NATURAL"
			target.is_civilization = false
		"Hunter", "Hunter, a civilization":
			if target_name == "Hunter":
				_add_hunter(state, 5)
			else:
				target.is_hunter = true
				target.is_threat = true
				target.is_powerful = true
				state.hunter_active = true
				state.hunter_signal = target
				state.hunter_turns_remaining = 5
			state.current_signal.traits.assign([&"FRAGILE"])
		"missed":
			target.is_powerful = true
			target.traits.assign([&"TECHNOLOGICALLY_ADVANCED"])
	return state


# T109
func test_no_other_strike_makes_the_roll_of_a_harmless_hit() -> String:
	# The effectiveness against the one that is missed.
	const MISSED_ABOVE := {
		&"RELATIVISTIC_STRIKE": 40, &"DIMENSIONAL_COLLAPSE": 50, &"EMERGENCY_COLLAPSE": 85,
	}
	var problems := []
	for attack: StringName in ATTACKS:
		# Name, whether there is a detection roll and a salvage roll, threats afterwards.
		for case in [
			["threat", true, true, 9], ["suppressed", false, true, 10], ["natural", true, false, 10],
			["Hunter", false, false, 10], ["Hunter, a civilization", false, false, 10],
			["missed", false, false, 10],
		]:
			var tried := 0
			for seed_value in range(1, 201):
				var label := "%s, %s, seed %d" % [attack, case[0], seed_value]
				var by_hand := _rng(seed_value)
				var hit_roll := _replay_hit_roll(by_hand, attack, case[1])
				if case[0] == "missed" and hit_roll <= MISSED_ABOVE[attack]:
					continue
				tried += 1
				if case[2]:
					_replay_salvage(by_hand, attack)
				var state := _state_without_the_roll(case[0])
				var rng := _rng(seed_value)
				_same(problems, label + ": refused",
						_attack(state, attack, rng) == &"PLAYER_ACTS", false)
				_same(problems, label + ": rng.state", rng.state, by_hand.state)
				_same(problems, label + ": confirmed strikes", state.confirmed_strikes,
						1 if case[2] else 0)
				_same(problems, label + ": internal stability", state.internal_stability, 100)
				# A Hunter that the emergency collapse misses adds one by the rule of the miss.
				var added := 1 if case[0].begins_with("Hunter") \
						and attack == &"EMERGENCY_COLLAPSE" and state.hunter_active else 0
				_same(problems, label + ": threats", state.threats_remaining, case[3] + added)
			_same(problems, "%s, %s: enough seeds" % [attack, case[0]], tried >= 5, true)
	return "; ".join(problems.slice(0, 5))


# --- Endings (R6, R7) ---

# T19 (d). The resources are set directly, as play cannot reach them: every purchase is
# refused when it cannot be afforded, so resources never go below 0.
func test_t19_a_turn_with_resources_below_0_goes_on() -> String:
	var problems := []
	for seed_value in range(1, 31):
		var label := "seed %d" % seed_value
		var state := _state()
		state.resources = -8.0
		_start(state, _rng(seed_value))
		_fields(problems, label, state, {
			"turn": 13, "resources": -1.0, "game_over": false, "ending": &"",
		})
	return "; ".join(problems)


# T22
func test_first_contact() -> String:
	var problems := []
	var state := _with_anomaly(&"SPY_PROBE")
	_choose(state, &"CONTACT", _rolls(0.7, 1.0))
	_ended(problems, "Contact", state, &"FIRST_CONTACT")
	_fields(problems, "Contact", state, {"turn": 12, "resources": 850.0})
	_same(problems, "lines", _lines(state), [PROBE_CONTACTED, ENDINGS[&"FIRST_CONTACT"][3]])
	return "; ".join(problems)


# T23
func test_new_path() -> String:
	var problems := []
	var state := _with_anomaly(&"TOMB_WORLD")
	_choose(state, &"INVESTIGATE", _rng(1))
	_ended(problems, "Investigate", state, &"NEW_PATH")
	_fields(problems, "Investigate", state, {"turn": 12, "resources": 850.0})
	_same(problems, "number of lines", state.log_entries.size(), 1)
	return "; ".join(problems)


# T29
func test_ending_clears_a_pending_choice() -> String:
	var problems := []
	var state := _state()
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"
	state.threats_remaining = 0
	_start(state, _rng(1))
	_ended(problems, "no threats", state, &"MISSION_COMPLETE")
	_fields(problems, "no threats", state, {"failure_choice_pending": false, "failed_weapon": &""})
	return "; ".join(problems)


# R7
func test_no_turn_starts_after_an_ending() -> String:
	var problems := []
	for ending: StringName in ENDINGS:
		var state := _with_anomaly(&"SPY_PROBE")
		state.recon_states[&"STEALTH_PROBE"] = &"SUCCEEDED"
		Endings.finish(state, ending)
		_ended(problems, ending, state, ending)
		var before := state.snapshot()
		var rng := _rng(1)
		var rolls := rng.state
		_start(state, rng)
		TurnScript.after_action(state, &"NEXT_TURN", rng)
		_same(problems, "state after %s" % ending, state.snapshot(), before)
		_same(problems, "rng.state after %s" % ending, rng.state, rolls)
	return "; ".join(problems)


# --- anomalies.md ---

# anomalies.md T1
func test_anomaly_arrives() -> String:
	var problems := []
	for type: StringName in ANOMALY_TYPES:
		var state := _state()
		state.turn = 9  # So that the turn logs another line.
		_start(state, _arrival_rng(type))
		if state.active_event == null:
			return "no anomaly for %s" % type
		_same(problems, "type", state.active_event.anomaly_type, type)
		_same(problems, "on the scope", state.current_signal == state.active_event, true)
		_same(problems, "lines", _lines(state), [ARRIVAL % ANOMALY_NAMES[type], INCOME])
		_same(problems, "estimate", state.current_estimate, &"EVENT")
	return "; ".join(problems)


# anomalies.md T2
func test_ordinary_signal_arrives() -> String:
	var problems := []
	var state := _state()
	_start(state, _rolls(0.12, 1.0))
	_same(problems, "ordinary", _is_ordinary(state), true)
	_fields(problems, "after", state, {"active_event": null, "log_entries": []})
	return "; ".join(problems)


# anomalies.md T3
func test_no_anomaly_while_a_hunter_is_active() -> String:
	var problems := []
	var state := _state()
	_add_hunter(state, 5)
	_start(state, _arrival_rng(&"GHOST_SIGNAL"))
	_same(problems, "the Hunter is on the scope", state.current_signal == state.hunter_signal, true)
	_fields(problems, "after", state, {"active_event": null, "log_entries": []})
	return "; ".join(problems)


# anomalies.md T4
func test_anomaly_share() -> String:
	var rng := _rng(1)
	var state := _state()
	var anomalies := 0
	for i in 20000:
		state.reset()
		TurnScript.start(state, rng)
		if state.active_event != null:
			anomalies += 1
	return "" if Helpers.share_ok(anomalies, 20000, 0.12, 0.01) else "%d of 20000" % anomalies


# anomalies.md T6
func test_anomaly_can_be_the_first_signal() -> String:
	var problems := []
	for type: StringName in ANOMALY_TYPES:
		var state := GameStateScript.new()
		_new_game(state, _arrival_rng(type))
		_same(problems, "lines", _lines(state, 1), [ARRIVAL % ANOMALY_NAMES[type], INCOME])
	return "; ".join(problems)


# anomalies.md T20
func test_attack_that_reaches_full_detection() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _with_anomaly(&"SPY_PROBE")
		state.detection = 85.0
		_same(problems, "outcome", _choose(state, &"ATTACK", _rng(seed_value)), &"NEXT_TURN")
		_fields(problems, "seed %d" % seed_value, state, {"turn": 13, "resources": 857.0})
		_same(problems, "lines of turn 12", _lines(state, 12), [PROBE_ATTACKED])
		_ended(problems, "seed %d" % seed_value, state, &"DETECTED")
	return "; ".join(problems)


# anomalies.md T21
func test_ignored_probe_broadcasts() -> String:
	var problems := []
	var state := _with_anomaly(&"SPY_PROBE")
	var rng := _rolls(0.0, 0.1)
	var second := _rolls(0.0, 0.1)
	second.randf()
	_choose(state, &"IGNORE", rng)
	_same(problems, "lines", _lines(state), [
		"You choose to ignore the probe, hoping it is friendly... or blind.",
		"CRISIS! The probe broadcasts your location!", ENDINGS[&"DETECTED"][3],
	])
	_ended(problems, "crisis", state, &"DETECTED")
	_fields(problems, "crisis", state, {"turn": 12, "detection": 100.0, "resources": 850.0})
	_same(problems, "rng.state", rng.state, second.state)
	return "; ".join(problems)


# anomalies.md T28, and T27 in play. Without a disaster this fails on the prototype:
# there the turn number stays the same and the tomb world stays on the scope.
func test_destroying_a_tomb_world_always_moves_the_game_on() -> String:
	var problems := []
	for disaster in [false, true]:
		var state := _with_anomaly(&"TOMB_WORLD")
		state.internal_stability = 80
		var tomb := state.current_signal
		_choose(state, &"DESTROY", _rolls(0.0, 0.25) if disaster else _rolls(0.25, 1.0))
		_same(problems, "lines of turn 12", _lines(state, 12),
				[TOMB_DESTROYED, TOMB_DISASTER] if disaster else [TOMB_DESTROYED])
		_fields(problems, "disaster %s" % disaster, state, {
			"turn": 13, "resources": 857.0, "game_over": false,
		})
		# The decay of the new turn takes 0 or 1.
		var stability := 30 if disaster else 80
		_between(problems, "disaster %s: internal stability" % disaster,
				state.internal_stability, stability - 1, stability)
		_same(problems, "a new signal is on the scope",
				state.current_signal != tomb and state.active_event != tomb, true)
	return "; ".join(problems)


# anomalies.md T30
func test_disaster_is_felt_at_once() -> String:
	var problems := []
	var state := _with_anomaly(&"TOMB_WORLD")
	state.internal_stability = 80
	state.secret_police_active = false
	_choose(state, &"DESTROY", _rolls(0.0, 0.25))
	_same(problems, "detection", state.detection, 2.5)
	_between(problems, "internal stability", state.internal_stability, 27, 29)
	return "; ".join(problems)


# anomalies.md T39
func test_new_game_hides_the_ghost_project() -> String:
	var problems := []
	var state := _with_anomaly(&"GHOST_SIGNAL")
	var rng := _rng(1)
	_choose(state, &"INVESTIGATE", rng)
	_same(problems, "hidden after Investigate", Research.is_hidden(state, GHOST_PROJECT), false)
	_new_game(state, rng)
	_same(problems, "hidden after New Game", Research.is_hidden(state, GHOST_PROJECT), true)
	_same(problems, "refusal", Research.queue_refusal(state, GHOST_PROJECT), &"HIDDEN")
	return "; ".join(problems)


# anomalies.md T42
func test_teleport_while_a_probe_waits() -> String:
	var problems := []
	var state := _state()
	state.resources = 250.0
	state.owned_upgrades[TELEPORT_UPGRADE] = true
	_add_hunter(state, 10)
	_add_anomaly(state, &"SPY_PROBE")
	_same(problems, "outcome", _teleport(state, _rolls(0.12, 1.0)), &"NEXT_TURN")
	_same(problems, "ordinary", _is_ordinary(state), true)
	_fields(problems, "after", state, {"turn": 13, "active_event": null, "resources": 7.0})
	_same(problems, "lines", _lines(state), [TELEPORTED])
	return "; ".join(problems)


# --- internal_security.md ---

# internal_security.md T24
func test_teleport_and_its_turn() -> String:
	var problems := []
	var seen := {}
	for seed_value in range(1, 21):
		var state := _teleport_state()
		state.decoys = 2
		var old := state.hunter_signal
		_teleport(state, _rng(seed_value))
		_fields(problems, "seed %d" % seed_value, state, {
			"turn": 7, "resources": 607.0, "detection": 11.0,
			"teleport_used": true, "hunter_active": false, "decoys": 2,
		})
		_between(problems, "seed %d: internal stability" % seed_value, state.internal_stability, 59, 60)
		seen[state.internal_stability] = true
		_same(problems, "the old Hunter is gone", state.current_signal != old, true)
		_same(problems, "lines of turn 6", _lines(state, 6), [TELEPORTED])
		_same(problems, "last line of turn 7", _lines(state, 7).back(), PENALTY % "1")
	_same(problems, "both 59 and 60 occur", seen.size(), 2)
	return "; ".join(problems)


# internal_security.md T50
func test_secret_police_slow_the_decay_from_the_next_turn() -> String:
	var problems := []
	var seen := {}
	for seed_value in range(1, 201):
		var game := Game.new(_rng(1000))
		var state := _state()
		state.turn = 6
		state.detection = 10.0
		state.internal_stability = 50
		state.secret_police_active = false
		game.state = state
		var rolls := game.rng.state
		game.establish_secret_police()
		_same(problems, "stability once established", state.internal_stability, 70)
		_same(problems, "rng.state once established", game.rng.state, rolls)
		game.rng.seed = seed_value
		_same(problems, "outcome", game.take_no_action(), &"NEXT_TURN")
		_note(state)
		_fields(problems, "seed %d" % seed_value, state, {"turn": 7, "detection": 10.5})
		_between(problems, "seed %d: internal stability" % seed_value, state.internal_stability, 69, 70)
		seen[state.internal_stability] = true
	_same(problems, "both 69 and 70 occur", seen.size(), 2)
	return "; ".join(problems)


# internal_security.md T28
func test_teleport_penalty_comes_before_decay() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _teleport_state()
		state.secret_police_active = false
		_teleport(state, _rng(seed_value))
		_between(problems, "internal stability", state.internal_stability, 57, 59)
		_same(problems, "detection", state.detection, 11.0)
	return "; ".join(problems)


# internal_security.md T29
func test_new_hunter_right_after_a_teleport() -> String:
	var old: Array[SignalData] = [null]
	var found := _find(func() -> GameState:
		var state := _teleport_state()
		state.detection = 60.0
		old[0] = state.hunter_signal
		return state, _teleport, func(state: GameState) -> bool: return state.hunter_active)
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	_same(problems, "a different Hunter", state.hunter_signal != old[0], true)
	_same(problems, "countdown", state.hunter_turns_remaining, 10)
	return "; ".join(problems)


# internal_security.md T36
func test_teleport_into_an_ending() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _teleport_state()
		state.internal_stability = 0
		state.detection = 99.0
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"
		_teleport(state, _rng(seed_value))
		_ended(problems, "seed %d" % seed_value, state, &"DETECTED")
		_same(problems, "pending", state.failure_choice_pending, false)
	return "; ".join(problems)


# internal_security.md T37
func test_teleport_drops_the_old_anomaly() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _teleport_state()
		_add_anomaly(state, &"TOMB_WORLD")
		var old := state.active_event
		_same(problems, "outcome", _teleport(state, _rng(seed_value)), &"NEXT_TURN")
		_same(problems, "turn", state.turn, 7)
		_same(problems, "the old anomaly is gone",
				state.active_event != old and state.current_signal != old, true)
	return "; ".join(problems)


# --- research_and_upgrades.md ---

# R4 step 5: income comes "on every turn without exception"
func test_income_arrives_on_every_kind_of_turn() -> String:
	var problems := []
	var hunted := _state()
	_add_hunter(hunted, 5)
	_start(hunted, _rng(1))
	var anomalous := _state()
	_start(anomalous, _arrival_rng(&"SPY_PROBE"))
	_same(problems, "an anomaly came", anomalous.active_event != null, true)
	for state: GameState in [hunted, anomalous]:
		_fields(problems, "income", state, {"resources": 857.0})
	return "; ".join(problems)


# research_and_upgrades.md T6
func test_new_game_resets_research() -> String:
	var problems := []
	var state := _state()
	Research.queue_research(state, LOGISTICS)
	Research.queue_research(state, PRECISION)
	Research.queue_research(state, [&"QUANTUM_SPY", &"LOGISTICS"])
	Research.advance(state)
	state.owned_upgrades[[&"STEALTH_PROBE", &"LOGISTICS"]] = true
	Research.reveal_ghost_project(state)
	_same(problems, "owned before", state.owned_upgrades.size(), 1)
	_same(problems, "progress before", state.research_progress, 1)
	_same(problems, "queued before", state.research_queue.size(), 2)
	_new_game(state, _rng(1))
	_fields(problems, "turn 1", state, {
		"turn": 1, "resources": 857.0,
		"current_research": [], "research_progress": 0, "research_queue": [],
		"owned_upgrades": {}, "revealed_upgrades": {},
	})
	for weapon: StringName in [&"STEALTH_PROBE", &"QUANTUM_SPY", &"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE"]:
		var owned := state.owned_upgrades
		_same(problems, "%s: combined values" % weapon, [
			WeaponMath.cost_reduction(weapon, owned), WeaponMath.effectiveness_bonus(weapon, owned),
			WeaponMath.detection_multiplier(weapon, owned), WeaponMath.stability_multiplier(weapon, owned),
		], [0.0, 0, 1.0, 1.0])
	return "; ".join(problems)


# research_and_upgrades.md T14
func test_research_goes_on_while_a_hunter_is_active() -> String:
	var problems := []
	var state := _state()
	state.turn = 5
	Research.queue_research(state, LOGISTICS)
	_add_hunter(state, 9)
	var rng := _rng(1)
	for turn in [6, 7, 8]:
		_start(state, rng)
		_same(problems, "owned on turn %d" % turn, state.owned_upgrades.has(LOGISTICS), turn == 8)
	_same(problems, "lines of turn 8", _lines(state, 8), [RESEARCHED])
	return "; ".join(problems)


# --- signals.md ---

# signals.md T20
func test_estimate_when_a_hunter_arrives() -> String:
	var problems := []
	var state := _state()
	state.detection = 60.0
	state.current_estimate = &"LOW"
	var rng := _rolls(0.0, 0.2)
	HuntersScript.maybe_arrive(state, rng)
	_same(problems, "a Hunter is on the scope", state.current_signal.is_hunter, true)
	_same(problems, "words on its first turn", Ids.ESTIMATE_NAMES[state.current_estimate], "low")
	_start(state, rng)
	_same(problems, "words on the next", Ids.ESTIMATE_NAMES[state.current_estimate],
			"anomalous — priority track")
	return "; ".join(problems)


## Must stay last: it reads what the tests above collected.
func test_texts_are_plain() -> String:
	for expected in [INCOME, WARNING, FAILURE, DECOY_LOST, RESEARCHED, TELEPORTED, ENDINGS[&"NEW_PATH"][2]]:
		if not _texts.has(expected):
			return "never seen: %s" % expected
	for text: String in _texts:
		if text.contains("<") or text.contains("["):
			return "markup in: %s" % text
	return ""
