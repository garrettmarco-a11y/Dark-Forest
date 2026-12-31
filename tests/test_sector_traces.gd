extends "res://tests/test_known_worlds_support.gd"
## The traces that strikes leave in the sectors: T97 to T117 of hub/specs/weapons.md. The
## T97 to T102 of turn_and_endings.md are other tests, in test_sector_traces_in_turns.gd and
## test_endings_in_play.gd. Expected numbers and texts are literals copied from the spec.

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const ATTACKS := [RELATIVISTIC, DIMENSIONAL, EMERGENCY]
const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const SILENT := [&"RELATIVISTIC_STRIKE", &"SILENT"]
const CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]
const SECTOR_NAMES := [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]

## Name: phase, source, threat level, bearing, sector.
const SIGNALS := {
	"S-a": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 50, 164, &"S"],
	"S-b": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 30, 193, &"S"],
	"S-c": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 35, 173, &"S"],
	"S-d": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 38, 185, &"S"],
	"S-e": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 42, 194, &"S"],
	"S-g": [&"BLUE_SHIFT", &"GAS_GIANT", 6, 177, &"S"],
	"NE-a": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 23, 42, &"NE"],
	"NE-b": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 60, 23, &"NE"],
	"NE-g": [&"BLUE_SHIFT", &"GAS_GIANT", 16, 40, &"NE"],
	"N-a": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 44, 342, &"N"],
	"N-b": [&"BLUE_SHIFT", &"HABITABLE_PLANET", 43, 22, &"N"],
	"NW-a": [&"RED_SHIFT", &"HABITABLE_PLANET", 4, 337, &"NW"],
}

const MIXED := ["S7", "S8", "NE11", "S10"]
const TRACED := "Strike traced: sector %s was still warm. Detection +%d."
const NATURAL_SOURCE := "Action completed. No technosignature confirmed — likely natural source."
const LIMITED_VALUE := "Strike confirmed technosignature, but post-action review suggests limited strategic value."
const DETECTED_LINE := "DISASTER! A powerful civilization has detected you!"

const QUIET := {"randf": [0.3, 1.0]}
const RAISES := {"randf": [0.0, 0.3]}
## The last roll of a hit on a harmless civilization.
const NOT_SEEN := {"randf": [0.5, 1.0]}
const ANY_RANDF := {"randf": [0.0, 1.1]}
## How many seeds stand for "any seed".
const ANY_SEEDS := 20


# --- Set-up ---

func _named(signal_name: String, changes := {}, traits := []) -> SignalData:
	var row: Array = SIGNALS[signal_name]
	var target := SignalData.new()
	target.phase = row[0]
	target.source = row[1]
	target.threat_level = row[2]
	target.distance = 50
	target.confidence = &"HIGH"
	target.is_civilization = row[1] == &"HABITABLE_PLANET"
	target.is_threat = target.is_civilization
	target.signal_type = &"COMPLEX" if target.is_civilization else &"NATURAL"
	target.traits.assign(traits)
	for field in changes:
		target.set(field, changes[field])
	return target


## "S10" is the entry {"sector": &"S", "turn": 10}.
func _traces(names: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for text: String in names:
		var sector := text.rstrip("0123456789")
		result.append({"sector": StringName(sector), "turn": text.trim_prefix(sector).to_int()})
	return result


## The start of these tests.
func _start(target: SignalData, traces := [], changes := {}) -> GameState:
	var state := _state(target)
	state.resources = 5000.0
	state.detection = 10.0
	state.internal_stability = 80
	state.sector_traces = _traces(traces)
	for field in changes:
		state.set(field, changes[field])
	return state


func _suppress(state: GameState) -> GameState:
	state.recon_states[SPY] = &"SUCCEEDED"
	return state


# --- Actions ---

## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed gives %s" % [draws])
		return _rng(1)
	return rng


## The draws of a strike on what is on the scope, up to the hit roll (the table of R8).
func _draws(state: GameState, attack: StringName, detection_roll: Dictionary,
		hit_roll: Dictionary) -> Array:
	var target := state.current_signal
	var suppressed: bool = state.recon_states[SPY] == &"SUCCEEDED" and not target.is_hunter \
			and not target.traits.has(&"HIVE_MIND")
	var draws := [] if attack == RELATIVISTIC else [ANY_DAMAGE]
	if not target.is_powerful and not suppressed:
		draws.append(detection_roll)
	return draws + [hit_roll]


## Strikes with the weapon, or makes the emergency collapse with a choice pending.
func _attack(state: GameState, attack: StringName, rng: RandomNumberGenerator,
		facts: TurnFacts) -> StringName:
	if attack == EMERGENCY:
		state.failure_choice_pending = true
		state.failed_weapon = RELATIVISTIC
		return Strikes.choose_after_failure(state, EMERGENCY, rng, facts)
	return Strikes.strike(state, attack, rng, facts)


## The one salvage roll of an attack.
func _salvage_roll(attack: StringName, low: int, high: int) -> Dictionary:
	return {"randi": [28, 50] if attack == RELATIVISTIC else [45, 75], "in": [low, high]}


## An attack that hits. The further draws are those after the hit roll. Returns the facts.
func _hit(problems: Array, label: String, state: GameState, attack := RELATIVISTIC,
		detection_roll := QUIET, further_draws := []) -> TurnFacts:
	var facts := TurnFacts.new()
	var rng := _giving(problems,
			_draws(state, attack, detection_roll, _hit_roll(1, 40)) + further_draws)
	_same(problems, "%s: outcome" % label, _attack(state, attack, rng, facts), &"NEXT_TURN")
	return facts


# --- Checks ---

func _traced_lines(state: GameState) -> Array:
	return _lines(state).filter(
			func(line: String) -> bool: return line.begins_with("Strike traced"))


## Detection, the traces, the facts and the lines after a strike. An amount of 0 means that
## nothing was paid, so no line at all.
func _check(problems: Array, label: String, state: GameState, facts: TurnFacts,
		detection: float, traces: Array, amount := 0, sector := &"") -> void:
	_same(problems, "%s: detection" % label, state.detection, detection)
	_same(problems, "%s: traces" % label, state.sector_traces, _traces(traces))
	_same(problems, "%s: lines" % label, _traced_lines(state),
			[] if amount == 0 else [TRACED % [sector, amount]])
	_same(problems, "%s: facts" % label, [facts.trace_detection, facts.trace_sector],
			[amount, sector])


## Three warm-sector entries are easier to read as [sector, count, turns left].
func _warm(rows: Array) -> Array:
	return rows.map(func(row: Array) -> Dictionary:
			return {"sector": row[0], "count": row[1], "turns_left": row[2]})


## The bearings and sectors that the tests below rely on.
func test_the_signals_of_these_tests() -> String:
	var problems := []
	for signal_name in SIGNALS:
		var target := _named(signal_name)
		_same(problems, signal_name, [target.bearing(), target.sector()],
				SIGNALS[signal_name].slice(3))
	return _report(problems)


# --- Asking (R17) ---

# T97
func test_t97_when_a_trace_is_live() -> String:
	var problems := []
	var state := _start(null, ["S12", "S14", "NE14"])
	var expected := {14: [2, 1], 16: [2, 1], 17: [1, 1], 18: [1, 1], 19: [0, 0]}
	for turn: int in expected:
		state.turn = turn
		var before := state.snapshot()
		_same(problems, "S and NE on turn %d" % turn, [SectorTraces.live_count(state, &"S"),
				SectorTraces.live_count(state, &"NE")], expected[turn])
		if turn == 14:
			for sector: StringName in SECTOR_NAMES:
				if not sector in [&"S", &"NE"]:
					_same(problems, sector, SectorTraces.live_count(state, sector), 0)
		_same(problems, "the state on turn %d" % turn, state.snapshot(), before)
	var empty := _start(null)
	for sector: StringName in SECTOR_NAMES:
		_same(problems, "%s without traces" % sector, SectorTraces.live_count(empty, sector), 0)
	return _report(problems)


# T98
func test_t98_the_warm_sectors() -> String:
	var problems := []
	var every := SECTOR_NAMES.map(func(sector: StringName) -> String: return "%s12" % sector)
	var reversed := every.duplicate()
	reversed.reverse()
	for case in [
		[["S12", "NE14", "S16"], 16, [[&"NE", 1, 3], [&"S", 2, 1]]],
		[["S12", "NE14", "S16"], 17, [[&"NE", 1, 2], [&"S", 1, 4]]],
		[["S12", "NE14", "S16"], 19, [[&"S", 1, 2]]],
		[["S12", "NE14", "S16"], 21, []],
		[["S12"], 12, [[&"S", 1, 5]]],
		[reversed, 12, SECTOR_NAMES.map(func(sector: StringName) -> Array: return [sector, 1, 5])],
		[[], 12, []],
	]:
		var state := _start(null, case[0], {"turn": case[1]})
		var before := state.snapshot()
		var label := "%s on turn %d" % [case[0], case[1]]
		_same(problems, label, SectorTraces.warm_sectors(state), _warm(case[2]))
		_same(problems, "%s: the state" % label, state.snapshot(), before)
	return _report(problems)


# T99
func test_t99_what_a_hit_would_add() -> String:
	var problems := []
	var anomaly := _anomaly()
	_same(problems, "the anomaly's sector", anomaly.sector(), &"N")
	var spy_succeeded := {PROBE: &"UNUSED", SPY: &"SUCCEEDED"}
	for case in [
		["nothing", null, {}, 0],
		["a Hunter", _named("S-a", {"is_hunter": true}), {}, 0],
		["an anomaly", anomaly, {}, 0],
		["suppressed", _named("S-a"), {"recon_states": spy_succeeded}, 0],
		["hostile", _named("S-a"), {}, 20],
		["harmless", _named("S-a", {"is_threat": false}), {}, 20],
		["powerful", _named("S-a", {"is_powerful": true}), {}, 20],
		["a failed spy", _named("S-a"),
				{"recon_states": {PROBE: &"UNUSED", SPY: &"FAILED"}}, 20],
		["a probe", _named("S-a"), {"recon_states": {PROBE: &"SUCCEEDED", SPY: &"UNUSED"}}, 20],
		["a hive mind", _named("S-a", {}, [&"HIVE_MIND"]), {"recon_states": spy_succeeded}, 20],
		["upgrades", _named("S-a"),
				{"owned_upgrades": {PRECISION: true, SILENT: true, CLOAKING: true}}, 20],
		["a choice pending", _named("S-a"),
				{"failure_choice_pending": true, "failed_weapon": RELATIVISTIC}, 20],
		["no resources", _named("S-a"), {"resources": 0.0}, 20],
		["S-g", _named("S-g"), {}, 20],
		["NE-a", _named("NE-a"), {}, 10],
		["NW-a", _named("NW-a"), {}, 0],
	]:
		var state := _start(case[1], MIXED + ["N11"], case[2])
		var before := state.snapshot()
		_same(problems, case[0], SectorTraces.detection_on_hit(state), case[3])
		_same(problems, "%s: the state" % case[0], state.snapshot(), before)
	return _report(problems)


# --- Strikes that hit ---

## S-a, S-a as harmless and S-g, by what they are, and the last line that R9 logs if the
## strike is not seen.
func _kinds() -> Array:
	return [
		["hostile", {}, "S-a", "neutralized a hostile civilization."],
		["harmless", {"is_threat": false}, "S-a", LIMITED_VALUE],
		["natural", {}, "S-g", NATURAL_SOURCE],
	]


# T100
func test_t100_a_first_hit_pays_nothing_and_leaves_a_trace() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for kind in _kinds():
			var label := "%s, %s" % [attack, kind[0]]
			var state := _start(_named(kind[2], kind[1]))
			var facts := _hit(problems, label, state, attack)
			_check(problems, label, state, facts, 10, ["S12"])
			_same(problems, "%s: the turn is an int" % label,
					state.sector_traces[0]["turn"] is int, true)
	return _report(problems)


# T101
func test_t101_a_hit_pays_for_each_live_trace() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for kind in _kinds():
			for case in [["quiet", QUIET, false, 30], ["raises", RAISES, false, 40],
					["powerful", QUIET, true, 60]]:
				var label := "%s, %s, %s" % [attack, kind[0], case[0]]
				var state := _start(_named(kind[2], kind[1].merged({"is_powerful": case[2]})), MIXED)
				var not_seen := [_salvage_roll(attack, 0, 100), NOT_SEEN] if kind[0] == "harmless" else []
				var facts := _hit(problems, label, state, attack, case[1], not_seen)
				_check(problems, label, state, facts, case[3], MIXED + ["S12"], 20, &"S")
				var lines := _lines(state)
				_same(problems, "%s: last line" % label, lines.back(), TRACED % [&"S", 20])
				_same(problems, "%s: the line before is of R9" % label,
						lines[-2].ends_with(kind[3]), true)
	return _report(problems)


# T102
func test_t102_upgrades_do_not_change_the_10() -> String:
	var problems := []
	for case in [
		[RELATIVISTIC, {PRECISION: true, SILENT: true, CLOAKING: true}, 43],
		[DIMENSIONAL, {CLOAKING: true}, 57],
	]:
		var state := _start(_named("S-a", {"is_powerful": true}), MIXED,
				{"owned_upgrades": case[1]})
		var facts := _hit(problems, case[0], state, case[0])
		_check(problems, case[0], state, facts, case[2], MIXED + ["S12"], 20, &"S")
	return _report(problems)


# T103
func test_t103_a_suppressed_strike_is_silent_here_too() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for case in [["S-a", false], ["S-a", true], ["S-g", false]]:
			var label := "%s, %s" % [attack, case]
			var state := _suppress(_start(_named(case[0], {"is_powerful": case[1]}), MIXED))
			_check(problems, label, state, _hit(problems, label, state, attack), 10, MIXED)

			state.turn = 13
			state.recon_states[SPY] = &"UNUSED"
			state.current_signal = _named("S-b")
			var facts := _hit(problems, label + ", then S-b", state)
			_check(problems, label + ", then S-b", state, facts, 20, MIXED + ["S13"], 10, &"S")
	return _report(problems)


# T104
func test_t104_a_hive_mind_pays() -> String:
	var problems := []
	var state := _suppress(_start(_named("S-a", {}, [&"HIVE_MIND"]), MIXED))
	var facts := _hit(problems, "hive mind", state)
	_check(problems, "hive mind", state, facts, 30, MIXED + ["S12"], 20, &"S")
	return _report(problems)


# T105
func test_t105_a_hunter_does_neither() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for is_civilization in [true, false]:
			var label := "%s, civilization %s" % [attack, is_civilization]
			var state := _start(_named("S-a", {
				"is_hunter": true, "is_powerful": true, "is_civilization": is_civilization,
			}), MIXED)
			var facts := _hit(problems, label, state, attack)
			_check(problems, label, state, facts, 40, MIXED)
			_same(problems, "%s: destroyed" % label, state.hunter_active, false)
	return _report(problems)


# --- What does not hit ---

# T106, the misses
func test_t106_a_miss_does_neither() -> String:
	var problems := []
	const TRACES := ["S10", "S11"]
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _start(_named("S-a"), TRACES)
		var facts := TurnFacts.new()
		_same(problems, "miss: outcome", Strikes.strike(state, RELATIVISTIC,
				_giving(problems, [ANY_RANDF, _hit_roll(91, 100)]), facts), &"CHOICE_PENDING")
		_check(problems, "miss", state, facts, 30, TRACES)
		facts = TurnFacts.new()
		_same(problems, "waiting: outcome",
				Strikes.choose_after_failure(state, WAIT, _rng(seed_value), facts), &"NEXT_TURN")
		_check(problems, "waiting", state, facts, 42, TRACES)

	var tough := _start(_named("S-a", {"is_powerful": true}, [TECHNOLOGICALLY_ADVANCED]), TRACES)
	var tough_facts := TurnFacts.new()
	_same(problems, "missed collapse: outcome", _attack(tough, EMERGENCY,
			_giving(problems, [ANY_DAMAGE, _hit_roll(86, 100)]), tough_facts), &"NEXT_TURN")
	_same(problems, "missed collapse: result", tough_facts.result, &"COLLAPSE_MISSED")
	_check(problems, "missed collapse", tough, tough_facts, 35, TRACES)
	return _report(problems)


# T106, the refusals and the other actions
func test_t106_no_other_action_touches_the_traces() -> String:
	var problems := []
	const TRACES := ["S10", "S11"]
	for attack: StringName in ATTACKS:
		var poor := _start(_named("S-a"), TRACES, {"resources": 10.0})
		var facts := TurnFacts.new()
		_same(problems, "%s refused: outcome" % attack, _attack(poor, attack, _rng(1), facts),
				&"CHOICE_PENDING" if attack == EMERGENCY else &"PLAYER_ACTS")
		_check(problems, "%s refused" % attack, poor, facts, 10, TRACES)
	for seed_value in range(1, ANY_SEEDS + 1):
		var left := _start(_named("S-a"), TRACES)
		var facts := TurnFacts.new()
		_same(problems, "no action: outcome",
				Archive.take_no_action(left, _rng(seed_value), facts), &"NEXT_TURN")
		_check(problems, "no action", left, facts, 10, TRACES)
		for weapon: StringName in [PROBE, SPY]:
			var state := _start(_named("S-a"), TRACES)
			Reconnaissance.use(state, weapon, _rng(seed_value))
			_same(problems, "%s: used" % weapon, state.recon_states[weapon] != &"UNUSED", true)
			_check(problems, weapon, state, TurnFacts.new(), 10, TRACES)
	return _report(problems)


# T107
func test_t107_the_emergency_collapse_after_a_miss() -> String:
	var problems := []
	const TRACES := ["S10", "S11"]
	for suppressed in [false, true]:
		var label := "suppressed %s" % suppressed
		var state := _start(_named("S-a"), TRACES)
		if suppressed:
			_suppress(state)
		var facts := TurnFacts.new()
		var rng := _giving(problems, _draws(state, RELATIVISTIC, ANY_RANDF, _hit_roll(91, 100)))
		_same(problems, "%s: miss" % label, Strikes.strike(state, RELATIVISTIC, rng, facts),
				&"CHOICE_PENDING")
		_check(problems, "%s: miss" % label, state, facts, 30, TRACES)

		facts = TurnFacts.new()
		rng = _giving(problems, _draws(state, EMERGENCY, QUIET, _hit_roll(1, 40)))
		_same(problems, "%s: collapse" % label,
				Strikes.choose_after_failure(state, EMERGENCY, rng, facts), &"NEXT_TURN")
		if suppressed:
			_check(problems, label, state, facts, 30, TRACES)
		else:
			_check(problems, label, state, facts, 50, TRACES + ["S12"], 20, &"S")
	return _report(problems)


# --- Turns, rolls and limits ---

# T108
func test_t108_the_last_turn_of_a_trace() -> String:
	var problems := []
	var last := _start(_named("S-b"), ["S12"], {"turn": 16})
	_check(problems, "turn 16", last, _hit(problems, "turn 16", last), 20, ["S12", "S16"], 10, &"S")
	var faded := _start(_named("S-b"), ["S12"], {"turn": 17})
	_check(problems, "turn 17", faded, _hit(problems, "turn 17", faded), 10, ["S12", "S17"])
	return _report(problems)


# T109
func test_t109_no_random_draw() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for case in [["S-a", false, false], ["S-a", true, false], ["S-a", false, true],
				["S-g", false, false]]:
			var label := "%s, %s" % [attack, case]
			var suppressed: bool = case[2]
			var after: Array[Dictionary] = []
			var rolls := []
			for traces in [MIXED, []]:
				var state := _start(_named(case[0], {"is_powerful": case[1]}), traces)
				if suppressed:
					_suppress(state)
				var draws := _draws(state, attack, QUIET, _hit_roll(1, 40))
				var rng := _giving(problems, draws)
				var by_hand := _rng(rng.seed)
				if attack != RELATIVISTIC:
					by_hand.randi_range(5, 15)
				if not case[1] and not suppressed:
					by_hand.randf()
				by_hand.randi_range(1, 100)
				if case[0] == "S-a":
					if attack == RELATIVISTIC:
						by_hand.randi_range(28, 50)
					else:
						by_hand.randi_range(45, 75)
				var facts := TurnFacts.new()
				_same(problems, "%s: outcome" % label, _attack(state, attack, rng, facts), &"NEXT_TURN")
				_same(problems, "%s: rng.state" % label, rng.state, by_hand.state)
				rolls.append(rng.state)
				var fields := state.snapshot()
				fields["facts"] = [facts.trace_detection, facts.trace_sector]
				fields["result"] = [facts.result, facts.weapon]
				after.append(fields)
			_same(problems, "%s: the two generators" % label, rolls[0], rolls[1])
			# What the traces change is taken out of the first, and then the two are equal.
			var warm := after[0]
			var cold := after[1]
			_same(problems, "%s: traces" % label, [warm["sector_traces"], cold["sector_traces"]],
					[_traces(MIXED + ([] if suppressed else ["S12"])),
					_traces([] if suppressed else ["S12"])])
			warm["sector_traces"] = cold["sector_traces"]
			if not suppressed:
				_same(problems, "%s: the line" % label, warm["log_entries"].pop_back(),
						{"turn": 12, "message": TRACED % [&"S", 20]})
				_same(problems, "%s: the facts" % label, warm["facts"], [20, &"S"])
				warm["facts"] = [0, &""]
				warm["detection"] -= 20
			_same(problems, "%s: all else" % label, warm, cold)
	return _report(problems)


# T110
func test_t110_held_at_100_with_the_endings_where_they_were() -> String:
	var problems := []
	for threats in [5, 1]:
		for case in [[85.0, true, ["S11"], 10], [95.0, false, ["S10", "S11"], 20],
				[80.0, false, ["S10", "S11"], 20]]:
			for seed_value in range(1, ANY_SEEDS + 1):
				var label := "%d threats, %s, seed %d" % [threats, case, seed_value]
				var state := _start(_named("S-a", {"is_powerful": case[1]}), case[2],
						{"detection": case[0], "threats_remaining": threats})
				var facts := _hit(problems, label, state)
				_check(problems, label, state, facts, 100, case[2] + ["S12"], case[3], &"S")
				_same(problems, "%s: exactly 100" % label, state.detection == 100.0, true)
				_same(problems, "%s: over" % label, state.game_over, false)
				Turn.start(state, _rng(seed_value))
				_same(problems, "%s: ending" % label, state.ending,
						&"DETECTED" if threats == 5 else &"MISSION_COMPLETE")
	return _report(problems)


# T111
func test_t111_a_teleport_between_the_miss_and_the_collapse() -> String:
	var problems := []
	const TRACES := ["S8", "S10"]
	for case in [["S-a", 20, "S13", 10, &"S"], ["NE-a", 10, "NE13", 0, &""]]:
		var state := _start(_named("NW-a", {"is_hunter": true}), TRACES)
		var facts := TurnFacts.new()
		_same(problems, "miss", Strikes.strike(state, RELATIVISTIC,
				_giving(problems, [ANY_RANDF, _hit_roll(91, 100)]), facts), &"CHOICE_PENDING")
		_same(problems, "traces after the miss", state.sector_traces, _traces(TRACES))
		# As the teleport leaves it.
		state.hunter_active = false
		state.hunter_signal = null
		state.hunter_turns_remaining = 0
		state.turn = 13
		state.detection = 10.0
		state.current_signal = _named(case[0])
		_same(problems, "still pending", state.failure_choice_pending, true)
		facts = _hit(problems, case[0], state, EMERGENCY)
		_check(problems, case[0], state, facts, case[1], TRACES + [case[2]], case[3], case[4])
	return _report(problems)


# T112
func test_t112_north_is_one_sector() -> String:
	var problems := []
	for case in [["N-b", 20, "N13", 10, &"N"], ["NE-b", 10, "NE13", 0, &""],
			["NW-a", 10, "NW13", 0, &""]]:
		var state := _start(_named("N-a"))
		_check(problems, "N-a", state, _hit(problems, "N-a", state), 10, ["N12"])
		state.turn = 13
		state.current_signal = _named(case[0])
		var facts := _hit(problems, case[0], state)
		_check(problems, case[0], state, facts, case[1], ["N12", case[2]], case[3], case[4])
	return _report(problems)


# T113
func test_t113_a_returning_world() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		var state := _returned(&"DEVELOPING", _named("S-a"), _start(null, ["S11"]))
		_same(problems, "%s: a known world" % attack, state.current_signal.known_world, 1)
		var facts := _hit(problems, attack, state, attack)
		_check(problems, attack, state, facts, 20, ["S11", "S12"], 10, &"S")
		_same(problems, "%s: destroyed_turn" % attack, state.known_worlds[0].destroyed_turn, 12)
	return _report(problems)


# T114
func test_t114_worked_run_f() -> String:
	# Turn, target, powerful, suppressed, live traces, detection after, traces add, sector.
	const RUN := [
		[12, "S-a", false, false, 0, 10, 0], [13, "S-b", true, false, 1, 50, 10],
		[14, "NE-a", false, false, 0, 50, 0], [15, "S-c", false, true, 2, 50, 0],
		[16, "S-d", false, false, 2, 70, 20], [17, "S-e", false, false, 2, 90, 20],
		[18, "NE-g", false, false, 1, 100, 10],
	]
	const AFTER := [
		["S12"], ["S12", "S13"], ["S12", "S13", "NE14"], ["S12", "S13", "NE14"],
		["S12", "S13", "NE14", "S16"], ["S12", "S13", "NE14", "S16", "S17"],
		["S12", "S13", "NE14", "S16", "S17", "NE18"],
	]
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _start(null)
		var lines := []
		for i in RUN.size():
			var row: Array = RUN[i]
			var label := "turn %d" % row[0]
			state.turn = row[0]
			state.current_signal = _named(row[1], {"is_powerful": row[2]})
			state.recon_states[SPY] = &"SUCCEEDED" if row[3] else &"UNUSED"
			var sector: StringName = state.current_signal.sector()
			_same(problems, "%s: live" % label, SectorTraces.live_count(state, sector), row[4])
			var facts := _hit(problems, label, state)
			_same(problems, "%s: detection" % label, state.detection, row[5])
			_same(problems, "%s: traces" % label, state.sector_traces, _traces(AFTER[i]))
			_same(problems, "%s: facts" % label, facts.trace_detection, row[6])
			if row[6] > 0:
				lines.append(TRACED % [sector, row[6]])
			_same(problems, "%s: lines" % label, _traced_lines(state), lines)
		_same(problems, "warm sectors", SectorTraces.warm_sectors(state),
				_warm([[&"NE", 2, 1], [&"S", 2, 3]]))
		_same(problems, "threats and over", [state.threats_remaining, state.game_over], [4, false])
		Turn.start(state, _rng(seed_value))
		_same(problems, "ending", state.ending, &"DETECTED")
		_same(problems, "last line", _lines(state).back(), DETECTED_LINE)
	return _report(problems)


# T115
func test_t115_traces_are_kept_and_a_new_game_has_none() -> String:
	var problems := []
	var went_on := 0
	for seed_value in range(1, ANY_SEEDS + 1):
		var state := _start(_named("S-a"), ["S12", "NE12"], {"internal_stability": 100})
		var rng := _rng(seed_value)
		for turn in range(13, 19):
			Turn.start(state, rng)
		if state.game_over:
			continue
		went_on += 1
		_same(problems, "turn", state.turn, 18)
		_same(problems, "traces", state.sector_traces, _traces(["S12", "NE12"]))
		_same(problems, "warm sectors", SectorTraces.warm_sectors(state), [])
		Turn.new_game(state, rng)
		_same(problems, "after New Game", state.sector_traces, [])
	_same(problems, "some games went on", went_on > 0, true)
	return _report(problems)


# T116
func test_t116_a_trace_is_live_for_5_turns() -> String:
	return "" if Balance.SECTOR_TRACE_TURNS == 5 else "it is %s" % Balance.SECTOR_TRACE_TURNS


# T117
func test_t117_a_trace_costs_10() -> String:
	return "" if Balance.SECTOR_TRACE_DETECTION == 10 \
			else "it is %s" % Balance.SECTOR_TRACE_DETECTION
