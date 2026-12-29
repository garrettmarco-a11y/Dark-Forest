extends "res://tests/test_known_worlds_support.gd"
## What the interface may know of the known worlds: K48 to K54 and K67 to
## K69 of hub/specs/known_worlds.md.

const Sources := preload("res://tests/test_sources.gd")

const UI_FOLDER := "res://scripts/ui"
const ENTRY_KEYS := ["designation", "first_turn", "status", "status_turn", "stage_name"]
const READOUT_KEYS := ["designation", "first_turn", "stage_name"]

## K53: the fields, and anything of the class but its two functions and its constants.
const FORBIDDEN_IN_UI := "\\.\\s*known_worlds?\\b" \
		+ "|(?<!\\w)KnownWorlds\\b(?!\\s*\\.\\s*(?:readout_values|panel_entries|[A-Z][A-Z0-9_]*)\\b)"


func _entry(designation: String, first_turn: int, status: StringName, status_turn: int,
		stage_name := "") -> Dictionary:
	return {
		"designation": designation, "first_turn": first_turn, "status": status,
		"status_turn": status_turn, "stage_name": stage_name,
	}


# K48
func test_readout_values() -> String:
	var problems := []
	for stage in STAGES:
		_same(problems, stage, KnownWorlds.readout_values(_returned(stage)),
				{"designation": "KW-01", "first_turn": 5, "stage_name": STAGE_NAMES[stage]})
	for target in [_threat(), _natural(), _hunter(), _anomaly(), null]:
		var state := _state(target)
		_add(state, _threat())
		_same(problems, "not a returning world", KnownWorlds.readout_values(state), {})
	return _report(problems)


# K49
func test_panel_entries() -> String:
	var problems := []
	var state := _state()
	_same(problems, "without a world", KnownWorlds.panel_entries(state), [])
	_add(state, _threat())
	for destroyed_turn in [0, 11]:
		var world := _add(state, _threat(), &"ADVANCED")
		world.last_seen_turn = 9
		world.seen_stage = &"DEVELOPING"
		world.destroyed_turn = destroyed_turn
	_add(state, _threat(), &"EMERGING", 6).destroyed_turn = 7
	var entries := KnownWorlds.panel_entries(state)
	_same(problems, "entries", entries, [
		_entry("KW-03", 5, &"DESTROYED", 11), _entry("KW-02", 5, &"RETURNED", 9, "developing"),
		_entry("KW-04", 6, &"DESTROYED", 7), _entry("KW-01", 5, &"QUIET", 5),
	])
	for entry in entries:
		_same(problems, "keys", entry.keys(), ENTRY_KEYS)
	return _report(problems)


## The entries as text, in which values of different types never look the same.
func _exact(state: GameState) -> String:
	return var_to_str(KnownWorlds.panel_entries(state))


# K50
func test_a_quiet_threat_looks_like_a_quiet_harmless_world() -> String:
	var problems := []
	var make_threat := func() -> GameState:
		var made := _state()
		_add(made, _threat())
		return made
	var harmless := _threat()
	harmless.is_threat = false
	var other := _state()
	_add(other, harmless)
	_same(problems, "harmless", other.known_worlds[0].signal_data.is_threat, false)
	_same(problems, "at once", _exact(make_threat.call()), _exact(other))
	Turn.start(other, _rng(1))
	for stage in STAGES:
		var set_up := func() -> GameState:
			var made: GameState = make_threat.call()
			made.known_worlds[0].stage = stage
			return made
		_same(problems, stage, _exact(set_up.call()), _exact(other))
		var state := _find(set_up, Turn.start, func(tried: GameState) -> bool:
			return tried.known_worlds[0].last_seen_turn == 5)
		_same(problems, "%s, turn" % stage, state.turn, 13)
		_same(problems, "%s, on turn 13" % stage, _exact(state), _exact(other))
	return _report(problems)


# K51
func test_growth_is_not_shown() -> String:
	var problems := []
	var state := _state()
	var world := _add(state, _threat())
	world.last_seen_turn = 9
	var expected := [_entry("KW-01", 5, &"RETURNED", 9, "emerging")]
	_same(problems, "before", KnownWorlds.panel_entries(state), expected)
	var rng := Helpers.rng_for([GROW, GROW])
	for stage in [&"DEVELOPING", &"ADVANCED"]:
		KnownWorlds.grow_and_broadcast(state, rng)
		_same(problems, "stage", world.stage, stage)
		_same(problems, "as %s" % stage, KnownWorlds.panel_entries(state), expected)
	return _report(problems)


func _order(state: GameState) -> Array:
	return KnownWorlds.panel_entries(state).map(
			func(entry: Dictionary) -> String: return entry["designation"])


# K67
func test_the_latest_change_comes_first() -> String:
	var problems := []
	var state := _state()
	# First turn, last seen, destroyed.
	for turns in [[5, 5, 0], [6, 14, 0], [7, 7, 14], [14, 14, 0], [9, 9, 0], [8, 10, 12]]:
		var world := _add(state, _threat(), &"EMERGING", turns[0])
		world.last_seen_turn = turns[1]
		world.destroyed_turn = turns[2]
	_same(problems, "order", _order(state), ["KW-04", "KW-03", "KW-02", "KW-06", "KW-05", "KW-01"])
	_same(problems, "order of the list", state.known_worlds.map(
			func(world: KnownWorld) -> int: return world.number), [1, 2, 3, 4, 5, 6])
	return _report(problems)


# K68
func test_growth_moves_no_entry() -> String:
	var problems := []
	var state := _state()
	_add(state, _threat())
	_add(state, _harmless(), &"EMERGING", 6)
	_add(state, _threat(), &"EMERGING", 6)
	_add_seen(state, &"DEVELOPING", 7)
	var before := _exact(state)
	_same(problems, "order before", _order(state), ["KW-04", "KW-03", "KW-02", "KW-01"])
	KnownWorlds.grow_and_broadcast(state, Helpers.rng_for([GROW, GROW, GROW]))
	_same(problems, "stages", state.known_worlds.map(
			func(world: KnownWorld) -> StringName: return world.stage),
			[&"DEVELOPING", &"EMERGING", &"DEVELOPING", &"ADVANCED"])
	_same(problems, "order after", _order(state), ["KW-04", "KW-03", "KW-02", "KW-01"])
	_same(problems, "entries after", _exact(state), before)
	return _report(problems)


# K69
func test_the_order_in_play() -> String:
	var problems := []
	var state := _state()
	_add(state, _threat(), &"DEVELOPING")
	_add(state, _harmless(), &"EMERGING", 6)
	_add(state, _harmless(), &"EMERGING", 8)
	_same(problems, "at the start", _order(state), ["KW-03", "KW-02", "KW-01"])
	Turn.start(state, Helpers.rng_for([STAY, PLAIN, BACK]))
	_same(problems, "after the return", _order(state), ["KW-01", "KW-03", "KW-02"])
	Strikes.strike(state, RELATIVISTIC, Helpers.rng_for([{"randf": [0.3, 1.0]}, _hit_roll(1, 90)]))
	_same(problems, "after the strike", _order(state), ["KW-01", "KW-03", "KW-02"])
	_same(problems, "first entry", KnownWorlds.panel_entries(state)[0],
			_entry("KW-01", 5, &"DESTROYED", 13))
	Turn.start(state, _rng(1))
	state.active_event = null
	state.current_signal = _harmless()
	Archive.take_no_action(state, _rng(1))
	_same(problems, "after sparing another", _order(state), ["KW-04", "KW-01", "KW-03", "KW-02"])
	return _report(problems)


# K52
func test_no_value_tells_what_is_hidden() -> String:
	var problems := []
	var hidden := {}
	for names: Dictionary in [Ids.SIGNAL_TYPE_NAMES, Ids.TRAIT_NAMES, Ids.PHASE_NAMES]:
		for id in names:
			hidden[String(id).to_lower()] = true
			hidden[names[id].to_lower()] = true
	for target in [_threat(true, [&"HIVE_MIND"]), _harmless()]:
		for stage in STAGES:
			var quiet := _state()
			_add(quiet, target, stage)
			var state := _returned(stage, target)
			var shown := KnownWorlds.panel_entries(quiet) + KnownWorlds.panel_entries(state)
			shown.append(KnownWorlds.readout_values(state))
			for values: Dictionary in shown:
				_same(problems, "keys", values.keys() in [ENTRY_KEYS, READOUT_KEYS], true)
				for key: String in values:
					var value: Variant = values[key]
					_same(problems, "'%s' names a threat" % key, key.contains("threat"), false)
					_same(problems, "%s is plain" % key,
							typeof(value) in [TYPE_INT, TYPE_STRING, TYPE_STRING_NAME], true)
					for word: String in hidden:
						_same(problems, "%s holds '%s'" % [key, word],
								str(value).to_lower().contains(word), false)
	return _report(problems)


func _forbidden_in_ui(text: String, _path := "") -> Array[String]:
	var sources := Sources.new()
	return sources._matches(FORBIDDEN_IN_UI, sources._code_only(text))


# K53
func test_the_interface_reads_only_the_two_functions() -> String:
	var sources := Sources.new()
	var problem := sources._try_check(_forbidden_in_ui, [
		"var a := state.known_worlds.size()", "var a := target.known_world",
		"KnownWorlds.add_from_scope(state)", "var a = KnownWorlds.world_of(state, target)",
		"var a := KnownWorlds", "var a := KnownWorlds.living_threats(state)",
		"var a := KnownWorlds.readout_values_too(state)",
	], [
		"var a := KnownWorlds.readout_values(state)", "for a in KnownWorlds.panel_entries(state): pass",
		"# state.known_worlds", "var a := \"state.known_worlds\"", "var a := KnownWorlds.SOME_TEXT",
		"var known_worlds := 1",
	])
	return problem if problem != "" else sources._check_folder(UI_FOLDER, _forbidden_in_ui)


# K54
func test_reading_changes_nothing() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING")
	_add(state, _harmless())
	var before := state.snapshot()
	# No generator is given to them, so what they could reach is the global one.
	seed(5)
	var expected := randi()
	seed(5)
	var entries := KnownWorlds.panel_entries(state)
	var values := KnownWorlds.readout_values(state)
	_same(problems, "the global generator", randi(), expected)
	for entry in entries:
		entry["designation"] = "changed"
		entry["first_turn"] = 99
	entries.clear()
	values["stage_name"] = "changed"
	values.clear()
	_same(problems, "state", state.snapshot(), before)
	_same(problems, "read again", KnownWorlds.panel_entries(state).size(), 2)
	return _report(problems)


# R2: a snapshot holds the records by value.
func test_a_snapshot_holds_the_records_by_value() -> String:
	var problems := []
	var state := _returned(&"DEVELOPING", _threat(false, [&"FRAGILE"]))
	var before := state.snapshot()
	var copy := before.duplicate(true)
	var world: KnownWorld = state.known_worlds[0]
	world.stage = &"ADVANCED"
	world.destroyed_turn = 12
	world.read_distance = 99
	world.signal_data.traits.append(&"AGGRESSIVE")
	_same(problems, "the earlier snapshot", before, copy)
	var fields := []
	for property in world.get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			fields.append(property["name"])
	_same(problems, "fields of to_dict", world.to_dict().keys(), fields)
	return _report(problems)
