class_name TurnFacts
extends RefCounted
## What one finished turn did, as plain values (hub/specs/turn_report.md R3). The rule
## that carries out the action sets the result, the weapon and the designation; Game sets
## the rest. What does not apply is &"", "" or 0.
## Never add what a spared signal was: the player is not told.

## An id from Ids.TURN_RESULTS.
var result: StringName = &""
## The strike that hit, or EMERGENCY_COLLAPSE for the emergency collapse, hit or missed.
var weapon: StringName = &""
## The strike whose miss was still waiting for a choice when the action was made.
var missed_weapon: StringName = &""
## Of the returning world, for NO_ACTION_RETURNED only.
var designation: String = ""

# When the player got the turn, and when they got the next one. Not rounded.
var resources_before: float = 0.0
var resources_after: float = 0.0
var detection_before: float = 0.0
var detection_after: float = 0.0
var threats_before: int = 0
var threats_after: int = 0

## The number of known worlds that broadcast at the start of the next turn.
var broadcasting: int = 0
