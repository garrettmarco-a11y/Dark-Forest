class_name KnownWorlds
extends RefCounted
## The civilizations the player left alone: adding one, growth, broadcasting, returning
## and what the interface may know of them (hub/specs/known_worlds.md). The list is
## GameState.known_worlds. A world struck on first contact is no known world and goes to
## GameState.struck_worlds instead. A returning world is told by the known_world of its signal,
## never by comparing signals. Tests replay the rolls, so their order matters.
##
## The interface may call only readout_values() and panel_entries(). A quiet threat and a
## quiet harmless world must look the same in both.


# --- The list (R2 to R4) ---

## The player leaves the signal on the scope alone. A civilization that belongs on the list
## is put there, whether or not it is a threat. Of a returning world only the distance as
## read is set again. No roll and no log line.
static func add_from_scope(state: GameState) -> void:
	var target: SignalData = state.current_signal
	var known := world_of(state, target)
	if known != null:
		known.read_distance = read_distance(state)
		return
	if not target.is_civilization or target.is_hunter or target.is_event:
		return
	var world := KnownWorld.new()
	world.number = state.known_worlds.size() + 1
	world.signal_data = target.copy()
	world.first_turn = state.turn
	world.last_seen_turn = state.turn
	world.read_distance = read_distance(state)
	state.known_worlds.append(world)


## The distance of the signal on the scope as the player reads it (R15): the true one if a
## Stealth Probe or the analyzer has verified the range on this visit, otherwise the
## measured one, at least 1. There must be a signal.
static func read_distance(state: GameState) -> int:
	var target: SignalData = state.current_signal
	if state.analyzer_verified or state.recon_states[Ids.STEALTH_PROBE] == Ids.SUCCEEDED:
		return target.distance
	return maxi(target.distance + target.range_error, 1)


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


## How many known worlds broadcast: the living threats that are advanced. No stage changes
## after step 2a of the turn, so until the next turn this is the count of its log line.
static func broadcasting_count(state: GameState) -> int:
	var result := 0
	for world in living_threats(state):
		if world.stage == Ids.ADVANCED:
			result += 1
	return result


# --- The turn ---

## Step 2a of the turn (R5, R6): all growth rolls, then the broadcasts. Nothing tells the
## player of the growth.
static func grow_and_broadcast(state: GameState, rng: RandomNumberGenerator) -> void:
	for world in living_threats(state):
		if world.stage != Ids.ADVANCED and rng.randf() < Balance.KNOWN_WORLD_GROWTH_CHANCE:
			world.stage = Ids.WORLD_STAGES[Ids.WORLD_STAGES.find(world.stage) + 1]
	var broadcasting := broadcasting_count(state)
	if broadcasting == 0:
		return
	var amount := broadcasting * Balance.KNOWN_WORLD_SHOUT_DETECTION
	state.raise_detection(amount)
	state.add_log("Known worlds broadcasting: %d. Detection increased by %d." % [broadcasting, amount])


## A known world may come back to the scope in place of a new signal (R7). Returns
## whether one did. The worlds that are due go first; only if there is none may an
## advanced one return. One roll at most, and none if no world can return.
static func maybe_return(state: GameState, rng: RandomNumberGenerator) -> bool:
	var living := living_threats(state)
	var worlds := living.filter(func(world: KnownWorld) -> bool: return world.is_due())
	var chance := Balance.KNOWN_WORLD_RETURN_CHANCE
	if worlds.is_empty():
		worlds = living.filter(func(world: KnownWorld) -> bool: return world.stage == Ids.ADVANCED)
		chance = Balance.KNOWN_WORLD_ADVANCED_RETURN_CHANCE
	if worlds.is_empty() or rng.randf() >= chance:
		return false
	var world: KnownWorld = worlds[rng.randi_range(0, worlds.size() - 1)]
	world.last_seen_turn = state.turn
	world.seen_stage = world.stage
	state.current_signal = Signals.generate_returning(world, rng)
	world.read_distance = read_distance(state)
	state.add_log("Known world %s has returned to the scope." % world.designation())
	return true


# --- A strike (R9, R10) ---

## What the usual cost of a strike on the target is multiplied by.
static func strike_cost_multiplier(state: GameState, target: SignalData) -> float:
	var world := world_of(state, target)
	if world == null or world.stage == Ids.EMERGING:
		return 1.0
	return Balance.KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER


## Records that a strike has hit the civilization on the scope, which is no Hunter. A known
## world is marked. Any other gets an entry in struck_worlds (R16). No roll and no log line.
static func mark_destroyed(state: GameState, target: SignalData) -> void:
	var world := world_of(state, target)
	if world == null:
		state.struck_worlds.append({
			"bearing": target.bearing(),
			"distance": read_distance(state),
			"turn": state.turn,
		})
		return
	world.destroyed_turn = state.turn
	world.read_distance = read_distance(state)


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


## One entry for each world, the most recent change first: by "status_turn" from high to
## low, and for equal turns the higher number first. Growth is no change here, and nothing
## may show it. "status" is an id from Ids.WORLD_STATUSES. "stage_name" is the stage when
## last seen, and only for RETURNED: a stage for a quiet world would tell the threats from
## the others.
static func panel_entries(state: GameState) -> Array[Dictionary]:
	var worlds := state.known_worlds.duplicate()
	worlds.sort_custom(func(a: KnownWorld, b: KnownWorld) -> bool:
		var turns := [_status_turn(a), _status_turn(b)]
		return turns[0] > turns[1] or (turns[0] == turns[1] and a.number > b.number))
	var result: Array[Dictionary] = []
	for world: KnownWorld in worlds:
		var status := Ids.QUIET
		var stage_name := ""
		if world.destroyed_turn > 0:
			status = Ids.DESTROYED
		elif world.last_seen_turn > world.first_turn:
			status = Ids.RETURNED
			stage_name = Ids.WORLD_STAGE_NAMES[world.seen_stage]
		result.append({
			"designation": world.designation(),
			"first_turn": world.first_turn,
			"status": status,
			"status_turn": _status_turn(world),
			"stage_name": stage_name,
		})
	return result


## The turn of the last change the player knows of.
static func _status_turn(world: KnownWorld) -> int:
	return world.destroyed_turn if world.destroyed_turn > 0 else world.last_seen_turn
