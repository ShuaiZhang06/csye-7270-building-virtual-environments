# step-7-cost — what the scorpion's state machine costs per frame

Step 7 measures the CPU price of the technique, as the assignment asks: "Use the Assignment 6 cost-script method: an empty-scene baseline, 60 warm-up frames, then 300 timed frames, three repeats in three fresh processes, all at --fixed-fps 60. Instance the most agents your design allows, and switch the debug visualization off while you time." The brief's budget (section 4.5) is at most **0.05 ms of CPU per scorpion per frame, at 8 scorpions all CHASING**.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the arena, the script and the mutations and ran them on 2026-12-11, in our conversation, at `5754d322` plus the uncommitted step 7. Godot 4.7.2, GL Compatibility, headless (dummy renderer), macOS 15.1 on an Apple M3.

## The script and the arena

- `game/tests/cost_scorpions.gd`: a `--script` `SceneTree`, built on `cost_effects.gd` from Assignment 6. It names no game class, because a `--script` run compiles before the `Sfx` autoload exists, and it reads the scorpion's and Rudy's enums from their loaded scripts.
- `game/tests/cost_scorpions_arena.tscn`: three blocks of ground (x 0-900, 1000-1400, 1500-2400) with pits between them, Rudy idle in play at x 1200, and 8 scorpions, 4 on each outer block, at x 760-850 and 1550-1640. Each starts CHASING (`start_state = 2`, set in the scene file) within 450 px of Rudy, chases him to its pit's edge and waits there. On every tick each one senses (a distance and a shape query for touching Rudy), decides, and casts its ground ray for the step it cannot take, which is all the work a scorpion ever does in one tick. Their debug views are off, as the scorpion's scene has them.
- Three cases, rebuilt in each of 5 rounds per process: **empty** (an empty `Node2D`), **arena_0** (the arena with its scorpions removed before it enters the tree), **arena_8** (the arena as it is). Each gets 60 warm-up frames, then 300 timed whole frames. The cost per scorpion is (arena_8 − arena_0) / 8. The script also gives an upper bound: the highest arena_8 round mean minus the lowest arena_0 round mean, over 8.
- **The worst case must hold.** On arena_8's timed frames it counts scorpion-frames in CHASING and scorpion-frames that cast the ray. If any falls short of 12,000 (8 scorpions × 300 frames × 5 rounds), or Rudy left play, or a view was on, it prints `FAIL worst case not held` and exits 1.
- It prints `PASS budget` and exits 0 if the upper bound is at most 0.05 ms; otherwise `FAIL budget` and exits 1.

## Three fresh processes (`processes/`)

```bash
scripts/run-test.sh cost_scorpions.gd 60 300   # three times; logs/game_cost_scorpions_60fps.log copied to process_1.log ... process_3.log
```

| Process | Empty (ms/frame) | arena_0 | arena_8 | Per scorpion, mean | Upper bound | Result |
|---|---|---|---|---|---|---|
| 1 | 0.0036 | 0.0423 | 0.0771 | 0.0044 | 0.0047 | PASS |
| 2 | 0.0034 | 0.0443 | 0.0779 | 0.0042 | 0.0046 | PASS |
| 3 | 0.0035 | 0.0437 | 0.0775 | 0.0042 | 0.0047 | PASS |

In every process the arena_0 − empty and arena_8 − arena_0 round-mean ranges are apart, so the script tells the cases apart. Each arena_8 run shows "CHASING on 12000 of 12000 scorpion-frames; ground ray cast on 12000 of 12000" and "Rudy in play with 3 hearts on 1500 of 1500 frames". For comparison, Assignment 6's empty scene measured 0.0038 ms on the same machine (`../assignment-6/logs/cost_effects_60fps.log`).

**Against the budget.** About 0.0043 ms per scorpion per frame, at most 0.0047: under a tenth of the 0.05 ms budget. All 8 together cost about 0.034 ms, 0.2 % of a 16.67 ms frame at 60 fps.

## Can it fail? (`diffs/`, `logs/`, `summary.txt`)

Each is run in a scratch copy of `game/` (imported once), changes checked with `diff`:

| Mutation | Change | Result |
|---|---|---|
| `m30_arena_scorpions_buried` | the arena's 8 scorpions without `start_state = 2`, so they stay BURIED | exit 1: "CHASING on 0 of 12000 scorpion-frames", `FAIL worst case not held` (the per-scorpion figure, 0.0020 ms, is not reported as a pass) |
| `m31_costly_decision` | `_decide()` also runs a 3000-step loop | exit 0: 0.0424 ms per scorpion, at most 0.0430, under the budget. The script sees the added work, about +0.038 ms |
| `m32_costlier_decision` | the same loop, 5000 steps | exit 1: `FAIL budget: at most 0.0688 ms per scorpion per frame > 0.05 ms` |

m31 and m32 also show that the measurement follows the added work: 3000 and 5000 loop steps add about 0.038 and 0.064 ms per scorpion, close to proportional.

## What this does not measure

- Drawing: headless Godot uses a dummy renderer, and the debug view is off. What the view costs to draw in a window is not measured.
- Another machine: these numbers are for an Apple M3. A slower CPU costs more; the budget leaves about a tenfold margin.
- More than 8 scorpions: the design allows 8 in one level (brief 4.5), and the arena has 8.

**What went wrong first.** The first run of the script stopped on a parse error, "Cannot infer the type of "worst" variable because the value doesn't have a set type": `Array.max()` returns a Variant, so `:=` cannot infer a type. `var worst: float = …` fixed it. That run's log was overwritten by the next and is not kept.
