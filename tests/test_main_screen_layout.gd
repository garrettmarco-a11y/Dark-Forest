extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.
## Names and texts are literals copied from hub/specs/. Only T39,
## scope.md T20, the sizes and the tests of Content add the scene to the scene tree. In the other tests _ready does not run and nothing is laid out.

const SCENE := "res://scenes/main_screen.tscn"

## Each named node, by the path of named regions above it.
const REGIONS := {
	"": ["Background", "Content", "TurnReport", "GameOver"],
	"Content": ["Header", "Meters", "Centre", "Bottom"],
	"Header": [
		"TurnLabel", "ResourcesLabel", "ThreatsLabel", "ArchiveLabel", "MapButton",
		"FieldManualButton",
	],
	"Meters": ["DetectionMeter", "UniverseMeter", "InternalMeter"],
	"Meters/DetectionMeter": ["Heading", "Bar", "ValueLabel"],
	"Meters/UniverseMeter": ["Heading", "Bar", "ValueLabel"],
	"Meters/InternalMeter": ["Heading", "Bar", "ValueLabel"],
	"Centre": ["SignalPanel", "ActionsPanel", "LogPanel", "KnownWorldsPanel"],
	"Centre/SignalPanel": ["TitleRow", "SignalBody"],
	"Centre/SignalPanel/TitleRow": ["SignalTitle", "OpenAnalyzer"],
	"Centre/SignalPanel/SignalBody": ["Scope", "Readout", "AnalyzerPanel"],
	"Centre/SignalPanel/SignalBody/AnalyzerPanel": [
		"AnalyzerTitle", "CloseAnalyzer", "AttemptsLabel", "Spectrum", "Answers",
	],
	"Centre/SignalPanel/SignalBody/AnalyzerPanel/Answers": [
		"NATURAL", "SIMPLE", "COMPLEX", "MATHEMATICAL", "BROADCAST", "REPEATING_ECHO",
	],
	"Centre/ActionsPanel": ["Heading", "ActionButtons", "ChoiceButtons"],
	"Centre/ActionsPanel/ActionButtons": [
		"DoNothing", "DoNothingDetail", "QuantumSpy", "QuantumSpyDetail",
		"StealthProbe", "StealthProbeDetail", "RelativisticStrike", "RelativisticStrikeDetail",
		"DimensionalCollapse", "DimensionalCollapseDetail",
	],
	"Centre/LogPanel": ["Heading", "LogText"],
	"Centre/KnownWorldsPanel": ["Heading", "KnownWorldsText"],
	"Bottom": ["SecurityPanel", "ResearchPanel"],
	"Bottom/SecurityPanel": ["Heading", "SecurityActions"],
	"Bottom/SecurityPanel/SecurityActions": [
		"Heading", "Scramblers", "ScramblersDetail", "SecretPolice", "SecretPoliceDetail",
		"RetrievalTeam", "RetrievalTeamDetail", "BuildDecoy", "DecoyRow",
		"EmergencyTeleport", "EmergencyTeleportDetail",
	],
	"Bottom/SecurityPanel/SecurityActions/DecoyRow": ["BuildDecoyDetail", "DecoyStatus"],
	"Bottom/ResearchPanel": ["Heading", "ResearchStatus", "UpgradeTrees"],
	"Bottom/ResearchPanel/ResearchStatus": ["CurrentLabel", "QueueLabel"],
	"Bottom/ResearchPanel/UpgradeTrees": ["Weapons", "Defensive", "SpecialProjects"],
	"Bottom/ResearchPanel/UpgradeTrees/Weapons": [
		"Heading", "QUANTUM_SPY", "STEALTH_PROBE", "RELATIVISTIC_STRIKE", "DIMENSIONAL_COLLAPSE",
	],
	"Bottom/ResearchPanel/UpgradeTrees/Defensive": ["Heading", "CORE_SYSTEMS"],
	"Bottom/ResearchPanel/UpgradeTrees/SpecialProjects": ["Heading", "UNIQUE_SIGNALS"],
	"TurnReport": ["TurnReportPanel"],
	"TurnReport/TurnReportPanel": ["ReportOutcome", "ReportChanges"],
	"GameOver": ["GameOverShade", "GameOverPanel"],
	"GameOver/GameOverPanel": [
		"GameOverTitle", "GameOverText", "GameOverSummary", "NewGameButton", "MainMenuButton",
	],
	"GameOver/GameOverPanel/GameOverSummary": [
		"SummaryTurn", "SummaryDetection", "SummaryInternal", "SummaryResources",
	],
}

## The text of each fixed heading, label and button.
const TEXTS := {
	"MapButton": "Map",
	"FieldManualButton": "Field Manual",
	"DetectionMeter/Heading": "Detection Level",
	"UniverseMeter/Heading": "Universe Stability",
	"InternalMeter/Heading": "Internal Stability",
	"OpenAnalyzer": "Open Frequency Analyzer",
	"AnalyzerTitle": "Frequency Analysis — match the peak pattern",
	"CloseAnalyzer": "Close Analyzer",
	"Answers/NATURAL": "Natural noise",
	"Answers/SIMPLE": "Simple pulse",
	"Answers/COMPLEX": "Complex beat",
	"Answers/MATHEMATICAL": "Stepped math",
	"Answers/BROADCAST": "Broadcast",
	"Answers/REPEATING_ECHO": "Echo decay",
	"ActionsPanel/Heading": "Operations",
	"DoNothing": "Do Nothing",
	"QuantumSpy": "Quantum Spy",
	"StealthProbe": "Stealth Probe",
	"RelativisticStrike": "Relativistic Strike",
	"DimensionalCollapse": "Dimensional Collapse",
	"LogPanel/Heading": "Event Log",
	"KnownWorldsPanel/Heading": "Known Worlds",
	"SecurityPanel/Heading": "Internal Security",
	"SecurityActions/Heading": "Actions",
	"Scramblers": "Upgrade Scramblers",
	"SecretPolice": "Secret Police",
	"RetrievalTeam": "Retrieval Team",
	"BuildDecoy": "Build Decoy",
	"EmergencyTeleport": "Emergency Teleport",
	"ResearchPanel/Heading": "Research & Development",
	"Weapons/Heading": "Weapons",
	"Defensive/Heading": "Defensive",
	"SpecialProjects/Heading": "Special Projects",
	"NewGameButton": "New Game",
	"MainMenuButton": "Main Menu",
}

## What each label that a redraw sets says in the scene by itself (R13).
const STAND_INS := {
	"TurnLabel": "Turn: —",
	"ResourcesLabel": "Resources: —",
	"ThreatsLabel": "Latent threats: —",
	"ArchiveLabel": "Catalogued: — · Confirmed strikes: —",
	"DetectionMeter/ValueLabel": "—",
	"UniverseMeter/ValueLabel": "—",
	"InternalMeter/ValueLabel": "—",
	"SignalTitle": "Signal: —",
	"AttemptsLabel": "Attempts remaining: — · Wrong match raises detection",
	"DoNothingDetail": "—",
	"QuantumSpyDetail": "Cost: —\nEffectiveness: —",
	"StealthProbeDetail": "Cost: —\nEffectiveness: —",
	"RelativisticStrikeDetail": "Cost: —\nEffectiveness: —",
	"DimensionalCollapseDetail": "Cost: —\nEffectiveness: —",
	"ScramblersDetail": "— res · level —",
	"SecretPoliceDetail": "— res · —",
	"RetrievalTeamDetail": "— res · — teams",
	"BuildDecoyDetail": "— res",
	"EmergencyTeleportDetail": "— res",
	"DecoyStatus": "Decoys: —",
	"CurrentLabel": "Researching: —",
	"QueueLabel": "Queue: …",
}

## Empty in the scene by itself (R13).
const EMPTY := [
	"Readout", "LogText", "KnownWorldsText", "ReportOutcome", "ReportChanges", "GameOverTitle", "GameOverText",
	"SummaryTurn", "SummaryDetection", "SummaryInternal", "SummaryResources",
]

## Every button of the scene by itself, in tree order.
const BUTTONS := [
	"MapButton", "FieldManualButton",
	"OpenAnalyzer", "CloseAnalyzer",
	"NATURAL", "SIMPLE", "COMPLEX", "MATHEMATICAL", "BROADCAST", "REPEATING_ECHO",
	"DoNothing", "QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse",
	"Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy", "EmergencyTeleport",
	"NewGameButton", "MainMenuButton",
]

const GROUP_TITLES := {
	"QUANTUM_SPY": "Quantum",
	"STEALTH_PROBE": "Stealth",
	"RELATIVISTIC_STRIKE": "Relativistic",
	"DIMENSIONAL_COLLAPSE": "Dimensional",
	"CORE_SYSTEMS": "Core Systems",
	"UNIQUE_SIGNALS": "Unique Signals",
}

const HIDDEN := [
	"OpenAnalyzer", "AnalyzerPanel", "ChoiceButtons", "BuildDecoy", "DecoyRow", "EmergencyTeleport",
	"EmergencyTeleportDetail", "SpecialProjects", "TurnReport", "GameOver",
]


## Instantiates the scene, runs the check on it and frees it again.
func _with_screen(check: Callable) -> String:
	var screen: Control = load(SCENE).instantiate()
	var result: String = check.call(screen)
	screen.free()
	return result


## Follows named regions down from the screen, passing through spacing
## containers. Among nodes of the same name, the nearest one is found.
func _find(screen: Node, path: String) -> Node:
	var node := screen
	for part in path.split("/", false):
		node = _nearest(node, part)
		if node == null:
			return null
	return node


func _nearest(from: Node, wanted: String) -> Node:
	var level: Array[Node] = from.get_children()
	while not level.is_empty():
		var next: Array[Node] = []
		for node in level:
			if node.name == wanted:
				return node
			next.append_array(node.get_children())
		level = next
	return null


func _all_nodes(from: Node) -> Array[Node]:
	var nodes: Array[Node] = [from]
	for child in from.get_children():
		nodes.append_array(_all_nodes(child))
	return nodes


## The names of the buttons below a region, in tree order.
func _button_names(region: Node) -> Array:
	return _all_nodes(region).filter(func(n): return n is Button).map(func(n): return String(n.name))


## Compares the texts of nodes. Returns "" or the first that differs.
func _check_texts(screen: Node, expected: Dictionary) -> String:
	for path in expected:
		var node := _find(screen, path)
		if node == null:
			return "no %s" % path
		if node.text != expected[path]:
			return "%s is '%s', expected '%s'" % [path, node.text, expected[path]]
	return ""


func test_every_named_node_is_in_its_region() -> String:
	return _with_screen(func(screen: Control) -> String:
		if screen.name != &"MainScreen":
			return "the root is named %s" % screen.name
		for region in REGIONS:
			var parent := _find(screen, region)
			if parent == null:
				return "no region %s" % region
			for wanted in REGIONS[region]:
				if _nearest(parent, wanted) == null:
					return "no %s in %s" % [wanted, region]
		return "")


## Names of the prototype's status block, which may not come back (R8).
const REMOVED := ["DefenseStatus", "ScramblerStatus", "PoliceStatus", "RetrievalStatus"]


## T2, on the screen that is played.
func test_t2_every_name_on_the_play_screen() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var old_min_size := tree.root.min_size
	var screen: PlayScreen = load("res://scenes/play.tscn").instantiate()
	screen.generator = RandomNumberGenerator.new()
	screen.generator.seed = 1
	tree.root.add_child(screen)
	var problem := _check_names_in_play(screen)
	screen.free()
	tree.root.min_size = old_min_size
	return problem


func _check_names_in_play(screen: PlayScreen) -> String:
	for region: String in REGIONS:
		for wanted: String in REGIONS[region]:
			var parent := _find(screen, region)
			if parent == null or _nearest(parent, wanted) == null:
				return "no %s in '%s'" % [wanted, region]
	var problem := _check_texts(screen, TEXTS)
	if problem != "":
		return problem
	for node in _all_nodes(screen):
		if String(node.name) in REMOVED or str(node.get("text")).contains("Defense Status"):
			return "%s is still there" % screen.get_path_to(node)
	var children := screen.get_children().map(func(n): return String(n.name))
	if children != ["Background", "Content", "TurnReport", "GameOver", "FieldManual", "GalacticMap"]:
		return "the children of MainScreen are %s" % [children]
	for node in _all_nodes(screen.content):
		if String(node.name).begins_with("GameOver") or String(node.name).begins_with("Summary") \
				or node.name in [&"NewGameButton", &"MainMenuButton"]:
			return "%s is inside Content" % node.name
	if not screen.readout.bbcode_enabled or screen.log_text.bbcode_enabled:
		return "BBCode is off in the readout or on in the log"
	return ""


## T2: the parts of the signal panel stand in the order of the tree of regions.
func test_t2_order_in_the_signal_panel() -> String:
	return _with_screen(func(screen: Control) -> String:
		for region in REGIONS:
			if not region.begins_with("Centre/SignalPanel"):
				continue
			var found := _all_nodes(_find(screen, region)).map(func(n): return String(n.name)).filter(
					func(node_name): return node_name in REGIONS[region])
			if found != REGIONS[region]:
				return "%s has %s" % [region, found]
		if not _find(screen, "Scope") is ScopeView or not _find(screen, "Spectrum") is SpectrumView:
			return "Scope or Spectrum has the wrong script"
		var answers := _find(screen, "Answers") as GridContainer
		return "" if answers != null and answers.columns == 2 else "Answers is not a grid of two columns")


func test_names_are_unique() -> String:
	return _with_screen(func(screen: Control) -> String:
		var seen := {}
		for node in _all_nodes(screen):
			seen[node.name] = seen.get(node.name, 0) + 1
		for region in REGIONS:
			for wanted in REGIONS[region]:
				var expected := 3 if wanted in ["Bar", "ValueLabel"] else 1
				if wanted != "Heading" and seen.get(StringName(wanted), 0) != expected:
					return "%s occurs %d times" % [wanted, seen.get(StringName(wanted), 0)]
		return "")


func test_texts() -> String:
	return _with_screen(func(screen: Control) -> String:
		var problem := _check_texts(screen, TEXTS)
		return problem if problem != "" else _check_texts(screen, STAND_INS))


func test_weapon_details_have_two_lines() -> String:
	return _with_screen(func(screen: Control) -> String:
		var form := RegEx.create_from_string("^Cost: —\\nEffectiveness: —$")
		for weapon in ["QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]:
			var text: String = _find(screen, weapon + "Detail").text
			if form.search(text) == null:
				return "%sDetail is '%s'" % [weapon, text]
		return "")


## A raw line break inside a quoted value becomes a carriage return and a line
## break when Git checks the scene out on Windows. The Godot editor writes raw
## breaks when it saves, so this fails on every platform until they are escaped.
func test_scene_has_no_raw_line_breaks_in_texts() -> String:
	var lines := FileAccess.get_file_as_string(SCENE).replace("\r", "").split("\n")
	if lines.size() < 2:
		return "cannot read %s" % SCENE
	var open_value := RegEx.create_from_string("^[\\w/]+ = \"([^\"\\\\]|\\\\.)*$")
	for i in lines.size():
		if open_value.search(lines[i]) != null:
			return "line %d has a raw line break in its text; write it as \\n" % (i + 1)
	return ""


func test_button_order() -> String:
	return _with_screen(func(screen: Control) -> String:
		var actions := _button_names(_find(screen, "ActionButtons"))
		if actions != ["DoNothing", "QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]:
			return "action buttons: %s" % [actions]
		var security := _button_names(_find(screen, "SecurityActions"))
		if security != ["Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy", "EmergencyTeleport"]:
			return "security buttons: %s" % [security]
		return "")


func test_upgrade_groups() -> String:
	return _with_screen(func(screen: Control) -> String:
		for id in GROUP_TITLES:
			var container := _find(screen, "UpgradeTrees/" + id)
			if container == null or not container is Container:
				return "no container %s" % id
			if container.get_child_count() != 0:
				return "%s is not empty" % id
			var title := container.get_parent().get_child(container.get_index() - 1) as Label
			if title == null or title.text != GROUP_TITLES[id]:
				return "%s is not under the title '%s'" % [id, GROUP_TITLES[id]]
			if container.theme == null or container.theme.default_font_size != 12:
				return "%s does not give its buttons font size 12" % id
		return "")


func test_text_areas() -> String:
	return _with_screen(func(screen: Control) -> String:
		var readout := _find(screen, "Readout") as RichTextLabel
		var log_text := _find(screen, "LogText") as RichTextLabel
		var worlds := _find(screen, "KnownWorldsText") as RichTextLabel
		if readout == null or log_text == null or worlds == null:
			return "Readout, LogText and KnownWorldsText must be RichTextLabels"
		if not readout.bbcode_enabled:
			return "Readout has BBCode off"
		if log_text.bbcode_enabled:
			return "LogText has BBCode on"
		if worlds.bbcode_enabled:
			return "KnownWorldsText has BBCode on"
		for area: RichTextLabel in [readout, log_text, worlds]:
			if not area.scroll_active or area.fit_content:
				return "%s does not scroll" % area.name
			if area.autowrap_mode == TextServer.AUTOWRAP_OFF:
				return "%s does not wrap" % area.name
		return "")


func test_bars() -> String:
	return _with_screen(func(screen: Control) -> String:
		var values := {"DetectionMeter": 0.0, "UniverseMeter": 0.0, "InternalMeter": 0.0}
		for meter in values:
			var bar := _find(screen, meter + "/Bar") as ProgressBar
			if bar == null:
				return "%s has no ProgressBar" % meter
			if bar.min_value != 0.0 or bar.max_value != 100.0:
				return "%s runs from %s to %s" % [meter, bar.min_value, bar.max_value]
			if bar.show_percentage:
				return "%s shows its own percentage" % meter
			if bar.value != values[meter]:
				return "%s stands at %s" % [meter, bar.value]
		return "")


func test_hidden_at_start() -> String:
	return _with_screen(func(screen: Control) -> String:
		var hidden: Array = []
		for node in _all_nodes(screen):
			if node is CanvasItem and not node.visible:
				hidden.append(String(node.name))
		hidden.sort()
		var expected := HIDDEN.duplicate()
		expected.sort()
		if hidden != expected:
			return "hidden: %s, expected %s" % [hidden, expected]
		if _find(screen, "ChoiceButtons").get_child_count() != 0:
			return "ChoiceButtons is not empty"
		return "")


## In the tree, because the box of GameOverPanel comes from the theme.
func test_sizes_and_overlay() -> String:
	return await _in_the_tree(func(screen: Control) -> String:
		if not is_same(screen.theme, ConsoleTheme.shared()) or screen.theme.default_font_size != 14:
			return "the screen does not have the shared theme with font size 14"
		for small in ["CloseAnalyzer", "Answers"]:
			var theme: Theme = _find(screen, small).theme
			if theme == null or theme.default_font_size != 12:
				return "%s does not have font size 12" % small
		if _find(screen, "TitleRow").custom_minimum_size.y != 28.0:
			return "TitleRow can be less than 28 high"
		if _find(screen, "Spectrum").custom_minimum_size != Vector2(200, 60):
			return "the smallest size of Spectrum is not 200x60"
		if _find(screen, "LogPanel").custom_minimum_size.x != 390.0:
			return "the least width of the log is not 390"
		if _find(screen, "QueueLabel").text_overrun_behavior != TextServer.OVERRUN_TRIM_ELLIPSIS:
			return "QueueLabel is not cut with an ellipsis"
		var shade := _find(screen, "GameOverShade") as Panel
		if shade == null or shade.mouse_filter != Control.MOUSE_FILTER_STOP:
			return "GameOverShade is not a Panel that stops the mouse"
		if shade.theme_type_variation != &"ShadePanel":
			return "GameOverShade has the variation '%s'" % shade.theme_type_variation
		var panel: Control = _find(screen, "GameOverPanel")
		# So that the mouse reaches the shade beside the panel.
		if panel.get_parent().mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return "the container that centres GameOverPanel catches the mouse"
		if _find(screen, "GameOverTitle").get_theme_font_size("font_size") != 32:
			return "GameOverTitle does not have font size 32"
		for label in ["GameOverTitle", "GameOverText"]:
			if _find(screen, label).custom_minimum_size.x < 500.0:
				return "%s has no fixed least width" % label
		if panel.has_theme_stylebox_override("panel") or panel.theme_type_variation != &"":
			return "GameOverPanel is not a plain PanelContainer"
		var style := panel.get_theme_stylebox("panel") as StyleBoxFlat
		if style == null or style.bg_color.a != 1.0:
			return "GameOverPanel is not opaque"
		var margin := panel.get_child(0) as MarginContainer
		if margin == null or not margin.is_ancestor_of(_find(screen, "GameOverTitle")):
			return "the content of GameOverPanel is not in a MarginContainer"
		var margins := ["left", "top", "right", "bottom"].map(
				func(side): return margin.get_theme_constant("margin_" + side))
		if margins != [20, 16, 20, 16]:
			return "the margins in GameOverPanel are %s" % [margins]
		if panel.custom_minimum_size.x > 560.0:
			return "GameOverPanel is more than 560 wide"
		return "")


## The script's variables are filled only in the scene tree, so this checks
## that each node path written in it leads to a node.
func test_script_paths_exist() -> String:
	return _with_screen(func(screen: Control) -> String:
		var source: String = screen.get_script().source_code
		var paths := RegEx.create_from_string("= (%[\\w/]+)").search_all(source)
		if paths.is_empty():
			return "no node paths found in the script"
		for found in paths:
			if screen.get_node_or_null(found.get_string(1)) == null:
				return "no node at %s" % found.get_string(1)
		for id in GROUP_TITLES:
			if screen.upgrade_container(id) != _find(screen, id):
				return "upgrade_container(%s) is wrong" % id
		if screen.detail_label(_find(screen, "StealthProbe")) != _find(screen, "StealthProbeDetail"):
			return "detail_label is wrong"
		for id in REGIONS["Centre/SignalPanel/SignalBody/AnalyzerPanel/Answers"]:
			if screen.answer_button(id) != _find(screen, "Answers/" + id):
				return "answer_button(%s) is wrong" % id
		return "")


func test_t39_scene_by_itself_shows_no_sample_values() -> String:
	return await _in_the_tree(_check_neutral)


## scope.md T20. Also after time has passed, as nobody stops the scope here.
func test_scope_t20_standby_in_the_scene_by_itself() -> String:
	return await _in_the_tree(func(screen: Control) -> String:
		var scope: ScopeView = _find(screen, "Scope")
		if not scope.is_visible_in_tree():
			return "the scope is not shown"
		scope.advance(1.0)
		return "it moves" if scope.scroll_value() != 0.0 else _check_standby(scope))


## Content holds the margin and every region of a run, so that hiding it hides them all and
## its later siblings, such as GameOver, can reach the edges of the window.
func test_content_holds_every_region() -> String:
	return await _in_the_tree(func(screen: Control) -> String:
		var content: Control = screen.get_node("Content")
		var children := screen.get_children().map(func(n): return String(n.name))
		if children != ["Background", "Content", "TurnReport", "GameOver"]:
			return "the children of MainScreen are %s" % [children]
		for wanted in ["Header", "Meters", "Centre", "Bottom"]:
			if not content.is_ancestor_of(_find(screen, wanted)):
				return "%s is not below Content" % wanted
		if content.get_global_rect() != screen.get_global_rect():
			return "Content is at %s, the screen at %s" % [content.get_global_rect(), screen.get_global_rect()]
		var header: Control = _find(screen, "Header")
		if header.global_position - screen.global_position != Vector2(8, 6):
			return "the first region starts at %s" % header.global_position
		return "")


## But Background. While GameOver is hidden, as it is whenever the manual can be opened.
func test_hidden_content_leaves_nothing_visible() -> String:
	return await _in_the_tree(func(screen: Control) -> String:
		var shown := func() -> Array: return screen.find_children("*", "Control", true, false).filter(
				func(node): return node.is_visible_in_tree())
		if not shown.call().has(_find(screen, "FieldManualButton")):
			return "the buttons are not shown before"
		if _find(screen, "GameOver").visible:
			return "GameOver is not hidden"
		screen.get_node("Content").hide()
		return "" if shown.call() == [_find(screen, "Background")] else "visible: %s" % [shown.call()])


## Runs the check on the scene in the scene tree, two frames after it was added.
func _in_the_tree(check: Callable) -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var screen: Control = load(SCENE).instantiate()
	tree.root.add_child(screen)
	await tree.process_frame
	await tree.process_frame
	var problem: String = check.call(screen)
	screen.free()
	return problem


func _check_standby(scope: ScopeView) -> String:
	if scope.texts() != (["— STANDBY —", "NEAR", "FAR", "Awaiting signal…"] as Array[String]):
		return "the scope says %s" % [scope.texts()]
	if not scope.trace_points().is_empty() or not scope.marker().is_empty():
		return "the scope has a trace or a marker"
	return ""


func _check_neutral(screen: Control) -> String:
	var digit := RegEx.create_from_string("[0-9]")
	var stand_ins := 0
	for node in _all_nodes(screen):
		if not (node is Label or node is Button or node is RichTextLabel):
			continue
		if digit.search(node.text) != null:
			return "%s has a digit: '%s'" % [screen.get_path_to(node), node.text]
		# The dash in the analyzer's title is part of a fixed text.
		if node.name != &"AnalyzerTitle" and (node.text.contains("—") or node.text.contains("…")):
			stand_ins += 1
	var problem := _check_texts(screen, STAND_INS)
	if problem != "":
		return problem
	if STAND_INS.size() != 22 or stand_ins != 22:
		return "%d texts are stand-ins, %d are expected, not 22" % [stand_ins, STAND_INS.size()]
	for wanted in EMPTY:
		if _find(screen, wanted).text != "":
			return "%s is not empty: '%s'" % [wanted, _find(screen, wanted).text]
	for meter in ["DetectionMeter", "UniverseMeter", "InternalMeter"]:
		var bar: ProgressBar = _find(screen, meter + "/Bar")
		if bar.value != 0.0:
			return "the bar of %s stands at %s" % [meter, bar.value]
	if _find(screen, "DetectionMeter/Bar").theme_type_variation != &"CalmBar":
		return "the bar of DetectionMeter is not a CalmBar"
	if not is_same(screen.theme, ConsoleTheme.shared()) or not _find(screen, "Background").is_visible_in_tree():
		return "the shared theme or Background is missing"
	# So there are no upgrade buttons and no choice buttons.
	if _button_names(screen) != BUTTONS:
		return "buttons: %s, expected %s" % [_button_names(screen), BUTTONS]
	for wanted in ["OpenAnalyzer", "AnalyzerPanel"]:
		if _find(screen, wanted).visible:
			return "%s is shown" % wanted
	if _find(screen, "MainMenuButton").is_visible_in_tree():
		return "MainMenuButton is shown"
	for wanted in ["MapButton", "FieldManualButton"]:
		var button: Button = _find(screen, wanted)
		if not button.is_visible_in_tree() or button.disabled:
			return "%s is not shown and enabled" % wanted
	for unwanted in ["FieldManual", "GalacticMap"]:
		if _find(screen, unwanted) != null:
			return "the layout scene has a %s" % unwanted
	if not _find(screen, "Spectrum").get_levels().is_empty():
		return "Spectrum has bars"
	return _check_standby(_find(screen, "Scope"))
