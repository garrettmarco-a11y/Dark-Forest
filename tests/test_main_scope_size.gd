extends "res://tests/test_main_known_worlds_support.gd"
## The scope keeps its size, whatever is on the screen: T96 to T98 of
## hub/specs/main_screen.md, "Sizes". One walk goes through every situation of T96 on one
## screen, mostly by presses.

const ResearchTests := preload("res://tests/test_research_view.gd")

const SIZES: Array[Vector2] = [Vector2(1280, 720), Vector2(1920, 1080)]
const DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const LONG_ENTRY := "A long entry that has to wrap in the log at every width it can have, with number %d of sixty at its end."


## The plain signal with nothing of an earlier situation left: no Hunter, no choice, no
## block, detection 0.
func _put_plain(state: GameState) -> void:
	_play._put_plain_signal(state)
	state.hunter_active = false
	state.hunter_signal = null
	state.failure_choice_pending = false
	state.failed_weapon = &""
	state.analyzer_verified = false
	state.analyzer_attempts_left = 2
	state.recon_states = {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"}
	state.detection = 0.0


## Goes through the situations of T96 in their order. `look` gets the screen and the name
## of each, after a redraw and three frames, and returns "" or a problem.
func _walk(size: Vector2, look: Callable) -> String:
	var f := Fixture.new(_play._rng(1))
	f.window.size = size
	var problem := await _walk_on(f, look)
	f.close()
	return "" if problem == "" else "%s: %s" % [size, problem]


func _walk_on(f: Fixture, look: Callable) -> String:
	var state := f.state
	var all: Array = Balance.UPGRADE_TREE.map(func(data): return [data["group"], data["id"]])
	var hit := Helpers.seed_for([PlayTests.HIT])
	var miss := Helpers.seed_for([PlayTests.ANY_CHANCE, PlayTests.STRIKE_MISS])
	var put_plain := _put_plain.bind(state)
	# Name, what sets the state or "" for nothing, button to press or "", seed for the press.
	var steps := [
		["the plain signal", put_plain, "", 1],
		["the open map", null, "MapButton", 1],
		["the map closed again", f.screen.galactic_map.close, "", 1],
		["a Hunter", _play._put_hunter.bind(state), "", 1],
		["the plain signal after a Hunter", put_plain, "", 1],
	]
	for case: Array in [[&"GHOST_SIGNAL", "Investigate"], [&"SPY_PROBE", "Attack"], [&"TOMB_WORLD", "Ignore"]]:
		steps.append(["%s" % case[0], _play._put_anomaly.bind(state, case[0]), "", 1])
		steps.append(["the signal after %s" % case[0], null, case[1], 1])
		steps.append(["the plain signal after %s" % case[0], put_plain, "", 1])
	steps.append_array([
		["a returning world", func() -> void:
			state.turn = 130
			_add_many(state, 99)
			_put_returning(state, &"DEVELOPING", 123), "", 1],
		["the plain signal after a returning world", put_plain, "", 1],
		["a strike that missed", null, "RelativisticStrike", miss],
		["the signal after Wait It Out", null, "WaitItOut", 1],
		["the panel open", put_plain, "OpenAnalyzer", 1],
		["the panel closed", null, "CloseAnalyzer", 1],
		["the probe's block", null, "StealthProbe", hit],
		["the spy's block", null, "QuantumSpy", hit],
		["the panel open with two blocks", null, "OpenAnalyzer", 1],
		["the verified block", null, "COMPLEX", 1],
		["every upgrade owned", _play._own_everything.bind(state), "", 1],
		["every upgrade queued", func() -> void:
			state.owned_upgrades.clear()
			state.current_research = all[0].duplicate()
			state.research_queue = all.slice(1).duplicate(true), "", 1],
		["no upgrade affordable", func() -> void:
			state.current_research = []
			state.research_queue = []
			state.resources = 0.0, "", 1],
		["all five security buttons", func() -> void:
			_put_plain(state)
			_play._put_hunter(state)
			state.owned_upgrades[DECOYS] = true
			state.owned_upgrades[TELEPORT] = true, "", 1],
		["12 worlds and 60 long entries", func() -> void:
			_put_plain(state)
			state.known_worlds.clear()
			_play._put_full_list(state)
			for i in 60:
				state.add_log(LONG_ENTRY % i), "", 1],
		["an ending", func() -> void: Endings.finish(state, &"DETECTED"), "", 1],
		["New Game", null, "NewGameButton", 1],
	])
	for step: Array in steps:
		if step[1] != null:
			step[1].call()
			f.screen.redraw()
		if step[2] != "":
			f.screen.generator.seed = step[3]
			var found := f.press(step[2])
			if found != "":
				return "%s: %s" % [step[0], found]
			f.screen.redraw()
		await _frames()
		var problem := _setup_problem(f, step[0])
		if problem == "":
			problem = look.call(f, step[0])
		if problem != "":
			return "%s: %s" % [step[0], problem]
	return ""


## "" if the screen really shows the situation, where it could easily be another one.
func _setup_problem(f: Fixture, situation: String) -> String:
	var state := f.state
	if state.game_over != (situation == "an ending"):
		return "the run is over: %s" % state.game_over
	var special := f.screen.special_projects.is_visible_in_tree()
	match situation:
		"the plain signal":
			return "Special Projects is shown" if special else ""
		"the open map", "the map closed again":
			var open := situation == "the open map"
			return "" if f.screen.galactic_map.is_visible_in_tree() == open \
					and f.screen.content.visible != open else "the map is not as wanted"
		"the signal after GHOST_SIGNAL":
			return "" if special else "Special Projects is hidden"
		"a returning world":
			return "" if f.screen.readout.get_parsed_text().begins_with("Known world: KW-100 ") else "it is not there"
		"a strike that missed":
			return "" if f.can_press("WaitItOut") else "there is no choice"
		"the verified block":
			var blocks := f.screen.readout.get_parsed_text().count("INTEL")
			return "" if blocks == 3 else "there are %d blocks" % blocks
		"every upgrade queued", "every upgrade owned":
			var word := "Queued" if situation.ends_with("queued") else "Owned"
			var wrong := f.shown_in("UpgradeTrees").filter(func(wanted): return not f.text(wanted).ends_with(word))
			return "" if wrong.size() == (1 if word == "Queued" else 0) else "not so for %s" % [wrong]
		"all five security buttons":
			return "" if f.shown_in("SecurityActions").size() == 5 else "they are not shown"
	return ""


func test_t96_the_scope_keeps_its_size() -> String:
	for size in SIZES:
		# By the rectangle, the situations that have it.
		var seen := {}
		var problem := await _walk(size, func(f: Fixture, situation: String) -> String:
			seen.get_or_add(f.screen.scope.get_global_rect(), []).append(situation)
			return "")
		if problem != "":
			return problem
		if seen.size() != 1:
			return "%s: the scope has several rectangles: %s" % [size, seen]
		var place: Rect2 = seen.keys()[0]
		print("  the scope at %s: %s in all %d situations" % [size, place, seen[place].size()])
		if place.size.x < 300 or place.size.y < (240 if size.y == 720 else 100):
			return "%s: the scope is only %s" % [size, place.size]
	return ""


func test_t97_heights_and_a_long_readout() -> String:
	for size in SIZES:
		var heights := {}
		var problem := await _walk(size, func(f: Fixture, situation: String) -> String:
			var found := ["ActionsPanel", "Bottom", "Readout"].map(func(part): return f.find(part).size.y)
			heights.get_or_add(found, []).append(situation)
			return "")
		if problem != "":
			return problem
		if heights.size() != 1:
			return "%s: ActionsPanel, Bottom and Readout have several heights: %s" % [size, heights]
		problem = await _on_plain(func(f: Fixture) -> String:
			f.window.size = size
			await _frames()
			var readout := f.screen.readout
			var before := readout.size.y
			var lines := int(before / 20.0) + 40
			readout.text = "\n".join(range(lines).map(func(i): return "Line %d" % i))
			await _frames()
			if _bar(readout).max_value <= _bar(readout).page:
				return "the long text does not scroll"
			if readout.size.y != before or before != heights.keys()[0][2] or readout.fit_content:
				return "the readout is %s high, before %s, fit_content %s" % [
						readout.size.y, before, readout.fit_content]
			return "")
		if problem != "":
			return "%s: %s" % [size, problem]
	return ""


## Every visible state of T28 through the rules, and then one line and two by code.
func test_t98_upgrade_buttons_keep_their_size() -> String:
	for size in SIZES:
		var problem := await _on_plain(func(f: Fixture) -> String:
			f.window.size = size
			for upgrade: Array in ResearchTests.FIRST_LINES:
				var found := await _button_problem(f, upgrade)
				if found != "":
					return "%s: %s" % [upgrade, found]
			return "")
		if problem != "":
			return "%s: %s" % [size, problem]
	return ""


func _button_problem(f: Fixture, upgrade: Array) -> String:
	var research := ResearchTests.new()
	var button: Button = f.find("%s_%s" % upgrade)
	var price: float = Research.upgrade_data(upgrade)["price"]
	var first_line: String = ResearchTests.FIRST_LINES[upgrade][0]
	var prerequisite: String = ResearchTests.FIRST_LINES[upgrade][1]
	var rows := [[&"OWNED", 0.0], [&"IN_PROGRESS", 0.0], [&"IN_PROGRESS", 1.0], [&"IN_PROGRESS", 2.0],
			[&"QUEUED", 0.0], [&"CANNOT_AFFORD", price - 0.1], [&"AVAILABLE", price]]
	var second_lines := ["Owned", "In progress: 3 turns left", "In progress: 1 turn left", "Queued"]
	if prerequisite != "":
		rows.append([&"NEEDS_PREREQUISITE", 0.0])
		second_lines.append("Needs " + prerequisite)
	# By the size, the states that have it.
	var sizes := {}
	for row: Array in rows:
		research._put(f.state, upgrade, row[0], row[1])
		# Without this the signal of the run is gone.
		_play._put_plain_signal(f.state)
		if row[0] in [&"CANNOT_AFFORD", &"AVAILABLE"]:
			f.state.resources = row[1]
		if Research.upgrade_state(f.state, upgrade) != row[0]:
			return "the state is not %s" % row[0]
		f.screen.redraw()
		if (button.text == first_line) != (row[0] in [&"CANNOT_AFFORD", &"AVAILABLE"]):
			return "%s: it says '%s'" % [row[0], button.text]
		await _frames(2)
		sizes.get_or_add(button.size, []).append(row)
	# One line on every button, which no state of a game gives: the worst case.
	for other: Array in ResearchTests.FIRST_LINES:
		f.find("%s_%s" % other).text = ResearchTests.FIRST_LINES[other][0]
	await _frames(2)
	sizes.get_or_add(button.size, []).append("one line")
	for line: String in second_lines:
		button.text = first_line + "\n" + line
		await _frames(2)
		sizes.get_or_add(button.size, []).append(line)
	if sizes.size() != 1:
		return "it has several sizes: %s" % sizes
	return "" if sizes.keys()[0].y == 42.0 else "it is %s high" % sizes.keys()[0].y
