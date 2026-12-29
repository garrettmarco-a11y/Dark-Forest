extends "res://tests/test_known_worlds_support.gd"
## The distance at which each known world was last read: K70 to K77 of
## hub/specs/known_worlds.md, and T96 of hub/specs/turn_and_endings.md. The entries of
## struck_worlds are tested in test_struck_worlds.gd.

const Sources := preload("res://tests/test_sources.gd")

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"

## The table under K70: the probe's state, the spy's, analyzer_verified, and whether the
## range is then verified.
const SETTINGS := [
	[&"UNUSED", &"UNUSED", false, false],
	[&"FAILED", &"UNUSED", false, false],
	[&"UNUSED", &"SUCCEEDED", false, false],
	[&"UNUSED", &"FAILED", false, false],
	[&"FAILED", &"SUCCEEDED", false, false],
	[&"SUCCEEDED", &"UNUSED", false, true],
	[&"UNUSED", &"UNUSED", true, true],
	[&"FAILED", &"FAILED", true, true],
	[&"SUCCEEDED", &"SUCCEEDED", true, true],
]

const COLLAPSE_MISSED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."

## K77: the files that may use the distance and struck_worlds, beside the one of the class MapMarks.
const MAY_READ: Array[String] = [
	"res://scripts/sim/known_world.gd", "res://scripts/sim/known_worlds.gd",
	"res://scripts/sim/game_state.gd",
]
const MAP_RECORDS := "\\.\\s*read_distance\\b|\\bstruck_worlds\\b"
const MAP_MARKS := "(?m)^\\s*class_name\\s+MapMarks\\b"

## No game of T96 comes near this. It only keeps a fault from hanging the test.
const T96_ACTION_LIMIT := 300


func _set_verified(state: GameState, setting: Array) -> void:
	state.recon_states = {PROBE: setting[0], SPY: setting[1]}
	state.analyzer_verified = setting[2]


## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed gives %s" % [draws])
		return _rng(1)
	return rng


func _choose(state: GameState, choice: StringName, rng: RandomNumberGenerator) -> StringName:
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	return Strikes.choose_after_failure(state, choice, rng)


## The three ways of K5. The signal must be powerful and technologically advanced, so that
## the emergency collapse has 85% and can miss.
func _leave_alone(problems: Array, label: String, state: GameState, way: String) -> void:
	var outcome: StringName
	match way:
		"no action":
			outcome = Archive.take_no_action(state, _rng(1))
		"Wait It Out":
			outcome = _choose(state, WAIT, _rng(1))
		"missed collapse":
			outcome = _choose(state, EMERGENCY, _giving(problems, [ANY_DAMAGE, _hit_roll(86, 100)]))
	_same(problems, "%s: outcome" % label, outcome, &"NEXT_TURN")
	_same(problems, "%s: missed" % label, _lines(state).has(COLLAPSE_MISSED), way == "missed collapse")


## Reads the distance, and checks that this changes neither the state nor a generator.
func _check_reading(problems: Array, label: String, state: GameState, expected: int) -> void:
	var before := state.snapshot()
	# It is given no generator, so what it could reach is the global one.
	seed(5)
	var next := randi()
	seed(5)
	var got: Variant = KnownWorlds.read_distance(state)
	_same(problems, "%s: the global generator" % label, randi(), next)
	_same(problems, "%s: distance" % label, got, expected)
	_same(problems, "%s: is an int" % label, got is int, true)
	_same(problems, "%s: state" % label, state.snapshot(), before)


# K70, without chance
func test_what_verifies_a_range() -> String:
	var problems := []
	for setting in SETTINGS:
		var state := _state(_threat())
		_set_verified(state, setting)
		_check_reading(problems, str(setting), state, 50 if setting[3] else 53)
	return _report(problems)


# K70, by play
func test_what_verifies_a_range_in_play() -> String:
	var problems := []
	for case in [
		# weapon, hit roll, its state afterwards, distance
		[PROBE, _hit_roll(1, 60), &"SUCCEEDED", 50], [PROBE, _hit_roll(61, 100), &"FAILED", 53],
		[SPY, _hit_roll(1, 80), &"SUCCEEDED", 53], [SPY, _hit_roll(81, 100), &"FAILED", 53],
	]:
		var label := "%s, %s" % [case[0], case[2]]
		var state := _state(_threat())
		var rng := _giving(problems, [case[1]])
		Reconnaissance.use(state, case[0], rng)
		_same(problems, label, state.recon_states[case[0]], case[2])
		var rolls := rng.state
		_check_reading(problems, label, state, case[3])
		_same(problems, "%s: rng.state" % label, rng.state, rolls)
	for case in [[&"COMPLEX", true, 50], [&"SIMPLE", false, 53]]:
		var state := _state(_threat())
		Analyzer.submit_answer(state, case[0])
		_same(problems, "%s: verified" % case[0], state.analyzer_verified, case[1])
		_check_reading(problems, case[0], state, case[2])
	return _report(problems)


# K71
func test_the_limits_of_the_distance_as_read() -> String:
	var problems := []
	for case in [[1, -8, 1], [7, -8, 1], [8, -8, 1], [9, -8, 1], [10, -8, 2], [50, -8, 42], [100, 8, 108]]:
		var target := _threat()
		target.distance = case[0]
		target.range_error = case[1]
		var state := _state(target)
		_check_reading(problems, "%s" % [case], state, case[2])
		state.analyzer_verified = true
		_check_reading(problems, "%s, verified" % [case], state, case[0])
	return _report(problems)


# K72
func test_the_distance_of_a_world_that_is_added() -> String:
	var problems := []
	for hostile in [true, false]:
		for setting in SETTINGS:
			for way in ["no action", "Wait It Out", "missed collapse"]:
				var label := "hostile %s, %s, %s" % [hostile, setting, way]
				var target := _threat() if hostile else _harmless()
				target.is_powerful = true
				target.traits.assign([TECHNOLOGICALLY_ADVANCED])
				var state := _state(target)
				_set_verified(state, setting)
				_leave_alone(problems, label, state, way)
				var expected := target.distance if setting[3] else target.distance + 3
				_same(problems, "%s: records" % label, state.known_worlds.size(), 1)
				_same(problems, label, state.known_worlds[0].read_distance, expected)
				state.current_signal.distance = 1
				state.analyzer_verified = true
				_same(problems, "%s: later" % label, state.known_worlds[0].read_distance, expected)
				_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])
	return _report(problems)


# K73
func test_a_return_brings_another_reading() -> String:
	var problems := []
	for case in [[50, 53, 45], [3, 6, 1]]:
		var label := "distance %d" % case[0]
		var state := _state(_natural())
		var target := _threat()
		target.distance = case[0]
		var world := _add(state, target, &"DEVELOPING")
		_same(problems, "%s: before" % label, world.read_distance, case[1])
		state.recon_states[PROBE] = &"SUCCEEDED"
		state.analyzer_verified = true
		Turn.start(state, _giving(problems,
				[STAY, PLAIN, BACK, _pick(0, 1), {"randi": [-8, 8], "in": [-5, -5]}]))
		_fields(problems, "%s: on the scope" % label, state.current_signal,
				{"known_world": 1, "range_error": -5})
		_same(problems, "%s: after" % label, world.read_distance, case[2])
		_same(problems, "%s: recorded range_error" % label, world.signal_data.range_error, 3)
	return _report(problems)


## The start of K74: an advanced world, first read at 53, has returned with the reading 45.
func _visit(setting: Array) -> GameState:
	var state := _returned(&"ADVANCED", _threat(false, [TECHNOLOGICALLY_ADVANCED]))
	state.current_signal.range_error = -5
	state.known_worlds[0].read_distance = 45
	_set_verified(state, setting)
	return state


# K74
func test_the_distance_after_a_visit() -> String:
	var problems := []
	for setting in SETTINGS:
		for way in ["no action", "Wait It Out", "missed collapse", "hit", "miss, then collapse"]:
			var label := "%s, %s" % [setting, way]
			var state := _visit(setting)
			var expected := _records(state)
			_same(problems, "%s: before" % label, expected[0]["read_distance"], 45)
			match way:
				"hit":
					_same(problems, "%s: outcome" % label, Strikes.strike(state, RELATIVISTIC,
							_giving(problems, [_hit_roll(1, 40)])), &"NEXT_TURN")
				"miss, then collapse":
					_same(problems, "%s: miss" % label, Strikes.strike(state, RELATIVISTIC,
							_giving(problems, [_hit_roll(41, 100)])), &"CHOICE_PENDING")
					_same(problems, "%s: after the miss" % label, _records(state), expected)
					_same(problems, "%s: outcome" % label, Strikes.choose_after_failure(state, EMERGENCY,
							_giving(problems, [ANY_DAMAGE, _hit_roll(1, 85)])), &"NEXT_TURN")
				_:
					_leave_alone(problems, label, state, way)
			expected[0]["read_distance"] = 50 if setting[3] else 45
			expected[0]["destroyed_turn"] = 12 if way in ["hit", "miss, then collapse"] else 0
			_same(problems, "%s: records" % label, _records(state), expected)
			_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])
	return _report(problems)


# K75
func test_the_distance_when_the_game_ends() -> String:
	var problems := []
	var verified := [&"SUCCEEDED", &"UNUSED", false]
	for seed_value in range(1, 21):
		var waited := _visit(verified)
		waited.detection = 90.0
		_same(problems, "waiting", _choose(waited, WAIT, _rng(seed_value)), &"GAME_OVER")
		_same(problems, "waiting: over", waited.game_over, true)
		_same(problems, "waiting: distance", waited.known_worlds[0].read_distance, 50)
	var answered := _visit(verified)
	answered.detection = 90.0
	Analyzer.submit_answer(answered, &"SIMPLE")
	_same(problems, "wrong answer: over", answered.game_over, true)
	_same(problems, "wrong answer: distance", answered.known_worlds[0].read_distance, 45)
	return _report(problems)


# K76
func test_a_hunter_in_the_place_of_a_returning_world() -> String:
	var problems := []
	var replaced := 0
	for seed_value in range(1, 401):
		var label := "seed %d" % seed_value
		var state := _state(_natural())
		state.detection = 60.0
		var world := _add(state, _threat(), &"DEVELOPING")
		var rng := _rng(seed_value)
		var second := _rng(seed_value)
		Turn.start(state, rng)
		var returned := _lines(state).has(RETURNED % "KW-01")
		var expected := 53
		second.randf()
		second.randf()
		if returned:
			second.randf()
			second.randi_range(0, 0)
			expected = 50 + second.randi_range(-8, 8)
		_same(problems, label, world.read_distance, expected)
		if not state.hunter_active:
			continue
		_same(problems, "%s: on the scope" % label, state.current_signal.is_hunter, true)
		state.recon_states[PROBE] = &"SUCCEEDED"
		var outcome: StringName
		if seed_value % 2 == 1:
			outcome = Archive.take_no_action(state, rng)
		else:
			outcome = Strikes.strike(state, DIMENSIONAL, rng)
		_same(problems, "%s: after the Hunter" % label, world.read_distance, expected)
		_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])
		if returned:
			replaced += 1
			_same(problems, "%s: accepted" % label, outcome != &"PLAYER_ACTS", true)
	_same(problems, "a Hunter took the place of the world on some seeds", replaced > 0, true)
	return _report(problems)


func _reads_the_map_records(text: String, path := "") -> Array[String]:
	var sources := Sources.new()
	var code := sources._code_only(text)
	if MAY_READ.has(path) or not sources._matches(MAP_MARKS, code).is_empty():
		return []
	return sources._matches(MAP_RECORDS, code)


# K77
func test_only_the_map_reads_its_records() -> String:
	var sources := Sources.new()
	var problem := sources._try_check(_reads_the_map_records, [
		"var a := world.read_distance", "world.read_distance = 5",
		"var a := KnownWorlds.read_distance(state)", "var a := KnownWorlds . read_distance(state)",
		"var a := MapMarks.new(world.read_distance)",
		"var a := state.struck_worlds", "state.struck_worlds.append({})", "for a in struck_worlds:",
	], [
		"# world.read_distance", "var a := \"world.read_distance\"", "var a := world.read_distances",
		"class_name MapMarks\nvar a := world.read_distance",
		"# state.struck_worlds", "var a := \"struck_worlds\"", "var a := state.struck_worlds_seen",
		"class_name MapMarks\nvar a := state.struck_worlds",
	])
	return problem if problem != "" else sources._check_folder("res://scripts", _reads_the_map_records)


## The state without what is recorded for the map.
func _without_map_records(state: GameState) -> Dictionary:
	var result := state.snapshot()
	result.erase("struck_worlds")
	for world: Dictionary in result["known_worlds"]:
		world.erase("read_distance")
	return result


## One action of the policy of T96, with the turn that follows. Returns whether the game
## accepted it.
func _play_t96(state: GameState, rng: RandomNumberGenerator, number: int) -> bool:
	var outcome: StringName
	if state.failure_choice_pending:
		outcome = Strikes.choose_after_failure(state, WAIT, rng)
	elif state.active_event != null:
		outcome = Anomalies.choose(state, &"IGNORE", rng)
	elif number % 3 == 0 and Strikes.strike_refusal(state, RELATIVISTIC) == &"":
		outcome = Strikes.strike(state, RELATIVISTIC, rng)
	else:
		outcome = Archive.take_no_action(state, rng)
	Turn.after_action(state, outcome, rng)
	return outcome != &"PLAYER_ACTS"


# turn_and_endings.md T96
func test_t96_nothing_depends_on_the_map_records() -> String:
	var with_both := 0
	var with_a_return := 0
	for seed_value in range(1, 21):
		var rngs: Array[RandomNumberGenerator] = [_rng(seed_value), _rng(seed_value)]
		var states: Array[GameState] = [GameState.new(), GameState.new()]
		for i in 2:
			Turn.new_game(states[i], rngs[i])
		var actions := 0
		while not states[0].game_over:
			actions += 1
			var label := "seed %d, action %d" % [seed_value, actions]
			if actions > T96_ACTION_LIMIT:
				return "%s: the game does not end" % label
			for i in 2:
				if not _play_t96(states[i], rngs[i], actions):
					return "%s: refused in game %d" % [label, i + 1]
			for world: KnownWorld in states[1].known_worlds:
				world.read_distance = 999
			states[1].struck_worlds = [{"bearing": 0, "distance": 1, "turn": 1}]
			if _without_map_records(states[0]) != _without_map_records(states[1]):
				return "%s: the states differ" % label
			if rngs[0].state != rngs[1].state:
				return "%s: the generators differ" % label
		with_both += 0 if states[0].known_worlds.is_empty() or states[0].struck_worlds.is_empty() else 1
		with_a_return += 1 if _lines(states[0]).any(func(line: String) -> bool:
			return line.ends_with("returned to the scope.")) else 0
	if with_both == 0:
		return "no game ends with both a known world and a struck one"
	return "" if with_a_return > 0 else "no known world returned in any game"
