extends "res://tests/test_main_known_worlds_support.gd"
## The sector line on the play screen: T121 and T122 of hub/specs/main_screen.md (R4,
## Sizes). Texts and numbers are literals copied from the spec.

const SignalTests := preload("res://tests/test_signal_view.gd")

const SIGNALS := 100
const SEED := 41


## "" if the raw text has the sector once, between the range and the index.
func _sector_problem(f: Fixture, sector: String) -> String:
	var raw := f.text("Readout")
	var lines := raw.split("\n")
	var place := lines.find("[b]Sector:[/b] " + sector)
	if place < 1 or raw.count("Sector:") != 1:
		return "the sector %s is not there once: '%s'" % [sector, raw]
	if not lines[place - 1].begins_with("[b]Range estimate:[/b] "):
		return "the line before it is '%s'" % lines[place - 1]
	if not lines[place + 1].begins_with("[b]Technosignature index"):
		return "the line after it is '%s'" % lines[place + 1]
	return ""


func _put_plain(f: Fixture) -> void:
	_play._put_plain_signal(f.state)
	f.state.current_signal.threat_level = 57
	f.screen.redraw()


func test_t121_the_sector_line() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		_put_plain(f)
		var problem := _sector_problem(f, "NW")
		if problem != "":
			return "(a) " + problem

		f.state.turn = 14
		_put_returning(f.state, &"DEVELOPING")
		f.state.current_signal.threat_level = 30
		f.state.known_worlds[0].signal_data.threat_level = 30
		f.screen.redraw()
		problem = _sector_problem(f, "NE")
		if problem != "":
			return "(b) " + problem

		_play._put_hunter(f.state)
		f.state.current_signal.source = &"GAS_GIANT"
		f.state.current_signal.signal_type = &"SIMPLE"
		f.state.current_signal.threat_level = 20
		f.screen.redraw()
		problem = _sector_problem(f, "S")
		if problem != "":
			return "(c) " + problem

		f.state.hunter_active = false
		f.state.hunter_signal = null
		for case: Array in SignalTests.ANOMALIES:
			var anomaly := SignalTests.new()._anomaly(case[0], case[1])
			f.state.current_signal = anomaly
			f.state.active_event = anomaly
			f.state.current_estimate = &"EVENT"
			f.screen.redraw()
			if f.screen.readout.get_parsed_text() != case[2] or f.text("Readout").contains("Sector:"):
				return "(d) %s %d: '%s'" % [case[0], case[1], f.text("Readout")]
		return "")


## The rest of T121: the line stays as it is after a hit of the probe, and after a right
## answer on the analyzer.
## Either of them verifies the range (known_worlds.md R15).
func test_t121_the_sector_line_with_blocks() -> String:
	for presses: Array in [["StealthProbe"], ["OpenAnalyzer", "COMPLEX"]]:
		var problem := await _on_plain(func(f: Fixture) -> String:
			_put_plain(f)
			f.screen.generator.seed = Helpers.seed_for([PlayTests.HIT])
			var found := f.press_all(presses)
			var heading := "STEALTH PROBE INTEL" if presses.size() == 1 else "DECIPHERED INTELLIGENCE"
			if found == "" and f.text("Readout").count(heading) != 1:
				found = "there is no block %s" % heading
			return found if found != "" else _sector_problem(f, "NW"))
		if problem != "":
			return "%s: %s" % [presses, problem]
	return ""


## Puts one of the signals of T122 on the scope. A returning world has the number 100 and
## was first logged on turn 123.
func _put_generated(f: Fixture, kind: String, rng: RandomNumberGenerator) -> void:
	var state := f.state
	state.turn = 130
	state.hunter_active = kind == "Hunter"
	state.hunter_signal = null
	var target: SignalData
	match kind:
		"ordinary":
			target = Signals.generate(rng)
		"Hunter":
			target = Signals.generate_hunter(rng)
			state.hunter_signal = target
			state.hunter_turns_remaining = 10
		_:
			var first := Signals.generate(rng)
			while not first.is_threat:
				first = Signals.generate(rng)
			var world: KnownWorld = state.known_worlds[99]
			world.signal_data = first
			world.stage = StringName(kind)
			world.seen_stage = StringName(kind)
			target = Signals.generate_returning(world, rng)
	state.current_signal = target
	state.current_estimate = Signals.estimate(target, rng)


func test_t122_every_line_fits() -> String:
	# How many lines each kind takes on the screen, by the size of the window.
	var sizes := {
		Vector2(1280, 720): {"ordinary": 10, "Hunter": 12, "DEVELOPING": 12, "ADVANCED": 12},
		Vector2(1920, 1080): {"ordinary": 9, "Hunter": 10, "DEVELOPING": 10, "ADVANCED": 10},
	}
	for size: Vector2 in sizes:
		for special: bool in [true, false]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				f.window.size = size
				if special:
					Research.reveal_ghost_project(f.state)
				_add_many(f.state, 99)
				_add_seen(f.state, 123, 130, &"DEVELOPING")
				f.screen.redraw()
				await _frames()
				var rng := _play._rng(SEED)
				for kind: String in sizes[size]:
					var returning := kind in ["DEVELOPING", "ADVANCED"]
					for i in SIGNALS:
						_put_generated(f, kind, rng)
						f.screen.redraw()
						await _frames()
						var found := _fit_problem(f.screen.readout, sizes[size][kind])
						var text := f.screen.readout.get_parsed_text()
						if found == "" and returning != text.begins_with(
								"Known world: KW-100 · first logged turn 123 · stage: "):
							found = "it begins otherwise: '%s'" % text
						if found != "":
							return "%s, signal %d: %s" % [kind, i, found]
				return "")
			if problem != "":
				return "%s, Special Projects %s: %s" % [size, special, problem]
	return ""


func _fit_problem(readout: RichTextLabel, lines: int) -> String:
	var bar := _bar(readout)
	if bar.value != 0 or bar.max_value > bar.page:
		return "the readout can be scrolled, and is at %s" % bar.value
	if _whole_lines(readout) != readout.get_line_count():
		return "only %d of %d lines are whole" % [_whole_lines(readout), readout.get_line_count()]
	return "" if readout.get_line_count() == lines \
			else "it takes %d lines, not %d" % [readout.get_line_count(), lines]
