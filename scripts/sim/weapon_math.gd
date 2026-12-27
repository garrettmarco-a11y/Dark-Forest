class_name WeaponMath
extends RefCounted
## The numbers behind a weapon's use (hub/specs/weapons.md R3 to R6, step 4 of R8
## and R11; research_and_upgrades.md R10). Nothing here changes the state: the
## caller pays, raises detection and lowers universe stability.
## "owned" is a set as in GameState.owned_upgrades, "tree" is data shaped like
## Balance.UPGRADE_TREE.

const BASE_COSTS := {
	Ids.STEALTH_PROBE: Balance.STEALTH_PROBE_BASE_COST,
	Ids.QUANTUM_SPY: Balance.QUANTUM_SPY_BASE_COST,
	Ids.RELATIVISTIC_STRIKE: Balance.RELATIVISTIC_STRIKE_BASE_COST,
	Ids.DIMENSIONAL_COLLAPSE: Balance.DIMENSIONAL_COLLAPSE_BASE_COST,
}

const BASE_EFFECTIVENESS := {
	Ids.STEALTH_PROBE: Balance.STEALTH_PROBE_BASE_EFFECTIVENESS,
	Ids.QUANTUM_SPY: Balance.QUANTUM_SPY_BASE_EFFECTIVENESS,
	Ids.RELATIVISTIC_STRIKE: Balance.RELATIVISTIC_STRIKE_BASE_EFFECTIVENESS,
	Ids.DIMENSIONAL_COLLAPSE: Balance.DIMENSIONAL_COLLAPSE_BASE_EFFECTIVENESS,
}

const IMPROVED_CLOAKING := [&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]


# --- What a weapon's owned upgrades add up to (R3) ---

static func cost_reduction(weapon: StringName, owned: Dictionary,
		tree: Array = Balance.UPGRADE_TREE) -> float:
	return minf(_sum(weapon, owned, tree, "cost_reduction"), Balance.WEAPON_COST_REDUCTION_MAX)


static func effectiveness_bonus(weapon: StringName, owned: Dictionary,
		tree: Array = Balance.UPGRADE_TREE) -> int:
	return int(_sum(weapon, owned, tree, "effectiveness_bonus"))


## Without Improved Cloaking, which belongs to no weapon.
static func detection_multiplier(weapon: StringName, owned: Dictionary,
		tree: Array = Balance.UPGRADE_TREE) -> float:
	return _product(weapon, owned, tree, "detection_multiplier")


## Only the Dimensional Collapse has upgrades that change this.
static func stability_multiplier(weapon: StringName, owned: Dictionary,
		tree: Array = Balance.UPGRADE_TREE) -> float:
	return _product(weapon, owned, tree, "stability_multiplier")


# --- Cost and effectiveness (R4, R5, R11) ---

## The one cost: what is shown, compared with the resources and paid. Not rounded. A
## strike on a returning world that has developed costs more, reconnaissance does not.
static func cost(state: GameState, weapon: StringName, target: SignalData) -> float:
	if target.is_event:
		return Balance.ANOMALY_WEAPON_COST
	var full: float = BASE_COSTS[weapon] \
			* (1.0 + target.distance / Balance.WEAPON_COST_DISTANCE_DIVISOR)
	var usual := full * (1.0 - cost_reduction(weapon, state.owned_upgrades))
	if Strikes.STRIKES.has(weapon):
		return usual * KnownWorlds.strike_cost_multiplier(state, target)
	return usual


## A percentage from 0 to 100.
static func effectiveness(state: GameState, weapon: StringName, target: SignalData) -> int:
	if target.is_event:
		return Balance.ANOMALY_WEAPON_EFFECTIVENESS
	var result: int = BASE_EFFECTIVENESS[weapon]
	if target.is_powerful:
		result += Balance.EFFECTIVENESS_POWERFUL
	if target.has_trait(Ids.TECHNOLOGICALLY_ADVANCED):
		result += Balance.EFFECTIVENESS_ADVANCED
	if target.has_trait(Ids.FRAGILE):
		result += Balance.EFFECTIVENESS_FRAGILE
	if weapon == Ids.QUANTUM_SPY and target.has_trait(Ids.HIVE_MIND):
		result = Balance.EFFECTIVENESS_SPY_HIVE_MIND
	result = clampi(result, Balance.EFFECTIVENESS_MIN, Balance.EFFECTIVENESS_MAX)
	# After the hive-mind override, so upgrades lift the immunity.
	result += effectiveness_bonus(weapon, state.owned_upgrades)
	return mini(result, Balance.EFFECTIVENESS_MAX)


## The effectiveness of the emergency collapse offered after a missed strike.
static func emergency_effectiveness(state: GameState, target: SignalData) -> int:
	var normal := effectiveness(state, Ids.DIMENSIONAL_COLLAPSE, target)
	if target.is_event:
		return normal
	return mini(normal + Balance.DESPERATION_COLLAPSE_BONUS, Balance.EFFECTIVENESS_MAX)


# --- Rolls (R6, R8 step 4) ---

## How much detection rises if the action succeeds. The Stealth Probe and the Quantum
## Spy never raise it, nor does a strike on a suppressed target: 0, without a draw. Any
## other strike makes no draw for a powerful signal, otherwise one.
static func roll_detection_increase(state: GameState, weapon: StringName, target: SignalData,
		rng: RandomNumberGenerator) -> int:
	if weapon == Ids.STEALTH_PROBE or weapon == Ids.QUANTUM_SPY \
			or Reconnaissance.is_suppressed(state, target):
		return 0
	var base := 0
	if target.is_powerful:
		base = Balance.WEAPON_DETECTION_POWERFUL
	elif rng.randf() < Balance.WEAPON_DETECTION_CHANCE:
		base = Balance.WEAPON_DETECTION_NORMAL
	var increase := base * detection_multiplier(weapon, state.owned_upgrades)
	if state.owned_upgrades.has(IMPROVED_CLOAKING):
		increase *= Balance.IMPROVED_CLOAKING_DETECTION_MULTIPLIER
	# Truncated only here: doing it after each step gives other numbers.
	return int(increase)


## How much universe stability a Dimensional Collapse costs. Makes one draw.
static func roll_stability_damage(state: GameState, rng: RandomNumberGenerator,
		tree: Array = Balance.UPGRADE_TREE) -> int:
	var rolled := rng.randi_range(
			Balance.COLLAPSE_STABILITY_DAMAGE_MIN, Balance.COLLAPSE_STABILITY_DAMAGE_MAX)
	var multiplier := stability_multiplier(Ids.DIMENSIONAL_COLLAPSE, state.owned_upgrades, tree)
	return maxi(int(rolled * multiplier), Balance.COLLAPSE_STABILITY_DAMAGE_FLOOR)


static func _sum(weapon: StringName, owned: Dictionary, tree: Array, field: String) -> float:
	var total := 0.0
	for upgrade in tree:
		if upgrade["group"] == weapon and owned.has([upgrade["group"], upgrade["id"]]):
			total += upgrade.get(field, 0.0)
	return total


static func _product(weapon: StringName, owned: Dictionary, tree: Array, field: String) -> float:
	var total := 1.0
	for upgrade in tree:
		if upgrade["group"] == weapon and owned.has([upgrade["group"], upgrade["id"]]):
			total *= upgrade.get(field, 1.0)
	return total
