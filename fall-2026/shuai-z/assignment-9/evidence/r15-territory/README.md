# r15-territory — the scorpion's territory (R15), checked on broken copies

R15 came from my playtest of step 4a: scorpions B, C and D stacked at the gap's edge and then moved as one (`TEST-REPORT.md`, "Human check for 4a"; `CHANGE-BRIEF.md`, Revision 3). This folder shows that the new test, `game/tests/test_scorpion_r15_territory.tscn`, fails on a scorpion without a territory, and why R4's scenario had to change.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the mutations and ran them on 2026-12-11, in our conversation, at `847bf5c8` plus the uncommitted R15 work. Godot 4.7.2, macOS, Apple M3. Each run is on a scratch copy of `game/`, imported once, with one change; the copy's tests are the game's own unless the table says otherwise.

```bash
# from a scratch copy of game/ with one change applied:
godot --headless --fixed-fps 60 --path <scratch>/game res://tests/<test>.tscn > evidence/r15-territory/logs/<name>_<test>_60fps.log 2>&1
```

## The runs (`summary.txt`, `logs/`)

| Name | What the copy has | Test | Result |
|---|---|---|---|
| `m10_no_territory` (`diffs/`) | the clamp to start x ± 300 removed: the 4a scorpion | `r15_territory` | exit 1: R15.1 (A went down to x 736.67), R15.2 (0 of 60 ticks at x 1000), R15.3 (B left its territory at x 3203.33; B and C then caught Rudy three times, so he was back at the start) |
| `m11_edge_checked_before_step` (`diffs/`) | brief F11: the territory checked on the position before the step, not on the step's target | `r15_territory` | exit 1: R15.1 (lowest x 996.66), R15.2, R15.3 (B at 3203.33, C at 3503.33) |
| `m10_no_territory` | as above | `r04_chase`, `r05_ledge` | both PASS: R4 and R5 do not test the territory, so only R15 catches its loss |
| `old_tests` | the territory, with the R4 test as committed in `847bf5c8` | `r04_chase` | exit 1: R4.3 (A never reaches Rudy: hearts 3 -> 3) and R4.6. This is why R4 changed (below) |
| `m5_faster_than_rudy` (`../step-4a-mutations/diffs/`) | SPEED 600, on the territory scorpion | the reworked `r04_chase` | exit 1: R4.1 (steps of 10.000 px), and now R4.2 too (the distance grew on 4 of 20 ticks) |
| `m7_goblin_stomp_margin` (`../step-4a-mutations/diffs/`) | STOMP_MARGIN 14, on the territory scorpion | the reworked `r04_chase`; `r14_flow` | exit 1: R4.6 (the knockback hop stomps A); R14.6's setup (A is DEFEATED, so it never defeats Rudy) |

No log has a SCRIPT ERROR. Every FAIL is an assertion's, or R14's setup line, as in step 4a.

## What the runs changed

- **R4.** Part 1 used to run R4.1, then R4.2 (Rudy runs left about 200 px and stops), then R4.3 (A catches him). With the territory, A stops at x 1000 and never reaches him (`old_tests` above). R4.2 now has a part of its own, on a fresh stretch, where A starts the chase at 1300 and is still at x 1152.7 when the 20 ticks end. R4.3 and R4.6 follow R4.1 in part 1, with Rudy still standing where he woke A. No assertion changed; R4.2's measured line now also prints A's x.
- **R14.6: no change.** Before running anything, Claude expected R14.6 to break as well, since in 4a A had chased Rudy to x 965, below the new edge, and rewrote it so that Rudy walks back into A after each hit. The committed R14.6, run on the territory scorpion, passes: A chases to its edge, x 1000, and its three hits still land. The rewrite was reverted; `game/tests/test_scorpion_r14_flow.gd` is as committed in `847bf5c8`, and its log now says "A had chased to x 1000".

## What went wrong first

- **Two mutated runs ran unmutated.** The first rerun of `m5` and `m7` applied the 4a diffs with `patch -p1`; the diffs name `game/content/scorpion/scorpion.gd`, so they need `-p0`. `patch` asked for a file name, got none, and skipped the hunk, and the script went on to run the untouched copies: both "passed". The "patch failed" line was in the output, and Claude read it before reporting anything. Those two logs were deleted. On the rerun `m7` applied with `-p0`; `m5`'s hunk no longer matched (R15 added a constant next to SPEED), so the same one-line change was made by `sed` and checked with `diff` against the game's `scorpion.gd` (one line differs, SPEED 260 -> 600).
- **F11 was predicted a little differently.** Revision 3 predicts that a check on the position before the step lets a scorpion "creep past it by one step on every tick". `m11` shows one step past the edge and then a stop: once it is beyond the edge, the check stops every step. R15.1 catches it either way. The prediction is left as written, and this is the observation.
