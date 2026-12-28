extends RefCounted
## Tests of what sets the traces of one modulation apart: T29 to T36 of
## hub/specs/scope.md, whose numbers these are. Ids and values are literals copied from it.

const TYPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
]
const TYPES_OF_PLAY: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST",
]
const PHASES_OF_PLAY: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"]
const SOURCES: Array[StringName] = [
	&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
]
const FACTORS: Array[String] = ["frequency", "amplitude", "shift"]
const NEUTRAL_FACTORS := {"frequency": 1.0, "amplitude": 1.0, "shift": 0.0}
const FACTOR_TOLERANCE := 0.000001
const HEIGHT_TOLERANCE := 0.0001

## R15: the lowest and the highest frequency.
const FREQUENCY_LIMITS := {
	&"NATURAL": [0.75, 1.25], &"SIMPLE": [0.75, 1.25], &"COMPLEX": [0.75, 0.89],
	&"MATHEMATICAL": [1.00, 1.40], &"BROADCAST": [1.07, 1.30], &"REPEATING_ECHO": [0.75, 1.25],
}

## T29: distance, source, amplitude, shift, and the frequency by column.
const FIXED_FACTORS := [
	[42, &"HABITABLE_PLANET", 0.945455, 0.11, [0.835859, 0.774040, 1.068687, 1.109495]],
	[7, &"GAS_GIANT", 0.960606, 0.86, [0.962121, 0.809394, 1.169697, 1.167576]],
	[42, &"NEUTRON_STAR", 0.884848, 0.31, [1.037879, 0.830606, 1.230303, 1.202424]],
	[100, &"BINARY_SYSTEM", 0.757576, 0.69, [0.967172, 0.810808, 1.173737, 1.169899]],
	[50, &"NEUTRON_STAR", 0.969697, 0.99, [1.017677, 0.824949, 1.214141, 1.193131]],
]
const FREQUENCY_COLUMNS := {
	&"NATURAL": 0, &"SIMPLE": 0, &"REPEATING_ECHO": 0, &"COMPLEX": 1, &"MATHEMATICAL": 2,
	&"BROADCAST": 3,
}

## T30: phase, source, distance, seed, position and time of cases G to J.
const CASES := [
	[&"NEUTRAL", &"HABITABLE_PLANET", 42, 17841, 0.2, 0.0],
	[&"BLUE_SHIFT", &"GAS_GIANT", 7, 2506, 0.2, 2.0],
	[&"RED_SHIFT", &"NEUTRON_STAR", 42, 12741, 0.8, -40.0],
	[&"NEUTRAL", &"BINARY_SYSTEM", 100, 24699, 0.47, 10.0],
]
const HEIGHTS := {
	&"NATURAL": [0.007336, 0.257230, 0.051490, -0.145551],
	&"SIMPLE": [0.803636, 0.816515, -0.752121, 0.643939],
	&"COMPLEX": [-0.822274, -0.092656, -0.132626, 0.530570],
	&"MATHEMATICAL": [0.709091, -0.624394, 0.176970, -0.492424],
	&"BROADCAST": [0.102925, 0.068590, -0.732482, -0.631579],
	&"REPEATING_ECHO": [0.889317, -0.856364, -0.000061, -0.495455],
}

## T31: the time for a distance, by its remainder by 5.
const TIMES_BY_DISTANCE: Array[float] = [0.0, 0.3, 10.0, -7.3, -40.0]
const LAST_POSITION := 400
## Position 0.8.
const TAIL_START := 320

## T32: distance and source of both signals of a pair.
const PAIRS := [
	[[42, &"HABITABLE_PLANET"], [43, &"HABITABLE_PLANET"]],
	[[42, &"HABITABLE_PLANET"], [42, &"GAS_GIANT"]],
	[[20, &"HABITABLE_PLANET"], [80, &"NEUTRON_STAR"]],
]
const PAIR_TIMES: Array[float] = [0.0, 0.3, 2.0, 10.0, -7.3, -40.0]
## R15, part 7: the least difference of each pair.
const LEAST_DIFFERENCES := {
	&"NATURAL": [0.346, 0.290, 0.341],
	&"SIMPLE": [0.694, 0.617, 0.741],
	&"COMPLEX": [0.314, 0.284, 0.226],
	&"MATHEMATICAL": [0.272, 0.453, 0.495],
	&"BROADCAST": [0.499, 0.370, 0.457],
}


# --- Helpers ---

func _signal(type: StringName, phase := &"NEUTRAL", source := &"HABITABLE_PLANET",
		distance := 42) -> SignalData:
	var result := SignalData.new()
	result.signal_type = type
	result.phase = phase
	result.source = source
	result.distance = distance
	return result


## The heights of a signal's trace at these positions, with its own seed and factors.
func _heights(target: SignalData, positions: Array, time: float) -> Array[float]:
	var factors := ScopeTrace.variation_for(target)
	var seed_value := ScopeTrace.seed_for(target)
	var result: Array[float] = []
	for position: float in positions:
		result.append(ScopeTrace.height(target.signal_type, target.phase, seed_value, position,
				time, factors["frequency"], factors["amplitude"], factors["shift"]))
	return result


## The positions i / last, from 0 to 1.
func _positions(last: int) -> Array:
	return range(last + 1).map(func(i): return float(i) / last)


func _largest_difference(a: Array[float], b: Array[float]) -> float:
	var result := 0.0
	for i in a.size():
		result = maxf(result, absf(a[i] - b[i]))
	return result


## The four features of R15, part 5, and the largest height, for heights at 401 positions.
func _features(heights: Array[float]) -> Dictionary:
	var levels := {}
	var turns := 0
	var crossings := 0
	var largest := 0.0
	var largest_in_tail := 0.0
	# 1 while the trace rises, -1 while it falls.
	var direction := 0
	for i in heights.size():
		var value := heights[i]
		levels[roundi(value * 10000)] = true
		largest = maxf(largest, absf(value))
		if i >= TAIL_START:
			largest_in_tail = maxf(largest_in_tail, absf(value))
		if i == 0:
			continue
		var before := heights[i - 1]
		if (value >= 0) != (before >= 0):
			crossings += 1
		if absf(value - before) < 1e-9:
			continue
		var now := 1 if value > before else -1
		if direction != 0 and now != direction:
			turns += 1
		direction = now
	return {
		"levels": levels.size(), "turns": turns, "crossings": crossings,
		"tail": largest_in_tail / largest if largest > 0 else 0.0, "largest": largest,
	}


## The type these features tell, by the five steps of R15, part 5.
func _told_type(features: Dictionary) -> StringName:
	if features["levels"] <= 2:
		return &"SIMPLE"
	if features["levels"] <= 8:
		return &"MATHEMATICAL"
	if features["turns"] >= 100:
		return &"NATURAL"
	if features["tail"] < 0.03:
		return &"REPEATING_ECHO"
	return &"COMPLEX" if features["crossings"] <= 13 else &"BROADCAST"


# --- Tests ---

func test_t29_fixed_factors() -> String:
	var problems := []
	for row: Array in FIXED_FACTORS:
		for type in TYPES:
			var expected := {
				"frequency": row[4][FREQUENCY_COLUMNS[type]], "amplitude": row[2], "shift": row[3],
			}
			var factors := ScopeTrace.variation_for(_signal(type, &"NEUTRAL", row[1], row[0]))
			if factors.size() != 3 or not factors.has_all(FACTORS):
				return "the factors are %s" % factors
			for factor in FACTORS:
				if absf(factors[factor] - expected[factor]) > FACTOR_TOLERANCE:
					problems.append("%s, %d ly, %s: %s is %f, not %f" % [
							type, row[0], row[1], factor, factors[factor], expected[factor]])
	return "; ".join(problems)


func test_t29_limits() -> String:
	for type in TYPES:
		var low := {"frequency": INF, "amplitude": INF, "shift": INF}
		var high := {"frequency": -INF, "amplitude": -INF, "shift": -INF}
		for source in SOURCES:
			for distance in range(1, 101):
				var factors := ScopeTrace.variation_for(_signal(type, &"NEUTRAL", source, distance))
				for factor in FACTORS:
					low[factor] = minf(low[factor], factors[factor])
					high[factor] = maxf(high[factor], factors[factor])
		# The least and the largest found are the limits: none is passed, both are reached.
		var limits := {
			"frequency": FREQUENCY_LIMITS[type], "amplitude": [0.7, 1.0], "shift": [0.0, 0.99],
		}
		for factor in FACTORS:
			if absf(low[factor] - limits[factor][0]) > FACTOR_TOLERANCE \
					or absf(high[factor] - limits[factor][1]) > FACTOR_TOLERANCE:
				return "%s: %s goes from %f to %f, not %s" % [
						type, factor, low[factor], high[factor], limits[factor]]
	return ""


func test_t29_unknown_type() -> String:
	for type: StringName in [&"NO_SUCH_TYPE", &""]:
		var factors := ScopeTrace.variation_for(_signal(type))
		if factors != NEUTRAL_FACTORS:
			return "type '%s': %s" % [type, factors]
	return ""


func test_t30_fixed_heights() -> String:
	var problems := []
	for i in CASES.size():
		var case: Array = CASES[i]
		for type in TYPES:
			var target := _signal(type, case[0], case[1], case[2])
			if ScopeTrace.seed_for(target) != case[3]:
				problems.append("case %s: seed %d" % ["GHIJ"[i], ScopeTrace.seed_for(target)])
			var value := _heights(target, [case[4]], case[5])[0]
			if absf(value - HEIGHTS[type][i]) > HEIGHT_TOLERANCE:
				problems.append("%s case %s: %f, not %f" % [type, "GHIJ"[i], value, HEIGHTS[type][i]])
	return "; ".join(problems)


## 9,000 traces of 401 heights. Prints the least and the largest of each feature.
func test_t31_families_are_distinct() -> String:
	var started := Time.get_ticks_msec()
	var positions := _positions(LAST_POSITION)
	var low := {}
	var high := {}
	for type in TYPES:
		low[type] = {}
		high[type] = {}
		for phase in PHASES_OF_PLAY:
			for source in SOURCES:
				for distance in range(1, 101):
					var time := TIMES_BY_DISTANCE[distance % 5]
					var found := _features(
							_heights(_signal(type, phase, source, distance), positions, time))
					var told := _told_type(found)
					if told != type:
						return "%s, %s, %s, %d ly, time %s is told as %s: %s" % [
								type, phase, source, distance, time, told, found]
					for feature: String in found:
						low[type][feature] = minf(low[type].get(feature, INF), found[feature])
						high[type][feature] = maxf(high[type].get(feature, -INF), found[feature])
	for type in TYPES:
		var ranges: Array = low[type].keys().map(func(feature: String) -> String:
			return "%s %s to %s" % [feature, snappedf(low[type][feature], 0.0001),
					snappedf(high[type][feature], 0.0001)])
		print("  scope, %s: %s" % [type, ", ".join(ranges)])
	print("  scope, families: %d ms" % (Time.get_ticks_msec() - started))

	var problems := []
	for type in TYPES:
		if high[type]["largest"] > 1.0 or low[type]["largest"] < 0.5:
			problems.append("%s: the largest height is from %f to %f" % [
					type, low[type]["largest"], high[type]["largest"]])
		if type != &"NATURAL" and high[type]["turns"] > 40:
			problems.append("%s has %d turns" % [type, high[type]["turns"]])
	for type: StringName in [&"NATURAL", &"COMPLEX", &"BROADCAST", &"REPEATING_ECHO"]:
		if low[type]["levels"] < 200:
			problems.append("%s has %d levels" % [type, low[type]["levels"]])
	for row in [[&"SIMPLE", 2], [&"MATHEMATICAL", 8]]:
		if low[row[0]]["levels"] != row[1] or high[row[0]]["levels"] != row[1]:
			problems.append("%s has %d to %d levels" % [
					row[0], low[row[0]]["levels"], high[row[0]]["levels"]])
	if low[&"NATURAL"]["turns"] < 200:
		problems.append("NATURAL has %d turns" % low[&"NATURAL"]["turns"])
	if high[&"REPEATING_ECHO"]["tail"] >= 0.01:
		problems.append("the tail of REPEATING_ECHO is %f" % high[&"REPEATING_ECHO"]["tail"])
	for type: StringName in [&"COMPLEX", &"BROADCAST"]:
		if low[type]["tail"] <= 0.05:
			problems.append("the tail of %s is %f" % [type, low[type]["tail"]])
	if high[&"COMPLEX"]["crossings"] > 12:
		problems.append("COMPLEX has %d crossings" % high[&"COMPLEX"]["crossings"])
	if low[&"BROADCAST"]["crossings"] < 15:
		problems.append("BROADCAST has %d crossings" % low[&"BROADCAST"]["crossings"])
	return "; ".join(problems)


func test_t32_two_signals_of_one_family_differ() -> String:
	var problems := []
	var positions := _positions(100)
	for type in TYPES_OF_PLAY:
		for i in PAIRS.size():
			var least := INF
			for phase in PHASES_OF_PLAY:
				var a := _signal(type, phase, PAIRS[i][0][1], PAIRS[i][0][0])
				var b := _signal(type, phase, PAIRS[i][1][1], PAIRS[i][1][0])
				for factor in FACTORS:
					if ScopeTrace.variation_for(a)[factor] == ScopeTrace.variation_for(b)[factor]:
						problems.append("%s, pair %d: the same %s" % [type, i, factor])
				for time in PAIR_TIMES:
					var heights_a := _heights(a, positions, time)
					var heights_b := _heights(b, positions, time)
					var sum := 0.0
					for place in positions.size():
						sum += absf(heights_a[place] - heights_b[place])
					var difference := sum / positions.size()
					least = minf(least, difference)
					if difference < 0.2:
						problems.append("%s, %s, pair %d, time %s: they differ by %f" % [
								type, phase, i, time, difference])
			# Half of the last digit given.
			if absf(least - LEAST_DIFFERENCES[type][i]) > 0.00051:
				problems.append("%s, pair %d: the least difference is %f, not %f" % [
						type, i, least, LEAST_DIFFERENCES[type][i]])
	return "; ".join(problems)


func test_t33_a_returning_world_is_recognised() -> String:
	var positions := range(40).map(func(i): return (i + 0.5) / 40)
	for type in TYPES_OF_PLAY:
		var first := _signal(type, &"RED_SHIFT", &"GAS_GIANT", 73)
		first.range_error = -8
		first.confidence = &"HIGH"
		var expected := [ScopeTrace.variation_for(first), ScopeTrace.seed_for(first),
				_heights(first, positions, 0.3)]
		for stage: StringName in [&"DEVELOPING", &"ADVANCED"]:
			var world := KnownWorld.new()
			world.number = 1
			world.signal_data = first.copy()
			world.stage = stage
			var range_errors := {}
			var confidences := {}
			for seed_value in 20:
				var rng := RandomNumberGenerator.new()
				rng.seed = seed_value
				var target := Signals.generate_returning(world, rng)
				range_errors[target.range_error] = true
				confidences[target.confidence] = true
				var found := [ScopeTrace.variation_for(target), ScopeTrace.seed_for(target),
						_heights(target, positions, 0.3)]
				if found != expected:
					return "%s, %s, generator %d: it returns as %s, not %s" % [
							type, stage, seed_value, found, expected]
			if range_errors.size() < 2 or confidences.size() != 2:
				return "it proves nothing: range errors %s, confidences %s" % [
						range_errors.keys(), confidences.keys()]
	return ""


func test_t34_a_real_signal_like_the_example() -> String:
	if SignalData.new() is ScopeTrace.ExampleSignal:
		return "a plain signal is an example"
	for type in TYPES:
		var real := _signal(type, &"NEUTRAL", &"NEUTRON_STAR", 50)
		var example := ScopeTrace.example_signal(type, &"NEUTRAL")
		if not example is ScopeTrace.ExampleSignal:
			return "%s: the example is of another class" % type
		if real.to_dict() != example.to_dict():
			return "%s: they differ: %s and %s" % [type, real.to_dict(), example.to_dict()]
		if ScopeTrace.variation_for(example) != NEUTRAL_FACTORS:
			return "%s: the example is varied: %s" % [type, ScopeTrace.variation_for(example)]
		var factors := ScopeTrace.variation_for(real)
		if absf(factors["amplitude"] - 0.969697) > FACTOR_TOLERANCE \
				or absf(factors["shift"] - 0.99) > FACTOR_TOLERANCE:
			return "%s: the real signal has %s" % [type, factors]
	return ""


func test_t35_what_the_factors_depend_on() -> String:
	var hidden := {
		"threat_level": 77, "is_threat": true, "is_civilization": true, "is_powerful": true,
		"is_hunter": true, "range_error": 4, "confidence": &"HIGH", "known_world": 2,
		"phase": &"RED_SHIFT",
	}
	for type in TYPES:
		var target := _signal(type)
		var original := ScopeTrace.variation_for(target)
		target.traits.append(&"HIVE_MIND")
		if ScopeTrace.variation_for(target) != original:
			return "%s: a trait changes the factors" % type
		for field: String in hidden:
			target.set(field, hidden[field])
			if ScopeTrace.variation_for(target) != original:
				return "%s: %s changes the factors" % [type, field]
		for changed: SignalData in [
			_signal(type, &"NEUTRAL", &"HABITABLE_PLANET", 43), _signal(type, &"NEUTRAL", &"GAS_GIANT"),
		]:
			for factor in FACTORS:
				if ScopeTrace.variation_for(changed)[factor] == original[factor]:
					return "%s: %s is the same at %d ly, %s" % [
							type, factor, changed.distance, changed.source]
		for other in TYPES:
			var factors := ScopeTrace.variation_for(_signal(other))
			if factors["amplitude"] != original["amplitude"] or factors["shift"] != original["shift"]:
				return "%s and %s have another amplitude or shift" % [type, other]
			if absf(_frequency_share(other, factors) - _frequency_share(type, original)) \
					> FACTOR_TOLERANCE:
				return "%s and %s have another share of the frequency" % [type, other]
	return ""


func _frequency_share(type: StringName, factors: Dictionary) -> float:
	var limits: Array = FREQUENCY_LIMITS[type]
	return (factors["frequency"] - limits[0]) / (limits[1] - limits[0])


func test_t36_each_factor_changes_the_trace() -> String:
	var positions := _positions(LAST_POSITION)
	for type in TYPES:
		var highest: float = FREQUENCY_LIMITS[type][1]
		var traces: Array[Array] = []
		# Each differs from the one before in one factor.
		for factors in [[1.0, 1.0, 0.0], [highest, 1.0, 0.0], [highest, 0.7, 0.0], [highest, 0.7, 0.5]]:
			var trace: Array[float] = []
			for position: float in positions:
				trace.append(ScopeTrace.height(type, &"NEUTRAL", 1141, position, 0.3,
						factors[0], factors[1], factors[2]))
			traces.append(trace)
		for i in FACTORS.size():
			var difference := _largest_difference(traces[i], traces[i + 1])
			if difference <= 0.1:
				return "%s: %s changes the trace by only %f" % [type, FACTORS[i], difference]
		for i in positions.size():
			if absf(traces[2][i] - 0.7 * traces[1][i]) > 0.000001:
				return "%s: %f at amplitude 1 becomes %f at 0.7" % [type, traces[1][i], traces[2][i]]
	return ""
