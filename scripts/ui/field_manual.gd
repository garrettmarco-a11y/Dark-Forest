class_name FieldManual
extends Control
## The field manual: a page that teaches the shapes and colors of the scope, the analyzer,
## what each source of intelligence reveals, what marks a threat, what becomes of a
## civilization left alone, how to read the galactic map and what traces strikes leave
## (hub/specs/field_manual.md). It starts hidden, with an empty page that the first open()
## fills. It knows nothing of a run, so it cannot affect one. The screen that holds it hides
## its own content before open() and shows it again on `closed`.

## Sent once for each closing, when the manual is already hidden.
signal closed

# --- Layout, in pixels (R8) ---

const HEADING_FONT_SIZE := 18
const NAME_FONT_SIZE := 16
const SHAPE_COLUMNS := 3
const SHAPE_COLUMN_GAP := 16
const SHAPE_ROW_GAP := 12
const SCOPE_SIZE := Vector2(300, 150)
const ROW_GAP := 16
const SAMPLE_SIZE := Vector2(300, 32)
const SOURCE_NAME_WIDTH := 300.0

# --- Scrolling by keyboard, in pixels (R10) ---

const LINE_STEP := 40
## How much of the page stays in view after Page Down or Page Up.
const PAGE_OVERLAP := 40

const PHASES: Array[StringName] = [
	Ids.BLUE_SHIFT, Ids.RED_SHIFT, Ids.NEUTRAL, Ids.ANOMALOUS,
]

# --- Texts (R4 to R7d) ---

## Numbers stand as {NAME}, see numbers(). No text may contain a digit or a number word.
const TEMPLATES: Dictionary[String, String] = {
	"ShapesHeading": "The shapes",
	"ShapesIntro": "The shape of the trace shows the modulation. A shape alone never proves a civilization: the origin must be a habitable planet as well. Signals with the same modulation differ in how fast and how high the trace swings; the kind of shape is what counts.",
	"Shape_NATURAL": "Jagged noise over a slow swell. Suggests a natural source, not a civilization.",
	"Shape_SIMPLE": "Even square pulses. Suggests a natural source, however regular it looks.",
	"Shape_COMPLEX": "A wave that swells and fades. Suggests a civilization, if the origin is a habitable planet.",
	"Shape_MATHEMATICAL": "Flat steps at different levels. Suggests a civilization, if the origin is a habitable planet.",
	"Shape_BROADCAST": "A fast wave under a slow, wide envelope. Suggests a civilization, if the origin is a habitable planet.",
	"Shape_REPEATING_ECHO": "A burst that dies away. No ordinary signal has this shape, so as an answer it is always wrong. It belongs to an anomaly, and the scope does not show those.",
	"PhasesHeading": "The colors",
	"PhasesIntro": "The color of the trace shows how the source moves. It says nothing about the modulation. A blue shift squeezes some of the waves a little and a red shift stretches them, but the kind of shape stays the same. A Hunter turns the scope to a red alert, whatever its shift, and is hostile whatever its shape.",
	"Phase_BLUE_SHIFT": "Blue. The source is moving toward you.",
	"Phase_RED_SHIFT": "Orange-red. The source is moving away from you.",
	"Phase_NEUTRAL": "Gray. No significant shift either way.",
	"Phase_ANOMALOUS": "Violet. A shift that fits none of the others. No ordinary signal has it. It belongs to anomalies, and for an anomaly the scope goes to standby, so do not expect to see this color.",
	"AnalyzerHeading": "The frequency analyzer",
	"AnalyzerUse": "Open Frequency Analyzer, or a click on the scope, shows the signal as bars, from low to high frequency. Compare the bars with the shape on the scope and pick the answer that fits. This costs no resources and does not end the turn.",
	"AnalyzerAttempts": "Attempts on each signal: {DECIPHER_ATTEMPTS_PER_SIGNAL}. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.",
	"AnalyzerWrong": "A wrong answer uses up an attempt and raises detection by {DECIPHER_FAIL_DETECTION}. If that takes detection to {MAX_DETECTION_LEVEL}, the run is over.",
	"AnalyzerRight": "A right answer adds the verified modulation to the readout, and whether a technosignature is present. It also takes a turn off the research project in progress, if there is a project.",
	"AnalyzerNoise": "Distant signals are noisier: the farther away the source, the less the bars can be trusted. Look at the scope as well.",
	"AnalyzerClosed": "The analyzer cannot be used on an anomaly or a Hunter, or while a failed strike waits for your decision.",
	"SourcesHeading": "What each source reveals",
	"SourcesIntro": "What you learn is added to the readout and stays there until the next signal.",
	"SourceAnalyzerName": "Frequency Analyzer",
	"SourceAnalyzer": "The modulation, and whether a technosignature is present.",
	"SourceProbe": "The threat profile: whether there are hostile indicators.",
	"SourceSpy": "The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection and leaves no trace in the sector. It cannot suppress a hive mind.",
	"SourcesNote": "The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is {QUANTUM_SPY_BASE_COST} resources, and it rises with distance.",
	"ThreatsHeading": "What marks a threat",
	"ThreatsSigns": "Each of these makes a civilization more likely to be a threat: a closing source, a broadcast, and a short range. A closing source has a blue trace, labeled BLUE SHIFT, and the Radial readout line speaks of closing geometry. A broadcast has the shape that the answer button of the analyzer calls Broadcast. The range is on the Range estimate line of the readout.",
	"ThreatsHarmless": "A civilization that is far away and receding, with an orange-red trace labeled RED SHIFT, and that is not a broadcast, is likely harmless.",
	"ThreatsCertain": "No reading is certain by itself. Some civilizations are threats whatever their signal looks like, and some that show these signs are harmless. A Stealth Probe or a Quantum Spy that succeeds can settle it: the Threat profile line then tells whether the civilization is a threat.",
	"ThreatsNoAction": "Taking no action on a harmless civilization is safe: it adds no latent threat. Taking no action on a threat is not safe: it can add a latent threat, and the world can develop and come back. Waiting it out after a failed strike is another matter: it can add a latent threat even when the civilization is harmless.",
	"ThreatsStrike": "Destroying a harmless civilization can add a latent threat as well, because the strike may be seen. If a Quantum Spy has suppressed the target, the strike is not seen and adds none. Destroying a harmless civilization costs no Internal Stability.",
	"WorldsHeading": "Known worlds",
	"WorldsListed": "A civilization you leave alone goes on the list of known worlds. That happens when you take no action, when you wait it out after a failed strike, and when an emergency collapse misses. Natural sources, Hunters and anomalies never go on the list.",
	"WorldsThreats": "Only a threat develops and returns to the scope. A harmless world stays quiet for the rest of the run. While a world is quiet, the list does not say which kind it is.",
	"WorldsChances": "A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of {KNOWN_WORLD_GROWTH_CHANCE}%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is {KNOWN_WORLD_RETURN_CHANCE}%. If there is none, the chance that an advanced world returns is {KNOWN_WORLD_ADVANCED_RETURN_CHANCE}%.",
	"WorldsStages": "A world that comes back is developing or advanced, and every strike on it costs {KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER}% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds {KNOWN_WORLD_SHOUT_DETECTION} to detection every turn, whether it is on the scope or not.",
	"WorldsReturn": "A return is another chance to deal with a threat, at a higher price. A world that comes back is always a threat. If you take no action again, no new threat is added, but the world stays on the list. A world you destroy never returns.",
	"MapHeading": "The galactic map",
	"MapOpening": "During a run, the Map button beside Field Manual, or the M key, opens a chart of the run so far. Close, M or Escape goes back to the run. Opening the map does not end the turn and changes nothing, and nothing can be done to a world from it.",
	"MapSpace": "Your listening post is at the center. The rings mark equal steps of distance. The sectors are named like a compass, with N at the top, and the readout names the sector of a signal.",
	"MapWorlds": "The map shows whether a known world is quiet, has returned or is destroyed. A world that has returned is marked by the stage it last showed. A civilization you destroy before it is ever on the list of known worlds has a mark too. A world stands at the distance at which it was last read, which may be a little off.",
	"MapSignal": "The signal on the scope has a mark of its own, also when it is a known world that has returned. The mark is stretched over the estimated range until a Stealth Probe that succeeds, or a right answer on the analyzer, verifies the range. Then it is sharp. A Quantum Spy does not verify the range. A Hunter comes closer to the center each turn, and its mark shows the turns left.",
	"MapLimits": "The legend shows what each mark means, and pointing at a mark shows a line about it. A quiet world looks the same whether or not it is a threat. A natural source is on the map only while it is on the scope, and an anomaly never is.",
	"TracesHeading": "Traces of your strikes",
	"TracesLeft": "A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: {SECTOR_TRACE_TURNS}.",
	"TracesCost": "Each live trace adds {SECTOR_TRACE_DETECTION} detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included.",
	"TracesNone": "A strike on a Hunter, or on a target that a Quantum Spy has suppressed, pays nothing for live traces and leaves none of its own.",
	"TracesSeen": "When the sector of the signal has live traces, the sector line of the readout tells how many, and what a hit would add for them. For a Hunter it tells neither. The map shades each sector with a live trace. Pointing at a free place in a shaded sector tells how many traces it has and when the next fades.",
}

@onready var _close_button: Button = %Close
@onready var _scroll: ScrollContainer = %Scroll
@onready var _page: Container = %Page


func _init() -> void:
	theme = ConsoleTheme.shared()


func _ready() -> void:
	_close_button.pressed.connect(close)


## Does nothing while open. Must be in the tree with nothing above it hidden, or Close
## cannot take the focus.
func open() -> void:
	if visible:
		return
	if _page.get_child_count() == 0:
		_fill_page()
	show()
	_scroll.scroll_vertical = 0
	_close_button.grab_focus()


## Does nothing while closed.
func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


## Every text typed in the manual, by the keys of the spec, with its placeholders.
static func templates() -> Dictionary:
	return TEMPLATES.duplicate()


## The value for each placeholder, as it is shown: always an int.
static func numbers() -> Dictionary:
	return {
		"DECIPHER_ATTEMPTS_PER_SIGNAL": Balance.DECIPHER_ATTEMPTS_PER_SIGNAL,
		"DECIPHER_FAIL_DETECTION": Balance.DECIPHER_FAIL_DETECTION,
		"MAX_DETECTION_LEVEL": Balance.MAX_DETECTION_LEVEL,
		"QUANTUM_SPY_BASE_COST": Balance.QUANTUM_SPY_BASE_COST,
		"KNOWN_WORLD_GROWTH_CHANCE": percent(Balance.KNOWN_WORLD_GROWTH_CHANCE),
		"KNOWN_WORLD_RETURN_CHANCE": percent(Balance.KNOWN_WORLD_RETURN_CHANCE),
		"KNOWN_WORLD_ADVANCED_RETURN_CHANCE":
				percent(Balance.KNOWN_WORLD_ADVANCED_RETURN_CHANCE),
		# What it adds to the cost.
		"KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER":
				percent(Balance.KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER - 1.0),
		"KNOWN_WORLD_SHOUT_DETECTION": Balance.KNOWN_WORLD_SHOUT_DETECTION,
		"SECTOR_TRACE_TURNS": Balance.SECTOR_TRACE_TURNS,
		"SECTOR_TRACE_DETECTION": Balance.SECTOR_TRACE_DETECTION,
	}


## A share as a whole percentage. Rounded, not cut off: as floats some shares come out
## just below the whole number.
static func percent(share: float) -> int:
	return roundi(share * 100.0)


static func fill(template: String, values: Dictionary) -> String:
	return template.format(values)


## The ScrollContainer holds the position within the ends of the page.
func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	var page_step := int(_scroll.size.y) - PAGE_OVERLAP
	if event.is_action_pressed("ui_down", true):
		_scroll.scroll_vertical += LINE_STEP
	elif event.is_action_pressed("ui_up", true):
		_scroll.scroll_vertical -= LINE_STEP
	elif event.is_action_pressed("ui_page_down", true):
		_scroll.scroll_vertical += page_step
	elif event.is_action_pressed("ui_page_up", true):
		_scroll.scroll_vertical -= page_step
	elif event.is_action_pressed("ui_home", true):
		_scroll.scroll_vertical = 0
	elif event.is_action_pressed("ui_end", true):
		_scroll.scroll_vertical = ceili(_scroll.get_v_scroll_bar().max_value)
	else:
		return
	get_viewport().set_input_as_handled()


# --- Filling the page ---

func _fill_page() -> void:
	var texts := templates()
	var values := numbers()
	for key in texts:
		texts[key] = fill(texts[key], values)

	_add_heading("ShapesHeading", texts)
	_add_paragraph("ShapesIntro", texts)
	var shapes := GridContainer.new()
	shapes.name = "Shapes"
	shapes.columns = SHAPE_COLUMNS
	shapes.add_theme_constant_override("h_separation", SHAPE_COLUMN_GAP)
	shapes.add_theme_constant_override("v_separation", SHAPE_ROW_GAP)
	_page.add_child(shapes)
	for id in Analyzer.ANSWER_LABELS:
		shapes.add_child(_shape("Shape_" + id, id, texts))

	_add_heading("PhasesHeading", texts)
	_add_paragraph("PhasesIntro", texts)
	for phase in PHASES:
		var key := "Phase_" + phase
		_add_row(key, _phase_sample(phase), _wrapped("PhaseMeaning", texts[key]))

	_add_heading("AnalyzerHeading", texts)
	for key in ["AnalyzerUse", "AnalyzerAttempts", "AnalyzerWrong", "AnalyzerRight",
			"AnalyzerNoise", "AnalyzerClosed"]:
		_add_paragraph(key, texts)

	_add_heading("SourcesHeading", texts)
	_add_paragraph("SourcesIntro", texts)
	_add_source("SourceAnalyzer", texts["SourceAnalyzerName"], texts)
	_add_source("SourceProbe", Ids.WEAPON_LABELS[Ids.STEALTH_PROBE], texts)
	_add_source("SourceSpy", Ids.WEAPON_LABELS[Ids.QUANTUM_SPY], texts)
	_add_paragraph("SourcesNote", texts)

	_add_heading("ThreatsHeading", texts)
	for key in ["ThreatsSigns", "ThreatsHarmless", "ThreatsCertain", "ThreatsNoAction",
			"ThreatsStrike"]:
		_add_paragraph(key, texts)

	_add_heading("WorldsHeading", texts)
	for key in ["WorldsListed", "WorldsThreats", "WorldsChances", "WorldsStages", "WorldsReturn"]:
		_add_paragraph(key, texts)

	_add_heading("MapHeading", texts)
	for key in ["MapOpening", "MapSpace", "MapWorlds", "MapSignal", "MapLimits"]:
		_add_paragraph(key, texts)

	_add_heading("TracesHeading", texts)
	for key in ["TracesLeft", "TracesCost", "TracesNone", "TracesSeen"]:
		_add_paragraph(key, texts)


func _add_heading(key: String, texts: Dictionary) -> void:
	var heading := _wrapped(key, texts[key])
	heading.add_theme_font_size_override("font_size", HEADING_FONT_SIZE)
	_page.add_child(heading)


func _add_paragraph(key: String, texts: Dictionary) -> void:
	_page.add_child(_wrapped(key, texts[key]))


func _add_source(key: String, source_name: String, texts: Dictionary) -> void:
	var name_label := _name_label("SourceName", source_name)
	name_label.custom_minimum_size.x = SOURCE_NAME_WIDTH
	_add_row(key, name_label, _wrapped("SourceReveals", texts[key]))


func _add_row(row_name: String, left: Control, right: Control) -> void:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override("separation", ROW_GAP)
	left.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(left)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(right)
	_page.add_child(row)


func _shape(key: String, id: StringName, texts: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.name = key
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scope := ScopeView.new()
	scope.name = "ShapeScope"
	scope.trace_only = true
	scope.custom_minimum_size = SCOPE_SIZE
	scope.show_signal(ScopeTrace.example_signal(id, Ids.NEUTRAL), false)
	column.add_child(scope)
	column.add_child(_name_label("ShapeName", Analyzer.ANSWER_LABELS[id]))
	column.add_child(_wrapped("ShapeLine", texts[key]))
	return column


## The label the scope shows for the phase, in the scope's colors.
func _phase_sample(phase: StringName) -> Control:
	var look := ScopeTrace.theme(phase, false)
	var sample := ColorRect.new()
	sample.name = "PhaseSample"
	sample.color = look["wash"]
	sample.custom_minimum_size = SAMPLE_SIZE
	sample.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := _label("PhaseLabel", look["label"])
	label.add_theme_color_override("font_color", look["trace_color"])
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sample.add_child(label)
	return sample


func _name_label(node_name: String, text: String) -> Label:
	var result := _label(node_name, text)
	result.add_theme_font_size_override("font_size", NAME_FONT_SIZE)
	return result


func _wrapped(node_name: String, text: String) -> Label:
	var result := _label(node_name, text)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result


## On one line, in the font size of the shared theme.
func _label(node_name: String, text: String) -> Label:
	var result := Label.new()
	result.name = node_name
	result.text = text
	return result
