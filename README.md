# The Dark Forest

You operate a listening post in a hostile universe. Signals arrive from deep
space; you judge which come from young civilizations, and decide whether to
watch, probe or destroy them before they can threaten you, without giving your
own position away. It is being rebuilt in Godot 4.8 from a Python prototype
(`reference/`). Design: `hub/gdd.md`. Plan: `hub/roadmap.md`.

It is built by a "development factory": AI workers take orders from a queue,
other AI workers try to prove each result wrong, and plain code decides what
gets merged. The factory came from the `godot-factory-template` repository.

## Branches

- `main`: the owner's branch. Only the owner merges here, by pull request.
- `factory/main`: where accepted orders land. Only the integrator merges here.
  The owner promotes it to `main` by pull request after playing the build.
- `order/<id>`: one branch and one pull request per order. Leave these to the
  factory: an order merged by hand confuses the queue.

## Checks

The same commands run on a worker and in GitHub Actions (`.github/workflows/checks.yml`):

```
godot --headless --import
godot --headless -s tests/run_tests.gd
python3 -m unittest discover -s factory -p "test_*.py"
```

Tests live in `tests/test_*.gd`. Each method named `test_*` returns `""` to
pass or a message to fail.

## Layout

- `scenes/`, `scripts/`: the game.
- `tests/`: Godot tests and the headless runner.
- `hub/`: what a new AI session reads to start cold: design, roadmap, decisions, role rules, specs, ledger.
- `reference/`: the Python prototype. Read-only.
- `factory/`: the order queue, the worker wrapper and the launcher. Its state in `factory/state/` is local and not committed.

## Running the factory

See `factory/README.md`: what the factory PC needs, how to start a run, and how
this game takes a newer version of the factory from the `godot-factory-template`
repository.
