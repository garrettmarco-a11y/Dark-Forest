extends RefCounted
## Tests of the field manual's section on what marks a threat: T35 to T41
## and T43 to T45 of hub/specs/field_manual.md, whose numbers these are. T39, T40 and T44
## check that the section says what the rule does. T42 is in test_field_manual_window.gd.

const ManualTests := preload("res://tests/test_field_manual.gd")
const Fixture := ManualTests.Fixture
const KEYS := ManualTests.THREATS_KEYS

const PHASES: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"]
## The signal types of a civilization.
const TYPES: Array[StringName] = [&"COMPLEX", &"MATHEMATICAL", &"BROADCAST"]

var _manual := ManualTests.new()


# --- Helpers ---

## A civilization put together by hand. is_threat is left false.
func _civilization(phase: StringName, type: StringName, distance: int,
		trait_id := &"") -> SignalData:
	var result := SignalData.new()
	result.phase = phase
	result.source = &"HABITABLE_PLANET"
	result.signal_type = type
	result.distance = distance
	result.threat_level = 50
	result.is_civilization = true
	result.confidence = &"MODERATE"
	if trait_id != &"":
		result.traits.append(trait_id)
	return result


func _is_threat(phase: StringName, type: StringName, distance: int, trait_id := &"") -> bool:
	return Signals.is_threat_for(_civilization(phase, type, distance, trait_id))


func _text(key: String) -> String:
	return FieldManual.templates()[key]


# --- The texts ---

func test_t35_the_section_on_threats() -> String:
	var expected := ["SourcesNote"] + KEYS + ["WorldsHeading"]
	var keys := FieldManual.templates().keys()
	var start := keys.find("SourcesNote")
	if keys.slice(start, start + 8) != expected:
		return "the templates go on with %s" % [keys.slice(start, start + 8)]
	return await _manual._on_open(func(f: Fixture) -> String:
		var page := _manual._names(f.find("Page").get_children())
		var first := page.find("SourcesNote")
		if page.slice(first, first + 8) != expected:
			return "the page goes on with %s" % [page.slice(first, first + 8)]
		return _manual._section_problem(f, KEYS))


func test_t36_the_section_on_threats_has_no_number() -> String:
	var wrong := RegEx.create_from_string(
			ManualTests.NUMBER_OR_DIGIT + "|[{%]|\\b(?:quiet|alone)\\b")
	for key: String in KEYS:
		var found := wrong.search(_text(key))
		if found != null:
			return "%s has '%s'" % [key, found.get_string()]
	return ""


func test_t37_no_text_tells_the_formula() -> String:
	var wrong := RegEx.create_from_string("(?i)\\b(?:score|scores|scored|scoring|limit|limits" \
			+ "|threshold|thresholds|formula|formulas|point|points)\\b")
	return await _manual._on_open(func(f: Fixture) -> String:
		for node in f.text_nodes():
			var found := wrong.search(node.text)
			if found != null:
				return "%s has '%s'" % [node.name, found.get_string()]
		return "")


func test_t38_the_words_are_those_of_the_screen() -> String:
	var state := GameState.new()
	state.turn = 5
	state.current_signal = _civilization(&"BLUE_SHIFT", &"COMPLEX", 40)
	var readout := Signals.readout(state.current_signal, false, &"LOW", false)
	var plain := ReadoutFormat.signal_bbcode(readout, {}, {}, {})
	state.recon_states[&"STEALTH_PROBE"] = &"SUCCEEDED"
	var probed := ReadoutFormat.signal_bbcode(readout, {}, Reconnaissance.probe_block(state), {})
	var blue: String = ScopeTrace.theme(&"BLUE_SHIFT", false)["label"]
	var red: String = ScopeTrace.theme(&"RED_SHIFT", false)["label"]
	var answer: String = Analyzer.ANSWER_LABELS[&"BROADCAST"]
	var probe: String = Ids.WEAPON_LABELS[&"STEALTH_PROBE"]
	var spy: String = Ids.WEAPON_LABELS[&"QUANTUM_SPY"]
	if answer == "" or probe == "" or spy == "":
		return "the labels are '%s', '%s' and '%s'" % [answer, probe, spy]
	# Where to look, and what must be there.
	for case in [
		[plain, "Radial readout:"], [plain, "Range estimate:"], [probed, "Threat profile:"],
		[readout["radial_readout"], "closing geometry"], [blue, "BLUE SHIFT"], [red, "RED SHIFT"],
		[_text("ThreatsSigns"), "the Radial readout line"],
		[_text("ThreatsSigns"), "the Range estimate line"],
		[_text("ThreatsSigns"), "closing geometry"],
		[_text("ThreatsSigns"), "calls " + answer],
		[_text("ThreatsSigns"), "labeled BLUE SHIFT"],
		[_text("ThreatsHarmless"), "labeled RED SHIFT"],
		[_text("ThreatsCertain"), "the Threat profile line"],
		[_text("ThreatsCertain"), probe], [_text("ThreatsCertain"), spy],
	]:
		if not case[0].contains(case[1]):
			return "'%s' is not in '%s'" % [case[1], case[0]]
	return ""


func test_t41_safe_is_said_of_taking_no_action_only() -> String:
	var safe := RegEx.create_from_string("(?i)\\bsafe")
	var found := []
	for key: String in FieldManual.templates():
		for sentence in _sentences(_text(key)):
			if safe.search(sentence) != null:
				found.append([key, sentence])
	var beginnings := ["Taking no action on a harmless civilization is safe",
			"Taking no action on a threat is not safe"]
	if found.size() != beginnings.size():
		return "'safe' is in %s" % [found]
	for i in beginnings.size():
		if found[i][0] != "ThreatsNoAction" or not found[i][1].begins_with(beginnings[i]):
			return "'safe' is in %s" % [found[i]]
	var sentences := _sentences(_text("ThreatsNoAction"))
	if sentences.size() != 3 \
			or not sentences[2].begins_with("Waiting it out after a failed strike") \
			or not sentences[2].contains("can add a latent threat even when the civilization is harmless"):
		return "the sentences of ThreatsNoAction are %s" % [sentences]
	return ""


func test_t43_the_text_on_destroying_a_harmless_civilization() -> String:
	var expected := ["ThreatsNoAction", "ThreatsStrike", "WorldsHeading"]
	var keys := FieldManual.templates().keys()
	var start := keys.find("ThreatsNoAction")
	if keys.slice(start, start + 3) != expected:
		return "the templates go on with %s" % [keys.slice(start, start + 3)]
	return await _manual._on_open(func(f: Fixture) -> String:
		var page := _manual._names(f.find("Page").get_children())
		var first := page.find("ThreatsNoAction")
		if page.slice(first, first + 3) != expected:
			return "the page goes on with %s" % [page.slice(first, first + 3)]
		return _manual._section_problem(f, ["ThreatsStrike"]))


func test_t45_the_three_things_in_the_words_of_the_screen() -> String:
	var spy: String = Ids.WEAPON_LABELS[&"QUANTUM_SPY"]
	var screen: Node = load("res://scenes/main_screen.tscn").instantiate()
	var meter: String = screen.find_child("InternalMeter", true, false).get_node("Heading").text
	screen.free()
	if spy == "" or meter == "":
		return "the spy is called '%s' and the meter '%s'" % [spy, meter]
	var sentences := _sentences(_text("ThreatsStrike"))
	if sentences.size() != 3:
		return "the sentences are %s" % [sentences]
	if not sentences[0].begins_with("Destroying a harmless civilization can add a latent threat") \
			or not sentences[0].contains("the strike may be seen"):
		return "the first sentence is '%s'" % sentences[0]
	for part: String in [spy, "suppressed", "is not seen", "adds none"]:
		if not sentences[1].contains(part):
			return "'%s' is not in '%s'" % [part, sentences[1]]
	if sentences[2] != "Destroying a harmless civilization costs no %s." % meter:
		return "the third sentence is '%s'" % sentences[2]
	return await _manual._on_open(func(f: Fixture) -> String:
		var holders := f.text_nodes().filter(func(node): return node.text.containsn("stability"))
		return "" if _manual._names(holders) == ["ThreatsStrike"] \
				else "'stability' is in %s" % [_manual._names(holders)])


func _sentences(text: String) -> PackedStringArray:
	return RegEx.create_from_string("(?<=[.?!])\\s+").sub(text, "\n", true).split("\n")


# --- What they say is true ---

func test_t39_the_signs_mean_what_the_rule_does() -> String:
	# How many harmless ones each sign makes a threat.
	var made := {"blue shift": 0, "a broadcast": 0, "a shorter range": 0}
	for phase in PHASES:
		for type in TYPES:
			for trait_id: StringName in [&"", &"NATURALLY_STEALTHY", &"AGGRESSIVE"]:
				for distance in range(1, 101):
					var before := _is_threat(phase, type, distance, trait_id)
					var after := {
						"blue shift": _is_threat(&"BLUE_SHIFT", type, distance, trait_id),
						"a broadcast": _is_threat(phase, &"BROADCAST", distance, trait_id),
					}
					if distance > 1:
						after["a shorter range"] = _is_threat(phase, type, distance - 1, trait_id)
					for sign_name: String in after:
						if before and not after[sign_name]:
							return "%s makes %s harmless" % [
									sign_name, [phase, type, trait_id, distance]]
						if after[sign_name] and not before:
							made[sign_name] += 1
	if made.values().has(0):
		return "threats made by each sign: %s" % made
	for type: StringName in [&"COMPLEX", &"MATHEMATICAL"]:
		for distance in range(50, 101):
			if _is_threat(&"RED_SHIFT", type, distance):
				return "a receding %s at %d is a threat" % [type, distance]
			if not _is_threat(&"RED_SHIFT", type, distance, &"AGGRESSIVE"):
				return "a receding, aggressive %s at %d is harmless" % [type, distance]
	for case in [[&"BLUE_SHIFT", &"COMPLEX", 100], [&"RED_SHIFT", &"BROADCAST", 100],
			[&"RED_SHIFT", &"COMPLEX", 20]]:
		if _is_threat(case[0], case[1], case[2]):
			return "%s is a threat" % [case]
	return ""


func test_t40_safe_means_safe() -> String:
	var spared_harmless := 0
	var spared_threat := 0
	var waited_harmless := 0
	for seed_value in range(1, 101):
		for is_threat: bool in [false, true]:
			var state := _state_with(is_threat)
			var before := state.threats_remaining
			if Archive.take_no_action(state, _rng(seed_value)) != &"NEXT_TURN":
				return "taking no action is refused"
			if is_threat:
				spared_threat += state.threats_remaining - before
			else:
				spared_harmless += state.threats_remaining - before
		var waiting := _state_with(false)
		waiting.failure_choice_pending = true
		var at_first := waiting.threats_remaining
		if Strikes.choose_after_failure(waiting, &"WAIT_IT_OUT", _rng(seed_value)) != &"NEXT_TURN":
			return "waiting is refused"
		waited_harmless += waiting.threats_remaining - at_first
	return "" if spared_harmless == 0 and spared_threat > 0 and waited_harmless > 0 \
			else "threats added: %d by sparing a harmless one, %d by sparing a threat, %d by waiting" % [
					spared_harmless, spared_threat, waited_harmless]


func test_t44_what_destroying_a_harmless_civilization_brings() -> String:
	for suppressed: bool in [false, true]:
		for weapon: StringName in [
				&"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE", &"EMERGENCY_COLLAPSE"]:
			var case := "%s, suppressed %s" % [weapon, suppressed]
			var added := 0
			for seed_value in range(1, 101):
				var state := _state_with_fragile(suppressed)
				var before := state.threats_remaining
				if weapon == &"EMERGENCY_COLLAPSE":
					state.failure_choice_pending = true
					Strikes.choose_after_failure(state, weapon, _rng(seed_value))
				else:
					Strikes.strike(state, weapon, _rng(seed_value))
				var rise := state.threats_remaining - before
				if state.confirmed_strikes != 1:
					return "%s, seed %d: it does not hit" % [case, seed_value]
				if rise != 0 and rise != 1:
					return "%s, seed %d: it adds %d threats" % [case, seed_value, rise]
				if state.internal_stability != 80:
					return "%s, seed %d: internal stability is %d" % [
							case, seed_value, state.internal_stability]
				added += rise
			if (added != 0) if suppressed else (added <= 0 or added >= 100):
				return "%s: %d of 100 strikes add a threat" % [case, added]
	return ""


## As _state_with, with a harmless target that no strike can miss.
func _state_with_fragile(suppressed: bool) -> GameState:
	var state := _state_with(false)
	state.current_signal = _civilization(&"RED_SHIFT", &"COMPLEX", 50, &"FRAGILE")
	state.resources = 5000
	state.internal_stability = 80
	if suppressed:
		state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED"
	return state


## A fresh state on turn 5 with an uncatalogued civilization on the scope.
func _state_with(is_threat: bool) -> GameState:
	var state := GameState.new()
	state.turn = 5
	state.current_signal = _civilization(&"RED_SHIFT", &"COMPLEX", 60)
	state.current_signal.is_threat = is_threat
	return state


func _rng(seed_value: int) -> RandomNumberGenerator:
	var result := RandomNumberGenerator.new()
	result.seed = seed_value
	return result
