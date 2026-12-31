extends RefCounted
## Play has not changed since the recording was made (hub/specs/turn_and_endings.md R9,
## "The replay"). T-numbers are those of that spec. If T73 fails, the rules have changed
## and must be put right: the recording is never made again for that.
##
## Whether two lines agree is decided on their text alone. They are read as JSON only to
## say where they differ, and to look for what T74 (b) and T103 ask.

const Replay := preload("res://tests/play_replay.gd")
const RECORDING := "res://tests/fixtures/play_replay.jsonl"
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

func test_t73_play_has_not_changed_since_the_recording() -> String:
	var replay := Replay.new()
	var played := replay.play()
	return "; ".join([_compare(_recording(), played), replay.problem].filter(
			func(problem: String) -> bool: return problem != ""))


# --- T74 ---

func test_t74a_the_comparison_finds_a_difference() -> String:
	var recorded := _recording()
	if _compare(recorded, recorded.duplicate()) != "":
		return "the recording differs from itself: %s" % _compare(recorded, recorded.duplicate())

	var index := _index_of(recorded, 43, 10)
	if index < 0:
		return "seed 43 has no tenth record"
	var state_text: String = _parse(recorded[index])["rng_state"]
	var changed_text := state_text.left(-1) + str((state_text.right(1).to_int() + 1) % 10)
	var changed := recorded.duplicate()
	changed[index] = recorded[index].replace(state_text, changed_text)
	var expected := "seed 43, record 10: rng_state is \"%s\", recorded \"%s\"" % [
		changed_text, state_text]
	if _compare(recorded, changed) != expected:
		return "a changed digit gives '%s', expected '%s'" % [_compare(recorded, changed), expected]

	# The first trace of the recording, in the first record that has it.
	index = 0
	while index < recorded.size() and _parse(recorded[index])["state"]["sector_traces"].is_empty():
		index += 1
	if index == recorded.size():
		return "no record has a trace"
	var trace: Dictionary = _parse(recorded[index])["state"]["sector_traces"][0]
	var written := "\"sector_traces\":[{\"sector\":\"%s\",\"turn\":%d}"
	var trace_text := written % [trace["sector"], trace["turn"]]
	if not recorded[index].contains(trace_text):
		return "%s is not written as %s" % [trace, trace_text]
	changed = recorded.duplicate()
	changed[index] = recorded[index].replace(
			trace_text, written % [trace["sector"], trace["turn"] + 1])
	expected = "%s: state.sector_traces.0.turn is %d, recorded %d" % [
		_place(recorded, index), trace["turn"] + 1, trace["turn"]]
	if _compare(recorded, changed) != expected:
		return "a changed trace gives '%s', expected '%s'" % [_compare(recorded, changed), expected]

	var count := recorded.size()
	expected = "%s: missing, %d lines instead of %d" % [
		_place(recorded, count - 1), count - 1, count]
	if _compare(recorded, recorded.slice(0, -1)) != expected:
		return "a missing line gives '%s', expected '%s'" % [
			_compare(recorded, recorded.slice(0, -1)), expected]

	var longer := recorded.duplicate()
	longer.append(recorded[-1])
	expected = "%s: not in the recording, %d lines instead of %d" % [
		_place(longer, count), count + 1, count]
	if _compare(recorded, longer) != expected:
		return "a line too many gives '%s', expected '%s'" % [_compare(recorded, longer), expected]
	return ""


## The index of a game's record with this number, counted from 1, or -1.
static func _index_of(lines: PackedStringArray, seed_value: int, number: int) -> int:
	for i in lines.size():
		if _place(lines, i) == "seed %d, record %d" % [seed_value, number]:
			return i
	return -1


## All rows of "What the recording must hold" but row 10, which is not to be seen in the file.
func test_t74b_the_recording_covers_enough() -> String:
	var needed := [
		"1: Ghost Signal", "1: Spy Probe", "1: Tomb World",
		"3: a civilization hit by the emergency collapse",
		"4: DETECTED", "4: MISSION_COMPLETE",
		"5: a strike that pays for one trace",
		"6: a strike that pays for two or more",
		"7: a strike into a sector that has faded",
		"8: a strike that pays for a trace of 4 turns before",
		"8: a strike that does not pay for a trace of 5 turns before",
		"9: a broadcast", "9: a return", "9: a returned world that is struck",
		"11: a harmless civilization left alone",
		"12: a threat left alone whose first roll fails",
		"13: a harmless civilization hit whose roll adds a threat",
		"14: a harmless civilization hit whose roll adds none",
	]
	for seed_value in Replay.SEEDS:
		needed.append("2: a Hunter with seed %d" % seed_value)
	var found := {}
	var lines := _recording()
	var before := {}
	for i in lines.size():
		var record := _parse(lines[i])
		if record.is_empty():
			return "line %d is not a record" % (i + 1)
		if before.get("seed") != record["seed"]:
			if not before.is_empty():
				found["4: %s" % before["state"]["ending"]] = true
			before = {}
		_note_messages(record, found)
		_note_strike(before, record, found)
		_note_left_alone(before, record, found)
		_note_harmless_hit(before, record, found)
		for world in record["state"]["known_worlds"]:
			if world["destroyed_turn"] > 0 and world["last_seen_turn"] > world["first_turn"]:
				found["9: a returned world that is struck"] = true
		before = record
	found["4: %s" % before["state"]["ending"]] = true
	var missing := needed.filter(func(what: String) -> bool: return not found.has(what))
	return "" if missing.is_empty() else "not in the recording: %s" % ", ".join(missing)


static func _note_messages(record: Dictionary, found: Dictionary) -> void:
	for entry in record["log"]:
		var message: String = entry["message"]
		if message.begins_with("Anomalous signal detected: "):
			found["1: %s" % message.trim_prefix("Anomalous signal detected: ")] = true
		elif message == "WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns.":
			found["2: a Hunter with seed %d" % record["seed"]] = true
		elif record["action"] == "EMERGENCY_COLLAPSE" \
				and message.begins_with("Strike confirmed technosignature"):
			found["3: a civilization hit by the emergency collapse"] = true
		elif message.begins_with("Known worlds broadcasting: "):
			found["9: a broadcast"] = true
		elif message.begins_with("Known world KW-") and message.ends_with(" has returned to the scope."):
			found["9: a return"] = true


## Rows 5 to 8, for a record whose action added a trace to those of the record before.
static func _note_strike(before: Dictionary, record: Dictionary, found: Dictionary) -> void:
	var earlier: Array = [] if before.is_empty() else before["state"]["sector_traces"]
	var traces: Array = record["state"]["sector_traces"]
	if traces.size() == earlier.size():
		return
	var made: Dictionary = traces[-1]
	var ages := []
	for trace in earlier:
		if trace["sector"] == made["sector"]:
			ages.append(int(made["turn"] - trace["turn"]))
	var paid := 0
	var start := "Strike traced: sector %s was still warm. Detection +" % made["sector"]
	for entry in record["log"]:
		if entry["message"].begins_with(start):
			paid = entry["message"].trim_prefix(start).to_int()
	if paid == 10:
		found["5: a strike that pays for one trace"] = true
	if paid >= 20:
		found["6: a strike that pays for two or more"] = true
	if paid > 0 and ages.has(4):
		found["8: a strike that pays for a trace of 4 turns before"] = true
	if paid == 0 and not ages.is_empty() and ages.min() >= 5:
		found["7: a strike into a sector that has faded"] = true
	if paid == 0 and ages.has(5):
		found["8: a strike that does not pay for a trace of 5 turns before"] = true


## Rows 11 and 12, for a record whose action left an uncatalogued civilization alone.
static func _note_left_alone(before: Dictionary, record: Dictionary, found: Dictionary) -> void:
	if before.is_empty() or record["action"] != "NO_ACTION":
		return
	var target: Dictionary = before["state"]["current_signal"]
	var signature := "/".join([target["phase"], target["source"], target["signal_type"]])
	if not target["is_civilization"] or target["is_hunter"] or target["known_world"] != 0 \
			or before["state"]["archive"].has(signature):
		return
	if not target["is_threat"]:
		found["11: a harmless civilization left alone"] = true
	elif not record["log"].any(func(entry: Dictionary) -> bool:
			return entry["message"] == "Inaction has allowed a latent threat to escalate!"):
		found["12: a threat left alone whose first roll fails"] = true


## Rows 13 and 14, for a record whose action hit a harmless civilization. Nothing else in
## these games can add a threat in such a record.
static func _note_harmless_hit(before: Dictionary, record: Dictionary, found: Dictionary) -> void:
	var messages: Array = record["log"].map(
			func(entry: Dictionary) -> String: return entry["message"])
	if before.is_empty() or not messages.has("Strike confirmed technosignature, but post-action " \
			+ "review suggests limited strategic value."):
		return
	var added := int(record["state"]["threats_remaining"] - before["state"]["threats_remaining"])
	var seen := messages.has(
			"The strike was seen by unknown observers — strategic risk has increased.")
	if added == 1 and seen:
		found["13: a harmless civilization hit whose roll adds a threat"] = true
	elif added == 0 and not seen:
		found["14: a harmless civilization hit whose roll adds none"] = true


# --- T103 ---

func test_t103_the_plain_form_of_each_value() -> String:
	var plain: Variant = Replay.plain({
		&"id": &"SIMPLE",
		"float": 7.0,
		"whole": 7,
		"flag": true,
		"nothing": null,
		"set": {[&"NEUTRAL", &"HABITABLE_PLANET", &"SIMPLE"]: true},
		"list": [&"HIVE_MIND", 0.5, {"known_world": 3, "distance": 40, "log_entries": [1]}],
		"known_worlds": [{"read_distance": 41}],
		"struck_worlds": [{"bearing": 90, "distance": 53, "turn": 12}],
		"sector_traces": [{"turn": 12, "sector": &"NE"}],
		"log_entries": [{"turn": 1, "message": "x"}],
	})
	var text := JSON.stringify(plain, "", true)
	var expected := "{\"flag\":true,\"float\":\"7.000000\",\"id\":\"SIMPLE\"," \
			+ "\"known_worlds\":[{\"read_distance\":41}]," \
			+ "\"list\":[\"HIVE_MIND\",\"0.500000\",{\"distance\":40,\"known_world\":3}]," \
			+ "\"nothing\":null,\"sector_traces\":[{\"sector\":\"NE\",\"turn\":12}]," \
			+ "\"set\":{\"NEUTRAL/HABITABLE_PLANET/SIMPLE\":true}," \
			+ "\"struck_worlds\":[{\"bearing\":90,\"distance\":53,\"turn\":12}],\"whole\":7}"
	return "" if text == expected else text


func test_t103_only_the_log_is_left_out_of_the_state() -> String:
	var record := _parse(_recording()[0])
	if record.is_empty():
		return "the first line is not a record"
	var keys: Array = record["state"].keys()
	keys.sort()
	var expected := GameState.new().snapshot().keys()
	expected.erase("log_entries")
	expected.sort()
	return "" if keys == expected else "the state has %s, expected %s" % [keys, expected]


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
