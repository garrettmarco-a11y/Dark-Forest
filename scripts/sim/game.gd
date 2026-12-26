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


## Starts no run: until new_game() the turn is 0 and every action is refused.
func _init(generator: RandomNumberGenerator) -> void:
	rng = generator


func new_game() -> void:
	Turn.new_game(state, rng)


# --- The signal on the scope ---

func take_no_action() -> StringName:
	return _finish(Archive.take_no_action(state, rng))


## Any of the four weapons.
func use_weapon(weapon: StringName) -> StringName:
	if Reconnaissance.WEAPONS.has(weapon):
		return _finish(Reconnaissance.use(state, weapon, rng))
	return _finish(Strikes.strike(state, weapon, rng))


## An id from Ids.FAILURE_CHOICES.
func choose_after_failure(choice: StringName) -> StringName:
	return _finish(Strikes.choose_after_failure(state, choice, rng))


## An id from Ids.ANOMALY_CHOICES.
func choose_anomaly(choice: StringName) -> StringName:
	return _finish(Anomalies.choose(state, choice, rng))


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
	return _finish(InternalSecurity.emergency_teleport(state))


## Starts the next turn if the outcome asks for it, and passes the outcome on.
func _finish(outcome: StringName) -> StringName:
	Turn.after_action(state, outcome, rng)
	return outcome
