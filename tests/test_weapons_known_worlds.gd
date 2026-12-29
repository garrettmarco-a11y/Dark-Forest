extends "res://tests/test_known_worlds_support.gd"
## Weapons, strikes and the choice after a miss on known worlds: T79 to T93 of
## hub/specs/weapons.md. A number here is always that spec's. No next turn follows an
## action. Expected numbers and texts are literals copied from the spec.

const SCENE := "res://scenes/main_screen.tscn"

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const WEAPONS := [PROBE, SPY, RELATIVISTIC, DIMENSIONAL]

const TOO_POOR := "Not enough resources for Relativistic strike."
const TOO_POOR_FOR_COLLAPSE := "Not enough resources for Dimensional collapse."
const INSUFFICIENT := "Insufficient resources for emergency dimensional collapse."
const FAILURE := "Failure! Relativistic strike did not neutralize the signal."
const DECISION := "Command demands a decision: authorize emergency dimensional collapse or hold position and wait it out."
const HOLD_FIRE := "You hold fire. The signal remains on scope — unresolved."
const MATRIX := "The threat matrix worsens while you hesitate."
const MOMENTUM := "An uncatalogued technosignature gains strategic momentum."
const AUTHORIZED := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const COLLAPSE_FAILED := "Emergency collapse failed. The target endures — the sector will not forget this energy signature."

const ANY_RANDF := {"randf": [0.0, 1.1]}
const RAISES := {"randf": [0.0, 0.3]}  # The detection roll of a strike.
const QUIET := {"randf": [0.3, 1.0]}

## R4: weapon, distance, usual, usual with Logistics, then both for a returning world that
## is developing or advanced.
const COSTS := [
	[PROBE, 1, 30.6, 25.092, 30.6, 25.092],
	[PROBE, 50, 60.0, 49.2, 60.0, 49.2],
	[PROBE, 100, 90.0, 73.8, 90.0, 73.8],
	[SPY, 1, 52.02, 42.6564, 52.02, 42.6564],
	[SPY, 50, 102.0, 83.64, 102.0, 83.64],
	[SPY, 100, 153.0, 125.46, 153.0, 125.46],
	[RELATIVISTIC, 1, 40.8, 33.456, 51.0, 41.82],
	[RELATIVISTIC, 50, 80.0, 65.6, 100.0, 82.0],
	[RELATIVISTIC, 100, 120.0, 98.4, 150.0, 123.0],
	[DIMENSIONAL, 1, 204.0, 167.28, 255.0, 209.1],
	[DIMENSIONAL, 50, 400.0, 328.0, 500.0, 410.0],
	[DIMENSIONAL, 100, 600.0, 492.0, 750.0, 615.0],
]


# --- The set-up ---

## As in the other files, but with detection 10.
func _state(target: SignalData = null) -> GameState:
	var state := super(target)
	state.detection = 10.0
	return state


func _with_choice(state: GameState) -> GameState:
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	return state


## What a returning world is compared with: the same signal, but a new one, with an empty
## list.
func _beside(stage: StringName) -> GameState:
	var target: SignalData = _returned(stage).current_signal.copy()
	target.known_world = 0
	return _state(target)


func _tough(target: SignalData) -> SignalData:
	target.is_powerful = true
	target.traits.assign([TECHNOLOGICALLY_ADVANCED])
	return target


func _hunter_without_civilization() -> SignalData:
	var target := _natural()
	target.is_threat = true
	target.is_hunter = true
	return target


func _damage(low := 5, high := 15) -> Dictionary:
	return {"randi": [5, 15], "in": [low, high]}


## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed below %d gives the draws %s" % [Helpers.SEED_LIMIT, draws])
		return _rng(1)
	return rng


## The state of a generator that has made exactly these draws.
func _state_after(problems: Array, draws: Array) -> int:
	var rng := _giving(problems, draws)
	for draw in draws:
		if draw.has("randf"):
			rng.randf()
		else:
			rng.randi_range(draw["randi"][0], draw["randi"][1])
	return rng.state


## The snapshot without these fields.
func _all_but(state: GameState, left_out: Array) -> Dictionary:
	var result := state.snapshot()
	for field in left_out:
		result.erase(field)
	return result


## The one record of a civilization that was added on this turn, from what is on the scope.
func _check_new_record(problems: Array, label: String, state: GameState, turn := 12) -> void:
	_same(problems, "%s: number of records" % label, state.known_worlds.size(), 1)
	if state.known_worlds.is_empty():
		return
	_fields(problems, label, state.known_worlds[0], {
		"number": 1, "first_turn": turn, "last_seen_turn": turn, "stage": &"EMERGING",
		"destroyed_turn": 0,
	})
	_same(problems, "%s: recorded signal" % label, state.known_worlds[0].signal_data.to_dict(),
			state.current_signal.to_dict())
	_same(problems, "%s: known_world on the scope" % label, state.current_signal.known_world, 0)


## The first line under a button of the operations panel, and whether the button can be
## pressed, as the play screen shows them.
func _shown(state: GameState, button_name: String) -> Array:
	var screen: MainScreen = load(SCENE).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(screen)
	var view := ActionView.new()
	var ignore := func(_id: StringName) -> void: pass
	view.setup(screen, func() -> void: pass, ignore, ignore, ignore)
	view.redraw(state)
	var panel := screen.get_node("%ActionsPanel")
	var button: Button = panel.find_child(button_name, true, false)
	var detail: Label = panel.find_child(button_name + "Detail", true, false)
	var result := ["no such button", false]
	if button != null and detail != null:
		result = [detail.text, button.is_visible_in_tree() and not button.disabled]
	screen.free()
	return result


# --- Cost and effectiveness (R4, R5) ---

# weapons.md T79
func test_cost_for_each_stage_and_weapon() -> String:
	var problems := []
	var checked := 0
	for row in COSTS:
		for stage in STAGES:
			for logistics in [false, true]:
				var target := _threat()
				target.distance = row[1]
				var state := _returned(stage, target)
				if logistics:
					state.owned_upgrades = {[row[0], &"LOGISTICS"]: true}
				var column := (2 if stage == &"EMERGING" else 4) + (1 if logistics else 0)
				_same(problems, "%s at %d, %s, Logistics %s" % [row[0], row[1], stage, logistics],
						WeaponMath.cost(state, row[0], state.current_signal), row[column])
				checked += 1
	_same(problems, "number of costs", checked, 72)
	return _report(problems)


# weapons.md T80
# SPEC GAP: T80 wants "Cost: 82 res (18% logistics discount)". The screen has no
# notes in brackets (main_screen.md, "Differences from the prototype", 2), so the text is
# checked without the note, and the 18% by its value.
func test_one_cost_is_shown_compared_and_paid() -> String:
	var problems := []
	for case in [
		# stage, weapon, button, cost, its text, draws of a miss, refusal
		[&"DEVELOPING", RELATIVISTIC, "RelativisticStrike", 100.0,
				"Cost: 100 res\nEffectiveness: 90%", [ANY_RANDF, _hit_roll(91, 100)], TOO_POOR],
		[&"ADVANCED", DIMENSIONAL, "DimensionalCollapse", 500.0,
				"Cost: 500 res\nEffectiveness: 70%", [_damage(), _hit_roll(71, 100)],
				TOO_POOR_FOR_COLLAPSE],
	]:
		var state := _returned(case[0])
		var cost := WeaponMath.cost(state, case[1], state.current_signal)
		_same(problems, "%s: cost" % case[1], cost, case[3])
		state.resources = cost
		_same(problems, "%s: shown" % case[1], _shown(state, case[2]), [case[4], true])
		_same(problems, "%s: outcome" % case[1],
				Strikes.strike(state, case[1], _giving(problems, case[5])), &"CHOICE_PENDING")
		_same(problems, "%s: exactly 0 left" % case[1], state.resources == 0.0, true)

		var poor := _returned(case[0])
		poor.resources = cost - 0.01
		_same(problems, "%s, poor: shown" % case[1], _shown(poor, case[2]), [case[4], false])
		var before := _all_but(poor, ["log_entries"])
		var rng := _giving(problems, case[5])
		var rolls := rng.state
		_same(problems, "%s, poor: outcome" % case[1], Strikes.strike(poor, case[1], rng), &"PLAYER_ACTS")
		_same(problems, "%s, poor: lines" % case[1], _lines(poor), [case[6]])
		_same(problems, "%s, poor: state" % case[1], _all_but(poor, ["log_entries"]), before)
		_same(problems, "%s, poor: rng.state" % case[1], rng.state, rolls)

	var logistics := _returned(&"DEVELOPING")
	logistics.owned_upgrades = {[RELATIVISTIC, &"LOGISTICS"]: true}
	_same(problems, "Logistics: shown", _shown(logistics, "RelativisticStrike"),
			["Cost: 82 res\nEffectiveness: 90%", true])
	_same(problems, "Logistics: reduction",
			WeaponMath.cost_reduction(RELATIVISTIC, logistics.owned_upgrades), 0.18)
	return _report(problems)


# weapons.md T81
func test_only_the_link_makes_a_strike_dearer() -> String:
	var problems := []
	var state := _state()
	var world := _add(state, _threat(), &"DEVELOPING")
	var alike := _threat()
	_same(problems, "the two signals", alike.to_dict(), world.signal_data.to_dict())
	var usual := {PROBE: 60.0, SPY: 102.0, RELATIVISTIC: 80.0, DIMENSIONAL: 400.0}
	for weapon in WEAPONS:
		for case in [["new signal", alike, usual[weapon]], ["Hunter", _hunter(), usual[weapon]],
				["anomaly", _anomaly(), 99999.0]]:
			state.current_signal = case[1]
			_same(problems, "%s, %s" % [weapon, case[0]], WeaponMath.cost(state, weapon, case[1]), case[2])
	return _report(problems)


# weapons.md T82
func test_effectiveness_for_each_stage() -> String:
	var problems := []
	var plain := [60, 80, 90, 100, 100]
	var powerful := [30, 50, 60, 70, 100]
	for case in [
		# powerful when first met, traits, stage; the four weapons and the emergency collapse
		[false, [], &"EMERGING", plain],
		[false, [], &"DEVELOPING", plain],
		[false, [], &"ADVANCED", powerful],
		[true, [], &"EMERGING", powerful],
		[true, [], &"DEVELOPING", powerful],
		[true, [], &"ADVANCED", powerful],
		[false, [TECHNOLOGICALLY_ADVANCED], &"ADVANCED", [10, 30, 40, 50, 85]],
	]:
		var state := _returned(case[2], _threat(case[0], case[1]))
		var got := WEAPONS.map(func(weapon: StringName) -> int:
			return WeaponMath.effectiveness(state, weapon, state.current_signal))
		got.append(WeaponMath.emergency_effectiveness(state, state.current_signal))
		_same(problems, "%s, powerful %s, traits %s" % [case[2], case[0], case[1]], got, case[3])
	return _report(problems)


# --- Detection (R6) ---

# weapons.md T83
func test_detection_increase_for_each_stage() -> String:
	var problems := []
	for weapon in [RELATIVISTIC, DIMENSIONAL]:
		for seed_value in range(1, 21):
			for suppressed in [false, true]:
				var state := _returned(&"ADVANCED")
				if suppressed:
					state.recon_states[SPY] = &"SUCCEEDED"
				var rng := _rng(seed_value)
				var rolls := rng.state
				var label := "%s, advanced, suppressed %s" % [weapon, suppressed]
				_same(problems, label,
						WeaponMath.roll_detection_increase(state, weapon, state.current_signal, rng),
						0 if suppressed else 30)
				_same(problems, "%s: rng.state" % label, rng.state, rolls)
		for case in [[RAISES, 10], [QUIET, 0]]:
			var state := _returned(&"DEVELOPING")
			var rng := _giving(problems, [case[0]])
			var label := "%s, developing, %s" % [weapon, case[0]]
			_same(problems, label,
					WeaponMath.roll_detection_increase(state, weapon, state.current_signal, rng), case[1])
			_same(problems, "%s: rng.state" % label, rng.state, _state_after(problems, [case[0]]))

	var spied := _returned(&"ADVANCED")
	Reconnaissance.use(spied, SPY, _giving(problems, [_hit_roll(1, 10)]))
	_same(problems, "resources after the spy", spied.resources, 748.0)
	_same(problems, "suppressed", Reconnaissance.is_suppressed(spied, spied.current_signal), true)
	var draws := [_hit_roll(60, 60), {"randi": [28, 50], "in": [28, 28]}]
	var rng := _giving(problems, draws)
	_same(problems, "strike: outcome", Strikes.strike(spied, RELATIVISTIC, rng), &"NEXT_TURN")
	_same(problems, "strike: rng.state", rng.state, _state_after(problems, draws))
	_fields(problems, "strike", spied, {"detection": 10.0, "resources": 676.0})
	_same(problems, "strike: destroyed_turn", spied.known_worlds[0].destroyed_turn, 12)
	return _report(problems)


# --- A hit and a miss (R9, R10) ---

## Strikes with the weapon, or makes the emergency collapse with a choice pending.
func _attack(state: GameState, attack: StringName, rng: RandomNumberGenerator) -> StringName:
	if attack == EMERGENCY:
		return Strikes.choose_after_failure(_with_choice(state), EMERGENCY, rng)
	return Strikes.strike(state, attack, rng)


# weapons.md T84
func test_a_hit_marks_the_world_whatever_the_strike() -> String:
	var problems := []
	# A quarter of the usual cost, 80 or 400.
	var dearer := {RELATIVISTIC: 20.0, DIMENSIONAL: 100.0, EMERGENCY: 100.0}
	var highest_hit := {RELATIVISTIC: 60, DIMENSIONAL: 70, EMERGENCY: 100}
	for stage in STAGES:
		for attack in dearer:
			for detection_roll in [RAISES, QUIET]:
				var draws := [] if attack == RELATIVISTIC else [_damage()]
				if stage != &"ADVANCED":
					draws.append(detection_roll)
				draws.append(_hit_roll(1, highest_hit[attack]))
				var label := "%s, %s, %s" % [attack, stage, draws]
				var state := _returned(stage)
				var expected := _records(state)
				expected[0]["destroyed_turn"] = 12
				var rng := _giving(problems, draws)
				_same(problems, "%s: outcome" % label, _attack(state, attack, rng), &"NEXT_TURN")
				_same(problems, "%s: records" % label, _records(state), expected)

				var beside := _beside(stage)
				var beside_rng := _giving(problems, draws)
				_same(problems, "%s: second outcome" % label, _attack(beside, attack, beside_rng), &"NEXT_TURN")
				_same(problems, "%s: second list" % label, beside.known_worlds, [])
				_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])
				_same(problems, "%s: second struck worlds" % label, beside.struck_worlds, [{
					"bearing": beside.current_signal.bearing(),
					"distance": _reading(beside.current_signal), "turn": 12,
				}])
				_same(problems, "%s: rng.state" % label, rng.state, beside_rng.state)
				_same(problems, "%s: resources" % label, state.resources,
						beside.resources - (0.0 if stage == &"EMERGING" else dearer[attack]))
				# The signals differ in the link and in nothing else. The rest holds the log.
				var target: SignalData = state.current_signal.copy()
				target.known_world = 0
				_same(problems, "%s: signal" % label, target.to_dict(), beside.current_signal.to_dict())
				var left_out := ["known_worlds", "struck_worlds", "resources", "current_signal"]
				_same(problems, "%s: the rest" % label, _all_but(state, left_out), _all_but(beside, left_out))
				_same(problems, "%s: confirmed strikes" % label, state.confirmed_strikes, 1)
	return _report(problems)


# weapons.md T85
func test_a_miss_marks_nothing() -> String:
	var problems := []
	for case in [[RELATIVISTIC, [_hit_roll(61, 100)]], [DIMENSIONAL, [_damage(), _hit_roll(71, 100)]]]:
		for returning in [true, false]:
			var label := "%s, returning %s" % [case[0], returning]
			var state := _returned(&"ADVANCED") if returning else _beside(&"ADVANCED")
			var before := _records(state)
			_same(problems, "%s: outcome" % label,
					Strikes.strike(state, case[0], _giving(problems, case[1])), &"CHOICE_PENDING")
			_fields(problems, label, state, {"failure_choice_pending": true, "detection": 30.0})
			_same(problems, "%s: number of records" % label, state.known_worlds.size(), 1 if returning else 0)
			_same(problems, "%s: records" % label, _records(state), before)
			if returning:
				_same(problems, "%s: destroyed_turn" % label, state.known_worlds[0].destroyed_turn, 0)
	return _report(problems)


# --- The choice after a miss (R11, R12) ---

# weapons.md T86
func test_wait_it_out_records_a_civilization() -> String:
	var problems := []
	var first := {"randf": [0.0, 0.55]}
	var not_first := {"randf": [0.55, 1.0]}
	var second := {"randf": [0.0, 0.35]}
	var not_second := {"randf": [0.35, 1.0]}
	for case in [
		# label, signal, the rolls, threats added, line after the first, recorded
		["hostile", _threat(), [first], 1, [MATRIX], true],
		["hostile", _threat(), [not_first, second], 1, [MOMENTUM], true],
		["hostile", _threat(), [not_first, not_second], 0, [], true],
		["harmless", _harmless(), [second], 1, [MOMENTUM], true],
		["harmless", _harmless(), [not_second], 0, [], true],
		["natural", _natural(), [], 0, [], false],
		["Hunter, a civilization", _hunter(), [first], 1, [MATRIX], false],
		["Hunter, a civilization", _hunter(), [not_first, second], 1, [MOMENTUM], false],
		["Hunter, a civilization", _hunter(), [not_first, not_second], 0, [], false],
		["Hunter, none", _hunter_without_civilization(), [first], 1, [MATRIX], false],
		["Hunter, none", _hunter_without_civilization(), [not_first], 0, [], false],
		["anomaly", _anomaly(), [], 0, [], false],
	]:
		var label := "%s, %s" % [case[0], case[2]]
		var state := _with_choice(_state(case[1]))
		var rng := _giving(problems, case[2])
		_same(problems, "%s: outcome" % label, Strikes.choose_after_failure(state, WAIT, rng), &"NEXT_TURN")
		_same(problems, "%s: rng.state" % label, rng.state, _state_after(problems, case[2]))
		_fields(problems, label, state, {
			"threats_remaining": 10 + case[3], "detection": 22.0, "failure_choice_pending": false,
		})
		_same(problems, "%s: lines" % label, _lines(state), [HOLD_FIRE] + case[4])
		if case[5]:
			_check_new_record(problems, label, state)
		else:
			_same(problems, "%s: list" % label, state.known_worlds, [])
	return _report(problems)


# weapons.md T87
func test_a_missed_emergency_collapse_records_a_civilization() -> String:
	var problems := []
	for case in [
		# label, signal, threats after, recorded
		["hostile", _threat(), 11, true],
		["harmless", _harmless(), 10, true],
		["natural", _natural(), 10, false],
		["Hunter, a civilization", _hunter(), 11, false],
		["Hunter, none", _hunter_without_civilization(), 11, false],
	]:
		var state := _with_choice(_state(_tough(case[1])))
		_same(problems, "%s: outcome" % case[0], Strikes.choose_after_failure(state, EMERGENCY,
				_giving(problems, [_damage(), _hit_roll(86, 100)])), &"NEXT_TURN")
		_fields(problems, case[0], state, {
			"threats_remaining": case[2], "detection": 35.0, "failure_choice_pending": false,
		})
		_same(problems, "%s: lines" % case[0], _lines(state), [AUTHORIZED,
				"Universe stability decreased by %d" % (100 - state.universe_stability), COLLAPSE_FAILED])
		if case[3]:
			_check_new_record(problems, case[0], state)
		else:
			_same(problems, "%s: list" % case[0], state.known_worlds, [])
	var hit := _with_choice(_state(_tough(_threat())))
	Strikes.choose_after_failure(hit, EMERGENCY, _giving(problems, [_damage(), _hit_roll(1, 85)]))
	_same(problems, "hit: confirmed strikes", hit.confirmed_strikes, 1)
	_same(problems, "hit: list", hit.known_worlds, [])
	return _report(problems)


# weapons.md T88
func test_the_world_is_recorded_when_the_choice_ends_the_game() -> String:
	var problems := []
	var cases := [["emergency collapse", _tough(_threat()), 80.0, EMERGENCY,
			_giving(problems, [_damage(), _hit_roll(86, 100)])]]
	for seed_value in range(1, 21):
		cases.append(["waiting, seed %d" % seed_value, _threat(), 90.0, WAIT, _rng(seed_value)])
	for case in cases:
		var state := _with_choice(_state(case[1]))
		state.threats_remaining = 5
		state.detection = case[2]
		_same(problems, "%s: outcome" % case[0],
				Strikes.choose_after_failure(state, case[3], case[4]), &"GAME_OVER")
		_fields(problems, case[0], state, {"game_over": true, "ending_title": "Detected", "turn": 12})
		_check_new_record(problems, case[0], state)
	return _report(problems)


# weapons.md T89
func test_a_listed_world_is_not_added_again() -> String:
	var problems := []
	var waited := _with_choice(_returned(&"DEVELOPING"))
	var before := _records(waited)
	var draws := [{"randf": [0.55, 1.0]}, {"randf": [0.0, 0.35]}]
	var rng := _giving(problems, draws)
	_same(problems, "waiting: outcome", Strikes.choose_after_failure(waited, WAIT, rng), &"NEXT_TURN")
	_same(problems, "waiting: rng.state", rng.state, _state_after(problems, draws))
	_fields(problems, "waiting", waited, {"detection": 22.0, "threats_remaining": 11})
	_same(problems, "waiting: lines", _lines(waited), [HOLD_FIRE, MOMENTUM])
	_same(problems, "waiting: number of records", waited.known_worlds.size(), 1)
	_same(problems, "waiting: records", _records(waited), before)

	var missed := _with_choice(_returned(&"ADVANCED", _threat(false, [TECHNOLOGICALLY_ADVANCED])))
	before = _records(missed)
	_same(problems, "collapse: outcome", Strikes.choose_after_failure(missed, EMERGENCY,
			_giving(problems, [_damage(10, 10), _hit_roll(86, 100)])), &"NEXT_TURN")
	_fields(problems, "collapse", missed, {
		"resources": 350.0, "universe_stability": 90, "detection": 35.0, "threats_remaining": 11,
	})
	_same(problems, "collapse: number of records", missed.known_worlds.size(), 1)
	_same(problems, "collapse: records", _records(missed), before)
	return _report(problems)


# weapons.md T90
# SPEC GAP: T90 wants the cost and the effectiveness on one line, with "(includes +35%
# emergency bonus)". The screen has two lines and no notes in brackets (main_screen.md,
# "Differences from the prototype", 2), so the text is checked as main_screen.md has it, and
# the 35 by its value.
func test_the_emergency_collapse_at_the_higher_cost() -> String:
	var problems := []
	_same(problems, "bonus", Balance.DESPERATION_COLLAPSE_BONUS, 35)
	for case in [[&"DEVELOPING", 500.0, "500"], [&"EMERGING", 400.0, "400"]]:
		var text := "Cost: %s res\nEffectiveness: 100%%" % case[2]
		var rich := _with_choice(_returned(case[0]))
		rich.resources = case[1]
		_same(problems, "%s: shown" % case[0], _shown(rich, "EmergencyCollapse"), [text, true])
		for seed_value in range(1, 21):
			var state := _with_choice(_returned(case[0]))
			state.resources = case[1]
			_same(problems, "%s: outcome" % case[0],
					Strikes.choose_after_failure(state, EMERGENCY, _rng(seed_value)), &"NEXT_TURN")
			_same(problems, "%s: salvage was paid" % case[0], _salvage(state) >= 45, true)
			_same(problems, "%s: left before the salvage" % case[0], state.resources - _salvage(state), 0.0)

		var poor := _with_choice(_returned(case[0]))
		poor.resources = case[1] - 0.01
		_same(problems, "%s, poor: shown" % case[0], _shown(poor, "EmergencyCollapse"), [text, false])
		var before := _all_but(poor, ["log_entries"])
		var rng := _rng(1)
		var rolls := rng.state
		_same(problems, "%s, poor: outcome" % case[0],
				Strikes.choose_after_failure(poor, EMERGENCY, rng), &"CHOICE_PENDING")
		_same(problems, "%s, poor: lines" % case[0], _lines(poor), [INSUFFICIENT])
		_same(problems, "%s, poor: still pending" % case[0], poor.failure_choice_pending, true)
		_same(problems, "%s, poor: rng.state" % case[0], rng.state, rolls)
		# Holds the record.
		_same(problems, "%s, poor: state" % case[0], _all_but(poor, ["log_entries"]), before)
	return _report(problems)


# weapons.md T91
func test_worked_run_e() -> String:
	var problems := []
	var state := _returned(&"ADVANCED")
	_same(problems, "strike: outcome",
			Strikes.strike(state, RELATIVISTIC, _giving(problems, [_hit_roll(61, 61)])), &"CHOICE_PENDING")
	_fields(problems, "strike", state, {
		"resources": 750.0, "detection": 30.0, "failure_choice_pending": true, "threats_remaining": 10,
		"universe_stability": 100, "confirmed_strikes": 0,
	})
	_same(problems, "strike: destroyed_turn", state.known_worlds[0].destroyed_turn, 0)
	_same(problems, "strike: lines", _lines(state), [FAILURE, DECISION])
	_same(problems, "emergency effectiveness",
			WeaponMath.emergency_effectiveness(state, state.current_signal), 100)

	_same(problems, "collapse: outcome", Strikes.choose_after_failure(state, EMERGENCY, _giving(problems,
			[_damage(10, 10), _hit_roll(1, 100), {"randi": [45, 75], "in": [45, 45]}])), &"NEXT_TURN")
	_same(problems, "collapse: salvage", _salvage(state), 45)
	_fields(problems, "collapse", state, {
		"resources": 295.0, "detection": 60.0, "failure_choice_pending": false, "threats_remaining": 9,
		"universe_stability": 90, "confirmed_strikes": 1,
	})
	_same(problems, "collapse: destroyed_turn", state.known_worlds[0].destroyed_turn, 12)

	var emerging := _returned(&"EMERGING")
	_same(problems, "emerging: strike",
			WeaponMath.cost(emerging, RELATIVISTIC, emerging.current_signal), 80.0)
	_same(problems, "emerging: collapse",
			WeaponMath.cost(emerging, DIMENSIONAL, emerging.current_signal), 400.0)
	return _report(problems)


# weapons.md T92
func test_hits_and_refusals_add_no_world() -> String:
	var problems := []
	var hit := _state(_threat())
	_same(problems, "hit", Strikes.strike(hit, RELATIVISTIC,
			_giving(problems, [ANY_RANDF, _hit_roll(1, 90)])), &"NEXT_TURN")
	_same(problems, "hit: list", hit.known_worlds, [])

	var poor := _state(_threat())
	poor.resources = 79.99
	_same(problems, "poor", Strikes.strike(poor, RELATIVISTIC, _rng(1)), &"PLAYER_ACTS")
	_same(problems, "poor: list", poor.known_worlds, [])

	var poor_choice := _with_choice(_state(_threat()))
	poor_choice.resources = 399.99
	_same(problems, "poor choice", Strikes.choose_after_failure(poor_choice, EMERGENCY, _rng(1)),
			&"CHOICE_PENDING")
	_same(problems, "poor choice: list", poor_choice.known_worlds, [])

	for choice in [WAIT, EMERGENCY]:
		var none := _state(_threat())
		_same(problems, "%s, none pending" % choice,
				Strikes.choose_after_failure(none, choice, _rng(1)), &"PLAYER_ACTS")
		_same(problems, "%s, none pending: list" % choice, none.known_worlds, [])
	return _report(problems)


## A Hunter was missed on turn 12 and the emergency teleport has started turn 13, with this
## on the scope. For null it is a returning world, developing.
func _after_teleport(problems: Array, target: SignalData) -> GameState:
	var state := _state(_hunter())
	_same(problems, "miss of the Hunter", Strikes.strike(state, RELATIVISTIC,
			_giving(problems, [ANY_RANDF, _hit_roll(91, 100)])), &"CHOICE_PENDING")
	state.hunter_active = false
	state.hunter_signal = null
	state.hunter_turns_remaining = 0
	state.turn = 13
	state.resources = 850.0
	if target == null:
		return _returned(&"DEVELOPING", null, state)
	state.current_signal = target
	return state


# weapons.md T93
func test_a_choice_carried_over_by_the_teleport() -> String:
	var problems := []
	var harmless := _after_teleport(problems, _harmless())
	_same(problems, "harmless: list before", harmless.known_worlds, [])
	Strikes.choose_after_failure(harmless, WAIT, _rng(1))
	_check_new_record(problems, "harmless", harmless, 13)

	var natural := _after_teleport(problems, _natural())
	_same(problems, "natural", Strikes.choose_after_failure(natural, WAIT, _rng(1)), &"NEXT_TURN")
	_same(problems, "natural: list", natural.known_worlds, [])

	var waited := _after_teleport(problems, null)
	var before := _records(waited)
	_same(problems, "waiting", Strikes.choose_after_failure(waited, WAIT, _rng(1)), &"NEXT_TURN")
	_same(problems, "waiting: number of records", waited.known_worlds.size(), 1)
	_same(problems, "waiting: records", _records(waited), before)

	var hit := _after_teleport(problems, null)
	before = _records(hit)
	before[0]["destroyed_turn"] = 13
	_same(problems, "hit", Strikes.choose_after_failure(hit, EMERGENCY,
			_giving(problems, [_damage(), ANY_RANDF, _hit_roll(1, 100)])), &"NEXT_TURN")
	_same(problems, "hit: records", _records(hit), before)
	_same(problems, "hit: paid", 850.0 + _salvage(hit) - hit.resources, 500.0)
	return _report(problems)
