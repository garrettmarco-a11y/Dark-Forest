class_name Research
extends RefCounted
## The rules for researching and buying upgrades
## (hub/specs/research_and_upgrades.md, R5 to R9, R11 and R13).
## An upgrade is [group_id, upgrade_id] and "none" is []. Nothing here uses chance.
## What a bought upgrade does to a weapon is not decided here.

# --- Why an action is refused; &"" means it is allowed (R6, R9) ---

const GAME_OVER := &"GAME_OVER"
const UNKNOWN_UPGRADE := &"UNKNOWN_UPGRADE"
const HIDDEN := &"HIDDEN"  # Also a state.
const ALREADY_BOUGHT := &"ALREADY_BOUGHT"
const ALREADY_RESEARCHED := &"ALREADY_RESEARCHED"
const ALREADY_QUEUED := &"ALREADY_QUEUED"
const NOT_RESEARCHED := &"NOT_RESEARCHED"
const PREREQUISITE_NOT_BOUGHT := &"PREREQUISITE_NOT_BOUGHT"
const NOT_ENOUGH_RESEARCH_POINTS := &"NOT_ENOUGH_RESEARCH_POINTS"
const NOT_ENOUGH_UPGRADE_POINTS := &"NOT_ENOUGH_UPGRADE_POINTS"

# --- The other states of an upgrade (R11) ---

const BOUGHT := &"BOUGHT"
const READY_TO_BUY := &"READY_TO_BUY"
const UNLOCKED_NEEDS_PREREQUISITE := &"UNLOCKED_NEEDS_PREREQUISITE"
const IN_RESEARCH := &"IN_RESEARCH"
const NEEDS_PREREQUISITE := &"NEEDS_PREREQUISITE"
const NOT_ENOUGH_RP := &"NOT_ENOUGH_RP"
const AVAILABLE := &"AVAILABLE"

## Every group counts this as bought. It is not an upgrade.
const BASIC := &"BASIC"
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

# --- Log lines ---

const QUEUED_MESSAGE := "Queued research: %s"
const COMPLETE_MESSAGE := "Research complete: %s. Ready to purchase."
const PURCHASED_MESSAGE := "Purchased upgrade: %s"
const TOO_FEW_RP_MESSAGE := "Not enough research points!"
const TOO_FEW_UP_MESSAGE := "Not enough Upgrade Points to purchase this."
const NEMESIS_MESSAGE := "The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked."


## The tree's entry, which is read-only, or an empty dictionary if there is none.
static func upgrade_data(upgrade: Array) -> Dictionary:
	for data: Dictionary in Balance.UPGRADE_TREE:
		if [data["group"], data["id"]] == upgrade:
			return data
	return {}


static func is_bought(state: GameState, upgrade: Array) -> bool:
	if state.bought_upgrades.has(upgrade):
		return true
	return upgrade.size() == 2 and [upgrade[1]] == [BASIC] \
			and Balance.UPGRADE_GROUP_TITLES.has(upgrade[0])


## Whether the upgrade is one the player may not know of yet.
static func is_hidden(state: GameState, upgrade: Array) -> bool:
	return upgrade_data(upgrade).get("hidden", false) and not state.revealed_upgrades.has(upgrade)


# --- Queueing research (R6) ---

## Why queue_research would refuse now, or &"".
static func queue_refusal(state: GameState, upgrade: Array) -> StringName:
	var refusal := _common_refusal(state, upgrade)
	if refusal != &"":
		return refusal
	if state.unlocked_upgrades.has(upgrade):
		return ALREADY_RESEARCHED
	if _is_in_research(state, upgrade):
		return ALREADY_QUEUED
	if not _is_prerequisite_bought(state, upgrade):
		return PREREQUISITE_NOT_BOUGHT
	if state.research_points < upgrade_data(upgrade)["research_cost"]:
		return NOT_ENOUGH_RESEARCH_POINTS
	return &""


## Pays for the research and puts it in the queue. It starts at once if nothing
## else is in progress.
static func queue_research(state: GameState, upgrade: Array) -> StringName:
	var refusal := queue_refusal(state, upgrade)
	if refusal != &"":
		if refusal == NOT_ENOUGH_RESEARCH_POINTS:
			state.add_log(TOO_FEW_RP_MESSAGE)
		return Ids.PLAYER_ACTS
	var data := upgrade_data(upgrade)
	# A copy, so that the caller's array stays the caller's.
	state.research_queue.append(upgrade.duplicate())
	state.research_points -= data["research_cost"]
	if state.current_research.is_empty():
		_start_next(state)
	state.add_log(QUEUED_MESSAGE % data["name"])
	return Ids.PLAYER_ACTS


# --- Buying (R9) ---

## Why buy_upgrade would refuse now, or &"".
static func buy_refusal(state: GameState, upgrade: Array) -> StringName:
	var refusal := _common_refusal(state, upgrade)
	if refusal != &"":
		return refusal
	if not state.unlocked_upgrades.has(upgrade):
		return NOT_RESEARCHED
	if not _is_prerequisite_bought(state, upgrade):
		return PREREQUISITE_NOT_BOUGHT
	if state.upgrade_points < upgrade_data(upgrade)["upgrade_cost"]:
		return NOT_ENOUGH_UPGRADE_POINTS
	return &""


static func buy_upgrade(state: GameState, upgrade: Array) -> StringName:
	var refusal := buy_refusal(state, upgrade)
	if refusal != &"":
		if refusal == NOT_ENOUGH_UPGRADE_POINTS:
			state.add_log(TOO_FEW_UP_MESSAGE)
		return Ids.PLAYER_ACTS
	var data := upgrade_data(upgrade)
	state.upgrade_points -= data["upgrade_cost"]
	state.bought_upgrades[upgrade.duplicate()] = true
	state.add_log(PURCHASED_MESSAGE % data["name"])
	if upgrade == GHOST_PROJECT:
		state.add_log(NEMESIS_MESSAGE)
		state.threats_remaining += Balance.GHOST_PROJECT_THREATS_ADDED
	return Ids.PLAYER_ACTS


# --- Once a turn, and once a game ---

## The research step of a new turn (R7). The turn's income is not added here.
static func advance(state: GameState) -> void:
	if state.current_research.is_empty():
		return
	state.research_progress += 1
	if state.research_progress < Balance.RESEARCH_COMPLETION_TURNS:
		return
	var completed := state.current_research
	state.unlocked_upgrades[completed] = true
	_start_next(state)
	state.add_log(COMPLETE_MESSAGE % upgrade_data(completed)["name"])


## Shows "Decode Ghost Signal" for the rest of this game (R13).
static func reveal_ghost_project(state: GameState) -> void:
	state.revealed_upgrades[GHOST_PROJECT.duplicate()] = true


# --- What the interface shows (R11) ---

## One of the eight states, or &"" if there is no such upgrade.
static func upgrade_state(state: GameState, upgrade: Array) -> StringName:
	var data := upgrade_data(upgrade)
	if data.is_empty():
		return &""
	if is_hidden(state, upgrade):
		return HIDDEN
	if is_bought(state, upgrade):
		return BOUGHT
	var prerequisite_bought := _is_prerequisite_bought(state, upgrade)
	if state.unlocked_upgrades.has(upgrade):
		return READY_TO_BUY if prerequisite_bought else UNLOCKED_NEEDS_PREREQUISITE
	if _is_in_research(state, upgrade):
		return IN_RESEARCH
	if not prerequisite_bought:
		return NEEDS_PREREQUISITE
	if state.research_points < data["research_cost"]:
		return NOT_ENOUGH_RP
	return AVAILABLE


## The upgrade in progress, or [].
static func current_research(state: GameState) -> Array:
	return state.current_research.duplicate()


## Turns of progress on the upgrade in progress; 0 if there is none.
static func research_progress(state: GameState) -> int:
	return state.research_progress


## How many turns each upgrade takes.
static func research_turns() -> int:
	return Balance.RESEARCH_COMPLETION_TURNS


## The upgrades that are waiting, in order, without the one in progress.
static func research_queue(state: GameState) -> Array:
	return state.research_queue.duplicate(true)


# --- Shared parts ---

## The checks that both actions begin with, in the same order.
static func _common_refusal(state: GameState, upgrade: Array) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if upgrade_data(upgrade).is_empty():
		return UNKNOWN_UPGRADE
	if is_hidden(state, upgrade):
		return HIDDEN
	if is_bought(state, upgrade):
		return ALREADY_BOUGHT
	return &""


static func _is_in_research(state: GameState, upgrade: Array) -> bool:
	return state.current_research == upgrade or state.research_queue.has(upgrade)


## Only for an upgrade that is in the tree.
static func _is_prerequisite_bought(state: GameState, upgrade: Array) -> bool:
	return is_bought(state, [upgrade[0], upgrade_data(upgrade)["prerequisite"]])


## Makes the first of the queue the item in progress, or none if nothing waits.
static func _start_next(state: GameState) -> void:
	state.current_research = [] if state.research_queue.is_empty() else state.research_queue.pop_front()
	state.research_progress = 0
