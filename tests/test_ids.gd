extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.
## Expected ids and texts are literals copied from hub/specs/, not from ids.gd.

const IdsScript := preload("res://scripts/sim/ids.gd")

const ANOMALY_ONLY := [
	&"ANOMALOUS", &"EMPTY_SPACE", &"NEAR_SYSTEM", &"SUBSPACE_ANOMALY", &"REPEATING_ECHO",
]


func _ordered_sets() -> Dictionary:
	return {
		"PHASES": IdsScript.PHASES,
		"SOURCES": IdsScript.SOURCES,
		"SIGNAL_TYPES": IdsScript.SIGNAL_TYPES,
		"TRAITS": IdsScript.TRAITS,
		"SECTORS": IdsScript.SECTORS,
		"CONFIDENCES": IdsScript.CONFIDENCES,
		"ESTIMATES": IdsScript.ESTIMATES,
		"WEAPONS": IdsScript.WEAPONS,
		"FAILURE_CHOICES": IdsScript.FAILURE_CHOICES,
		"RECON_STATES": IdsScript.RECON_STATES,
		"OUTCOMES": IdsScript.OUTCOMES,
		"ANOMALY_TYPES": IdsScript.ANOMALY_TYPES,
		"ANOMALY_CHOICES": IdsScript.ANOMALY_CHOICES,
		"WORLD_STAGES": IdsScript.WORLD_STAGES,
		"WORLD_STATUSES": IdsScript.WORLD_STATUSES,
		"TURN_RESULTS": IdsScript.TURN_RESULTS,
		"ENDINGS": IdsScript.ENDINGS,
	}


## Every constant of ids.gd by name.
func _constants() -> Dictionary:
	var script: Script = IdsScript
	return script.get_script_constant_map()


## Compares two lookups key by key, so that a failure names the id.
func _compare(what: String, actual: Dictionary, expected: Dictionary) -> String:
	for id in expected:
		if not actual.has(id):
			return "%s: %s is missing" % [what, id]
		if actual[id] != expected[id]:
			return "%s: %s is %s, expected %s" % [what, id, actual[id], expected[id]]
	if actual.size() != expected.size():
		return "%s: %d entries, expected %d" % [what, actual.size(), expected.size()]
	return ""


## Adds every String inside a value to `texts`, keys left out.
func _collect_texts(value: Variant, texts: Array[String]) -> void:
	if value is String:
		texts.append(value)
	elif value is Array:
		for item in value:
			_collect_texts(item, texts)
	elif value is Dictionary:
		for key in value:
			_collect_texts(value[key], texts)


func test_ordered_sets_match_the_specs() -> String:
	return _compare("ordered set", _ordered_sets(), {
		"PHASES": [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL"],
		"SOURCES": [
			&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
		],
		"SIGNAL_TYPES": [&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST"],
		"TRAITS": [
			&"TECHNOLOGICALLY_ADVANCED", &"HIVE_MIND", &"NATURALLY_STEALTHY", &"AGGRESSIVE",
			&"FRAGILE",
		],
		"SECTORS": [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"],
		"CONFIDENCES": [&"HIGH", &"MODERATE"],
		"ESTIMATES": [&"LOW", &"MODERATE", &"ELEVATED", &"HUNTER", &"EVENT"],
		"WEAPONS": [
			&"STEALTH_PROBE", &"QUANTUM_SPY", &"RELATIVISTIC_STRIKE", &"DIMENSIONAL_COLLAPSE",
		],
		"FAILURE_CHOICES": [&"EMERGENCY_COLLAPSE", &"WAIT_IT_OUT"],
		"RECON_STATES": [&"UNUSED", &"FAILED", &"SUCCEEDED"],
		"OUTCOMES": [&"PLAYER_ACTS", &"CHOICE_PENDING", &"NEXT_TURN", &"GAME_OVER"],
		"ANOMALY_TYPES": [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"],
		"ANOMALY_CHOICES": [&"INVESTIGATE", &"IGNORE", &"ATTACK", &"CONTACT", &"DESTROY"],
		"WORLD_STAGES": [&"EMERGING", &"DEVELOPING", &"ADVANCED"],
		"WORLD_STATUSES": [&"QUIET", &"RETURNED", &"DESTROYED"],
		"TURN_RESULTS": [
			&"HIT_THREAT", &"HIT_HARMLESS", &"HIT_NATURAL", &"HIT_HUNTER", &"COLLAPSE_MISSED",
			&"WAITED", &"NO_ACTION", &"NO_ACTION_RETURNED", &"NO_ACTION_HUNTER",
			&"GHOST_INVESTIGATED", &"GHOST_IGNORED", &"PROBE_ATTACKED", &"PROBE_IGNORED",
			&"PROBE_CONTACTED", &"TOMB_DESTROYED", &"TOMB_DISASTER", &"TOMB_IGNORED",
			&"TELEPORTED",
		],
		"ENDINGS": [
			&"MISSION_COMPLETE", &"DETECTED", &"UNIVERSE_COLLAPSE",
			&"FIRST_CONTACT", &"NEW_PATH",
		],
	})


func test_every_id_is_a_string_name() -> String:
	var named: Array = []
	var constants: Dictionary = _constants()
	for constant in constants:
		var value = constants[constant]
		if value is Array:
			for id in value:
				if typeof(id) != TYPE_STRING_NAME:
					return "%s holds %s, which is not a StringName" % [constant, id]
		elif value is Dictionary:
			for id in value:
				if typeof(id) != TYPE_STRING_NAME:
					return "%s has the key %s, which is not a StringName" % [constant, id]
		else:
			if typeof(value) != TYPE_STRING_NAME:
				return "%s is not a StringName" % constant
			var expected := String(constant)
			if expected in ["CONFIDENCE_MODERATE", "ESTIMATE_MODERATE"]:
				expected = "MODERATE"
			if String(value) != expected:
				return "%s has the value %s" % [constant, value]
			named.append(value)
	for type in IdsScript.CHOICES_BY_ANOMALY:
		for id in IdsScript.CHOICES_BY_ANOMALY[type]:
			if typeof(id) != TYPE_STRING_NAME:
				return "choice %s of %s is not a StringName" % [id, type]
	var sets := _ordered_sets()
	for set_name in sets:
		for id in sets[set_name]:
			if not named.has(id):
				return "%s in %s has no constant" % [id, set_name]
	for id in ANOMALY_ONLY:
		if not named.has(id):
			return "%s has no constant" % id
	return ""


func test_no_ordered_set_holds_a_repeat() -> String:
	var sets := _ordered_sets()
	for set_name in sets:
		for id in sets[set_name]:
			if sets[set_name].count(id) != 1:
				return "%s holds %s more than once" % [set_name, id]
	return ""


func test_ordinary_sets_have_no_anomaly_only_id() -> String:
	var sizes := {"PHASES": 3, "SOURCES": 5, "SIGNAL_TYPES": 5, "TRAITS": 5}
	var sets := _ordered_sets()
	for set_name in sizes:
		if sets[set_name].size() != sizes[set_name]:
			return "%s holds %d ids, expected %d" % [
				set_name, sets[set_name].size(), sizes[set_name],
			]
		for id in ANOMALY_ONLY:
			if sets[set_name].has(id):
				return "%s holds the anomaly-only id %s" % [set_name, id]
	return ""


## signals.md T3, with the anomaly-only names from anomalies.md R4.
func test_signal_display_names() -> String:
	var error := _compare("phase", IdsScript.PHASE_NAMES, {
		&"BLUE_SHIFT": "Blue shift (moving toward us)",
		&"RED_SHIFT": "Red shift (moving away)",
		&"NEUTRAL": "No significant shift",
		&"ANOMALOUS": "Anomalous",
	})
	if error == "":
		error = _compare("source", IdsScript.SOURCE_NAMES, {
			&"HABITABLE_PLANET": "Habitable planet",
			&"GAS_GIANT": "Gas giant",
			&"NEUTRON_STAR": "Neutron star",
			&"ROGUE_PLANET": "Rogue planet",
			&"BINARY_SYSTEM": "Binary star system",
			&"EMPTY_SPACE": "Empty Space",
			&"NEAR_SYSTEM": "Near-System Object",
			&"SUBSPACE_ANOMALY": "Subspace Anomaly",
		})
	if error == "":
		error = _compare("signal type", IdsScript.SIGNAL_TYPE_NAMES, {
			&"NATURAL": "Natural phenomena",
			&"SIMPLE": "Simple repeating pattern",
			&"COMPLEX": "Complex modulation",
			&"MATHEMATICAL": "Mathematical sequences",
			&"BROADCAST": "Directed broadcast",
			&"REPEATING_ECHO": "Repeating Echo",
		})
	if error == "":
		error = _compare("trait", IdsScript.TRAIT_NAMES, {
			&"TECHNOLOGICALLY_ADVANCED": "Technologically Advanced",
			&"HIVE_MIND": "Hive Mind",
			&"NATURALLY_STEALTHY": "Naturally Stealthy",
			&"AGGRESSIVE": "Aggressive",
			&"FRAGILE": "Fragile",
		})
	return error


func test_confidence_and_estimate_texts() -> String:
	var error := _compare("confidence", IdsScript.CONFIDENCE_NAMES, {
		&"HIGH": "high",
		&"MODERATE": "moderate",
	})
	if error == "":
		error = _compare("estimate", IdsScript.ESTIMATE_NAMES, {
			&"LOW": "low",
			&"MODERATE": "moderate",
			&"ELEVATED": "elevated",
			&"HUNTER": "anomalous \u2014 priority track",
			&"EVENT": "non-standard \u2014 manual review advised",
		})
	return error


## weapons.md T1.
func test_weapon_names_and_failure_choice_labels() -> String:
	var error := _compare("weapon label", IdsScript.WEAPON_LABELS, {
		&"STEALTH_PROBE": "Stealth Probe",
		&"QUANTUM_SPY": "Quantum Spy",
		&"RELATIVISTIC_STRIKE": "Relativistic Strike",
		&"DIMENSIONAL_COLLAPSE": "Dimensional Collapse",
	})
	if error == "":
		error = _compare("weapon name in messages", IdsScript.WEAPON_MESSAGE_NAMES, {
			&"STEALTH_PROBE": "Stealth probe",
			&"QUANTUM_SPY": "Quantum spy device",
			&"RELATIVISTIC_STRIKE": "Relativistic strike",
			&"DIMENSIONAL_COLLAPSE": "Dimensional collapse",
		})
	if error == "":
		error = _compare("failed-strike choice", IdsScript.FAILURE_CHOICE_LABELS, {
			&"EMERGENCY_COLLAPSE": "Emergency Dimensional Collapse",
			&"WAIT_IT_OUT": "Wait It Out",
		})
	return error


func test_anomaly_names_and_choices() -> String:
	var error := _compare("anomaly", IdsScript.ANOMALY_NAMES, {
		&"GHOST_SIGNAL": "Ghost Signal",
		&"SPY_PROBE": "Spy Probe",
		&"TOMB_WORLD": "Tomb World",
	})
	if error == "":
		error = _compare("anomaly choice", IdsScript.ANOMALY_CHOICE_LABELS, {
			&"INVESTIGATE": "Investigate",
			&"IGNORE": "Ignore",
			&"ATTACK": "Attack",
			&"CONTACT": "Contact",
			&"DESTROY": "Destroy",
		})
	if error == "":
		error = _compare("choices offered", IdsScript.CHOICES_BY_ANOMALY, {
			&"GHOST_SIGNAL": [&"INVESTIGATE", &"IGNORE"],
			&"SPY_PROBE": [&"ATTACK", &"IGNORE", &"CONTACT"],
			&"TOMB_WORLD": [&"DESTROY", &"IGNORE", &"INVESTIGATE"],
		})
	return error


func test_anomaly_readouts() -> String:
	return _compare("readout", IdsScript.ANOMALY_READOUTS, {
		&"GHOST_SIGNAL": [
			{
				"source": "Empty Space",
				"type": "Complex, repeating echo",
				"paragraph": "A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger.",
			},
			{
				"source": "Destroyed System",
				"type": "Decaying Echo",
				"paragraph": "Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched.",
			},
		],
		&"SPY_PROBE": [
			{
				"source": "Near-System Object",
				"type": "Faint, repeating pattern",
				"paragraph": "A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile.",
			},
		],
		&"TOMB_WORLD": [
			{
				"source": "Subspace Anomaly",
				"type": "Gravitational Distortion",
				"paragraph": "A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky.",
			},
		],
	})


func test_endings() -> String:
	return _compare("ending", IdsScript.ENDING_DETAILS, {
		&"MISSION_COMPLETE": {
			"title": "Mission Complete",
			"body": "All catalogued latent threats in this sector have been neutralized. The forest is quiet \u2014 for now.",
			"log_line": "VICTORY! All imminent threats neutralized.",
			"victory": true,
		},
		&"DETECTED": {
			"title": "Detected",
			"body": "A superior civilization has fixed your coordinates. There is no second chance in the dark.",
			"log_line": "DISASTER! A powerful civilization has detected you!",
			"victory": false,
		},
		&"UNIVERSE_COLLAPSE": {
			"title": "Universe Collapse",
			"body": "Too many dimensional wounds. Reality unraveled \u2014 everyone loses.",
			"log_line": "UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.",
			"victory": false,
		},
		&"FIRST_CONTACT": {
			"title": "First Contact",
			"body": "The probe answered with peace. A coalition offers protection \u2014 your civilization survives by choosing hope over the chain of suspicion.",
			"log_line": "FIRST CONTACT! The probe responds with a message of peace.",
			"victory": true,
		},
		&"NEW_PATH": {
			"title": "A New Path",
			"body": "The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization \u2014 the old mission ends here.",
			"log_line": "A NEW PATH... Your teams retrieve the data core.",
			"victory": true,
		},
	})


## turn_and_endings.md T66. The words of each are checked in test_endings.
func test_turn_t66_there_are_five_endings() -> String:
	var expected := [&"MISSION_COMPLETE", &"DETECTED", &"UNIVERSE_COLLAPSE", &"FIRST_CONTACT", &"NEW_PATH"]
	if IdsScript.ENDINGS != expected:
		return "the ids are %s" % [IdsScript.ENDINGS]
	if IdsScript.ENDING_DETAILS.keys() != expected:
		return "the ids with words are %s" % [IdsScript.ENDING_DETAILS.keys()]
	for id in expected:
		var fields: Array = IdsScript.ENDING_DETAILS[id].keys()
		fields.sort()
		if fields != ["body", "log_line", "title", "victory"]:
			return "%s has %s" % [id, fields]
	return ""


# known_worlds.md R2
func test_world_stage_names() -> String:
	return _compare("stage name", IdsScript.WORLD_STAGE_NAMES, {
		&"EMERGING": "emerging", &"DEVELOPING": "developing", &"ADVANCED": "advanced",
	})


func test_no_text_contains_markup() -> String:
	var texts: Array[String] = []
	_collect_texts(_constants(), texts)
	# 23 signal names, 7 confidence and estimate texts, 10 weapon and failure
	# choice names, 8 anomaly names and labels, 12 readout parts, 3 stages of a known
	# world, 15 ending texts.
	if texts.size() != 78:
		return "found %d texts, expected 78" % texts.size()
	for text in texts:
		if text.contains("<") or text.contains("["):
			return "markup in: %s" % text
	return ""


func test_shared_data_is_read_only() -> String:
	var constants: Dictionary = _constants()
	for constant in constants:
		var value = constants[constant]
		if (value is Array or value is Dictionary) and not value.is_read_only():
			return "%s can be changed" % constant
	for type in IdsScript.CHOICES_BY_ANOMALY:
		if not IdsScript.CHOICES_BY_ANOMALY[type].is_read_only():
			return "the choices of %s can be changed" % type
	return ""
