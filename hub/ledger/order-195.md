# Order 195: Revise archive.md: taking no action on a returning world sets its distance as read again

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/archive.md, hub/specs/known_worlds.md (one table row only)

## Goal
`archive.md` agrees with `known_worlds.md` R15: when the player takes no action on a returning world, its `read_distance` is set to the distance as read, and nothing else of its record changes. A verifier found that the two specs contradict each other.

Read first: `archive.md` R5 to R7, its edge cases and its tests; `known_worlds.md` R3, R11, R15, "Existing tests that change" and "Sentences in other specs that this rule makes untrue"; `weapons.md` R11 step 4a and R12 step 3a, for the wording used there.

## Scope
- `hub/specs/archive.md`
- `hub/specs/known_worlds.md`: only the row on `archive.md` R6 in the table "Sentences in other specs that this rule makes untrue", which is removed because it is no longer needed

Three code orders of this plan run at the same time, and one of them builds R15. Change no rule: `known_worlds.md` R15 is settled.

## What to change in `archive.md`
- **R6, step 5a.** For a civilization that is added, say that its `read_distance` is set to the distance as read. Then add: "If it is a returning world, its `read_distance` is set to the distance as read instead (`known_worlds.md` R15), and nothing else of its record changes." It makes no roll and logs nothing, as before.
- **The paragraph after the table of rolls** that says of a returning world "its record stays as it is too, `last_seen_turn` included" becomes: "On a returning world only `read_distance` of its record changes; `last_seen_turn` stays."
- **R6, step 2,** sends a returning world to step 5. Check that the text makes plain that step 5a is reached for it.
- **Every other sentence, edge case, test and list of sources** in the file that says or implies that the record of a returning world is unchanged. Correct each in the same way.
- **Tests.** T36 and any other test that takes no action on a returning world: say what `read_distance` is afterwards. After a successful probe it is the true distance; after a failed probe it is the reading of the return. The expected values agree with "Existing tests that change" in `known_worlds.md`.
- Say that `read_distance` is for the galactic map only and that no rule reads it.

## Done when
- A search of `archive.md` finds no sentence that says the whole record of a returning world stays as it is. The report lists each place that was changed.
- Step 5a and `known_worlds.md` R15 name the same moment, the same step and the same value.
- The number of rolls and the log lines of R6 are unchanged.
- The row on `archive.md` is gone from the table in `known_worlds.md`, and nothing else in that file is changed.
- The checks of the top-level README pass, with their output in the report.
- Only the two files are changed.
