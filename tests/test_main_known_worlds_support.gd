extends RefCounted
## What the tests of known worlds on the play screen share (hub/specs/main_screen.md, "How
## to test", "Known worlds"). Holds no tests; the files that do extend it. Texts and numbers
## are literals copied from the spec.

const Helpers := preload("res://tests/helpers.gd")
const PlayTests := preload("res://tests/test_play_screen.gd")
const AnalyzerTests := preload("res://tests/test_analyzer_on_screen.gd")
const Fixture := PlayTests.Fixture

const NO_WORLDS := "No known worlds."
const STAGE_NAMES := {
	&"EMERGING": "emerging", &"DEVELOPING": "developing", &"ADVANCED": "advanced",
}

## Their helpers put signals on the scope and read the screen.
var _play := PlayTests.new()
var _analyzer := AnalyzerTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


func _frames(count := 3) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Opens the screen with a plain signal, gives it to the body, which may wait and returns
## "" or a problem, and frees it.
func _on_plain(body: Callable) -> String:
	return await _analyzer._on_plain(body)


## The plain signal, made a threat.
func _threat() -> SignalData:
	var holder := GameState.new()
	_play._put_plain_signal(holder)
	holder.current_signal.is_threat = true
	return holder.current_signal


## The plain signal with a gas giant as its source, and no civilization.
func _natural() -> SignalData:
	var target := _threat()
	target.source = &"GAS_GIANT"
	target.is_civilization = false
	target.is_threat = false
	return target


## Adds a record at the end of the list: a quiet threat, emerging, unless changed.
func _add(state: GameState, first_turn: int) -> KnownWorld:
	var world := KnownWorld.new()
	world.number = state.known_worlds.size() + 1
	world.signal_data = _threat()
	world.first_turn = first_turn
	world.last_seen_turn = first_turn
	state.known_worlds.append(world)
	return world


## The same for a world that has been back.
func _add_seen(state: GameState, first_turn: int, last_seen: int, seen_stage: StringName,
		stage := seen_stage) -> KnownWorld:
	var world := _add(state, first_turn)
	world.last_seen_turn = last_seen
	world.seen_stage = seen_stage
	world.stage = stage
	return world


## Worlds first logged on turns 6, 7, 8 and so on, all quiet.
func _add_many(state: GameState, count: int) -> void:
	for i in count:
		_add(state, 6 + i)


## A new record, back on the scope on this turn.
func _put_returning(state: GameState, stage: StringName, first_turn := 6) -> void:
	var world := _add_seen(state, first_turn, state.turn, stage)
	_play._put_plain_signal(state)
	state.current_signal = _threat()
	state.current_signal.known_world = world.number
	state.current_signal.is_powerful = stage == &"ADVANCED"


## "" if the text of the panel is exactly these lines.
func _panel_problem(f: Fixture, lines: Array) -> String:
	var text := f.screen.known_worlds_text.get_parsed_text()
	return "" if text == "\n".join(lines) else "the panel says '%s'" % text


func _bar(area: RichTextLabel) -> VScrollBar:
	return area.get_v_scroll_bar()


func _at_end(area: RichTextLabel) -> bool:
	var bar := _bar(area)
	return bar.max_value > bar.page and bar.value + bar.page >= bar.max_value


## Where a line of the text area starts, or where the text ends.
func _line_top(area: RichTextLabel, line: int) -> float:
	return area.get_line_offset(line) if line < area.get_line_count() \
			else float(area.get_content_height())


## How many lines are whole inside the text area.
func _whole_lines(area: RichTextLabel) -> int:
	var bar := _bar(area)
	return range(area.get_line_count()).filter(func(line: int) -> bool:
		return _line_top(area, line) >= bar.value \
				and _line_top(area, line + 1) <= bar.value + bar.page).size()
