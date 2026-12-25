class_name Reconnaissance
extends RefCounted
## The Stealth Probe and the Quantum Spy, and the intel they add to the readout
## (hub/specs/reconnaissance.md). They gather intelligence and nothing else: a use
## never kills, never ends the turn and never checks for an ending.
## What was learned is kept in GameState.recon_states, which the turn clears.

# Why a use is refused (R4). Allowed is &"".
const GAME_OVER := &"GAME_OVER"
const UNKNOWN_WEAPON := &"UNKNOWN_WEAPON"  # Not one of the two.
const NO_SIGNAL := &"NO_SIGNAL"
const CHOICE_PENDING := &"CHOICE_PENDING"
const ANOMALY_WAITING := &"ANOMALY_WAITING"
const ALREADY_USED := &"ALREADY_USED"
const NOT_ENOUGH_RESOURCES := &"NOT_ENOUGH_RESOURCES"
const INEFFECTIVE := &"INEFFECTIVE"

const WEAPONS: Array[StringName] = [Ids.STEALTH_PROBE, Ids.QUANTUM_SPY]

# --- Texts of the intel blocks (R10) ---

const PROBE_HEADING := "── STEALTH PROBE INTEL ──"
const SPY_HEADING := "── QUANTUM SPY INTEL ──"
const TECHNOSIGNATURE_CONFIRMED := "CONFIRMED — artificial origin"
const TECHNOSIGNATURE_NOT_DETECTED := "NOT DETECTED — natural"
const THREAT_HOSTILE := "HOSTILE indicators"
const THREAT_NONE := "no hostile indicators"
const TRAITS_NONE := "none observed"
const SPY_SUGGESTION := "unknown — Quantum Spy recommended"

# --- Log lines (R4, R8, R9) ---

const CIVILIZATION_MESSAGE := "Intel confirm: Technosignature verified — artificial origin."
const NATURAL_MESSAGE := "Intel sweep: No technosignature — likely natural source."
const TRAITS_MESSAGE := "Observed traits: %s"
const THREAT_PROFILE_MESSAGE := "Threat profile: %s"
const FAILURE_MESSAGE := "Failure! %s returned no usable intelligence."
const HUNTER_MESSAGE := "%s returned nothing from the Hunter."

## A reason that is not here is refused without a line.
const _REFUSAL_MESSAGES: Dictionary[StringName, String] = {
	ALREADY_USED: "%s has already been used on this signal.",
	NOT_ENOUGH_RESOURCES: "Not enough resources for %s.",
	INEFFECTIVE: "%s is ineffective against this target's traits.",
}


## Why using the weapon would be refused now, or &"" if it is allowed.
static func use_refusal(state: GameState, weapon: StringName) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if not WEAPONS.has(weapon):
		return UNKNOWN_WEAPON
	if state.current_signal == null:
		return NO_SIGNAL
	if state.failure_choice_pending:
		return CHOICE_PENDING
	var target: SignalData = state.current_signal
	if target.is_event or state.active_event != null:
		return ANOMALY_WAITING
	if state.recon_states[weapon] != Ids.UNUSED:
		return ALREADY_USED
	if state.resources < WeaponMath.cost(state, weapon, target):
		return NOT_ENOUGH_RESOURCES
	if WeaponMath.effectiveness(state, weapon, target) == 0:
		return INEFFECTIVE
	return &""


## Uses the weapon on the signal on the scope (R5, or R8 for a Hunter). Returns
## what comes next, an id from Ids.OUTCOMES: always that the player goes on.
static func use(state: GameState, weapon: StringName, rng: RandomNumberGenerator) -> StringName:
	var refusal := use_refusal(state, weapon)
	if refusal != &"":
		if _REFUSAL_MESSAGES.has(refusal):
			state.add_log(_REFUSAL_MESSAGES[refusal] % Ids.WEAPON_MESSAGE_NAMES[weapon])
		return Ids.PLAYER_ACTS

	var target: SignalData = state.current_signal
	state.resources -= WeaponMath.cost(state, weapon, target)
	# Spent whatever follows; only a success changes this.
	state.recon_states[weapon] = Ids.FAILED

	if target.is_hunter:
		Archive.catalogue(state, target)
		state.add_log(HUNTER_MESSAGE % Ids.WEAPON_MESSAGE_NAMES[weapon])
		return Ids.PLAYER_ACTS

	# Rolled before the hit, but applied only on a success.
	var increase := WeaponMath.roll_detection_increase(state, weapon, target, rng)
	Archive.catalogue(state, target)
	var hit := rng.randi_range(Balance.HIT_ROLL_MIN, Balance.HIT_ROLL_MAX)
	if hit <= WeaponMath.effectiveness(state, weapon, target):
		state.recon_states[weapon] = Ids.SUCCEEDED
		_log_success(state, weapon, target)
		state.raise_detection(increase)
	else:
		state.add_log(FAILURE_MESSAGE % Ids.WEAPON_MESSAGE_NAMES[weapon])
		if target.is_threat:
			state.raise_detection(Balance.FAILURE_THREAT_DETECTION)
	return Ids.PLAYER_ACTS


## The Stealth Probe's intel as plain values, or empty if it is not shown. Never
## holds the threat status or the traits.
static func probe_block(state: GameState) -> Dictionary:
	if not _is_shown(state, Ids.STEALTH_PROBE):
		return {}
	var block := _common_values(PROBE_HEADING, state.current_signal)
	var spy_unused: bool = state.recon_states[Ids.QUANTUM_SPY] == Ids.UNUSED
	block["suggestion"] = SPY_SUGGESTION if spy_unused else ""
	return block


## The Quantum Spy's intel as plain values, or empty if it is not shown.
static func spy_block(state: GameState) -> Dictionary:
	if not _is_shown(state, Ids.QUANTUM_SPY):
		return {}
	var target: SignalData = state.current_signal
	var block := _common_values(SPY_HEADING, target)
	block["is_threat"] = target.is_threat
	block["threat_profile"] = _threat_profile(target)
	block["traits"] = _traits_text(target)
	return block


static func _is_shown(state: GameState, weapon: StringName) -> bool:
	return state.current_signal != null and state.recon_states[weapon] == Ids.SUCCEEDED


static func _common_values(heading: String, target: SignalData) -> Dictionary:
	return {
		"heading": heading,
		"origin": Ids.SOURCE_NAMES[target.source],
		"modulation": Ids.SIGNAL_TYPE_NAMES[target.signal_type],
		"is_civilization": target.is_civilization,
		"technosignature": TECHNOSIGNATURE_CONFIRMED if target.is_civilization \
				else TECHNOSIGNATURE_NOT_DETECTED,
	}


## The lines of R9. Only the spy tells of traits and threat, and in the log only
## for a civilization.
static func _log_success(state: GameState, weapon: StringName, target: SignalData) -> void:
	if not target.is_civilization:
		state.add_log(NATURAL_MESSAGE)
		return
	state.add_log(CIVILIZATION_MESSAGE)
	if weapon == Ids.QUANTUM_SPY:
		if not target.traits.is_empty():
			state.add_log(TRAITS_MESSAGE % _traits_text(target))
		state.add_log(THREAT_PROFILE_MESSAGE % _threat_profile(target))


static func _threat_profile(target: SignalData) -> String:
	return THREAT_HOSTILE if target.is_threat else THREAT_NONE


static func _traits_text(target: SignalData) -> String:
	if target.traits.is_empty():
		return TRAITS_NONE
	var names := PackedStringArray()
	for id in target.traits:
		names.append(Ids.TRAIT_NAMES[id])
	return ", ".join(names)
