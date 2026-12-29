extends RefCounted
## Tests of the turn report during a run on the play screen: T1, T3, T6, T7, T9, T12, T13,
## T16 and T18 and edge cases 1 and 5 of hub/specs/turn_report.md, whose numbers these are.
## Reports come from turns that are played by the buttons, unless a test says otherwise.
## T14 and T15, with real clicks and keys, are in test_turn_report_panel.gd. The texts are
## literals copied from the spec, "−" is U+2212.

const PanelTests := preload("res://tests/test_turn_report_panel.gd")
const FactsTests := preload("res://tests/test_turn_facts.gd")
const Fixture := PanelTests.Fixture

const REL := &"RELATIVISTIC_STRIKE"
const NOTHING_ESCALATES := {"randf": [0.45, 1.0]}
const HIT := {"randi": [1, 100], "in": [1, 90]}
const MISS := {"randi": [1, 100], "in": [91, 100]}
const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
## The buttons of the actions in FactsTests._policy(), by method and argument.
const BUTTONS := {
	["take_no_action"]: "DoNothing",
	["use_weapon", &"STEALTH_PROBE"]: "StealthProbe",
	["use_weapon", &"RELATIVISTIC_STRIKE"]: "RelativisticStrike",
	["choose_after_failure", &"EMERGENCY_COLLAPSE"]: "EmergencyCollapse",
	["choose_after_failure", &"WAIT_IT_OUT"]: "WaitItOut",
	["choose_anomaly", &"INVESTIGATE"]: "Investigate",
	["choose_anomaly", &"ATTACK"]: "Attack",
	["choose_anomaly", &"DESTROY"]: "Destroy",
	["establish_secret_police"]: "SecretPolice",
	["upgrade_scramblers"]: "Scramblers",
	["queue_research", [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]]: "RELATIVISTIC_STRIKE_LOGISTICS",
}

## Their helpers open the screen, send input and make signals and seeds.
var _panel := PanelTests.new()
var _facts := FactsTests.new()


# --- Helpers ---

## Gives the body, which may wait, a counting screen in a root window of 1280x720, whose
## scope and report are stopped. Sets the window's size back.
func _on_screen(body: Callable) -> String:
	return await _panel._on_plain(body)


## Puts the target on the scope, with the start that the spec gives for its tests and these
## draws to come. The change is made before the turn's start is marked.
func _begin(f: Fixture, target: SignalData, draws: Array, change := Callable()) -> String:
	var state := f.state
	state.resources = 850.0
	state.detection = 0.0
	state.internal_stability = 80
	state.threats_remaining = 10
	state.current_signal = target
	state.active_event = target if target.is_event else null
	if target.is_hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	if change.is_valid():
		change.call(state)
	f.screen.game.mark_turn_start()
	f.screen.redraw()
	return _draws(f, draws)


func _draws(f: Fixture, draws: Array) -> String:
	var found := _facts.Helpers.seed_for(draws)
	if found == -1:
		return "no seed fits"
	f.screen.generator.seed = found
	return ""


## "" if the report is shown at this opacity with these texts, read from its labels.
func _check_shown(f: Fixture, outcome: String, changes: String, opacity := 1.0) -> String:
	var problem := _panel._check(f, true, opacity)
	if problem != "":
		return problem
	if f.text("ReportOutcome") != outcome:
		return "the outcome is '%s', not '%s'" % [f.text("ReportOutcome"), outcome]
	if f.text("ReportChanges") != changes:
		return "the changes are '%s', not '%s'" % [f.text("ReportChanges"), changes]
	if not f.find("ReportOutcome").is_visible_in_tree() \
			or f.find("ReportChanges").is_visible_in_tree() != (changes != ""):
		return "a label is shown that should not be, or the reverse"
	return ""


func _check_none(f: Fixture) -> String:
	if f.screen.game.turn_facts != null:
		return "turn_facts is not null"
	return _panel._check(f, false)


## Presses a button that ends the turn, and compares the report.
func _end_turn(f: Fixture, button: String, outcome: String, changes: String) -> String:
	var turn := f.state.turn
	var problem := f.press(button)
	if problem == "" and f.state.turn != turn + 1:
		problem = "the turn went from %d to %d" % [turn, f.state.turn]
	return problem if problem != "" else _check_shown(f, outcome, changes)


## Presses a button that leaves the turn open, after which there is no report.
func _stay_in_turn(f: Fixture, button: String) -> String:
	var turn := f.state.turn
	var problem := f.press(button)
	if problem == "" and f.state.turn != turn:
		problem = "%s ended the turn" % button
	return problem if problem != "" else _check_none(f)


## A turn with a harmless signal in which nothing happens.
func _quiet_turn(f: Fixture) -> String:
	var problem := _begin(f, _facts._signal(false), [NOTHING_ESCALATES, _facts.NO_ANOMALY])
	return problem if problem != "" \
			else _end_turn(f, "DoNothing", "No action taken.", "Resources: +7 res")


## Prints the report as the labels on the screen have it.
func _print_report(f: Fixture, what: String) -> void:
	print("  turn report, %s: %s | %s" % [what, f.text("ReportOutcome").replace("\n", " / "),
			f.text("ReportChanges").replace("\n", " / ")])


# --- Texts of turns played on the screen ---

func test_t1_a_hit() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(true),
				[_facts.NO_RISE, HIT, _facts.SALVAGE_40, _facts.NO_ANOMALY])
		if problem == "":
			problem = _end_turn(f, "RelativisticStrike",
					"Relativistic Strike hit: a threat was destroyed.",
					"Resources: −33 res\nLatent threats: −1")
		_print_report(f, "a hit")
		return problem)


func test_t3_a_miss_and_then_waiting() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(true), [_facts.NO_RISE, MISS,
				{"randf": [0.0, 0.55]}, _facts.NO_GROWTH, _facts.NO_ANOMALY])
		if problem == "":
			problem = _stay_in_turn(f, "RelativisticStrike")
		if problem == "" and not f.state.failure_choice_pending:
			problem = "the strike did not miss"
		if problem != "":
			return "after the strike: " + problem
		problem = _end_turn(f, "WaitItOut",
				"Relativistic Strike missed.\nYou held fire. The signal is unresolved.",
				"Resources: −73 res\nDetection: +32%\nLatent threats: +1")
		_print_report(f, "a miss, then waiting")
		return problem)


func test_t6_a_spared_signal() -> String:
	for threat: bool in [true, false]:
		var draws := [NOTHING_ESCALATES, _facts.NO_ANOMALY]
		if threat:
			draws = [NOTHING_ESCALATES, NOTHING_ESCALATES, _facts.NO_GROWTH, _facts.NO_ANOMALY]
		var problem := await _on_screen(func(f: Fixture) -> String:
			var found := _begin(f, _facts._signal(threat), draws)
			if found == "":
				found = _end_turn(f, "DoNothing", "No action taken.", "Resources: +7 res")
			_print_report(f, "a spared signal, a threat: %s" % threat)
			return found)
		if problem != "":
			return "threat %s: %s" % [threat, problem]
	return ""


func test_t7_the_cost_of_a_probe() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(false), [{"randi": [1, 100], "in": [1, 60]},
				NOTHING_ESCALATES, _facts.NO_ANOMALY])
		if problem == "":
			problem = _stay_in_turn(f, "StealthProbe")
		if problem == "" and f.state.recon_states[&"STEALTH_PROBE"] != &"SUCCEEDED":
			problem = "it did not succeed"
		if problem != "":
			return "after the probe: " + problem
		problem = _end_turn(f, "DoNothing", "No action taken.", "Resources: −53 res")
		_print_report(f, "a turn with a probe")
		return problem)


func test_t9_a_broadcast() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(false), [NOTHING_ESCALATES, _facts.AN_ANOMALY],
				func(state: GameState) -> void:
					_facts._add_world(state, true, &"ADVANCED")
					_facts._add_world(state, true, &"ADVANCED"))
		if problem == "":
			problem = _end_turn(f, "DoNothing", "No action taken.",
					"Resources: +7 res\nDetection: +2%\nKnown worlds broadcasting: 2")
		_print_report(f, "a turn with a broadcast")
		if problem == "" and f.state.active_event == null:
			problem = "no anomaly came"
		if problem == "" and not f.log_under(2).has(
				"Known worlds broadcasting: 2. Detection increased by 2."):
			problem = "the log does not have the same count: %s" % f.log_under(2)
		return problem)


# --- T12: no report ---

func test_t12_after_opening_the_screen() -> String:
	var fixture := Fixture.new(_panel._play._rng(1))
	var problem := _check_none(fixture)
	fixture.close()
	return problem


## A name, the signal, the draws, a change of the state, the buttons to press, whether the
## run is over then.
func _silent_rows() -> Array:
	var none := Callable()
	var hive := _facts._signal(false)
	hive.traits.append(&"HIVE_MIND")
	var full := func(state: GameState) -> void: state.detection = 100.0
	var last_threat := func(state: GameState) -> void: state.threats_remaining = 1
	var own_decoys := func(state: GameState) -> void:
		state.owned_upgrades[DECOYS_UPGRADE.duplicate()] = true
	var exposed := func(state: GameState) -> void:
		_facts._after_a_miss(state, REL)
		state.detection = 90.0
	var natural := _facts._natural()
	return [
		# SPEC GAP: T12 names a press on a strike that is only ineffective. No strike's
		# effectiveness can fall to 0 on a signal that can be paid for (weapons.md R5), so
		# the Quantum Spy on a hive mind stands for it, as in test_turn_facts.gd. A strike
		# refused for its cost has a test of its own: its button is disabled.
		["ineffective", hive, [], none, ["QuantumSpy"], false],
		["a miss", _facts._signal(true), [_facts.NO_RISE, MISS], none, ["RelativisticStrike"], false],
		["a probe", natural, [], none, ["StealthProbe"], false],
		["research", natural, [], none, ["RELATIVISTIC_STRIKE_LOGISTICS"], false],
		["scramblers", natural, [], none, ["Scramblers"], false],
		["secret police", natural, [], none, ["SecretPolice"], false],
		["retrieval team", natural, [], none, ["RetrievalTeam"], false],
		["decoy", natural, [], own_decoys, ["BuildDecoy"], false],
		["right answer", natural, [], none, ["OpenAnalyzer", "NATURAL"], false],
		["wrong answer", natural, [], none, ["OpenAnalyzer", "BROADCAST"], false],
		# Endings by the action.
		["wrong answer at full detection", natural, [], full, ["OpenAnalyzer", "BROADCAST"], true],
		["the Spy Probe's crisis", _facts._anomaly(&"SPY_PROBE"), [{"randf": [0.0, 0.1]}], none,
				["Ignore"], true],
		["the Spy Probe answers", _facts._anomaly(&"SPY_PROBE"), [{"randf": [0.7, 1.0]}], none,
				["Contact"], true],
		["the Tomb World", _facts._anomaly(&"TOMB_WORLD"), [], none, ["Investigate"], true],
		["waiting ends the game", _facts._signal(true), [], exposed, ["WaitItOut"], true],
		# Endings by the new turn.
		["no action at detection 100", natural, [], full, ["DoNothing"], true],
		["the last threat", _facts._signal(true), [_facts.NO_RISE, HIT], last_threat,
				["RelativisticStrike"], true],
	]


func test_t12_when_there_is_none() -> String:
	for row: Array in _silent_rows():
		var problem := await _on_screen(func(f: Fixture) -> String:
			var found := _begin(f, row[1], row[2], row[3])
			var buttons: Array = row[4].duplicate()
			var last: String = buttons.pop_back()
			if found == "":
				found = f.press_all(buttons)
			if found != "":
				return found
			# As if the turn before had left both.
			f.screen.game.turn_facts = TurnFacts.new()
			_panel._show(f)
			var logged := f.state.log_entries.size()
			found = f.press(last)
			if found == "":
				found = _check_none(f)
			if found == "" and f.state.log_entries.size() == logged:
				found = "the action logged nothing"
			if found == "" and f.state.game_over != row[5]:
				found = "the run is over: %s" % f.state.game_over
			return found)
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


## A strike that is refused for its cost has a disabled button, which does nothing.
func test_t12_a_strike_that_cannot_be_paid() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(true), [], func(state: GameState) -> void:
			state.resources = 10.0)
		if problem != "":
			return problem
		if not f.screen.relativistic_strike.disabled:
			return "the button is enabled"
		var before := [f.state.snapshot(), f.screen.generator.state]
		f.screen.relativistic_strike.pressed.emit()
		if [f.state.snapshot(), f.screen.generator.state] != before:
			return "the press did something"
		return _check_none(f))


## After a turn with a report, a second one that ends the run, and then New Game.
func test_t12_new_game_by_its_button() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _quiet_turn(f)
		if problem == "":
			problem = _panel._play._end_by_press(f)
		if problem == "":
			problem = _check_none(f)
		if problem != "":
			return "at the ending: " + problem
		problem = f.press("NewGameButton")
		if problem == "" and (f.state.turn != 1 or f.state.game_over):
			problem = "no run was started"
		return problem if problem != "" else _check_none(f))


# --- T13: the second turn ---

func test_t13_a_second_turn_while_the_first_report_fades() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._signal(true),
				[_facts.NO_RISE, HIT, _facts.SALVAGE_40, _facts.NO_ANOMALY])
		if problem == "":
			problem = _end_turn(f, "RelativisticStrike",
					"Relativistic Strike hit: a threat was destroyed.",
					"Resources: −33 res\nLatent threats: −1")
		if problem != "":
			return "the first turn: " + problem
		# Not by _begin(), which would mark and redraw the turn again.
		f.state.current_signal = _facts._signal(false)
		f.screen.redraw()
		problem = _draws(f, [NOTHING_ESCALATES, _facts.NO_ANOMALY])
		if problem != "":
			return problem
		f.screen.turn_report.advance(4.25)
		problem = _panel._check(f, true, 0.5)
		if problem != "":
			return "at 4.25 seconds: " + problem
		problem = _end_turn(f, "DoNothing", "No action taken.", "Resources: +7 res")
		if problem != "":
			return "the second turn: " + problem
		f.screen.turn_report.advance(4.0)
		problem = _check_shown(f, "No action taken.", "Resources: +7 res")
		return "" if problem == "" else "4 seconds later: " + problem)


# --- T16: nothing is left behind what a button starts ---

func test_t16_field_manual() -> String:
	for by_click: bool in [true, false]:
		var problem := await _on_screen(_check_manual.bind(by_click))
		if problem != "":
			return "%s: %s" % ["by a click" if by_click else "by code", problem]
	return ""


func _check_manual(f: Fixture, by_click: bool) -> String:
	var manual := f.screen.field_manual
	var close: Button = manual.get_node("%Close")
	# Whether the report was shown when the manual opened and when it closed.
	var seen: Array[bool] = []
	manual.visibility_changed.connect(func() -> void: seen.append(f.screen.turn_report.visible))
	var problem := _quiet_turn(f)
	if problem != "":
		return problem
	var redraws: int = f.screen.redraws
	await _panel._frames()
	if by_click:
		_panel._mouse(_panel._middle(f.screen.field_manual_button), true)
		problem = _panel._check(f, false)
		if problem != "" or manual.visible:
			return "after the press the manual is open: %s; %s" % [manual.visible, problem]
		_panel._mouse(_panel._middle(f.screen.field_manual_button), false)
	else:
		f.screen.field_manual_button.pressed.emit()
	if not manual.is_visible_in_tree():
		return "the manual is not open"
	problem = _panel._check(f, false)
	if problem != "":
		return "behind the manual: " + problem
	await _panel._frames()
	if by_click:
		_panel._mouse(_panel._middle(close), true)
		_panel._mouse(_panel._middle(close), false)
	else:
		close.pressed.emit()
	if manual.visible:
		return "the manual is still open"
	problem = _panel._check(f, false)
	if problem != "":
		return "after the manual: " + problem
	if seen != [false, false]:
		return "the report was shown as the manual opened and closed: %s" % [seen]
	return "" if f.screen.redraws == redraws else "the manual redrew the screen"


## Play shows no report at an ending, so it is shown by code.
func test_t16_new_game_and_main_menu_by_code() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _panel._play._end_by_press(f)
		if problem != "":
			return problem
		var seen: Array[bool] = []
		f.screen.main_menu_requested.connect(func() -> void:
			seen.append(f.screen.turn_report.visible))
		_panel._show(f)
		var redraws: int = f.screen.redraws
		f.screen.main_menu_button.pressed.emit()
		if seen != [false]:
			return "Main Menu was sent with the report shown: %s" % [seen]
		problem = _panel._check(f, false)
		if problem != "" or f.screen.redraws != redraws:
			return "after Main Menu, with %d redraws: %s" % [f.screen.redraws - redraws, problem]
		_panel._show(f)
		f.screen.new_game_button.pressed.emit()
		if f.state.turn != 1 or f.state.game_over:
			return "New Game started no run"
		problem = _check_none(f)
		return "" if problem == "" else "after New Game: " + problem)


# --- Redraws ---

func test_a_redraw_neither_changes_nor_brings_back_the_report() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _quiet_turn(f)
		if problem != "":
			return problem
		var report := f.screen.turn_report
		report.advance(4.25)
		for i in 3:
			f.screen.redraw()
		problem = _check_shown(f, "No action taken.", "Resources: +7 res", 0.5)
		if problem != "":
			return "redrawn at 4.25 seconds: " + problem
		# Its time went on from there.
		report.advance(0.125)
		problem = _panel._check(f, true, 0.25)
		if problem != "":
			return "at 4.375 seconds: " + problem
		report.advance(0.125)
		for i in 3:
			f.screen.redraw()
		if f.screen.game.turn_facts == null:
			return "a redraw cleared turn_facts"
		problem = _panel._check(f, false)
		if problem != "":
			return "redrawn after it closed: " + problem
		# The analyzer's two buttons redraw too. Its signal must be an ordinary one.
		f.state.current_signal = _facts._natural()
		f.screen.redraw()
		for button: String in ["OpenAnalyzer", "CloseAnalyzer"]:
			problem = f.press(button)
			if problem == "":
				problem = _panel._check(f, false)
			if problem != "":
				return "after %s: %s" % [button, problem]
		return "")


# --- Edge cases ---

func test_edge_1_the_teleport_while_a_choice_is_pending() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _begin(f, _facts._hunter(), [_facts.NO_RISE, MISS, _facts.NO_ANOMALY],
				_facts._own_teleport)
		if problem == "":
			problem = _stay_in_turn(f, "RelativisticStrike")
		if problem != "":
			return "the strike: " + problem
		# 80 for the strike, 250 for the teleport and an income of 7. The miss adds 20 to
		# detection, and stability 60 has a penalty of 1.
		problem = _end_turn(f, "EmergencyTeleport",
				"Relativistic Strike missed.\nEmergency Teleport: the Hunter lost your trail.",
				"Resources: −323 res\nDetection: +21%")
		if problem != "":
			return "the teleport: " + problem
		if not f.state.failure_choice_pending:
			return "the choice is no longer pending"
		f.state.current_signal = _facts._natural()
		f.screen.redraw()
		problem = _draws(f, [_facts.NO_ANOMALY])
		if problem == "":
			problem = _end_turn(f, "WaitItOut",
					"Relativistic Strike missed.\nYou held fire. The signal is unresolved.",
					"Resources: +7 res\nDetection: +13%")
		return "" if problem == "" else "waiting: " + problem)


func test_edge_5_a_purchase_while_a_report_is_shown() -> String:
	return await _on_screen(func(f: Fixture) -> String:
		var problem := _quiet_turn(f)
		if problem == "":
			problem = _stay_in_turn(f, "SecretPolice")
		if problem != "":
			return "the purchase: " + problem
		f.state.current_signal = _facts._signal(false)
		f.screen.redraw()
		problem = _draws(f, [NOTHING_ESCALATES, _facts.NO_ANOMALY])
		# The secret police cost 150.
		return problem if problem != "" \
				else _end_turn(f, "DoNothing", "No action taken.", "Resources: −143 res"))


# --- T18: a whole run ---

## Presses the button of an action. The analyzer is opened first for an answer.
func _press_action(f: Fixture, action: Array) -> String:
	if action[0] == "submit_analyzer_answer":
		return f.press_all(["OpenAnalyzer", String(action[1])])
	if not BUTTONS.has(action):
		return "no button is known for it"
	return f.press(BUTTONS[action])


func test_t18_a_run_is_the_same_on_the_screen() -> String:
	var fixture := Fixture.new(_panel._play._rng(_facts.RUN_SEED))
	fixture.screen.turn_report.set_process(false)
	var problem := _play_to_the_end(fixture)
	fixture.close()
	return problem


func _play_to_the_end(f: Fixture) -> String:
	var other := Game.new(_panel._play._rng(_facts.RUN_SEED))
	other.new_game()
	var problem := _facts._difference(f.screen.game, other.state, other.rng)
	if problem != "":
		return "at the start: " + problem
	var reports := 0
	var used := {}
	for i in _facts.RUN_ACTIONS_MAX:
		if other.state.game_over:
			break
		var action := _facts._policy(other.state)
		var label := "action %d, turn %d, %s: " % [i + 1, other.state.turn, action]
		problem = _press_action(f, action)
		if problem != "":
			return label + problem
		other.callv(action[0], action.slice(1))
		problem = _facts._difference(f.screen.game, other.state, other.rng)
		if problem != "":
			return label + problem
		used[action[0]] = true
		var facts := other.turn_facts
		if facts == null:
			problem = _check_none(f)
		else:
			reports += 1
			problem = _check_shown(f, TurnReportFormat.outcome(facts), TurnReportFormat.changes(facts))
		if problem != "":
			return label + problem
		# The next action comes with the report shown, fading or gone.
		f.screen.turn_report.advance([0.0, 4.25, 5.0][i % 3])
	if not f.state.game_over:
		return "the run did not end"
	for method: String in ["take_no_action", "use_weapon", "choose_after_failure",
			"choose_anomaly", "submit_analyzer_answer"]:
		if not used.has(method):
			return "the run never used %s" % method
	return "" if reports >= 19 else "there were only %d reports" % reports
