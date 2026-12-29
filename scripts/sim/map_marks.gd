class_name MapMarks
extends RefCounted
## What is on the galactic map, as plain values (hub/specs/galactic_map.md R1 to R4). The
## interface reads nothing else about marks. An entry holds only what the player has been
## told (R13): never a true distance that is not verified, a present stage or a threat.

## The kinds of known world, in the order they are drawn.
const _WORLD_KINDS: Array[StringName] = [Ids.DESTROYED, Ids.QUIET, Ids.RETURNED]


## One entry for each mark, in the order of drawing, from the bottom to the top (R2). All
## have the same twelve keys. The result is the caller's own. No roll and no log line.
static func entries(state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for struck: Dictionary in state.struck_worlds:
		var bearing: int = struck["bearing"]
		result.append(_entry(Ids.STRUCK, bearing, SignalData.sector_of_bearing(bearing),
				struck["distance"], {"turn": struck["turn"]}))
	result.append_array(_known_worlds(state))
	var target: SignalData = state.current_signal
	if target != null and not target.is_hunter and not target.is_event:
		result.append(_signal_on_scope(state, target))
	if state.hunter_active:
		result.append(_hunter(state))
	return result


## By kind and then by number. The world on the scope has only the mark of the signal.
static func _known_worlds(state: GameState) -> Array[Dictionary]:
	# The panel goes by the last change, so its entries are found by designation.
	var panel := {}
	for panel_entry in KnownWorlds.panel_entries(state):
		panel[panel_entry["designation"]] = panel_entry
	var on_scope := 0
	if state.current_signal != null:
		on_scope = state.current_signal.known_world
	var result: Array[Dictionary] = []
	for kind in _WORLD_KINDS:
		for world: KnownWorld in state.known_worlds:
			var panel_entry: Dictionary = panel[world.designation()]
			if panel_entry["status"] != kind or world.number == on_scope:
				continue
			result.append(_entry(kind, world.signal_data.bearing(), world.signal_data.sector(),
					world.read_distance, {
						"stage": world.seen_stage if kind == Ids.RETURNED else &"",
						"world": panel_entry,
					}))
	return result


## R3. A range that is not verified is given as the readout prints it, and never with the
## size of its error, from which the true distance could be worked out.
static func _signal_on_scope(state: GameState, target: SignalData) -> Dictionary:
	var values := {"designation": KnownWorlds.readout_values(state).get("designation", "")}
	var distance := 0
	if state.analyzer_verified or state.recon_states[Ids.STEALTH_PROBE] == Ids.SUCCEEDED:
		distance = KnownWorlds.read_distance(state)
	else:
		# Only the range is taken, and it depends on none of the last three arguments.
		var readout := Signals.readout(target, false, Ids.LOW, false)
		values["sharp"] = false
		values["low"] = readout["range_low"]
		values["high"] = readout["range_high"]
	return _entry(Ids.SIGNAL, target.bearing(), target.sector(), distance, values)


## R4. It starts at its reading, which is never verified, and comes nearer by an equal step
## each turn.
static func _hunter(state: GameState) -> Dictionary:
	var hunter: SignalData = state.hunter_signal
	var reading := maxi(hunter.distance + hunter.range_error, 1)
	var distance := float(reading * state.hunter_turns_remaining) / Balance.HUNTER_DURATION_TURNS
	return _entry(Ids.HUNTER, hunter.bearing(), hunter.sector(), distance,
			{"turns_left": state.hunter_turns_remaining})


## The twelve keys of R1. Those not in values are as for a kind they do not concern.
static func _entry(kind: StringName, bearing: int, sector: StringName, distance: Variant,
		values: Dictionary) -> Dictionary:
	var entry := {
		"kind": kind,
		"bearing": bearing,
		"sector": sector,
		"distance": distance,
		"sharp": true,
		"low": 0,
		"high": 0,
		"stage": &"",
		"turn": 0,
		"turns_left": 0,
		"designation": "",
		"world": {},
	}
	entry.merge(values, true)
	return entry
