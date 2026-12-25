extends RefCounted
## Reads the game's source files for calls and mentions the design forbids:
## hub/specs/main_screen.md T38 and hub/specs/turn_and_endings.md R9.
## Each check takes a text and returns what it found, as "line 3: randf(" and so on.

const UI_FOLDER := "res://scripts/ui"
const SIM_FOLDER := "res://scripts/sim"

## A string or a comment. Strings come first, so that a # in one starts no comment.
const STRING_OR_COMMENT := "(?s)\"\"\".*?\"\"\"|'''.*?'''" \
		+ "|\"[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"|'[^'\\\\]*(?:\\\\.[^'\\\\]*)*'|#[^\\n]*"

## T38: no call by these names, on a generator or not.
const UI_CALLS := "(?<!\\w)(?:randf|randi|randf_range|randi_range|randfn|rand_weighted" \
		+ "|pick_random|shuffle)\\s*\\("

## R9. A call on the injected generator has a dot before it and is allowed, but for
## randomize and set_seed.
const SIM_CALLS := "(?<![\\w.])(?:randf|randi|randf_range|randi_range|randfn|seed|rand_from_seed)\\s*\\(" \
		+ "|(?<!\\w)(?:randomize|pick_random|shuffle|set_seed)\\s*\\(" \
		+ "|\\.\\s*seed\\s*(?:[-+*/%&|^]|\\*\\*|<<|>>)?=(?!=)" \
		+ "|(?<!\\w)RandomNumberGenerator\\s*\\.\\s*new\\s*\\("

const UI_MENTION := "scripts/ui"


# --- The checks ---

func _random_calls_in_ui(text: String) -> Array[String]:
	return _matches(UI_CALLS, _code_only(text))


func _randomness_in_sim(text: String) -> Array[String]:
	return _matches(SIM_CALLS, _code_only(text))


## A mention counts anywhere, also in a string, as in preload, or in a comment.
func _ui_mentions(text: String) -> Array[String]:
	return _matches(UI_MENTION, text)


## The text with its strings emptied and its comments removed, on the same lines.
func _code_only(text: String) -> String:
	var result := ""
	var end := 0
	for found in RegEx.create_from_string(STRING_OR_COMMENT).search_all(text):
		result += text.substr(end, found.get_start() - end)
		if not found.get_string().begins_with("#"):
			result += "\"\""
		result += "\n".repeat(found.get_string().count("\n"))
		end = found.get_end()
	return result + text.substr(end)


func _matches(pattern: String, text: String) -> Array[String]:
	var result: Array[String] = []
	for found in RegEx.create_from_string(pattern).search_all(text):
		result.append("line %d: %s" % [
			text.substr(0, found.get_start()).count("\n") + 1, found.get_string()])
	return result


# --- The files ---

## Every .gd file in the folder and the folders in it.
func _scripts_in(folder: String) -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			result.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		result.append_array(_scripts_in(folder.path_join(inner)))
	return result


func _check_folder(folder: String, check: Callable) -> String:
	var paths := _scripts_in(folder)
	if paths.is_empty():
		return "no .gd files found in %s" % folder
	var problems: Array[String] = []
	for path in paths:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			problems.append("%s is empty or cannot be read" % path)
		for found in check.call(text):
			problems.append("%s, %s" % [path, found])
	return "; ".join(problems)


func test_t38_ui_makes_no_random_calls() -> String:
	return _check_folder(UI_FOLDER, _random_calls_in_ui)


func test_t38_sim_does_not_mention_the_ui() -> String:
	return _check_folder(SIM_FOLDER, _ui_mentions)


func test_r9_sim_uses_only_the_injected_generator() -> String:
	return _check_folder(SIM_FOLDER, _randomness_in_sim)


# --- The checks find what they should ---

## Puts each line into a small script of its own. Returns "" if the check finds
## something, on that line, in each of the bad ones and nothing in the good ones.
func _try_check(check: Callable, bad: Array, good: Array) -> String:
	var script := "extends RefCounted\n\n\nfunc _run(rng: RandomNumberGenerator) -> void:\n\t%s\n\tpass\n"
	for line in bad:
		var found: Array = check.call(script.replace("%s", line))
		if found.size() != 1 or not found[0].begins_with("line 5: "):
			return "in '%s' it found %s" % [line, found]
	for line in good:
		var found: Array = check.call(script.replace("%s", line))
		if not found.is_empty():
			return "in the harmless '%s' it found %s" % [line, found]
	return ""


func test_ui_random_check_finds_violations() -> String:
	return _try_check(_random_calls_in_ui, [
		"var a := randf()", "var a := randi() % 6", "var a := randf_range(0.0, 1.0)",
		"var a := randi_range(1, 6)", "var a := randfn(0.0, 1.0)", "var a := rng.rand_weighted(weights)",
		"var a = list.pick_random()", "list.shuffle()", "var a := rng.randf()", "var a := randf ()",
		"var a := \"#\" + str(randi())", "var a := '\\'#' + str(randi())",
	], [
		"# randf() is not used", "var a := 1  # not randi()", "label.text = \"shuffle()\"",
		"_reshuffle()", "var shuffle := true", "var a := \"\"\"\"randf()\" # \"\"\"",
	])


func test_ui_mention_check_finds_violations() -> String:
	return _try_check(_ui_mentions, [
		"var a := preload(\"res://scripts/ui/main.gd\")", "# See scripts/ui for the look",
	], ["var a := preload(\"res://scripts/sim/turn.gd\")", "var ui := 1"])


func test_sim_random_check_finds_violations() -> String:
	return _try_check(_randomness_in_sim, [
		"var a := randf()", "var a := randi() % 6", "var a := randf_range(0.0, 1.0)",
		"var a := randi_range(1, 6)", "var a := randfn(0.0, 1.0)", "var a := rand_from_seed(1)",
		"seed(1)", "randomize()", "rng.randomize()", "var a = list.pick_random()", "list.shuffle()",
		"rng.seed = 7", "rng.seed += 1", "rng.set_seed(7)", "var a := RandomNumberGenerator.new()",
	], [
		"var a := rng.randf()", "var a := rng.randi_range(1, 6)", "var a := rng.randfn()",
		"var a := rng.rand_weighted(weights)", "if rng.seed == 7: return",
		"# randf(), list.shuffle(), rng.seed = 7", "var a := \"randomize()\"",
		"var a: RandomNumberGenerator = rng",
	])
