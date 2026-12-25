extends RefCounted
## Tests of scripts/ui/research_view.gd against hub/specs/main_screen.md (R1, R9,
## R12; T27 to T30, T38). Names, costs and texts are written out here on purpose.

const Helpers := preload("res://tests/helpers.gd")
const SCENE := "res://scenes/main_screen.tscn"
const SOURCE := "res://scripts/ui/research_view.gd"

const SPY_ADVANCED := [&"QUANTUM_SPY", &"ADVANCED"]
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


## The screen in a 1280x720 window, a view on it, and a state on turn 1. A press is
## noted in `calls`, and then carried out and redrawn if `plays` is on.
class Fixture:
	var window := Control.new()
	var screen: MainScreen = load(SCENE).instantiate()
	var state := GameState.new()
	var view := ResearchView.new()
	var calls: Array = []
	var plays := false

	func _init() -> void:
		window.size = Vector2(1280, 720)
		window.add_child(screen)
		(Engine.get_main_loop() as SceneTree).root.add_child(window)
		state.turn = 1
		state.research_points = 5.5
		view.setup(screen, _queue, _buy)
		view.redraw(state)

	func _queue(upgrade: Array) -> void:
		calls.append(["queue", upgrade])
		if plays:
			Research.queue_research(state, upgrade)
			view.redraw(state)

	func _buy(upgrade: Array) -> void:
		calls.append(["buy", upgrade])
		if plays:
			Research.buy_upgrade(state, upgrade)
			view.redraw(state)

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

	func check_status(rp: String, current: String, queue: String) -> String:
		var found := [screen.rp_label.text, screen.current_label.text, screen.queue_label.text]
		var expected := ["Research Points (RP): " + rp, current, queue]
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


## T27
func test_new_run() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		if f.shown().size() != 15 or "UNIQUE_SIGNALS_DECODE_GHOST_SIGNAL" in f.shown():
			return "shown: %s" % [f.shown()]
		if f.screen.special_projects.visible:
			return "Special Projects is visible"
		if not f.screen.weapons.visible or not f.screen.defensive.visible:
			return "Weapons or Defensive is hidden"
		var expected := ["STEALTH_PROBE_LOGISTICS", "RELATIVISTIC_STRIKE_LOGISTICS",
				"RELATIVISTIC_STRIKE_PRECISION"]
		if f.enabled() != expected:
			return "enabled: %s" % [f.enabled()]
		return f.check_status("5.5", "Idle", "Queue: —"))


## T28
func test_every_state() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		# HIDDEN, NEEDS_PREREQUISITE, NOT_ENOUGH_RP and AVAILABLE.
		if f.button(GHOST).visible:
			return "the hidden upgrade is visible"
		var problem := _first_problem([
			f.check(SILENT, "Silent · 15 RP", false),
			f.check(SPY_ADVANCED, "Advanced · 10 RP", false),
			f.check(PRECISION, "Precision · 5 RP", true),
		])
		if problem != "":
			return problem

		# With RP to spare, only the prerequisite is missing.
		f.state.research_points = 100.0
		f.state.current_research = PROBE_LOGISTICS.duplicate()
		f.state.research_progress = 2
		f.state.research_queue = [STRIKE_LOGISTICS.duplicate(), SPY_ADVANCED.duplicate()]
		f.state.unlocked_upgrades = {PRECISION: true, SILENT: true}
		f.state.upgrade_points = 80.0
		f.view.redraw(f.state)
		problem = _first_problem([
			f.check(PROBE_LOGISTICS, "Logistics …", false),
			f.check(STRIKE_LOGISTICS, "Logistics …", false),
			f.check(PRECISION, "Precision · 80 UP", true),
			f.check(SILENT, "Silent (←Precision)", false),
			f.check(TELEPORT, "Emergency Teleport · 35 RP", false),
			f.check_status("100.0", "Researching: Logistics (2/3)", "Queue: Logistics, Advanced"),
		])
		if problem != "":
			return problem

		f.state.upgrade_points = 79.0
		f.view.redraw(f.state)
		problem = f.check(PRECISION, "Precision · 80 UP", false)
		if problem != "":
			return problem

		f.state.bought_upgrades = {PRECISION: true}
		f.view.redraw(f.state)
		return _first_problem([
			f.check(PRECISION, "✓ Precision", false),
			f.check(SILENT, "Silent · 200 UP", false),
		]))


## T29
func test_research_and_buy() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.plays = true
		f.state.research_points = 20.0
		f.view.redraw(f.state)
		var problem := _first_problem([
			Helpers.press(f.button(PRECISION)),
			Helpers.press(f.button(STRIKE_LOGISTICS)),
			f.check_status("11.0", "Researching: Precision (0/3)", "Queue: Logistics"),
		])
		if problem != "":
			return problem
		for turn in 3:
			Research.advance(f.state)
		f.state.research_points = 12.5
		f.state.upgrade_points = 80.0
		f.view.redraw(f.state)
		problem = _first_problem([
			f.check(PRECISION, "Precision · 80 UP", true),
			f.check_status("12.5", "Researching: Logistics (0/3)", "Queue: —"),
			Helpers.press(f.button(PRECISION)),
			f.check(PRECISION, "✓ Precision", false),
			f.check(SILENT, "Silent · 15 RP", false),
		])
		if problem != "":
			return problem
		f.state.research_points = 15.0
		f.view.redraw(f.state)
		var expected := [["queue", PRECISION], ["queue", STRIKE_LOGISTICS], ["buy", PRECISION]]
		if f.calls != expected:
			return "calls: %s" % [f.calls]
		return f.check(SILENT, "Silent · 15 RP", true))


## T30
func test_ghost_project_and_new_game() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var fresh := f.panel()
		Research.reveal_ghost_project(f.state)
		f.state.current_research = PRECISION.duplicate()
		f.state.bought_upgrades = {STRIKE_LOGISTICS: true}
		f.view.redraw(f.state)
		var problem := f.check(GHOST, "Decode Ghost Signal · 1 RP", true)
		if problem != "":
			return problem
		for label: Label in f.screen.special_projects.find_children("*", "Label", true, false):
			if not label.is_visible_in_tree():
				return "'%s' is not visible" % label.text
		if f.shown().size() != 16:
			return "%d buttons are shown" % f.shown().size()

		f.state.reset()
		f.state.turn = 1
		f.state.research_points = 5.5
		f.view.redraw(f.state)
		if f.screen.special_projects.visible or f.button(GHOST).is_visible_in_tree():
			return "Special Projects is still there"
		return "" if f.panel() == fresh else "something is left of the earlier run")


## The view only hands the press on: the state and the panel stay as they were.
func test_press_calls_once_and_changes_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.unlocked_upgrades = {PRECISION: true}
		f.state.upgrade_points = 80.0
		f.view.redraw(f.state)
		var state_before := f.state.snapshot()
		var panel_before := f.panel()
		var problem := Helpers.press(f.button(PRECISION))
		if problem != "" or f.calls != [["buy", PRECISION]]:
			return "buying: %s, calls %s" % [problem, f.calls]
		f.calls.clear()
		problem = Helpers.press(f.button(PROBE_LOGISTICS))
		if problem != "" or f.calls != [["queue", PROBE_LOGISTICS]]:
			return "queueing: %s, calls %s" % [problem, f.calls]
		if f.state.snapshot() != state_before or f.panel() != panel_before:
			return "a press changed the state or the panel"
		return "")


func test_disabled_buttons_call_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		# Among them: too few UP to buy, too few RP, bought, in research, hidden.
		f.state.unlocked_upgrades = {PRECISION: true}
		f.state.upgrade_points = 79.0
		f.state.bought_upgrades = {STRIKE_LOGISTICS: true}
		f.state.current_research = PROBE_LOGISTICS.duplicate()
		f.view.redraw(f.state)
		if not f.enabled().is_empty():
			return "enabled: %s" % [f.enabled()]
		for button: Button in f.buttons():
			button.pressed.emit()
		if not f.calls.is_empty():
			return "calls: %s" % [f.calls]

		# READY_TO_BUY and AVAILABLE, but the game is over.
		f.state.upgrade_points = 1000.0
		f.state.research_points = 100.0
		f.state.game_over = true
		f.view.redraw(f.state)
		for button: Button in f.buttons():
			button.pressed.emit()
		return "" if f.calls.is_empty() else "calls after the end: %s" % [f.calls])


func test_modes() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1
		f.state.unlocked_upgrades = {PRECISION: true}
		f.state.upgrade_points = 80.0
		Research.reveal_ghost_project(f.state)
		f.view.redraw(f.state)
		var ordinary := f.panel()
		if f.enabled().size() != 4:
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
		if f.calls != [["buy", PRECISION], ["queue", GHOST]]:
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


## Each kind of label on every button at once, with the longest status row and the
## two security buttons that can also be shown.
func test_fits_the_window() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for path in ["%BuildDecoy", "%BuildDecoyDetail", "%EmergencyTeleport", "%EmergencyTeleportDetail"]:
			f.screen.get_node(path).show()
		var everything := {}
		for upgrade in _all_upgrades():
			everything[upgrade] = true
		for kind in ["cost in RP", "in research", "prerequisite", "cost in UP", "bought"]:
			f.state.reset()
			f.state.turn = 1
			f.state.research_points = 1000.0
			Research.reveal_ghost_project(f.state)
			f.state.current_research = TELEPORT.duplicate()
			if kind == "in research":
				f.state.research_queue = _all_upgrades()
			elif kind != "cost in RP":
				f.state.unlocked_upgrades = everything.duplicate()
			f.view.redraw(f.state)
			if kind == "bought":
				f.state.bought_upgrades = everything.duplicate()
				f.view.redraw(f.state)
			elif kind == "cost in UP":
				# No state has every prerequisite bought and no upgrade bought, so the
				# labels are put there by hand.
				for data in Balance.UPGRADE_TREE:
					f.button([data["group"], data["id"]]).text = \
							"%s · %d UP" % [data["name"], data["upgrade_cost"]]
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
		f.state.unlocked_upgrades = {PRECISION: true}
		f.state.upgrade_points = 80.0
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
