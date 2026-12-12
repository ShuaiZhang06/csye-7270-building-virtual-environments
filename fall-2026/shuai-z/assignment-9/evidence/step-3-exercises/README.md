# step-3-exercises — the starter, the solution and the three exercise checks

Assignment Step 3: "Build teach/solution/ as a standalone Godot project containing only what the technique needs: greybox shapes, one scene per scenario, and the technique itself. Build teach/starter/ from it by replacing the parts the learner writes with stubs that parse and run. Each exercise gets a check in both projects' tests/ folders." The contract is my exercise plan, `CHANGE-BRIEF.md` section 6.

**How it was made:** Claude Code (Claude Opus 5.5) built both projects, wrote the checks and the mutations, and ran them on 2026-12-11, in our conversation, at `e620d571` plus this uncommitted step. Godot 4.7.2, GL Compatibility, headless, macOS 15.1 on an Apple M3. `teach/TUTORIAL.md` does not exist yet, and nothing here writes it.

## The two projects

`teach/solution/` and `teach/starter/` are standalone Godot 4.7 projects. Each opens without the rest of the repository: `godot --headless --path teach/<project> --import` imports it with no error or warning line. Apart from `.godot/` (ignored), they differ in two files only (`diff -r --exclude=.godot teach/solution teach/starter`):
- `project.godot`: the name and description;
- `scorpion/scorpion.gd`: the learner's parts.

What each holds, all greybox:
- `scorpion/scorpion.gd`, `scorpion.tscn`, `scorpion_debug.gd`: the teaching copy of the game's scorpion. It keeps BURIED → EMERGING → CHASING → BURROWING, the sense → decide → act tick, the read-only `state`, `start_state`, `rng_seed`, the give-up draw and the ground ray. It drops what the exercises do not use: touching, stomping and cutting (so no DEFEATED), and the territory (R15). The debug view is the game's, on F3, without the territory bar. The numbers are the game's: 250 px, 24 ticks, 450 px, 1.0 s + 0-0.5 s, 260 px/s, 10 px.
- `stand_in/stand_in.gd`, `.tscn`: a greybox stand-in for Rudy, named `Rudy`. It moves on the game's keys with Rudy's numbers (run 560 px/s, gravity 4000/6400, jump 1500), has the two modes the scorpion cares about (`WAITING` on the title, `PLAY`), and answers `is_in_play()`. Rudy's generated art is not in `teach/`.
- `world/ground_block.gd`: a block of ground on the World layer, drawn as a rectangle.
- `scenes/`: one scene per scenario. `e1_wake.tscn` (the scorpion BURIED at x 1500, Rudy on the title until Enter), `e2_give_up.tscn` (CHASING at x 600, seed 600, Rudy 350 px to its right in play), `e3_flat.tscn` (CHASING at x 1000, Rudy 300 px away), `e3_gap.tscn` (ground to x 1000, a gap to 1200; CHASING at x 820, Rudy at 930).
- `tests/`: `exercise_check.gd` (the shared base) and the three checks, each a `.gd` and a `.tscn`. The `tests/` folders of the two projects are identical.

**One difference from the game, on purpose.** In the game, the level comes before Rudy among Main's children, so a scorpion senses where Rudy was on the previous tick. In every teaching scene Rudy comes before the scorpion, so it senses him on the same tick. E1.2's "the first tick it senses Rudy within 250 px" is then the tick the check sees him within 250 px. Each check aborts if a scene puts the scorpion first.

## The starter's stubs

Only `scorpion/scorpion.gd` changes. The stubs parse and run:
- E1: the `BURIED` and `EMERGING` branches of `_decide()` are `pass`, so the scorpion never wakes.
- E2: the `CHASING` branch is `pass`, so a chase never ends. `out_ticks` stays declared for the debug view, and the framework still draws `give_up_ticks` in `_enter()`.
- E3: `_chase()` takes every step, and `_ground_ahead()` sets the probe's ends and always reports ground.

The TODO comments name the exercise and its outcome and point to `teach/TUTORIAL.md`; they do not say how. `grep` finds none of the solution's lines in the starter (`intersect_ray`, `PhysicsRayQueryParameters2D`, the `out_ticks` update, the transitions to EMERGING, CHASING and BURROWING, the call to `_ground_ahead`).

## The checks, on both projects

```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60   # and test_e2_give_up.tscn, test_e3_ledge.tscn
GODOT_PROJECT=teach/starter  scripts/run-test.sh test_e1_emerge.tscn 60
```

Logs: `logs/solution_test_e*_60fps.log` and `logs/starter_test_e*_60fps.log`. None of the six has an error or warning line.

| Check | Solution | Starter | The starter's failing assertion |
|---|---|---|---|
| E1 `test_e1_emerge` | PASS 3/3, exit 0 | FAIL, exit 1: E1.1 PASS, E1.2 FAIL, E1.3 FAIL | E1.2: "Rudy first within 250 px on tick 96 (246.0 px); the scorpion BURIED on that tick", with my plan's message. E1.3 says it could not be measured |
| E2 `test_e2_give_up` | PASS 3/3, exit 0 | FAIL, exit 1: E2.1 PASS, E2.2 PASS, E2.3 FAIL | E2.3: "still CHASING after 118 ticks in a row beyond 450 px ...; the seed's give-up time is 88". This is the plan's "the first two pass; the third fails, still CHASING" |
| E3 `test_e3_ledge` | PASS 3/3, exit 0 | FAIL, exit 1: E3.1 PASS, E3.2 FAIL, E3.3 FAIL | E3.2: "on tick 34 its front was at x 1003.3, 3.3 px past the edge; it went on to x 1324.0", with my plan's message |

What the solution measured: E1 EMERGING on the first tick in range (tick 96, 246.0 px) for 24 ticks, then CHASING; E2 the seed 600 gives 88 ticks, BURROWING on the 88th tick in a row beyond 450 px; E3 the front stops at x 999.00, 1.00 px before the edge, facing Rudy 415 px across the gap.

**The messages.** Where my plan gives a failure message (E1.2, E2.2, E3.2), the check prints its English translation (section 6). E1.2's and E3.2's are word for word; E2.2's has the measured numbers inserted after "early": "(after 40 ticks in a row beyond 450 px; the seed gives 88)". The other hints are Claude's wording.

## Can the checks fail for the right reason? (`mutations/`)

Twelve copies of `teach/solution`, each with one fault in `scorpion/scorpion.gd` (`mutations/mNN.diff`), run with the wrapper (`GODOT_PROJECT=<the copy>`). Every one exits 1 with no error line, on the assertion named:

| | Fault | Fails | What the learner reads |
|---|---|---|---|
| m40 | E1: wakes without checking Rudy is in play | E1.1 (E1.2, E1.3 not measured) | woke on the title "with Rudy 200 px away and not in play" |
| m41 | E1: `>` instead of `>=` | E1.3 | "EMERGING on ticks 96-120 (25 ticks), then CHASING on tick 121" |
| m42 | E1: emerges one tick short (my learner challenge 1) | E1.3 | "EMERGING on ticks 96-118 (23 ticks), then CHASING on tick 119" |
| m43 | E1: wakes at 200 px | E1.2 | "BURIED on that tick; still BURIED on tick 186, 90 ticks later, with Rudy 222.7 px away" |
| m44 | E2: timer paused, not reset (challenge 3) | E2.2 | my plan's message: BURROWING "after 40 ticks in a row beyond 450 px; the seed gives 88" |
| m45 | E2: gives up at 250 px (challenge 2) | E2.1 | "BURROWING on tick 88, Rudy 337.0 px away" |
| m46 | E2: `>` instead of `>=` | E2.3 | "BURROWING ... after 89 ticks in a row"; "1 tick later" |
| m47 | E2: compares the count with `GIVE_UP_BASE` (seconds) | E2.2 | "after only 1 tick in a row beyond 450 px; the seed gives 88" |
| m48 | E3: probe under the body (challenge 4) | E3.2, E3.3 | front "3.3 px past the edge; it went on to x 1033.7" |
| m49 | E3: probe at the front before the step | E3.2, E3.3 | front "3.3 px past the edge", stops there |
| m50 | E3: ray on the Player layer | E3.1, E3.3 | "moved +0.0 px in 30 ticks"; E3.3 "never moved ... see E3.1" |
| m51 | E3: probe behind the scorpion | E3.2, E3.3 | front ended "68.33 px past the edge" |

Each of my four predicted learner challenges has a mutation (m42, m45, m44, m48), and each is caught. Per-run PASS/FAIL lines are in `summary.txt`.

## What went wrong first (`first-mutation-run/`)

The first run of the twelve also caught the checks' own output, four times. The faults were caught every time; what the learner would read was wrong or confusing:
- m40: after E1.1 failed, the check went on, stopped with "FAIL setup: Rudy never came within 250 px", and printed its RESULT line twice. Now E1.2 and E1.3 print "not measured: the scorpion woke on the title", and `finish()` runs once.
- m47: the measured text named a stage the run never reached: "back within 450 px for 0 ticks, down to inf px". Now it lists only the stages reached.
- m46, m47: "1 ticks". Now "1 tick".
- m50: E3.3's hint blamed a probe looking too far ahead, when the scorpion had never moved. Now it says so and points to E3.1.

The solution's and the starter's runs were repeated after these fixes, with the same results. One earlier message was also reworded before the mutations: E3.3 printed "-324.00 px from the edge" for a front past it; it now says "324.00 px past the edge".

## Not checked here

- The projects in the Godot editor and in a window: the scenes, the stand-in's feel, the debug view, `GroundBlock` drawing in the editor. Headless runs only.
- Whether a learner understands any of it: the tryout and the fresh-clone walkthrough.
