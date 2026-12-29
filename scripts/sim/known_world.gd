class_name KnownWorld
extends RefCounted
## One civilization the player left alone (hub/specs/known_worlds.md R2). Plain data:
## the rules that change it are in known_worlds.gd.

## Counts from 1. The record with number n is at index n - 1 of GameState.known_worlds.
var number: int = 0
## A copy of the signal as it was when the world was added. Never changed.
var signal_data := SignalData.new()
var first_turn: int = 0
var last_seen_turn: int = 0
## An id from Ids.WORLD_STAGES. The player knows only seen_stage, and that only of a
## world that has returned.
var stage: StringName = Ids.EMERGING
var seen_stage: StringName = Ids.EMERGING
## 0 while the world is not destroyed.
var destroyed_turn: int = 0
## The distance as the player last read it, for the galactic map only: no rule reads it.
## Not the true one, which is signal_data.distance.
var read_distance: int = 0


func designation() -> String:
	return "KW-%02d" % number


## Whether the world can still grow, broadcast and return.
func is_living_threat() -> bool:
	return signal_data.is_threat and destroyed_turn == 0


## Whether the world has something new to show: it has developed since it was last seen.
func is_due() -> bool:
	return is_living_threat() and stage != seen_stage


## Every field by name. The result does not follow later changes to the record.
func to_dict() -> Dictionary:
	return {
		"number": number,
		"signal_data": signal_data.to_dict(),
		"first_turn": first_turn,
		"last_seen_turn": last_seen_turn,
		"stage": stage,
		"seen_stage": seen_stage,
		"destroyed_turn": destroyed_turn,
		"read_distance": read_distance,
	}
