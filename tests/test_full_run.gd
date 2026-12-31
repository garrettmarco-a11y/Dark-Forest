extends RefCounted
## Plays complete runs with no scene, with the fixed, the sensible and the careful
## policy of hub/specs/turn_and_endings.md R10. T-numbers are those of that spec. Expected titles
## and log lines are literals copied from it.

const Helpers := preload("res://tests/helpers.gd")

const BALANCE_GAMES := 200
const BALANCE_FIRST_SEED := 1
const BALANCE_TURN_LIMIT := 100
const SENSIBLE_TURN_LIMIT := 300
const CAREFUL_TURN_LIMIT := 300
## Left in hand after each payment of the sensible policy's steps.
const SENSIBLE_RESERVE := 200
## The scramblers are raised below this, not at it.
const SENSIBLE_STABILITY := 80
## What the sensible policy researches, in this order.
const SENSIBLE_UPGRADES := [
	[&"RELATIVISTIC_STRIKE", &"PRECISION"],
	[&"RELATIVISTIC_STRIKE", &"LOGISTICS"],
	[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"],
	[&"RELATIVISTIC_STRIKE", &"SILENT"],
	[&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"],
	[&"DIMENSIONAL_COLLAPSE", &"VOID"],
	[&"CORE_SYSTEMS", &"ADVANCED_DECOYS"],
]

const FIXED := &"fixed"
const SENSIBLE := &"sensible"
const CAREFUL := &"careful"
## The turn limit and the heading of each policy, in the order the blocks are printed.
const POLICIES := {
	FIXED: {"limit": BALANCE_TURN_LIMIT, "heading": "balance"},
	SENSIBLE: {"limit": SENSIBLE_TURN_LIMIT, "heading": "balance, sensible policy"},
	CAREFUL: {"limit": CAREFUL_TURN_LIMIT, "heading": "balance, careful policy"},
}

## Title and log line of each ending, in the order the balance block prints them.
const ENDINGS := {
	&"MISSION_COMPLETE": ["Mission Complete", "VICTORY! All imminent threats neutralized."],
	&"DETECTED": ["Detected", "DISASTER! A powerful civilization has detected you!"],
	&"UNIVERSE_COLLAPSE": ["Universe Collapse",
		"UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone."],
	&"FIRST_CONTACT": ["First Contact", "FIRST CONTACT! The probe responds with a message of peace."],
	&"NEW_PATH": ["A New Path", "A NEW PATH... Your teams retrieve the data core."],
}

const NO_ACTION := "No action taken."
const HELD_FIRE := "You hold fire. The signal remains on scope — unresolved."
const EMERGENCY := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const STRIKE_MISSED := "Failure! Relativistic strike did not neutralize the signal."
const HUNTER_DESTROYED := "HUNTER DESTROYED! You are safe... for now."
const SALVAGE := "Salvage from confirmed civilization:"
const PROBE_IGNORED := "You choose to ignore the probe, hoping it is friendly... or blind."
const POLICE := "Secret police established. Internal stability increased."
const SCRAMBLERS := "Signal scramblers upgraded."
const QUEUED := "Queued research: "


# --- The policies (R10) ---

## Makes one action of the policy. Returns whether the game accepted everything it chose.
func _play(policy: StringName, state: GameState, rng: RandomNumberGenerator) -> bool:
	# A pending choice means that this is the turn's second action: the steps are done.
	if policy != FIXED and not state.failure_choice_pending and not _take_sensible_steps(state):
		return false
	return _play_careful(state, rng) if policy == CAREFUL else _play_policy(state, rng)


## The three steps the sensible and the careful policy take once a turn, without the action after them.
## Each reads the state afresh. Returns whether the game accepted every step attempted.
func _take_sensible_steps(state: GameState) -> bool:
	return _step_secret_police(state) and _step_scramblers(state) and _step_research(state)


func _step_secret_police(state: GameState) -> bool:
	if state.secret_police_active \
			or state.resources < Balance.SECRET_POLICE_COST + SENSIBLE_RESERVE:
		return true
	InternalSecurity.establish_secret_police(state)
	return state.secret_police_active


func _step_scramblers(state: GameState) -> bool:
	var level := state.scrambler_level
	if state.internal_stability >= SENSIBLE_STABILITY or level >= Balance.MAX_SCRAMBLER_LEVEL \
			or state.resources < Balance.SCRAMBLER_COST + SENSIBLE_RESERVE:
		return true
	InternalSecurity.upgrade_scramblers(state)
	return state.scrambler_level == level + 1


## Only the first upgrade that is still to be queued counts. If it cannot be queued now,
## a later one is not tried.
func _step_research(state: GameState) -> bool:
	for upgrade in SENSIBLE_UPGRADES:
		if _is_owned_or_queued(state, upgrade):
			continue
		var data := Research.upgrade_data(upgrade)
		if not Research.is_owned(state, [upgrade[0], data["prerequisite"]]) \
				or state.resources < data["price"] + SENSIBLE_RESERVE:
			return true
		Research.queue_research(state, upgrade)
		return _is_owned_or_queued(state, upgrade)
	return true


func _is_owned_or_queued(state: GameState, upgrade: Array) -> bool:
	return Research.is_owned(state, upgrade) or state.current_research == upgrade \
			or state.research_queue.has(upgrade)


## The fixed policy. Makes one action, and starts the next turn if the outcome asks for it. Rolls nothing
## itself. Returns whether the game accepted the action.
func _play_policy(state: GameState, rng: RandomNumberGenerator) -> bool:
	var target: SignalData = state.current_signal
	var was_pending := state.failure_choice_pending
	var outcome: StringName
	if was_pending:
		var can_collapse := state.resources >= WeaponMath.cost(state, Ids.DIMENSIONAL_COLLAPSE, target)
		outcome = Strikes.choose_after_failure(
				state, Ids.EMERGENCY_COLLAPSE if can_collapse else Ids.WAIT_IT_OUT, rng)
	elif state.active_event != null:
		outcome = Anomalies.choose(state, Ids.IGNORE, rng)
	elif (target.is_hunter or _looks_civilized(target)) \
			and state.resources >= WeaponMath.cost(state, Ids.RELATIVISTIC_STRIKE, target):
		outcome = Strikes.strike(state, Ids.RELATIVISTIC_STRIKE, rng)
	else:
		outcome = Archive.take_no_action(state, rng)
	Turn.after_action(state, outcome, rng)
	# A miss makes a choice pending. If one was pending already, it was refused.
	return outcome != Ids.PLAYER_ACTS and not (was_pending and outcome == Ids.CHOICE_PENDING)


## From the readout alone, not from the hidden truth.
func _looks_civilized(target: SignalData) -> bool:
	return target.source == Ids.HABITABLE_PLANET \
			and target.signal_type in [Ids.COMPLEX, Ids.MATHEMATICAL, Ids.BROADCAST]


## The careful policy, without its steps. As _play_policy, but it strikes only what the
## clues on the readout show to be a threat.
func _play_careful(state: GameState, rng: RandomNumberGenerator) -> bool:
	# A pending choice and a waiting anomaly are answered as by the other two.
	if state.failure_choice_pending or state.active_event != null:
		return _play_policy(state, rng)
	var outcome: StringName
	if _careful_strikes(state):
		outcome = Strikes.strike(state, Ids.RELATIVISTIC_STRIKE, rng)
	else:
		outcome = Archive.take_no_action(state, rng)
	Turn.after_action(state, outcome, rng)
	return outcome != Ids.PLAYER_ACTS


func _careful_strikes(state: GameState) -> bool:
	var target: SignalData = state.current_signal
	if state.resources < WeaponMath.cost(state, Ids.RELATIVISTIC_STRIKE, target):
		return false
	if target.is_hunter:
		return true
	# A known world that has returned: only a threat does.
	if target.known_world > 0:
		return true
	return _looks_civilized(target) and _visible_score_is_a_threat(target)


## Asks the game's own rule about a signal that has only what the readout shows of this
## one, with the measured range as its distance.
func _visible_score_is_a_threat(target: SignalData) -> bool:
	var visible := SignalData.new()
	visible.phase = target.phase
	visible.source = target.source
	visible.signal_type = target.signal_type
	visible.is_civilization = true
	visible.distance = maxi(target.distance + target.range_error, 1)
	return Signals.is_threat_for(visible)


# --- Runs ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _new_game(rng: RandomNumberGenerator) -> GameState:
	var state := GameState.new()
	Turn.new_game(state, rng)
	return state


## Plays on until the game is over. Returns "", or why it counts as not ended. No
## policy uses the analyzer, so its fields must be untouched after every action (T60).
func _play_to_end(policy: StringName, state: GameState, rng: RandomNumberGenerator) -> String:
	var limit: int = POLICIES[policy]["limit"]
	while not state.game_over:
		var turn := state.turn
		if not _play(policy, state, rng):
			return "the policy's action was refused on turn %d" % turn
		if state.analyzer_attempts_left != 2 or state.analyzer_verified:
			return "on turn %d the analyzer has %d attempts left, verified %s" % [
				state.turn, state.analyzer_attempts_left, state.analyzer_verified]
		if state.turn > limit:
			return "not over by turn %d" % limit
	return ""


## Reads the whole state several times, and asks which actions are available.
func _read_everything(state: GameState) -> void:
	for i in 3:
		state.snapshot()
	for weapon in Ids.WEAPONS:
		WeaponMath.cost(state, weapon, state.current_signal)
		WeaponMath.effectiveness(state, weapon, state.current_signal)
	for weapon in Strikes.STRIKES:
		Strikes.strike_refusal(state, weapon)
	for weapon in Reconnaissance.WEAPONS:
		Reconnaissance.use_refusal(state, weapon)
	for choice in Ids.FAILURE_CHOICES:
		Strikes.failure_choice_refusal(state, choice)
	Anomalies.offered_choices(state)
	Analyzer.view(state)
	Analyzer.verified_block(state)
	Archive.no_action_refusal(state)
	for upgrade in Balance.UPGRADE_TREE:
		var id := [upgrade["group"], upgrade["id"]]
		Research.upgrade_state(state, id)
		Research.queue_refusal(state, id)
		Research.upgrade_values(state, id)
	InternalSecurity.detection_penalty(state)
	InternalSecurity.scrambler_refusal(state)
	InternalSecurity.secret_police_refusal(state)
	InternalSecurity.retrieval_refusal(state)
	InternalSecurity.decoy_refusal(state)
	InternalSecurity.teleport_refusal(state)


# --- Each line of the fixed policy ---

func _signal(source: StringName, type: StringName) -> SignalData:
	var result := SignalData.new()
	result.phase = &"RED_SHIFT"
	result.source = source
	result.signal_type = type
	result.distance = 40
	result.confidence = &"HIGH"
	result.is_civilization = SignalData.is_civilization_for(source, type)
	return result


## Lets the policy act once on the signal, with the resources at the weapon's cost plus
## the difference. Returns "" if the action's first log line begins with one of those given.
func _check_policy(target: SignalData, weapon: StringName, difference: float, pending: bool,
		expected: Array) -> String:
	var state := GameState.new()
	state.turn = 12
	state.current_signal = target
	if target.is_event:
		state.active_event = target
	if target.is_hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	state.failure_choice_pending = pending
	state.resources = WeaponMath.cost(state, weapon, target) + difference
	var accepted := _play_policy(state, _rng(1))
	var line: String = state.log_entries[0]["message"] if not state.log_entries.is_empty() else ""
	if accepted:
		for beginning in expected:
			if line.begins_with(beginning):
				return ""
	return "%s, resources %+.2f from the cost of %s, pending %s: accepted %s, first line '%s'" % [
		target.to_dict(), difference, weapon, pending, accepted, line]


func test_policy_follows_each_line_of_r10() -> String:
	var strike := &"RELATIVISTIC_STRIKE"
	var collapse := &"DIMENSIONAL_COLLAPSE"
	var problems: Array[String] = []
	for type in [&"COMPLEX", &"MATHEMATICAL", &"BROADCAST"]:
		var target := _signal(&"HABITABLE_PLANET", type)
		problems.append(_check_policy(target, strike, 0.0, false, [SALVAGE, STRIKE_MISSED]))
		problems.append(_check_policy(target, strike, -0.01, false, [NO_ACTION]))
		problems.append(_check_policy(target, collapse, 0.0, true, [EMERGENCY]))
		problems.append(_check_policy(target, collapse, -0.01, true, [HELD_FIRE]))
	for signal_data in [
		_signal(&"HABITABLE_PLANET", &"NATURAL"), _signal(&"HABITABLE_PLANET", &"SIMPLE"),
		_signal(&"GAS_GIANT", &"COMPLEX"), _signal(&"ROGUE_PLANET", &"BROADCAST"),
	]:
		problems.append(_check_policy(signal_data, strike, 500.0, false, [NO_ACTION]))
	var hunter := _signal(&"GAS_GIANT", &"SIMPLE")
	hunter.is_hunter = true
	hunter.is_threat = true
	problems.append(_check_policy(hunter, strike, 0.0, false, [HUNTER_DESTROYED, STRIKE_MISSED]))
	problems.append(_check_policy(hunter, strike, -0.01, false, [NO_ACTION]))
	var ignored := {
		&"GHOST_SIGNAL": "The anomalous signal is dismissed as a natural phenomenon.",
		&"SPY_PROBE": PROBE_IGNORED,
		&"TOMB_WORLD": "You leave the tomb world undisturbed.",
	}
	for type in ignored:
		problems.append(_check_policy(
				Anomalies.create(type, _rng(1)), strike, 850.0, false, [ignored[type]]))
	return _join(problems)


# --- The steps of the sensible policy ---

## The start the spec gives for the tests of the steps, with this many of the list owned.
func _steps_state(resources: float, owned: int = SENSIBLE_UPGRADES.size(),
		state: GameState = GameState.new()) -> GameState:
	state.turn = 12
	state.current_signal = _signal(&"GAS_GIANT", &"NATURAL")
	state.internal_stability = 100
	state.secret_police_active = true
	state.resources = resources
	for upgrade in SENSIBLE_UPGRADES.slice(0, owned):
		state.owned_upgrades[upgrade] = true
	return state


## Takes the three steps. Returns "" if exactly the fields given have changed, and to
## these values, and exactly these lines were logged.
func _check_steps(label: String, state: GameState, changes: Dictionary, lines: Array) -> String:
	var expected := state.snapshot()
	expected.merge(changes, true)
	for line in lines:
		expected["log_entries"].append({"turn": 12, "message": line})
	if not _take_sensible_steps(state):
		return "%s: a step was refused" % label
	var after := state.snapshot()
	for field in expected:
		var same: bool = is_equal_approx(after[field], expected[field]) if field == "resources" \
				else after[field] == expected[field]
		if not same:
			return "%s: %s is %s, expected %s" % [label, field, after[field], expected[field]]
	return ""


func _join(problems: Array) -> String:
	return "; ".join(problems.filter(func(problem: String) -> bool: return problem != ""))


func test_t43_secret_police_step() -> String:
	var enough := _steps_state(350.0)
	enough.secret_police_active = false
	var too_few := _steps_state(349.99)
	too_few.secret_police_active = false
	return _join([
		_check_steps("350", enough, {"secret_police_active": true, "resources": 200.0}, [POLICE]),
		_check_steps("349.99", too_few, {}, []),
		_check_steps("already active", _steps_state(850.0), {}, []),
	])


func test_t44_scrambler_step() -> String:
	var problems: Array[String] = []
	# Resources, stability and level before; resources and level after.
	for case in [
		[275.0, 79, 0, 200.0, 1],
		[274.99, 79, 0, 274.99, 0],
		[850.0, 80, 0, 850.0, 0],
		[850.0, 79, 2, 775.0, 3],
		[850.0, 79, 3, 850.0, 3],
		[850.0, 10, 0, 775.0, 1],
	]:
		var state := _steps_state(case[0])
		state.internal_stability = case[1]
		state.scrambler_level = case[2]
		problems.append(_check_steps(str(case), state,
				{"resources": case[3], "scrambler_level": case[4]},
				[SCRAMBLERS] if case[4] > case[2] else []))
	return _join(problems)


func test_t45_research_step_thresholds() -> String:
	var cases := [
		[[&"RELATIVISTIC_STRIKE", &"PRECISION"], 280.0, "Precision"],
		[[&"RELATIVISTIC_STRIKE", &"LOGISTICS"], 270.0, "Logistics"],
		[[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"], 400.0, "Improved Cloaking"],
		[[&"RELATIVISTIC_STRIKE", &"SILENT"], 400.0, "Silent"],
		[[&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"], 320.0, "Logistics"],
		[[&"DIMENSIONAL_COLLAPSE", &"VOID"], 400.0, "Void"],
		[[&"CORE_SYSTEMS", &"ADVANCED_DECOYS"], 450.0, "Advanced Decoys"],
	]
	if SENSIBLE_UPGRADES.size() != cases.size():
		return "the list has %d upgrades" % SENSIBLE_UPGRADES.size()
	var problems: Array[String] = []
	for i in cases.size():
		var threshold: float = cases[i][1]
		problems.append(_check_steps("entry %d at %.2f" % [i + 1, threshold],
				_steps_state(threshold, i),
				{"current_research": cases[i][0], "resources": 200.0}, [QUEUED + cases[i][2]]))
		# For entry 3 this is enough for entry 5, which must not be queued instead.
		problems.append(_check_steps("entry %d at %.2f" % [i + 1, threshold - 0.01],
				_steps_state(threshold - 0.01, i), {}, []))
	return _join(problems)


func test_t46_research_step_never_skips() -> String:
	var precision := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
	var logistics := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
	var cloaking := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]
	var silent := [&"RELATIVISTIC_STRIKE", &"SILENT"]
	var a := _steps_state(850.0, 0)
	a.current_research = precision
	a.research_queue = [logistics]
	var b := _steps_state(850.0, 0)
	b.current_research = precision
	b.owned_upgrades = {logistics: true, cloaking: true}
	return _join([
		_check_steps("a", a, {"research_queue": [logistics, cloaking], "resources": 650.0},
				[QUEUED + "Improved Cloaking"]),
		_check_steps("b", b, {}, []),
		_check_steps("c", _steps_state(850.0, 3),
				{"current_research": silent, "resources": 650.0}, [QUEUED + "Silent"]),
		_check_steps("d", _steps_state(850.0), {}, []),
	])


## No upgrade owned and the secret police not active, as T47 and T48 start.
func _bare_state(resources: float, stability: int) -> GameState:
	var state := _steps_state(resources, 0)
	state.secret_police_active = false
	state.internal_stability = stability
	return state


func test_t47_order_of_the_steps() -> String:
	var precision := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
	return _join([
		_check_steps("a", _bare_state(850.0, 55), {
			"secret_police_active": true, "internal_stability": 75, "scrambler_level": 1,
			"current_research": precision, "resources": 545.0,
		}, [POLICE, SCRAMBLERS, QUEUED + "Precision"]),
		_check_steps("b", _bare_state(850.0, 60), {
			"secret_police_active": true, "internal_stability": 80,
			"current_research": precision, "resources": 620.0,
		}, [POLICE, QUEUED + "Precision"]),
	])


func test_t48_each_step_reads_afresh() -> String:
	return _join([
		_check_steps("a, 425", _bare_state(425.0, 55), {
			"secret_police_active": true, "internal_stability": 75, "scrambler_level": 1,
			"resources": 200.0,
		}, [POLICE, SCRAMBLERS]),
		_check_steps("a, 424.99", _bare_state(424.99, 55), {
			"secret_police_active": true, "internal_stability": 75, "resources": 274.99,
		}, [POLICE]),
		_check_steps("b, 430", _bare_state(430.0, 100), {
			"secret_police_active": true, "resources": 200.0,
			"current_research": [&"RELATIVISTIC_STRIKE", &"PRECISION"],
		}, [POLICE, QUEUED + "Precision"]),
		_check_steps("b, 429.99", _bare_state(429.99, 100), {
			"secret_police_active": true, "resources": 279.99,
		}, [POLICE]),
	])


## Before the first New Game the game refuses every action. In each state only the step
## named is attempted, so no other step can report the refusal in its place. The steps are
## called alone, because the fixed policy's action would be refused too.
func test_refused_step_is_reported() -> String:
	var police := _steps_state(850.0)
	police.secret_police_active = false
	var scramblers := _steps_state(850.0)
	scramblers.internal_stability = 10
	var states := {"police": police, "scramblers": scramblers, "research": _steps_state(850.0, 0)}
	for step in states:
		states[step].turn = 0
		if _take_sensible_steps(states[step]):
			return "%s: the refusal was not reported" % step
	return ""


## Takes back the first thing done to it, as soon as that is logged, by setting these
## fields again. To the policy that step was refused, while the game goes on accepting
## actions. No real state does this: what refuses a step there refuses every action.
class UndoingState extends GameState:
	var undo := {}

	func add_log(message: String) -> void:
		super(message)
		for field in undo:
			set(field, undo[field])
		undo = {}


## The fixed policy's action would be accepted here, so only the step can fail the game.
func test_refused_step_fails_the_game() -> String:
	var no_research: Array = []
	var cases := {
		"police": {"secret_police_active": false},
		"scramblers": {"scrambler_level": 0},
		"research": {"current_research": no_research},
	}
	for step in cases:
		for refused in [false, true]:
			var state := UndoingState.new()
			_steps_state(850.0, 0 if step == "research" else SENSIBLE_UPGRADES.size(), state)
			if step == "police":
				state.secret_police_active = false
			elif step == "scramblers":
				state.internal_stability = 10
			if refused:
				state.undo = cases[step]
			var accepted := _play(SENSIBLE, state, _rng(1))
			if accepted == refused:
				return "%s, refused %s: accepted %s" % [step, refused, accepted]
			var acted := _lines_of_turn(state, 12).has(NO_ACTION)
			if acted == refused:
				return "%s, refused %s: the fixed policy acted %s" % [step, refused, acted]
	return ""


func test_t49_steps_are_taken_once_a_turn() -> String:
	# The strike's detection roll, then its hit roll against 90%.
	var rng := Helpers.rng_for([{"randf": [0.0, 1.0]}, {"randi": [1, 100], "in": [91, 100]}])
	if rng == null:
		return "no seed makes the strike miss"
	var state := _steps_state(850.0, 0)
	state.internal_stability = 10
	state.current_signal = _signal(&"HABITABLE_PLANET", &"COMPLEX")
	var actions := 0
	while state.turn == 12 and not state.game_over and actions < 3:
		if not _play(SENSIBLE, state, rng):
			return "action %d was refused" % (actions + 1)
		actions += 1
	if state.turn != 13 or actions != 2:
		return "turn %d after %d actions" % [state.turn, actions]
	var lines := _lines_of_turn(state, 12)
	if lines.slice(0, 3) != [SCRAMBLERS, QUEUED + "Precision", STRIKE_MISSED]:
		return "turn 12 begins with %s" % [lines.slice(0, 3)]
	for line: String in lines.slice(3):
		if line == SCRAMBLERS or line.begins_with(QUEUED):
			return "a step was repeated: '%s'" % line
	return ""


func test_t50_steps_come_before_an_anomaly_or_a_hunter() -> String:
	for seed_value in range(1, 21):
		var probe := _steps_state(850.0)
		probe.secret_police_active = false
		probe.current_signal = Anomalies.create(&"SPY_PROBE", _rng(1))
		probe.active_event = probe.current_signal
		var problem := _check_police_first(probe, seed_value, [PROBE_IGNORED])
		if problem != "":
			return "spy probe, seed %d: %s" % [seed_value, problem]

		var hunted := _steps_state(850.0)
		hunted.secret_police_active = false
		hunted.current_signal = _signal(&"GAS_GIANT", &"SIMPLE")
		hunted.current_signal.is_hunter = true
		hunted.current_signal.is_threat = true
		hunted.hunter_active = true
		hunted.hunter_signal = hunted.current_signal
		hunted.hunter_turns_remaining = 5
		problem = _check_police_first(hunted, seed_value, [HUNTER_DESTROYED, STRIKE_MISSED])
		if problem != "":
			return "Hunter, seed %d: %s" % [seed_value, problem]
	return ""


## Lets the policy act once. The first line of turn 12 must be that of the
## secret police and the second one of those given.
func _check_police_first(state: GameState, seed_value: int, second: Array,
		policy := SENSIBLE) -> String:
	if not _play(policy, state, _rng(seed_value)):
		return "the action was refused"
	var lines := _lines_of_turn(state, 12)
	if not state.secret_police_active or lines.size() < 2 or lines[0] != POLICE \
			or not second.has(lines[1]):
		return "police active %s, lines %s" % [state.secret_police_active, lines]
	return ""


func _lines_of_turn(state: GameState, turn: int) -> Array:
	return state.log_entries.filter(func(entry: Dictionary) -> bool: return entry["turn"] == turn) \
			.map(func(entry: Dictionary) -> String: return entry["message"])


# --- The careful policy ---

## What the policy strikes and spares: shift, source, type, distance, range error, struck.
const CAREFUL_CHOICES := [
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 69, 0, true],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 70, 0, false],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 61, 8, true],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 62, 8, false],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"MATHEMATICAL", 77, -8, true],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"MATHEMATICAL", 78, -8, false],
	[&"NEUTRAL", &"HABITABLE_PLANET", &"BROADCAST", 69, 0, true],
	[&"RED_SHIFT", &"HABITABLE_PLANET", &"BROADCAST", 70, 0, false],
	[&"RED_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 9, 0, true],
	[&"RED_SHIFT", &"HABITABLE_PLANET", &"COMPLEX", 10, 0, false],
	[&"NEUTRAL", &"HABITABLE_PLANET", &"MATHEMATICAL", 4, -8, true],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"BROADCAST", 100, 8, true],
	[&"BLUE_SHIFT", &"GAS_GIANT", &"BROADCAST", 5, 0, false],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"SIMPLE", 5, 0, false],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", &"NATURAL", 5, 0, false],
]
const STRUCK := "strikes"
const SPARED := "spares"


## The signal of a row of CAREFUL_CHOICES.
func _signal_of(row: Array) -> SignalData:
	var result := _signal(row[1], row[2])
	result.phase = row[0]
	result.distance = row[3]
	result.range_error = row[4]
	return result


## A blue, complex civilization at distance 40, which the policy strikes, or the same with
## red shift, which it spares.
func _civilization(struck: bool) -> SignalData:
	var result := _signal(&"HABITABLE_PLANET", &"COMPLEX")
	if struck:
		result.phase = &"BLUE_SHIFT"
	return result


## The start of these tests: the steps do nothing.
func _careful_state(target: SignalData, resources := 850.0) -> GameState:
	var state := _steps_state(resources)
	state.threats_remaining = 10
	state.current_signal = target
	if target.is_event:
		state.active_event = target
	if target.is_hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	return state


## One action of the policy: STRUCK, SPARED, or what else happened.
func _careful_choice(state: GameState, seed_value := 1) -> String:
	if not _play(CAREFUL, state, _rng(seed_value)):
		return "was refused"
	var line: String = state.log_entries[0]["message"]
	if line == NO_ACTION:
		return SPARED
	if line.begins_with(SALVAGE) or line in [STRIKE_MISSED, HUNTER_DESTROYED]:
		return STRUCK
	return "logged '%s'" % line


func test_t110_what_the_careful_policy_strikes_and_spares() -> String:
	var problems: Array[String] = []
	for row in CAREFUL_CHOICES:
		var choice := _careful_choice(_careful_state(_signal_of(row)))
		if choice != (STRUCK if row[5] else SPARED):
			problems.append("%s: %s" % [row, choice])
	return "; ".join(problems)


func test_t111_what_is_hidden_does_not_change_the_choice() -> String:
	for row in CAREFUL_CHOICES:
		for traits in [[], [&"AGGRESSIVE"], [&"NATURALLY_STEALTHY"]]:
			for is_threat in [false, true]:
				var target := _signal_of(row)
				target.traits.assign(traits)
				target.is_threat = is_threat
				var choice := _careful_choice(_careful_state(target))
				if choice != (STRUCK if row[5] else SPARED):
					return "%s, %s, threat %s: %s" % [row, traits, is_threat, choice]
	return ""


## Copies of the signal, each with one hidden thing changed.
func _hidden_changes(target: SignalData) -> Dictionary:
	var result := {}
	for id: StringName in [&"AGGRESSIVE", &"NATURALLY_STEALTHY"]:
		var other := target.copy()
		# A list of its own, whatever copy() does.
		other.traits = target.traits.duplicate()
		if other.traits.has(id):
			other.traits.erase(id)
		else:
			other.traits.append(id)
		result[id] = other
	for field: String in ["is_threat", "is_powerful"]:
		var other := target.copy()
		other.set(field, not target.get(field))
		result[field] = other
	# The same measured range from another true distance.
	var step := 5 if target.range_error > 0 else -5
	var moved := target.copy()
	moved.distance += step
	moved.range_error -= step
	if moved.distance < 1:
		moved.distance = target.distance + 1
		moved.range_error = target.range_error - 1
	result["distance"] = moved
	return result


func test_t111_the_same_for_generated_signals() -> String:
	var choices := {STRUCK: 0, SPARED: 0}
	for seed_value in range(1, 2001):
		var target := Signals.generate(_rng(seed_value))
		var choice := _careful_choice(_careful_state(target.copy()))
		if not choices.has(choice):
			return "seed %d: %s" % [seed_value, choice]
		if target.is_civilization:
			choices[choice] += 1
		var copies := _hidden_changes(target)
		for change in copies:
			var other := _careful_choice(_careful_state(copies[change]))
			if other != choice:
				return "seed %d, %s changed: %s, not %s" % [seed_value, change, other, choice]
	print("careful policy, civilizations of seeds 1-2000: %d struck, %d spared" % [
			choices[STRUCK], choices[SPARED]])
	return "" if choices[STRUCK] > 0 and choices[SPARED] > 0 else "only one choice: %s" % choices


## A developing threat that has come back, whose score is far below the limit.
func _returned_state() -> GameState:
	var target := _civilization(false)
	target.is_threat = true
	target.known_world = 1
	var state := _careful_state(target)
	var world := KnownWorld.new()
	world.number = 1
	world.signal_data = target.copy()
	world.signal_data.known_world = 0
	world.first_turn = 5
	world.last_seen_turn = 12
	world.stage = &"DEVELOPING"
	world.seen_stage = &"DEVELOPING"
	state.known_worlds.append(world)
	return state


func test_t112_hunters_returning_worlds_and_the_price() -> String:
	var hunter := func() -> GameState:
		var target := _signal(&"GAS_GIANT", &"SIMPLE")
		target.is_hunter = true
		target.is_threat = true
		return _careful_state(target)
	var starts := {
		"Hunter": hunter,
		"returning world": _returned_state,
		"civilization": func() -> GameState: return _careful_state(_civilization(true)),
	}
	# At distance 40. A developing world costs 1.25 times as much. Logistics is owned.
	var costs := {"Hunter": 59.04, "returning world": 73.8, "civilization": 59.04}
	for label in starts:
		for case in [[0.0, STRUCK], [-0.01, SPARED]]:
			for seed_value in range(1, 21):
				var state: GameState = starts[label].call()
				var cost := WeaponMath.cost(state, &"RELATIVISTIC_STRIKE", state.current_signal)
				if not is_equal_approx(cost, costs[label]):
					return "%s: the strike costs %s" % [label, cost]
				state.resources = cost + case[0]
				var choice := _careful_choice(state, seed_value)
				if choice != case[1]:
					return "%s, %+.2f, seed %d: %s" % [label, case[0], seed_value, choice]
	return ""


## Lets the careful and the sensible policy act once from the same start. Returns "" if the
## first line is the one given and both leave the same behind.
func _check_as_sensible(label: String, start: Callable, expected: String) -> String:
	for seed_value in range(1, 21):
		var careful: GameState = start.call()
		var sensible: GameState = start.call()
		var careful_rng := _rng(seed_value)
		var sensible_rng := _rng(seed_value)
		if not _play(CAREFUL, careful, careful_rng) or not _play(SENSIBLE, sensible, sensible_rng):
			return "%s, seed %d: refused" % [label, seed_value]
		if careful.log_entries[0]["message"] != expected:
			return "%s, seed %d: '%s'" % [label, seed_value, careful.log_entries[0]["message"]]
		if careful.snapshot() != sensible.snapshot() or careful_rng.state != sensible_rng.state:
			return "%s, seed %d: not as the sensible policy" % [label, seed_value]
	return ""


func test_t113_a_miss_and_an_anomaly() -> String:
	var problems: Array[String] = []
	for struck in [true, false]:
		for case in [[0.0, EMERGENCY], [-0.01, HELD_FIRE]]:
			var pending := func() -> GameState:
				var state := _careful_state(_civilization(struck))
				state.failure_choice_pending = true
				state.failed_weapon = &"RELATIVISTIC_STRIKE"
				state.resources = case[0] + WeaponMath.cost(
						state, &"DIMENSIONAL_COLLAPSE", state.current_signal)
				return state
			problems.append(_check_as_sensible(
					"pending, struck %s, %+.2f" % [struck, case[0]], pending, case[1]))
	var ignored := {
		&"GHOST_SIGNAL": "The anomalous signal is dismissed as a natural phenomenon.",
		&"SPY_PROBE": PROBE_IGNORED,
		&"TOMB_WORLD": "You leave the tomb world undisturbed.",
	}
	for type in ignored:
		problems.append(_check_as_sensible(type, func() -> GameState:
				return _careful_state(Anomalies.create(type, _rng(1))), ignored[type]))
	return _join(problems)


## T49 with the careful policy.
func test_t114_the_steps_are_taken_once_a_turn() -> String:
	# The strike's detection roll, then its hit roll against 90%.
	var rng := Helpers.rng_for([{"randf": [0.0, 1.0]}, {"randi": [1, 100], "in": [91, 100]}])
	var state := _steps_state(850.0, 0)
	state.internal_stability = 10
	state.current_signal = _civilization(true)
	for action in 2:
		if state.turn != 12:
			return "turn 12 ended after %d actions" % action
		if not _play(CAREFUL, state, rng):
			return "action %d was refused" % (action + 1)
	if state.turn != 13:
		return "turn %d after 2 actions" % state.turn
	var lines := _lines_of_turn(state, 12)
	if lines.slice(0, 3) != [SCRAMBLERS, QUEUED + "Precision", STRIKE_MISSED]:
		return "turn 12 begins with %s" % [lines.slice(0, 3)]
	for line: String in lines.slice(3):
		if line == SCRAMBLERS or line.begins_with(QUEUED):
			return "a step was repeated: '%s'" % line
	return ""


## T50 with the careful policy, and with a civilization that it spares.
func test_t114_the_steps_come_first() -> String:
	var hunter := _signal(&"GAS_GIANT", &"SIMPLE")
	hunter.is_hunter = true
	hunter.is_threat = true
	for case in [
		["spy probe", Anomalies.create(&"SPY_PROBE", _rng(1)), [PROBE_IGNORED]],
		["Hunter", hunter, [HUNTER_DESTROYED, STRIKE_MISSED]],
		["spared", _civilization(false), [NO_ACTION]],
	]:
		for seed_value in range(1, 21):
			var state := _careful_state(case[1].copy())
			state.secret_police_active = false
			var problem := _check_police_first(state, seed_value, case[2], CAREFUL)
			if problem != "":
				return "%s, seed %d: %s" % [case[0], seed_value, problem]
	return ""


## As test_refused_step_fails_the_game. The signal is a natural source, which is spared.
func test_t114_a_refused_step_fails_the_game() -> String:
	for refused in [false, true]:
		var state := UndoingState.new()
		_steps_state(850.0, SENSIBLE_UPGRADES.size(), state)
		state.secret_police_active = false
		if refused:
			state.undo = {"secret_police_active": false}
		var accepted := _play(CAREFUL, state, _rng(1))
		var acted := _lines_of_turn(state, 12).has(NO_ACTION)
		if accepted == refused or acted == refused:
			return "refused %s: accepted %s, acted %s" % [refused, accepted, acted]
	return ""


# --- Complete runs ---

func test_t35_full_run_without_a_scene() -> String:
	for policy in POLICIES:
		var problem := _check_full_run(policy)
		if problem != "":
			return "%s policy, seed 1: %s" % [policy, problem]
	return ""


func _check_full_run(policy: StringName) -> String:
	var limit: int = POLICIES[policy]["limit"]
	var tree := Engine.get_main_loop() as SceneTree
	if tree.current_scene != null:
		return "a scene is loaded before the run"
	var rng := _rng(1)
	var state := _new_game(rng)
	if state.turn != 1 or state.current_signal == null:
		return "the run starts on turn %d with signal %s" % [state.turn, state.current_signal]
	while not state.game_over:
		var before := state.turn
		if not _play(policy, state, rng):
			return "the policy's action was refused on turn %d" % before
		if state.turn != before and state.turn != before + 1:
			return "one action went from turn %d to turn %d" % [before, state.turn]
		if state.turn > limit:
			return "not over by turn %d" % limit
		if tree.current_scene != null:
			return "a scene is loaded on turn %d" % state.turn
	if not ENDINGS.has(state.ending):
		return "unknown ending '%s'" % state.ending
	if state.ending_title != ENDINGS[state.ending][0]:
		return "%s has the title '%s'" % [state.ending, state.ending_title]
	var last: Dictionary = state.log_entries.back()
	if last != {"turn": state.turn, "message": ENDINGS[state.ending][1]}:
		return "%s on turn %d, but the last log entry is %s" % [state.ending, state.turn, last]
	return ""


## Seed 42 is the one the spec names, but its game can end on turn 1, where there is
## next to nothing to compare. So seeds 1 to 10 are compared too, and the runs together
## must reach later turns and the choice after a missed strike.
func test_t33_same_seed_gives_the_same_run() -> String:
	for policy in POLICIES:
		var problem := _check_same_seed(policy)
		if problem != "":
			return "%s policy, %s" % [policy, problem]
	return ""


func _check_same_seed(policy: StringName) -> String:
	var last_turn := 0
	var failure_choices := 0
	for seed_value in [42] + range(1, 11):
		var run := _compare_runs(policy, seed_value)
		if run["problem"] != "":
			return "seed %d: %s" % [seed_value, run["problem"]]
		last_turn = maxi(last_turn, run["last_turn"])
		failure_choices += run["failure_choices"]
	if last_turn < 10:
		return "no run compared got past turn %d" % last_turn
	if failure_choices == 0:
		return "no run compared had a choice after a missed strike"
	return ""


## Plays two games with the same seed side by side, one of them read before each action,
## and compares them after every action. Returns the first problem or "", the last turn,
## and how many choices after a missed strike were made.
func _compare_runs(policy: StringName, seed_value: int,
		read: Callable = _read_everything) -> Dictionary:
	var limit: int = POLICIES[policy]["limit"]
	var result := {"problem": "", "last_turn": 0, "failure_choices": 0}
	var rng := _rng(seed_value)
	var read_rng := _rng(seed_value)
	var state := _new_game(rng)
	var read_state := _new_game(read_rng)
	var actions := 0
	while true:
		result["last_turn"] = state.turn
		if state.snapshot() != read_state.snapshot():
			result["problem"] = "the states differ after %d actions" % actions
		elif rng.state != read_rng.state:
			result["problem"] = "the generators differ after %d actions" % actions
		elif state.turn > limit:
			result["problem"] = "not over by turn %d" % limit
		if result["problem"] != "" or state.game_over:
			break
		if state.failure_choice_pending:
			result["failure_choices"] += 1
		read.call(read_state)
		var accepted := _play(policy, state, rng)
		var read_accepted := _play(policy, read_state, read_rng)
		actions += 1
		if not accepted or not read_accepted:
			result["problem"] = "action %d was refused" % actions
			break
	return result


## The spectra. What the answers leave alone is in test_analyzer.gd, under the same number.
func test_t58_spectra_leave_the_generator_alone() -> String:
	var asked := [0]
	var read := func(state: GameState) -> void:
		var target: SignalData = state.current_signal
		if target.is_event or target.is_hunter:
			return
		for attempt in [1, 2]:
			Analyzer.spectrum(target, attempt)
		asked[0] += 1
	for seed_value in [42] + range(1, 11):
		var run := _compare_runs(FIXED, seed_value, read)
		if run["problem"] != "":
			return "seed %d: %s" % [seed_value, run["problem"]]
	return "" if asked[0] > 50 else "only %d ordinary signals were asked about" % asked[0]


func test_t33_seeds_give_different_runs() -> String:
	for policy in POLICIES:
		var logs := {}
		for seed_value in range(1, 11):
			var rng := _rng(seed_value)
			var state := _new_game(rng)
			var problem := _play_to_end(policy, state, rng)
			if problem != "":
				return "%s policy, seed %d: %s" % [policy, seed_value, problem]
			logs[str(state.log_entries)] = true
		if logs.size() < 2:
			return "%s policy: seeds 1 to 10 all gave the same log" % policy
	return ""


# --- The balance check (R10) ---

## Prints how the games of each policy end. Only that every game ends is checked: the counts and the
## average are for the owner to read.
func test_t36_t60_balance_check() -> String:
	var problems: Array[String] = []
	for policy in POLICIES:
		problems.append_array(_play_balance_games(policy))
	return "; ".join(problems)


## Plays the games of one policy and prints its block. Returns what went wrong.
func _play_balance_games(policy: StringName) -> Array[String]:
	var counts := {}
	for ending in ENDINGS:
		counts[ending] = 0
	var end_turns: Array[int] = []
	var problems: Array[String] = []
	for seed_value in range(BALANCE_FIRST_SEED, BALANCE_FIRST_SEED + BALANCE_GAMES):
		var rng := _rng(seed_value)
		var state := _new_game(rng)
		var problem := _play_to_end(policy, state, rng)
		if problem == "":
			counts[state.ending] += 1
			end_turns.append(state.turn)
		else:
			problems.append("%s policy, seed %d: %s" % [policy, seed_value, problem])
	_print_balance(POLICIES[policy]["heading"], counts, end_turns, problems.size())
	return problems


func _print_balance(heading: String, counts: Dictionary, end_turns: Array[int],
		not_ended: int) -> void:
	print("%s: %d games, seeds %d-%d" % [
		heading, BALANCE_GAMES, BALANCE_FIRST_SEED, BALANCE_FIRST_SEED + BALANCE_GAMES - 1])
	for ending in ENDINGS:
		print("  %s: %d" % [ENDINGS[ending][0], counts[ending]])
	print("  not ended: %d" % not_ended)
	if end_turns.is_empty():
		return
	var total := 0
	for turn in end_turns:
		total += turn
	print("  turns: average %.1f, lowest %d, highest %d" % [
		float(total) / end_turns.size(), end_turns.min(), end_turns.max()])
