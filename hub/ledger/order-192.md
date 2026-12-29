# Order 192: Give every signal a bearing and a sector, and name the sector in the readout

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/signals.md (R3, R12, R13, R14, Numbers, T38 to T47), hub/specs/main_screen.md (R4, Sizes; T6, T7, T91, T121, T122)

## Goal
Every signal answers `bearing()` and `sector()`, worked out from its own data with no random draw. The readout of an ordinary signal, a returning world and a Hunter has the line `Sector: {name}` directly after `Range estimate`.

This is part 1 of "The work of Stage 7 on this screen" in `main_screen.md`, together with the rule it needs. No map is built here.

Read first: the sections named above; "Existing tests that change for the sector (Stage 7)" in `signals.md`; `scripts/sim/signal_data.gd`, `signals.gd`, `ids.gd`, `balance.gd`; `scripts/ui/readout_format.gd`.

## Scope
- `scripts/sim/signal_data.gd`, `scripts/sim/signals.gd`, `scripts/sim/ids.gd`, `scripts/sim/balance.gd`
- `scripts/ui/readout_format.gd`
- Existing tests, only where the readout's new key and line, the new ids or the new constants require it: `tests/test_signals.gd`, `test_signals_known_worlds.gd`, `test_signal_data.gd`, `test_readout_format.gd`, `test_signal_view.gd`, `test_balance.gd`, `test_ids.gd`, `test_main_known_worlds_signal.gd`
- New test files whose names begin with `tests/test_signal_bearing` or `tests/test_main_sector_line`, with their `.uid`

Other orders of this plan run at the same time. Do not touch `scripts/sim/known_world.gd`, `scripts/sim/known_worlds.gd`, `scripts/ui/status_view.gd`, `scripts/ui/console_palette.gd`, any other test file, or `hub/`.

## What to build
- `Ids.SECTORS` and the three constants of R14 in `balance.gd`, with the names and values of the spec.
- `SignalData.bearing()` and `SignalData.sector()` by the exact formula of R14. They are methods and not fields: `to_dict()` does not change. For an anomaly they return what R14 says.
- **The sector of a bearing is one function that takes a bearing,** and `sector()` calls it. The map will later need the sector of a struck world, of which only the bearing is kept, and must not copy the rule (`galactic_map.md` R1). The spec gives this function no name: choose one and state it in the report.
- The key `sector` in the values of the base readout (R12), and the line in `readout_format.gd` as in `main_screen.md` R4. The screen calls neither `bearing()` nor `sector()`; it shows the value it is given.

## Tests
- `signals.md` T21 and T38 to T47; `main_screen.md` T6, T7, T91, T121, T122. Tests that exist are changed as the spec says, the others are new.
- No check is loosened or removed. No expected value of a generated signal changes.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- The ten rows of the first hand-written table of `signals.md` and the 18 signals of the second give the bearing and the sector stated there.
- The Stage 5 replay test passes with its fixture unchanged.
- Both printed blocks of the balance check are in the report and are the same as on the commit the order started from (5 and 79 wins of 200).
- The report gives the measured share of each sector from T45.
- The report names three small temporary changes that each make a test fail, and which test: `signal_type` added to the bearing, `range_error` added to the bearing, and the sector line placed after the technosignature index. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
