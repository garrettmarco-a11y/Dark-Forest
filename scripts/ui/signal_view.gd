class_name SignalView
extends RefCounted
## The signal panel of the main screen: its title, the readout of whatever is on the
## scope with any intel, and the scroll position of the readout (hub/specs/main_screen.md
## R4). It shows what the rules return, never changes the game and works out no rule.

var _screen: MainScreen

## What was on the scope at the last redraw. Only the scrolling depends on it. Both
## are needed: a new run can have the same turn number, and a Hunter stays the same
## object for several turns. Holding the object keeps a new one from passing for it.
var _turn := -1
var _signal: SignalData
var _probe_shown := false
var _spy_shown := false


## Called once, for a screen that is in the scene tree.
func setup(screen: MainScreen) -> void:
	_screen = screen


## Makes the panel match the state. May be repeated any number of times.
func redraw(state: GameState) -> void:
	_show_title(state)

	var target: SignalData = state.current_signal
	var probe := {}
	var spy := {}
	var bbcode := ""
	if target != null and target.is_event:
		bbcode = ReadoutFormat.anomaly_bbcode(Anomalies.readout(target))
	elif target != null:
		probe = Reconnaissance.probe_block(state)
		spy = Reconnaissance.spy_block(state)
		# The analyzer supplies both once the screen is connected to it: whether the
		# signal is verified, and the verified block.
		var verified := false
		var verified_block := {}
		var readout := Signals.readout(target, Archive.is_catalogued(state, target),
				state.current_estimate, verified)
		bbcode = ReadoutFormat.signal_bbcode(readout, verified_block, probe, spy)

	var is_new := state.turn != _turn or target != _signal
	var block_added := (not probe.is_empty() and not _probe_shown) \
			or (not spy.is_empty() and not _spy_shown)
	_turn = state.turn
	_signal = target
	_probe_shown = not probe.is_empty()
	_spy_shown = not spy.is_empty()

	if is_new:
		_set_text(bbcode)
		_screen.readout.get_v_scroll_bar().value = 0
	elif block_added:
		_set_text(bbcode)
		_scroll_to_end()
	elif _screen.readout.text != bbcode:
		_set_text(bbcode)


func _show_title(state: GameState) -> void:
	var title := ReadoutFormat.panel_title(
			state.failure_choice_pending, state.hunter_active, state.hunter_turns_remaining)
	_screen.signal_title.text = title["text"]
	if title["color"] == null:
		_screen.signal_title.remove_theme_color_override(&"font_color")
	else:
		_screen.signal_title.add_theme_color_override(&"font_color", title["color"])


## Leaves the scroll position alone. For that, following goes off first: with it on, a
## new text jumps to the end, also when the player has scrolled up.
func _set_text(bbcode: String) -> void:
	_screen.readout.scroll_following = false
	_screen.readout.text = bbcode


func _scroll_to_end() -> void:
	var readout := _screen.readout
	readout.scroll_to_line(maxi(readout.get_line_count() - 1, 0))
	# Keeps it at the end if the layout, still to come, changes the size of the readout.
	# It ends by itself when the player scrolls up.
	readout.scroll_following = true
