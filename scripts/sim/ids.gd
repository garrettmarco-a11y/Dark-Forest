class_name Ids
extends RefCounted
## Every id the rules compare, and the words shown for each.
## An id is a StringName spelled as in hub/specs/. "None" is &"".
## A constant is named after its id. MODERATE is an id in two sets, so there the
## constant's name starts with the set.
## All of this is constant data: the arrays and dictionaries are read-only.

# --- Signals (signals.md R3) ---

const BLUE_SHIFT := &"BLUE_SHIFT"
const RED_SHIFT := &"RED_SHIFT"
const NEUTRAL := &"NEUTRAL"
## Anomalies only.
const ANOMALOUS := &"ANOMALOUS"

## The phases of ordinary signals.
const PHASES: Array[StringName] = [BLUE_SHIFT, RED_SHIFT, NEUTRAL]

const PHASE_NAMES: Dictionary[StringName, String] = {
	BLUE_SHIFT: "Blue shift (moving toward us)",
	RED_SHIFT: "Red shift (moving away)",
	NEUTRAL: "No significant shift",
	ANOMALOUS: "Anomalous",
}

const HABITABLE_PLANET := &"HABITABLE_PLANET"
const GAS_GIANT := &"GAS_GIANT"
const NEUTRON_STAR := &"NEUTRON_STAR"
const ROGUE_PLANET := &"ROGUE_PLANET"
const BINARY_SYSTEM := &"BINARY_SYSTEM"
## Anomalies only.
const EMPTY_SPACE := &"EMPTY_SPACE"
const NEAR_SYSTEM := &"NEAR_SYSTEM"
const SUBSPACE_ANOMALY := &"SUBSPACE_ANOMALY"

## The sources of ordinary signals.
const SOURCES: Array[StringName] = [
	HABITABLE_PLANET, GAS_GIANT, NEUTRON_STAR, ROGUE_PLANET, BINARY_SYSTEM,
]

const SOURCE_NAMES: Dictionary[StringName, String] = {
	HABITABLE_PLANET: "Habitable planet",
	GAS_GIANT: "Gas giant",
	NEUTRON_STAR: "Neutron star",
	ROGUE_PLANET: "Rogue planet",
	BINARY_SYSTEM: "Binary star system",
	EMPTY_SPACE: "Empty Space",
	NEAR_SYSTEM: "Near-System Object",
	SUBSPACE_ANOMALY: "Subspace Anomaly",
}

const NATURAL := &"NATURAL"
const SIMPLE := &"SIMPLE"
const COMPLEX := &"COMPLEX"
const MATHEMATICAL := &"MATHEMATICAL"
const BROADCAST := &"BROADCAST"
## Anomalies only.
const REPEATING_ECHO := &"REPEATING_ECHO"

## The signal types of ordinary signals.
const SIGNAL_TYPES: Array[StringName] = [NATURAL, SIMPLE, COMPLEX, MATHEMATICAL, BROADCAST]

const SIGNAL_TYPE_NAMES: Dictionary[StringName, String] = {
	NATURAL: "Natural phenomena",
	SIMPLE: "Simple repeating pattern",
	COMPLEX: "Complex modulation",
	MATHEMATICAL: "Mathematical sequences",
	BROADCAST: "Directed broadcast",
	REPEATING_ECHO: "Repeating Echo",
}

const TECHNOLOGICALLY_ADVANCED := &"TECHNOLOGICALLY_ADVANCED"
const HIVE_MIND := &"HIVE_MIND"
const NATURALLY_STEALTHY := &"NATURALLY_STEALTHY"
const AGGRESSIVE := &"AGGRESSIVE"
const FRAGILE := &"FRAGILE"

const TRAITS: Array[StringName] = [
	TECHNOLOGICALLY_ADVANCED, HIVE_MIND, NATURALLY_STEALTHY, AGGRESSIVE, FRAGILE,
]

const TRAIT_NAMES: Dictionary[StringName, String] = {
	TECHNOLOGICALLY_ADVANCED: "Technologically Advanced",
	HIVE_MIND: "Hive Mind",
	NATURALLY_STEALTHY: "Naturally Stealthy",
	AGGRESSIVE: "Aggressive",
	FRAGILE: "Fragile",
}

const N := &"N"
const NE := &"NE"
const E := &"E"
const SE := &"SE"
const S := &"S"
const SW := &"SW"
const W := &"W"
const NW := &"NW"

## The eighths of the sky, clockwise from the top of the map. The id is also the name shown.
const SECTORS: Array[StringName] = [N, NE, E, SE, S, SW, W, NW]

# --- Confidence and the technosignature estimate (signals.md R11, R12) ---

const HIGH := &"HIGH"
const CONFIDENCE_MODERATE := &"MODERATE"

const CONFIDENCES: Array[StringName] = [HIGH, CONFIDENCE_MODERATE]

const CONFIDENCE_NAMES: Dictionary[StringName, String] = {
	HIGH: "high",
	CONFIDENCE_MODERATE: "moderate",
}

const LOW := &"LOW"
const ESTIMATE_MODERATE := &"MODERATE"
const ELEVATED := &"ELEVATED"
const HUNTER := &"HUNTER"
const EVENT := &"EVENT"

const ESTIMATES: Array[StringName] = [LOW, ESTIMATE_MODERATE, ELEVATED, HUNTER, EVENT]

const ESTIMATE_NAMES: Dictionary[StringName, String] = {
	LOW: "low",
	ESTIMATE_MODERATE: "moderate",
	ELEVATED: "elevated",
	HUNTER: "anomalous — priority track",
	EVENT: "non-standard — manual review advised",
}

# --- Weapons and the failed-strike choice (weapons.md R2) ---

const STEALTH_PROBE := &"STEALTH_PROBE"
const QUANTUM_SPY := &"QUANTUM_SPY"
const RELATIVISTIC_STRIKE := &"RELATIVISTIC_STRIKE"
const DIMENSIONAL_COLLAPSE := &"DIMENSIONAL_COLLAPSE"

const WEAPONS: Array[StringName] = [
	STEALTH_PROBE, QUANTUM_SPY, RELATIVISTIC_STRIKE, DIMENSIONAL_COLLAPSE,
]

const WEAPON_LABELS: Dictionary[StringName, String] = {
	STEALTH_PROBE: "Stealth Probe",
	QUANTUM_SPY: "Quantum Spy",
	RELATIVISTIC_STRIKE: "Relativistic Strike",
	DIMENSIONAL_COLLAPSE: "Dimensional Collapse",
}

## The name used inside log messages. It differs from the button label.
const WEAPON_MESSAGE_NAMES: Dictionary[StringName, String] = {
	STEALTH_PROBE: "Stealth probe",
	QUANTUM_SPY: "Quantum spy device",
	RELATIVISTIC_STRIKE: "Relativistic strike",
	DIMENSIONAL_COLLAPSE: "Dimensional collapse",
}

const EMERGENCY_COLLAPSE := &"EMERGENCY_COLLAPSE"
const WAIT_IT_OUT := &"WAIT_IT_OUT"

const FAILURE_CHOICES: Array[StringName] = [EMERGENCY_COLLAPSE, WAIT_IT_OUT]

const FAILURE_CHOICE_LABELS: Dictionary[StringName, String] = {
	EMERGENCY_COLLAPSE: "Emergency Dimensional Collapse",
	WAIT_IT_OUT: "Wait It Out",
}

# --- Reconnaissance states (reconnaissance.md R3) ---

const UNUSED := &"UNUSED"
const FAILED := &"FAILED"
const SUCCEEDED := &"SUCCEEDED"

const RECON_STATES: Array[StringName] = [UNUSED, FAILED, SUCCEEDED]

# --- What comes after an action (weapons.md R13) ---

const PLAYER_ACTS := &"PLAYER_ACTS"
const CHOICE_PENDING := &"CHOICE_PENDING"
const NEXT_TURN := &"NEXT_TURN"
const GAME_OVER := &"GAME_OVER"

const OUTCOMES: Array[StringName] = [PLAYER_ACTS, CHOICE_PENDING, NEXT_TURN, GAME_OVER]

# --- Anomalies (anomalies.md R3 to R6) ---

const GHOST_SIGNAL := &"GHOST_SIGNAL"
const SPY_PROBE := &"SPY_PROBE"
const TOMB_WORLD := &"TOMB_WORLD"

const ANOMALY_TYPES: Array[StringName] = [GHOST_SIGNAL, SPY_PROBE, TOMB_WORLD]

const ANOMALY_NAMES: Dictionary[StringName, String] = {
	GHOST_SIGNAL: "Ghost Signal",
	SPY_PROBE: "Spy Probe",
	TOMB_WORLD: "Tomb World",
}

const INVESTIGATE := &"INVESTIGATE"
const IGNORE := &"IGNORE"
const ATTACK := &"ATTACK"
const CONTACT := &"CONTACT"
const DESTROY := &"DESTROY"

const ANOMALY_CHOICES: Array[StringName] = [INVESTIGATE, IGNORE, ATTACK, CONTACT, DESTROY]

const ANOMALY_CHOICE_LABELS: Dictionary[StringName, String] = {
	INVESTIGATE: "Investigate",
	IGNORE: "Ignore",
	ATTACK: "Attack",
	CONTACT: "Contact",
	DESTROY: "Destroy",
}

## The choices each anomaly type offers, in the order the buttons are shown.
const CHOICES_BY_ANOMALY: Dictionary[StringName, Array] = {
	GHOST_SIGNAL: [INVESTIGATE, IGNORE],
	SPY_PROBE: [ATTACK, IGNORE, CONTACT],
	TOMB_WORLD: [DESTROY, IGNORE, INVESTIGATE],
}

## For each anomaly type, its readout at each stage: the array index is the
## stage. Only the Ghost Signal has a stage 1. "source" and "type" are the texts
## after the two labels, and differ from the display names above.
const ANOMALY_READOUTS: Dictionary[StringName, Array] = {
	GHOST_SIGNAL: [
		{
			"source": "Empty Space",
			"type": "Complex, repeating echo",
			"paragraph": "A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger.",
		},
		{
			"source": "Destroyed System",
			"type": "Decaying Echo",
			"paragraph": "Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched.",
		},
	],
	SPY_PROBE: [
		{
			"source": "Near-System Object",
			"type": "Faint, repeating pattern",
			"paragraph": "A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile.",
		},
	],
	TOMB_WORLD: [
		{
			"source": "Subspace Anomaly",
			"type": "Gravitational Distortion",
			"paragraph": "A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky.",
		},
	],
}

# --- Known worlds (known_worlds.md R2 and R13) ---

const EMERGING := &"EMERGING"
const DEVELOPING := &"DEVELOPING"
const ADVANCED := &"ADVANCED"

## In the order a world goes through them.
const WORLD_STAGES: Array[StringName] = [EMERGING, DEVELOPING, ADVANCED]

const WORLD_STAGE_NAMES: Dictionary[StringName, String] = {
	EMERGING: "emerging",
	DEVELOPING: "developing",
	ADVANCED: "advanced",
}

const QUIET := &"QUIET"
const RETURNED := &"RETURNED"
const DESTROYED := &"DESTROYED"

const WORLD_STATUSES: Array[StringName] = [QUIET, RETURNED, DESTROYED]

# --- Marks on the galactic map (galactic_map.md R1) ---

# The other kinds are the three statuses above and HUNTER.

const STRUCK := &"STRUCK"
const SIGNAL := &"SIGNAL"

# --- What an action that ended the turn did (turn_report.md R2) ---

const HIT_THREAT := &"HIT_THREAT"
const HIT_HARMLESS := &"HIT_HARMLESS"
const HIT_NATURAL := &"HIT_NATURAL"
const HIT_HUNTER := &"HIT_HUNTER"
const COLLAPSE_MISSED := &"COLLAPSE_MISSED"
const WAITED := &"WAITED"
const NO_ACTION := &"NO_ACTION"
const NO_ACTION_RETURNED := &"NO_ACTION_RETURNED"
const NO_ACTION_HUNTER := &"NO_ACTION_HUNTER"
const GHOST_INVESTIGATED := &"GHOST_INVESTIGATED"
const GHOST_IGNORED := &"GHOST_IGNORED"
const PROBE_ATTACKED := &"PROBE_ATTACKED"
const PROBE_IGNORED := &"PROBE_IGNORED"
const PROBE_CONTACTED := &"PROBE_CONTACTED"
const TOMB_DESTROYED := &"TOMB_DESTROYED"
const TOMB_DISASTER := &"TOMB_DISASTER"
const TOMB_IGNORED := &"TOMB_IGNORED"
const TELEPORTED := &"TELEPORTED"

const TURN_RESULTS: Array[StringName] = [
	HIT_THREAT, HIT_HARMLESS, HIT_NATURAL, HIT_HUNTER, COLLAPSE_MISSED, WAITED,
	NO_ACTION, NO_ACTION_RETURNED, NO_ACTION_HUNTER,
	GHOST_INVESTIGATED, GHOST_IGNORED, PROBE_ATTACKED, PROBE_IGNORED, PROBE_CONTACTED,
	TOMB_DESTROYED, TOMB_DISASTER, TOMB_IGNORED, TELEPORTED,
]

# --- Endings (turn_and_endings.md R6) ---

const MISSION_COMPLETE := &"MISSION_COMPLETE"
const DETECTED := &"DETECTED"
const UNIVERSE_COLLAPSE := &"UNIVERSE_COLLAPSE"
const FIRST_CONTACT := &"FIRST_CONTACT"
const NEW_PATH := &"NEW_PATH"

## The first three are in the order the ending check tests them.
const ENDINGS: Array[StringName] = [
	MISSION_COMPLETE, DETECTED, UNIVERSE_COLLAPSE, FIRST_CONTACT, NEW_PATH,
]

const ENDING_DETAILS: Dictionary[StringName, Dictionary] = {
	MISSION_COMPLETE: {
		"title": "Mission Complete",
		"body": "All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
		"log_line": "VICTORY! All imminent threats neutralized.",
		"victory": true,
	},
	DETECTED: {
		"title": "Detected",
		"body": "A superior civilization has fixed your coordinates. There is no second chance in the dark.",
		"log_line": "DISASTER! A powerful civilization has detected you!",
		"victory": false,
	},
	UNIVERSE_COLLAPSE: {
		"title": "Universe Collapse",
		"body": "Too many dimensional wounds. Reality unraveled — everyone loses.",
		"log_line": "UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.",
		"victory": false,
	},
	FIRST_CONTACT: {
		"title": "First Contact",
		"body": "The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
		"log_line": "FIRST CONTACT! The probe responds with a message of peace.",
		"victory": true,
	},
	NEW_PATH: {
		"title": "A New Path",
		"body": "The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
		"log_line": "A NEW PATH... Your teams retrieve the data core.",
		"victory": true,
	},
}
