extends "res://tests/test_known_worlds_support.gd"
## The worlds struck on first contact: T94 to T96 of hub/specs/weapons.md and T95 of
## hub/specs/turn_and_endings.md, which are not the same T95. No next turn follows an
## action. That no rule reads the list is tested in test_known_worlds_distance.gd.

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const ATTACKS := [RELATIVISTIC, DIMENSIONAL, EMERGENCY]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

const ANOMALY_CHOICES := {
	&"GHOST_SIGNAL": [&"INVESTIGATE", &"IGNORE"],
	&"SPY_PROBE": [&"ATTACK", &"IGNORE", &"CONTACT"],
	&"TOMB_WORLD": [&"DESTROY", &"IGNORE", &"INVESTIGATE"],
}

const QUIET := {"randf": [0.3, 1.0]}  # The detection roll of a strike that adds nothing.
const ANY_RANDF := {"randf": [0.0, 1.1]}
## How many seeds stand for "any seed".
const ANY_SEEDS := 20


## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed gives %s" % [draws])
		return _rng(1)
	return rng


## Strikes with the weapon, or makes the emergency collapse with a choice pending.
func _attack(state: GameState, attack: StringName, rng: RandomNumberGenerator) -> StringName:
	if attack == EMERGENCY:
		state.failure_choice_pending = true
		state.failed_weapon = RELATIVISTIC
		return Strikes.choose_after_failure(state, EMERGENCY, rng)
	return Strikes.strike(state, attack, rng)


## The draws of an attack: the damage, if it is a collapse, and then these.
func _draws(attack: StringName, others: Array) -> Array:
	return others if attack == RELATIVISTIC else [ANY_DAMAGE] + others


func _entry(target: SignalData, distance: int, turn: int) -> Dictionary:
	return {"bearing": target.bearing(), "distance": distance, "turn": turn}


# weapons.md T94
func test_a_hit_on_first_contact_is_recorded() -> String:
	var problems := []
	for attack in ATTACKS:
		for hostile in [true, false]:
			for case in [
				# the probe's state, the spy's, analyzer_verified, whether the range is verified
				[&"UNUSED", &"UNUSED", false, false], [&"FAILED", &"UNUSED", false, false],
				[&"UNUSED", &"SUCCEEDED", false, false], [&"SUCCEEDED", &"UNUSED", false, true],
				[&"UNUSED", &"UNUSED", true, true],
			]:
				var label := "%s, hostile %s, %s" % [attack, hostile, case]
				var target := _threat() if hostile else _harmless()
				var state := _state(target)
				state.recon_states = {PROBE: case[0], SPY: case[1]}
				state.analyzer_verified = case[2]
				var suppressed: bool = case[1] == &"SUCCEEDED"
				var rng := _giving(problems,
						_draws(attack, ([] if suppressed else [QUIET]) + [_hit_roll(1, 90)]))
				_same(problems, "%s: outcome" % label, _attack(state, attack, rng), &"NEXT_TURN")
				var distance: int = (50 if case[3] else 53) if hostile else (80 if case[3] else 83)
				_same(problems, label, state.struck_worlds, [_entry(target, distance, 12)])
				for entry: Dictionary in state.struck_worlds:
					for key in entry:
						_same(problems, "%s: %s is an int" % [label, key], entry[key] is int, true)
				_same(problems, "%s: known worlds" % label, state.known_worlds, [])
	return _report(problems)


## Checks the outcome of an action and that it recorded nothing.
func _check_none(problems: Array, label: String, state: GameState, outcome: StringName,
		expected: StringName) -> void:
	_same(problems, "%s: outcome" % label, outcome, expected)
	_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])


# weapons.md T95, the strikes that hit
func test_a_hit_on_anything_else_is_not_recorded() -> String:
	var problems := []
	for attack in ATTACKS:
		for kind in ["natural", "Hunter", "returning"]:
			var label := "%s, %s" % [attack, kind]
			var state: GameState
			match kind:
				"natural":
					state = _state(_natural())
				"Hunter":
					state = _state(_hunter())
				"returning":
					state = _returned(&"DEVELOPING")
			_same(problems, "%s: empty at the start" % label, state.struck_worlds, [])
			_check_none(problems, label, state, _attack(state, attack,
					_giving(problems, _draws(attack, [ANY_RANDF, _hit_roll(1, 90)]))), &"NEXT_TURN")
			# That it was a hit shows in what it left behind.
			match kind:
				"natural":
					_same(problems, "%s: hit" % label, _lines(state).back(),
							"Action completed. No technosignature confirmed — likely natural source.")
				"Hunter":
					_same(problems, "%s: hit" % label, state.hunter_active, false)
				"returning":
					_same(problems, "%s: hit" % label, state.known_worlds[0].destroyed_turn, 12)
	return _report(problems)


# weapons.md T95, what is no hit
func test_a_miss_or_a_refusal_is_not_recorded() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var missed := _state(_threat())
		_check_none(problems, "miss", missed, Strikes.strike(missed, RELATIVISTIC,
				_giving(problems, [ANY_RANDF, _hit_roll(91, 100)])), &"CHOICE_PENDING")
		_check_none(problems, "miss, then waiting", missed,
				Strikes.choose_after_failure(missed, WAIT, _rng(seed_value)), &"NEXT_TURN")

	for attack in ATTACKS:
		var poor := _state(_threat())
		poor.resources = 79.99 if attack == RELATIVISTIC else 399.99
		_check_none(problems, "%s, too poor" % attack, poor, _attack(poor, attack, _rng(1)),
				&"CHOICE_PENDING" if attack == EMERGENCY else &"PLAYER_ACTS")

	var tough := _state(_threat(true, [TECHNOLOGICALLY_ADVANCED]))
	_check_none(problems, "missed collapse", tough, _attack(tough, EMERGENCY,
			_giving(problems, [ANY_DAMAGE, _hit_roll(86, 100)])), &"NEXT_TURN")
	_same(problems, "missed collapse: known worlds", tough.known_worlds.size(), 1)
	return _report(problems)


# weapons.md T95, the other actions
func test_other_actions_record_nothing() -> String:
	var problems := []
	for seed_value in range(1, ANY_SEEDS + 1):
		var left := _state(_threat())
		_check_none(problems, "no action", left, Archive.take_no_action(left, _rng(seed_value)),
				&"NEXT_TURN")
		for weapon in [PROBE, SPY]:
			var state := _state(_threat())
			_check_none(problems, weapon, state, Reconnaissance.use(state, weapon, _rng(seed_value)),
					&"PLAYER_ACTS")
			_same(problems, "%s: used" % weapon, state.recon_states[weapon] != &"UNUSED", true)
		for type in ANOMALY_CHOICES:
			for choice in ANOMALY_CHOICES[type]:
				var state := _state(Anomalies.create(type, _rng(seed_value)))
				var outcome := Anomalies.choose(state, choice, _rng(seed_value))
				var label := "%s, %s, seed %d" % [type, choice, seed_value]
				_same(problems, "%s: accepted" % label, outcome in [&"NEXT_TURN", &"GAME_OVER"], true)
				_same(problems, "%s: struck worlds" % label, state.struck_worlds, [])

	var hunted := _state(_hunter())
	hunted.owned_upgrades = {TELEPORT_UPGRADE: true}
	_check_none(problems, "teleport", hunted, InternalSecurity.emergency_teleport(hunted), &"NEXT_TURN")
	return _report(problems)


## Puts the signal on the scope on this turn and hits it with a Relativistic Strike.
func _strike_on(problems: Array, state: GameState, target: SignalData, turn: int) -> void:
	state.turn = turn
	state.current_signal = target
	_same(problems, "turn %d: outcome" % turn, Strikes.strike(state, RELATIVISTIC,
			_giving(problems, [QUIET, _hit_roll(1, 90)])), &"NEXT_TURN")


# weapons.md T96
func test_the_entries_are_in_the_order_struck() -> String:
	var problems := []
	var state := _state()
	state.resources = 5000.0
	_strike_on(problems, state, _threat(), 12)
	_strike_on(problems, state, _harmless(), 13)
	_strike_on(problems, state, _threat(), 14)
	_same(problems, "three strikes", state.struck_worlds, [
		_entry(_threat(), 53, 12), _entry(_harmless(), 83, 13), _entry(_threat(), 53, 14),
	])

	for seed_value in range(1, ANY_SEEDS + 1):
		# As the emergency teleport leaves a missed Hunter's choice.
		var carried := _state(_hunter())
		carried.resources = 5000.0
		_same(problems, "miss of the Hunter", Strikes.strike(carried, RELATIVISTIC,
				_giving(problems, [ANY_RANDF, _hit_roll(91, 100)])), &"CHOICE_PENDING")
		carried.hunter_active = false
		carried.hunter_signal = null
		carried.hunter_turns_remaining = 0
		carried.turn = 13
		carried.current_signal = _threat()
		_same(problems, "carried over: outcome",
				Strikes.choose_after_failure(carried, EMERGENCY, _rng(seed_value)), &"NEXT_TURN")
		_same(problems, "carried over", carried.struck_worlds, [_entry(_threat(), 53, 13)])
	return _report(problems)


# turn_and_endings.md T95
func test_new_game_empties_the_list() -> String:
	var problems := []
	var state := GameState.new()
	_same(problems, "a new object", state.struck_worlds, [])
	_strike_on(problems, state, _threat(), 12)
	_strike_on(problems, state, _harmless(), 13)
	var expected := [_entry(_threat(), 53, 12), _entry(_harmless(), 83, 13)]
	_same(problems, "two strikes", state.struck_worlds, expected)
	var before := state.snapshot()
	Turn.new_game(state, _rng(7))
	_same(problems, "turn", state.turn, 1)
	_same(problems, "after New Game", state.struck_worlds, [])
	_same(problems, "the snapshot", before["struck_worlds"], expected)
	return _report(problems)


# known_worlds.md R13 and R16: a struck world is no known world
func test_the_interface_gets_no_struck_world() -> String:
	var problems := []
	var state := _state(_threat())
	_strike_on(problems, state, _threat(), 12)
	_same(problems, "struck worlds", state.struck_worlds.size(), 1)
	_same(problems, "panel entries", KnownWorlds.panel_entries(state), [])
	_same(problems, "readout values", KnownWorlds.readout_values(state), {})
	return _report(problems)
