class_name Research
extends RefCounted
## The rules for researching upgrades
## (hub/specs/research_and_upgrades.md, R5 to R8, R11 and R13).
## An upgrade is [group_id, upgrade_id] and "none" is []. Nothing here uses chance.
## What an owned upgrade does to a weapon is not decided here.

# --- Why queueing is refused; &"" means it is allowed (R6) ---

const GAME_OVER := &"GAME_OVER"
const UNKNOWN_UPGRADE := &"UNKNOWN_UPGRADE"
const HIDDEN := &"HIDDEN"  # Also a state.
const ALREADY_OWNED := &"ALREADY_OWNED"
const ALREADY_QUEUED := &"ALREADY_QUEUED"
const PREREQUISITE_NOT_OWNED := &"PREREQUISITE_NOT_OWNED"
const NOT_ENOUGH_RESOURCES := &"NOT_ENOUGH_RESOURCES"

# --- The other states of an upgrade (R11) ---

const OWNED := &"OWNED"
const IN_PROGRESS := &"IN_PROGRESS"
const QUEUED := &"QUEUED"
const NEEDS_PREREQUISITE := &"NEEDS_PREREQUISITE"
const CANNOT_AFFORD := &"CANNOT_AFFORD"
const AVAILABLE := &"AVAILABLE"

## Every group counts this as owned. It is not an upgrade.
const BASIC := &"BASIC"
const BASIC_NAME := "Basic"
const GHOST_PROJECT := [&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]

# --- Log lines ---

const QUEUED_MESSAGE := "Queued research: %s"
const TOO_FEW_RESOURCES_MESSAGE := "Not enough resources to research this."
const COMPLETE_MESSAGE := "Research complete: %s."
const NEMESIS_MESSAGE := "The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked."


## The tree's entry, which is read-only, or an empty dictionary if there is none.
static func upgrade_data(upgrade: Array) -> Dictionary:
	for data: Dictionary in Balance.UPGRADE_TREE:
		if [data["group"], data["id"]] == upgrade:
			return data
	return {}


static func is_owned(state: GameState, upgrade: Array) -> bool:
	if state.owned_upgrades.has(upgrade):
		return true
	return upgrade.size() == 2 and [upgrade[1]] == [BASIC] \
			and Balance.UPGRADE_GROUP_TITLES.has(upgrade[0])


## Whether the upgrade is one the player may not know of yet.
static func is_hidden(state: GameState, upgrade: Array) -> bool:
	return upgrade_data(upgrade).get("hidden", false) and not state.revealed_upgrades.has(upgrade)


# --- Queueing research (R6) ---

## Why queue_research would refuse now, or &"".
static func queue_refusal(state: GameState, upgrade: Array) -> StringName:
	if state.game_over or state.turn < 1:
		return GAME_OVER
	if upgrade_data(upgrade).is_empty():
		return UNKNOWN_UPGRADE
	if is_hidden(state, upgrade):
		return HIDDEN
	if is_owned(state, upgrade):
		return ALREADY_OWNED
	if state.current_research == upgrade or state.research_queue.has(upgrade):
		return ALREADY_QUEUED
	if not _is_prerequisite_owned(state, upgrade):
		return PREREQUISITE_NOT_OWNED
	if not _can_afford(state, upgrade):
		return NOT_ENOUGH_RESOURCES
	return &""


## Pays the price and puts the upgrade in the queue. Its research starts at once if
## nothing else is in progress. Nothing is ever refunded.
static func queue_research(state: GameState, upgrade: Array) -> StringName:
	var refusal := queue_refusal(state, upgrade)
	if refusal != &"":
		if refusal == NOT_ENOUGH_RESOURCES:
			state.add_log(TOO_FEW_RESOURCES_MESSAGE)
		return Ids.PLAYER_ACTS
	var data := upgrade_data(upgrade)
	# A copy, so that the caller's array stays the caller's.
	state.research_queue.append(upgrade.duplicate())
	state.resources -= data["price"]
	if state.current_research.is_empty():
		_start_next(state)
	state.add_log(QUEUED_MESSAGE % data["name"])
	return Ids.PLAYER_ACTS


# --- An advance, and once a game ---

## Takes one turn off the project in progress (R7). The research step of a new turn does
## this, and so does a right answer on the frequency analyzer, in the middle of a turn. A
## project that finishes is owned from here on. No income is added and no ending checked.
static func advance(state: GameState) -> void:
	if state.current_research.is_empty():
		return
	state.research_progress += 1
	if state.research_progress < Balance.RESEARCH_COMPLETION_TURNS:
		return
	var completed := state.current_research
	state.owned_upgrades[completed] = true
	_start_next(state)
	state.add_log(COMPLETE_MESSAGE % upgrade_data(completed)["name"])
	if completed == GHOST_PROJECT:
		state.add_log(NEMESIS_MESSAGE)
		state.threats_remaining += Balance.GHOST_PROJECT_THREATS_ADDED


## Shows "Decode Ghost Signal" for the rest of this game (R13).
static func reveal_ghost_project(state: GameState) -> void:
	state.revealed_upgrades[GHOST_PROJECT.duplicate()] = true


# --- What the interface shows (R11) ---

## One of the seven states, or &"" if there is no such upgrade.
static func upgrade_state(state: GameState, upgrade: Array) -> StringName:
	if upgrade_data(upgrade).is_empty():
		return &""
	if is_hidden(state, upgrade):
		return HIDDEN
	if is_owned(state, upgrade):
		return OWNED
	if state.current_research == upgrade:
		return IN_PROGRESS
	if state.research_queue.has(upgrade):
		return QUEUED
	if not _is_prerequisite_owned(state, upgrade):
		return NEEDS_PREREQUISITE
	if not _can_afford(state, upgrade):
		return CANNOT_AFFORD
	return AVAILABLE


## The values shown beside the state: "name", "price", "prerequisite_name" and
## "turns_left", which is 0 unless the state is IN_PROGRESS. Empty if there is no
## such upgrade.
static func upgrade_values(state: GameState, upgrade: Array) -> Dictionary:
	var data := upgrade_data(upgrade)
	if data.is_empty():
		return {}
	var prerequisite: StringName = data["prerequisite"]
	return {
		"name": data["name"],
		"price": data["price"],
		"prerequisite_name": BASIC_NAME if prerequisite == BASIC \
				else upgrade_data([upgrade[0], prerequisite])["name"],
		"turns_left": Balance.RESEARCH_COMPLETION_TURNS - state.research_progress \
				if upgrade_state(state, upgrade) == IN_PROGRESS else 0,
	}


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

## Only for an upgrade that is in the tree.
static func _is_prerequisite_owned(state: GameState, upgrade: Array) -> bool:
	return is_owned(state, [upgrade[0], upgrade_data(upgrade)["prerequisite"]])


## Only for an upgrade that is in the tree. Exactly the price is enough.
static func _can_afford(state: GameState, upgrade: Array) -> bool:
	return state.resources >= upgrade_data(upgrade)["price"]


## Makes the first of the queue the item in progress, or none if nothing waits.
static func _start_next(state: GameState) -> void:
	state.current_research = [] if state.research_queue.is_empty() else state.research_queue.pop_front()
	state.research_progress = 0
