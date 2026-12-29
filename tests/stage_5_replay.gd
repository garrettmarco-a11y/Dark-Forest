extends RefCounted
## Plays the six games of the Stage 5 replay and returns them as the lines of
## tests/fixtures/stage_5_replay.jsonl (hub/specs/turn_and_endings.md R9, "The Stage 5
## replay"). record_stage_5_replay.gd and test_stage_5_replay.gd both use it.
##
## It must run with the rules of commit c6e3af9 as well as with the present ones, so it
## names no class and no field that only one of them has, except as text.

const SEEDS: Array[int] = [2, 3, 5, 11, 12, 24]

## Not recorded, wherever they stand in the state. The first two are new in Stage 6, the
## third in Stage 7, and the log is recorded on its own. If a later stage adds a field, its name goes here.
## Nothing else may be left out.
const LEFT_OUT: Array[String] = ["known_worlds", "known_world", "struck_worlds", "log_entries"]

## The actions, as they are recorded.
const NEW_GAME := "NEW_GAME"
const NO_ACTION := "NO_ACTION"
const RELATIVISTIC_STRIKE := "RELATIVISTIC_STRIKE"
const EMERGENCY_COLLAPSE := "EMERGENCY_COLLAPSE"
const WAIT_IT_OUT := "WAIT_IT_OUT"
const INVESTIGATE := "INVESTIGATE"
const IGNORE := "IGNORE"

## Only so that a fault in the rules cannot make a game endless. The longest has 33.
const TURN_LIMIT := 100

## Why play() stopped early, with the seed and the turn, or "".
var problem := ""


## Plays all games. Returns one line for each record, without its line feed. Calls
## after_record, if given, with the state after each record. Stops at the first record
## that shows a fault, and says in problem what it was.
func play(after_record := Callable()) -> PackedStringArray:
	problem = ""
	var lines := PackedStringArray()
	for seed_value in SEEDS:
		_play_game(seed_value, lines, after_record)
		if problem != "":
			break
	return lines


func _play_game(seed_value: int, lines: PackedStringArray, after_record: Callable) -> void:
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
		if after_record.is_valid():
			after_record.call(state)
		if problem != "" or state.game_over:
			return

		var turn := state.turn
		var target: SignalData = state.current_signal
		var strikes_before := state.confirmed_strikes
		action = choose_action(state)
		# The record of a faulty action is still made, so that a comparison can show it.
		if not _act(state, action, rng):
			problem = "seed %d, turn %d: the game refused %s" % [seed_value, turn, action]
		elif is_spared(target, action, state.confirmed_strikes > strikes_before):
			problem = "seed %d, turn %d: %s spared a civilization" % [seed_value, turn, action]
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


## Whether the action left a civilization alone. A strike that misses does not: the choice
## after it decides. A Hunter is never spared.
static func is_spared(target: SignalData, action: String, was_hit: bool) -> bool:
	if not target.is_civilization or target.is_hunter:
		return false
	return action in [NO_ACTION, WAIT_IT_OUT] or (action == EMERGENCY_COLLAPSE and not was_hit)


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
