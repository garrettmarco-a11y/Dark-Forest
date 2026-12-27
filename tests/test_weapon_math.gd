extends RefCounted
## Checks the numbers of the weapons against hub/specs/weapons.md (W) and
## hub/specs/research_and_upgrades.md (U). T-numbers are those specs' tests.
## Expected values are written out here, not read from Balance.

const WeaponMathScript := preload("res://scripts/sim/weapon_math.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const Helpers := preload("res://tests/helpers.gd")

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const STRIKE := &"RELATIVISTIC_STRIKE"
const COLLAPSE := &"DIMENSIONAL_COLLAPSE"
const WEAPONS := [PROBE, SPY, STRIKE, COLLAPSE]
const RAISING := [STRIKE, COLLAPSE]  # The probe and the spy never raise detection.

const POWERFUL := &"POWERFUL"  # Not a trait: _signal() sets the field.
const ADVANCED := &"TECHNOLOGICALLY_ADVANCED"
const FRAGILE := &"FRAGILE"
const HIVE := &"HIVE_MIND"

const CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]

## Each weapon's second and third upgrade.
const SECOND := {PROBE: &"CLOAKED", SPY: &"ADVANCED", STRIKE: &"PRECISION", COLLAPSE: &"VOID"}
const THIRD := {PROBE: &"PHANTOM", SPY: &"SINGULARITY", STRIKE: &"SILENT", COLLAPSE: &"OBLIVION"}

const ALL_UPGRADES := [
	[SPY, &"LOGISTICS"], [SPY, &"ADVANCED"], [SPY, &"SINGULARITY"],
	[PROBE, &"LOGISTICS"], [PROBE, &"CLOAKED"], [PROBE, &"PHANTOM"],
	[STRIKE, &"LOGISTICS"], [STRIKE, &"PRECISION"], [STRIKE, &"SILENT"],
	[COLLAPSE, &"LOGISTICS"], [COLLAPSE, &"VOID"], [COLLAPSE, &"OBLIVION"],
	[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"], [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"],
	[&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"], [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"],
]

## Cost reduction, effectiveness bonus, detection and stability multiplier.
const NONE_OWNED := [0.0, 0, 1.0, 1.0]

## The draws that give each base detection increase for a signal that is not powerful.
const TEN := [{"randf": [0.0, 0.3]}]
const NOTHING := [{"randf": [0.3, 1.0]}]


## A signal with the given marks: POWERFUL or trait ids.
func _signal(marks := [], distance := 50) -> SignalData:
	var target := SignalDataScript.new()
	target.phase = &"RED_SHIFT"
	target.source = &"GAS_GIANT"
	target.signal_type = &"NATURAL"
	target.distance = distance
	for mark in marks:
		if mark == POWERFUL:
			target.is_powerful = true
		else:
			target.traits.append(mark)
	return target


func _set_of(upgrades: Array) -> Dictionary:
	var owned := {}
	for upgrade in upgrades:
		owned[upgrade.duplicate()] = true
	return owned


func _state(upgrades := []) -> GameState:
	var state := GameStateScript.new()
	state.owned_upgrades = _set_of(upgrades)
	return state


## The keys of some upgrades of one weapon, with Improved Cloaking if asked.
func _keys(weapon: StringName, ids: Array, cloaking := false) -> Array:
	var keys := []
	for id in ids:
		keys.append([weapon, id])
	if cloaking:
		keys.append(CLOAKING)
	return keys


func _near(a: float, b: float, tolerance := 0.0001) -> bool:
	return absf(a - b) <= tolerance


## Compares the four combined values of every weapon. A weapon that is missing
## from expected must be at "none owned".
func _check_combined(owned: Dictionary, expected: Dictionary) -> String:
	for weapon in WEAPONS:
		var want: Array = expected.get(weapon, NONE_OWNED)
		var got := [
			WeaponMathScript.cost_reduction(weapon, owned),
			WeaponMathScript.effectiveness_bonus(weapon, owned),
			WeaponMathScript.detection_multiplier(weapon, owned),
			WeaponMathScript.stability_multiplier(weapon, owned),
		]
		for i in 4:
			if not _near(got[i], want[i]):
				return "%s with %s: got %s, expected %s" % [weapon, owned.keys(), got, want]
	return ""


## Rows are [marks, probe, spy, strike, collapse].
func _check_effectiveness(rows: Array, upgrades: Array) -> String:
	var state := _state(upgrades)
	for row in rows:
		for i in 4:
			var got: int = WeaponMathScript.effectiveness(state, WEAPONS[i], _signal(row[0]))
			if got != row[i + 1]:
				return "%s against %s: got %d, expected %d" % [WEAPONS[i], row[0], got, row[i + 1]]
	return ""


## Rolls a detection increase whose base is fixed by the draws, or is 30 if there
## are none. Returns "" or what is wrong with the result or the number of draws.
func _check_detection(weapon: StringName, upgrades: Array, draws: Array, expected: int) -> String:
	var rng: RandomNumberGenerator
	if draws.is_empty():
		rng = RandomNumberGenerator.new()
		rng.seed = 5
	else:
		rng = Helpers.rng_for(draws)
	if rng == null:
		return "no seed found for %s" % [draws]
	var replay := RandomNumberGenerator.new()
	replay.seed = rng.seed
	for draw in draws:
		replay.randf()
	var target := _signal([POWERFUL] if draws.is_empty() else [])
	var got: int = WeaponMathScript.roll_detection_increase(_state(upgrades), weapon, target, rng)
	if got != expected:
		return "%s with %s, draws %s: got %d, expected %d" % [weapon, upgrades, draws, got, expected]
	if rng.state != replay.state:
		return "%s with %s: not exactly %d draws" % [weapon, upgrades, draws.size()]
	return ""


func _draws_for(base: int) -> Array:
	return {30: [], 10: TEN}[base]


# --- Combined values (W R3, U R10) ---

func test_each_upgrade_alone_changes_only_its_weapon() -> String:  # W T2
	var failure := _check_combined({}, {})
	if failure != "":
		return failure
	var effects := {
		[SPY, &"LOGISTICS"]: [0.18, 0, 1.0, 1.0],
		[SPY, &"ADVANCED"]: [0.0, 10, 1.0, 1.0],
		[SPY, &"SINGULARITY"]: [0.0, 20, 1.0, 1.0],
		[PROBE, &"LOGISTICS"]: [0.18, 0, 1.0, 1.0],
		[PROBE, &"CLOAKED"]: [0.0, 8, 1.0, 1.0],
		[PROBE, &"PHANTOM"]: [0.0, 15, 1.0, 1.0],
		[STRIKE, &"LOGISTICS"]: [0.18, 0, 1.0, 1.0],
		[STRIKE, &"PRECISION"]: [0.0, 12, 0.85, 1.0],
		[STRIKE, &"SILENT"]: [0.0, 5, 0.6, 1.0],
		[COLLAPSE, &"LOGISTICS"]: [0.18, 0, 1.0, 1.0],
		[COLLAPSE, &"VOID"]: [0.0, 12, 1.0, 0.85],
		[COLLAPSE, &"OBLIVION"]: [0.0, 18, 1.0, 0.7],
	}
	for upgrade in ALL_UPGRADES:
		var expected := {}
		if effects.has(upgrade):
			expected[upgrade[0]] = effects[upgrade]
		failure = _check_combined(_set_of([upgrade]), expected)
		if failure != "":
			return failure
	return ""


func test_combinations_with_and_without_logistics() -> String:  # U T21, W T2
	var rows := [
		[SPY, [], 0, 1.0, 1.0],
		[SPY, [&"ADVANCED"], 10, 1.0, 1.0],
		[SPY, [&"ADVANCED", &"SINGULARITY"], 30, 1.0, 1.0],
		[PROBE, [], 0, 1.0, 1.0],
		[PROBE, [&"CLOAKED"], 8, 1.0, 1.0],
		[PROBE, [&"CLOAKED", &"PHANTOM"], 23, 1.0, 1.0],
		[STRIKE, [], 0, 1.0, 1.0],
		[STRIKE, [&"PRECISION"], 12, 0.85, 1.0],
		[STRIKE, [&"PRECISION", &"SILENT"], 17, 0.51, 1.0],
		[COLLAPSE, [], 0, 1.0, 1.0],
		[COLLAPSE, [&"VOID"], 12, 1.0, 0.85],
		[COLLAPSE, [&"VOID", &"OBLIVION"], 30, 1.0, 0.595],
	]
	for row in rows:
		var weapon: StringName = row[0]
		var owned := _set_of(_keys(weapon, row[1]))
		var failure := _check_combined(owned, {weapon: [0.0, row[2], row[3], row[4]]})
		if failure != "":
			return failure
		owned[[weapon, &"LOGISTICS"]] = true
		failure = _check_combined(owned, {weapon: [0.18, row[2], row[3], row[4]]})
		if failure != "":
			return failure
	return ""


func test_every_upgrade_owned() -> String:  # U T22
	return _check_combined(_set_of(ALL_UPGRADES), {
		SPY: [0.18, 30, 1.0, 1.0],
		PROBE: [0.18, 23, 1.0, 1.0],
		STRIKE: [0.18, 17, 0.51, 1.0],
		COLLAPSE: [0.18, 30, 1.0, 0.595],
	})


func test_cost_reduction_is_capped() -> String:  # W T3, U T23
	var cases := [
		[[0.3, 0.4], 0.55],
		[[0.18, 0.18, 0.18, 0.18], 0.55],
		[[0.2, 0.3], 0.5],
	]
	for case in cases:
		var tree := []
		var owned := {}
		for i in case[0].size():
			var id := StringName("TEST_%d" % i)
			tree.append({"group": STRIKE, "id": id, "cost_reduction": case[0][i]})
			owned[[STRIKE, id]] = true
		var got: float = WeaponMathScript.cost_reduction(STRIKE, owned, tree)
		if not _near(got, case[1]):
			return "reductions %s: got %s, expected %s" % [case[0], got, case[1]]
	return ""


# --- Cost (W R4) ---

func test_costs() -> String:  # W T4
	var rows := [
		[PROBE, false, 30.6, 60.0, 90.0],
		[PROBE, true, 25.092, 49.2, 73.8],
		[SPY, false, 52.02, 102.0, 153.0],
		[SPY, true, 42.6564, 83.64, 125.46],
		[STRIKE, false, 40.8, 80.0, 120.0],
		[STRIKE, true, 33.456, 65.6, 98.4],
		[COLLAPSE, false, 204.0, 400.0, 600.0],
		[COLLAPSE, true, 167.28, 328.0, 492.0],
	]
	var distances := [1, 50, 100]
	for row in rows:
		var state := _state([[row[0], &"LOGISTICS"]] if row[1] else [])
		for i in 3:
			var got: float = WeaponMathScript.cost(state, row[0], _signal([], distances[i]))
			if not _near(got, row[i + 2], 0.001):
				return "%s, logistics %s, distance %d: got %s, expected %s" % [
					row[0], row[1], distances[i], got, row[i + 2]]
	# At distance 75.
	for row in [[PROBE, false, 75.0], [SPY, false, 127.5], [SPY, true, 104.55]]:
		var state := _state([[row[0], &"LOGISTICS"]] if row[1] else [])
		var got: float = WeaponMathScript.cost(state, row[0], _signal([], 75))
		if not _near(got, row[2], 0.001):
			return "%s, logistics %s, distance 75: got %s, expected %s" % [row[0], row[1], got, row[2]]
	return ""


## Edge case 2: exactly 492 resources do not pay for this.
func test_cost_is_not_rounded() -> String:
	var state := _state([[COLLAPSE, &"LOGISTICS"]])
	var got: float = WeaponMathScript.cost(state, COLLAPSE, _signal([], 100))
	return "" if got > 492.0 else "the cost was rounded to 492"


func test_cost_ignores_what_the_signal_is() -> String:  # W T5
	var expected := {PROBE: 60.0, SPY: 102.0, STRIKE: 80.0, COLLAPSE: 400.0}
	var hunter := _signal()
	hunter.is_hunter = true
	var targets := [hunter]
	for mark in [POWERFUL, ADVANCED, HIVE, &"NATURALLY_STEALTHY", &"AGGRESSIVE", FRAGILE]:
		targets.append(_signal([mark]))
	for target in targets:
		for weapon in WEAPONS:
			var got: float = WeaponMathScript.cost(_state(), weapon, target)
			if not _near(got, expected[weapon], 0.001):
				return "%s against %s: got %s" % [weapon, target.to_dict(), got]
	return ""


# --- Effectiveness (W R5, R11) ---

func test_effectiveness_without_upgrades() -> String:  # W T6
	return _check_effectiveness([
		[[], 60, 80, 90, 100],
		[[POWERFUL], 30, 50, 60, 70],
		[[ADVANCED], 40, 60, 70, 80],
		[[FRAGILE], 85, 100, 100, 100],
		[[POWERFUL, ADVANCED], 10, 30, 40, 50],
		[[POWERFUL, FRAGILE], 55, 75, 85, 95],
		[[ADVANCED, FRAGILE], 65, 85, 95, 100],
		[[POWERFUL, ADVANCED, FRAGILE], 35, 55, 65, 75],
		[[HIVE], 60, 0, 90, 100],
		[[HIVE, POWERFUL], 30, 0, 60, 70],
		[[HIVE, FRAGILE], 85, 0, 100, 100],
	], [])


func test_effectiveness_with_upgrades() -> String:  # W T7
	var upgrades := []
	for weapon in WEAPONS:
		upgrades.append([weapon, SECOND[weapon]])
	var failure := _check_effectiveness([[[POWERFUL, ADVANCED], 18, 40, 52, 62]], upgrades)
	if failure != "":
		return "second upgrade only: " + failure
	for weapon in WEAPONS:
		upgrades.append([weapon, THIRD[weapon]])
	return _check_effectiveness([
		[[], 83, 100, 100, 100],
		[[POWERFUL], 53, 80, 77, 100],
		[[ADVANCED], 63, 90, 87, 100],
		[[FRAGILE], 100, 100, 100, 100],
		[[POWERFUL, ADVANCED], 33, 60, 57, 80],
		[[HIVE], 83, 30, 100, 100],
	], upgrades)


func test_aggressive_and_stealthy_do_not_matter() -> String:  # W T8
	return _check_effectiveness([
		[[&"AGGRESSIVE"], 60, 80, 90, 100],
		[[&"NATURALLY_STEALTHY"], 60, 80, 90, 100],
	], [])


func test_spy_against_a_hive_mind() -> String:  # W T9, the values only
	var cases := [
		[[], 0],
		[[&"LOGISTICS"], 0],
		[[&"ADVANCED"], 10],
		[[&"ADVANCED", &"SINGULARITY"], 30],
	]
	for case in cases:
		var got: int = WeaponMathScript.effectiveness(
				_state(_keys(SPY, case[0])), SPY, _signal([HIVE]))
		if got != case[1]:
			return "with %s: got %d, expected %d" % [case[0], got, case[1]]
	return ""


func test_emergency_effectiveness() -> String:  # W T36
	var cases := [
		[[], [], 100],
		[[POWERFUL], [], 100],
		[[ADVANCED], [], 100],
		[[POWERFUL, ADVANCED], [], 85],
		[[POWERFUL, ADVANCED], [&"VOID"], 97],
		[[POWERFUL, ADVANCED], [&"VOID", &"OBLIVION"], 100],
	]
	for case in cases:
		var got: int = WeaponMathScript.emergency_effectiveness(
				_state(_keys(COLLAPSE, case[1])), _signal(case[0]))
		if got != case[2]:
			return "%s with %s: got %d, expected %d" % [case[0], case[1], got, case[2]]
	return ""


func test_anomaly_with_every_upgrade() -> String:  # W R7
	var state := _state(ALL_UPGRADES)
	var target := _signal([FRAGILE], 100)
	target.is_event = true
	target.anomaly_type = &"GHOST_SIGNAL"
	for weapon in WEAPONS:
		var price: float = WeaponMathScript.cost(state, weapon, target)
		if price != 99999.0:
			return "%s costs %s" % [weapon, price]
		var chance: int = WeaponMathScript.effectiveness(state, weapon, target)
		if chance != 0:
			return "%s has effectiveness %d" % [weapon, chance]
	var emergency: int = WeaponMathScript.emergency_effectiveness(state, target)
	return "" if emergency == 0 else "the emergency effectiveness is %d" % emergency


# --- Detection increase (W R6, U R10 and R12) ---

func test_detection_without_upgrades() -> String:  # W T10, T11: "either strike, no upgrades"
	for weapon in RAISING:
		for row in [[false, 30, 30], [true, 30, 27], [true, 10, 9], [false, 10, 10]]:
			var failure := _check_detection(
					weapon, _keys(weapon, [], row[0]), _draws_for(row[1]), row[2])
			if failure != "":
				return failure
	return ""


func test_detection_table() -> String:  # W T10, T11
	var rows := [
		[STRIKE, [&"PRECISION"], false, 30, 25],
		[STRIKE, [&"PRECISION"], true, 30, 22],
		[STRIKE, [&"PRECISION", &"SILENT"], false, 30, 15],
		[STRIKE, [&"PRECISION", &"SILENT"], true, 30, 13],
		[STRIKE, [&"PRECISION", &"SILENT"], true, 10, 4],
		[STRIKE, [&"PRECISION", &"SILENT"], false, 10, 5],
	]
	for row in rows:
		var failure := _check_detection(
				row[0], _keys(row[0], row[1], row[2]), _draws_for(row[3]), row[4])
		if failure != "":
			return failure
	return ""


func test_detection_with_the_whole_group() -> String:  # U T24
	# Bases 30 and 10, then the same with Improved Cloaking.
	var rows := {STRIKE: [15, 5, 13, 4], COLLAPSE: [30, 10, 27, 9]}
	for weapon in rows:
		for i in 4:
			var upgrades := _keys(weapon, [&"LOGISTICS", SECOND[weapon], THIRD[weapon]], i >= 2)
			var failure := _check_detection(
					weapon, upgrades, _draws_for([30, 10][i % 2]), rows[weapon][i])
			if failure != "":
				return failure
	# The strike with Precision only.
	for case in [[false, 8], [true, 7]]:
		var failure := _check_detection(STRIKE, _keys(STRIKE, [&"PRECISION"], case[0]), TEN, case[1])
		if failure != "":
			return failure
	return ""


## The increase must be 0 without a draw, for a signal that is not powerful and one that
## is, with and without the weapon's second and third upgrade and Improved Cloaking.
func _check_silent(weapon: StringName, spy_state: StringName) -> String:
	for marks in [[], [POWERFUL]]:
		for ids in [[], [SECOND[weapon], THIRD[weapon]]]:
			for cloaking in [false, true]:
				var state := _state(_keys(weapon, ids, cloaking))
				state.recon_states[SPY] = spy_state
				var target := _signal(marks)
				target.is_civilization = true
				target.is_threat = true
				for seed_value in range(1, 21):
					var rng := RandomNumberGenerator.new()
					rng.seed = seed_value
					var rolls := rng.state
					var got: int = WeaponMathScript.roll_detection_increase(state, weapon, target, rng)
					if got != 0 or rng.state != rolls:
						return "%s, %s with %s, seed %d: got %d, a draw was made: %s" % [
							weapon, marks, state.owned_upgrades.keys(), seed_value, got, rng.state != rolls]
	return ""


func test_the_probe_rolls_no_detection() -> String:  # W T66
	return _check_silent(PROBE, &"UNUSED")


func test_the_spy_rolls_no_detection() -> String:  # W T68
	return _check_silent(SPY, &"UNUSED")


## W T70, but for the whole strike, which is in test_strikes.gd. For the collapse the
## upgrades are its own, as Precision and Silent do nothing for it.
func test_a_strike_on_a_suppressed_target_rolls_no_detection() -> String:
	var failure := _check_silent(STRIKE, &"SUCCEEDED")
	return failure if failure != "" else _check_silent(COLLAPSE, &"SUCCEEDED")


## The bracketed notes and the "Detection on use" line of W T67 and T69 are not in the
## build, so this checks the values behind them. Rows are [upgrades, cost,
## effectiveness, cost reduction, bonus]; the detection multiplier must be 1.
func _check_details(weapon: StringName, rows: Array) -> String:
	for row in rows:
		var state := _state(row[0])
		var got_cost: float = WeaponMathScript.cost(state, weapon, _signal())
		var got_chance: int = WeaponMathScript.effectiveness(state, weapon, _signal())
		if not _near(got_cost, row[1]) or got_chance != row[2]:
			return "with %s: cost %s, effectiveness %d" % [row[0], got_cost, got_chance]
		var failure := _check_combined(state.owned_upgrades, {weapon: [row[3], row[4], 1.0, 1.0]})
		if failure != "":
			return failure
	return ""


func test_values_of_the_probes_details() -> String:  # W T67
	var upgraded := _keys(PROBE, [&"LOGISTICS", &"CLOAKED", &"PHANTOM"])
	return _check_details(PROBE, [
		[[], 60.0, 60, 0.0, 0],
		[upgraded, 49.2, 83, 0.18, 23],
		[upgraded + [CLOAKING], 49.2, 83, 0.18, 23],
	])


func test_values_of_the_spys_details() -> String:  # W T69
	var upgraded := _keys(SPY, [&"LOGISTICS", &"ADVANCED", &"SINGULARITY"])
	return _check_details(SPY, [
		[[], 102.0, 80, 0.0, 0],
		[upgraded, 83.64, 100, 0.18, 30],
		[upgraded + [CLOAKING], 83.64, 100, 0.18, 30],
	])


func test_no_detection_and_the_number_of_draws() -> String:  # W T12
	for weapon in RAISING:
		for case in [[NOTHING, 0], [TEN, 10]]:
			var failure := _check_detection(weapon, [], case[0], case[1])
			if failure != "":
				return failure
	return ""


func test_detection_shares() -> String:  # W T13
	var expected := {
		PROBE: {0: 1.0},
		SPY: {0: 1.0},
		STRIKE: {0: 0.70, 10: 0.30},
		COLLAPSE: {0: 0.70, 10: 0.30},
	}
	var state := _state()
	var target := _signal()
	for weapon in expected:
		var rng := RandomNumberGenerator.new()
		rng.seed = 21
		var counts := {}
		for i in 20000:
			var got: int = WeaponMathScript.roll_detection_increase(state, weapon, target, rng)
			counts[got] = counts.get(got, 0) + 1
		if counts.size() != expected[weapon].size():
			return "%s gave %s" % [weapon, counts]
		for value in expected[weapon]:
			if not Helpers.share_ok(counts.get(value, 0), 20000, expected[weapon][value]):
				return "%s gave %s" % [weapon, counts]
	return ""


# --- Universe stability damage (W R8, step 4) ---

func test_stability_damage() -> String:  # W T18, the values only; the whole table
	var levels := [
		[[], [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]],
		[[&"VOID"], [4, 5, 5, 6, 7, 8, 9, 10, 11, 11, 12]],
		[[&"VOID", &"OBLIVION"], [2, 3, 4, 4, 5, 5, 6, 7, 7, 8, 8]],
	]
	for level in levels:
		var state := _state(_keys(COLLAPSE, level[0]))
		for i in 11:
			var roll := i + 5
			var rng: RandomNumberGenerator = Helpers.rng_for([{"randi": [5, 15], "in": [roll, roll]}])
			var replay := RandomNumberGenerator.new()
			replay.seed = rng.seed
			replay.randi_range(5, 15)
			var got: int = WeaponMathScript.roll_stability_damage(state, rng)
			if got != level[1][i]:
				return "roll %d with %s: got %d, expected %d" % [roll, level[0], got, level[1][i]]
			if rng.state != replay.state:
				return "roll %d with %s: not exactly one draw" % [roll, level[0]]
	return ""


func test_stability_damage_is_at_least_one() -> String:  # W T19
	var tree := [{"group": COLLAPSE, "id": &"TEST", "stability_multiplier": 0.1}]
	var rng: RandomNumberGenerator = Helpers.rng_for([{"randi": [5, 15], "in": [5, 5]}])
	var got: int = WeaponMathScript.roll_stability_damage(_state([[COLLAPSE, &"TEST"]]), rng, tree)
	return "" if got == 1 else "got %d, expected 1" % got


# --- Nothing is changed ---

func test_cost_and_effectiveness_make_no_draw() -> String:
	# They take no generator, so the only one they could reach is the global one.
	var state := _state(ALL_UPGRADES)
	var target := _signal([POWERFUL, ADVANCED])
	seed(99)
	var expected := randi()
	seed(99)
	for weapon in WEAPONS:
		WeaponMathScript.cost(state, weapon, target)
		WeaponMathScript.effectiveness(state, weapon, target)
	WeaponMathScript.emergency_effectiveness(state, target)
	var got := randi()
	randomize()
	return "" if got == expected else "a global draw was made"


func test_state_is_unchanged() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for marks in [[], [POWERFUL, ADVANCED], [HIVE]]:
		for upgrades in [[], ALL_UPGRADES]:
			var state := _state(upgrades)
			var target := _signal(marks)
			state.current_signal = target
			var before := state.snapshot()
			for weapon in WEAPONS:
				WeaponMathScript.cost_reduction(weapon, state.owned_upgrades)
				WeaponMathScript.effectiveness_bonus(weapon, state.owned_upgrades)
				WeaponMathScript.detection_multiplier(weapon, state.owned_upgrades)
				WeaponMathScript.stability_multiplier(weapon, state.owned_upgrades)
				WeaponMathScript.cost(state, weapon, target)
				WeaponMathScript.effectiveness(state, weapon, target)
				WeaponMathScript.roll_detection_increase(state, weapon, target, rng)
			WeaponMathScript.emergency_effectiveness(state, target)
			WeaponMathScript.roll_stability_damage(state, rng)
			if state.snapshot() != before:
				return "the state changed for %s with %d upgrades" % [marks, upgrades.size()]
	return ""
