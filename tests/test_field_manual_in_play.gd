extends RefCounted
## The field manual never affects a run: T17 of hub/specs/field_manual.md, in each of its
## situations. The manual is one of this test's own, beside the play screen.

const Helpers := preload("res://tests/helpers.gd")
const ManualTests := preload("res://tests/test_field_manual.gd")
const Worlds := preload("res://tests/test_known_worlds_support.gd")

const PLAY_SCENE := "res://scenes/play.tscn"
const FRAMES := 100


## Opens the play screen, brings it into the situation, and compares the run before and
## after reading the manual. `prepare` gets the screen, before a redraw, and `act`, after
## it, presses what is needed. Both return "" or a problem.
func _read_during(prepare: Callable, act := Callable()) -> String:
	var root := (Engine.get_main_loop() as SceneTree).root
	var old_min_size := root.min_size
	root.min_size = Vector2i.ZERO
	var f := ManualTests.Fixture.new()
	var screen: PlayScreen = load(PLAY_SCENE).instantiate()
	screen.generator = _rng()
	f.window.add_child(screen)
	f.window.move_child(screen, 0)
	_put_signal(screen.game.state)
	var problem: String = prepare.call(screen)
	screen.redraw()
	if problem == "" and act.is_valid():
		problem = act.call(screen)
	if problem == "":
		problem = await _compare(f, screen)
	f.free_all()
	root.min_size = old_min_size
	return problem


func _compare(f: ManualTests.Fixture, screen: PlayScreen) -> String:
	await ManualTests.frames()
	var before := _run(screen)
	var texts := _texts(screen)
	var panel := screen.analyzer_panel.visible
	var bars := screen.spectrum.get_levels()

	f.manual.open()
	await ManualTests.frames(FRAMES)
	var bar := f.scroll().get_v_scroll_bar()
	f.scroll().scroll_vertical = int(bar.max_value)
	await ManualTests.frames()
	if f.scroll().scroll_vertical <= 0 or f.scope(&"NATURAL").scroll_value() <= 0.0:
		return "the manual was not read: at %d, its scope at %s" % [
				f.scroll().scroll_vertical, f.scope(&"NATURAL").scroll_value()]
	f.manual.close()
	if f.closings != 1:
		return "the manual did not close"

	var after := _run(screen)
	for part in before:
		if after[part] != before[part]:
			return "the %s changed from %s to %s" % [part, before[part], after[part]]
	screen.redraw()
	if _texts(screen) != texts:
		return "the texts of the play screen changed"
	if screen.analyzer_panel.visible != panel or screen.spectrum.get_levels() != bars:
		return "the analyzer panel changed"
	return ""


func _run(screen: PlayScreen) -> Dictionary:
	return {
		"snapshot": screen.game.state.snapshot(),
		"number of log entries": screen.game.state.log_entries.size(),
		"generator": screen.generator.state,
	}


## Every text of the play screen, with whether it is shown.
func _texts(screen: PlayScreen) -> Array:
	var result := []
	for node in screen.find_children("*", "Control", true, false):
		if node is Label or node is Button or node is RichTextLabel:
			result.append([String(node.name), node.text, node.is_visible_in_tree()])
	return result


func _rng() -> RandomNumberGenerator:
	var result := RandomNumberGenerator.new()
	result.seed = 1
	return result


## An ordinary signal, and nothing else going on.
func _put_signal(state: GameState) -> void:
	var target := SignalData.new()
	target.phase = &"NEUTRAL"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.confidence = &"HIGH"
	target.distance = 50
	target.is_civilization = true
	state.current_signal = target
	state.current_estimate = &"MODERATE"
	state.active_event = null


## Opens the analyzer and gives an answer that is not the signal's.
func _answer_wrong(screen: PlayScreen) -> String:
	var problem := Helpers.press(screen.open_analyzer)
	return problem if problem != "" else Helpers.press(screen.answer_button(&"NATURAL"))


func test_t17a_ordinary_signal() -> String:
	return await _read_during(func(_screen: PlayScreen) -> String: return "")


func test_t17b_analyzer_open_after_a_wrong_answer() -> String:
	return await _read_during(
			func(_screen: PlayScreen) -> String: return "",
			func(screen: PlayScreen) -> String:
				var problem := _answer_wrong(screen)
				if problem == "" and (not screen.analyzer_panel.is_visible_in_tree()
						or screen.game.state.analyzer_attempts_left != 1):
					problem = "the panel is not open with one attempt left"
				return problem)


func test_t17c_failed_strike_choice() -> String:
	return await _read_during(func(screen: PlayScreen) -> String:
		screen.game.state.failure_choice_pending = true
		screen.game.state.failed_weapon = &"RELATIVISTIC_STRIKE"
		return "",
		_check_choices.bind(["EmergencyCollapse", "WaitItOut"]))


func test_t17d_each_anomaly() -> String:
	var choices := {
		&"GHOST_SIGNAL": ["Investigate", "Ignore"],
		&"SPY_PROBE": ["Attack", "Ignore", "Contact"],
		&"TOMB_WORLD": ["Destroy", "Ignore", "Investigate"],
	}
	for type in choices:
		var problem := await _read_during(func(screen: PlayScreen) -> String:
			var state := screen.game.state
			state.active_event = Anomalies.create(type, _rng())
			state.current_signal = state.active_event
			state.current_estimate = &"EVENT"
			return "",
			_check_choices.bind(choices[type]))
		if problem != "":
			return "%s: %s" % [type, problem]
	return ""


func _check_choices(screen: PlayScreen, expected: Array) -> String:
	var shown := screen.choice_buttons.find_children("*", "Button", true, false).map(
			func(button): return String(button.name))
	return "" if shown == expected else "the choices are %s" % [shown]


func test_t17e_hunter() -> String:
	return await _read_during(func(screen: PlayScreen) -> String:
		var state := screen.game.state
		state.current_signal.is_hunter = true
		state.current_signal.is_threat = true
		state.current_estimate = &"HUNTER"
		state.hunter_active = true
		state.hunter_signal = state.current_signal
		state.hunter_turns_remaining = 4
		return "")


func test_t17f_game_over() -> String:
	return await _read_during(
			func(screen: PlayScreen) -> String:
				screen.game.state.detection = 95.0
				return "",
			func(screen: PlayScreen) -> String:
				var problem := _answer_wrong(screen)
				if problem == "" and not screen.game_over.is_visible_in_tree():
					problem = "the game is not over"
				return problem)


func test_t17g_known_world_on_the_scope() -> String:
	return await _read_during(
			func(screen: PlayScreen) -> String:
				var state := screen.game.state
				state.turn = 12
				var worlds := Worlds.new()
				worlds._returned(&"DEVELOPING", null, state)
				worlds._add(state, worlds._threat())
				worlds._add(state, worlds._harmless())
				return "",
			func(screen: PlayScreen) -> String:
				var state := screen.game.state
				var threats := state.known_worlds.map(
						func(world: KnownWorld) -> bool: return world.signal_data.is_threat)
				if threats != [true, true, false] or state.snapshot()["known_worlds"].size() != 3:
					return "the threats on the list are %s" % [threats]
				var shown := KnownWorlds.readout_values(state)
				return "" if shown.get("designation") == "KW-01" \
						and shown.get("stage_name") == "developing" \
						else "the world on the scope is %s" % shown)
