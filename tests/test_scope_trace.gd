extends RefCounted
## Tests of scripts/ui/scope_trace.gd: T1 to T10, T24 and T25 of hub/specs/scope.md,
## whose numbers these are. T29 to T36 are in test_scope_variation.gd. Ids, colours and values are literals copied from it.

const TYPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
]
const PHASES: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL", &"ANOMALOUS"]
const TOLERANCE := 0.0001
const SPEED_TOLERANCE := 0.000001

## T1: phase, seed, position and time of cases A to F.
const CASES := [
	[&"NEUTRAL", 1141, 0.2, 0.0],
	[&"BLUE_SHIFT", 1141, 0.2, 2.0],
	[&"RED_SHIFT", 1141, 0.2, -2.0],
	[&"ANOMALOUS", 1141, 0.2, 2.0],
	[&"RED_SHIFT", 13041, 0.8, -40.0],
	[&"NEUTRAL", 13041, 0.47, 10.0],
]
const HEIGHTS := {
	&"NATURAL": [0.656350, -0.010116, 0.252898, 0.382114, 0.307368, -0.508573],
	&"SIMPLE": [0.85, -0.85, 0.85, -0.85, -0.85, 0.85],
	&"COMPLEX": [0.997303, -0.178679, -0.226829, 0.228638, -0.886967, -0.062579],
	&"MATHEMATICAL": [-0.15, 0.9, 0.4, 0.9, -0.15, 0.75],
	&"BROADCAST": [0.445808, 0.962134, -0.429486, -0.963093, 0.076554, 0.504367],
	&"REPEATING_ECHO": [0.574458, -0.823848, 0.656680, -0.823848, 0.002171, -0.857400],
}
## By case. The spec gives none for D.
const NOISES := {0: 0.225709, 1: 0.784811, 2: 0.200698, 4: 0.603437, 5: -0.364582}

## T3: the lowest and the highest frequency of each type.
const FREQUENCY_LIMITS := {
	&"NATURAL": [0.75, 1.25], &"SIMPLE": [0.75, 1.25], &"COMPLEX": [0.75, 0.89],
	&"MATHEMATICAL": [1.00, 1.40], &"BROADCAST": [1.07, 1.30], &"REPEATING_ECHO": [0.75, 1.25],
}

## R7 and R6: trace colour, wash, label, speed, a Hunter's speed.
const THEMES := {
	&"BLUE_SHIFT": [[80, 160, 255], [8, 18, 42], "◀◀ BLUE SHIFT · APPROACHING", 0.969697, 1.309091],
	&"RED_SHIFT": [[255, 100, 70], [42, 12, 8], "RED SHIFT · RECEEDING ▶▶", -0.848485, -1.145455],
	&"NEUTRAL": [[170, 170, 180], [16, 16, 22], "— NEUTRAL DOPPLER —", 0.545455, 0.736364],
	&"ANOMALOUS": [[190, 110, 255], [28, 10, 38], "▲ ANOMALOUS DOPPLER ▲", 0.666667, 0.9],
}
const HUNTER := [[255, 70, 70], [40, 8, 12], "◀◀ HOSTILE TRACK"]
const STANDBY := [[160, 160, 170], [12, 12, 18], "— STANDBY —", 0.0]

## T24: the seed of an example signal, by phase.
const EXAMPLE_SEEDS := {
	&"BLUE_SHIFT": 4249, &"RED_SHIFT": 12749, &"NEUTRAL": 21249, &"ANOMALOUS": 29749,
}
## T24: positions and times, and the heights there of an example signal in NEUTRAL.
const EXAMPLE_PLACES := [[0.2, 0.0], [0.8, 0.3], [0.35, 2.0], [0.47, 10.0]]
const EXAMPLE_HEIGHTS := {
	&"NATURAL": [-0.194752, 0.152550, 0.118160, -0.004055],
	&"SIMPLE": [0.85, 0.85, -0.85, 0.85],
	&"COMPLEX": [0.970264, -0.566876, -0.532929, -0.016809],
	&"MATHEMATICAL": [-0.3, 0.9, 0.4, 0.75],
	&"BROADCAST": [-0.668869, -0.055125, -0.581616, 0.348938],
	&"REPEATING_ECHO": [-0.861888, 0.002172, -0.519851, 0.639602],
}


# --- Helpers ---

func _signal(phase := &"NEUTRAL", type := &"COMPLEX", source := &"HABITABLE_PLANET",
		distance := 42, range_error := 3) -> SignalData:
	var result := SignalData.new()
	result.phase = phase
	result.signal_type = type
	result.source = source
	result.distance = distance
	result.range_error = range_error
	return result


## The height of a signal's trace, with its own seed and factors.
func _height(target: SignalData, position: float, time: float) -> float:
	var factors := ScopeTrace.variation_for(target)
	return ScopeTrace.height(target.signal_type, target.phase, ScopeTrace.seed_for(target),
			position, time, factors["frequency"], factors["amplitude"], factors["shift"])


func _hunter(phase: StringName, type := &"COMPLEX") -> SignalData:
	var result := _signal(phase, type)
	result.is_hunter = true
	return result


## Returns "" or how the theme differs from a trace colour, wash, label and speed.
func _compare_theme(theme: Dictionary, look: Array, speed: float) -> String:
	if theme.size() != 4:
		return "the theme has other fields: %s" % [theme.keys()]
	if theme["trace_color"] != Color8(look[0][0], look[0][1], look[0][2]):
		return "trace colour %s, not %s" % [theme["trace_color"], look[0]]
	if theme["wash"] != Color8(look[1][0], look[1][1], look[1][2]):
		return "wash %s, not %s" % [theme["wash"], look[1]]
	if theme["label"] != look[2]:
		return "label '%s', not '%s'" % [theme["label"], look[2]]
	if absf(theme["scroll_speed"] - speed) > SPEED_TOLERANCE:
		return "speed %f, not %f" % [theme["scroll_speed"], speed]
	return ""


func _argument_names(function: String) -> Array:
	for method in (ScopeTrace as Script).get_script_method_list():
		if method["name"] == function:
			return method["args"].map(func(argument): return String(argument["name"]))
	return ["no such function"]


# --- Tests ---

func test_t1_fixed_heights() -> String:
	var problems := []
	var checked := 0
	for type in TYPES:
		for i in CASES.size():
			var case: Array = CASES[i]
			var value := ScopeTrace.height(type, case[0], case[1], case[2], case[3])
			if ScopeTrace.height(type, case[0], case[1], case[2], case[3], 1.0, 1.0, 0.0) != value:
				problems.append("%s case %s: the neutral factors change it" % [type, "ABCDEF"[i]])
			checked += 1
			if absf(value - HEIGHTS[type][i]) > TOLERANCE:
				problems.append("%s case %s: %f, not %f" % [type, "ABCDEF"[i], value, HEIGHTS[type][i]])
	if checked != 36:
		problems.append("%d heights checked, not 36" % checked)
	return "; ".join(problems)


func test_t1_fixed_noise() -> String:
	var problems := []
	for i: int in NOISES:
		var case: Array = CASES[i]
		var value := ScopeTrace.noise(case[2] * 80, case[1], case[3])
		if absf(value - NOISES[i]) > TOLERANCE:
			problems.append("case %s: %f, not %f" % ["ABCDEF"[i], value, NOISES[i]])
	return "; ".join(problems)


func test_t2_shapes_differ() -> String:
	for seed_value in [0, 1141, 13041]:
		for phase in PHASES:
			for a in TYPES.size():
				for b in range(a + 1, TYPES.size()):
					var largest := 0.0
					for i in 40:
						var position := (i + 0.5) / 40
						largest = maxf(largest, absf(
								ScopeTrace.height(TYPES[a], phase, seed_value, position, 0.3)
								- ScopeTrace.height(TYPES[b], phase, seed_value, position, 0.3)))
					if largest <= 0.5:
						return "%s and %s, %s, seed %d differ by only %f" % [
								TYPES[a], TYPES[b], phase, seed_value, largest]
	return ""


func test_t3_heights_stay_in_range() -> String:
	for type in TYPES:
		# Frequency, amplitude and shift.
		var sets := [[1.0, 1.0, 0.0]]
		for frequency: float in FREQUENCY_LIMITS[type]:
			for amplitude: float in [0.7, 1.0]:
				for shift: float in [0.0, 0.99]:
					sets.append([frequency, amplitude, shift])
		for phase in PHASES:
			for seed_value in [0, 1, 7, 13041, 65535]:
				for time: float in [-300.0, -2.0, 0.0, 0.7, 300.0]:
					for factors: Array in sets:
						for i in 101:
							var value := ScopeTrace.height(type, phase, seed_value, i * 0.01, time,
									factors[0], factors[1], factors[2])
							if not is_finite(value) or absf(value) > 1.0:
								return "%s, %s, seed %d, position %f, time %f, factors %s: %f" % [
										type, phase, seed_value, i * 0.01, time, factors, value]
	return ""


## Everything the functions return for these values, in one array.
func _all_results(type: StringName, phase: StringName, position: float, time: float) -> Array:
	var target := _signal(phase, type)
	var before := target.to_dict()
	var seed_value := ScopeTrace.seed_for(target)
	var result := [
		seed_value,
		ScopeTrace.height(type, phase, seed_value, position, time),
		ScopeTrace.variation_for(target),
		_height(target, position, time),
		ScopeTrace.noise(position * 80, seed_value, time),
		ScopeTrace.theme(phase, false),
		ScopeTrace.theme(phase, true),
		ScopeTrace.is_standby(target),
		ScopeTrace.theme_for(target),
		ScopeTrace.marker_color(target.distance),
		ScopeTrace.marker_fraction(target.distance),
		ScopeTrace.example_signal(type, phase).to_dict(),
	]
	if target.to_dict() != before:
		result.append("the signal was changed")
	return result


func test_t4_same_values_give_same_results() -> String:
	var first := []
	for round_number in 2:
		var i := 0
		for type in TYPES:
			for phase in PHASES:
				for time: float in [-3.7, 0.0, 12.9]:
					var results := _all_results(type, phase, 0.37, time)
					if results.size() != 12:
						return results.back()
					if round_number == 0:
						first.append(results)
					elif results != first[i]:
						return "%s, %s, time %f: %s, then %s" % [type, phase, time, first[i], results]
					i += 1
	return ""


## Nothing that was handed out can change a later theme.
func test_t4_a_changed_theme_does_not_come_back() -> String:
	for phase: StringName in [&"BLUE_SHIFT", &""]:
		var theme := ScopeTrace.theme(phase, false)
		var expected := theme.duplicate()
		theme["label"] = "changed"
		if ScopeTrace.theme(phase, false) != expected:
			return "the theme of '%s' was changed from outside" % phase
	return ""


func test_t5_what_the_phase_changes() -> String:
	# Case A.
	for type in TYPES:
		var values := {}
		for phase in PHASES:
			values[phase] = ScopeTrace.height(type, phase, 1141, 0.2, 0.0)
		if type in [&"SIMPLE", &"MATHEMATICAL", &"REPEATING_ECHO"]:
			for phase in PHASES:
				for i in 50:
					if ScopeTrace.height(type, phase, 1141, i / 50.0, -1.3) \
							!= ScopeTrace.height(type, &"NEUTRAL", 1141, i / 50.0, -1.3):
						return "%s differs in %s" % [type, phase]
		else:
			var blue: float = values[&"BLUE_SHIFT"]
			var red: float = values[&"RED_SHIFT"]
			var neutral: float = values[&"NEUTRAL"]
			for pair in [[blue, red], [blue, neutral], [red, neutral]]:
				if absf(pair[0] - pair[1]) <= TOLERANCE:
					return "%s is alike in two phases: %s" % [type, values]
	return ""


func test_t5_unknown_ids() -> String:
	for case: Array in CASES:
		for type: StringName in [&"", &"NO_SUCH_TYPE"]:
			if ScopeTrace.height(type, case[0], case[1], case[2], case[3]) != 0.0:
				return "type '%s' is not flat" % type
		for type in TYPES:
			if ScopeTrace.height(type, &"NO_SUCH_PHASE", case[1], case[2], case[3]) \
					!= ScopeTrace.height(type, &"NEUTRAL", case[1], case[2], case[3]):
				return "%s: an unknown phase is not like NEUTRAL" % type
	return ""


func test_t6_fixed_seeds() -> String:
	# Phase, source, distance, seed. The last two are ids not in the table.
	for case in [
		[&"RED_SHIFT", &"NEUTRON_STAR", 42, 12741],
		[&"BLUE_SHIFT", &"HABITABLE_PLANET", 42, 841],
		[&"BLUE_SHIFT", &"HABITABLE_PLANET", 1, 800],
		[&"NEUTRAL", &"BINARY_SYSTEM", 100, 24699],
		[&"NO_SUCH_PHASE", &"HABITABLE_PLANET", 42, 841],
		[&"BLUE_SHIFT", &"NO_SUCH_SOURCE", 42, 841],
	]:
		for range_error in [-8, 0, 3, 8]:
			var result := ScopeTrace.seed_for(
					_signal(case[0], &"COMPLEX", case[1], case[2], range_error))
			if result != case[3]:
				return "%s with range error %d gives %d" % [case, range_error, result]
	# R5: never outside 0 to 65535, whatever comes in.
	for distance in [-5000, 0, 1000000]:
		for range_error in [-1000, 1000]:
			var result := ScopeTrace.seed_for(_signal(
					&"ANOMALOUS", &"COMPLEX", &"SUBSPACE_ANOMALY", distance, range_error))
			if result < 0 or result > 65535:
				return "distance %d, error %d gives %d" % [distance, range_error, result]
	return ""


func test_t7_what_the_seed_depends_on() -> String:
	var target := _signal()
	var original := ScopeTrace.seed_for(target)
	var hidden := {
		"signal_type": &"BROADCAST", "threat_level": 77, "is_threat": true,
		"is_civilization": true, "is_powerful": true, "range_error": 4, "confidence": &"HIGH",
		"known_world": 2,
	}
	for field: String in hidden:
		target.set(field, hidden[field])
		if ScopeTrace.seed_for(target) != original:
			return "%s changes the seed" % field
	target.traits.append(&"HIVE_MIND")
	if ScopeTrace.seed_for(target) != original:
		return "a trait changes the seed"
	var shown := {"phase": &"RED_SHIFT", "source": &"GAS_GIANT", "distance": 43}
	for field: String in shown:
		var changed := _signal()
		changed.set(field, shown[field])
		if ScopeTrace.seed_for(changed) == original:
			return "%s does not change the seed" % field
	return ""


func test_t7_every_ordinary_seed_differs() -> String:
	var found := {}
	var target := SignalData.new()
	for phase: StringName in [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"]:
		target.phase = phase
		for source: StringName in [
			&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
		]:
			target.source = source
			for distance in range(1, 101):
				target.distance = distance
				var seed_value := ScopeTrace.seed_for(target)
				if seed_value < 800 or seed_value > 24699:
					return "seed %d is out of range" % seed_value
				found[seed_value] = true
	return "" if found.size() == 1500 else "%d different seeds, not 1500" % found.size()


func test_t8_theme_for_every_phase_and_modulation() -> String:
	var checked := 0
	for phase in PHASES:
		var look: Array = THEMES[phase]
		for type in TYPES:
			var theme := ScopeTrace.theme_for(_signal(phase, type))
			var problem := _compare_theme(theme, look, look[3])
			if problem == "" and theme != ScopeTrace.theme_for(_signal(phase, TYPES[0])):
				problem = "not the theme of the other modulations"
			if problem != "":
				return "%s, %s: %s" % [phase, type, problem]
			checked += 1
	return "" if checked == 24 else "%d combinations checked, not 24" % checked


func test_t8_hunter_standby_and_unknown_phase() -> String:
	for phase in PHASES:
		var problem := _compare_theme(ScopeTrace.theme(phase, true), HUNTER, THEMES[phase][4])
		if problem != "":
			return "Hunter, %s: %s" % [phase, problem]
	for is_hunter in [false, true]:
		var problem := _compare_theme(ScopeTrace.theme(&"", is_hunter), STANDBY, 0.0)
		if problem != "":
			return "no phase: %s" % problem
	var neutral: Array = THEMES[&"NEUTRAL"]
	var problem := _compare_theme(ScopeTrace.theme(&"NO_SUCH_PHASE", false), neutral, neutral[3])
	if problem == "":
		problem = _compare_theme(ScopeTrace.theme(&"NO_SUCH_PHASE", true), HUNTER, neutral[4])
	return "" if problem == "" else "unknown phase: %s" % problem


func test_t8_six_looks() -> String:
	var themes := PHASES.map(func(phase): return ScopeTrace.theme(phase, false))
	themes.append(ScopeTrace.theme(&"NEUTRAL", true))
	themes.append(ScopeTrace.theme(&"", false))
	for field in ["trace_color", "label"]:
		var found := {}
		for theme in themes:
			found[theme[field]] = true
		if found.size() != 6:
			return "%d different values of %s, not 6" % [found.size(), field]
	return ""


## No colour can depend on the modulation, because no function of a colour is given it.
func test_t8_colours_do_not_take_the_modulation() -> String:
	var names := _argument_names("theme")
	if names != ["phase", "is_hunter"]:
		return "theme takes %s" % [names]
	names = _argument_names("marker_color")
	return "" if names == ["distance"] else "marker_color takes %s" % [names]


func test_t9_what_is_on_the_scope() -> String:
	var problem := _compare_theme(ScopeTrace.theme_for(null), STANDBY, 0.0)
	if problem != "" or not ScopeTrace.is_standby(null):
		return "no signal is not standby: %s" % problem
	for type: StringName in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		var anomaly := Anomalies.create(type, RandomNumberGenerator.new())
		problem = _compare_theme(ScopeTrace.theme_for(anomaly), STANDBY, 0.0)
		if problem != "" or not ScopeTrace.is_standby(anomaly):
			return "%s is not standby: %s" % [type, problem]
	for phase in PHASES:
		var look: Array = THEMES[phase]
		var ordinary := _signal(phase)
		problem = _compare_theme(ScopeTrace.theme_for(ordinary), look, look[3])
		if problem != "" or ScopeTrace.is_standby(ordinary):
			return "ordinary signal, %s: %s" % [phase, problem]
		for type in TYPES:
			var hunter := _hunter(phase, type)
			problem = _compare_theme(ScopeTrace.theme_for(hunter), HUNTER, look[4])
			if problem != "" or ScopeTrace.is_standby(hunter):
				return "Hunter, %s, %s: %s" % [phase, type, problem]
	return ""


func test_t10_marker() -> String:
	var red := Color8(255, 80, 80)
	var orange := Color8(255, 170, 80)
	var green := Color8(90, 210, 120)
	for case in [
		[1, red, 0.01], [29, red, 0.29], [30, orange, 0.3], [69, orange, 0.69],
		[70, green, 0.7], [100, green, 1.0], [0, red, 0.0], [150, green, 1.0],
	]:
		var color := ScopeTrace.marker_color(case[0])
		var fraction := ScopeTrace.marker_fraction(case[0])
		if color != case[1] or not is_equal_approx(fraction, case[2]):
			return "distance %d: %s at %f" % [case[0], color, fraction]
	return ""


# --- The example signals (R14) ---

func test_t24_example_signal_fields() -> String:
	for type in TYPES:
		for phase in PHASES:
			var fields := ScopeTrace.example_signal(type, phase).to_dict()
			var expected := {
				"signal_type": type, "phase": phase, "distance": 50, "range_error": 0,
				"source": &"NEUTRON_STAR", "is_hunter": false, "is_event": false,
				"is_civilization": false, "is_threat": false, "is_powerful": false,
				"threat_level": 0, "stage": 0, "traits": [], "confidence": &"", "anomaly_type": &"",
				"known_world": 0,
			}
			if fields != expected:
				return "%s, %s: %s" % [type, phase, fields]
	return ""


func test_t24_example_signal_seed_and_theme() -> String:
	for type in TYPES:
		for phase in PHASES:
			var example := ScopeTrace.example_signal(type, phase)
			var seed_value := ScopeTrace.seed_for(example)
			if seed_value != EXAMPLE_SEEDS[phase]:
				return "%s, %s: seed %d" % [type, phase, seed_value]
			if ScopeTrace.is_standby(example):
				return "%s, %s is standby" % [type, phase]
			var look: Array = THEMES[phase]
			var problem := _compare_theme(ScopeTrace.theme_for(example), look, look[3])
			if problem != "":
				return "%s, %s: %s" % [type, phase, problem]
	return ""


func test_t24_example_signal_is_not_varied() -> String:
	for type in TYPES:
		for phase in PHASES:
			var factors := ScopeTrace.variation_for(ScopeTrace.example_signal(type, phase))
			if factors != {"frequency": 1.0, "amplitude": 1.0, "shift": 0.0}:
				return "%s, %s: %s" % [type, phase, factors]
	return ""


func test_t24_example_signal_heights() -> String:
	var problems := []
	for type in TYPES:
		var example := ScopeTrace.example_signal(type, &"NEUTRAL")
		for i in EXAMPLE_PLACES.size():
			var value := _height(example, EXAMPLE_PLACES[i][0], EXAMPLE_PLACES[i][1])
			if absf(value - EXAMPLE_HEIGHTS[type][i]) > TOLERANCE:
				problems.append("%s at %s: %f, not %f" % [
						type, EXAMPLE_PLACES[i], value, EXAMPLE_HEIGHTS[type][i]])
	return "; ".join(problems)


func test_t24_example_shapes_differ() -> String:
	for phase in PHASES:
		var traces := []
		for type in TYPES:
			var example := ScopeTrace.example_signal(type, phase)
			traces.append(range(40).map(func(i): return _height(example, (i + 0.5) / 40, 0.3)))
		for a in TYPES.size():
			for b in range(a + 1, TYPES.size()):
				var largest := 0.0
				for i in 40:
					largest = maxf(largest, absf(traces[a][i] - traces[b][i]))
				if largest <= 0.5:
					return "%s and %s, %s, differ by only %f" % [TYPES[a], TYPES[b], phase, largest]
	return ""


func test_t25_a_new_example_signal_each_time() -> String:
	var first := ScopeTrace.example_signal(&"BROADCAST", &"NEUTRAL")
	var second := ScopeTrace.example_signal(&"BROADCAST", &"NEUTRAL")
	var before := second.to_dict()
	if first == second:
		return "both calls gave the same object"
	if first.to_dict() != before:
		return "the two differ: %s and %s" % [first.to_dict(), before]
	first.distance = 7
	first.traits.append(&"HIVE_MIND")
	if second.to_dict() != before:
		return "a change to the first changed the second"
	var third := ScopeTrace.example_signal(&"BROADCAST", &"NEUTRAL")
	return "" if third.to_dict() == before else "the third is %s" % third.to_dict()
