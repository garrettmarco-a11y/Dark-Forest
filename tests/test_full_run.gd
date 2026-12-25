extends RefCounted
## Plays complete runs with no scene, with the fixed policy of
## hub/specs/turn_and_endings.md R10. T-numbers are those of that spec. Expected titles
## and log lines are literals copied from it.

const BALANCE_GAMES := 200
const BALANCE_FIRST_SEED := 1
const BALANCE_TURN_LIMIT := 100

## Title and log line of each ending, in the order the balance block prints them.
const ENDINGS := {
	&"MISSION_COMPLETE": ["Mission Complete", "VICTORY! All imminent threats neutralized."],
	&"DETECTED": ["Detected", "DISASTER! A powerful civilization has detected you!"],
	&"RESOURCES_EXHAUSTED": ["Resources Exhausted", "GAME OVER! You have exhausted your resources."],
	&"UNIVERSE_COLLAPSE": ["Universe Collapse",
		"UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone."],
	&"FIRST_CONTACT": ["First Contact", "FIRST CONTACT! The probe responds with a message of peace."],
	&"NEW_PATH": ["A New Path", "A NEW PATH... Your teams retrieve the data core."],
}

const NO_ACTION := "No action taken. Signal logged to archive."
const HELD_FIRE := "You hold fire. The signal remains on scope — unresolved."
const EMERGENCY := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const STRIKE_MISSED := "Failure! Relativistic strike did not neutralize the signal."
const HUNTER_DESTROYED := "HUNTER DESTROYED! You are safe... for now."
const SALVAGE := "Salvage from confirmed civilization:"


# --- The policy (R10) ---

## Makes one action, and starts the next turn if the outcome asks for it. Rolls nothing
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


# --- Runs ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _new_game(rng: RandomNumberGenerator) -> GameState:
	var state := GameState.new()
	Turn.new_game(state, rng)
	return state


## Plays on until the game is over. Returns "", or why it counts as not ended.
func _play_to_end(state: GameState, rng: RandomNumberGenerator) -> String:
	while not state.game_over:
		var turn := state.turn
		if not _play_policy(state, rng):
			return "the policy's action was refused on turn %d" % turn
		if state.turn > BALANCE_TURN_LIMIT:
			return "not over by turn %d" % BALANCE_TURN_LIMIT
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


# --- Each line of the policy ---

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
		&"SPY_PROBE": "You choose to ignore the probe, hoping it is friendly... or blind.",
		&"TOMB_WORLD": "You leave the tomb world undisturbed.",
	}
	for type in ignored:
		problems.append(_check_policy(
				Anomalies.create(type, _rng(1)), strike, 850.0, false, [ignored[type]]))
	return "; ".join(problems.filter(func(problem: String) -> bool: return problem != ""))


# --- Complete runs ---

func test_t35_full_run_without_a_scene() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	if tree.current_scene != null:
		return "a scene is loaded before the run"
	var rng := _rng(1)
	var state := _new_game(rng)
	if state.turn != 1 or state.current_signal == null:
		return "the run starts on turn %d with signal %s" % [state.turn, state.current_signal]
	while not state.game_over:
		var before := state.turn
		if not _play_policy(state, rng):
			return "the policy's action was refused on turn %d" % before
		if state.turn != before and state.turn != before + 1:
			return "one action went from turn %d to turn %d" % [before, state.turn]
		if state.turn > BALANCE_TURN_LIMIT:
			return "not over by turn %d" % BALANCE_TURN_LIMIT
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
	var last_turn := 0
	var failure_choices := 0
	for seed_value in [42] + range(1, 11):
		var run := _compare_runs(seed_value)
		if run["problem"] != "":
			return "seed %d: %s" % [seed_value, run["problem"]]
		last_turn = maxi(last_turn, run["last_turn"])
		failure_choices += run["failure_choices"]
	if last_turn < 10:
		return "no run compared got past turn %d" % last_turn
	if failure_choices == 0:
		return "no run compared had a choice after a missed strike"
	return ""


## Plays two games with the same seed side by side, one of them read several times
## before each action, and compares them after every action. Returns the first problem
## or "", the last turn, and how many choices after a missed strike were made.
func _compare_runs(seed_value: int) -> Dictionary:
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
		elif state.turn > BALANCE_TURN_LIMIT:
			result["problem"] = "not over by turn %d" % BALANCE_TURN_LIMIT
		if result["problem"] != "" or state.game_over:
			break
		if state.failure_choice_pending:
			result["failure_choices"] += 1
		_read_everything(read_state)
		var accepted := _play_policy(state, rng)
		var read_accepted := _play_policy(read_state, read_rng)
		actions += 1
		if not accepted or not read_accepted:
			result["problem"] = "action %d was refused" % actions
			break
	return result


func test_t33_seeds_give_different_runs() -> String:
	var logs := {}
	for seed_value in range(1, 11):
		var rng := _rng(seed_value)
		var state := _new_game(rng)
		var problem := _play_to_end(state, rng)
		if problem != "":
			return "seed %d: %s" % [seed_value, problem]
		logs[str(state.log_entries)] = true
	return "" if logs.size() > 1 else "seeds 1 to 10 all gave the same log"


# --- The balance check (R10) ---

## Prints how the games end. Only that every game ends is checked: the counts and the
## average are for the owner to read.
func test_t36_balance_check() -> String:
	var counts := {}
	for ending in ENDINGS:
		counts[ending] = 0
	var end_turns: Array[int] = []
	var problems: Array[String] = []
	for seed_value in range(BALANCE_FIRST_SEED, BALANCE_FIRST_SEED + BALANCE_GAMES):
		var rng := _rng(seed_value)
		var state := _new_game(rng)
		var problem := _play_to_end(state, rng)
		if problem == "":
			counts[state.ending] += 1
			end_turns.append(state.turn)
		else:
			problems.append("seed %d: %s" % [seed_value, problem])
	_print_balance(counts, end_turns, problems.size())
	return "; ".join(problems)


func _print_balance(counts: Dictionary, end_turns: Array[int], not_ended: int) -> void:
	print("balance: %d games, seeds %d-%d" % [
		BALANCE_GAMES, BALANCE_FIRST_SEED, BALANCE_FIRST_SEED + BALANCE_GAMES - 1])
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
