extends "res://tests/test_play_screen_map_support.gd"
## Where the Map button lies, and what the code of the play screen may read: T123 and T125
## of hub/specs/main_screen.md, whose numbers these are. The last step of T123, the map
## opened and closed in the walk of T96, is in test_main_scope_size.gd.

const SourceTests := preload("res://tests/test_sources.gd")

const DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

## The figures of "Sizes" by the size of the window. Compared to the nearest pixel.
const MAP_BUTTON := {
	Vector2i(1280, 720): Rect2(1119, 6, 36, 28), Vector2i(1920, 1080): Rect2(1759, 6, 36, 28),
}
const SCOPE := {
	Vector2i(1280, 720): Rect2(14, 102, 339, 249), Vector2i(1920, 1080): Rect2(14, 102, 578, 609),
}
const HEADER_LEAST := 974.0
## The least size of the screen, by whether Special Projects is shown and the panel open.
const LEAST := {
	[true, false]: Vector2(1271, 571), [true, true]: Vector2(1271, 607),
	[false, false]: Vector2(1096, 571), [false, true]: Vector2(1170, 607),
}

## R1: files that show nothing of the map.
const FILES := ["main_screen.gd", "play_screen.gd", "signal_view.gd", "readout_format.gd"]
const NAMES := "\\b(?:MapMarks|struck_worlds)\\b"
const CALLS := "(?<!\\w)(?:bearing|sector)\\s*\\("


# --- T123 ---

func test_t123_places_and_least_sizes() -> String:
	for size in SIZES:
		for special: bool in [true, false]:
			var problem := await _panel._on_plain(func(f: Fixture) -> String:
				f.state.owned_upgrades[DECOYS] = true
				f.state.owned_upgrades[TELEPORT] = true
				if special:
					Research.reveal_ghost_project(f.state)
				_play._put_full_list(f.state)
				f.state.decoys = 99
				f.state.retrieval_teams = 12
				f.state.turn = 999
				f.state.resources = 99999.4
				f.screen.redraw()
				_play._widest_upgrade_labels(f)
				await _frames(3)
				if f.text("TurnLabel") != "Turn: 999" or f.text("ResourcesLabel") != "Resources: 99999.4 (+7)":
					return "the header says '%s', '%s'" % [f.text("TurnLabel"), f.text("ResourcesLabel")]
				var found := _place_problem(f, size, special)
				if found == "":
					found = f.press("OpenAnalyzer")
				_play._widest_upgrade_labels(f)
				await _frames(3)
				return found if found != "" else _place_problem(f, size, special), size)
			if problem != "":
				return "%s, Special Projects shown: %s: %s" % [size, special, problem]
	return ""


func _place_problem(f: Fixture, size: Vector2i, special: bool) -> String:
	var header: Control = f.find("Header")
	var row := header.get_global_rect()
	var map := f.screen.map_button.get_global_rect()
	var manual := f.screen.field_manual_button.get_global_rect()
	var scope := f.screen.scope.get_global_rect()
	var least := f.screen.get_combined_minimum_size()
	var open := f.screen.analyzer_panel.is_visible_in_tree()
	print("  %s, Special Projects %s, panel %s: MapButton %s, FieldManualButton %s, Scope %s, least size %s, of Header %s" % [
			size, special, open, map, manual, scope, least, header.get_combined_minimum_size().x])
	if f.screen.special_projects.is_visible_in_tree() != special:
		return "Special Projects is shown: %s" % (not special)
	if row.size.y != 28:
		return "Header is %s high" % row.size.y
	if not row.encloses(map) or map.position.x < f.screen.archive_label.get_global_rect().end.x + 24:
		return "MapButton is at %s, Header at %s" % [map, row]
	if map.end.x + 24 != manual.position.x or manual.end.x != row.end.x:
		return "MapButton is at %s, FieldManualButton at %s" % [map, manual]
	if Rect2i(map) != Rect2i(MAP_BUTTON[size]) or map.size.y != 28:
		return "MapButton is at %s, not %s" % [map, MAP_BUTTON[size]]
	if not _near(scope, SCOPE[size]):
		return "Scope is at %s, not %s" % [scope, SCOPE[size]]
	var allowed: Vector2 = LEAST[[special, open]]
	if least.x > allowed.x or least.y > allowed.y:
		return "the screen needs %s, more than %s" % [least, allowed]
	if header.get_combined_minimum_size().x > HEADER_LEAST:
		return "Header needs %s" % header.get_combined_minimum_size().x
	return ""


func _near(got: Rect2, wanted: Rect2) -> bool:
	return got.position.distance_to(wanted.position) < 1.0 and (got.size - wanted.size).length() < 1.0


# --- T125 ---

## What a text holds that R1 forbids in FILES. Strings count, comments do not.
func _forbidden(text: String) -> Array[String]:
	var sources := SourceTests.new()
	var code := sources._without_comments(text)
	return sources._matches(NAMES, code) + sources._matches(CALLS, code)


func test_t125_the_screen_reads_nothing_of_the_map() -> String:
	for file: String in FILES:
		var text := FileAccess.get_file_as_string("res://scripts/ui/" + file)
		if text == "":
			return "%s cannot be read" % file
		var found := _forbidden(text)
		if not found.is_empty():
			return "%s: %s" % [file, "; ".join(found)]
	return ""


func test_t125_the_check_finds_violations() -> String:
	for bad in ["MapMarks.entries(state)", "state.struck_worlds", "state.get(\"struck_worlds\")",
			"target.bearing()", "target.sector ()"]:
		if _forbidden("\tvar a = %s\n" % bad).size() != 1:
			return "it does not find %s" % bad
	for good in ["# MapMarks and bearing()", "readout[\"sector\"]", "_sector_line(readout)"]:
		if not _forbidden("\t%s\n" % good).is_empty():
			return "it finds %s" % good
	return ""
