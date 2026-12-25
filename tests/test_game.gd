extends RefCounted
## Checks the Game object against hub/specs/turn_and_endings.md. T-numbers are those of
## that spec. Expected numbers and texts are literals copied from the specs.
## The rules themselves are tested in the files of their own classes.

const GameScript := preload("res://scripts/sim/game.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

const ENDINGS := [
	&"MISSION_COMPLETE", &"DETECTED", &"RESOURCES_EXHAUSTED", &"UNIVERSE_COLLAPSE",
	&"FIRST_CONTACT", &"NEW_PATH",
]

const INCOME := "Income: +7.0 res, +0.5 RP, +8.0 UP."
const NATURAL_HIT := "Action completed. No technosignature confirmed — likely natural source."
const NO_INTEL := "Failure! %s returned no usable intelligence."
const NATURAL_INTEL := "Intel sweep: No technosignature — likely natural source."
const EMERGENCY_MISSED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."
const WAITED := "You hold fire. The signal remains on scope — unresolved."
const DISASTER := "DISASTER! A powerful civilization has detected you!"

# The draws of an action, for Helpers.seed_for. No draw decides about detection, as
# every target here is powerful.
const DAMAGE := {"randi": [5, 15], "in": [5, 15]}


# --- Set-up ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## A game in the start state the spec gives for its tests, changed by set_up.
func _game(set_up: Callable, seed_value: int) -> Game:
	var game := GameScript.new(_rng(seed_value))
	game.state.turn = 12
	game.state.internal_stability = 100
	game.state.secret_police_active = true
	game.state.current_signal = _target()
	set_up.call(game.state)
	return game


## Natural and powerful: a Relativistic Strike hits it at 60%, a Dimensional Collapse at
## 70%, a Stealth Probe at 30% and a Quantum Spy at 50%.
func _target() -> SignalData:
	var result := SignalDataScript.new()
	result.phase = &"RED_SHIFT"
	result.source = &"GAS_GIANT"
	result.signal_type = &"NATURAL"
	result.distance = 40
	result.confidence = &"HIGH"
	result.is_powerful = true
	return result


func _plain(_state: GameState) -> void:
	pass


## An emergency collapse then hits at 85%.
func _pending(state: GameState) -> void:
	state.current_signal.traits.append(&"TECHNOLOGICALLY_ADVANCED")
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"


func _pending_and_poor(state: GameState) -> void:
	_pending(state)
	state.resources = 10.0


func _pending_and_exposed(state: GameState) -> void:
	_pending(state)
	state.detection = 90.0


func _poor(state: GameState) -> void:
	state.resources = 10.0


func _hunter(state: GameState) -> void:
	var hunter := _target()
	hunter.is_hunter = true
	hunter.is_threat = true
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = 5
	state.current_signal = hunter


func _hunter_and_decoy(state: GameState) -> void:
	_hunter(state)
	state.decoys = 1


func _hunter_and_teleport(state: GameState) -> void:
	_hunter(state)
	state.bought_upgrades[TELEPORT_UPGRADE.duplicate()] = true


func _anomaly(state: GameState, type: StringName) -> void:
	var anomaly := SignalDataScript.new()
	anomaly.is_event = true
	anomaly.is_powerful = true
	anomaly.anomaly_type = type
	state.active_event = anomaly
	state.current_signal = anomaly


func _researched(state: GameState) -> void:
	state.unlocked_upgrades[LOGISTICS.duplicate()] = true
	state.upgrade_points = 1000.0


func _ghost_researched(state: GameState) -> void:
	state.revealed_upgrades[GHOST_PROJECT.duplicate()] = true
	state.unlocked_upgrades[GHOST_PROJECT.duplicate()] = true
	state.upgrade_points = 1000.0


func _no_police(state: GameState) -> void:
	state.secret_police_active = false


func _decoys_bought(state: GameState) -> void:
	state.bought_upgrades[DECOYS_UPGRADE.duplicate()] = true


# --- The table of R5 ---

## Every row except New Game. Each is a set-up, a call and the draws that fix its rolls;
## then the outcome, and a line it logs on its own turn ("" for a refusal without one).
func _rows() -> Array:
	var ghost := _anomaly.bind(&"GHOST_SIGNAL")
	var probe := _anomaly.bind(&"SPY_PROBE")
	var tomb := _anomaly.bind(&"TOMB_WORLD")
	return [
		_row("no action", _plain, "take_no_action", [], [], &"NEXT_TURN",
				"No action taken. Signal logged to archive."),
		_row("no action, Hunter", _hunter, "take_no_action", [], [], &"NEXT_TURN",
				"You cannot ignore a Hunter! It continues its approach."),
		_row("strike hits", _plain, "use_weapon", [&"RELATIVISTIC_STRIKE"],
				[_hit_roll(1, 60)], &"NEXT_TURN", NATURAL_HIT),
		_row("collapse hits", _plain, "use_weapon", [&"DIMENSIONAL_COLLAPSE"],
				[DAMAGE, _hit_roll(1, 70)], &"NEXT_TURN", NATURAL_HIT),
		_row("strike hits a Hunter", _hunter, "use_weapon", [&"RELATIVISTIC_STRIKE"],
				[_hit_roll(1, 60)], &"NEXT_TURN", "HUNTER DESTROYED! You are safe... for now."),
		_row("strike hits a decoy", _hunter_and_decoy, "use_weapon", [&"RELATIVISTIC_STRIKE"],
				[_hit_roll(1, 60)], &"NEXT_TURN",
				"A decoy was destroyed, saving you from the Hunter's attack!"),
		_row("strike misses", _plain, "use_weapon", [&"RELATIVISTIC_STRIKE"],
				[_hit_roll(61, 100)], &"CHOICE_PENDING",
				"Failure! Relativistic strike did not neutralize the signal."),
		_row("collapse misses", _plain, "use_weapon", [&"DIMENSIONAL_COLLAPSE"],
				[DAMAGE, _hit_roll(71, 100)], &"CHOICE_PENDING",
				"Failure! Dimensional collapse did not neutralize the signal."),
		_row("emergency not affordable", _pending_and_poor, "choose_after_failure",
				[&"EMERGENCY_COLLAPSE"], [], &"CHOICE_PENDING",
				"Insufficient resources for emergency dimensional collapse."),
		_row("emergency hits", _pending, "choose_after_failure", [&"EMERGENCY_COLLAPSE"],
				[DAMAGE, _hit_roll(1, 85)], &"NEXT_TURN", NATURAL_HIT),
		_row("emergency misses", _pending, "choose_after_failure", [&"EMERGENCY_COLLAPSE"],
				[DAMAGE, _hit_roll(86, 100)], &"NEXT_TURN", EMERGENCY_MISSED),
		_row("emergency misses, ends", _pending_and_exposed, "choose_after_failure",
				[&"EMERGENCY_COLLAPSE"], [DAMAGE, _hit_roll(86, 100)], &"GAME_OVER", DISASTER),
		_row("wait", _pending, "choose_after_failure", [&"WAIT_IT_OUT"], [], &"NEXT_TURN", WAITED),
		_row("wait, ends", _pending_and_exposed, "choose_after_failure", [&"WAIT_IT_OUT"], [],
				&"GAME_OVER", DISASTER),
		_row("probe succeeds", _plain, "use_weapon", [&"STEALTH_PROBE"], [_hit_roll(1, 30)],
				&"PLAYER_ACTS", NATURAL_INTEL),
		_row("probe fails", _plain, "use_weapon", [&"STEALTH_PROBE"], [_hit_roll(31, 100)],
				&"PLAYER_ACTS", NO_INTEL % "Stealth probe"),
		_row("probe on a Hunter", _hunter, "use_weapon", [&"STEALTH_PROBE"], [],
				&"PLAYER_ACTS", "Stealth probe returned nothing from the Hunter."),
		_row("spy succeeds", _plain, "use_weapon", [&"QUANTUM_SPY"], [_hit_roll(1, 50)],
				&"PLAYER_ACTS", NATURAL_INTEL),
		_row("spy fails", _plain, "use_weapon", [&"QUANTUM_SPY"], [_hit_roll(51, 100)],
				&"PLAYER_ACTS", NO_INTEL % "Quantum spy device"),
		_row("ghost: Investigate", ghost, "choose_anomaly", [&"INVESTIGATE"], [], &"NEXT_TURN",
				"The ghost signal's data is available under Special Projects in Research."),
		_row("ghost: Ignore", ghost, "choose_anomaly", [&"IGNORE"], [], &"NEXT_TURN",
				"The anomalous signal is dismissed as a natural phenomenon."),
		_row("probe: Attack", probe, "choose_anomaly", [&"ATTACK"], [], &"NEXT_TURN",
				"You destroy the probe. The energy signature will increase your detection level."),
		_row("probe: Ignore", probe, "choose_anomaly", [&"IGNORE"], [{"randf": [0.1, 1.0]}],
				&"NEXT_TURN", "It seems nothing has come of it."),
		_row("probe: Ignore, broadcast", probe, "choose_anomaly", [&"IGNORE"],
				[{"randf": [0.0, 0.1]}], &"GAME_OVER", DISASTER),
		_row("probe: Contact, no answer", probe, "choose_anomaly", [&"CONTACT"],
				[{"randf": [0.0, 0.7]}], &"NEXT_TURN",
				"The probe immediately accelerates and vanishes. Your message was not received... or was ignored."),
		_row("probe: Contact, answered", probe, "choose_anomaly", [&"CONTACT"],
				[{"randf": [0.7, 1.0]}], &"GAME_OVER",
				"FIRST CONTACT! The probe responds with a message of peace."),
		_row("tomb: Destroy, disaster", tomb, "choose_anomaly", [&"DESTROY"],
				[{"randf": [0.0, 0.25]}], &"NEXT_TURN",
				"DISASTER! A chain reaction has destabilized your home system!"),
		_row("tomb: Destroy", tomb, "choose_anomaly", [&"DESTROY"],
				[{"randf": [0.25, 1.0]}], &"NEXT_TURN",
				"You destroy the tomb world. The resulting subspace shockwave is... concerning."),
		_row("tomb: Ignore", tomb, "choose_anomaly", [&"IGNORE"], [], &"NEXT_TURN",
				"You leave the tomb world undisturbed."),
		_row("tomb: Investigate", tomb, "choose_anomaly", [&"INVESTIGATE"], [], &"GAME_OVER",
				"A NEW PATH... Your teams retrieve the data core."),
		_row("queue research", _plain, "queue_research", [LOGISTICS], [], &"PLAYER_ACTS",
				"Queued research: Logistics"),
		_row("buy", _researched, "buy_upgrade", [LOGISTICS], [], &"PLAYER_ACTS",
				"Purchased upgrade: Logistics"),
		_row("buy the ghost project", _ghost_researched, "buy_upgrade", [GHOST_PROJECT], [],
				&"PLAYER_ACTS", "Purchased upgrade: Decode Ghost Signal"),
		_row("scramblers", _plain, "upgrade_scramblers", [], [], &"PLAYER_ACTS",
				"Signal scramblers upgraded."),
		_row("secret police", _no_police, "establish_secret_police", [], [], &"PLAYER_ACTS",
				"Secret police established. Internal stability increased."),
		_row("retrieval team", _plain, "deploy_retrieval_team", [], [{"randf": [0.6, 1.0]}],
				&"PLAYER_ACTS", "Retrieval team found nothing of value."),
		_row("decoy", _decoys_bought, "build_decoy", [], [], &"PLAYER_ACTS",
				"Constructed one high-energy decoy."),
		_row("teleport", _hunter_and_teleport, "emergency_teleport", [], [], &"NEXT_TURN",
				"Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society."),
		_row("refused with a line", _poor, "use_weapon", [&"RELATIVISTIC_STRIKE"], [],
				&"PLAYER_ACTS", "Not enough resources for Relativistic strike."),
		_row("refused without a line", _plain, "build_decoy", [], [], &"PLAYER_ACTS", ""),
	]


func _row(label: String, set_up: Callable, method: String, args: Array, draws: Array,
		outcome: StringName, line: String) -> Dictionary:
	return {
		"label": label, "set_up": set_up, "method": method, "args": args,
		"seed": Helpers.seed_for(draws), "outcome": outcome, "line": line,
	}


func _hit_roll(low: int, high: int) -> Dictionary:
	return {"randi": [1, 100], "in": [low, high]}


# --- Checks ---

func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		problems.append("%s: got %s, expected %s" % [what, got, expected])


## The whole state and the generator's.
func _snapshot(state: GameState, rng: RandomNumberGenerator) -> Dictionary:
	var result := state.snapshot()
	result["rng.state"] = rng.state
	return result


func _messages(state: GameState, turn: int) -> Array:
	var result := []
	for entry in state.log_entries:
		if entry["turn"] == turn:
			result.append(entry["message"])
	return result


## Makes the call and checks that it was refused and changed nothing at all.
func _refused(problems: Array, label: String, game: Game, method: String, args: Array) -> void:
	var before := _snapshot(game.state, game.rng)
	_same(problems, label + ": outcome", game.callv(method, args), &"PLAYER_ACTS")
	var after := _snapshot(game.state, game.rng)
	for field in before:
		_same(problems, "%s: %s" % [label, field], after[field], before[field])


# --- New Game ---

func test_making_a_game_starts_no_run() -> String:
	var problems := []
	var rng := _rng(5)
	var before := rng.state
	var game := GameScript.new(rng)
	_same(problems, "holds the generator", game.rng == rng, true)
	_same(problems, "rng.state", rng.state, before)
	_same(problems, "turn", game.state.turn, 0)
	_same(problems, "signal", game.state.current_signal, null)
	_same(problems, "log", game.state.log_entries, [])
	return "; ".join(problems)


## T1.
func test_new_game() -> String:
	var problems := []
	for seed_value in range(1, 51):
		var game := GameScript.new(_rng(seed_value))
		game.new_game()
		var label := "seed %d " % seed_value
		var state := game.state
		_same(problems, label + "turn", state.turn, 1)
		_same(problems, label + "resources", state.resources, 857.0)
		_same(problems, label + "RP", state.research_points, 5.5)
		_same(problems, label + "UP", state.upgrade_points, 38.0)
		_same(problems, label + "detection", state.detection, 0.0)
		_same(problems, label + "threats", state.threats_remaining, 10)
		_same(problems, label + "universe stability", state.universe_stability, 100)
		_same(problems, label + "internal stability", state.internal_stability, 80)
		_same(problems, label + "has a signal", state.current_signal != null, true)
		_same(problems, label + "over", state.game_over, false)
		_same(problems, label + "income line", _messages(state, 1).has(INCOME), true)
	return "; ".join(problems)


func test_new_game_twice() -> String:
	var problems := []
	var game := GameScript.new(_rng(1))
	var rng := game.rng
	var state := game.state
	game.new_game()
	var after_first := rng.state
	var first := state.current_signal.to_dict() as Dictionary
	game.new_game()
	_same(problems, "same state object", game.state == state, true)
	_same(problems, "same generator", game.rng == rng, true)
	_same(problems, "turn", state.turn, 1)
	_same(problems, "another signal", state.current_signal.to_dict() != first, true)
	# What the second run must be if the generator simply goes on from the first.
	var expected_rng := _rng(1)
	expected_rng.state = after_first
	var expected_state := GameState.new()
	Turn.new_game(expected_state, expected_rng)
	_same(problems, "second run", _snapshot(state, rng), _snapshot(expected_state, expected_rng))
	return "; ".join(problems)


# --- What each action does to the turn ---

## T13.
func test_outcome_and_turn_of_every_action() -> String:
	var problems := []
	for row in _rows():
		var label: String = row["label"]
		if row["seed"] == -1:
			problems.append(label + ": no seed fits")
			continue
		var game := _game(row["set_up"], row["seed"])
		_same(problems, label + ": outcome", game.callv(row["method"], row["args"]), row["outcome"])
		_same(problems, label + ": turn", game.state.turn,
				13 if row["outcome"] == &"NEXT_TURN" else 12)
		_same(problems, label + ": over", game.state.game_over, row["outcome"] == &"GAME_OVER")
		_same(problems, label + ": choice pending", game.state.failure_choice_pending,
				row["outcome"] == &"CHOICE_PENDING")
		var lines := _messages(game.state, 12)
		if row["line"] == "":
			_same(problems, label + ": lines", lines, [])
		elif not lines.has(row["line"]):
			problems.append("%s: the line is not in %s" % [label, lines])
	return "; ".join(problems)


## T15.
func test_full_detection_does_not_end_the_game_by_itself() -> String:
	var problems := []
	var actions := [
		[_plain, "use_weapon", [&"STEALTH_PROBE"]],
		[_plain, "use_weapon", [&"QUANTUM_SPY"]],
		[_plain, "queue_research", [LOGISTICS]],
		[_researched, "buy_upgrade", [LOGISTICS]],
		[_plain, "upgrade_scramblers", []],
		[_no_police, "establish_secret_police", []],
		[_plain, "deploy_retrieval_team", []],
		[_decoys_bought, "build_decoy", []],
	]
	for action in actions:
		for seed_value in range(1, 11):
			var game := _game(action[0], seed_value)
			game.state.detection = 100.0
			game.state.threats_remaining = 5
			var before := game.state.snapshot()
			var label := "%s %s, seed %d" % [action[1], action[2], seed_value]
			_same(problems, label + ": outcome", game.callv(action[1], action[2]), &"PLAYER_ACTS")
			_same(problems, label + ": accepted", game.state.snapshot() != before, true)
			_same(problems, label + ": over", game.state.game_over, false)
			_same(problems, label + ": turn", game.state.turn, 12)
	return "; ".join(problems)


# --- When there is no run ---

## T27. This fails on the prototype's behaviour, where for example buying a scrambler
## after an ending takes 75 resources.
## Each action is tried where it would be accepted, or answered with a line, if the game
## were not over: test_outcome_and_turn_of_every_action shows that for the same rows.
func test_nothing_changes_after_an_ending() -> String:
	var problems := []
	var rows := _rows()
	for ending in ENDINGS:
		for row in rows:
			var game := _game(row["set_up"], row["seed"])
			var state := game.state
			var was_pending := state.failure_choice_pending
			Endings.finish(state, ending)
			# The ending clears the choice. Put back, so that only the ending can refuse it.
			state.failure_choice_pending = was_pending
			_make_rich(state)
			_refused(problems, "%s, %s" % [ending, row["label"]], game, row["method"], row["args"])
			_same(problems, "%s, %s: ending" % [ending, row["label"]], state.ending, ending)

		var game := _game(_plain, 1)
		Endings.finish(game.state, ending)
		_make_rich(game.state)
		for data in Balance.UPGRADE_TREE:
			game.state.unlocked_upgrades[[data["group"], data["id"]]] = true
			game.state.revealed_upgrades[[data["group"], data["id"]]] = true
		for data in Balance.UPGRADE_TREE:
			var upgrade := [data["group"], data["id"]]
			for method in ["queue_research", "buy_upgrade"]:
				_refused(problems, "%s, %s %s" % [ending, method, upgrade], game, method, [upgrade])
		var before := _snapshot(game.state, game.rng)
		Turn.start(game.state, game.rng)
		_same(problems, "%s, starting a turn" % ending, _snapshot(game.state, game.rng), before)
	return "; ".join(problems)


func _make_rich(state: GameState) -> void:
	state.resources = 10000.0
	state.research_points = 10000.0
	state.upgrade_points = 10000.0


## T28. Fails on the prototype, whose choices do not check for an ending.
func test_anomaly_choice_after_an_ending() -> String:
	var problems := []
	var answered := Helpers.seed_for([{"randf": [0.7, 1.0]}])

	var contact := _game(_anomaly.bind(&"SPY_PROBE"), answered)
	_same(problems, "Contact", contact.choose_anomaly(&"CONTACT"), &"GAME_OVER")
	_same(problems, "Contact: ending", contact.state.ending, &"FIRST_CONTACT")
	_refused(problems, "Attack after First Contact", contact, "choose_anomaly", [&"ATTACK"])
	contact.state.active_event = contact.state.current_signal
	_refused(problems, "Attack, still waiting", contact, "choose_anomaly", [&"ATTACK"])

	var path := _game(_anomaly.bind(&"TOMB_WORLD"), 1)
	_same(problems, "Investigate", path.choose_anomaly(&"INVESTIGATE"), &"GAME_OVER")
	_same(problems, "Investigate: ending", path.state.ending, &"NEW_PATH")
	_refused(problems, "Destroy after A New Path", path, "choose_anomaly", [&"DESTROY"])
	path.state.active_event = path.state.current_signal
	_refused(problems, "Destroy, still waiting", path, "choose_anomaly", [&"DESTROY"])

	# The same seed as above, so without the defeat the probe would answer.
	var defeat := _game(_anomaly.bind(&"SPY_PROBE"), answered)
	defeat.state.detection = 100.0
	Endings.check(defeat.state)
	_refused(problems, "Contact after a defeat", defeat, "choose_anomaly", [&"CONTACT"])
	_same(problems, "defeat: ending", defeat.state.ending, &"DETECTED")
	_same(problems, "defeat: title", defeat.state.ending_title, "Detected")
	return "; ".join(problems)


## T30.
func test_everything_is_refused_before_the_first_new_game() -> String:
	var problems := []
	var untouched := GameScript.new(_rng(1))
	for row in _rows():
		_refused(problems, row["label"], untouched, row["method"], row["args"])
		# Also with all that the action needs, so that only the missing run can refuse it.
		var ready := _game(row["set_up"], row["seed"])
		ready.state.turn = 0
		_refused(problems, row["label"] + ", ready", ready, row["method"], row["args"])
	_same(problems, "turn", untouched.state.turn, 0)
	return "; ".join(problems)


func test_unknown_ids_are_refused() -> String:
	var problems := []
	for id in [&"", &"NO_SUCH_ID", &"EMERGENCY_COLLAPSE"]:
		for set_up in [_plain, _hunter, _anomaly.bind(&"SPY_PROBE")]:
			_refused(problems, "weapon '%s'" % id, _game(set_up, 1), "use_weapon", [id])
	for id in [&"", &"NO_SUCH_ID", &"IGNORE"]:
		_refused(problems, "failure choice '%s'" % id, _game(_pending, 1),
				"choose_after_failure", [id])
	for id in [&"", &"NO_SUCH_ID", &"WAIT_IT_OUT"]:
		for type in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
			_refused(problems, "%s choice '%s'" % [type, id], _game(_anomaly.bind(type), 1),
					"choose_anomaly", [id])
	for upgrade in [[], [&"NO_SUCH_GROUP", &"LOGISTICS"], [&"QUANTUM_SPY", &"NO_SUCH_ID"],
			[&"QUANTUM_SPY"]]:
		for method in ["queue_research", "buy_upgrade"]:
			_refused(problems, "%s %s" % [method, upgrade], _game(_researched, 1), method, [upgrade])
	return "; ".join(problems)


# --- The same as calling the rules ---

## Puts an ordinary signal on the scope and takes away what could end the run or stand in
## the way of the next action.
func _calm(state: GameState) -> void:
	state.detection = 0.0
	state.threats_remaining = 10
	state.universe_stability = 100
	state.internal_stability = 100
	state.failure_choice_pending = false
	state.failed_weapon = &""
	state.active_event = null
	state.hunter_active = false
	state.hunter_signal = null
	state.current_signal = _target()


## The merged rule of an action, called without Game, and the turn that follows.
func _direct(state: GameState, rng: RandomNumberGenerator, method: String, args: Array) -> StringName:
	var outcome := &""
	match method:
		"take_no_action":
			outcome = Archive.take_no_action(state, rng)
		"use_weapon":
			if args[0] == &"STEALTH_PROBE" or args[0] == &"QUANTUM_SPY":
				outcome = Reconnaissance.use(state, args[0], rng)
			else:
				outcome = Strikes.strike(state, args[0], rng)
		"choose_after_failure":
			outcome = Strikes.choose_after_failure(state, args[0], rng)
		"choose_anomaly":
			outcome = Anomalies.choose(state, args[0], rng)
		"queue_research":
			outcome = Research.queue_research(state, args[0])
		"buy_upgrade":
			outcome = Research.buy_upgrade(state, args[0])
		"upgrade_scramblers":
			outcome = InternalSecurity.upgrade_scramblers(state)
		"establish_secret_police":
			outcome = InternalSecurity.establish_secret_police(state)
		"deploy_retrieval_team":
			outcome = InternalSecurity.deploy_retrieval_team(state, rng)
		"build_decoy":
			outcome = InternalSecurity.build_decoy(state)
		"emergency_teleport":
			outcome = InternalSecurity.emergency_teleport(state)
	Turn.after_action(state, outcome, rng)
	return outcome


func test_same_as_calling_the_rules() -> String:
	var problems := []
	# Each action comes with what is put on the scope first, on both sides.
	var actions := [
		[_plain, "queue_research", [LOGISTICS]],
		[_plain, "upgrade_scramblers", []],
		[_plain, "deploy_retrieval_team", []],
		[_plain, "build_decoy", []],
		[_plain, "use_weapon", [&"STEALTH_PROBE"]],
		[_plain, "use_weapon", [&"QUANTUM_SPY"]],
		[_plain, "take_no_action", []],
		[_plain, "use_weapon", [&"RELATIVISTIC_STRIKE"]],
		[_plain, "use_weapon", [&"DIMENSIONAL_COLLAPSE"]],
		[_pending, "choose_after_failure", [&"WAIT_IT_OUT"]],
		[_pending, "choose_after_failure", [&"EMERGENCY_COLLAPSE"]],
		[_plain, "establish_secret_police", []],
		[_anomaly.bind(&"GHOST_SIGNAL"), "choose_anomaly", [&"INVESTIGATE"]],
		[_anomaly.bind(&"SPY_PROBE"), "choose_anomaly", [&"ATTACK"]],
		[_anomaly.bind(&"TOMB_WORLD"), "choose_anomaly", [&"DESTROY"]],
		[_plain, "buy_upgrade", [LOGISTICS]],
		[_hunter, "use_weapon", [&"RELATIVISTIC_STRIKE"]],
		[_hunter, "take_no_action", []],
		[_hunter_and_teleport, "emergency_teleport", []],
		[_plain, "take_no_action", []],
	]
	var game := GameScript.new(_rng(42))
	var state := GameState.new()
	var rng := _rng(42)
	game.new_game()
	Turn.new_game(state, rng)
	_same(problems, "New Game", _snapshot(game.state, game.rng), _snapshot(state, rng))
	for each: GameState in [game.state, state]:
		_make_rich(each)
		_decoys_bought(each)
	for i in actions.size():
		var action: Array = actions[i]
		var label := "action %d, %s %s" % [i + 1, action[1], action[2]]
		for each: GameState in [game.state, state]:
			_calm(each)
			action[0].call(each)
		var before := _snapshot(state, rng)
		var expected := _direct(state, rng, action[1], action[2])
		_same(problems, label + ": outcome", game.callv(action[1], action[2]), expected)
		var after := _snapshot(state, rng)
		_same(problems, label, _snapshot(game.state, game.rng), after)
		_same(problems, label + ": accepted", after != before, true)
		_same(problems, label + ": over", state.game_over, false)
	return "; ".join(problems)
