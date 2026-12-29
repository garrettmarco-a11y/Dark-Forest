extends "res://tests/test_known_worlds_support.gd"
## The bearing and the sector of a signal: T38 to T45 and T48 of hub/specs/signals.md
## (R14). Numbers are literals copied from the spec.

const SAMPLES := 20000
const SEED := 41

## The first table of the spec: phase, source, distance, threat_level, bearing, sector.
const ROWS := [
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", 50, 50, 164, &"S"],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", 51, 50, 10, &"N"],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", 50, 51, 233, &"SW"],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", 42, 57, 161, &"S"],
	[&"RED_SHIFT", &"GAS_GIANT", 42, 57, 317, &"NW"],
	[&"NEUTRAL", &"NEUTRON_STAR", 10, 7, 323, &"NW"],
	[&"RED_SHIFT", &"ROGUE_PLANET", 75, 30, 158, &"S"],
	[&"NEUTRAL", &"BINARY_SYSTEM", 100, 100, 314, &"NW"],
	[&"NEUTRAL", &"HABITABLE_PLANET", 25, 85, 38, &"NE"],
	[&"BLUE_SHIFT", &"HABITABLE_PLANET", 1, 1, 0, &"N"],
]

## The second table: distance, threat_level, bearing, sector. All are blue shift from a
## habitable planet.
const BORDERS := [
	[54, 52, 337, &"NW"], [51, 91, 338, &"N"],
	[51, 15, 359, &"N"], [57, 23, 0, &"N"],
	[50, 43, 22, &"N"], [50, 60, 23, &"NE"],
	[50, 1, 67, &"NE"], [54, 50, 68, &"E"],
	[53, 48, 112, &"E"], [52, 7, 113, &"SE"],
	[68, 82, 157, &"SE"], [50, 100, 158, &"S"],
	[52, 29, 202, &"S"], [59, 9, 203, &"SW"],
	[50, 92, 247, &"SW"], [55, 29, 248, &"W"],
	[52, 95, 292, &"W"], [52, 68, 293, &"NW"],
]

const SECTORS := [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]

## The table of degrees: first, last, sector. North has two ranges.
const DEGREES := [
	[338, 359, &"N"], [0, 22, &"N"], [23, 67, &"NE"], [68, 112, &"E"], [113, 157, &"SE"],
	[158, 202, &"S"], [203, 247, &"SW"], [248, 292, &"W"], [293, 337, &"NW"],
]

## The measured shares of R14 in percent, in the order of SECTORS.
const SHARES := {
	"all": [12.29, 12.47, 12.87, 12.32, 12.42, 12.64, 12.39, 12.61],
	"civilizations": [12.57, 12.45, 13.02, 12.37, 11.70, 12.18, 12.73, 12.98],
	"natural signals": [12.16, 12.48, 12.81, 12.30, 12.73, 12.84, 12.24, 12.45],
	"Hunters": [12.37, 12.82, 12.22, 12.46, 12.69, 12.19, 12.42, 12.84],
}


func _signal(phase: StringName, source: StringName, distance: int, threat_level: int) -> SignalData:
	var target := SignalData.new()
	target.phase = phase
	target.source = source
	target.distance = distance
	target.threat_level = threat_level
	return target


func _row(number: int) -> SignalData:
	var row: Array = ROWS[number - 1]
	return _signal(row[0], row[1], row[2], row[3])


## The record W.
func _w(stage: StringName) -> KnownWorld:
	var world := KnownWorld.new()
	world.number = 1
	world.signal_data = _threat(false, [&"FRAGILE", &"NATURALLY_STEALTHY"])
	world.first_turn = 5
	world.last_seen_turn = 5
	world.stage = stage
	return world


func _place(target: SignalData) -> Array:
	return [target.bearing(), target.sector()]


func _sector_by_table(degrees: int) -> StringName:
	for entry: Array in DEGREES:
		if degrees >= entry[0] and degrees <= entry[1]:
			return entry[2]
	return &""


func test_t38_by_hand() -> String:
	var problems := []
	for i in ROWS.size():
		_same(problems, "row %d" % (i + 1), _place(_row(i + 1)), [ROWS[i][4], ROWS[i][5]])
	return _report(problems)


func test_t39_the_borders() -> String:
	var problems := []
	for row: Array in BORDERS:
		_same(problems, "distance %d, threat level %d" % [row[0], row[1]],
				_place(_signal(&"BLUE_SHIFT", &"HABITABLE_PLANET", row[0], row[1])), [row[2], row[3]])
	return _report(problems)


func test_t40_the_sectors() -> String:
	var problems := []
	_same(problems, "Ids.SECTORS", Array(Ids.SECTORS), SECTORS)
	var rng := _rng(SEED)
	for i in SAMPLES:
		var target := Signals.generate(rng)
		var bearing: Variant = target.bearing()
		if typeof(bearing) != TYPE_INT or bearing < 0 or bearing > 359:
			return "signal %d has the bearing %s" % [i, bearing]
		_same(problems, "the sector of %d" % bearing, target.sector(), _sector_by_table(bearing))
	return _report(problems)


## The function that the map will use as well, for every bearing there is.
func test_the_sector_of_every_bearing() -> String:
	var problems := []
	for degrees in 360:
		_same(problems, "the sector of %d" % degrees,
				SignalData.sector_of_bearing(degrees), _sector_by_table(degrees))
	return _report(problems)


func test_t41_what_does_not_matter() -> String:
	var changes := [
		["confidence", &"HIGH"], ["confidence", &"MODERATE"], ["is_powerful", true],
		["known_world", 0], ["known_world", 3], ["is_civilization", true], ["is_threat", true],
		["is_hunter", true], ["stage", 1],
	]
	for error in range(-8, 9):
		changes.append(["range_error", error])
	for type in [&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO"]:
		changes.append(["signal_type", type])
	for id in [&"TECHNOLOGICALLY_ADVANCED", &"HIVE_MIND", &"NATURALLY_STEALTHY", &"AGGRESSIVE", &"FRAGILE"]:
		changes.append(["traits", id])
	var problems := []
	_same(problems, "unchanged", _place(_row(1)), [164, &"S"])
	for change: Array in changes:
		var target := _row(1)
		if change[0] == "traits":
			target.traits.append(change[1])
		else:
			target.set(change[0], change[1])
			_same(problems, "the field %s" % change[0], target.get(change[0]), change[1])
		_same(problems, str(change), _place(target), [164, &"S"])
	return _report(problems)


func test_t42_what_does_matter() -> String:
	var problems := []
	_same(problems, "rows 1 to 3", [_row(1).bearing(), _row(2).bearing(), _row(3).bearing()], [164, 10, 233])
	_same(problems, "rows 4 and 5", [_row(4).bearing(), _row(5).bearing()], [161, 317])
	return _report(problems)


func test_t43_one_bearing_for_the_whole_run() -> String:
	var problems := []
	for i in ROWS.size():
		_same(problems, "the copy of row %d" % (i + 1), _place(_row(i + 1).copy()), [ROWS[i][4], ROWS[i][5]])
	for stage: StringName in STAGES:
		var world := _w(stage)
		_same(problems, "%s: the record before" % stage, _place(world.signal_data), [164, &"S"])
		for seed_value in range(1, 51):
			_same(problems, "%s, seed %d" % [stage, seed_value],
					_place(Signals.generate_returning(world, _rng(seed_value))), [164, &"S"])
		_same(problems, "%s: the record after" % stage, _place(world.signal_data), [164, &"S"])
	return _report(problems)


func test_t44_no_chance_and_no_change() -> String:
	var problems := []
	var rng := _rng(SEED)
	var targets := {
		"a generated signal": Signals.generate(rng),
		"a Hunter": Signals.generate_hunter(rng),
		"a returning world": Signals.generate_returning(_w(&"DEVELOPING"), rng),
	}
	for label: String in targets:
		var target: SignalData = targets[label]
		var state := rng.state
		var fields := target.to_dict()
		var first := _place(target)
		for i in 100:
			_same(problems, "%s, call %d" % [label, i], _place(target), first)
		_same(problems, label + ": rng.state", rng.state, state)
		_same(problems, label + ": to_dict()", target.to_dict(), fields)
		_same(problems, label + ": keys", fields.has("bearing") or fields.has("sector"), false)
	var asked := _rng(SEED)
	var left_alone := _rng(SEED)
	for i in 100:
		var target := Signals.generate(asked)
		_place(target)
		_same(problems, "signal %d of the two runs" % i, target.to_dict(),
				Signals.generate(left_alone).to_dict())
	_same(problems, "rng.state of the two runs", asked.state, left_alone.state)
	return _report(problems)


## Prints the shares, for whoever reads the output.
func test_t45_the_spread() -> String:
	var groups := {"all": [], "civilizations": [], "natural signals": [], "Hunters": []}
	var rng := _rng(SEED)
	for i in SAMPLES:
		var target := Signals.generate(rng)
		groups["all"].append(target.sector())
		groups["civilizations" if target.is_civilization else "natural signals"].append(target.sector())
	rng = _rng(SEED)
	for i in SAMPLES:
		groups["Hunters"].append(Signals.generate_hunter(rng).sector())

	var problems := []
	_same(problems, "the number of civilizations", groups["civilizations"].size(), 6008)
	print("Shares of the sectors in percent, N to NW, seed %d:" % SEED)
	for group: String in groups:
		var shown := PackedStringArray()
		for i in SECTORS.size():
			var share: float = 100.0 * groups[group].count(SECTORS[i]) / groups[group].size()
			shown.append("%.2f" % share)
			if share < 11.0 or share > 14.0:
				problems.append("%s: %s has %.2f%%" % [group, SECTORS[i], share])
			# The table is rounded to two places.
			if absf(share - SHARES[group][i]) > 0.0051:
				problems.append("%s: %s has %.3f%%, the table %.2f%%" % [
						group, SECTORS[i], share, SHARES[group][i]])
		print("  %s (%d): %s" % [group, groups[group].size(), " ".join(shown)])
	return _report(problems)


func test_t48_values_that_are_never_generated() -> String:
	var problems := []
	_same(problems, "threat level 0", _place(_signal(&"BLUE_SHIFT", &"HABITABLE_PLANET", 1, 0)), [359, &"N"])
	var bearing: Variant = SignalData.new().bearing()
	if typeof(bearing) != TYPE_INT or bearing < 0 or bearing > 359:
		problems.append("a signal without fields has the bearing %s" % bearing)
	return _report(problems)
