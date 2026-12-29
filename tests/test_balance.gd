extends RefCounted
## Checks balance.gd against values written out here from hub/specs/. When the
## owner tunes a number, change it in both places on purpose.

const BalanceScript := preload("res://scripts/sim/balance.gd")

const TREE_CONSTANTS := ["UPGRADE_TREE", "UPGRADE_CATEGORY_NAMES", "UPGRADE_GROUP_TITLES"]

## Each number under the first spec that lists it.
const EXPECTED_NUMBERS := {
	# turn_and_endings.md
	"INITIAL_RESOURCES": 850.0,
	"RESOURCES_PER_TURN": 7.0,
	"INITIAL_THREATS": 10,
	"MAX_DETECTION_LEVEL": 100,
	"RESEARCH_COMPLETION_TURNS": 3,
	"RELATIVISTIC_CIV_RESOURCE_BONUS": [28, 50],
	"DIMENSIONAL_CIV_RESOURCE_BONUS": [45, 75],
	"TOOLTIP_DURATION_MS": 12000,
	"DESPERATION_COLLAPSE_BONUS": 35,
	"FAILURE_WAIT_DETECTION_BONUS": 12,
	"DECIPHER_ATTEMPTS_PER_SIGNAL": 2,
	"DECIPHER_FAIL_DETECTION": 10,
	"INITIAL_INTERNAL_STABILITY": 80,
	"HUNTER_SPAWN_THRESHOLD": 55,
	"HUNTER_SPAWN_CHANCE": 0.2,
	"HUNTER_DURATION_TURNS": 10,
	"SPECIAL_EVENT_CHANCE": 0.12,
	"TOMB_WORLD_CHANCE": 0.02,
	"ASSESSMENT_ERROR_CHANCE": 0.18,
	"SPARE_CIV_THREAT_CHANCE": 0.45,
	"INACTION_THREAT_CHANCE": 0.35,
	"WINDOW_WIDTH": 1920,
	"WINDOW_HEIGHT": 1080,
	"MIN_WINDOW_WIDTH": 1280,
	"MIN_WINDOW_HEIGHT": 720,
	"INITIAL_DETECTION_LEVEL": 0,
	"INITIAL_UNIVERSE_STABILITY": 100,
	"INCOME_MESSAGE_FIRST_TURNS": 2,
	"INCOME_MESSAGE_INTERVAL": 10,
	"VICTORY_THREATS": 0,
	"COLLAPSE_UNIVERSE_STABILITY": 0,
	# signals.md
	"SOURCE_WEIGHTS": [4, 1, 1, 1, 1],
	"SIGNAL_THREAT_LEVEL_MIN": 1,
	"SIGNAL_THREAT_LEVEL_MAX": 100,
	"SIGNAL_DISTANCE_MIN": 1,
	"SIGNAL_DISTANCE_MAX": 100,
	"POWERFUL_CHANCE": 0.1,
	"HUNTER_THREAT_LEVEL_MIN": 70,
	"HUNTER_THREAT_LEVEL_MAX": 100,
	"TRAIT_COUNT_WEIGHTS": [0.6, 0.3, 0.1],
	"THREAT_SCORE_BLUE_SHIFT": 30,
	"THREAT_SCORE_HABITABLE": 40,
	"THREAT_SCORE_BROADCAST": 30,
	"THREAT_DISTANCE_BASE": 100,
	"THREAT_DISTANCE_DIVISOR": 2.0,
	"THREAT_STEALTHY_MULTIPLIER": 0.7,
	"THREAT_SCORE_LIMIT": 60,
	"ASSESSMENT_CIV_WEIGHTS": [0.0, 0.35, 0.65],
	"ASSESSMENT_NON_CIV_WEIGHTS": [0.85, 0.15, 0.0],
	"RANGE_ERROR_MAX": 8,
	"RANGE_HALF_WIDTH": 5,
	"RANGE_ESTIMATE_MIN": 1,
	"RANGE_ESTIMATE_MAX": 120,
	"CONFIDENCE_MODERATE_CHANCE": 0.25,
	"BEARING_PRIME": 999983,
	"BEARING_DEGREES": 360,
	"SECTOR_DEGREES": 45,
	# archive.md
	"NO_ACTION_COST": 0,
	"INACTION_THREATS_ADDED": 1,
	# weapons.md
	"STEALTH_PROBE_BASE_COST": 30,
	"QUANTUM_SPY_BASE_COST": 51,
	"RELATIVISTIC_STRIKE_BASE_COST": 40,
	"DIMENSIONAL_COLLAPSE_BASE_COST": 200,
	"WEAPON_COST_DISTANCE_DIVISOR": 50.0,
	"STEALTH_PROBE_BASE_EFFECTIVENESS": 60,
	"QUANTUM_SPY_BASE_EFFECTIVENESS": 80,
	"RELATIVISTIC_STRIKE_BASE_EFFECTIVENESS": 90,
	"DIMENSIONAL_COLLAPSE_BASE_EFFECTIVENESS": 100,
	"EFFECTIVENESS_POWERFUL": -30,
	"EFFECTIVENESS_ADVANCED": -20,
	"EFFECTIVENESS_FRAGILE": 25,
	"EFFECTIVENESS_SPY_HIVE_MIND": 0,
	"EFFECTIVENESS_MIN": 0,
	"EFFECTIVENESS_MAX": 100,
	"ANOMALY_WEAPON_COST": 99999,
	"ANOMALY_WEAPON_EFFECTIVENESS": 0,
	"WEAPON_COST_REDUCTION_MAX": 0.55,
	"COLLAPSE_STABILITY_DAMAGE_MIN": 5,
	"COLLAPSE_STABILITY_DAMAGE_MAX": 15,
	"COLLAPSE_STABILITY_DAMAGE_FLOOR": 1,
	"WEAPON_DETECTION_POWERFUL": 30,
	"WEAPON_DETECTION_CHANCE": 0.3,
	"WEAPON_DETECTION_NORMAL": 10,
	"IMPROVED_CLOAKING_DETECTION_MULTIPLIER": 0.9,
	"HIT_ROLL_MIN": 1,
	"HIT_ROLL_MAX": 100,
	"SECTOR_TRACE_TURNS": 5,
	"SECTOR_TRACE_DETECTION": 10,
	"STRIKE_HARMLESS_STABILITY_LOSS": 5,
	"FAILURE_THREAT_DETECTION": 20,
	"DESPERATION_FAILURE_DETECTION": 25,
	"FAILURE_WAIT_THREAT_CHANCE": 0.55,
	"FAILURE_WAIT_CIV_CHANCE": 0.35,
	# research_and_upgrades.md
	"GHOST_PROJECT_THREATS_ADDED": 1,
	# internal_security.md
	"MAX_INTERNAL_STABILITY": 100,
	"STABILITY_PENALTY_THRESHOLD": 80,
	"STABILITY_PENALTY_DIVISOR": 20.0,
	"SCRAMBLER_PENALTY_REDUCTION": 0.5,
	"STABILITY_DECAY_MIN": 1,
	"STABILITY_DECAY_MAX": 3,
	"STABILITY_DECAY_FIRST_TURN": 2,
	"SECRET_POLICE_DECAY_MIN": 0,
	"SECRET_POLICE_DECAY_MAX": 1,
	"SCRAMBLER_COST": 75,
	"MAX_SCRAMBLER_LEVEL": 3,
	"SECRET_POLICE_COST": 150,
	"SECRET_POLICE_STABILITY_BONUS": 20,
	"INITIAL_RETRIEVAL_TEAMS": 1,
	"RETRIEVAL_TEAM_COST": 50,
	"RETRIEVAL_SUCCESS_CHANCE": 0.6,
	"RETRIEVAL_RESOURCES_MIN": 20,
	"RETRIEVAL_RESOURCES_MAX": 80,
	"DECOY_COST": 100,
	"EMERGENCY_TELEPORT_COST": 250,
	"EMERGENCY_TELEPORT_STABILITY_COST": 20,
	# hunters.md
	"HUNTER_COUNTDOWN_STEP": 1,
	"HUNTER_EXPIRED_TURNS": 0,
	"HUNTER_DECOYS_PER_ARRIVAL": 1,
	# anomalies.md
	"GHOST_SIGNAL_WEIGHT": 0.5,
	"SPY_PROBE_WEIGHT": 0.4,
	"GHOST_SIGNAL_DISTANCE_MIN": 80,
	"GHOST_SIGNAL_DISTANCE_MAX": 150,
	"SPY_PROBE_DISTANCE_MIN": 1,
	"SPY_PROBE_DISTANCE_MAX": 5,
	"TOMB_WORLD_DISTANCE": 0,
	"GHOST_SIGNAL_RESOURCES_MIN": 100,
	"GHOST_SIGNAL_RESOURCES_MAX": 250,
	"SPY_PROBE_ATTACK_DETECTION": 15,
	"SPY_PROBE_CRISIS_CHANCE": 0.1,
	"SPY_PROBE_CONTACT_FAILURE_CHANCE": 0.7,
	"FIRST_CONTACT_UNIVERSE_STABILITY": 100,
	"TOMB_WORLD_DISASTER_CHANCE": 0.25,
	"TOMB_WORLD_DISASTER_STABILITY_LOSS": 50,
	# known_worlds.md, K57
	"KNOWN_WORLD_GROWTH_CHANCE": 0.10,
	"KNOWN_WORLD_SHOUT_DETECTION": 1,
	"KNOWN_WORLD_RETURN_CHANCE": 0.50,
	"KNOWN_WORLD_ADVANCED_RETURN_CHANCE": 0.20,
	"KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER": 1.25,
	# analyzer.md
	"SPECTRUM_PROFILES": {
		&"NATURAL": [45, 62, 38, 71, 55, 48, 66, 42, 58, 50],
		&"SIMPLE": [88, 18, 22, 20, 85, 15, 18, 22, 82, 20],
		&"COMPLEX": [35, 72, 40, 68, 45, 70, 38, 65, 42, 36],
		&"MATHEMATICAL": [15, 78, 12, 80, 14, 82, 16, 79, 13, 18],
		&"BROADCAST": [28, 38, 55, 62, 92, 60, 54, 40, 30, 25],
		&"REPEATING_ECHO": [90, 48, 28, 18, 12, 8, 6, 5, 5, 5],
	},
	"SPECTRUM_NOISE_BASE": 12,
	"SPECTRUM_NOISE_DISTANCE_FACTOR": 3,
	"SPECTRUM_NOISE_DISTANCE_DIVISOR": 10,
	"SPECTRUM_BAND_MIN": 5,
	"SPECTRUM_BAND_MAX": 100,
	# music.md
	"DEFAULT_MUSIC_VOLUME": 55,
	"MUSIC_VOLUME_MIN": 0,
	"MUSIC_VOLUME_MAX": 100,
	# title_screen.md
	"TITLE_SCOPE_SECONDS": 8,
	# turn_report.md
	"TURN_REPORT_SECONDS": 4,
	"TURN_REPORT_FADE_SECONDS": 0.5,
}

const EXPECTED_TREE := [
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"LOGISTICS", "name": "Logistics",
		"price": 95, "prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"ADVANCED", "name": "Advanced",
		"price": 150, "prerequisite": &"BASIC", "effectiveness_bonus": 10,
		"tooltip": "Enhanced quantum arrays: +10% effectiveness, sharper intel.",
	},
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"SINGULARITY", "name": "Singularity",
		"price": 400, "prerequisite": &"ADVANCED", "effectiveness_bonus": 20,
		"tooltip": "Singularity emitters: +20% effectiveness (stacks), elite suppression.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"LOGISTICS", "name": "Logistics",
		"price": 85, "prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Pre-positioned probe caches. Reduces Stealth Probe resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"CLOAKED", "name": "Cloaked",
		"price": 100, "prerequisite": &"BASIC", "effectiveness_bonus": 8,
		"tooltip": "Masked probes: +8% effectiveness, improved survey intel.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"PHANTOM", "name": "Phantom",
		"price": 300, "prerequisite": &"CLOAKED", "effectiveness_bonus": 15,
		"tooltip": "Phantom profile: +15% effectiveness (stacks), deep recon intel.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"LOGISTICS", "name": "Logistics",
		"price": 70, "prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Mass-driver prefetch lanes. Reduces Relativistic Strike resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"PRECISION", "name": "Precision",
		"price": 80, "prerequisite": &"BASIC", "effectiveness_bonus": 12, "detection_multiplier": 0.85,
		"tooltip": "Precision fire control: +12% strike effectiveness, −15% detection spike.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"SILENT", "name": "Silent",
		"price": 200, "prerequisite": &"PRECISION", "effectiveness_bonus": 5, "detection_multiplier": 0.6,
		"tooltip": "Silent launch: +5% effectiveness (stacks), −40% detection on strikes.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"LOGISTICS", "name": "Logistics",
		"price": 120, "prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Stabilized void projectors with reclaimed exotic matter. Reduces Dimensional Collapse cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"VOID", "name": "Void",
		"price": 200, "prerequisite": &"BASIC", "effectiveness_bonus": 12, "stability_multiplier": 0.85,
		"tooltip": "Void tuning: +12% effectiveness, −15% universe stability damage.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"OBLIVION", "name": "Oblivion",
		"price": 500, "prerequisite": &"VOID", "effectiveness_bonus": 18, "stability_multiplier": 0.7,
		"tooltip": "Oblivion yield: +18% effectiveness (stacks), −30% stability damage.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"IMPROVED_CLOAKING", "name": "Improved Cloaking",
		"price": 200, "prerequisite": &"BASIC",
		"tooltip": "Reduces detection gained from offensive actions by 10%.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"ADVANCED_DECOYS", "name": "Advanced Decoys",
		"price": 250, "prerequisite": &"IMPROVED_CLOAKING",
		"tooltip": "Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"EMERGENCY_TELEPORT", "name": "Emergency Teleport",
		"price": 600, "prerequisite": &"ADVANCED_DECOYS",
		"tooltip": "One-time emergency displacement — breaks Hunter lock at a cost in internal stability.",
	},
	{
		"category": &"SPECIAL", "group": &"UNIQUE_SIGNALS", "id": &"DECODE_GHOST_SIGNAL", "name": "Decode Ghost Signal",
		"price": 50, "prerequisite": &"BASIC", "hidden": true,
		"tooltip": "Decode the repeating echo from the destroyed system.",
	},
]

const EXPECTED_CATEGORY_NAMES := {
	&"WEAPONS": "Weapons",
	&"DEFENSIVE": "Defensive",
	&"SPECIAL": "Special Projects",
}

const EXPECTED_GROUP_TITLES := {
	&"QUANTUM_SPY": "Quantum",
	&"STEALTH_PROBE": "Stealth",
	&"RELATIVISTIC_STRIKE": "Relativistic",
	&"DIMENSIONAL_COLLAPSE": "Dimensional",
	&"CORE_SYSTEMS": "Core Systems",
	&"UNIQUE_SIGNALS": "Unique Signals",
}


func test_every_number_has_the_value_in_the_specs() -> String:
	var constants := _constants()
	for constant_name in EXPECTED_NUMBERS:
		if not constants.has(constant_name):
			return "%s is missing" % constant_name
		var problem := _difference(constants[constant_name], EXPECTED_NUMBERS[constant_name])
		if problem != "":
			return "%s: %s" % [constant_name, problem]
	return ""


func test_no_constant_is_unchecked() -> String:
	for constant_name in _constants():
		var key := String(constant_name)
		if not EXPECTED_NUMBERS.has(key) and not TREE_CONSTANTS.has(key):
			return "%s is not checked by this test" % key
	return ""


# weapons.md T55
func test_the_probe_costs_30_and_has_no_detection_numbers() -> String:
	if BalanceScript.STEALTH_PROBE_BASE_COST != 30:
		return "the base cost is %s" % BalanceScript.STEALTH_PROBE_BASE_COST
	for removed in ["STEALTH_PROBE_DETECTION_CHANCE", "STEALTH_PROBE_DETECTION"]:
		if _constants().has(removed):
			return "%s is still defined" % removed
	return ""


func test_every_field_of_every_upgrade() -> String:
	return _difference(BalanceScript.UPGRADE_TREE, EXPECTED_TREE)


func test_display_names_and_their_order() -> String:
	var problem := _difference(BalanceScript.UPGRADE_CATEGORY_NAMES, EXPECTED_CATEGORY_NAMES)
	if problem == "":
		problem = _difference(BalanceScript.UPGRADE_GROUP_TITLES, EXPECTED_GROUP_TITLES)
	if problem == "":
		problem = _difference(
			BalanceScript.UPGRADE_CATEGORY_NAMES.keys(), EXPECTED_CATEGORY_NAMES.keys()
		)
	if problem == "":
		problem = _difference(
			BalanceScript.UPGRADE_GROUP_TITLES.keys(), EXPECTED_GROUP_TITLES.keys()
		)
	return problem


func test_tree_structure_and_totals() -> String:
	var tree: Array = BalanceScript.UPGRADE_TREE
	if tree.size() != 16:
		return "expected 16 upgrades, got %d" % tree.size()
	var earlier := {}
	var groups := {}
	var categories := {}
	var total := 0
	for upgrade in tree:
		var key := [upgrade["group"], upgrade["id"]]
		if earlier.has(key):
			return "%s appears twice" % [key]
		var prerequisite: StringName = upgrade["prerequisite"]
		if prerequisite != &"BASIC" and not earlier.has([upgrade["group"], prerequisite]):
			return "%s needs %s, which is not earlier in its group" % [key, prerequisite]
		earlier[key] = true
		groups[upgrade["group"]] = true
		categories[upgrade["category"]] = true
		var price: int = upgrade["price"]
		if upgrade["id"] == &"DECODE_GHOST_SIGNAL":
			if price != 50:
				return "%s costs %d, expected 50" % [key, price]
		elif price < 70 or price > 600:
			return "%s costs %d, expected 70 to 600" % [key, price]
		total += price
	if groups.keys() != BalanceScript.UPGRADE_GROUP_TITLES.keys():
		return "the groups of the tree and the group titles differ"
	if categories.keys() != BalanceScript.UPGRADE_CATEGORY_NAMES.keys():
		return "the categories of the tree and the category names differ"
	if total != 3400:
		return "the prices add up to %d, expected 3400" % total
	return ""


func _constants() -> Dictionary:
	var script: Script = BalanceScript
	return script.get_script_constant_map()


## Returns "" if both are equal, types included (1 is not 1.0, and an id is not
## a String), or else where they differ.
func _difference(actual: Variant, expected: Variant) -> String:
	if typeof(actual) != typeof(expected):
		return "expected %s (%s), got %s (%s)" % [
			expected, type_string(typeof(expected)), actual, type_string(typeof(actual))
		]
	if expected is Array:
		if actual.size() != expected.size():
			return "expected %d items, got %d" % [expected.size(), actual.size()]
		for i in expected.size():
			var problem := _difference(actual[i], expected[i])
			if problem != "":
				return "item %d: %s" % [i, problem]
		return ""
	if expected is Dictionary:
		for key in actual:
			if not expected.has(key):
				return "unexpected key %s" % key
		for key in expected:
			if not actual.has(key):
				return "no key %s" % key
			var problem := _difference(actual[key], expected[key])
			if problem != "":
				return "%s: %s" % [key, problem]
		return ""
	return "" if actual == expected else "expected %s, got %s" % [expected, actual]
