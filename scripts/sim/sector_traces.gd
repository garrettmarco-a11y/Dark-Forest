class_name SectorTraces
extends RefCounted
## The traces that strikes leave in the sectors, and what they cost the next strike there
## (hub/specs/weapons.md R17). They are kept in GameState.sector_traces; the strike rule
## adds them and nothing removes one, so whether one is live is worked out from its turn.
## Nothing here changes the state, logs a line or makes a roll.


## How many live traces the sector, an id from Ids.SECTORS, has.
static func live_count(state: GameState, sector: StringName) -> int:
	var count := 0
	for trace in state.sector_traces:
		if trace["sector"] == sector and _turns_left(state, trace) > 0:
			count += 1
	return count


## What a hit on the signal on the scope would add to detection for the live traces in its
## sector, on top of the strike's own detection.
static func detection_on_hit(state: GameState) -> int:
	if not counts(state, state.current_signal):
		return 0
	return Balance.SECTOR_TRACE_DETECTION * live_count(state, state.current_signal.sector())


## The sectors with a live trace, in the order of Ids.SECTORS: how many live ones each has,
## and the turns left of the one that fades next.
static func warm_sectors(state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for sector in Ids.SECTORS:
		var count := 0
		var fades_in := Balance.SECTOR_TRACE_TURNS
		for trace in state.sector_traces:
			var turns_left := _turns_left(state, trace)
			if trace["sector"] == sector and turns_left > 0:
				count += 1
				fades_in = mini(fades_in, turns_left)
		if count > 0:
			result.append({"sector": sector, "count": count, "turns_left": fades_in})
	return result


## Whether a hit on the target pays for live traces and leaves one.
static func counts(state: GameState, target: SignalData) -> bool:
	return target != null and not target.is_hunter and not target.is_event \
			and not Reconnaissance.is_suppressed(state, target)


## 0 or less once the trace has faded.
static func _turns_left(state: GameState, trace: Dictionary) -> int:
	return Balance.SECTOR_TRACE_TURNS - (state.turn - trace["turn"])
