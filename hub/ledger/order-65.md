# Order 65: The scope: trace maths, themes, movement and drawing, as a view of its own

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/scope.md (all), hub/specs/main_screen.md (R17, for how the screen will use the view)

## Goal
The animated scope exists as a finished control that can be given a signal. It shows the modulation by the shape of its trace and the Doppler phase by its colours, moves at the same speed at any frame rate, and is covered by tests. It is not on the main screen yet; a later order puts it there.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, `hub/specs/scope.md`, and `reference/scope_widget.py` for comparison. Where they differ, the spec wins.

## Scope
Only new files: `scripts/ui/scope_trace.gd`, `scripts/ui/scope_view.gd`, `tests/test_scope_trace.gd`, `tests/test_scope_view.gd`, and the `.uid` files Godot makes for them. Do not touch any existing file: other orders of this round change the readout, the rules and their tests.

## What to build
- **`ScopeTrace`** in `scope_trace.gd`: the static functions of R1 to R8 and R11 (height, seed, theme, standby, marker), with no drawing and nothing kept between calls. Use `fposmod`, `posmod` and `int` exactly as R2 says.
- **`ScopeView`** in `scope_view.gd`, a `Control`: the layout of R9, the drawing of R10 and R11, the movement of R6 and R12. It takes no mouse input and has no tooltip.
- **How the view is used:** one method gives it the signal on the scope (or none) and whether the game is over. Giving it the same signal again changes nothing the player can see. With no signal ever given it is on standby.
- **How the view moves:** one method takes a frame's length in seconds and does everything the scope does in a frame. `_process` only calls it. No other method calls `set_process`. The scroll value can be read.
- **For tests:** the static `layout(size, distance)`, and a way to read every text the scope draws now.
- The numbers live in these two files, not in `balance.gd`, under the names in the spec's Numbers section.

## Tests
- T1 to T19 of `scope.md`, each findable by number. T1 uses the spec's fixed values with a tolerance of 0.0001.
- T14, T15, T17 and T18 use a `Game` made in the test and a `ScopeView`, without the main screen. The later order repeats on the screen what belongs there.
- T16, the reading of the two source files, goes in `tests/test_scope_view.gd`; do not change `tests/test_sources.gd`.
- T20 needs the layout scene and is left for the later order. Test instead that a view that was never given a signal is on standby, with no trace, marker or distance.
- If the spec contradicts itself or cannot be met, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- All 36 fixed heights of T1 are tested, and T2 shows that the six shapes differ from one another.
- T8 checks the theme for every phase with every modulation, and neither `theme` nor any colour takes the modulation.
- T12 shows the same scroll speed at 30, 60 and 144 frames a second.
- T15 shows that the scope leaves the game's snapshot and `rng.state` unchanged.
- T11 passes at every height from 100 to 400 at the three widths.
- The report says whether the view was also looked at in a window, in a throwaway scene that is not committed: the five shapes seen in play, the four themes that occur (blue, red, neutral, Hunter) and standby, at 375x157. If no window could be opened, the report says so.
- `git diff --stat` shows only the new files.
