class_name Balance
extends RefCounted
## Every number of the rules, once, and the upgrade tree as data.
## Values come from the "Numbers" sections of hub/specs/. Constants only: the
## rules that use them live in the other files of scripts/sim/.
## A pair is [low, high], the ends of a roll, both included.

# --- 25 of the prototype's 30 GameConstants, with its names ---

const INITIAL_RESOURCES := 850.0
const RESOURCES_PER_TURN := 7.0
const INITIAL_THREATS := 8
const MAX_DETECTION_LEVEL := 100
const RESEARCH_COMPLETION_TURNS := 3
const RELATIVISTIC_CIV_RESOURCE_BONUS := [28, 50]
const DIMENSIONAL_CIV_RESOURCE_BONUS := [45, 75]
const DESPERATION_COLLAPSE_BONUS := 35
const FAILURE_WAIT_DETECTION_BONUS := 12
const INITIAL_INTERNAL_STABILITY := 80
const HUNTER_SPAWN_THRESHOLD := 55
const HUNTER_SPAWN_CHANCE := 0.2
const HUNTER_DURATION_TURNS := 10
const SPECIAL_EVENT_CHANCE := 0.12
const TOMB_WORLD_CHANCE := 0.02  # A weight among the anomalies, not a chance per turn.
const ASSESSMENT_ERROR_CHANCE := 0.18
const SPARE_CIV_THREAT_CHANCE := 0.45
const INACTION_THREAT_CHANCE := 0.35

const DECIPHER_ATTEMPTS_PER_SIGNAL := 2
const DECIPHER_FAIL_DETECTION := 10

# Not used by the rules: for the interface.
const TOOLTIP_DURATION_MS := 12000
const WINDOW_WIDTH := 1920
const WINDOW_HEIGHT := 1080
const MIN_WINDOW_WIDTH := 1280
const MIN_WINDOW_HEIGHT := 720
const DEFAULT_MUSIC_VOLUME := 55  # In percent, like the next two.
const MUSIC_VOLUME_MIN := 0
const MUSIC_VOLUME_MAX := 100
const TITLE_SCOPE_SECONDS := 8  # How long the title screen shows each modulation.
const TURN_REPORT_SECONDS := 4  # Fully visible, before it fades.
const TURN_REPORT_FADE_SECONDS := 0.5

# --- Turn and endings (turn_and_endings.md) ---

const INITIAL_DETECTION_LEVEL := 0
const INITIAL_UNIVERSE_STABILITY := 100
const INCOME_MESSAGE_FIRST_TURNS := 2  # Logged up to and including this turn,
const INCOME_MESSAGE_INTERVAL := 10  # then on every multiple of this.
const VICTORY_THREATS := 0  # At or below.
const COLLAPSE_UNIVERSE_STABILITY := 0  # At or below.

# --- Signals (signals.md) ---

## Habitable planet, gas giant, neutron star, rogue planet, binary system.
const SOURCE_WEIGHTS := [4, 1, 1, 1, 1]
const SIGNAL_THREAT_LEVEL_MIN := 1
const SIGNAL_THREAT_LEVEL_MAX := 100
const SIGNAL_DISTANCE_MIN := 1
const SIGNAL_DISTANCE_MAX := 100
const POWERFUL_CHANCE := 0.1
const HUNTER_THREAT_LEVEL_MIN := 70
const HUNTER_THREAT_LEVEL_MAX := 100
const TRAIT_COUNT_WEIGHTS := [0.6, 0.3, 0.1]  # For 0, 1 and 2 traits.
const THREAT_SCORE_BLUE_SHIFT := 30
const THREAT_SCORE_HABITABLE := 40
const THREAT_SCORE_BROADCAST := 30
const THREAT_DISTANCE_BASE := 100
const THREAT_DISTANCE_DIVISOR := 2.0
const THREAT_STEALTHY_MULTIPLIER := 0.7
const THREAT_SCORE_LIMIT := 85
# In the order low, moderate, elevated; the prototype's repeats are merged.
const ASSESSMENT_CIV_WEIGHTS := [0.0, 0.35, 0.65]
const ASSESSMENT_NON_CIV_WEIGHTS := [0.85, 0.15, 0.0]
const RANGE_ERROR_MAX := 8  # Rolled from minus this to plus this.
const RANGE_HALF_WIDTH := 5
const RANGE_ESTIMATE_MIN := 1
const RANGE_ESTIMATE_MAX := 120
const CONFIDENCE_MODERATE_CHANCE := 0.25
const BEARING_PRIME := 999983
const BEARING_DEGREES := 360
const SECTOR_DEGREES := 45

# --- Archive (archive.md) ---

const NO_ACTION_COST := 0
const INACTION_THREATS_ADDED := 1

# --- Weapons and reconnaissance (weapons.md, reconnaissance.md) ---

const STEALTH_PROBE_BASE_COST := 30
const QUANTUM_SPY_BASE_COST := 51
const RELATIVISTIC_STRIKE_BASE_COST := 40
const DIMENSIONAL_COLLAPSE_BASE_COST := 200
const WEAPON_COST_DISTANCE_DIVISOR := 50.0
const WEAPON_COST_REDUCTION_MAX := 0.55  # MAX_COST_REDUCTION in research_and_upgrades.md.
const STEALTH_PROBE_BASE_EFFECTIVENESS := 60
const QUANTUM_SPY_BASE_EFFECTIVENESS := 80
const RELATIVISTIC_STRIKE_BASE_EFFECTIVENESS := 90
const DIMENSIONAL_COLLAPSE_BASE_EFFECTIVENESS := 100
const EFFECTIVENESS_POWERFUL := -30
const EFFECTIVENESS_ADVANCED := -20
const EFFECTIVENESS_FRAGILE := 25
const EFFECTIVENESS_SPY_HIVE_MIND := 0
const EFFECTIVENESS_MIN := 0
const EFFECTIVENESS_MAX := 100
const ANOMALY_WEAPON_COST := 99999
const ANOMALY_WEAPON_EFFECTIVENESS := 0
const HIT_ROLL_MIN := 1
const HIT_ROLL_MAX := 100
const COLLAPSE_STABILITY_DAMAGE_MIN := 5
const COLLAPSE_STABILITY_DAMAGE_MAX := 15
const COLLAPSE_STABILITY_DAMAGE_FLOOR := 1
const WEAPON_DETECTION_POWERFUL := 30
const WEAPON_DETECTION_CHANCE := 0.3
const WEAPON_DETECTION_NORMAL := 10
const IMPROVED_CLOAKING_DETECTION_MULTIPLIER := 0.9
const SECTOR_TRACE_TURNS := 5  # Live on the turn of the hit and the four after it.
const SECTOR_TRACE_DETECTION := 10  # For each live trace in the sector of a hit.
const STRIKE_HARMLESS_THREAT_CHANCE := 0.5  # That a hit on a harmless civilization is seen.
const FAILURE_THREAT_DETECTION := 20  # After a first miss of a strike.
const DESPERATION_FAILURE_DETECTION := 25
const FAILURE_WAIT_THREAT_CHANCE := 0.55
const FAILURE_WAIT_CIV_CHANCE := 0.35

# --- Research and upgrades (research_and_upgrades.md) ---

const GHOST_PROJECT_THREATS_ADDED := 1

# --- Internal security (internal_security.md) ---

const MAX_INTERNAL_STABILITY := 100
const STABILITY_PENALTY_THRESHOLD := 80  # Not the starting value, though equal to it.
const STABILITY_PENALTY_DIVISOR := 20.0
const SCRAMBLER_PENALTY_REDUCTION := 0.5  # Per level.
const STABILITY_DECAY_MIN := 1
const STABILITY_DECAY_MAX := 3
const STABILITY_DECAY_FIRST_TURN := 2
const SECRET_POLICE_DECAY_MIN := 0  # The decay while the secret police are active.
const SECRET_POLICE_DECAY_MAX := 1
const SCRAMBLER_COST := 75
const MAX_SCRAMBLER_LEVEL := 3
const SECRET_POLICE_COST := 150
const SECRET_POLICE_STABILITY_BONUS := 20
const INITIAL_RETRIEVAL_TEAMS := 1
const RETRIEVAL_TEAM_COST := 50
const RETRIEVAL_SUCCESS_CHANCE := 0.6
const RETRIEVAL_RESOURCES_MIN := 20
const RETRIEVAL_RESOURCES_MAX := 80
const DECOY_COST := 100
const EMERGENCY_TELEPORT_COST := 250
const EMERGENCY_TELEPORT_STABILITY_COST := 20

# --- Hunters (hunters.md) ---

const HUNTER_COUNTDOWN_STEP := 1
const HUNTER_EXPIRED_TURNS := 0  # Out of time at or below this.
const HUNTER_DECOYS_PER_ARRIVAL := 1  # Spent when a Hunter's time runs out.

# --- Anomalies (anomalies.md) ---

const GHOST_SIGNAL_WEIGHT := 0.5
const SPY_PROBE_WEIGHT := 0.4
const GHOST_SIGNAL_DISTANCE_MIN := 80
const GHOST_SIGNAL_DISTANCE_MAX := 150
const SPY_PROBE_DISTANCE_MIN := 1
const SPY_PROBE_DISTANCE_MAX := 5
const TOMB_WORLD_DISTANCE := 0
const GHOST_SIGNAL_RESOURCES_MIN := 100
const GHOST_SIGNAL_RESOURCES_MAX := 250
const SPY_PROBE_ATTACK_DETECTION := 15
const SPY_PROBE_CRISIS_CHANCE := 0.1
const SPY_PROBE_CONTACT_FAILURE_CHANCE := 0.7
const FIRST_CONTACT_UNIVERSE_STABILITY := 100
const TOMB_WORLD_DISASTER_CHANCE := 0.25
const TOMB_WORLD_DISASTER_STABILITY_LOSS := 50

# --- Known worlds (known_worlds.md) ---

const KNOWN_WORLD_GROWTH_CHANCE := 0.10
const KNOWN_WORLD_SHOUT_DETECTION := 1  # Each turn, for each advanced world.
const KNOWN_WORLD_RETURN_CHANCE := 0.50  # If at least one world is due.
const KNOWN_WORLD_ADVANCED_RETURN_CHANCE := 0.20  # If none is due but one is advanced.
const KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER := 1.25  # For strikes, from developing on.

# --- The frequency analyzer (analyzer.md) ---

## The spectrum of each signal type without noise, from the lowest frequency to the highest.
const SPECTRUM_PROFILES := {
	&"NATURAL": [45, 62, 38, 71, 55, 48, 66, 42, 58, 50],
	&"SIMPLE": [88, 18, 22, 20, 85, 15, 18, 22, 82, 20],
	&"COMPLEX": [35, 72, 40, 68, 45, 70, 38, 65, 42, 36],
	&"MATHEMATICAL": [15, 78, 12, 80, 14, 82, 16, 79, 13, 18],
	&"BROADCAST": [28, 38, 55, 62, 92, 60, 54, 40, 30, 25],
	&"REPEATING_ECHO": [90, 48, 28, 18, 12, 8, 6, 5, 5, 5],
}
# The noise is the base plus distance times factor over divisor, rounded down.
const SPECTRUM_NOISE_BASE := 12
const SPECTRUM_NOISE_DISTANCE_FACTOR := 3
const SPECTRUM_NOISE_DISTANCE_DIVISOR := 10
const SPECTRUM_BAND_MIN := 5
const SPECTRUM_BAND_MAX := 100

# --- The upgrade tree (research_and_upgrades.md, R2 and R3) ---

## Display names by category id, in display order.
const UPGRADE_CATEGORY_NAMES := {
	&"WEAPONS": "Weapons",
	&"DEFENSIVE": "Defensive",
	&"SPECIAL": "Special Projects",
}

## Titles by group id, in display order.
const UPGRADE_GROUP_TITLES := {
	&"QUANTUM_SPY": "Quantum",
	&"STEALTH_PROBE": "Stealth",
	&"RELATIVISTIC_STRIKE": "Relativistic",
	&"DIMENSIONAL_COLLAPSE": "Dimensional",
	&"CORE_SYSTEMS": "Core Systems",
	&"UNIQUE_SIGNALS": "Unique Signals",
}

## The sixteen upgrades, in display order. An upgrade is named by its group and
## id together. The price is in resources. A prerequisite is an id in the same group; every group counts
## &"BASIC" as owned. An effect that is missing here does nothing: 0 for
## cost_reduction and effectiveness_bonus, 1.0 for a multiplier, false for hidden.
const UPGRADE_TREE := [
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"LOGISTICS",
		"name": "Logistics", "price": 95,
		"prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"ADVANCED",
		"name": "Advanced", "price": 150,
		"prerequisite": &"BASIC", "effectiveness_bonus": 10,
		"tooltip": "Enhanced quantum arrays: +10% effectiveness, sharper intel.",
	},
	{
		"category": &"WEAPONS", "group": &"QUANTUM_SPY", "id": &"SINGULARITY",
		"name": "Singularity", "price": 400,
		"prerequisite": &"ADVANCED", "effectiveness_bonus": 20,
		"tooltip": "Singularity emitters: +20% effectiveness (stacks), elite suppression.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"LOGISTICS",
		"name": "Logistics", "price": 85,
		"prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Pre-positioned probe caches. Reduces Stealth Probe resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"CLOAKED",
		"name": "Cloaked", "price": 100,
		"prerequisite": &"BASIC", "effectiveness_bonus": 8,
		"tooltip": "Masked probes: +8% effectiveness, improved survey intel.",
	},
	{
		"category": &"WEAPONS", "group": &"STEALTH_PROBE", "id": &"PHANTOM",
		"name": "Phantom", "price": 300,
		"prerequisite": &"CLOAKED", "effectiveness_bonus": 15,
		"tooltip": "Phantom profile: +15% effectiveness (stacks), deep recon intel.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"LOGISTICS",
		"name": "Logistics", "price": 70,
		"prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Mass-driver prefetch lanes. Reduces Relativistic Strike resource cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"PRECISION",
		"name": "Precision", "price": 80,
		"prerequisite": &"BASIC", "effectiveness_bonus": 12, "detection_multiplier": 0.85,
		"tooltip": "Precision fire control: +12% strike effectiveness, −15% detection spike.",
	},
	{
		"category": &"WEAPONS", "group": &"RELATIVISTIC_STRIKE", "id": &"SILENT",
		"name": "Silent", "price": 200,
		"prerequisite": &"PRECISION", "effectiveness_bonus": 5, "detection_multiplier": 0.6,
		"tooltip": "Silent launch: +5% effectiveness (stacks), −40% detection on strikes.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"LOGISTICS",
		"name": "Logistics", "price": 120,
		"prerequisite": &"BASIC", "cost_reduction": 0.18,
		"tooltip": "Stabilized void projectors with reclaimed exotic matter. Reduces Dimensional Collapse cost by 18%.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"VOID",
		"name": "Void", "price": 200,
		"prerequisite": &"BASIC", "effectiveness_bonus": 12, "stability_multiplier": 0.85,
		"tooltip": "Void tuning: +12% effectiveness, −15% universe stability damage.",
	},
	{
		"category": &"WEAPONS", "group": &"DIMENSIONAL_COLLAPSE", "id": &"OBLIVION",
		"name": "Oblivion", "price": 500,
		"prerequisite": &"VOID", "effectiveness_bonus": 18, "stability_multiplier": 0.7,
		"tooltip": "Oblivion yield: +18% effectiveness (stacks), −30% stability damage.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"IMPROVED_CLOAKING",
		"name": "Improved Cloaking", "price": 200,
		"prerequisite": &"BASIC",
		"tooltip": "Reduces detection gained from offensive actions by 10%.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"ADVANCED_DECOYS",
		"name": "Advanced Decoys", "price": 250,
		"prerequisite": &"IMPROVED_CLOAKING",
		"tooltip": "Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.",
	},
	{
		"category": &"DEFENSIVE", "group": &"CORE_SYSTEMS", "id": &"EMERGENCY_TELEPORT",
		"name": "Emergency Teleport", "price": 600,
		"prerequisite": &"ADVANCED_DECOYS",
		"tooltip": "One-time emergency displacement — breaks Hunter lock at a cost in internal stability.",
	},
	{
		"category": &"SPECIAL", "group": &"UNIQUE_SIGNALS", "id": &"DECODE_GHOST_SIGNAL",
		"name": "Decode Ghost Signal", "price": 50,
		"prerequisite": &"BASIC", "hidden": true,
		"tooltip": "Decode the repeating echo from the destroyed system.",
	},
]
