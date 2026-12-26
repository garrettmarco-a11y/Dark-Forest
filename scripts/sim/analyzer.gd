class_name Analyzer
extends RefCounted
## The frequency analyzer: the spectrum of the signal on the scope, the answers and what
## they do, and the values its panel shows (hub/specs/analyzer.md).
## The game's generator is never passed in here. A spectrum has a generator of its own,
## seeded from the signal, so it is the same each time it is asked for.
## An attempt is 1 or 2. The seed, the draws and the spectrum are for ordinary signals.

# --- Why an answer is refused, in the order tested; &"" means it is allowed (R7) ---

const GAME_OVER := &"GAME_OVER"
const NO_SIGNAL := &"NO_SIGNAL"
const CHOICE_PENDING := &"CHOICE_PENDING"
const ANOMALY_WAITING := &"ANOMALY_WAITING"
const HUNTER := &"HUNTER"
const ALREADY_VERIFIED := &"ALREADY_VERIFIED"
const NO_ATTEMPTS_LEFT := &"NO_ATTEMPTS_LEFT"
const UNKNOWN_ANSWER := &"UNKNOWN_ANSWER"  # About the answer: the analyzer is open.

## The answers and the words on their buttons, in the order shown (R3).
const ANSWER_LABELS: Dictionary[StringName, String] = {
	Ids.NATURAL: "Natural noise",
	Ids.SIMPLE: "Simple pulse",
	Ids.COMPLEX: "Complex beat",
	Ids.MATHEMATICAL: "Stepped math",
	Ids.BROADCAST: "Broadcast",
	Ids.REPEATING_ECHO: "Echo decay",
}

# --- Texts of the verified block (R11) ---

const VERIFIED_HEADING := "── DECIPHERED INTELLIGENCE ──"
const TECHNOSIGNATURE_CONFIRMED := "CONFIRMED — artificial origin"
const TECHNOSIGNATURE_NOT_DETECTED := "NOT DETECTED — natural"

# --- Log lines (R8, R9) ---

const SUCCESS_MESSAGE := "Decipher success. Pattern matches %s."
const CIVILIZATION_MESSAGE := "Verified technosignature — artificial origin confirmed."
const MISMATCH_MESSAGE := "Decipher mismatch — spectrogram does not fit that class. +%d detection."
const EXHAUSTED_MESSAGE := "Analyzer exhausted on this signature."


# --- The spectrum (R4 to R6) ---

## The most a band can be off its profile, up or down.
static func noise(distance: int) -> int:
	@warning_ignore("integer_division")
	return Balance.SPECTRUM_NOISE_BASE + distance * Balance.SPECTRUM_NOISE_DISTANCE_FACTOR \
			/ Balance.SPECTRUM_NOISE_DISTANCE_DIVISOR


## A different number for every set of the values used. The modulation can be worked out
## from it, so it is never shown or logged.
static func spectrum_seed(signal_data: SignalData, attempt: int) -> int:
	var result := Ids.PHASES.find(signal_data.phase)
	result = result * Ids.SOURCES.size() + Ids.SOURCES.find(signal_data.source)
	result = result * Ids.SIGNAL_TYPES.size() + Ids.SIGNAL_TYPES.find(signal_data.signal_type)
	result = result * (Balance.SIGNAL_DISTANCE_MAX - Balance.SIGNAL_DISTANCE_MIN + 1) \
			+ signal_data.distance - Balance.SIGNAL_DISTANCE_MIN
	result = result * (Balance.SIGNAL_THREAT_LEVEL_MAX - Balance.SIGNAL_THREAT_LEVEL_MIN + 1) \
			+ signal_data.threat_level - Balance.SIGNAL_THREAT_LEVEL_MIN
	result = result * (2 * Balance.RANGE_ERROR_MAX + 1) \
			+ signal_data.range_error + Balance.RANGE_ERROR_MAX
	result = result * Ids.CONFIDENCES.size() + Ids.CONFIDENCES.find(signal_data.confidence)
	return result * Balance.DECIPHER_ATTEMPTS_PER_SIGNAL + attempt - 1


## The noise of each band, in band order.
static func draws(signal_data: SignalData, attempt: int) -> Array[int]:
	var own := RandomNumberGenerator.new()
	own.seed = spectrum_seed(signal_data, attempt)
	var limit := noise(signal_data.distance)
	var result: Array[int] = []
	for band in Balance.SPECTRUM_PROFILES[signal_data.signal_type].size():
		result.append(own.randi_range(-limit, limit))
	return result


## The profile of the signal type with the draws added, each value held within the limits.
static func held_values(signal_type: StringName, band_draws: Array[int]) -> Array[int]:
	var profile: Array = Balance.SPECTRUM_PROFILES[signal_type]
	var result: Array[int] = []
	for band in profile.size():
		result.append(clampi(profile[band] + band_draws[band],
				Balance.SPECTRUM_BAND_MIN, Balance.SPECTRUM_BAND_MAX))
	return result


## The ten bands from low to high frequency, the largest exactly 1.0. Empty for a Hunter
## or an anomaly.
static func spectrum(signal_data: SignalData, attempt: int) -> Array[float]:
	var result: Array[float] = []
	if signal_data.is_hunter or signal_data.is_event:
		return result
	var held := held_values(signal_data.signal_type, draws(signal_data, attempt))
	var largest: int = held.max()
	for value in held:
		result.append(float(value) / largest)
	return result


# --- Submitting an answer (R7 to R9, R12) ---

## Why the analyzer is closed now, or &"" if it is open.
static func closed_refusal(state: GameState) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if state.current_signal == null:
		return NO_SIGNAL
	if state.failure_choice_pending:
		return CHOICE_PENDING
	var target: SignalData = state.current_signal
	# After an anomaly that brought a Hunter, the Hunter is on the scope.
	if target.is_event or state.active_event != null:
		return ANOMALY_WAITING
	if target.is_hunter:
		return HUNTER
	if state.analyzer_verified:
		return ALREADY_VERIFIED
	if state.analyzer_attempts_left <= 0:
		return NO_ATTEMPTS_LEFT
	return &""


## Why submit_answer would refuse now, or &"".
static func answer_refusal(state: GameState, answer: StringName) -> StringName:
	var refusal := closed_refusal(state)
	if refusal == &"" and not ANSWER_LABELS.has(answer):
		return UNKNOWN_ANSWER
	return refusal


## The answer is the id of a signal type. Returns what comes next, an id from
## Ids.OUTCOMES: the player goes on, or the game is over. Never starts a turn.
## A refusal logs nothing.
static func submit_answer(state: GameState, answer: StringName) -> StringName:
	if answer_refusal(state, answer) != &"":
		return Ids.PLAYER_ACTS
	var target: SignalData = state.current_signal
	if answer == target.signal_type:
		_reward(state, target)
		return Ids.PLAYER_ACTS
	_punish(state)
	return Ids.GAME_OVER if state.game_over else Ids.PLAYER_ACTS


## R8. Makes no ending check, not even with detection at its maximum.
static func _reward(state: GameState, target: SignalData) -> void:
	state.analyzer_verified = true
	state.add_log(SUCCESS_MESSAGE % Ids.SIGNAL_TYPE_NAMES[target.signal_type])
	if target.is_civilization:
		state.add_log(CIVILIZATION_MESSAGE)
	Research.advance(state)


## R9. No upgrade lowers the rise in detection.
static func _punish(state: GameState) -> void:
	state.analyzer_attempts_left -= 1
	state.raise_detection(Balance.DECIPHER_FAIL_DETECTION)
	state.add_log(MISMATCH_MESSAGE % Balance.DECIPHER_FAIL_DETECTION)
	if state.analyzer_attempts_left <= 0:
		state.add_log(EXHAUSTED_MESSAGE)
	Endings.check(state)


# --- What the interface shows (R10, R11) ---

## What the panel needs: "is_open", "refusal", "attempts_left", "bands", which is empty
## when closed, and "answers", each with "id" and "label". Never tells which is right.
static func view(state: GameState) -> Dictionary:
	var refusal := closed_refusal(state)
	var bands: Array[float] = []
	if refusal == &"":
		var attempt := Balance.DECIPHER_ATTEMPTS_PER_SIGNAL - state.analyzer_attempts_left + 1
		bands = spectrum(state.current_signal, attempt)
	var answers: Array[Dictionary] = []
	for id in ANSWER_LABELS:
		answers.append({"id": id, "label": ANSWER_LABELS[id]})
	return {
		"is_open": refusal == &"",
		"refusal": refusal,
		"attempts_left": state.analyzer_attempts_left,
		"bands": bands,
		"answers": answers,
	}


## What a right answer adds to the readout, as plain values. Empty before one, and for a
## Hunter or an anomaly.
static func verified_block(state: GameState) -> Dictionary:
	if not state.analyzer_verified or state.current_signal == null:
		return {}
	var target: SignalData = state.current_signal
	if target.is_hunter or target.is_event:
		return {}
	return {
		"heading": VERIFIED_HEADING,
		"modulation": Ids.SIGNAL_TYPE_NAMES[target.signal_type],
		"is_civilization": target.is_civilization,
		"technosignature": TECHNOSIGNATURE_CONFIRMED if target.is_civilization \
				else TECHNOSIGNATURE_NOT_DETECTED,
	}
