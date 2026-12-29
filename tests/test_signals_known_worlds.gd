extends "res://tests/test_known_worlds_support.gd"
## The signal of a returning world: T30 to T37 of hub/specs/signals.md. A number here is
## always that spec's. Expected numbers and texts are literals copied from the spec.

const SAMPLES := 20000
const ESTIMATES := {&"LOW": 0.1485, &"MODERATE": 0.2870, &"ELEVATED": 0.5645}
const KEPT := [
	"threat_level", "phase", "source", "signal_type", "distance", "traits", "is_civilization",
	"is_threat",
]
const READOUT_KEYS := [
	"hunter_banner", "catalogued", "archive_status", "radial_readout", "origin_class",
	"origin_confidence", "modulation_family", "range_low", "range_high", "range_nominal",
	"sector", "technosignature", "operator_note",
]


## The record W, with these fields of its signal set differently.
func _w(changes := {}, stage := &"EMERGING") -> KnownWorld:
	var world := KnownWorld.new()
	world.number = 1
	world.signal_data = _threat(false, [&"FRAGILE", &"NATURALLY_STEALTHY"])
	for field in changes:
		if field == "traits":
			world.signal_data.traits.assign(changes[field])
		else:
			world.signal_data.set(field, changes[field])
	world.first_turn = 5
	world.last_seen_turn = 5
	world.stage = stage
	return world


# signals.md T30
func test_known_world_is_0_for_whatever_is_generated() -> String:
	var problems := []
	var rng := _rng(1)
	for i in 1000:
		_same(problems, "generated signal", Signals.generate(rng).known_world, 0)
		_same(problems, "Hunter", Signals.generate_hunter(rng).known_world, 0)
	for type in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		_same(problems, type, Anomalies.create(type, rng).known_world, 0)
	var target := Signals.generate(rng)
	_same(problems, "to_dict() with 0", target.to_dict().get("known_world"), 0)
	target.known_world = 3
	_same(problems, "to_dict() with 3", target.to_dict().get("known_world"), 3)
	return _report(problems)


# signals.md T31
func test_what_a_returning_signal_keeps() -> String:
	var problems := []
	for changes: Dictionary in [
		{}, {"phase": &"RED_SHIFT"}, {"phase": &"NEUTRAL"}, {"signal_type": &"COMPLEX"},
		{"signal_type": &"MATHEMATICAL"}, {"signal_type": &"BROADCAST"}, {"distance": 1},
		{"distance": 100}, {"threat_level": 1}, {"threat_level": 100}, {"traits": []},
	]:
		for seed_value in range(1, 11):
			var world := _w(changes)
			var target := Signals.generate_returning(world, _rng(seed_value))
			for field in KEPT:
				_same(problems, "%s: %s" % [changes, field], target.get(field), world.signal_data.get(field))
			_fields(problems, str(changes), target, {
				"is_civilization": true, "is_threat": true, "known_world": 1, "is_hunter": false,
				"is_event": false,
			})
			_same(problems, "%s: signature" % changes, target.signature(), world.signal_data.signature())
	var plain := Signals.generate_returning(_w(), _rng(1))
	_fields(problems, "W", plain, {
		"threat_level": 50, "phase": &"BLUE_SHIFT", "source": &"HABITABLE_PLANET",
		"signal_type": &"COMPLEX", "distance": 50,
	})
	_same(problems, "W: traits", Array(plain.traits), [&"FRAGILE", &"NATURALLY_STEALTHY"])
	return _report(problems)


# signals.md T32
func test_a_returning_signal_shares_nothing_with_the_record() -> String:
	var problems := []
	var world := _w()
	var before := world.to_dict()
	var target := Signals.generate_returning(world, _rng(1))
	_same(problems, "the same object", is_same(target, world.signal_data), false)
	_same(problems, "the same list of traits", is_same(target.traits, world.signal_data.traits), false)
	_same(problems, "record after the making", world.to_dict(), before)
	target.distance = 1
	target.traits.append(&"HIVE_MIND")
	_same(problems, "record after the changes", world.to_dict(), before)
	return _report(problems)


# signals.md T33
func test_what_makes_a_returning_signal_powerful() -> String:
	var problems := []
	for row in [
		# the record's is_powerful; the signal's for each stage
		[false, {&"EMERGING": false, &"DEVELOPING": false, &"ADVANCED": true}],
		[true, {&"EMERGING": true, &"DEVELOPING": true, &"ADVANCED": true}],
	]:
		for stage in STAGES:
			for traits in [[&"FRAGILE", &"NATURALLY_STEALTHY"],
					[&"FRAGILE", &"NATURALLY_STEALTHY", TECHNOLOGICALLY_ADVANCED]]:
				for seed_value in range(1, 11):
					var world := _w({"is_powerful": row[0], "traits": traits}, stage)
					var target := Signals.generate_returning(world, _rng(seed_value))
					var label := "%s, record %s, traits %s" % [stage, row[0], traits]
					_same(problems, label, target.is_powerful, row[1][stage])
					_same(problems, "%s: traits after" % label, Array(target.traits), traits)
					_same(problems, "%s: record after" % label, world.signal_data.is_powerful, row[0])
	return _report(problems)


# signals.md T34
func test_the_two_rolls_of_a_returning_signal() -> String:
	var problems := []
	var errors := {}
	var confidences := {}
	for seed_value in range(1, 201):
		var rng := _rng(seed_value)
		var target := Signals.generate_returning(_w(), rng)
		var by_hand := _rng(seed_value)
		var range_error := by_hand.randi_range(-8, 8)
		var confidence := &"HIGH" if by_hand.randf() > 0.25 else &"MODERATE"
		_fields(problems, "seed %d" % seed_value, target,
				{"range_error": range_error, "confidence": confidence})
		_same(problems, "seed %d: rng.state" % seed_value, rng.state, by_hand.state)
		errors[target.range_error] = true
		confidences[target.confidence] = true
	_same(problems, "number of confidences", confidences.size(), 2)
	if errors.size() < 10:
		problems.append("only %d values of the range error occur" % errors.size())
	return _report(problems)


# signals.md T35
func test_shares_of_the_new_reading_and_its_estimate() -> String:
	var problems := []
	var world := _w()
	var rng := _rng(1)
	var counts := {}
	for i in SAMPLES:
		var target := Signals.generate_returning(world, rng)
		for value in [target.range_error, "confidence %s" % target.confidence,
				"estimate %s" % Signals.estimate(target, rng)]:
			counts[value] = counts.get(value, 0) + 1
	var shares := {"confidence HIGH": 0.75}
	for id in ESTIMATES:
		shares["estimate %s" % id] = ESTIMATES[id]
	for value in shares:
		if not Helpers.share_ok(counts.get(value, 0), SAMPLES, shares[value]):
			problems.append("%s: %d of %d, expected %s" % [value, counts.get(value, 0), SAMPLES, shares[value]])
	for error in range(-8, 9):
		if not Helpers.share_ok(counts.get(error, 0), SAMPLES, 1.0 / 17.0, 0.01):
			problems.append("range error %d: %d of %d" % [error, counts.get(error, 0), SAMPLES])
	# 17 range errors, 2 confidences and 3 estimates: nothing else occurs.
	_same(problems, "different values", counts.size(), 22)
	return _report(problems)


# signals.md T36
func test_the_base_readout_does_not_tell_a_returning_world() -> String:
	var problems := []
	for stage in STAGES:
		var target := Signals.generate_returning(_w({}, stage), _rng(1))
		var new_signal := target.copy()
		new_signal.known_world = 0
		for catalogued in [false, true]:
			for verified in [false, true]:
				for estimate in ESTIMATES:
					var label := "%s, %s, catalogued %s, verified %s" % [stage, estimate, catalogued, verified]
					var readout := Signals.readout(target, catalogued, estimate, verified)
					_same(problems, "%s: readout" % label, readout,
							Signals.readout(new_signal, catalogued, estimate, verified))
					var keys := readout.keys()
					keys.sort()
					var expected := READOUT_KEYS.duplicate()
					expected.sort()
					_same(problems, "%s: keys" % label, keys, expected)
					for key in readout:
						for word in ["kw-", "emerging", "developing", "advanced"]:
							if str(readout[key]).to_lower().contains(word):
								problems.append("%s: %s holds %s" % [label, key, word])
	return _report(problems)


# signals.md T37
func test_the_spectrum_of_a_returning_world() -> String:
	var problems := []
	var spectra := []
	for case in [[3, &"HIGH", 1696576], [3, &"MODERATE", 1696578], [4, &"HIGH", 1696580]]:
		var target := _threat()
		target.range_error = case[0]
		target.confidence = case[1]
		for attempt in [1, 2]:
			_same(problems, "seed of %s, attempt %d" % [case, attempt],
					Analyzer.spectrum_seed(target, attempt), case[2] + attempt - 1)
			var bands := Analyzer.spectrum(target, attempt)
			_same(problems, "spectrum of %s, attempt %d, seen before" % [case, attempt],
					bands in spectra, false)
			spectra.append(bands)
	for changes: Dictionary in [
		{"known_world": 1}, {"is_powerful": true}, {"traits": [&"FRAGILE"]},
		{"known_world": 1, "is_powerful": true, "traits": [&"FRAGILE"]},
	]:
		var target := _threat(changes.get("is_powerful", false), changes.get("traits", []))
		target.known_world = changes.get("known_world", 0)
		for attempt in [1, 2]:
			_same(problems, "%s: seed %d" % [changes, attempt],
					Analyzer.spectrum_seed(target, attempt), 1696575 + attempt)
			_same(problems, "%s: spectrum %d" % [changes, attempt],
					Analyzer.spectrum(target, attempt), spectra[attempt - 1])
	return _report(problems)
