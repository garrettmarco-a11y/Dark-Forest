class_name Signals
extends RefCounted
## The rules for ordinary signals and Hunters: generation, what is a threat, the
## technosignature estimate and the base readout (hub/specs/signals.md).
## Only generate(), generate_hunter(), generate_returning() and estimate() use chance,
## all of it from the generator they are given. Tests replay their rolls, so the order matters.

const HUNTER_BANNER := "TRACK CLASS: HOSTILE INTERCEPT — respond immediately"
const ARCHIVE_CATALOGUED := "Catalogued — prior encounter on record"
const ARCHIVE_UNCATALOGUED := "Uncatalogued — not in mission archive"
const RADIAL_READOUTS: Dictionary[StringName, String] = {
	Ids.BLUE_SHIFT: "spectral energy biased toward the observer (closing geometry suspected)",
	Ids.RED_SHIFT: "spectral energy biased away from the observer (receding geometry suspected)",
	Ids.NEUTRAL: "no decisive radial component in this integration window",
}
const MODULATION_UNRESOLVED := "unresolved"
const OPERATOR_NOTE := "Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only."

## What the entries of Balance.ASSESSMENT_CIV_WEIGHTS and
## Balance.ASSESSMENT_NON_CIV_WEIGHTS stand for.
const _ASSESSMENT_ORDER: Array[StringName] = [Ids.LOW, Ids.ESTIMATE_MODERATE, Ids.ELEVATED]


## A new ordinary signal (R4).
static func generate(rng: RandomNumberGenerator) -> SignalData:
	var result := _roll_signal(rng)
	_roll_reading(result, rng)
	return result


## A new Hunter (R9). Always a threat, even when it is not a civilization.
static func generate_hunter(rng: RandomNumberGenerator) -> SignalData:
	var result := _roll_signal(rng)
	result.is_hunter = true
	result.is_powerful = true
	result.is_threat = true
	result.threat_level = rng.randi_range(
			Balance.HUNTER_THREAT_LEVEL_MIN, Balance.HUNTER_THREAT_LEVEL_MAX)
	for id in [Ids.AGGRESSIVE, Ids.TECHNOLOGICALLY_ADVANCED]:
		if not result.has_trait(id):
			result.traits.append(id)
	_roll_reading(result, rng)
	return result


## The signal of a known world that returns (R13): the world as it was first met, with a
## new reading. An advanced world is powerful. The record is not changed.
static func generate_returning(world: KnownWorld, rng: RandomNumberGenerator) -> SignalData:
	var result := world.signal_data.copy()
	result.known_world = world.number
	if world.stage == Ids.ADVANCED:
		result.is_powerful = true
	_roll_reading(result, rng)
	return result


## Whether the rule of R7 makes this signal a threat. Goes by its is_civilization
## field. Not for a Hunter, which is a threat whatever this says.
static func is_threat_for(signal_data: SignalData) -> bool:
	if not signal_data.is_civilization:
		return false
	if signal_data.has_trait(Ids.AGGRESSIVE):
		return true
	return _threat_score(signal_data) > Balance.THREAT_SCORE_LIMIT


## The automated technosignature estimate (R11), an id from Ids.ESTIMATES.
## It may be wrong. No roll is made for a Hunter or an anomaly.
static func estimate(signal_data: SignalData, rng: RandomNumberGenerator) -> StringName:
	if signal_data.is_hunter:
		return Ids.HUNTER
	if signal_data.is_event:
		return Ids.EVENT
	var weights := Balance.ASSESSMENT_NON_CIV_WEIGHTS
	if signal_data.is_civilization:
		weights = Balance.ASSESSMENT_CIV_WEIGHTS
	var pick := _ASSESSMENT_ORDER[rng.rand_weighted(PackedFloat32Array(weights))]
	if rng.randf() >= Balance.ASSESSMENT_ERROR_CHANCE:
		return pick
	match pick:
		Ids.LOW:
			return Ids.ESTIMATE_MODERATE
		Ids.ELEVATED:
			return Ids.LOW
		_:
			return _pick([Ids.LOW, Ids.ELEVATED], rng)


## The base readout of an ordinary signal or a Hunter as plain values (R12).
## `verified` is whether the analyzer has verified the signal. Only then does
## modulation_family name the modulation, and never for a Hunter. No other value may
## hold it in any form. Uses no chance and changes nothing. The high end of the range
## may be below the low end for a signal at distance 1 to 3; that is intended.
static func readout(signal_data: SignalData, catalogued: bool, estimate_id: StringName,
		verified: bool) -> Dictionary:
	var measured := signal_data.distance + signal_data.range_error
	var modulation := MODULATION_UNRESOLVED
	if verified and not signal_data.is_hunter:
		modulation = Ids.SIGNAL_TYPE_NAMES[signal_data.signal_type]
	return {
		"hunter_banner": HUNTER_BANNER if signal_data.is_hunter else "",
		"catalogued": catalogued,
		"archive_status": ARCHIVE_CATALOGUED if catalogued else ARCHIVE_UNCATALOGUED,
		"radial_readout": RADIAL_READOUTS[signal_data.phase],
		"origin_class": Ids.SOURCE_NAMES[signal_data.source],
		"origin_confidence": Ids.CONFIDENCE_NAMES[signal_data.confidence],
		"modulation_family": modulation,
		"range_low": maxi(Balance.RANGE_ESTIMATE_MIN, measured - Balance.RANGE_HALF_WIDTH),
		"range_high": mini(Balance.RANGE_ESTIMATE_MAX, measured + Balance.RANGE_HALF_WIDTH),
		"range_nominal": signal_data.distance,
		"sector": String(signal_data.sector()),
		"technosignature": Ids.ESTIMATE_NAMES[estimate_id],
		"operator_note": OPERATOR_NOTE,
	}


## R4, steps 1 to 9.
static func _roll_signal(rng: RandomNumberGenerator) -> SignalData:
	var result := SignalData.new()
	result.threat_level = rng.randi_range(
			Balance.SIGNAL_THREAT_LEVEL_MIN, Balance.SIGNAL_THREAT_LEVEL_MAX)
	result.phase = _pick(Ids.PHASES, rng)
	result.source = Ids.SOURCES[rng.rand_weighted(PackedFloat32Array(Balance.SOURCE_WEIGHTS))]
	result.signal_type = _pick(Ids.SIGNAL_TYPES, rng)
	result.distance = rng.randi_range(Balance.SIGNAL_DISTANCE_MIN, Balance.SIGNAL_DISTANCE_MAX)
	result.traits = _roll_traits(rng)
	result.is_civilization = SignalData.is_civilization_for(result.source, result.signal_type)
	result.is_threat = is_threat_for(result)
	result.is_powerful = rng.randf() < Balance.POWERFUL_CHANCE
	return result


## R4, steps 10 and 11. Rolled once, so that redrawing the readout never changes it.
static func _roll_reading(signal_data: SignalData, rng: RandomNumberGenerator) -> void:
	signal_data.range_error = rng.randi_range(-Balance.RANGE_ERROR_MAX, Balance.RANGE_ERROR_MAX)
	signal_data.confidence = Ids.CONFIDENCE_MODERATE
	if rng.randf() > Balance.CONFIDENCE_MODERATE_CHANCE:
		signal_data.confidence = Ids.HIGH


static func _roll_traits(rng: RandomNumberGenerator) -> Array[StringName]:
	var result: Array[StringName] = []
	var available := Ids.TRAITS.duplicate()
	for i in rng.rand_weighted(PackedFloat32Array(Balance.TRAIT_COUNT_WEIGHTS)):
		var id := _pick(available, rng)
		result.append(id)
		available.erase(id)
	return result


## The score of R7, step 3.
static func _threat_score(signal_data: SignalData) -> float:
	var score := 0.0
	if signal_data.phase == Ids.BLUE_SHIFT:
		score += Balance.THREAT_SCORE_BLUE_SHIFT
	if signal_data.source == Ids.HABITABLE_PLANET:
		score += Balance.THREAT_SCORE_HABITABLE
	if signal_data.signal_type == Ids.BROADCAST:
		score += Balance.THREAT_SCORE_BROADCAST
	score += (Balance.THREAT_DISTANCE_BASE - signal_data.distance) / Balance.THREAT_DISTANCE_DIVISOR
	if signal_data.has_trait(Ids.NATURALLY_STEALTHY):
		score *= Balance.THREAT_STEALTHY_MULTIPLIER
	return score


## One of the ids, each equally likely, with one roll.
static func _pick(ids: Array[StringName], rng: RandomNumberGenerator) -> StringName:
	return ids[rng.randi_range(0, ids.size() - 1)]
