extends "res://tests/test_known_worlds_support.gd"
## The sector in the base readout and on the signal panel: T46 and T47 of
## hub/specs/signals.md (R12, R14). Texts are literals copied from the spec.

const PanelTests := preload("res://tests/test_signal_view.gd")

const BANNER := "TRACK CLASS: HOSTILE INTERCEPT — respond immediately"


## Row 5 of the first table of the spec, or row 7 as a Hunter.
func _of_the_table(hunter: bool) -> SignalData:
	var target := SignalData.new()
	target.phase = &"RED_SHIFT"
	target.source = &"ROGUE_PLANET" if hunter else &"GAS_GIANT"
	target.distance = 75 if hunter else 42
	target.threat_level = 30 if hunter else 57
	target.signal_type = &"SIMPLE"
	target.confidence = &"HIGH"
	target.is_hunter = hunter
	return target


## What is wrong with the text on the panel, or "".
func _line_problem(text: String, sector: String) -> String:
	var lines := text.split("\n")
	var place := lines.find("Sector: " + sector)
	if place < 1 or text.count("Sector:") != 1:
		return "'Sector: %s' is not there once: '%s'" % [sector, text]
	return "" if lines[place - 1].begins_with("Range estimate: ") else "it follows '%s'" % lines[place - 1]


func test_t46_the_sector_in_the_readout() -> String:
	for case: Array in [["ordinary", "NW"], ["returning", "S"], ["Hunter", "S"]]:
		var problem: String = await PanelTests.new()._with_screen(func(f: PanelTests.Fixture) -> String:
			match case[0]:
				"ordinary":
					f.state.current_signal = _of_the_table(false)
				"returning":
					_returned(&"DEVELOPING", _threat(false, [&"FRAGILE", &"NATURALLY_STEALTHY"]), f.state)
				"Hunter":
					f.state.current_signal = _of_the_table(true)
					f.state.current_estimate = &"HUNTER"
					f.state.hunter_active = true
					f.state.hunter_signal = f.state.current_signal
					f.state.hunter_turns_remaining = 7
			var values := Signals.readout(f.state.current_signal, false, f.state.current_estimate, false)
			var problems := []
			_same(problems, "sector", values["sector"], case[1])
			_same(problems, "the type of sector", typeof(values["sector"]), TYPE_STRING)
			_same(problems, "modulation_family", values["modulation_family"], "unresolved")
			f.redraw()
			var text := f.text()
			_same(problems, "the line of a known world", text.begins_with("Known world: KW-01 "),
					case[0] == "returning")
			_same(problems, "the banner", text.begins_with(BANNER + "\n"), case[0] == "Hunter")
			var found := _line_problem(text, case[1])
			if found != "":
				problems.append(found)
			return _report(problems))
		if problem != "":
			return "%s: %s" % [case[0], problem]
	return ""


func test_t47_an_anomaly_has_no_sector() -> String:
	return await PanelTests.new()._with_screen(func(f: PanelTests.Fixture) -> String:
		var problems := []
		for case: Array in PanelTests.ANOMALIES:
			var anomaly := Anomalies.create(case[0], _rng(1))
			anomaly.stage = case[1]
			f.state.current_signal = anomaly
			f.state.active_event = anomaly
			f.state.current_estimate = &"EVENT"
			f.redraw()
			var label := "%s, stage %d" % [case[0], case[1]]
			_same(problems, label + ": the text", f.text(), case[2])
			_same(problems, label + ": 'Sector:' in the text", f.text().contains("Sector:"), false)
			_same(problems, label + ": bearing", anomaly.bearing(), 0)
			_same(problems, label + ": sector", anomaly.sector(), &"N")
		return _report(problems))
