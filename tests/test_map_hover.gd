extends RefCounted
## The hover line of the galactic map: T27 of hub/specs/galactic_map.md (R8).
## Each method starting with "test_" returns "" to pass, or a message to fail.
## The entries are written by hand. The expected texts are copied from the spec.

const STATUS_VIEW := "res://scripts/ui/status_view.gd"

## A piece of the format of a known world's line, as only StatusView may have it.
const WORLD_LINE := "· turn %|returned turn|destroyed turn|\"quiet\""


## An entry with the twelve keys of R1, those not given with the value of its last column.
func _entry(kind: StringName, sector: StringName, given: Dictionary) -> Dictionary:
	var entry := {
		"kind": kind, "bearing": 0, "sector": sector, "distance": 0, "sharp": true,
		"low": 0, "high": 0, "stage": &"", "turn": 0, "turns_left": 0, "designation": "",
		"world": {},
	}
	entry.merge(given, true)
	return entry


## An entry of KnownWorlds.panel_entries().
func _world(designation: String, first_turn: int, status: StringName, status_turn: int,
		stage_name := "") -> Dictionary:
	return {
		"designation": designation, "first_turn": first_turn, "status": status,
		"status_turn": status_turn, "stage_name": stage_name,
	}


func _check_lines(cases: Array) -> String:
	for case in cases:
		var before: Dictionary = case[1].duplicate(true)
		var line := GalacticMap.hover_text(case[1])
		if line != case[0]:
			return "it says '%s', not '%s'" % [line, case[0]]
		if case[1] != before:
			return "the entry for '%s' was changed" % line
	return ""


func test_t27_the_eight_examples() -> String:
	return _check_lines([
		["KW-01 · turn 4 · quiet · S", _entry(&"QUIET", &"S", {
			"bearing": 180, "distance": 53, "world": _world("KW-01", 4, &"QUIET", 4)})],
		["KW-02 · turn 12 · returned turn 32, developing · NE", _entry(&"RETURNED", &"NE", {
			"bearing": 45, "distance": 46, "stage": &"DEVELOPING",
			"world": _world("KW-02", 12, &"RETURNED", 32, "developing")})],
		["KW-03 · turn 14 · destroyed turn 40 · W", _entry(&"DESTROYED", &"W", {
			"bearing": 270, "distance": 30, "world": _world("KW-03", 14, &"DESTROYED", 40)})],
		["Struck turn 3 · SW · 65 ly", _entry(&"STRUCK", &"SW", {
			"bearing": 220, "distance": 65, "turn": 3})],
		["Current signal · E · 59–69 ly", _entry(&"SIGNAL", &"E", {
			"bearing": 90, "sharp": false, "low": 59, "high": 69})],
		["Current signal · E · 60 ly", _entry(&"SIGNAL", &"E", {"bearing": 90, "distance": 60})],
		["Current signal, KW-02 · NE · 41–51 ly", _entry(&"SIGNAL", &"NE", {
			"bearing": 45, "sharp": false, "low": 41, "high": 51, "designation": "KW-02"})],
		["Hunter · W · 7 turns left", _entry(&"HUNTER", &"W", {
			"bearing": 270, "distance": 37.1, "turns_left": 7})],
	])


func test_t27_the_other_three_and_a_verified_return() -> String:
	return _check_lines([
		["Hunter · W · 1 turn left", _entry(&"HUNTER", &"W", {
			"bearing": 270, "distance": 5.3, "turns_left": 1})],
		["Current signal · E · 1–-2 ly", _entry(&"SIGNAL", &"E", {
			"bearing": 90, "sharp": false, "low": 1, "high": -2})],
		["Struck turn 6 · NW · 104 ly", _entry(&"STRUCK", &"NW", {
			"bearing": 315, "distance": 104, "turn": 6})],
		["Current signal, KW-02 · NE · 46 ly", _entry(&"SIGNAL", &"NE", {
			"bearing": 45, "distance": 46, "designation": "KW-02"})],
	])


## The two signs that are easily taken for others: U+2013 and U+00B7.
func test_t27_the_signs_by_their_numbers() -> String:
	return _check_lines([[
		"Current signal %s E %s 59%s69 ly" % [char(0xB7), char(0xB7), char(0x2013)],
		_entry(&"SIGNAL", &"E", {"sharp": false, "low": 59, "high": 69}),
	]])


func test_t27_the_line_of_a_world_is_made_in_one_file() -> String:
	var pattern := RegEx.create_from_string(WORLD_LINE)
	for file in DirAccess.get_files_at("res://scripts/ui"):
		if not file.ends_with(".gd"):
			continue
		var path := "res://scripts/ui".path_join(file)
		var found := pattern.search(FileAccess.get_file_as_string(path))
		if (found != null) != (path == STATUS_VIEW):
			return "%s: %s" % [path, "nothing found" if found == null else found.get_string()]
	return ""
