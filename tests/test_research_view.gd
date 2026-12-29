extends RefCounted
## Tests of scripts/ui/research_view.gd against hub/specs/main_screen.md (R1, R9,
## R12; T27, T28, T30, T38). T29, T33 and T42 are in test_play_screen.gd, on the
## connected screen. Names, prices and texts are written out here on purpose.

const Helpers := preload("res://tests/helpers.gd")
const SCENE := "res://scenes/main_screen.tscn"
const SOURCE := "res://scripts/ui/research_view.gd"

const PROBE_LOGISTICS := [&"STEALTH_PROBE", &"LOGISTICS"]
const STRIKE_LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const SILENT := [&"RELATIVISTIC_STRIKE", &"SILENT"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const GHOST := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

## Group id to its title and its upgrade ids, in order.
const GROUPS := {
	"QUANTUM_SPY": ["Quantum", ["LOGISTICS", "ADVANCED", "SINGULARITY"]],
	"STEALTH_PROBE": ["Stealth", ["LOGISTICS", "CLOAKED", "PHANTOM"]],
	"RELATIVISTIC_STRIKE": ["Relativistic", ["LOGISTICS", "PRECISION", "SILENT"]],
	"DIMENSIONAL_COLLAPSE": ["Dimensional", ["LOGISTICS", "VOID", "OBLIVION"]],
	"CORE_SYSTEMS": ["Core Systems", ["IMPROVED_CLOAKING", "ADVANCED_DECOYS", "EMERGENCY_TELEPORT"]],
	"UNIQUE_SIGNALS": ["Unique Signals", ["DECODE_GHOST_SIGNAL"]],
}


## Every upgrade's first line, and the name of its prerequisite or "" for none.
const FIRST_LINES := {
	[&"QUANTUM_SPY", &"LOGISTICS"]: ["Logistics · 95 res", ""],
	[&"QUANTUM_SPY", &"ADVANCED"]: ["Advanced · 150 res", ""],
	[&"QUANTUM_SPY", &"SINGULARITY"]: ["Singularity · 400 res", "Advanced"],
	[&"STEALTH_PROBE", &"LOGISTICS"]: ["Logistics · 85 res", ""],
	[&"STEALTH_PROBE", &"CLOAKED"]: ["Cloaked · 100 res", ""],
	[&"STEALTH_PROBE", &"PHANTOM"]: ["Phantom · 300 res", "Cloaked"],
	[&"RELATIVISTIC_STRIKE", &"LOGISTICS"]: ["Logistics · 70 res", ""],
	[&"RELATIVISTIC_STRIKE", &"PRECISION"]: ["Precision · 80 res", ""],
	[&"RELATIVISTIC_STRIKE", &"SILENT"]: ["Silent · 200 res", "Precision"],
	[&"DIMENSIONAL_COLLAPSE", &"LOGISTICS"]: ["Logistics · 120 res", ""],
	[&"DIMENSIONAL_COLLAPSE", &"VOID"]: ["Void · 200 res", ""],
	[&"DIMENSIONAL_COLLAPSE", &"OBLIVION"]: ["Oblivion · 500 res", "Void"],
	[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]: ["Improved Cloaking · 200 res", ""],
	[&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]: ["Advanced Decoys · 250 res", "Improved Cloaking"],
	[&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]: ["Emergency Teleport · 600 res", "Advanced Decoys"],
	[&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]: ["Decode Ghost Signal · 50 res", ""],
}


## The screen in a 1280x720 window, a view on it, and a state on turn 1. A press is
## noted in `calls`.
class Fixture:
	var window := Control.new()
	var screen: MainScreen = load(SCENE).instantiate()
	var state := GameState.new()
	var view := ResearchView.new()
	var calls: Array = []

	func _init() -> void:
		window.size = Vector2(1280, 720)
		window.add_child(screen)
		(Engine.get_main_loop() as SceneTree).root.add_child(window)
		state.turn = 1
		state.resources = 857.0
		view.setup(screen, _queue)
		view.redraw(state)

	func _queue(upgrade: Array) -> void:
		calls.append(upgrade)

	func button(upgrade: Array) -> Button:
		return screen.upgrade_container(upgrade[0]).get_node("%s_%s" % upgrade)

	func buttons() -> Array[Node]:
		return screen.get_node("%UpgradeTrees").find_children("*", "Button", true, false)

	func shown() -> Array:
		return _names(func(b): return b.is_visible_in_tree())

	func enabled() -> Array:
		return _names(func(b): return b.is_visible_in_tree() and not b.disabled)

	func _names(wanted: Callable) -> Array:
		return buttons().filter(wanted).map(func(b): return String(b.name))

	## Every text in the panel, with whether it is seen and can be pressed.
	func panel() -> Array:
		var result := []
		for node in screen.get_node("%ResearchPanel").find_children("*", "Control", true, false):
			if node is Label or node is Button:
				result.append([node.get_instance_id(), node.text, node.is_visible_in_tree(),
						node is Button and node.disabled])
		return result

	## "" if the button has this label and enabled state, and is seen.
	func check(upgrade: Array, text: String, is_enabled: bool) -> String:
		var found := button(upgrade)
		if not found.is_visible_in_tree():
			return "%s is not visible" % found.name
		if found.text != text:
			return "%s is '%s', expected '%s'" % [found.name, found.text, text]
		if found.disabled == is_enabled:
			return "'%s' is %s" % [text, "disabled" if found.disabled else "enabled"]
		return ""

	func check_status(current: String, queue: String) -> String:
		var found := [screen.current_label.text, screen.queue_label.text]
		var expected := [current, queue]
		return "" if found == expected else "status row %s, expected %s" % [found, expected]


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


func _all_upgrades() -> Array:
	var result := []
	for group in GROUPS:
		for id in GROUPS[group][1]:
			result.append([StringName(group), StringName(id)])
	return result


func test_buttons_order_names_and_titles() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var count := 0
		for group in GROUPS:
			var container := f.screen.upgrade_container(group)
			var names := container.get_children().map(func(b): return String(b.name))
			var expected: Array = GROUPS[group][1].map(func(id): return "%s_%s" % [group, id])
			if names != expected:
				return "%s has %s, expected %s" % [group, names, expected]
			var title := container.get_parent().get_child(container.get_index() - 1) as Label
			if title == null or title.text != GROUPS[group][0]:
				return "%s is not under the title %s" % [group, GROUPS[group][0]]
			if group != "UNIQUE_SIGNALS" and not title.is_visible_in_tree():
				return "the title %s is not visible" % title.text
			count += names.size()
		if count != 16 or f.buttons().size() != 16:
			return "%d buttons in the groups, %d in all" % [count, f.buttons().size()]
		for button: Button in f.buttons():
			if button.tooltip_text != "":
				return "%s has a tooltip" % button.name
		return "")


## Puts the upgrade in one of the visible states, on a state of the game that is
## otherwise new. The number is the progress for IN_PROGRESS, or the resources.
func _put(state: GameState, upgrade: Array, id: StringName, number := 0.0) -> void:
	state.reset()
	state.turn = 1
	Research.reveal_ghost_project(state)
	# Its prerequisite, unless that is what is missing.
	var prerequisite := [upgrade[0], Research.upgrade_data(upgrade)["prerequisite"]]
	if id != &"NEEDS_PREREQUISITE" and prerequisite[1] != &"BASIC":
		state.owned_upgrades[prerequisite] = true
	match id:
		&"OWNED":
			state.owned_upgrades[upgrade.duplicate()] = true
		&"IN_PROGRESS":
			state.current_research = upgrade.duplicate()
			state.research_progress = int(number)
		&"QUEUED":
			state.current_research = (PRECISION if upgrade == STRIKE_LOGISTICS else STRIKE_LOGISTICS).duplicate()
			state.research_queue = [upgrade.duplicate()]
		&"CANNOT_AFFORD", &"AVAILABLE":
			state.resources = number


## The label of an upgrade. Without a second line there is no line break either.
func _text(first_line: String, second_line: String) -> String:
	return first_line if second_line == "" else first_line + "\n" + second_line


## T27
func test_new_run() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		if f.shown().size() != 15 or "UNIQUE_SIGNALS_DECODE_GHOST_SIGNAL" in f.shown():
			return "shown: %s" % [f.shown()]
		if f.screen.special_projects.visible:
			return "Special Projects is visible"
		if not f.screen.weapons.visible or not f.screen.defensive.visible:
			return "Weapons or Defensive is hidden"
		var expected := ["QUANTUM_SPY_LOGISTICS", "QUANTUM_SPY_ADVANCED", "STEALTH_PROBE_LOGISTICS",
				"STEALTH_PROBE_CLOAKED", "RELATIVISTIC_STRIKE_LOGISTICS", "RELATIVISTIC_STRIKE_PRECISION",
				"DIMENSIONAL_COLLAPSE_LOGISTICS", "DIMENSIONAL_COLLAPSE_VOID", "CORE_SYSTEMS_IMPROVED_CLOAKING"]
		if f.enabled() != expected:
			return "enabled: %s" % [f.enabled()]
		var problems := [f.check_status("Idle", "Queue: —")]
		for upgrade in _all_upgrades():
			if upgrade != GHOST:
				var line: Array = FIRST_LINES[upgrade]
				problems.append(f.check(upgrade,
						_text(line[0], "" if line[1] == "" else "Needs " + line[1]), line[1] == ""))
		return _first_problem(problems))


## T28, for Silent
func test_every_state() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		if f.button(GHOST).visible:
			return "the hidden upgrade is visible"
		var labels := {}
		for row in [
			[&"OWNED", 0.0, "Owned"],
			[&"IN_PROGRESS", 0.0, "In progress: 3 turns left"],
			[&"IN_PROGRESS", 1.0, "In progress: 2 turns left"],
			[&"IN_PROGRESS", 2.0, "In progress: 1 turn left"],
			[&"QUEUED", 0.0, "Queued"],
			[&"NEEDS_PREREQUISITE", 0.0, "Needs Precision"],
			[&"CANNOT_AFFORD", 199.9, ""],
			[&"AVAILABLE", 200.0, ""],
		]:
			_put(f.state, SILENT, row[0], row[1])
			if Research.upgrade_state(f.state, SILENT) != row[0]:
				return "the state is not %s" % row[0]
			f.view.redraw(f.state)
			var problem := f.check(SILENT, _text("Silent · 200 res", row[2]), row[0] == &"AVAILABLE")
			if problem != "":
				return problem
			labels[f.button(SILENT).text] = true
		# Too dear and available have the same.
		return "" if labels.size() == 7 else "two states have the same label: %s" % [labels.keys()])


## T28, for each upgrade
func test_every_state_of_every_upgrade() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for upgrade in _all_upgrades():
			var line: Array = FIRST_LINES[upgrade]
			var price: int = Research.upgrade_data(upgrade)["price"]
			var rows := [
				[&"OWNED", 0.0, "Owned"], [&"QUEUED", 0.0, "Queued"],
				[&"IN_PROGRESS", 0.0, "In progress: 3 turns left"],
				[&"IN_PROGRESS", 2.0, "In progress: 1 turn left"],
				[&"CANNOT_AFFORD", price - 0.1, ""], [&"AVAILABLE", price, ""],
			]
			if line[1] != "":
				rows.append([&"NEEDS_PREREQUISITE", 0.0, "Needs " + line[1]])
			for row in rows:
				_put(f.state, upgrade, row[0], row[1])
				f.view.redraw(f.state)
				var problem := f.check(upgrade, _text(line[0], row[2]), row[0] == &"AVAILABLE")
				if problem != "":
					return "%s: %s" % [row[0], problem]
		return "")


func test_status_row() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_research = PROBE_LOGISTICS.duplicate()
		f.state.research_progress = 2
		f.state.research_queue = [STRIKE_LOGISTICS.duplicate(), PRECISION.duplicate()]
		f.view.redraw(f.state)
		return f.check_status("Researching: Logistics (2/3)", "Queue: Logistics, Precision"))


## T30
func test_ghost_project_and_new_game() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var fresh := f.panel()
		Research.reveal_ghost_project(f.state)
		f.state.current_research = PRECISION.duplicate()
		f.state.owned_upgrades = {STRIKE_LOGISTICS: true}
		f.view.redraw(f.state)
		var problem := f.check(GHOST, "Decode Ghost Signal · 50 res", true)
		if problem != "":
			return problem
		for label: Label in f.screen.special_projects.find_children("*", "Label", true, false):
			if not label.is_visible_in_tree():
				return "'%s' is not visible" % label.text
		if f.shown().size() != 16:
			return "%d buttons are shown" % f.shown().size()

		f.state.reset()
		f.state.turn = 1
		f.view.redraw(f.state)
		if f.screen.special_projects.visible or f.button(GHOST).is_visible_in_tree():
			return "Special Projects is still there"
		return "" if f.panel() == fresh else "something is left of the earlier run")


## The view only hands the press on: the state and the panel stay as they were.
func test_press_calls_once_and_changes_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var state_before := f.state.snapshot()
		var panel_before := f.panel()
		for upgrade in [PRECISION, PROBE_LOGISTICS]:
			f.calls.clear()
			var problem := Helpers.press(f.button(upgrade))
			if problem != "" or f.calls != [upgrade]:
				return "%s: %s, calls %s" % [upgrade, problem, f.calls]
			# What was handed over is the caller's own.
			f.calls[0].clear()
		if f.state.snapshot() != state_before or f.panel() != panel_before:
			return "a press changed the state or the panel"
		return "")


func test_disabled_buttons_call_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		# Every state but AVAILABLE: too dear, owned, in progress, waiting, without its
		# prerequisite, hidden.
		f.state.resources = 69.9
		f.state.owned_upgrades = {STRIKE_LOGISTICS: true}
		f.state.current_research = PROBE_LOGISTICS.duplicate()
		f.state.research_queue = [PRECISION.duplicate()]
		f.view.redraw(f.state)
		if not f.enabled().is_empty():
			return "enabled: %s" % [f.enabled()]
		for button: Button in f.buttons():
			button.pressed.emit()
		if not f.calls.is_empty():
			return "calls: %s" % [f.calls]

		# AVAILABLE, but the game is over.
		f.state.resources = 10000.0
		f.state.game_over = true
		f.view.redraw(f.state)
		var problem := f.check([&"DIMENSIONAL_COLLAPSE", &"VOID"], "Void · 200 res", false)
		if problem != "":
			return problem
		for button: Button in f.buttons():
			button.pressed.emit()
		return "" if f.calls.is_empty() else "calls after the end: %s" % [f.calls])


## R18: a button stays enabled while something above the panel is hidden, but calls nothing.
func test_hidden_buttons_call_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		if f.enabled().size() != 9:
			return "enabled: %s" % [f.enabled()]
		f.screen.content.hide()
		for button: Button in f.buttons():
			button.pressed.emit()
			if not f.calls.is_empty():
				return "%s called %s while hidden" % [button.name, f.calls]
		f.screen.content.show()
		var problem := Helpers.press(f.button(PRECISION))
		if problem != "":
			return problem
		return "" if f.calls == [PRECISION] else "shown again, calls: %s" % [f.calls])


func test_modes() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1
		Research.reveal_ghost_project(f.state)
		f.view.redraw(f.state)
		var ordinary := f.panel()
		if f.enabled().size() != 10:
			return "enabled: %s" % [f.enabled()]

		f.state.failure_choice_pending = true
		f.state.failed_weapon = &"RELATIVISTIC_STRIKE"
		f.view.redraw(f.state)
		if f.panel() != ordinary:
			return "the panel differs while a failed-strike choice is pending"
		f.state.failure_choice_pending = false
		f.state.failed_weapon = &""

		Anomalies.arrive(f.state, Anomalies.create(Anomalies.roll_type(rng), rng))
		if f.state.active_event == null:
			return "no anomaly is waiting"
		f.view.redraw(f.state)
		if f.panel() != ordinary:
			return "the panel differs while an anomaly is waiting"
		for upgrade in [PRECISION, GHOST]:
			var problem := Helpers.press(f.button(upgrade))
			if problem != "":
				return problem
		if f.calls != [PRECISION, GHOST]:
			return "calls: %s" % [f.calls]

		f.state.game_over = true
		f.view.redraw(f.state)
		if not f.enabled().is_empty():
			return "enabled after the end: %s" % [f.enabled()]
		# The labels stay: only the last value, whether it is disabled, may differ.
		var without_disabled := func(row): return row.slice(0, 3)
		if f.panel().map(without_disabled) != ordinary.map(without_disabled):
			return "a label changed at the end of the game"
		return "")


## The longest status row and each kind of label on every button at once, with the two
## security buttons that can also be shown. No state of a game gives all of them, so
## the labels are put there by hand. T3 is in test_play_screen.gd.
func test_fits_the_window() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for path in ["%BuildDecoy", "%DecoyRow", "%BuildDecoyDetail", "%EmergencyTeleport", "%EmergencyTeleportDetail"]:
			f.screen.get_node(path).show()
		Research.reveal_ghost_project(f.state)
		f.state.current_research = TELEPORT.duplicate()
		f.state.research_queue = _all_upgrades()
		f.view.redraw(f.state)
		for kind in ["Owned", "In progress: 3 turns left", "Queued", "Needs", ""]:
			for upgrade in FIRST_LINES:
				var line: Array = FIRST_LINES[upgrade]
				f.button(upgrade).text = _text(line[0], "Needs " + line[1] if kind == "Needs" else kind)
			for frame in 2:
				await f.window.get_tree().process_frame
			if f.shown().size() != 16:
				return "%s: %d buttons are shown" % [kind, f.shown().size()]
			var least := f.screen.get_combined_minimum_size()
			if least.x > 1280 or least.y > 720:
				return "%s: the screen needs %s" % [kind, least]
			if f.screen.size != Vector2(1280, 720):
				return "%s: the screen is %s" % [kind, f.screen.size]
		return "")


func test_redraw_repeats() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_research = PROBE_LOGISTICS.duplicate()
		f.state.research_queue = [STRIKE_LOGISTICS.duplicate()]
		f.state.owned_upgrades = {PRECISION: true}
		Research.reveal_ghost_project(f.state)
		f.view.redraw(f.state)
		var state_before := f.state.snapshot()
		var panel_before := f.panel()
		for i in 20:
			f.view.redraw(f.state)
		if f.state.snapshot() != state_before:
			return "redrawing changed the state"
		if f.buttons().size() != 16:
			return "%d buttons" % f.buttons().size()
		return "" if f.panel() == panel_before else "redrawing changed the panel")


## T38, for this file.
func test_source_makes_no_roll() -> String:
	var source := FileAccess.get_file_as_string(SOURCE)
	if source == "":
		return "cannot read %s" % SOURCE
	var calls := RegEx.create_from_string(
			"\\b(randf|randi|randf_range|randi_range|randfn|rand_weighted|pick_random|shuffle)\\b")
	var found := calls.search(source)
	return "" if found == null else "it calls %s" % found.get_string()
