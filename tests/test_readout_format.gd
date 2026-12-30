extends RefCounted
## ReadoutFormat against literals from hub/specs/: main_screen.md R4,
## signals.md R12, analyzer.md R11, reconnaissance.md R10 and anomalies.md R5.

const ReadoutFormatScript := preload("res://scripts/ui/readout_format.gd")

const BANNER := "TRACK CLASS: HOSTILE INTERCEPT — respond immediately"

## The example at the top of signals.md. The bases are those of unverified signals.
const BASE_TEXT := """Archive status: Uncatalogued — not in mission archive
Radial readout: spectral energy biased toward the observer (closing geometry suspected)
Origin class: Habitable planet (confidence: moderate)
Modulation family: unresolved
Range estimate: 40–50 ly (nominal 42 ly)
Sector: S
Technosignature index (automated): elevated
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."""

const HOSTILE_BASE := """Archive status: Catalogued — prior encounter on record
Radial readout: spectral energy biased toward the observer (closing geometry suspected)
Origin class: Habitable planet (confidence: high)
Modulation family: unresolved
Range estimate: 45–55 ly (nominal 50 ly)
Sector: S
Technosignature index (automated): elevated
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."""

const HARMLESS_BASE := """Archive status: Catalogued — prior encounter on record
Radial readout: spectral energy biased away from the observer (receding geometry suspected)
Origin class: Habitable planet (confidence: high)
Modulation family: unresolved
Range estimate: 70–80 ly (nominal 75 ly)
Sector: NW
Technosignature index (automated): moderate
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."""

const NATURAL_BASE := """Archive status: Catalogued — prior encounter on record
Radial readout: no decisive radial component in this integration window
Origin class: Gas giant (confidence: high)
Modulation family: unresolved
Range estimate: 45–55 ly (nominal 50 ly)
Sector: E
Technosignature index (automated): low
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."""

const HOSTILE_VERIFIED := """── DECIPHERED INTELLIGENCE ──
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin"""

const HARMLESS_VERIFIED := """── DECIPHERED INTELLIGENCE ──
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin"""

const NATURAL_VERIFIED := """── DECIPHERED INTELLIGENCE ──
Verified modulation: Simple repeating pattern
Technosignature: NOT DETECTED — natural"""

const HOSTILE_PROBE := """── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators"""

const HARMLESS_PROBE := """── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators"""

const NATURAL_PROBE := """── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators"""

const SUGGESTION_LINE := "\nObserved traits: unknown — Quantum Spy recommended"

const HOSTILE_SPY := """── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection"""

const HARMLESS_SPY := """── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: none observed
Tech suppression: target suppressed — strikes on this signal add no detection"""

const NATURAL_SPY := """── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection"""


# The values, as the rules will return them.

func _readout(changes := {}) -> Dictionary:
	var readout := {
		"hunter_banner": "",
		"catalogued": false,
		"archive_status": "Uncatalogued — not in mission archive",
		"radial_readout": "spectral energy biased toward the observer (closing geometry suspected)",
		"origin_class": "Habitable planet",
		"origin_confidence": "moderate",
		"modulation_family": "unresolved",
		"range_low": 40,
		"range_high": 50,
		"range_nominal": 42,
		"sector": "S",
		"technosignature": "elevated",
		"operator_note": "Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only.",
	}
	readout.merge(changes, true)
	return readout


func _hostile() -> Dictionary:
	return _readout({
		"catalogued": true,
		"archive_status": "Catalogued — prior encounter on record",
		"origin_confidence": "high",
		"range_low": 45, "range_high": 55, "range_nominal": 50,
	})


func _harmless() -> Dictionary:
	return _readout({
		"catalogued": true,
		"archive_status": "Catalogued — prior encounter on record",
		"radial_readout": "spectral energy biased away from the observer (receding geometry suspected)",
		"origin_confidence": "high",
		"range_low": 70, "range_high": 80, "range_nominal": 75,
		"sector": "NW",
		"technosignature": "moderate",
	})


func _natural() -> Dictionary:
	return _readout({
		"catalogued": true,
		"archive_status": "Catalogued — prior encounter on record",
		"radial_readout": "no decisive radial component in this integration window",
		"origin_class": "Gas giant",
		"origin_confidence": "high",
		"range_low": 45, "range_high": 55, "range_nominal": 50,
		"sector": "E",
		"technosignature": "low",
	})


func _verified(modulation: String, is_civilization: bool) -> Dictionary:
	return {
		"heading": "── DECIPHERED INTELLIGENCE ──",
		"modulation": modulation,
		"is_civilization": is_civilization,
		"technosignature": "CONFIRMED — artificial origin" if is_civilization else "NOT DETECTED — natural",
	}


func _probe(is_threat: bool, suggested: bool) -> Dictionary:
	return {
		"heading": "── STEALTH PROBE INTEL ──",
		"is_threat": is_threat,
		"threat_profile": "HOSTILE indicators" if is_threat else "no hostile indicators",
		"suggestion": "unknown — Quantum Spy recommended" if suggested else "",
	}


func _spy(is_threat: bool, traits: String, suppressed := true) -> Dictionary:
	return {
		"heading": "── QUANTUM SPY INTEL ──",
		"is_threat": is_threat,
		"threat_profile": "HOSTILE indicators" if is_threat else "no hostile indicators",
		"traits": traits,
		"suppression": "target suppressed — strikes on this signal add no detection" if suppressed else "",
	}


func _hostile_verified() -> Dictionary:
	return _verified("Complex modulation", true)


func _hostile_probe(suggested: bool) -> Dictionary:
	return _probe(true, suggested)


func _hostile_spy() -> Dictionary:
	return _spy(true, "Naturally Stealthy, Aggressive")


# Checks. Each returns "" or what is wrong.

func _parsed(bbcode: String) -> String:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.text = bbcode
	var text := label.get_parsed_text()
	label.free()
	return text


func _equal(what: String, actual: Variant, expected: Variant) -> String:
	if typeof(actual) == typeof(expected) and actual == expected:
		return ""
	return "%s: expected <%s>, got <%s>" % [what, expected, actual]


func _has_line(bbcode: String, line: String) -> String:
	return "" if line in bbcode.split("\n") else "no line <%s> in <%s>" % [line, bbcode]


func _report(problems: Array) -> String:
	return "; ".join(PackedStringArray(problems.filter(func(p): return p != "")))


## A target in the nine combinations of the weapons' states, each not verified and
## verified.
func _check_target(name: String, readout: Dictionary, verified: Dictionary, is_threat: bool,
		traits: String, base_text: String, verified_text: String, probe_text: String,
		spy_text: String) -> String:
	var problems := []
	for is_verified in [false, true]:
		var values := readout.duplicate()
		var base := base_text
		if is_verified:
			values["modulation_family"] = verified["modulation"]
			base = base_text.replace("Modulation family: unresolved",
					"Modulation family: " + verified["modulation"]) + "\n\n" + verified_text
		for probe_state in ["UNUSED", "FAILED", "SUCCEEDED"]:
			for spy_state in ["UNUSED", "FAILED", "SUCCEEDED"]:
				var probe := {}
				var spy := {}
				var expected := base
				if probe_state == "SUCCEEDED":
					probe = _probe(is_threat, spy_state == "UNUSED")
					expected += "\n\n" + probe_text
					if spy_state == "UNUSED":
						expected += SUGGESTION_LINE
				if spy_state == "SUCCEEDED":
					spy = _spy(is_threat, traits)
					expected += "\n\n" + spy_text
				var bbcode := ReadoutFormatScript.signal_bbcode(
						values, verified if is_verified else {}, probe, spy)
				problems.append(_equal("%s, verified %s, probe %s, spy %s" % [
						name, is_verified, probe_state, spy_state], _parsed(bbcode), expected))
	return _report(problems)


# The base readout.

func test_example_uncatalogued() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {})
	return _report([
		_equal("text", _parsed(bbcode), BASE_TEXT),
		_has_line(bbcode, "[b]Archive status:[/b] [color=#FFAA44]Uncatalogued — not in mission archive[/color]"),
		_has_line(bbcode, "[b]Range estimate:[/b] 40–50 ly (nominal 42 ly)"),
		_equal("other colour", bbcode.contains("#88AAFF"), false),
	])


func test_example_catalogued() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(_readout({
		"catalogued": true, "archive_status": "Catalogued — prior encounter on record"}), {}, {}, {})
	return _report([
		_equal("text", _parsed(bbcode), BASE_TEXT.replace(
				"Uncatalogued — not in mission archive", "Catalogued — prior encounter on record")),
		_has_line(bbcode, "[b]Archive status:[/b] [color=#88AAFF]Catalogued — prior encounter on record[/color]"),
		_equal("other colour", bbcode.contains("#FFAA44"), false),
	])


func test_hunter_banner_is_the_first_line() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(_readout({"hunter_banner": BANNER}), {}, {}, {})
	return _report([
		_equal("text", _parsed(bbcode), BANNER + "\n" + BASE_TEXT),
		_equal("raw", bbcode.get_slice("\n", 0),
				"[color=#FF4444][b]TRACK CLASS: HOSTILE INTERCEPT — respond immediately[/b][/color]"),
	])


func test_no_banner_leaves_no_empty_line() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {})
	return _report([
		_equal("begins with the archive status", bbcode.begins_with("[b]Archive status:[/b]"), true),
		_equal("lines", bbcode.split("\n").size(), 8),
	])


## signals.md, edge case 6: the range may read backwards.
func test_negative_range() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(
			_readout({"range_low": 1, "range_high": -2, "range_nominal": 1}), {}, {}, {})
	return _has_line(bbcode, "[b]Range estimate:[/b] 1–-2 ly (nominal 1 ly)")


# The line of a returning world.

func test_line_of_a_returning_world() -> String:
	var world := {"designation": "KW-01", "first_turn": 6, "stage_name": "developing"}
	var without := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {})
	var problems := [
		_equal("raw", ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {}, world),
				"[b]Known world:[/b] KW-01 · first logged turn 6 · stage: developing\n" + without),
		_equal("no world", ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {}, {}), without),
	]
	for key: String in world:
		var values := world.duplicate()
		values[key] = "[b]x"
		var bbcode := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {}, values)
		problems.append(_equal(key + " as markup", _parsed(bbcode).count("[b]x"), 1))
	return _report(problems)


## The forms of the sector line (main_screen.md R4). Only that line differs.
func test_live_traces_in_the_sector_line() -> String:
	var problems := []
	var plain := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {})
	for case: Array in [
		[{}, "S"],
		[{"live_traces": 0, "detection_on_hit": 0}, "S"],
		[{"live_traces": 1, "detection_on_hit": 10}, "S · 1 live trace (+10 detection on a hit)"],
		[{"live_traces": 1, "detection_on_hit": 0}, "S · 1 live trace (+0 detection on a hit)"],
		[{"live_traces": 2, "detection_on_hit": 20}, "S · 2 live traces (+20 detection on a hit)"],
		# The amount is the one it is given.
		[{"live_traces": 3, "detection_on_hit": 7}, "S · 3 live traces (+7 detection on a hit)"],
	]:
		problems.append(_equal("%s" % case[0],
				ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {}, {}, case[0]),
				plain.replace("[b]Sector:[/b] S\n", "[b]Sector:[/b] %s\n" % case[1])))
	return _report(problems)


# The intel blocks.

func test_hostile_target() -> String:
	return _check_target("hostile", _hostile(), _hostile_verified(), true,
			"Naturally Stealthy, Aggressive",
			HOSTILE_BASE, HOSTILE_VERIFIED, HOSTILE_PROBE, HOSTILE_SPY)


func test_harmless_target() -> String:
	return _check_target("harmless", _harmless(), _verified("Mathematical sequences", true), false,
			"none observed", HARMLESS_BASE, HARMLESS_VERIFIED, HARMLESS_PROBE, HARMLESS_SPY)


func test_natural_target() -> String:
	return _check_target("natural", _natural(), _verified("Simple repeating pattern", false), false,
			"Aggressive", NATURAL_BASE, NATURAL_VERIFIED, NATURAL_PROBE, NATURAL_SPY)


## The raw examples of main_screen.md R4.
func test_raw_examples() -> String:
	var plain := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, {})
	var blocks := ReadoutFormatScript.signal_bbcode(_readout({"modulation_family": "Mathematical sequences"}),
			_verified("Mathematical sequences", true), _hostile_probe(true), {})
	return _report([
		_equal("first line", plain.get_slice("\n", 0),
				"[b]Archive status:[/b] [color=#FFAA44]Uncatalogued — not in mission archive[/color]"),
		_equal("fourth line", plain.get_slice("\n", 3), "[b]Modulation family:[/b] unresolved"),
		_equal("fifth line", plain.get_slice("\n", 4), "[b]Range estimate:[/b] 40–50 ly (nominal 42 ly)"),
		_equal("sixth line", plain.get_slice("\n", 5), "[b]Sector:[/b] S"),
		_equal("blocks", blocks.substr(blocks.find("[/i]") + 4), """

[color=#88ffcc][b]── DECIPHERED INTELLIGENCE ──[/b][/color]
[b]Verified modulation:[/b] Mathematical sequences
[b]Technosignature:[/b] [color=lime]CONFIRMED — artificial origin[/color]

[color=#88ffcc][b]── STEALTH PROBE INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] unknown — Quantum Spy recommended"""),
	])


## Every tag of the table in main_screen.md R4, and nothing else.
func test_whole_raw_text() -> String:
	var readout := _hostile()
	readout["hunter_banner"] = BANNER
	readout["modulation_family"] = "Complex modulation"
	var expected := """[color=#FF4444][b]TRACK CLASS: HOSTILE INTERCEPT — respond immediately[/b][/color]
[b]Archive status:[/b] [color=#88AAFF]Catalogued — prior encounter on record[/color]
[b]Radial readout:[/b] spectral energy biased toward the observer (closing geometry suspected)
[b]Origin class:[/b] Habitable planet (confidence: high)
[b]Modulation family:[/b] Complex modulation
[b]Range estimate:[/b] 45–55 ly (nominal 50 ly)
[b]Sector:[/b] S
[b]Technosignature index (automated):[/b] [color=#CCCCFF]elevated[/color]
[i]Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only.[/i]

[color=#88ffcc][b]── DECIPHERED INTELLIGENCE ──[/b][/color]
[b]Verified modulation:[/b] Complex modulation
[b]Technosignature:[/b] [color=lime]CONFIRMED — artificial origin[/color]

[color=#88ffcc][b]── STEALTH PROBE INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] unknown — Quantum Spy recommended

[color=#88ffcc][b]── QUANTUM SPY INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] Naturally Stealthy, Aggressive
[b]Tech suppression:[/b] target suppressed — strikes on this signal add no detection"""
	return _equal("raw", ReadoutFormatScript.signal_bbcode(
			readout, _hostile_verified(), _hostile_probe(true), _hostile_spy()), expected)


## The line follows the value alone: without it the block ends with the traits.
func test_no_suppression_line_without_the_value() -> String:
	var bbcode := ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, _spy(true, "Hive Mind", false))
	return _equal("the spy's block", bbcode.substr(bbcode.find("[/i]") + 4), """

[color=#88ffcc][b]── QUANTUM SPY INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] Hive Mind""")


## The texts stay the same while each boolean changes, so only it can choose the colour.
func test_colours_follow_the_booleans() -> String:
	var problems := []
	for flag in [true, false]:
		var status_color := "#88AAFF" if flag else "#FFAA44"
		problems.append(_has_line(ReadoutFormatScript.signal_bbcode(
				_readout({"catalogued": flag, "archive_status": "same"}), {}, {}, {}),
				"[b]Archive status:[/b] [color=%s]same[/color]" % status_color))

		var verified := _hostile_verified()
		verified["is_civilization"] = flag
		problems.append(_has_line(ReadoutFormatScript.signal_bbcode(_readout(), verified, {}, {}),
				"[b]Technosignature:[/b] [color=%s]CONFIRMED — artificial origin[/color]" % [
				"lime" if flag else "#888"]))

		var threat_line := "[b]Threat profile:[/b] [color=%s]HOSTILE indicators[/color]" % [
				"red" if flag else "#8c8"]
		var probe := _hostile_probe(true)
		probe["is_threat"] = flag
		problems.append(_has_line(ReadoutFormatScript.signal_bbcode(_readout(), {}, probe, {}), threat_line))
		var spy := _hostile_spy()
		spy["is_threat"] = flag
		problems.append(_has_line(ReadoutFormatScript.signal_bbcode(_readout(), {}, {}, spy), threat_line))
	return _report(problems)


# Anomalies.

func test_anomalies() -> String:
	var cases := [
		["Empty Space", "Complex, repeating echo", "A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger.",
"""Signal Source: Empty Space
Signal Type: Complex, repeating echo

A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger."""],
		["Destroyed System", "Decaying Echo", "Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched.",
"""Signal Source: Destroyed System
Signal Type: Decaying Echo

Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched."""],
		["Near-System Object", "Faint, repeating pattern", "A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile.",
"""Signal Source: Near-System Object
Signal Type: Faint, repeating pattern

A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile."""],
		["Subspace Anomaly", "Gravitational Distortion", "A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky.",
"""Signal Source: Subspace Anomaly
Signal Type: Gravitational Distortion

A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky."""],
	]
	var problems := []
	for case in cases:
		var bbcode := ReadoutFormatScript.anomaly_bbcode(
				{"source": case[0], "type": case[1], "paragraph": case[2]})
		problems.append(_equal(case[0], _parsed(bbcode), case[3]))
		problems.append(_equal(case[0] + ", raw", bbcode,
				"[b]Signal Source:[/b] %s\n[b]Signal Type:[/b] %s\n\n%s" % [case[0], case[1], case[2]]))
	return _report(problems)


# Escaping (T10).

func test_no_value_acts_as_markup() -> String:
	var problems := []
	var plain := [_readout({"hunter_banner": BANNER}), _hostile_verified(), _hostile_probe(true), _hostile_spy()]
	for index in plain.size():
		for key in plain[index]:
			if not plain[index][key] is String:
				continue
			var values := plain.duplicate(true)
			values[index][key] = "[b]x"
			var bbcode := ReadoutFormatScript.signal_bbcode(values[0], values[1], values[2], values[3])
			problems.append(_equal("%d %s shown" % [index, key], _parsed(bbcode).count("[b]x"), 1))
			problems.append(_equal("%d %s raw" % [index, key], bbcode.count("[lb]b]x"), 1))
	for key in ["source", "type", "paragraph"]:
		var parts := {"source": "s", "type": "t", "paragraph": "p"}
		parts[key] = "[b]x"
		problems.append(_equal("%s shown" % key,
				_parsed(ReadoutFormatScript.anomaly_bbcode(parts)).count("[b]x"), 1))
	return _report(problems)


# The title.

func test_titles() -> String:
	var orange := Color("#ff8844")
	var cases := [
		[true, true, 7, "HUNTER — OPERATION FAILED — CHOOSE", orange],
		[true, false, 0, "Signal Unresolved — Command Decision Required", orange],
		[false, true, 7, "HUNTER ANALYSIS (7 turns remaining)", Color(1, 0, 0)],
		[false, true, 1, "HUNTER ANALYSIS (1 turns remaining)", Color(1, 0, 0)],
		[false, false, 0, "Signal Analysis", null],
	]
	var problems := []
	for case in cases:
		var title := ReadoutFormatScript.panel_title(case[0], case[1], case[2])
		problems.append(_equal("title", title["text"], case[3]))
		problems.append(_equal("colour of " + case[3], title["color"], case[4]))
	return _report(problems)


func test_arguments_are_not_changed() -> String:
	var given := [_readout({"hunter_banner": "[b]x"}), _hostile_verified(), _hostile_probe(true), _hostile_spy(),
			{"source": "[b]x", "type": "t", "paragraph": "p"}]
	var before := given.duplicate(true)
	ReadoutFormatScript.signal_bbcode(given[0], given[1], given[2], given[3])
	ReadoutFormatScript.anomaly_bbcode(given[4])
	return _equal("arguments", given, before)
