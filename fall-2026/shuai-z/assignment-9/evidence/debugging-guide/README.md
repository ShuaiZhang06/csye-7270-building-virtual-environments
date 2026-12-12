# Evidence: one extra wrong answer, run for teach/DEBUGGING.md

**How it was made:** Claude Code (Claude Opus 5.5) wrote and ran it on 2026-12-11 while drafting `teach/DEBUGGING.md`, which I had asked for. Godot 4.7.2, macOS, Apple M3, at `17c5b42d`. It is a fault written on purpose into a scratch copy of `teach/solution/`, like m40-m51 in `../step-3-exercises/`, not a mistake anyone made.

**m52: writing `state` instead of calling `_enter()`.** One line of `scorpion/scorpion.gd` changed (`m52.diff`): the BURIED branch of `_decide()` does `state = State.EMERGING` in place of `_enter(State.EMERGING)`. The copy was imported once, then run through the wrapper:

```bash
GODOT_PROJECT=<copy> scripts/run-test.sh test_e1_emerge.tscn 60
```

**Result** (`m52_test_e1_emerge_60fps.log`): exit 1 on assertions, no `SCRIPT ERROR`.
- E1.1 PASS; E1.2 FAIL with its usual message ("still BURIED on tick 186, 90 ticks later, with Rudy 222.7 px away", then the plan's hint); E1.3 FAIL ("never EMERGING").
- Above the verdict, the log has 91 lines `ERROR: Scorpion.state is read-only; only _enter() changes it`, one per tick the write was tried, each with a backtrace naming `_decide (res://scorpion/scorpion.gd:118)`.
- So E1.2's hint points at the wake condition, which is right, while the cause is the write, which only the ERROR lines name. `teach/DEBUGGING.md`, B2, says to read them.

The wrapper's log went to `logs/m52_test_e1_emerge_60fps.log` and was moved here; the copy's path is replaced by `<copy of teach/solution>` in the diff.
