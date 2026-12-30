extends RefCounted
## Checks the anomalies and their choices against hub/specs/anomalies.md.
## T-numbers are that spec's tests. Expected ids and texts are literals copied from
## it. Every choice is resolved alone: nothing here starts the next turn.

const AnomaliesScript := preload("res://scripts/sim/anomalies.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const TYPES := [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]
const ALL_CHOICES := [&"INVESTIGATE", &"IGNORE", &"ATTACK", &"CONTACT", &"DESTROY"]
const OFFERED := {
	&"GHOST_SIGNAL": [&"INVESTIGATE", &"IGNORE"],
	&"SPY_PROBE": [&"ATTACK", &"IGNORE", &"CONTACT"],
	&"TOMB_WORLD": [&"DESTROY", &"IGNORE", &"INVESTIGATE"],
}
const PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]
const SAMPLES := 20000

const GHOST_DATA := "The ghost signal's data is available under Special Projects in Research."
const GHOST_IGNORED := "The anomalous signal is dismissed as a natural phenomenon."
const PROBE_ATTACKED := "You destroy the probe. The energy signature will increase your detection level."
const PROBE_IGNORED := "You choose to ignore the probe, hoping it is friendly... or blind."
const PROBE_CRISIS := "CRISIS! The probe broadcasts your location!"
const PROBE_NOTHING := "It seems nothing has come of it."
const PROBE_CONTACTED := "You send a simple, peaceful message to the probe..."
const PROBE_VANISHED := "The probe immediately accelerates and vanishes. Your message was not received... or was ignored."
const TOMB_DESTROYED := "You destroy the tomb world. The resulting subspace shockwave is... concerning."
const TOMB_DISASTER := "DISASTER! A chain reaction has destabilized your home system!"
const TOMB_IGNORED := "You leave the tomb world undisturbed."
const DETECTED_LINE := "DISASTER! A powerful civilization has detected you!"
const FIRST_CONTACT_LINE := "FIRST CONTACT! The probe responds with a message of peace."
const NEW_PATH_LINE := "A NEW PATH... Your teams retrieve the data core."

const READOUTS := {
	&"GHOST_SIGNAL": {
		"source": "Empty Space",
		"type": "Complex, repeating echo",
		"paragraph": "A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger.",
	},
	&"SPY_PROBE": {
		"source": "Near-System Object",
		"type": "Faint, repeating pattern",
		"paragraph": "A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile.",
	},
	&"TOMB_WORLD": {
		"source": "Subspace Anomaly",
		"type": "Gravitational Distortion",
		"paragraph": "A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky.",
	},
}
const GHOST_STAGE_1 := {
	"source": "Destroyed System",
	"type": "Decaying Echo",
	"paragraph": "Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched.",
}


## The anomaly with fixed fields, made without a roll or the code under test.
func _anomaly(type: StringName) -> SignalData:
	var result := SignalDataScript.new()
	result.is_event = true
	result.is_powerful = true
	result.anomaly_type = type
	match type:
		&"GHOST_SIGNAL":
			result.phase = &"ANOMALOUS"
			result.source = &"EMPTY_SPACE"
			result.signal_type = &"REPEATING_ECHO"
			result.distance = 100
		&"SPY_PROBE":
			result.phase = &"NEUTRAL"
			result.source = &"NEAR_SYSTEM"
			result.signal_type = &"SIMPLE"
			result.distance = 3
		&"TOMB_WORLD":
			result.phase = &"ANOMALOUS"
			result.source = &"SUBSPACE_ANOMALY"
			result.signal_type = &"NATURAL"
	return result


## Turn 12 with the anomaly on the scope, waiting. &"" puts nothing there.
func _state(type: StringName) -> GameState:
	var state := GameStateScript.new()
	state.turn = 12
	state.resources = 500.0
	state.threats_remaining = 10
	state.confirmed_strikes = 2
	state.add_log("An earlier line.")
	if type != &"":
		state.active_event = _anomaly(type)
		state.current_signal = state.active_event
	return state


func _add_hunter(state: GameState, on_scope: bool) -> void:
	var hunter := SignalDataScript.new()
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.distance = 40
	state.hunter_active = true
	state.hunter_signal = hunter
	state.hunter_turns_remaining = 10
	if on_scope:
		state.current_signal = hunter


func _ending(id: StringName, title: String, body: String, victory: bool) -> Dictionary:
	return {
		"game_over": true, "ending": id, "ending_title": title,
		"ending_body": body, "ending_victory": victory,
	}


func _gain(amount: int) -> Dictionary:
	return {
		"name": "ghost Investigate, gain %d" % amount,
		"type": &"GHOST_SIGNAL", "choice": &"INVESTIGATE",
		"draws": [{"randi": [100, 250], "in": [amount, amount]}],
		"lines": [
			"Probe reveals a destroyed system. Recovered %d resources from debris." % amount,
			GHOST_DATA,
		],
		"changes": {"resources": 500.0 + amount, "revealed_upgrades": {PROJECT: true}},
	}


## Every choice with every outcome, from _state(). "changes" are the only fields that
## may change, besides the log, the waiting anomaly and the ghost's stage.
func _cases() -> Array:
	var crisis := _ending(&"DETECTED", "Detected",
			"A superior civilization has fixed your coordinates. There is no second chance in the dark.",
			false)
	crisis["detection"] = 100.0
	return [
		# T14
		_gain(100), _gain(175), _gain(250),
		# T16
		{
			"name": "ghost Ignore", "type": &"GHOST_SIGNAL", "choice": &"IGNORE",
			"draws": [], "lines": [GHOST_IGNORED], "changes": {},
		},
		# T18
		{
			"name": "probe Attack", "type": &"SPY_PROBE", "choice": &"ATTACK",
			"draws": [], "lines": [PROBE_ATTACKED], "changes": {"detection": 15.0},
		},
		# T21
		{
			"name": "probe Ignore, crisis", "type": &"SPY_PROBE", "choice": &"IGNORE",
			"draws": [{"randf": [0.0, 0.1]}],
			"lines": [PROBE_IGNORED, PROBE_CRISIS, DETECTED_LINE], "changes": crisis,
		},
		# T22
		{
			"name": "probe Ignore, nothing", "type": &"SPY_PROBE", "choice": &"IGNORE",
			"draws": [{"randf": [0.1, 1.0]}],
			"lines": [PROBE_IGNORED, PROBE_NOTHING], "changes": {},
		},
		# T23
		{
			"name": "probe Contact, answered", "type": &"SPY_PROBE", "choice": &"CONTACT",
			"draws": [{"randf": [0.7, 1.0]}],
			"lines": [PROBE_CONTACTED, FIRST_CONTACT_LINE],
			"changes": _ending(&"FIRST_CONTACT", "First Contact",
					"The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
					true),
		},
		# T24
		{
			"name": "probe Contact, no answer", "type": &"SPY_PROBE", "choice": &"CONTACT",
			"draws": [{"randf": [0.0, 0.7]}],
			"lines": [PROBE_CONTACTED, PROBE_VANISHED], "changes": {},
		},
		# T27
		{
			"name": "tomb Destroy, disaster", "type": &"TOMB_WORLD", "choice": &"DESTROY",
			"draws": [{"randf": [0.0, 0.25]}],
			"lines": [TOMB_DESTROYED, TOMB_DISASTER], "changes": {"internal_stability": 30},
		},
		# T28: the prototype does not move on here.
		{
			"name": "tomb Destroy, no disaster", "type": &"TOMB_WORLD", "choice": &"DESTROY",
			"draws": [{"randf": [0.25, 1.0]}],
			"lines": [TOMB_DESTROYED], "changes": {},
		},
		# T31
		{
			"name": "tomb Ignore", "type": &"TOMB_WORLD", "choice": &"IGNORE",
			"draws": [], "lines": [TOMB_IGNORED], "changes": {},
		},
		# T32
		{
			"name": "tomb Investigate", "type": &"TOMB_WORLD", "choice": &"INVESTIGATE",
			"draws": [], "lines": [NEW_PATH_LINE],
			"changes": _ending(&"NEW_PATH", "A New Path",
					"The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
					true),
		},
	]


func _case(name: String) -> Dictionary:
	for case in _cases():
		if case["name"] == name:
			return case
	push_error("no case named %s" % name)
	return {}


## The case with other changes, for a state that differs from _state().
func _case_with(name: String, changes: Dictionary) -> Dictionary:
	var case := _case(name)
	case["changes"] = changes
	return case


func _ends_game(case: Dictionary) -> bool:
	return case["changes"].has("game_over")


## Resolves the case's choice on the state and compares the outcome, the whole
## state, the anomaly and the rolls made. Returns "" or what is wrong.
func _resolve(case: Dictionary, state: GameState) -> String:
	var rng := Helpers.rng_for(case["draws"])
	var replay := Helpers.rng_for(case["draws"])
	if rng == null:
		return "%s: no seed gives the draws" % case["name"]
	for draw in case["draws"]:
		if draw.has("randf"):
			replay.randf()
		else:
			replay.randi_range(draw["randi"][0], draw["randi"][1])

	var anomaly: SignalData = state.active_event
	var expected_anomaly := anomaly.to_dict()
	if case["type"] == &"GHOST_SIGNAL" and case["choice"] == &"INVESTIGATE":
		expected_anomaly["stage"] = 1
	var expected := state.snapshot()
	expected.merge(case["changes"], true)
	expected["active_event"] = null
	if state.current_signal == anomaly:
		expected["current_signal"] = expected_anomaly
	for line in case["lines"]:
		expected["log_entries"].append({"turn": 12, "message": line})

	var reason := AnomaliesScript.choice_refusal(state, case["choice"])
	if reason != &"":
		return "%s: refused with %s" % [case["name"], reason]
	var outcome := AnomaliesScript.choose(state, case["choice"], rng)
	var expected_outcome := &"GAME_OVER" if _ends_game(case) else &"NEXT_TURN"
	if outcome != expected_outcome:
		return "%s: returned %s" % [case["name"], outcome]
	var actual := state.snapshot()
	for field in expected:
		if actual[field] != expected[field]:
			return "%s: %s is %s, not %s" % [case["name"], field, actual[field], expected[field]]
	if anomaly.to_dict() != expected_anomaly:
		return "%s: the anomaly is %s" % [case["name"], anomaly.to_dict()]
	if rng.state != replay.state:
		return "%s: not exactly the rolls %s" % [case["name"], case["draws"]]
	if AnomaliesScript.offered_choices(state) != []:
		return "%s: choices are still offered" % case["name"]
	return ""


## "" if the choice is refused for the reason, with no roll and no change.
func _check_refused(state: GameState, choice: StringName, reason: StringName) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var rng_before := rng.state
	var before := state.snapshot()
	var waiting := state.active_event
	var actual := AnomaliesScript.choice_refusal(state, choice)
	if actual != reason:
		return "%s: the reason is '%s', not %s" % [choice, actual, reason]
	if state.snapshot() != before:
		return "%s: the query changed the state" % choice
	var outcome := AnomaliesScript.choose(state, choice, rng)
	if outcome != &"PLAYER_ACTS":
		return "%s: returned %s" % [choice, outcome]
	if state.snapshot() != before or state.active_event != waiting:
		return "%s: the state changed" % choice
	if rng.state != rng_before:
		return "%s: a roll was made" % choice
	return ""


## _check_refused for all five choices and an unknown one.
func _check_all_refused(state: GameState, reason: StringName) -> String:
	for choice in ALL_CHOICES + [&"UNKNOWN"]:
		var problem := _check_refused(state, choice, reason)
		if problem != "":
			return problem
	return ""


# T5
func test_roll_type_shares() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var counts := {&"GHOST_SIGNAL": 0, &"SPY_PROBE": 0, &"TOMB_WORLD": 0}
	for i in SAMPLES:
		counts[AnomaliesScript.roll_type(rng)] += 1
	for case in [
		[&"GHOST_SIGNAL", 0.5435, 0.015], [&"SPY_PROBE", 0.4348, 0.015], [&"TOMB_WORLD", 0.0217, 0.005],
	]:
		if not Helpers.share_ok(counts[case[0]], SAMPLES, case[1], case[2]):
			return "%s: %d of %d" % [case[0], counts[case[0]], SAMPLES]
	return ""


# R3
func test_roll_type_is_one_weighted_roll() -> String:
	for index in 3:
		var draws := [{"weighted": [0.5, 0.4, 0.02], "is": index}]
		var rng := Helpers.rng_for(draws)
		var replay := Helpers.rng_for(draws)
		replay.rand_weighted(PackedFloat32Array([0.5, 0.4, 0.02]))
		var type := AnomaliesScript.roll_type(rng)
		if type != TYPES[index]:
			return "index %d gave %s" % [index, type]
		if rng.state != replay.state:
			return "index %d: not exactly one roll" % index
	return ""


# T7, T9
func test_created_fields() -> String:
	for case in [
		[&"GHOST_SIGNAL", [80, 150], 100],
		[&"SPY_PROBE", [1, 5], 3],
		[&"TOMB_WORLD", [], 0],
	]:
		var draws := []
		if case[1] != []:
			draws = [{"randi": case[1], "in": [case[2], case[2]]}]
		var rng := Helpers.rng_for(draws)
		var replay := Helpers.rng_for(draws)
		if case[1] != []:
			replay.randi_range(case[1][0], case[1][1])
		var created := AnomaliesScript.create(case[0], rng).to_dict()
		var expected := {
			"is_hunter": false, "is_event": true, "threat_level": 0,
			"phase": &"", "source": &"", "signal_type": &"",
			"distance": case[2], "traits": [],
			"is_civilization": false, "is_threat": false, "is_powerful": true,
			"range_error": 0, "confidence": &"",
			"anomaly_type": case[0], "stage": 0,
		}
		# _anomaly holds the literals of the table in R4.
		for field in ["phase", "source", "signal_type"]:
			expected[field] = _anomaly(case[0]).get(field)
		for field in expected:
			if created[field] != expected[field]:
				return "%s: %s is %s, not %s" % [case[0], field, created[field], expected[field]]
		if rng.state != replay.state:
			return "%s: wrong number of rolls" % case[0]
	return ""


# T8
func test_created_distances() -> String:
	for case in [[&"GHOST_SIGNAL", 80, 150], [&"SPY_PROBE", 1, 5]]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 8
		var lowest := 1000
		var highest := -1000
		for i in SAMPLES:
			var distance := AnomaliesScript.create(case[0], rng).distance
			lowest = mini(lowest, distance)
			highest = maxi(highest, distance)
		if lowest != case[1] or highest != case[2]:
			return "%s: distances from %d to %d" % [case[0], lowest, highest]
	return ""


# R5, the part of T1 that needs no turn
func test_arrive() -> String:
	for case in [
		[&"GHOST_SIGNAL", "Anomalous signal detected: Ghost Signal"],
		[&"SPY_PROBE", "Anomalous signal detected: Spy Probe"],
		[&"TOMB_WORLD", "Anomalous signal detected: Tomb World"],
	]:
		var state := _state(&"")
		var anomaly := _anomaly(case[0])
		var expected := state.snapshot()
		expected["current_signal"] = anomaly.to_dict()
		expected["active_event"] = anomaly.to_dict()
		expected["log_entries"].append({"turn": 12, "message": case[1]})
		AnomaliesScript.arrive(state, anomaly)
		if state.current_signal != anomaly or state.active_event != anomaly:
			return "%s is not on the scope and waiting" % case[0]
		if state.snapshot() != expected:
			return "%s: the state is %s" % [case[0], state.snapshot()]
	return ""


# T10. readout takes no generator, so it can make no roll.
func test_readouts() -> String:
	for type in TYPES:
		var anomaly := _anomaly(type)
		var first := AnomaliesScript.readout(anomaly)
		if first != READOUTS[type]:
			return "%s: %s" % [type, first]
		first["source"] = "changed"
		if AnomaliesScript.readout(anomaly) != READOUTS[type]:
			return "%s: the second reading differs" % type
	var ghost := _anomaly(&"GHOST_SIGNAL")
	ghost.stage = 1
	return "" if AnomaliesScript.readout(ghost) == GHOST_STAGE_1 else "the stage 1 text is wrong"


# T11, without the descriptions, which Stage 1 does not have
func test_offered_choices() -> String:
	var labels := {
		&"INVESTIGATE": "Investigate", &"IGNORE": "Ignore", &"ATTACK": "Attack",
		&"CONTACT": "Contact", &"DESTROY": "Destroy",
	}
	for type in TYPES:
		var state := _state(type)
		var before := state.snapshot()
		var offered := AnomaliesScript.offered_choices(state)
		if offered != OFFERED[type]:
			return "%s offers %s" % [type, offered]
		for choice in offered:
			if Ids.ANOMALY_CHOICE_LABELS[choice] != labels[choice]:
				return "the label of %s is wrong" % choice
		offered.clear()
		if AnomaliesScript.offered_choices(state) != OFFERED[type]:
			return "%s: the list is not a copy" % type
		if state.snapshot() != before:
			return "%s: asking changed the state" % type
	return ""


func test_no_choices_offered() -> String:
	var over := _state(&"SPY_PROBE")
	over.game_over = true
	var pending := _state(&"SPY_PROBE")
	pending.failure_choice_pending = true
	var turn_zero := _state(&"SPY_PROBE")
	turn_zero.turn = 0
	for case in [
		["game over", over], ["choice pending", pending], ["turn 0", turn_zero],
		["no anomaly", _state(&"")], ["new GameState", GameStateScript.new()],
	]:
		if AnomaliesScript.offered_choices(case[1]) != []:
			return "%s: choices are offered" % case[0]
	return ""


# T14, T16, T18, T21 to T24, T27, T28, T31, T32, alone; and T40, with both archives
func test_every_choice_and_outcome() -> String:
	for case in _cases():
		for signatures in [0, 3]:
			var state := _state(case["type"])
			for i in signatures:
				state.archive[[&"NEUTRAL", [&"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET"][i], &"SIMPLE"]] = true
			var problem := _resolve(case, state)
			if problem != "":
				return "%d signatures: %s" % [signatures, problem]
	return ""


# T14, the readout after Investigate
func test_ghost_readout_after_investigate() -> String:
	var state := _state(&"GHOST_SIGNAL")
	AnomaliesScript.choose(state, &"INVESTIGATE", RandomNumberGenerator.new())
	if AnomaliesScript.readout(state.current_signal) != GHOST_STAGE_1:
		return "the readout is not the stage 1 text"
	return ""


# T17
func test_ghost_project_already_known() -> String:
	var revealed := _state(&"GHOST_SIGNAL")
	revealed.revealed_upgrades[PROJECT] = true
	var owned := _state(&"GHOST_SIGNAL")
	owned.revealed_upgrades[PROJECT] = true
	owned.owned_upgrades[PROJECT] = true
	for state in [revealed, owned]:
		var problem := _resolve(_case_with("ghost Investigate, gain 175", {"resources": 675.0}), state)
		if problem != "":
			return problem
	return ""


# T18
func test_attack_detection() -> String:
	for case in [[0.0, 15.0], [84.0, 99.0], [85.0, 100.0], [95.0, 100.0]]:
		var state := _state(&"SPY_PROBE")
		state.detection = case[0]
		var problem := _resolve(_case_with("probe Attack", {"detection": case[1]}), state)
		if problem != "":
			return "from %s: %s" % [case[0], problem]
	return ""


# T19
func test_attack_ignores_improved_cloaking() -> String:
	var state := _state(&"SPY_PROBE")
	state.owned_upgrades[[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]] = true
	return _resolve(_case("probe Attack"), state)


# Edge case 13, set directly, as play cannot reach it: the crisis runs the whole check.
func test_crisis_without_threats_is_a_victory() -> String:
	var state := _state(&"SPY_PROBE")
	state.threats_remaining = 0
	var outcome := AnomaliesScript.choose(state, &"IGNORE", Helpers.rng_for([{"randf": [0.0, 0.1]}]))
	if outcome != &"GAME_OVER" or state.ending != &"MISSION_COMPLETE":
		return "returned %s with the ending '%s'" % [outcome, state.ending]
	return ""


# R7: apart from the crisis, no choice runs the ending check.
func test_other_choices_make_no_ending_check() -> String:
	for case in _cases():
		if _ends_game(case):
			continue
		var state := _state(case["type"])
		state.threats_remaining = 0
		var problem := _resolve(case, state)
		if problem != "":
			return problem
	return ""


# T25
func test_contact_in_a_damaged_universe() -> String:
	var case := _case("probe Contact, no answer")
	case["draws"] = [{"randf": [0.7, 1.0]}]
	var state := _state(&"SPY_PROBE")
	state.universe_stability = 99
	return _resolve(case, state)


# T26
func test_shares_of_the_outcomes() -> String:
	for case in [
		["crisis", &"SPY_PROBE", &"IGNORE", 100, 0.10, 0.01],
		["First Contact at 100", &"SPY_PROBE", &"CONTACT", 100, 0.30, 0.015],
		["First Contact at 99", &"SPY_PROBE", &"CONTACT", 99, 0.0, 0.0],
		["disaster", &"TOMB_WORLD", &"DESTROY", 100, 0.25, 0.015],
	]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 26
		var count := 0
		for i in SAMPLES:
			var state := _state(case[1])
			state.universe_stability = case[3]
			AnomaliesScript.choose(state, case[2], rng)
			if state.game_over or state.internal_stability < 80:
				count += 1
		if not Helpers.share_ok(count, SAMPLES, case[4], case[5]):
			return "%s: %d of %d" % [case[0], count, SAMPLES]
	return ""


# T29
func test_disaster_stops_at_zero() -> String:
	for stability in [50, 20]:
		var state := _state(&"TOMB_WORLD")
		state.internal_stability = stability
		var problem := _resolve(_case_with("tomb Destroy, disaster", {"internal_stability": 0}), state)
		if problem != "":
			return "from %d: %s" % [stability, problem]
	return ""


# T33, without starting a turn. Fails on the prototype, which still takes choices.
func test_every_choice_is_refused_after_an_ending() -> String:
	var endings := 0
	for case in _cases():
		if not _ends_game(case):
			continue
		endings += 1
		var state := _state(case["type"])
		var anomaly := state.active_event
		AnomaliesScript.choose(state, case["choice"], Helpers.rng_for(case["draws"]))
		# As the game leaves it, then with the anomaly put back as if it still waited.
		for waiting in [null, anomaly]:
			state.active_event = waiting
			if AnomaliesScript.offered_choices(state) != []:
				return "%s: choices are offered" % case["name"]
			var problem := _check_all_refused(state, &"GAME_OVER")
			if problem != "":
				return "%s: %s" % [case["name"], problem]
	return "" if endings == 3 else "%d endings were tried, not 3" % endings


# T34
func test_choices_not_offered_are_refused() -> String:
	for type in TYPES:
		for choice in ALL_CHOICES + [&"UNKNOWN", &""]:
			if choice in OFFERED[type]:
				continue
			var problem := _check_refused(_state(type), choice, &"NOT_OFFERED")
			if problem != "":
				return "%s: %s" % [type, problem]
	return ""


# T35
func test_refused_without_an_anomaly() -> String:
	var ordinary := _state(&"")
	ordinary.current_signal = SignalDataScript.new()
	for state in [ordinary, _state(&"")]:
		var problem := _check_all_refused(state, &"NO_ANOMALY")
		if problem != "":
			return problem
	return ""


# T36
func test_the_same_choice_twice() -> String:
	for case in _cases():
		if _ends_game(case):
			continue
		var state := _state(case["type"])
		AnomaliesScript.choose(state, case["choice"], Helpers.rng_for(case["draws"]))
		var problem := _check_refused(state, case["choice"], &"NO_ANOMALY")
		if problem != "":
			return "%s: %s" % [case["name"], problem]
	return ""


# T37
func test_refused_while_a_failed_strike_choice_is_pending() -> String:
	for type in TYPES:
		var state := _state(type)
		state.failure_choice_pending = true
		state.failed_weapon = &"RELATIVISTIC_STRIKE"
		var problem := _check_all_refused(state, &"CHOICE_PENDING")
		if problem != "":
			return "%s: %s" % [type, problem]
	return ""


func test_refused_before_the_first_new_game() -> String:
	var with_anomaly := _state(&"SPY_PROBE")
	with_anomaly.turn = 0
	for state in [GameStateScript.new(), with_anomaly]:
		var problem := _check_all_refused(state, &"GAME_OVER")
		if problem != "":
			return problem
	return ""


# R7: the order of the checks, where more than one holds.
func test_order_of_the_refusals() -> String:
	var pending_without_anomaly := _state(&"")
	pending_without_anomaly.failure_choice_pending = true
	var over_and_pending := _state(&"SPY_PROBE")
	over_and_pending.failure_choice_pending = true
	over_and_pending.game_over = true
	for case in [
		[pending_without_anomaly, &"NO_ANOMALY"],
		[over_and_pending, &"GAME_OVER"],
	]:
		var problem := _check_all_refused(case[0], case[1])
		if problem != "":
			return problem
	return ""


# T38. Fails on the prototype, whose flag is shared by all games.
func test_reveal_belongs_to_one_game() -> String:
	var first := _state(&"GHOST_SIGNAL")
	var second := _state(&"GHOST_SIGNAL")
	AnomaliesScript.choose(first, &"INVESTIGATE", RandomNumberGenerator.new())
	if not first.revealed_upgrades.has(PROJECT):
		return "not revealed in the first game"
	if second.revealed_upgrades.has(PROJECT):
		return "revealed in the second game"
	if GameStateScript.new().revealed_upgrades.has(PROJECT):
		return "revealed in a new game"
	return ""


# T41, up to the next turn. _resolve finds any change to the Hunter's fields.
func test_same_effects_with_a_hunter() -> String:
	for case in _cases():
		for on_scope in [false, true]:
			var state := _state(case["type"])
			_add_hunter(state, on_scope)
			if AnomaliesScript.offered_choices(state) != OFFERED[case["type"]]:
				return "%s: the anomaly's choices are not offered" % case["name"]
			var problem := _resolve(case, state)
			if problem != "":
				return "Hunter on the scope %s: %s" % [on_scope, problem]
	return ""


# T45. The answers go through the game's own action.
func test_the_analyzer_is_closed_on_an_anomaly() -> String:
	for type in TYPES:
		for pending in [false, true]:
			var game := Game.new(RandomNumberGenerator.new())
			game.rng.seed = 5
			var state := _state(type)
			game.state = state
			# A project that a right answer would finish.
			state.current_research = [&"RELATIVISTIC_STRIKE", &"PRECISION"]
			state.research_progress = 2
			state.analyzer_attempts_left = 2
			state.analyzer_verified = false
			if pending:
				state.failure_choice_pending = true
				state.failed_weapon = &"RELATIVISTIC_STRIKE"
			var expected := &"CHOICE_PENDING" if pending else &"ANOMALY_WAITING"
			var waiting := state.active_event
			var own: StringName = state.current_signal.signal_type
			for answer: StringName in [own, &"COMPLEX"]:
				var label := "%s, choice pending %s, %s" % [type, pending, answer]
				var before := state.snapshot()
				var rolls := game.rng.state
				var reason := Analyzer.answer_refusal(state, answer)
				if reason != expected:
					return "%s: the reason is '%s', not %s" % [label, reason, expected]
				var outcome := game.submit_analyzer_answer(answer)
				if outcome != &"PLAYER_ACTS":
					return "%s: returned %s" % [label, outcome]
				if state.snapshot() != before:
					return "%s: the state changed" % label
				if state.active_event != waiting or state.current_signal != waiting:
					return "%s: the anomaly is no longer waiting" % label
				if game.rng.state != rolls:
					return "%s: a roll was made" % label
	return ""


# T43. The exact words are checked by _resolve and test_arrive.
func test_log_lines_are_plain() -> String:
	var messages := []
	for case in _cases():
		var state := _state(&"")
		AnomaliesScript.arrive(state, _anomaly(case["type"]))
		AnomaliesScript.choose(state, case["choice"], Helpers.rng_for(case["draws"]))
		for entry in state.log_entries:
			messages.append(entry["message"])
	for line in [
		GHOST_DATA, GHOST_IGNORED, PROBE_ATTACKED, PROBE_IGNORED, PROBE_CRISIS, PROBE_NOTHING,
		PROBE_CONTACTED, PROBE_VANISHED, TOMB_DESTROYED, TOMB_DISASTER, TOMB_IGNORED,
		DETECTED_LINE, FIRST_CONTACT_LINE, NEW_PATH_LINE,
	]:
		if not messages.has(line):
			return "never logged: %s" % line
	for message in messages:
		if message.contains("<") or message.contains("["):
			return "markup in: %s" % message
	return ""
