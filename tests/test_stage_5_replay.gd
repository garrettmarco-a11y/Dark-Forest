extends RefCounted
## A game in which no civilization is spared plays exactly as in Stage 5
## (hub/specs/turn_and_endings.md R9, "The Stage 5 replay"). T-numbers are those of that
## spec. If T73 fails, the rules are wrong: the recording is never made again.
##
## Whether two lines agree is decided on their text alone. They are read as JSON only to
## say where they differ, and to look for the events of T74 (b).

const Replay := preload("res://tests/stage_5_replay.gd")
const RECORDING := "res://tests/fixtures/stage_5_replay.jsonl"
const RECORDED_LINES := 163
## T73: the struck worlds at the end of each game, in the order of the seeds.
const STRUCK_WORLDS: Array[int] = [4, 7, 4, 12, 9, 12]
## The messages that Stage 6b words differently (R9, "Changed wordings"): the whole message
## as a pattern, its new form, and how often the recording has it. They are put in only for
## the lines read from the file, never for those just played, and nothing else is changed.
const CHANGED_WORDINGS := [
	["\"message\":\"No action taken\\. Signal logged to archive\\.\"",
			"\"message\":\"No action taken.\"", 74],
	["\"message\":\"Income: \\+7\\.0 res\\.\"", "\"message\":\"Income: +7 res.\"", 24],
	["\"message\":\"(Low internal stability increased detection level by [0-9]+)\\.0!\"",
			"\"message\":\"$1!\"", 9],
]
## A value longer than this is cut in a message.
const LONGEST_VALUE := 120


# --- The recording ---

## The lines without their ends. A checkout may have added carriage returns, which JSON
## never leaves unescaped, so they can be taken out.
static func _split(text: String) -> PackedStringArray:
	return text.replace("\r", "").trim_suffix("\n").split("\n")


static func _recording() -> PackedStringArray:
	return _split(FileAccess.get_file_as_string(RECORDING))


## The record as a dictionary, empty if the line is not one.
static func _parse(line: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(line) != OK or not json.data is Dictionary:
		return {}
	return json.data


## The lines of the recording with the changed wordings, as a new array.
static func _reworded(lines: PackedStringArray) -> PackedStringArray:
	var result := lines.duplicate()
	for wording in CHANGED_WORDINGS:
		var pattern := RegEx.create_from_string(wording[0])
		for i in result.size():
			result[i] = pattern.sub(result[i], wording[1], true)
	return result


# --- The comparison ---

## Returns "" if the lines are the same, or the first difference in one short message.
static func _compare(recorded: PackedStringArray, played: PackedStringArray) -> String:
	for i in mini(recorded.size(), played.size()):
		if recorded[i] != played[i]:
			return "%s: %s" % [_place(recorded, i), _describe(recorded[i], played[i])]
	if played.size() < recorded.size():
		return "%s: missing, %d lines instead of %d" % [
			_place(recorded, played.size()), played.size(), recorded.size()]
	if played.size() > recorded.size():
		return "%s: not in the recording, %d lines instead of %d" % [
			_place(played, recorded.size()), played.size(), recorded.size()]
	return ""


## The seed of a line and its number in that game. Record 1 is the one after New Game.
static func _place(lines: PackedStringArray, index: int) -> String:
	var seed_value: Variant = _parse(lines[index]).get("seed")
	var number := 1
	while number <= index and _parse(lines[index - number]).get("seed") == seed_value:
		number += 1
	return "seed %s, record %d" % [_short(seed_value), number]


static func _describe(recorded: String, played: String) -> String:
	var difference := _first_difference(_parse(recorded), _parse(played), "")
	return difference if difference != "" else "the lines differ, but only in how they are written"


## The path of the first key that differs, in the order of the line, with both values.
static func _first_difference(recorded: Variant, played: Variant, path: String) -> String:
	var keys := []
	if recorded is Dictionary and played is Dictionary:
		keys = recorded.keys()
		for key in played:
			if not recorded.has(key):
				keys.append(key)
		keys.sort()
	elif recorded is Array and played is Array:
		keys = range(maxi(recorded.size(), played.size()))
	elif typeof(recorded) == typeof(played) and recorded == played:
		return ""
	else:
		return "%s is %s, recorded %s" % [path, _short(played), _short(recorded)]
	for key in keys:
		var key_path := str(key) if path == "" else "%s.%s" % [path, key]
		if not _has(recorded, key):
			return "%s is %s, not recorded" % [key_path, _short(played[key])]
		if not _has(played, key):
			return "%s is missing, recorded %s" % [key_path, _short(recorded[key])]
		var difference := _first_difference(recorded[key], played[key], key_path)
		if difference != "":
			return difference
	return ""


static func _has(container: Variant, key: Variant) -> bool:
	return container.has(key) if container is Dictionary else key < container.size()


static func _short(value: Variant) -> String:
	# JSON may read a whole number as a float.
	if value is float and value == floorf(value):
		value = int(value)
	var text := JSON.stringify(value)
	return text if text.length() <= LONGEST_VALUE else text.left(LONGEST_VALUE) + "..."


# --- T73 ---

## Looks after each record at what the lines leave out. The fields may not exist yet, so
## they are only named as text. Keeps the first problem, and how many entries the list of
## struck worlds has after the last record of each game.
class KnownWorldsCheck:
	var problem := ""
	var struck: Array[int] = []
	var _state: GameState
	var _seen: Array[SignalData] = []

	func after_record(state: GameState) -> void:
		if problem != "":
			return
		if state != _state:
			_state = state
			_seen.clear()
			struck.append(0)
		for on_scope: SignalData in [state.current_signal, state.active_event, state.hunter_signal]:
			if on_scope != null and not _seen.has(on_scope):
				_seen.append(on_scope)
		if "known_worlds" in state and not state.get("known_worlds").is_empty():
			problem = "known_worlds is not empty on turn %d" % state.turn
		# No game strikes a returning world, so each confirmed strike has an entry.
		if "struck_worlds" in state:
			struck[-1] = state.get("struck_worlds").size()
		if struck[-1] != state.confirmed_strikes:
			problem = "%d entries in struck_worlds on turn %d, but %d confirmed strikes" % [
				struck[-1], state.turn, state.confirmed_strikes]
		# Those of earlier turns too: an action may have changed one as it left.
		for signal_data in _seen:
			if "known_world" in signal_data and signal_data.get("known_world") != 0:
				problem = "known_world of a signal is %s on turn %d" % [
					signal_data.get("known_world"), state.turn]


func test_t73_a_game_without_sparing_plays_as_in_stage_5() -> String:
	var recorded := _recording()
	if recorded.size() != RECORDED_LINES:
		return "the recording has %d lines, expected %d" % [recorded.size(), RECORDED_LINES]
	var known_worlds := KnownWorldsCheck.new()
	var replay := Replay.new()
	var played := replay.play(known_worlds.after_record)
	var count_problem := "" if known_worlds.struck == STRUCK_WORLDS \
			else "the games end with %s struck worlds, expected %s" % [known_worlds.struck, STRUCK_WORLDS]
	# The difference comes first: a game that went another way may well spare someone later.
	return "; ".join([_compare(_reworded(recorded), played), replay.problem, known_worlds.problem,
			count_problem].filter(func(problem: String) -> bool: return problem != ""))


# --- T74 ---

func test_t74a_the_comparison_finds_a_difference() -> String:
	var recorded := _recording()
	if _compare(recorded, recorded.duplicate()) != "":
		return "the recording differs from itself: %s" % _compare(recorded, recorded.duplicate())

	# Seed 2 has 11 lines, so this is the tenth of seed 3.
	var index := 20
	var state_text: String = _parse(recorded[index])["rng_state"]
	var changed_text := state_text.left(-1) + str((state_text.right(1).to_int() + 1) % 10)
	var changed := recorded.duplicate()
	changed[index] = recorded[index].replace(state_text, changed_text)
	var expected := "seed 3, record 10: rng_state is \"%s\", recorded \"%s\"" % [
		changed_text, state_text]
	if _compare(recorded, changed) != expected:
		return "a changed digit gives '%s', expected '%s'" % [_compare(recorded, changed), expected]

	var shorter := recorded.slice(0, -1)
	expected = "seed 24, record 33: missing, 162 lines instead of 163"
	if _compare(recorded, shorter) != expected:
		return "a missing line gives '%s', expected '%s'" % [_compare(recorded, shorter), expected]

	var longer := recorded.duplicate()
	longer.append(recorded[-1])
	expected = "seed 24, record 34: not in the recording, 164 lines instead of 163"
	if _compare(recorded, longer) != expected:
		return "a line too many gives '%s', expected '%s'" % [_compare(recorded, longer), expected]
	return ""


func test_t74b_the_recording_covers_enough() -> String:
	var missing := {
		"Anomalous signal detected: Ghost Signal": true,
		"Anomalous signal detected: Spy Probe": true,
		"Anomalous signal detected: Tomb World": true,
		"WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns.": true,
		"a civilization hit by the emergency collapse": true,
		"a game that ends with DETECTED": true,
		"a game that ends with MISSION_COMPLETE": true,
	}
	var lines := _recording()
	for i in lines.size():
		var record := _parse(lines[i])
		if record.is_empty():
			return "line %d is not a record" % (i + 1)
		for entry in record["log"]:
			var message: String = entry["message"]
			missing.erase(message)
			if record["action"] == "EMERGENCY_COLLAPSE" \
					and message.begins_with("Strike confirmed technosignature"):
				missing.erase("a civilization hit by the emergency collapse")
		if i == lines.size() - 1 or _parse(lines[i + 1]).get("seed") != record["seed"]:
			missing.erase("a game that ends with %s" % record["state"]["ending"])
	return "" if missing.is_empty() else "not in the recording: %s" % ", ".join(missing.keys())


# --- T89 ---

func test_t89a_how_often_each_wording_is_changed() -> String:
	var recorded := _recording()
	var reworded := _reworded(recorded)
	for wording in CHANGED_WORDINGS:
		var pattern := RegEx.create_from_string(wording[0])
		var count := 0
		for line in recorded:
			count += pattern.search_all(line).size()
		if count != wording[2]:
			return "%s is there %d times, expected %d" % [wording[0], count, wording[2]]
	var changed := 0
	var old := RegEx.create_from_string(
			"Signal logged to archive|Income: \\+7\\.0|detection level by [0-9]+\\.0!")
	for i in recorded.size():
		changed += 1 if reworded[i] != recorded[i] else 0
		if old.search(reworded[i]) != null:
			return "line %d still has an old wording" % (i + 1)
	return "" if changed == 91 and reworded.size() == RECORDED_LINES \
			else "%d of %d lines are changed" % [changed, reworded.size()]


func test_t89b_only_a_whole_listed_message_is_changed() -> String:
	var lines := PackedStringArray([
		"\"message\":\"Low internal stability increased detection level by 10.0!\"",
		"\"message\":\"Low internal stability increased detection level by 1.5!\"",
		"\"message\":\"Income: +17.0 res.\"",
		"\"message\":\"No action taken. Signal logged to archive. x\"",
		"\"resources\":\"7.000000\"",
	])
	var expected := lines.duplicate()
	expected[0] = "\"message\":\"Low internal stability increased detection level by 10!\""
	var got := _reworded(lines)
	return "" if got == expected else "they become %s" % got


func test_t89c_every_other_difference_is_found() -> String:
	var recorded := _reworded(_recording())
	var penalty := "Low internal stability increased detection level by %s!"
	# In the changed recording, in the lines played, reported at.
	for case in [
		["No action taken.", "No action taken", "seed 2, record 2: log.0.message"],
		["No action taken.", "No action taken. Signal logged to archive.",
				"seed 2, record 2: log.0.message"],
		["Income: +7 res.", "Income: +8 res.", "seed 2, record 1: log.0.message"],
		["Income: +7 res.", "Income: +7.0 res.", "seed 2, record 1: log.0.message"],
		[penalty % "1", penalty % "2", "seed 3, record 14: log.2.message"],
		[penalty % "1", penalty % "1.0", "seed 3, record 14: log.2.message"],
		[penalty % "1.5", penalty % "1.6", "seed 5, record 15: log.1.message"],
		["You leave the tomb world undisturbed.", "You leave the tomb world.",
				"seed 24, record 17: log.0.message"],
	]:
		var message := "\"message\":\"%s\"" % case[0]
		var played := recorded.duplicate()
		for i in played.size():
			if played[i].contains(message):
				played[i] = played[i].replace(message, "\"message\":\"%s\"" % case[1])
				break
		var expected := "%s is \"%s\", recorded \"%s\"" % [case[2], case[1], case[0]]
		if _compare(recorded, played) != expected:
			return "'%s' gives '%s', expected '%s'" % [case[1], _compare(recorded, played), expected]
	return ""


func test_t89d_a_build_with_the_old_wordings_fails() -> String:
	var recorded := _recording()
	var problem := _compare(_reworded(recorded), recorded)
	return "" if problem.begins_with("seed 2, record 1: ") else "it gives '%s'" % problem


# --- What the replay is made with ---

func test_carriage_returns_of_a_checkout_are_removed() -> String:
	var lines := _split("{\"a\":1}\r\n{\"b\":2}\r\n")
	return "" if lines == PackedStringArray(["{\"a\":1}", "{\"b\":2}"]) else str(lines)


func test_messages_are_short() -> String:
	var recorded := PackedStringArray(["{\"seed\":2,\"state\":{\"signal\":null}}"])
	var played := PackedStringArray(["{\"seed\":2,\"state\":{\"signal\":{\"a\":\"%s\"}}}" % "x".repeat(5000)])
	var message := _compare(recorded, played)
	if not message.begins_with("seed 2, record 1: state.signal is {") or message.length() > 200:
		return "%d characters: %s" % [message.length(), message.left(200)]
	return ""


func test_plain_form_of_each_value() -> String:
	var plain: Variant = Replay.plain({
		&"id": &"SIMPLE",
		"float": 7.0,
		"whole": 7,
		"flag": true,
		"nothing": null,
		"set": {[&"NEUTRAL", &"HABITABLE_PLANET", &"SIMPLE"]: true},
		"list": [&"HIVE_MIND", 0.5, {"known_world": 3, "distance": 40}],
		"known_worlds": [1],
		"struck_worlds": [{"bearing": 90, "distance": 53, "turn": 12}],
		"log_entries": [],
	})
	var text := JSON.stringify(plain, "", true)
	var expected := "{\"flag\":true,\"float\":\"7.000000\",\"id\":\"SIMPLE\"," \
			+ "\"list\":[\"HIVE_MIND\",\"0.500000\",{\"distance\":40}],\"nothing\":null," \
			+ "\"set\":{\"NEUTRAL/HABITABLE_PLANET/SIMPLE\":true},\"whole\":7}"
	return "" if text == expected else text


func test_what_counts_as_sparing() -> String:
	var civilization := SignalData.new()
	civilization.is_civilization = true
	var hunter := SignalData.new()
	hunter.is_civilization = true
	hunter.is_hunter = true
	# The signal, the action, whether it hit, and whether that spares a civilization.
	for case in [
		[civilization, "NO_ACTION", false, true],
		[civilization, "WAIT_IT_OUT", false, true],
		[civilization, "EMERGENCY_COLLAPSE", false, true],
		[civilization, "EMERGENCY_COLLAPSE", true, false],
		[civilization, "RELATIVISTIC_STRIKE", false, false],
		[civilization, "RELATIVISTIC_STRIKE", true, false],
		[hunter, "WAIT_IT_OUT", false, false],
		[hunter, "EMERGENCY_COLLAPSE", false, false],
		[SignalData.new(), "NO_ACTION", false, false],
	]:
		if Replay.is_spared(case[0], case[1], case[2]) != case[3]:
			return "%s, hit %s, Hunter %s: expected %s" % [
				case[1], case[2], case[0].is_hunter, case[3]]
	return ""
