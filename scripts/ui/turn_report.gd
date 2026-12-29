class_name TurnReport
extends Control
## The small panel over the scope that tells what the last turn did
## (hub/specs/turn_report.md R5 to R7). It gets two texts, shows them for a while, fades
## and hides. Any press of a mouse button or a key closes it sooner and still does its own
## work: the press is never marked as handled, and nothing here takes the mouse or the focus.

## At the left and right of the widest text, 339, the panel's margin of 6.
const PANEL_WIDTH := 351.0

## Seconds since the report was shown. Only advance() moves it on.
var _shown_for := 0.0

@onready var _panel: Control = %TurnReportPanel
@onready var _outcome: Label = %ReportOutcome
@onready var _changes: Label = %ReportChanges
@onready var _scope: Control = %Scope


func _process(delta: float) -> void:
	advance(delta)


func _input(event: InputEvent) -> void:
	if visible and _is_press(event):
		close()


## Shows these texts from now on, in place of any that are still shown. Without changes
## only the outcome is seen.
func show_report(outcome: String, changes: String) -> void:
	_outcome.text = outcome
	_changes.text = changes
	_changes.visible = changes != ""
	_shown_for = 0.0
	modulate.a = 1.0
	show()
	_place()


func close() -> void:
	hide()


## Everything the report does in a frame of this many seconds.
func advance(seconds: float) -> void:
	if not visible:
		return
	_shown_for += seconds
	var faded := (_shown_for - Balance.TURN_REPORT_SECONDS) / Balance.TURN_REPORT_FADE_SECONDS
	# Steps that add up to the whole time may miss it by a hair.
	if faded > 1.0 or is_equal_approx(faded, 1.0):
		close()
		return
	modulate.a = 1.0 - maxf(faded, 0.0)
	_place()


## Centres the panel on the scope, on whole pixels, as high as its text.
func _place() -> void:
	_panel.size = Vector2(PANEL_WIDTH, 0.0)  # Never less than the text needs.
	_panel.global_position = (_scope.get_global_rect().get_center() - _panel.size / 2.0).floor()


func _is_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo
	if event is InputEventMouseButton:
		# The four directions of the wheel, which are between these, count as buttons in
		# Godot. Turning it is no press.
		var is_wheel: bool = event.button_index > MOUSE_BUTTON_MIDDLE \
				and event.button_index < MOUSE_BUTTON_XBUTTON1
		return event.pressed and not is_wheel
	return false
