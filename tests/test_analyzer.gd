extends RefCounted
## Checks the frequency analyzer. test_t* are the tests of hub/specs/analyzer.md by
## number, test_turn_t* those of hub/specs/turn_and_endings.md that concern an answer.
## Expected numbers and texts are literals copied from the specs.
##
## Elsewhere: T39 in test_sources.gd, the constants of T1 also in test_balance.gd; of
## turn_and_endings.md T1, T2, T10 and T51 in test_turn.gd, T59 in test_sources.gd, T60 and
## the spectra of T58 in test_full_run.gd.

const AnalyzerScript := preload("res://scripts/sim/analyzer.gd")
const GameScript := preload("res://scripts/sim/game.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const LOGISTICS := [&"RELATIVISTIC_STRIKE", &"LOGISTICS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]
const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

const LABELS := {
	&"NATURAL": "Natural noise", &"SIMPLE": "Simple pulse", &"COMPLEX": "Complex beat",
	&"MATHEMATICAL": "Stepped math", &"BROADCAST": "Broadcast", &"REPEATING_ECHO": "Echo decay",
}
const PROFILES := {
	&"NATURAL": [45, 62, 38, 71, 55, 48, 66, 42, 58, 50],
	&"SIMPLE": [88, 18, 22, 20, 85, 15, 18, 22, 82, 20],
	&"COMPLEX": [35, 72, 40, 68, 45, 70, 38, 65, 42, 36],
	&"MATHEMATICAL": [15, 78, 12, 80, 14, 82, 16, 79, 13, 18],
	&"BROADCAST": [28, 38, 55, 62, 92, 60, 54, 40, 30, 25],
	&"REPEATING_ECHO": [90, 48, 28, 18, 12, 8, 6, 5, 5, 5],
}
## The five that ordinary signals have, with their display names.
const ORDINARY := {
	&"NATURAL": "Natural phenomena", &"SIMPLE": "Simple repeating pattern",
	&"COMPLEX": "Complex modulation", &"MATHEMATICAL": "Mathematical sequences",
	&"BROADCAST": "Directed broadcast",
}

const RIGHT := &"MATHEMATICAL"
const WRONG := &"SIMPLE"

const SUCCESS := "Decipher success. Pattern matches %s."
const CIVILIZATION := "Verified technosignature — artificial origin confirmed."
const MISMATCH := "Decipher mismatch — spectrogram does not fit that class. +10 detection."
const EXHAUSTED := "Analyzer exhausted on this signature."
const PRECISION_DONE := "Research complete: Precision."
const GHOST_DONE := "Research complete: Decode Ghost Signal."
const NEMESIS := "The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked."
const DISASTER := "DISASTER! A powerful civilization has detected you!"
const VICTORY := "VICTORY! All imminent threats neutralized."
const HEADING := "── DECIPHERED INTELLIGENCE ──"
const UNRESOLVED := "unresolved"

## What the ending Detected changes in the state, apart from the log.
const DETECTED := {
	"game_over": true, "ending": &"DETECTED", "ending_title": "Detected", "ending_victory": false,
	"ending_body": "A superior civilization has fixed your coordinates. There is no second chance in the dark.",
	"detection": 100.0,
}

## Where a spec says "any seed", this many are tried, from 1.
const ANY_SEEDS := 20

## Every text seen, as a set. The last test reads it.
var _texts := {}


# --- Set-up ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## The signal M of the spec: its worked example.
func _m(type: StringName = &"MATHEMATICAL") -> SignalData:
	var result := SignalDataScript.new()
	result.phase = &"BLUE_SHIFT"
	result.source = &"HABITABLE_PLANET"
	result.signal_type = type
	result.distance = 42
	result.threat_level = 57
	result.range_error = 3
	result.confidence = &"MODERATE"
	result.is_civilization = type in [&"COMPLEX", &"MATHEMATICAL", &"BROADCAST"]
	return result


## The signal G of the spec.
func _g() -> SignalData:
	var result := _m(&"NATURAL")
	result.source = &"GAS_GIANT"
	return result


## The second worked example: the largest seed and the most noise.
func _far() -> SignalData:
	var result := _m(&"BROADCAST")
	result.phase = &"NEUTRAL"
	result.source = &"BINARY_SYSTEM"
	result.distance = 100
	result.threat_level = 100
	result.range_error = 8
	result.is_civilization = false
	return result


func _hunter() -> SignalData:
	var result := _m()
	result.is_hunter = true
	result.is_threat = true
	result.is_powerful = true
	return result


func _anomaly(type: StringName) -> SignalData:
	return Anomalies.create(type, _rng(1))


## A game in the start state of analyzer.md, with other values for the given fields.
func _game(target: SignalData, fields := {}, seed_value := 1) -> Game:
	var game := GameScript.new(_rng(seed_value))
	var state := game.state
	state.turn = 6
	state.detection = 20.0
	state.resources = 500.0
	state.current_signal = target
	state.current_estimate = &"MODERATE"
	for field in fields:
		state.set(field, fields[field])
	return game


## A game in the start state of turn_and_endings.md.
func _turn_game(target: SignalData, fields := {}, seed_value := 1) -> Game:
	var start := {
		"turn": 12, "detection": 0.0, "resources": 850.0, "internal_stability": 100,
		"secret_police_active": true,
	}
	start.merge(fields, true)
	return _game(target, start, seed_value)


## The target of turn_and_endings.md T16: a Relativistic Strike hits it at 100%.
func _hostile(powerful := false, traits: Array[StringName] = [&"FRAGILE"]) -> SignalData:
	var result := _m(&"BROADCAST")
	result.distance = 50
	result.is_threat = true
	result.is_powerful = powerful
	result.traits = traits
	return result


func _researching(project: Array, progress: int, more := {}) -> Dictionary:
	var result := {"current_research": project.duplicate(), "research_progress": progress}
	if project == GHOST_PROJECT:
		result["revealed_upgrades"] = {GHOST_PROJECT.duplicate(): true}
	result.merge(more, true)
	return result


func _all_upgrades() -> Dictionary:
	var result := {}
	for upgrade in Balance.UPGRADE_TREE:
		result[[upgrade["group"], upgrade["id"]]] = true
	return result


# --- Checks. Each adds what is wrong to problems. ---

func _same(problems: Array, what: String, got: Variant, expected: Variant) -> void:
	var equal: bool = is_equal_approx(got, expected) if got is float and expected is float \
			else got == expected
	if not equal:
		problems.append("%s: got %s, expected %s" % [what, got, expected])


func _result(problems: Array) -> String:
	return "; ".join(problems)


## The whole state and the generator's. Also collects the texts the player can see.
func _snapshot(game: Game) -> Dictionary:
	var state := game.state
	for entry in state.log_entries:
		_texts[entry["message"]] = true
	_texts[state.ending_title] = true
	_texts[state.ending_body] = true
	for value in AnalyzerScript.verified_block(state).values():
		_texts[str(value)] = true
	for answer in AnalyzerScript.view(state)["answers"]:
		_texts[answer["label"]] = true
	var result := state.snapshot()
	result["rng.state"] = game.rng.state
	return result


## Compares the game with an earlier snapshot. Exactly the fields given have changed, to
## these values, and exactly these lines were logged since, on the same turn.
func _changed(problems: Array, label: String, game: Game, before: Dictionary,
		changes := {}, lines := []) -> void:
	var expected := before.duplicate(true)
	expected.merge(changes, true)
	for line in lines:
		expected["log_entries"].append({"turn": before["turn"], "message": line})
	var after := _snapshot(game)
	for field in expected:
		_same(problems, "%s: %s" % [label, field], after[field], expected[field])


## Submits an answer through the game, and checks the outcome and all that it changes.
func _answer(problems: Array, label: String, game: Game, answer: StringName,
		outcome: StringName, changes := {}, lines := []) -> void:
	var before := _snapshot(game)
	_same(problems, label + ": outcome", game.submit_analyzer_answer(answer), outcome)
	_changed(problems, label, game, before, changes, lines)


## The analyzer is closed for this reason, and any answer is refused and changes nothing.
func _closed(problems: Array, label: String, game: Game, refusal: StringName) -> void:
	var before := _snapshot(game)
	var view := AnalyzerScript.view(game.state)
	_same(problems, label + ": refusal", view["refusal"], refusal)
	_same(problems, label + ": open", view["is_open"], false)
	_same(problems, label + ": bands", view["bands"], [])
	_same(problems, label + ": number of answers", view["answers"].size(), 6)
	_changed(problems, label + ": view", game, before)
	for answer: StringName in LABELS:
		_same(problems, "%s: refusal of %s" % [label, answer],
				AnalyzerScript.answer_refusal(game.state, answer), refusal)
		_answer(problems, "%s: %s" % [label, answer], game, answer, &"PLAYER_ACTS")


func _open(problems: Array, label: String, game: Game, attempts: int) -> void:
	var view := AnalyzerScript.view(game.state)
	_same(problems, label + ": refusal", view["refusal"], &"")
	_same(problems, label + ": open", view["is_open"], true)
	_same(problems, label + ": attempts left", view["attempts_left"], attempts)
	_same(problems, label + ": bands", view["bands"],
			AnalyzerScript.spectrum(game.state.current_signal, 3 - attempts))


func _block(type_name: String, civilization: bool) -> Dictionary:
	return {
		"heading": HEADING, "modulation": type_name, "is_civilization": civilization,
		"technosignature": "CONFIRMED — artificial origin" if civilization \
				else "NOT DETECTED — natural",
	}


## The base readout of the signal on the scope. Also collects its texts.
func _readout(state: GameState) -> Dictionary:
	var result := Signals.readout(state.current_signal,
			Archive.is_catalogued(state, state.current_signal), state.current_estimate,
			state.analyzer_verified)
	for value in result.values():
		_texts[str(value)] = true
	return result


## What the base readout gives as the modulation family.
func _modulation(problems: Array, label: String, game: Game, expected: String) -> void:
	_same(problems, label + ": modulation family", _readout(game.state)["modulation_family"], expected)


func _is_ordinary(state: GameState) -> bool:
	return not state.current_signal.is_event and not state.current_signal.is_hunter


## 2,000 ordinary signals from a generator with seed 55.
func _many_signals() -> Array[SignalData]:
	var rng := _rng(55)
	var result: Array[SignalData] = []
	for i in 2000:
		result.append(Signals.generate(rng))
	return result


# --- The spectrum (R3 to R6) ---

func test_t1_profiles_answers_and_order() -> String:
	var problems := []
	_same(problems, "profiles", Balance.SPECTRUM_PROFILES, PROFILES)
	_same(problems, "order of the profiles", Balance.SPECTRUM_PROFILES.keys(), PROFILES.keys())
	_same(problems, "ids", AnalyzerScript.ANSWER_LABELS.keys(), LABELS.keys())
	var answers := []
	for id in LABELS:
		answers.append({"id": id, "label": LABELS[id]})
	_same(problems, "answers of the view", AnalyzerScript.view(_game(_m()).state)["answers"], answers)
	for constant in [
		["attempts", Balance.DECIPHER_ATTEMPTS_PER_SIGNAL, 2],
		["detection", Balance.DECIPHER_FAIL_DETECTION, 10],
		["noise base", Balance.SPECTRUM_NOISE_BASE, 12],
		["noise factor", Balance.SPECTRUM_NOISE_DISTANCE_FACTOR, 3],
		["noise divisor", Balance.SPECTRUM_NOISE_DISTANCE_DIVISOR, 10],
		["band minimum", Balance.SPECTRUM_BAND_MIN, 5],
		["band maximum", Balance.SPECTRUM_BAND_MAX, 100],
	]:
		_same(problems, constant[0], constant[1], constant[2])
	return _result(problems)


func test_t2_noise() -> String:
	var problems := []
	var expected := {1: 12, 3: 12, 4: 13, 10: 15, 50: 27, 99: 41, 100: 42}
	for distance in expected:
		_same(problems, "distance %d" % distance, AnalyzerScript.noise(distance), expected[distance])
	return _result(problems)


func test_t3_seeds() -> String:
	var problems := []
	_same(problems, "M, attempt 1", AnalyzerScript.spectrum_seed(_m(), 1), 2322654)
	_same(problems, "M, attempt 2", AnalyzerScript.spectrum_seed(_m(), 2), 2322655)
	_same(problems, "far, attempt 1", AnalyzerScript.spectrum_seed(_far(), 1), 50999998)
	_same(problems, "far, attempt 2", AnalyzerScript.spectrum_seed(_far(), 2), 50999999)
	var first := _m(&"NATURAL")
	first.distance = 1
	first.threat_level = 1
	first.range_error = -8
	first.confidence = &"HIGH"
	_same(problems, "every index 0", AnalyzerScript.spectrum_seed(first, 1), 0)
	return _result(problems)


func test_t4_what_each_field_adds_to_the_seed() -> String:
	var problems := []
	# M has the last confidence, so there the index falls.
	for case in [
		["phase", &"RED_SHIFT", 17000000], ["source", &"GAS_GIANT", 3400000],
		["signal_type", &"BROADCAST", 680000], ["distance", 43, 6800], ["threat_level", 58, 68],
		["range_error", 4, 4], ["confidence", &"HIGH", -2], ["is_powerful", true, 0],
	]:
		var changed := _m()
		changed.set(case[0], case[1])
		_same(problems, case[0], AnalyzerScript.spectrum_seed(changed, 1) - 2322654, case[2])
	var with_traits := _m()
	with_traits.traits.append_array([&"FRAGILE", &"HIVE_MIND"])
	_same(problems, "traits", AnalyzerScript.spectrum_seed(with_traits, 1), 2322654)
	return _result(problems)


## Compares the draws, the held values and the bands of both attempts.
func _check_example(target: SignalData, attempts: Array) -> String:
	var problems := []
	for i in 2:
		var label := "attempt %d" % (i + 1)
		var held: Array = attempts[i]["held"]
		var draws := AnalyzerScript.draws(target, i + 1)
		_same(problems, label + ": draws", draws, attempts[i]["draws"])
		_same(problems, label + ": held", AnalyzerScript.held_values(target.signal_type, draws), held)
		var bands := AnalyzerScript.spectrum(target, i + 1)
		if bands.size() != 10:
			return "%s has %d bands" % [label, bands.size()]
		for band in 10:
			if absf(bands[band] - held[band] / float(attempts[i]["largest"])) > 0.000001:
				problems.append("%s: band %d is %s" % [label, band + 1, bands[band]])
	return _result(problems)


func test_t5_worked_example() -> String:
	return _check_example(_m(), [{
		"draws": [14, 20, 4, 14, 4, 13, -14, -5, 22, -15],
		"held": [29, 98, 16, 94, 18, 95, 5, 74, 35, 5], "largest": 98,
	}, {
		"draws": [-6, 12, 15, 17, 8, -19, 6, -6, 17, 3],
		"held": [9, 90, 27, 97, 22, 63, 22, 73, 30, 21], "largest": 97,
	}])


func test_t6_second_worked_example() -> String:
	return _check_example(_far(), [{
		"draws": [-7, -15, 21, -30, 1, -39, -16, -29, 30, 40],
		"held": [21, 23, 76, 32, 93, 21, 38, 11, 60, 65], "largest": 93,
	}, {
		"draws": [33, -19, 10, -22, -32, -28, 40, -31, -20, 39],
		"held": [61, 19, 65, 40, 60, 32, 94, 9, 10, 64], "largest": 94,
	}])


func test_t7_t9_limits_and_a_fresh_second_reading() -> String:
	for target in _many_signals():
		var limit := AnalyzerScript.noise(target.distance)
		for attempt in [1, 2]:
			var draws := AnalyzerScript.draws(target, attempt)
			var bands := AnalyzerScript.spectrum(target, attempt)
			if draws.size() != 10 or draws.min() < -limit or draws.max() > limit:
				return "attempt %d of %s: draws %s" % [attempt, target.to_dict(), draws]
			if bands.size() != 10 or bands.min() <= 0.0 or bands.max() != 1.0:
				return "attempt %d of %s: bands %s" % [attempt, target.to_dict(), bands]
		if AnalyzerScript.spectrum(target, 1) == AnalyzerScript.spectrum(target, 2):
			return "both attempts are the same for %s" % target.to_dict()
	return ""


func test_t8_values_are_held() -> String:
	var problems := []
	var up: Array[int] = [0, 0, 0, 0, 42, 0, 0, 0, 0, 0]
	var down: Array[int] = [0, 0, -42, 0, 0, 0, 0, 0, 0, 0]
	_same(problems, "up", AnalyzerScript.held_values(&"BROADCAST", up),
			[28, 38, 55, 62, 100, 60, 54, 40, 30, 25])
	_same(problems, "down", AnalyzerScript.held_values(&"NATURAL", down),
			[45, 62, 5, 71, 55, 48, 66, 42, 58, 50])
	return _result(problems)


func test_t10_asking_changes_nothing() -> String:
	var problems := []
	var game := _game(_m())
	var before := _snapshot(game)
	var first := AnalyzerScript.view(game.state)
	for i in 99:
		_same(problems, "view %d" % (i + 2), AnalyzerScript.view(game.state), first)
	_same(problems, "bands", first["bands"], AnalyzerScript.spectrum(_m(), 1))
	_changed(problems, "after 100 views", game, before)
	return _result(problems)


func test_t11_same_spectrum_in_every_game() -> String:
	var problems := []
	var views := []
	for seed_value in [1, 2]:
		views.append(AnalyzerScript.view(_game(_m(), {}, seed_value).state))
	_same(problems, "views", views[0], views[1])
	_same(problems, "number of bands", views[0]["bands"].size(), 10)
	return _result(problems)


func test_t12_a_game_with_right_answers_goes_as_one_without() -> String:
	var problems := []
	var answered := 0
	for seed_value in range(1, 11):
		var games: Array[Game] = [GameScript.new(_rng(seed_value)), GameScript.new(_rng(seed_value))]
		for game in games:
			game.new_game()
		for i in 20:
			var state := games[0].state
			if state.game_over:
				break
			if _is_ordinary(state) and state.active_event == null:
				AnalyzerScript.view(state)
				games[0].submit_analyzer_answer(state.current_signal.signal_type)
				answered += 1
				_same(problems, "verified", state.analyzer_verified, true)
			for game in games:
				if game.state.active_event != null:
					game.choose_anomaly(&"IGNORE")
				else:
					game.take_no_action()
			var label := "seed %d, turn %d: " % [seed_value, state.turn]
			var snapshots := [_snapshot(games[0]), _snapshot(games[1])]
			for field in ["rng.state", "turn", "current_signal", "detection", "resources"]:
				_same(problems, label + field, snapshots[0][field], snapshots[1][field])
	_same(problems, "enough answers", answered > 50, true)
	return _result(problems)


# --- A right answer (R8, R11) ---

func test_t13_right_answer() -> String:
	var problems := []
	var game := _game(_m())
	_same(problems, "block before", AnalyzerScript.verified_block(game.state), {})
	_modulation(problems, "before", game, UNRESOLVED)
	var readout := _readout(game.state)
	_answer(problems, "right", game, RIGHT, &"PLAYER_ACTS", {"analyzer_verified": true},
			[SUCCESS % "Mathematical sequences", CIVILIZATION])
	_same(problems, "attempts", game.state.analyzer_attempts_left, 2)
	_same(problems, "block", AnalyzerScript.verified_block(game.state),
			_block("Mathematical sequences", true))
	# The modulation family is all that changes in the base readout.
	readout["modulation_family"] = "Mathematical sequences"
	_same(problems, "readout", _readout(game.state), readout)
	return _result(problems)


func test_t14_right_answer_on_a_natural_source() -> String:
	var problems := []
	var game := _game(_g())
	_answer(problems, "right", game, &"NATURAL", &"PLAYER_ACTS", {"analyzer_verified": true},
			["Decipher success. Pattern matches Natural phenomena."])
	_same(problems, "block", AnalyzerScript.verified_block(game.state),
			_block("Natural phenomena", false))
	return _result(problems)


func test_t15_every_modulation() -> String:
	var problems := []
	for type: StringName in ORDINARY:
		var target := _m(type)
		target.is_civilization = true
		var game := _game(target)
		_modulation(problems, "%s, before" % type, game, UNRESOLVED)
		_answer(problems, type, game, type, &"PLAYER_ACTS", {"analyzer_verified": true},
				[SUCCESS % ORDINARY[type], CIVILIZATION])
		_same(problems, "%s: block" % type, AnalyzerScript.verified_block(game.state),
				_block(ORDINARY[type], true))
		_modulation(problems, "%s, after" % type, game, ORDINARY[type])
	return _result(problems)


# R11: only for the ordinary signal on the scope.
func test_block_is_empty_for_anything_but_an_ordinary_signal() -> String:
	var problems := []
	for target in [null, _hunter(), _anomaly(&"GHOST_SIGNAL")]:
		var game := _game(target, {"analyzer_verified": true})
		_same(problems, "block", AnalyzerScript.verified_block(game.state), {})
	return _result(problems)


# R5: no spectrum is made for a Hunter or an anomaly.
func test_no_spectrum_for_anything_but_an_ordinary_signal() -> String:
	var problems := []
	for target in [_hunter(), _anomaly(&"SPY_PROBE")]:
		_same(problems, "spectrum", AnalyzerScript.spectrum(target, 1), [])
	return _result(problems)


func test_t16_right_answer_moves_research_on() -> String:
	var problems := []
	for progress in [0, 1]:
		_answer(problems, "progress %d" % progress, _game(_m(), _researching(PRECISION, progress)),
				RIGHT, &"PLAYER_ACTS", {"analyzer_verified": true, "research_progress": progress + 1},
				[SUCCESS % "Mathematical sequences", CIVILIZATION])
	return _result(problems)


func test_t17_right_answer_finishes_a_project() -> String:
	var problems := []
	var game := _game(_m(), _researching(PRECISION, 2, {"research_queue": [LOGISTICS.duplicate()]}))
	var strike := &"RELATIVISTIC_STRIKE"
	_same(problems, "effectiveness before",
			WeaponMath.effectiveness(game.state, strike, game.state.current_signal), 90)
	_answer(problems, "right", game, RIGHT, &"PLAYER_ACTS", {
		"analyzer_verified": true, "owned_upgrades": {PRECISION: true},
		"current_research": LOGISTICS, "research_progress": 0, "research_queue": [],
	}, [SUCCESS % "Mathematical sequences", CIVILIZATION, PRECISION_DONE])
	_same(problems, "turn", game.state.turn, 6)
	_same(problems, "bonus", WeaponMath.effectiveness_bonus(strike, game.state.owned_upgrades), 12)
	# 90 + 12, cut to 100. With a powerful signal in its place, 60 + 12.
	_same(problems, "effectiveness after",
			WeaponMath.effectiveness(game.state, strike, game.state.current_signal), 100)
	game.state.current_signal.is_powerful = true
	_same(problems, "effectiveness if powerful",
			WeaponMath.effectiveness(game.state, strike, game.state.current_signal), 72)
	return _result(problems)


func test_t18_right_answer_finishes_the_ghost_project() -> String:
	var problems := []
	_answer(problems, "right", _game(_m(), _researching(GHOST_PROJECT, 2, {"threats_remaining": 3})),
			RIGHT, &"PLAYER_ACTS", {
				"analyzer_verified": true, "owned_upgrades": {GHOST_PROJECT: true},
				"current_research": [], "research_progress": 0, "threats_remaining": 4,
			}, [SUCCESS % "Mathematical sequences", CIVILIZATION, GHOST_DONE, NEMESIS])
	return _result(problems)


func test_t19_right_answer_at_full_detection() -> String:
	var problems := []
	var game := _game(_m(), {"detection": 100.0})
	_answer(problems, "right", game, RIGHT, &"PLAYER_ACTS", {"analyzer_verified": true},
			[SUCCESS % "Mathematical sequences", CIVILIZATION])
	_same(problems, "over", game.state.game_over, false)
	_same(problems, "no action", game.take_no_action(), &"NEXT_TURN")
	_same(problems, "ending", game.state.ending, &"DETECTED")
	_same(problems, "turn", game.state.turn, 7)
	return _result(problems)


# --- A wrong answer (R9) ---

func test_t20_wrong_answer() -> String:
	var problems := []
	var game := _game(_m())
	_answer(problems, "wrong", game, WRONG, &"PLAYER_ACTS",
			{"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH])
	_same(problems, "block", AnalyzerScript.verified_block(game.state), {})
	_modulation(problems, "after", game, UNRESOLVED)
	_open(problems, "after", game, 1)
	_same(problems, "second spectrum", AnalyzerScript.view(game.state)["bands"],
			AnalyzerScript.spectrum(_m(), 2))
	return _result(problems)


func test_t21_two_wrong_answers() -> String:
	var problems := []
	var game := _game(_m())
	game.submit_analyzer_answer(WRONG)
	_answer(problems, "second", game, WRONG, &"PLAYER_ACTS",
			{"analyzer_attempts_left": 0, "detection": 40.0}, [MISMATCH, EXHAUSTED])
	_same(problems, "lines", game.state.log_entries.size(), 3)
	_closed(problems, "after", game, &"NO_ATTEMPTS_LEFT")
	return _result(problems)


func test_t22_wrong_then_right() -> String:
	var problems := []
	var game := _game(_m())
	game.submit_analyzer_answer(WRONG)
	_answer(problems, "right", game, RIGHT, &"PLAYER_ACTS", {"analyzer_verified": true},
			[SUCCESS % "Mathematical sequences", CIVILIZATION])
	_same(problems, "detection", game.state.detection, 30.0)
	_same(problems, "attempts", game.state.analyzer_attempts_left, 1)
	return _result(problems)


func test_t23_no_upgrade_softens_a_wrong_answer() -> String:
	var problems := []
	var owned := _all_upgrades()
	_same(problems, "upgrades", owned.size(), 16)
	_answer(problems, "wrong", _game(_m(), {"owned_upgrades": owned}), WRONG, &"PLAYER_ACTS",
			{"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH])
	return _result(problems)


func test_t24_wrong_answer_near_full_detection() -> String:
	var problems := []
	_answer(problems, "89.9", _game(_m(), {"detection": 89.9}), WRONG, &"PLAYER_ACTS",
			{"analyzer_attempts_left": 1, "detection": 99.9}, [MISMATCH])
	for detection in [90.0, 95.0]:
		var game := _game(_m(), {"detection": detection})
		_answer(problems, str(detection), game, WRONG, &"GAME_OVER",
				DETECTED.merged({"analyzer_attempts_left": 1}), [MISMATCH, DISASTER])
		_same(problems, "exactly 100", game.state.detection == 100.0, true)
	return _result(problems)


func test_t25_second_wrong_answer_ends_the_game() -> String:
	var problems := []
	_answer(problems, "wrong", _game(_m(), {"detection": 90.0, "analyzer_attempts_left": 1}),
			WRONG, &"GAME_OVER", DETECTED.merged({"analyzer_attempts_left": 0}),
			[MISMATCH, EXHAUSTED, DISASTER])
	return _result(problems)


func test_t26_wrong_answer_does_not_move_research() -> String:
	var problems := []
	var game := _game(_m(), _researching(PRECISION, 2))
	_answer(problems, "wrong", game, WRONG, &"PLAYER_ACTS",
			{"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH])
	_same(problems, "progress", game.state.research_progress, 2)
	return _result(problems)


# --- When it is closed (R7) ---

## Label, game and refusal for each way the analyzer can be closed.
func _closed_games() -> Array:
	var hunter := _hunter()
	var result := [
		["game over", _game(_m(), {"game_over": true}), &"GAME_OVER"],
		["before the first New Game", GameScript.new(_rng(1)), &"GAME_OVER"],
		["no signal", _game(null), &"NO_SIGNAL"],
		["choice pending", _game(_m(), {
			"failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
		}), &"CHOICE_PENDING"],
		["an anomaly that no longer waits", _game(_anomaly(&"GHOST_SIGNAL")), &"ANOMALY_WAITING"],
		["Hunter", _game(hunter, {
			"hunter_active": true, "hunter_signal": hunter, "hunter_turns_remaining": 5,
		}), &"HUNTER"],
		["verified", _game(_m(), {"analyzer_verified": true}), &"ALREADY_VERIFIED"],
		["no attempts", _game(_m(), {"analyzer_attempts_left": 0}), &"NO_ATTEMPTS_LEFT"],
	]
	for type: StringName in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		var anomaly := _anomaly(type)
		result.append([type, _game(anomaly, {"active_event": anomaly}), &"ANOMALY_WAITING"])
	return result


func test_t27_closed() -> String:
	var problems := []
	for case in _closed_games():
		_closed(problems, case[0], case[1], case[2])
	return _result(problems)


func test_t28_unknown_answers() -> String:
	var problems := []
	var game := _game(_m())
	for answer: StringName in [&"ANOMALOUS", &"Broadcast", &""]:
		_same(problems, "refusal", AnalyzerScript.answer_refusal(game.state, answer), &"UNKNOWN_ANSWER")
		_answer(problems, "answer '%s'" % answer, game, answer, &"PLAYER_ACTS")
		_open(problems, "after '%s'" % answer, game, 2)
	return _result(problems)


func test_t29_order_of_the_refusals() -> String:
	var problems := []
	var state_fields := {
		"game_over": true, "failure_choice_pending": true, "active_event": _anomaly(&"SPY_PROBE"),
		"analyzer_verified": true, "analyzer_attempts_left": 0,
	}
	var game := _game(null, state_fields)
	var answer := &"ANOMALOUS"
	# The refusal, and what removes its condition. No signal and a Hunter cannot be together.
	for step in [
		[&"GAME_OVER", "game_over", false],
		[&"NO_SIGNAL", "current_signal", _hunter()],
		[&"CHOICE_PENDING", "failure_choice_pending", false],
		[&"ANOMALY_WAITING", "active_event", null],
		[&"HUNTER", "current_signal", _m()],
		[&"ALREADY_VERIFIED", "analyzer_verified", false],
		[&"NO_ATTEMPTS_LEFT", "analyzer_attempts_left", 2],
	]:
		_same(problems, "refusal", AnalyzerScript.answer_refusal(game.state, answer), step[0])
		_same(problems, "closed", AnalyzerScript.view(game.state)["refusal"], step[0])
		_answer(problems, step[0], game, answer, &"PLAYER_ACTS")
		game.state.set(step[1], step[2])
	_same(problems, "last refusal", AnalyzerScript.answer_refusal(game.state, answer), &"UNKNOWN_ANSWER")
	_same(problems, "nothing left", AnalyzerScript.answer_refusal(game.state, RIGHT), &"")
	return _result(problems)


func test_t30_hunter_that_came_with_an_anomaly() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var hunter := _hunter()
		var game := _game(hunter, {
			"active_event": _anomaly(&"GHOST_SIGNAL"), "hunter_active": true,
			"hunter_signal": hunter, "hunter_turns_remaining": 10,
		}, seed_value)
		_closed(problems, "first turn", game, &"ANOMALY_WAITING")
		_same(problems, "Ignore", game.choose_anomaly(&"IGNORE"), &"NEXT_TURN")
		_same(problems, "turn", game.state.turn, 7)
		_closed(problems, "next turn", game, &"HUNTER")
	return _result(problems)


# --- Each new signal opens it again (R2) ---

func _end_turn(game: Game) -> void:
	game.take_no_action()


func _new_game(game: Game) -> void:
	game.new_game()


## A teleport needs an active Hunter. Set by hand: in play it would be on the scope.
func _teleport(game: Game) -> void:
	game.state.hunter_active = true
	game.state.hunter_signal = _hunter()
	game.state.hunter_turns_remaining = 5
	game.state.owned_upgrades[TELEPORT_UPGRADE.duplicate()] = true
	game.emergency_teleport()


func test_t31_a_new_signal_opens_it_again() -> String:
	var problems := []
	for answers: Array in [[RIGHT], [WRONG, WRONG]]:
		for go_on: Callable in [_end_turn, _new_game, _teleport]:
			var label := "%s, %s" % [answers, go_on.get_method()]
			var seen := 0
			for seed_value in range(1, ANY_SEEDS + 1):
				var game := _game(_m(), {"detection": 0.0}, seed_value)
				for answer: StringName in answers:
					game.submit_analyzer_answer(answer)
				_same(problems, label + ": closed before", AnalyzerScript.view(game.state)["is_open"], false)
				_modulation(problems, label + ", before", game,
						"Mathematical sequences" if answers == [RIGHT] else UNRESOLVED)
				go_on.call(game)
				_same(problems, label + ": turn", game.state.turn, 1 if go_on == _new_game else 7)
				if not _is_ordinary(game.state):
					continue
				seen += 1
				_same(problems, label + ": verified", game.state.analyzer_verified, false)
				_same(problems, label + ": block", AnalyzerScript.verified_block(game.state), {})
				_modulation(problems, label + ", after", game, UNRESOLVED)
				_open(problems, label, game, 2)
			_same(problems, label + ": ordinary signals seen", seen > 0, true)
	return _result(problems)


func test_t32_teleport_with_a_choice_pending() -> String:
	var problems := []
	var seen := 0
	for seed_value in range(1, ANY_SEEDS + 1):
		var game := _game(_m(), {
			"analyzer_attempts_left": 1, "failure_choice_pending": true,
			"failed_weapon": &"RELATIVISTIC_STRIKE", "hunter_active": true,
			"hunter_signal": _hunter(), "hunter_turns_remaining": 5,
			"owned_upgrades": {TELEPORT_UPGRADE.duplicate(): true},
		}, seed_value)
		_same(problems, "teleport", game.emergency_teleport(), &"NEXT_TURN")
		if not _is_ordinary(game.state):
			continue
		seen += 1
		_same(problems, "turn", game.state.turn, 7)
		_same(problems, "attempts", game.state.analyzer_attempts_left, 2)
		_same(problems, "still pending", game.state.failure_choice_pending, true)
		_closed(problems, "after", game, &"CHOICE_PENDING")
	_same(problems, "ordinary signals seen", seen > 0, true)
	return _result(problems)


func test_t33_echo_decay_is_always_wrong() -> String:
	var problems := []
	for type: StringName in ORDINARY:
		_answer(problems, type, _game(_m(type)), &"REPEATING_ECHO", &"PLAYER_ACTS",
				{"analyzer_attempts_left": 1, "detection": 30.0}, [MISMATCH])
	return _result(problems)


# --- What the interface is told (R10) ---

func test_t34_nothing_names_the_modulation() -> String:
	var problems := []
	var all_answers := {}
	for type: StringName in ORDINARY:
		var game := _game(_m(type))
		for attempts in [2, 1, 0]:
			var view := AnalyzerScript.view(game.state)
			_same(problems, "keys", view.keys(),
					["is_open", "refusal", "attempts_left", "bands", "answers"])
			all_answers[str(view["answers"])] = true
			_modulation(problems, "%s, %d attempts left" % [type, attempts], game, UNRESOLVED)
			var texts := [str(view), str(_readout(game.state)),
					str(AnalyzerScript.verified_block(game.state)), str(game.state.log_entries)]
			for text: String in texts:
				for display_name: String in ORDINARY.values() + ["Repeating Echo"]:
					if text.containsn(display_name):
						problems.append("%s, %d attempts left: '%s' is in %s" % [
							type, attempts, display_name, text])
			game.submit_analyzer_answer(&"REPEATING_ECHO")
	_same(problems, "different lists of answers", all_answers.size(), 1)
	return _result(problems)


# Neither weapon changes the analyzer, nor it them, whichever comes first.
func test_t35_probe_and_spy_do_not_mix_with_the_analyzer() -> String:
	var problems := []
	var probe := {
		"heading": "── STEALTH PROBE INTEL ──", "is_threat": false,
		"threat_profile": "no hostile indicators", "suggestion": "",
	}
	var spy := {
		"heading": "── QUANTUM SPY INTEL ──", "is_threat": false,
		"threat_profile": "no hostile indicators", "traits": "none observed",
	}
	var both := {PROBE: &"SUCCEEDED", SPY: &"SUCCEEDED"}
	var verified := _block("Mathematical sequences", true)

	var game := _game(_m(), {"recon_states": both.duplicate()})
	for label in ["before the answer", "after the answer"]:
		_same(problems, "probe " + label, Reconnaissance.probe_block(game.state), probe)
		_same(problems, "spy " + label, Reconnaissance.spy_block(game.state), spy)
		_same(problems, "states " + label, game.state.recon_states, both)
		if label == "before the answer":
			_answer(problems, "right", game, RIGHT, &"PLAYER_ACTS", {"analyzer_verified": true},
					[SUCCESS % "Mathematical sequences", CIVILIZATION])
	_same(problems, "verified block", AnalyzerScript.verified_block(game.state), verified)

	# The answer first. The probe hits at 60 or less. The spy rolls its increase, then hits
	# at 80 or less.
	var seed_value := Helpers.seed_for([
		{"randi": [1, 100], "in": [1, 60]},
		{"randf": [0.0, 0.3]}, {"randi": [1, 100], "in": [1, 80]},
	])
	if seed_value == -1:
		return "no seed for two successes"
	var other := _game(_m(), {}, seed_value)
	other.submit_analyzer_answer(RIGHT)
	for weapon: StringName in [PROBE, SPY]:
		_same(problems, "%s: refusal" % weapon, Reconnaissance.use_refusal(other.state, weapon), &"")
		_same(problems, "%s: outcome" % weapon, other.use_weapon(weapon), &"PLAYER_ACTS")
		_same(problems, "%s: state" % weapon, other.state.recon_states[weapon], &"SUCCEEDED")
		_same(problems, "%s: verified" % weapon, other.state.analyzer_verified, true)
		_same(problems, "%s: attempts" % weapon, other.state.analyzer_attempts_left, 2)
		_same(problems, "%s: verified block" % weapon,
				AnalyzerScript.verified_block(other.state), verified)
		_modulation(problems, weapon, other, "Mathematical sequences")
	_same(problems, "probe, answer first", Reconnaissance.probe_block(other.state), probe)
	_same(problems, "spy, answer first", Reconnaissance.spy_block(other.state), spy)
	return _result(problems)


func test_t36_same_signature_different_spectrum() -> String:
	var problems := []
	var other := _m()
	other.threat_level = 58
	_same(problems, "signature", other.signature(), _m().signature())
	for attempt in [1, 2]:
		_same(problems, "same spectrum, attempt %d" % attempt,
				AnalyzerScript.spectrum(other, attempt) == AnalyzerScript.spectrum(_m(), attempt), false)
	var game := _game(_m())
	Archive.catalogue(game.state, _m())
	_same(problems, "block of a catalogued signature", AnalyzerScript.verified_block(game.state), {})
	_same(problems, "catalogued in the readout", _readout(game.state)["catalogued"], true)
	_modulation(problems, "catalogued", game, UNRESOLVED)
	_open(problems, "catalogued", game, 2)
	return _result(problems)


func test_t37_no_answer_starts_a_turn() -> String:
	var problems := []
	var cases := _closed_games()
	cases.append(["right", _game(_m()), &""])
	for case in cases:
		var game: Game = case[1]
		var turn := game.state.turn
		game.submit_analyzer_answer(RIGHT)
		_same(problems, "%s: turn after a right answer" % case[0], game.state.turn, turn)
	for answer: StringName in [WRONG, &"ANOMALOUS"]:
		for detection in [20.0, 95.0]:
			var game := _game(_m(), {"detection": detection})
			game.submit_analyzer_answer(answer)
			_same(problems, "turn after %s at %s" % [answer, detection], game.state.turn, 6)
	return _result(problems)


# --- The reader (R13) ---

## The profile nearest to the bands, each profile divided by its own largest value.
func _read(bands: Array[float]) -> StringName:
	var best := &""
	var best_sum := INF
	for id: StringName in PROFILES:
		var largest := float(PROFILES[id].max())
		var sum := 0.0
		for band in 10:
			sum += (bands[band] - PROFILES[id][band] / largest) ** 2
		if sum < best_sum:
			best = id
			best_sum = sum
	return best


func test_t38_reader() -> String:
	var signals := _many_signals()
	var right := {1: 0, 50: 0, 100: 0}
	for distance in right:
		for target in signals:
			target.distance = distance
			if _read(AnalyzerScript.spectrum(target, 1)) == target.signal_type:
				right[distance] += 1
		print("analyzer reader: distance %d, %d of %d right, %.1f%%" % [
			distance, right[distance], signals.size(), 100.0 * right[distance] / signals.size()])
	if right[1] < 0.99 * signals.size():
		return "only %d right at distance 1" % right[1]
	if right[100] >= right[1]:
		return "%d right at distance 100, %d at distance 1" % [right[100], right[1]]
	return ""


# --- turn_and_endings.md ---

# T13, the rows of the analyzer. The others are in test_game.gd.
func test_turn_t13_answers_do_not_end_the_turn() -> String:
	var problems := []
	# Label, attempts left, answer.
	for case in [["right", 2, &"BROADCAST"], ["first wrong", 2, WRONG], ["second wrong", 1, WRONG]]:
		var fields := {"analyzer_attempts_left": case[1]}
		var alone := _turn_game(_hostile(), fields)
		_same(problems, "%s, alone" % case[0],
				AnalyzerScript.submit_answer(alone.state, case[2]), &"PLAYER_ACTS")
		var full := _turn_game(_hostile(), fields)
		_same(problems, "%s, in full" % case[0], full.submit_analyzer_answer(case[2]), &"PLAYER_ACTS")
		_same(problems, "%s: turn" % case[0], full.state.turn, 12)
		_same(problems, "%s: state" % case[0], _snapshot(full), _snapshot(alone))
	return _result(problems)


# T15, the right answer. The other actions are tested with their own rules.
func test_turn_t15_right_answer_makes_no_ending_check() -> String:
	var problems := []
	var game := _turn_game(_hostile(), {"detection": 100.0, "threats_remaining": 5})
	_answer(problems, "right", game, &"BROADCAST", &"PLAYER_ACTS", {"analyzer_verified": true},
			[SUCCESS % "Directed broadcast", CIVILIZATION])
	_same(problems, "over", game.state.game_over, false)
	return _result(problems)


## A game that has just reached each of the endings, by the ways of T16 to T23, and
## Detected by a wrong answer too.
func _ended_games() -> Array:
	var hit := _turn_game(_hostile(), {"threats_remaining": 1})
	hit.use_weapon(&"RELATIVISTIC_STRIKE")
	var exposed := _turn_game(_hostile(true), {"detection": 75.0, "threats_remaining": 5},
			Helpers.seed_for([{"randi": [1, 100], "in": [1, 85]}]))
	exposed.use_weapon(&"RELATIVISTIC_STRIKE")
	var waited := _turn_game(_g(), {
		"detection": 90.0, "failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
	})
	waited.choose_after_failure(&"WAIT_IT_OUT")
	var misread := _turn_game(_m(), {"detection": 90.0})
	misread.submit_analyzer_answer(WRONG)
	# Resources below 0 are set directly, as play cannot reach them.
	var poor := _turn_game(_g(), {"resources": -7.5})
	Turn.start(poor.state, poor.rng)
	var collapsed := _turn_game(_g(), {"universe_stability": 5})
	collapsed.use_weapon(&"DIMENSIONAL_COLLAPSE")
	var probe := _anomaly(&"SPY_PROBE")
	var contacted := _turn_game(probe, {"active_event": probe},
			Helpers.seed_for([{"randf": [0.7, 1.0]}]))
	contacted.choose_anomaly(&"CONTACT")
	var tomb := _anomaly(&"TOMB_WORLD")
	var entered := _turn_game(tomb, {"active_event": tomb})
	entered.choose_anomaly(&"INVESTIGATE")
	return [
		[&"MISSION_COMPLETE", hit], [&"DETECTED", exposed], [&"DETECTED", waited],
		[&"DETECTED", misread], [&"RESOURCES_EXHAUSTED", poor], [&"UNIVERSE_COLLAPSE", collapsed],
		[&"FIRST_CONTACT", contacted], [&"NEW_PATH", entered],
	]


# T27, the answers of the analyzer. The other actions are in test_game.gd.
func test_turn_t27_answers_are_refused_after_every_ending() -> String:
	var problems := []
	for case in _ended_games():
		var game: Game = case[1]
		_same(problems, "ending", game.state.ending, case[0])
		game.state.resources = 10000.0
		game.state.owned_upgrades = _all_upgrades()
		game.state.owned_upgrades.erase(LOGISTICS)
		game.state.analyzer_attempts_left = 2
		game.state.analyzer_verified = false
		_closed(problems, "after %s" % case[0], game, &"GAME_OVER")
	return _result(problems)


func test_turn_t52_detected_by_a_wrong_answer() -> String:
	var problems := []
	for attempts in [2, 1]:
		var lines := [MISMATCH] if attempts == 2 else [MISMATCH, EXHAUSTED]
		var changes := {"analyzer_attempts_left": attempts - 1}
		for detection in [89.9, 90.0, 100.0]:
			var label := "detection %s, attempts %d" % [detection, attempts]
			var game := _turn_game(_m(), {
				"detection": detection, "threats_remaining": 5, "analyzer_attempts_left": attempts,
			})
			var target := game.state.current_signal
			if detection < 90.0:
				_answer(problems, label, game, WRONG, &"PLAYER_ACTS",
						changes.merged({"detection": 99.9}), lines)
			else:
				_answer(problems, label, game, WRONG, &"GAME_OVER",
						DETECTED.merged(changes), lines + [DISASTER])
			_same(problems, label + ": same signal", game.state.current_signal == target, true)
	return _result(problems)


func test_turn_t53_full_detection_from_a_quantum_spy() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var game := _turn_game(_hostile(true, []), {"detection": 95.0, "threats_remaining": 5}, seed_value)
		_same(problems, "spy", game.use_weapon(SPY), &"PLAYER_ACTS")
		_same(problems, "detection", game.state.detection, 100.0)
		_same(problems, "over after the spy", game.state.game_over, false)
		_answer(problems, "seed %d" % seed_value, game, WRONG, &"GAME_OVER",
				DETECTED.merged({"analyzer_attempts_left": 1}), [MISMATCH, DISASTER])
		_same(problems, "turn", game.state.turn, 12)
	return _result(problems)


func test_turn_t61_a_probe_leaves_detection_alone() -> String:
	var problems := []
	for case in [[[1, 30], &"SUCCEEDED"], [[31, 100], &"FAILED"]]:
		var seed_value := Helpers.seed_for([{"randi": [1, 100], "in": case[0]}])
		var game := _turn_game(_hostile(true, []), {"detection": 95.0, "threats_remaining": 5}, seed_value)
		var target := game.state.current_signal
		var label := "%s: " % case[1]
		_same(problems, label + "outcome", game.use_weapon(PROBE), &"PLAYER_ACTS")
		_same(problems, label + "state", game.state.recon_states[PROBE], case[1])
		_same(problems, label + "detection", game.state.detection == 95.0, true)
		_same(problems, label + "over", game.state.game_over, false)
		_same(problems, label + "turn", game.state.turn, 12)
		_same(problems, label + "same signal", game.state.current_signal == target, true)
		_same(problems, label + "resources", game.state.resources, 790.0)
	return _result(problems)


# T54. No threats is set directly, as play cannot reach it.
func test_turn_t54_wrong_answer_checks_all_conditions() -> String:
	var problems := []
	_answer(problems, "wrong", _turn_game(_m(), {"threats_remaining": 0, "detection": 90.0}),
			WRONG, &"GAME_OVER", {
				"analyzer_attempts_left": 1, "detection": 100.0, "game_over": true,
				"ending": &"MISSION_COMPLETE", "ending_title": "Mission Complete",
				"ending_body": "All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
				"ending_victory": true,
			}, [MISMATCH, VICTORY])
	return _result(problems)


func test_turn_t55_ghost_project_in_the_middle_of_a_turn() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var game := _turn_game(_hostile(), _researching(GHOST_PROJECT, 2, {"threats_remaining": 1}),
				seed_value)
		_answer(problems, "right", game, &"BROADCAST", &"PLAYER_ACTS", {
			"analyzer_verified": true, "owned_upgrades": {GHOST_PROJECT: true},
			"current_research": [], "research_progress": 0, "threats_remaining": 2,
		}, [SUCCESS % "Directed broadcast", CIVILIZATION, GHOST_DONE, NEMESIS])
		_same(problems, "strike", game.use_weapon(&"RELATIVISTIC_STRIKE"), &"NEXT_TURN")
		_same(problems, "turn", game.state.turn, 13)
		_same(problems, "threats", game.state.threats_remaining, 1)
		_same(problems, "over", game.state.game_over, false)
	return _result(problems)


func test_turn_t56_answer_that_brings_the_ghost_project_forward() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		for answered in [true, false]:
			var label := "seed %d, answered %s: " % [seed_value, answered]
			var game := _turn_game(_hostile(),
					_researching(GHOST_PROJECT, 1, {"threats_remaining": 1}), seed_value)
			if answered:
				game.submit_analyzer_answer(&"BROADCAST")
				_same(problems, label + "progress", game.state.research_progress, 2)
			game.use_weapon(&"RELATIVISTIC_STRIKE")
			_same(problems, label + "turn", game.state.turn, 13)
			_same(problems, label + "owned", game.state.owned_upgrades.has(GHOST_PROJECT), answered)
			_same(problems, label + "threats", game.state.threats_remaining, 1 if answered else 0)
			_same(problems, label + "ending", game.state.ending, &"" if answered else &"MISSION_COMPLETE")
	return _result(problems)


func test_turn_t57_owned_in_the_middle_of_a_turn() -> String:
	var problems := []
	_answer(problems, "a", _turn_game(_m(), _researching(PRECISION, 2)), RIGHT, &"PLAYER_ACTS", {
		"analyzer_verified": true, "owned_upgrades": {PRECISION: true},
		"current_research": [], "research_progress": 0,
	}, [SUCCESS % "Mathematical sequences", CIVILIZATION, PRECISION_DONE])
	_answer(problems, "b", _turn_game(_m(), _researching(PRECISION, 2, {
		"failure_choice_pending": true, "failed_weapon": &"RELATIVISTIC_STRIKE",
	})), RIGHT, &"PLAYER_ACTS")
	return _result(problems)


# T58, the answers. The two games side by side are in test_full_run.gd.
func test_turn_t58_answers_leave_the_generator_alone() -> String:
	var problems := []
	for answers: Array in [[RIGHT], [WRONG, WRONG], [&"ANOMALOUS"]]:
		var game := _turn_game(_m(), {}, 42)
		var before := game.rng.state
		AnalyzerScript.view(game.state)
		_same(problems, "rng.state after the view", game.rng.state, before)
		for answer: StringName in answers:
			game.submit_analyzer_answer(answer)
			_same(problems, "rng.state after %s" % answer, game.rng.state, before)
	return _result(problems)


## Must stay last: it reads what the tests above collected.
func test_t40_texts_are_plain() -> String:
	for expected in [
		SUCCESS % "Natural phenomena", CIVILIZATION, MISMATCH, EXHAUSTED, HEADING,
		"CONFIRMED — artificial origin", "NOT DETECTED — natural", "Echo decay",
	]:
		if not _texts.has(expected):
			return "never seen: %s" % expected
	for text: String in _texts:
		if text.contains("<") or text.contains("["):
			return "markup in: %s" % text
	return ""
