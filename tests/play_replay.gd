extends RefCounted
## Plays six games by a fixed policy and returns them as the lines of
## tests/fixtures/play_replay.jsonl (hub/specs/turn_and_endings.md R9, "The replay").
## They guard that a later stage does not change play by accident.
## record_play_replay.gd and test_play_replay.gd both use it.

## Together these games hold everything that R9 lists under "What the recording must hold".
const SEEDS: Array[int] = [30, 43, 108, 1457, 2261, 4494]

## Not recorded, wherever they stand in the state: the log is recorded on its own. Nothing
## else may be left out, unless R9 says so first.
const LEFT_OUT: Array[String] = ["log_entries"]

## The actions, as they are recorded.
const NEW_GAME := "NEW_GAME"
const NO_ACTION := "NO_ACTION"
const RELATIVISTIC_STRIKE := "RELATIVISTIC_STRIKE"
const EMERGENCY_COLLAPSE := "EMERGENCY_COLLAPSE"
const WAIT_IT_OUT := "WAIT_IT_OUT"
const INVESTIGATE := "INVESTIGATE"
const IGNORE := "IGNORE"

## Only so that a fault in the rules cannot make a game endless.
const TURN_LIMIT := 100

## Why play() stopped early, with the seed and the turn, or "".
var problem := ""


## Plays all games. Returns one line for each record, without its line feed. Stops at the
## first record that shows a fault, and says in problem what it was.
func play() -> PackedStringArray:
	problem = ""
	var lines := PackedStringArray()
	for seed_value in SEEDS:
		_play_game(seed_value, lines)
		if problem != "":
			break
	return lines


func _play_game(seed_value: int, lines: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var state := GameState.new()
	Turn.new_game(state, rng)
	var action := NEW_GAME
	var logged := 0
	while true:
		lines.append(_line({
			"seed": seed_value,
			"action": action,
			"rng_state": str(rng.state),
			"state": state.snapshot(),
			"log": state.log_entries.slice(logged),
		}))
		logged = state.log_entries.size()
		if problem != "" or state.game_over:
			return

		var turn := state.turn
		action = choose_action(state)
		# The record of a faulty action is still made, so that a comparison can show it.
		if not _act(state, action, rng):
			problem = "seed %d, turn %d: the game refused %s" % [seed_value, turn, action]
		elif state.turn > TURN_LIMIT:
			problem = "seed %d, turn %d: the game does not end" % [seed_value, state.turn]


# --- The policy ---

## What the policy does now. It reads the hidden truth and uses no chance.
static func choose_action(state: GameState) -> String:
	var target: SignalData = state.current_signal
	if state.failure_choice_pending:
		if state.resources >= WeaponMath.cost(state, Ids.DIMENSIONAL_COLLAPSE, target):
			return EMERGENCY_COLLAPSE
		return WAIT_IT_OUT
	if state.active_event != null:
		return INVESTIGATE if state.active_event.anomaly_type == Ids.GHOST_SIGNAL else IGNORE
	if (target.is_civilization or target.is_hunter) \
			and state.resources >= WeaponMath.cost(state, Ids.RELATIVISTIC_STRIKE, target):
		return RELATIVISTIC_STRIKE
	return NO_ACTION


## Carries out the action, and starts the next turn if the outcome asks for it. Returns
## whether the game accepted it.
func _act(state: GameState, action: String, rng: RandomNumberGenerator) -> bool:
	var outcome: StringName
	match action:
		EMERGENCY_COLLAPSE:
			outcome = Strikes.choose_after_failure(state, Ids.EMERGENCY_COLLAPSE, rng)
		WAIT_IT_OUT:
			outcome = Strikes.choose_after_failure(state, Ids.WAIT_IT_OUT, rng)
		INVESTIGATE:
			outcome = Anomalies.choose(state, Ids.INVESTIGATE, rng)
		IGNORE:
			outcome = Anomalies.choose(state, Ids.IGNORE, rng)
		RELATIVISTIC_STRIKE:
			outcome = Strikes.strike(state, Ids.RELATIVISTIC_STRIKE, rng)
		_:
			outcome = Archive.take_no_action(state, rng)
	Turn.after_action(state, outcome, rng)
	# Only a strike may leave a choice pending. After any other action it is a refusal.
	return outcome != Ids.PLAYER_ACTS \
			and (outcome != Ids.CHOICE_PENDING or action == RELATIVISTIC_STRIKE)


# --- The format ---

static func _line(record: Dictionary) -> String:
	return JSON.stringify(plain(record), "", true)


## The value in the form in which it is recorded, without the fields left out.
static func plain(value: Variant) -> Variant:
	if value is Dictionary:
		var dictionary := {}
		for key in value:
			var name := "/".join(PackedStringArray(key)) if key is Array else str(key)
			if name not in LEFT_OUT:
				dictionary[name] = plain(value[key])
		return dictionary
	if value is Array:
		var array := []
		for item in value:
			array.append(plain(item))
		return array
	if value is float:
		return "%.6f" % value
	if value is StringName:
		return String(value)
	return value
