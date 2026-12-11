# step-4a-mutations — each 4a rule test fails on a scorpion broken on purpose

A rule test that passes on the real scorpion has shown half of its job. This folder shows the other half: on a scratch copy of `game/` whose `scorpion.gd` has one deliberate fault, the test for that rule fails on an assertion, with exit 1 and no SCRIPT ERROR.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the mutations and ran them on 2026-12-10, in our conversation, during step 4a. Godot 4.7.2, macOS, Apple M3, at `4a6b0770` plus the uncommitted 4a work. Each mutation is one text replacement in `game/content/scorpion/scorpion.gd` (`diffs/`); the scratch copy's tests are the game's own.

```bash
# from a scratch copy of game/, imported once, with one diff applied:
godot --headless --fixed-fps 60 --path <scratch> res://tests/test_scorpion_<rule>.tscn > evidence/step-4a-mutations/logs/<mutation>_test_scorpion_<rule>_60fps.log 2>&1
```

## The final run (`summary.txt`, `logs/m*.log`)

| Mutation (`diffs/`) | The fault | Brief | Test | Fails on |
|---|---|---|---|---|
| `m1_wakes_on_title` | wakes for any Rudy within 250 px, in play or not | R1, R2 | `r01_buried` | R1.1 (BURIED on 0 of 120 title ticks), R1.2, R1.3 |
| `m2_decides_before_sensing` | `_decide()` runs before `_sense()`, so it decides on last tick's distance | F1 | `r02_wake` | R2.2 (still BURIED on t0 + 1) |
| `m3_emerges_in_23` | EMERGE_TICKS 23 | R3 | `r03_emerge`, `r11_pause` | R3.1 (23 ticks), R11.2 (23 unpaused ticks) |
| `m4_hurts_while_emerging` | the touch hurts Rudy in EMERGING too | R3, F4 | `r03_emerge` | R3.2 (a hit on EMERGING tick 20), R3.3 |
| `m5_faster_than_rudy` | SPEED 600, faster than Rudy's 560 | R4 | `r04_chase` | R4.1 (steps of 10.000 px, expected 4.333 ± 1); the run then stops, since Rudy is caught before he can run |
| `m6_no_ground_probe` | it steps without probing the ground ahead | R5, F3 | `r05_ledge` | R5.1 (front reached x 4510, edge 4100), R5.2 (never stopped) |
| `m7_goblin_stomp_margin` | STOMP_MARGIN 14, the goblin's | R4 | `r04_chase`, `r14_flow` | R4.6 (the knockback hop stomps A); R14.6's setup (A is stomped, so it never defeats Rudy) |
| `m8_defeated_reacts_again` | a stomp re-enters DEFEATED | R9 | `r09_defeated` | R9.1 (stomp +3, squash restarted) |
| `m9_ticks_while_paused` | `process_mode` ALWAYS: it ticks while paused | R11 | `r11_pause` | R11.1, R11.2, R11.3 |

Every run exits 1. No log has a SCRIPT ERROR.

## What went wrong first (`first_version_summary.txt`, `logs/first_version_*.log`)

The first round ran the tests as Claude first wrote them. **`m3_emerges_in_23` passed both tests it targets**, R3 and R11, exit 0. Those tests took their expected values from the code under test: R3.1 and R11.2 compared the count with `Scorpion.EMERGE_TICKS`, so when the mutation set it to 23 the expectation followed. R4.1 did the same with `Scorpion.SPEED`: on `m5` it printed "expected 10.000" and failed only because the fast scorpion caught Rudy. R2, R9 and R11.3 read `SENSE_RADIUS`, `SQUASH_TICKS` and `SPEED` the same way. This is the assignment's "checks that set a value and read it back".

The fix: the base test, `game/tests/scorpion_rule_test.gd`, now holds the brief's numbers as its own constants (`WAKE_RADIUS` 250, `EMERGE_TICKS` 24, `CHASE_STEP` 260/60, `LEDGE_SLACK` 10, `SQUASH_TICKS` 24), and no test reads a constant from `scorpion.gd`. The box's size is read from its `Shape` in the scene, which is what Rudy collides with. In the final run, `m3` fails R3.1 and R11.2.

The first round also showed `m6` stopping on a "setup" line ("D did not stop within 120 ticks") instead of R5's assertion. R5 now reports a scorpion that never stops as R5.1 and R5.2 FAILs, with how far its front went.
