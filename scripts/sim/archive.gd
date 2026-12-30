class_name Archive
extends RefCounted
## The archive of signatures, and taking no action (hub/specs/archive.md).
## The archive itself is GameState.archive, a dictionary used as a set.

# Why taking no action is refused (R5). Allowed is &"".
const GAME_OVER := &"GAME_OVER"
const NO_SIGNAL := &"NO_SIGNAL"
const CHOICE_PENDING := &"CHOICE_PENDING"
const ANOMALY_WAITING := &"ANOMALY_WAITING"


static func is_catalogued(state: GameState, target: SignalData) -> bool:
	return state.archive.has(target.signature())


static func catalogue(state: GameState, target: SignalData) -> void:
	state.archive[target.signature()] = true


## The number of different signatures in the archive.
static func catalogued_count(state: GameState) -> int:
	return state.archive.size()


## Why taking no action would be refused now, or &"" if it is allowed.
static func no_action_refusal(state: GameState) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if state.current_signal == null:
		return NO_SIGNAL
	if state.failure_choice_pending:
		return CHOICE_PENDING
	if state.active_event != null:
		return ANOMALY_WAITING
	return &""


## Leaves the signal alone (R6, steps 1 to 6). Returns what comes next, an id from
## Ids.OUTCOMES, and says in the facts what was done. The caller starts the next turn.
static func take_no_action(state: GameState, rng: RandomNumberGenerator,
		facts := TurnFacts.new()) -> StringName:
	if no_action_refusal(state) != &"":
		return Ids.PLAYER_ACTS
	var target: SignalData = state.current_signal
	state.add_log("No action taken.")
	facts.result = Ids.NO_ACTION
	# A returning world is itself the consequence of having been left alone.
	if target.known_world == 0:
		_roll_for_a_threat(state, target, rng)
	else:
		facts.result = Ids.NO_ACTION_RETURNED
		facts.designation = KnownWorlds.world_of(state, target).designation()
	catalogue(state, target)
	KnownWorlds.add_from_scope(state)
	if state.hunter_active:
		state.add_log("You cannot ignore a Hunter! It continues its approach.")
		facts.result = Ids.NO_ACTION_HUNTER
	return Ids.NEXT_TURN


## Steps 3 and 4 of R6. Called before the action adds the signature to the archive. Only a
## threat makes a roll: leaving any other signal alone costs nothing.
static func _roll_for_a_threat(state: GameState, target: SignalData,
		rng: RandomNumberGenerator) -> void:
	if not target.is_threat:
		return
	if rng.randf() < Balance.INACTION_THREAT_CHANCE:
		state.threats_remaining += Balance.INACTION_THREATS_ADDED
		state.add_log("Inaction has allowed a latent threat to escalate!")
	# The second roll, for a threat whose first has failed.
	elif target.is_civilization and not is_catalogued(state, target) \
			and rng.randf() < Balance.SPARE_CIV_THREAT_CHANCE:
		state.threats_remaining += Balance.INACTION_THREATS_ADDED
		state.add_log("An uncatalogued technosignature was left intact — strategic risk increased.")
