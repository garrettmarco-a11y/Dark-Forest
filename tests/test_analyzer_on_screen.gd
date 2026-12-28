extends RefCounted
## Tests of scripts/ui/analyzer_view.gd, and of the analyzer and the scope on the screen
## that is played: T11, T43 to T58 and T73 of hub/specs/main_screen.md, whose numbers these are.
## T57 is in test_sources.gd. T59 to T61, a Hunter and the player's decoys, are here too,
## as they check the scope in the same way. Buttons are pressed as a player could, unless a test emits
## `pressed` itself. Names and texts are written out here on purpose.

const Helpers := preload("res://tests/helpers.gd")
const PlayTests := preload("res://tests/test_play_screen.gd")
const SignalTests := preload("res://tests/test_signal_view.gd")
const Fixture := PlayTests.Fixture

const SEED_LIMIT := 5000

const ANSWERS := {
	"NATURAL": "Natural noise", "SIMPLE": "Simple pulse", "COMPLEX": "Complex beat",
	"MATHEMATICAL": "Stepped math", "BROADCAST": "Broadcast", "REPEATING_ECHO": "Echo decay",
}
## The analyzer's buttons.
const IN_THE_PANEL := ["CloseAnalyzer", "NATURAL", "SIMPLE", "COMPLEX", "MATHEMATICAL",
	"BROADCAST", "REPEATING_ECHO"]
const TYPE_NAMES := ["Natural phenomena", "Simple repeating pattern", "Complex modulation",
	"Mathematical sequences", "Directed broadcast", "Repeating Echo"]
const ORDINARY_TYPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST",
]

const TWO_LEFT := "Attempts remaining: 2 · Wrong match raises detection"
const ONE_LEFT := "Attempts remaining: 1 · Wrong match raises detection"
const NONE_LEFT := "Attempts remaining: 0 · Wrong match raises detection"
const MISMATCH := "Turn 1: Decipher mismatch — spectrogram does not fit that class. +10 detection."
const EXHAUSTED := "Turn 1: Analyzer exhausted on this signature."
const DETECTED := "Turn 1: DISASTER! A powerful civilization has detected you!"
const VERIFIED_HEADING := "── DECIPHERED INTELLIGENCE ──"
const PROBE_HEADING := "── STEALTH PROBE INTEL ──"
const SPY_HEADING := "── QUANTUM SPY INTEL ──"
const SUPPRESSION := "Tech suppression: target suppressed — strikes on this signal add no detection"

const LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const ADVANCED_DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]

# Rolls against the plain signal, for Helpers.seed_for.
const PROBE_HITS := [PlayTests.HIT]
const SPY_HITS := [PlayTests.HIT]
const STRIKE_MISSES := [PlayTests.ANY_CHANCE, PlayTests.STRIKE_MISS]

## Its helpers put signals on the scope.
var _play := PlayTests.new()


# --- Helpers ---

## Opens the screen on turn 1 with the plain signal, gives it to the body, which may wait
## and returns "" or a problem, and frees it.
func _on_plain(body: Callable, counting := false) -> String:
	var fixture := Fixture.new(_play._rng(1), counting)
	_play._put_plain_signal(fixture.state)
	fixture.screen.redraw()
	var problem: String = await body.call(fixture)
	fixture.close()
	return problem


func _frames() -> void:
	for i in 3:
		await (Engine.get_main_loop() as SceneTree).process_frame


func _first_problem(problems: Array) -> String:
	return _play._first_problem(problems)


func _snapshot(f: Fixture) -> Array:
	return [f.state.snapshot(), f.screen.generator.state]


func _bars(f: Fixture) -> Array:
	return f.screen.spectrum.get_levels()


## "" if the panel, the button and the readout are as they should be with the panel open.
func _check_open(f: Fixture) -> String:
	if not f.screen.analyzer_panel.is_visible_in_tree():
		return "the panel is not shown"
	if f.screen.readout.visible:
		return "the readout is shown beside the panel"
	if not f.screen.open_analyzer.is_visible_in_tree() or not f.screen.open_analyzer.disabled:
		return "the open button is not shown and disabled"
	for wanted in IN_THE_PANEL:
		if not f.can_press(wanted):
			return "%s cannot be pressed" % wanted
	return ""


## The same with the panel closed. `offered`: the analyzer can be opened.
func _check_closed(f: Fixture, offered: bool) -> String:
	if f.screen.analyzer_panel.visible:
		return "the panel is shown"
	if not f.screen.readout.is_visible_in_tree():
		return "the readout is not shown"
	if f.screen.open_analyzer.visible != offered or f.can_press("OpenAnalyzer") != offered:
		return "the open button is shown: %s, enabled: %s" % [
				f.screen.open_analyzer.visible, f.can_press("OpenAnalyzer")]
	for wanted in IN_THE_PANEL + ([] if offered else ["OpenAnalyzer"]):
		if not f.find(wanted).disabled:
			return "%s is not disabled" % wanted
	return ""


func _check_unresolved(f: Fixture) -> String:
	var text := f.screen.readout.get_parsed_text()
	if not text.contains("\nModulation family: unresolved\n"):
		return "the readout does not say unresolved: %s" % text
	return "the readout has a block: %s" % text if text.contains("──") else ""


## Everything about the look of the six answers but their labels.
func _looks_of_answers(f: Fixture) -> Array:
	return ANSWERS.keys().map(func(id: String) -> Array:
		var button: Button = f.find(id)
		var look := [button.disabled, button.theme, button.theme_type_variation, button.modulate,
				button.self_modulate, button.flat, button.icon, button.material, button.tooltip_text,
				button.accessibility_name, button.accessibility_description, button.button_pressed]
		for property in button.get_property_list():
			if String(property["name"]).begins_with("theme_override_"):
				look.append(button.get(property["name"]))
		for color in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color",
				"font_focus_color"]:
			look.append(button.get_theme_color(color))
		for box in ["normal", "hover", "pressed", "disabled", "focus"]:
			look.append(button.get_theme_stylebox(box))
		return look)


func _check_answers_alike(f: Fixture) -> String:
	var looks := _looks_of_answers(f)
	for look in looks:
		if look != looks[0]:
			return "the answers do not look alike"
	return "the answers have a tooltip" if looks[0][8] != "" else ""


# --- T11 and T73: scrolling, by presses ---

## "" if every line from the heading to the end of the block's last paragraph is whole
## inside the readout. The block has this many paragraphs, the heading included.
func _block_problem(readout: RichTextLabel, heading: String, paragraphs: int) -> String:
	var text := readout.get_parsed_text()
	if text.count(heading) != 1:
		return "'%s' is there %d times" % [heading, text.count(heading)]
	var first := text.substr(0, text.find(heading)).count("\n")
	var after := first + paragraphs
	var top := readout.get_paragraph_offset(first)
	var bottom := readout.get_paragraph_offset(after) if after < readout.get_paragraph_count() \
			else float(readout.get_content_height())
	var bar := readout.get_v_scroll_bar()
	if top < bar.value or bottom > bar.value + bar.page:
		return "'%s' is at %s to %s, but %s to %s is seen" % [
				heading, top, bottom, bar.value, bar.value + bar.page]
	return ""


## "" if the spy's block is whole inside the readout and ends the text, with its last
## paragraph, about the suppression, on the last two lines.
func _spy_block_problem(readout: RichTextLabel) -> String:
	var text := readout.get_parsed_text()
	if not text.ends_with("\n" + SUPPRESSION):
		return "the readout does not end with the suppression line"
	var start := readout.get_character_line(text.length() - SUPPRESSION.length())
	var end := readout.get_character_line(text.length() - 1)
	if end - start != 1 or end != readout.get_line_count() - 1:
		return "the suppression line is on lines %d to %d of %d" % [start, end, readout.get_line_count()]
	return _block_problem(readout, SPY_HEADING, 4)


func test_t11_scrolling_by_presses() -> String:
	var probe := ["StealthProbe", PROBE_HITS]
	var spy := ["QuantumSpy", SPY_HITS]
	for order in [[probe, spy, ["COMPLEX", []]], [["COMPLEX", []], probe]]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			Research.reveal_ghost_project(f.state)
			f.screen.redraw()
			await _frames()
			var readout := f.screen.readout
			var bar := readout.get_v_scroll_bar()
			for step in order:
				var found := ""
				if step[0] == "COMPLEX":
					found = f.press("OpenAnalyzer")
					await _frames()
				else:
					f.screen.generator.seed = Helpers.seed_for(step[1])
				if found == "":
					found = f.press(step[0])
				await _frames()
				if found == "" and bar.max_value <= bar.page:
					found = "the text fits, so scrolling is not tested"
				if found == "" and step[0] == "COMPLEX":
					found = SignalTests.verified_block_problem(readout)
				elif found == "" and bar.value + bar.page < bar.max_value:
					found = "the readout is not at its end"
				if found == "" and step[0] == "StealthProbe":
					found = _block_problem(readout, PROBE_HEADING, 3)
				elif found == "" and step[0] == "QuantumSpy":
					found = _spy_block_problem(readout)
				if found != "":
					return "after %s %s" % [step[0], found]
			f.screen.generator.seed = _seed_for_next(f, "ordinary signal")
			var found := f.press("DoNothing")
			await _frames()
			if found == "" and (f.state.turn != 2 or _play._mode(f.state) != "ordinary signal"):
				found = "no ordinary signal follows"
			return "on the new turn it is at %s" % bar.value if found == "" and bar.value != 0 else found)
		if problem != "":
			return "%s first: %s" % [order[0][0], problem]
	return ""


## With the two longest traits, so that the spy's block is as large as it can be.
func test_t73_both_intel_blocks() -> String:
	# Hits in spite of the first trait, which makes both weapons less effective.
	var hit := [{"randi": [1, 100], "in": [1, 10]}]
	for order: Array in [["StealthProbe", "QuantumSpy"], ["QuantumSpy", "StealthProbe"]]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			Research.reveal_ghost_project(f.state)
			f.state.current_signal.traits.assign([&"TECHNOLOGICALLY_ADVANCED", &"NATURALLY_STEALTHY"])
			f.screen.redraw()
			await _frames()
			for wanted: String in order:
				f.screen.generator.seed = Helpers.seed_for(hit)
				var found := f.press(wanted)
				await _frames()
				if found != "":
					return found
			for weapon: StringName in [&"STEALTH_PROBE", &"QUANTUM_SPY"]:
				if f.state.recon_states[weapon] != &"SUCCEEDED":
					return "%s did not succeed" % weapon
			var readout := f.screen.readout
			var bar := readout.get_v_scroll_bar()
			if bar.value <= 0 or bar.value + bar.page < bar.max_value:
				return "the readout is at %s, not at its end" % bar.value
			var text := readout.get_parsed_text()
			if not text.contains("\nObserved traits: Technologically Advanced, Naturally Stealthy\n"):
				return "the traits are not in the readout: %s" % text
			# The probe's block has two lines once the spy has succeeded.
			var probe := text.find("\n\n" + PROBE_HEADING + "\n")
			var between := text.substr(probe, text.find("\n\n" + SPY_HEADING + "\n") - probe)
			if probe == -1 or between.count("\n") != 3:
				return "the probe's block is not right above the spy's: %s" % text
			var found := _block_problem(readout, PROBE_HEADING, 2)
			return found if found != "" else _spy_block_problem(readout))
		if problem != "":
			return "%s first: %s" % [order[0], problem]
	return ""


## A generator seed after which Do Nothing brings this mode. Plays copies of the run,
## which must be on its first turn with a plain signal.
func _seed_for_next(f: Fixture, mode: String) -> int:
	for candidate in SEED_LIMIT:
		var game := Game.new(_play._rng(1))
		game.new_game()
		_play._put_plain_signal(game.state)
		game.state.detection = f.state.detection
		game.rng.seed = candidate
		game.take_no_action()
		if _play._mode(game.state) == mode:
			return candidate
	return -1


# --- The panel ---

func test_t43_open_close_and_open_again() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var before := _snapshot(f)
		var problem := _check_closed(f, true)
		if problem != "":
			return "before: " + problem
		problem = f.press("OpenAnalyzer")
		if problem == "":
			problem = _check_open(f)
		if problem == "":
			problem = f.compare_texts({"AnalyzerTitle": "Frequency Analysis — match the peak pattern",
				"AttemptsLabel": TWO_LEFT, "CloseAnalyzer": "Close Analyzer"})
		if problem != "":
			return "open: " + problem
		var labels := f.find("Answers").get_children().map(func(b): return [String(b.name), b.text])
		var ruled: Array = Analyzer.view(f.state)["answers"].map(
				func(answer): return [String(answer["id"]), answer["label"]])
		var expected := ANSWERS.keys().map(func(id): return [id, ANSWERS[id]])
		if labels != expected or ruled != expected:
			return "the answers are %s, by the rules %s" % [labels, ruled]
		var bars := _bars(f)
		# Edge case 18: the second press of a double click.
		f.screen.open_analyzer.pressed.emit()
		problem = _check_open(f)
		if problem != "" or _snapshot(f) != before:
			return "after a second press on the open button: %s" % problem
		problem = f.press("CloseAnalyzer")
		if problem == "":
			problem = _check_closed(f, true)
		if problem != "" or _snapshot(f) != before:
			return "closed: %s" % problem
		problem = f.press("OpenAnalyzer")
		if problem == "":
			problem = _check_open(f)
		if problem != "" or _snapshot(f) != before:
			return "open again: %s" % problem
		return "" if bars.size() == 10 and _bars(f) == bars else "the bars are not the same again")


## The last part of T44. The rest is in test_spectrum_view.gd.
func test_t44_levels_are_those_of_the_rules() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("OpenAnalyzer")
		if problem != "":
			return problem
		var bands: Array = Analyzer.view(f.state)["bands"]
		if bands.size() != 10 or _bars(f) != bands:
			return "the levels are %s, not %s" % [_bars(f), bands]
		return "")


func test_one_redraw_for_each_press() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		for wanted in ["OpenAnalyzer", "CloseAnalyzer", "OpenAnalyzer", "SIMPLE", "COMPLEX"]:
			var redraws: int = f.screen.redraws
			var problem := f.press(wanted)
			if problem != "":
				return problem
			if f.screen.redraws != redraws + 1:
				return "%s redrew %d times" % [wanted, f.screen.redraws - redraws]
		return "", true)


# --- Answers ---

func test_t45_right_answer() -> String:
	var problem := await _on_plain(func(f: Fixture) -> String:
		return _check_right_answer(f, "[color=lime]CONFIRMED — artificial origin[/color]", [
			"Turn 1: Decipher success. Pattern matches Complex modulation.",
			"Turn 1: Verified technosignature — artificial origin confirmed."]))
	if problem != "":
		return "a civilization: " + problem
	problem = await _on_plain(func(f: Fixture) -> String:
		f.state.current_signal.source = &"GAS_GIANT"
		f.state.current_signal.is_civilization = false
		f.screen.redraw()
		return _check_right_answer(f, "[color=#888]NOT DETECTED — natural[/color]", [
			"Turn 1: Decipher success. Pattern matches Complex modulation."]))
	return "" if problem == "" else "no civilization: " + problem


func _check_right_answer(f: Fixture, technosignature: String, lines: Array) -> String:
	var figures := {}
	for wanted in ["TurnLabel", "ResourcesLabel", "DetectionMeter/ValueLabel"]:
		figures[wanted] = f.text(wanted)
	var actions := f.enabled().filter(func(wanted): return wanted in PlayTests.ACTIONS)
	var log_before := f.log_lines()
	var problem := f.press_all(["OpenAnalyzer", "COMPLEX"])
	if problem == "":
		problem = _check_closed(f, false)
	if problem == "":
		problem = f.compare_texts(figures)
	if problem != "":
		return problem
	var raw := f.screen.readout.text
	if not raw.contains("\n[b]Modulation family:[/b] Complex modulation\n"):
		return "the readout does not name the modulation"
	if not raw.ends_with("\n\n[color=#88ffcc][b]%s[/b][/color]\n" % VERIFIED_HEADING
			+ "[b]Verified modulation:[/b] Complex modulation\n[b]Technosignature:[/b] "
			+ technosignature):
		return "the readout has no such block: '%s'" % raw
	log_before.append_array(PackedStringArray(lines))
	if f.log_lines() != log_before:
		return "the log is %s" % [f.log_lines()]
	if actions.size() != 5 or f.enabled().filter(
			func(wanted): return wanted in PlayTests.ACTIONS) != actions:
		return "the five actions are not as they were"
	return ""


## Edge case 22.
func test_t46_right_answer_finishes_research() -> String:
	var problem := await _on_plain(func(f: Fixture) -> String:
		f.state.resources = 70.0
		f.state.current_research = LOGISTICS.duplicate()
		f.state.research_progress = 2
		f.state.research_queue = [PRECISION.duplicate()]
		f.screen.redraw()
		if not f.text("RelativisticStrikeDetail").begins_with("Cost: 80.0 resources") \
				or f.can_press("RelativisticStrike"):
			return "before, the strike is '%s'" % f.text("RelativisticStrikeDetail")
		var found := f.press_all(["OpenAnalyzer", "COMPLEX"])
		if found == "" and not f.can_press("RelativisticStrike"):
			found = "the strike is not enabled"
		if found != "":
			return found
		return f.compare_texts({"TurnLabel": "Turn: 1",
			"RelativisticStrikeDetail": "Cost: 65.6 resources\nEffectiveness: 90%",
			"RELATIVISTIC_STRIKE_LOGISTICS": "Logistics · 70 res\nOwned",
			"CurrentLabel": "Researching: Precision (0/3)", "QueueLabel": "Queue: —"}))
	if problem != "":
		return "Logistics: " + problem
	problem = await _on_plain(func(f: Fixture) -> String:
		f.state.resources = 100.0
		f.state.current_research = ADVANCED_DECOYS.duplicate()
		f.state.research_progress = 2
		f.screen.redraw()
		if f.screen.build_decoy.visible:
			return "Build Decoy is shown before"
		var found := f.press_all(["OpenAnalyzer", "COMPLEX"])
		return found if found != "" or f.can_press("BuildDecoy") else "Build Decoy cannot be pressed")
	return "" if problem == "" else "Advanced Decoys: " + problem


func test_t47_first_wrong_answer() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.detection = 20.0
		f.screen.redraw()
		var problem := f.press("OpenAnalyzer")
		if problem != "":
			return problem
		var first_bars := _bars(f)
		var looks := _looks_of_answers(f)
		var readout := f.screen.readout.text
		problem = f.press("SIMPLE")
		var after := {"AttemptsLabel": ONE_LEFT, "DetectionMeter/ValueLabel": "30%",
				"TurnLabel": "Turn: 1"}
		if problem == "":
			problem = _first_problem([_check_open(f), f.compare_texts(after), _check_answers_alike(f)])
		if problem != "":
			return problem
		var second_bars := _bars(f)
		if second_bars == first_bars or second_bars != Analyzer.spectrum(f.state.current_signal, 2):
			return "the bars are not those of the second spectrum"
		if _looks_of_answers(f) != looks:
			return "the answers look different"
		if f.screen.readout.text != readout:
			return "the hidden readout changed"
		if f.log_lines()[-1] != MISMATCH:
			return "the last line is '%s'" % f.log_lines()[-1]
		problem = f.press_all(["CloseAnalyzer", "OpenAnalyzer"])
		if problem == "":
			problem = _first_problem([_check_open(f), f.compare_texts(after)])
		return problem if problem != "" or _bars(f) == second_bars else "the bars changed")


## Edge case 17.
func test_t48_second_wrong_answer() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.detection = 20.0
		f.screen.redraw()
		var problem := f.press_all(["OpenAnalyzer", "SIMPLE", "SIMPLE"])
		if problem == "":
			problem = _first_problem([_check_closed(f, false), _check_unresolved(f), f.compare_texts({
				"DetectionMeter/ValueLabel": "40%", "AttemptsLabel": NONE_LEFT, "TurnLabel": "Turn: 1"})])
		if problem != "":
			return problem
		if f.log_lines().slice(-3) != PackedStringArray([MISMATCH, MISMATCH, EXHAUSTED]):
			return "the log ends with %s" % [f.log_lines().slice(-3)]
		var before := _snapshot(f)
		var texts := f.texts_without_log()
		f.find("SIMPLE").pressed.emit()
		return "" if _snapshot(f) == before and f.texts_without_log() == texts else "a third press did something")


## Edge case 24.
func test_t49_wrong_answer_that_ends_the_run() -> String:
	for wrong_before: int in [0, 1]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			f.state.detection = 90.0 - 10 * wrong_before
			f.screen.redraw()
			var found := f.press("OpenAnalyzer")
			for i in wrong_before + 1:
				if found == "":
					found = f.press("SIMPLE")
			if found == "":
				found = _first_problem([_check_closed(f, false), _check_unresolved(f),
						f.compare_texts({"GameOverTitle": "Detected", "TurnLabel": "Turn: 1"})])
			if found != "":
				return found
			if not f.screen.game_over.is_visible_in_tree() \
					or f.enabled() != ["NewGameButton", "MainMenuButton"]:
				return "the message is shown: %s, enabled are %s" % [
						f.screen.game_over.is_visible_in_tree(), f.enabled()]
			if f.log_lines()[-1] != DETECTED:
				return "the last line is '%s'" % f.log_lines()[-1]
			var scope := f.screen.scope
			var value := scope.scroll_value()
			scope.advance(1.0)
			if scope.trace_points().is_empty() or scope.scroll_value() != value:
				return "the scope is empty or moves"
			for first_seed in [_play._ordinary_seed(), 42]:
				f.screen.generator.seed = first_seed
				found = f.press("NewGameButton")
				if found == "":
					found = _first_problem([f.compare_texts({"TurnLabel": "Turn: 1", "AttemptsLabel": TWO_LEFT}),
							_check_closed(f, _play._mode(f.state) == "ordinary signal")])
				if found != "":
					return "after New Game with seed %d: %s" % [first_seed, found]
				# To the next New Game.
				Endings.finish(f.state, &"DETECTED")
				f.screen.redraw()
			return "")
		if problem != "":
			return "%d wrong before: %s" % [wrong_before, problem]
	return ""


## R4, rule 4, when the run ends on the same turn: the message must not disturb the layout
## of the screen behind it. Once by a wrong answer, with the readout hidden until then, and
## once by a redraw with the readout in view.
## SPEC GAP: T49. The spec says to fill the readout with all three blocks. With the verified
## one the analyzer cannot be opened, so it has the other two, which are enough to scroll.
func test_t49_an_ending_keeps_the_position() -> String:
	for by_answer: bool in [true, false]:
		for start: int in [6, 20, 40]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				Research.reveal_ghost_project(f.state)
				f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
				f.state.detection = 90.0
				f.screen.redraw()
				await _frames()
				var bar := f.screen.readout.get_v_scroll_bar()
				bar.value = start
				await _frames()
				var height := f.screen.get_combined_minimum_size().y
				var highest := [0.0]
				f.screen.minimum_size_changed.connect(func() -> void:
					highest[0] = maxf(highest[0], f.screen.get_combined_minimum_size().y))
				if by_answer:
					var found := f.press("OpenAnalyzer")
					await _frames()
					if found == "":
						found = f.press("SIMPLE")
					if found != "":
						return found
				else:
					Endings.finish(f.state, &"DETECTED")
					f.screen.redraw()
				await _frames()
				if not f.screen.game_over.is_visible_in_tree():
					return "the run did not end"
				if bar.max_value - bar.page < start:
					return "the text fits, so scrolling is not tested"
				if highest[0] > f.window.size.y:
					return "the screen needed a height of %s, before it %s" % [highest[0], height]
				return "" if bar.value == start else "it is at %s" % bar.value)
			if problem != "":
				return "from %d, by an answer: %s: %s" % [start, by_answer, problem]
	return ""


## A block gained behind the panel is still scrolled to when a wrong answer ends the run.
func test_t49_an_ending_still_shows_a_new_block() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		Research.reveal_ghost_project(f.state)
		f.state.detection = 90.0
		f.screen.redraw()
		await _frames()
		var problem := f.press("OpenAnalyzer")
		await _frames()
		f.state.recon_states[&"STEALTH_PROBE"] = &"SUCCEEDED"
		f.screen.redraw()
		if problem == "":
			problem = f.press("SIMPLE")
		await _frames()
		if problem != "":
			return problem
		if not f.screen.game_over.is_visible_in_tree():
			return "the run did not end"
		var bar := f.screen.readout.get_v_scroll_bar()
		return "" if bar.value > 0 and bar.value + bar.page >= bar.max_value \
				else "it is at %s, not at its end" % bar.value)


# --- When the panel closes, and when it does not ---

func test_t50_new_signal_closes_the_panel() -> String:
	for mode: String in ["ordinary signal", "anomaly", "Hunter", "New Game"]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			# A block, and Special Projects, so that there is something to scroll.
			Research.reveal_ghost_project(f.state)
			f.state.recon_states[&"STEALTH_PROBE"] = &"SUCCEEDED"
			f.screen.redraw()
			await _frames()
			var bar := f.screen.readout.get_v_scroll_bar()
			if bar.value == 0:
				return "the readout is not scrolled before"
			var found := f.press_all(["OpenAnalyzer", "SIMPLE"])
			if found == "":
				found = _check_open(f)
			if found != "":
				return found
			if mode == "New Game":
				f.screen.generator.seed = _play._ordinary_seed()
				f.screen.game.new_game()
				f.screen.redraw()
			else:
				if mode == "Hunter":
					f.state.detection = 60.0
					f.screen.redraw()
				f.screen.generator.seed = _seed_for_next(f, mode)
				found = f.press("DoNothing")
			await _frames()
			if found != "":
				return found
			var expected := "ordinary signal" if mode == "New Game" else mode
			if _play._mode(f.state) != expected or f.state.turn != (1 if mode == "New Game" else 2):
				return "it led to %s" % _play._where(f.state)
			found = _first_problem([_check_closed(f, expected == "ordinary signal"),
					f.compare_texts({"AttemptsLabel": TWO_LEFT})])
			if found == "" and bar.value != 0:
				found = "the readout is at %s" % bar.value
			if found != "" or expected != "ordinary signal":
				return found
			found = f.press("OpenAnalyzer")
			if found != "":
				return found
			return "" if _bars(f) == Analyzer.spectrum(f.state.current_signal, 1) \
					else "the bars are not the new signal's first spectrum")
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


## Edge case 20.
func test_t51_other_presses_leave_it_open() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var twin := Game.new(_play._rng(1))
		twin.new_game()
		_play._put_plain_signal(twin.state)
		var probe_seed := Helpers.seed_for(PROBE_HITS)
		for game: Game in [f.screen.game, twin]:
			Research.reveal_ghost_project(game.state)
			game.state.resources = 5000.0
			game.rng.seed = probe_seed
		f.screen.redraw()
		var problem := f.press("OpenAnalyzer")
		if problem != "":
			return problem
		var bars := _bars(f)
		var steps := {
			"StealthProbe": twin.use_weapon.bind(&"STEALTH_PROBE"),
			"Scramblers": twin.upgrade_scramblers,
			"RELATIVISTIC_STRIKE_PRECISION": twin.queue_research.bind(PRECISION),
		}
		for wanted: String in steps:
			var before := _snapshot(f)
			problem = f.press(wanted)
			steps[wanted].call()
			await _frames()
			if problem == "" and _snapshot(f) == before:
				problem = "nothing happened"
			if problem == "":
				problem = _first_problem([_play._compare(f, twin), _check_open(f),
						f.compare_texts({"AttemptsLabel": TWO_LEFT})])
			if problem == "" and _bars(f) != bars:
				problem = "the bars changed"
			if problem != "":
				return "%s: %s" % [wanted, problem]
		if f.can_press("StealthProbe"):
			return "the probe can be used again"
		problem = f.press("CloseAnalyzer")
		await _frames()
		if problem != "":
			return problem
		if not f.screen.readout.get_parsed_text().contains("── STEALTH PROBE INTEL ──"):
			return "the readout does not have the probe's block"
		var bar := f.screen.readout.get_v_scroll_bar()
		return "" if bar.value > 0 and bar.value + bar.page >= bar.max_value \
				else "the readout is at %s of %s" % [bar.value, bar.max_value])


## R4, rule 4: by hand, opening and closing leaves the readout where the player had it.
## With two blocks, for the same reason as in test_t49_an_ending_keeps_the_position.
func test_r4_opening_and_closing_keeps_the_position() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		Research.reveal_ghost_project(f.state)
		f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
		f.screen.redraw()
		await _frames()
		var bar := f.screen.readout.get_v_scroll_bar()
		bar.value = 20
		await _frames()
		for wanted in ["OpenAnalyzer", "SIMPLE", "CloseAnalyzer"]:
			var problem := f.press(wanted)
			if problem != "":
				return problem
			await _frames()
		return "" if bar.value == 20 else "it is at %s, not 20" % bar.value)


## Edge case 19.
func test_t52_missed_strike_closes_the_panel() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("OpenAnalyzer")
		f.screen.generator.seed = Helpers.seed_for(STRIKE_MISSES)
		if problem == "":
			problem = f.press("RelativisticStrike")
		if problem == "":
			problem = _check_closed(f, false)
		if problem != "":
			return problem
		if f.shown_in("ActionsPanel") != ["EmergencyCollapse", "WaitItOut"]:
			return "%s are shown" % [f.shown_in("ActionsPanel")]
		f.screen.generator.seed = _seed_after_waiting()
		problem = f.press("WaitItOut")
		if problem != "":
			return problem
		if f.state.turn != 2 or _play._mode(f.state) != "ordinary signal":
			return "it led to %s" % _play._where(f.state)
		return _check_closed(f, true))


## A generator seed with which Wait It Out brings an ordinary signal.
func _seed_after_waiting() -> int:
	for candidate in SEED_LIMIT:
		var game := Game.new(_play._rng(1))
		game.new_game()
		_play._put_failed_strike(game.state)
		game.rng.seed = candidate
		game.choose_after_failure(&"WAIT_IT_OUT")
		if _play._mode(game.state) == "ordinary signal":
			return candidate
	return -1


func test_t53_closed_analyzer_cannot_be_pressed() -> String:
	var cases := {
		"ghost signal": func(state: GameState): _play._put_anomaly(state, &"GHOST_SIGNAL"),
		"spy probe": func(state: GameState): _play._put_anomaly(state, &"SPY_PROBE"),
		"tomb world": func(state: GameState): _play._put_anomaly(state, &"TOMB_WORLD"),
		"Hunter": func(state: GameState): _play._put_hunter(state),
		"failed-strike choice": func(state: GameState):
			state.failure_choice_pending = true
			state.failed_weapon = &"RELATIVISTIC_STRIKE",
		"verified": func(state: GameState): state.analyzer_verified = true,
		"no attempts left": func(state: GameState): state.analyzer_attempts_left = 0,
		"game over": func(state: GameState): Endings.finish(state, &"DETECTED"),
	}
	for case: String in cases:
		var problem := await _on_plain(func(f: Fixture) -> String:
			var found := f.press("OpenAnalyzer")
			if found != "":
				return found
			cases[case].call(f.state)
			f.screen.redraw()
			found = _check_closed(f, false)
			if found != "":
				return found
			var before := _snapshot(f)
			for wanted in ["OpenAnalyzer"] + IN_THE_PANEL:
				f.find(wanted).pressed.emit()
				found = _check_closed(f, false)
				if found != "" or _snapshot(f) != before:
					return "after %s: the snapshot is the same: %s; %s" % [
							wanted, _snapshot(f) == before, found]
			return "")
		if problem != "":
			return "%s: %s" % [case, problem]
	return ""


## R15: a panel that was closed by the rules stays closed when the analyzer opens again.
func test_r15_the_panel_does_not_open_again_by_itself() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("OpenAnalyzer")
		if problem != "":
			return problem
		f.state.failure_choice_pending = true
		f.screen.redraw()
		f.state.failure_choice_pending = false
		f.screen.redraw()
		return _check_closed(f, true))


# --- T54: nothing tells the modulation ---

## Every text on the whole screen, hidden ones too, as [node, what, text].
func _all_texts(f: Fixture) -> Array:
	var result := []
	# The scroll bars, which Godot numbers anew on each screen.
	var numbered := RegEx.create_from_string("@\\d+")
	for node: Control in [f.screen] + f.screen.find_children("*", "Control", true, false):
		var where := numbered.sub(String(f.screen.get_path_to(node)), "", true)
		if node is RichTextLabel:
			result.append([where, "parsed text", node.get_parsed_text()])
		if node is Label or node is Button or node is RichTextLabel:
			result.append([where, "text", node.text])
		result.append([where, "tooltip", node.tooltip_text])
		result.append([where, "shown tooltip", node.get_tooltip()])
		result.append([where, "accessible name", node.accessibility_name])
		result.append([where, "accessible description", node.accessibility_description])
	for text in f.screen.scope.texts() + [SpectrumView.LEFT_TEXT, SpectrumView.RIGHT_TEXT]:
		result.append(["drawn", "text", text])
	return result


func _check_names_no_modulation(texts: Array) -> String:
	var words := TYPE_NAMES + ANSWERS.keys() + ANSWERS.values()
	for item in texts:
		if String(item[0]).get_file() in ANSWERS:
			continue
		for word: String in words:
			if item[2].to_lower().contains(word.to_lower()):
				return "%s of %s has '%s': '%s'" % [item[1], item[0], word, item[2]]
	return ""


func test_t54_nothing_tells_the_modulation() -> String:
	var echo := "REPEATING_ECHO"
	# The presses, whether the intel is there, and whether it is a Hunter.
	var situations := {
		"closed": [[], false, false],
		"open": [["OpenAnalyzer"], false, false],
		"one wrong answer": [["OpenAnalyzer", echo], false, false],
		"two wrong answers": [["OpenAnalyzer", echo, echo], false, false],
		"intel": [[], true, false],
		"intel, open": [["OpenAnalyzer"], true, false],
		"Hunter": [[], false, true],
	}
	for situation: String in situations:
		var case: Array = situations[situation]
		var first := []
		for type in ORDINARY_TYPES:
			var texts := []
			var problem := await _on_plain(func(f: Fixture) -> String:
				if case[2]:
					_play._put_hunter(f.state)
				f.state.current_signal.signal_type = type
				if case[1]:
					f.state.recon_states = {&"STEALTH_PROBE": &"SUCCEEDED", &"QUANTUM_SPY": &"SUCCEEDED"}
				f.screen.redraw()
				var found := f.press_all(case[0])
				if found == "":
					found = _check_answers_alike(f)
				texts.append_array(_all_texts(f))
				return found if found != "" else _check_names_no_modulation(texts))
			if first.is_empty():
				first = texts
			if problem == "" and texts != first:
				for i in mini(texts.size(), first.size()):
					if texts[i] != first[i]:
						problem = "%s, but %s for another modulation" % [texts[i], first[i]]
						break
				if problem == "":
					problem = "there are other texts"
			if problem != "":
				return "%s, %s: %s" % [situation, type, problem]
	return ""


## The check of T54 finds a text that does tell it.
func test_t54_check_finds_what_it_should() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		if _check_names_no_modulation(_all_texts(f)) != "":
			return "it finds something at first"
		f.screen.scope.tooltip_text = "a stepped math trace"
		if _check_names_no_modulation(_all_texts(f)) == "":
			return "it does not find a tooltip"
		f.screen.scope.tooltip_text = ""
		f.state.analyzer_verified = true
		f.screen.redraw()
		return "" if _check_names_no_modulation(_all_texts(f)) != "" else "it does not find the verified block")


# --- The scope ---

const PHASES := {
	&"BLUE_SHIFT": ["◀◀ BLUE SHIFT · APPROACHING", "50a0ff", "08122a", 0.969697],
	&"RED_SHIFT": ["RED SHIFT · RECEEDING ▶▶", "ff6446", "2a0c08", -0.848485],
	&"NEUTRAL": ["— NEUTRAL DOPPLER —", "aaaab4", "101016", 0.545455],
}
const ALERT := ["◀◀ HOSTILE TRACK", "ff4646", "28080c"]
const STANDBY := ["— STANDBY —", "a0a0aa", "0c0c12", 0.0]


func test_t55_theme_and_movement_in_each_mode() -> String:
	var over := func(put: Callable) -> Callable: return func(state: GameState):
		put.call(state)
		Endings.finish(state, &"DETECTED")
	# What is put in the state, the look, and whether the trace moves.
	var cases := {}
	for phase: StringName in PHASES:
		var put_phase := func(state: GameState):
			_play._put_plain_signal(state)
			state.current_signal.phase = phase
		cases["ordinary, %s" % phase] = [put_phase, PHASES[phase], true]
		cases["Hunter, %s" % phase] = [func(state: GameState):
			_play._put_hunter(state)
			state.current_signal.phase = phase, ALERT + [PHASES[phase][3] * 1.35], true]
	var hunter: Array = ALERT + [PHASES[&"NEUTRAL"][3] * 1.35]
	for type: StringName in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		cases["anomaly, %s" % type] = [
				func(state: GameState): _play._put_anomaly(state, type), STANDBY, false]
	cases["anomaly with a Hunter"] = [func(state: GameState):
		_play._put_anomaly(state, &"SPY_PROBE")
		var waiting := state.active_event
		_play._put_hunter(state)
		state.active_event = waiting, hunter, true]
	cases["failed strike"] = [
			func(state: GameState): _play._put_failed_strike(state), PHASES[&"NEUTRAL"], true]
	cases["ordinary, over"] = [over.call(
			func(state: GameState): _play._put_plain_signal(state)), PHASES[&"NEUTRAL"], false]
	cases["Hunter, over"] = [over.call(
			func(state: GameState): _play._put_hunter(state)), hunter, false]
	cases["anomaly, over"] = [over.call(
			func(state: GameState): _play._put_anomaly(state, &"GHOST_SIGNAL")), STANDBY, false]

	for case: String in cases:
		var problem := await _on_plain(func(f: Fixture) -> String:
			cases[case][0].call(f.state)
			f.screen.redraw()
			return _check_scope(f.screen.scope, cases[case][1], cases[case][2]))
		if problem != "":
			return "%s: %s" % [case, problem]
	return ""


func _check_scope(scope: ScopeView, look: Array, moves: bool) -> String:
	var theme := ScopeTrace.theme_for(scope._signal)
	var found := [scope._text_items()[0]["text"], scope._text_items()[0]["color"].to_html(false),
			theme["wash"].to_html(false)]
	if found != look.slice(0, 3):
		return "it looks like %s, not %s" % [found, look]
	if scope.trace_points().is_empty() != (look == STANDBY):
		return "it has a trace: %s" % (look == STANDBY)
	var before := scope.scroll_value()
	scope.advance(1.0)
	var moved := scope.scroll_value() - before
	return "" if absf(moved - (look[3] if moves else 0.0)) < 0.0001 else "in a second it moved by %s" % moved


func test_t56_movement_and_redraws_leave_each_other_alone() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var scope := f.screen.scope
		scope.advance(1.0)
		var start := scope.scroll_value()
		var before := [_snapshot(f), _all_texts(f), f.screen.redraws]
		for i in 100:
			scope.advance(0.05)
		var value := scope.scroll_value()
		if value == start:
			return "the scope did not move"
		if [_snapshot(f), _all_texts(f), f.screen.redraws] != before:
			return "the movement changed something else"
		f.screen.redraw()
		await _frames()
		if scope.scroll_value() != value or scope.is_processing():
			return "a redraw moved the scope or started it"
		var old_seed := ScopeTrace.seed_for(scope._signal)
		f.screen.generator.seed = _seed_for_next(f, "ordinary signal")
		var problem := f.press("DoNothing")
		if problem != "":
			return problem
		var target := f.state.current_signal as SignalData
		if _play._mode(f.state) != "ordinary signal" or scope._signal != target:
			return "the new signal is not on the scope"
		if scope.texts()[0] != PHASES[target.phase][0] or scope.texts()[3] != "~%d ly" % target.distance:
			return "the scope says %s" % [scope.texts()]
		var new_seed := ScopeTrace.seed_for(target)
		var places := ScopeView.layout(scope.size, target.distance)
		var factors := ScopeTrace.variation_for(target)
		var expected: float = places["trace_middle"] - places["trace_reach"] * ScopeTrace.height(
				target.signal_type, target.phase, new_seed, 0.0, value,
				factors["frequency"], factors["amplitude"], factors["shift"])
		if new_seed == old_seed or not is_equal_approx(scope.trace_points()[0].y, expected):
			return "the trace is not the new signal's"
		if scope.scroll_value() != value:
			return "the new signal moved the scroll value"
		scope.advance(1.0)
		return "" if absf(scope.scroll_value() - value - PHASES[target.phase][3]) < 0.0001 \
				else "it does not go on from where it was", true)


## In play nobody steps the scope: it moves by itself, frame by frame.
func test_r17_the_scope_moves_by_itself() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		# As it is in the scene; the fixture had stopped it.
		f.screen.scope.set_process(true)
		var before := f.screen.scope.scroll_value()
		for i in 1000:
			await _frames()
			if f.screen.scope.scroll_value() != before:
				return ""
		return "it stands still")


# --- Sizes ---

func test_t58_nothing_jumps_when_the_panel_opens() -> String:
	for size: Vector2 in [Vector2(1280, 720), Vector2(1920, 1080)]:
		# The rectangles of the scope and the readout, the same in all runs of this size.
		var places := []
		for special: bool in [false, true]:
			for answers: Array in [["COMPLEX"], ["SIMPLE", "SIMPLE"]]:
				var problem := await _on_plain(_check_t58.bind(size, special, answers, places))
				if problem != "":
					return "%s, Special Projects %s, %s: %s" % [size, special, answers, problem]
	return ""


func _check_t58(f: Fixture, size: Vector2, special: bool, answers: Array, places: Array) -> String:
	f.window.size = size
	if special:
		Research.reveal_ghost_project(f.state)
	f.screen.redraw()
	await _frames()
	if f.screen.special_projects.is_visible_in_tree() != special:
		return "Special Projects is wrongly shown or hidden"
	var scope := f.screen.scope.get_global_rect()
	var readout := f.screen.readout.get_global_rect()
	if places.is_empty():
		places.assign([scope, readout])
	if places != [scope, readout]:
		return "scope and readout are at %s, before at %s" % [[scope, readout], places]
	if scope.size.y < 240 or readout.size.y < 240:
		return "the scope is %s, the readout %s" % [scope.size, readout.size]
	for wanted: String in ["OpenAnalyzer"] + answers:
		var found := f.press(wanted)
		if found != "":
			return found
		await _frames()
		if f.screen.scope.get_global_rect() != scope:
			return "after %s the scope is at %s, not %s" % [
					wanted, f.screen.scope.get_global_rect(), scope]
		var panel := f.screen.analyzer_panel
		var beside: Control = panel if panel.visible else f.screen.readout
		if beside.get_global_rect() != readout:
			return "after %s %s is at %s, not %s" % [
					wanted, beside.name, beside.get_global_rect(), readout]
	return ""


# --- A Hunter and decoys, by presses ---

const DECOY_LOST := "A decoy was destroyed, saving you from the Hunter's attack!"
const HUNTER_DESTROYED := "HUNTER DESTROYED! You are safe... for now."
const HUNTER_SEED_LIMIT := 1000


## The state for T59 to T61, with "the set Hunter" of hunters.md on the scope.
func _put_hunted_run(state: GameState, remaining: int, decoys: int, detection: float) -> void:
	state.reset()
	state.turn = 12
	state.detection = detection
	state.internal_stability = 100
	state.secret_police_active = true
	state.owned_upgrades[ADVANCED_DECOYS] = true
	state.decoys = decoys
	var hunter := SignalData.new()
	hunter.phase = &"NEUTRAL"
	hunter.source = &"GAS_GIANT"
	hunter.signal_type = &"SIMPLE"
	hunter.confidence = &"HIGH"
	hunter.distance = 50
	hunter.traits.assign([&"AGGRESSIVE", &"TECHNOLOGICALLY_ADVANCED"])
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.is_powerful = true
	hunter.threat_level = 80
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = remaining
	state.current_signal = hunter
	state.current_estimate = &"HUNTER"


## The first seed after which the action leaves an ordinary signal on the scope, and the
## line, if one is given, in the log. -1 if there is none.
func _seed_for_ordinary(put: Callable, action: Callable, line := "") -> int:
	for candidate in range(1, HUNTER_SEED_LIMIT + 1):
		var game := Game.new(_play._rng(candidate))
		put.call(game.state)
		action.call(game)
		var target := game.state.current_signal
		if target.is_event or target.is_hunter:
			continue
		if line == "" or game.state.log_entries.any(func(entry): return entry["message"] == line):
			return candidate
	return -1


func _log_lines_with(f: Fixture, wanted: String) -> Array:
	return Array(f.log_lines()).filter(func(line: String): return line.contains(wanted))


## "" if the title is that of an ordinary signal, in the colour given.
func _check_ordinary_title(f: Fixture, color: Color) -> String:
	var title := f.screen.signal_title
	if title.text != "Signal Analysis" or title.get_theme_color(&"font_color") != color:
		return "the title is '%s' in %s" % [title.text, title.get_theme_color(&"font_color")]
	return ""


func test_t59_a_decoy_saves_the_player() -> String:
	var put := _put_hunted_run.bind(1, 1, 60.0)
	var press_seed := _seed_for_ordinary(put, func(game: Game): game.take_no_action())
	if press_seed == -1:
		return "no seed found"
	return await _on_plain(func(f: Fixture) -> String:
		var default_color := f.screen.signal_title.get_theme_color(&"font_color")
		put.call(f.state)
		f.screen.redraw()
		var problem := _first_problem([
			f.compare_texts({"SignalTitle": "HUNTER ANALYSIS (1 turns remaining)",
				"DecoyStatus": "Decoys: 1"}),
			_check_scope(f.screen.scope, ALERT + [PHASES[&"NEUTRAL"][3] * 1.35], true),
		])
		if problem != "":
			return "before: " + problem
		f.screen.generator.seed = press_seed
		problem = f.press("DoNothing")
		if problem != "":
			return problem
		if not f.text("InternalMeter/ValueLabel") in ["99%", "100%"]:
			return "it says '%s'" % f.text("InternalMeter/ValueLabel")
		if _log_lines_with(f, "Turn 13: ") != ["Turn 13: " + DECOY_LOST]:
			return "the lines of turn 13 are %s" % [_log_lines_with(f, "Turn 13: ")]
		if _log_lines_with(f, DECOY_LOST).size() != 1 or _log_lines_with(f, "FAILURE!") != []:
			return "the log is %s" % [f.log_lines()]
		if f.screen.game_over.visible:
			return "the game-over message is shown"
		if f.screen.readout.get_parsed_text().contains("HOSTILE INTERCEPT"):
			return "the readout has the banner"
		if not f.can_press("DoNothing") or not f.can_press("OpenAnalyzer"):
			return "Do Nothing or the analyzer cannot be pressed"
		return _first_problem([
			f.compare_texts({"TurnLabel": "Turn: 13", "DecoyStatus": "Decoys: 0",
				"DetectionMeter/ValueLabel": "60%", "ResourcesLabel": "Resources: 857 (+7)"}),
			_check_ordinary_title(f, default_color),
			_check_scope(f.screen.scope, PHASES[f.state.current_signal.phase], true),
		]))


func test_t60_no_decoy_when_time_runs_out() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_put_hunted_run(f.state, 1, 0, 60.0)
		f.screen.redraw()
		f.screen.generator.seed = 1
		var problem := f.press("DoNothing")
		if problem != "":
			return problem
		if not f.screen.game_over.is_visible_in_tree():
			return "the game-over message is not shown"
		if _log_lines_with(f, "FAILURE!") != ["Turn 13: FAILURE! The Hunter tracked you down!"]:
			return "the log is %s" % [f.log_lines()]
		if _log_lines_with(f, "A decoy was destroyed") != []:
			return "the log has the decoy's line"
		if f.log_lines()[-1] != "Turn 13: DISASTER! A powerful civilization has detected you!":
			return "the last line is '%s'" % f.log_lines()[-1]
		if f.enabled() != ["NewGameButton", "MainMenuButton"]:
			return "enabled are %s" % [f.enabled()]
		return _first_problem([
			f.compare_texts({"GameOverTitle": "Detected",
				"GameOverText": PlayTests.ENDINGS[&"DETECTED"][1],
				"DetectionMeter/ValueLabel": "100%", "TurnLabel": "Turn: 13",
				"DecoyStatus": "Decoys: 0"}),
			_check_scope(f.screen.scope, ALERT, false),
		]))


func test_t61_a_strike_spends_no_decoy() -> String:
	var strike := func(game: Game): game.use_weapon(&"RELATIVISTIC_STRIKE")
	var press_seed := _seed_for_ordinary(
			_put_hunted_run.bind(5, 2, 20.0), strike, HUNTER_DESTROYED)
	if press_seed == -1:
		return "no seed found"
	# What the screen says after the press, but for the number of decoys.
	var seen := []
	for decoys: int in [2, 0]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			var default_color := f.screen.signal_title.get_theme_color(&"font_color")
			_put_hunted_run(f.state, 5, decoys, 20.0)
			f.screen.redraw()
			var available := {"DecoyStatus": "Decoys: %d" % decoys}
			var found := f.compare_texts({"RelativisticStrikeDetail":
					"Cost: 80.0 resources\nEffectiveness: 40%"}.merged(available))
			if found != "":
				return "before: " + found
			f.screen.generator.seed = press_seed
			found = f.press("RelativisticStrike")
			if found != "":
				return found
			if _log_lines_with(f, HUNTER_DESTROYED) != ["Turn 12: " + HUNTER_DESTROYED]:
				return "the log is %s" % [f.log_lines()]
			if _log_lines_with(f, "A decoy was destroyed") != []:
				return "the log has the decoy's line"
			if not f.text("ArchiveLabel").ends_with("Confirmed strikes: 0"):
				return "it says '%s'" % f.text("ArchiveLabel")
			if f.shown_in("ChoiceButtons") != [] or f.screen.game_over.visible:
				return "choices or the game-over message are shown"
			seen.append([f.screen.log_text.text, f.screen.scope.texts(), f.enabled(),
					f.texts_without_log().filter(func(item): return item[0] != "DecoyStatus")])
			return _first_problem([
				f.compare_texts({"TurnLabel": "Turn: 13", "DetectionMeter/ValueLabel": "50%",
					"ResourcesLabel": "Resources: 777 (+7)", "ThreatsLabel": "Latent threats: 10",
				}.merged(available)),
				_check_ordinary_title(f, default_color),
				_check_scope(f.screen.scope, PHASES[f.state.current_signal.phase], true),
			]))
		if problem != "":
			return "%d decoys: %s" % [decoys, problem]
	return "" if seen[0] == seen[1] else "the screen is not the same with 2 decoys and with none"
