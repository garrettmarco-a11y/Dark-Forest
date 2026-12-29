class_name ScopeTrace
extends RefCounted
## The scope's trace, seed, themes and range marker as plain functions
## (hub/specs/scope.md R1 to R8 and R11), the example signals for a scope outside a run
## (R14), and what sets the traces of one modulation apart (R15). Nothing is drawn or kept
## here, nothing given is changed and no chance is used. The modulation decides the height
## of the trace and nothing else.

# --- The frequency factor (R2) ---

const FREQ_BLUE_SHIFT := 1.22
const FREQ_RED_SHIFT := 0.78
const FREQ_NEUTRAL := 1.0
const FREQ_ANOMALOUS_SWING := 0.35
const FREQ_ANOMALOUS_RATE := 2.7

# --- The height (R3, R4) ---

const NOISE_POSITION := 12.9898
const NOISE_SEED := 0.13
const NOISE_TIME := 3.1
const NOISE_SCALE := 43758.5453

const NATURAL_SLOW_AMP := 0.35
const NATURAL_SLOW_FREQ := 3.1
const NATURAL_FAST_AMP := 0.25
const NATURAL_FAST_FREQ := 7.7
const NATURAL_FAST_SEED := 0.5
const NATURAL_NOISE_AMP := 0.45
const NATURAL_NOISE_DENSITY := 80.0

const SIMPLE_LEVEL := 0.85
const SIMPLE_PERIOD := 0.14
## The share of a period that is high.
const SIMPLE_DUTY := 0.45
const SIMPLE_DRIFT := 0.15

const COMPLEX_FREQ := 5.5
const COMPLEX_SEED := 0.1
const COMPLEX_SWELL_BASE := 0.55
const COMPLEX_SWELL_AMP := 0.45
const COMPLEX_SWELL_FREQ := 1.2
const COMPLEX_SWELL_TIME := 0.8

const MATHEMATICAL_LEVELS: Array[float] = [0.2, 0.55, -0.3, 0.75, -0.65, 0.4, -0.15, 0.9]
const MATHEMATICAL_DRIFT := 0.08

const BROADCAST_FREQ := 9.0
const BROADCAST_ENVELOPE_BASE := 0.35
const BROADCAST_ENVELOPE_AMP := 0.65
const BROADCAST_DRIFT := 0.12

const ECHO_FREQ := 4.0
const ECHO_MAIN_CENTER := 0.35
const ECHO_MAIN_WIDTH := 40.0
const ECHO_WIDTH := 55.0
## The position and the strength of each echo.
const ECHOES: Array[Array] = [[0.22, 0.5], [0.38, 0.28], [0.52, 0.14]]

# --- The seed (R5) ---

## What a range error of 0 gave when the seed still had one, so that the example signals
## keep their traces.
const SEED_BASE := 800
const SEED_SOURCE := 1700
const SEED_PHASE := 8500
const SEED_MASK := 0xFFFF
const SEED_PHASES: Array[StringName] = [
	Ids.BLUE_SHIFT, Ids.RED_SHIFT, Ids.NEUTRAL, Ids.ANOMALOUS,
]
const SEED_SOURCES: Array[StringName] = [
	Ids.HABITABLE_PLANET, Ids.GAS_GIANT, Ids.NEUTRON_STAR, Ids.ROGUE_PLANET,
	Ids.BINARY_SYSTEM, Ids.EMPTY_SPACE, Ids.NEAR_SYSTEM, Ids.SUBSPACE_ANOMALY,
]

# --- Scroll and themes (R6, R7) ---

## How often the scope moves on. A step is how far the trace moves in that time.
const TICK_SECONDS := 0.033
const STEP_BLUE_SHIFT := 0.032
const STEP_RED_SHIFT := -0.028
const STEP_NEUTRAL := 0.018
const STEP_ANOMALOUS := 0.022
const HUNTER_SPEED_FACTOR := 1.35

## By phase. A speed is per second.
const THEMES: Dictionary[StringName, Dictionary] = {
	Ids.BLUE_SHIFT: {
		"trace_color": Color8(80, 160, 255),
		"wash": Color8(8, 18, 42),
		"label": "◀◀ BLUE SHIFT · APPROACHING",
		"scroll_speed": STEP_BLUE_SHIFT / TICK_SECONDS,
	},
	Ids.RED_SHIFT: {
		"trace_color": Color8(255, 100, 70),
		"wash": Color8(42, 12, 8),
		"label": "RED SHIFT · RECEEDING ▶▶",
		"scroll_speed": STEP_RED_SHIFT / TICK_SECONDS,
	},
	Ids.NEUTRAL: {
		"trace_color": Color8(170, 170, 180),
		"wash": Color8(16, 16, 22),
		"label": "— NEUTRAL DOPPLER —",
		"scroll_speed": STEP_NEUTRAL / TICK_SECONDS,
	},
	Ids.ANOMALOUS: {
		"trace_color": Color8(190, 110, 255),
		"wash": Color8(28, 10, 38),
		"label": "▲ ANOMALOUS DOPPLER ▲",
		"scroll_speed": STEP_ANOMALOUS / TICK_SECONDS,
	},
}

## Has no speed of its own: that comes from the Hunter's phase.
const HUNTER_THEME := {
	"trace_color": Color8(255, 70, 70),
	"wash": Color8(40, 8, 12),
	"label": "◀◀ HOSTILE TRACK",
}

const STANDBY_THEME := {
	"trace_color": Color8(160, 160, 170),
	"wash": Color8(12, 12, 18),
	"label": "— STANDBY —",
	"scroll_speed": 0.0,
}

# --- The range marker (R11) ---

const MARKER_NEAR_BELOW := 30
const MARKER_MIDDLE_BELOW := 70
const RAIL_FULL_DISTANCE := 100
const MARKER_NEAR_COLOR := Color8(255, 80, 80)
const MARKER_MIDDLE_COLOR := Color8(255, 170, 80)
const MARKER_FAR_COLOR := Color8(90, 210, 120)

# --- The example signals (R14) ---

const EXAMPLE_DISTANCE := 50
const EXAMPLE_RANGE_ERROR := 0
## Never holds a civilization, so is_civilization is right for every type.
const EXAMPLE_SOURCE := Ids.NEUTRON_STAR

# --- The variation within a family (R15) ---

## The lowest and the highest frequency of each modulation. COMPLEX stays below 1 and
## BROADCAST above it, because only their numbers of waves tell the two apart.
const FREQUENCY_LIMITS: Dictionary[StringName, Array] = {
	Ids.NATURAL: [0.75, 1.25],
	Ids.SIMPLE: [0.75, 1.25],
	Ids.COMPLEX: [0.75, 0.89],
	Ids.MATHEMATICAL: [1.00, 1.40],
	Ids.BROADCAST: [1.07, 1.30],
	Ids.REPEATING_ECHO: [0.75, 1.25],
}
const AMPLITUDE_MIN := 0.70
const AMPLITUDE_MAX := 1.0
## Chosen so that signals at neighbouring distances are far apart.
const FREQUENCY_BY_DISTANCE := 37
const FREQUENCY_BY_SOURCE := 20
const AMPLITUDE_BY_DISTANCE := 41
const AMPLITUDE_BY_SOURCE := 40
const SHIFT_BY_DISTANCE := 71
const SHIFT_BY_SOURCE := 60
## A share is a whole number from 0 up to but not including this.
const VARIATION_STEPS := 100


## A signal made by example_signal(). It adds nothing: its class alone tells it from a
## real signal with the same fields, which is varied.
class ExampleSignal extends SignalData:
	pass


## The trace's value at a position from 0 (left) to 1 (right): -1 is the bottom, 1 the
## top (R4). The time is the scroll value, which may be negative. The last three are those
## of variation_for(); left out, they give the plain shape.
static func height(signal_type: StringName, phase: StringName, seed_value: int,
		position: float, time: float, frequency := 1.0, amplitude := 1.0, shift := 0.0) -> float:
	return amplitude * _full_height(
			signal_type, phase, seed_value, position, time, frequency, shift)


static func _full_height(signal_type: StringName, phase: StringName, seed_value: int,
		position: float, time: float, frequency: float, shift: float) -> float:
	var x := position * TAU + time
	var factor := _frequency_factor(phase, seed_value, time)
	match signal_type:
		Ids.NATURAL:
			var slow := NATURAL_SLOW_AMP * sin(
					x * NATURAL_SLOW_FREQ * factor * frequency + seed_value + shift * TAU)
			var fast := NATURAL_FAST_AMP * sin(
					x * NATURAL_FAST_FREQ * frequency + seed_value * NATURAL_FAST_SEED)
			var rough := NATURAL_NOISE_AMP * noise(position * NATURAL_NOISE_DENSITY, seed_value, time)
			return clampf(slow + fast + rough, -1.0, 1.0)
		Ids.SIMPLE:
			var period := SIMPLE_PERIOD / frequency
			var place := fposmod(position + time * SIMPLE_DRIFT + shift * period, period)
			return SIMPLE_LEVEL if place < period * SIMPLE_DUTY else -SIMPLE_LEVEL
		Ids.COMPLEX:
			var swell := COMPLEX_SWELL_BASE \
					+ COMPLEX_SWELL_AMP * sin(
							x * COMPLEX_SWELL_FREQ + time * COMPLEX_SWELL_TIME + shift * TAU)
			return sin(x * COMPLEX_FREQ * factor * frequency + seed_value * COMPLEX_SEED) * swell
		Ids.MATHEMATICAL:
			var count := MATHEMATICAL_LEVELS.size()
			# int() and not floor: the step where this crosses 0 is twice as wide, as in the
			# prototype.
			var step := int(
					(position + time * MATHEMATICAL_DRIFT) * count * frequency + count * shift)
			return MATHEMATICAL_LEVELS[posmod(step + seed_value, count)]
		Ids.BROADCAST:
			var envelope := BROADCAST_ENVELOPE_BASE \
					+ BROADCAST_ENVELOPE_AMP * absf(sin(
							(position + time * BROADCAST_DRIFT + shift) * PI))
			return sin(x * BROADCAST_FREQ * factor * frequency + seed_value) * envelope
		Ids.REPEATING_ECHO:
			var strength := exp(-((position - ECHO_MAIN_CENTER) ** 2) * ECHO_MAIN_WIDTH)
			for echo in ECHOES:
				strength += echo[1] * exp(-((position - echo[0]) ** 2) * ECHO_WIDTH)
			var wave := sin(x * ECHO_FREQ * frequency + seed_value + shift * TAU)
			return clampf(wave * strength, -1.0, 1.0)
	return 0.0


## From -1 up to but not including 1, the same each time for the same values (R3).
static func noise(place: float, seed_value: int, time: float) -> float:
	var n := sin(place * NOISE_POSITION + seed_value * NOISE_SEED + time * NOISE_TIME) * NOISE_SCALE
	return (n - floorf(n)) * 2.0 - 1.0


## Where the waves of this signal's trace begin, and its noise (R5). Only from values the
## readout shows, and none that is rolled anew when a known world returns.
static func seed_for(signal_data: SignalData) -> int:
	return ((signal_data.distance - 1)
			+ SEED_BASE
			+ SEED_SOURCE * _index_in(SEED_SOURCES, signal_data.source)
			+ SEED_PHASE * _index_in(SEED_PHASES, signal_data.phase)) & SEED_MASK


## The frequency, amplitude and shift that this signal's trace has in height() (R15). They
## come from its distance and source; the modulation only picks the frequency's limits.
## An example signal and an unknown modulation are not varied.
static func variation_for(signal_data: SignalData) -> Dictionary:
	if signal_data is ExampleSignal or not FREQUENCY_LIMITS.has(signal_data.signal_type):
		return {"frequency": 1.0, "amplitude": 1.0, "shift": 0.0}
	var limits := FREQUENCY_LIMITS[signal_data.signal_type]
	var highest := float(VARIATION_STEPS - 1)
	return {
		"frequency": lerpf(limits[0], limits[1],
				_share(signal_data, FREQUENCY_BY_DISTANCE, FREQUENCY_BY_SOURCE) / highest),
		"amplitude": lerpf(AMPLITUDE_MIN, AMPLITUDE_MAX,
				_share(signal_data, AMPLITUDE_BY_DISTANCE, AMPLITUDE_BY_SOURCE) / highest),
		"shift": _share(signal_data, SHIFT_BY_DISTANCE, SHIFT_BY_SOURCE) / float(VARIATION_STEPS),
	}


## The trace_color, wash, label and scroll_speed (per second) for a phase (R7). No phase
## is standby.
static func theme(phase: StringName, is_hunter: bool) -> Dictionary:
	if phase == &"":
		return STANDBY_THEME.duplicate()
	var result: Dictionary = THEMES.get(phase, THEMES[Ids.NEUTRAL]).duplicate()
	if is_hunter:
		result.merge(HUNTER_THEME, true)
		result["scroll_speed"] *= HUNTER_SPEED_FACTOR
	return result


## Whether the scope has no trace to show: no signal, or an anomaly (R8).
static func is_standby(signal_data: SignalData) -> bool:
	if signal_data == null:
		return true
	return signal_data.is_event and not signal_data.is_hunter


## The theme for whatever is on the scope, or for nothing (R8).
static func theme_for(signal_data: SignalData) -> Dictionary:
	if is_standby(signal_data):
		return theme(&"", false)
	return theme(signal_data.phase, signal_data.is_hunter)


static func marker_color(distance: int) -> Color:
	if distance < MARKER_NEAR_BELOW:
		return MARKER_NEAR_COLOR
	if distance < MARKER_MIDDLE_BELOW:
		return MARKER_MIDDLE_COLOR
	return MARKER_FAR_COLOR


## Where on the rail the marker stands, from 0 (near) to 1 (far).
static func marker_fraction(distance: int) -> float:
	return clampf(float(distance) / RAIL_FULL_DISTANCE, 0.0, 1.0)


## A new signal of this shape and phase, for a scope outside a run (R14). It is for a
## scope only, never for the rules.
static func example_signal(signal_type: StringName, phase: StringName) -> SignalData:
	var result := ExampleSignal.new()
	result.signal_type = signal_type
	result.phase = phase
	result.distance = EXAMPLE_DISTANCE
	result.range_error = EXAMPLE_RANGE_ERROR
	result.source = EXAMPLE_SOURCE
	return result


static func _frequency_factor(phase: StringName, seed_value: int, time: float) -> float:
	match phase:
		Ids.BLUE_SHIFT:
			return FREQ_BLUE_SHIFT
		Ids.RED_SHIFT:
			return FREQ_RED_SHIFT
		Ids.ANOMALOUS:
			return FREQ_NEUTRAL + FREQ_ANOMALOUS_SWING * sin(time * FREQ_ANOMALOUS_RATE + seed_value)
	return FREQ_NEUTRAL


static func _share(signal_data: SignalData, by_distance: int, by_source: int) -> int:
	return posmod(by_distance * (signal_data.distance - 1)
			+ by_source * _index_in(SEED_SOURCES, signal_data.source), VARIATION_STEPS)


## An id that is not in the list counts as the first.
static func _index_in(ids: Array[StringName], id: StringName) -> int:
	return maxi(ids.find(id), 0)
