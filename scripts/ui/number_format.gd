class_name NumberFormat
extends RefCounted
## How the main screen writes a number that may have a fraction
## (hub/specs/main_screen.md R3). For display only: nothing may be worked out from it.


## One decimal, without a trailing ".0". Never "-0".
static func text(value: float) -> String:
	var result := ("%.1f" % value).trim_suffix(".0")
	return "0" if result == "-0" else result
