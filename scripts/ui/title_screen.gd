class_name TitleScreen
extends Control
## The title screen: the title, three buttons and the volume slider over a dimmed scope
## that shows each modulation in turn (hub/specs/title_screen.md R3 to R9). It only sends
## signals: it knows neither the music nor the run. It holds a field manual of its own,
## which takes the place of the content while it is open.

signal begin_requested
signal quit_requested
## The player moved the slider. Sent once for each new value.
signal volume_changed(percent: int)

const VERSION_SETTING := "application/config/version"

## The modulations in the order they are shown.
const SHAPES: Array[StringName] = [
	Ids.NATURAL, Ids.SIMPLE, Ids.COMPLEX, Ids.MATHEMATICAL, Ids.BROADCAST, Ids.REPEATING_ECHO,
]

## Where the slider stands at first. May be set before the screen enters the tree.
var initial_volume := Balance.DEFAULT_MUSIC_VOLUME

## The present shape's place in SHAPES, and for how many seconds it has been shown.
var _shape := 0
var _shape_seconds := 0.0

@onready var content: Control = %Content
@onready var scope: ScopeView = %Scope
@onready var begin_monitoring: Button = %BeginMonitoring
@onready var field_manual_button: Button = %FieldManualButton
@onready var quit_button: Button = %Quit
@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value: Label = %VolumeValue
@onready var version_label: Label = %VersionLabel
@onready var field_manual: FieldManual = %FieldManual


func _init() -> void:
	theme = ConsoleTheme.shared()


func _ready() -> void:
	version_label.text = "v%s" % ProjectSettings.get_setting(VERSION_SETTING, "")
	scope.trace_only = true
	_show_shape()
	# Before the slider is listened to: the first value is no change by the player.
	volume_slider.value = initial_volume
	_show_volume()
	volume_slider.value_changed.connect(_on_slider_moved)
	begin_monitoring.pressed.connect(_press.bind(begin_monitoring, begin_requested.emit))
	field_manual_button.pressed.connect(_press.bind(field_manual_button, _open_manual))
	quit_button.pressed.connect(_press.bind(quit_button, quit_requested.emit))
	# A page in a browser cannot be quit: the tab is the player's to close.
	quit_button.visible = not OS.has_feature("web")
	field_manual.closed.connect(_on_manual_closed)
	begin_monitoring.grab_focus()


func _process(delta: float) -> void:
	advance_cycle(delta)


## Everything the cycle of shapes does in a frame of this many seconds (R7). It stands
## still while the content is hidden.
func advance_cycle(seconds: float) -> void:
	if seconds <= 0.0 or not content.is_visible_in_tree():
		return
	var shown_for := _shape_seconds + seconds
	_shape_seconds = fmod(shown_for, Balance.TITLE_SCOPE_SECONDS)
	# A whole number, but kept as a float, which holds any length of time.
	var steps := roundf((shown_for - _shape_seconds) / Balance.TITLE_SCOPE_SECONDS)
	if steps > 0.0:
		_shape = int(fmod(_shape + steps, SHAPES.size()))
		_show_shape()


## The id of the modulation on the scope.
func shown_type() -> StringName:
	return SHAPES[_shape]


func _show_shape() -> void:
	scope.show_signal(ScopeTrace.example_signal(shown_type(), Ids.NEUTRAL), false)


func _show_volume() -> void:
	volume_value.text = "%d%%" % int(volume_slider.value)


func _on_slider_moved(value: float) -> void:
	_show_volume()
	volume_changed.emit(int(value))


## Code can emit the button's own signal also when the button is hidden or out of the tree.
func _press(button: Button, action: Callable) -> void:
	if button.is_visible_in_tree():
		action.call()


## The content goes first, so that nothing behind the manual can be pressed or have the
## focus.
func _open_manual() -> void:
	content.hide()
	field_manual.open()


func _on_manual_closed() -> void:
	content.show()
	field_manual_button.grab_focus()
