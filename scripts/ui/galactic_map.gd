class_name GalacticMap
extends Control
## The galactic map (hub/specs/galactic_map.md R8, R10 to R12): a view over the whole window
## with the chart, the legend and one line on the mark under the pointer. It only shows, and
## keeps of the run no more than the entries of its marks. It starts hidden, with an empty
## legend that the first opening fills. The screen that holds it hides its own content before
## the opening and shows it again on `closed`.

## Sent once for each closing, when the map is already hidden.
signal closed

const LEGEND_ROW_GAP := 8

## The rows of the legend (R10): the name of the row, what MapShapes.look() takes, the text.
const LEGEND: Array[Array] = [
	["LegendPost", {"kind": MapShapes.POST}, 0.0, "Listening post"],
	["LegendQuiet", {"kind": Ids.QUIET}, 0.0, "Known world, quiet"],
	["LegendEmerging", {"kind": Ids.RETURNED, "stage": Ids.EMERGING}, 0.0,
			"Known world, returned: emerging when last seen"],
	["LegendDeveloping", {"kind": Ids.RETURNED, "stage": Ids.DEVELOPING}, 0.0,
			"Known world, returned: developing when last seen"],
	["LegendAdvanced", {"kind": Ids.RETURNED, "stage": Ids.ADVANCED}, 0.0,
			"Known world, returned: advanced when last seen"],
	["LegendDestroyed", {"kind": Ids.DESTROYED}, 0.0, "Known world, destroyed"],
	["LegendStruck", {"kind": Ids.STRUCK}, 0.0, "World struck on first contact"],
	["LegendStretched", {"kind": Ids.SIGNAL, "sharp": false, "bearing": 90}, 28.0,
			"Current signal, range not verified: the mark covers the estimated range"],
	["LegendSharp", {"kind": Ids.SIGNAL, "sharp": true}, 0.0, "Current signal, range verified"],
	# At bearing 0 the post is below the Hunter.
	["LegendHunter", {"kind": Ids.HUNTER, "bearing": 0, "turns_left": Balance.HUNTER_DURATION_TURNS},
			0.0, "Hunter closing in, with the turns left"],
]

@onready var _close_button: Button = %Close
@onready var _chart: MapCanvas = %Chart
@onready var _legend: Container = %Legend
@onready var _hover_line: Label = %HoverLine


func _init() -> void:
	theme = ConsoleTheme.shared()


func _ready() -> void:
	_close_button.pressed.connect(close)
	_chart.pointed.connect(_on_chart_pointed)


## Shows the marks of this run, as they are now. The state is only read, and not kept. Does
## nothing while open. Must be in the tree with nothing above it hidden, or Close cannot take
## the focus.
func open(state: GameState) -> void:
	if not visible:
		open_with(MapMarks.entries(state))


## The same with entries that are already made (R1), which nobody changes while it is open.
func open_with(entries: Array[Dictionary]) -> void:
	if visible:
		return
	if _legend.get_child_count() == 0:
		_fill_legend()
	_hover_line.text = ""
	_chart.show_entries(entries)
	show()
	_close_button.grab_focus()


## Does nothing while closed.
func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


## M and Escape close the map. The key is handled before that, so that the same press cannot
## reach the screen behind and open the map again. A repeat of a key held down is only handled.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not visible or key == null or not key.pressed or not key.keycode in [KEY_M, KEY_ESCAPE]:
		return
	if key.ctrl_pressed or key.alt_pressed or key.meta_pressed:
		return
	get_viewport().set_input_as_handled()
	if not key.echo:
		close()


## The line for the mark of any entry of the map (R8).
static func hover_text(entry: Dictionary) -> String:
	var sector: StringName = entry["sector"]
	match entry["kind"]:
		Ids.STRUCK:
			return "Struck turn %d · %s · %d ly" % [entry["turn"], sector, entry["distance"]]
		Ids.SIGNAL:
			return "%s · %s · %s ly" % [_signal_name(entry), sector, _signal_range(entry)]
		Ids.HUNTER:
			var turns: int = entry["turns_left"]
			return "Hunter · %s · %d %s left" % [sector, turns, "turn" if turns == 1 else "turns"]
		_:
			return "%s · %s" % [StatusView.known_world_line(entry["world"]), sector]


static func _signal_name(entry: Dictionary) -> String:
	var designation: String = entry["designation"]
	return "Current signal" if designation.is_empty() else "Current signal, " + designation


## The numbers as the readout prints them, also where the high end is below the low one.
static func _signal_range(entry: Dictionary) -> String:
	if entry["sharp"]:
		return "%d" % entry["distance"]
	return "%d–%d" % [entry["low"], entry["high"]]


func _on_chart_pointed(entry: Dictionary) -> void:
	_hover_line.text = "" if entry.is_empty() else hover_text(entry)


# --- Filling the legend ---

func _fill_legend() -> void:
	for data in LEGEND:
		var row := HBoxContainer.new()
		row.name = data[0]
		row.add_theme_constant_override("separation", LEGEND_ROW_GAP)
		var sample := MapSample.new()
		sample.name = "LegendSample"
		sample.show_mark(data[1], data[2])
		row.add_child(sample)
		var text := Label.new()
		text.name = "LegendText"
		text.text = data[3]
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		_legend.add_child(row)
