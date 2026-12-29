extends RefCounted
## Checks the state of a run against hub/specs/turn_and_endings.md, R2 and R8.

const GameStateScript := preload("res://scripts/sim/game_state.gd")

## Every row of the table in R2, at its "Start" value.
const START := {
	"turn": 0,
	"resources": 850.0,
	"detection": 0.0,
	"threats_remaining": 10,
	"universe_stability": 100,
	"current_signal": null,
	"current_estimate": &"",
	"active_event": null,
	"archive": {},
	"known_worlds": [],
	"struck_worlds": [],
	"sector_traces": [],
	"confirmed_strikes": 0,
	"failure_choice_pending": false,
	"failed_weapon": &"",
	"recon_states": {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"UNUSED"},
	"analyzer_attempts_left": 2,
	"analyzer_verified": false,
	"hunter_active": false,
	"hunter_signal": null,
	"hunter_turns_remaining": 0,
	"current_research": [],
	"research_progress": 0,
	"research_queue": [],
	"owned_upgrades": {},
	"revealed_upgrades": {},
	"internal_stability": 80,
	"scrambler_level": 0,
	"secret_police_active": false,
	"retrieval_teams": 1,
	"decoys": 0,
	"teleport_used": false,
	"game_over": false,
	"ending": &"",
	"ending_title": "",
	"ending_body": "",
	"ending_victory": false,
	"log_entries": [],
}


## Stands in for a signal, which another file defines.
class FakeSignal:
	extends RefCounted

	var data := {"distance": 42, "traits": [&"FRAGILE"]}

	func to_dict() -> Dictionary:
		return data


func test_start_values() -> String:
	var state = GameStateScript.new()
	for field in START:
		var value = state.get(field)
		if typeof(value) != typeof(START[field]) or value != START[field]:
			return "%s: expected %s, got %s" % [field, START[field], value]
	return ""


func test_snapshot_holds_every_field_and_no_other() -> String:
	var snapshot: Dictionary = GameStateScript.new().snapshot()
	for field in snapshot:
		if not START.has(field):
			return "unexpected field %s" % field
	return "" if snapshot == START else "a new snapshot differs from the start values: %s" % snapshot


func test_reset_restores_every_field() -> String:
	var state = GameStateScript.new()
	_change_everything(state)
	var changed: Dictionary = state.snapshot()
	for field in START:
		if changed[field] == START[field]:
			return "this test does not change %s" % field
	state.reset()
	var fresh: Dictionary = GameStateScript.new().snapshot()
	return "" if state.snapshot() == fresh else "after reset: %s" % state.snapshot()


func test_changes_do_not_reach_another_object_or_an_earlier_snapshot() -> String:
	var state = GameStateScript.new()
	var other = GameStateScript.new()
	state.archive[[&"RED_SHIFT", &"GAS_GIANT", &"SIMPLE"]] = true
	state.research_queue.append([&"QUANTUM_SPY", &"LOGISTICS"])
	state.add_log("first")
	state.recon_states[&"QUANTUM_SPY"] = &"FAILED"
	state.struck_worlds.append({"bearing": 90, "distance": 53, "turn": 12})
	state.sector_traces.append({"sector": &"E", "turn": 12})
	var before: Dictionary = state.snapshot()

	state.archive[[&"NEUTRAL", &"GAS_GIANT", &"SIMPLE"]] = true
	state.research_queue[0][1] = &"ADVANCED"
	state.research_queue.append([&"STEALTH_PROBE", &"CLOAKED"])
	state.log_entries[0]["message"] = "altered"
	state.add_log("second")
	state.recon_states[&"QUANTUM_SPY"] = &"SUCCEEDED"
	state.struck_worlds[0]["distance"] = 1
	state.struck_worlds.append({"bearing": 0, "distance": 2, "turn": 13})
	state.sector_traces[0]["turn"] = 1
	state.sector_traces.append({"sector": &"N", "turn": 13})

	if other.snapshot() != START:
		return "another object changed: %s" % other.snapshot()
	if before["archive"] != {[&"RED_SHIFT", &"GAS_GIANT", &"SIMPLE"]: true}:
		return "the snapshot's archive changed: %s" % before["archive"]
	if before["research_queue"] != [[&"QUANTUM_SPY", &"LOGISTICS"]]:
		return "the snapshot's queue changed: %s" % [before["research_queue"]]
	if before["log_entries"] != [{"turn": 0, "message": "first"}]:
		return "the snapshot's log changed: %s" % [before["log_entries"]]
	if before["recon_states"] != {&"STEALTH_PROBE": &"UNUSED", &"QUANTUM_SPY": &"FAILED"}:
		return "the snapshot's recon states changed: %s" % before["recon_states"]
	if before["struck_worlds"] != [{"bearing": 90, "distance": 53, "turn": 12}]:
		return "the snapshot's struck worlds changed: %s" % [before["struck_worlds"]]
	if before["sector_traces"] != [{"sector": &"E", "turn": 12}]:
		return "the snapshot's traces changed: %s" % [before["sector_traces"]]
	return ""


func test_changing_a_snapshot_does_not_change_the_state() -> String:
	var state = GameStateScript.new()
	var snapshot: Dictionary = state.snapshot()
	snapshot["turn"] = 9
	snapshot["research_queue"].append([&"QUANTUM_SPY", &"LOGISTICS"])
	snapshot["recon_states"][&"QUANTUM_SPY"] = &"FAILED"
	snapshot["struck_worlds"].append({"bearing": 90, "distance": 53, "turn": 12})
	snapshot["sector_traces"].append({"sector": &"E", "turn": 12})
	return "" if state.snapshot() == START else "the state changed: %s" % state.snapshot()


func test_snapshot_replaces_objects_by_their_data() -> String:
	var state = GameStateScript.new()
	var held := FakeSignal.new()
	state.current_signal = held
	state.active_event = held
	state.hunter_signal = held
	var snapshot: Dictionary = state.snapshot()
	held.data["distance"] = 7
	held.data["traits"].append(&"HIVE_MIND")
	for field in ["current_signal", "active_event", "hunter_signal"]:
		if not snapshot[field] is Dictionary:
			return "%s is not plain data: %s" % [field, snapshot[field]]
		if snapshot[field] != {"distance": 42, "traits": [&"FRAGILE"]}:
			return "%s changed after the snapshot: %s" % [field, snapshot[field]]
	return ""


func test_sets_find_their_keys_by_value() -> String:
	var state = GameStateScript.new()
	for field in ["archive", "owned_upgrades", "revealed_upgrades"]:
		var ids: Dictionary = state.get(field)
		ids[[&"QUANTUM_SPY", &"LOGISTICS"]] = true
		if not state.get(field).has([&"QUANTUM_SPY", &"LOGISTICS"]):
			return "%s does not find an equal key" % field
		if state.get(field).has([&"STEALTH_PROBE", &"LOGISTICS"]):
			return "%s finds a different key" % field
	return ""


func test_log_keeps_order_and_turn_numbers() -> String:
	var state = GameStateScript.new()
	state.turn = 1
	state.add_log("one")
	state.add_log("two")
	state.turn = 2
	state.add_log("two")
	var expected := [
		{"turn": 1, "message": "one"},
		{"turn": 1, "message": "two"},
		{"turn": 2, "message": "two"},
	]
	return "" if state.log_entries == expected else "got %s" % [state.log_entries]


func test_raise_detection_stops_at_the_maximum() -> String:
	var state = GameStateScript.new()
	# Each step is [amount, detection afterwards].
	for step in [[30.0, 30.0], [4.5, 34.5], [65.0, 99.5], [0.5, 100.0], [10.0, 100.0]]:
		state.raise_detection(step[0])
		if state.detection != step[1]:
			return "after +%s: expected %s, got %s" % [step[0], step[1], state.detection]
	state.detection = 90.0
	state.raise_detection(25.0)
	return "" if state.detection == 100.0 else "90 + 25 gave %s" % state.detection


func _change_everything(state) -> void:
	state.turn = 12
	state.resources = 1.5
	state.detection = 44.5
	state.threats_remaining = 3
	state.universe_stability = 55
	state.current_signal = FakeSignal.new()
	state.current_estimate = &"LOW"
	state.active_event = FakeSignal.new()
	state.archive[[&"RED_SHIFT", &"GAS_GIANT", &"SIMPLE"]] = true
	state.known_worlds.append(FakeSignal.new())
	state.struck_worlds.append({"bearing": 90, "distance": 53, "turn": 12})
	state.sector_traces.append({"sector": &"E", "turn": 12})
	state.confirmed_strikes = 4
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"
	state.recon_states[&"STEALTH_PROBE"] = &"SUCCEEDED"
	state.recon_states[&"QUANTUM_SPY"] = &"FAILED"
	state.analyzer_attempts_left = 0
	state.analyzer_verified = true
	state.hunter_active = true
	state.hunter_signal = FakeSignal.new()
	state.hunter_turns_remaining = 6
	state.current_research = [&"QUANTUM_SPY", &"LOGISTICS"]
	state.research_progress = 2
	state.research_queue.append([&"STEALTH_PROBE", &"CLOAKED"])
	state.owned_upgrades[[&"CORE_SYSTEMS", &"IMPROVED_CLOAKING"]] = true
	state.revealed_upgrades[[&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]] = true
	state.internal_stability = 17
	state.scrambler_level = 2
	state.secret_police_active = true
	state.retrieval_teams = 0
	state.decoys = 2
	state.teleport_used = true
	state.game_over = true
	state.ending = &"VICTORY"
	state.ending_title = "title"
	state.ending_body = "body"
	state.ending_victory = true
	state.add_log("something happened")
