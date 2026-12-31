extends RefCounted
## Tests of scenes/field_manual.tscn and scripts/ui/field_manual.gd: what the manual shows,
## its numbers, opening and closing, its code and its look. T1 to T11, T18 to T27,
## T29 to T31, T33 and T34 of hub/specs/field_manual.md, whose numbers these are. T12 to
## T16, T28, T32 and T42 are in test_field_manual_window.gd, T17 is in
## test_field_manual_in_play.gd and T35 to T41 and T43 to T45 are in
## test_field_manual_threats.gd.
## Names and texts are written out here on purpose.

const Helpers := preload("res://tests/helpers.gd")
const Sources := preload("res://tests/test_sources.gd")
const Support := preload("res://tests/test_app_support.gd")

const SCENE := "res://scenes/field_manual.tscn"
const SCRIPT := "res://scripts/ui/field_manual.gd"

const SHAPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
]
const PHASES: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL", &"ANOMALOUS"]

## Every text of the open manual from top to bottom, with today's numbers. Only the cost
## of the Quantum Spy is read from its constant (T4). A text inside a part has the part's
## name before its own.
const TEXTS := [
	["ManualTitle", "Field Manual"],
	["Close", "Close"],
	["ShapesHeading", "The shapes"],
	["ShapesIntro", "The shape of the trace shows the modulation. A shape alone never proves a civilization: the origin must be a habitable planet as well. Signals with the same modulation differ in how fast and how high the trace swings; the kind of shape is what counts."],
	["Shape_NATURAL/ShapeName", "Natural noise"],
	["Shape_NATURAL/ShapeLine", "Jagged noise over a slow swell. Suggests a natural source, not a civilization."],
	["Shape_SIMPLE/ShapeName", "Simple pulse"],
	["Shape_SIMPLE/ShapeLine", "Even square pulses. Suggests a natural source, however regular it looks."],
	["Shape_COMPLEX/ShapeName", "Complex beat"],
	["Shape_COMPLEX/ShapeLine", "A wave that swells and fades. Suggests a civilization, if the origin is a habitable planet."],
	["Shape_MATHEMATICAL/ShapeName", "Stepped math"],
	["Shape_MATHEMATICAL/ShapeLine", "Flat steps at different levels. Suggests a civilization, if the origin is a habitable planet."],
	["Shape_BROADCAST/ShapeName", "Broadcast"],
	["Shape_BROADCAST/ShapeLine", "A fast wave under a slow, wide envelope. Suggests a civilization, if the origin is a habitable planet."],
	["Shape_REPEATING_ECHO/ShapeName", "Echo decay"],
	["Shape_REPEATING_ECHO/ShapeLine", "A burst that dies away. No ordinary signal has this shape, so as an answer it is always wrong. It belongs to an anomaly, and the scope does not show those."],
	["PhasesHeading", "The colors"],
	["PhasesIntro", "The color of the trace shows how the source moves. It says nothing about the modulation. A blue shift squeezes some of the waves a little and a red shift stretches them, but the kind of shape stays the same. A Hunter turns the scope to a red alert, whatever its shift, and is hostile whatever its shape."],
	["Phase_BLUE_SHIFT/PhaseSample/PhaseLabel", "◀◀ BLUE SHIFT · APPROACHING"],
	["Phase_BLUE_SHIFT/PhaseMeaning", "Blue. The source is moving toward you."],
	["Phase_RED_SHIFT/PhaseSample/PhaseLabel", "RED SHIFT · RECEEDING ▶▶"],
	["Phase_RED_SHIFT/PhaseMeaning", "Orange-red. The source is moving away from you."],
	["Phase_NEUTRAL/PhaseSample/PhaseLabel", "— NEUTRAL DOPPLER —"],
	["Phase_NEUTRAL/PhaseMeaning", "Gray. No significant shift either way."],
	["Phase_ANOMALOUS/PhaseSample/PhaseLabel", "▲ ANOMALOUS DOPPLER ▲"],
	["Phase_ANOMALOUS/PhaseMeaning", "Violet. A shift that fits none of the others. No ordinary signal has it. It belongs to anomalies, and for an anomaly the scope goes to standby, so do not expect to see this color."],
	["AnalyzerHeading", "The frequency analyzer"],
	["AnalyzerUse", "Open Frequency Analyzer, or a click on the scope, shows the signal as bars, from low to high frequency. Compare the bars with the shape on the scope and pick the answer that fits. This costs no resources and does not end the turn."],
	["AnalyzerAttempts", "Attempts on each signal: 2. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal."],
	["AnalyzerWrong", "A wrong answer uses up an attempt and raises detection by 10. If that takes detection to 100, the run is over."],
	["AnalyzerRight", "A right answer adds the verified modulation to the readout, and whether a technosignature is present. It also takes a turn off the research project in progress, if there is a project."],
	["AnalyzerNoise", "Distant signals are noisier: the farther away the source, the less the bars can be trusted. Look at the scope as well."],
	["AnalyzerClosed", "The analyzer cannot be used on an anomaly or a Hunter, or while a failed strike waits for your decision."],
	["SourcesHeading", "What each source reveals"],
	["SourcesIntro", "What you learn is added to the readout and stays there until the next signal."],
	["SourceAnalyzer/SourceName", "Frequency Analyzer"],
	["SourceAnalyzer/SourceReveals", "The modulation, and whether a technosignature is present."],
	["SourceProbe/SourceName", "Stealth Probe"],
	["SourceProbe/SourceReveals", "The threat profile: whether there are hostile indicators."],
	["SourceSpy/SourceName", "Quantum Spy"],
	["SourceSpy/SourceReveals", "The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection and leaves no trace in the sector. It cannot suppress a hive mind."],
	["SourcesNote", "The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is %d resources, and it rises with distance." % Balance.QUANTUM_SPY_BASE_COST],
	["ThreatsHeading", "What marks a threat"],
	["ThreatsSigns", "Each of these makes a civilization more likely to be a threat: a closing source, a broadcast, and a short range. A closing source has a blue trace, labeled BLUE SHIFT, and the Radial readout line speaks of closing geometry. A broadcast has the shape that the answer button of the analyzer calls Broadcast. The range is on the Range estimate line of the readout."],
	["ThreatsHarmless", "A civilization that is far away and receding, with an orange-red trace labeled RED SHIFT, and that is not a broadcast, is likely harmless."],
	["ThreatsCertain", "No reading is certain by itself. Some civilizations are threats whatever their signal looks like, and some that show these signs are harmless. A Stealth Probe or a Quantum Spy that succeeds can settle it: the Threat profile line then tells whether the civilization is a threat."],
	["ThreatsNoAction", "Taking no action on a harmless civilization is safe: it adds no latent threat. Taking no action on a threat is not safe: it can add a latent threat, and the world can develop and come back. Waiting it out after a failed strike is another matter: it can add a latent threat even when the civilization is harmless."],
	["ThreatsStrike", "Destroying a harmless civilization can add a latent threat as well, because the strike may be seen. If a Quantum Spy has suppressed the target, the strike is not seen and adds none. Destroying a harmless civilization costs no Internal Stability."],
	["WorldsHeading", "Known worlds"],
	["WorldsListed", "A civilization you leave alone goes on the list of known worlds. That happens when you take no action, when you wait it out after a failed strike, and when an emergency collapse misses. Natural sources, Hunters and anomalies never go on the list."],
	["WorldsThreats", "Only a threat develops and returns to the scope. A harmless world stays quiet for the rest of the run. While a world is quiet, the list does not say which kind it is."],
	["WorldsChances", "A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of 10%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is 50%. If there is none, the chance that an advanced world returns is 20%."],
	["WorldsStages", "A world that comes back is developing or advanced, and every strike on it costs 25% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds 1 to detection every turn, whether it is on the scope or not."],
	["WorldsReturn", "A return is another chance to deal with a threat, at a higher price. A world that comes back is always a threat. If you take no action again, no new threat is added, but the world stays on the list. A world you destroy never returns."],
	["MapHeading", "The galactic map"],
	["MapOpening", "During a run, the Map button beside Field Manual, or the M key, opens a chart of the run so far. Close, M or Escape goes back to the run. Opening the map does not end the turn and changes nothing, and nothing can be done to a world from it."],
	["MapSpace", "Your listening post is at the center. The rings mark equal steps of distance. The sectors are named like a compass, with N at the top, and the readout names the sector of a signal."],
	["MapWorlds", "The map shows whether a known world is quiet, has returned or is destroyed. A world that has returned is marked by the stage it last showed. A civilization you destroy before it is ever on the list of known worlds has a mark too. A world stands at the distance at which it was last read, which may be a little off."],
	["MapSignal", "The signal on the scope has a mark of its own, also when it is a known world that has returned. The mark is stretched over the estimated range until a Stealth Probe that succeeds, or a right answer on the analyzer, verifies the range. Then it is sharp. A Quantum Spy does not verify the range. A Hunter comes closer to the center each turn, and its mark shows the turns left."],
	["MapLimits", "The legend shows what each mark means, and pointing at a mark shows a line about it. A quiet world looks the same whether or not it is a threat. A natural source is on the map only while it is on the scope, and an anomaly never is."],
	["TracesHeading", "Traces of your strikes"],
	["TracesLeft", "A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: 5."],
	["TracesCost", "Each live trace adds 10 detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included."],
	["TracesNone", "A strike on a Hunter, or on a target that a Quantum Spy has suppressed, pays nothing for live traces and leaves none of its own."],
	["TracesSeen", "When the sector of the signal has live traces, the sector line of the readout tells how many, and what a hit would add for them. For a Hunter it tells neither. The map shades each sector with a live trace. Pointing at a free place in a shaded sector tells how many traces it has and when the next fades."],
]

## The section on what marks a threat, from top to bottom.
const THREATS_KEYS := ["ThreatsHeading", "ThreatsSigns", "ThreatsHarmless", "ThreatsCertain",
	"ThreatsNoAction", "ThreatsStrike"]

## The section on the galactic map, from top to bottom.
const MAP_KEYS := ["MapHeading", "MapOpening", "MapSpace", "MapWorlds", "MapSignal", "MapLimits"]

## The section on the traces of strikes, from top to bottom.
const TRACES_KEYS := ["TracesHeading", "TracesLeft", "TracesCost", "TracesNone", "TracesSeen"]

const NUMBER_OR_DIGIT := "(?i)\\d|\\b(?:zero|one|two|three|four|five|six|seven|eight|nine|ten" \
		+ "|hundred|once|twice|first|second|both|double|half|third|quarter|twenty)\\b"

const FORBIDDEN := "\\b(?:randf|randi|randf_range|randi_range|randfn|rand_weighted|rand_from_seed" \
		+ "|seed|pick_random|shuffle|randomize|RandomNumberGenerator|Game|GameState|KnownWorlds" \
		+ "|KnownWorld|known_worlds|GalacticMap|MapMarks|struck_worlds|SectorTraces|sector_traces" \
		+ "|warm_sectors|PlayScreen|TitleScreen|MusicPlayer|App|add_log|signal_type" \
		+ "|Signals|Archive|THREAT_SCORE_LIMIT|STRIKE_HARMLESS_THREAT_CHANCE|is_threat)\\b"


## The manual in a plain Control in the root. Not opened yet.
class Fixture:
	var window := Control.new()
	var manual: FieldManual
	## How often `closed` was sent.
	var closings := 0
	## Whether the manual was hidden each time it was.
	var hidden_when_closed := true

	func _init(size := Vector2(1280, 720)) -> void:
		window.size = size
		manual = load(SCENE).instantiate()
		manual.closed.connect(_on_closed)
		window.add_child(manual)
		(Engine.get_main_loop() as SceneTree).root.add_child(window)

	func _on_closed() -> void:
		closings += 1
		hidden_when_closed = hidden_when_closed and not manual.visible

	func free_all() -> void:
		window.free()

	func find(wanted: String) -> Control:
		return manual.find_child(wanted, true, false)

	func scroll() -> ScrollContainer:
		return find("Scroll")

	func close_button() -> Button:
		return find("Close")

	func shapes() -> Array[Node]:
		return find("Shapes").get_children()

	func phase_rows() -> Array[Node]:
		return manual.find_children("Phase_*", "", true, false)

	func scope(id: StringName) -> ScopeView:
		return find("Shape_" + id).get_node("ShapeScope")

	func stop_scopes() -> void:
		for id in SHAPES:
			scope(id).set_process(false)

	## Every Label and Button, hidden ones too, in the order of the tree.
	func text_nodes() -> Array[Node]:
		return manual.find_children("*", "", true, false).filter(
				func(node): return node is Label or node is Button)

	## How many nodes have this as their whole text.
	func count_text(text: String) -> int:
		return text_nodes().filter(func(node): return node.text == text).size()


static func frames(count := 2) -> void:
	for i in count:
		await (Engine.get_main_loop() as SceneTree).process_frame


## Opens a manual, waits, gives it to the body, which may wait and returns "" or a
## problem, and frees it.
func _on_open(body: Callable, still := false) -> String:
	var fixture := Fixture.new()
	fixture.manual.open()
	if still:
		fixture.stop_scopes()
	await frames()
	var problem: String = await body.call(fixture)
	fixture.free_all()
	return problem


func _names(nodes: Array) -> Array:
	return nodes.map(func(node): return String(node.name))


func _code() -> String:
	return Sources.new()._code_only(FileAccess.get_file_as_string(SCRIPT))


# --- What it shows ---

func test_t1_six_shapes_with_the_names_of_the_answers() -> String:
	return await _on_open(func(f: Fixture) -> String:
		var expected := SHAPES.map(func(id): return "Shape_" + id)
		if _names(f.shapes()) != expected:
			return "the shapes are %s" % [_names(f.shapes())]
		if Analyzer.ANSWER_LABELS.size() != 6:
			return "there are %d answers" % Analyzer.ANSWER_LABELS.size()
		for id in SHAPES:
			var label: String = Analyzer.ANSWER_LABELS[id]
			var shown: String = f.find("Shape_" + id).get_node("ShapeName").text
			if shown != label:
				return "%s is called '%s', not '%s'" % [id, shown, label]
			if f.count_text(label) != 1:
				return "'%s' is there %d times" % [label, f.count_text(label)]
		return "")


func test_t2_each_scope_draws_its_own_shape() -> String:
	return await _on_open(func(f: Fixture) -> String:
		for id in SHAPES:
			var scope := f.scope(id)
			if not scope.trace_only or not scope.texts().is_empty():
				return "%s has trace_only %s and the texts %s" % [id, scope.trace_only, scope.texts()]
			if scope.trace_points().size() < 2:
				return "%s has no trace" % id
			for other in SHAPES:
				var reference := ScopeView.new()
				reference.trace_only = true
				reference.size = scope.size
				f.window.add_child(reference)
				reference.set_process(false)
				reference.show_signal(ScopeTrace.example_signal(other, &"NEUTRAL"), false)
				var same := scope.trace_points() == reference.trace_points()
				reference.free()
				if same != (other == id):
					return "%s %s %s" % [id, "is drawn as" if same else "is not drawn as", other]
		return "", true)


func test_t3_four_phases_in_the_colors_of_the_scope() -> String:
	return await _on_open(func(f: Fixture) -> String:
		var expected := PHASES.map(func(id): return "Phase_" + id)
		if _names(f.phase_rows()) != expected:
			return "the phases are %s" % [_names(f.phase_rows())]
		for phase in PHASES:
			var look := ScopeTrace.theme(phase, false)
			var sample: ColorRect = f.find("Phase_" + phase).get_node("PhaseSample")
			var label: Label = sample.get_node("PhaseLabel")
			var shown := [label.text, label.get_theme_color("font_color"), sample.color]
			if shown != [look["label"], look["trace_color"], look["wash"]]:
				return "%s is shown as %s" % [phase, shown]
			if f.count_text(look["label"]) != 1:
				return "'%s' is there %d times" % [look["label"], f.count_text(look["label"])]
		return "")


func test_t4_every_text() -> String:
	return await _on_open(func(f: Fixture) -> String:
		var nodes := f.text_nodes()
		for i in mini(nodes.size(), TEXTS.size()):
			var path := String(f.manual.get_path_to(nodes[i]))
			if not path.ends_with("/" + TEXTS[i][0]) or nodes[i].text != TEXTS[i][1]:
				return "%s says '%s', not %s '%s'" % [path, nodes[i].text, TEXTS[i][0], TEXTS[i][1]]
		if nodes.size() != TEXTS.size():
			return "there are %d texts, not %d" % [nodes.size(), TEXTS.size()]
		for node: Control in [f.manual] + f.manual.find_children("*", "Control", true, false):
			if node.tooltip_text != "":
				return "%s has a tooltip" % node.name
			if node is RichTextLabel or node is LineEdit or node is TextEdit:
				return "%s is another kind of text" % node.name
		var buttons := f.manual.find_children("*", "BaseButton", true, false)
		return "" if _names(buttons) == ["Close"] else "the buttons are %s" % [_names(buttons)])


# --- Numbers ---

## The path of the node that shows a template, from its key (the end of R7d).
func _node_of(key: String) -> String:
	if key == "SourceAnalyzerName":
		return "SourceAnalyzer/SourceName"
	if key.begins_with("Shape_"):
		return key + "/ShapeLine"
	if key.begins_with("Phase_"):
		return key + "/PhaseMeaning"
	if key in ["SourceAnalyzer", "SourceProbe", "SourceSpy"]:
		return key + "/SourceReveals"
	return key


func test_t5_numbers_and_templates() -> String:
	var numbers := FieldManual.numbers()
	# The percentages are worked out here, without FieldManual.percent().
	if numbers != {
		"DECIPHER_ATTEMPTS_PER_SIGNAL": Balance.DECIPHER_ATTEMPTS_PER_SIGNAL,
		"DECIPHER_FAIL_DETECTION": Balance.DECIPHER_FAIL_DETECTION,
		"MAX_DETECTION_LEVEL": Balance.MAX_DETECTION_LEVEL,
		"QUANTUM_SPY_BASE_COST": Balance.QUANTUM_SPY_BASE_COST,
		"KNOWN_WORLD_GROWTH_CHANCE": roundi(100 * Balance.KNOWN_WORLD_GROWTH_CHANCE),
		"KNOWN_WORLD_RETURN_CHANCE": roundi(100 * Balance.KNOWN_WORLD_RETURN_CHANCE),
		"KNOWN_WORLD_ADVANCED_RETURN_CHANCE":
				roundi(100 * Balance.KNOWN_WORLD_ADVANCED_RETURN_CHANCE),
		"KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER":
				roundi(100 * (Balance.KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER - 1)),
		"KNOWN_WORLD_SHOUT_DETECTION": Balance.KNOWN_WORLD_SHOUT_DETECTION,
		"SECTOR_TRACE_TURNS": Balance.SECTOR_TRACE_TURNS,
		"SECTOR_TRACE_DETECTION": Balance.SECTOR_TRACE_DETECTION,
	}:
		return "the numbers are %s" % numbers
	for constant in numbers:
		if not numbers[constant] is int:
			return "%s is not an int" % constant
	var templates := FieldManual.templates()
	if templates.size() != 51:
		return "there are %d templates" % templates.size()
	return await _on_open(func(f: Fixture) -> String:
		for key: String in templates:
			var path := _node_of(key)
			var node := f.find(path.get_slice("/", 0))
			if node != null and path.contains("/"):
				node = node.get_node_or_null(path.get_slice("/", 1))
			if not node is Label:
				return "there is no label %s" % path
			var text := FieldManual.fill(templates[key], numbers)
			if (node as Label).text != text:
				return "%s says '%s', not '%s'" % [path, (node as Label).text, text]
		return "")


func test_t6_other_numbers() -> String:
	var values := {
		"DECIPHER_ATTEMPTS_PER_SIGNAL": 7, "DECIPHER_FAIL_DETECTION": 33, "MAX_DETECTION_LEVEL": 444,
		"QUANTUM_SPY_BASE_COST": 68, "KNOWN_WORLD_GROWTH_CHANCE": 3,
		"KNOWN_WORLD_RETURN_CHANCE": 44, "KNOWN_WORLD_ADVANCED_RETURN_CHANCE": 12,
		"KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER": 66, "KNOWN_WORLD_SHOUT_DETECTION": 5,
		"SECTOR_TRACE_TURNS": 9, "SECTOR_TRACE_DETECTION": 21,
	}
	var expected := {
		"AnalyzerAttempts": "Attempts on each signal: 7. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.",
		"AnalyzerWrong": "A wrong answer uses up an attempt and raises detection by 33. If that takes detection to 444, the run is over.",
		"SourcesNote": "The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is 68 resources, and it rises with distance.",
		"WorldsChances": "A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of 3%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is 44%. If there is none, the chance that an advanced world returns is 12%.",
		"WorldsStages": "A world that comes back is developing or advanced, and every strike on it costs 66% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds 5 to detection every turn, whether it is on the scope or not.",
		"TracesLeft": "A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: 9.",
		"TracesCost": "Each live trace adds 21 detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included.",
	}
	for key in expected:
		var text := FieldManual.fill(FieldManual.templates()[key], values)
		if text != expected[key]:
			return "%s becomes '%s'" % [key, text]
	return ""


func test_t7_numbers_are_not_typed_again() -> String:
	var number := RegEx.create_from_string(NUMBER_OR_DIGIT)
	var texts: Array = FieldManual.templates().values()
	var source := FileAccess.get_file_as_string(SCRIPT)
	for found in RegEx.create_from_string(Sources.STRING_OR_COMMENT).search_all(source):
		if not found.get_string().begins_with("#"):
			texts.append(found.get_string())
	var in_scene := RegEx.create_from_string("(?m)^text = (\"[^\"]*\")").search_all(
			FileAccess.get_file_as_string(SCENE))
	if texts.size() <= 51 or in_scene.size() != 2:
		return "found %d texts in the script and %d in the scene" % [texts.size(), in_scene.size()]
	for found in in_scene:
		texts.append(found.get_string(1))
	for text: String in texts:
		var found := number.search(text)
		if found != null:
			return "'%s' is typed in '%s'" % [found.get_string(), text]
	for constant in ["DECIPHER_ATTEMPTS_PER_SIGNAL", "DECIPHER_FAIL_DETECTION", "MAX_DETECTION_LEVEL",
			"QUANTUM_SPY_BASE_COST", "KNOWN_WORLD_GROWTH_CHANCE", "KNOWN_WORLD_RETURN_CHANCE",
			"KNOWN_WORLD_ADVANCED_RETURN_CHANCE", "KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER",
			"KNOWN_WORLD_SHOUT_DETECTION", "SECTOR_TRACE_TURNS", "SECTOR_TRACE_DETECTION"]:
		if RegEx.create_from_string("\\bBalance\\.%s\\b" % constant).search(_code()) == null:
			return "Balance.%s is not read" % constant
	return ""


func test_t23_percent_rounds() -> String:
	for case in [[0.0, 0], [0.07, 7], [0.10, 10], [0.125, 13], [0.20, 20], [0.29, 29], [0.50, 50],
			[1.0, 100], [1.15 - 1.0, 15], [1.25 - 1.0, 25]]:
		var shown := FieldManual.percent(case[0])
		if shown != case[1]:
			return "%s is shown as %d, not %d" % [case[0], shown, case[1]]
	return ""


func test_t24_the_stages_are_called_as_in_the_rules() -> String:
	var names := Ids.WORLD_STAGES.map(func(stage): return Ids.WORLD_STAGE_NAMES[stage])
	if names.size() != 3:
		return "the stages are %s" % [names]
	var last := -1
	for stage_name: String in names:
		var place := _place_of_word(stage_name, "WorldsChances")
		if place <= last:
			return "'%s' is missing or out of order in WorldsChances" % stage_name
		last = place
	for stage_name: String in names.slice(1):
		if _place_of_word(stage_name, "WorldsStages") == -1:
			return "'%s' is not in WorldsStages" % stage_name
	return ""


## Where the template first has this as a whole word, or -1.
func _place_of_word(word: String, key: String) -> int:
	var found := RegEx.create_from_string("\\b%s\\b" % word).search(FieldManual.templates()[key])
	return -1 if found == null else found.get_start()


func test_t25_no_text_speaks_of_loyalty() -> String:
	return await _on_open(func(f: Fixture) -> String:
		for node in f.text_nodes():
			if node.text.containsn("loyal"):
				return "%s says '%s'" % [node.name, node.text]
		return "")


# --- The section on the map ---

func test_t26_the_section_on_the_map() -> String:
	var keys := FieldManual.templates().keys()
	if keys.slice(-11, -5) != MAP_KEYS:
		return "the templates before the last five are %s" % [keys.slice(-11, -5)]
	return await _on_open(func(f: Fixture) -> String:
		var page := _names(f.find("Page").get_children())
		var start := page.find("WorldsReturn")
		var section := page.slice(start, start + 7)
		if section != ["WorldsReturn"] + MAP_KEYS:
			return "the page goes on with %s" % [section]
		return _section_problem(f, MAP_KEYS))


## Whether each key is the name of one node, and its text in TEXTS that of this node only.
func _section_problem(f: Fixture, keys: Array) -> String:
	var names := _names(f.manual.find_children("*", "", true, false))
	for key: String in keys:
		if names.count(key) != 1:
			return "%s is there %d times" % [key, names.count(key)]
		var rows := TEXTS.filter(func(row): return row[0] == key)
		if rows.size() != 1:
			return "the test has %d texts for %s" % [rows.size(), key]
		var holders := f.text_nodes().filter(func(node): return node.text == rows[0][1])
		if _names(holders) != [key]:
			return "the text of %s is in %s" % [key, _names(holders)]
	return ""


func test_t27_the_section_on_the_map_has_no_number() -> String:
	var wrong := RegEx.create_from_string(NUMBER_OR_DIGIT + "|\\{")
	for key: String in MAP_KEYS:
		var found := wrong.search(FieldManual.templates()[key])
		if found != null:
			return "%s has '%s'" % [key, found.get_string()]
	return ""


func test_t29_the_section_on_the_map_uses_the_names_on_the_screen() -> String:
	var screen: Node = load("res://scenes/play.tscn").instantiate()
	var map: String = screen.find_child("MapButton", true, false).text
	var manual: String = screen.find_child("FieldManualButton", true, false).text
	screen.free()
	if map == "" or manual == "":
		return "the buttons are called '%s' and '%s'" % [map, manual]
	var buttons := "the %s button beside %s" % [map, manual]
	if not FieldManual.templates()["MapOpening"].contains(buttons):
		return "MapOpening does not have '%s'" % buttons
	for weapon: StringName in [&"STEALTH_PROBE", &"QUANTUM_SPY"]:
		var label: String = Ids.WEAPON_LABELS[weapon]
		if label == "" or not FieldManual.templates()["MapSignal"].contains(label):
			return "MapSignal does not name '%s'" % label
	return ""


# --- The section on traces ---

func test_t30_the_section_on_traces_is_the_last() -> String:
	var keys := FieldManual.templates().keys()
	if keys.slice(-5) != TRACES_KEYS:
		return "the last templates are %s" % [keys.slice(-5)]
	return await _on_open(func(f: Fixture) -> String:
		var last := _names(f.find("Page").get_children()).slice(-6)
		if last != ["MapLimits"] + TRACES_KEYS:
			return "the page ends with %s" % [last]
		return _section_problem(f, TRACES_KEYS))


func test_t31_the_section_on_traces_has_two_numbers() -> String:
	var found := []
	for key: String in TRACES_KEYS:
		for placeholder in RegEx.create_from_string("\\{[^}]*\\}").search_all(FieldManual.templates()[key]):
			found.append([key, placeholder.get_string()])
	return "" if found == [["TracesLeft", "{SECTOR_TRACE_TURNS}"], ["TracesCost", "{SECTOR_TRACE_DETECTION}"]] \
			else "the placeholders are %s" % [found]


func test_t33_the_numbers_of_traces_mean_what_the_rule_does() -> String:
	var target := SignalData.new()
	target.phase = &"BLUE_SHIFT"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.distance = 50
	target.threat_level = 50
	var state := GameState.new()
	state.current_signal = target
	state.sector_traces.assign([{"sector": target.sector(), "turn": 3}])
	var turns: int = FieldManual.numbers()["SECTOR_TRACE_TURNS"]
	var detection: int = FieldManual.numbers()["SECTOR_TRACE_DETECTION"]
	if turns < 1 or detection < 1:
		return "the numbers are %d and %d" % [turns, detection]
	for turn in range(3, 3 + turns + 1):
		state.turn = turn
		var got := [SectorTraces.live_count(state, target.sector()), SectorTraces.detection_on_hit(state)]
		var expected := [1, detection] if turn < 3 + turns else [0, 0]
		if got != expected:
			return "on turn %d the count and the detection are %s, not %s" % [turn, got, expected]
	return ""


func test_t34_the_spy_and_the_traces() -> String:
	var spy: String = Ids.WEAPON_LABELS[&"QUANTUM_SPY"]
	if spy == "" or not FieldManual.templates()["TracesNone"].contains(spy):
		return "TracesNone does not name '%s'" % spy
	return "" if FieldManual.templates()["SourceSpy"].contains("leaves no trace in the sector") \
			else "SourceSpy does not say that no trace is left"


# --- Opening and closing ---

func test_t8_starts_closed_and_empty() -> String:
	var f := Fixture.new()
	await frames()
	var problem := ""
	if f.manual.visible:
		problem = "it is open"
	elif f.find("Page").get_child_count() != 0:
		problem = "the page is not empty"
	elif f.text_nodes().map(func(node): return node.text) != ["Field Manual", "Close"]:
		problem = "it has other texts"
	f.free_all()
	return problem


func test_t9_open_and_close_twice() -> String:
	var f := Fixture.new()
	var problem := await _open_and_close_twice(f)
	f.free_all()
	return problem


func _open_and_close_twice(f: Fixture) -> String:
	f.manual.close()
	if f.closings != 0:
		return "closing a closed manual sends closed"
	f.manual.open()
	await frames()
	f.scroll().scroll_vertical = 200
	f.manual.open()
	await frames()
	if f.scroll().scroll_vertical != 200:
		return "a second open() scrolls to %d" % f.scroll().scroll_vertical
	var problem := Helpers.press(f.close_button())
	if problem != "":
		return problem
	if f.manual.visible or f.closings != 1:
		return "after Close it is open: %s, closed was sent %d times" % [f.manual.visible, f.closings]
	f.manual.close()
	f.close_button().pressed.emit()
	if f.manual.visible or f.closings != 1:
		return "after more closing it is open: %s, closed was sent %d times" % [
				f.manual.visible, f.closings]
	return "" if f.hidden_when_closed else "closed was sent while the manual was visible"


func test_t10_second_opening_starts_at_the_top() -> String:
	return await _on_open(func(f: Fixture) -> String:
		var page := f.find("Page")
		var before := page.find_children("*", "", true, false)
		f.scroll().scroll_vertical = 200
		if f.scroll().scroll_vertical != 200:
			return "it cannot be scrolled to 200"
		f.manual.close()
		f.manual.open()
		await frames()
		if f.scroll().scroll_vertical != 0:
			return "it opens at %d" % f.scroll().scroll_vertical
		if not f.close_button().has_focus():
			return "Close does not have the focus"
		if page.find_children("*", "", true, false) != before:
			return "the page has other nodes"
		if f.shapes().size() != 6 or f.phase_rows().size() != 4:
			return "there are %d shapes and %d phases" % [f.shapes().size(), f.phase_rows().size()]
		return "")


func test_t11_scopes_move_only_while_open() -> String:
	return await _on_open(func(f: Fixture) -> String:
		var places := {}
		for id in SHAPES:
			places[id] = [f.scope(id).scroll_value()]
		for step in 3:
			if step == 1:
				f.manual.close()
			elif step == 2:
				f.manual.open()
			for id in SHAPES:
				f.scope(id).advance(1.0)
				places[id].append(f.scope(id).scroll_value())
		var expected := [0.0, 0.545455, 0.545455, 1.090909]
		for id in SHAPES:
			for i in expected.size():
				if absf(places[id][i] - expected[i]) > 0.0001:
					return "%s goes through %s" % [id, places[id]]
		return "", true)


# --- The code ---

func test_t18_knows_nothing_of_a_run() -> String:
	var found := RegEx.create_from_string(FORBIDDEN).search(_code())
	if found != null:
		return "it uses %s" % found.get_string()
	if FileAccess.get_file_as_string(SCRIPT).contains("signal_type"):
		return "it contains the word signal_type"
	# The rest of test_sources.gd runs by itself.
	var sources := Sources.new()
	for problem: String in [
		sources.test_t38_ui_makes_no_random_calls(),
		sources.test_t57_only_the_scope_reads_the_modulation(),
		sources.test_t41_scripts_mention_no_removed_currency(),
		sources.test_t41_scenes_mention_no_removed_currency(),
	]:
		if problem != "":
			return problem
	return ""


func test_t19_names_the_button_that_opens_the_analyzer() -> String:
	var screen: Node = load("res://scenes/main_screen.tscn").instantiate()
	var label: String = screen.find_child("OpenAnalyzer", true, false).text
	screen.free()
	var text: String = FieldManual.templates()["AnalyzerUse"]
	if label == "" or not text.begins_with(label):
		return "'%s' does not begin with '%s'" % [text, label]
	if text.find("a click on the scope", label.length()) == -1:
		return "'%s' does not name the click on the scope after the button" % text
	return ""


# --- The look ---

## Gives the body the open manual, and frees it, in each of the three places where it can
## be: by itself, in the title screen and in the play screen during a run. In the two
## screens it is opened with their own button.
func _in_each_place(body: Callable) -> String:
	var problem := await _on_open(func(f: Fixture) -> String: return body.call(f.manual))
	if problem != "":
		return "by itself: %s" % problem
	for path: String in ["res://scenes/title_screen.tscn", "res://scenes/play.tscn"]:
		var stage := Support.Stage.new()
		var screen: Control = load(path).instantiate()
		if screen is PlayScreen:
			screen.generator = RandomNumberGenerator.new()
			screen.generator.seed = 1
		stage.holder.add_child(screen)
		problem = Helpers.press(screen.get_node("%FieldManualButton"))
		await frames()
		var manual: FieldManual = screen.get_node("FieldManual")
		if problem == "" and screen is PlayScreen and screen.turn_label.text != "Turn: 1":
			problem = "there is no run"
		if problem == "" and not manual.is_visible_in_tree():
			problem = "the manual is not open"
		if problem == "":
			problem = body.call(manual)
		stage.close()
		if problem != "":
			return "in %s: %s" % [path, problem]
	return ""


func test_t20_the_shared_theme_in_each_place() -> String:
	var manual: FieldManual = load(SCENE).instantiate()
	var before := manual.theme
	manual.free()
	if not is_same(before, ConsoleTheme.shared()):
		return "before it enters the tree the theme is %s" % before
	return await _in_each_place(func(open: FieldManual) -> String:
		return "" if is_same(open.theme, ConsoleTheme.shared()) else "the theme is %s" % open.theme)


func test_t21_background_in_each_place() -> String:
	return await _in_each_place(func(manual: FieldManual) -> String:
		# By its path: the screen around the manual may have a Background too.
		var background := manual.get_node_or_null("Background") as Panel
		if background == null or background.theme_type_variation != &"ScreenBackground":
			return "Background is no Panel with the variation ScreenBackground"
		if background.mouse_filter != Control.MOUSE_FILTER_STOP:
			return "Background does not stop the mouse"
		var box := background.get_theme_stylebox("panel") as StyleBoxFlat
		if box == null or not box.draw_center:
			return "Background is not filled"
		return "" if box.bg_color == ConsolePalette.BACKGROUND and box.bg_color.a == 1.0 \
				else "Background has the color %s" % box.bg_color)


func test_t22_labels_and_close_in_each_place() -> String:
	var plain := Label.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(plain)
	var font := plain.get_theme_font("font")
	plain.free()
	return await _in_each_place(func(manual: FieldManual) -> String:
		var labels := manual.find_children("*", "Label", true, false)
		var buttons := manual.find_children("*", "BaseButton", true, false)
		if labels.size() != 64 or _names(buttons) != ["Close"]:
			return "there are %d labels, and the buttons %s" % [labels.size(), _names(buttons)]
		for node: Control in labels + buttons:
			var path := manual.get_path_to(node)
			if node.theme_type_variation != &"":
				return "%s has the variation %s" % [path, node.theme_type_variation]
			if not is_same(node.get_theme_font("font"), font):
				return "%s is not in the default font" % path
			# The color of the four PhaseLabels is checked by T3.
			if node.name != &"PhaseLabel" and node.get_theme_color("font_color") != ConsolePalette.TEXT:
				return "%s has the color %s" % [path, node.get_theme_color("font_color")]
		var box := buttons[0].get_theme_stylebox("normal") as StyleBoxFlat
		return "" if box != null and box.bg_color == ConsolePalette.PANEL else "Close has the wrong box")
