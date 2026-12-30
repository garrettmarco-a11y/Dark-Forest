extends RefCounted
## Tests of scripts/sim/research.gd against hub/specs/research_and_upgrades.md, whose
## T-numbers these are. The numbers and texts are written out here on purpose, so that
## a wrong constant is noticed.
## In other files: T1 and T37 in test_balance.gd; T5, T6 and T14 in test_turn.gd;
## T21 to T24 in test_weapon_math.gd.
## T43 to T55 answer on the frequency analyzer, always through the game's own action.

const STRIKE_LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const SILENT := [&"RELATIVISTIC_STRIKE", &"SILENT"]
const SPY_LOGISTICS := [&"QUANTUM_SPY", &"LOGISTICS"]
const SPY_ADVANCED := [&"QUANTUM_SPY", &"ADVANCED"]
const PROBE_LOGISTICS := [&"STEALTH_PROBE", &"LOGISTICS"]
const COLLAPSE_LOGISTICS := [&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"]
const VOID := [&"DIMENSIONAL_COLLAPSE", &"VOID"]
const CLOAKED := [&"STEALTH_PROBE", &"CLOAKED"]
const PHANTOM := [&"STEALTH_PROBE", &"PHANTOM"]
const CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]
const DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const GHOST := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

const Helpers := preload("res://tests/helpers.gd")

const WEAPONS := [&"QUANTUM_SPY", &"STEALTH_PROBE", &"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE"]
const GROUPS := WEAPONS + [&"CORE_SYSTEMS", &"UNIQUE_SIGNALS"]

const TOO_POOR := "Not enough resources to research this."
const COMPLETE := "Research complete: %s."
const NEMESIS := "The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked."
const VICTORY := "VICTORY! All imminent threats neutralized."
const DECIPHERED := "Decipher success. Pattern matches Mathematical sequences."
const ARTIFICIAL := "Verified technosignature — artificial origin confirmed."
const ANSWER_LINES := [DECIPHERED, ARTIFICIAL]
const MISMATCH := "Decipher mismatch — spectrogram does not fit that class. +10 detection."
const EXHAUSTED := "Analyzer exhausted on this signature."
const DETECTED := "DISASTER! A powerful civilization has detected you!"
const HUNTER_SUCCESS := "FAILURE! The Hunter tracked you down!"


# --- Set-up ---

func _game(turn := 1, resources := 10000.0) -> GameState:
	var state := GameState.new()
	state.turn = turn
	state.threats_remaining = 10
	state.resources = resources
	return state


func _rng(seed_value := 1) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _new_run(rng: RandomNumberGenerator) -> GameState:
	var state := GameState.new()
	Turn.new_game(state, rng)
	return state


## A whole turn. At detection 0 no Hunter arrives.
func _start_turn(state: GameState, rng: RandomNumberGenerator) -> void:
	state.detection = 0.0
	Turn.start(state, rng)


func _start_turns_until(state: GameState, turn: int, rng: RandomNumberGenerator) -> void:
	while state.turn < turn and not state.game_over:
		_start_turn(state, rng)


## The research step alone, a number of times.
func _advance(state: GameState, steps: int) -> void:
	for i in steps:
		Research.advance(state)


func _put_in_progress(state: GameState, upgrade: Array, progress: int, queue := []) -> void:
	state.current_research = upgrade.duplicate()
	state.research_progress = progress
	state.research_queue = queue.duplicate(true)


func _own(state: GameState, upgrades: Array) -> void:
	for upgrade in upgrades:
		state.owned_upgrades[upgrade.duplicate()] = true


## Ordinary, not powerful, at distance 50, and a natural source unless changed.
func _signal() -> SignalData:
	var result := SignalData.new()
	result.phase = &"RED_SHIFT"
	result.source = &"GAS_GIANT"
	result.signal_type = &"NATURAL"
	result.confidence = &"HIGH"
	result.distance = 50
	return result


func _add_hunter(state: GameState, remaining: int) -> void:
	var hunter := _signal()
	hunter.is_hunter = true
	hunter.is_threat = true
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = remaining
	state.current_signal = hunter


func _all_upgrades() -> Array:
	return Balance.UPGRADE_TREE.map(func(data): return [data["group"], data["id"]])


# --- Checks ---

func _messages(state: GameState, turn := -1) -> Array:
	return state.log_entries.filter(func(entry): return turn == -1 or entry["turn"] == turn) \
			.map(func(entry): return entry["message"])


## "" if queueing is refused with the reason, and changes nothing but the log line.
func _refused(state: GameState, upgrade: Array, reason: StringName, line := "") -> String:
	var expected := state.snapshot()
	var got := Research.queue_refusal(state, upgrade)
	if got != reason:
		return "%s: expected %s, got '%s'" % [upgrade, reason, got]
	if state.snapshot() != expected:
		return "%s: asking changed the state" % [upgrade]
	if line != "":
		expected["log_entries"].append({"turn": state.turn, "message": line})
	var next := Research.queue_research(state, upgrade)
	if next != &"PLAYER_ACTS":
		return "%s: refused, but returned '%s'" % [upgrade, next]
	if state.snapshot() != expected:
		return "%s: the refusal left %s, expected %s" % [upgrade, state.snapshot(), expected]
	return ""


## "" if queueing is accepted.
func _accepted(state: GameState, upgrade: Array) -> String:
	var before := state.snapshot()
	var got := Research.queue_refusal(state, upgrade)
	if got != &"":
		return "%s: refused with %s" % [upgrade, got]
	if state.snapshot() != before:
		return "%s: asking changed the state" % [upgrade]
	var next := Research.queue_research(state, upgrade)
	if next != &"PLAYER_ACTS":
		return "%s: returned '%s'" % [upgrade, next]
	return "" if state.snapshot() != before else "%s: accepted, but nothing changed" % [upgrade]


## The first problem, or "".
func _first(problems: Array) -> String:
	for problem in problems:
		if problem != "":
			return problem
	return ""


func _same(what: String, got: Variant, expected: Variant) -> String:
	return "" if got == expected else "%s: got %s, expected %s" % [what, got, expected]


## "" if resources, item in progress, progress, queue and owned set are as given.
func _check(state: GameState, moment: String, expected: Array) -> String:
	return _same(moment, [state.resources, Research.current_research(state),
			Research.research_progress(state), Research.research_queue(state),
			state.owned_upgrades.keys()], expected)


func _state_is(state: GameState, upgrade: Array, expected: StringName) -> String:
	return _same("state of %s" % [upgrade], Research.upgrade_state(state, upgrade), expected)


## "" if no upgrade has any effect on any weapon.
func _no_combined_values(state: GameState) -> String:
	for weapon in WEAPONS:
		var problem := _same("values of %s" % weapon, [
			WeaponMath.cost_reduction(weapon, state.owned_upgrades),
			WeaponMath.effectiveness_bonus(weapon, state.owned_upgrades),
			WeaponMath.detection_multiplier(weapon, state.owned_upgrades),
			WeaponMath.stability_multiplier(weapon, state.owned_upgrades),
		], [0.0, 0, 1.0, 1.0])
		if problem != "":
			return problem
	return ""


# --- The data and the sets ---

func test_upgrade_data_finds_the_entry_by_group_and_id() -> String:
	for entry in Balance.UPGRADE_TREE:
		if Research.upgrade_data([entry["group"], entry["id"]]) != entry:
			return "wrong entry for %s %s" % [entry["group"], entry["id"]]
	if not Research.upgrade_data(GHOST).is_read_only():
		return "the tree's entry could be changed through upgrade_data"
	for unknown in [[], [&"QUANTUM_SPY"], [&"QUANTUM_SPY", &"BASIC"], [&"QUANTUM_SPY", &"VOID"],
			[&"NOWHERE", &"LOGISTICS"], [&"QUANTUM_SPY", &"LOGISTICS", &"LOGISTICS"], [1, 2]]:
		if Research.upgrade_data(unknown) != {}:
			return "found an entry for %s" % [unknown]
	return ""


func test_only_basic_is_owned_and_only_the_ghost_project_hidden_at_first() -> String:
	var state := _game()
	for group in GROUPS:
		if not Research.is_owned(state, [group, &"BASIC"]):
			return "BASIC is not owned in %s" % group
	if Research.is_owned(state, [&"NOWHERE", &"BASIC"]) or Research.is_owned(state, []):
		return "something that does not exist is owned"
	for upgrade in _all_upgrades():
		if Research.is_owned(state, upgrade):
			return "%s is owned" % [upgrade]
		if Research.is_hidden(state, upgrade) != (upgrade == GHOST):
			return "is_hidden is wrong for %s" % [upgrade]
	_own(state, [PRECISION])
	return "" if Research.is_owned(state, PRECISION) else "Precision is not owned"


func test_the_same_name_in_four_groups_is_four_upgrades() -> String:  # T2
	var state := _game(1, 370.0)
	for upgrade in [SPY_LOGISTICS, PROBE_LOGISTICS, STRIKE_LOGISTICS, COLLAPSE_LOGISTICS]:
		var problem := _accepted(state, upgrade)
		if problem != "":
			return problem
	var paid := _same("resources", state.resources, 0.0)
	_advance(state, 3)
	return _first([
		paid,
		_same("owned", state.owned_upgrades.keys(), [SPY_LOGISTICS]),
		_same("cost reductions", WEAPONS.map(func(weapon):
				return WeaponMath.cost_reduction(weapon, state.owned_upgrades)), [0.18, 0.0, 0.0, 0.0]),
		_state_is(state, SPY_LOGISTICS, &"OWNED"),
		_state_is(state, PROBE_LOGISTICS, &"IN_PROGRESS"),
		_state_is(state, STRIKE_LOGISTICS, &"QUEUED"),
		_state_is(state, COLLAPSE_LOGISTICS, &"QUEUED"),
	])


func test_basic_and_unknown_upgrades_are_refused() -> String:  # T3
	var state := _game()
	for upgrade in [[&"RELATIVISTIC_STRIKE", &"BASIC"], [&"QUANTUM_SPY", &"VOID"], []]:
		var problem := _first([
			_refused(state, upgrade, &"UNKNOWN_UPGRADE"),
			_state_is(state, upgrade, &""),
			_same("values of %s" % [upgrade], Research.upgrade_values(state, upgrade), {}),
		])
		if problem != "":
			return problem
	return ""


# --- What research costs (R4, R6) ---

func test_research_takes_resources_only_when_queued() -> String:  # T4
	var plain_rng := _rng(3)
	var paying_rng := _rng(3)
	var plain := _new_run(plain_rng)
	var paying := _new_run(paying_rng)
	var problems := [
		_same("resources on turn 1", plain.resources, 857.0),
		_accepted(paying, STRIKE_LOGISTICS),
	]
	for turn in range(1, 11):
		if turn > 1:
			_start_turn(plain, plain_rng)
			_start_turn(paying, paying_rng)
		problems.append(_same("difference on turn %d" % turn, plain.resources - paying.resources, 70.0))
	problems.append(_same("resources on turn 10", plain.resources, 920.0))
	problems.append(_same("owned", paying.owned_upgrades.keys(), [STRIKE_LOGISTICS]))
	return _first(problems)


func test_queueing_pays_at_once_and_starts_the_first() -> String:  # T7
	var state := _game(8, 150.0)
	return _first([
		_accepted(state, STRIKE_LOGISTICS),
		_check(state, "after Logistics", [80.0, STRIKE_LOGISTICS, 0, [], []]),
		_accepted(state, PRECISION),
		_check(state, "after Precision", [0.0, STRIKE_LOGISTICS, 0, [PRECISION], []]),
		_same("log", state.log_entries, [
			{"turn": 8, "message": "Queued research: Logistics"},
			{"turn": 8, "message": "Queued research: Precision"},
		]),
		_same("turn", state.turn, 8),
	])


func test_queueing_changes_nothing_else() -> String:
	var state := _game(8, 150.0)
	var expected := state.snapshot()
	Research.queue_research(state, STRIKE_LOGISTICS)
	expected["resources"] = 80.0
	expected["current_research"] = STRIKE_LOGISTICS
	expected["log_entries"] = [{"turn": 8, "message": "Queued research: Logistics"}]
	return _same("state", state.snapshot(), expected)


func test_queueing_needs_exactly_the_price() -> String:  # T8
	var state := _game(1, 69.9)
	var problem := _refused(state, STRIKE_LOGISTICS, &"NOT_ENOUGH_RESOURCES", TOO_POOR)
	if problem != "":
		return problem
	state.resources = 70.0
	return _first([
		_accepted(state, STRIKE_LOGISTICS),
		_same("resources", state.resources, 0.0),
		_same("ending", Endings.check(state), false),
	])


func test_each_upgrade_takes_its_own_price() -> String:
	var total := 0.0
	for upgrade in _all_upgrades():
		var price: int = Research.upgrade_data(upgrade)["price"]
		var state := _game(1, price)
		Research.reveal_ghost_project(state)
		_own(state, _all_upgrades().filter(func(other): return other != upgrade))
		var problem := _first([_accepted(state, upgrade), _same("%s" % [upgrade], state.resources, 0.0)])
		if problem != "":
			return problem
		total += price
	return _same("all prices", total, 3400.0)


func test_queueing_is_refused_for_each_reason() -> String:  # T9
	var state := _game()
	Research.queue_research(state, STRIKE_LOGISTICS)
	Research.queue_research(state, SPY_LOGISTICS)
	_own(state, [COLLAPSE_LOGISTICS])
	var ended := _game()
	ended.game_over = true
	var unstarted := GameState.new()
	unstarted.resources = 10000.0
	return _first([
		_refused(state, STRIKE_LOGISTICS, &"ALREADY_QUEUED"),
		_refused(state, SPY_LOGISTICS, &"ALREADY_QUEUED"),
		_refused(state, COLLAPSE_LOGISTICS, &"ALREADY_OWNED"),
		_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED"),
		_refused(state, GHOST, &"HIDDEN"),
		_refused(ended, STRIKE_LOGISTICS, &"GAME_OVER"),
		_refused(unstarted, STRIKE_LOGISTICS, &"GAME_OVER"),
	])


func test_a_prerequisite_must_be_finished() -> String:  # T10
	var state := _game()
	_put_in_progress(state, STRIKE_LOGISTICS, 0, [PRECISION])
	var problems := [_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED")]
	for progress in [0, 2]:
		_put_in_progress(state, PRECISION, progress)
		problems.append(_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED"))
	_advance(state, 1)
	problems.append(_accepted(state, SILENT))
	return _first(problems)


func test_the_first_reason_that_applies_is_given() -> String:  # T18
	var state := _game(1, 0.0)
	_put_in_progress(state, STRIKE_LOGISTICS, 0, [SPY_LOGISTICS])
	_own(state, [CLOAKED])
	var hidden_and_owned := _game(1, 0.0)
	_own(hidden_and_owned, [GHOST])
	var owned_and_queued := _game(1, 0.0)
	_own(owned_and_queued, [SILENT])
	_put_in_progress(owned_and_queued, SILENT, 0)
	var queued_without_prerequisite := _game(1, 0.0)
	_put_in_progress(queued_without_prerequisite, SILENT, 0)
	var ended := _game(1, 0.0)
	ended.game_over = true
	return _first([
		_refused(state, GHOST, &"HIDDEN"),
		_refused(state, SPY_LOGISTICS, &"ALREADY_QUEUED"),
		_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED"),
		_refused(ended, [&"QUANTUM_SPY", &"VOID"], &"GAME_OVER"),
		_refused(state, CLOAKED, &"ALREADY_OWNED"),
		_refused(hidden_and_owned, GHOST, &"HIDDEN"),
		_refused(owned_and_queued, SILENT, &"ALREADY_OWNED"),
		_refused(queued_without_prerequisite, SILENT, &"ALREADY_QUEUED"),
	])


func test_a_waiting_choice_does_not_stop_research() -> String:  # T20
	for waiting in ["failed strike", "anomaly"]:
		var state := _game(1, 850.0)
		var event: SignalData = null
		if waiting == "anomaly":
			event = Anomalies.create(&"GHOST_SIGNAL", _rng())
			state.active_event = event
			state.current_signal = event
		else:
			state.failure_choice_pending = true
			state.failed_weapon = &"RELATIVISTIC_STRIKE"
		var problem := _first([
			_accepted(state, PRECISION),
			_check(state, "after queueing", [770.0, PRECISION, 0, [], []]),
			_same("the anomaly waits", state.active_event == event, true),
			_same("the choice waits", state.failure_choice_pending, event == null),
			_same("failed weapon", state.failed_weapon, &"RELATIVISTIC_STRIKE" if event == null else &""),
			_same("turn", state.turn, 1),
		])
		if problem != "":
			return "%s: %s" % [waiting, problem]
	return ""


func test_nothing_is_refunded_when_the_game_ends() -> String:  # T42
	var state := _game(12, 850.0)
	for upgrade in [STRIKE_LOGISTICS, PRECISION, SPY_LOGISTICS]:
		Research.queue_research(state, upgrade)
	var paid := _same("resources before", state.resources, 605.0)
	state.threats_remaining = 0
	return _first([
		paid,
		_same("the game ends", Endings.check(state), true),
		_same("resources after", state.resources, 605.0),
	])


# --- Progress (R7) ---

func test_the_example_of_the_spec() -> String:  # T11
	var rng := _rng()
	var state := _new_run(rng)
	var both := [STRIKE_LOGISTICS, PRECISION]
	var problems := [
		_check(state, "turn 1, start", [857.0, [], 0, [], []]),
		_accepted(state, STRIKE_LOGISTICS),
		_accepted(state, PRECISION),
		_check(state, "turn 1, after", [707.0, STRIKE_LOGISTICS, 0, [PRECISION], []]),
	]
	# Each turn as it starts.
	for row in [
		[714.0, STRIKE_LOGISTICS, 1, [PRECISION], []],
		[721.0, STRIKE_LOGISTICS, 2, [PRECISION], []],
		[728.0, PRECISION, 0, [], [STRIKE_LOGISTICS]],
		[735.0, PRECISION, 1, [], [STRIKE_LOGISTICS]],
		[742.0, PRECISION, 2, [], [STRIKE_LOGISTICS]],
		[749.0, [], 0, [], both],
		[556.0, SILENT, 1, [], both],
		[563.0, SILENT, 2, [], both],
		[570.0, [], 0, [], both + [SILENT]],
	]:
		_start_turn(state, rng)
		problems.append(_check(state, "turn %d, start" % state.turn, row))
		if state.turn == 5:
			problems.append(_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED"))
		if state.turn == 7:
			problems.append(_accepted(state, SILENT))
			problems.append(_check(state, "turn 7, after", [549.0, SILENT, 0, [], both]))
	problems.append(_same("turn", state.turn, 10))
	# Anomalies may have added lines of their own.
	problems.append(_same("research lines", state.log_entries.filter(
			func(entry): return entry["message"].contains("esearch")), [
		{"turn": 1, "message": "Queued research: Logistics"},
		{"turn": 1, "message": "Queued research: Precision"},
		{"turn": 4, "message": "Research complete: Logistics."},
		{"turn": 7, "message": "Research complete: Precision."},
		{"turn": 7, "message": "Queued research: Silent"},
		{"turn": 10, "message": "Research complete: Silent."},
	]))
	return _first(problems)


func test_waiting_items_finish_three_turns_apart() -> String:  # T12
	var state := _game(5, 850.0)
	var rng := _rng()
	var items := [STRIKE_LOGISTICS, PRECISION, SPY_LOGISTICS]
	for upgrade in items:
		Research.queue_research(state, upgrade)
	var problems := [_same("resources", state.resources, 605.0)]
	for turn in range(6, 15):
		_start_turn(state, rng)
		var done := 3 if turn >= 14 else 2 if turn >= 11 else 1 if turn >= 8 else 0
		problems.append(_same("owned on turn %d" % turn, state.owned_upgrades.keys(), items.slice(0, done)))
	return _first(problems)


func test_no_turn_is_lost_between_two_items() -> String:  # T13
	for second_turn in [7, 8]:
		var state := _game(5)
		var rng := _rng()
		Research.queue_research(state, STRIKE_LOGISTICS)
		_start_turns_until(state, second_turn, rng)
		var first_owned := state.owned_upgrades.has(STRIKE_LOGISTICS)
		Research.queue_research(state, PRECISION)
		_start_turns_until(state, 10, rng)
		var too_early := state.owned_upgrades.has(PRECISION)
		_start_turn(state, rng)
		var problem := _first([
			_same("the first is owned", first_owned, second_turn == 8),
			_same("the second is owned on turn 10", too_early, false),
			_same("the second is owned on turn 11", state.owned_upgrades.has(PRECISION), true),
		])
		if problem != "":
			return "queued on turn %d: %s" % [second_turn, problem]
	return ""


func test_reconnaissance_makes_no_progress() -> String:  # T15
	var state := _game(5, 850.0)
	state.current_signal = _signal()
	Research.queue_research(state, STRIKE_LOGISTICS)
	var refusal := Reconnaissance.use_refusal(state, &"STEALTH_PROBE")
	Reconnaissance.use(state, &"STEALTH_PROBE", _rng())
	return _first([
		_same("refusal of the probe", refusal, &""),
		_check(state, "after the probe", [720.0, STRIKE_LOGISTICS, 0, [], []]),
	])


# --- What detection the upgrades leave alone ---

## "Hostile" of reconnaissance.md, a threat at distance 50.
func _hostile() -> SignalData:
	var result := _signal()
	result.phase = &"BLUE_SHIFT"
	result.source = &"HABITABLE_PLANET"
	result.signal_type = &"COMPLEX"
	result.traits.assign([&"NATURALLY_STEALTHY", &"AGGRESSIVE"])
	result.is_civilization = true
	result.is_threat = true
	return result


func test_improved_cloaking_does_not_reduce_the_rise_of_a_failure() -> String:  # T28
	var problems := []
	var powerful := _hostile()
	powerful.traits.clear()
	powerful.is_powerful = true
	for case in [
		[&"RELATIVISTIC_STRIKE", _hostile(),
				[{"randf": [0.0, 0.3]}, {"randi": [1, 100], "in": [91, 100]}]],
		[&"DIMENSIONAL_COLLAPSE", powerful,
				[{"randi": [5, 15], "in": [5, 15]}, {"randi": [1, 100], "in": [71, 100]}]],
	]:
		var state := _game(6, 850.0)
		state.current_signal = case[1]
		_own(state, [CLOAKING])
		problems.append(_same("%s" % case[0],
				Strikes.strike(state, case[0], Helpers.rng_for(case[2])), &"CHOICE_PENDING"))
		problems.append(_same("detection after %s" % case[0], state.detection, 20.0))
	return _first(problems)


func test_the_spys_upgrades_say_nothing_of_detection() -> String:  # T60
	var tooltips := {
		&"LOGISTICS": "Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%.",
		&"ADVANCED": "Enhanced quantum arrays: +10% effectiveness, sharper intel.",
		&"SINGULARITY": "Singularity emitters: +20% effectiveness (stacks), elite suppression.",
	}
	var prices := {&"LOGISTICS": 95, &"ADVANCED": 150, &"SINGULARITY": 400}
	var problems := []
	var seen := []
	for upgrade in Balance.UPGRADE_TREE:
		if upgrade["group"] != &"QUANTUM_SPY":
			continue
		var id: StringName = upgrade["id"]
		seen.append(id)
		problems.append(_same("%s: has a detection multiplier" % id,
				upgrade.has("detection_multiplier"), false))
		problems.append(_same("%s: speaks of detection" % id, str(upgrade).containsn("detection"), false))
		problems.append(_same("%s: tooltip" % id, upgrade["tooltip"], tooltips[id]))
		problems.append(_same("%s: price" % id, upgrade["price"], prices[id]))
	problems.append(_same("the upgrades", seen, [&"LOGISTICS", &"ADVANCED", &"SINGULARITY"]))
	for ids in [[], [&"LOGISTICS"], [&"ADVANCED"], [&"LOGISTICS", &"ADVANCED"],
			[&"ADVANCED", &"SINGULARITY"], [&"LOGISTICS", &"ADVANCED", &"SINGULARITY"]]:
		var state := _game(6, 850.0)
		_own(state, ids.map(func(id): return [&"QUANTUM_SPY", id]))
		problems.append(_same("the multiplier with %s" % [ids],
				WeaponMath.detection_multiplier(&"QUANTUM_SPY", state.owned_upgrades), 1.0))
	return _first(problems)


func test_no_upgrade_gives_the_probe_a_detection_increase() -> String:  # T56
	var problems := []
	var all_but_ghost := _all_upgrades().filter(func(upgrade): return upgrade != GHOST)
	problems.append(_same("upgrades in the last set", all_but_ghost.size(), 15))
	for upgrades in [[], [CLOAKING], [CLOAKED, PHANTOM], all_but_ghost]:
		# Effectiveness is 30, or 53 with Cloaked and Phantom.
		for case in [[[1, 30], &"SUCCEEDED"], [[54, 100], &"FAILED"]]:
			var state := _game(6, 850.0)
			state.detection = 20.0
			state.internal_stability = 80
			state.current_signal = _hostile()
			state.current_signal.traits.clear()
			state.current_signal.is_powerful = true
			_own(state, upgrades)
			Reconnaissance.use(state, &"STEALTH_PROBE",
					Helpers.rng_for([{"randi": [1, 100], "in": case[0]}]))
			var what := " with %s, hit roll %s" % [upgrades, case[0]]
			problems.append(_same("state" + what, state.recon_states[&"STEALTH_PROBE"], case[1]))
			problems.append(_same("detection" + what, state.detection, 20.0))
	return _first(problems)


func test_probe_upgrades_say_nothing_of_detection() -> String:  # T57
	var problems := []
	for upgrade in [PROBE_LOGISTICS, CLOAKED, PHANTOM]:
		var data := Research.upgrade_data(upgrade)
		problems.append_array([
			_same("%s is in the tree" % [upgrade], data.is_empty(), false),
			_same("%s has a detection_multiplier" % [upgrade], data.has("detection_multiplier"), false),
			_same("%s mentions detection" % [upgrade], str(data).containsn("detection"), false),
		])
	problems.append_array([
		_same("Cloaked", Research.upgrade_data(CLOAKED)["tooltip"],
				"Masked probes: +8% effectiveness, improved survey intel."),
		_same("Phantom", Research.upgrade_data(PHANTOM)["tooltip"],
				"Phantom profile: +15% effectiveness (stacks), deep recon intel."),
	])
	for upgrades in [[], [CLOAKED], [CLOAKED, PHANTOM]]:
		for more in [[], [PROBE_LOGISTICS]]:
			var state := _game()
			_own(state, upgrades + more)
			problems.append(_same("multiplier with %s" % [upgrades + more],
					WeaponMath.detection_multiplier(&"STEALTH_PROBE", state.owned_upgrades), 1.0))
	return _first(problems)


func test_advanced_decoys_tooltip_says_what_a_decoy_does() -> String:  # T58
	return _same("tooltip", Research.upgrade_data(DECOYS)["tooltip"],
			"Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.")


func test_advance_without_research_changes_nothing() -> String:
	var state := _game()
	var before := state.snapshot()
	Research.advance(state)
	return _same("state", state.snapshot(), before)


# --- Effects begin on completion (R8) ---

func test_a_project_has_no_effect_before_it_is_finished() -> String:  # T16
	for upgrade in _all_upgrades():
		var other: Array = SPY_LOGISTICS if upgrade == STRIKE_LOGISTICS else STRIKE_LOGISTICS
		for waits in [false, true]:
			var state := _game()
			_add_hunter(state, 5)
			Research.reveal_ghost_project(state)
			if waits:
				_put_in_progress(state, other, 2, [upgrade])
			else:
				_put_in_progress(state, upgrade, 2)
			var problem := _first([
				_no_combined_values(state),
				_same("decoy", InternalSecurity.decoy_refusal(state), &"NOT_OWNED"),
				_same("teleport", InternalSecurity.teleport_refusal(state), &"NOT_OWNED"),
				_same("threats", state.threats_remaining, 10),
				_same("owned", Research.is_owned(state, upgrade), false),
			])
			if problem != "":
				return "%s, waiting %s: %s" % [upgrade, waits, problem]
	return ""


func test_a_finished_project_is_owned_at_once() -> String:  # T17
	for upgrade in _all_upgrades():
		var other: Array = SPY_LOGISTICS if upgrade == STRIKE_LOGISTICS else STRIKE_LOGISTICS
		var state := _game(5, 850.0)
		Research.reveal_ghost_project(state)
		_put_in_progress(state, upgrade, 2, [other])
		var expected := state.snapshot()
		expected["current_research"] = other
		expected["research_progress"] = 0
		expected["research_queue"] = []
		expected["owned_upgrades"] = {upgrade: true}
		expected["log_entries"] = [
			{"turn": 5, "message": COMPLETE % Research.upgrade_data(upgrade)["name"]}]
		if upgrade == GHOST:
			expected["threats_remaining"] = 11
			expected["log_entries"].append({"turn": 5, "message": NEMESIS})
		Research.advance(state)
		var problem := _first([
			_same("state after %s" % [upgrade], state.snapshot(), expected),
			_state_is(state, upgrade, &"OWNED"),
			_state_is(state, other, &"IN_PROGRESS"),
		])
		if problem != "":
			return problem
	return ""


func test_effects_count_for_the_signal_already_on_the_scope() -> String:  # T19
	for hunted in [false, true]:
		var state := _game(12, 850.0)
		state.current_signal = _signal()
		if hunted:
			_add_hunter(state, 5)
		var target: SignalData = state.current_signal
		_put_in_progress(state, STRIKE_LOGISTICS, 2)
		var before := WeaponMath.cost(state, &"RELATIVISTIC_STRIKE", target)
		if hunted:
			_start_turn(state, _rng())
		else:
			_advance(state, 1)
		var after := WeaponMath.cost(state, &"RELATIVISTIC_STRIKE", target)
		if state.current_signal != target or absf(before - 80.0) > 0.0001 or absf(after - 65.6) > 0.0001:
			return "Hunter %s: the cost went from %s to %s" % [hunted, before, after]
	return ""


func test_cloaking_and_void_in_a_collapse() -> String:  # T25
	for cloaking in [false, true]:
		for seed_value in range(1, 21):
			var state := _game(6, 850.0)
			state.current_signal = _signal()
			state.current_signal.distance = 0
			state.current_signal.is_powerful = true
			state.current_signal.traits.append(&"FRAGILE")
			var plain := WeaponMath.effectiveness(state, &"DIMENSIONAL_COLLAPSE", state.current_signal)
			_own(state, [VOID, CLOAKING] if cloaking else [VOID])
			var improved := WeaponMath.effectiveness(state, &"DIMENSIONAL_COLLAPSE", state.current_signal)
			var outcome := Strikes.strike(state, &"DIMENSIONAL_COLLAPSE", _rng(seed_value))
			var damage := 100 - state.universe_stability
			var problem := _first([
				_same("effectiveness", [plain, improved], [95, 100]),
				_same("outcome", outcome, &"NEXT_TURN"),
				_same("detection", state.detection, 27.0 if cloaking else 30.0),
				"" if damage >= 4 and damage <= 12 else "stability fell by %d" % damage,
			])
			if problem != "":
				return "seed %d, Cloaking %s: %s" % [seed_value, cloaking, problem]
	return ""


# --- States and values (R11) ---

func test_each_of_the_seven_states() -> String:  # T26
	# Upgrade, resources, owned, in progress, queue, state.
	for row in [
		[GHOST, 850.0, [], [], [], &"HIDDEN"],
		[SILENT, 850.0, [SILENT], [], [], &"OWNED"],
		[SILENT, 850.0, [PRECISION], SILENT, [], &"IN_PROGRESS"],
		[SILENT, 850.0, [PRECISION], CLOAKED, [SILENT], &"QUEUED"],
		[SILENT, 850.0, [], [], [], &"NEEDS_PREREQUISITE"],
		[SILENT, 199.9, [PRECISION], [], [], &"CANNOT_AFFORD"],
		[SILENT, 200.0, [PRECISION], [], [], &"AVAILABLE"],
		[STRIKE_LOGISTICS, 69.9, [], [], [], &"CANNOT_AFFORD"],
		[STRIKE_LOGISTICS, 70.0, [], [], [], &"AVAILABLE"],
		# The order, where several fit.
		[GHOST, 850.0, [GHOST], [], [], &"HIDDEN"],
		[SILENT, 850.0, [SILENT], CLOAKED, [SILENT], &"OWNED"],
		[SILENT, 0.0, [], SILENT, [], &"IN_PROGRESS"],
		[SILENT, 0.0, [], CLOAKED, [SILENT], &"QUEUED"],
		[SILENT, 0.0, [], [], [], &"NEEDS_PREREQUISITE"],
	]:
		var state := _game(1, row[1])
		_own(state, row[2])
		_put_in_progress(state, row[3], 0, row[4])
		# The end of the game leaves the states as they are.
		for over in [false, true]:
			state.game_over = over
			var before := state.snapshot()
			var problem := _first([
				_state_is(state, row[0], row[5]),
				_same("queueing is allowed", Research.queue_refusal(state, row[0]) == &"",
						row[5] == &"AVAILABLE" and not over),
				_same("state after asking", state.snapshot(), before),
			])
			if problem != "":
				return "%s, over %s: %s" % [row, over, problem]
	return ""


func test_the_values_beside_the_state() -> String:  # T27
	var state := _game()
	var problems := [
		_check(state, "idle", [10000.0, [], 0, [], []]),
		_same("number of turns", Research.research_turns(), 3),
	]
	for upgrade in [PRECISION, STRIKE_LOGISTICS, SPY_ADVANCED]:
		Research.queue_research(state, upgrade)
	# Item in progress, progress, queue, turns left.
	for row in [
		[PRECISION, 0, [STRIKE_LOGISTICS, SPY_ADVANCED], 3],
		[PRECISION, 1, [STRIKE_LOGISTICS, SPY_ADVANCED], 2],
		[PRECISION, 2, [STRIKE_LOGISTICS, SPY_ADVANCED], 1],
		[STRIKE_LOGISTICS, 0, [SPY_ADVANCED], 3],
	]:
		problems.append(_same("in progress", [Research.current_research(state),
				Research.research_progress(state), Research.research_queue(state)], row.slice(0, 3)))
		for upgrade in _all_upgrades():
			problems.append(_same("turns left of %s" % [upgrade],
					Research.upgrade_values(state, upgrade)["turns_left"],
					row[3] if upgrade == row[0] else 0))
		problems.append(_same("Silent", Research.upgrade_values(state, SILENT),
				{"name": "Silent", "price": 200, "prerequisite_name": "Precision", "turns_left": 0}))
		_advance(state, 1)
	problems.append(_same("Logistics", Research.upgrade_values(_game(), STRIKE_LOGISTICS),
			{"name": "Logistics", "price": 70, "prerequisite_name": "Basic", "turns_left": 0}))
	return _first(problems)


func test_the_state_shares_no_array_with_the_caller() -> String:
	var state := _game()
	var first := STRIKE_LOGISTICS.duplicate()
	var second := PRECISION.duplicate()
	Research.queue_research(state, first)
	Research.queue_research(state, second)
	var before := state.snapshot()
	first[1] = &"VOID"
	second[1] = &"VOID"
	Research.current_research(state)[1] = &"VOID"
	var queue := Research.research_queue(state)
	queue[0][1] = &"VOID"
	queue.clear()
	if state.snapshot() != before:
		return "the state changed: %s" % state.snapshot()
	_advance(state, 6)
	return _same("owned", state.owned_upgrades.keys(), [STRIKE_LOGISTICS, PRECISION])


# --- The defensive technologies (R12) ---

func test_decoys_and_teleport_need_their_finished_upgrade() -> String:  # T29
	var state := _game(6, 850.0)
	_add_hunter(state, 5)
	_own(state, [CLOAKING])
	var problems := [
		_same("decoy without", InternalSecurity.decoy_refusal(state), &"NOT_OWNED"),
		_same("teleport without", InternalSecurity.teleport_refusal(state), &"NOT_OWNED"),
	]
	_put_in_progress(state, DECOYS, 2)
	_advance(state, 1)
	problems.append(_same("decoys on finishing", state.decoys, 0))
	InternalSecurity.build_decoy(state)
	problems.append(_same("decoys built", state.decoys, 1))
	_put_in_progress(state, TELEPORT, 2)
	_advance(state, 1)
	problems.append(_same("Hunter and teleport on finishing",
			[state.hunter_active, state.teleport_used], [true, false]))
	problems.append(_same("teleport", InternalSecurity.emergency_teleport(state), &"NEXT_TURN"))
	problems.append(_same("Hunter and teleport after its use",
			[state.hunter_active, state.teleport_used], [false, true]))
	return _first(problems)


func test_new_game_takes_the_decoys_away() -> String:  # T30
	var state := _game(6, 850.0)
	_own(state, [DECOYS])
	InternalSecurity.build_decoy(state)
	var built := state.decoys
	Turn.new_game(state, _rng())
	var refusal := InternalSecurity.decoy_refusal(state)
	InternalSecurity.build_decoy(state)
	return _first([
		_same("built", built, 1),
		_same("refusal", refusal, &"NOT_OWNED"),
		_same("decoys", state.decoys, 0),
	])


# --- The ghost project (R13) ---

func test_the_ghost_project_adds_its_threat_on_finishing() -> String:  # T31
	var rng := _rng()
	var state := _new_run(rng)
	var problems := [
		_state_is(state, GHOST, &"HIDDEN"),
		_refused(state, GHOST, &"HIDDEN"),
	]
	var expected := state.snapshot()
	expected["revealed_upgrades"] = {GHOST: true}
	Research.reveal_ghost_project(state)
	problems.append_array([
		_same("state after the reveal", state.snapshot(), expected),
		_state_is(state, GHOST, &"AVAILABLE"),
		_accepted(state, GHOST),
		_same("resources", state.resources, 807.0),
		_same("threats when queued", state.threats_remaining, 8),
	])
	_start_turns_until(state, 3, rng)
	problems.append(_same("threats on turn 3", state.threats_remaining, 8))
	problems.append(_state_is(state, GHOST, &"IN_PROGRESS"))
	_start_turn(state, rng)
	problems.append(_state_is(state, GHOST, &"OWNED"))
	problems.append(_same("threats on turn 4", state.threats_remaining, 9))
	return _first(problems)


func test_new_game_hides_the_ghost_project_again() -> String:  # T32
	for researched in [false, true]:
		var rng := _rng()
		var state := _new_run(rng)
		Research.reveal_ghost_project(state)
		if researched:
			Research.queue_research(state, GHOST)
			_start_turns_until(state, 4, rng)
			if not Research.is_owned(state, GHOST):
				return "not owned on turn 4"
		Turn.new_game(state, rng)
		var problem := _first([
			_state_is(state, GHOST, &"HIDDEN"),
			_refused(state, GHOST, &"HIDDEN"),
			_same("owned", Research.is_owned(state, GHOST), false),
			_same("threats", state.threats_remaining, 8),
			_same("hidden in the tree", Research.upgrade_data(GHOST)["hidden"], true),
		])
		if problem != "":
			return "researched %s: %s" % [researched, problem]
	return ""


func test_a_reveal_stays_in_its_own_game() -> String:  # T33
	var a := Game.new(_rng())
	a.new_game()
	Research.reveal_ghost_project(a.state)
	var b := Game.new(_rng())
	b.new_game()
	return _first([
		_state_is(a.state, GHOST, &"AVAILABLE"),
		_state_is(b.state, GHOST, &"HIDDEN"),
	])


func test_the_ghost_project_adds_one_threat_once() -> String:  # T34
	var state := _game(4, 10000.0)
	Research.reveal_ghost_project(state)
	_put_in_progress(state, GHOST, 1, [STRIKE_LOGISTICS])
	_advance(state, 1)
	var problems := [_same("threats after one step", state.threats_remaining, 10)]
	_advance(state, 1)
	problems.append_array([
		_same("threats after two steps", state.threats_remaining, 11),
		_check(state, "after two steps", [10000.0, STRIKE_LOGISTICS, 0, [], [GHOST]]),
		_same("lines", _messages(state), ["Research complete: Decode Ghost Signal.", NEMESIS]),
		_same("Hunter", state.hunter_active, false),
		_refused(state, GHOST, &"ALREADY_OWNED"),
	])
	_advance(state, 3)
	problems.append(_same("threats at the end", state.threats_remaining, 11))
	problems.append(_same("Nemesis lines", _messages(state).count(NEMESIS), 1))
	return _first(problems)


func test_revealing_again_changes_nothing() -> String:  # T35
	var state := _game()
	Research.reveal_ghost_project(state)
	for expected in [&"AVAILABLE", &"QUEUED", &"IN_PROGRESS", &"OWNED"]:
		match expected:
			&"QUEUED":
				Research.queue_research(state, STRIKE_LOGISTICS)
				Research.queue_research(state, GHOST)
			&"IN_PROGRESS", &"OWNED":
				_advance(state, 3)
		var before := state.snapshot()
		Research.reveal_ghost_project(state)
		var problem := _first([
			_state_is(state, GHOST, expected),
			_same("%s: state after the second reveal" % expected, state.snapshot(), before),
		])
		if problem != "":
			return problem
	return ""


func test_log_lines_are_plain_and_nothing_is_rolled() -> String:  # T36
	var game := Game.new(_rng())
	game.state.turn = 1
	var rolls := game.rng.state
	Research.reveal_ghost_project(game.state)
	game.state.resources = 69.9
	game.queue_research(STRIKE_LOGISTICS)
	game.state.resources = 120.0
	game.queue_research(STRIKE_LOGISTICS)
	game.queue_research(GHOST)
	_advance(game.state, 6)
	for message: String in _messages(game.state):
		if message.contains("<") or message.contains("["):
			return "markup in: %s" % message
	return _first([
		_same("lines", _messages(game.state), [
			"Not enough resources to research this.",
			"Queued research: Logistics",
			"Queued research: Decode Ghost Signal",
			"Research complete: Logistics.",
			"Research complete: Decode Ghost Signal.",
			NEMESIS,
		]),
		_same("rng.state", game.rng.state, rolls),
	])


# --- Finishing on a turn that decides the game ---

## Turn 12, one threat left, which a Relativistic Strike is sure to destroy, and the
## ghost project in progress.
func _last_threat(progress: int) -> GameState:
	var state := _game(12, 850.0)
	state.threats_remaining = 1
	state.internal_stability = 100
	state.secret_police_active = true
	Research.reveal_ghost_project(state)
	_put_in_progress(state, GHOST, progress)
	var target := _signal()
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.is_civilization = true
	target.is_threat = true
	target.traits.append(&"FRAGILE")
	state.current_signal = target
	return state


func test_the_ghost_project_can_take_back_a_victory() -> String:  # T38
	for seed_value in range(1, 21):
		for progress in [2, 1]:
			var state := _last_threat(progress)
			var rng := _rng(seed_value)
			var outcome := Strikes.strike(state, &"RELATIVISTIC_STRIKE", rng)
			var problems := [
				_same("after the strike", [outcome, state.threats_remaining, state.game_over],
						[&"NEXT_TURN", 0, false]),
			]
			Turn.after_action(state, outcome, rng)
			var lines := _messages(state, 13)
			var finished: bool = progress == 2
			problems.append_array([
				_same("turn", state.turn, 13),
				_same("over", state.game_over, not finished),
				_same("ending", state.ending, &"" if finished else &"MISSION_COMPLETE"),
				_same("threats", state.threats_remaining, 1 if finished else 0),
				_same("owned", Research.is_owned(state, GHOST), finished),
				_same("victory line", lines.has(VICTORY), not finished),
				_same("Nemesis line", lines.has(NEMESIS), finished),
			])
			if finished:
				problems.append(_same("the line before it",
						lines[lines.find(NEMESIS) - 1], "Research complete: Decode Ghost Signal."))
			var problem := _first(problems)
			if problem != "":
				return "seed %d, progress %d: %s" % [seed_value, progress, problem]
	return ""


func test_a_victory_taken_back_can_be_a_defeat() -> String:  # T39
	for seed_value in range(1, 21):
		var state := _last_threat(2)
		var rng := _rng(seed_value)
		Strikes.strike(state, &"RELATIVISTIC_STRIKE", rng)
		state.detection = 100.0
		Turn.start(state, rng)
		var problem := _first([
			_same("threats", state.threats_remaining, 1),
			_same("ending", [state.game_over, state.ending], [true, &"DETECTED"]),
		])
		if problem != "":
			return "seed %d: %s" % [seed_value, problem]
	return ""


func test_the_teleport_finished_too_late() -> String:  # T40
	var state := _game(12, 850.0)
	_add_hunter(state, 1)
	_own(state, [CLOAKING, DECOYS])
	_put_in_progress(state, TELEPORT, 2)
	Turn.start(state, _rng())
	var lines := _messages(state, 13)
	var places := ["Research complete: Emergency Teleport.", HUNTER_SUCCESS, DETECTED].map(
			func(line): return lines.find(line))
	var problems := [
		_same("owned", Research.is_owned(state, TELEPORT), true),
		_same("ending", [state.turn, state.game_over, state.ending], [13, true, &"DETECTED"]),
		"" if places[0] >= 0 and places[0] < places[1] and places[1] < places[2] \
				else "the lines are %s" % [lines],
	]
	var before := state.snapshot()
	problems.append(_same("refusal", InternalSecurity.teleport_refusal(state), &"GAME_OVER"))
	InternalSecurity.emergency_teleport(state)
	problems.append(_same("state after trying", state.snapshot(), before))
	return _first(problems)


func test_an_upgrade_finished_by_the_teleports_turn() -> String:  # T41
	for seed_value in range(1, 1000):
		var state := _game(12, 850.0)
		_add_hunter(state, 5)
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"
		_own(state, [CLOAKING, DECOYS, TELEPORT])
		_put_in_progress(state, VOID, 2)
		var rng := _rng(seed_value)
		Turn.after_action(state, InternalSecurity.emergency_teleport(state), rng)
		if state.active_event != null or state.hunter_active:
			continue
		return _first([
			_same("turn", state.turn, 13),
			_same("the choice is pending", state.failure_choice_pending, true),
			_same("Void is owned", Research.is_owned(state, VOID), true),
			_same("bonus", WeaponMath.effectiveness_bonus(&"DIMENSIONAL_COLLAPSE", state.owned_upgrades), 12),
			_same("multiplier", WeaponMath.stability_multiplier(&"DIMENSIONAL_COLLAPSE", state.owned_upgrades), 0.85),
		])
	return "no seed found"


# --- Right answers on the frequency analyzer (R7, R8, R13) ---

## The signal M of analyzer.md: MATHEMATICAL is right and SIMPLE is wrong.
func _m() -> SignalData:
	var result := SignalData.new()
	result.phase = &"BLUE_SHIFT"
	result.source = &"HABITABLE_PLANET"
	result.signal_type = &"MATHEMATICAL"
	result.distance = 42
	result.threat_level = 57
	result.range_error = 3
	result.confidence = &"MODERATE"
	result.is_civilization = true
	return result


func _put_m_on_scope(state: GameState) -> void:
	state.active_event = null
	state.current_signal = _m()


## The state that the spec gives for T43 to T55, with M on the scope.
func _analyzer_game(turn := 6, resources := 500.0) -> Game:
	var game := Game.new(_rng())
	game.state.turn = turn
	game.state.threats_remaining = 10
	game.state.resources = resources
	game.state.detection = 20.0
	_put_m_on_scope(game.state)
	return game


## Starts the next turn, with M on the scope whatever it brought.
func _next_turn_with_m(game: Game) -> void:
	_start_turn(game.state, game.rng)
	_put_m_on_scope(game.state)


## Submits the answer through the game. "" if exactly these fields changed, to these
## values, exactly these lines were logged, and nothing was rolled.
func _answer(game: Game, answer: StringName, changes: Dictionary, lines: Array) -> String:
	var state := game.state
	var target := state.current_signal
	var rolls := game.rng.state
	var expected := state.snapshot()
	expected.merge(changes, true)
	for line in lines:
		expected["log_entries"].append({"turn": state.turn, "message": line})
	var outcome := game.submit_analyzer_answer(answer)
	var after := state.snapshot()
	var problems := [_same("outcome of %s" % answer, outcome, &"PLAYER_ACTS")]
	for field in expected:
		problems.append(_same("%s after %s" % [field, answer], after[field], expected[field]))
	problems.append(_same("the same signal", state.current_signal == target, true))
	problems.append(_same("rng.state", game.rng.state, rolls))
	return _first(problems)


## The right answer to M, with what it changes in research and the lines after its own.
func _right(game: Game, changes := {}, lines := []) -> String:
	var all := {"analyzer_verified": true}
	all.merge(changes)
	return _answer(game, &"MATHEMATICAL", all, ANSWER_LINES + lines)


func test_a_right_answer_takes_one_turn_off() -> String:  # T43
	for progress in [0, 1]:
		for queue in [[], [STRIKE_LOGISTICS, SPY_LOGISTICS]]:
			var game := _analyzer_game()
			_put_in_progress(game.state, PRECISION, progress, queue)
			var problem := _first([
				_right(game, {"research_progress": progress + 1}),
				_check(game.state, "after", [500.0, PRECISION, progress + 1, queue, []]),
				_same("turns left", Research.upgrade_values(game.state, PRECISION)["turns_left"],
						2 - progress),
				_state_is(game.state, PRECISION, &"IN_PROGRESS"),
			])
			if problem != "":
				return "progress %d, queue %s: %s" % [progress, queue, problem]
	return ""


func test_a_right_answer_finishes_a_project_on_its_last_turn() -> String:  # T44
	for waits in [false, true]:
		var game := _analyzer_game()
		var state := game.state
		_put_in_progress(state, PRECISION, 2, [STRIKE_LOGISTICS, SPY_LOGISTICS] if waits else [])
		var next: Array = STRIKE_LOGISTICS if waits else []
		var queue: Array = [SPY_LOGISTICS] if waits else []
		var problem := _first([
			_right(game, {
				"current_research": next, "research_progress": 0, "research_queue": queue,
				"owned_upgrades": {PRECISION: true},
			}, ["Research complete: Precision."]),
			_check(state, "after", [500.0, next, 0, queue, [PRECISION]]),
			_state_is(state, PRECISION, &"OWNED"),
			_same("turns left of the next",
					Research.upgrade_values(state, STRIKE_LOGISTICS)["turns_left"], 3 if waits else 0),
			_same("log", state.log_entries, [
				{"turn": 6, "message": DECIPHERED},
				{"turn": 6, "message": ARTIFICIAL},
				{"turn": 6, "message": "Research complete: Precision."},
			]),
		])
		if problem != "":
			return "others wait %s: %s" % [waits, problem]
	return ""


func test_a_right_answer_without_a_project_is_not_kept() -> String:  # T45
	var game := _analyzer_game()
	var state := game.state
	var problems := [
		_right(game),
		_check(state, "after the answer", [500.0, [], 0, [], []]),
		_same("threats", state.threats_remaining, 10),
		_same("lines", _messages(state), ANSWER_LINES),
		_accepted(state, STRIKE_LOGISTICS),
		_check(state, "after queueing", [430.0, STRIKE_LOGISTICS, 0, [], []]),
	]
	for row in [
		[437.0, STRIKE_LOGISTICS, 1, [], []],
		[444.0, STRIKE_LOGISTICS, 2, [], []],
		[451.0, [], 0, [], [STRIKE_LOGISTICS]],
	]:
		_start_turn(state, game.rng)
		problems.append(_check(state, "turn %d" % state.turn, row))
	problems.append(_same("last turn", state.turn, 9))
	return _first(problems)


func test_a_right_answer_moves_the_ghost_project() -> String:  # T46
	var early := _analyzer_game()
	Research.reveal_ghost_project(early.state)
	_put_in_progress(early.state, GHOST, 1, [STRIKE_LOGISTICS])
	var last := _analyzer_game()
	Research.reveal_ghost_project(last.state)
	_put_in_progress(last.state, GHOST, 2, [STRIKE_LOGISTICS])
	return _first([
		_right(early, {"research_progress": 2}),
		_same("threats from progress 1", early.state.threats_remaining, 10),
		_right(last, {
			"current_research": STRIKE_LOGISTICS, "research_progress": 0, "research_queue": [],
			"owned_upgrades": {GHOST: true}, "threats_remaining": 11,
		}, ["Research complete: Decode Ghost Signal.", NEMESIS]),
		_state_is(last.state, GHOST, &"OWNED"),
		_same("turn, Hunter and over", [last.state.turn, last.state.hunter_active,
				last.state.game_over], [6, false, false]),
	])


func test_an_upgrade_from_a_right_answer_counts_at_once() -> String:  # T47
	for progress in [2, 1]:
		var game := _analyzer_game()
		var state := game.state
		var target: SignalData = state.current_signal
		target.distance = 50
		_put_in_progress(state, STRIKE_LOGISTICS, progress)
		var before := WeaponMath.cost(state, &"RELATIVISTIC_STRIKE", target)
		game.submit_analyzer_answer(&"MATHEMATICAL")
		var after := WeaponMath.cost(state, &"RELATIVISTIC_STRIKE", target)
		var expected := 65.6 if progress == 2 else 80.0
		if absf(before - 80.0) > 0.0001 or absf(after - expected) > 0.0001:
			return "progress %d: the cost went from %s to %s" % [progress, before, after]
		var problem := _first([
			_same("verified", state.analyzer_verified, true),
			_same("the same signal", state.current_signal == target, true),
			_same("turn", state.turn, 6),
		])
		if problem != "":
			return "progress %d: %s" % [progress, problem]
	return ""


func test_a_right_answer_counts_for_what_is_in_progress_then() -> String:  # T48
	var a := _analyzer_game()
	var problems := [
		_accepted(a.state, STRIKE_LOGISTICS),
		_right(a, {"research_progress": 1}),
		_check(a.state, "(a)", [430.0, STRIKE_LOGISTICS, 1, [], []]),
	]
	for answer_first in [false, true]:
		var game := _analyzer_game()
		_put_in_progress(game.state, PRECISION, 2)
		_next_turn_with_m(game)
		problems.append(_check(game.state, "turn 7", [507.0, [], 0, [], [PRECISION]]))
		if answer_first:
			problems.append(_right(game))
		problems.append(_accepted(game.state, STRIKE_LOGISTICS))
		if not answer_first:
			problems.append(_right(game, {"research_progress": 1}))
		problems.append(_check(game.state, "(c)" if answer_first else "(b)",
				[437.0, STRIKE_LOGISTICS, 0 if answer_first else 1, [], [PRECISION]]))
	var d := _analyzer_game()
	_put_in_progress(d.state, PRECISION, 1)
	problems.append_array([
		_accepted(d.state, STRIKE_LOGISTICS),
		_right(d, {"research_progress": 2}),
		_check(d.state, "(d)", [430.0, PRECISION, 2, [STRIKE_LOGISTICS], []]),
	])
	return _first(problems)


## Notes the moment for each upgrade that is owned and was not when last asked.
func _note_owned(state: GameState, moments: Dictionary, moment: String) -> void:
	for upgrade in state.owned_upgrades:
		if not moments.has(upgrade):
			moments[upgrade] = "%s %d" % [moment, state.turn]


func test_when_a_project_finishes_with_right_answers() -> String:  # T49
	var four := [SPY_LOGISTICS, PROBE_LOGISTICS, STRIKE_LOGISTICS, COLLAPSE_LOGISTICS]
	# Case, upgrades queued on turn 5, turns with a right answer, whether the answer on
	# turn 5 comes before the queueing, the last turn, when each is first owned.
	for row in [
		["a", [STRIKE_LOGISTICS], [], false, 8, ["start 8"]],
		["b", [STRIKE_LOGISTICS], [5], false, 8, ["start 7"]],
		["c", [STRIKE_LOGISTICS], [6], false, 8, ["start 7"]],
		["d", [STRIKE_LOGISTICS], [7], false, 8, ["answer 7"]],
		["e", [STRIKE_LOGISTICS], [5, 6], false, 8, ["answer 6"]],
		["f", [STRIKE_LOGISTICS], [5, 7], false, 8, ["start 7"]],
		["g", [STRIKE_LOGISTICS], [6, 7], false, 8, ["start 7"]],
		["h", [STRIKE_LOGISTICS], [5], true, 8, ["start 8"]],
		["i", four, [5, 6, 7, 8, 9, 10, 11], false, 11,
				["answer 6", "start 8", "answer 9", "start 11"]],
	]:
		var game := _analyzer_game(5, 850.0)
		var state := game.state
		var moments := {}
		var problems := []
		if row[3]:
			problems.append(_right(game))
		for upgrade in row[1]:
			problems.append(_accepted(state, upgrade))
		_note_owned(state, moments, "queueing")
		while true:
			if row[2].has(state.turn) and not state.analyzer_verified:
				game.submit_analyzer_answer(&"MATHEMATICAL")
				problems.append(_same("verified", state.analyzer_verified, true))
				_note_owned(state, moments, "answer")
			if state.turn >= row[4]:
				break
			_next_turn_with_m(game)
			_note_owned(state, moments, "start")
		problems.append(_same("order", moments.keys(), row[1]))
		problems.append(_same("moments", moments.values(), row[5]))
		var problem := _first(problems)
		if problem != "":
			return "(%s): %s" % [row[0], problem]
	return ""


func test_the_second_example_of_the_spec() -> String:  # T50
	var game := Game.new(_rng())
	game.new_game()
	var state := game.state
	_put_m_on_scope(state)
	var both := [STRIKE_LOGISTICS, PRECISION]
	var problems := [
		_check(state, "turn 1, start", [857.0, [], 0, [], []]),
		_accepted(state, STRIKE_LOGISTICS),
		_accepted(state, PRECISION),
		_check(state, "turn 1, both queued", [707.0, STRIKE_LOGISTICS, 0, [PRECISION], []]),
	]
	# Each turn: at the start, and after the answer.
	for rows in [
		[[], [707.0, STRIKE_LOGISTICS, 1, [PRECISION], []]],
		[[714.0, STRIKE_LOGISTICS, 2, [PRECISION], []], [714.0, PRECISION, 0, [], [STRIKE_LOGISTICS]]],
		[[721.0, PRECISION, 1, [], [STRIKE_LOGISTICS]], [721.0, PRECISION, 2, [], [STRIKE_LOGISTICS]]],
		[[728.0, [], 0, [], both], [528.0, SILENT, 1, [], both]],
		[[535.0, SILENT, 2, [], both], [535.0, [], 0, [], both + [SILENT]]],
	]:
		if rows[0] != []:
			_next_turn_with_m(game)
			problems.append(_check(state, "turn %d, start" % state.turn, rows[0]))
		if state.turn == 4:
			problems.append(_accepted(state, SILENT))
			problems.append(_check(state, "turn 4, Silent queued", [528.0, SILENT, 0, [], both]))
		problems.append(_same("answer", game.submit_analyzer_answer(&"MATHEMATICAL"), &"PLAYER_ACTS"))
		problems.append(_check(state, "turn %d, answer" % state.turn, rows[1]))
	problems.append(_same("turn", state.turn, 5))
	# Anomalies may have added lines of their own.
	problems.append(_same("research lines", state.log_entries.filter(
			func(entry): return entry["message"].contains("esearch")), [
		{"turn": 1, "message": "Queued research: Logistics"},
		{"turn": 1, "message": "Queued research: Precision"},
		{"turn": 2, "message": "Research complete: Logistics."},
		{"turn": 4, "message": "Research complete: Precision."},
		{"turn": 4, "message": "Queued research: Silent"},
		{"turn": 5, "message": "Research complete: Silent."},
	]))
	return _first(problems)


func test_a_right_answer_opens_the_next_upgrade() -> String:  # T51
	var game := _analyzer_game()
	var state := game.state
	_put_in_progress(state, PRECISION, 2)
	return _first([
		_refused(state, SILENT, &"PREREQUISITE_NOT_OWNED"),
		_right(game, {"current_research": [], "research_progress": 0,
				"owned_upgrades": {PRECISION: true}}, ["Research complete: Precision."]),
		_state_is(state, SILENT, &"AVAILABLE"),
		_accepted(state, SILENT),
		_check(state, "after queueing", [300.0, SILENT, 0, [], [PRECISION]]),
		_same("turn", state.turn, 6),
	])


func test_wrong_and_repeated_answers_do_nothing_to_research() -> String:  # T52
	var game := _analyzer_game()
	_put_in_progress(game.state, PRECISION, 0)
	var problems := [
		_answer(game, &"SIMPLE", {"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH]),
		_same("progress after a wrong answer", game.state.research_progress, 0),
		_right(game, {"research_progress": 1}),
		_same("refusal", Analyzer.answer_refusal(game.state, &"MATHEMATICAL"), &"ALREADY_VERIFIED"),
		_answer(game, &"MATHEMATICAL", {}, []),
		_same("progress at the end", game.state.research_progress, 1),
	]
	var second := _analyzer_game()
	_put_in_progress(second.state, PRECISION, 2)
	problems.append_array([
		_answer(second, &"SIMPLE", {"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH]),
		_answer(second, &"SIMPLE", {"analyzer_attempts_left": 0, "detection": 40.0},
				[MISMATCH, EXHAUSTED]),
		_check(second.state, "two wrong answers", [500.0, PRECISION, 2, [], []]),
	])
	return _first(problems)


## The two callers of an advance do the same to every field but the answer's own.
func test_a_right_answer_does_what_the_research_step_does() -> String:  # T53
	var upgrades := _all_upgrades()
	if upgrades.size() != 16:
		return "%d upgrades" % upgrades.size()
	for upgrade in upgrades:
		var other: Array = SPY_LOGISTICS if upgrade == STRIKE_LOGISTICS else STRIKE_LOGISTICS
		for progress in [0, 1, 2]:
			var stepped := _analyzer_game()
			var answered := _analyzer_game()
			for game in [stepped, answered]:
				Research.reveal_ghost_project(game.state)
				_put_in_progress(game.state, upgrade, progress, [other])
			Research.advance(stepped.state)
			answered.submit_analyzer_answer(&"MATHEMATICAL")
			var expected := stepped.state.snapshot()
			expected["analyzer_verified"] = true
			expected["log_entries"] = ANSWER_LINES.map(
					func(line): return {"turn": 6, "message": line}) + expected["log_entries"]
			var row := [500.0, other, 0, [], [upgrade]] if progress == 2 \
					else [500.0, upgrade, progress + 1, [other], []]
			var problem := _first([
				_check(stepped.state, "the research step", row),
				_check(answered.state, "the right answer", row),
				_same("state", answered.state.snapshot(), expected),
				_same("rng.state", answered.rng.state, stepped.rng.state),
			])
			if problem != "":
				return "%s, progress %d: %s" % [upgrade, progress, problem]
	return ""


func test_no_project_finishes_by_an_answer_while_a_choice_is_pending() -> String:  # T54
	for seed_value in range(1, 21):
		var game := _analyzer_game()
		game.rng.seed = seed_value
		var state := game.state
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"
		_put_in_progress(state, VOID, 2)
		var problem := _first([
			_same("refusal", Analyzer.answer_refusal(state, &"MATHEMATICAL"), &"CHOICE_PENDING"),
			_answer(game, &"MATHEMATICAL", {}, []),
			_check(state, "after the answer", [500.0, VOID, 2, [], []]),
			_same("the choice is pending", state.failure_choice_pending, true),
			_same("outcome of waiting", game.choose_after_failure(&"WAIT_IT_OUT"), &"NEXT_TURN"),
			_same("turn", state.turn, 7),
			_check(state, "turn 7", [507.0, [], 0, [], [VOID]]),
			_same("completion line", _messages(state, 7).count("Research complete: Void."), 1),
			_same("completion line on turn 6", _messages(state, 6).has("Research complete: Void."), false),
		])
		if problem != "":
			return "seed %d: %s" % [seed_value, problem]
	return ""


func test_a_right_answer_on_the_last_threat() -> String:  # T55
	# Case, progress, threats after the answer, over, ending, threats on turn 13, owned,
	# the turns with the Nemesis line.
	for row in [
		["a", 1, 1, false, &"", 1, true, [13]],
		["b", 2, 2, false, &"", 1, true, [12]],
		["c", 0, 1, true, &"MISSION_COMPLETE", 0, false, []],
	]:
		for seed_value in range(1, 21):
			var game := Game.new(_rng(seed_value))
			var state := _last_threat(row[1])
			state.current_signal.signal_type = &"MATHEMATICAL"
			game.state = state
			var problems := [
				_same("answer", game.submit_analyzer_answer(&"MATHEMATICAL"), &"PLAYER_ACTS"),
				_same("verified", state.analyzer_verified, true),
				_same("after the answer", [state.turn, state.game_over, state.threats_remaining],
						[12, false, row[2]]),
				_same("strike", game.use_weapon(&"RELATIVISTIC_STRIKE"), &"NEXT_TURN"),
				_same("after the strike", [state.turn, state.game_over, state.ending,
						state.threats_remaining, Research.is_owned(state, GHOST)],
						[13, row[3], row[4], row[5], row[6]]),
				_same("turns of the Nemesis line", state.log_entries.filter(
						func(entry): return entry["message"] == NEMESIS).map(
						func(entry): return entry["turn"]), row[7]),
				_same("victory line", _messages(state, 13).has(VICTORY), row[3]),
			]
			var problem := _first(problems)
			if problem != "":
				return "(%s), seed %d: %s" % [row[0], seed_value, problem]
	return ""
