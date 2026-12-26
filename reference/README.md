# Reference: the Python prototype

The PyQt6 version of The Dark Forest as it stood in August 2026, copied here
unchanged. It is the authority for Stage 1 (see `hub/roadmap.md`), except where
`hub/decisions.md` lists a correction. Nobody edits this folder.

- `darkforest.py`: the rules and the interface, in one file. `GameConstants`,
  `Technology.UPGRADE_TREES`, `Civilization`, `SpecialEvent`, `ResearchSystem`
  and `DefenseSystems` hold the rules data. The rules for a turn are in the
  `DarkForestGame` methods `next_turn`, `use_weapon`, `handle_failure_choice`,
  `handle_event_choice`, `_process_turn_events` and `_check_game_over`.
- `decipher_minigame.py`: the frequency analyzer (Stage 2).
- `scope_widget.py`: the animated signal scope (Stage 2).
- `audio_manager.py`, `media/tracks.json`, `media/CREDITS.md`: music handling
  and credits (Stage 3). The music files themselves are not in the repository yet.
- `PROTOTYPE_README.md`: the prototype's own readme, with the player-facing
  tables for reading the scope and the analyzer.

It needs Python 3.10+ and PyQt6 to run, and is not run by the checks.
