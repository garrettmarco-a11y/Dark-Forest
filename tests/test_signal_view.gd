extends RefCounted
## Tests of scripts/ui/signal_view.gd against hub/specs/main_screen.md (R1, R4, edge
## cases 1, 2, 11 and 21; T6 to T9, T11, T22, T38). Texts are written out here on purpose.

const SCENE := "res://scenes/main_screen.tscn"
const SOURCE := "res://scripts/ui/signal_view.gd"

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"

const UNCATALOGUED_LINE := "Archive status: Uncatalogued — not in mission archive"
const CATALOGUED_LINE := "Archive status: Catalogued — prior encounter on record"
const BANNER := "TRACK CLASS: HOSTILE INTERCEPT — respond immediately"
const NOTE := "Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."
const INDEX_LABEL := "Technosignature index (automated): "

## The base lines after the archive status, for the three targets of reconnaissance.md R10.
const BASE := {
	"hostile": "Radial readout: spectral energy biased toward the observer (closing geometry suspected)\nOrigin class: Habitable planet (confidence: high)\nModulation family: unresolved\nRange estimate: 48–58 ly (nominal 50 ly)\nSector: N",
	"harmless": "Radial readout: spectral energy biased away from the observer (receding geometry suspected)\nOrigin class: Habitable planet (confidence: high)\nModulation family: unresolved\nRange estimate: 73–83 ly (nominal 75 ly)\nSector: NW",
	"natural": "Radial readout: no decisive radial component in this integration window\nOrigin class: Gas giant (confidence: high)\nModulation family: unresolved\nRange estimate: 48–58 ly (nominal 50 ly)\nSector: N",
}
## Without the suggestion.
const PROBE_BLOCKS := {
	"hostile": "── STEALTH PROBE INTEL ──\nThreat profile: HOSTILE indicators",
	"harmless": "── STEALTH PROBE INTEL ──\nThreat profile: no hostile indicators",
	"natural": "── STEALTH PROBE INTEL ──\nThreat profile: no hostile indicators",
}
const SUGGESTION := "\nObserved traits: unknown — Quantum Spy recommended"
const SPY_BLOCKS := {
	"hostile": "── QUANTUM SPY INTEL ──\nThreat profile: HOSTILE indicators\nObserved traits: Naturally Stealthy, Aggressive\nTech suppression: target suppressed — strikes on this signal add no detection",
	"harmless": "── QUANTUM SPY INTEL ──\nThreat profile: no hostile indicators\nObserved traits: none observed\nTech suppression: target suppressed — strikes on this signal add no detection",
	"natural": "── QUANTUM SPY INTEL ──\nThreat profile: no hostile indicators\nObserved traits: Aggressive\nTech suppression: target suppressed — strikes on this signal add no detection",
}

const VERIFIED_HEADING := "── DECIPHERED INTELLIGENCE ──"
const VERIFIED_NAMES := {
	"hostile": "Complex modulation", "harmless": "Mathematical sequences",
	"natural": "Simple repeating pattern",
}

## [type, stage, text]
const ANOMALIES := [
	[&"GHOST_SIGNAL", 0, "Signal Source: Empty Space\nSignal Type: Complex, repeating echo\n\nA highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger."],
	[&"GHOST_SIGNAL", 1, "Signal Source: Destroyed System\nSignal Type: Decaying Echo\n\nYour probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched."],
	[&"SPY_PROBE", 0, "Signal Source: Near-System Object\nSignal Type: Faint, repeating pattern\n\nA faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile."],
	[&"TOMB_WORLD", 0, "Signal Source: Subspace Anomaly\nSignal Type: Gravitational Distortion\n\nA rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky."],
]


## The screen in a 1280x720 window, a view on it, and a state on turn 6 with nothing
## on the scope. Nothing is redrawn yet.
class Fixture:
	var window := Control.new()
	var screen: MainScreen = load(SCENE).instantiate()
	var state := GameState.new()
	var view := SignalView.new()
	var bar: VScrollBar

	func _init() -> void:
		window.size = Vector2(1280, 720)
		window.add_child(screen)
		(Engine.get_main_loop() as SceneTree).root.add_child(window)
		state.turn = 6
		state.current_estimate = &"LOW"
		bar = screen.readout.get_v_scroll_bar()
		view.setup(screen)

	func redraw() -> void:
		view.redraw(state)

	## Redraws and waits until the layout is done.
	func settle() -> void:
		view.redraw(state)
		await frames()

	func frames() -> void:
		for i in 3:
			await (Engine.get_main_loop() as SceneTree).process_frame

	func text() -> String:
		return screen.readout.get_parsed_text()

	func catalogue() -> void:
		Archive.catalogue(state, state.current_signal)

	func at_end() -> bool:
		return bar.value + bar.page >= bar.max_value

	func overflows() -> bool:
		return bar.max_value > bar.page + 40

	## Makes the readout so low that its text does not fit, by taking the height away
	## from its panel. The scope beside it needs 100.
	func shrink() -> void:
		var spacer := Control.new()
		var body: Control = screen.get_node("%SignalBody")
		spacer.custom_minimum_size.y = maxf(body.size.y - 100, 0)
		body.get_parent().add_child(spacer)
		await frames()

	func check_title(expected: String, color: Color) -> String:
		var title := screen.signal_title
		if title.text != expected:
			return "the title is '%s', expected '%s'" % [title.text, expected]
		var found := title.get_theme_color(&"font_color")
		return "" if found == color else "'%s' has the colour %s" % [expected, found]


## "" if the verified block is whole inside the readout, with its heading as the first line
## or the readout at its end.
static func verified_block_problem(readout: RichTextLabel) -> String:
	var bar := readout.get_v_scroll_bar()
	var text := readout.get_parsed_text()
	if not VERIFIED_HEADING in text:
		return "there is no verified block"
	var heading := text.substr(0, text.find(VERIFIED_HEADING)).count("\n")
	var top := readout.get_paragraph_offset(heading)
	# Its three lines are not long enough to wrap.
	var bottom := readout.get_paragraph_offset(heading + 2) + 20
	if top < bar.value or bottom > bar.value + bar.page:
		return "the verified block is at %s to %s, but %s to %s is seen" % [
				top, bottom, bar.value, bar.value + bar.page]
	if bar.value != top and bar.value + bar.page < bar.max_value:
		return "the heading at %s is not the first line, at %s" % [top, bar.value]
	return ""


## Runs the check, which may wait, and frees the window with the screen in it.
func _with_screen(check: Callable) -> String:
	var fixture := Fixture.new()
	await fixture.frames()
	var result: String = await check.call(fixture)
	fixture.window.free()
	return result


func _target(kind: String) -> SignalData:
	var target := SignalData.new()
	target.distance = 50
	target.range_error = 3
	target.confidence = &"HIGH"
	target.phase = &"BLUE_SHIFT"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.is_civilization = true
	match kind:
		"hostile":
			target.traits.append(&"NATURALLY_STEALTHY")
			target.traits.append(&"AGGRESSIVE")
			target.is_threat = true
		"harmless":
			target.phase = &"RED_SHIFT"
			target.signal_type = &"MATHEMATICAL"
			target.distance = 75
		"natural":
			target.phase = &"NEUTRAL"
			target.source = &"GAS_GIANT"
			target.signal_type = &"SIMPLE"
			target.traits.append(&"AGGRESSIVE")
			target.is_civilization = false
	return target


func _anomaly(type: StringName, stage := 0) -> SignalData:
	var anomaly := Anomalies.create(type, RandomNumberGenerator.new())
	anomaly.stage = stage
	return anomaly


## Makes the signal of this kind the Hunter that is on the scope.
func _hunter(state: GameState, turns: int) -> void:
	var hunter := _target("hostile")
	hunter.is_hunter = true
	state.current_signal = hunter
	state.current_estimate = &"HUNTER"
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = turns


## The base lines and the verified block.
func _verified(kind: String) -> String:
	return _base(kind).replace("family: unresolved", "family: " + VERIFIED_NAMES[kind]) \
			+ "\n\n%s\nVerified modulation: %s\nTechnosignature: %s" % [VERIFIED_HEADING,
			VERIFIED_NAMES[kind],
			"NOT DETECTED — natural" if kind == "natural" else "CONFIRMED — artificial origin"]


func _base(kind: String, archive_line := UNCATALOGUED_LINE) -> String:
	return "\n".join([archive_line, BASE[kind], INDEX_LABEL + Ids.ESTIMATE_NAMES[&"LOW"], NOTE])


func _same(what: String, found: Variant, expected: Variant) -> String:
	return "" if found == expected else "%s: found '%s', expected '%s'" % [what, found, expected]


func _first_problem(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


# --- Title and text ---

func test_t6_plain_signal() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_signal = _target("plain")
		f.redraw()
		var first := f.text()
		var first_raw := f.screen.readout.text
		f.catalogue()
		f.redraw()
		var raw := f.screen.readout.text
		var catalogued := f.text()
		f.state.analyzer_verified = true
		f.redraw()
		var verified := f.text().split("\n").slice(0, 8)
		_hunter(f.state, 7)
		f.redraw()
		return _first_problem([
			_same("verified", "\n".join(verified), catalogued.replace(
					"Modulation family: unresolved", "Modulation family: Complex modulation")),
			"" if f.text().contains("\nModulation family: unresolved\n") \
					and not VERIFIED_HEADING in f.text() else "a Hunter's modulation is told",
			_same("uncatalogued", first, _base("hostile")),
			_same("sixth line", first.get_slice("\n", 5), "Sector: N"),
			_same("lines", first.split("\n").size(), 8),
			_same("catalogued", catalogued, _base("hostile", CATALOGUED_LINE)),
			"" if "#FFAA44" in first_raw and not "#88AAFF" in first_raw else "wrong colour when uncatalogued",
			"" if "#88AAFF" in raw and not "#FFAA44" in raw else "wrong colour when catalogued",
		]))


func test_estimate_is_that_of_the_state() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_signal = _target("plain")
		for id: StringName in [&"LOW", &"MODERATE", &"ELEVATED"]:
			f.state.current_estimate = id
			f.redraw()
			if not (INDEX_LABEL + Ids.ESTIMATE_NAMES[id] + "\n") in f.text():
				return "the estimate %s is not shown" % id
		return "")


## The two values that the rules give for the sector line (R1), and none for a Hunter.
func test_trace_values() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_signal = _target("harmless")
		f.state.sector_traces.assign([{"sector": &"NW", "turn": 4}, {"sector": &"NW", "turn": 5},
				{"sector": &"N", "turn": 5}])
		var problem := _same("harmless", f.view._trace_values(f.state, {"sector": "NW"}),
				{"live_traces": 2, "detection_on_hit": 20})
		if problem != "":
			return problem
		f.state.recon_states[SPY] = &"SUCCEEDED"
		problem = _same("suppressed", f.view._trace_values(f.state, {"sector": "NW"}),
				{"live_traces": 2, "detection_on_hit": 0})
		if problem != "":
			return problem
		_hunter(f.state, 5)
		return _same("a Hunter", f.view._trace_values(f.state, {"sector": "NW"}), {}))


func test_t7_intel_blocks() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		for kind: String in BASE:
			var probe: String = "\n\n" + PROBE_BLOCKS[kind]
			var spy: String = "\n\n" + SPY_BLOCKS[kind]
			for case: Array in [
				[&"UNUSED", &"UNUSED", ""],
				[&"SUCCEEDED", &"UNUSED", probe + SUGGESTION],
				[&"UNUSED", &"SUCCEEDED", spy],
				[&"SUCCEEDED", &"SUCCEEDED", probe + spy],
				[&"SUCCEEDED", &"FAILED", probe],
				[&"FAILED", &"FAILED", ""],
			]:
				for verified: bool in [false, true]:
					f.state.current_signal = _target(kind)
					f.state.recon_states = {PROBE: case[0], SPY: case[1]}
					f.state.analyzer_verified = verified
					f.redraw()
					var problem := _same("%s, probe %s, spy %s, verified %s" % [
							kind, case[0], case[1], verified], f.text(),
							(_verified(kind) if verified else _base(kind)) + case[2])
					if problem == "":
						problem = _check_colors(f, kind, verified, case[2].count("Threat profile"))
					if problem != "":
						return problem
		return "")


## The colours of the threat profiles and of the verified technosignature.
func _check_colors(f: Fixture, kind: String, verified: bool, profiles: int) -> String:
	var raw := f.screen.readout.text
	var profile := "[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]" if kind == "hostile" \
			else "[b]Threat profile:[/b] [color=#8c8]no hostile indicators[/color]"
	if raw.count(profile) != profiles:
		return "%s: '%s' is there %d times, not %d" % [kind, profile, raw.count(profile), profiles]
	var technosignature := "[b]Technosignature:[/b] [color=#888]NOT DETECTED — natural[/color]" \
			if kind == "natural" \
			else "[b]Technosignature:[/b] [color=lime]CONFIRMED — artificial origin[/color]"
	if raw.contains(technosignature) != verified:
		return "%s: '%s' is there: %s" % [kind, technosignature, not verified]
	return ""


## The two raw examples of R4.
func test_t7_raw_examples() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var target := _target("hostile")
		target.signal_type = &"MATHEMATICAL"
		f.state.current_signal = target
		f.redraw()
		if f.screen.readout.text.get_slice("\n", 3) != "[b]Modulation family:[/b] unresolved":
			return "the fourth line is '%s'" % f.screen.readout.text.get_slice("\n", 3)
		f.state.analyzer_verified = true
		f.state.recon_states[PROBE] = &"SUCCEEDED"
		f.redraw()
		return "" if f.screen.readout.text.ends_with("\n\n" + "\n".join([
			"[color=#88ffcc][b]── DECIPHERED INTELLIGENCE ──[/b][/color]",
			"[b]Verified modulation:[/b] Mathematical sequences",
			"[b]Technosignature:[/b] [color=lime]CONFIRMED — artificial origin[/color]",
			"",
			"[color=#88ffcc][b]── STEALTH PROBE INTEL ──[/b][/color]",
			"[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]",
			"[b]Observed traits:[/b] unknown — Quantum Spy recommended",
		])) else "the text ends otherwise: '%s'" % f.screen.readout.text)


func test_t8_anomalies() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		# Intel states that play cannot reach here: still nothing but the anomaly's text.
		for used: StringName in [&"UNUSED", &"SUCCEEDED"]:
			f.state.recon_states = {PROBE: used, SPY: used}
			for case: Array in ANOMALIES:
				var anomaly := _anomaly(case[0], case[1])
				f.state.current_signal = anomaly
				f.state.active_event = anomaly
				f.state.current_estimate = &"EVENT"
				f.redraw()
				var problem := _same("%s %d" % [case[0], case[1]], f.text(), case[2])
				if problem != "":
					return problem
		return "")


func test_t9_titles() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var state := f.state
		var default_color := f.screen.signal_title.get_theme_color(&"font_color")
		var orange := Color("#ff8844")
		if default_color in [orange, Color.RED]:
			return "the default colour cannot be told from the others"
		var problems := []

		_hunter(state, 7)
		f.redraw()
		problems.append(f.check_title("HUNTER ANALYSIS (7 turns remaining)", Color.RED))
		problems.append(_same("a Hunter's first line", f.text().get_slice("\n", 0), BANNER))
		state.hunter_turns_remaining = 1
		f.redraw()
		problems.append(f.check_title("HUNTER ANALYSIS (1 turns remaining)", Color.RED))
		state.failure_choice_pending = true
		f.redraw()
		problems.append(f.check_title("HUNTER — OPERATION FAILED — CHOOSE", orange))
		problems.append(_same("the first line after a failed strike", f.text().get_slice("\n", 0), BANNER))

		state.hunter_active = false
		state.hunter_signal = null
		state.current_signal = _target("plain")
		state.current_estimate = &"LOW"
		f.redraw()
		problems.append(f.check_title("Signal Unresolved — Command Decision Required", orange))
		problems.append(_same("a failed strike's text", f.text(), _base("hostile")))
		state.failure_choice_pending = false
		f.redraw()
		problems.append(f.check_title("Signal Analysis", default_color))
		problems.append("" if not f.screen.signal_title.has_theme_color_override(&"font_color")
				else "a colour is still set for the default title")
		problems.append(_same("a plain signal's text", f.text(), _base("hostile")))
		return _first_problem(problems))


func test_t22_hunter_and_anomaly_together() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		_hunter(f.state, 10)
		f.state.active_event = _anomaly(&"SPY_PROBE")
		f.redraw()
		var problem := _first_problem([
			f.check_title("HUNTER ANALYSIS (10 turns remaining)", Color.RED),
			"" if f.text().begins_with(BANNER + "\n" + UNCATALOGUED_LINE) else "not the Hunter's readout",
			"" if not "Signal Source" in f.text() else "the anomaly's text is shown",
		])
		if problem != "":
			return problem
		# Edge case 2: after a teleport, the anomaly itself is on the scope.
		f.state.hunter_active = false
		f.state.hunter_signal = null
		f.state.current_signal = f.state.active_event
		f.state.failure_choice_pending = true
		f.redraw()
		return _first_problem([
			f.check_title("Signal Unresolved — Command Decision Required", Color("#ff8844")),
			_same("readout", f.text(), ANOMALIES[2][2]),
		]))


func test_no_signal_leaves_the_readout_empty() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.reset()
		f.redraw()
		var before := f.text()
		f.state.turn = 1
		f.state.current_signal = _target("plain")
		f.state.current_estimate = &"LOW"
		f.state.recon_states = {PROBE: &"SUCCEEDED", SPY: &"SUCCEEDED"}
		f.redraw()
		var filled := f.text() != ""
		f.state.reset()
		f.redraw()
		return _first_problem([
			_same("before the first run", before, ""),
			"" if filled else "the signal is not shown",
			_same("after a reset", f.text(), ""),
			f.check_title("Signal Analysis", f.screen.turn_label.get_theme_color(&"font_color")),
		]))


# --- Scrolling ---

func test_t11_end_after_a_block_and_top_on_a_new_turn() -> String:
	# Once in the panel as it is at 1280x720, and once where every text overflows.
	for low: bool in [false, true]:
		var problem := await _with_screen(func(f: Fixture) -> String:
			if low:
				await f.shrink()
			f.state.current_signal = _target("hostile")
			await f.settle()
			if f.bar.value != 0:
				return "a new signal is not at its top"
			f.state.recon_states[PROBE] = &"SUCCEEDED"
			f.catalogue()
			await f.settle()
			if not f.at_end():
				return "not at its end after the probe"
			f.bar.value = 0
			f.state.recon_states[SPY] = &"SUCCEEDED"
			await f.settle()
			if not f.at_end():
				return "not at its end after the spy"
			if low and not (f.overflows() and f.bar.value > 0):
				return "the text fits, so scrolling is not tested"
			f.state.analyzer_verified = true
			await f.settle()
			var found := verified_block_problem(f.screen.readout)
			if found != "":
				return "after the right answer " + found
			if low and f.at_end():
				return "after the right answer it is at its end"
			f.state.turn += 1
			f.state.current_signal = _target("natural")
			f.state.analyzer_verified = false
			f.state.recon_states = {PROBE: &"UNUSED", SPY: &"UNUSED"}
			await f.settle()
			return "" if f.bar.value == 0 else "not at its top on a new turn")
		if problem != "":
			return "%s (low panel: %s)" % [problem, low]
	return ""


## Rules 2 to 4 for a readout that is hidden, or hidden until just after the redraw. Once
## in a window that has become narrower meanwhile, so that more lines wrap.
func test_r4_scrolling_while_hidden() -> String:
	for narrower: bool in [false, true]:
		for wait: bool in [false, true]:
			var problem := await _with_screen(func(f: Fixture) -> String:
				return await _scroll_while_hidden(f, narrower, wait))
			if problem != "":
				return "%s (narrower: %s, waiting: %s)" % [problem, narrower, wait]
	return ""


func _scroll_while_hidden(f: Fixture, narrower: bool, wait: bool) -> String:
	var readout := f.screen.readout
	f.window.size.x = 1600
	await f.shrink()
	f.state.current_signal = _target("hostile")
	f.state.recon_states[SPY] = &"FAILED"
	await f.settle()

	# Rule 4: neither hiding nor another text moves it.
	f.bar.value = 20
	await f.frames()
	readout.hide()
	f.catalogue()
	f.redraw()
	if wait:
		await f.frames()
	readout.show()
	f.redraw()
	await f.frames()
	if f.bar.value != 20:
		return "a new text moved the hidden readout to %s" % f.bar.value

	# Rule 3, with a redraw in between that adds nothing.
	readout.hide()
	f.state.recon_states[PROBE] = &"SUCCEEDED"
	f.redraw()
	f.redraw()
	if narrower:
		f.window.size.x = 1280
	if wait or narrower:
		await f.frames()
	readout.show()
	f.redraw()
	await f.frames()
	if not (f.at_end() and f.bar.value > 0):
		return "after a hidden probe it is not at its end"

	# Rule 2 comes after rule 3 here, and wins.
	f.window.size.x = 1600
	await f.frames()
	f.state.recon_states[PROBE] = &"UNUSED"
	await f.settle()
	readout.hide()
	f.state.recon_states[PROBE] = &"SUCCEEDED"
	f.redraw()
	f.state.analyzer_verified = true
	f.redraw()
	if narrower:
		f.window.size.x = 1280
	if wait or narrower:
		await f.frames()
	readout.show()
	await f.frames()
	var problem := verified_block_problem(readout)
	if problem != "":
		return "after a hidden answer " + problem
	# Seen once, the place is the player's again.
	f.bar.value = 0
	await f.frames()
	readout.hide()
	await f.frames()
	readout.show()
	await f.settle()
	return "" if f.bar.value == 0 else "it was moved a second time, to %s" % f.bar.value


## The layout may change the size of the readout after the redraw.
func test_at_its_end_when_the_layout_follows() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		f.state.current_signal = _target("hostile")
		await f.settle()
		f.state.recon_states[PROBE] = &"SUCCEEDED"
		f.redraw()
		await f.shrink()
		if not f.overflows():
			return "the text fits, so scrolling is not tested"
		return "" if f.at_end() else "not at its end after the panel shrank")


## Rule 4 when a redraw changes the height of the readout, also twice before a frame.
func test_r4_a_change_of_height_keeps_the_position() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		await f.shrink()
		f.state.current_signal = _target("hostile")
		await f.settle()
		f.bar.value = 20
		await f.frames()
		var before := f.screen.readout.size.y
		for changes: Array in [[20], [-20], [40, -30]]:
			for change: int in changes:
				f.window.size.y += change
			f.redraw()
			await f.frames()
			if f.bar.value != 20:
				return "it is at %s after %s" % [f.bar.value, changes]
		if f.screen.readout.size.y == before:
			return "the height did not change"
		return "" if f.overflows() else "the text fits, so scrolling is not tested")


func test_top_when_a_hunter_stays_for_another_turn() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		await f.shrink()
		_hunter(f.state, 7)
		await f.settle()
		f.bar.value = 30
		await f.settle()
		if f.bar.value != 30:
			return "the position was not kept within the turn"
		f.state.turn += 1
		f.state.hunter_turns_remaining = 6
		await f.settle()
		return "" if f.bar.value == 0 else "not at its top on the Hunter's next turn")


func test_top_in_a_new_run_on_the_same_turn() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		await f.shrink()
		f.state.current_signal = _target("hostile")
		await f.settle()
		f.state.recon_states[PROBE] = &"SUCCEEDED"
		await f.settle()
		if not (f.at_end() and f.bar.value > 0):
			return "not at its end before the new run"
		var turn := f.state.turn
		f.state.reset()
		f.state.turn = turn
		f.state.current_signal = _target("hostile")
		f.state.current_estimate = &"LOW"
		await f.settle()
		if f.bar.value != 0:
			return "not at its top in the new run"
		# A block of the old run does not hide that this one is new.
		f.state.recon_states[PROBE] = &"SUCCEEDED"
		await f.settle()
		return "" if f.at_end() and f.bar.value > 0 else "not at its end after the new run's probe")


## Also after a block was added, which had put the readout at its end.
func test_other_redraws_leave_the_position_alone() -> String:
	for with_block: bool in [false, true]:
		var problem := await _with_screen(func(f: Fixture) -> String:
			await f.shrink()
			f.state.current_signal = _target("hostile")
			await f.settle()
			if with_block:
				f.state.recon_states[PROBE] = &"SUCCEEDED"
				await f.settle()
			f.bar.value = 25
			await f.frames()
			if f.bar.value != 25 or f.at_end():
				return "could not scroll to a place between the top and the end"
			await f.settle()
			if f.bar.value != 25:
				return "a redraw without changes moved it to %s" % f.bar.value
			var before := f.text()
			f.catalogue()
			f.state.failure_choice_pending = true
			f.redraw()
			if f.text() == before:
				return "the text did not change"
			await f.frames()
			if f.bar.value != 25:
				return "cataloguing moved it to %s" % f.bar.value
			# A failed spy takes the probe's suggestion away, and adds no block.
			before = f.text()
			f.state.recon_states[SPY] = &"FAILED"
			await f.settle()
			if with_block == (f.text() == before):
				return "the suggestion is not as expected"
			return "" if f.bar.value == 25 else "a failed spy moved it to %s" % f.bar.value)
		if problem != "":
			return "%s (with a block: %s)" % [problem, with_block]
	return ""


# --- The boundary ---

func test_redraws_change_nothing() -> String:
	return await _with_screen(func(f: Fixture) -> String:
		var plain := func() -> void: f.state.current_signal = _target("hostile")
		var intel := func() -> void: f.state.recon_states = {PROBE: &"SUCCEEDED", SPY: &"SUCCEEDED"}
		var verified := func() -> void: f.state.analyzer_verified = true
		var hunter := func() -> void: _hunter(f.state, 3)
		var anomaly := func() -> void:
			f.state.current_signal = _anomaly(&"TOMB_WORLD")
			f.state.active_event = f.state.current_signal
		for change: Callable in [plain, intel, verified, hunter, anomaly]:
			change.call()
			var before := f.state.snapshot()
			f.redraw()
			var shown := [f.screen.signal_title.text, f.screen.readout.text, f.text()]
			for i in 20:
				f.redraw()
			if f.state.snapshot() != before:
				return "a redraw changed the state"
			if [f.screen.signal_title.text, f.screen.readout.text, f.text()] != shown:
				return "a further redraw changed the panel"
		return "")


func test_t38_no_random_calls() -> String:
	var source := FileAccess.get_file_as_string(SOURCE)
	if not "class_name SignalView" in source:
		return "could not read %s" % SOURCE
	var pattern := RegEx.create_from_string(
			"\\b(randf|randi|randf_range|randi_range|randfn|rand_weighted|pick_random|shuffle|RandomNumberGenerator)\\b")
	var found := pattern.search(source)
	return "" if found == null else "it uses %s" % found.get_string()
