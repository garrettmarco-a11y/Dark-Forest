class_name Endings
extends RefCounted
## The six ways a run ends, and the ending check (hub/specs/turn_and_endings.md, R6).


## Ends the game with an id from Ids.ENDINGS. The ending's line is the last of the
## run. Does nothing if the game is already over.
static func finish(state: GameState, ending_id: StringName) -> void:
	if state.game_over:
		return
	var details: Dictionary = Ids.ENDING_DETAILS[ending_id]
	state.game_over = true
	state.ending = ending_id
	state.ending_title = details["title"]
	state.ending_body = details["body"]
	state.ending_victory = details["victory"]
	state.failure_choice_pending = false
	state.failed_weapon = &""
	state.add_log(details["log_line"])


## The ending check: the first condition that holds ends the game. Returns whether
## the game is over.
static func check(state: GameState) -> bool:
	if state.game_over:
		return true
	if state.threats_remaining <= Balance.VICTORY_THREATS:
		finish(state, Ids.MISSION_COMPLETE)
	elif state.detection >= Balance.MAX_DETECTION_LEVEL:
		finish(state, Ids.DETECTED)
	elif state.resources < Balance.EXHAUSTED_RESOURCES:
		finish(state, Ids.RESOURCES_EXHAUSTED)
	elif state.universe_stability <= Balance.COLLAPSE_UNIVERSE_STABILITY:
		finish(state, Ids.UNIVERSE_COLLAPSE)
	return state.game_over
