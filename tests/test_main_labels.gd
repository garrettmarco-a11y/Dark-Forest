extends "res://tests/test_main_known_worlds_support.gd"
## The labels and the log on the screen that is played: T17, T105 and T106 of
## hub/specs/main_screen.md. The other tests of R5, R6, R9 and R10 are in the files of the
## views and in test_play_screen.gd. Texts are literals copied from the spec.

const SOURCE := "res://scripts/ui/research_view.gd"
const FIRST_LOG := ["Turn 1", "Income: +7 res."]

## What no text may contain, whatever its case: the old name of the internal meter, the
## texts that R8 removed, and the second lines that R9 removed.
const REMOVED := [
	"loyalty", "defense status", "signal scrambler level", "secret police:", "retrieval teams:",
	"decoys available", "available", "cannot afford",
]


func test_t17_choices_after_a_miss() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.screen.generator.seed = Helpers.seed_for([PlayTests.ANY_CHANCE, PlayTests.STRIKE_MISS])
		var problem := f.press("RelativisticStrike")
		if problem == "":
			problem = f.compare_texts({
				"TurnLabel": "Turn: 1",
				"EmergencyCollapse": "Emergency Dimensional Collapse",
				"EmergencyCollapseDetail": "Cost: 400 res\nEffectiveness: 100%",
				"WaitItOut": "Wait It Out",
				"WaitItOutDetail": "",
			})
		if problem != "":
			return problem
		if f.screen.action_buttons.is_visible_in_tree():
			return "ActionButtons is shown"
		if f.shown_in("ActionsPanel") != ["EmergencyCollapse", "WaitItOut"]:
			return "%s are shown" % [f.shown_in("ActionsPanel")]
		if not f.can_press("EmergencyCollapse") or not f.can_press("WaitItOut"):
			return "one of the choices is disabled"
		return "")


func test_t105_one_heading_for_each_turn() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var state := f.state
		state.log_entries.clear()
		for entry: Array in [[12, "The first of two."], [12, "The second."], [14, "Alone."]]:
			state.turn = entry[0]
			state.add_log(entry[1])
		f.screen.redraw()
		var expected := PackedStringArray(
				["Turn 12", "The first of two.", "The second.", "Turn 14", "Alone."])
		if f.log_lines() != expected:
			return "the log is %s" % [f.log_lines()]
		state.add_log("One more.")
		f.screen.redraw()
		expected.append("One more.")
		if f.log_lines() != expected:
			return "with one more entry the log is %s" % [f.log_lines()]

		Endings.finish(state, &"DETECTED")
		f.screen.redraw()
		f.screen.generator.seed = _play._ordinary_seed()
		var problem := f.press("NewGameButton")
		if problem != "":
			return problem
		return "" if f.log_lines() == PackedStringArray(FIRST_LOG) \
				else "after New Game the log is %s" % [f.log_lines()])


func test_t106_no_old_label_in_any_situation() -> String:
	var modes := _play._modes()
	for mode: String in modes:
		var problem := await _on_plain(func(f: Fixture) -> String:
			var found := _play._enter_mode(f, mode, modes[mode])
			return found if found != "" else _old_label(_texts(f)))
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


## The check finds what it looks for.
func test_t106_check_works() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var texts := _texts(f)
		if _old_label(texts) != "":
			return _old_label(texts)
		for wrong: Array in [["InternalMeter/ValueLabel", "Loyalty: 80%"], ["ValueLabel", "80.5%"],
				["TurnLabel", "Secret Police: Inactive"], ["VOID", "Void · 200 res\nAvailable"],
				["VOID", "Void · 200 res\nCannot afford"], ["ScramblersDetail", "75 resources"],
				["ResourcesLabel", "Resources: 857.0 (+7)"], ["TurnLabel", "level 1"],
				["ScramblersDetail", "inactive"]]:
			if _old_label(texts + [wrong]) == "":
				return "it does not find %s" % [wrong]
		return "")


## Name and text of everything in Content and GameOver, hidden too, but not of the log and
## the readout.
func _texts(f: Fixture) -> Array:
	var result := []
	for part: Control in [f.screen.content, f.screen.game_over]:
		for node: Node in part.find_children("*", "Control", true, false):
			if (node is Label or node is Button or node is RichTextLabel) \
					and node != f.screen.log_text and node != f.screen.readout:
				result.append([String(node.name), node.text])
	return result


## "" or the first text that breaks a rule of T106.
func _old_label(texts: Array) -> String:
	var with_zero := RegEx.create_from_string("\\d\\.0(?!\\d)")
	var percentage := RegEx.create_from_string("^\\d+%$")
	var meters := 0
	for item: Array in texts:
		var wanted: String = item[0]
		var text: String = item[1]
		var wrong := REMOVED.any(func(old: String) -> bool: return text.to_lower().contains(old)) \
				or text.contains("resources") or with_zero.search(text) != null \
				or (text.contains("level") and wanted != "ScramblersDetail") \
				or (text.contains("active") and wanted != "SecretPoliceDetail")
		if wanted.get_file() == "ValueLabel":
			meters += 1
			wrong = wrong or percentage.search(text) == null
		if wrong:
			return "%s says '%s'" % [wanted, text]
	return "" if meters >= 3 else "only %d meters were read" % meters


func test_r9_source_has_no_word_for_available_or_too_dear() -> String:
	var source := FileAccess.get_file_as_string(SOURCE)
	if not source.contains("class_name ResearchView"):
		return "cannot read %s" % SOURCE
	for old in ["Cannot afford", "Available"]:
		if source.contains(old):
			return "it contains '%s'" % old
	return ""
