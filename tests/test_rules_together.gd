extends RefCounted
## Checks the cases that need two or more rule areas and a real next turn: strikes,
## reconnaissance, Hunters, the emergency teleport and the turn together. The specs
## are reconnaissance.md (R), weapons.md (W), hunters.md (H), internal_security.md (S) and
## turn_and_endings.md (E), all in hub/specs/; T-numbers are those specs' tests.
## Expected numbers and texts are literals copied from the specs.
##
## An action is first resolved alone with _resolve, which checks every field of the
## state, the log lines and the draws. The turn that it asks for is then started with
## a generator of its own.

const Helpers := preload("res://tests/helpers.gd")

## Seeds from 1 up to this are tried for a wanted turn (S, "How to test").
const SEED_LIMIT := 5000
## How many seeds stand for "any seed".
const ANY_SEEDS := 20

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const RELATIVISTIC := &"RELATIVISTIC_STRIKE"
const DIMENSIONAL := &"DIMENSIONAL_COLLAPSE"
const EMERGENCY := &"EMERGENCY_COLLAPSE"
const WAIT := &"WAIT_IT_OUT"
const STRIKES := [RELATIVISTIC, DIMENSIONAL]

const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const PROBE_LOGISTICS := [PROBE, &"LOGISTICS"]
## Every Relativistic Strike upgrade, and Improved Cloaking.
const STRIKE_UPGRADES := [
	[RELATIVISTIC, &"LOGISTICS"], [RELATIVISTIC, &"PRECISION"], [RELATIVISTIC, &"SILENT"],
	[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"],
]

const ANOMALY_CHOICES := {
	&"GHOST_SIGNAL": [&"INVESTIGATE", &"IGNORE"],
	&"SPY_PROBE": [&"ATTACK", &"IGNORE", &"CONTACT"],
	&"TOMB_WORLD": [&"DESTROY", &"IGNORE", &"INVESTIGATE"],
}
const ANOMALY_LINES := {
	&"GHOST_SIGNAL": "Anomalous signal detected: Ghost Signal",
	&"SPY_PROBE": "Anomalous signal detected: Spy Probe",
	&"TOMB_WORLD": "Anomalous signal detected: Tomb World",
}

const CONFIRM := "Intel confirm: Threat profile: HOSTILE indicators"
const TRAITS := "Observed traits: Naturally Stealthy, Aggressive"
const RECON_FAILURE := "Failure! Quantum spy device returned no usable intelligence."
const PROBE_FAILURE := "Failure! Stealth probe returned no usable intelligence."
const RECON_USED := "Stealth probe has already been used on this signal."
const FROM_HUNTER := {
	PROBE: "Stealth probe returned nothing from the Hunter.",
	SPY: "Quantum spy device returned nothing from the Hunter.",
}
const RECON_USED_SPY := "Quantum spy device has already been used on this signal."
const FOUND_NOTHING := "Retrieval team found nothing of value."
const NO_ACTION := "No action taken."
const ESCALATED := "Inaction has allowed a latent threat to escalate!"
const CANNOT_IGNORE := "You cannot ignore a Hunter! It continues its approach."
const SALVAGED := "Salvage from confirmed civilization: +28 resources."
const NEUTRALIZED := "Strike confirmed technosignature. Relativistic strike neutralized a hostile civilization."
const NATURAL_SOURCE := "Action completed. No technosignature confirmed — likely natural source."
const COLLAPSE_SALVAGED := "Salvage from confirmed civilization: +45 resources."
const COLLAPSE_NEUTRALIZED := "Strike confirmed technosignature. Dimensional collapse neutralized a hostile civilization."
const MISMATCH := "Decipher mismatch — spectrogram does not fit that class. +10 detection."
const MISSED := "Failure! Relativistic strike did not neutralize the signal."
const DECISION := "Command demands a decision: authorize emergency dimensional collapse or hold position and wait it out."
const INSUFFICIENT := "Insufficient resources for emergency dimensional collapse."
const AUTHORIZED := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const COLLAPSE_FAILED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."
const DAMAGED := "Universe stability decreased by 10"
const HOLD_FIRE := "You hold fire. The signal remains on scope — unresolved."
const MATRIX := "The threat matrix worsens while you hesitate."
const WARNING := "WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns."
const OUT_OF_TIME := "FAILURE! The Hunter tracked you down!"
const DESTROYED := "HUNTER DESTROYED! You are safe... for now."
const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const PROBE_ATTACKED := "You destroy the probe. The energy signature will increase your detection level."
const TELEPORTED := "Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society."
const TELEPORT_REFUSED := "Cannot activate teleport. Check resources or if it has already been used."
const SCRAMBLED := "Signal scramblers upgraded."
const DISASTER := "DISASTER! A powerful civilization has detected you!"
const DETECTED_BODY := "A superior civilization has fixed your coordinates. There is no second chance in the dark."

const UNUSED := {PROBE: &"UNUSED", SPY: &"UNUSED"}
const NO_HUNTER := {"hunter_active": false, "hunter_signal": null, "hunter_turns_remaining": 0}
const NOT_PENDING := {"failure_choice_pending": false, "failed_weapon": &""}

## The probe's intel on the "Hostile" example of R R10, the spy not used.
const PROBE_INTEL := {
	"heading": "── STEALTH PROBE INTEL ──",
	"is_threat": true,
	"threat_profile": "HOSTILE indicators",
	"suggestion": "unknown — Quantum Spy recommended",
}

## The spy's intel on the same signal.
const SPY_INTEL := {
	"heading": "── QUANTUM SPY INTEL ──",
	"is_threat": true,
	"threat_profile": "HOSTILE indicators",
	"traits": "Naturally Stealthy, Aggressive",
	"suppression": "target suppressed — strikes on this signal add no detection",
}

# Draws, for tests/helpers.gd.
const QUIET := {"randf": [0.3, 1.0]}  # A strike's detection roll that adds nothing.
const GOOD_HIT := {"randi": [1, 100], "in": [1, 10]}
const BAD_HIT := {"randi": [1, 100], "in": [91, 100]}
const TEN_DAMAGE := {"randi": [5, 15], "in": [10, 10]}
const THREAT_ADDED := {"randf": [0.0, 0.55]}  # The roll of Wait It Out on a threat.
const NO_THREAT_ADDED := {"randf": [0.55, 1.0]}

## Every text seen, as a set. The last test reads it.
var _texts := {}


# --- Signals and states ---

## "Hostile" and "Natural" are the examples of R R10.
func _target(kind: String) -> SignalData:
	var target := SignalData.new()
	target.distance = 50
	target.confidence = &"HIGH"
	if kind == "hostile":
		target.phase = &"BLUE_SHIFT"
		target.source = &"HABITABLE_PLANET"
		target.signal_type = &"COMPLEX"
		target.traits.assign([&"NATURALLY_STEALTHY", &"AGGRESSIVE"])
		target.is_civilization = true
		target.is_threat = true
	else:
		target.phase = &"NEUTRAL"
		target.source = &"GAS_GIANT"
		target.signal_type = &"SIMPLE"
		target.traits.assign([&"AGGRESSIVE"])
	return target


## "The set Hunter" of hunters.md, or the same as a civilization.
func _hunter(is_civilization := false) -> SignalData:
	var hunter := _target("natural")
	hunter.traits.append(&"TECHNOLOGICALLY_ADVANCED")
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.is_powerful = true
	hunter.threat_level = 80
	if is_civilization:
		hunter.source = &"HABITABLE_PLANET"
		hunter.signal_type = &"COMPLEX"
		hunter.is_civilization = true
	return hunter


func _set_hunter(state: GameState, hunter: SignalData, remaining: int) -> void:
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = remaining
	state.current_signal = hunter


func _with(state: GameState, fields: Dictionary, upgrades := []) -> GameState:
	for field in fields:
		state.set(field, fields[field])
	for upgrade in upgrades:
		state.owned_upgrades[upgrade] = true
	return state


## The start reconnaissance.md gives for its tests, with "Hostile" on the scope.
func _recon_state(fields := {}) -> GameState:
	var state := GameState.new()
	state.turn = 6
	state.detection = 10.0
	state.threats_remaining = 10
	state.current_signal = _target("hostile")
	return _with(state, fields)


## The start hunters.md gives for its tests, without a Hunter.
func _free_state(fields := {}, upgrades := []) -> GameState:
	var state := GameState.new()
	state.turn = 12
	state.detection = 60.0
	state.threats_remaining = 10
	state.resources = 5000.0
	state.internal_stability = 100
	state.secret_police_active = true
	state.current_signal = _target("natural")
	return _with(state, fields, upgrades)


## The same with the set Hunter active and on the scope.
func _hunted_state(fields := {}, upgrades := [], is_civilization := false) -> GameState:
	var state := _free_state()
	_set_hunter(state, _hunter(is_civilization), 5)
	return _with(state, fields, upgrades)


## The "HUNTER state" of internal_security.md.
func _security_state(fields := {}) -> GameState:
	var state := GameState.new()
	state.turn = 6
	state.detection = 10.0
	state.threats_remaining = 10
	state.secret_police_active = true
	_set_hunter(state, _hunter(), 5)
	return _with(state, fields, [DECOYS_UPGRADE, TELEPORT_UPGRADE])


# --- Draws and actions ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _roll(number: int) -> Dictionary:
	return {"randi": [1, 100], "in": [number, number]}


## Each returns an action for _resolve and _refused: func(state, rng) -> outcome.
func _strike(weapon: StringName) -> Callable:
	return func(state, rng): return Strikes.strike(state, weapon, rng)


func _after_miss(choice: StringName) -> Callable:
	return func(state, rng): return Strikes.choose_after_failure(state, choice, rng)


func _use(weapon: StringName) -> Callable:
	return func(state, rng): return Reconnaissance.use(state, weapon, rng)


func _answer(choice: StringName) -> Callable:
	return func(state, rng): return Anomalies.choose(state, choice, rng)


func _teleport(state: GameState, _rng_unused: RandomNumberGenerator) -> StringName:
	return InternalSecurity.emergency_teleport(state)


## The archive once the signal on the scope has been catalogued.
func _catalogued(state: GameState) -> Dictionary:
	var result := state.archive.duplicate()
	result[state.current_signal.signature()] = true
	return result


# --- Checks ---

func _note(state: GameState) -> void:
	for entry in state.log_entries:
		_texts[entry["message"]] = true
	_texts[state.ending_title] = true
	_texts[state.ending_body] = true
	for block in [Reconnaissance.probe_block(state), Reconnaissance.spy_block(state)]:
		for value in block.values():
			if value is String:
				_texts[value] = true


## Adds a problem once, as a search may set up the same state many times.
func _problem(problems: Array, text: String) -> void:
	if not problems.has(text):
		problems.append(text)


func _equal(a: Variant, b: Variant) -> bool:
	if a is float and (b is float or b is int):
		return absf(a - b) < 0.0001
	return a == b


func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	if not _equal(got, expected):
		_problem(problems, "%s is %s, expected %s" % [what, got, expected])


## Compares the named fields of the state.
func _fields(problems: Array, label: String, state: GameState, expected: Dictionary) -> void:
	for field in expected:
		_same(problems, "%s: %s" % [label, field], state.get(field), expected[field])


## The messages of one turn.
func _lines(state: GameState, turn: int) -> Array:
	var result := []
	for entry in state.log_entries:
		if entry["turn"] == turn:
			result.append(entry["message"])
	return result


## Compares the state with a snapshot taken before, but for the changes and the lines.
func _compare(problems: Array, label: String, state: GameState, before: Dictionary,
		changes: Dictionary, lines: Array) -> void:
	var expected := before.duplicate()
	expected.merge(changes, true)
	expected["log_entries"] = before["log_entries"].duplicate()
	for line in lines:
		expected["log_entries"].append({"turn": before["turn"], "message": line})
	_same(problems, "%s: the fields" % label, expected.keys(), before.keys())
	var after := state.snapshot()
	for field in after:
		_same(problems, "%s: %s" % [label, field], after[field], expected[field])


## Resolves an action, without the turn that may follow, with a generator that makes
## the draws. Checks that it made exactly those, what it returned, every field of the
## state (one that is not in "changes" must be as before) and the lines it logged.
## Returns the outcome.
func _resolve(problems: Array, label: String, state: GameState, action: Callable, draws: Array,
		outcome: StringName, changes: Dictionary, lines: Array) -> StringName:
	var rng: RandomNumberGenerator = Helpers.rng_for(draws)
	if rng == null:
		_problem(problems, "%s: no seed found for the draws" % label)
		return &""
	var by_hand := _rng(rng.seed)
	for draw in draws:
		if draw.has("randf"):
			by_hand.randf()
		else:
			by_hand.randi_range(draw["randi"][0], draw["randi"][1])
	var before := state.snapshot()
	var target := state.current_signal
	var hunter := state.hunter_signal
	var returned: StringName = action.call(state, rng)
	_note(state)
	_same(problems, "%s: outcome" % label, returned, outcome)
	_compare(problems, label, state, before, changes, lines)
	_same(problems, "%s: the same signal is on the scope" % label, state.current_signal == target, true)
	if not changes.has("hunter_signal"):
		_same(problems, "%s: it is the same Hunter" % label, state.hunter_signal == hunter, true)
	_same(problems, "%s: made exactly the draws" % label, rng.state == by_hand.state, true)
	return returned


## Tries an action that must be refused: nothing changes but for the one line, if the
## spec has one, and no turn follows.
func _refused(problems: Array, label: String, state: GameState, action: Callable, line := "",
		outcome := &"PLAYER_ACTS") -> void:
	var rng := _rng(5)
	var rolls := rng.state
	var before := state.snapshot()
	var objects := [state.current_signal, state.hunter_signal, state.active_event]
	var returned: StringName = action.call(state, rng)
	Turn.after_action(state, returned, rng)
	_note(state)
	_same(problems, "%s: outcome" % label, returned, outcome)
	_compare(problems, label, state, before, {}, [] if line == "" else [line])
	_same(problems, "%s: rng.state" % label, rng.state, rolls)
	_same(problems, "%s: the same objects" % label,
			[state.current_signal, state.hunter_signal, state.active_event] == objects, true)


## Starts the turn that the outcome asks for.
func _follow(state: GameState, outcome: StringName, rng: RandomNumberGenerator) -> void:
	Turn.after_action(state, outcome, rng)
	_note(state)


## Sets up a state, in which an action may already have been resolved, and starts the
## next turn, with each seed until the turn is as wanted. Returns {"state", "rng",
## "old"}, "old" being what was on the scope before, or {} if no seed fits.
func _find_turn(set_up: Callable, wanted: Callable) -> Dictionary:
	for candidate in range(1, SEED_LIMIT + 1):
		var state: GameState = set_up.call()
		var old := state.current_signal
		var rng := _rng(candidate)
		Turn.after_action(state, &"NEXT_TURN", rng)
		if wanted.call(state):
			_note(state)
			return {"state": state, "rng": rng, "old": old}
	return {}


## Checks internal stability after a turn with the secret police active, whose decay
## takes 0 or 1 from what it was before.
func _decayed(problems: Array, label: String, state: GameState, before: int) -> void:
	if not state.internal_stability in [before, before - 1]:
		_problem(problems, "%s: internal_stability is %d, expected %d or %d" \
				% [label, state.internal_stability, before, before - 1])


## Checks that the game was lost by detection on the turn, word for word.
func _detected(problems: Array, label: String, state: GameState, turn: int) -> void:
	_fields(problems, label, state, {
		"game_over": true, "ending": &"DETECTED", "ending_title": "Detected",
		"ending_body": DETECTED_BODY, "ending_victory": false, "detection": 100, "turn": turn,
		"failure_choice_pending": false,
	})
	_same(problems, "%s: last entry" % label, state.log_entries.back(),
			{"turn": turn, "message": DISASTER})


func _report(problems: Array) -> String:
	return "; ".join(problems)


# --- Steps shared by several tests ---

## A probe on "Hostile" that succeeds (HIT).
func _probe_hostile(problems: Array, state: GameState) -> void:
	var states := state.recon_states.duplicate()
	states[PROBE] = &"SUCCEEDED"
	_resolve(problems, "probe", state, _use(PROBE), [GOOD_HIT], &"PLAYER_ACTS",
			{"resources": state.resources - 60, "recon_states": states, "archive": _catalogued(state)},
			[CONFIRM])


## The same for the spy, which suppresses the target.
func _spy_hostile(problems: Array, state: GameState) -> void:
	var states := state.recon_states.duplicate()
	states[SPY] = &"SUCCEEDED"
	_resolve(problems, "spy", state, _use(SPY), [GOOD_HIT], &"PLAYER_ACTS", {
		"resources": state.resources - 102, "recon_states": states, "archive": _catalogued(state),
	}, [CONFIRM, TRAITS])
	_same(problems, "suppressed after the spy", _is_suppressed(state), true)


func _is_suppressed(state: GameState) -> bool:
	return Reconnaissance.is_suppressed(state, state.current_signal)


## The list of struck worlds once a strike has hit what is on the scope, a civilization at
## distance 50 that is no known world. Its reading has no error.
func _struck(state: GameState) -> Array:
	return state.struck_worlds + [
		{"bearing": state.current_signal.bearing(), "distance": 50, "turn": state.turn},
	]


## The traces once a strike has hit what is on the scope and has left one.
func _traced(state: GameState) -> Array:
	return state.sector_traces + [{"sector": state.current_signal.sector(), "turn": state.turn}]


## A Relativistic Strike that destroys "Hostile". It makes no detection roll if a spy has
## suppressed the target.
func _destroy_hostile(problems: Array, state: GameState, suppressed := false) -> StringName:
	return _resolve(problems, "strike", state, _strike(RELATIVISTIC), ([] if suppressed else [QUIET]) + [
		{"randi": [1, 100], "in": [1, 90]},
		{"randi": [28, 50], "in": [28, 28]},
	], &"NEXT_TURN", {
		"resources": state.resources - 80 + 28,
		"threats_remaining": state.threats_remaining - 1,
		"confirmed_strikes": state.confirmed_strikes + 1, "archive": _catalogued(state),
		"struck_worlds": _struck(state),
		"sector_traces": state.sector_traces if suppressed else _traced(state),
	}, [SALVAGED, NEUTRALIZED])


## A Relativistic Strike that misses a threat. The draws end with the hit roll.
func _miss(problems: Array, state: GameState, draws: Array, cost := 80.0) -> void:
	_resolve(problems, "miss", state, _strike(RELATIVISTIC), draws, &"CHOICE_PENDING", {
		"resources": state.resources - cost, "detection": state.detection + 20,
		"archive": _catalogued(state), "failure_choice_pending": true, "failed_weapon": RELATIVISTIC,
	}, [MISSED, DECISION])


## A strike without upgrades that hits the set Hunter with a roll of 1. Every other
## field must stay: no decoy spent, no salvage, no confirmed strike, no change of the
## threats or of internal stability.
func _hit_hunter(problems: Array, state: GameState, weapon: StringName) -> StringName:
	var changes := {
		"resources": state.resources - (80 if weapon == RELATIVISTIC else 400),
		"detection": minf(state.detection + 30, 100.0), "archive": _catalogued(state),
	}.merged(NO_HUNTER)
	var draws := [_roll(1)]
	var lines := [DESTROYED]
	if weapon == DIMENSIONAL:
		changes["universe_stability"] = state.universe_stability - 10
		draws.push_front(TEN_DAMAGE)
		lines.push_front(DAMAGED)
	return _resolve(problems, "hit by %s" % weapon, state, _strike(weapon), draws, &"NEXT_TURN",
			changes, lines)


## The emergency teleport alone.
func _escape(problems: Array, state: GameState) -> StringName:
	return _resolve(problems, "teleport", state, _teleport, [], &"NEXT_TURN", {
		"resources": state.resources - 250, "teleport_used": true,
		"internal_stability": state.internal_stability - 20,
	}.merged(NO_HUNTER), [TELEPORTED])


# --- Reconnaissance, then the end of the turn (reconnaissance.md) ---

# R T6, the strike. What the probe leaves unchanged is checked by _resolve.
func test_strike_after_a_probe() -> String:
	var problems := []
	for seed_value in range(1, 6):
		var state := _recon_state({
			"current_research": PROBE_LOGISTICS, "research_progress": 1,
			"current_estimate": &"ELEVATED",
		})
		var target := state.current_signal
		_probe_hostile(problems, state)
		_fields(problems, "after the probe", state, {
			"turn": 6, "resources": 790,
			"research_progress": 1, "current_estimate": &"ELEVATED",
		})
		var outcome := _destroy_hostile(problems, state)
		_same(problems, "turn after the strike", state.turn, 6)
		_follow(state, outcome, _rng(seed_value))
		_fields(problems, "next turn", state, {
			"turn": 7, "resources": 745,
			"research_progress": 2, "threats_remaining": 9, "detection": 10,
			"recon_states": UNUSED, "game_over": false,
		})
		_same(problems, "a new signal", state.current_signal != target, true)
	return _report(problems)


# R T6, taking no action. The probe has catalogued the signal, so only the roll for a
# threat is made (archive.md R9).
func test_no_action_after_a_probe() -> String:
	var problems := []
	for case in [[[0.0, 0.35], 11, [NO_ACTION, ESCALATED]], [[0.35, 1.0], 10, [NO_ACTION]]]:
		var state := _recon_state()
		var target := state.current_signal
		_probe_hostile(problems, state)
		var known_world := {
			"number": 1, "signal_data": target.to_dict(), "first_turn": 6, "last_seen_turn": 6,
			"stage": &"EMERGING", "seen_stage": &"EMERGING", "destroyed_turn": 0,
			"read_distance": target.distance,
		}
		var outcome := _resolve(problems, "no action", state, Archive.take_no_action,
				[{"randf": case[0]}], &"NEXT_TURN",
				{"threats_remaining": case[1], "known_worlds": [known_world]}, case[2])
		_follow(state, outcome, _rng(1))
		_fields(problems, "next turn", state, {
			"turn": 7, "resources": 797,
			"threats_remaining": case[1], "detection": 10, "game_over": false,
		})
		_same(problems, "a new signal", state.current_signal != target, true)
	return _report(problems)


func _has_no_intel(problems: Array, label: String, state: GameState) -> void:
	_same(problems, "%s: recon states" % label, state.recon_states, UNUSED)
	_same(problems, "%s: probe block" % label, Reconnaissance.probe_block(state), {})
	_same(problems, "%s: spy block" % label, Reconnaissance.spy_block(state), {})
	_same(problems, "%s: suppressed" % label, _is_suppressed(state), false)


## "Hostile" with the intel of both weapons.
func _known_hostile(problems: Array) -> GameState:
	var state := _recon_state()
	_probe_hostile(problems, state)
	_spy_hostile(problems, state)
	_same(problems, "both blocks are shown", [
		Reconnaissance.probe_block(state).is_empty(), Reconnaissance.spy_block(state).is_empty(),
	], [false, false])
	return state


# R T18, but for the teleport
func test_intel_is_cleared_however_the_turn_ends() -> String:
	var problems := []
	for seed_value in range(1, 6):
		for way in ["no action", "strike", "Wait It Out", "New Game"]:
			var state := _known_hostile(problems)
			var target := state.current_signal
			var rng := _rng(seed_value)
			match way:
				"no action":
					_follow(state, Archive.take_no_action(state, rng), rng)
				"strike":
					_follow(state, _destroy_hostile(problems, state, true), rng)
				"Wait It Out":
					_miss(problems, state, [BAD_HIT])
					_same(problems, "the probe block stays while the choice is pending",
							Reconnaissance.probe_block(state).is_empty(), false)
					_same(problems, "the spy block stays while the choice is pending",
							Reconnaissance.spy_block(state).is_empty(), false)
					_follow(state, Strikes.choose_after_failure(state, WAIT, rng), rng)
				"New Game":
					Turn.new_game(state, rng)
					_note(state)
			_same(problems, "%s: turn" % way, state.turn, 1 if way == "New Game" else 7)
			_same(problems, "%s: a new signal" % way,
					state.current_signal != null and state.current_signal != target, true)
			_has_no_intel(problems, way, state)
	return _report(problems)


# R T18, the teleport. In play there is never intel to clear with it, as it needs a
# Hunter and nothing is learned from one. So both weapons are used on the Hunter, and
# then the same is done with both states set to SUCCEEDED directly.
func test_intel_is_cleared_by_the_teleport() -> String:
	var problems := []
	for set_directly in [false, true]:
		for seed_value in range(1, ANY_SEEDS + 1):
			var state := _security_state()
			var hunter := state.current_signal
			for weapon in [PROBE, SPY]:
				_follow(state, Reconnaissance.use(state, weapon, _rng(1)), _rng(1))
			_same(problems, "states after both uses", state.recon_states, {PROBE: &"FAILED", SPY: &"FAILED"})
			if set_directly:
				state.recon_states = {PROBE: &"SUCCEEDED", SPY: &"SUCCEEDED"}
			_follow(state, _escape(problems, state), _rng(seed_value))
			_same(problems, "turn", state.turn, 7)
			_same(problems, "a new signal", state.current_signal != hunter, true)
			_has_no_intel(problems, "teleport", state)
	return _report(problems)


# R T19, with a real missed strike
func test_intel_stays_through_a_missed_strike() -> String:
	var problems := []
	var state := _recon_state()
	_probe_hostile(problems, state)
	_same(problems, "block after the probe", Reconnaissance.probe_block(state), PROBE_INTEL)
	_resolve(problems, "retrieval team", state,
			func(on, rng): return InternalSecurity.deploy_retrieval_team(on, rng),
			[{"randf": [0.6, 1.0]}], &"PLAYER_ACTS", {"resources": 740}, [FOUND_NOTHING])
	_same(problems, "block after the retrieval team", Reconnaissance.probe_block(state), PROBE_INTEL)
	Research.queue_research(state, PROBE_LOGISTICS)
	_note(state)
	_same(problems, "research in progress", state.current_research, PROBE_LOGISTICS)
	_same(problems, "block after the research", Reconnaissance.probe_block(state), PROBE_INTEL)
	_refused(problems, "second probe", state, _use(PROBE), RECON_USED)
	_same(problems, "block after the refusal", Reconnaissance.probe_block(state), PROBE_INTEL)
	_miss(problems, state, [QUIET, BAD_HIT])
	_fields(problems, "after the miss", state, {
		"turn": 6, "resources": 575, "detection": 30, "failure_choice_pending": true,
	})
	_same(problems, "block after the miss", Reconnaissance.probe_block(state), PROBE_INTEL)
	return _report(problems)


# R T22, into the next turn
func test_a_hunter_can_be_probed_again_on_its_next_turn() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _recon_state({"detection": 60.0, "decoys": 1})
		var hunter := _hunter()
		_set_hunter(state, hunter, 5)
		_resolve(problems, "probe", state, _use(PROBE), [], &"PLAYER_ACTS", {
			"resources": 790, "recon_states": {PROBE: &"FAILED", SPY: &"UNUSED"},
			"archive": {[&"NEUTRAL", &"GAS_GIANT", &"SIMPLE"]: true},
		}, [FROM_HUNTER[PROBE]])
		_resolve(problems, "spy", state, _use(SPY), [], &"PLAYER_ACTS", {
			"resources": 688, "recon_states": {PROBE: &"FAILED", SPY: &"FAILED"},
		}, [FROM_HUNTER[SPY]])
		_refused(problems, "second probe", state, _use(PROBE), RECON_USED)
		var rng := _rng(seed_value)
		_follow(state, Archive.take_no_action(state, rng), rng)
		_same(problems, "last line of turn 6", _lines(state, 6).back(), CANNOT_IGNORE)
		_fields(problems, "next turn", state, {
			"turn": 7, "resources": 695, "detection": 60, "decoys": 1, "hunter_active": true,
			"hunter_turns_remaining": 4,
		})
		_same(problems, "the same Hunter", [state.current_signal, state.hunter_signal] == [hunter, hunter], true)
		_has_no_intel(problems, "next turn", state)
		_same(problems, "a probe on the next turn", Reconnaissance.use_refusal(state, PROBE), &"")
	return _report(problems)


# R T24, into the next turn. Detection is set directly to 100: neither weapon can take it
# there, and after a missed strike, which can, both weapons are refused.
func test_reconnaissance_at_detection_100_ends_the_game_on_the_next_turn() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		for use in ["probe hits", "probe misses", "spy hits", "spy misses"]:
			var state := _recon_state({"detection": 100.0})
			match use:
				"probe hits":
					_probe_hostile(problems, state)
				"spy hits":
					_spy_hostile(problems, state)
				_:
					var weapon := PROBE if use == "probe misses" else SPY
					var states := UNUSED.duplicate()
					states[weapon] = &"FAILED"
					_resolve(problems, use, state, _use(weapon), [{"randi": [1, 100], "in": [86, 100]}],
							&"PLAYER_ACTS", {
						"resources": 790 if weapon == PROBE else 748, "archive": _catalogued(state),
						"recon_states": states,
					}, [PROBE_FAILURE if weapon == PROBE else RECON_FAILURE])
			_fields(problems, use, state, {"detection": 100, "game_over": false, "turn": 6})
			var rng := _rng(seed_value)
			_follow(state, Archive.take_no_action(state, rng), rng)
			_detected(problems, "%s, then no action" % use, state, 7)
	return _report(problems)


# --- Suppression, from a spy to the next signal ---

# R T43. For the teleport the spy's state is set directly, as in play a spy never succeeds
# while a Hunter is active.
func test_suppression_ends_with_the_signal() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		for way in ["no action", "New Game", "teleport"]:
			var state := _security_state() if way == "teleport" else _recon_state()
			var rng := _rng(seed_value)
			if way == "teleport":
				state.recon_states[SPY] = &"SUCCEEDED"
				_follow(state, _escape(problems, state), rng)
			else:
				_spy_hostile(problems, state)
				if way == "no action":
					_follow(state, Archive.take_no_action(state, rng), rng)
				else:
					Turn.new_game(state, rng)
					_note(state)
			_same(problems, "%s: turn" % way, state.turn, 1 if way == "New Game" else 7)
			_has_no_intel(problems, way, state)
	return _report(problems)


# R T44
func test_suppression_lasts_while_the_signal_stays() -> String:
	var problems := []
	var state := _recon_state()
	var still := func(after: String) -> void:
		_same(problems, "suppressed after %s" % after, _is_suppressed(state), true)
		_same(problems, "spy block after %s" % after, Reconnaissance.spy_block(state), SPY_INTEL)
	_spy_hostile(problems, state)
	still.call("the spy")
	_probe_hostile(problems, state)
	still.call("the probe")
	_refused(problems, "second spy", state, _use(SPY), RECON_USED_SPY)
	still.call("the second spy")
	_resolve(problems, "retrieval team", state,
			func(on, rng): return InternalSecurity.deploy_retrieval_team(on, rng),
			[{"randf": [0.6, 1.0]}], &"PLAYER_ACTS",
			{"resources": 638}, [FOUND_NOTHING])
	still.call("the retrieval team")
	Research.queue_research(state, PROBE_LOGISTICS)
	_note(state)
	_same(problems, "research in progress", state.current_research, PROBE_LOGISTICS)
	still.call("the research")
	_resolve(problems, "wrong answer", state,
			func(on, _rng_unused): return Analyzer.submit_answer(on, &"SIMPLE"), [], &"PLAYER_ACTS",
			{"detection": 20, "analyzer_attempts_left": 1}, [MISMATCH])
	still.call("the wrong answer")
	_miss(problems, state, [BAD_HIT])
	still.call("the miss")
	state.resources = 0.0
	_refused(problems, "emergency collapse", state, _after_miss(EMERGENCY), INSUFFICIENT, &"CHOICE_PENDING")
	still.call("the refused collapse")
	return _report(problems)


# W T76
func test_a_strike_on_the_next_signal_adds_detection_again() -> String:
	var problems := []
	for seed_value in range(1, 6):
		for way in ["no action", "New Game", "teleport"]:
			var state := _recon_state()
			var rng := _rng(seed_value)
			match way:
				"no action":
					_spy_hostile(problems, state)
					_follow(state, Archive.take_no_action(state, rng), rng)
				"New Game":
					_spy_hostile(problems, state)
					Turn.new_game(state, rng)
				"teleport":
					state = _security_state({"failure_choice_pending": true, "failed_weapon": RELATIVISTIC})
					state.recon_states[SPY] = &"SUCCEEDED"
					_follow(state, _escape(problems, state), rng)
			var target := _target("hostile")
			target.is_powerful = true
			_with(state, {"current_signal": target, "active_event": null, "resources": 850.0,
					"detection": 10.0}.merged(NO_HUNTER))
			var hit := {
				"detection": 40, "threats_remaining": state.threats_remaining - 1,
				"confirmed_strikes": state.confirmed_strikes + 1, "archive": _catalogued(state),
				"struck_worlds": _struck(state), "sector_traces": _traced(state),
			}
			if way == "teleport":
				_resolve(problems, way, state, _after_miss(EMERGENCY), [
					TEN_DAMAGE, {"randi": [1, 100], "in": [1, 70]}, {"randi": [45, 75], "in": [45, 45]},
				], &"NEXT_TURN", hit.merged({"resources": 495,
					"universe_stability": state.universe_stability - 10}).merged(NOT_PENDING),
						[AUTHORIZED, DAMAGED, COLLAPSE_SALVAGED, COLLAPSE_NEUTRALIZED])
			else:
				_resolve(problems, way, state, _strike(RELATIVISTIC), [
					{"randi": [1, 100], "in": [1, 60]}, {"randi": [28, 50], "in": [28, 28]},
				], &"NEXT_TURN", hit.merged({"resources": 798}), [SALVAGED, NEUTRALIZED])
	return _report(problems)


# --- Hunters and a real next turn (hunters.md) ---

## A turn on which a spy probe and a Hunter both arrive, or {}.
func _spy_probe_and_hunter() -> Dictionary:
	return _find_turn(_free_state, func(state: GameState) -> bool:
		return state.hunter_active and state.active_event != null \
				and state.active_event.anomaly_type == &"SPY_PROBE")


# H T11
func test_actions_on_the_hunter_wait_for_the_anomalys_choice() -> String:
	var found := _spy_probe_and_hunter()
	if found.is_empty():
		return "no seed found"
	var problems := []
	var state: GameState = found["state"]
	_same(problems, "the Hunter is on the scope", state.current_signal == state.hunter_signal, true)
	_same(problems, "lines", _lines(state, 13), [ANOMALY_LINES[&"SPY_PROBE"], WARNING])
	for weapon in STRIKES:
		_refused(problems, weapon, state, _strike(weapon))
	for weapon in [PROBE, SPY]:
		_refused(problems, weapon, state, _use(weapon))
	_refused(problems, "no action", state, Archive.take_no_action)
	_fields(problems, "after the refusals", state, {
		"turn": 13, "resources": 5007, "detection": 60, "archive": {}, "hunter_turns_remaining": 10,
	})
	return _report(problems)


# H T12, with the strike
func test_the_hunter_can_be_struck_after_the_anomalys_choice() -> String:
	var problems := []
	for weapon in STRIKES:
		var found := _spy_probe_and_hunter()
		if found.is_empty():
			return "no seed found"
		var state: GameState = found["state"]
		var hunter := state.hunter_signal
		var outcome := _resolve(problems, "Attack", state, _answer(&"ATTACK"), [], &"NEXT_TURN",
				{"detection": 75, "active_event": null}, [PROBE_ATTACKED])
		_follow(state, outcome, found["rng"])
		_fields(problems, "next turn", state, {
			"turn": 14, "detection": 75, "resources": 5014, "hunter_active": true,
			"hunter_turns_remaining": 9, "active_event": null, "current_estimate": &"HUNTER",
			"game_over": false,
		})
		_same(problems, "the same Hunter", [state.current_signal, state.hunter_signal] == [hunter, hunter], true)
		_same(problems, "the estimate's words", Ids.ESTIMATE_NAMES[state.current_estimate],
				"anomalous — priority track")
		_same(problems, "choices", Anomalies.offered_choices(state), [])
		_same(problems, "%s refused" % weapon, Strikes.strike_refusal(state, weapon), &"")
		var cost: float = (40.0 if weapon == RELATIVISTIC else 200.0) * (1.0 + hunter.distance / 50.0)
		var struck := Strikes.strike(state, weapon, found["rng"])
		_note(state)
		_same(problems, "%s carried out" % weapon, struck in [&"NEXT_TURN", &"CHOICE_PENDING"], true)
		_same(problems, "resources after %s" % weapon, state.resources, 5014.0 - cost)
	return _report(problems)


# H T21, and T22 with a Hunter that is a civilization
func test_a_destroyed_hunter_is_replaced_by_a_new_signal() -> String:
	var problems := []
	for is_civilization in [false, true]:
		for weapon in STRIKES:
			var found := _find_turn(func() -> GameState:
				var state := _hunted_state({"internal_stability": 80}, [], is_civilization)
				_hit_hunter(problems, state, weapon)
				return state, func(state: GameState) -> bool: return not state.hunter_active)
			if found.is_empty():
				return "no seed found for %s" % weapon
			var state: GameState = found["state"]
			_fields(problems, "after %s" % weapon, state, {
				"turn": 13, "resources": 4927 if weapon == RELATIVISTIC else 4607, "detection": 90,
				"threats_remaining": 10,
				"confirmed_strikes": 0, "hunter_signal": null, "game_over": false,
			})
			_decayed(problems, "after %s" % weapon, state, 80)
			_same(problems, "a new signal", state.current_signal != found["old"], true)
			_same(problems, "a Hunter is on the scope", state.current_signal.is_hunter, false)
	return _report(problems)


# H T23
func test_a_hit_destroys_a_hunter_although_there_is_a_decoy() -> String:
	var problems := []
	for weapon in STRIKES:
		var found := _find_turn(func() -> GameState:
			var state := _hunted_state({"decoys": 1})
			_hit_hunter(problems, state, weapon)
			_fields(problems, "after %s" % weapon, state, {
				"turn": 12, "decoys": 1, "detection": 90, "hunter_active": false,
				"threats_remaining": 10, "confirmed_strikes": 0,
			})
			return state, func(state: GameState) -> bool: return not state.hunter_active)
		if found.is_empty():
			return "no seed found for %s" % weapon
		var state: GameState = found["state"]
		_fields(problems, "the turn after %s" % weapon, state, {
			"turn": 13, "decoys": 1, "detection": 90, "hunter_signal": null, "threats_remaining": 10,
			"confirmed_strikes": 0, "resources": 4927 if weapon == RELATIVISTIC else 4607,
			"game_over": false,
		})
		_same(problems, "something new is on the scope", state.current_signal != found["old"], true)
		_same(problems, "a Hunter is on the scope", state.current_signal.is_hunter, false)
		_same(problems, "the decoy's line", _lines(state, 13).has(DECOY_LOST), false)
	return _report(problems)


# H T26, and T27 after it
func test_waiting_after_missing_a_hunter_costs_one_turn() -> String:
	var problems := []
	for case in [[THREAT_ADDED, 11, [HOLD_FIRE, MATRIX]], [NO_THREAT_ADDED, 10, [HOLD_FIRE]]]:
		var state := _hunted_state({"decoys": 1})
		var hunter := state.hunter_signal
		_miss(problems, state, [_roll(41)])
		_fields(problems, "after the miss", state, {
			"turn": 12, "detection": 80, "decoys": 1, "hunter_turns_remaining": 5,
			"failure_choice_pending": true,
		})
		_same(problems, "the pending title", ReadoutFormat.panel_title(state.failure_choice_pending,
				state.hunter_active, state.hunter_turns_remaining)["text"],
				"HUNTER — OPERATION FAILED — CHOOSE")
		var outcome := _resolve(problems, "Wait It Out", state, _after_miss(WAIT), [case[0]], &"NEXT_TURN",
				{"detection": 92, "threats_remaining": case[1]}.merged(NOT_PENDING), case[2])
		var rng := _rng(1)
		var second := _rng(1)
		var fall := second.randi_range(0, 1)
		_follow(state, outcome, rng)
		_same(problems, "the turn rolls only for the decay", rng.state == second.state, true)
		_same(problems, "internal stability", state.internal_stability, 100 - fall)
		_fields(problems, "next turn", state, {
			"turn": 13, "detection": 92, "threats_remaining": case[1], "decoys": 1,
			"hunter_active": true, "hunter_turns_remaining": 4, "failure_choice_pending": false,
			"game_over": false,
		})
		_same(problems, "the same Hunter", [state.current_signal, state.hunter_signal] == [hunter, hunter], true)
	return _report(problems)


# H T49. A decoy is a way out after a miss.
func test_waiting_a_hunter_out_after_a_miss() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _hunted_state({"hunter_turns_remaining": 2, "decoys": 1})
		_miss(problems, state, [_roll(41)])
		var rng := _rng(seed_value)
		_follow(state, Strikes.choose_after_failure(state, WAIT, rng), rng)
		_fields(problems, "after Wait It Out", state, {
			"turn": 13, "hunter_active": true, "hunter_turns_remaining": 1, "decoys": 1, "detection": 92,
		})
		_follow(state, Archive.take_no_action(state, rng), rng)
		_fields(problems, "at the end", state, {
			"turn": 14, "decoys": 0, "detection": 92, "game_over": false,
		})
		_same(problems, "first line of turn 14", _lines(state, 14).front(), DECOY_LOST)
		_same(problems, "out of time", _lines(state, 14).has(OUT_OF_TIME), false)

		# Edge case 2: with neither a decoy nor the teleport, the same way is lost.
		var lost := _hunted_state({"hunter_turns_remaining": 2})
		_miss(problems, lost, [_roll(41)])
		rng = _rng(seed_value)
		_follow(lost, Strikes.choose_after_failure(lost, WAIT, rng), rng)
		_follow(lost, Archive.take_no_action(lost, rng), rng)
		_same(problems, "no decoy: first line of turn 14", _lines(lost, 14).front(), OUT_OF_TIME)
		_detected(problems, "no decoy", lost, 14)
	return _report(problems)


# H T29
func test_a_missed_emergency_collapse_costs_one_turn() -> String:
	var problems := []
	for decoys in [0, 1]:
		var state := _hunted_state({"decoys": decoys, "detection": 30.0})
		var hunter := state.hunter_signal
		_miss(problems, state, [_roll(41)])
		var outcome := _resolve(problems, "emergency collapse", state, _after_miss(EMERGENCY),
				[TEN_DAMAGE, _roll(86)], &"NEXT_TURN", {
			"resources": 4520, "universe_stability": 90, "detection": 75, "threats_remaining": 11,
		}.merged(NOT_PENDING), [AUTHORIZED, DAMAGED, COLLAPSE_FAILED])
		_follow(state, outcome, _rng(1))
		_fields(problems, "next turn", state, {
			"turn": 13, "detection": 75, "threats_remaining": 11, "decoys": decoys,
			"hunter_active": true, "hunter_turns_remaining": 4, "game_over": false,
		})
		_same(problems, "the same Hunter", [state.current_signal, state.hunter_signal] == [hunter, hunter], true)
	return _report(problems)


# H T34
func test_another_hunter_can_come_on_the_very_next_turn() -> String:
	var problems := []
	for way in ["strike", "teleport"]:
		var found := _find_turn(func() -> GameState:
			var state := _hunted_state({}, [TELEPORT_UPGRADE])
			if way == "strike":
				_hit_hunter(problems, state, RELATIVISTIC)
			else:
				_escape(problems, state)
			return state, func(state: GameState) -> bool: return state.hunter_active)
		if found.is_empty():
			return "no seed found after the %s" % way
		var state: GameState = found["state"]
		_fields(problems, "after the %s" % way, state, {"turn": 13, "hunter_turns_remaining": 10})
		_same(problems, "a different Hunter", state.hunter_signal != found["old"], true)
		_same(problems, "it is on the scope", state.current_signal == state.hunter_signal, true)
		_same(problems, "last line", _lines(state, 13).back(), WARNING)
	return _report(problems)


# H T36
func test_a_hit_on_a_hunter_can_still_lose_the_game() -> String:
	var problems := []
	for weapon in STRIKES:
		for seed_value in range(1, ANY_SEEDS + 1):
			var survives := _hunted_state({"detection": 69.0})
			_follow(survives, _hit_hunter(problems, survives, weapon), _rng(seed_value))
			_fields(problems, "from 69", survives, {"turn": 13, "detection": 99, "game_over": false})
			var loses := _hunted_state({"detection": 70.0})
			var outcome := _hit_hunter(problems, loses, weapon)
			_fields(problems, "from 70", loses, {"detection": 100, "game_over": false})
			_follow(loses, outcome, _rng(seed_value))
			_detected(problems, "from 70", loses, 13)
	return _report(problems)


## The start of H T37, after the miss.
func _missed_with_upgrades(problems: Array) -> GameState:
	var state := _hunted_state({"detection": 55.0}, STRIKE_UPGRADES)
	_miss(problems, state, [_roll(58)], 65.6)
	_fields(problems, "after the miss", state, {"detection": 75, "resources": 4934.4, "turn": 12})
	return state


# H T37
func test_after_one_miss_on_a_hunter_every_way_ends_in_detection() -> String:
	var problems := []
	var collapse := {"resources": 4534.4, "universe_stability": 90, "detection": 100}
	for seed_value in range(1, ANY_SEEDS + 1):
		var a := _missed_with_upgrades(problems)
		var outcome := _resolve(problems, "(a) collapse", a, _after_miss(EMERGENCY),
				[TEN_DAMAGE, _roll(85)], &"NEXT_TURN",
				collapse.merged(NOT_PENDING).merged(NO_HUNTER), [AUTHORIZED, DAMAGED, DESTROYED])
		_follow(a, outcome, _rng(seed_value))
		_detected(problems, "(a)", a, 13)

		var c := _missed_with_upgrades(problems)
		var hunter := c.hunter_signal
		outcome = _resolve(problems, "(c) Wait It Out", c, _after_miss(WAIT), [NO_THREAT_ADDED],
				&"NEXT_TURN", {"detection": 87}.merged(NOT_PENDING), [HOLD_FIRE])
		_follow(c, outcome, _rng(seed_value))
		_fields(problems, "(c) next turn", c, {
			"turn": 13, "detection": 87, "hunter_turns_remaining": 4, "game_over": false,
		})
		_same(problems, "(c) the same Hunter", c.current_signal == hunter, true)
		outcome = _resolve(problems, "(c) hit", c, _strike(RELATIVISTIC), [_roll(57)], &"NEXT_TURN",
				{"resources": 4875.8, "detection": 100}.merged(NO_HUNTER), [DESTROYED])
		_follow(c, outcome, _rng(seed_value))
		_detected(problems, "(c)", c, 14)

	# The check made by the choice itself ends this one, so no turn starts.
	var b := _missed_with_upgrades(problems)
	var over := {
		"threats_remaining": 11, "game_over": true, "ending": &"DETECTED", "ending_title": "Detected",
		"ending_body": DETECTED_BODY,
	}
	var last := _resolve(problems, "(b) collapse", b, _after_miss(EMERGENCY), [TEN_DAMAGE, _roll(86)],
			&"GAME_OVER", collapse.merged(NOT_PENDING).merged(over),
			[AUTHORIZED, DAMAGED, COLLAPSE_FAILED, DISASTER])
	_follow(b, last, _rng(1))
	_detected(problems, "(b)", b, 12)
	return _report(problems)


# H T39. A hit on the last turn is in time, with and without a decoy.
func test_the_last_turn_against_a_hunter() -> String:
	var problems := []
	for weapon in STRIKES:
		for decoys in [0, 1]:
			for seed_value in range(1, ANY_SEEDS + 1):
				var label := "%s, %d decoys" % [weapon, decoys]
				var state := _hunted_state({"hunter_turns_remaining": 1, "decoys": decoys})
				_follow(state, _hit_hunter(problems, state, weapon), _rng(seed_value))
				_fields(problems, label, state, {
					"turn": 13, "detection": 90, "game_over": false, "decoys": decoys,
				})
				for line in [OUT_OF_TIME, DECOY_LOST]:
					_same(problems, "%s: '%s'" % [label, line], _lines(state, 13).has(line), false)
	return _report(problems)


# --- The teleport, a pending choice and a second Hunter (internal_security.md) ---

# S T25. The emergency teleport works once.
func test_the_emergency_teleport_works_once() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _security_state()
		var first := state.hunter_signal
		_follow(state, _escape(problems, state), _rng(seed_value))
		_fields(problems, "after the first", state, {
			"turn": 7, "resources": 607, "detection": 11,
			"teleport_used": true, "hunter_active": false,
		})
		_decayed(problems, "after the first", state, 60)
		var stability := state.internal_stability
		_same(problems, "the first Hunter is gone", state.current_signal != first, true)

		state.active_event = null
		state.resources = 850.0
		_set_hunter(state, _hunter(), 5)
		_refused(problems, "with a second Hunter", state, _teleport, TELEPORT_REFUSED)
		_fields(problems, "with a second Hunter", state, {
			"turn": 7, "resources": 850, "internal_stability": stability, "hunter_active": true,
			"hunter_turns_remaining": 5,
		})
		_with(state, NO_HUNTER)
		state.current_signal = _target("natural")
		_refused(problems, "without a Hunter", state, _teleport, TELEPORT_REFUSED)
	return _report(problems)


## The HUNTER state at stability 100 after a missed strike and then the teleport. The
## miss raises detection and costs resources, so the values the tests start from are
## set after it.
func _teleported_while_pending(problems: Array, detection: float, resources: float) -> GameState:
	var state := _security_state({"internal_stability": 100})
	_miss(problems, state, [_roll(41)])
	state.detection = detection
	state.resources = resources
	_escape(problems, state)
	return state


## What holds after the turn in S T33 to T35 and T40.
func _still_pending(problems: Array, label: String, state: GameState, detection: float,
		resources: float) -> void:
	_fields(problems, label, state, {
		"turn": 7, "detection": detection, "resources": resources,
		"failure_choice_pending": true, "failed_weapon": RELATIVISTIC, "teleport_used": true,
		"game_over": false,
	})
	_decayed(problems, label, state, 80)


# S T33
func test_the_choice_after_a_miss_outlives_the_teleport() -> String:
	var problems := []
	var found := _find_turn(_teleported_while_pending.bind(problems, 10.0, 850.0),
			func(state: GameState) -> bool:
				return state.active_event == null and not state.current_signal.is_civilization)
	if found.is_empty():
		return "no seed found"
	var state: GameState = found["state"]
	var target := state.current_signal
	_still_pending(problems, "after the teleport", state, 10, 607)
	_same(problems, "the new signal is no Hunter", target != found["old"] and not target.is_hunter, true)
	for weapon in STRIKES:
		_refused(problems, weapon, state, _strike(weapon))
	for weapon in [PROBE, SPY]:
		_refused(problems, weapon, state, _use(weapon))
	_refused(problems, "no action", state, Archive.take_no_action)
	_resolve(problems, "scramblers", state,
			func(on, _rng_unused): return InternalSecurity.upgrade_scramblers(on), [], &"PLAYER_ACTS",
			{"resources": 532, "scrambler_level": 1}, [SCRAMBLED])
	var outcome := _resolve(problems, "Wait It Out", state, _after_miss(WAIT), [], &"NEXT_TURN",
			{"detection": 22}.merged(NOT_PENDING), [HOLD_FIRE])
	_follow(state, outcome, found["rng"])
	_fields(problems, "after Wait It Out", state, {
		"turn": 8, "failure_choice_pending": false, "detection": 22, "resources": 539,
		"threats_remaining": 10, "game_over": false,
	})
	_same(problems, "a new signal", state.current_signal != target, true)
	return _report(problems)


# S T34, with each anomaly
func test_a_pending_choice_comes_before_an_anomalys() -> String:
	var problems := []
	for type: StringName in ANOMALY_CHOICES:
		var found := _find_turn(_teleported_while_pending.bind(problems, 10.0, 850.0),
				func(state: GameState) -> bool:
					return state.active_event != null and state.active_event.anomaly_type == type)
		if found.is_empty():
			return "no seed found for %s" % type
		var state: GameState = found["state"]
		var anomaly := state.active_event
		_still_pending(problems, type, state, 10, 607)
		_same(problems, "%s is on the scope" % type, state.current_signal == anomaly, true)
		state.resources = 1000000.0
		state.internal_stability = 80  # So that the next turn has no penalty.
		for choice in ANOMALY_CHOICES[type]:
			_refused(problems, "%s: %s" % [type, choice], state, _answer(choice))
		_refused(problems, "%s: collapse" % type, state, _after_miss(EMERGENCY), INSUFFICIENT,
				&"CHOICE_PENDING")
		var outcome := _resolve(problems, "%s: Wait It Out" % type, state, _after_miss(WAIT), [],
				&"NEXT_TURN", {"detection": 22}.merged(NOT_PENDING), [HOLD_FIRE])
		_follow(state, outcome, found["rng"])
		_fields(problems, "%s: next turn" % type, state, {
			"turn": 8, "threats_remaining": 10, "detection": 22, "resources": 1000007,
			"failure_choice_pending": false,
		})
		_same(problems, "%s is gone" % type,
				state.active_event != anomaly and state.current_signal != anomaly, true)
	return _report(problems)


# S T35
func test_a_pending_choice_passes_to_a_new_hunter() -> String:
	var problems := []
	var found := _find_turn(_teleported_while_pending.bind(problems, 60.0, 850.0),
			func(state: GameState) -> bool: return state.hunter_active and state.active_event == null)
	if found.is_empty():
		return "no seed found"
	var state: GameState = found["state"]
	_still_pending(problems, "after the teleport", state, 60, 607)
	_same(problems, "a new Hunter", state.hunter_signal != found["old"], true)
	_same(problems, "it is on the scope", state.current_signal == state.hunter_signal, true)
	_same(problems, "its countdown", state.hunter_turns_remaining, 10)
	return _report(problems)


## The state of S T40: a pending choice, an anomaly and a new Hunter, or {}.
func _choice_anomaly_and_hunter(problems: Array) -> Dictionary:
	return _find_turn(_teleported_while_pending.bind(problems, 60.0, 5000.0),
			func(state: GameState) -> bool: return state.hunter_active and state.active_event != null)


# S T40
func test_a_choice_an_anomaly_and_a_new_hunter_together() -> String:
	var problems := []
	var found := _choice_anomaly_and_hunter(problems)
	if found.is_empty():
		return "no seed found"
	var state: GameState = found["state"]
	var type: StringName = state.active_event.anomaly_type
	_still_pending(problems, "after the teleport", state, 60, 4757)
	_same(problems, "a new Hunter", state.hunter_signal != found["old"], true)
	_same(problems, "it is on the scope", state.current_signal == state.hunter_signal, true)
	_same(problems, "its countdown", state.hunter_turns_remaining, 10)
	_same(problems, "lines of turn 7", _lines(state, 7), [ANOMALY_LINES[type], WARNING])
	for choice in ANOMALY_CHOICES[type]:
		_refused(problems, choice, state, _answer(choice))
	return _report(problems)


# S T41. The lines show that the collapse went to the Hunter and that the anomaly was
# never answered.
func test_a_collapse_with_an_anomaly_and_a_new_hunter() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var found := _choice_anomaly_and_hunter(problems)
		if found.is_empty():
			return "no seed found"
		var state: GameState = found["state"]
		var anomaly := state.active_event
		var hunter := state.hunter_signal
		state.resources = 10.0
		_refused(problems, "with 10 resources", state, _after_miss(EMERGENCY), INSUFFICIENT,
				&"CHOICE_PENDING")
		_fields(problems, "with 10 resources", state, {
			"turn": 7, "resources": 10, "failure_choice_pending": true,
		})
		state.resources = 4757.0
		state.internal_stability = 80  # So that the next turn has no penalty.
		var logged := _lines(state, 7).size()
		var rng := _rng(seed_value)
		var outcome := Strikes.choose_after_failure(state, EMERGENCY, rng)
		_same(problems, "outcome", outcome, &"NEXT_TURN")
		var destroyed := not state.hunter_active
		_follow(state, outcome, rng)
		var damage := 100 - state.universe_stability
		_same(problems, "universe stability fell by 5 to 15", damage >= 5 and damage <= 15, true)
		_same(problems, "lines of the collapse", _lines(state, 7).slice(logged), [
			AUTHORIZED, "Universe stability decreased by %d" % damage,
			DESTROYED if destroyed else COLLAPSE_FAILED,
		])
		_fields(problems, "next turn", state, {
			"turn": 8, "failure_choice_pending": false, "game_over": false,
			"resources": 4757.0 - 200.0 * (1.0 + hunter.distance / 50.0) + 7.0,
			"detection": 90 if destroyed else 85, "threats_remaining": 10 if destroyed else 11,
			"revealed_upgrades": {},
		})
		_same(problems, "the old anomaly is gone",
				state.active_event != anomaly and state.current_signal != anomaly, true)
		_same(problems, "the Hunter stays only after a miss", state.current_signal == hunter, not destroyed)
	return _report(problems)


# S T42
func test_waiting_with_an_anomaly_and_a_new_hunter() -> String:
	var problems := []
	for case in [
		[[THREAT_ADDED], 11],
		[[NO_THREAT_ADDED, {"randf": [0.35, 1.0]}], 10],
	]:
		var found := _choice_anomaly_and_hunter(problems)
		if found.is_empty():
			return "no seed found"
		var state: GameState = found["state"]
		var hunter := state.hunter_signal
		state.internal_stability = 80  # So that the next turn has no penalty.
		var rng: RandomNumberGenerator = Helpers.rng_for(case[0])
		if rng == null:
			return "no seed found for the rolls of Wait It Out"
		_follow(state, Strikes.choose_after_failure(state, WAIT, rng), rng)
		_fields(problems, "threats to %d" % case[1], state, {
			"threats_remaining": case[1], "turn": 8, "detection": 72, "resources": 4764,
			"failure_choice_pending": false, "active_event": null, "hunter_active": true,
			"hunter_turns_remaining": 9, "game_over": false,
		})
		_same(problems, "the same Hunter", [state.current_signal, state.hunter_signal] == [hunter, hunter], true)
	return _report(problems)


# --- The delay of the ending check (turn_and_endings.md) ---

## Resolves the action at detection 100, then starts the turn, with any seed.
func _ends_on_the_next_turn(problems: Array, label: String, set_up: Callable, action: Callable) -> void:
	for seed_value in range(1, ANY_SEEDS + 1):
		var state: GameState = set_up.call()
		state.detection = 100.0
		var outcome: StringName = action.call(state)
		_same(problems, "%s: outcome" % label, outcome, &"NEXT_TURN")
		_fields(problems, "%s, before the turn" % label, state, {
			"game_over": false, "ending": &"", "turn": 12, "detection": 100,
		})
		_follow(state, outcome, _rng(seed_value))
		_detected(problems, label, state, 13)


# E T14, for a strike that hits, on a natural source and on a Hunter
func test_a_hit_at_detection_100_ends_the_game_on_the_next_turn() -> String:
	var problems := []
	for weapon in STRIKES:
		_ends_on_the_next_turn(problems, "%s on a Hunter" % weapon, _hunted_state,
				func(state): return _hit_hunter(problems, state, weapon))
	_ends_on_the_next_turn(problems, "a strike on a natural source", _free_state, func(state):
		return _resolve(problems, "strike", state, _strike(RELATIVISTIC), [QUIET, _roll(1)], &"NEXT_TURN",
				{"resources": 4920, "archive": _catalogued(state), "sector_traces": _traced(state)},
				[NATURAL_SOURCE]))
	_ends_on_the_next_turn(problems, "an emergency collapse", func() -> GameState:
		return _hunted_state({"failure_choice_pending": true, "failed_weapon": RELATIVISTIC}),
		func(state): return _resolve(problems, "collapse", state, _after_miss(EMERGENCY),
				[TEN_DAMAGE, _roll(1)], &"NEXT_TURN", {
			"resources": 4600, "universe_stability": 90, "archive": _catalogued(state),
		}.merged(NOT_PENDING).merged(NO_HUNTER), [AUTHORIZED, DAMAGED, DESTROYED]))
	return _report(problems)


# E T14, for the spy probe attacked
func test_attacking_the_probe_at_detection_100_ends_the_game_on_the_next_turn() -> String:
	var problems := []
	_ends_on_the_next_turn(problems, "Attack", func() -> GameState:
		var state := _free_state()
		var anomaly := Anomalies.create(&"SPY_PROBE", _rng(1))
		state.active_event = anomaly
		state.current_signal = anomaly
		return state,
		func(state): return _resolve(problems, "Attack", state, _answer(&"ATTACK"), [], &"NEXT_TURN",
				{"active_event": null}, [PROBE_ATTACKED]))
	return _report(problems)


# E T14, for the teleport
func test_teleporting_at_detection_100_ends_the_game_on_the_next_turn() -> String:
	var problems := []
	_ends_on_the_next_turn(problems, "teleport", _hunted_state.bind({}, [TELEPORT_UPGRADE]),
			func(state): return _escape(problems, state))
	return _report(problems)


# --- Texts ---

## Must stay last: it reads what the tests above collected.
func test_texts_are_plain() -> String:
	for expected in [
		CONFIRM, RECON_FAILURE, SALVAGED, MISSED, COLLAPSE_FAILED, DESTROYED, DECOY_LOST, TELEPORTED,
		TELEPORT_REFUSED, OUT_OF_TIME, WARNING, DISASTER, DETECTED_BODY, PROBE_INTEL["heading"],
	]:
		if not _texts.has(expected):
			return "never seen: %s" % expected
	for text: String in _texts:
		if text.contains("<") or text.contains("["):
			return "markup in: %s" % text
	return ""
