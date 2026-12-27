class_name Reconnaissance
extends RefCounted
## The Stealth Probe and the Quantum Spy, and the intel they add to the readout
## (hub/specs/reconnaissance.md). They gather intelligence and nothing else: a use
## never kills, never changes detection, never ends the turn and never checks for an
## ending. A successful Quantum Spy also suppresses the target (R13).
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
const THREAT_HOSTILE := "HOSTILE indicators"
const THREAT_NONE := "no hostile indicators"
const TRAITS_NONE := "none observed"
const SPY_SUGGESTION := "unknown — Quantum Spy recommended"
const SUPPRESSED := "target suppressed — strikes on this signal add no detection"

# --- Log lines (R4, R8, R9) ---

const THREAT_PROFILE_MESSAGE := "Intel confirm: Threat profile: %s"
const TRAITS_MESSAGE := "Observed traits: %s"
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

	Archive.catalogue(state, target)
	var hit := rng.randi_range(Balance.HIT_ROLL_MIN, Balance.HIT_ROLL_MAX)
	if hit <= WeaponMath.effectiveness(state, weapon, target):
		state.recon_states[weapon] = Ids.SUCCEEDED
		_log_success(state, weapon, target)
	else:
		state.add_log(FAILURE_MESSAGE % Ids.WEAPON_MESSAGE_NAMES[weapon])
	return Ids.PLAYER_ACTS


## Whether a strike on the target would add no detection (R13), because a Quantum Spy has
## succeeded on it. Never true for a Hunter or a hive mind. Worked out from the spy's
## state each time it is asked, so it ends when the turn clears that state.
static func is_suppressed(state: GameState, target: SignalData) -> bool:
	return target != null and state.recon_states[Ids.QUANTUM_SPY] == Ids.SUCCEEDED \
			and not target.is_hunter and not target.has_trait(Ids.HIVE_MIND)


## The Stealth Probe's intel as plain values, or empty if it is not shown. Never
## holds the traits.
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
	var block := _common_values(SPY_HEADING, state.current_signal)
	block["traits"] = _traits_text(state.current_signal)
	block["suppression"] = SUPPRESSED if is_suppressed(state, state.current_signal) else ""
	return block


static func _is_shown(state: GameState, weapon: StringName) -> bool:
	return state.current_signal != null and state.recon_states[weapon] == Ids.SUCCEEDED


## What both blocks hold. Neither may hold the origin, the modulation or whether there
## is a technosignature: the last two are for the analyzer to tell.
static func _common_values(heading: String, target: SignalData) -> Dictionary:
	return {
		"heading": heading,
		"is_threat": target.is_threat,
		"threat_profile": _threat_profile(target),
	}


## The lines of R9, the same for every kind of target. Only the spy tells the traits.
static func _log_success(state: GameState, weapon: StringName, target: SignalData) -> void:
	state.add_log(THREAT_PROFILE_MESSAGE % _threat_profile(target))
	if weapon == Ids.QUANTUM_SPY:
		state.add_log(TRAITS_MESSAGE % _traits_text(target))


static func _threat_profile(target: SignalData) -> String:
	return THREAT_HOSTILE if target.is_threat else THREAT_NONE


static func _traits_text(target: SignalData) -> String:
	if target.traits.is_empty():
		return TRAITS_NONE
	var names := PackedStringArray()
	for id in target.traits:
		names.append(Ids.TRAIT_NAMES[id])
	return ", ".join(names)
