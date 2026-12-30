extends RefCounted
## Tests of scripts/sim/signals.gd against hub/specs/signals.md. The numbers and
## texts are written out here on purpose, so that a wrong constant is noticed.
## T3, T9, T16 and T26 are in the tests of the ids, the signal and the balance.
## T20 needs the turn.

const Helpers := preload("res://tests/helpers.gd")

const SAMPLES := 20000
const REPLAY_SEEDS := 400

const PHASES: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"]
const SOURCES: Array[StringName] = [
	&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
]
const SIGNAL_TYPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST",
]
const TRAITS: Array[StringName] = [
	&"TECHNOLOGICALLY_ADVANCED", &"HIVE_MIND", &"NATURALLY_STEALTHY", &"AGGRESSIVE", &"FRAGILE",
]

## R7: phase, signal type, distance, traits, score, threat. The source is a
## habitable planet, except in the last. A score of -1 is not used by the rule.
const WORKED_EXAMPLES := [
	[&"NEUTRAL", &"MATHEMATICAL", 10, [], 85.0, false],
	[&"NEUTRAL", &"MATHEMATICAL", 9, [], 85.5, true],
	[&"NEUTRAL", &"MATHEMATICAL", 11, [], 84.5, false],
	[&"RED_SHIFT", &"COMPLEX", 10, [], 85.0, false],
	[&"BLUE_SHIFT", &"COMPLEX", 70, [], 85.0, false],
	[&"BLUE_SHIFT", &"COMPLEX", 69, [], 85.5, true],
	[&"BLUE_SHIFT", &"COMPLEX", 71, [], 84.5, false],
	[&"NEUTRAL", &"BROADCAST", 70, [], 85.0, false],
	[&"RED_SHIFT", &"BROADCAST", 69, [], 85.5, true],
	[&"NEUTRAL", &"BROADCAST", 71, [], 84.5, false],
	[&"BLUE_SHIFT", &"BROADCAST", 100, [], 100.0, true],
	[&"BLUE_SHIFT", &"BROADCAST", 57, [&"NATURALLY_STEALTHY"], 85.05, true],
	[&"BLUE_SHIFT", &"BROADCAST", 58, [&"NATURALLY_STEALTHY"], 84.7, false],
	[&"NEUTRAL", &"COMPLEX", 1, [&"NATURALLY_STEALTHY"], 62.65, false],
	[&"BLUE_SHIFT", &"MATHEMATICAL", 1, [&"NATURALLY_STEALTHY"], 83.65, false],
	[&"NEUTRAL", &"BROADCAST", 1, [&"NATURALLY_STEALTHY"], 83.65, false],
	[&"RED_SHIFT", &"COMPLEX", 100, [&"AGGRESSIVE"], -1.0, true],
	[&"RED_SHIFT", &"COMPLEX", 100, [&"AGGRESSIVE", &"NATURALLY_STEALTHY"], -1.0, true],
	[&"BLUE_SHIFT", &"BROADCAST", 1, [&"AGGRESSIVE"], -1.0, false, &"GAS_GIANT"],
]

## Made once and only read, because several tests measure the same samples.
var _signals: Array[SignalData] = []
var _hunters: Array[SignalData] = []


func _rng(random_seed: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	return rng


func _signal_samples() -> Array[SignalData]:
	if _signals.is_empty():
		var rng := _rng(1801)
		for i in SAMPLES:
			_signals.append(Signals.generate(rng))
	return _signals


func _hunter_samples() -> Array[SignalData]:
	if _hunters.is_empty():
		var rng := _rng(1802)
		for i in SAMPLES:
			_hunters.append(Signals.generate_hunter(rng))
	return _hunters


func _set_signal(phase: StringName, source: StringName, signal_type: StringName,
		distance: int, traits: Array = []) -> SignalData:
	var s := SignalData.new()
	s.phase = phase
	s.source = source
	s.signal_type = signal_type
	s.distance = distance
	s.traits.assign(traits)
	s.is_civilization = SignalData.is_civilization_for(source, signal_type)
	s.confidence = &"HIGH"
	return s


func _example_signal(row: Array) -> SignalData:
	var source: StringName = row[6] if row.size() > 6 else &"HABITABLE_PLANET"
	return _set_signal(row[0], source, row[1], row[2], row[3])


## The signal of the example at the top of the spec.
func _top_signal() -> SignalData:
	var s := _set_signal(&"BLUE_SHIFT", &"HABITABLE_PLANET", &"MATHEMATICAL", 42)
	s.threat_level = 57
	s.range_error = 3
	s.confidence = &"MODERATE"
	return s


func _count(samples: Array[SignalData], fits: Callable) -> int:
	var count := 0
	for s in samples:
		if fits.call(s):
			count += 1
	return count


## Returns "" if the share of samples that fit is on target, or what it is.
func _check_share(what: String, samples: Array[SignalData], fits: Callable, target: float,
		tolerance := 0.015) -> String:
	return _check_count(what, _count(samples, fits), samples.size(), target, tolerance)


func _check_count(what: String, count: int, total: int, target: float,
		tolerance := 0.015) -> String:
	if Helpers.share_ok(count, total, target, tolerance):
		return ""
	return "%s: %d of %d, expected a share of %s" % [what, count, total, target]


func _first_problem(problems: Array) -> String:
	for problem in problems:
		if problem != "":
			return problem
	return ""


func _has_repeats(traits: Array[StringName]) -> bool:
	for id in traits:
		if traits.count(id) > 1:
			return true
	return false


# --- Generation ---

func test_t1_same_seed_same_signals() -> String:
	var first := _rng(7)
	var second := _rng(7)
	for i in 100:
		var a := Signals.generate(first)
		var b := Signals.generate(second)
		if a.to_dict() != b.to_dict():
			return "signal %d differs: %s and %s" % [i, a.to_dict(), b.to_dict()]
		if Signals.estimate(a, first) != Signals.estimate(b, second):
			return "the estimate of signal %d differs" % i
	return ""


func test_t4_shares_of_phase_source_and_type() -> String:
	var samples := _signal_samples()
	var problems := []
	for id in PHASES:
		problems.append(_check_share(id, samples, func(s): return s.phase == id, 1.0 / 3))
	for id in SOURCES:
		var target := 0.5 if id == &"HABITABLE_PLANET" else 0.125
		problems.append(_check_share(id, samples, func(s): return s.source == id, target))
	for id in SIGNAL_TYPES:
		problems.append(_check_share(id, samples, func(s): return s.signal_type == id, 0.2))
	return _first_problem(problems)


func test_t5_distance_threat_level_and_flags() -> String:
	var seen := {"distance": {}, "threat_level": {}}
	var sums := {"distance": 0, "threat_level": 0}
	for s in _signal_samples():
		if s.is_hunter or s.is_event or s.anomaly_type != &"" or s.stage != 0:
			return "a generated signal is marked as a Hunter or an anomaly"
		if not (s.phase in PHASES and s.source in SOURCES and s.signal_type in SIGNAL_TYPES):
			return "not an ordinary signal: %s" % s.to_dict()
		for field in seen:
			var value: int = s.get(field)
			if value < 1 or value > 100:
				return "%s is %d" % [field, value]
			seen[field][value] = true
			sums[field] += value
	for field in seen:
		if not (seen[field].has(1) and seen[field].has(100)):
			return "%s never reached 1 or 100" % field
		var mean := float(sums[field]) / SAMPLES
		if absf(mean - 50.5) > 1.1:
			return "the mean of %s is %f" % [field, mean]
	return ""


func test_t6_confidence_and_range_error() -> String:
	var samples := _signal_samples()
	var counts := {}
	for s in samples:
		if s.confidence != &"HIGH" and s.confidence != &"MODERATE":
			return "confidence is '%s'" % s.confidence
		if s.range_error < -8 or s.range_error > 8:
			return "range_error is %d" % s.range_error
		counts[s.range_error] = counts.get(s.range_error, 0) + 1
	var problems := [
		_check_share("high confidence", samples, func(s): return s.confidence == &"HIGH", 0.75),
	]
	for value in range(-8, 9):
		if not counts.has(value):
			return "range_error was never %d" % value
		problems.append(_check_count("range_error %d" % value, counts[value], SAMPLES, 1.0 / 17, 0.01))
	return _first_problem(problems)


func test_t7_number_of_traits() -> String:
	var samples := _signal_samples()
	for s in samples:
		if s.traits.size() > 2 or _has_repeats(s.traits):
			return "a signal has the traits %s" % [s.traits]
	return _first_problem([
		_check_share("no traits", samples, func(s): return s.traits.size() == 0, 0.6, 0.01),
		_check_share("1 trait", samples, func(s): return s.traits.size() == 1, 0.3, 0.01),
		_check_share("2 traits", samples, func(s): return s.traits.size() == 2, 0.1, 0.01),
	])


func test_t8_which_traits() -> String:
	var samples := _signal_samples()
	var pairs := {}
	for s in samples:
		if s.traits.size() == 2:
			var pair := [String(s.traits[0]), String(s.traits[1])]
			pair.sort()
			pairs[pair] = true
	if pairs.size() != 10:
		return "%d different pairs of traits were seen" % pairs.size()
	if _count(samples, func(s): return not s.is_civilization and not s.traits.is_empty()) == 0:
		return "no signal that is not a civilization has traits"
	var problems := []
	for id in TRAITS:
		problems.append(_check_share(id, samples, func(s): return id in s.traits, 0.1, 0.01))
	return _first_problem(problems)


func test_t13_shares_of_civilizations_and_threats() -> String:
	var samples := _signal_samples()
	for s in samples:
		if s.is_civilization != SignalData.is_civilization_for(s.source, s.signal_type):
			return "is_civilization is wrong: %s" % s.to_dict()
		if s.is_threat and not s.is_civilization:
			return "a threat that is not a civilization: %s" % s.to_dict()
		if s.is_threat != Signals.is_threat_for(s):
			return "is_threat does not follow the rule: %s" % s.to_dict()
	var civilizations := _count(samples, func(s): return s.is_civilization)
	var threats := _count(samples, func(s): return s.is_threat)
	return _first_problem([
		_check_count("civilizations", civilizations, SAMPLES, 0.3),
		_check_count("threats among civilizations", threats, civilizations, 0.4765, 0.025),
	])


func test_t14_powerful() -> String:
	var samples := _signal_samples()
	if _count(samples, func(s): return s.is_powerful and not s.is_civilization) == 0:
		return "no powerful signal that is not a civilization"
	return _check_share("powerful", samples, func(s): return s.is_powerful, 0.1, 0.01)


func test_t15_hunters() -> String:
	var samples := _hunter_samples()
	var levels := {}
	for s in samples:
		if not s.is_hunter or s.is_event:
			return "a Hunter is not marked as one, or is marked as an anomaly"
		if not (s.is_threat and s.is_powerful):
			return "a Hunter is not a threat or not powerful: %s" % s.to_dict()
		if not (&"AGGRESSIVE" in s.traits and &"TECHNOLOGICALLY_ADVANCED" in s.traits):
			return "a Hunter has only the traits %s" % [s.traits]
		if s.traits.size() > 4 or _has_repeats(s.traits):
			return "a Hunter has the traits %s" % [s.traits]
		if s.threat_level < 70 or s.threat_level > 100:
			return "a Hunter's threat_level is %d" % s.threat_level
		levels[s.threat_level] = true
	if not (levels.has(70) and levels.has(100)):
		return "a Hunter's threat_level never reached 70 or 100"
	return _first_problem([
		_check_share("civilizations", samples, func(s): return s.is_civilization, 0.3),
		_check_share("2 traits", samples, func(s): return s.traits.size() == 2, 0.73),
		_check_share("3 traits", samples, func(s): return s.traits.size() == 3, 0.24),
		_check_share("4 traits", samples, func(s): return s.traits.size() == 4, 0.03, 0.008),
	])


# --- The rolls, made again by hand ---

## R4 and R5, and R9 for a Hunter, call by call. Returns the fields that were rolled.
func _replay(rng: RandomNumberGenerator, hunter: bool) -> Dictionary:
	var fields := {}
	fields["threat_level"] = rng.randi_range(1, 100)
	fields["phase"] = PHASES[rng.randi_range(0, 2)]
	fields["source"] = SOURCES[rng.rand_weighted(PackedFloat32Array([4, 1, 1, 1, 1]))]
	fields["signal_type"] = SIGNAL_TYPES[rng.randi_range(0, 4)]
	fields["distance"] = rng.randi_range(1, 100)
	var trait_count := rng.rand_weighted(PackedFloat32Array([0.6, 0.3, 0.1]))
	var left := TRAITS.duplicate()
	var traits: Array[StringName] = []
	if trait_count >= 1:
		traits.append(left.pop_at(rng.randi_range(0, 4)))
	if trait_count == 2:
		traits.append(left.pop_at(rng.randi_range(0, 3)))
	fields["is_powerful"] = rng.randf() < 0.1
	if hunter:
		fields["is_powerful"] = true
		fields["is_threat"] = true
		fields["threat_level"] = rng.randi_range(70, 100)
		if not &"AGGRESSIVE" in traits:
			traits.append(&"AGGRESSIVE")
		if not &"TECHNOLOGICALLY_ADVANCED" in traits:
			traits.append(&"TECHNOLOGICALLY_ADVANCED")
	fields["traits"] = traits
	fields["is_hunter"] = hunter
	fields["range_error"] = rng.randi_range(-8, 8)
	fields["confidence"] = &"HIGH" if rng.randf() > 0.25 else &"MODERATE"
	fields["rolled_traits"] = trait_count
	return fields


func _check_replay(hunter: bool) -> String:
	var trait_counts := {}
	var traits_held_once := {}
	for random_seed in REPLAY_SEEDS:
		var rng := _rng(random_seed)
		var by_hand := _rng(random_seed)
		var s := Signals.generate_hunter(rng) if hunter else Signals.generate(rng)
		var expected := _replay(by_hand, hunter)
		var rolled: int = expected["rolled_traits"]
		expected.erase("rolled_traits")
		var actual := s.to_dict()
		for field in expected:
			if actual[field] != expected[field]:
				return "seed %d: %s is %s, expected %s" % [
						random_seed, field, actual[field], expected[field]]
		if rng.state != by_hand.state:
			return "seed %d: not the same rolls were made" % random_seed
		trait_counts[rolled] = true
		if hunter and s.traits.size() < rolled + 2:
			traits_held_once[s.traits[0]] = true
	if trait_counts.size() != 3:
		return "the seeds do not cover 0, 1 and 2 traits"
	if hunter and not (traits_held_once.has(&"AGGRESSIVE")
			and traits_held_once.has(&"TECHNOLOGICALLY_ADVANCED")):
		return "the seeds do not cover a Hunter that rolled its own two traits itself"
	return ""


func test_signal_makes_the_rolls_of_the_spec() -> String:
	return _check_replay(false)


func test_hunter_makes_the_rolls_of_the_spec() -> String:
	return _check_replay(true)


# --- The threat rule ---

func test_t10_worked_examples() -> String:
	if WORKED_EXAMPLES.size() != 19:
		return "there are %d examples" % WORKED_EXAMPLES.size()
	for i in WORKED_EXAMPLES.size():
		var row: Array = WORKED_EXAMPLES[i]
		var s := _example_signal(row)
		var before := s.to_dict()
		if Signals.is_threat_for(s) != row[5]:
			return "example %d: threat is %s" % [i + 1, not row[5]]
		if s.to_dict() != before:
			return "example %d: the signal was changed" % (i + 1)
		var score := Signals._threat_score(s)
		if row[4] >= 0.0 and not is_equal_approx(score, row[4]):
			return "example %d: the score is %f" % [i + 1, score]
	for number in [1, 4, 5, 8]:
		if Signals._threat_score(_example_signal(WORKED_EXAMPLES[number - 1])) != 85.0:
			return "example %d does not score exactly 85" % number
	return ""


func test_t11_threat_limits() -> String:
	# Phase, signal type, last distance that is a threat: not stealthy, stealthy. 0 stands
	# for never and 100 for always.
	var cells := [
		[&"NEUTRAL", &"COMPLEX", 9, 0],
		[&"NEUTRAL", &"MATHEMATICAL", 9, 0],
		[&"RED_SHIFT", &"COMPLEX", 9, 0],
		[&"RED_SHIFT", &"MATHEMATICAL", 9, 0],
		[&"BLUE_SHIFT", &"COMPLEX", 69, 0],
		[&"BLUE_SHIFT", &"MATHEMATICAL", 69, 0],
		[&"NEUTRAL", &"BROADCAST", 69, 0],
		[&"RED_SHIFT", &"BROADCAST", 69, 0],
		[&"BLUE_SHIFT", &"BROADCAST", 100, 57],
	]
	for cell in cells:
		for distance in range(1, 101):
			for stealthy in [false, true]:
				var traits := [&"NATURALLY_STEALTHY"] if stealthy else []
				var s := _set_signal(cell[0], &"HABITABLE_PLANET", cell[1], distance, traits)
				var limit: int = cell[3] if stealthy else cell[2]
				if Signals.is_threat_for(s) != (distance <= limit):
					return "%s, %s, distance %d, stealthy %s: wrong answer" % [
							cell[0], cell[1], distance, stealthy]
	return ""


func test_t12_what_does_not_matter_for_a_threat() -> String:
	for row in [WORKED_EXAMPLES[0], WORKED_EXAMPLES[1]]:
		for threat_level in [1, 100]:
			for powerful in [false, true]:
				for id in [&"", &"TECHNOLOGICALLY_ADVANCED", &"HIVE_MIND", &"FRAGILE"]:
					var s := _example_signal(row)
					s.threat_level = threat_level
					s.is_powerful = powerful
					if id != &"":
						s.traits.append(id)
					if Signals.is_threat_for(s) != row[5]:
						return "changed by threat_level %d, powerful %s, trait '%s'" % [
								threat_level, powerful, id]
	return ""


func test_t49_the_share_of_threats() -> String:
	const TOTAL := 100000
	var rng := _rng(85)
	var civilizations := 0
	var threats := 0
	for i in TOTAL:
		var s := Signals.generate(rng)
		if s.is_civilization:
			civilizations += 1
			threats += 1 if s.is_threat else 0
	var share := float(threats) / maxi(civilizations, 1)
	print("threats among civilizations: %d of %d, %.4f" % [threats, civilizations, share])
	return "" if share >= 0.43 and share <= 0.53 else "the share is %f" % share


# --- The estimate ---

func _check_estimates(s: SignalData, random_seed: int, targets: Dictionary,
		tolerances := {}) -> String:
	var rng := _rng(random_seed)
	var before := s.to_dict()
	var counts := {}
	for i in SAMPLES:
		var id := Signals.estimate(s, rng)
		counts[id] = counts.get(id, 0) + 1
	if s.to_dict() != before:
		return "the signal was changed"
	var problems := []
	for id in counts:
		if not targets.has(id):
			return "unexpected estimate '%s'" % id
	for id in targets:
		problems.append(_check_count(id, counts.get(id, 0), SAMPLES, targets[id],
				tolerances.get(id, 0.015)))
	return _first_problem(problems)


func test_t17_estimates_of_a_civilization() -> String:
	return _check_estimates(_top_signal(), 1803,
			{&"LOW": 0.1485, &"MODERATE": 0.2870, &"ELEVATED": 0.5645})


func test_t18_estimates_of_another_signal() -> String:
	var s := _set_signal(&"BLUE_SHIFT", &"GAS_GIANT", &"MATHEMATICAL", 42)
	return _check_estimates(s, 1804,
			{&"LOW": 0.7105, &"MODERATE": 0.2760, &"ELEVATED": 0.0135}, {&"ELEVATED": 0.004})


func test_t19_estimates_without_a_roll() -> String:
	var rng := _rng(5)
	var state := rng.state
	var hunter := _top_signal()
	hunter.is_hunter = true
	var anomaly := SignalData.new()
	anomaly.is_event = true
	var hunter_id := Signals.estimate(hunter, rng)
	var anomaly_id := Signals.estimate(anomaly, rng)
	if rng.state != state:
		return "a roll was made"
	if hunter_id != &"HUNTER" or Ids.ESTIMATE_NAMES[hunter_id] != "anomalous — priority track":
		return "the estimate of a Hunter is '%s'" % hunter_id
	if anomaly_id != &"EVENT" \
			or Ids.ESTIMATE_NAMES[anomaly_id] != "non-standard — manual review advised":
		return "the estimate of an anomaly is '%s'" % anomaly_id
	return ""


# --- The readout ---

func test_t2_no_markup() -> String:
	for s in _every_signature():
		for hunter in [false, true]:
			s.is_hunter = hunter
			for catalogued in [false, true]:
				for id in Ids.ESTIMATES:
					for verified in [false, true]:
						var values := Signals.readout(s, catalogued, id, verified)
						for key in values:
							var text := str(values[key])
							if text.contains("<") or text.contains("["):
								return "%s contains markup: %s" % [key, text]
	return ""


func _every_signature() -> Array[SignalData]:
	var result: Array[SignalData] = []
	for phase in PHASES:
		for source in SOURCES:
			for signal_type in SIGNAL_TYPES:
				result.append(_set_signal(phase, source, signal_type, 42))
	return result


func test_t21_the_example_of_the_spec() -> String:
	var values := Signals.readout(_top_signal(), false, &"ELEVATED", false)
	var expected := {
		"hunter_banner": "",
		"catalogued": false,
		"archive_status": "Uncatalogued — not in mission archive",
		"radial_readout": "spectral energy biased toward the observer (closing geometry suspected)",
		"origin_class": "Habitable planet",
		"origin_confidence": "moderate",
		"modulation_family": "unresolved",
		"range_low": 40,
		"range_high": 50,
		"range_nominal": 42,
		"sector": "S",
		"technosignature": "elevated",
		"operator_note": "Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only.",
	}
	return "" if values == expected else "the readout is %s" % values


func test_t22_every_text() -> String:
	var radial := {
		&"BLUE_SHIFT": "spectral energy biased toward the observer (closing geometry suspected)",
		&"RED_SHIFT": "spectral energy biased away from the observer (receding geometry suspected)",
		&"NEUTRAL": "no decisive radial component in this integration window",
	}
	var origins := {
		&"HABITABLE_PLANET": "Habitable planet",
		&"GAS_GIANT": "Gas giant",
		&"NEUTRON_STAR": "Neutron star",
		&"ROGUE_PLANET": "Rogue planet",
		&"BINARY_SYSTEM": "Binary star system",
	}
	var estimates := {
		&"LOW": "low",
		&"MODERATE": "moderate",
		&"ELEVATED": "elevated",
		&"HUNTER": "anomalous — priority track",
		&"EVENT": "non-standard — manual review advised",
	}
	for s in _every_signature():
		for hunter in [false, true]:
			s.is_hunter = hunter
			for id in estimates:
				var values := Signals.readout(s, true, id, false)
				var expected := {
					"hunter_banner": "TRACK CLASS: HOSTILE INTERCEPT — respond immediately" if hunter else "",
					"catalogued": true,
					"archive_status": "Catalogued — prior encounter on record",
					"radial_readout": radial[s.phase],
					"origin_class": origins[s.source],
					"origin_confidence": "high",
					"modulation_family": "unresolved",
					"technosignature": estimates[id],
				}
				for key in expected:
					if values[key] != expected[key]:
						return "%s of %s is '%s'" % [key, s.signature(), values[key]]
	return ""


func test_t23_range_estimate() -> String:
	# Distance, range error, low, high.
	var rows := [
		[50, 0, 45, 55], [3, 0, 1, 8], [1, -8, 1, -2], [100, 8, 103, 113], [118, 0, 113, 120],
	]
	for row in rows:
		var s := _top_signal()
		s.distance = row[0]
		s.range_error = row[1]
		var values := Signals.readout(s, false, &"LOW", false)
		var actual := [values["range_nominal"], row[1], values["range_low"], values["range_high"]]
		if actual != row:
			return "expected %s, got %s" % [row, actual]
	return ""


func test_t24_reading_uses_no_chance() -> String:
	var rng := _rng(24)
	var s := Signals.generate(rng)
	var id := Signals.estimate(s, rng)
	var state := rng.state
	var before := s.to_dict()
	for verified in [false, true]:
		var first := Signals.readout(s, false, id, verified)
		for i in 100:
			if Signals.readout(s, false, id, verified) != first:
				return "reading %d differs (verified: %s)" % [i, verified]
	if s.to_dict() != before:
		return "reading changed the signal"
	return "" if rng.state == state else "reading made a roll"


func test_t25_catalogued_between_two_readings() -> String:
	var s := _top_signal()
	var expected := Signals.readout(s, false, &"ELEVATED", false)
	expected["catalogued"] = true
	expected["archive_status"] = "Catalogued — prior encounter on record"
	var second := Signals.readout(s, true, &"ELEVATED", false)
	if second["modulation_family"] != "unresolved":
		return "the second reading names the modulation %s" % second["modulation_family"]
	return "" if second == expected else "the second reading is %s" % second


## Every signal type with its display name, the anomaly-only one included.
const MODULATIONS := {
	&"NATURAL": "Natural phenomena",
	&"SIMPLE": "Simple repeating pattern",
	&"COMPLEX": "Complex modulation",
	&"MATHEMATICAL": "Mathematical sequences",
	&"BROADCAST": "Directed broadcast",
	&"REPEATING_ECHO": "Repeating Echo",
}


## Returns "" if no value but the skipped one holds the name or the id of any type.
func _check_names_no_modulation(values: Dictionary, skipped := "") -> String:
	for key in values:
		if key == skipped:
			continue
		var text := str(values[key]).to_lower()
		for type: StringName in MODULATIONS:
			if text.contains(MODULATIONS[type].to_lower()) or text.contains(String(type).to_lower()):
				return "%s tells the modulation %s: %s" % [key, type, values[key]]
	return ""


func test_t27_unverified_readout_names_no_modulation() -> String:
	for catalogued in [false, true]:
		for id in [&"LOW", &"MODERATE", &"ELEVATED"]:
			var first := {}
			for type: StringName in MODULATIONS:
				var s := _top_signal()
				s.signal_type = type
				var values := Signals.readout(s, catalogued, id, false)
				if values["modulation_family"] != "unresolved":
					return "%s reads '%s'" % [type, values["modulation_family"]]
				var problem := _check_names_no_modulation(values)
				if problem != "":
					return "%s: %s" % [type, problem]
				if first.is_empty():
					first = values
				elif values != first:
					return "%s can be told from the others: %s" % [type, values]
	return ""


func test_t28_verified_readout_names_the_modulation() -> String:
	for type in SIGNAL_TYPES:
		var s := _top_signal()
		s.signal_type = type
		var expected := Signals.readout(s, false, &"LOW", false)
		expected["modulation_family"] = MODULATIONS[type]
		var values := Signals.readout(s, false, &"LOW", true)
		if values != expected:
			return "%s reads %s" % [type, values]
		var problem := _check_names_no_modulation(values, "modulation_family")
		if problem != "":
			return "%s: %s" % [type, problem]
	return ""


func test_t29_modulation_of_a_hunter_stays_unresolved() -> String:
	for type in SIGNAL_TYPES:
		var s := _top_signal()
		s.signal_type = type
		s.is_hunter = true
		for verified in [false, true]:
			for id in [&"LOW", &"HUNTER"]:
				var values := Signals.readout(s, false, id, verified)
				if values["modulation_family"] != "unresolved":
					return "%s reads '%s'" % [type, values["modulation_family"]]
				var problem := _check_names_no_modulation(values)
				if problem != "":
					return "%s: %s" % [type, problem]
	return ""
