extends RefCounted
## Checks the Stealth Probe, the Quantum Spy and their intel against
## hub/specs/reconnaissance.md. T-numbers are that spec's tests unless another spec
## is named. Nothing here starts a turn or makes a strike, so T18, T43, T44 and the parts
## of T6, T19, T22 and T24 that need one are in test_rules_together.gd.

const Recon := preload("res://scripts/sim/reconnaissance.gd")
const AnalyzerScript := preload("res://scripts/sim/analyzer.gd")
const ArchiveScript := preload("res://scripts/sim/archive.gd")
const BalanceScript := preload("res://scripts/sim/balance.gd")
const GameStateScript := preload("res://scripts/sim/game_state.gd")
const ReadoutFormatScript := preload("res://scripts/ui/readout_format.gd")
const ResearchScript := preload("res://scripts/sim/research.gd")
const SecurityScript := preload("res://scripts/sim/internal_security.gd")
const SignalDataScript := preload("res://scripts/sim/signal_data.gd")
const SignalsScript := preload("res://scripts/sim/signals.gd")
const WeaponMathScript := preload("res://scripts/sim/weapon_math.gd")
const Helpers := preload("res://tests/helpers.gd")

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"
const BOTH: Array[StringName] = [PROBE, SPY]
const CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]
const LOG_NAMES := {PROBE: "Stealth probe", SPY: "Quantum spy device"}
## At distance 50, without upgrades.
const COSTS := {PROBE: 60.0, SPY: 102.0}

const CONFIRM_THREAT := "Intel confirm: Threat profile: HOSTILE indicators"
const CONFIRM_NO_THREAT := "Intel confirm: Threat profile: no hostile indicators"
const FAILURE := "Failure! %s returned no usable intelligence."
const USED := "%s has already been used on this signal."
const POOR := "Not enough resources for %s."
const INEFFECTIVE := "%s is ineffective against this target's traits."
const FROM_HUNTER := "%s returned nothing from the Hunter."

const SUGGESTION := "unknown — Quantum Spy recommended"
const SUPPRESSION := "target suppressed — strikes on this signal add no detection"
const SUPPRESSION_LINE := "Tech suppression: target suppressed — strikes on this signal add no detection"
const SUGGESTION_LINE := "Observed traits: unknown — Quantum Spy recommended"
const CATALOGUED := "Catalogued — prior encounter on record"

const TARGETS := ["hostile", "harmless", "natural"]

## The texts of R10 for the three targets. The probe's is without the suggestion.
const PROBE_TEXTS := {
	"hostile": "── STEALTH PROBE INTEL ──\nThreat profile: HOSTILE indicators",
	"harmless": "── STEALTH PROBE INTEL ──\nThreat profile: no hostile indicators",
	"natural": "── STEALTH PROBE INTEL ──\nThreat profile: no hostile indicators",
}
const SPY_TEXTS := {
	"hostile": "── QUANTUM SPY INTEL ──\nThreat profile: HOSTILE indicators\nObserved traits: Naturally Stealthy, Aggressive\nTech suppression: target suppressed — strikes on this signal add no detection",
	"harmless": "── QUANTUM SPY INTEL ──\nThreat profile: no hostile indicators\nObserved traits: none observed\nTech suppression: target suppressed — strikes on this signal add no detection",
	"natural": "── QUANTUM SPY INTEL ──\nThreat profile: no hostile indicators\nObserved traits: Aggressive\nTech suppression: target suppressed — strikes on this signal add no detection",
}
## R10, "A hive mind".
const HIVE_SPY_TEXT := "── QUANTUM SPY INTEL ──\nThreat profile: HOSTILE indicators\nObserved traits: Hive Mind"

## R10, "With the analyzer": what follows the base readout of the hostile target.
const VERIFIED_AND_BOTH_TEXT := """── DECIPHERED INTELLIGENCE ──
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin

── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators

── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection"""

## Answers on the analyzer for the hostile target.
const RIGHT := &"COMPLEX"
const WRONG := &"SIMPLE"

## The values of R10. The probe's are those of a probe alone.
const PROBE_VALUES := {
	"hostile": {
		"heading": "── STEALTH PROBE INTEL ──",
		"is_threat": true,
		"threat_profile": "HOSTILE indicators",
		"suggestion": SUGGESTION,
	},
	"harmless": {
		"heading": "── STEALTH PROBE INTEL ──",
		"is_threat": false,
		"threat_profile": "no hostile indicators",
		"suggestion": SUGGESTION,
	},
	"natural": {
		"heading": "── STEALTH PROBE INTEL ──",
		"is_threat": false,
		"threat_profile": "no hostile indicators",
		"suggestion": SUGGESTION,
	},
}
const SPY_VALUES := {
	"hostile": {
		"heading": "── QUANTUM SPY INTEL ──",
		"is_threat": true,
		"threat_profile": "HOSTILE indicators",
		"traits": "Naturally Stealthy, Aggressive",
		"suppression": SUPPRESSION,
	},
	"harmless": {
		"heading": "── QUANTUM SPY INTEL ──",
		"is_threat": false,
		"threat_profile": "no hostile indicators",
		"traits": "none observed",
		"suppression": SUPPRESSION,
	},
	"natural": {
		"heading": "── QUANTUM SPY INTEL ──",
		"is_threat": false,
		"threat_profile": "no hostile indicators",
		"traits": "Aggressive",
		"suppression": SUPPRESSION,
	},
}


# --- Set-up ---

func _target(kind: String) -> SignalData:
	var target := SignalDataScript.new()
	target.distance = 50
	target.confidence = &"HIGH"
	match kind:
		"hostile":
			target.phase = &"BLUE_SHIFT"
			target.source = &"HABITABLE_PLANET"
			target.signal_type = &"COMPLEX"
			target.traits.append(&"NATURALLY_STEALTHY")
			target.traits.append(&"AGGRESSIVE")
			target.is_civilization = true
			target.is_threat = true
		"harmless":
			target.phase = &"RED_SHIFT"
			target.source = &"HABITABLE_PLANET"
			target.signal_type = &"MATHEMATICAL"
			target.distance = 75
			target.is_civilization = true
		"natural", "powerful":
			target.phase = &"NEUTRAL"
			target.source = &"GAS_GIANT"
			target.signal_type = &"SIMPLE"
			target.traits.append(&"AGGRESSIVE")
			target.is_powerful = kind == "powerful"
		"hive":
			target.phase = &"BLUE_SHIFT"
			target.source = &"HABITABLE_PLANET"
			target.signal_type = &"COMPLEX"
			target.traits.append(&"HIVE_MIND")
			target.is_civilization = true
			target.is_threat = true
	return target


## The start the spec gives for its tests.
func _state(kind: String, values := {}) -> GameState:
	var state := GameStateScript.new()
	state.turn = 6
	state.resources = 850.0
	state.detection = 10.0
	state.threats_remaining = 10
	state.internal_stability = 80
	state.current_signal = _target(kind)
	return _with(state, values)


## Sets fields by name and returns the state.
func _with(state: GameState, values: Dictionary) -> GameState:
	for field in values:
		state.set(field, values[field])
	return state


## The Hunter of T22, which is also "the set Hunter" of hunters.md.
func _hunter_state(values := {}, hive_mind := false) -> GameState:
	var hunter := _target("natural")
	hunter.is_hunter = true
	hunter.is_threat = true
	hunter.is_powerful = true
	hunter.traits.append(&"TECHNOLOGICALLY_ADVANCED")
	if hive_mind:
		hunter.traits.append(&"HIVE_MIND")
	var state := _state("natural", {
		"current_signal": hunter, "hunter_signal": hunter, "hunter_active": true,
		"hunter_turns_remaining": 5, "decoys": 1, "detection": 60.0,
	})
	return _with(state, values)


func _anomaly(type: StringName) -> SignalData:
	var anomaly := SignalDataScript.new()
	anomaly.is_event = true
	anomaly.anomaly_type = type
	return anomaly


## The one draw of a use, for either weapon: HIT or MISS of "How to test", the exact hit
## roll, or its [lowest, highest].
func _draws(recipe: Variant) -> Array:
	var limits: Array = [recipe, recipe] if recipe is int else recipe if recipe is Array \
			else {"HIT": [1, 10], "MISS": [86, 100]}[recipe]
	return [{"randi": [1, 100], "in": limits}]


# --- Checks. Each returns "" or what is wrong. ---

func _equal(what: String, actual: Variant, expected: Variant) -> String:
	if typeof(actual) == typeof(expected) and actual == expected:
		return ""
	return "%s: expected <%s>, got <%s>" % [what, expected, actual]


func _report(problems: Array) -> String:
	return "; ".join(PackedStringArray(problems.filter(func(p): return p != "")))


## Makes a use that must be accepted and end in the given state.
func _use(state: GameState, weapon: StringName, recipe: Variant,
		expected := &"SUCCEEDED") -> String:
	var rng := Helpers.rng_for(_draws(recipe))
	if rng == null:
		return "no seed for %s %s" % [weapon, recipe]
	var what := "%s %s" % [weapon, recipe]
	return _report([
		_equal(what + " refusal", Recon.use_refusal(state, weapon), &""),
		_equal(what + " outcome", Recon.use(state, weapon, rng), &"PLAYER_ACTS"),
		_equal(what + " state", state.recon_states[weapon], expected),
	])


func _win(state: GameState, weapon: StringName) -> String:
	return _use(state, weapon, "HIT")


func _lose(state: GameState, weapon: StringName) -> String:
	return _use(state, weapon, "MISS", &"FAILED")


## Asks and then attempts. Only the line, if any, may be added; `line` has a %s for
## the weapon's name.
func _refused(state: GameState, weapon: StringName, reason: StringName, line := "") -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var rolls := rng.state
	var expected := state.snapshot()
	var target := state.current_signal
	var what := "%s refused as %s" % [weapon, reason]
	var asked := _report([
		_equal(what + ", query", Recon.use_refusal(state, weapon), reason),
		_equal(what + ", state after the query", state.snapshot(), expected),
	])
	if line != "":
		expected["log_entries"].append({"turn": state.turn, "message": line % LOG_NAMES[weapon]})
	return _report([
		asked,
		_equal(what + ", outcome", Recon.use(state, weapon, rng), &"PLAYER_ACTS"),
		_equal(what + ", state", state.snapshot(), expected),
		_equal(what + ", rolls", rng.state, rolls),
		"" if state.current_signal == target else what + ": another signal is on the scope",
	])


func _messages(state: GameState) -> Array:
	return state.log_entries.map(func(entry): return entry["message"])


## The readout as the player sees it, without markup.
func _shown(state: GameState, probe: Dictionary, spy: Dictionary, verified := {}) -> String:
	var target: SignalData = state.current_signal
	var readout := SignalsScript.readout(
			target, ArchiveScript.is_catalogued(state, target), &"MODERATE", state.analyzer_verified)
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.text = ReadoutFormatScript.signal_bbcode(readout, verified, probe, spy)
	var text := label.get_parsed_text()
	label.free()
	return text


## The same with every block that the rules return.
func _shown_in_full(state: GameState) -> String:
	return _shown(state, Recon.probe_block(state), Recon.spy_block(state),
			AnalyzerScript.verified_block(state))


## Submits an answer on the analyzer that must be taken.
func _submit(state: GameState, answer: StringName, outcome := &"PLAYER_ACTS") -> String:
	return _report([
		_equal("refusal of %s" % answer, AnalyzerScript.answer_refusal(state, answer), &""),
		_equal("outcome of %s" % answer, AnalyzerScript.submit_answer(state, answer), outcome),
	])


func _near(what: String, actual: float, expected: float) -> String:
	return "" if is_equal_approx(actual, expected) else _equal(what, actual, expected)


# --- Intelligence and nothing else ---

# T1. Reconnaissance is not a kill. This fails on the prototype's behaviour, where a
# success removes a threat, counts as a confirmed strike and brings a new signal.
func test_reconnaissance_is_not_a_kill() -> String:
	var problems := []
	for weapon in BOTH:
		var state := _state("hostile")
		var target := state.current_signal
		problems.append_array([
			_win(state, weapon),
			_equal("threats remaining", state.threats_remaining, 10),
			_equal("confirmed strikes", state.confirmed_strikes, 0),
			_equal("turn", state.turn, 6),
			"" if state.current_signal == target else "another signal is on the scope",
		])
	return _report(problems)


# T2. Also fails on the prototype's behaviour, which takes 5 internal stability.
func test_harmless_target_costs_no_stability_and_gives_no_salvage() -> String:
	var problems := []
	for case in [[PROBE, 775.0], [SPY, 722.5]]:
		var state := _state("harmless")
		problems.append_array([
			_win(state, case[0]),
			_equal("internal stability", state.internal_stability, 80),
			_equal("confirmed strikes", state.confirmed_strikes, 0),
			_equal("threats remaining", state.threats_remaining, 10),
			_equal("resources", state.resources, case[1]),
		])
	return _report(problems)


# T3, with a live trace in the sector of the target
func test_only_the_allowed_fields_change() -> String:
	const MAY_CHANGE := ["resources", "archive", "recon_states", "log_entries"]
	var problems := []
	for kind in TARGETS:
		for weapon in BOTH:
			for wins in [true, false]:
				var state := _state(kind, {"decoys": 2, "confirmed_strikes": 3,
						"universe_stability": 70, "current_estimate": &"LOW"})
				var target := state.current_signal
				state.sector_traces.append({"sector": target.sector(), "turn": 5})
				problems.append(_equal("live traces", SectorTraces.live_count(state, target.sector()), 1))
				var before := state.snapshot()
				problems.append(_win(state, weapon) if wins else _lose(state, weapon))
				var after := state.snapshot()
				for field in before:
					if field not in MAY_CHANGE:
						problems.append(_equal("%s %s %s" % [kind, weapon, field],
								after[field], before[field]))
				if state.current_signal != target:
					problems.append("another signal is on the scope")
	return _report(problems)


# --- One use each, and the turn goes on ---

# T4
func test_each_weapon_works_once() -> String:
	var problems := []
	for weapon in BOTH:
		var won := _state("hostile")
		var lost := _state("hostile")
		problems.append_array([
			_win(won, weapon), _refused(won, weapon, &"ALREADY_USED", USED),
			_lose(lost, weapon), _refused(lost, weapon, &"ALREADY_USED", USED),
		])
	return _report(problems)


# T5
func test_both_weapons_in_either_order() -> String:
	var problems := []
	for order in [[PROBE, SPY], [SPY, PROBE]]:
		var state := _state("hostile")
		problems.append_array([
			_win(state, order[0]), _win(state, order[1]),
			_equal("resources", state.resources, 688.0),
			_equal("turn", state.turn, 6),
		])
	# The spy's Logistics, owned between the two uses, count for the spy.
	var cheaper := _state("hostile")
	problems.append(_win(cheaper, PROBE))
	cheaper.owned_upgrades[[SPY, &"LOGISTICS"]] = true
	problems.append_array([
		_win(cheaper, SPY),
		_near("resources with Logistics", cheaper.resources, 706.36),
		_equal("turn with Logistics", cheaper.turn, 6),
	])
	return _report(problems)


# T6, without the strike and the next turn
func test_nothing_of_a_new_turn_happens() -> String:
	var state := _state("hostile", {
		"current_research": [PROBE, &"LOGISTICS"], "research_progress": 1,
		"current_estimate": &"ELEVATED",
	})
	return _report([
		_win(state, PROBE),
		_equal("resources", state.resources, 790.0),
		_equal("research", state.current_research, [PROBE, &"LOGISTICS"]),
		_equal("research progress", state.research_progress, 1),
		_equal("estimate", state.current_estimate, &"ELEVATED"),
	])


# --- Cost, rolls and detection ---

# T7
func test_resources_must_cover_the_cost() -> String:
	var problems := []
	for weapon in BOTH:
		var exact := _state("hostile", {"resources": COSTS[weapon]})
		var short := _state("hostile", {"resources": COSTS[weapon] - 0.1})
		problems.append_array([
			_win(exact, weapon),
			_equal("resources", exact.resources, 0.0),
			_refused(short, weapon, &"NOT_ENOUGH_RESOURCES", POOR),
			_equal("state", short.recon_states[weapon], &"UNUSED"),
			_equal("archive", short.archive, {}),
		])
		short.resources = 850.0
		problems.append(_win(short, weapon))
	return _report(problems)


# T8
func test_hit_roll_equal_to_effectiveness_succeeds() -> String:
	return _report([
		_use(_state("hostile"), PROBE, 60),
		_use(_state("hostile"), PROBE, 61, &"FAILED"),
		_use(_state("hostile"), SPY, 80),
		_use(_state("hostile"), SPY, 81, &"FAILED"),
	])


# T9, T10
func test_detection_and_draws_of_a_use() -> String:
	var problems := []
	for kind in ["natural", "powerful"]:
		for weapon in BOTH:
			for recipe in ["HIT", "MISS"]:
				var state := _state(kind)
				var rng := Helpers.rng_for(_draws(recipe))
				var other := Helpers.rng_for(_draws(recipe))
				Recon.use(state, weapon, rng)
				other.randi_range(1, 100)
				var what := "%s %s %s: " % [kind, weapon, recipe]
				problems.append_array([
					_equal(what + "detection", state.detection, 10.0),
					_equal(what + "state", state.recon_states[weapon],
							&"SUCCEEDED" if recipe == "HIT" else &"FAILED"),
					_equal(what + "rolls", rng.state, other.state),
				])
	return _report(problems)


# T15
func test_failure() -> String:
	var problems := []
	for weapon in BOTH:
		for kind in TARGETS:
			var state := _state(kind)
			problems.append_array([
				_lose(state, weapon),
				_equal("%s detection" % kind, state.detection, 10.0),
				_equal("probe block", Recon.probe_block(state), {}),
				_equal("spy block", Recon.spy_block(state), {}),
				_equal("log", state.log_entries,
						[{"turn": 6, "message": FAILURE % LOG_NAMES[weapon]}]),
			])
	return _report(problems)


# T16. Reconnaissance is not a kill, so a failed one is not a failed strike. This fails
# on the prototype's behaviour, which asks for a decision after any failure.
func test_failure_leaves_no_choice_pending() -> String:
	var problems := []
	for order in [[PROBE, SPY], [SPY, PROBE]]:
		var state := _state("hostile")
		problems.append_array([
			_lose(state, order[0]),
			_equal("choice pending", state.failure_choice_pending, false),
			_equal("failed weapon", state.failed_weapon, &""),
			_win(state, order[1]),
			_equal("turn", state.turn, 6),
		])
	return _report(problems)


# T16, the last part. Effectiveness is 90, so the hit roll must be above that.
func test_an_upgraded_spy_that_fails_is_silent() -> String:
	var state := _state("hostile", {"owned_upgrades": {[SPY, &"ADVANCED"]: true, CLOAKING: true}})
	return _report([
		_use(state, SPY, [91, 100], &"FAILED"),
		_equal("detection", state.detection, 10.0),
	])


# --- What each weapon does to detection (T34 to T41) ---

## A game with the target on the scope, made powerful if asked, and the upgrades owned.
func _state_with(kind: String, powerful: bool, upgrades: Array) -> GameState:
	var state := _state(kind)
	state.current_signal.is_powerful = powerful
	for upgrade in upgrades:
		state.owned_upgrades[upgrade.duplicate()] = true
	return state


## The upgrade sets of T34 to T36.
func _probe_sets() -> Array:
	var own := [[PROBE, &"CLOAKED"], [PROBE, &"PHANTOM"]]
	return [[], own, [CLOAKING], own + [CLOAKING]]


## One use of the probe on Hostile for each upgrade set. Detection must be exactly 10.
func _probe_is_silent(powerful: bool, recipe: String) -> String:
	var problems := []
	for upgrades in _probe_sets():
		var state := _state_with("hostile", powerful, upgrades)
		problems.append_array([
			_use(state, PROBE, recipe, &"SUCCEEDED" if recipe == "HIT" else &"FAILED"),
			_equal("detection with %s" % [upgrades], state.detection, 10.0),
			_equal("resources with %s" % [upgrades], state.resources, 790.0),
		])
	return _report(problems)


# T34
func test_a_successful_probe_is_silent() -> String:
	return _probe_is_silent(false, "HIT")


# T35
func test_a_failed_probe_against_a_threat_is_silent() -> String:
	return _probe_is_silent(false, "MISS")


# T36
func test_a_probe_against_a_powerful_target_is_silent() -> String:
	return _report([_probe_is_silent(true, "HIT"), _probe_is_silent(true, "MISS")])


# T37
func test_a_probe_makes_one_draw() -> String:
	var problems := []
	for powerful in [false, true]:
		var sets := _probe_sets()
		for i in sets.size():
			# Cloaked and Phantom are in the second and the last set.
			var upgraded := i == 1 or i == 3
			var effectiveness := (53 if upgraded else 30) if powerful else (83 if upgraded else 60)
			for recipe in ["HIT", "MISS"]:
				var state := _state_with("hostile", powerful, sets[i])
				var rng := Helpers.rng_for(_draws(recipe))
				var other := Helpers.rng_for(_draws(recipe))
				Recon.use(state, PROBE, rng)
				var number := other.randi_range(1, 100)
				var what := "powerful %s, %s, %s" % [powerful, sets[i], recipe]
				problems.append_array([
					_equal(what + ": rolls", rng.state, other.state),
					_equal(what + ": state", state.recon_states[PROBE],
							&"SUCCEEDED" if number <= effectiveness else &"FAILED"),
				])
	return _report(problems)


## The spy's own two upgrades, and the four upgrade sets of T38 and T40.
const SPY_OWN := [[SPY, &"ADVANCED"], [SPY, &"SINGULARITY"]]
const SPY_SETS := [[], SPY_OWN, [CLOAKING], SPY_OWN + [CLOAKING]]


# The cases of T38 to T40. Each is [target, powerful, upgrades, recipe, effectiveness].

func _cases_of_a_success() -> Array:
	return SPY_SETS.map(func(upgrades: Array) -> Array:
		return ["hostile", false, upgrades, "HIT", 100 if SPY_OWN[0] in upgrades else 80])


func _cases_of_a_failure() -> Array:
	var cases := []
	for upgrades in [[], [CLOAKING]]:
		for kind in TARGETS:
			cases.append([kind, false, upgrades, "MISS", 80])
	# Hostile itself could not be missed with these.
	for upgrades in [SPY_OWN, SPY_OWN + [CLOAKING]]:
		cases.append(["advanced hostile", false, upgrades, [91, 100], 90])
	return cases


func _cases_on_a_powerful_target() -> Array:
	var cases := []
	for upgrades in SPY_SETS:
		for recipe in ["HIT", "MISS"]:
			cases.append(["hostile", true, upgrades, recipe, 80 if SPY_OWN[0] in upgrades else 50])
	return cases


func _spy_case_state(case: Array) -> GameState:
	var state := _state_with(case[0].trim_prefix("advanced "), case[1], case[2])
	state.current_signal.distance = 50  # Harmless is at 75, where the cost differs.
	if case[0] == "advanced hostile":
		state.current_signal.traits.append(&"TECHNOLOGICALLY_ADVANCED")
	return state


## One use of the spy for each case. Detection must be exactly 10.
func _spy_is_silent(cases: Array) -> String:
	var problems := []
	for case in cases:
		var state := _spy_case_state(case)
		problems.append_array([
			_use(state, SPY, case[3], &"SUCCEEDED" if case[3] is String and case[3] == "HIT" else &"FAILED"),
			_equal("%s: detection" % [case], state.detection, 10.0),
			_equal("%s: resources" % [case], state.resources, 748.0),
		])
	return _report(problems)


# T38
func test_a_successful_spy_is_silent() -> String:
	return _spy_is_silent(_cases_of_a_success())


# T39
func test_a_failed_spy_is_silent() -> String:
	return _spy_is_silent(_cases_of_a_failure())


# T40
func test_a_spy_against_a_powerful_target_is_silent() -> String:
	return _spy_is_silent(_cases_on_a_powerful_target())


# T41
func test_a_spy_makes_one_draw() -> String:
	var problems := []
	for case in _cases_of_a_success() + _cases_of_a_failure() + _cases_on_a_powerful_target():
		var state := _spy_case_state(case)
		var rng := Helpers.rng_for(_draws(case[3]))
		var other := Helpers.rng_for(_draws(case[3]))
		Recon.use(state, SPY, rng)
		var number := other.randi_range(1, 100)
		problems.append_array([
			_equal("%s: rolls" % [case], rng.state, other.state),
			_equal("%s: state" % [case], state.recon_states[SPY],
					&"SUCCEEDED" if number <= case[4] else &"FAILED"),
		])
	return _report(problems)


# Edge case 7
func test_upgrades_owned_between_uses_count() -> String:
	var state := _state("hostile")
	var first := _win(state, PROBE)
	state.owned_upgrades[[SPY, &"ADVANCED"]] = true
	# 80 + 10 to hit.
	return _report([
		first, _use(state, SPY, 90), _equal("detection", state.detection, 10.0),
	])


# T24, up to the next turn. Detection is set directly to 100, where neither weapon can
# take it.
func test_neither_weapon_moves_detection_near_the_limit() -> String:
	var problems := []
	for detection in [95.0, 100.0]:
		for weapon in BOTH:
			for wins in [true, false]:
				var state := _state("hostile", {"detection": detection})
				var what := "%s at %s, wins %s: " % [weapon, detection, wins]
				problems.append_array([
					_win(state, weapon) if wins else _lose(state, weapon),
					_equal(what + "detection", state.detection, detection),
					_equal(what + "game over", state.game_over, false),
					_equal(what + "ending", state.ending, &""),
				])
	return _report(problems)


# T26
func test_share_of_successes() -> String:
	const TOTAL := 20000
	var problems := []
	for case in [[PROBE, 0.6], [SPY, 0.8]]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 27
		var successes := 0
		for i in TOTAL:
			var state := _state("hostile")
			Recon.use(state, case[0], rng)
			if state.recon_states[case[0]] == &"SUCCEEDED":
				successes += 1
			if state.detection != 10.0:
				return "detection is %s after %s %d" % [state.detection, case[0], i]
		if not Helpers.share_ok(successes, TOTAL, case[1]):
			problems.append("%s: %d of %d" % [case[0], successes, TOTAL])
	return _report(problems)


# --- Refusals ---

# T17. A hive mind is immune to the Quantum Spy, and trying costs nothing.
func test_hive_mind_is_immune_to_the_quantum_spy() -> String:
	var state := _state("hive")
	var problems := [
		_refused(state, SPY, &"INEFFECTIVE", INEFFECTIVE),
		_equal("resources", state.resources, 850.0),
		_equal("archive", state.archive, {}),
		_equal("state", state.recon_states[SPY], &"UNUSED"),
	]
	state.resources = 0.0
	problems.append(_refused(state, SPY, &"NOT_ENOUGH_RESOURCES", POOR))
	state.resources = 850.0
	problems.append(_win(state, PROBE))
	return _report(problems)


# R12 and weapons.md T9: refused for an effectiveness of 0, not for the trait.
func test_upgraded_spy_works_on_a_hive_mind() -> String:
	var problems := []
	for upgrades in [[], [[SPY, &"LOGISTICS"]]]:
		var state := _state_with("hive", false, upgrades)
		problems.append(_refused(state, SPY, &"INEFFECTIVE", INEFFECTIVE))
		problems.append(_equal("resources after a refusal", state.resources, 850.0))
	for case in [[[SPY_OWN[0]], 10], [SPY_OWN, 30]]:
		for wins in [true, false]:
			var state := _state_with("hive", false, case[0])
			problems.append(_use(state, SPY, case[1] if wins else case[1] + 1,
					&"SUCCEEDED" if wins else &"FAILED"))
			problems.append(_equal("resources", state.resources, 748.0))
	return _report(problems)


# T21, T25
func test_silent_refusals() -> String:
	var problems := []
	for weapon in BOTH:
		problems.append_array([
			_refused(_state("hostile", {"game_over": true}), weapon, &"GAME_OVER"),
			_refused(GameStateScript.new(), weapon, &"GAME_OVER"),
			_refused(_state("hostile", {"turn": 0}), weapon, &"GAME_OVER"),
			_refused(_state("hostile", {"current_signal": null}), weapon, &"NO_SIGNAL"),
			_refused(_state("hostile", {"failure_choice_pending": true}), weapon, &"CHOICE_PENDING"),
			_refused(_hunter_state({"active_event": _anomaly(&"SPY_PROBE")}), weapon,
					&"ANOMALY_WAITING"),
		])
		for type in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
			var anomaly := _anomaly(type)
			var values := {"resources": 1000000.0, "current_signal": anomaly}
			problems.append(_refused(_state("hostile", values), weapon, &"ANOMALY_WAITING"))
			values["active_event"] = anomaly
			problems.append(_refused(_state("hostile", values), weapon, &"ANOMALY_WAITING"))
	return _report(problems)


func test_other_weapon_ids_are_refused() -> String:
	var problems := []
	for weapon in [&"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE", &"", &"SPY_PROBE"]:
		problems.append(_refused(_state("hostile"), weapon, &"UNKNOWN_WEAPON"))
	return _report(problems)


# R4 and edge case 2: every reason holds at first, and they are lifted one by one.
func test_first_refusal_in_order_wins() -> String:
	var state := _state("hive", {
		"game_over": true, "current_signal": null, "failure_choice_pending": true,
		"active_event": _anomaly(&"GHOST_SIGNAL"), "resources": 0.0,
		"recon_states": {PROBE: &"UNUSED", SPY: &"FAILED"},
	})
	var problems := [_refused(state, SPY, &"GAME_OVER")]
	state.game_over = false
	problems.append(_refused(state, SPY, &"NO_SIGNAL"))
	state.current_signal = _target("hive")
	problems.append(_refused(state, SPY, &"CHOICE_PENDING"))
	state.failure_choice_pending = false
	problems.append(_refused(state, SPY, &"ANOMALY_WAITING"))
	state.active_event = null
	problems.append(_refused(state, SPY, &"ALREADY_USED", USED))
	state.recon_states[SPY] = &"UNUSED"
	problems.append(_refused(state, SPY, &"NOT_ENOUGH_RESOURCES", POOR))
	state.resources = 850.0
	problems.append(_refused(state, SPY, &"INEFFECTIVE", INEFFECTIVE))
	return _report(problems)


# --- Hunters ---

# T22, up to the next turn, and hunters.md T33
func test_hunter_only_costs() -> String:
	var problems := []
	for weapon in BOTH:
		for start in [{}, {"turn": 12, "resources": 5000.0, "internal_stability": 100,
				"secret_police_active": true}]:
			var state := _hunter_state(start)
			var hunter: SignalData = state.current_signal
			var rng := RandomNumberGenerator.new()
			rng.seed = 3
			var rolls := rng.state
			var expected := state.snapshot()
			expected["resources"] -= COSTS[weapon]
			expected["recon_states"][weapon] = &"FAILED"
			expected["archive"] = {[&"NEUTRAL", &"GAS_GIANT", &"SIMPLE"]: true}
			expected["log_entries"] = [
				{"turn": state.turn, "message": FROM_HUNTER % LOG_NAMES[weapon]}]
			problems.append_array([
				_equal("outcome", Recon.use(state, weapon, rng), &"PLAYER_ACTS"),
				_equal("state", state.snapshot(), expected),
				_equal("detection", state.detection, 60.0),
				_equal("decoys", state.decoys, 1),
				_equal("turns left", state.hunter_turns_remaining, 5),
				_equal("rolls", rng.state, rolls),
				_equal("probe block", Recon.probe_block(state), {}),
				_equal("spy block", Recon.spy_block(state), {}),
				"" if state.current_signal == hunter and state.hunter_signal == hunter \
						else "the Hunter is another one",
				_refused(state, weapon, &"ALREADY_USED", USED),
			])
	return _report(problems)


# T23, edge case 13
func test_hive_mind_hunter() -> String:
	var state := _hunter_state({}, true)
	var refused := _refused(state, SPY, &"INEFFECTIVE", INEFFECTIVE)
	Recon.use(state, PROBE, RandomNumberGenerator.new())
	return _report([
		refused,
		_equal("resources", state.resources, 790.0),
		_equal("last line", _messages(state)[-1], "Stealth probe returned nothing from the Hunter."),
	])


# --- The log ---

# T14
func test_success_lines() -> String:
	var probe_lines := {
		"hostile": [CONFIRM_THREAT], "harmless": [CONFIRM_NO_THREAT], "natural": [CONFIRM_NO_THREAT],
	}
	var spy_lines := {
		"hostile": [CONFIRM_THREAT, "Observed traits: Naturally Stealthy, Aggressive"],
		"harmless": [CONFIRM_NO_THREAT, "Observed traits: none observed"],
		"natural": [CONFIRM_NO_THREAT, "Observed traits: Aggressive"],
	}
	var problems := []
	for kind in TARGETS:
		for case in [[PROBE, probe_lines[kind]], [SPY, spy_lines[kind]]]:
			var state := _state(kind)
			var expected: Array = case[1].map(func(line): return {"turn": 6, "message": line})
			problems.append_array([
				_win(state, case[0]),
				_equal("%s %s log" % [kind, case[0]], state.log_entries, expected),
			])
			for word in ["suppress", "<", "["]:
				if "\n".join(PackedStringArray(_messages(state))).containsn(word):
					problems.append("%s %s: '%s' is in the log" % [kind, case[0], word])
	return _report(problems)


# --- The intel blocks ---

## Uses the weapons so that they end in the given states, the given one first.
func _reach(state: GameState, wanted: Dictionary, first := PROBE) -> String:
	var problems := []
	for weapon in [first, SPY if first == PROBE else PROBE]:
		match wanted[weapon]:
			&"FAILED":
				problems.append(_lose(state, weapon))
			&"SUCCEEDED":
				problems.append(_win(state, weapon))
	return _report(problems)


# T11
func test_blocks_of_the_27_cases() -> String:
	var problems := []
	for kind in TARGETS:
		for probe_state in [&"UNUSED", &"FAILED", &"SUCCEEDED"]:
			for spy_state in [&"UNUSED", &"FAILED", &"SUCCEEDED"]:
				var probe_values := {}
				var spy_values := {}
				var added := ""
				if probe_state == &"SUCCEEDED":
					probe_values = PROBE_VALUES[kind].duplicate()
					added += "\n\n" + PROBE_TEXTS[kind]
					if spy_state == &"UNUSED":
						added += "\n" + SUGGESTION_LINE
					else:
						probe_values["suggestion"] = ""
				if spy_state == &"SUCCEEDED":
					spy_values = SPY_VALUES[kind]
					added += "\n\n" + SPY_TEXTS[kind]
				var state := _state(kind)
				var what := "%s, probe %s, spy %s" % [kind, probe_state, spy_state]
				problems.append(_reach(state, {PROBE: probe_state, SPY: spy_state}))
				var probe := Recon.probe_block(state)
				var spy := Recon.spy_block(state)
				var base := _shown(state, {}, {})
				problems.append_array([
					_equal(what + ", probe values", probe, probe_values),
					_equal(what + ", spy values", spy, spy_values),
					_equal(what + ", text", _shown(state, probe, spy), base + added),
					_equal(what + ", speaks of suppression",
							_shown(state, probe, spy).contains("Tech suppression"), spy_state == &"SUCCEEDED"),
					"" if base.ends_with("Automated indices are advisory only.") \
							else "the base readout does not end with the operator note",
				])
	return _report(problems)


# T12
func test_probe_tells_the_threat_profile_and_no_traits() -> String:
	const TRAIT_WORDS := [
		"TECHNOLOGICALLY_ADVANCED", "HIVE_MIND", "NATURALLY_STEALTHY", "AGGRESSIVE", "FRAGILE",
		"Technologically Advanced", "Hive Mind", "Naturally Stealthy",
	]
	var state := _state("hostile")
	var problems := [_win(state, PROBE)]
	var block := Recon.probe_block(state)
	problems.append_array([
		_equal("keys", block.keys(), ["heading", "is_threat", "threat_profile", "suggestion"]),
		_equal("is_threat", block.get("is_threat"), true),
		_equal("threat profile", block.get("threat_profile"), "HOSTILE indicators"),
		_equal("suggestion", block.get("suggestion"), SUGGESTION),
		_equal("spy block", Recon.spy_block(state), {}),
	])
	for word: String in TRAIT_WORDS:
		if str(block.values()).containsn(word):
			problems.append("the probe's values contain '%s'" % word)
	problems.append_array([
		_win(state, SPY),
		_equal("suggestion after the spy", Recon.probe_block(state).get("suggestion"), ""),
		_equal("keys of the spy", Recon.spy_block(state).keys(),
				["heading", "is_threat", "threat_profile", "traits", "suppression"]),
		_equal("keys of the probe after the spy", Recon.probe_block(state).keys(),
				["heading", "is_threat", "threat_profile", "suggestion"]),
		_equal("suppression", Recon.spy_block(state).get("suppression"), SUPPRESSION),
	])
	return _report(problems)


# T29. Neither weapon tells the origin, the modulation or the technosignature.
func test_neither_weapon_tells_more_than_it_learned() -> String:
	const TYPES: Array[StringName] = [
		&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
	]
	const SOURCES: Array[StringName] = [
		&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
	]
	const ALL_BUT_HIVE_MIND: Array[StringName] = [
		&"TECHNOLOGICALLY_ADVANCED", &"NATURALLY_STEALTHY", &"AGGRESSIVE", &"FRAGILE",
	]
	const FORBIDDEN_KEYS := ["origin", "modulation", "is_civilization", "technosignature"]
	const FORBIDDEN_WORDS := [
		"origin", "modulation", "technosignature", "artificial",
		"Natural phenomena", "Simple repeating pattern", "Complex modulation",
		"Mathematical sequences", "Directed broadcast", "Repeating Echo",
		"Habitable planet", "Gas giant", "Neutron star", "Rogue planet", "Binary star system",
	]
	var rolls := RandomNumberGenerator.new()
	for weapon in BOTH:
		var win_seed := Helpers.seed_for(_draws("HIT"))
		if win_seed == -1:
			return "no seed for %s" % weapon
		for is_threat in [true, false]:
			for traits: Array[StringName] in [[] as Array[StringName], ALL_BUT_HIVE_MIND]:
				var first := []
				for type in TYPES:
					for source in SOURCES:
						for is_civilization in [true, false]:
							var state := _state("natural")
							var target: SignalData = state.current_signal
							target.signal_type = type
							target.source = source
							target.is_civilization = is_civilization
							target.is_threat = is_threat
							target.traits.assign(traits)
							rolls.seed = win_seed
							Recon.use(state, weapon, rolls)
							var what := "%s on %s, %s, civilization %s, threat %s, traits %s" % [
									weapon, type, source, is_civilization, is_threat, traits]
							if state.recon_states[weapon] != &"SUCCEEDED":
								return what + ": it did not succeed"
							var probe := Recon.probe_block(state)
							var spy := Recon.spy_block(state)
							var block := probe if weapon == PROBE else spy
							var text := _shown(state, probe, spy).trim_prefix(_shown(state, {}, {}))
							if block.is_empty() or not text.begins_with("\n\n── "):
								return what + ": no block is shown"
							for key in FORBIDDEN_KEYS:
								if block.has(key):
									return "%s: the block has the key %s" % [what, key]
							var told := [block, text, _messages(state)]
							for word: String in FORBIDDEN_WORDS:
								if str([block.values(), text, _messages(state)]).containsn(word):
									return "%s: '%s' is in %s" % [what, word, told]
							if first.is_empty():
								first = told
							elif told != first:
								return "%s: %s differs from %s" % [what, told, first]
	return ""


# T13
func test_what_is_shown_for_the_nine_combinations() -> String:
	var problems := []
	for first in BOTH:
		for probe_state in [&"UNUSED", &"FAILED", &"SUCCEEDED"]:
			for spy_state in [&"UNUSED", &"FAILED", &"SUCCEEDED"]:
				var wanted := {PROBE: probe_state, SPY: spy_state}
				var state := _state("hostile")
				problems.append(_reach(state, wanted, first))
				var probe := {}
				if probe_state == &"SUCCEEDED":
					probe = PROBE_VALUES["hostile"].duplicate()
					probe["suggestion"] = SUGGESTION if spy_state == &"UNUSED" else ""
				var spy: Dictionary = SPY_VALUES["hostile"] if spy_state == &"SUCCEEDED" else {}
				var what := "%s, %s first" % [wanted, first]
				problems.append_array([
					_equal(what + ", probe", Recon.probe_block(state), probe),
					_equal(what + ", spy", Recon.spy_block(state), spy),
				])
	return _report(problems)


func test_no_blocks_before_the_first_turn() -> String:
	var state := GameStateScript.new()
	return _report([
		_equal("probe", Recon.probe_block(state), {}), _equal("spy", Recon.spy_block(state), {}),
	])


# T19, with the choice of a failed strike set pending in place of the strike
func test_intel_stays_through_other_actions() -> String:
	var state := _state("hostile")
	var expected: Dictionary = PROBE_VALUES["hostile"]
	var problems := [_win(state, PROBE)]
	SecurityScript.deploy_retrieval_team(state, RandomNumberGenerator.new())
	problems.append(_equal("after a retrieval team", Recon.probe_block(state), expected))
	ResearchScript.queue_research(state, [PROBE, &"LOGISTICS"])
	problems.append(_equal("research queued", state.current_research, [PROBE, &"LOGISTICS"]))
	problems.append(_equal("after research", Recon.probe_block(state), expected))
	problems.append(_refused(state, PROBE, &"ALREADY_USED", USED))
	problems.append(_equal("after a refusal", Recon.probe_block(state), expected))
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"
	problems.append(_refused(state, SPY, &"CHOICE_PENDING"))
	problems.append(_equal("with a choice pending", Recon.probe_block(state), expected))
	return _report(problems)


# T27
func test_reading_the_blocks_changes_nothing() -> String:
	var state := _state("hostile")
	var rng := Helpers.rng_for(_draws("HIT"))
	Recon.use(state, PROBE, rng)
	var problems := [_win(state, SPY)]
	var rolls := rng.state
	var before := state.snapshot()
	var probe := PROBE_VALUES["hostile"].duplicate() as Dictionary
	probe["suggestion"] = ""
	for i in 100:
		if Recon.probe_block(state) != probe or Recon.spy_block(state) != SPY_VALUES["hostile"]:
			problems.append("reading %d differs" % i)
			break
	problems.append(_equal("rolls", rng.state, rolls))
	problems.append(_equal("state", state.snapshot(), before))
	return _report(problems)


# --- The archive ---

# T20, and archive.md T4
func test_every_use_catalogues_the_signature() -> String:
	var problems := []
	for weapon in BOTH:
		for wins in [true, false]:
			var state := _state("natural")
			var target: SignalData = state.current_signal
			problems.append_array([
				_win(state, weapon) if wins else _lose(state, weapon),
				_equal("archive", state.archive, {[&"NEUTRAL", &"GAS_GIANT", &"SIMPLE"]: true}),
				_equal("archive status", SignalsScript.readout(target,
						ArchiveScript.is_catalogued(state, target), &"LOW", false)["archive_status"], CATALOGUED),
				"" if state.current_signal == target else "another signal is on the scope",
			])
	return _report(problems)


# archive.md T5, the part on reconnaissance
func test_refused_uses_catalogue_nothing() -> String:
	var problems := []
	for weapon in BOTH:
		var state := _state("hostile", {"resources": 0.0})
		problems.append(_refused(state, weapon, &"NOT_ENOUGH_RESOURCES", POOR))
		problems.append(_equal("archive", state.archive, {}))
	var hive := _state("hive")
	problems.append(_refused(hive, SPY, &"INEFFECTIVE", INEFFECTIVE))
	problems.append(_equal("archive", hive.archive, {}))
	return _report(problems)


## Takes no action with the given draws. "" if that added this many threats and made this
## many rolls.
func _left_alone(what: String, state: GameState, draws: Array, added: int, rolls: int) -> String:
	var before := state.threats_remaining
	var rng := Helpers.rng_for(draws)
	var by_hand := Helpers.rng_for(draws)
	ArchiveScript.take_no_action(state, rng)
	for i in rolls:
		by_hand.randf()
	return _equal(what, [state.threats_remaining - before, rng.state], [added, by_hand.state])


# archive.md T23 to T25
func test_no_action_after_reconnaissance() -> String:
	const LOW_LOW := [{"randf": [0.0, 0.35]}, {"randf": [0.0, 0.35]}]
	const MID_MID := [{"randf": [0.35, 0.45]}, {"randf": [0.35, 0.45]}]
	var problems := []
	# The kind, the draws, the threats added without the probe, the rolls without and with it.
	for case in [["harmless", LOW_LOW, 0, 0, 0], ["hostile", MID_MID, 1, 2, 1]]:
		var won := _state(case[0])
		var lost := _state(case[0])
		problems.append_array([
			_left_alone(case[0] + " without the probe", _state(case[0]), case[1], case[2], case[3]),
			_win(won, PROBE),
			_left_alone(case[0] + " after a success", won, case[1], 0, case[4]),
			_lose(lost, PROBE),
			_left_alone(case[0] + " after a failure", lost, case[1], 0, case[4]),
		])
	var poor := _state("hostile", {"resources": 0.0})
	problems.append(_refused(poor, PROBE, &"NOT_ENOUGH_RESOURCES", POOR))
	problems.append(_left_alone("after a refusal", poor, MID_MID, 1, 2))
	return _report(problems)


# --- Together with the frequency analyzer ---

# T30
func test_no_use_changes_the_analyzer() -> String:
	var problems := []
	for weapon in BOTH:
		for wins in [true, false]:
			var recipe := "HIT" if wins else "MISS"
			var result := &"SUCCEEDED" if wins else &"FAILED"
			# Target, attempts left, verified, state of the weapon after the use.
			for case in [
				["hostile", 2, false, result], ["hostile", 1, false, result],
				["hostile", 0, false, result], ["hostile", 2, true, result],
				["hunter", 2, false, &"FAILED"],
			]:
				var fields := {"analyzer_attempts_left": case[1], "analyzer_verified": case[2]}
				var state := _hunter_state(fields) if case[0] == "hunter" else _state(case[0], fields)
				var what := "%s %s %s" % [case, weapon, recipe]
				problems.append_array([
					_use(state, weapon, recipe, case[3]),
					_equal(what + " attempts", state.analyzer_attempts_left, case[1]),
					_equal(what + " verified", state.analyzer_verified, case[2]),
				])
	return _report(problems)


# T31, a right answer
func test_right_answer_before_or_after_the_weapons() -> String:
	var after := _state("hostile")
	var before := _state("hostile")
	var problems := [
		_win(after, PROBE), _win(after, SPY), _submit(after, RIGHT),
		_submit(before, RIGHT), _win(before, PROBE), _win(before, SPY),
	]
	var texts := []
	for state: GameState in [after, before]:
		var base := _shown(state, {}, {})
		texts.append(_shown_in_full(state))
		problems.append_array([
			_equal("text", texts[-1], base + "\n\n" + VERIFIED_AND_BOTH_TEXT),
			"" if "\nModulation family: Complex modulation\n" in base \
					else "the base readout does not name the modulation",
			_equal("states", state.recon_states, {PROBE: &"SUCCEEDED", SPY: &"SUCCEEDED"}),
		])
	problems.append(_equal("the two orders", texts[0], texts[1]))
	return _report(problems)


# T31, a wrong answer
func test_wrong_answer_between_the_weapons() -> String:
	var state := _state("hostile")
	var problems := [
		_win(state, PROBE), _submit(state, WRONG),
		_equal("states", state.recon_states, {PROBE: &"SUCCEEDED", SPY: &"UNUSED"}),
		_equal("probe block", Recon.probe_block(state), PROBE_VALUES["hostile"]),
	]
	var base := _shown(state, {}, {})
	problems.append_array([
		_equal("text after the answer", _shown_in_full(state),
				base + "\n\n" + PROBE_TEXTS["hostile"] + "\n" + SUGGESTION_LINE),
		_win(state, SPY),
		_equal("text after the spy", _shown_in_full(state),
				base + "\n\n" + PROBE_TEXTS["hostile"] + "\n\n" + SPY_TEXTS["hostile"]),
		_equal("verified block", AnalyzerScript.verified_block(state), {}),
		"" if "\nModulation family: unresolved\n" in base else "the base readout is not unresolved",
	])
	return _report(problems)


# T32, edge case 7
func test_answer_that_finishes_logistics_makes_the_spy_cheaper() -> String:
	var problems := []
	# Answered, cost of the spy, resources at the end.
	for case in [[true, 83.64, 706.36], [false, 102.0, 688.0]]:
		var state := _state("hostile", {
			"current_research": [SPY, &"LOGISTICS"], "research_progress": 2,
		})
		var what := "answered %s: " % case[0]
		problems.append_array([
			_win(state, PROBE),
			_near(what + "resources after the probe", state.resources, 790.0),
			_near(what + "cost at first", WeaponMathScript.cost(state, SPY, state.current_signal), 102.0),
			_threat_told(what + "after the probe", state),
		])
		if case[0]:
			problems.append_array([
				_submit(state, RIGHT),
				_near(what + "resources after the answer", state.resources, 790.0),
				_threat_told(what + "after the answer", state),
			])
		problems.append_array([
			_equal(what + "owned", state.owned_upgrades,
					{[SPY, &"LOGISTICS"]: true} if case[0] else {}),
			_equal(what + "turn", state.turn, 6),
			_near(what + "cost", WeaponMathScript.cost(state, SPY, state.current_signal), case[1]),
			_win(state, SPY),
			_near(what + "resources after the spy", state.resources, case[2]),
			_threat_told(what + "after the spy", state),
		])
	return _report(problems)


## The probe's block tells of a threat.
func _threat_told(what: String, state: GameState) -> String:
	var block := Recon.probe_block(state)
	return _report([
		_equal(what + ", is_threat", block.get("is_threat"), true),
		_equal(what + ", threat profile", block.get("threat_profile"), "HOSTILE indicators"),
	])


# T33, edge case 17
func test_wrong_answer_at_full_detection_leaves_the_intel() -> String:
	var state := _state("hostile")
	var problems := [
		_win(state, SPY),
		_equal("detection after the spy", state.detection, 10.0),
		_equal("game over after the spy", state.game_over, false),
	]
	# Set directly, since the spy can no longer take it there.
	state.detection = 100.0
	problems.append_array([
		_submit(state, WRONG, &"GAME_OVER"),
		_equal("game over after the answer", state.game_over, true),
		_equal("ending", state.ending, &"DETECTED"),
		_equal("ending title", state.ending_title, "Detected"),
		_equal("spy block", Recon.spy_block(state), SPY_VALUES["hostile"]),
		_refused(state, PROBE, &"GAME_OVER"),
	])
	return _report(problems)


# --- Suppression ---

## Asks whether the signal on the scope is suppressed, which must change nothing.
func _suppressed(what: String, state: GameState, expected: bool) -> String:
	var before := state.snapshot()
	# The query takes no generator, so the only one it could reach is the global one.
	seed(99)
	var number := randi()
	seed(99)
	var answer := Recon.is_suppressed(state, state.current_signal)
	var same_number := randi() == number
	randomize()
	return _report([
		_equal(what + ", suppressed", answer, expected),
		_equal(what + ", state after asking", state.snapshot(), before),
		"" if same_number else what + ": asking made a draw",
	])


# T42
func test_only_a_successful_spy_suppresses() -> String:
	var problems := []
	for kind in ["hostile", "powerful hostile", "harmless", "natural"]:
		for case in [[], [SPY, "MISS"], [SPY, "HIT"], [PROBE, "HIT"]]:
			var state := _state(kind.trim_prefix("powerful "))
			state.current_signal.is_powerful = kind == "powerful hostile"
			var what := "%s %s" % [kind, case]
			var expected: bool = case == [SPY, "HIT"]
			if not case.is_empty():
				problems.append(_use(state, case[0], case[1],
						&"SUCCEEDED" if case[1] == "HIT" else &"FAILED"))
			problems.append(_suppressed(what, state, expected))
			var text := _shown_in_full(state)
			if expected:
				problems.append(_equal(what + ", last line",
						text.get_slice("\n", text.count("\n")), SUPPRESSION_LINE))
			else:
				problems.append(_equal(what + ", text speaks of it", text.containsn("suppress"), false))
	return _report(problems)


# T42, the hive mind. The spy can succeed on it, but it is never suppressed.
func test_a_hive_mind_is_not_suppressed() -> String:
	var state := _state_with("hive", false, [SPY_OWN[0]])
	return _report([
		_win(state, SPY),
		_equal("resources", state.resources, 748.0),
		_suppressed("hive", state, false),
		_equal("suppression", Recon.spy_block(state).get("suppression"), ""),
		_equal("text", _shown_in_full(state), _shown(state, {}, {}) + "\n\n" + HIVE_SPY_TEXT),
	])


# T45. Play cannot bring the second state about.
func test_a_hunter_is_not_suppressed() -> String:
	var spied := _hunter_state()
	Recon.use(spied, SPY, RandomNumberGenerator.new())
	var set_directly := _hunter_state({"recon_states": {PROBE: &"UNUSED", SPY: &"SUCCEEDED"}})
	return _report([
		_equal("state after the spy", spied.recon_states[SPY], &"FAILED"),
		_suppressed("after the spy", spied, false),
		_suppressed("set directly", set_directly, false),
	])


func test_no_target_is_not_suppressed() -> String:
	var state := _state("hostile", {
		"current_signal": null, "recon_states": {PROBE: &"UNUSED", SPY: &"SUCCEEDED"},
	})
	return _suppressed("no signal", state, false)


# --- Texts and numbers ---

# T28. The exact words are compared with literals in the tests above.
func test_texts_are_plain() -> String:
	var texts := []
	for kind in TARGETS + ["hive"]:
		for weapon in BOTH:
			for wins in [true, false]:
				var recipe := "HIT" if wins else "MISS"
				var state := _state(kind)
				for i in 2:  # The second is refused.
					Recon.use(state, weapon, Helpers.rng_for(_draws(recipe)))
				var poor := _state(kind, {"resources": 0.0})
				Recon.use(poor, weapon, RandomNumberGenerator.new())
				var hunter := _hunter_state()
				Recon.use(hunter, weapon, RandomNumberGenerator.new())
				texts.append_array(_messages(state) + _messages(poor) + _messages(hunter))
				texts.append_array(Recon.probe_block(state).values())
				texts.append_array(Recon.spy_block(state).values())
	for text in texts:
		if "<" in str(text) or "[" in str(text):
			return "markup in: %s" % text
	return "" if texts.size() > 40 else "only %d texts were collected" % texts.size()


# T28
func test_numbers() -> String:
	return _report([
		_equal("maximum detection", BalanceScript.MAX_DETECTION_LEVEL, 100),
		_equal("rise after a failure", BalanceScript.FAILURE_THREAT_DETECTION, 20),
		_equal("lowest hit roll", BalanceScript.HIT_ROLL_MIN, 1),
		_equal("highest hit roll", BalanceScript.HIT_ROLL_MAX, 100),
	])
