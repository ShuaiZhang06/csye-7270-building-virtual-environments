Run 6b is finished: the level-walk test passes all 11 checks, and both runs gave the same ticks for each level. Every test from `HANDOFF.md` passes again with its old count. Nothing is committed.

**What was added.** The new files are all tests; no game file, existing test, setting, brief or `CLAUDE.md` changed:
- `game/tests/test_level_walk.gd`, its `.tscn` and the `.uid` the import made;
- two routes: `game/tests/level_routes/level_1.json` and `dunes.json`.

After the import (exit 0), `git status --short` shows only those files, plus `logs/`, your `sessions/approval-run6b.txt` and `../scratch-home/`.

**The two walk runs** (scratch `HOME`, inside the real-folder bracket):
- Run 1: 11 PASS. Level 1 took 734 ticks, the dunes 481.
- Run 2: exactly the same numbers. Both levels reached their circle with 0 hits and 3 hearts.
- The dunes count 5 more ticks than its route's 476 steps. Those are the ticks in play after the dunes load and before the route starts, and S10 counts them as part of the level's time.
- Both routes worked on the first try. No death, and no change to the game, the scorpion or the conditions was needed.

**The full rerun.** Every game test exited 0 with Run 6a's counts and frame counts:
- The real-folder checks (RF1–RF4) passed, and your `progress.json` (`99dac845…389402`) is unchanged.
- The teaching solution passed 3/3 on each exercise. The starter failed 2, 1 and 2, as designed.
- The placeholder self-test passed, with the same six sample SHA-256s as in 6a.
- No current log has a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line.
- The `ERROR:` lines are the usual "N resources still in use at exit", plus the `level_9` error that `test_save_write` (WR6) triggers on purpose.

**Two changes from Run 6a** (one run each, not three fresh processes):
- The scorpion cost is now 0.0046 ms per scorpion per frame. It is still under a tenth of the 0.05 ms budget.
- Effect A's cost could not be told apart from no effects this time; in Run 6a it could.

**Not done by me:** the five mutations in R5.5 are left for your gate, as the brief says. Until you run them, it is not shown that the walk test catches those breakages.

`HANDOFF.md` is rewritten for 6b. 6a's level-session steps are kept unchanged, and it adds the walk-test steps, puts the walk test in the test list (11 PASS), and says what the next run may rely on and what is unverified.

I stopped here.