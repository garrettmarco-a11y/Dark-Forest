class_name Strikes
extends RefCounted
## The Relativistic Strike, the Dimensional Collapse and the choice that follows a
## miss (hub/specs/weapons.md R7 to R13 and R17, hunters.md R8 and R9).
## Each action has a query that gives the reason it would be refused now, or &""
## if it is allowed. An action returns what comes next, an id from Ids.OUTCOMES;
## the caller starts the next turn. What an action did is put into its facts. Tests
## replay the rolls, so their order matters.

const STRIKES: Array[StringName] = [Ids.RELATIVISTIC_STRIKE, Ids.DIMENSIONAL_COLLAPSE]

# Why an action is refused (weapons.md R7 and R11, hunters.md R4). Allowed is &"".
const GAME_OVER := &"GAME_OVER"
const NO_SIGNAL := &"NO_SIGNAL"
const CHOICE_PENDING := &"CHOICE_PENDING"
const ANOMALY_WAITING := &"ANOMALY_WAITING"
const NOT_A_STRIKE := &"NOT_A_STRIKE"
const NOT_ENOUGH_RESOURCES := &"NOT_ENOUGH_RESOURCES"
const INEFFECTIVE := &"INEFFECTIVE"
const NO_CHOICE_PENDING := &"NO_CHOICE_PENDING"
const UNKNOWN_CHOICE := &"UNKNOWN_CHOICE"

## The line logged for a refused strike, with the weapon's name put in. A reason
## that is missing has none.
const STRIKE_REFUSAL_LINES := {
	NOT_ENOUGH_RESOURCES: "Not enough resources for %s.",
	INEFFECTIVE: "%s is ineffective against this target's traits.",
}

## The resources a hit on a civilization brings, by weapon.
const _SALVAGE := {
	Ids.RELATIVISTIC_STRIKE: Balance.RELATIVISTIC_CIV_RESOURCE_BONUS,
	Ids.DIMENSIONAL_COLLAPSE: Balance.DIMENSIONAL_CIV_RESOURCE_BONUS,
}


# --- A strike (R7 to R10) ---

static func strike_refusal(state: GameState, weapon: StringName) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if state.current_signal == null:
		return NO_SIGNAL
	if state.failure_choice_pending:
		return CHOICE_PENDING
	var target: SignalData = state.current_signal
	# An anomaly that is itself on the scope is refused below, with a line.
	if state.active_event != null and target.is_hunter:
		return ANOMALY_WAITING
	if not STRIKES.has(weapon):
		return NOT_A_STRIKE
	if not _can_afford(state, weapon, target):
		return NOT_ENOUGH_RESOURCES
	if WeaponMath.effectiveness(state, weapon, target) <= 0:
		return INEFFECTIVE
	return &""


static func strike(state: GameState, weapon: StringName, rng: RandomNumberGenerator,
		facts := TurnFacts.new()) -> StringName:
	var reason := strike_refusal(state, weapon)
	if STRIKE_REFUSAL_LINES.has(reason):
		state.add_log(STRIKE_REFUSAL_LINES[reason] % Ids.WEAPON_MESSAGE_NAMES[weapon])
	if reason != &"":
		return Ids.PLAYER_ACTS
	var target: SignalData = state.current_signal
	if _fire(state, weapon, WeaponMath.effectiveness(state, weapon, target), rng, facts):
		facts.weapon = weapon
		return Ids.NEXT_TURN

	state.failed_weapon = weapon
	state.failure_choice_pending = true
	state.add_log("Failure! %s did not neutralize the signal." % Ids.WEAPON_MESSAGE_NAMES[weapon])
	state.add_log("Command demands a decision: authorize emergency dimensional collapse or hold position and wait it out.")
	if target.is_threat:
		state.raise_detection(Balance.FAILURE_THREAT_DETECTION)
	return Ids.CHOICE_PENDING


# --- The choice after a miss (R11, R12) ---

## The choice is about the signal on the scope now, which after an emergency
## teleport is not the one that was missed.
static func failure_choice_refusal(state: GameState, choice: StringName) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if not state.failure_choice_pending:
		return NO_CHOICE_PENDING
	if not Ids.FAILURE_CHOICES.has(choice):
		return UNKNOWN_CHOICE
	if state.current_signal == null:
		return NO_SIGNAL
	if choice == Ids.EMERGENCY_COLLAPSE \
			and not _can_afford(state, Ids.DIMENSIONAL_COLLAPSE, state.current_signal):
		return NOT_ENOUGH_RESOURCES
	return &""


static func choose_after_failure(state: GameState, choice: StringName,
		rng: RandomNumberGenerator, facts := TurnFacts.new()) -> StringName:
	var reason := failure_choice_refusal(state, choice)
	if reason == NOT_ENOUGH_RESOURCES:
		state.add_log("Insufficient resources for emergency dimensional collapse.")
		return Ids.CHOICE_PENDING
	if reason != &"":
		return Ids.PLAYER_ACTS
	state.failure_choice_pending = false
	state.failed_weapon = &""
	if choice == Ids.EMERGENCY_COLLAPSE:
		return _emergency_collapse(state, rng, facts)
	return _wait_it_out(state, rng, facts)


static func _emergency_collapse(state: GameState, rng: RandomNumberGenerator,
		facts: TurnFacts) -> StringName:
	var target: SignalData = state.current_signal
	state.add_log("EMERGENCY AUTHORIZATION — dimensional collapse initiated.")
	facts.weapon = Ids.EMERGENCY_COLLAPSE
	if _fire(state, Ids.DIMENSIONAL_COLLAPSE, WeaponMath.emergency_effectiveness(state, target),
			rng, facts):
		return Ids.NEXT_TURN
	facts.result = Ids.COLLAPSE_MISSED
	state.add_log("Emergency collapse failed. The target endures — the sector will not forget this energy signature.")
	state.raise_detection(Balance.DESPERATION_FAILURE_DETECTION)
	if target.is_threat:
		state.threats_remaining += 1
	KnownWorlds.add_from_scope(state)
	return _next_turn_unless_over(state)


static func _wait_it_out(state: GameState, rng: RandomNumberGenerator,
		facts: TurnFacts) -> StringName:
	var target: SignalData = state.current_signal
	facts.result = Ids.WAITED
	state.add_log("You hold fire. The signal remains on scope — unresolved.")
	state.raise_detection(Balance.FAILURE_WAIT_DETECTION_BONUS)
	if target.is_threat and rng.randf() < Balance.FAILURE_WAIT_THREAT_CHANCE:
		state.threats_remaining += 1
		state.add_log("The threat matrix worsens while you hesitate.")
	# Also reached by a threat whose roll failed.
	elif target.is_civilization and rng.randf() < Balance.FAILURE_WAIT_CIV_CHANCE:
		state.threats_remaining += 1
		state.add_log("An uncatalogued technosignature gains strategic momentum.")
	KnownWorlds.add_from_scope(state)
	return _next_turn_unless_over(state)


# --- Shared ---

## Steps 3 to 7 of R8, and what a hit brings. Returns whether it hit. Only a hit sets the
## result in the facts, and the weapon is left to the caller.
static func _fire(state: GameState, weapon: StringName, effectiveness: int,
		rng: RandomNumberGenerator, facts: TurnFacts) -> bool:
	var target: SignalData = state.current_signal
	state.resources -= WeaponMath.cost(state, weapon, target)
	if weapon == Ids.DIMENSIONAL_COLLAPSE:
		var damage := WeaponMath.roll_stability_damage(state, rng)
		state.universe_stability -= damage
		state.add_log("Universe stability decreased by %d" % damage)
	# Rolled before the hit is known, and dropped on a miss.
	var increase := WeaponMath.roll_detection_increase(state, weapon, target, rng)
	Archive.catalogue(state, target)
	if rng.randi_range(Balance.HIT_ROLL_MIN, Balance.HIT_ROLL_MAX) > effectiveness:
		return false

	# Counted first, so that a strike never pays for its own trace.
	var leaves_trace := SectorTraces.counts(state, target)
	var trace_detection := SectorTraces.detection_on_hit(state)
	if target.is_hunter:
		facts.result = Ids.HIT_HUNTER
		_hit_hunter(state)
	elif target.is_civilization:
		facts.result = Ids.HIT_THREAT if target.is_threat else Ids.HIT_HARMLESS
		_hit_civilization(state, weapon, target, rng)
	else:
		facts.result = Ids.HIT_NATURAL
		state.add_log("Action completed. No technosignature confirmed — likely natural source.")
	state.raise_detection(increase)
	if trace_detection > 0:
		_pay_for_traces(state, target.sector(), trace_detection, facts)
	if leaves_trace:
		state.sector_traces.append({"sector": target.sector(), "turn": state.turn})
	return true


## Step 4 of a hit in R17. The amount told is the full one, also if less was added.
static func _pay_for_traces(state: GameState, sector: StringName, amount: int,
		facts: TurnFacts) -> void:
	state.raise_detection(amount)
	state.add_log("Strike traced: sector %s was still warm. Detection +%d." % [sector, amount])
	facts.trace_detection = amount
	facts.trace_sector = sector


## hunters.md R8. Decoys play no part in it.
static func _hit_hunter(state: GameState) -> void:
	state.add_log("HUNTER DESTROYED! You are safe... for now.")
	Hunters.remove(state)


## Case 2 of R9.
static func _hit_civilization(state: GameState, weapon: StringName, target: SignalData,
		rng: RandomNumberGenerator) -> void:
	state.confirmed_strikes += 1
	var salvage: Array = _SALVAGE[weapon]
	var resources := rng.randi_range(salvage[0], salvage[1])
	state.resources += resources
	state.add_log("Salvage from confirmed civilization: +%d resources." % resources)
	if target.is_threat:
		state.threats_remaining -= 1
		state.add_log("Strike confirmed technosignature. %s neutralized a hostile civilization."
				% Ids.WEAPON_MESSAGE_NAMES[weapon])
	else:
		state.add_log("Strike confirmed technosignature, but post-action review suggests limited strategic value.")
		# The last roll of a strike. A suppressed one is not seen, and makes no roll.
		if not Reconnaissance.is_suppressed(state, target) \
				and rng.randf() < Balance.STRIKE_HARMLESS_THREAT_CHANCE:
			state.threats_remaining += 1
			state.add_log("The strike was seen by unknown observers — strategic risk has increased.")
	KnownWorlds.mark_destroyed(state, target)


static func _next_turn_unless_over(state: GameState) -> StringName:
	return Ids.GAME_OVER if Endings.check(state) else Ids.NEXT_TURN


## An anomaly is never affordable, whatever the resources (R7).
static func _can_afford(state: GameState, weapon: StringName, target: SignalData) -> bool:
	return not target.is_event and state.resources >= WeaponMath.cost(state, weapon, target)


## Before the first New Game there is no run either.
static func _no_run(state: GameState) -> bool:
	return state.game_over or state.turn < 1
