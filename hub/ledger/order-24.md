# Order 24: Main screen: readout and title formatting

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R4, and T6 to T10 of How to test), with the lines and keys of hub/specs/signals.md R12, hub/specs/reconnaissance.md R10, hub/specs/anomalies.md R5 and hub/specs/hunters.md R14

## Goal
The interface can turn the plain values the rules will return into the text of the signal panel: the BBCode of the readout and the panel's title with its colour. It is not connected to the screen or to any rules yet; a later order does that.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/ui/readout_format.gd`
- `tests/test_readout_format.gd`

Do not change `scripts/ui/main_screen.gd` or any scene. Other orders are being built side by side and create files in `scripts/sim/` and `tests/`. Do not create, change or refer to those. This order takes plain dictionaries, so its code needs nothing from `scripts/sim/`, and its tests write their own.

## What to build
`readout_format.gd` (`class_name ReadoutFormat`, `extends RefCounted`, static functions, no chance, no rules):
- `signal_bbcode(readout: Dictionary, probe_block: Dictionary, spy_block: Dictionary) -> String`: the lines of signals.md R12 in order, one per line, the banner line left out when `hunter_banner` is empty; then each intel block that is not empty, the probe's first, with one empty line before each.
  - `readout` has the keys of signals.md R12: `hunter_banner`, `catalogued`, `archive_status`, `radial_readout`, `origin_class`, `origin_confidence`, `modulation_family`, `range_low`, `range_high`, `range_nominal`, `technosignature`, `operator_note`.
  - The blocks have the keys of reconnaissance.md R10. Both: `heading`, `origin`, `modulation`, `is_civilization`, `technosignature`. Probe only: `suggestion`, whose line is left out when it is `""`. Spy only: `is_threat`, `threat_profile`, `traits`.
- `anomaly_bbcode(parts: Dictionary) -> String`: from the keys `source`, `type` and `paragraph`, the lines `Signal Source: ...` and `Signal Type: ...`, an empty line and the paragraph (anomalies.md R5), and nothing else.
- `panel_title(choice_pending: bool, hunter_active: bool, hunter_turns: int) -> Dictionary`: the title and its colour, by the first line that applies in the title table of main_screen.md R4. The word is "turns" even for 1. The default colour is marked in a way the caller can tell from a set one; say how in a comment.
- The BBCode is exactly that of the table in main_screen.md R4. Labels are bold up to and including the colon. The colour of `Technosignature` and of the spy's `Threat profile` is chosen by the booleans, never by comparing texts. The probe's suggestion line has no colour.
- Every value has `[` replaced by `[lb]` before it is put in the BBCode.
- Punctuation is exact: "—" U+2014, "–" U+2013 between the ranges, and the box-drawing lines come from `heading`.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_readout_format.gd` puts each result in a `RichTextLabel` with BBCode on and compares `get_parsed_text()` with literals, so the parsed text is right as well as the raw text:
  - the example at the top of signals.md, uncatalogued with `#FFAA44` and catalogued with `#88AAFF` in the raw text;
  - a Hunter, whose first line is the banner, and a signal without a banner, which has no empty first line;
  - the three example targets of reconnaissance.md R10, each with no block, probe only, spy only and both, against the exact text there; and a probe block whose suggestion is `""` with no spy block;
  - all four anomaly readouts of anomalies.md R5, both stages of the Ghost Signal included;
  - a value containing `[b]x`, which shows as `[b]x` (T10).
- Tests compare the raw BBCode of the two example lines in main_screen.md R4 word for word, and check each colour in its table for both values of its boolean.
- Tests cover the titles: a choice pending with a Hunter, a choice pending without one, a Hunter with 7 turns and with 1, and neither, each with its colour.
- A test checks that the functions do not change the dictionaries they are given.
- No file outside the scope is changed.
