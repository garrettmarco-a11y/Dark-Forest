extends RefCounted
## Tests of scripts/sim/research.gd against hub/specs/research_and_upgrades.md.
## The numbers and texts are written out here on purpose, so that a wrong constant
## is noticed. A turn is played by _start_turn, as the turn order is not built here.
## T1 and T37 are in the tests of the balance. Left for the orders that build the
## turn, the weapons, internal security and New Game: T4 to T6, T14 to T16, T19, T21
## to T25, T28 to T30, and the parts of T2, T11, T32 and T36 that need them.

const STRIKE_LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const SILENT := [&"RELATIVISTIC_STRIKE", &"SILENT"]
const SPY_LOGISTICS := [&"QUANTUM_SPY", &"LOGISTICS"]
const PROBE_LOGISTICS := [&"STEALTH_PROBE", &"LOGISTICS"]
const COLLAPSE_LOGISTICS := [&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"]
const CLOAKED := [&"STEALTH_PROBE", &"CLOAKED"]
const GHOST := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

const GROUPS := [
	&"QUANTUM_SPY", &"STEALTH_PROBE", &"RELATIVISTIC_STRIKE",
	&"DIMENSIONAL_COLLAPSE", &"CORE_SYSTEMS", &"UNIQUE_SIGNALS",
]

const TOO_FEW_RP := "Not enough research points!"
const TOO_FEW_UP := "Not enough Upgrade Points to purchase this."
const NEMESIS := "The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked."


func _game(turn := 1, rp := 100.0, up := 10000.0) -> GameState:
	var state := GameState.new()
	state.turn = turn
	state.research_points = rp
	state.upgrade_points = up
	return state


## The next turn, as far as research goes: income (R4), then progress (R7).
func _start_turn(state: GameState) -> void:
	state.turn += 1
	state.research_points += 0.5
	state.upgrade_points += 8.0
	Research.advance(state)


func _start_turns_until(state: GameState, turn: int) -> void:
	while state.turn < turn:
		_start_turn(state)


func _messages(state: GameState) -> Array:
	return state.log_entries.map(func(entry): return entry["message"])


## "" if the action is refused with the reason, and changes nothing but the log line.
func _refused(state: GameState, action: StringName, upgrade: Array, reason: StringName,
		line := "") -> String:
	var label := "%s %s" % [action, upgrade]
	var expected := state.snapshot()
	var got := _ask(state, action, upgrade)
	if got != reason:
		return "%s: expected %s, got '%s'" % [label, reason, got]
	if state.snapshot() != expected:
		return "%s: asking changed the state" % label
	if line != "":
		expected["log_entries"].append({"turn": state.turn, "message": line})
	var next := _act(state, action, upgrade)
	if next != &"PLAYER_ACTS":
		return "%s: refused, but returned '%s'" % [label, next]
	if state.snapshot() != expected:
		return "%s: the refusal left %s, expected %s" % [label, state.snapshot(), expected]
	return ""


## "" if the action is accepted.
func _accepted(state: GameState, action: StringName, upgrade: Array) -> String:
	var label := "%s %s" % [action, upgrade]
	var before := state.snapshot()
	var got := _ask(state, action, upgrade)
	if got != &"":
		return "%s: refused with %s" % [label, got]
	if state.snapshot() != before:
		return "%s: asking changed the state" % label
	var next := _act(state, action, upgrade)
	if next != &"PLAYER_ACTS":
		return "%s: returned '%s'" % [label, next]
	if state.snapshot() == before:
		return "%s: accepted, but nothing changed" % label
	return ""


func _ask(state: GameState, action: StringName, upgrade: Array) -> StringName:
	return Research.queue_refusal(state, upgrade) if action == &"queue" \
			else Research.buy_refusal(state, upgrade)


func _act(state: GameState, action: StringName, upgrade: Array) -> StringName:
	return Research.queue_research(state, upgrade) if action == &"queue" \
			else Research.buy_upgrade(state, upgrade)


## The first problem, or "".
func _first(problems: Array) -> String:
	for problem in problems:
		if problem != "":
			return problem
	return ""


## "" if RP, UP, item in progress, progress and queue are as given.
func _check(state: GameState, moment: String, expected: Array) -> String:
	var got := [state.research_points, state.upgrade_points, Research.current_research(state),
			Research.research_progress(state), Research.research_queue(state)]
	return "" if got == expected else "%s: expected %s, got %s" % [moment, expected, got]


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


func test_only_basic_is_bought_and_only_the_ghost_project_hidden_at_first() -> String:
	var state := _game()
	for group in GROUPS:
		if not Research.is_bought(state, [group, &"BASIC"]):
			return "BASIC is not bought in %s" % group
	if Research.is_bought(state, [&"NOWHERE", &"BASIC"]) or Research.is_bought(state, []):
		return "something that does not exist is bought"
	for entry in Balance.UPGRADE_TREE:
		var upgrade := [entry["group"], entry["id"]]
		if Research.is_bought(state, upgrade):
			return "%s is bought" % [upgrade]
		if Research.is_hidden(state, upgrade) != (upgrade == GHOST):
			return "is_hidden is wrong for %s" % [upgrade]
	state.bought_upgrades[PRECISION] = true
	return "" if Research.is_bought(state, PRECISION) else "Precision is not bought"


func test_the_same_name_in_four_groups_is_four_upgrades() -> String:  # T2
	var state := _game(1, 23.0)
	var all := [STRIKE_LOGISTICS, SPY_LOGISTICS, PROBE_LOGISTICS, COLLAPSE_LOGISTICS]
	for upgrade in all:
		var problem := _accepted(state, &"queue", upgrade)
		if problem != "":
			return problem
	if state.research_points != 0.0:
		return "RP left: %s" % state.research_points
	_start_turns_until(state, 4)
	var bought := _accepted(state, &"buy", STRIKE_LOGISTICS)
	if bought != "":
		return bought
	for upgrade in all:
		if Research.is_bought(state, upgrade) != (upgrade == STRIKE_LOGISTICS):
			return "is_bought is wrong for %s" % [upgrade]
	return ""


func test_basic_and_unknown_upgrades_are_refused() -> String:  # T3
	var state := _game()
	for upgrade in [[&"RELATIVISTIC_STRIKE", &"BASIC"], [&"QUANTUM_SPY", &"VOID"], []]:
		var problem := _first([
			_refused(state, &"queue", upgrade, &"UNKNOWN_UPGRADE"),
			_refused(state, &"buy", upgrade, &"UNKNOWN_UPGRADE"),
		])
		if problem != "":
			return problem
		if Research.upgrade_state(state, upgrade) != &"":
			return "%s has a state" % [upgrade]
	return ""


# --- Queueing ---

func test_queueing_pays_at_once_and_starts_the_first() -> String:  # T7
	var state := _game(8, 9.0, 94.0)
	var problem := _first([
		_accepted(state, &"queue", STRIKE_LOGISTICS),
		_check(state, "after Logistics", [5.0, 94.0, STRIKE_LOGISTICS, 0, []]),
	])
	if problem != "":
		return problem
	problem = _first([
		_accepted(state, &"queue", PRECISION),
		_check(state, "after Precision", [0.0, 94.0, STRIKE_LOGISTICS, 0, [PRECISION]]),
	])
	if problem != "":
		return problem
	if state.log_entries != [
		{"turn": 8, "message": "Queued research: Logistics"},
		{"turn": 8, "message": "Queued research: Precision"},
	]:
		return "log: %s" % [state.log_entries]
	return "" if state.turn == 8 else "the turn changed"


func test_queueing_changes_nothing_else() -> String:
	var state := _game(8, 9.0, 94.0)
	var expected := state.snapshot()
	Research.queue_research(state, STRIKE_LOGISTICS)
	expected["research_points"] = 5.0
	expected["current_research"] = STRIKE_LOGISTICS
	expected["log_entries"] = [{"turn": 8, "message": "Queued research: Logistics"}]
	return "" if state.snapshot() == expected else "got %s" % state.snapshot()


func test_queueing_needs_exactly_the_cost() -> String:  # T8
	var state := _game(1, 3.5)
	var problem := _refused(state, &"queue", STRIKE_LOGISTICS, &"NOT_ENOUGH_RESEARCH_POINTS", TOO_FEW_RP)
	if problem != "":
		return problem
	state.research_points = 4.0
	problem = _accepted(state, &"queue", STRIKE_LOGISTICS)
	if problem != "":
		return problem
	return "" if state.research_points == 0.0 else "RP left: %s" % state.research_points


func test_queueing_is_refused_for_each_reason() -> String:  # T9
	var state := _game()
	Research.queue_research(state, STRIKE_LOGISTICS)
	Research.queue_research(state, SPY_LOGISTICS)
	state.unlocked_upgrades[PROBE_LOGISTICS] = true
	state.unlocked_upgrades[COLLAPSE_LOGISTICS] = true
	state.bought_upgrades[COLLAPSE_LOGISTICS] = true
	var problem := _first([
		_refused(state, &"queue", STRIKE_LOGISTICS, &"ALREADY_QUEUED"),
		_refused(state, &"queue", SPY_LOGISTICS, &"ALREADY_QUEUED"),
		_refused(state, &"queue", PROBE_LOGISTICS, &"ALREADY_RESEARCHED"),
		_refused(state, &"queue", COLLAPSE_LOGISTICS, &"ALREADY_BOUGHT"),
		_refused(state, &"queue", SILENT, &"PREREQUISITE_NOT_BOUGHT"),
		_refused(state, &"queue", GHOST, &"HIDDEN"),
	])
	if problem != "":
		return problem
	state.unlocked_upgrades[PRECISION] = true
	problem = _refused(state, &"queue", SILENT, &"PREREQUISITE_NOT_BOUGHT")
	if problem != "":
		return problem
	var ended := _game()
	ended.game_over = true
	return _refused(ended, &"queue", STRIKE_LOGISTICS, &"GAME_OVER")


func test_buying_the_prerequisite_allows_the_next() -> String:  # T10
	var state := _game()
	state.unlocked_upgrades[PRECISION] = true
	return _first([
		_refused(state, &"queue", SILENT, &"PREREQUISITE_NOT_BOUGHT"),
		_accepted(state, &"buy", PRECISION),
		_accepted(state, &"queue", SILENT),
	])


func test_the_first_reason_that_applies_is_given() -> String:
	# Both actions, each with every later check failing too.
	var state := _game(1, 0.0, 0.0)
	var problem := _first([
		_refused(state, &"queue", SILENT, &"PREREQUISITE_NOT_BOUGHT"),
		_refused(state, &"buy", SILENT, &"NOT_RESEARCHED"),
	])
	if problem != "":
		return problem
	state.current_research = SILENT.duplicate()
	problem = _refused(state, &"queue", SILENT, &"ALREADY_QUEUED")
	if problem != "":
		return problem
	state.unlocked_upgrades[SILENT] = true
	problem = _first([
		_refused(state, &"queue", SILENT, &"ALREADY_RESEARCHED"),
		_refused(state, &"buy", SILENT, &"PREREQUISITE_NOT_BOUGHT"),
	])
	if problem != "":
		return problem
	state.bought_upgrades[SILENT] = true
	state.bought_upgrades[GHOST] = true
	problem = _first([
		_refused(state, &"queue", SILENT, &"ALREADY_BOUGHT"),
		_refused(state, &"buy", SILENT, &"ALREADY_BOUGHT"),
		_refused(state, &"queue", GHOST, &"HIDDEN"),
		_refused(state, &"buy", GHOST, &"HIDDEN"),
	])
	if problem != "":
		return problem
	state.game_over = true
	return _first([
		_refused(state, &"queue", [], &"GAME_OVER"),
		_refused(state, &"buy", [], &"GAME_OVER"),
	])


func test_before_the_first_new_game_both_actions_are_refused() -> String:
	var state := GameState.new()
	state.research_points = 100.0
	state.upgrade_points = 1000.0
	state.unlocked_upgrades[PRECISION] = true
	return _first([
		_refused(GameState.new(), &"queue", STRIKE_LOGISTICS, &"GAME_OVER"),
		_refused(GameState.new(), &"buy", STRIKE_LOGISTICS, &"GAME_OVER"),
		_refused(state, &"queue", STRIKE_LOGISTICS, &"GAME_OVER"),
		_refused(state, &"buy", PRECISION, &"GAME_OVER"),
	])


# --- Progress ---

func test_the_example_of_the_spec() -> String:  # T11
	var state := GameState.new()
	_start_turns_until(state, 8)
	var problem := _check(state, "turn 8, start", [9.0, 94.0, [], 0, []])
	if problem != "":
		return problem
	Research.queue_research(state, STRIKE_LOGISTICS)
	Research.queue_research(state, PRECISION)
	problem = _check(state, "turn 8, after", [0.0, 94.0, STRIKE_LOGISTICS, 0, [PRECISION]])
	if problem != "":
		return problem
	for row in [
		[9, [0.5, 102.0, STRIKE_LOGISTICS, 1, [PRECISION]]],
		[10, [1.0, 110.0, STRIKE_LOGISTICS, 2, [PRECISION]]],
		[11, [1.5, 118.0, PRECISION, 0, []]],
	]:
		_start_turn(state)
		problem = _check(state, "turn %d, start" % row[0], row[1])
		if problem != "":
			return problem
	problem = _accepted(state, &"buy", STRIKE_LOGISTICS)
	if problem != "":
		return problem
	problem = _check(state, "turn 11, after", [1.5, 48.0, PRECISION, 0, []])
	if problem != "":
		return problem
	for row in [
		[12, [2.0, 56.0, PRECISION, 1, []]],
		[13, [2.5, 64.0, PRECISION, 2, []]],
		[14, [3.0, 72.0, [], 0, []]],
	]:
		_start_turn(state)
		problem = _check(state, "turn %d, start" % row[0], row[1])
		if problem != "":
			return problem
	problem = _refused(state, &"buy", PRECISION, &"NOT_ENOUGH_UPGRADE_POINTS", TOO_FEW_UP)
	if problem != "":
		return problem
	_start_turn(state)
	problem = _check(state, "turn 15, start", [3.5, 80.0, [], 0, []])
	if problem != "":
		return problem
	problem = _accepted(state, &"buy", PRECISION)
	if problem != "":
		return problem
	problem = _check(state, "turn 15, after", [3.5, 0.0, [], 0, []])
	if problem != "":
		return problem
	# The whole log, which is also T36 for these lines.
	var expected := [
		{"turn": 8, "message": "Queued research: Logistics"},
		{"turn": 8, "message": "Queued research: Precision"},
		{"turn": 11, "message": "Research complete: Logistics. Ready to purchase."},
		{"turn": 11, "message": "Purchased upgrade: Logistics"},
		{"turn": 14, "message": "Research complete: Precision. Ready to purchase."},
		{"turn": 14, "message": TOO_FEW_UP},
		{"turn": 15, "message": "Purchased upgrade: Precision"},
	]
	return "" if state.log_entries == expected else "log: %s" % [state.log_entries]


func test_waiting_items_complete_three_turns_apart() -> String:  # T12
	var state := _game(5)
	var items := [CLOAKED, STRIKE_LOGISTICS, SPY_LOGISTICS]
	for upgrade in items:
		Research.queue_research(state, upgrade)
	for turn in range(6, 16):
		_start_turn(state)
		var done := clampi((turn - 5) / 3, 0, 3)
		if state.unlocked_upgrades.keys() != items.slice(0, done):
			return "turn %d: unlocked %s" % [turn, state.unlocked_upgrades.keys()]
	return ""


func test_no_turn_is_lost_between_two_items() -> String:  # T13
	for second_turn in [7, 8]:
		var state := _game(5)
		Research.queue_research(state, STRIKE_LOGISTICS)
		_start_turns_until(state, second_turn)
		if state.unlocked_upgrades.has(STRIKE_LOGISTICS) != (second_turn == 8):
			return "the first item is wrong on turn %d" % second_turn
		Research.queue_research(state, PRECISION)
		_start_turns_until(state, 10)
		if state.unlocked_upgrades.has(PRECISION):
			return "queued on turn %d: completed before turn 11" % second_turn
		_start_turn(state)
		if not state.unlocked_upgrades.has(PRECISION):
			return "queued on turn %d: not complete on turn 11" % second_turn
	return ""


func test_advance_without_research_changes_nothing() -> String:
	var state := _game()
	var before := state.snapshot()
	Research.advance(state)
	return "" if state.snapshot() == before else "got %s" % state.snapshot()


func test_advance_adds_no_income_and_buys_nothing() -> String:
	var state := _game(5, 4.0, 30.0)
	Research.queue_research(state, STRIKE_LOGISTICS)
	var expected := state.snapshot()
	for i in 3:
		Research.advance(state)
	expected["current_research"] = []
	expected["unlocked_upgrades"] = {STRIKE_LOGISTICS: true}
	expected["log_entries"].append(
			{"turn": 5, "message": "Research complete: Logistics. Ready to purchase."})
	return "" if state.snapshot() == expected else "got %s" % state.snapshot()


# --- Buying ---

func test_buying_needs_exactly_the_cost() -> String:  # T17
	var state := _game(3, 5.0, 69.0)
	state.unlocked_upgrades[STRIKE_LOGISTICS] = true
	var problem := _refused(state, &"buy", STRIKE_LOGISTICS, &"NOT_ENOUGH_UPGRADE_POINTS", TOO_FEW_UP)
	if problem != "":
		return problem
	state.upgrade_points = 70.0
	var expected := state.snapshot()
	problem = _accepted(state, &"buy", STRIKE_LOGISTICS)
	if problem != "":
		return problem
	expected["upgrade_points"] = 0.0
	expected["bought_upgrades"] = {STRIKE_LOGISTICS: true}
	expected["log_entries"].append({"turn": 3, "message": "Purchased upgrade: Logistics"})
	return "" if state.snapshot() == expected else "got %s" % state.snapshot()


func test_buying_is_refused_for_each_reason() -> String:  # T18
	var state := _game()
	Research.queue_research(state, STRIKE_LOGISTICS)
	state.unlocked_upgrades[SPY_LOGISTICS] = true
	state.bought_upgrades[SPY_LOGISTICS] = true
	state.unlocked_upgrades[SILENT] = true
	state.unlocked_upgrades[GHOST] = true
	var problem := _first([
		_refused(state, &"buy", PRECISION, &"NOT_RESEARCHED"),
		_refused(state, &"buy", STRIKE_LOGISTICS, &"NOT_RESEARCHED"),
		_refused(state, &"buy", SPY_LOGISTICS, &"ALREADY_BOUGHT"),
		_refused(state, &"buy", SILENT, &"PREREQUISITE_NOT_BOUGHT"),
		_refused(state, &"buy", GHOST, &"HIDDEN"),
	])
	if problem != "":
		return problem
	var ended := _game()
	ended.unlocked_upgrades[PRECISION] = true
	ended.game_over = true
	return _refused(ended, &"buy", PRECISION, &"GAME_OVER")


func test_a_waiting_choice_does_not_stop_research() -> String:  # T20
	for waiting in ["failed strike", "anomaly"]:
		var state := _game()
		state.unlocked_upgrades[PRECISION] = true
		var event: SignalData = null
		if waiting == "anomaly":
			event = SignalData.new()
			event.is_event = true
			event.anomaly_type = &"GHOST_SIGNAL"
			state.active_event = event
		else:
			state.failure_choice_pending = true
			state.failed_weapon = &"RELATIVISTIC_STRIKE"
		var problem := _first([
			_accepted(state, &"queue", STRIKE_LOGISTICS),
			_accepted(state, &"buy", PRECISION),
		])
		if problem != "":
			return "%s: %s" % [waiting, problem]
		if state.active_event != event or state.turn != 1 \
				or state.failure_choice_pending != (event == null) \
				or state.failed_weapon != (&"RELATIVISTIC_STRIKE" if event == null else &""):
			return "%s: the choice is no longer waiting" % waiting
	return ""


# --- States and the status line ---

func test_each_of_the_eight_states() -> String:  # T26
	var logistics := {STRIKE_LOGISTICS: true}
	var precision := {PRECISION: true}
	var silent := {SILENT: true}
	# Upgrade, RP, unlocked, bought, in progress, queue, state.
	for row in [
		[GHOST, 100.0, {}, {}, [], [], &"HIDDEN"],
		[SILENT, 100.0, {}, silent, [], [], &"BOUGHT"],
		[SILENT, 100.0, silent, precision, [], [], &"READY_TO_BUY"],
		[SILENT, 100.0, silent, {}, [], [], &"UNLOCKED_NEEDS_PREREQUISITE"],
		[SILENT, 100.0, {}, precision, SILENT, [], &"IN_RESEARCH"],
		[SILENT, 100.0, {}, precision, CLOAKED, [SILENT], &"IN_RESEARCH"],
		[SILENT, 100.0, {}, {}, [], [], &"NEEDS_PREREQUISITE"],
		[SILENT, 14.5, {}, precision, [], [], &"NOT_ENOUGH_RP"],
		[SILENT, 15.0, {}, precision, [], [], &"AVAILABLE"],
		# The order, where several fit.
		[GHOST, 100.0, {GHOST: true}, {GHOST: true}, [], [], &"HIDDEN"],
		[STRIKE_LOGISTICS, 100.0, logistics, logistics, [], [], &"BOUGHT"],
		[SILENT, 0.0, {}, {}, SILENT, [], &"IN_RESEARCH"],
		[SILENT, 0.0, silent, precision, SILENT, [], &"READY_TO_BUY"],
		[SILENT, 0.0, {}, {}, [], [], &"NEEDS_PREREQUISITE"],
	]:
		var state := _game(1, row[1], 0.0)
		state.unlocked_upgrades = row[2].duplicate()
		state.bought_upgrades = row[3].duplicate()
		state.current_research = row[4].duplicate()
		state.research_queue = row[5].duplicate()
		var before := state.snapshot()
		# The end of the game leaves the states as they are.
		for over in [false, true]:
			state.game_over = over
			var got := Research.upgrade_state(state, row[0])
			if got != row[6]:
				return "%s: got '%s'" % [row, got]
		state.game_over = false
		if state.snapshot() != before:
			return "%s: asking changed the state" % [row]
	return ""


func test_the_values_of_the_status_line() -> String:  # T27
	var state := _game()
	var problem := _check(state, "idle", [100.0, 10000.0, [], 0, []])
	if problem != "":
		return problem
	Research.queue_research(state, STRIKE_LOGISTICS)
	problem = _check(state, "one item", [96.0, 10000.0, STRIKE_LOGISTICS, 0, []])
	if problem != "":
		return problem
	Research.queue_research(state, PRECISION)
	Research.queue_research(state, CLOAKED)
	_start_turn(state)
	problem = _check(state, "three items", [83.5, 10008.0, STRIKE_LOGISTICS, 1, [PRECISION, CLOAKED]])
	if problem != "":
		return problem
	return "" if Research.research_turns() == 3 else "wrong number of turns"


func test_the_state_shares_no_array_with_the_caller() -> String:
	var state := _game()
	var first := STRIKE_LOGISTICS.duplicate()
	var second := PRECISION.duplicate()
	Research.queue_research(state, first)
	Research.queue_research(state, second)
	state.unlocked_upgrades[CLOAKED] = true
	var bought := CLOAKED.duplicate()
	Research.buy_upgrade(state, bought)
	var before := state.snapshot()
	first[1] = &"VOID"
	second[1] = &"VOID"
	bought[1] = &"VOID"
	Research.current_research(state)[1] = &"VOID"
	var queue := Research.research_queue(state)
	queue[0][1] = &"VOID"
	queue.clear()
	if state.snapshot() != before or not Research.is_bought(state, CLOAKED):
		return "the state changed: %s" % state.snapshot()
	return ""


# --- The ghost project ---

func test_the_ghost_project_can_be_researched_once_revealed() -> String:  # T31
	var state := _game()
	if Research.upgrade_state(state, GHOST) != &"HIDDEN":
		return "not hidden at first"
	var problem := _refused(state, &"queue", GHOST, &"HIDDEN")
	if problem != "":
		return problem
	var expected := state.snapshot()
	expected["revealed_upgrades"] = {GHOST: true}
	Research.reveal_ghost_project(state)
	if state.snapshot() != expected:
		return "revealing left %s" % state.snapshot()
	if Research.is_hidden(state, GHOST) or Research.upgrade_state(state, GHOST) != &"AVAILABLE":
		return "not available after the reveal"
	problem = _accepted(state, &"queue", GHOST)
	if problem != "":
		return problem
	if state.research_points != 99.0:
		return "RP: %s" % state.research_points
	_start_turns_until(state, 3)
	if state.unlocked_upgrades.has(GHOST):
		return "complete after two turns"
	_start_turn(state)
	return "" if state.unlocked_upgrades.has(GHOST) else "not complete after three turns"


func test_a_reset_hides_the_ghost_project_again() -> String:  # T32
	for buy in [false, true]:
		var state := _game()
		Research.reveal_ghost_project(state)
		if buy:
			Research.queue_research(state, GHOST)
			_start_turns_until(state, 4)
			var problem := _accepted(state, &"buy", GHOST)
			if problem != "":
				return problem
		state.reset()
		state.turn = 1
		if Research.upgrade_state(state, GHOST) != &"HIDDEN":
			return "not hidden after the reset"
		var refused := _refused(state, &"queue", GHOST, &"HIDDEN")
		if refused != "":
			return refused
		if state.unlocked_upgrades.has(GHOST) or Research.is_bought(state, GHOST):
			return "still unlocked or bought after the reset"
		for entry in Balance.UPGRADE_TREE:
			if entry["id"] == &"DECODE_GHOST_SIGNAL" and entry.get("hidden") != true:
				return "the tree no longer says hidden"
	return ""


func test_a_reveal_stays_in_its_own_game() -> String:  # T33
	var a := _game()
	Research.reveal_ghost_project(a)
	var b := _game()
	if Research.upgrade_state(a, GHOST) != &"AVAILABLE":
		return "not revealed in the first game"
	return "" if Research.upgrade_state(b, GHOST) == &"HIDDEN" else "revealed in the second game"


func test_buying_the_ghost_project_adds_a_threat() -> String:  # T34
	var state := _game(4, 0.0, 50.0)
	Research.reveal_ghost_project(state)
	state.unlocked_upgrades[GHOST] = true
	var expected := state.snapshot()
	var problem := _accepted(state, &"buy", GHOST)
	if problem != "":
		return problem
	expected["upgrade_points"] = 0.0
	expected["threats_remaining"] = 11
	expected["bought_upgrades"] = {GHOST: true}
	expected["log_entries"] = [
		{"turn": 4, "message": "Purchased upgrade: Decode Ghost Signal"},
		{"turn": 4, "message": NEMESIS},
	]
	if state.snapshot() != expected:
		return "got %s" % state.snapshot()
	state.upgrade_points = 50.0
	return _refused(state, &"buy", GHOST, &"ALREADY_BOUGHT")


func test_revealing_again_changes_nothing() -> String:  # T35
	var state := _game()
	Research.reveal_ghost_project(state)
	for step in ["revealed", "in research", "unlocked", "bought"]:
		match step:
			"in research":
				Research.queue_research(state, GHOST)
			"unlocked":
				_start_turns_until(state, 4)
			"bought":
				Research.buy_upgrade(state, GHOST)
		var before := state.snapshot()
		Research.reveal_ghost_project(state)
		if state.snapshot() != before:
			return "%s: the second reveal changed the state" % step
	return "" if Research.upgrade_state(state, GHOST) == &"BOUGHT" else "not bought at the end"


func test_log_lines_are_plain_text() -> String:  # T36; T11 checks its own lines
	var state := _game(1, 0.5, 69.0)
	Research.queue_research(state, STRIKE_LOGISTICS)
	state.unlocked_upgrades[STRIKE_LOGISTICS] = true
	Research.buy_upgrade(state, STRIKE_LOGISTICS)
	state.research_points = 1.0
	state.upgrade_points = 120.0
	Research.buy_upgrade(state, STRIKE_LOGISTICS)
	Research.reveal_ghost_project(state)
	Research.queue_research(state, GHOST)
	_start_turns_until(state, 4)
	Research.buy_upgrade(state, GHOST)
	var expected := [
		TOO_FEW_RP,
		TOO_FEW_UP,
		"Purchased upgrade: Logistics",
		"Queued research: Decode Ghost Signal",
		"Research complete: Decode Ghost Signal. Ready to purchase.",
		"Purchased upgrade: Decode Ghost Signal",
		NEMESIS,
	]
	if _messages(state) != expected:
		return "got %s" % [_messages(state)]
	for message in _messages(state):
		if message.contains("<") or message.contains("["):
			return "markup in: %s" % message
	return ""
