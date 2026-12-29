extends RefCounted
## Tests of the console look of the play screen. The names give the spec and the number:
## main_t74 to main_t78 are of hub/specs/main_screen.md, theme_t10 and theme_t14 to
## theme_t20 of hub/specs/console_theme.md. A test with two numbers covers both. The inside
## of the field manual and of the galactic map is left out. Colors of console_theme.md are literals here.

const PlayTests := preload("res://tests/test_play_screen.gd")
const Fixture := PlayTests.Fixture

const LAYOUT := "res://scenes/main_screen.tscn"
const PLAY := "res://scenes/play.tscn"
const REGULAR := "res://fonts/JetBrainsMonoNL-Regular.woff2"

const CALM := "4caf7a"
const AMBER := "e0a030"
const DANGER := "d04848"
const DIM_TEXT := "a8a8bc"

## The table of "The look of each part" with the font sizes of R4: type, variation, font
## size (0 where there is no text), nodes. A name that occurs more than once has its region
## before it. The upgrade buttons, plain at size 12, are added by _looks.
const LOOKS := [
	["Panel", "ScreenBackground", 0, ["Background"]],
	["Panel", "ShadePanel", 0, ["GameOverShade"]],
	["PanelContainer", "", 0, ["SignalPanel", "ActionsPanel", "LogPanel", "KnownWorldsPanel",
		"SecurityPanel", "ResearchPanel", "GameOverPanel", "TurnReportPanel"]],
	["Label", "DataLabel", 14, ["TurnLabel", "ResourcesLabel", "ThreatsLabel", "ArchiveLabel",
		"DetectionMeter/ValueLabel", "UniverseMeter/ValueLabel", "InternalMeter/ValueLabel",
		"AttemptsLabel", "CurrentLabel", "QueueLabel", "ReportChanges",
		"SummaryTurn", "SummaryDetection", "SummaryInternal", "SummaryResources"]],
	["Label", "DataLabel", 12, ["DecoyStatus"]],
	["Label", "DetailLabel", 12, ["DoNothingDetail", "QuantumSpyDetail", "StealthProbeDetail",
		"RelativisticStrikeDetail", "DimensionalCollapseDetail",
		"ScramblersDetail", "SecretPoliceDetail", "RetrievalTeamDetail", "BuildDecoyDetail",
		"EmergencyTeleportDetail",
		"EmergencyCollapseDetail", "WaitItOutDetail", "InvestigateDetail", "IgnoreDetail",
		"AttackDetail", "ContactDetail", "DestroyDetail"]],
	["Label", "CaptionLabel", 14, ["SecurityActions/Heading",
		"QuantumGroup/Title", "StealthGroup/Title", "RelativisticGroup/Title",
		"DimensionalGroup/Title", "CoreSystemsGroup/Title", "UniqueSignalsGroup/Title"]],
	["Label", "", 14, ["DetectionMeter/Heading", "UniverseMeter/Heading", "InternalMeter/Heading",
		"ActionsPanel/Heading", "LogPanel/Heading", "KnownWorldsPanel/Heading",
		"SecurityPanel/Heading", "ResearchPanel/Heading",
		"Weapons/Heading", "Defensive/Heading", "SpecialProjects/Heading",
		"AnalyzerTitle", "SignalTitle", "GameOverText", "ReportOutcome"]],
	["Label", "", 32, ["GameOverTitle"]],
	["RichTextLabel", "ConsoleText", 14, ["Readout", "LogText"]],
	["RichTextLabel", "ConsoleText", 12, ["KnownWorldsText"]],
	["Button", "DangerButton", 14, ["DimensionalCollapse"]],
	["Button", "PrimaryButton", 14, ["NewGameButton"]],
	["Button", "", 14, ["MapButton", "FieldManualButton", "OpenAnalyzer", "DoNothing", "QuantumSpy",
		"StealthProbe", "RelativisticStrike", "Scramblers", "SecretPolice", "RetrievalTeam",
		"BuildDecoy", "EmergencyTeleport", "MainMenuButton",
		"EmergencyCollapse", "WaitItOut", "Investigate", "Ignore", "Attack", "Contact", "Destroy"]],
	["Button", "", 12, ["CloseAnalyzer", "NATURAL", "SIMPLE", "COMPLEX", "MATHEMATICAL",
		"BROADCAST", "REPEATING_ECHO"]],
	# Detection is 0 in every situation of T34. The other bands are in T77.
	["ProgressBar", "CalmBar", 0, ["DetectionMeter/Bar"]],
	["ProgressBar", "", 0, ["UniverseMeter/Bar", "InternalMeter/Bar"]],
]

## Its helpers put signals on the scope.
var _play := PlayTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

func _frames(count := 3) -> void:
	for i in count:
		await _root.get_tree().process_frame


## The font a label has in the tree without any theme.
func _default_font() -> Font:
	var label := Label.new()
	_root.add_child(label)
	var font := label.get_theme_font("font")
	label.free()
	return font


## Every control outside the manual and the galactic map.
func _outside_manual(f: Fixture) -> Array:
	return f.screen.find_children("*", "Control", true, false).filter(func(node: Node) -> bool:
		return [f.screen.field_manual, f.screen.galactic_map].all(func(view: Control) -> bool:
			return node != view and not view.is_ancestor_of(node)))


## The name of a node in LOOKS.
func _key(node: Node) -> String:
	if node.name == &"Title":
		return "%s/Title" % node.get_parent().name
	if not node.name in [&"Heading", &"Bar", &"ValueLabel"]:
		return node.name
	var region := node.get_parent()
	while not region.unique_name_in_owner:
		region = region.get_parent()
	return "%s/%s" % [region.name, node.name]


## LOOKS by the name of the node: type, variation, font size.
func _looks() -> Dictionary:
	var result := {}
	for row: Array in LOOKS:
		for key: String in row[3]:
			result[key] = row.slice(0, 3)
	for data: Dictionary in Balance.UPGRADE_TREE:
		result["%s_%s" % [data["group"], data["id"]]] = ["Button", "", 12]
	return result


func _box(node: Control, item: String) -> StyleBoxFlat:
	return node.get_theme_stylebox(item) as StyleBoxFlat


func _fill(bar: ProgressBar) -> Color:
	return _box(bar, "fill").bg_color


# --- The scenes ---

func test_main_t74_theme_t14_shared_theme_and_background() -> String:
	for path: String in [LAYOUT, PLAY]:
		var screen: MainScreen = load(path).instantiate()
		var before := is_same(screen.theme, ConsoleTheme.shared())
		if screen is PlayScreen:
			screen.generator = _play._rng(1)
		var old_min_size := _root.min_size
		var window := Control.new()
		window.size = Vector2(1280, 720)
		window.add_child(screen)
		_root.add_child(window)
		await _frames()
		var problem := ""
		var background := screen.get_node_or_null("Background") as Panel
		if not before or not is_same(screen.theme, ConsoleTheme.shared()):
			problem = "the shared theme is there before the tree: %s, in it: %s" % [
					before, is_same(screen.theme, ConsoleTheme.shared())]
		elif background == null or background.theme_type_variation != &"ScreenBackground":
			problem = "Background is no Panel with the variation ScreenBackground"
		elif _box(background, "panel").bg_color != ConsolePalette.BACKGROUND:
			problem = "Background has the color %s" % _box(background, "panel").bg_color
		elif not background.is_visible_in_tree() or background.get_index() != 0:
			problem = "Background is hidden or not the first child"
		elif background.get_global_rect() != Rect2(Vector2.ZERO, window.size):
			problem = "Background is at %s" % background.get_global_rect()
		window.free()
		_root.min_size = old_min_size
		if problem != "":
			return "%s: %s" % [path, problem]
	return ""


## Also the part of T74 that reads the files. The other scenes come with their own order.
func test_main_t74_theme_t10_scenes_hold_no_look() -> String:
	for path: String in [LAYOUT, PLAY]:
		var text := FileAccess.get_file_as_string(path).replace("\r", "")
		if not text.begins_with("[gd_scene"):
			return "cannot read %s" % path
		for word: String in ["Color(", "StyleBox", "res://fonts", ".woff", ".ttf", ".otf", "FontFile"]:
			if text.contains(word):
				return "%s contains '%s'" % [path, word]
		var themes := 0
		for section in text.split("\n["):
			if not section.begins_with("sub_resource type=\"Theme\""):
				continue
			themes += 1
			var lines := Array(section.split("\n", false)).slice(1)
			if lines != ["default_font_size = 12"]:
				return "%s has a theme with %s" % [path, lines]
		if themes != (1 if path == LAYOUT else 0):
			return "%s has %d themes" % [path, themes]
	return ""


# --- Fonts ---

func test_main_t75_fonts_and_sizes() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		_play._put_plain_signal(f.state)
		f.screen.redraw()
		var theme := ConsoleTheme.shared()
		var regular := theme.get_font("normal_font", "ConsoleText")
		var fonts := [["Readout", "normal_font", regular], ["LogText", "normal_font", regular],
			["KnownWorldsText", "normal_font", regular],
			["Readout", "bold_font", theme.get_font("bold_font", "ConsoleText")]]
		for wanted in ["TurnLabel", "DetectionMeter/ValueLabel", "StealthProbeDetail"]:
			fonts.append([wanted, "font", regular])
		var plain := _default_font()
		for wanted in ["DoNothing", "SignalTitle", "RELATIVISTIC_STRIKE_PRECISION"]:
			fonts.append([wanted, "font", plain])
		for case: Array in fonts:
			if not is_same(f.find(case[0]).get_theme_font(case[1]), case[2]):
				return "%s has the wrong %s" % [case[0], case[1]]
		var heading: Label = f.find("LogPanel").find_child("Heading", true, false)
		if heading.text != "Event Log" or not is_same(heading.get_theme_font("font"), plain):
			return "the heading '%s' has the wrong font" % heading.text
		if heading.get_theme_font_size("font_size") != 14:
			return "the heading has the wrong size"
		var sizes := {"Readout": 14, "LogText": 14, "KnownWorldsText": 12, "TurnLabel": 14, "DoNothing": 14,
			"StealthProbeDetail": 12, "DecoyStatus": 12, "CloseAnalyzer": 12, "SIMPLE": 12,
			"RELATIVISTIC_STRIKE_PRECISION": 12}
		for wanted: String in sizes:
			var node: Control = f.find(wanted)
			var item := "normal_font_size" if node is RichTextLabel else "font_size"
			if node.get_theme_font_size(item) != sizes[wanted]:
				return "%s has the size %d" % [wanted, node.get_theme_font_size(item)]
		return "")


func test_theme_t16_console_font_for_data_only() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var regular: Font = load(REGULAR)
		for wanted in ["Readout", "LogText", "KnownWorldsText"]:
			if not is_same(f.find(wanted).get_theme_font("normal_font"), regular):
				return "%s is not in the console font" % wanted
		for wanted in ["TurnLabel", "ResourcesLabel", "DetectionMeter/ValueLabel",
				"UniverseMeter/ValueLabel", "InternalMeter/ValueLabel", "AttemptsLabel",
				"StealthProbeDetail", "ScramblersDetail", "DecoyStatus"]:
			if not is_same(f.find(wanted).get_theme_font("font"), regular):
				return "%s is not in the console font" % wanted
		var plain := _default_font()
		var quantum: Label = f.find("QuantumGroup").get_node("Title")
		if quantum.text != "Quantum":
			return "the group title is '%s'" % quantum.text
		for node: Control in [f.screen.signal_title, quantum, f.screen.stealth_probe,
				f.find("ResearchPanel").find_child("Heading", true, false),
				f.find("RELATIVISTIC_STRIKE_PRECISION")]:
			if not is_same(node.get_theme_font("font"), plain):
				return "%s is not in the default font" % node.name
		return "")


## Scope and Spectrum draw with the font they had before.
func test_theme_t19_default_font_of_scope_and_spectrum() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var bare := Control.new()
		_root.add_child(bare)
		var expected := bare.get_theme_default_font()
		bare.free()
		for node: Control in [f.screen.scope, f.screen.spectrum]:
			if expected == null or not is_same(node.get_theme_default_font(), expected):
				return "%s has another default font" % node.name
		return "")


# --- Which part has which look ---

func test_main_t76_theme_t18_look_of_every_node() -> String:
	var looks := _looks()
	var modes := _play._modes()
	var seen := {}
	for mode: String in modes:
		var problem := _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
			var found := _play._enter_mode(f, mode, modes[mode])
			if found != "":
				return found
			for node: Control in _outside_manual(f):
				if not (node is Label or node is RichTextLabel or node is Button
						or node is ProgressBar or node is Panel or node is PanelContainer):
					continue
				var key := _key(node)
				if not looks.has(key):
					return "%s is not in the table" % key
				seen[key] = true
				found = _look_problem(node, looks[key])
				if found != "":
					return "%s %s" % [key, found]
			return "")
		if problem != "":
			return "%s: %s" % [mode, problem]
	for key: String in looks:
		if not seen.has(key):
			return "there is no %s in any situation" % key
	return ""


## The font too, since a variation that no theme knows would go unnoticed.
func _look_problem(node: Control, look: Array) -> String:
	if node.get_class() != look[0]:
		return "is a %s" % node.get_class()
	if node.theme_type_variation != look[1]:
		return "has the variation '%s', not '%s'" % [node.theme_type_variation, look[1]]
	if look[2] == 0:
		return ""
	var prefix := "normal_" if node is RichTextLabel else ""
	var size := node.get_theme_font_size(prefix + "font_size")
	if size != look[2]:
		return "has the font size %d, not %d" % [size, look[2]]
	var in_console_font := is_same(node.get_theme_font(prefix + "font"), load(REGULAR))
	if in_console_font != (look[1] in ["DataLabel", "DetailLabel", "ConsoleText"]):
		return "is in the console font: %s" % in_console_font
	return ""


# --- The detection meter ---

func test_main_t77_bands_of_the_detection_meter() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		var bar := f.screen.detection_bar
		var label_color := f.screen.detection_value.get_theme_color("font_color")
		var other_fill := _fill(f.screen.universe_bar)
		# At 49, the two other meters at each of these values.
		var steps := [[0, 100, "0%"], [49, 100, "49%"], [49, 50, "49%"], [49, 10, "49%"],
			[49, 0, "49%"], [49.99, 100, "49%"], [50, 100, "50%"], [74, 100, "74%"],
			[74.99, 100, "74%"], [75, 100, "75%"], [100, 100, "100%"], [49, 100, "49%"]]
		for step: Array in steps:
			f.state.detection = step[0]
			f.state.universe_stability = step[1]
			f.state.internal_stability = step[1]
			f.screen.redraw()
			var look := [&"CalmBar", ConsolePalette.CALM]
			if step[0] >= 75:
				look = [&"DangerBar", ConsolePalette.DANGER]
			elif step[0] >= 50:
				look = [&"AmberBar", ConsolePalette.AMBER]
			if [bar.theme_type_variation, _fill(bar)] != look:
				return "at %s the bar is '%s' in %s" % [step[0], bar.theme_type_variation, _fill(bar)]
			if f.text("DetectionMeter/ValueLabel") != step[2] \
					or f.screen.detection_value.get_theme_color("font_color") != label_color:
				return "at %s the label says '%s', or has another color" % [
						step[0], f.text("DetectionMeter/ValueLabel")]
			for other: ProgressBar in [f.screen.universe_bar, f.screen.internal_bar]:
				if other.theme_type_variation != &"" or _fill(other) != other_fill or other.value != step[1]:
					return "%s changed its look at %s" % [other.get_parent().name, step[1]]
		f.state.detection = 80.0
		f.screen.redraw()
		if bar.theme_type_variation != &"DangerBar":
			return "at 80 the bar is '%s'" % bar.theme_type_variation
		f.screen.game.new_game()
		f.screen.redraw()
		return "" if bar.theme_type_variation == &"CalmBar" and _fill(bar) == ConsolePalette.CALM \
				else "after New Game the bar is '%s'" % bar.theme_type_variation)


func test_theme_t15_colors_of_the_bands() -> String:
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		for step: Array in [[0.0, CALM, "0%"], [49.0, CALM, "49%"], [49.9, CALM, "49%"],
				[50.0, AMBER, "50%"], [74.0, AMBER, "74%"], [74.9, AMBER, "74%"],
				[75.0, DANGER, "75%"], [100.0, DANGER, "100%"], [74.0, AMBER, "74%"],
				[49.0, CALM, "49%"]]:
			f.state.detection = step[0]
			f.screen.redraw()
			var colors := [f.screen.detection_bar, f.screen.universe_bar, f.screen.internal_bar].map(
					func(bar): return _fill(bar).to_html(false))
			if colors != [step[1], DIM_TEXT, DIM_TEXT] or f.text("DetectionMeter/ValueLabel") != step[2]:
				return "at %s the fills are %s and the label says '%s'" % [
						step[0], colors, f.text("DetectionMeter/ValueLabel")]
		return "")


# --- The danger accent ---

## The situations of T78 and T17: the body gets each, by its name, already drawn.
func _in_each_danger_case(body: Callable) -> String:
	for case: String in ["850 resources", "100 resources", "0 resources", "an ending",
			"a failed-strike choice"]:
		var problem := _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
			if case == "a failed-strike choice":
				_play._put_failed_strike(f.state)
			else:
				_play._put_plain_signal(f.state)
			if case.ends_with(" resources"):
				f.state.resources = case.to_float()
			elif case == "an ending":
				Endings.finish(f.state, &"DETECTED")
			f.screen.redraw()
			if f.screen.dimensional_collapse.disabled != (
					case != "850 resources"):
				return "DimensionalCollapse is disabled: %s" % f.screen.dimensional_collapse.disabled
			if (f.find("EmergencyCollapse") != null) != (case == "a failed-strike choice"):
				return "EmergencyCollapse is there: %s" % (f.find("EmergencyCollapse") != null)
			return body.call(f))
		if problem != "":
			return "%s: %s" % [case, problem]
	return ""


func test_main_t78_danger_accent() -> String:
	return _in_each_danger_case(func(f: Fixture) -> String:
		var button := f.screen.dimensional_collapse
		for item: String in ["normal", "disabled"]:
			var box := button.get_theme_stylebox(item)
			if not is_same(box, ConsoleTheme.shared().get_stylebox(item, "DangerButton")) \
					or is_same(box, f.screen.do_nothing.get_theme_stylebox(item)):
				return "its box '%s' is not that of a DangerButton" % item
		var marked := f.buttons().filter(func(other): return other.theme_type_variation == &"DangerButton")
		return "" if marked == [button] else "the accent is on %s" % [marked])


## By the border that is drawn, in any state of the button. Hidden ones too.
func test_theme_t17_only_one_button_has_the_red_border() -> String:
	return _in_each_danger_case(func(f: Fixture) -> String:
		var red := f.buttons().filter(func(button: Button) -> bool:
			return ["normal", "hover", "pressed", "disabled"].any(func(item: String) -> bool:
				var box := _box(button, item)
				return box.border_color.to_html(false) == DANGER and box.get_border_width_min() > 0))
		return "" if red == [f.screen.dimensional_collapse] else "a red border is on %s" % [red])


# --- Sizes ---

## Shows everything, with long values, wider than play can get. Returns "" or a problem.
func _fill_to_the_widest(f: Fixture, special: bool, open: bool) -> String:
	_play._put_plain_signal(f.state)
	if special:
		Research.reveal_ghost_project(f.state)
	f.state.resources = 9999.9
	f.state.decoys = 99
	f.state.retrieval_teams = 12
	f.screen.redraw()
	var problem := f.press("OpenAnalyzer") if open else ""
	_play._widest_upgrade_labels(f)
	for wanted in ["BuildDecoy", "DecoyRow", "BuildDecoyDetail", "EmergencyTeleport", "EmergencyTeleportDetail"]:
		f.find(wanted).show()
	for wanted in ["QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]:
		f.find(wanted + "Detail").text = "Cost: 1000 res\nEffectiveness: 100%"
	await _frames()
	if problem == "" and (f.text("ResourcesLabel") != "Resources: 9999.9 (+7)"
			or f.text("UniverseMeter/ValueLabel") != "100%"
			or f.screen.special_projects.visible != special
			or f.screen.analyzer_panel.visible != open
			or f.shown_in("SecurityActions").size() != 5):
		problem = "not everything is shown"
	return problem


## With an empty list of known worlds and with one of 12. Prints the figures.
func test_theme_t20_least_size_of_the_screen() -> String:
	var problems := PackedStringArray()
	for special: bool in [true, false]:
		for open: bool in [false, true]:
			for worlds: int in [0, 12]:
				var f := Fixture.new(_play._rng(1))
				if worlds > 0:
					_play._put_full_list(f.state)
				var problem := await _fill_to_the_widest(f, special, open)
				var least := f.screen.get_combined_minimum_size()
				var case := "Special Projects %s, analyzer panel %s, %d known worlds" % [
						"shown" if special else "hidden", "open" if open else "closed", worlds]
				print("  play screen, %s: least size %s" % [case, least])
				if problem == "" and f.text("KnownWorldsText").count("KW-") != worlds:
					problem = "the list is '%s'" % f.text("KnownWorldsText")
				elif problem == "" and (least.x > 1280 or least.y > 720 or f.screen.size != f.window.size):
					problem = "it needs %s and is %s" % [least, f.screen.size]
				f.close()
				if problem != "":
					problems.append("%s: %s" % [case, problem])
	return "; ".join(problems)
