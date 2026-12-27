extends RefCounted
## Tests of scripts/ui/action_view.gd against hub/specs/main_screen.md (R1, R5 to
## R7, R12; T12 to T18, T20, T22, T34, T38). Names and texts are written out here on
## purpose.

const Helpers := preload("res://tests/helpers.gd")
const SCENE := "res://scenes/main_screen.tscn"
const SOURCE := "res://scripts/ui/action_view.gd"

const ACTIONS := ["DoNothing", "QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]
const FAILURE_CHOICES := ["EmergencyCollapse", "WaitItOut"]
const ANOMALY_CHOICES := {
	&"GHOST_SIGNAL": ["Investigate", "Ignore"],
	&"SPY_PROBE": ["Attack", "Ignore", "Contact"],
	&"TOMB_WORLD": ["Destroy", "Ignore", "Investigate"],
}
const MODES := ["ordinary", "hunter", "anomaly", "failure", "game over"]

## What a press of each action hands over.
const ACTION_CALLS := {
	"DoNothing": ["no_action"],
	"QuantumSpy": ["weapon", &"QUANTUM_SPY"],
	"StealthProbe": ["weapon", &"STEALTH_PROBE"],
	"RelativisticStrike": ["weapon", &"RELATIVISTIC_STRIKE"],
	"DimensionalCollapse": ["weapon", &"DIMENSIONAL_COLLAPSE"],
}

## Name, label and detail of the five actions against the plain signal.
const PLAIN_ROWS := [
	["DoNothing", "Do Nothing", "No cost"],
	["QuantumSpy", "Quantum Spy", "Cost: 102.0 resources\nEffectiveness: 80%"],
	["StealthProbe", "Stealth Probe", "Cost: 60.0 resources\nEffectiveness: 60%"],
	["RelativisticStrike", "Relativistic Strike", "Cost: 80.0 resources\nEffectiveness: 90%"],
	["DimensionalCollapse", "Dimensional Collapse", "Cost: 400.0 resources\nEffectiveness: 100%"],
]


## The screen in a 1280x720 window, a view on it, and turn 1 of a run with a plain
## signal and 850 resources. A press is noted in `calls`, then given to `on_press`.
class Fixture:
	var window := Control.new()
	var screen: MainScreen = load(SCENE).instantiate()
	var state := GameState.new()
	var view := ActionView.new()
	var calls: Array = []
	var on_press := Callable()

	func _init() -> void:
		window.size = Vector2(1280, 720)
		window.add_child(screen)
		(Engine.get_main_loop() as SceneTree).root.add_child(window)
		view.setup(screen,
				func(): _note(["no_action"]),
				func(id): _note(["weapon", id]),
				func(id): _note(["failure", id]),
				func(id): _note(["anomaly", id]))
		set_mode("ordinary")

	func _note(entry: Array) -> void:
		calls.append(entry)
		if on_press.is_valid():
			on_press.call()

	func redraw() -> void:
		view.redraw(state)

	## Starts the state afresh in one of the five modes, and redraws.
	func set_mode(mode: String, anomaly := &"SPY_PROBE") -> void:
		state.reset()
		state.turn = 1
		state.resources = 850.0
		state.current_signal = plain_signal()
		match mode:
			"hunter":
				state.current_signal.is_hunter = true
				state.hunter_active = true
				state.hunter_signal = state.current_signal
				state.hunter_turns_remaining = 10
			"anomaly":
				state.current_signal = anomaly_signal(anomaly)
				state.active_event = state.current_signal
			"failure":
				set_failure_pending()
			"game over":
				state.game_over = true
		redraw()

	func set_failure_pending() -> void:
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"

	func plain_signal() -> SignalData:
		var result := SignalData.new()
		result.phase = &"NEUTRAL"
		result.source = &"HABITABLE_PLANET"
		result.signal_type = &"COMPLEX"
		result.distance = 50
		result.is_civilization = true
		return result

	func anomaly_signal(type: StringName) -> SignalData:
		var result := SignalData.new()
		result.is_event = true
		result.is_powerful = true
		result.anomaly_type = type
		return result

	## Every button of the panel, in order, shown or not.
	func buttons() -> Array:
		return screen.get_node("%ActionsPanel").find_children("*", "Button", true, false)

	func button(wanted: String) -> Button:
		for found in buttons():
			if found.name == wanted:
				return found
		return null

	func shown() -> Array:
		return buttons().filter(func(b): return b.is_visible_in_tree()).map(_name_of)

	func enabled() -> Array:
		return buttons().filter(
				func(b): return b.is_visible_in_tree() and not b.disabled).map(_name_of)

	func _name_of(node: Node) -> String:
		return String(node.name)

	func detail(wanted: String) -> Label:
		return screen.get_node("%ActionsPanel").find_child(wanted + "Detail", true, false)

	## Name, text, visibility and disabled state of every label and button.
	func panel() -> Array:
		var result := []
		for node in screen.get_node("%ActionsPanel").find_children("*", "Control", true, false):
			if node is Label or node is Button:
				result.append([String(node.name), node.text, node.is_visible_in_tree(),
						node is Button and node.disabled])
		return result

	## "" if exactly these buttons are shown, and of them exactly these enabled.
	func check(expected_shown: Array, expected_enabled: Array) -> String:
		if shown() != expected_shown:
			return "shown: %s, expected %s" % [shown(), expected_shown]
		if enabled() != expected_enabled:
			return "enabled: %s, expected %s" % [enabled(), expected_enabled]
		var has_choices := not expected_shown.has("DoNothing")
		if screen.action_buttons.visible == has_choices:
			return "ActionButtons has the wrong visibility"
		if screen.choice_buttons.visible != has_choices:
			return "ChoiceButtons has the wrong visibility"
		if screen.choice_buttons.get_child_count() != (expected_shown.size() if has_choices else 0):
			return "ChoiceButtons has %d children" % screen.choice_buttons.get_child_count()
		return ""

	## "" if this button and its detail label are shown with these texts.
	func check_texts(wanted: String, label: String, detail_text: String) -> String:
		var found := button(wanted)
		var found_detail := detail(wanted)
		if found == null or found_detail == null:
			return "%s or its detail label is missing" % wanted
		if not found.is_visible_in_tree() or not found_detail.is_visible_in_tree():
			return "%s or its detail label is hidden" % wanted
		if found.text != label:
			return "%s is '%s', expected '%s'" % [wanted, found.text, label]
		if found_detail.text != detail_text:
			return "%sDetail is '%s', expected '%s'" % [wanted, found_detail.text, detail_text]
		return ""

	## "" if a press calls exactly this once.
	func check_press(wanted: String, expected: Array) -> String:
		calls.clear()
		var problem := Helpers.press(button(wanted))
		if problem != "":
			return problem
		return "" if calls == [expected] else "%s called %s" % [wanted, calls]


## Runs the check, which may wait, and frees the window with the screen in it.
func _with_screen(check: Callable) -> String:
	var fixture := Fixture.new()
	var result: String = await check.call(fixture)
	fixture.window.free()
	return result


func _first_problem(problems: Array) -> String:
	for problem in problems:
		if problem != "":
			return problem
	return ""


func _without(names: Array, left_out: Array) -> Array:
	return names.filter(func(n): return not left_out.has(n))


## T12.
func test_plain_signal() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var problems := [f.check(ACTIONS, ACTIONS)]
		for row in PLAIN_ROWS:
			problems.append(f.check_texts(row[0], row[1], row[2]))
		return _first_problem(problems))


## T13.
func test_owned_upgrades_count() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.owned_upgrades = {
			[&"RELATIVISTIC_STRIKE", &"LOGISTICS"]: true,
			[&"RELATIVISTIC_STRIKE", &"PRECISION"]: true,
		}
		f.redraw()
		return f.check_texts("RelativisticStrike", "Relativistic Strike",
				"Cost: 65.6 resources\nEffectiveness: 100%"))


## T14.
func test_unaffordable_weapons() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.resources = 80.0
		f.redraw()
		var problems := [f.check(ACTIONS, ["DoNothing", "StealthProbe", "RelativisticStrike"])]
		for case in [[79.0, ["DoNothing", "StealthProbe"]], [60.0, ["DoNothing", "StealthProbe"]],
				[59.0, ["DoNothing"]]]:
			f.state.resources = case[0]
			f.redraw()
			problems.append(f.check(ACTIONS, case[1]))
		return _first_problem(problems))


## T15, with the states of the two weapons set directly.
func test_used_reconnaissance() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for pair in [[&"STEALTH_PROBE", "StealthProbe"], [&"QUANTUM_SPY", "QuantumSpy"]]:
			for used in [&"FAILED", &"SUCCEEDED"]:
				f.state.recon_states[pair[0]] = used
				f.redraw()
				var problem := f.check(ACTIONS, _without(ACTIONS, [pair[1]]))
				if problem != "":
					return "%s %s: %s" % [pair[1], used, problem]
				f.state.recon_states[pair[0]] = &"UNUSED"
				f.redraw()
				problem = f.check(ACTIONS, ACTIONS)
				if problem != "":
					return "%s unused again: %s" % [pair[1], problem]
		f.state.recon_states = {&"STEALTH_PROBE": &"FAILED", &"QUANTUM_SPY": &"SUCCEEDED"}
		f.redraw()
		return f.check(ACTIONS, ["DoNothing", "RelativisticStrike", "DimensionalCollapse"]))


## T16.
func test_ineffective_weapon_can_be_pressed() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var traits: Array[StringName] = [&"HIVE_MIND"]
		f.state.current_signal.traits = traits
		f.redraw()
		var rng := RandomNumberGenerator.new()
		f.on_press = func():
			Reconnaissance.use(f.state, &"QUANTUM_SPY", rng)
			f.redraw()
		var texts := ["QuantumSpy", "Quantum Spy", "Cost: 102.0 resources\nEffectiveness: 0%"]
		var problem := _first_problem([
			f.check(ACTIONS, ACTIONS),
			f.check_texts(texts[0], texts[1], texts[2]),
			f.check_press("QuantumSpy", ["weapon", &"QUANTUM_SPY"]),
			f.check(ACTIONS, ACTIONS),
			f.check_texts(texts[0], texts[1], texts[2]),
		])
		if problem != "":
			return problem
		if f.state.resources != 850.0:
			return "resources are %s" % f.state.resources
		var expected := [{"turn": 1,
				"message": "Quantum spy device is ineffective against this target's traits."}]
		return "" if f.state.log_entries == expected else "log: %s" % [f.state.log_entries])


## T17, with the choice set directly.
func test_failure_choices() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.set_mode("failure")
		return _first_problem([
			f.check(FAILURE_CHOICES, FAILURE_CHOICES),
			f.check_texts("EmergencyCollapse", "Emergency Dimensional Collapse",
					"Cost: 400.0 resources\nEffectiveness: 100%"),
			f.check_texts("WaitItOut", "Wait It Out", ""),
		]))


## The bonus is in the number shown: against a powerful signal the Dimensional
## Collapse itself has less than 100%.
func test_emergency_effectiveness_has_its_bonus() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var traits: Array[StringName] = [&"TECHNOLOGICALLY_ADVANCED"]
		f.state.current_signal.is_powerful = true
		f.state.current_signal.traits = traits
		var normal := WeaponMath.effectiveness(
				f.state, &"DIMENSIONAL_COLLAPSE", f.state.current_signal)
		var emergency := WeaponMath.emergency_effectiveness(f.state, f.state.current_signal)
		if normal == emergency:
			return "this signal does not tell the two apart"
		f.redraw()
		var action := f.check_texts("DimensionalCollapse", "Dimensional Collapse",
				"Cost: 400.0 resources\nEffectiveness: %d%%" % normal)
		f.set_failure_pending()
		f.redraw()
		return _first_problem([action,
			f.check_texts("EmergencyCollapse", "Emergency Dimensional Collapse",
					"Cost: 400.0 resources\nEffectiveness: %d%%" % emergency)]))


## T18.
func test_emergency_collapse_follows_the_resources() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.set_mode("failure")
		f.state.resources = 399.0
		f.redraw()
		var at_399 := f.check(FAILURE_CHOICES, ["WaitItOut"])
		f.state.resources = 400.0
		f.redraw()
		return _first_problem([at_399, f.check(FAILURE_CHOICES, FAILURE_CHOICES)]))


## T20.
func test_anomaly_choices() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for type in ANOMALY_CHOICES:
			f.set_mode("anomaly", type)
			var problems := [f.check(ANOMALY_CHOICES[type], ANOMALY_CHOICES[type])]
			for choice in ANOMALY_CHOICES[type]:
				problems.append(f.check_texts(choice, choice, ""))
			var problem := _first_problem(problems)
			if problem != "":
				return "%s: %s" % [type, problem]
		return "")


## T22: a Hunter on the scope and an anomaly waiting, then also a failed strike.
func test_modes_together() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.set_mode("hunter")
		f.state.active_event = f.anomaly_signal(&"SPY_PROBE")
		f.redraw()
		var anomaly := f.check(["Attack", "Ignore", "Contact"], ["Attack", "Ignore", "Contact"])
		f.set_failure_pending()
		f.redraw()
		return _first_problem([anomaly, f.check(FAILURE_CHOICES, FAILURE_CHOICES)]))


## Edge case 4.
func test_failure_choice_with_an_anomaly_on_the_scope() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.set_mode("anomaly")
		f.state.resources = 1000000.0
		f.set_failure_pending()
		f.redraw()
		return _first_problem([
			f.check(FAILURE_CHOICES, ["WaitItOut"]),
			f.check_texts("EmergencyCollapse", "Emergency Dimensional Collapse",
					"Cost: 99999.0 resources\nEffectiveness: 0%"),
			f.check_texts("WaitItOut", "Wait It Out", ""),
		]))


## The rows of T34 for this panel. Each mode follows each other one.
func test_all_modes() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var expected := {
			"ordinary": [ACTIONS, ACTIONS],
			"hunter": [ACTIONS, ACTIONS],
			"anomaly": [ANOMALY_CHOICES[&"SPY_PROBE"], ANOMALY_CHOICES[&"SPY_PROBE"]],
			"failure": [FAILURE_CHOICES, FAILURE_CHOICES],
			"game over": [ACTIONS, []],
		}
		for before in MODES:
			for mode in MODES:
				f.set_mode(before)
				f.set_mode(mode)
				var problem := f.check(expected[mode][0], expected[mode][1])
				if problem != "":
					return "%s after %s: %s" % [mode, before, problem]
		return "")


## Game over comes before a choice that was still waiting.
func test_game_over() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for mode in MODES:
			f.set_mode(mode)
			f.state.game_over = true
			f.redraw()
			var problems := [f.check(ACTIONS, [])]
			for row in PLAIN_ROWS:
				problems.append(f.check_texts(row[0], row[1], ""))
			var problem := _first_problem(problems)
			if problem != "":
				return "%s: %s" % [mode, problem]
		return "")


func test_before_the_first_new_game() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.reset()
		f.redraw()
		var problems := [f.check(ACTIONS, []), f.check_texts("DoNothing", "Do Nothing", "No cost")]
		for row in PLAIN_ROWS.slice(1):
			problems.append(f.check_texts(row[0], row[1], ""))
		return _first_problem(problems))


func test_presses() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for mode in ["ordinary", "hunter"]:
			f.set_mode(mode)
			for action in ACTIONS:
				var problem := f.check_press(action, ACTION_CALLS[action])
				if problem != "":
					return "%s: %s" % [mode, problem]
		f.set_mode("failure")
		var problems := [
			f.check_press("EmergencyCollapse", ["failure", &"EMERGENCY_COLLAPSE"]),
			f.check_press("WaitItOut", ["failure", &"WAIT_IT_OUT"]),
		]
		var ids := {"Investigate": &"INVESTIGATE", "Ignore": &"IGNORE", "Attack": &"ATTACK",
				"Contact": &"CONTACT", "Destroy": &"DESTROY"}
		for type in ANOMALY_CHOICES:
			f.set_mode("anomaly", type)
			for choice in ANOMALY_CHOICES[type]:
				problems.append(f.check_press(choice, ["anomaly", ids[choice]]))
		return _first_problem(problems))


## Emitting by code calls nothing on a disabled button, and none of the five actions
## while the choices are shown in their place.
func test_disabled_buttons_call_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.set_mode("game over")
		for action in ACTIONS:
			f.button(action).pressed.emit()
		f.set_mode("failure")
		f.state.resources = 399.0
		f.redraw()
		f.button("EmergencyCollapse").pressed.emit()
		for mode in ["failure", "anomaly"]:
			f.set_mode(mode)
			for action in ACTIONS:
				f.button(action).pressed.emit()
		return "" if f.calls.is_empty() else "calls: %s" % [f.calls])


## R18: a button stays enabled while something above the panel is hidden, but calls nothing.
func test_hidden_buttons_call_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		# The mode, its buttons, the one to press at the end and what that calls.
		for row in [
			["ordinary", ACTIONS, "DoNothing", ["no_action"]],
			["failure", FAILURE_CHOICES, "WaitItOut", ["failure", &"WAIT_IT_OUT"]],
			["anomaly", ANOMALY_CHOICES[&"SPY_PROBE"], "Attack", ["anomaly", &"ATTACK"]],
		]:
			f.set_mode(row[0])
			var problem := f.check(row[1], row[1])
			if problem != "":
				return "%s: %s" % [row[0], problem]
			f.calls.clear()
			f.screen.content.hide()
			for button: Button in f.buttons():
				button.pressed.emit()
				if not f.calls.is_empty():
					return "%s: %s called %s while hidden" % [row[0], button.name, f.calls]
			f.screen.content.show()
			problem = f.check_press(row[2], row[3])
			if problem != "":
				return "%s, shown again: %s" % [row[0], problem]
		return "")


## Each press redraws into another mode, the button that was pressed being removed
## inside its own signal.
func test_redraw_inside_a_press() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var tomb_world: Array = ANOMALY_CHOICES[&"TOMB_WORLD"]
		var old: Array = []
		# The button to press, what it calls, the mode that follows and its buttons.
		var steps := [
			["RelativisticStrike", ["weapon", &"RELATIVISTIC_STRIKE"], "failure", FAILURE_CHOICES],
			["WaitItOut", ["failure", &"WAIT_IT_OUT"], "anomaly", tomb_world],
			["Ignore", ["anomaly", &"IGNORE"], "anomaly", tomb_world],
			["Destroy", ["anomaly", &"DESTROY"], "failure", FAILURE_CHOICES],
			["EmergencyCollapse", ["failure", &"EMERGENCY_COLLAPSE"], "ordinary", ACTIONS],
		]
		for step in steps:
			old.append_array(f.screen.choice_buttons.get_children())
			f.on_press = func(): f.set_mode(step[2], &"TOMB_WORLD")
			var problem := _first_problem([
				f.check_press(step[0], step[1]), f.check(step[3], step[3])])
			if problem != "":
				return "%s: %s" % [step[0], problem]
		if f.buttons().size() != 5:
			return "%d buttons are left" % f.buttons().size()
		for frame in 2:
			await f.window.get_tree().process_frame
		if old.size() != 10:
			return "%d choices were made, expected 10" % old.size()
		for column in old:
			if is_instance_valid(column):
				return "a removed choice was never freed"
		return "")


## The longest texts of this panel, with every upgrade and security button shown.
func test_fits_the_window() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for path in ["%BuildDecoy", "%BuildDecoyDetail", "%EmergencyTeleport", "%EmergencyTeleportDetail"]:
			f.screen.get_node(path).show()
		var nothing := func(_upgrade): pass
		var research := ResearchView.new()
		research.setup(f.screen, nothing)
		for mode in MODES + ["failure at an anomaly"]:
			f.set_mode("failure" if mode == "failure at an anomaly" else mode, &"TOMB_WORLD")
			if mode == "failure at an anomaly":
				f.state.current_signal = f.anomaly_signal(&"TOMB_WORLD")
			# As far as an ordinary signal can be, for the highest cost.
			f.state.current_signal.distance = 100
			f.state.revealed_upgrades = {[&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]: true}
			f.redraw()
			research.redraw(f.state)
			for frame in 2:
				await f.window.get_tree().process_frame
			if mode in ["ordinary", "hunter"] \
					and not f.detail("DimensionalCollapse").text.begins_with("Cost: 600.0 "):
				return "%s: '%s' is not the longest" % [mode, f.detail("DimensionalCollapse").text]
			var least := f.screen.get_combined_minimum_size()
			if least.x > 1280 or least.y > 720:
				return "%s: the screen needs %s" % [mode, least]
			if f.screen.size != Vector2(1280, 720):
				return "%s: the screen is %s" % [mode, f.screen.size]
		return "")


func test_redraw_repeats() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for mode in MODES:
			f.set_mode(mode)
			var state_before := f.state.snapshot()
			var panel_before := f.panel()
			for i in 20:
				f.redraw()
			if f.state.snapshot() != state_before:
				return "%s: redrawing changed the state" % mode
			if f.panel() != panel_before:
				return "%s: redrawing changed the panel to %s" % [mode, f.panel()]
		return "" if f.calls.is_empty() else "redrawing called %s" % [f.calls])


## T38, for this file.
func test_source_makes_no_roll() -> String:
	var source := FileAccess.get_file_as_string(SOURCE)
	if source == "":
		return "cannot read %s" % SOURCE
	var calls := RegEx.create_from_string(
			"\\b(randf|randi|randf_range|randi_range|randfn|rand_weighted|pick_random|shuffle)\\b")
	var found := calls.search(source)
	return "" if found == null else "it calls %s" % found.get_string()
