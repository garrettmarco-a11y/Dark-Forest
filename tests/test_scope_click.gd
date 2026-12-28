extends RefCounted
## Tests of a click on the scope of the play screen, which opens the analyzer as its button
## does, and of the pointer over the scope: T99 to T102 of hub/specs/main_screen.md, whose
## numbers these are. The clicks are real input, sent through the root window.

const Helpers := preload("res://tests/helpers.gd")
const PlayTests := preload("res://tests/test_play_screen.gd")
const Fixture := PlayTests.Fixture

const LAYOUT := "res://scenes/main_screen.tscn"
const TITLE := "res://scenes/title_screen.tscn"
const WINDOW := Vector2i(1280, 720)

const OTHER_BUTTONS := {
	"right button": MOUSE_BUTTON_RIGHT, "middle button": MOUSE_BUTTON_MIDDLE,
	"wheel up": MOUSE_BUTTON_WHEEL_UP, "wheel down": MOUSE_BUTTON_WHEEL_DOWN,
	"wheel left": MOUSE_BUTTON_WHEEL_LEFT, "wheel right": MOUSE_BUTTON_WHEEL_RIGHT,
	"first extra button": MOUSE_BUTTON_XBUTTON1, "second extra button": MOUSE_BUTTON_XBUTTON2,
}

## The only situation of PlayTests._modes() in which a click opens the panel.
const OPENS := "ordinary signal"

## Its helpers put signals on the scope.
var _play := PlayTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

func _frames(count := 2) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Calls the body, which may wait and returns "" or a problem, with the root window at
## 1280x720, since the headless one is too small to be clicked in. Sets the size back.
func _in_window(body: Callable) -> String:
	var old_size := _root.size
	_root.size = WINDOW
	var result: Variant = await body.call()
	_root.size = old_size
	return result if result is String else "the test was aborted"


## Gives the body a counting screen with a plain signal.
func _on_plain(body: Callable) -> String:
	return await _in_window(func() -> Variant:
		var fixture := Fixture.new(_play._rng(1), true)
		_play._put_plain_signal(fixture.state)
		fixture.screen.redraw()
		await _frames(3)
		var result: Variant = await body.call(fixture)
		fixture.close()
		return result)


## Gives the body a scene by itself, as large as the window.
func _on_scene(path: String, body: Callable) -> String:
	return await _in_window(func() -> Variant:
		var old_min_size := _root.min_size
		var holder := Control.new()
		holder.size = WINDOW
		var screen: Control = load(path).instantiate()
		holder.add_child(screen)
		_root.add_child(holder)
		# Nothing on it may move by itself.
		screen.set_process(false)
		screen.get_node("%Scope").set_process(false)
		await _frames(3)
		var result: Variant = await body.call(screen)
		holder.free()
		_root.min_size = old_min_size
		return result)


## The body gets each situation of T34 in turn, already entered, and its name. The pointer
## has been on the middle of the scope since before, and no frame has passed since the last
## redraw. The pointer had the other shape until then.
func _in_each_situation(body: Callable) -> String:
	var modes := _play._modes()
	if not modes.has(OPENS) or modes.size() < 12:
		return "the situations are %s" % [modes.keys()]
	for mode: String in modes:
		var problem := await _on_plain(func(f: Fixture) -> String:
			await _move(_middle(f.screen.scope))
			if mode == OPENS:
				f.state.analyzer_verified = true
				f.screen.redraw()
				f.state.analyzer_verified = false
			var before := Control.CURSOR_ARROW if mode == OPENS else Control.CURSOR_POINTING_HAND
			if f.screen.scope.get_cursor_shape() != before:
				return "before it the pointer is %d" % f.screen.scope.get_cursor_shape()
			var found := _play._enter_mode(f, mode, modes[mode])
			return found if found != "" else await body.call(f, mode))
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


func _middle(control: Control) -> Vector2:
	return control.get_global_rect().get_center().round()


func _move(place: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = place
	event.global_position = place
	_root.push_input(event)
	await _frames()


func _send(place: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT, double := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = place
	event.global_position = place
	event.pressed = pressed
	event.double_click = double
	_root.push_input(event)


func _click(place: Vector2, button := MOUSE_BUTTON_LEFT, double := false) -> void:
	_send(place, true, button, double)
	_send(place, false, button)
	await _frames()


## Counts the presses of a mouse button that reach the control, in the array's one number.
func _count_clicks(control: Control) -> Array[int]:
	var result: Array[int] = [0]
	control.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			result[0] += 1)
	return result


func _snapshot(f: Fixture) -> Array:
	return [f.state.snapshot(), f.screen.generator.state]


## How every control of a screen looks to the player, in the order of the tree.
func _controls(screen: Control) -> Array:
	var result := []
	for node: Control in screen.find_children("*", "Control", true, false):
		result.append([node.get_class(), node.is_visible_in_tree(), node.get_global_rect(),
				node.get("text"), node.get("disabled"), node.get("value"),
				node.get("scroll_vertical"), node.tooltip_text, node.mouse_default_cursor_shape,
				node.modulate])
	return result


func _picture(f: Fixture) -> Array:
	return [_play._picture(f), _controls(f.screen)]


## "" if the panel is open or closed as wanted, and this is the number of redraws.
func _check(f: Fixture, open: bool, redraws: int) -> String:
	if f.screen.analyzer_panel.is_visible_in_tree() != open:
		return "the panel is shown: %s" % (not open)
	if f.screen.redraws != redraws:
		return "there were %d redraws, not %d" % [f.screen.redraws, redraws]
	return ""


# --- T99: a click that opens ---

func test_t99_click_opens_the_panel_as_the_button_does() -> String:
	var by_button := []
	var problem := await _on_plain(func(f: Fixture) -> String:
		var found := f.press("OpenAnalyzer")
		await _frames()
		by_button.append(_picture(f))
		return found)
	if problem != "":
		return problem
	return await _on_plain(func(f: Fixture) -> String:
		var before := _snapshot(f)
		var redraws: int = f.screen.redraws
		var place := _middle(f.screen.scope)
		await _click(place)
		var found := _check(f, true, redraws + 1)
		if found != "":
			return "after the first click: " + found
		if _picture(f) != by_button[0]:
			return "the screen is not as after a press on the button"
		for double: bool in [false, true]:
			await _click(place, MOUSE_BUTTON_LEFT, double)
			found = _check(f, true, redraws + 1)
			if found != "":
				return "after another click, double %s: %s" % [double, found]
			if _picture(f) != by_button[0]:
				return "another click, double %s, changed the screen" % double
		return "" if _snapshot(f) == before else "the clicks changed the run")


func test_t99_each_corner_opens_the_panel() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var before := _snapshot(f)
		var area := f.screen.scope.get_global_rect().grow(-2.0)
		for place: Vector2 in [area.position, Vector2(area.end.x, area.position.y), area.end,
				Vector2(area.position.x, area.end.y)]:
			var redraws: int = f.screen.redraws
			await _click(place)
			var found := _check(f, true, redraws + 1)
			if found == "":
				found = f.press("CloseAnalyzer")
			if found == "":
				found = _check(f, false, redraws + 2)
			if found != "":
				return "at %s of %s: %s" % [place, f.screen.scope.get_global_rect(), found]
			await _frames()
		return "" if _snapshot(f) == before else "the clicks changed the run")


func test_t99_only_the_left_button_going_down_counts() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var place := _middle(f.screen.scope)
		var arrived := _count_clicks(f.screen.scope)
		var before := _picture(f)
		var redraws: int = f.screen.redraws
		for wanted: String in OTHER_BUTTONS:
			arrived[0] = 0
			await _click(place, OTHER_BUTTONS[wanted])
			var found := _check(f, false, redraws)
			if found == "" and _picture(f) != before:
				found = "the screen changed"
			if found == "" and arrived[0] != 1:
				found = "%d presses reached the scope" % arrived[0]
			if found != "":
				return "%s: %s" % [wanted, found]
		# Pressed outside the scope and let go over it.
		_send(f.screen.signal_title.get_global_rect().get_center(), true)
		_send(place, false)
		await _frames()
		var problem := _check(f, false, redraws)
		if problem != "":
			return "after a release: " + problem
		_send(place, true)
		problem = _check(f, true, redraws + 1)
		_send(place, false)
		if problem == "":
			problem = _check(f, true, redraws + 1)
		if problem == "" and _snapshot(f) != before[0].slice(0, 2):
			problem = "the run changed"
		return "" if problem == "" else "after the left button went down: " + problem)


# --- T100: a click that does nothing ---

func test_t100_click_does_nothing_where_the_button_would_not() -> String:
	return await _in_each_situation(func(f: Fixture, mode: String) -> String:
		if mode == OPENS:
			return ""
		await _frames()
		var arrived := _count_clicks(f.screen.scope)
		var before := _picture(f)
		var redraws: int = f.screen.redraws
		await _click(_middle(f.screen.scope))
		var found := _check(f, mode == "ordinary signal, panel open", redraws)
		if found != "":
			return found
		if _picture(f) != before:
			return "the click changed the run or the screen"
		# Proves that it was aimed right. After an ending the shade takes it.
		var wanted := 0 if mode.begins_with("game over") else 1
		return "" if arrived[0] == wanted else "%d clicks reached the scope" % arrived[0])


func test_t100_click_does_nothing_behind_the_open_manual() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var place := _middle(f.screen.scope)
		var problem := f.press("FieldManualButton")
		if problem != "":
			return problem
		await _frames(3)
		var before := _picture(f)
		var redraws: int = f.screen.redraws
		await _click(place)
		if not f.screen.field_manual.is_visible_in_tree() or f.screen.content.visible:
			return "the manual is no longer open"
		if f.screen.analyzer_panel.visible or f.screen.redraws != redraws:
			return "the click opened the panel or redrew the screen"
		if _picture(f) != before:
			return "the click changed the run or the screen"
		# The signal sent by code, as the click itself does not get here.
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
		f.screen.scope.gui_input.emit(event)
		return "" if f.screen.redraws == redraws and _picture(f) == before \
				else "the hidden scope took a click")


func test_t100_click_does_nothing_in_the_layout_scene() -> String:
	return await _on_scene(LAYOUT, func(screen: Control) -> String:
		var before := _controls(screen)
		await _click(_middle(screen.get_node("%Scope")))
		if screen.get_node("%AnalyzerPanel").visible:
			return "the panel is open"
		return "" if _controls(screen) == before else "the click changed the screen")


# --- T101: the pointer ---

func test_t101_pointer_in_each_situation() -> String:
	return await _in_each_situation(func(f: Fixture, mode: String) -> String:
		return _check_pointer(f, mode == OPENS))


func test_t101_pointer_while_the_panel_is_opened_and_closed() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var place := _middle(f.screen.scope)
		await _move(place)
		if _root.gui_get_hovered_control() != f.screen.scope:
			return "the pointer is over %s" % _root.gui_get_hovered_control()
		var problem := _check_pointer(f, true)
		for i in 2:
			if problem != "":
				return "before click %d: %s" % [i + 1, problem]
			_send(place, true)
			problem = _check_pointer(f, false)
			_send(place, false)
			if problem != "":
				return "after click %d: %s" % [i + 1, problem]
			await _click(place)
			problem = _check_pointer(f, false)
			if problem == "":
				problem = f.press("CloseAnalyzer")
			if problem == "":
				problem = _check_pointer(f, true)
		return problem)


# SPEC GAP: T101 wants the arrow wherever a click does not open the panel, and T100 counts the
# open manual among these. By R17 a redraw behind the manual leaves the hand on the hidden
# scope, or it would be missing after closing. So while the manual is open this reads the
# shape of the control that is really under the pointer.
func test_t101_pointer_after_the_manual() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var place := _middle(f.screen.scope)
		await _move(place)
		var problem := f.press("FieldManualButton")
		if problem != "":
			return problem
		f.screen.redraw()
		await _move(place)
		problem = _check_arrow_under_pointer(f.screen.scope)
		if problem != "":
			return "behind the manual: " + problem
		problem = Helpers.press(f.screen.field_manual.get_node("%Close"))
		if problem == "":
			problem = _check_pointer(f, true)
		if problem != "":
			return "after the manual: " + problem
		await _frames()
		var redraws: int = f.screen.redraws
		await _click(place)
		return _check(f, true, redraws + 1))


func _check_pointer(f: Fixture, hand: bool) -> String:
	var shape := f.screen.scope.get_cursor_shape()
	var wanted := Control.CURSOR_POINTING_HAND if hand else Control.CURSOR_ARROW
	return "" if shape == wanted else "the pointer is %d, not %d" % [shape, wanted]


## "" if the pointer is not over this scope, and is the arrow where it is.
func _check_arrow_under_pointer(scope: Control) -> String:
	var hovered := _root.gui_get_hovered_control()
	if hovered == scope:
		return "the scope is under the pointer"
	if hovered != null and hovered.get_cursor_shape() != Control.CURSOR_ARROW:
		return "the pointer over %s is %d" % [hovered.name, hovered.get_cursor_shape()]
	return ""


# --- T102: only the scope of the play screen takes the mouse ---

func _check_scope(scope: Control, filter: Control.MouseFilter) -> String:
	if scope.mouse_filter != filter:
		return "%s has the mouse filter %d" % [scope.name, scope.mouse_filter]
	if scope.focus_mode != Control.FOCUS_NONE:
		return "%s can take the focus" % scope.name
	return "" if scope.tooltip_text == "" else "%s has a tooltip" % scope.name


## "" if this scope ignores the mouse, and a click there changes nothing on the screen.
func _check_idle_scope(screen: Control, scope: Control, place: Vector2) -> String:
	var problem := _check_scope(scope, Control.MOUSE_FILTER_IGNORE)
	if problem != "":
		return problem
	if not scope.is_visible_in_tree() or not scope.get_global_rect().has_point(place):
		return "%s is not at %s" % [scope.name, place]
	await _move(place)
	problem = _check_arrow_under_pointer(scope)
	if problem == "" and scope.get_cursor_shape() != Control.CURSOR_ARROW:
		problem = "%s has the pointer %d" % [scope.name, scope.get_cursor_shape()]
	if problem != "":
		return problem
	var before := _controls(screen)
	await _click(place)
	return "" if _controls(screen) == before else "the click on %s changed the screen" % scope.name


func test_t102_scope_of_the_play_screen() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		return _check_scope(f.screen.scope, Control.MOUSE_FILTER_STOP))


func test_t102_scope_of_the_layout_scene() -> String:
	return await _on_scene(LAYOUT, func(screen: Control) -> String:
		return _check_scope(screen.get_node("%Scope"), Control.MOUSE_FILTER_IGNORE))


func test_t102_scope_of_the_title_screen() -> String:
	return await _on_scene(TITLE, func(screen: Control) -> String:
		var title := screen as TitleScreen
		var sent := []
		title.begin_requested.connect(func() -> void: sent.append("begin"))
		title.quit_requested.connect(func() -> void: sent.append("quit"))
		title.volume_changed.connect(func(_percent: int) -> void: sent.append("volume"))
		var place := title.scope.get_global_rect().position + Vector2(20, 20)
		for node: Control in title.content.find_children("*", "Control", true, false):
			if (node is BaseButton or node is Slider) and node.get_global_rect().has_point(place):
				return "%s is at %s" % [node.name, place]
		var shape := title.shown_type()
		var problem := await _check_idle_scope(title, title.scope, place)
		if problem == "" and (not sent.is_empty() or title.shown_type() != shape):
			problem = "the click sent %s, the shape is %s" % [sent, title.shown_type()]
		return problem)


func test_t102_scopes_of_the_field_manual() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		var problem := f.press("FieldManualButton")
		if problem != "":
			return problem
		await _frames(3)
		var scopes := f.screen.field_manual.find_children("*", "Control", true, false).filter(
				func(node: Node) -> bool: return node is ScopeView)
		if scopes.is_empty():
			return "the manual has no scopes"
		for scope: ScopeView in scopes:
			problem = _check_scope(scope, Control.MOUSE_FILTER_IGNORE)
			if problem != "":
				return problem
		var seen: Rect2 = f.screen.field_manual.get_node("%Scroll").get_global_rect()
		var place := _middle(scopes[0])
		if not seen.has_point(place):
			return "the first scope is out of view, at %s" % place
		var before := _snapshot(f)
		var redraws: int = f.screen.redraws
		problem = await _check_idle_scope(f.screen, scopes[0], place)
		if problem == "" and not f.screen.field_manual.is_visible_in_tree():
			problem = "the click closed the manual"
		if problem == "" and (f.screen.redraws != redraws or _snapshot(f) != before):
			problem = "the click changed the run or redrew the screen"
		return problem)
