class_name SignalData
extends RefCounted
## Whatever is on the scope: an ordinary signal, a Hunter or an anomaly.
## Plain data (signals.md R2). Fields are set by whoever creates it; nothing here
## uses chance, and no method changes a field.

var is_hunter: bool = false
## True for an anomaly.
var is_event: bool = false
var threat_level: int = 0
var phase: StringName = &""
var source: StringName = &""
var signal_type: StringName = &""
## In light years.
var distance: int = 0
## Trait ids without repeats, in the order they were added.
var traits: Array[StringName] = []
var is_civilization: bool = false
var is_threat: bool = false
var is_powerful: bool = false
var range_error: int = 0
var confidence: StringName = &""
## &"" unless this is an anomaly.
var anomaly_type: StringName = &""
## The stage of an anomaly.
var stage: int = 0
## The number of its record for a returning world, otherwise 0 (known_worlds.md R4).
## Never shown to the player.
var known_world: int = 0


## Whether an ordinary signal with this source and type is a civilization
## (signals.md R6).
static func is_civilization_for(source_id: StringName, signal_type_id: StringName) -> bool:
	return source_id == Ids.HABITABLE_PLANET and (
		signal_type_id == Ids.COMPLEX
		or signal_type_id == Ids.MATHEMATICAL
		or signal_type_id == Ids.BROADCAST
	)


## The signature the archive uses (signals.md R10). A new array each time, so it
## is safe as a dictionary key; arrays are compared by value.
func signature() -> Array:
	return [phase, source, signal_type]


## Where the signal comes from, in whole degrees from 0 to 359: 0 is the top of the map
## and it grows clockwise (signals.md R14). Made only from what a known world keeps when
## it returns. The signal type is left out, since the sector would hint at it. An anomaly
## has no place, and gives 0.
func bearing() -> int:
	if is_event:
		return 0
	# An id that is not in its list counts as the first.
	var n := maxi(Ids.PHASES.find(phase), 0)
	n = n * Ids.SOURCES.size() + maxi(Ids.SOURCES.find(source), 0)
	n = n * (Balance.SIGNAL_DISTANCE_MAX - Balance.SIGNAL_DISTANCE_MIN + 1) \
			+ distance - Balance.SIGNAL_DISTANCE_MIN
	n = n * (Balance.SIGNAL_THREAT_LEVEL_MAX - Balance.SIGNAL_THREAT_LEVEL_MIN + 1) \
			+ threat_level - Balance.SIGNAL_THREAT_LEVEL_MIN
	return posmod(n * n * n % Balance.BEARING_PRIME, Balance.BEARING_DEGREES)


## The sector the signal comes from, an id from Ids.SECTORS (signals.md R14).
func sector() -> StringName:
	return sector_of_bearing(bearing())


## The sector that a bearing from 0 to 359 lies in. The first sector, north, has its
## middle at 0, so it begins half a sector before it.
static func sector_of_bearing(degrees: int) -> StringName:
	@warning_ignore("integer_division")
	var from_start := (degrees + Balance.SECTOR_DEGREES / 2) % Balance.BEARING_DEGREES
	@warning_ignore("integer_division")
	return Ids.SECTORS[from_start / Balance.SECTOR_DEGREES]


func has_trait(id: StringName) -> bool:
	return traits.has(id)


## Every field by name. The result does not follow later changes to the signal.
func to_dict() -> Dictionary:
	return {
		"is_hunter": is_hunter,
		"is_event": is_event,
		"threat_level": threat_level,
		"phase": phase,
		"source": source,
		"signal_type": signal_type,
		"distance": distance,
		"traits": traits.duplicate(),
		"is_civilization": is_civilization,
		"is_threat": is_threat,
		"is_powerful": is_powerful,
		"range_error": range_error,
		"confidence": confidence,
		"anomaly_type": anomaly_type,
		"stage": stage,
		"known_world": known_world,
	}


## An equal signal that shares nothing with this one.
func copy() -> SignalData:
	var result := SignalData.new()
	var fields := to_dict()
	for field in fields:
		result.set(field, fields[field])
	return result
