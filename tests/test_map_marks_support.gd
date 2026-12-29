extends "res://tests/test_known_worlds_support.gd"
## What the tests of MapMarks share: the states and checks of hub/specs/galactic_map.md,
## "How to test". Holds no tests; the files that do extend it. Bearings are never written as
## numbers: they are compared with those of the signal.

const PROBE := &"STEALTH_PROBE"
const SPY := &"QUANTUM_SPY"

## The keys of R1 with the type of each value. "distance" is a float for a Hunter.
const KEY_TYPES := {
	"kind": TYPE_STRING_NAME, "bearing": TYPE_INT, "sector": TYPE_STRING_NAME,
	"distance": TYPE_INT, "sharp": TYPE_BOOL, "low": TYPE_INT, "high": TYPE_INT,
	"stage": TYPE_STRING_NAME, "turn": TYPE_INT, "turns_left": TYPE_INT,
	"designation": TYPE_STRING, "world": TYPE_DICTIONARY,
}


## An entry with the twelve keys, those not given with the value of the last column of R1.
func _entry(kind: StringName, bearing: int, sector: StringName, given: Dictionary) -> Dictionary:
	var entry := {
		"kind": kind, "bearing": bearing, "sector": sector, "distance": 0, "sharp": true,
		"low": 0, "high": 0, "stage": &"", "turn": 0, "turns_left": 0, "designation": "",
		"world": {},
	}
	entry.merge(given, true)
	return entry


## The same with the bearing and the sector of the signal.
func _entry_of(kind: StringName, target: SignalData, given: Dictionary) -> Dictionary:
	return _entry(kind, target.bearing(), target.sector(), given)


## The entry of the signal on the scope while its range is not verified.
func _stretched(target: SignalData, low: int, high: int, designation := "") -> Dictionary:
	return _entry_of(&"SIGNAL", target,
			{"sharp": false, "low": low, "high": high, "designation": designation})


## Compares every value of every entry, and their order.
func _check_entries(problems: Array, label: String, state: GameState, expected: Array) -> void:
	var got := MapMarks.entries(state)
	_same(problems, "%s: kinds" % label, _kinds(got), _kinds(expected))
	if got.size() != expected.size():
		return
	for i in got.size():
		_same(problems, "%s: keys of %d" % [label, i], got[i].size(), expected[i].size())
		for key in expected[i]:
			_same(problems, "%s: %s of %d" % [label, key, i], got[i].get(key), expected[i][key])


func _kinds(entries: Array) -> Array:
	return entries.map(func(entry: Dictionary) -> StringName: return entry["kind"])


## The entry of the Known Worlds panel with this designation.
func _panel_entry(state: GameState, designation: String) -> Dictionary:
	for entry in KnownWorlds.panel_entries(state):
		if entry["designation"] == designation:
			return entry
	return {}


## T with this distance and range error.
func _threat_at(distance: int, range_error: int) -> SignalData:
	var target := _threat()
	target.distance = distance
	target.range_error = range_error
	return target


## A Hunter begins to track the post and takes the place of what is on the scope.
func _put_hunter(state: GameState, target: SignalData, turns_left: int) -> void:
	state.hunter_active = true
	state.hunter_signal = target
	state.hunter_turns_remaining = turns_left
	state.current_signal = target


## A generator that will make these draws. If no seed gives them, that is a problem.
func _giving(problems: Array, draws: Array) -> RandomNumberGenerator:
	var rng := Helpers.rng_for(draws)
	if rng == null:
		problems.append("no seed gives %s" % [draws])
		return _rng(1)
	return rng


## The state of T2: two struck worlds, KW-01 and KW-04 quiet, KW-02 returned, KW-03
## destroyed, KW-05 on the scope again, and a Hunter. The panel lists the worlds in another
## order than the map.
# SPEC GAP: T2: it asks for all six kinds at once, but an active Hunter is always on the
# scope itself ("Setting up"), so SIGNAL and HUNTER cannot come together in play. Here the
# Hunter is active while the returning world stays on the scope.
func _all_kinds() -> GameState:
	var state := _state()
	state.struck_worlds = [
		{"bearing": 200, "distance": 65, "turn": 3}, {"bearing": 10, "distance": 40, "turn": 4},
	]
	_add(state, _threat(), &"EMERGING", 5)
	_add_seen(state, &"DEVELOPING", 6)
	_add_destroyed(state)
	_add(state, _harmless(), &"EMERGING", 10)
	_returned(&"ADVANCED", null, state)
	state.hunter_active = true
	state.hunter_signal = _hunter()
	state.hunter_turns_remaining = 5
	return state
