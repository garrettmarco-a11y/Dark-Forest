class_name Game
extends RefCounted
## A run, its generator and every action the player has (hub/specs/main_screen.md R1,
## turn_and_endings.md R3 and R5). Each action is carried out by the class that owns
## its rule and returns what came of it, an id from Ids.OUTCOMES. When it returns, the
## next turn has started if the action ended this one.
## Nothing is decided here. A refused action is refused, and logged, by its rule.

## Every roll of the run, but for the analyzer's spectrum. Never seeded here: that is up
## to whoever made it.
var rng: RandomNumberGenerator
## The same object for as long as the game exists, also after New Game.
var state := GameState.new()
## What the last call did, if it ended the turn and the player has the next one
## (turn_report.md R1 and R3). null after every other call.
var turn_facts: TurnFacts = null

# The figures when the player got this turn.
var _resources_at_start := 0.0
var _detection_at_start := 0.0
var _threats_at_start := 0


## Starts no run: until new_game() the turn is 0 and every action is refused.
func _init(generator: RandomNumberGenerator) -> void:
	rng = generator
	mark_turn_start()


func new_game() -> void:
	Turn.new_game(state, rng)
	mark_turn_start()


## Takes the figures the next finished turn is compared with. Every turn that starts here
## is marked; call this only after changing the state by hand.
func mark_turn_start() -> void:
	turn_facts = null
	_resources_at_start = state.resources
	_detection_at_start = state.detection
	_threats_at_start = state.threats_remaining


# --- The signal on the scope ---

func take_no_action() -> StringName:
	var facts := _facts_before()
	return _finish(Archive.take_no_action(state, rng, facts), facts)


## Any of the four weapons.
func use_weapon(weapon: StringName) -> StringName:
	if Reconnaissance.WEAPONS.has(weapon):
		return _finish(Reconnaissance.use(state, weapon, rng))
	var facts := _facts_before()
	return _finish(Strikes.strike(state, weapon, rng, facts), facts)


## An id from Ids.FAILURE_CHOICES.
func choose_after_failure(choice: StringName) -> StringName:
	var facts := _facts_before()
	return _finish(Strikes.choose_after_failure(state, choice, rng, facts), facts)


## An id from Ids.ANOMALY_CHOICES.
func choose_anomaly(choice: StringName) -> StringName:
	var facts := _facts_before()
	return _finish(Anomalies.choose(state, choice, rng, facts), facts)


## An id from Analyzer.ANSWER_LABELS.
func submit_analyzer_answer(answer: StringName) -> StringName:
	return _finish(Analyzer.submit_answer(state, answer))


# --- Research; an upgrade is [group_id, upgrade_id] ---

func queue_research(upgrade: Array) -> StringName:
	return _finish(Research.queue_research(state, upgrade))


# --- Internal security ---

func upgrade_scramblers() -> StringName:
	return _finish(InternalSecurity.upgrade_scramblers(state))


func establish_secret_police() -> StringName:
	return _finish(InternalSecurity.establish_secret_police(state))


func deploy_retrieval_team() -> StringName:
	return _finish(InternalSecurity.deploy_retrieval_team(state, rng))


func build_decoy() -> StringName:
	return _finish(InternalSecurity.build_decoy(state))


func emergency_teleport() -> StringName:
	var facts := _facts_before()
	return _finish(InternalSecurity.emergency_teleport(state, facts), facts)


# --- After every action ---

## The facts for an action that may end the turn. Made before it, as it clears the weapon
## that missed.
func _facts_before() -> TurnFacts:
	var facts := TurnFacts.new()
	facts.missed_weapon = state.failed_weapon
	facts.resources_before = _resources_at_start
	facts.detection_before = _detection_at_start
	facts.threats_before = _threats_at_start
	return facts


## Starts the next turn if the outcome asks for it, and passes the outcome on. An action
## that never ends the turn has no facts to give.
func _finish(outcome: StringName, facts: TurnFacts = null) -> StringName:
	turn_facts = null
	Turn.after_action(state, outcome, rng)
	if outcome != Ids.NEXT_TURN:
		return outcome
	mark_turn_start()
	if not state.game_over:
		facts.resources_after = state.resources
		facts.detection_after = state.detection
		facts.threats_after = state.threats_remaining
		facts.broadcasting = KnownWorlds.broadcasting_count(state)
		turn_facts = facts
	return outcome
