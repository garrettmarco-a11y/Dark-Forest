class_name SignalView
extends RefCounted
## The signal panel of the main screen: its title, the readout of whatever is on the
## scope with any intel, and the scroll position of the readout (hub/specs/main_screen.md
## R4). It shows what the rules return, never changes the game and works out no rule.
## The readout may be hidden: it is still kept up to date, and shown at the right place.

## Where a redraw scrolls the readout to.
enum Place { AS_IT_IS, TOP, VERIFIED_BLOCK, END }

var _screen: MainScreen

## What was on the scope at the last redraw. Only the scrolling depends on it. Both
## are needed: a new run can have the same turn number, and a Hunter stays the same
## object for several turns. Holding the object keeps a new one from passing for it.
var _turn := -1
var _signal: SignalData
var _verified_shown := false
var _probe_shown := false
var _spy_shown := false

## Where the readout has to go once it is seen and its layout is done. The later of two
## redraws wins.
var _place := Place.AS_IT_IS
## The paragraph with the heading of the verified block.
var _heading_paragraph := 0
## The scroll position to go back to after a change of size, or -1.
var _kept := -1.0


## Called once, for a screen that is in the scene tree.
func setup(screen: MainScreen) -> void:
	_screen = screen
	screen.readout.visibility_changed.connect(_on_visibility_changed)
	screen.readout.resized.connect(_on_resized)


## Makes the panel match the state. May be repeated any number of times.
func redraw(state: GameState) -> void:
	_show_title(state)

	var target: SignalData = state.current_signal
	var verified_block := {}
	var probe := {}
	var spy := {}
	var bbcode := ""
	if target != null and target.is_event:
		bbcode = ReadoutFormat.anomaly_bbcode(Anomalies.readout(target))
	elif target != null:
		probe = Reconnaissance.probe_block(state)
		spy = Reconnaissance.spy_block(state)
		verified_block = Analyzer.verified_block(state)
		var readout := Signals.readout(target, Archive.is_catalogued(state, target),
				state.current_estimate, state.analyzer_verified)
		bbcode = ReadoutFormat.signal_bbcode(readout, verified_block, probe, spy,
				KnownWorlds.readout_values(state), _trace_values(state, readout))

	var is_new := state.turn != _turn or target != _signal
	var verified_added := not verified_block.is_empty() and not _verified_shown
	var intel_added := (not probe.is_empty() and not _probe_shown) \
			or (not spy.is_empty() and not _spy_shown)
	_turn = state.turn
	_signal = target
	_verified_shown = not verified_block.is_empty()
	_probe_shown = not probe.is_empty()
	_spy_shown = not spy.is_empty()

	if is_new or _screen.readout.text != bbcode:
		_set_text(bbcode)
	if is_new:
		_go_to(Place.TOP)
	elif verified_added:
		_heading_paragraph = _paragraph_of(verified_block["heading"])
		_go_to(Place.VERIFIED_BLOCK)
	elif intel_added:
		_go_to(Place.END)


## What the sector line says of live traces, for a signal on the scope whose base readout
## this is. Empty for a Hunter: a strike on it neither pays for traces nor leaves one.
func _trace_values(state: GameState, readout: Dictionary) -> Dictionary:
	if state.current_signal.is_hunter:
		return {}
	return {
		"live_traces": SectorTraces.live_count(state, StringName(readout["sector"])),
		"detection_on_hit": SectorTraces.detection_on_hit(state),
	}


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


## The number of the paragraph that starts with this text.
func _paragraph_of(start: String) -> int:
	var text := _screen.readout.get_parsed_text()
	return text.substr(0, text.find(start)).count("\n")


func _go_to(place: Place) -> void:
	_place = place
	_kept = -1.0
	_scroll()
	# Again when the containers have given the readout its size.
	_finish_scrolling.call_deferred()


## A hidden readout has no layout to rely on, so it goes to its place when it is shown.
func _on_visibility_changed() -> void:
	if _place != Place.AS_IT_IS and _screen.readout.is_visible_in_tree():
		_go_to(_place)


## A redraw can change the height of the readout, as when the detail labels of the actions
## become empty. The label then lays out its text again and loses its position. It still
## has it here.
func _on_resized() -> void:
	var bar := _screen.readout.get_v_scroll_bar()
	var follows := _screen.readout.scroll_following and bar.value + bar.page >= bar.max_value
	# Of several changes in a row, only the first finds the position as it was.
	if _place != Place.AS_IT_IS or _kept >= 0 or follows:
		return
	_kept = bar.value
	_restore_position.call_deferred()


func _restore_position() -> void:
	if _kept < 0 or not is_instance_valid(_screen):
		return
	# Asking for the lines makes the label finish its layout first.
	_screen.readout.get_line_count()
	_screen.readout.get_v_scroll_bar().value = _kept
	_kept = -1.0


func _finish_scrolling() -> void:
	if not is_instance_valid(_screen) or not _screen.readout.is_visible_in_tree():
		return
	_scroll()
	_place = Place.AS_IT_IS


func _scroll() -> void:
	var readout := _screen.readout
	match _place:
		Place.TOP:
			readout.get_v_scroll_bar().value = 0
		Place.VERIFIED_BLOCK:
			readout.scroll_to_paragraph(_heading_paragraph)
		Place.END:
			readout.scroll_to_line(maxi(readout.get_line_count() - 1, 0))
			# Keeps it at the end if the layout, still to come, changes the size of the
			# readout. It ends by itself when the player scrolls up.
			readout.scroll_following = true
