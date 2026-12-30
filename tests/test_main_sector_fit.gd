extends "res://tests/test_main_known_worlds_support.gd"
## That the readout holds the sector line with four live traces: T131 of
## hub/specs/main_screen.md (Sizes, R4). It is T122 again, whose helpers it uses.

const LineTests := preload("res://tests/test_main_sector_line.gd")

const SECTOR_NAMES := [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]
## How many lines each kind takes on the screen, by the size of the window, as in T122.
const LINES := {
	Vector2(1280, 720): {"ordinary": 10, "Hunter": 12, "DEVELOPING": 12, "ADVANCED": 12},
	Vector2(1920, 1080): {"ordinary": 9, "Hunter": 10, "DEVELOPING": 10, "ADVANCED": 10},
}
const FOUR := " · 4 live traces (+40 detection on a hit)"
const FOUR_SUPPRESSED := " · 4 live traces (+0 detection on a hit)"

var _line := LineTests.new()


## Four traces in every sector, from the four turns before this one.
func _fill_traces(state: GameState, turn: int) -> void:
	state.sector_traces.clear()
	for sector: StringName in SECTOR_NAMES:
		for age in range(4, 0, -1):
			state.sector_traces.append({"sector": sector, "turn": turn - age})


func test_t131_every_line_fits() -> String:
	for size: Vector2 in LINES:
		for special: bool in [true, false]:
			var problem := await _on_plain(func(f: Fixture) -> String:
				f.window.size = size
				if special:
					Research.reveal_ghost_project(f.state)
				_add_many(f.state, 99)
				_add_seen(f.state, 123, 130, &"DEVELOPING")
				# The turn that _put_generated() sets.
				_fill_traces(f.state, 130)
				f.screen.redraw()
				await _frames()
				var rng := _play._rng(LineTests.SEED)
				for kind: String in LINES[size]:
					for i in LineTests.SIGNALS:
						_line._put_generated(f, kind, rng)
						f.screen.redraw()
						await _frames()
						var found := _line._fit_problem(f.screen.readout, LINES[size][kind])
						if found == "":
							found = _sector_line_problem(f, "" if kind == "Hunter" else FOUR)
						if found != "":
							return "%s, signal %d: %s" % [kind, i, found]
				return "")
			if problem != "":
				return "%s, Special Projects %s: %s" % [size, special, problem]
	return ""


## "" if the line goes on like this after the sector and is alone on one line of the screen.
func _sector_line_problem(f: Fixture, wanted: String) -> String:
	var readout := f.screen.readout
	var text := readout.get_parsed_text()
	var line := "Sector: %s%s" % [f.state.current_signal.sector(), wanted]
	var first := text.find("\n%s\n" % line) + 1
	if first == 0:
		return "there is no line '%s': '%s'" % [line, text]
	var last := first + line.length() - 1
	var on_screen := readout.get_character_line(first)
	# The letters before and after the two line breaks show that the counting is right.
	var found := [readout.get_character_line(first - 2), readout.get_character_line(last),
			readout.get_character_line(last + 2)]
	return "" if found == [on_screen - 1, on_screen, on_screen + 1] \
			else "'%s' starts on line %d, but around it are %s" % [line, on_screen, found]


## Prints the width of the longest sector line, and of the text beside the scroll bar.
func test_t131_one_line_beside_the_scroll_bar() -> String:
	return await _on_plain(func(f: Fixture) -> String:
		f.state.turn = 14
		_put_returning(f.state, &"DEVELOPING")
		_fill_traces(f.state, 14)
		f.state.analyzer_verified = true
		for weapon: StringName in [&"STEALTH_PROBE", &"QUANTUM_SPY"]:
			f.state.recon_states[weapon] = &"SUCCEEDED"
		var target := f.state.current_signal
		var readout := f.screen.readout
		var font := readout.get_theme_font(&"normal_font")
		var bold := readout.get_theme_font(&"bold_font")
		var room := 0.0
		var widest := 0.0
		var seen := {}
		for level in range(1, 101):
			target.threat_level = level
			if seen.has(target.sector()):
				continue
			seen[target.sector()] = true
			# A hive mind is never suppressed, so its line has the longer amount.
			for hive: bool in [false, true]:
				target.traits.clear()
				if hive:
					target.traits.append(&"HIVE_MIND")
				f.screen.redraw()
				await _frames()
				var bar := _bar(readout)
				if not bar.is_visible_in_tree() or bar.max_value <= bar.page:
					return "the scroll bar is not shown"
				for heading in ["DECIPHERED INTELLIGENCE", "STEALTH PROBE INTEL", "QUANTUM SPY INTEL"]:
					if not f.text("Readout").contains(heading):
						return "there is no block %s" % heading
				var after := FOUR if hive else FOUR_SUPPRESSED
				var problem := _sector_line_problem(f, after)
				if problem != "":
					return problem
				room = readout.size.x - bar.size.x \
						- readout.get_theme_stylebox(&"normal").get_minimum_size().x
				widest = maxf(widest, bold.get_string_size("Sector:", HORIZONTAL_ALIGNMENT_LEFT, -1,
						readout.get_theme_font_size(&"bold_font_size")).x
						+ font.get_string_size(" %s%s" % [target.sector(), after],
						HORIZONTAL_ALIGNMENT_LEFT, -1,
						readout.get_theme_font_size(&"normal_font_size")).x)
		print("  longest sector line: %s wide, of %s" % [widest, room])
		if seen.size() != SECTOR_NAMES.size():
			return "only the sectors %s were tried" % [seen.keys()]
		return "" if widest > 0.0 and widest < room else "it is %s wide, of %s" % [widest, room])
