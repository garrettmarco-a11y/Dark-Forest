class_name ReadoutFormat
extends RefCounted
## Turns the plain values of the rules into the text of the signal panel: the
## BBCode of the readout and the panel's title (hub/specs/main_screen.md R4).
## It decides nothing: colours follow the booleans it is given, never the texts.

const BANNER_COLOR := "#FF4444"
const CATALOGUED_COLOR := "#88AAFF"
const UNCATALOGUED_COLOR := "#FFAA44"
const TECHNOSIGNATURE_INDEX_COLOR := "#CCCCFF"
const HEADING_COLOR := "#88ffcc"
const CIVILIZATION_COLOR := "lime"
const NATURAL_COLOR := "#888"
const THREAT_COLOR := "red"
const NO_THREAT_COLOR := "#8c8"

const CHOICE_TITLE_COLOR := Color("#ff8844")
const HUNTER_TITLE_COLOR := Color.RED


## The readout of an ordinary signal or a Hunter. `readout` has the keys of
## signals.md R12, the verified block those of analyzer.md R11, and the probe's and the
## spy's those of reconnaissance.md R10. A block that is not shown is empty. So is
## `known_world`, the values of known_worlds.md R13, unless a known world has returned.
## `trace_values` has `live_traces` and `detection_on_hit` (main_screen.md R1), or nothing.
static func signal_bbcode(readout: Dictionary, verified_block: Dictionary,
		probe_block: Dictionary, spy_block: Dictionary, known_world := {},
		trace_values := {}) -> String:
	var lines := PackedStringArray()
	if not known_world.is_empty():
		lines.append(_line("Known world", "%s · first logged turn %s · stage: %s" % [
				_escape(known_world["designation"]), _escape(known_world["first_turn"]),
				_escape(known_world["stage_name"])]))
	if readout["hunter_banner"] != "":
		lines.append(_bold_colored(readout["hunter_banner"], BANNER_COLOR))
	lines.append(_line("Archive status", _colored(readout["archive_status"],
			CATALOGUED_COLOR if readout["catalogued"] else UNCATALOGUED_COLOR)))
	lines.append(_line("Radial readout", _escape(readout["radial_readout"])))
	lines.append(_line("Origin class", "%s (confidence: %s)" % [
			_escape(readout["origin_class"]), _escape(readout["origin_confidence"])]))
	lines.append(_line("Modulation family", _escape(readout["modulation_family"])))
	lines.append(_line("Range estimate", "%s–%s ly (nominal %s ly)" % [
			_escape(readout["range_low"]), _escape(readout["range_high"]),
			_escape(readout["range_nominal"])]))
	lines.append(_line("Sector", _escape(readout["sector"]) + _live_traces(trace_values)))
	lines.append(_line("Technosignature index (automated)",
			_colored(readout["technosignature"], TECHNOSIGNATURE_INDEX_COLOR)))
	lines.append("[i]%s[/i]" % _escape(readout["operator_note"]))

	if not verified_block.is_empty():
		lines.append("")
		lines.append(_bold_colored(verified_block["heading"], HEADING_COLOR))
		lines.append(_line("Verified modulation", _escape(verified_block["modulation"])))
		lines.append(_line("Technosignature", _colored(verified_block["technosignature"],
				CIVILIZATION_COLOR if verified_block["is_civilization"] else NATURAL_COLOR)))
	if not probe_block.is_empty():
		lines.append("")
		lines.append_array(_common_block_lines(probe_block))
		if probe_block["suggestion"] != "":
			lines.append(_line("Observed traits", _escape(probe_block["suggestion"])))
	if not spy_block.is_empty():
		lines.append("")
		lines.append_array(_common_block_lines(spy_block))
		lines.append(_line("Observed traits", _escape(spy_block["traits"])))
		if spy_block["suppression"] != "":
			lines.append(_line("Tech suppression", _escape(spy_block["suppression"])))
	return "\n".join(lines)


## The readout of an anomaly, from `source`, `type` and `paragraph` (anomalies.md R5).
static func anomaly_bbcode(parts: Dictionary) -> String:
	return "\n".join(PackedStringArray([
		_line("Signal Source", _escape(parts["source"])),
		_line("Signal Type", _escape(parts["type"])),
		"",
		_escape(parts["paragraph"]),
	]))


## The panel's title, as {"text": String, "color": Color or null}. A null colour is
## the default one: the caller sets no colour, and removes one it set earlier.
static func panel_title(choice_pending: bool, hunter_active: bool, hunter_turns: int) -> Dictionary:
	if choice_pending and hunter_active:
		return {"text": "HUNTER — OPERATION FAILED — CHOOSE", "color": CHOICE_TITLE_COLOR}
	if choice_pending:
		return {"text": "Signal Unresolved — Command Decision Required", "color": CHOICE_TITLE_COLOR}
	if hunter_active:
		return {"text": "HUNTER ANALYSIS (%d turns remaining)" % hunter_turns, "color": HUNTER_TITLE_COLOR}
	return {"text": "Signal Analysis", "color": null}


## What follows the sector on its line. "" without live traces.
static func _live_traces(trace_values: Dictionary) -> String:
	var count: int = trace_values.get("live_traces", 0)
	if count == 0:
		return ""
	return " · %d live %s (+%d detection on a hit)" % [
			count, "trace" if count == 1 else "traces", trace_values["detection_on_hit"]]


## The lines that the probe's and the spy's blocks begin with.
static func _common_block_lines(block: Dictionary) -> PackedStringArray:
	return PackedStringArray([
		_bold_colored(block["heading"], HEADING_COLOR),
		_line("Threat profile", _colored(block["threat_profile"],
				THREAT_COLOR if block["is_threat"] else NO_THREAT_COLOR)),
	])


## `bbcode` is put in as it is, so any value in it must be escaped already.
static func _line(label: String, bbcode: String) -> String:
	return "[b]%s:[/b] %s" % [label, bbcode]


static func _colored(value: Variant, color: String) -> String:
	return "[color=%s]%s[/color]" % [color, _escape(value)]


static func _bold_colored(value: Variant, color: String) -> String:
	return "[color=%s][b]%s[/b][/color]" % [color, _escape(value)]


## A value as text that cannot act as markup.
static func _escape(value: Variant) -> String:
	return str(value).replace("[", "[lb]")
