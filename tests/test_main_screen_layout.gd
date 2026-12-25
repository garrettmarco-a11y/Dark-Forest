extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.
## Names and texts are literals copied from hub/specs/. The scene is never added
## to the scene tree, so _ready does not run and nothing is laid out here.

const SCENE := "res://scenes/main_screen.tscn"

## Each named node, by the path of named regions above it.
const REGIONS := {
	"": ["Header", "Meters", "Centre", "Bottom", "GameOver"],
	"Header": [
		"TurnLabel", "ResourcesLabel", "ResearchPointsLabel",
		"UpgradePointsLabel", "ThreatsLabel", "ArchiveLabel",
	],
	"Meters": ["DetectionMeter", "UniverseMeter", "InternalMeter"],
	"Meters/DetectionMeter": ["Heading", "Bar", "ValueLabel"],
	"Meters/UniverseMeter": ["Heading", "Bar", "ValueLabel"],
	"Meters/InternalMeter": ["Heading", "Bar", "ValueLabel"],
	"Centre": ["SignalPanel", "ActionsPanel", "LogPanel"],
	"Centre/SignalPanel": ["SignalTitle", "Readout"],
	"Centre/ActionsPanel": ["Heading", "ActionButtons", "ChoiceButtons"],
	"Centre/ActionsPanel/ActionButtons": [
		"DoNothing", "DoNothingDetail", "QuantumSpy", "QuantumSpyDetail",
		"StealthProbe", "StealthProbeDetail", "RelativisticStrike", "RelativisticStrikeDetail",
		"DimensionalCollapse", "DimensionalCollapseDetail",
	],
	"Centre/LogPanel": ["Heading", "LogText"],
	"Bottom": ["SecurityPanel", "ResearchPanel"],
	"Bottom/SecurityPanel": ["Heading", "SecurityActions", "DefenseStatus"],
	"Bottom/SecurityPanel/SecurityActions": [
		"Heading", "Scramblers", "ScramblersDetail", "SecretPolice", "SecretPoliceDetail",
		"RetrievalTeam", "RetrievalTeamDetail", "BuildDecoy", "BuildDecoyDetail",
		"EmergencyTeleport", "EmergencyTeleportDetail",
	],
	"Bottom/SecurityPanel/DefenseStatus": [
		"Heading", "ScramblerStatus", "PoliceStatus", "RetrievalStatus", "DecoyStatus",
	],
	"Bottom/ResearchPanel": ["Heading", "ResearchStatus", "UpgradeTrees"],
	"Bottom/ResearchPanel/ResearchStatus": ["RpLabel", "CurrentLabel", "QueueLabel"],
	"Bottom/ResearchPanel/UpgradeTrees": ["Weapons", "Defensive", "SpecialProjects"],
	"Bottom/ResearchPanel/UpgradeTrees/Weapons": [
		"Heading", "QUANTUM_SPY", "STEALTH_PROBE", "RELATIVISTIC_STRIKE", "DIMENSIONAL_COLLAPSE",
	],
	"Bottom/ResearchPanel/UpgradeTrees/Defensive": ["Heading", "CORE_SYSTEMS"],
	"Bottom/ResearchPanel/UpgradeTrees/SpecialProjects": ["Heading", "UNIQUE_SIGNALS"],
	"GameOver": ["GameOverPanel"],
	"GameOver/GameOverPanel": ["GameOverTitle", "GameOverText", "NewGameButton"],
}

## The text of each fixed heading, label and button, and the turn 1 stand-ins.
const TEXTS := {
	"TurnLabel": "Turn: 1",
	"ResourcesLabel": "Resources: 857.0",
	"ResearchPointsLabel": "Research Points (RP): 5.5",
	"UpgradePointsLabel": "Upgrade Points: 38.0",
	"ThreatsLabel": "Latent threats: 10",
	"ArchiveLabel": "Catalogued: 0 · Confirmed strikes: 0",
	"DetectionMeter/Heading": "Detection Level",
	"DetectionMeter/ValueLabel": "0%",
	"UniverseMeter/Heading": "Universe Stability",
	"UniverseMeter/ValueLabel": "Stability: 100%",
	"InternalMeter/Heading": "Internal Stability",
	"InternalMeter/ValueLabel": "Loyalty: 80%",
	"SignalTitle": "Signal Analysis",
	"ActionsPanel/Heading": "Operations",
	"DoNothing": "Do Nothing",
	"DoNothingDetail": "No cost",
	"QuantumSpy": "Quantum Spy",
	"StealthProbe": "Stealth Probe",
	"RelativisticStrike": "Relativistic Strike",
	"DimensionalCollapse": "Dimensional Collapse",
	"LogPanel/Heading": "Event Log",
	"SecurityPanel/Heading": "Internal Security",
	"SecurityActions/Heading": "Actions",
	"Scramblers": "Upgrade Scramblers",
	"ScramblersDetail": "75 resources",
	"SecretPolice": "Secret Police",
	"SecretPoliceDetail": "150 resources",
	"RetrievalTeam": "Retrieval Team",
	"RetrievalTeamDetail": "50 resources",
	"BuildDecoy": "Build Decoy",
	"BuildDecoyDetail": "100 resources",
	"EmergencyTeleport": "Emergency Teleport",
	"EmergencyTeleportDetail": "250 resources",
	"DefenseStatus/Heading": "Defense Status",
	"ScramblerStatus": "Signal Scrambler Level: 0 / 3",
	"PoliceStatus": "Secret Police: Inactive",
	"RetrievalStatus": "Retrieval Teams: 1",
	"DecoyStatus": "Decoys Available: 0",
	"ResearchPanel/Heading": "Research & Development",
	"RpLabel": "Research Points (RP): 5.5",
	"CurrentLabel": "Idle",
	"QueueLabel": "Queue: —",
	"Weapons/Heading": "Weapons",
	"Defensive/Heading": "Defensive",
	"SpecialProjects/Heading": "Special Projects",
	"NewGameButton": "New Game",
}

const GROUP_TITLES := {
	"QUANTUM_SPY": "Quantum",
	"STEALTH_PROBE": "Stealth",
	"RELATIVISTIC_STRIKE": "Relativistic",
	"DIMENSIONAL_COLLAPSE": "Dimensional",
	"CORE_SYSTEMS": "Core Systems",
	"UNIQUE_SIGNALS": "Unique Signals",
}

const HIDDEN := [
	"ChoiceButtons", "BuildDecoy", "BuildDecoyDetail", "EmergencyTeleport",
	"EmergencyTeleportDetail", "SpecialProjects", "GameOver",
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
		for path in TEXTS:
			var node := _find(screen, path)
			if node == null:
				return "no %s" % path
			if node.text != TEXTS[path]:
				return "%s is '%s', expected '%s'" % [path, node.text, TEXTS[path]]
		return "")


func test_weapon_details_have_two_lines() -> String:
	return _with_screen(func(screen: Control) -> String:
		var form := RegEx.create_from_string("^Cost: \\d+\\.\\d resources\\nEffectiveness: \\d+%$")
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
		if readout == null or log_text == null:
			return "Readout and LogText must be RichTextLabels"
		if not readout.bbcode_enabled:
			return "Readout has BBCode off"
		if log_text.bbcode_enabled:
			return "LogText has BBCode on"
		for area: RichTextLabel in [readout, log_text]:
			if not area.scroll_active or area.fit_content:
				return "%s does not scroll" % area.name
			if area.autowrap_mode == TextServer.AUTOWRAP_OFF:
				return "%s does not wrap" % area.name
		return "")


func test_bars() -> String:
	return _with_screen(func(screen: Control) -> String:
		var values := {"DetectionMeter": 0.0, "UniverseMeter": 100.0, "InternalMeter": 80.0}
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


func test_sizes_and_overlay() -> String:
	return _with_screen(func(screen: Control) -> String:
		if screen.theme == null or screen.theme.default_font_size != 14:
			return "the font size is not 14"
		if _find(screen, "LogPanel").custom_minimum_size.x < 300.0:
			return "the log can be less than 300 wide"
		if _find(screen, "QueueLabel").text_overrun_behavior != TextServer.OVERRUN_TRIM_ELLIPSIS:
			return "QueueLabel is not cut with an ellipsis"
		if _find(screen, "GameOver").mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return "the area around GameOverPanel catches the mouse"
		var panel: Control = _find(screen, "GameOverPanel")
		var style := panel.get("theme_override_styles/panel") as StyleBoxFlat
		if style == null or style.bg_color.a != 1.0:
			return "GameOverPanel is not opaque"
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
		return "")
