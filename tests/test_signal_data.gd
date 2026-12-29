extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.

const SignalScript := preload("res://scripts/sim/signal_data.gd")


## A signal with every field set to something other than its default.
func _filled_signal() -> SignalScript:
	var s := SignalScript.new()
	s.is_hunter = true
	s.is_event = true
	s.threat_level = 77
	s.phase = &"BLUE_SHIFT"
	s.source = &"HABITABLE_PLANET"
	s.signal_type = &"MATHEMATICAL"
	s.distance = 42
	s.traits = [&"AGGRESSIVE", &"HIVE_MIND"]
	s.is_civilization = true
	s.is_threat = true
	s.is_powerful = true
	s.range_error = -3
	s.confidence = &"MODERATE"
	s.anomaly_type = &"GHOST_SIGNAL"
	s.stage = 1
	s.known_world = 7
	return s


func _filled_dict() -> Dictionary:
	return {
		"is_hunter": true,
		"is_event": true,
		"threat_level": 77,
		"phase": &"BLUE_SHIFT",
		"source": &"HABITABLE_PLANET",
		"signal_type": &"MATHEMATICAL",
		"distance": 42,
		"traits": [&"AGGRESSIVE", &"HIVE_MIND"],
		"is_civilization": true,
		"is_threat": true,
		"is_powerful": true,
		"range_error": -3,
		"confidence": &"MODERATE",
		"anomaly_type": &"GHOST_SIGNAL",
		"stage": 1,
		"known_world": 7,
	}


func test_new_signal_is_not_an_anomaly() -> String:
	var s := SignalScript.new()
	if s.is_event or s.is_hunter:
		return "a new signal is marked as an anomaly or a Hunter"
	if s.anomaly_type != &"" or s.stage != 0:
		return "anomaly_type is '%s' and stage is %d" % [s.anomaly_type, s.stage]
	return "" if s.traits.is_empty() else "a new signal has traits"


## signals.md T9.
func test_civilization_for_all_25_pairs() -> String:
	var sources := [
		&"HABITABLE_PLANET", &"GAS_GIANT", &"NEUTRON_STAR", &"ROGUE_PLANET", &"BINARY_SYSTEM",
	]
	var types := [&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST"]
	var civilizations := [
		[&"HABITABLE_PLANET", &"COMPLEX"],
		[&"HABITABLE_PLANET", &"MATHEMATICAL"],
		[&"HABITABLE_PLANET", &"BROADCAST"],
	]
	var found := 0
	for source in sources:
		for type in types:
			var actual: bool = SignalScript.is_civilization_for(source, type)
			if actual != civilizations.has([source, type]):
				return "%s with %s gave %s" % [source, type, actual]
			if actual:
				found += 1
	return "" if found == 3 else "%d pairs are civilizations, expected 3" % found


## signals.md T16.
func test_signature() -> String:
	var a := _filled_signal()
	if a.signature() != [&"BLUE_SHIFT", &"HABITABLE_PLANET", &"MATHEMATICAL"]:
		return "signature is %s" % [a.signature()]
	var b := _filled_signal()
	b.distance = 9
	b.traits = [&"FRAGILE"]
	b.is_hunter = false
	if a.signature() != b.signature():
		return "distance, traits or being a Hunter changed the signature"
	b.phase = &"RED_SHIFT"
	if a.signature() == b.signature():
		return "another phase has the same signature"
	b = _filled_signal()
	b.source = &"GAS_GIANT"
	if a.signature() == b.signature():
		return "another source has the same signature"
	b = _filled_signal()
	b.signal_type = &"COMPLEX"
	if a.signature() == b.signature():
		return "another signal type has the same signature"
	return ""


func test_signature_as_dictionary_key() -> String:
	var a := _filled_signal()
	var archive := {a.signature(): true}
	var b := SignalScript.new()
	b.phase = &"BLUE_SHIFT"
	b.source = &"HABITABLE_PLANET"
	b.signal_type = &"MATHEMATICAL"
	b.distance = 99
	b.traits = [&"FRAGILE"]
	if not archive.has(b.signature()):
		return "an equal signature was not found"
	b.phase = &"NEUTRAL"
	if archive.has(b.signature()):
		return "a different signature was found"
	a.phase = &"NEUTRAL"
	return "" if not archive.has(a.signature()) else "the key followed a change to the signal"


func test_has_trait() -> String:
	var s := _filled_signal()
	if not s.has_trait(&"AGGRESSIVE") or not s.has_trait(&"HIVE_MIND"):
		return "a trait it has was not found"
	return "" if not s.has_trait(&"FRAGILE") else "a trait it does not have was found"


func test_to_dict_holds_every_field() -> String:
	var s := _filled_signal()
	var result := s.to_dict()
	var expected := _filled_dict()
	for field in expected:
		if not result.has(field):
			return "%s is missing" % field
		if result[field] != expected[field]:
			return "%s is %s, expected %s" % [field, result[field], expected[field]]
	# Compared with the script itself, so that a field added later is not forgotten.
	var fields := 0
	for property in s.get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			fields += 1
			if not result.has(property["name"]):
				return "%s is missing" % property["name"]
	if fields != 16 or result.size() != 16:
		return "%d fields and %d entries, expected 16 of each" % [fields, result.size()]
	return "" if _filled_signal().to_dict() == result else "two equal signals differ"


func test_to_dict_is_a_copy() -> String:
	var s := _filled_signal()
	var result := s.to_dict()
	s.traits.append(&"FRAGILE")
	s.distance = 1
	if result != _filled_dict():
		return "changing the signal changed the result: %s" % result
	result["traits"].clear()
	return "" if s.traits.size() == 3 else "changing the result changed the signal"


func test_copy_is_equal_and_shares_nothing() -> String:
	var s := _filled_signal()
	var copy := s.copy()
	if copy == s or copy.to_dict() != _filled_dict():
		return "the copy is %s" % copy.to_dict()
	copy.traits.append(&"FRAGILE")
	copy.distance = 1
	if s.to_dict() != _filled_dict():
		return "changing the copy changed the signal: %s" % s.to_dict()
	return ""


func test_reading_changes_nothing() -> String:
	var s := _filled_signal()
	s.signature().clear()
	s.has_trait(&"FRAGILE")
	s.to_dict().clear()
	return "" if s.to_dict() == _filled_dict() else "reading changed the signal"
