class_name InternalSecurity
extends RefCounted
## Internal stability and the five internal security actions
## (hub/specs/internal_security.md).
## Each action has a query that gives the reason it would be refused now, or &""
## if it is allowed. An action returns what comes next, an id from Ids.OUTCOMES;
## the caller starts the next turn.

const ADVANCED_DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const EMERGENCY_TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

# Why an action is refused (R8 to R12). Allowed is &"".
const GAME_OVER := &"GAME_OVER"
const MAXIMUM_LEVEL := &"MAXIMUM_LEVEL"
const ALREADY_ACTIVE := &"ALREADY_ACTIVE"
const NOT_OWNED := &"NOT_OWNED"
const ALREADY_USED := &"ALREADY_USED"
const NO_HUNTER := &"NO_HUNTER"
const NOT_ENOUGH_RESOURCES := &"NOT_ENOUGH_RESOURCES"

# The line logged for each reason, by action. A reason that is missing has none.
const _SCRAMBLER_REFUSAL_LINES := {
	MAXIMUM_LEVEL: "Signal scramblers are at maximum level.",
	NOT_ENOUGH_RESOURCES: "Not enough resources.",
}
const _SECRET_POLICE_REFUSAL_LINES := {
	ALREADY_ACTIVE: "Secret police are already active.",
	NOT_ENOUGH_RESOURCES: "Not enough resources.",
}
const _RETRIEVAL_REFUSAL_LINES := {
	NOT_ENOUGH_RESOURCES: "Not enough resources.",
}
const _DECOY_REFUSAL_LINES := {
	NOT_ENOUGH_RESOURCES: "Not enough resources to build a decoy.",
}
const _TELEPORT_REFUSAL_LINES := {
	ALREADY_USED: "Cannot activate teleport. Check resources or if it has already been used.",
	NOT_ENOUGH_RESOURCES: "Cannot activate teleport. Check resources or if it has already been used.",
}


# --- The stability step ---

## What low stability adds to detection each turn (R5), unrounded.
static func detection_penalty(state: GameState) -> float:
	if state.internal_stability >= Balance.STABILITY_PENALTY_THRESHOLD:
		return 0.0
	# Keep this order: the last bit of the result decides the digit that is shown.
	var penalty := (Balance.STABILITY_PENALTY_THRESHOLD - state.internal_stability) \
			/ Balance.STABILITY_PENALTY_DIVISOR \
			- state.scrambler_level * Balance.SCRAMBLER_PENALTY_REDUCTION
	return maxf(penalty, 0.0)


## The penalty rounded to one decimal, an exact half going to the even tenth, and then
## without a trailing ".0" (R5): 1.9 is "1.9", 1.0 is "1" and 2.05 is "2".
## For 0 and for penalties from 0.05 to 4.0. "%.1f" is not used because it leaves
## the rounding to the platform. Multiplying by 2^57 is exact.
static func penalty_text(penalty: float) -> String:
	var one := 1 << 57
	var scaled := int(penalty * float(one)) * 10
	var tenths := scaled >> 57
	var rest := scaled & (one - 1)
	var half := one >> 1
	if rest > half or (rest == half and tenths % 2 == 1):
		tenths += 1
	@warning_ignore("integer_division")
	var whole := tenths / 10
	return "%d" % whole if tenths % 10 == 0 else "%d.%d" % [whole, tenths % 10]


## The stability step of a turn (R4): the penalty, then the decay (R6),
## which the secret police slow but do not stop.
static func stability_step(state: GameState, rng: RandomNumberGenerator) -> void:
	var penalty := detection_penalty(state)
	if penalty > 0.0:
		state.raise_detection(penalty)
		state.add_log("Low internal stability increased detection level by %s!" % penalty_text(penalty))
	if state.turn < Balance.STABILITY_DECAY_FIRST_TURN:
		return
	# Exactly one roll either way, also at stability 0.
	if state.secret_police_active:
		_lose_stability(state, rng.randi_range(
				Balance.SECRET_POLICE_DECAY_MIN, Balance.SECRET_POLICE_DECAY_MAX))
	else:
		_lose_stability(state, rng.randi_range(Balance.STABILITY_DECAY_MIN, Balance.STABILITY_DECAY_MAX))


# --- Scramblers (R8) ---

static func scrambler_refusal(state: GameState) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if state.scrambler_level >= Balance.MAX_SCRAMBLER_LEVEL:
		return MAXIMUM_LEVEL
	if state.resources < Balance.SCRAMBLER_COST:
		return NOT_ENOUGH_RESOURCES
	return &""


static func upgrade_scramblers(state: GameState) -> StringName:
	if _refused(state, scrambler_refusal(state), _SCRAMBLER_REFUSAL_LINES):
		return Ids.PLAYER_ACTS
	state.resources -= Balance.SCRAMBLER_COST
	state.scrambler_level += 1
	state.add_log("Signal scramblers upgraded.")
	return Ids.PLAYER_ACTS


# --- Secret police (R9) ---

static func secret_police_refusal(state: GameState) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if state.secret_police_active:
		return ALREADY_ACTIVE
	if state.resources < Balance.SECRET_POLICE_COST:
		return NOT_ENOUGH_RESOURCES
	return &""


static func establish_secret_police(state: GameState) -> StringName:
	if _refused(state, secret_police_refusal(state), _SECRET_POLICE_REFUSAL_LINES):
		return Ids.PLAYER_ACTS
	state.resources -= Balance.SECRET_POLICE_COST
	state.secret_police_active = true
	state.internal_stability = mini(
			state.internal_stability + Balance.SECRET_POLICE_STABILITY_BONUS,
			Balance.MAX_INTERNAL_STABILITY)
	state.add_log("Secret police established. Internal stability increased.")
	return Ids.PLAYER_ACTS


# --- Retrieval team (R10) ---

static func retrieval_refusal(state: GameState) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if state.resources < Balance.RETRIEVAL_TEAM_COST:
		return NOT_ENOUGH_RESOURCES
	return &""


static func deploy_retrieval_team(state: GameState, rng: RandomNumberGenerator) -> StringName:
	if _refused(state, retrieval_refusal(state), _RETRIEVAL_REFUSAL_LINES):
		return Ids.PLAYER_ACTS
	state.resources -= Balance.RETRIEVAL_TEAM_COST
	if rng.randf() < Balance.RETRIEVAL_SUCCESS_CHANCE:
		var amount := rng.randi_range(Balance.RETRIEVAL_RESOURCES_MIN, Balance.RETRIEVAL_RESOURCES_MAX)
		state.resources += amount
		state.add_log("Retrieval team recovered materials worth %d resources!" % amount)
	else:
		state.add_log("Retrieval team found nothing of value.")
	return Ids.PLAYER_ACTS


# --- Decoy (R11) ---

static func decoy_refusal(state: GameState) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if not state.owned_upgrades.has(ADVANCED_DECOYS):
		return NOT_OWNED
	if state.resources < Balance.DECOY_COST:
		return NOT_ENOUGH_RESOURCES
	return &""


static func build_decoy(state: GameState) -> StringName:
	if _refused(state, decoy_refusal(state), _DECOY_REFUSAL_LINES):
		return Ids.PLAYER_ACTS
	state.resources -= Balance.DECOY_COST
	state.decoys += 1
	state.add_log("Constructed one high-energy decoy.")
	return Ids.PLAYER_ACTS


# --- Emergency teleport (R12) ---

static func teleport_refusal(state: GameState) -> StringName:
	if _no_run(state):
		return GAME_OVER
	if not state.owned_upgrades.has(EMERGENCY_TELEPORT):
		return NOT_OWNED
	if state.teleport_used:
		return ALREADY_USED
	if not state.hunter_active:
		return NO_HUNTER
	if state.resources < Balance.EMERGENCY_TELEPORT_COST:
		return NOT_ENOUGH_RESOURCES
	return &""


## Steps 1 to 5 of R12. The signal on the scope and a waiting anomaly are left to
## the next turn. A pending failed-strike choice stays pending (R13).
static func emergency_teleport(state: GameState, facts := TurnFacts.new()) -> StringName:
	if _refused(state, teleport_refusal(state), _TELEPORT_REFUSAL_LINES):
		return Ids.PLAYER_ACTS
	state.resources -= Balance.EMERGENCY_TELEPORT_COST
	state.teleport_used = true
	state.hunter_active = false
	state.hunter_signal = null
	state.hunter_turns_remaining = 0
	_lose_stability(state, Balance.EMERGENCY_TELEPORT_STABILITY_COST)
	state.add_log("Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society.")
	facts.result = Ids.TELEPORTED
	return Ids.NEXT_TURN


# --- Shared ---

## Before the first New Game there is no run either.
static func _no_run(state: GameState) -> bool:
	return state.game_over or state.turn < 1


## Whether there is a reason to refuse. Logs its line, if it has one.
static func _refused(state: GameState, reason: StringName, lines: Dictionary) -> bool:
	if lines.has(reason):
		state.add_log(lines[reason])
	return reason != &""


static func _lose_stability(state: GameState, amount: int) -> void:
	state.internal_stability = maxi(state.internal_stability - amount, 0)
