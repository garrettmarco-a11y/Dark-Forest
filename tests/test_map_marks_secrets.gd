extends "res://tests/test_map_marks_support.gd"
## What a mark never shows, and that asking changes nothing: T14 to T17 of
## hub/specs/galactic_map.md (R13 and R1). The rest is in test_map_marks.gd.


## Checks the bearing and the sector of each entry against its signal, and returns the
## entries without them, for signals whose bearings rightly differ.
func _without_bearings(problems: Array, label: String, state: GameState, signals: Array) -> Array:
	var result := MapMarks.entries(state)
	_same(problems, "%s: number of marks" % label, result.size(), signals.size())
	if result.size() != signals.size():
		return []
	for i in result.size():
		_same(problems, "%s: bearing of %d" % [label, i], result[i]["bearing"], signals[i].bearing())
		_same(problems, "%s: sector of %d" % [label, i], result[i]["sector"], signals[i].sector())
		result[i].erase("bearing")
		result[i].erase("sector")
	return result


func test_t14_a_quiet_threat_looks_like_a_quiet_harmless_world() -> String:
	var problems := []
	var harmless := _threat()
	harmless.is_threat = false
	harmless.threat_level = 20
	var other := _harmless()
	# A second world, so that the order is compared too.
	var expected_state := _state()
	_add(expected_state, harmless)
	_add(expected_state, other, &"EMERGING", 6)
	var expected := _without_bearings(problems, "harmless", expected_state, [harmless, other])
	_same(problems, "harmless: kinds", _kinds(expected), [&"QUIET", &"QUIET"])
	for stage in STAGES:
		var threat := _threat()
		var state := _state()
		var world := _add(state, threat, stage)
		_add(state, other, &"EMERGING", 6)
		_same(problems, "%s: a threat" % stage, world.is_living_threat(), true)
		_same(problems, "%s: the seen stage" % stage, world.seen_stage, &"EMERGING")
		_same(problems, stage, _without_bearings(problems, stage, state, [threat, other]), expected)
	return _report(problems)


func test_t15_a_natural_signal_looks_like_a_civilization() -> String:
	var problems := []
	var plain := _threat()
	var expected := _without_bearings(problems, "T", _state(plain), [plain])
	_same(problems, "T: not verified", expected.map(func(entry: Dictionary) -> bool:
		return entry["sharp"]), [false])
	for case in [
		# a civilization or not, the modulation, the traits, is_powerful
		[false, &"COMPLEX", [], false],
		[false, &"NATURAL", [&"FRAGILE", &"HIVE_MIND"], true],
		[false, &"SIMPLE", [&"AGGRESSIVE"], false],
		[true, &"BROADCAST", [&"AGGRESSIVE", TECHNOLOGICALLY_ADVANCED], true],
		[true, &"MATHEMATICAL", [&"NATURALLY_STEALTHY"], false],
	]:
		var target := _threat() if case[0] else _natural()
		target.signal_type = case[1]
		target.traits.assign(case[2])
		target.is_powerful = case[3]
		_same(problems, str(case), _without_bearings(problems, str(case), _state(target), [target]),
				expected)
	# A natural signal from the same source has the same bearing as well.
	var noise := _threat()
	noise.signal_type = &"NATURAL"
	noise.is_civilization = false
	noise.is_threat = false
	_same(problems, "the same source", MapMarks.entries(_state(noise)),
			MapMarks.entries(_state(plain)))
	return _report(problems)


## Every value in it, those in arrays and dictionaries too, with the keys.
func _values_in(value: Variant) -> Array:
	var result := [value]
	if value is Dictionary:
		for key in value:
			result.append_array(_values_in(key))
			result.append_array(_values_in(value[key]))
	elif value is Array:
		for item in value:
			result.append_array(_values_in(item))
	return result


## Adds to the problems if a value is an object, or one of the numbers that must not be
## there. A bearing may happen to be one of them, so it is left out.
func _check_values(problems: Array, label: String, state: GameState, secrets: Array) -> void:
	var entries := MapMarks.entries(state)
	_same(problems, "%s: number of marks" % label, entries.size(), 1)
	for entry in entries:
		for value in _values_in(entry):
			_same(problems, "%s: %s is an object" % [label, value], value is Object, false)
		entry.erase("bearing")
		for value in _values_in(entry):
			var is_secret := (value is int or value is float) and secrets.has(int(value))
			_same(problems, "%s: %s is told" % [label, value], is_secret, false)


func test_t16_no_objects_and_no_true_distance() -> String:
	var problems := []
	var quiet := _state()
	_add(quiet, _threat())
	_check_values(problems, "T4", quiet, [50, 3])
	for case in [
		# As in T10; the numbers that must not be there.
		[&"UNUSED", &"UNUSED", false, [60, 4]], [&"FAILED", &"UNUSED", false, [60, 4]],
		[&"UNUSED", &"SUCCEEDED", false, [60, 4]], [&"SUCCEEDED", &"UNUSED", false, [4]],
		[&"UNUSED", &"UNUSED", true, [4]],
	]:
		var state := _state(_threat_at(60, 4))
		state.recon_states = {PROBE: case[0], SPY: case[1]}
		state.analyzer_verified = case[2]
		_check_values(problems, str(case), state, case[3])
	# With every kind there is no object either.
	for value in _values_in(MapMarks.entries(_all_kinds())):
		_same(problems, "T2: %s is an object" % [value], value is Object, false)
	return _report(problems)


## Changes every value of the entry, those of its world too.
func _spoil(entry: Dictionary) -> void:
	for key in entry["world"]:
		entry["world"][key] = null
	entry["world"]["more"] = 1
	for key in entry:
		entry[key] = null
	entry["more"] = 1


func test_t17_asking_changes_nothing() -> String:
	var problems := []
	var state := _all_kinds()
	state.add_log("One line.")
	var rng := _rng(7)
	var before := [state.snapshot(), state.log_entries.size(), rng.state]
	var first := MapMarks.entries(state)
	# It is given no generator, so what it could reach is the global one.
	seed(5)
	var next := randi()
	seed(5)
	for i in 20:
		_same(problems, "call %d" % i, MapMarks.entries(state), first)
	_same(problems, "the global generator", randi(), next)
	_same(problems, "snapshot, log and generator",
			[state.snapshot(), state.log_entries.size(), rng.state], before)
	var changed := MapMarks.entries(state)
	for entry in changed:
		_spoil(entry)
	changed.clear()
	_same(problems, "the state after changing the entries", state.snapshot(), before[0])
	_same(problems, "the entries after changing others", MapMarks.entries(state), first)
	return _report(problems)
