class_name GameState
extends RefCounted
## The whole state of a run, and nothing else (hub/specs/turn_and_endings.md, R2).
## The rules in the other files of scripts/sim/ read and change it.
## Ids are StringNames and "none" is &"". An upgrade is [group_id, upgrade_id]
## and "none" is [].

var turn: int
var resources: float
var detection: float
var threats_remaining: int
var universe_stability: int

var current_signal: RefCounted
var current_estimate: StringName
var active_event: RefCounted

## A set: the keys are arrays of ids, which compare by value.
var archive: Dictionary
## The civilizations left alone, each a KnownWorld, in the order they were added.
var known_worlds: Array
## The civilizations a strike destroyed on first contact, in the order struck. Each entry is
## {"bearing": int, "distance": int, "turn": int}. Only for the galactic map: no rule may
## read it.
var struck_worlds: Array
## The traces that strikes left, in the order made, faded ones included. Each entry is
## {"sector": an id from Ids.SECTORS, "turn": int}. SectorTraces tells which are live.
var sector_traces: Array[Dictionary]
var confirmed_strikes: int
var failure_choice_pending: bool
var failed_weapon: StringName  ## A weapon id, not a label.
## Weapon id to &"UNUSED", &"FAILED" or &"SUCCEEDED".
var recon_states: Dictionary
# About the signal on the scope.
var analyzer_attempts_left: int
var analyzer_verified: bool

var hunter_active: bool
var hunter_signal: RefCounted
var hunter_turns_remaining: int

var current_research: Array
var research_progress: int
var research_queue: Array
# Sets, keyed by upgrade.
var owned_upgrades: Dictionary
var revealed_upgrades: Dictionary

var internal_stability: int
var scrambler_level: int
var secret_police_active: bool
var retrieval_teams: int
var decoys: int
var teleport_used: bool

var game_over: bool
var ending: StringName
var ending_title: String
var ending_body: String
var ending_victory: bool

## Oldest first. Each entry is {"turn": int, "message": String}.
var log_entries: Array


func _init() -> void:
	reset()


## Puts every field back to its value before turn 1. Does not start turn 1.
func reset() -> void:
	turn = 0
	resources = Balance.INITIAL_RESOURCES
	detection = Balance.INITIAL_DETECTION_LEVEL
	threats_remaining = Balance.INITIAL_THREATS
	universe_stability = Balance.INITIAL_UNIVERSE_STABILITY

	current_signal = null
	current_estimate = &""
	active_event = null

	archive = {}
	known_worlds = []
	struck_worlds = []
	sector_traces = []
	confirmed_strikes = 0
	failure_choice_pending = false
	failed_weapon = &""
	recon_states = {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"}
	analyzer_attempts_left = Balance.DECIPHER_ATTEMPTS_PER_SIGNAL
	analyzer_verified = false

	hunter_active = false
	hunter_signal = null
	hunter_turns_remaining = 0

	current_research = []
	research_progress = 0
	research_queue = []
	owned_upgrades = {}
	revealed_upgrades = {}

	internal_stability = Balance.INITIAL_INTERNAL_STABILITY
	scrambler_level = 0
	secret_police_active = false
	retrieval_teams = Balance.INITIAL_RETRIEVAL_TEAMS
	decoys = 0
	teleport_used = false

	game_over = false
	ending = &""
	ending_title = ""
	ending_body = ""
	ending_victory = false

	log_entries = []


## Adds a plain-text entry to the log, under the current turn number.
func add_log(message: String) -> void:
	log_entries.append({"turn": turn, "message": message})


## Adds to detection, up to the maximum.
func raise_detection(amount: float) -> void:
	detection = minf(detection + amount, Balance.MAX_DETECTION_LEVEL)


## The whole state by field name, as copies that later changes do not reach.
func snapshot() -> Dictionary:
	var result := {}
	for property in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			result[property["name"]] = _copy(get(property["name"]))
	return result


## An object without to_dict() has no plain form and is kept as it is.
static func _copy(value: Variant) -> Variant:
	if value is Dictionary:
		var dictionary := {}
		for key in value:
			dictionary[_copy(key)] = _copy(value[key])
		return dictionary
	if value is Array:
		var array := []
		for item in value:
			array.append(_copy(item))
		return array
	if value is Object and value.has_method("to_dict"):
		return _copy(value.to_dict())
	return value
