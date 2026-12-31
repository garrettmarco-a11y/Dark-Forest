extends "res://tests/test_known_worlds_support.gd"
## A strike on a harmless civilization that is seen: T118 to T129 of hub/specs/weapons.md.
## Expected numbers and texts are literals copied from the spec.

const SectorTests := preload("res://tests/test_sector_traces.gd")

const ATTACKS := SectorTests.ATTACKS
const SPY := SectorTests.SPY
const QUIET := SectorTests.QUIET
const LIMITED_VALUE := SectorTests.LIMITED_VALUE
const NOT_SEEN := SectorTests.NOT_SEEN
const WAS_SEEN := {"randf": [0.0, 0.5]}
const SEEN_LINE := "The strike was seen by unknown observers — strategic risk has increased."
const AUTHORIZED := "EMERGENCY AUTHORIZATION — dimensional collapse initiated."
const SALVAGE_LINE := "Salvage from confirmed civilization: +%d resources."

## Its helpers make the signals, the start and the draws of these tests.
var _sectors := SectorTests.new()


# --- Helpers ---

## H-a: S-a as harmless.
func _target(powerful := false, traits := []) -> SignalData:
	return _sectors._named("S-a", {"is_threat": false, "is_powerful": powerful}, traits)


## The salvage of T118: 30 for the Relativistic Strike, 45 for the others.
func _salvage_of(attack: StringName) -> int:
	return 30 if attack == RELATIVISTIC else 45


## Makes the attack with a seed that gives these draws, and checks what it returns and that
## it made exactly these draws. Returns the facts.
func _attack(problems: Array, label: String, state: GameState, attack: StringName,
		draws: Array, outcome := &"NEXT_TURN") -> TurnFacts:
	var facts := TurnFacts.new()
	var rng: RandomNumberGenerator = _sectors._giving(problems, draws)
	var by_hand := _rng(rng.seed)
	for draw: Dictionary in draws:
		if draw.has("randf"):
			by_hand.randf()
		else:
			by_hand.randi_range(draw["randi"][0], draw["randi"][1])
	_same(problems, "%s: outcome" % label, _sectors._attack(state, attack, rng, facts), outcome)
	_same(problems, "%s: rng.state" % label, rng.state, by_hand.state)
	return facts


## The draws of a hit: those up to the hit roll, the salvage if there is one, and those given.
func _hit_draws(state: GameState, attack: StringName, salvage := 0, further := []) -> Array:
	var draws: Array = _sectors._draws(state, attack, QUIET, _hit_roll(1, 40))
	if salvage > 0:
		draws.append(_sectors._salvage_roll(attack, salvage, salvage))
	return draws + further


## A hit on the harmless civilization on the scope.
func _hit(problems: Array, label: String, state: GameState, attack: StringName,
		was_seen: bool) -> TurnFacts:
	return _attack(problems, label, state, attack, _hit_draws(state, attack, _salvage_of(attack),
			[WAS_SEEN if was_seen else NOT_SEEN]))


## The threats, internal stability, and whether the seen line was logged.
func _check(problems: Array, label: String, state: GameState, threats: int) -> void:
	_same(problems, "%s: threats" % label, state.threats_remaining, threats)
	_same(problems, "%s: internal stability" % label, state.internal_stability, 80)
	_same(problems, "%s: seen lines" % label, _lines(state).count(SEEN_LINE),
			1 if threats == 11 else 0)


# --- What makes the roll ---

# T118, T119
func test_t118_t119_seen_and_not_seen() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for powerful in [false, true]:
			for was_seen in [true, false]:
				var label := "%s, powerful %s, seen %s" % [attack, powerful, was_seen]
				var state: GameState = _sectors._start(_target(powerful))
				var facts := _hit(problems, label, state, attack, was_seen)
				_check(problems, label, state, 11 if was_seen else 10)
				_fields(problems, label, state, {
					"confirmed_strikes": 1, "detection": 40.0 if powerful else 10.0,
					"resources": 4950.0 if attack == RELATIVISTIC else 4645.0,
					"sector_traces": _sectors._traces(["S12"]),
				})
				_same(problems, "%s: struck worlds" % label, state.struck_worlds.size(), 1)
				_same(problems, "%s: result" % label, facts.result, &"HIT_HARMLESS")
				_same(problems, "%s: last lines" % label, _lines(state).slice(-2),
						[LIMITED_VALUE, SEEN_LINE] if was_seen
						else [SALVAGE_LINE % _salvage_of(attack), LIMITED_VALUE])
	return _report(problems)


# T120
func test_t120_no_roll_for_anything_else_that_is_hit() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		var states := {
			"a threat": _sectors._start(_sectors._named("S-a")),
			"a returning world": _returned(
					&"DEVELOPING", _sectors._named("S-a"), _sectors._start(null)),
			"a natural source": _sectors._start(_sectors._named("S-g")),
			"a Hunter, a civilization": _sectors._start(
					_sectors._named("S-a", {"is_hunter": true})),
			"a Hunter": _sectors._start(
					_sectors._named("S-a", {"is_hunter": true, "is_civilization": false})),
		}
		var threats := [9, 9, 10, 10, 10]
		for i in threats.size():
			var target_name: String = states.keys()[i]
			var state: GameState = states[target_name]
			var label := "%s, %s" % [attack, target_name]
			_attack(problems, label, state, attack,
					_hit_draws(state, attack, _salvage_of(attack) if i < 2 else 0))
			_check(problems, label, state, threats[i])
	return _report(problems)


# T121. _draws leaves out the detection roll of a suppressed target.
func test_t121_a_suppressed_strike_is_not_seen() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for powerful in [false, true]:
			var label := "%s, powerful %s" % [attack, powerful]
			var state: GameState = _sectors._suppress(_sectors._start(_target(powerful)))
			_attack(problems, label, state, attack, _hit_draws(state, attack, _salvage_of(attack)))
			_check(problems, label, state, 10)
			_fields(problems, label, state, {"detection": 10.0, "sector_traces": []})
			_same(problems, "%s: last line" % label, _lines(state).back(), LIMITED_VALUE)
	return _report(problems)


# T122
func test_t122_what_is_not_suppressed_can_be_seen() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for case in [[&"FAILED", []], [&"SUCCEEDED", [&"HIVE_MIND"]]]:
			var label := "%s, %s" % [attack, case]
			var state: GameState = _sectors._start(_target(false, case[1]))
			state.recon_states[SPY] = case[0]
			_hit(problems, label, state, attack, true)
			_check(problems, label, state, 11)
	return _report(problems)


# T123
func test_t123_a_miss_is_not_seen() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		var is_emergency := attack == EMERGENCY
		var state: GameState = _sectors._start(_target(true, [TECHNOLOGICALLY_ADVANCED]))
		_attack(problems, attack, state, attack, _sectors._draws(
				state, attack, QUIET, _hit_roll(86 if is_emergency else 51, 100)),
				&"NEXT_TURN" if is_emergency else &"CHOICE_PENDING")
		_check(problems, attack, state, 10)

		var poor: GameState = _sectors._start(_target(), [], {"resources": 10.0})
		_attack(problems, "%s refused" % attack, poor, attack, [],
				&"CHOICE_PENDING" if is_emergency else &"PLAYER_ACTS")
		_check(problems, "%s refused" % attack, poor, 10)
	return _report(problems)


# --- The log, the share and the number ---

# T124, edge case 36
func test_t124_the_order_of_the_lines() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		for was_seen in [true, false]:
			var label := "%s, seen %s" % [attack, was_seen]
			var state: GameState = _sectors._start(_target(), ["S10", "S11"])
			_hit(problems, label, state, attack, was_seen)
			var expected := []
			if attack == EMERGENCY:
				expected.append(AUTHORIZED)
			if attack != RELATIVISTIC:
				# Without an upgrade the whole damage is taken.
				expected.append("Universe stability decreased by %d" % (100 - state.universe_stability))
			expected.append_array([SALVAGE_LINE % _salvage_of(attack), LIMITED_VALUE])
			if was_seen:
				expected.append(SEEN_LINE)
			expected.append("Strike traced: sector S was still warm. Detection +20.")
			_same(problems, "%s: lines" % label, _lines(state), expected)
	return _report(problems)


# T125
func test_t125_the_share_of_strikes_that_are_seen() -> String:
	var problems := []
	for attack: StringName in ATTACKS:
		var state: GameState = _sectors._start(_target(false, [&"FRAGILE"]))
		var rng := _rng(125)
		var added := 0
		for i in 20000:
			state.resources = 5000.0
			state.threats_remaining = 10
			state.detection = 0.0
			state.log_entries.clear()
			state.sector_traces.clear()
			state.struck_worlds.clear()
			if _sectors._attack(state, attack, rng, TurnFacts.new()) != &"NEXT_TURN":
				return "%s number %d did not hit" % [attack, i]
			added += state.threats_remaining - 10
		_same(problems, "%s: %d of 20000 were seen, about half" % [attack, added],
				Helpers.share_ok(added, 20000, 0.5), true)
	return _report(problems)


# T126
func test_t126_the_chance_is_a_half_and_the_loss_is_gone() -> String:
	var problems := []
	var constants: Dictionary = load("res://scripts/sim/balance.gd").get_script_constant_map()
	_same(problems, "the chance", constants.get("STRIKE_HARMLESS_THREAT_CHANCE"), 0.5)
	_same(problems, "the loss is defined", constants.has("STRIKE_HARMLESS_STABILITY_LOSS"), false)
	return _report(problems)


# --- What follows ---

# T127, edge case 35
func test_t127_counted_before_the_endings_are_checked() -> String:
	var problems := []
	# Threats before, seen, threats after, the ending. Play cannot bring about the 0.
	for case in [[1, true, 2, &""], [1, false, 1, &""], [0, true, 1, &""],
			[0, false, 0, &"MISSION_COMPLETE"]]:
		for seed_value in range(1, 21):
			var label := "%s, seed %d" % [case, seed_value]
			var state: GameState = _sectors._start(_target(), [], {"threats_remaining": case[0]})
			_hit(problems, label, state, RELATIVISTIC, case[1])
			_same(problems, "%s: threats and over" % label,
					[state.threats_remaining, state.game_over], [case[2], false])
			Turn.start(state, _rng(seed_value))
			_same(problems, "%s: ending" % label, state.ending, case[3])
	return _report(problems)


# T128, edge case 16
func test_t128_a_choice_carried_over_by_a_teleport() -> String:
	var problems := []
	for was_seen in [true, false]:
		var label := "seen %s" % was_seen
		var state: GameState = _sectors._start(_sectors._named("NW-a", {"is_hunter": true}))
		_attack(problems, "miss", state, RELATIVISTIC,
				_sectors._draws(state, RELATIVISTIC, QUIET, _hit_roll(91, 100)), &"CHOICE_PENDING")
		# As the teleport leaves it.
		state.hunter_active = false
		state.hunter_signal = null
		state.hunter_turns_remaining = 0
		state.turn = 13
		state.detection = 10.0
		state.current_signal = _target()
		_same(problems, "still pending", state.failure_choice_pending, true)
		_hit(problems, label, state, EMERGENCY, was_seen)
		_check(problems, label, state, 11 if was_seen else 10)
	return _report(problems)


# T129
func test_t129_worked_run_g() -> String:
	var problems := []
	const TRACED := "Strike traced: sector S was still warm. Detection +20."
	var before_the_last: Array = [SectorTests.RAISES, _hit_roll(40, 40),
			_sectors._salvage_roll(RELATIVISTIC, 30, 30)]
	for was_seen in [true, false]:
		var label := "seen %s" % was_seen
		var state: GameState = _sectors._start(_target(), ["S10", "S11"], {"resources": 850.0})
		_attack(problems, label, state, RELATIVISTIC,
				before_the_last + [WAS_SEEN if was_seen else NOT_SEEN])
		_check(problems, label, state, 11 if was_seen else 10)
		_fields(problems, label, state, {
			"confirmed_strikes": 1, "resources": 800.0, "detection": 40.0,
			"sector_traces": _sectors._traces(["S10", "S11", "S12"]),
		})
		_same(problems, "%s: lines" % label, _lines(state), [SALVAGE_LINE % 30, LIMITED_VALUE]
				+ ([SEEN_LINE] if was_seen else []) + [TRACED])

	var spied: GameState = _sectors._start(_target(), ["S10", "S11"], {"resources": 850.0})
	Reconnaissance.use(spied, SPY, _sectors._giving(problems, [_hit_roll(1, 10)]))
	_fields(problems, "after the spy", spied, {"resources": 748.0, "detection": 10.0})
	var lines_before := _lines(spied).size()
	_attack(problems, "suppressed", spied, RELATIVISTIC, before_the_last.slice(1))
	_check(problems, "suppressed", spied, 10)
	_fields(problems, "suppressed", spied, {
		"confirmed_strikes": 1, "resources": 698.0, "detection": 10.0,
		"sector_traces": _sectors._traces(["S10", "S11"]),
	})
	_same(problems, "suppressed: lines", _lines(spied).slice(lines_before),
			[SALVAGE_LINE % 30, LIMITED_VALUE])
	return _report(problems)
