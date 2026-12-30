extends RefCounted
## What the tests of known worlds share: the start, the signals and the draws of
## hub/specs/known_worlds.md, "How to test". Holds no tests; the files that do extend it.
## K-numbers are that spec's. Expected numbers and texts are literals copied from it.

const Helpers := preload("res://tests/helpers.gd")

const STAGES := [&"EMERGING", &"DEVELOPING", &"ADVANCED"]
const STAGE_NAMES := {
	&"EMERGING": "emerging", &"DEVELOPING": "developing", &"ADVANCED": "advanced",
}
const RELATIVISTIC := &"RELATIVISTIC_STRIKE"
const DIMENSIONAL := &"DIMENSIONAL_COLLAPSE"
const EMERGENCY := &"EMERGENCY_COLLAPSE"
const WAIT := &"WAIT_IT_OUT"
const TECHNOLOGICALLY_ADVANCED := &"TECHNOLOGICALLY_ADVANCED"

const NO_ACTION := "No action taken."
const ESCALATED := "Inaction has allowed a latent threat to escalate!"
const LEFT_INTACT := "An uncatalogued technosignature was left intact — strategic risk increased."
const WARNING := "WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns."
const BROADCAST := "Known worlds broadcasting: %d. Detection increased by %d."
const RETURNED := "Known world %s has returned to the scope."

const GROW := {"randf": [0.0, 0.10]}
const STAY := {"randf": [0.10, 0.20]}
const EVENT := {"randf": [0.0, 0.12]}
const PLAIN := {"randf": [0.12, 1.0]}
## A world is due: one returns, or none does.
const BACK := {"randf": [0.20, 0.50]}
const AWAY := {"randf": [0.50, 1.0]}
## None is due but one is advanced: it returns, or none does.
const AGAIN := {"randf": [0.10, 0.20]}
const REST := {"randf": [0.20, 0.50]}
const ANY_DAMAGE := {"randi": [5, 15], "in": [5, 15]}
## Makes the first roll of taking no action succeed, and the second as well.
const ESCALATE := [{"randf": [0.0, 0.35]}, {"randf": [0.0, 0.35]}]

## Seeds from 1 up to this one are tried when an outcome is found by result.
const SEED_LIMIT := 100000


func _pick(index: int, count: int) -> Dictionary:
	return {"randi": [0, count - 1], "in": [index, index]}


func _hit_roll(low: int, high: int) -> Dictionary:
	return {"randi": [1, 100], "in": [low, high]}


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


# --- The signals and the start ---

## T, the threat.
func _threat(powerful := false, traits := []) -> SignalData:
	var target := SignalData.new()
	target.phase = &"BLUE_SHIFT"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.distance = 50
	target.threat_level = 50
	target.range_error = 3
	target.confidence = &"HIGH"
	target.is_civilization = true
	target.is_threat = true
	target.is_powerful = powerful
	target.traits.assign(traits)
	return target


## H, the harmless civilization.
func _harmless() -> SignalData:
	var target := _threat()
	target.phase = &"RED_SHIFT"
	target.distance = 80
	target.is_threat = false
	return target


## N, the natural source.
func _natural() -> SignalData:
	var target := _threat()
	target.source = &"GAS_GIANT"
	target.is_civilization = false
	target.is_threat = false
	return target


func _hunter() -> SignalData:
	var target := _threat()
	target.is_hunter = true
	return target


func _anomaly() -> SignalData:
	return Anomalies.create(&"SPY_PROBE", _rng(1))


## The start of each test, on turn 12, with this on the scope. A Hunter is active with 5
## turns left, an anomaly waits for its choice.
func _state(target: SignalData = null) -> GameState:
	var state := GameState.new()
	state.turn = 12
	state.threats_remaining = 10
	state.internal_stability = 100
	state.secret_police_active = true
	state.current_signal = target
	if target != null and target.is_hunter:
		state.hunter_active = true
		state.hunter_signal = target
		state.hunter_turns_remaining = 5
	if target != null and target.is_event:
		state.active_event = target
	return state


## The same with a missed strike behind it.
func _pending(target: SignalData) -> GameState:
	var state := _state(target)
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	return state


## Adds the signal to the list on the turn given and then sets the stage. The turn and
## what is on the scope stay as they were. A developing or advanced threat is then due.
func _add(state: GameState, target: SignalData, stage := &"EMERGING", turn := 5) -> KnownWorld:
	var before := [state.turn, state.current_signal]
	state.turn = turn
	state.current_signal = target
	KnownWorlds.add_from_scope(state)
	state.turn = before[0]
	state.current_signal = before[1]
	var world: KnownWorld = state.known_worlds.back()
	world.stage = stage
	return world


## The same for a world "seen" at its stage, so that it is not due.
func _add_seen(state: GameState, stage: StringName, turn := 5) -> KnownWorld:
	var world := _add(state, _threat(), stage, turn)
	world.seen_stage = stage
	if stage != &"EMERGING":
		world.last_seen_turn = 9
	return world


func _add_destroyed(state: GameState, stage := &"EMERGING") -> KnownWorld:
	var world := _add(state, _threat(), stage)
	world.destroyed_turn = 8
	return world


## "On the scope": world 1, made from the signal on turn 5, has returned on this turn. Its
## read_distance is that of the signal on the scope, as a return would have set it.
func _returned(stage: StringName, target: SignalData = null, state: GameState = null) -> GameState:
	if state == null:
		state = _state()
	var world := _add(state, _threat() if target == null else target, stage)
	world.last_seen_turn = state.turn
	world.seen_stage = stage
	state.current_signal = Signals.generate_returning(world, _rng(1))
	world.read_distance = _reading(state.current_signal)
	return state


## The distance of a signal whose range is not verified, as the player reads it.
func _reading(target: SignalData) -> int:
	return maxi(target.distance + target.range_error, 1)


## Runs the action on a fresh state with each seed until the result is wanted. Both are
## given the state; the action the generator too. Returns null if no seed fits.
func _find(set_up: Callable, action: Callable, wanted: Callable) -> GameState:
	for candidate in range(1, SEED_LIMIT):
		var state: GameState = set_up.call()
		action.call(state, _rng(candidate))
		if wanted.call(state):
			return state
	return null


# --- Checks ---

## Adds to the problems if the two are not equal. Numbers may differ by 0.001 if one of
## them is a float.
func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	var equal: bool
	if (got is float or got is int) and (expected is float or expected is int):
		equal = absf(got - expected) < 0.001 if got is float or expected is float else got == expected
	else:
		equal = got == expected
	if not equal:
		problems.append("%s is %s, expected %s" % [what, got, expected])


func _fields(problems: Array, label: String, object: Object, expected: Dictionary) -> void:
	for field in expected:
		_same(problems, "%s: %s" % [label, field], object.get(field), expected[field])


## The first few problems, so that a failure in a loop stays readable.
func _report(problems: Array) -> String:
	return "; ".join(problems.slice(0, 5))


## The messages of one turn, or of all turns for -1.
func _lines(state: GameState, turn := -1) -> Array:
	return state.log_entries \
			.filter(func(entry: Dictionary) -> bool: return turn == -1 or entry["turn"] == turn) \
			.map(func(entry: Dictionary) -> String: return entry["message"])


func _world_lines(state: GameState) -> Array:
	return _lines(state).filter(
			func(line: String) -> bool: return line.begins_with("Known world"))


func _records(state: GameState) -> Array:
	return state.known_worlds.map(func(world: KnownWorld) -> Dictionary: return world.to_dict())


## The resources the salvage lines of the log name.
func _salvage(state: GameState) -> int:
	var total := 0
	for line: String in _lines(state):
		if line.begins_with("Salvage from confirmed civilization: +"):
			total += line.get_slice("+", 1).to_int()
	return total
