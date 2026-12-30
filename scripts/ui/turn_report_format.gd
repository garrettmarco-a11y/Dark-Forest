class_name TurnReportFormat
extends RefCounted
## Turns what a finished turn did into the two texts of the turn report
## (hub/specs/turn_report.md R2 and R4). Each is one text with its lines joined by a line
## break. It says no more than the log and the header do.

const EMERGENCY_COLLAPSE_NAME := "Emergency collapse"
const MISSED := "{weapon} missed."

## By the id of the result, one for each of Ids.TURN_RESULTS.
const OUTCOMES: Dictionary[StringName, String] = {
	Ids.HIT_THREAT: "{weapon} hit: a threat was destroyed.",
	Ids.HIT_HARMLESS: "{weapon} hit: a harmless civilization.",
	Ids.HIT_NATURAL: "{weapon} hit: likely a natural source.",
	Ids.HIT_HUNTER: "{weapon} hit: the Hunter is destroyed.",
	Ids.COLLAPSE_MISSED: "Emergency collapse missed. The target endures.",
	Ids.WAITED: "You held fire. The signal is unresolved.",
	Ids.NO_ACTION: "No action taken.",
	Ids.NO_ACTION_RETURNED: "No action taken. {designation} was left alone again.",
	Ids.NO_ACTION_HUNTER: "No action taken. A Hunter cannot be ignored.",
	Ids.GHOST_INVESTIGATED: "Ghost Signal: debris salvaged, project revealed.",
	Ids.GHOST_IGNORED: "Ghost Signal dismissed.",
	Ids.PROBE_ATTACKED: "Spy Probe destroyed.",
	Ids.PROBE_IGNORED: "Spy Probe ignored. Nothing came of it.",
	Ids.PROBE_CONTACTED: "Spy Probe contacted. It vanished, no answer.",
	Ids.TOMB_DESTROYED: "Tomb World destroyed.",
	Ids.TOMB_DISASTER: "Tomb World destroyed. Your home is unstable.",
	Ids.TOMB_IGNORED: "Tomb World left undisturbed.",
	Ids.TELEPORTED: "Emergency Teleport: the Hunter lost your trail.",
}

const RISE := "+"
## U+2212, not the hyphen that NumberFormat writes.
const FALL := "−"


## What the action did, after a line for the strike that missed before it, if one did.
static func outcome(facts: TurnFacts) -> String:
	var lines := PackedStringArray()
	if facts.missed_weapon != &"":
		lines.append(MISSED.format({"weapon": _weapon_name(facts.missed_weapon)}))
	lines.append(OUTCOMES[facts.result].format({
		"weapon": _weapon_name(facts.weapon), "designation": facts.designation,
	}))
	return "\n".join(lines)


## One line for each figure that changed, one for the part of detection that a hit paid for
## live traces, and one for the worlds that broadcast. Empty if there is nothing to tell.
static func changes(facts: TurnFacts) -> String:
	var lines := PackedStringArray()
	# Between what the header showed, not between the exact values.
	var tenths := _shown_tenths(facts.resources_after) - _shown_tenths(facts.resources_before)
	if tenths != 0:
		lines.append("Resources: %s res" % _signed(tenths / 10.0))
	var detection := _shown_percent(facts.detection_after) - _shown_percent(facts.detection_before)
	if detection != 0:
		lines.append("Detection: %s%%" % _signed(detection))
	# A part of the line above, which stays the whole change.
	if facts.trace_detection > 0:
		lines.append("of which sector traces (%s): %s%%" % [
				facts.trace_sector, _signed(facts.trace_detection)])
	var threats := facts.threats_after - facts.threats_before
	if threats != 0:
		lines.append("Latent threats: %s" % _signed(threats))
	if facts.broadcasting > 0:
		lines.append("Known worlds broadcasting: %s" % NumberFormat.text(facts.broadcasting))
	return "\n".join(lines)


static func _weapon_name(weapon: StringName) -> String:
	if weapon == Ids.EMERGENCY_COLLAPSE:
		return EMERGENCY_COLLAPSE_NAME
	return Ids.WEAPON_LABELS.get(weapon, "")


## The number in the header, in whole tenths. Read from its text, so that the value is
## rounded only once.
static func _shown_tenths(value: float) -> int:
	return roundi(NumberFormat.text(value).to_float() * 10.0)


## The number on the detection meter (main_screen.md R3).
static func _shown_percent(value: float) -> int:
	return clampi(floori(value), 0, 100)


static func _signed(difference: float) -> String:
	return (RISE if difference > 0 else FALL) + NumberFormat.text(absf(difference))
