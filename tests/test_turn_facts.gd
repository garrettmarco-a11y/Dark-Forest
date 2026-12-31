extends RefCounted
## Checks Game.turn_facts and the rules that fill it against hub/specs/turn_report.md.
## T-numbers are those of that spec; its texts and its screen are not tested here.
## Expected ids and numbers are literals copied from the specs.

const Helpers := preload("res://tests/helpers.gd")

const SIM_FOLDER := "res://scripts/sim"
const REL := &"RELATIVISTIC_STRIKE"
const DIM := &"DIMENSIONAL_COLLAPSE"
const EMERGENCY := &"EMERGENCY_COLLAPSE"
const PROBE_LOGISTICS := [&"STEALTH_PROBE", &"LOGISTICS"]
const STRIKE_LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

## Everything a TurnFacts holds (R3).
const FIELDS := [
	"broadcasting", "designation", "detection_after", "detection_before", "missed_weapon",
	"resources_after", "resources_before", "result", "threats_after", "threats_before",
	"trace_detection", "trace_sector", "weapon",
]

const RESULTS := [
	&"HIT_THREAT", &"HIT_HARMLESS", &"HIT_NATURAL", &"HIT_HUNTER", &"COLLAPSE_MISSED",
	&"WAITED", &"NO_ACTION", &"NO_ACTION_RETURNED", &"NO_ACTION_HUNTER",
	&"GHOST_INVESTIGATED", &"GHOST_IGNORED", &"PROBE_ATTACKED", &"PROBE_IGNORED",
	&"PROBE_CONTACTED", &"TOMB_DESTROYED", &"TOMB_DISASTER", &"TOMB_IGNORED", &"TELEPORTED",
]

# Draws, for Helpers.seed_for.
const NO_RISE := {"randf": [0.3, 1.0]}
const DAMAGE := {"randi": [5, 15], "in": [5, 15]}
const SALVAGE_40 := {"randi": [28, 50], "in": [40, 40]}
## The last roll of a hit on a harmless civilization.
const WAS_SEEN := {"randf": [0.0, 0.5]}
const NOT_SEEN := {"randf": [0.5, 1.0]}
const NO_GROWTH := {"randf": [0.1, 1.0]}
const NO_ANOMALY := {"randf": [0.12, 1.0]}
const AN_ANOMALY := {"randf": [0.0, 0.12]}
## A rise if a threat was left alone, and no anomaly if this is the first draw of a turn.
const LOW_WITHOUT_ANOMALY := {"randf": [0.12, 0.35]}

## A run by _policy with this seed is long and has misses, anomalies and a Hunter.
const RUN_SEED := 8
const RUN_ACTIONS_MAX := 1000


# --- Set-up ---

## The plain signal: a civilization at distance 50, not powerful, without traits.
func _signal(threat: bool) -> SignalData:
	var result := SignalData.new()
	result.phase = &"RED_SHIFT"
	result.source = &"HABITABLE_PLANET"
	result.signal_type = &"MATHEMATICAL"
	result.distance = 50
	result.confidence = &"HIGH"
	result.is_civilization = true
	result.is_threat = threat
	return result


func _natural() -> SignalData:
	var result := _signal(false)
	result.source = &"GAS_GIANT"
	result.signal_type = &"NATURAL"
	result.is_civilization = false
	return result


func _hunter() -> SignalData:
	var result := _signal(true)
	result.is_hunter = true
	return result


## A strike then hits at 40%, an emergency collapse at 85%, and neither rolls for detection.
func _hard(target: SignalData) -> SignalData:
	target.is_powerful = true
	target.traits.append(&"TECHNOLOGICALLY_ADVANCED")
	return target


func _anomaly(type: StringName) -> SignalData:
	var result := SignalData.new()
	result.is_event = true
	result.is_powerful = true
	result.anomaly_type = type
	return result


## A game with the target on the scope and the start the spec gives for its tests, whose
## generator makes the draws first. The change is made before the turn's start is marked.
func _game(target: SignalData, draws: Array, change := Callable()) -> Game:
	var seed_value := Helpers.seed_for(draws)
	assert(seed_value != -1, "no seed fits")
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var game := Game.new(rng)
	game.state.turn = 1
	game.state.threats_remaining = 10
	game.state.current_signal = target
	if target.is_event:
		game.state.active_event = target
	if target.is_hunter:
		game.state.hunter_active = true
		game.state.hunter_signal = target
		game.state.hunter_turns_remaining = 5
	if change.is_valid():
		change.call(game.state)
	game.mark_turn_start()
	return game


func _after_a_miss(state: GameState, weapon: StringName) -> void:
	state.failure_choice_pending = true
	state.failed_weapon = weapon


## Adds a world to the list, and returns its record.
func _add_world(state: GameState, threat: bool, stage: StringName) -> KnownWorld:
	var world := KnownWorld.new()
	world.number = state.known_worlds.size() + 1
	world.signal_data = _signal(threat)
	world.first_turn = 1
	world.last_seen_turn = 1
	world.stage = stage
	world.seen_stage = stage
	state.known_worlds.append(world)
	return world


## Puts KW-01 back on the scope.
func _return_a_world(state: GameState) -> void:
	var world := _add_world(state, true, &"EMERGING")
	var target := world.signal_data.copy()
	target.known_world = 1
	state.current_signal = target


func _own_teleport(state: GameState) -> void:
	state.owned_upgrades[TELEPORT_UPGRADE.duplicate()] = true


func _hit_roll(low: int, high: int) -> Dictionary:
	return {"randi": [1, 100], "in": [low, high]}


# --- Checks ---

func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	if typeof(got) != typeof(expected) or got != expected:
		problems.append("%s: got %s, expected %s" % [what, got, expected])


## Every field of the facts by name.
func _fields(facts: TurnFacts) -> Dictionary:
	var result := {}
	for property in facts.get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			result[property["name"]] = facts.get(property["name"])
	return result


## Compares every field. One that is not given is expected to be empty, or for a figure
## before the turn, that of the plain start.
func _check(problems: Array, label: String, facts: TurnFacts, given: Dictionary) -> void:
	if facts == null:
		problems.append(label + ": turn_facts is null")
		return
	var expected := {
		"result": &"", "weapon": &"", "missed_weapon": &"", "designation": "",
		"resources_before": 850.0, "resources_after": 857.0,
		"detection_before": 0.0, "detection_after": 0.0,
		"threats_before": 10, "threats_after": 10, "broadcasting": 0,
		"trace_detection": 0, "trace_sector": &"",
	}
	expected.merge(given, true)
	var got := _fields(facts)
	for field in expected:
		var value: Variant = got.get(field)
		if value is float and expected[field] is float and is_equal_approx(value, expected[field]):
			continue
		_same(problems, "%s: %s" % [label, field], value, expected[field])


func _join(problems: Array) -> String:
	return "; ".join(problems)


# --- What TurnFacts is ---

func test_the_fields_and_what_is_empty() -> String:
	var problems := []
	var fields := _fields(TurnFacts.new())
	var names := fields.keys()
	names.sort()
	_same(problems, "fields", names, FIELDS)
	for field in fields:
		if fields[field] is StringName:
			_same(problems, field, fields[field], &"")
		elif fields[field] is String:
			_same(problems, field, fields[field], "")
		else:
			_same(problems, field, float(fields[field]), 0.0)
	return _join(problems)


# --- The spec's table ---

func test_t1_a_strike_hits_a_threat() -> String:
	var problems := []
	var game := _game(_signal(true), [NO_RISE, _hit_roll(1, 90), SALVAGE_40, NO_ANOMALY])
	_same(problems, "outcome", game.use_weapon(REL), &"NEXT_TURN")
	_check(problems, "facts", game.turn_facts, {
		"result": &"HIT_THREAT", "weapon": REL, "resources_after": 817.0, "threats_after": 9,
	})
	return _join(problems)


func test_t2_a_strike_hits_a_harmless_civilization() -> String:
	var problems := []
	var game := _game(_signal(false), [NO_RISE, _hit_roll(1, 90), SALVAGE_40, NOT_SEEN,
			NO_ANOMALY])
	_same(problems, "outcome", game.use_weapon(REL), &"NEXT_TURN")
	_check(problems, "facts", game.turn_facts, {
		"result": &"HIT_HARMLESS", "weapon": REL, "resources_after": 817.0,
		"detection_after": 0.0, "threats_after": 10,
	})
	return _join(problems)


func test_t28_a_harmless_hit_seen_and_not_seen() -> String:
	var problems := []
	for case in [["seen", WAS_SEEN, 11], ["not seen", NOT_SEEN, 10]]:
		var game := _game(_signal(false), [NO_RISE, _hit_roll(1, 90), SALVAGE_40, case[1],
				NO_ANOMALY])
		_same(problems, "%s: outcome" % case[0], game.use_weapon(REL), &"NEXT_TURN")
		_check(problems, case[0], game.turn_facts, {
			"result": &"HIT_HARMLESS", "weapon": REL, "resources_after": 817.0,
			"threats_before": 10, "threats_after": case[2], "detection_after": 0.0,
		})
	return _join(problems)


func test_t3_a_miss_and_then_waiting() -> String:
	var problems := []
	var game := _game(_signal(true), [NO_RISE, _hit_roll(91, 100), {"randf": [0.0, 0.55]},
			NO_GROWTH, NO_ANOMALY])
	_same(problems, "strike", game.use_weapon(REL), &"CHOICE_PENDING")
	_same(problems, "facts after the miss", game.turn_facts, null)
	_same(problems, "wait", game.choose_after_failure(&"WAIT_IT_OUT"), &"NEXT_TURN")
	_check(problems, "facts", game.turn_facts, {
		"result": &"WAITED", "missed_weapon": REL, "resources_after": 777.0,
		"detection_after": 32.0, "threats_after": 11,
	})
	return _join(problems)


func test_t4_a_miss_and_an_emergency_collapse_that_misses() -> String:
	var problems := []
	var game := _game(_hard(_signal(true)), [_hit_roll(41, 100), DAMAGE, _hit_roll(86, 100),
			NO_GROWTH, NO_ANOMALY])
	_same(problems, "strike", game.use_weapon(REL), &"CHOICE_PENDING")
	_same(problems, "facts after the miss", game.turn_facts, null)
	_same(problems, "collapse", game.choose_after_failure(EMERGENCY), &"NEXT_TURN")
	_check(problems, "facts", game.turn_facts, {
		"result": &"COLLAPSE_MISSED", "weapon": EMERGENCY, "missed_weapon": REL,
		"resources_after": 377.0, "detection_after": 45.0, "threats_after": 11,
	})
	return _join(problems)


## What was done, on what, with which draws and after which change of the state; then the
## result, the weapon, the weapon that missed and the designation.
func _rows() -> Array:
	var hit := [NO_RISE, _hit_roll(1, 90)]
	var collapse_hit := [DAMAGE, NO_RISE, _hit_roll(1, 100)]
	var collapse_miss := [DAMAGE, _hit_roll(86, 100)]
	var missed := _after_a_miss.bind(REL)
	var missed_collapse := _after_a_miss.bind(DIM)
	var strike := ["use_weapon", REL]
	var collapse := ["use_weapon", DIM]
	var emergency := ["choose_after_failure", EMERGENCY]
	var wait := ["choose_after_failure", &"WAIT_IT_OUT"]
	var nothing := ["take_no_action"]
	var none := Callable()
	var ghost := _anomaly.bind(&"GHOST_SIGNAL")
	var probe := _anomaly.bind(&"SPY_PROBE")
	var tomb := _anomaly.bind(&"TOMB_WORLD")
	var threat := _signal.bind(true)
	var harmless := _signal.bind(false)
	return [
		[strike, threat, hit, none, &"HIT_THREAT", REL, &"", ""],
		[strike, threat, hit, _return_a_world, &"HIT_THREAT", REL, &"", ""],
		[strike, harmless, hit, none, &"HIT_HARMLESS", REL, &"", ""],
		[strike, _natural, hit, none, &"HIT_NATURAL", REL, &"", ""],
		[strike, _hunter, hit, none, &"HIT_HUNTER", REL, &"", ""],
		[collapse, threat, collapse_hit, none, &"HIT_THREAT", DIM, &"", ""],
		[collapse, harmless, collapse_hit, none, &"HIT_HARMLESS", DIM, &"", ""],
		[collapse, _natural, collapse_hit, none, &"HIT_NATURAL", DIM, &"", ""],
		[collapse, _hunter, collapse_hit, none, &"HIT_HUNTER", DIM, &"", ""],
		[emergency, threat, collapse_hit, missed, &"HIT_THREAT", EMERGENCY, REL, ""],
		[emergency, harmless, collapse_hit, missed, &"HIT_HARMLESS", EMERGENCY, REL, ""],
		[emergency, _natural, collapse_hit, missed_collapse, &"HIT_NATURAL", EMERGENCY, DIM, ""],
		[emergency, _hunter, collapse_hit, missed, &"HIT_HUNTER", EMERGENCY, REL, ""],
		[emergency, _hard_one.bind(threat), collapse_miss, missed,
				&"COLLAPSE_MISSED", EMERGENCY, REL, ""],
		[emergency, _hard_one.bind(harmless), collapse_miss, missed_collapse,
				&"COLLAPSE_MISSED", EMERGENCY, DIM, ""],
		[emergency, _hard_one.bind(_natural), collapse_miss, missed,
				&"COLLAPSE_MISSED", EMERGENCY, REL, ""],
		[emergency, _hard_one.bind(_hunter), collapse_miss, missed,
				&"COLLAPSE_MISSED", EMERGENCY, REL, ""],
		[wait, threat, [], missed, &"WAITED", &"", REL, ""],
		[wait, harmless, [], missed_collapse, &"WAITED", &"", DIM, ""],
		[wait, _natural, [], missed, &"WAITED", &"", REL, ""],
		[wait, _hunter, [], missed, &"WAITED", &"", REL, ""],
		[nothing, threat, [], none, &"NO_ACTION", &"", &"", ""],
		[nothing, harmless, [], none, &"NO_ACTION", &"", &"", ""],
		[nothing, _natural, [], none, &"NO_ACTION", &"", &"", ""],
		[nothing, threat, [], _return_a_world, &"NO_ACTION_RETURNED", &"", &"", "KW-01"],
		[nothing, _hunter, [], none, &"NO_ACTION_HUNTER", &"", &"", ""],
		[["choose_anomaly", &"INVESTIGATE"], ghost, [], none, &"GHOST_INVESTIGATED", &"", &"", ""],
		[["choose_anomaly", &"IGNORE"], ghost, [], none, &"GHOST_IGNORED", &"", &"", ""],
		[["choose_anomaly", &"ATTACK"], probe, [], none, &"PROBE_ATTACKED", &"", &"", ""],
		[["choose_anomaly", &"IGNORE"], probe, [{"randf": [0.1, 1.0]}], none,
				&"PROBE_IGNORED", &"", &"", ""],
		[["choose_anomaly", &"CONTACT"], probe, [{"randf": [0.0, 0.7]}], none,
				&"PROBE_CONTACTED", &"", &"", ""],
		[["choose_anomaly", &"DESTROY"], tomb, [{"randf": [0.25, 1.0]}], none,
				&"TOMB_DESTROYED", &"", &"", ""],
		[["choose_anomaly", &"DESTROY"], tomb, [{"randf": [0.0, 0.25]}], none,
				&"TOMB_DISASTER", &"", &"", ""],
		[["choose_anomaly", &"IGNORE"], tomb, [], none, &"TOMB_IGNORED", &"", &"", ""],
		[["emergency_teleport"], _hunter, [], _own_teleport, &"TELEPORTED", &"", &"", ""],
	]


func _hard_one(make: Callable) -> SignalData:
	return _hard(make.call())


func test_t5_every_result() -> String:
	var problems := []
	var seen := {}
	for row in _rows():
		var action: Array = row[0]
		var game := _game(row[1].call(), row[2], row[3])
		var label := "%s, expecting %s" % [action, row[4]]
		_same(problems, label + ": outcome", game.callv(action[0], action.slice(1)), &"NEXT_TURN")
		_same(problems, label + ": turn", game.state.turn, 2)
		_same(problems, label + ": over", game.state.game_over, false)
		_check(problems, label, game.turn_facts, {
			"result": row[4], "weapon": row[5], "missed_weapon": row[6], "designation": row[7],
			"resources_after": game.state.resources,
			"detection_after": game.state.detection,
			"threats_after": game.state.threats_remaining,
		})
		seen[row[4]] = true
	for id in RESULTS:
		if not seen.has(id):
			problems.append("%s was not tried" % id)
	_same(problems, "number of results", seen.size(), RESULTS.size())
	return _join(problems)


## The rules can be called without the facts, and with them say the same by themselves.
func test_the_rules_fill_the_facts_without_game() -> String:
	var problems := []
	for row in _rows():
		var action: Array = row[0]
		var game := _game(row[1].call(), row[2], row[3])
		var facts := TurnFacts.new()
		_same(problems, "%s: outcome" % [action], _call_rule(game.state, game.rng, action, facts),
				&"NEXT_TURN")
		_same(problems, "%s: result" % [action], facts.result, row[4])
		_same(problems, "%s: weapon" % [action], facts.weapon, row[5])
		_same(problems, "%s: designation" % [action], facts.designation, row[7])
		_same(problems, "%s: left to Game" % [action],
				[facts.missed_weapon, facts.resources_after, facts.broadcasting], [&"", 0.0, 0])
	return _join(problems)


func test_t6_a_spared_signal_is_not_told() -> String:
	var problems := []
	# Without a rise a threat makes both rolls and may then grow. A harmless civilization
	# makes no roll of its own, so its first draw is the next turn's for an anomaly.
	var high := {"randf": [0.45, 1.0]}
	# One seed for both: the threat's first roll brings the rise.
	var low := [LOW_WITHOUT_ANOMALY, NO_GROWTH, NO_ANOMALY]
	var spared: Array[Dictionary] = []
	for case in [
		["no rise, a threat", true, [high, high, NO_GROWTH, NO_ANOMALY], 10],
		["no rise, harmless", false, [NO_ANOMALY], 10],
		["low rolls, a threat", true, low, 11],
		["low rolls, harmless", false, low, 10],
	]:
		var game := _game(_signal(case[1]), case[2])
		_same(problems, case[0] + ": outcome", game.take_no_action(), &"NEXT_TURN")
		_check(problems, case[0], game.turn_facts,
				{"result": &"NO_ACTION", "threats_after": case[3]})
		if case[3] == 10 and game.turn_facts != null:
			spared.append(_fields(game.turn_facts))
	_same(problems, "turns without a rise", spared.size(), 3)
	for fields in spared:
		_same(problems, "every field", fields, spared[0])
	return _join(problems)


func _check_probe(problems: Array, change: Callable, resources_after: float) -> void:
	var game := _game(_signal(false),
			[_hit_roll(1, 60), NO_ANOMALY], change)
	# Facts of an earlier turn must not stay.
	game.turn_facts = TurnFacts.new()
	_same(problems, "probe", game.use_weapon(&"STEALTH_PROBE"), &"PLAYER_ACTS")
	_same(problems, "probe succeeded", game.state.recon_states[&"STEALTH_PROBE"], &"SUCCEEDED")
	_same(problems, "facts after the probe", game.turn_facts, null)
	_same(problems, "no action", game.take_no_action(), &"NEXT_TURN")
	_check(problems, "facts", game.turn_facts,
			{"result": &"NO_ACTION", "resources_after": resources_after})


func test_t7_the_cost_of_a_probe() -> String:
	var problems := []
	_check_probe(problems, Callable(), 797.0)
	return _join(problems)


func test_t8_the_cost_of_a_cheaper_probe() -> String:
	var problems := []
	_check_probe(problems, func(state: GameState) -> void:
			state.owned_upgrades[PROBE_LOGISTICS.duplicate()] = true, 807.8)
	return _join(problems)


func test_t9_worlds_that_broadcast() -> String:
	var problems := []
	var two_advanced := func(state: GameState) -> void:
		_add_world(state, true, &"ADVANCED")
		_add_world(state, true, &"ADVANCED")
	# The second of these becomes advanced on the new turn. The others never broadcast.
	var one_grows := func(state: GameState) -> void:
		_add_world(state, true, &"ADVANCED")
		_add_world(state, true, &"DEVELOPING")
		_add_world(state, false, &"EMERGING")
		_add_world(state, true, &"ADVANCED").destroyed_turn = 1
	for case in [
		["two advanced", two_advanced, [AN_ANOMALY]],
		["one grows", one_grows, [{"randf": [0.0, 0.1]}, AN_ANOMALY]],
	]:
		var game := _game(_signal(false), case[2], case[1])
		_same(problems, case[0] + ": outcome", game.take_no_action(), &"NEXT_TURN")
		_check(problems, case[0], game.turn_facts,
				{"result": &"NO_ACTION", "detection_after": 2.0, "broadcasting": 2})
		var line := {"turn": 2,
				"message": "Known worlds broadcasting: 2. Detection increased by 2."}
		_same(problems, case[0] + ": log line", game.state.log_entries.has(line), true)
	return _join(problems)


func test_broadcasting_count() -> String:
	var problems := []
	var state := GameState.new()
	_same(problems, "no worlds", KnownWorlds.broadcasting_count(state), 0)
	for stage in [&"EMERGING", &"DEVELOPING", &"ADVANCED"]:
		_add_world(state, true, stage)
		_add_world(state, false, stage)
	var before := state.snapshot()
	_same(problems, "one of each", KnownWorlds.broadcasting_count(state), 1)
	_same(problems, "the state", state.snapshot(), before)
	state.known_worlds[4].destroyed_turn = 3
	_same(problems, "destroyed", KnownWorlds.broadcasting_count(state), 0)
	return _join(problems)


## Each row: a label, a game, the action and its outcome. The facts are null afterwards.
func _silent_rows() -> Array:
	var none := Callable()
	var hive := _signal(false)
	hive.traits.append(&"HIVE_MIND")
	var full := func(state: GameState) -> void: state.detection = 100.0
	var poor := func(state: GameState) -> void: state.resources = 10.0
	var last_threat := func(state: GameState) -> void: state.threats_remaining = 1
	var exposed := func(state: GameState) -> void:
		_after_a_miss(state, REL)
		state.detection = 90.0
	var pending_and_poor := func(state: GameState) -> void:
		_after_a_miss(state, REL)
		state.resources = 10.0
	# SPEC GAP: T12 names a press on a strike that is only ineffective. No strike's
	# effectiveness can fall to 0 on a signal that can be paid for (weapons.md R5), so the
	# Quantum Spy on a hive mind stands for it, and a strike is refused for its cost.
	return [
		["New Game", _game(_natural(), []), ["new_game"], null],
		["ineffective", _game(hive, []), ["use_weapon", &"QUANTUM_SPY"], &"PLAYER_ACTS"],
		["strike refused", _game(_signal(true), [], poor), ["use_weapon", REL], &"PLAYER_ACTS"],
		["strike misses", _game(_signal(true), [NO_RISE, _hit_roll(91, 100)]),
				["use_weapon", REL], &"CHOICE_PENDING"],
		["collapse not affordable", _game(_signal(true), [], pending_and_poor),
				["choose_after_failure", EMERGENCY], &"CHOICE_PENDING"],
		["no choice pending", _game(_signal(true), []),
				["choose_after_failure", &"WAIT_IT_OUT"], &"PLAYER_ACTS"],
		["no anomaly", _game(_signal(true), []), ["choose_anomaly", &"IGNORE"], &"PLAYER_ACTS"],
		["no action refused", _game(_anomaly(&"TOMB_WORLD"), []), ["take_no_action"],
				&"PLAYER_ACTS"],
		["teleport refused", _game(_hunter(), []), ["emergency_teleport"], &"PLAYER_ACTS"],
		["research", _game(_natural(), []), ["queue_research", STRIKE_LOGISTICS], &"PLAYER_ACTS"],
		["scramblers", _game(_natural(), []), ["upgrade_scramblers"], &"PLAYER_ACTS"],
		["secret police", _game(_natural(), []), ["establish_secret_police"], &"PLAYER_ACTS"],
		["retrieval team", _game(_natural(), []), ["deploy_retrieval_team"], &"PLAYER_ACTS"],
		["decoy", _game(_natural(), []), ["build_decoy"], &"PLAYER_ACTS"],
		["right answer", _game(_natural(), []), ["submit_analyzer_answer", &"NATURAL"],
				&"PLAYER_ACTS"],
		["wrong answer", _game(_natural(), []), ["submit_analyzer_answer", &"BROADCAST"],
				&"PLAYER_ACTS"],
		# Endings by the action.
		["wrong answer at full detection", _game(_natural(), [], full),
				["submit_analyzer_answer", &"BROADCAST"], &"GAME_OVER"],
		["crisis", _game(_anomaly(&"SPY_PROBE"), [{"randf": [0.0, 0.1]}]),
				["choose_anomaly", &"IGNORE"], &"GAME_OVER"],
		["First Contact", _game(_anomaly(&"SPY_PROBE"), [{"randf": [0.7, 1.0]}]),
				["choose_anomaly", &"CONTACT"], &"GAME_OVER"],
		["A New Path", _game(_anomaly(&"TOMB_WORLD"), []), ["choose_anomaly", &"INVESTIGATE"],
				&"GAME_OVER"],
		["waiting ends the game", _game(_signal(true), [], exposed),
				["choose_after_failure", &"WAIT_IT_OUT"], &"GAME_OVER"],
		# Endings by the new turn.
		["no action at full detection", _game(_natural(), [], full), ["take_no_action"],
				&"NEXT_TURN"],
		["the last threat", _game(_signal(true), [NO_RISE, _hit_roll(1, 90)], last_threat),
				["use_weapon", REL], &"NEXT_TURN"],
	]


func test_t12_when_there_are_no_facts() -> String:
	var problems := []
	for row in _silent_rows():
		var label: String = row[0]
		var game: Game = row[1]
		var action: Array = row[2]
		_same(problems, label + ": before", game.turn_facts, null)
		# As if the last turn had left some.
		game.turn_facts = TurnFacts.new()
		_same(problems, label + ": outcome", game.callv(action[0], action.slice(1)), row[3])
		_same(problems, label + ": facts", game.turn_facts, null)
		_same(problems, label + ": over", game.state.game_over,
				row[3] == &"GAME_OVER" or row[3] == &"NEXT_TURN")
	return _join(problems)


func test_t12_nothing_before_and_right_after_new_game() -> String:
	var problems := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var game := Game.new(rng)
	_same(problems, "no run", game.turn_facts, null)
	_same(problems, "refused", game.take_no_action(), &"PLAYER_ACTS")
	_same(problems, "refused: facts", game.turn_facts, null)
	game.new_game()
	_same(problems, "New Game", game.turn_facts, null)
	# Its start is marked by Game itself, after the income of turn 1.
	game.state.active_event = null
	game.state.current_signal = _natural()
	_same(problems, "no action", game.take_no_action(), &"NEXT_TURN")
	_check(problems, "first turn", game.turn_facts, {
		"result": &"NO_ACTION", "resources_before": 857.0, "resources_after": 864.0,
		"threats_before": 8, "threats_after": 8,
	})
	# A game that goes on after a second New Game is compared with that one's start.
	game.state.resources = 5.0
	game.new_game()
	game.state.active_event = null
	game.state.current_signal = _natural()
	game.take_no_action()
	_check(problems, "second game", game.turn_facts, {
		"result": &"NO_ACTION", "resources_before": 857.0, "resources_after": 864.0,
		"threats_before": 8, "threats_after": 8,
	})
	return _join(problems)


# --- Edge cases ---

func test_edge_1_the_teleport_while_a_choice_is_pending() -> String:
	var problems := []
	var game := _game(_hunter(), [NO_RISE, _hit_roll(91, 100), NO_ANOMALY], _own_teleport)
	_same(problems, "strike", game.use_weapon(REL), &"CHOICE_PENDING")
	_same(problems, "teleport", game.emergency_teleport(), &"NEXT_TURN")
	# 80 for the strike and 250 for the teleport. The miss adds 20 to detection, and
	# stability 60 has a penalty of 1.
	_check(problems, "teleport", game.turn_facts, {
		"result": &"TELEPORTED", "missed_weapon": REL, "resources_after": 527.0,
		"detection_after": 21.0,
	})
	_same(problems, "still pending", game.state.failure_choice_pending, true)
	game.state.current_signal = _natural()
	var detection := 33.0 + InternalSecurity.detection_penalty(game.state)
	_same(problems, "wait", game.choose_after_failure(&"WAIT_IT_OUT"), &"NEXT_TURN")
	_check(problems, "wait", game.turn_facts, {
		"result": &"WAITED", "missed_weapon": REL,
		"resources_before": 527.0, "resources_after": 534.0,
		"detection_before": 21.0, "detection_after": detection,
	})
	return _join(problems)


func test_edge_3_a_decoy_sends_the_hunter_away() -> String:
	var problems := []
	var high := {"randf": [0.45, 1.0]}
	var game := _game(_hunter(), [high, high, NO_ANOMALY], func(state: GameState) -> void:
			state.hunter_turns_remaining = 1
			state.decoys = 1)
	_same(problems, "outcome", game.take_no_action(), &"NEXT_TURN")
	_same(problems, "decoys", game.state.decoys, 0)
	_same(problems, "Hunter", game.state.hunter_active, false)
	_check(problems, "facts", game.turn_facts, {
		"result": &"NO_ACTION_HUNTER", "resources_after": 857.0,
	})
	return _join(problems)


# --- A whole run ---

## The next action of a fixed policy that uses most of what the player can do.
func _policy(state: GameState) -> Array:
	var target: SignalData = state.current_signal
	if state.failure_choice_pending:
		var refusal := Strikes.failure_choice_refusal(state, EMERGENCY)
		return ["choose_after_failure",
				EMERGENCY if refusal == &"" and state.turn % 2 == 0 else &"WAIT_IT_OUT"]
	if state.active_event != null:
		return ["choose_anomaly", Anomalies.offered_choices(state)[0]]
	if state.turn == 2 and InternalSecurity.secret_police_refusal(state) == &"":
		return ["establish_secret_police"]
	if state.turn == 3 and Research.queue_refusal(state, STRIKE_LOGISTICS) == &"":
		return ["queue_research", STRIKE_LOGISTICS]
	if state.turn == 4 and state.scrambler_level == 0 \
			and InternalSecurity.scrambler_refusal(state) == &"":
		return ["upgrade_scramblers"]
	if state.turn % 5 == 0 and not state.analyzer_verified \
			and Analyzer.closed_refusal(state) == &"":
		return ["submit_analyzer_answer", target.signal_type]
	if state.turn % 3 == 0 and state.recon_states[&"STEALTH_PROBE"] == &"UNUSED" \
			and Reconnaissance.use_refusal(state, &"STEALTH_PROBE") == &"":
		return ["use_weapon", &"STEALTH_PROBE"]
	if (target.is_hunter or target.is_civilization) and state.turn % 4 != 0 \
			and Strikes.strike_refusal(state, REL) == &"":
		return ["use_weapon", REL]
	return ["take_no_action"]


## The rule of an action, called without Game. The facts are passed on only if given.
func _call_rule(state: GameState, rng: RandomNumberGenerator, action: Array,
		facts: TurnFacts = null) -> StringName:
	var more := [] if facts == null else [facts]
	match action[0]:
		"take_no_action":
			return Archive.take_no_action.callv([state, rng] + more)
		"use_weapon":
			if action[1] == &"STEALTH_PROBE":
				return Reconnaissance.use(state, action[1], rng)
			return Strikes.strike.callv([state, action[1], rng] + more)
		"choose_after_failure":
			return Strikes.choose_after_failure.callv([state, action[1], rng] + more)
		"choose_anomaly":
			return Anomalies.choose.callv([state, action[1], rng] + more)
		"emergency_teleport":
			return InternalSecurity.emergency_teleport.callv([state] + more)
		"queue_research":
			return Research.queue_research(state, action[1])
		"upgrade_scramblers":
			return InternalSecurity.upgrade_scramblers(state)
		"establish_secret_police":
			return InternalSecurity.establish_secret_police(state)
		"submit_analyzer_answer":
			return Analyzer.submit_answer(state, action[1])
	return &"UNKNOWN_ACTION"


## The first difference between the two runs, or "".
func _difference(game: Game, state: GameState, rng: RandomNumberGenerator) -> String:
	if game.state.log_entries != state.log_entries:
		return "the log differs"
	var got := game.state.snapshot()
	var expected := state.snapshot()
	for field in expected:
		if got[field] != expected[field]:
			return "%s: %s with Game, %s without" % [field, got[field], expected[field]]
	return "" if game.rng.state == rng.state else "rng.state differs"


func test_t18_a_run_is_the_same_without_game() -> String:
	var game_rng := RandomNumberGenerator.new()
	game_rng.seed = RUN_SEED
	var rng := RandomNumberGenerator.new()
	rng.seed = RUN_SEED
	var game := Game.new(game_rng)
	var state := GameState.new()
	game.new_game()
	Turn.new_game(state, rng)
	var problem := _difference(game, state, rng)
	if problem != "":
		return "New Game: " + problem
	var used := {}
	var start := [game.state.resources, game.state.detection, game.state.threats_remaining]
	for i in RUN_ACTIONS_MAX:
		if state.game_over:
			break
		var action := _policy(state)
		var label := "action %d, turn %d, %s: " % [i + 1, state.turn, action]
		var outcome := _call_rule(state, rng, action)
		Turn.after_action(state, outcome, rng)
		if game.callv(action[0], action.slice(1)) != outcome:
			return label + "another outcome than %s" % outcome
		problem = _difference(game, state, rng)
		if problem != "":
			return label + problem
		used[action[0]] = true
		var facts := game.turn_facts
		if (facts != null) != (outcome == &"NEXT_TURN" and not state.game_over):
			return label + "outcome %s, over %s, facts %s" % [outcome, state.game_over, facts]
		if facts == null:
			continue
		# Each turn's figures begin where those of the turn before it ended.
		if [facts.resources_before, facts.detection_before, facts.threats_before] != start:
			return label + "the figures before are not those of the turn's start"
		start = [facts.resources_after, facts.detection_after, facts.threats_after]
		if start != [state.resources, state.detection, state.threats_remaining]:
			return label + "the figures after are not those of the state"
	if not state.game_over:
		return "the run did not end"
	for method in ["take_no_action", "use_weapon", "choose_after_failure", "choose_anomaly",
			"submit_analyzer_answer"]:
		if not used.has(method):
			return "the run never used %s, ended on turn %d" % [method, state.turn]
	return "" if state.turn >= 20 else "the run ended on turn %d" % state.turn


# --- The source ---

func test_t19_the_rules_do_not_know_the_screen() -> String:
	var searched := 0
	for file in DirAccess.get_files_at(SIM_FOLDER):
		if not file.ends_with(".gd"):
			continue
		searched += 1
		if FileAccess.get_file_as_string(SIM_FOLDER.path_join(file)).contains("TurnReport"):
			return "%s names TurnReport" % file
	return "" if searched > 0 else "no file was searched"
