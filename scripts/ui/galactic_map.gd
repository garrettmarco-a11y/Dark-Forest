class_name GalacticMap
extends Control
## The galactic map (hub/specs/galactic_map.md). For now only the hover line of a mark.


## The line for the mark of any entry of the map (R8).
static func hover_text(entry: Dictionary) -> String:
	var sector: StringName = entry["sector"]
	match entry["kind"]:
		Ids.STRUCK:
			return "Struck turn %d · %s · %d ly" % [entry["turn"], sector, entry["distance"]]
		Ids.SIGNAL:
			return "%s · %s · %s ly" % [_signal_name(entry), sector, _signal_range(entry)]
		Ids.HUNTER:
			var turns: int = entry["turns_left"]
			return "Hunter · %s · %d %s left" % [sector, turns, "turn" if turns == 1 else "turns"]
		_:
			return "%s · %s" % [StatusView.known_world_line(entry["world"]), sector]


static func _signal_name(entry: Dictionary) -> String:
	var designation: String = entry["designation"]
	return "Current signal" if designation.is_empty() else "Current signal, " + designation


## The numbers as the readout prints them, also where the high end is below the low one.
static func _signal_range(entry: Dictionary) -> String:
	if entry["sharp"]:
		return "%d" % entry["distance"]
	return "%d–%d" % [entry["low"], entry["high"]]
