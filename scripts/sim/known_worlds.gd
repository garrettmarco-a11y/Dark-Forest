class_name KnownWorlds
extends RefCounted
## The civilizations the player left alone: adding one, growth, broadcasting, returning
## and what the interface may know of them (hub/specs/known_worlds.md). The list is
## GameState.known_worlds. A returning world is told by the known_world of its signal,
## never by comparing signals. Tests replay the rolls, so their order matters.
##
## The interface may call only readout_values() and panel_entries(). A quiet threat and a
## quiet harmless world must look the same in both.


# --- The list (R2 to R4) ---

## Puts the signal on the scope on the list, if it is a civilization that belongs there.
## Whether it is a threat plays no part. No roll and no log line.
static func add_from_scope(state: GameState) -> void:
	var target: SignalData = state.current_signal
	if not target.is_civilization or target.is_hunter or target.is_event or target.known_world > 0:
		return
	var world := KnownWorld.new()
	world.number = state.known_worlds.size() + 1
	world.signal_data = target.copy()
	world.first_turn = state.turn
	world.last_seen_turn = state.turn
	state.known_worlds.append(world)


## The record of a returning world's signal, or null for any other signal.
static func world_of(state: GameState, target: SignalData) -> KnownWorld:
	return null if target.known_world == 0 else state.known_worlds[target.known_world - 1]


## In the order of the list.
static func living_threats(state: GameState) -> Array[KnownWorld]:
	var result: Array[KnownWorld] = []
	for world: KnownWorld in state.known_worlds:
		if world.is_living_threat():
			result.append(world)
	return result


# --- The turn ---

## Step 2a of the turn (R5, R6): all growth rolls, then the broadcasts. Nothing tells the
## player of the growth.
static func grow_and_broadcast(state: GameState, rng: RandomNumberGenerator) -> void:
	var broadcasting := 0
	for world in living_threats(state):
		if world.stage != Ids.ADVANCED and rng.randf() < Balance.KNOWN_WORLD_GROWTH_CHANCE:
			world.stage = Ids.WORLD_STAGES[Ids.WORLD_STAGES.find(world.stage) + 1]
		if world.stage == Ids.ADVANCED:
			broadcasting += 1
	if broadcasting == 0:
		return
	var amount := broadcasting * Balance.KNOWN_WORLD_SHOUT_DETECTION
	state.raise_detection(amount)
	state.add_log("Known worlds broadcasting: %d. Detection increased by %d." % [broadcasting, amount])


## A living threat may come back to the scope in place of a new signal (R7). Returns
## whether one did. Without a living threat no roll is made.
static func maybe_return(state: GameState, rng: RandomNumberGenerator) -> bool:
	var worlds := living_threats(state)
	if worlds.is_empty() or rng.randf() >= Balance.KNOWN_WORLD_RETURN_CHANCE:
		return false
	var world := worlds[rng.randi_range(0, worlds.size() - 1)]
	world.last_seen_turn = state.turn
	world.seen_stage = world.stage
	state.current_signal = Signals.generate_returning(world, rng)
	state.add_log("Known world %s has returned to the scope." % world.designation())
	return true


# --- A strike (R9, R10) ---

## What the usual cost of a strike on the target is multiplied by.
static func strike_cost_multiplier(state: GameState, target: SignalData) -> float:
	var world := world_of(state, target)
	if world == null or world.stage == Ids.EMERGING:
		return 1.0
	return Balance.KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER


## Marks the world of a signal that a strike has hit. Does nothing for a new signal.
static func mark_destroyed(state: GameState, target: SignalData) -> void:
	var world := world_of(state, target)
	if world != null:
		world.destroyed_turn = state.turn


# --- What the interface gets (R13) ---

## What the readout adds for a returning world. Empty for anything else on the scope.
static func readout_values(state: GameState) -> Dictionary:
	if state.current_signal == null:
		return {}
	var world := world_of(state, state.current_signal)
	if world == null:
		return {}
	return {
		"designation": world.designation(),
		"first_turn": world.first_turn,
		"stage_name": Ids.WORLD_STAGE_NAMES[world.stage],
	}


## One entry for each world, in the order of the list. "status" is an id from
## Ids.WORLD_STATUSES. "stage_name" is the stage when last seen, and only for RETURNED:
## a stage for a quiet world would tell the threats from the others.
static func panel_entries(state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for world: KnownWorld in state.known_worlds:
		var status := Ids.QUIET
		var status_turn := world.last_seen_turn
		var stage_name := ""
		if world.destroyed_turn > 0:
			status = Ids.DESTROYED
			status_turn = world.destroyed_turn
		elif world.last_seen_turn > world.first_turn:
			status = Ids.RETURNED
			stage_name = Ids.WORLD_STAGE_NAMES[world.seen_stage]
		result.append({
			"designation": world.designation(),
			"first_turn": world.first_turn,
			"status": status,
			"status_turn": status_turn,
			"stage_name": stage_name,
		})
	return result
