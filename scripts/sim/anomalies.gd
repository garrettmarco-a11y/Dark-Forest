class_name Anomalies
extends RefCounted
## The ghost signal, the spy probe and the tomb world: creating one, its readout
## and its choices (hub/specs/anomalies.md). An anomaly waits for a choice exactly
## when GameState.active_event is not null. Whether a turn brings one is decided by
## the turn order. Tests replay the rolls, so their order matters.

# Why a choice is refused (R7). Allowed is &"".
const GAME_OVER := &"GAME_OVER"
const NO_ANOMALY := &"NO_ANOMALY"
const CHOICE_PENDING := &"CHOICE_PENDING"
const NOT_OFFERED := &"NOT_OFFERED"

## The project the ghost signal reveals, as [group_id, upgrade_id].
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]


## The type of a new anomaly, by weight (R3). One roll.
static func roll_type(rng: RandomNumberGenerator) -> StringName:
	# In the order of Ids.ANOMALY_TYPES.
	var weights := PackedFloat32Array([
		Balance.GHOST_SIGNAL_WEIGHT, Balance.SPY_PROBE_WEIGHT, Balance.TOMB_WORLD_CHANCE,
	])
	return Ids.ANOMALY_TYPES[rng.rand_weighted(weights)]


## A new anomaly of the type (R4). One roll for the distance, none for a tomb world.
static func create(type: StringName, rng: RandomNumberGenerator) -> SignalData:
	var result := SignalData.new()
	result.is_event = true
	result.is_powerful = true
	result.anomaly_type = type
	match type:
		Ids.GHOST_SIGNAL:
			result.phase = Ids.ANOMALOUS
			result.source = Ids.EMPTY_SPACE
			result.signal_type = Ids.REPEATING_ECHO
			result.distance = rng.randi_range(
					Balance.GHOST_SIGNAL_DISTANCE_MIN, Balance.GHOST_SIGNAL_DISTANCE_MAX)
		Ids.SPY_PROBE:
			result.phase = Ids.NEUTRAL
			result.source = Ids.NEAR_SYSTEM
			result.signal_type = Ids.SIMPLE
			result.distance = rng.randi_range(
					Balance.SPY_PROBE_DISTANCE_MIN, Balance.SPY_PROBE_DISTANCE_MAX)
		Ids.TOMB_WORLD:
			result.phase = Ids.ANOMALOUS
			result.source = Ids.SUBSPACE_ANOMALY
			result.signal_type = Ids.NATURAL
			result.distance = Balance.TOMB_WORLD_DISTANCE
	return result


## Puts the anomaly on the scope, waiting for a choice, and logs its arrival (R5).
static func arrive(state: GameState, anomaly: SignalData) -> void:
	state.current_signal = anomaly
	state.active_event = anomaly
	state.add_log("Anomalous signal detected: %s" % Ids.ANOMALY_NAMES[anomaly.anomaly_type])


## The "source", "type" and "paragraph" texts for the anomaly's type and stage (R5).
static func readout(anomaly: SignalData) -> Dictionary:
	return Ids.ANOMALY_READOUTS[anomaly.anomaly_type][anomaly.stage].duplicate()


## The choices the player has now, in the order shown (R6). Empty if there are none.
static func offered_choices(state: GameState) -> Array:
	if _refusal_of_any(state) != &"":
		return []
	return Ids.CHOICES_BY_ANOMALY[state.active_event.anomaly_type].duplicate()


## Why the choice would be refused now, or &"" if it is allowed (R7).
static func choice_refusal(state: GameState, choice: StringName) -> StringName:
	var reason := _refusal_of_any(state)
	if reason != &"":
		return reason
	return &"" if choice in offered_choices(state) else NOT_OFFERED


## Carries out a choice (R8 to R10). Returns what comes next, an id from
## Ids.OUTCOMES, and says in the facts what was done, unless it ended the game. The
## caller starts the next turn.
static func choose(state: GameState, choice: StringName, rng: RandomNumberGenerator,
		facts := TurnFacts.new()) -> StringName:
	if choice_refusal(state, choice) != &"":
		return Ids.PLAYER_ACTS
	var anomaly: SignalData = state.active_event
	state.active_event = null
	match anomaly.anomaly_type:
		Ids.GHOST_SIGNAL:
			_choose_ghost_signal(state, anomaly, choice, rng, facts)
		Ids.SPY_PROBE:
			_choose_spy_probe(state, choice, rng, facts)
		Ids.TOMB_WORLD:
			_choose_tomb_world(state, choice, rng, facts)
	return Ids.GAME_OVER if state.game_over else Ids.NEXT_TURN


## Why every choice would be refused now, or &"".
static func _refusal_of_any(state: GameState) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if state.active_event == null:
		return NO_ANOMALY
	if state.failure_choice_pending:
		return CHOICE_PENDING
	return &""


## R8.
static func _choose_ghost_signal(state: GameState, anomaly: SignalData, choice: StringName,
		rng: RandomNumberGenerator, facts: TurnFacts) -> void:
	match choice:
		Ids.INVESTIGATE:
			anomaly.stage = 1
			var gain := rng.randi_range(
					Balance.GHOST_SIGNAL_RESOURCES_MIN, Balance.GHOST_SIGNAL_RESOURCES_MAX)
			state.resources += gain
			state.add_log("Probe reveals a destroyed system. Recovered %d resources from debris." % gain)
			state.add_log("The ghost signal's data is available under Special Projects in Research.")
			state.revealed_upgrades[GHOST_PROJECT] = true
			facts.result = Ids.GHOST_INVESTIGATED
		Ids.IGNORE:
			state.add_log("The anomalous signal is dismissed as a natural phenomenon.")
			facts.result = Ids.GHOST_IGNORED


## R9. Only the crisis makes the ending check.
static func _choose_spy_probe(state: GameState, choice: StringName,
		rng: RandomNumberGenerator, facts: TurnFacts) -> void:
	match choice:
		Ids.ATTACK:
			state.add_log("You destroy the probe. The energy signature will increase your detection level.")
			state.raise_detection(Balance.SPY_PROBE_ATTACK_DETECTION)
			facts.result = Ids.PROBE_ATTACKED
		Ids.IGNORE:
			state.add_log("You choose to ignore the probe, hoping it is friendly... or blind.")
			if rng.randf() < Balance.SPY_PROBE_CRISIS_CHANCE:
				state.add_log("CRISIS! The probe broadcasts your location!")
				state.detection = Balance.MAX_DETECTION_LEVEL
				Endings.check(state)
			else:
				state.add_log("It seems nothing has come of it.")
				facts.result = Ids.PROBE_IGNORED
		Ids.CONTACT:
			state.add_log("You send a simple, peaceful message to the probe...")
			# Rolled first, so that a damaged universe does not skip the roll.
			var received := rng.randf() >= Balance.SPY_PROBE_CONTACT_FAILURE_CHANCE
			if received and state.universe_stability >= Balance.FIRST_CONTACT_UNIVERSE_STABILITY:
				Endings.finish(state, Ids.FIRST_CONTACT)
			else:
				state.add_log("The probe immediately accelerates and vanishes. Your message was not received... or was ignored.")
				facts.result = Ids.PROBE_CONTACTED


## R10.
static func _choose_tomb_world(state: GameState, choice: StringName,
		rng: RandomNumberGenerator, facts: TurnFacts) -> void:
	match choice:
		Ids.DESTROY:
			state.add_log("You destroy the tomb world. The resulting subspace shockwave is... concerning.")
			facts.result = Ids.TOMB_DESTROYED
			if rng.randf() < Balance.TOMB_WORLD_DISASTER_CHANCE:
				state.add_log("DISASTER! A chain reaction has destabilized your home system!")
				facts.result = Ids.TOMB_DISASTER
				state.internal_stability = maxi(
						0, state.internal_stability - Balance.TOMB_WORLD_DISASTER_STABILITY_LOSS)
		Ids.IGNORE:
			state.add_log("You leave the tomb world undisturbed.")
			facts.result = Ids.TOMB_IGNORED
		Ids.INVESTIGATE:
			Endings.finish(state, Ids.NEW_PATH)
