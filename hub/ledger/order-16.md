# Order 16: Main screen: the node tree and static layout

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md ("The tree of regions", "Sizes", and the fixed node names and labels in R3 to R11)

## Goal
The main screen exists as a scene with every fixed region, heading, label and button in place under the names in the spec, laid out correctly at 1280×720 and larger. It is not connected to any rules yet. A later order connects it, makes it the main scene and removes the placeholder.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scenes/main_screen.tscn`
- `scripts/ui/main_screen.gd`
- further scripts in `scripts/ui/`, if the layout needs them
- `tests/test_main_screen_layout.gd`

Other orders are being built side by side and create files in `scripts/sim/`, and change `tests/run_tests.gd`. Do not create, change or refer to those files; this order must pass its checks without them. Leave `project.godot`, `scenes/main.tscn`, `scripts/main.gd`, `scripts/counter.gd` and `tests/test_counter.gd` alone.

## What to build
- The tree of regions exactly as named in the spec, from `MainScreen` down to `NewGameButton`. Containers used only for spacing may be added.
- Headings and button labels as in the spec. Each action and security button has its detail label, named after the button with `Detail` added.
- `Readout` is a `RichTextLabel` with BBCode on; `LogText` is one with BBCode off. Both scroll and wrap.
- The three bars run from 0 to 100 with their own percentage text off.
- `ChoiceButtons` is empty and hidden. `BuildDecoy`, `EmergencyTeleport` and their detail labels are hidden. `GameOver` is hidden, its panel is centred, at most 560 wide and opaque, and the area around the panel does not catch the mouse.
- `UpgradeTrees` holds the three categories `Weapons`, `Defensive` and `SpecialProjects`, with the category names and the group titles from hub/specs/research_and_upgrades.md R2. `SpecialProjects` is hidden. No upgrade buttons are made: the later order makes them from the upgrade tree. Each group has an empty container ready for them, named with the group's id.
- Sizes as in the spec: font size 14, and 12 for the upgrade buttons; extra height to `Centre`; extra width shared about 17 to 5 between the left column and the log; the log at least 300 wide; `QueueLabel` cut with an ellipsis; no text widens the window. Default theme apart from the colours the spec names.
- Labels that will show values hold the spec's turn 1 text as a stand-in, such as `Turn: 1`. The script works out no number, cost, chance or condition, and pressing a button does nothing yet.
- `scripts/ui/main_screen.gd` gives access to the nodes a later order needs and contains no rules.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_main_screen_layout.gd` instantiates the scene without adding it to the scene tree (the present runner cannot run `_ready` or lay out nodes, and another order is changing that), frees it at the end of each test, and checks: every named node exists in its region; the order of the five action buttons and the five security buttons; every fixed heading and label, word for word; BBCode on for `Readout` and off for `LogText`; the range of the bars; and which nodes start hidden.
- A throwaway script, not committed, adds the scene to the tree inside a plain `Control` of 1280×720 and then of 1920×1080, waits for layout, and finds every visible region fully inside and none overlapping another. It does this again with all security buttons visible, twelve weapon and three defensive buttons at font size 12 with their longest labels from the spec, and a long queue text. The report gives the measured minimum size of the scene, which is at most 1280×720.
- `scripts/ui/` holds no reference to `scripts/sim/`, and no file outside the scope is changed.
