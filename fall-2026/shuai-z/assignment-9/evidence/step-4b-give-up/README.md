# step-4b-give-up — giving up the chase, burrowing, and the seeded reset

Step 4b adds the end of a chase to the scorpion: R6 (hysteresis), R7 (give up after a seeded time beyond 450 px), R8 (burrow) and R10 (reset reseeds the RNG). This folder holds the two kinds of evidence the rule tests cannot give alone: R7 run in three fresh processes, and each new test failing on a scorpion broken on purpose.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the change, the tests and the mutations and ran them on 2026-12-11, in our conversation, at `8dd6508a` plus the uncommitted 4b work. Godot 4.7.2, macOS, Apple M3.

## R7 in three fresh processes (`r07-three-processes/`)

The brief asks for the give-up tick "the same in three fresh processes" (R7; F8). The wrapper was run three times in a row, and each log copied before the next run overwrote it:

```bash
scripts/run-test.sh test_scorpion_r07_give_up.tscn 60   # three times; logs/game_test_scorpion_r07_give_up_60fps.log copied to process_1.log ... process_3.log
```

All three exit 0 with R7.1-R7.3 PASS. Their `TICKS:` lines (`ticks_1.txt` to `ticks_3.txt`) are identical, SHA-1 `cd1b93c0…` for each:

```
TICKS: R7.1 A seed 1300, N 76, t0 66, BURROWING at 142, frame 252
TICKS: R7.2 A seed 1300, N 76, out 47 ticks, in 22 ticks, t0' 135, BURROWING at 211, frame 574
TICKS: R7.3 B seed 2900 N 90 t0 110 BURROWING at 200; C seed 3200 N 70 t0 63 BURROWING at 133; frame 777
```

## Mutations (`diffs/`, `logs/`, `summary.txt`)

Each mutation is a change of one to three lines in `game/content/scorpion/scorpion.gd`, written into a scratch copy of `game/` (imported once) and checked with `diff` against the game's file; the copy's tests are the game's own.

```bash
godot --headless --fixed-fps 60 --path <scratch>/game res://tests/<test>.tscn > evidence/step-4b-give-up/logs/<mutation>_<test>_60fps.log 2>&1
```

| Mutation | The fault | Brief | Test | Fails on |
|---|---|---|---|---|
| `m12_one_radius` | gives up on the 250 px wake radius instead of 450 | R6, F2 | `r06_hysteresis` | R6.1: BURROWING on tick 60, with Rudy 373.3 px away |
| `m13_timer_paused` | the out-of-range count pauses when Rudy comes back, instead of going back to zero | R7, F7 | `r07_give_up` | R7.2: BURROWING at t0' + 29, not t0' + 76; also R7.3, where C's short stretch out during Rudy's jump was added on (t0 + 60, not + 70) |
| `m14_randomized` | `_rng.randomize()` in `_ready()` instead of the seed | R7, F8 | `r07_give_up` | R7.1 (t0 + 77), R7.2 (t0' + 88), R7.3 (B + 68, C + 90). The ticks are random, so another run fails on other numbers; the three-process comparison above is the check that does not depend on chance |
| `m15_no_reseed_on_reset` | `reset()` does not seed the RNG again | R10, F8 | `r10_reset` | R10.2: after the reset A gives up on its second draw, t0 + 90, not its first, + 76 |
| `m16_shared_rng` | one RandomNumberGenerator shared by every scorpion, the last seeded (D's) winning | R7, F8 | `r07_give_up` | R7.1 (t0 + 71), R7.2, R7.3 (B + 71, C + 63) |
| `m17_burrow_hurts` | a touch hurts Rudy in BURROWING too | R8, F4 | `r08_burrow` | R8.2 (hearts 3 -> 2, hurt +1, and the knockback's bounce), R8.3 (Rudy HURT) |
| `m18_burrow_keeps_chasing` | it goes on chasing while it burrows | R8 | `r08_burrow` | R8.1: buried at x 1030, where Rudy was placed, not 1000 |
| `m19_buried_at_start` | BURIED puts it back at its start x | R8 | `r08_burrow` | R8.1 (buried at 1300), R8.3 (Rudy 270 px away: no wake) |
| `m20_burrows_in_23` | BURROW_TICKS 23 | R8 | `r08_burrow` | R8.1: BURROWING on 23 ticks |

Every run exits 1, on assertions. No log has a SCRIPT ERROR.

## What went wrong first

These were mistakes in the tests as Claude first wrote them; the scorpion was not changed for any of them.

- **R7.3 first ran right, and D surfaced under Rudy.** With Rudy placed between B and C and running right, he passed D at full speed: D woke at x 3600 and came out of the sand as he crossed it, the case my 4a check described. R7.3 passed, but on a run with a hit in it. Rudy now runs left, jumping over B while it emerges, and stops at x 2090.7, past B's and C's reach and short of A's; the test aborts if he is hit on the way.
- **R7.3's t0 was the first tick out, and a jump broke it.** On the left run the first version failed: C burrowed on t0 + 91, not + 70. The log showed why: Rudy's jump took him beyond 450 px of C in the air (the distance is from feet to feet, so it counts height) and back within it when he landed, and the scorpion rightly started its count again. t0 is now the first tick of the unbroken stretch out that ends in the burrow, and the test prints how many times Rudy came back first (C: once). The failing log is kept as `logs/first_r07_t0_from_first_tick.log`.
- **R8.1 could not see a burrow that kept chasing.** A gives up at its territory's left edge, x 1000, and Rudy was placed straight above it: a scorpion still chasing him would not have moved either. He is now placed 30 px to its right, over its box and inside its territory, so `m18` moves it to 1030 and fails R8.1.
