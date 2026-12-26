class_name Hunters
extends RefCounted
## The Hunter's part of a turn: tracking, running out of time and arrival
## (hub/specs/hunters.md R3 to R7). The turn order calls each step in its place.


## Lowers the active Hunter's countdown (R5) and puts it on the scope. If its time has
## run out, a decoy sends it away instead (R7) and the turn is then as one without a
## Hunter. No roll.
static func continue_tracking(state: GameState) -> void:
	if not state.hunter_active:
		return
	state.hunter_turns_remaining -= Balance.HUNTER_COUNTDOWN_STEP
	if _is_out_of_time(state) and state.decoys > 0:
		state.decoys -= Balance.HUNTER_DECOYS_PER_ARRIVAL
		remove(state)
		state.add_log("A decoy was destroyed, saving you from the Hunter's attack!")
		return
	state.current_signal = state.hunter_signal


## The Hunter finds the post if its countdown has run out and no decoy sent it away
## (R7). It stays on the scope. The ending check later in the turn ends the game.
static func run_out_of_time(state: GameState) -> void:
	if not state.hunter_active or not _is_out_of_time(state):
		return
	state.add_log("FAILURE! The Hunter tracked you down!")
	state.raise_detection(Balance.MAX_DETECTION_LEVEL)
	state.hunter_active = false


## A Hunter may take the place of what is on the scope (R3). The estimate stays the
## replaced signal's, and an anomaly goes on waiting for its choice (R4).
static func maybe_arrive(state: GameState, rng: RandomNumberGenerator) -> void:
	if state.hunter_active or state.detection < Balance.HUNTER_SPAWN_THRESHOLD:
		return
	if rng.randf() >= Balance.HUNTER_SPAWN_CHANCE:
		return
	state.hunter_active = true
	state.hunter_signal = Signals.generate_hunter(rng)
	state.hunter_turns_remaining = Balance.HUNTER_DURATION_TURNS
	state.add_log("WARNING! Your activity has attracted a HUNTER! It will track you for %d turns."
			% Balance.HUNTER_DURATION_TURNS)
	state.current_signal = state.hunter_signal


## No Hunter is tracking the post any more. What is on the scope stays there.
static func remove(state: GameState) -> void:
	state.hunter_active = false
	state.hunter_signal = null
	state.hunter_turns_remaining = 0


static func _is_out_of_time(state: GameState) -> bool:
	return state.hunter_turns_remaining <= Balance.HUNTER_EXPIRED_TURNS
