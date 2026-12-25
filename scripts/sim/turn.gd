class_name Turn
extends RefCounted
## New Game and the turn, in order (hub/specs/turn_and_endings.md R3 to R5).
## Each step belongs to the class that owns its rule; only the order, the income and
## the choice of what comes on the scope are decided here. Tests replay the rolls,
## so the order matters.


## Starts a new run, whatever the state was, and its first turn (R3). The generator
## is not seeded, so two runs in a row differ.
static func new_game(state: GameState, rng: RandomNumberGenerator) -> void:
	state.reset()
	start(state, rng)


## Starts the next turn if that is what the outcome of an action, an id from
## Ids.OUTCOMES, asks for (R5).
static func after_action(state: GameState, outcome: StringName, rng: RandomNumberGenerator) -> void:
	if outcome == Ids.NEXT_TURN:
		start(state, rng)


## One whole turn, up to where the player acts or the game is over (R4). Does nothing
## if the game is already over. A pending failed-strike choice stays pending.
static func start(state: GameState, rng: RandomNumberGenerator) -> void:
	if state.game_over:
		return
	state.turn += 1
	state.active_event = null
	state.recon_states = {Ids.STEALTH_PROBE: Ids.UNUSED, Ids.QUANTUM_SPY: Ids.UNUSED}
	_choose_signal(state, rng)
	state.current_estimate = Signals.estimate(state.current_signal, rng)
	_add_income(state)
	Research.advance(state)
	Hunters.run_out_of_time(state)
	Hunters.maybe_arrive(state, rng)
	InternalSecurity.stability_step(state, rng)
	Endings.check(state)


## Step 3: the active Hunter, or else an anomaly by chance, or else an ordinary signal.
static func _choose_signal(state: GameState, rng: RandomNumberGenerator) -> void:
	if state.hunter_active:
		Hunters.continue_tracking(state)
	elif rng.randf() < Balance.SPECIAL_EVENT_CHANCE:
		Anomalies.arrive(state, Anomalies.create(Anomalies.roll_type(rng), rng))
	else:
		state.current_signal = Signals.generate(rng)


## Steps 5 and 6. The income comes every turn, its message only on some.
static func _add_income(state: GameState) -> void:
	state.resources += Balance.RESOURCES_PER_TURN
	state.research_points += Balance.RESEARCH_POINTS_PER_TURN
	state.upgrade_points += Balance.UPGRADE_POINTS_PER_TURN
	if state.turn <= Balance.INCOME_MESSAGE_FIRST_TURNS \
			or state.turn % Balance.INCOME_MESSAGE_INTERVAL == 0:
		state.add_log("Income: +%.1f res, +%.1f RP, +%.1f UP." % [
			Balance.RESOURCES_PER_TURN, Balance.RESEARCH_POINTS_PER_TURN,
			Balance.UPGRADE_POINTS_PER_TURN,
		])
