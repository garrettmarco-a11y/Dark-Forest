extends "res://tests/test_known_worlds_support.gd"
## What the player's actions do to a returning world: K35 to K47 of
## hub/specs/known_worlds.md. No turn follows an action unless a test says so.

const QUIET_STRIKE := {"randf": [0.3, 1.0]}  # The detection roll of a strike fails.
const UNCATALOGUED := "Uncatalogued — not in mission archive"
const NEUTRALIZED := "Strike confirmed technosignature. Relativistic strike neutralized a hostile civilization."
const INSUFFICIENT := "Insufficient resources for emergency dimensional collapse."

## R9: strike, distance, usual, x 1.25, usual with Logistics, x 1.25 with Logistics.
const COSTS := [
	[RELATIVISTIC, 1, 40.8, 51.0, 33.456, 41.82],
	[RELATIVISTIC, 50, 80.0, 100.0, 65.6, 82.0],
	[RELATIVISTIC, 100, 120.0, 150.0, 98.4, 123.0],
	[DIMENSIONAL, 1, 204.0, 255.0, 167.28, 209.1],
	[DIMENSIONAL, 50, 400.0, 500.0, 328.0, 410.0],
	[DIMENSIONAL, 100, 600.0, 750.0, 492.0, 615.0],
]


## An emergency collapse on it has 85%.
func _tough_threat() -> SignalData:
	return _threat(true, [TECHNOLOGICALLY_ADVANCED])


func _returned_pending(stage: StringName, target: SignalData = null) -> GameState:
	var state := _returned(stage, target)
	state.failure_choice_pending = true
	state.failed_weapon = RELATIVISTIC
	return state


func _emergency(state: GameState, hit: bool) -> StringName:
	return Strikes.choose_after_failure(state, EMERGENCY,
			Helpers.rng_for([ANY_DAMAGE, _hit_roll(1, 85) if hit else _hit_roll(86, 100)]))


# K35
func test_reading_and_sparing_draw_nothing() -> String:
	var problems := []
	for stage in STAGES:
		var state := _returned(stage)
		var rng := _rng(1)
		var before := rng.state
		# These are given no generator, so what they could reach is the global one.
		seed(5)
		var expected := randi()
		seed(5)
		KnownWorlds.readout_values(state)
		KnownWorlds.panel_entries(state)
		for weapon in Ids.WEAPONS:
			WeaponMath.cost(state, weapon, state.current_signal)
		_same(problems, "%s: outcome" % stage, Archive.take_no_action(state, rng), &"NEXT_TURN")
		_same(problems, "%s: rng.state" % stage, rng.state, before)
		_same(problems, "%s: the global generator" % stage, randi(), expected)
	return _report(problems)


# --- The cost (R9) ---

# K36
func test_cost_of_every_cell() -> String:
	var problems := []
	for row in COSTS:
		for logistics in [false, true]:
			for stage in STAGES:
				var target := _tough_threat()
				target.distance = row[1]
				var state := _returned_pending(stage, target)
				if logistics:
					state.owned_upgrades = {[row[0], &"LOGISTICS"]: true}
				var expected: float = row[2 + (0 if stage == &"EMERGING" else 1) + (2 if logistics else 0)]
				var label := "%s at %d, %s, Logistics %s" % [row[0], row[1], stage, logistics]
				_same(problems, label, WeaponMath.cost(state, row[0], state.current_signal), expected)
				if row[0] == DIMENSIONAL:
					_emergency(state, false)
					_same(problems, "%s: paid" % label, state.resources, 850.0 - expected)
	for stage in STAGES:
		var state := _returned(stage)
		_same(problems, "probe, %s" % stage,
				WeaponMath.cost(state, &"STEALTH_PROBE", state.current_signal), 60.0)
		_same(problems, "spy, %s" % stage,
				WeaponMath.cost(state, &"QUANTUM_SPY", state.current_signal), 102.0)
		# On the same list, but not the returning world.
		for target in [_threat(), _hunter()]:
			_same(problems, "new strike", WeaponMath.cost(state, RELATIVISTIC, target), 80.0)
			_same(problems, "new collapse", WeaponMath.cost(state, DIMENSIONAL, target), 400.0)
	return _report(problems)


# K37
func test_the_cost_is_compared_and_paid() -> String:
	var problems := []
	for seed_value in range(1, 21):
		var state := _returned(&"DEVELOPING")
		state.resources = 100.0
		var outcome := Strikes.strike(state, RELATIVISTIC, _rng(seed_value))
		_same(problems, "strike accepted", outcome in [&"NEXT_TURN", &"CHOICE_PENDING"], true)
		_same(problems, "strike paid", state.resources, float(_salvage(state)))
	var poor := _returned(&"DEVELOPING")
	poor.resources = 99.99
	_same(problems, "poor strike", Strikes.strike(poor, RELATIVISTIC, _rng(1)), &"PLAYER_ACTS")
	_same(problems, "poor strike: lines", _lines(poor), ["Not enough resources for Relativistic strike."])
	_same(problems, "poor strike: resources", poor.resources == 99.99, true)

	for seed_value in range(1, 21):
		var pending := _returned_pending(&"DEVELOPING")
		pending.resources = 500.0
		_same(problems, "collapse", Strikes.choose_after_failure(pending, EMERGENCY, _rng(seed_value)),
				&"NEXT_TURN")
		_same(problems, "collapse paid", pending.resources, float(_salvage(pending)))
	var poor_pending := _returned_pending(&"DEVELOPING")
	poor_pending.resources = 499.99
	_same(problems, "poor collapse", Strikes.choose_after_failure(poor_pending, EMERGENCY, _rng(1)),
			&"CHOICE_PENDING")
	_same(problems, "poor collapse: lines", _lines(poor_pending), [INSUFFICIENT])
	_same(problems, "poor collapse: pending", poor_pending.failure_choice_pending, true)
	_same(problems, "poor collapse: resources", poor_pending.resources == 499.99, true)
	return _report(problems)


# --- Strikes (R10) ---

func _strike(state: GameState, draws: Array) -> GameState:
	state.detection = 10.0
	Strikes.strike(state, RELATIVISTIC, Helpers.rng_for(draws))
	return state


# K38
func test_a_hit_destroys_a_developing_world() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING")
	state.detection = 10.0
	var rng := Helpers.rng_for([QUIET_STRIKE, _hit_roll(1, 90)])
	var by_hand := _rng(rng.seed)
	_same(problems, "outcome", Strikes.strike(state, RELATIVISTIC, rng), &"NEXT_TURN")
	by_hand.randf()
	by_hand.randi_range(1, 100)
	var salvage := by_hand.randi_range(28, 50)
	_same(problems, "rng.state", rng.state, by_hand.state)
	_same(problems, "destroyed_turn", state.known_worlds[0].destroyed_turn, 12)
	_fields(problems, "state", state, {
		"confirmed_strikes": 1, "threats_remaining": 9, "detection": 10.0, "resources": 750.0 + salvage,
	})
	_same(problems, "lines", _lines(state), [
		"Salvage from confirmed civilization: +%d resources." % salvage, NEUTRALIZED])
	return _report(problems)


# K39
func test_an_advanced_world_is_hard_to_hit() -> String:
	var problems := []
	var hit := _returned(&"ADVANCED")
	_same(problems, "effectiveness", WeaponMath.effectiveness(hit, RELATIVISTIC, hit.current_signal), 60)
	hit.detection = 10.0
	var rng := Helpers.rng_for([_hit_roll(60, 60)])
	var by_hand := _rng(rng.seed)
	Strikes.strike(hit, RELATIVISTIC, rng)
	by_hand.randi_range(1, 100)
	by_hand.randi_range(28, 50)
	_same(problems, "hit: rng.state", rng.state, by_hand.state)
	_same(problems, "hit: detection", hit.detection, 40.0)
	_same(problems, "hit: destroyed_turn", hit.known_worlds[0].destroyed_turn, 12)
	var miss := _strike(_returned(&"ADVANCED"), [_hit_roll(61, 61)])
	_fields(problems, "miss", miss, {"detection": 30.0, "failure_choice_pending": true})
	_same(problems, "miss: destroyed_turn", miss.known_worlds[0].destroyed_turn, 0)
	return _report(problems)


# K40
func test_an_emergency_collapse_on_an_advanced_world() -> String:
	var problems := []
	var hit := _returned_pending(&"ADVANCED", _tough_threat())
	_emergency(hit, true)
	_same(problems, "hit: resources", hit.resources, 350.0 + _salvage(hit))
	_same(problems, "hit: destroyed_turn", hit.known_worlds[0].destroyed_turn, 12)
	_same(problems, "hit: threats", hit.threats_remaining, 9)
	var miss := _returned_pending(&"ADVANCED", _tough_threat())
	_emergency(miss, false)
	_same(problems, "miss: resources", miss.resources, 350.0)
	_same(problems, "miss: threats", miss.threats_remaining, 11)
	_same(problems, "miss: worlds", miss.known_worlds.size(), 1)
	_same(problems, "miss: destroyed_turn", miss.known_worlds[0].destroyed_turn, 0)
	return _report(problems)


# K41
func test_a_destroyed_world_never_comes_back() -> String:
	var problems := []
	var collapsed := _returned_pending(&"ADVANCED", _tough_threat())
	_emergency(collapsed, true)
	var states := {
		"K38": _strike(_returned(&"DEVELOPING"), [QUIET_STRIKE, _hit_roll(1, 90)]),
		"K39": _strike(_returned(&"ADVANCED"), [_hit_roll(60, 60)]),
		"K40": collapsed,
	}
	for label in states:
		var state: GameState = states[label]
		var before := _records(state)
		_same(problems, "%s: destroyed_turn" % label, before[0]["destroyed_turn"], 12)
		var rng := _rng(1)
		for i in 100:
			state.detection = 0.0
			state.threats_remaining = 10
			Turn.start(state, rng)
			_same(problems, "%s: known_world" % label, state.current_signal.known_world, 0)
		_same(problems, "%s: turn" % label, state.turn, 112)
		_same(problems, "%s: record" % label, _records(state), before)
		_same(problems, "%s: lines" % label, _world_lines(state), [])
	return _report(problems)


# K42
func test_a_miss_and_then_waiting() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING")
	var before := _records(state)
	_strike(state, [PLAIN, _hit_roll(91, 100)])
	_same(problems, "pending", state.failure_choice_pending, true)
	Strikes.choose_after_failure(state, WAIT, Helpers.rng_for([{"randf": [0.55, 1.0]}, {"randf": [0.0, 0.35]}]))
	_fields(problems, "state", state, {"detection": 42.0, "threats_remaining": 11})
	_same(problems, "records", _records(state), before)
	return _report(problems)


# --- Taking no action (R11) ---

# K43
func test_sparing_a_returning_world_never_adds_a_threat() -> String:
	var problems := []
	for stage in STAGES:
		for catalogued in [false, true]:
			var label := "%s, catalogued %s" % [stage, catalogued]
			var state := _returned(stage)
			if catalogued:
				Archive.catalogue(state, state.current_signal)
			var before := _records(state)
			var rng := Helpers.rng_for(ESCALATE)
			var rolls := rng.state
			_same(problems, "%s: outcome" % label, Archive.take_no_action(state, rng), &"NEXT_TURN")
			_same(problems, "%s: threats" % label, state.threats_remaining, 10)
			_same(problems, "%s: lines" % label, _lines(state), [NO_ACTION])
			_same(problems, "%s: in the archive" % label,
					Archive.is_catalogued(state, state.current_signal), true)
			_same(problems, "%s: rng.state" % label, rng.state, rolls)
			_same(problems, "%s: records" % label, _records(state), before)

			var new_signal := _returned(stage)
			new_signal.current_signal.known_world = 0
			if catalogued:
				Archive.catalogue(new_signal, new_signal.current_signal)
			Archive.take_no_action(new_signal, Helpers.rng_for(ESCALATE))
			_same(problems, "%s: threats for a new signal" % label, new_signal.threats_remaining, 11)
	return _report(problems)


# --- Reconnaissance, the analyzer and carried-over choices (R12) ---

# K44
func test_reconnaissance_of_an_advanced_world() -> String:
	var problems := []
	for case in [[30, &"SUCCEEDED"], [31, &"FAILED"]]:
		var state := _returned(&"ADVANCED")
		Reconnaissance.use(state, &"STEALTH_PROBE", Helpers.rng_for([_hit_roll(case[0], case[0])]))
		_same(problems, "probe with %d" % case[0], state.recon_states[&"STEALTH_PROBE"], case[1])
	var spied := _returned(&"ADVANCED")
	spied.detection = 10.0
	Reconnaissance.use(spied, &"QUANTUM_SPY", Helpers.rng_for([_hit_roll(50, 50)]))
	_same(problems, "suppressed", Reconnaissance.is_suppressed(spied, spied.current_signal), true)
	var before := spied.resources
	_strike(spied, [_hit_roll(60, 60)])
	_same(problems, "destroyed_turn", spied.known_worlds[0].destroyed_turn, 12)
	_same(problems, "resources", spied.resources, before - 100.0 + _salvage(spied))
	_same(problems, "detection", spied.detection, 10.0)
	return _report(problems)


# K45. The next turn starts.
func test_a_new_visit_starts_without_intel() -> String:
	var problems := []
	var state := _returned(&"EMERGING")
	Reconnaissance.use(state, &"QUANTUM_SPY", Helpers.rng_for([_hit_roll(1, 1)]))
	Analyzer.submit_answer(state, &"COMPLEX")
	_same(problems, "verified before", state.analyzer_verified, true)
	_same(problems, "suppressed before", Reconnaissance.is_suppressed(state, state.current_signal), true)
	var outcome := Archive.take_no_action(state, _rng(1))
	Turn.after_action(state, outcome, Helpers.rng_for([GROW, PLAIN, BACK]))
	_fields(problems, "turn 13", state, {
		"turn": 13, "analyzer_attempts_left": 2, "analyzer_verified": false,
		"recon_states": {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"},
	})
	var target: SignalData = state.current_signal
	_same(problems, "known_world", target.known_world, 1)
	_same(problems, "stage", state.known_worlds[0].stage, &"DEVELOPING")
	_same(problems, "suppressed", Reconnaissance.is_suppressed(state, target), false)
	_same(problems, "modulation", Signals.readout(target, true, state.current_estimate,
			state.analyzer_verified)["modulation_family"], "unresolved")
	_same(problems, "probe", Reconnaissance.use_refusal(state, &"STEALTH_PROBE"), &"")
	Reconnaissance.use(state, &"STEALTH_PROBE", Helpers.rng_for([_hit_roll(1, 1)]))
	_same(problems, "probe state", state.recon_states[&"STEALTH_PROBE"], &"SUCCEEDED")
	Analyzer.submit_answer(state, &"COMPLEX")
	_same(problems, "verified again", state.analyzer_verified, true)
	return _report(problems)


## A choice carried over to turn 13, now about this. For null it is a returning world.
func _carried_over(target: SignalData) -> GameState:
	var state := _returned_pending(&"DEVELOPING") if target == null else _pending(target)
	state.turn = 13
	return state


# K46
func test_a_carried_over_choice() -> String:
	var problems := []
	for case in [
		["T", _threat(), [13]], ["N", _natural(), []], ["Hunter", _hunter(), []],
		["anomaly", _anomaly(), []], ["returning world", null, [5]],
	]:
		var state := _carried_over(case[1])
		Strikes.choose_after_failure(state, WAIT, _rng(1))
		_same(problems, "%s: first turns" % case[0], state.known_worlds.map(
				func(world: KnownWorld) -> int: return world.first_turn), case[2])
	var hit := _carried_over(_threat())
	_same(problems, "hit on T", _emergency(hit, true), &"NEXT_TURN")
	_same(problems, "hit on T: resources", hit.resources, 450.0 + _salvage(hit))
	_same(problems, "hit on T: list", hit.known_worlds, [])
	hit = _carried_over(null)
	_same(problems, "hit on the world", _emergency(hit, true), &"NEXT_TURN")
	_same(problems, "hit on the world: resources", hit.resources, 350.0 + _salvage(hit))
	_same(problems, "hit on the world: destroyed_turn", hit.known_worlds[0].destroyed_turn, 13)
	return _report(problems)


# K47. The next turn starts, to bring the world back.
func test_a_returning_world_that_is_not_catalogued() -> String:
	var problems := []
	var state := _carried_over(_threat())
	Strikes.choose_after_failure(state, WAIT, _rng(1))
	Turn.start(state, Helpers.rng_for([GROW, PLAIN, BACK]))
	var target: SignalData = state.current_signal
	var readout := Signals.readout(target, Archive.is_catalogued(state, target),
			state.current_estimate, state.analyzer_verified)
	_same(problems, "archive status", readout["archive_status"], UNCATALOGUED)
	_same(problems, "designation", KnownWorlds.readout_values(state).get("designation"), "KW-01")
	var threats := state.threats_remaining
	Archive.take_no_action(state, Helpers.rng_for(ESCALATE))
	_same(problems, "threats", state.threats_remaining, threats)
	_same(problems, "catalogued", Archive.is_catalogued(state, target), true)
	return _report(problems)
