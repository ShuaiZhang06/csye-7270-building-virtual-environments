# TEST-REPORT — Assignment 9: the sand scorpion's state machine, and teaching it

The text's "Use It": "Open the game in the Godot editor and run it. Record actual results in TEST-REPORT.md, with the source revision, Godot version and renderer."

**Who wrote what.** Claude Code (Claude Opus 5.5) runs the headless tests and drafts this report from their logs. The human checks are mine. Each is recorded only after I have done it, in my own words, with Claude's translation beside them, marked as a translation. A row that says "not done yet" has not been done.

## The run

- **Godot:** 4.7.2.stable.official.ed1daf0bf.
- **Renderer:** GL Compatibility (`game/project.godot:16`, `:95-96`).
- **OS and machine:** macOS 15.1 (24B83), Apple M3.
- **Source revision:** given with each table below.

## Baseline

Every earlier test, run through `scripts/run-test.sh` in the mode `CLAUDE.md` gives it. Claude ran them on 2026-12-07, before any change to the game.

- **Source revision:** `game/` as committed in `d0b12ee0`, which is `assignment-7/game` at `a8` (`7104c57d`). The wrapper is the one committed with these logs, which already has the assignment's `GODOT_PROJECT`, so the logs are named `logs/game_<test>_<mode>.log`.
- Every run exited 0.
- No log contains any of the wrapper's error lines (`SCRIPT ERROR`, `SHADER ERROR`, `Parse Error`, resource-load lines).
- Every count equals Assignment 7's (`CLAUDE.md`, "Tests").

| Test | Mode | Before the change | After the change |
|---|---|---|---|
| `test_rudy_clips.tscn` | 60 | 51 PASS (`logs/game_test_rudy_clips_60fps.log:56`) | not run yet |
| `test_rudy_states.tscn` | 60 | 99 PASS (`logs/game_test_rudy_states_60fps.log:7125`) | not run yet |
| `test_rudy_edges.tscn` | 60 | 108 PASS (`logs/game_test_rudy_edges_60fps.log:6679`) | not run yet |
| `test_rudy_edges.tscn` | 30 | 66 PASS (`logs/game_test_rudy_edges_30fps.log:734`) | not run yet |
| `test_rudy_pin.tscn` | 60 | 20 PASS (`logs/game_test_rudy_pin_60fps.log:980`) | not run yet |
| `checks.tscn` | 60 | 141 PASS, 0 FAIL (`logs/game_checks_60fps.log`) | not run yet |
| `invulnerable_tint_checks.tscn` | 30, 60, 144 | 15 PASS each | not run yet |
| `test_slash_sparks_config.gd` | 60 | 108 checks, then a summary PASS | not run yet |
| `test_slash_sparks_state.tscn` | 60 | 14 PASS | not run yet |
| `test_run_dust_config.gd` | 60 and realtime | 61 checks, then a summary PASS, in each mode | not run yet |
| `test_run_dust_state.tscn` | 60 | 14 PASS | not run yet |

**Rerun at step 0** (2026-12-10, at `1b5f1faf`; `game/` unchanged since `d0b12ee0`). Claude reran all 14 runs before any game change, as step 0 of the accepted plan (`sessions/plan-2-review.md`). Every run exited 0 with the counts above, and the logs were overwritten. Two differ from the first run only in lines that are not counts: the random camera-shake offset on a `PASS` line (`logs/game_checks_60fps.log:59`) and the ObjectDB leak warnings in `checks` and `states` (`evidence/step-0-probe/README.md`).

**What went wrong first.** Claude's first attempt at this run exited 2 on all 14 runs within 0 seconds, so no test ran. The cause: the loop was written for bash but ran in zsh, which does not split `"test_rudy_clips.tscn 60"` into two words, so the wrapper got one argument and printed its usage line. The exit codes showed it. Claude reran the loop under `bash`, and those are the runs above.

## Pins before the change (step 1)

The assignment: if the technique changes behaviour the game already has, "pin that behaviour first … and keep the change and the re-pin apart". The scorpion is new, but the change touches the input map and Level 1's end card, and no earlier test pinned either (`sessions/session-2-answer.md`, 1.2). Claude wrote two pins on 2026-12-10, at `8201ad96`; `game/` was otherwise unchanged.

| Test | Mode | Result on the unchanged game | On a copy changed as step 2b will change it |
|---|---|---|---|
| `test_input_map_pin.gd` | 60 | P1-P4 PASS, exit 0 (`logs/game_test_input_map_pin_60fps.log`) | P2, P3, P4 FAIL, P1 PASS, exit 1 (`evidence/step-1-pin-mutations/`) |
| `test_level_flow_pin.tscn` | 60 | L1-L5 PASS, exit 0, 390 frames (`logs/game_test_level_flow_pin_60fps.log`) | L1, L2 FAIL, L4, L5 PASS, L3 not reached, exit 1 (`evidence/step-1-pin-mutations/`) |

The 14 baseline runs were rerun with the pins in place: every run exited 0 at its count. One count-like line moved: `checks.tscn`'s check that every `res://` path exists now counts 103 paths instead of 102, because the new pin scene names its script (`logs/game_checks_60fps.log`); it still passes.

## Technique behaviour

Each observable rule's test, in the mode it ran in (`CHANGE-BRIEF.md` 4.2, 4.4; R15 in Revision 3). The rows fill in step by step: the scorpion exists from step 4a; R6, R7, R8, R10 came in 4b; the cut came in step 5 (R4.7, R8.4, R9.3); R12 in step 6.

| Rule | Test | Step | Mode | Result | Can it fail? |
|---|---|---|---|---|---|
| R1 buried: harmless, untouchable, its ripple shows | `test_scorpion_r01_buried.tscn` | 4a | 60 | R1.1-R1.3 PASS, exit 0, 125 frames (`logs/game_test_scorpion_r01_buried_60fps.log`). Fixture: the title over the stretch; it prints that a stomp or cut on a buried scorpion cannot happen in play | Yes: waking for a Rudy not in play fails R1.1-R1.3 (`evidence/step-4a-mutations/`, m1) |
| R2 wake: EMERGING on the first tick Rudy, in play, is within 250 px | `test_scorpion_r02_wake.tscn` | 4a | 60 | R2.1-R2.3 PASS: Rudy 258.0 px at tick 82, 248.7 px at tick 83; A BURIED at 83, EMERGING at 84 | Yes: deciding before sensing fails R2.2 (m2) |
| R3 emerge: 24 ticks, harmless and untouchable, then CHASING | `test_scorpion_r03_emerge.tscn` | 4a | 60 | R3.1-R3.4 PASS: 24 EMERGING ticks; Rudy's feet in its box on 7 of them, no hit, no stomp, no bounce; hit on the first CHASING tick | Yes: 23 ticks fails R3.1 (m3); a hit while emerging fails R3.2, R3.3 (m4) |
| R4 chase: 260 px/s toward Rudy, facing him; a touch costs a heart or the gear; a stomp defeats it and bounces him; one live sword cut defeats it | `test_scorpion_r04_chase.tscn` | 4a; R4.2 in a part of its own since R15; R4.7 in 5 | 60 | R4.1-R4.7 PASS, exit 0, 808 frames (`logs/game_test_scorpion_r04_chase_60fps.log`): steps of 4.333 px on 20 of 20 ticks; heart 3 -> 2; R4.6: the knockback hop (soles up to y 816.6, A's top 804.0) is no stomp; R4.2: Rudy running away gains on 20 of 20 (A at x 1152.7, inside its territory); stomp +1 and velocity.y -533.3; gear lost, hearts 3; R4.7: J with B 99.0 px away, B DEFEATED 3 ticks after the press, slash +1, stomp +0, hurt +0, sword kept. Fixture: Rudy placed left of the sword | Yes: SPEED 600 fails R4.1 and R4.2 (m5); the goblin's 14 px stomp margin fails R4.6 (m7); both rerun on the territory scorpion (`evidence/r15-territory/`); no `elif` in Rudy's swing, or no `CutShape`, fails R4.7 (m21, m22, `evidence/step-5-sword/`) |
| R5 ledge (S2): its front never passes the edge; it stops within 10 px and waits facing Rudy | `test_scorpion_r05_ledge.tscn` | 4a | 60 | R5.1, R5.2 PASS: furthest front x 4098.33 (edge 4100), y always 840; stopped 1.67 px from the edge, still and facing Rudy on 60 of 60 ticks. Fixture: Rudy placed 150 px right of D | Yes: no ground probe fails R5.1 (front to x 4510) and R5.2 (m6) |
| R6 hysteresis: between 250 and 450 px a chase goes on; the same distance does not wake a buried one | `test_scorpion_r06_hysteresis.tscn` | 4b | 60 | R6.1, R6.2 PASS, exit 0, 395 frames (`logs/game_test_scorpion_r06_hysteresis_60fps.log`): A CHASING on 120 of 120 ticks with Rudy kept 322.0 to 378.3 px away by input (A at its territory's edge, x 1000, from tick 30); a buried A with Rudy placed 350 px away (fixture) BURIED on 120 of 120 | Yes: giving up on the 250 px radius fails R6.1, BURROWING on tick 60 (m12) |
| R7 give up: BURROWING once Rudy has stayed beyond 450 px for 1.0 s + 0-0.5 s from its own seeded RNG; coming back resets the timer | `test_scorpion_r07_give_up.tscn` | 4b | 60, three fresh processes | R7.1-R7.3 PASS, exit 0, 777 frames: A (seed 1300, N 76) burrows on t0 + 76; out 47 ticks, back 22, out again: t0' + 76; B (seed 2900, N 90) on its t0 + 90 and C (seed 3200, N 70) on its t0 + 70, 67 ticks apart. The three processes' `TICKS:` lines are identical (`evidence/step-4b-give-up/r07-three-processes/`). Fixture: Rudy placed between B and C | Yes: the timer paused instead of reset fails R7.2 and R7.3 (m13); randomize() fails R7.1-R7.3 (m14); one RNG for all fails R7.1-R7.3 (m16) |
| R8 burrow: 24 ticks, harmless and untouchable, then BURIED where it is; R2 applies again | `test_scorpion_r08_burrow.tscn` | 4b; R8.4 in 5 | 60 | R8.1-R8.4 PASS, exit 0, 518 frames: BURROWING on 24 ticks at x 1000.00, then BURIED at 1000.00; Rudy placed 150 px above it and 30 px right (fixture) has his feet in its box on 12 ticks: hearts 3, hurt +0, stomp +0, no bounce; EMERGING on the next tick; R8.4: a swing at a burrowing B 90 px away (fixture, on its first BURROWING tick): BURROWING on 24 ticks, then BURIED, no squash, slash +1, hurt +0 | Yes: hurting while burrowing fails R8.2 (m17); chasing while burrowing fails R8.1, buried at 1030 (m18); buried back at the start fails R8.1, R8.3 (m19); 23 ticks fails R8.1 (m20); a cut acted on in any state fails R8.4, DEFEATED after 4 BURROWING ticks (m23). R8.4 passes when no cut lands at all (m21, m22): R4.7 tells those apart |
| R9 defeated: squashed 24 ticks, then hidden; one stomp sound; later hits ignored, a stomp or a cut | `test_scorpion_r09_defeated.tscn` | 4a; R9.3 in 5 | 60 | R9.1-R9.3 PASS, exit 0, 412 frames (`logs/game_test_scorpion_r09_defeated_60fps.log`): squashed on 24 ticks, hidden from tick 24, stomp +1; a second fall (fixture, 200 px above) does nothing; R9.3: B cut, then a second swing on its 16th squash tick: still squashed on 24 ticks, hidden from tick 24, slash +2 | Yes: re-entering DEFEATED on a stomp fails R9.1 (m8); re-entering it on a cut fails R9.3, not hidden within 40 ticks (m24); with no cut landing, R9.3 stops at its setup line (m21, m22) |
| R10 reset: after a death every scorpion is at its start, BURIED, visible, its RNG reseeded | `test_scorpion_r10_reset.tscn` | 4b | 60 | R10.1, R10.2 PASS, exit 0, 652 frames: after A chased Rudy to x 1000 and hit him 3 times, A-D BURIED at 1300, 2900, 3200, 3850; A's next chase burrows on t0 + 76, its first draw, not + 90, its second | Yes: no reseed in reset() fails R10.2, t0 + 90 (m15) |
| R11 pause: nothing advances while paused | `test_scorpion_r11_pause.tscn` | 4a | 60 | R11.1-R11.3 PASS: 60 paused ticks frozen while EMERGING; 24 unpaused EMERGING ticks (11 before, 13 after); 60 frozen while CHASING, then a step of 4.333 px | Yes: ticking while paused fails all three (m9); 23 ticks fails R11.2 (m3) |
| R12 debug view: F3 shows or hides every scorpion's view; off at start; turning it on changes no decision | `test_scorpion_r12_debug.tscn` | 6 | 60 | R12.1-R12.3 PASS, exit 0, 1822 frames (`logs/game_test_scorpion_r12_debug_60fps.log`): views shown 0, 4, 0 by F3 in play and 4, 0 while paused; a 900-tick scripted run with the view off and on, the same on every tick (SHA-1 `a0d5c72c…` both); every label names its state on 3600 of 3600 scorpion-ticks. Fixture: Rudy placed between D and the gap. And with every view on, the fourteen other rule tests pass with the same measured lines (`evidence/step-6-debug-view/view-on/`) | Yes: a view that resets the give-up count fails R12.2 at tick 286 (m25); starting on (m26), marking F3 handled (m27) and stopping while paused (m28) fail R12.1; a label from the start state fails R12.3 (m29) (`evidence/step-6-debug-view/`) |
| R13 go_on: on Level 1's card only, on a fresh press; Enter unchanged | `test_scorpion_r13_go_on.tscn` | 2b; R13.9 in 4a | 60 | R13.1-R13.9 PASS, exit 0, 969 frames (`logs/game_test_scorpion_r13_go_on_60fps.log`); R13.9: A, B, C, D BURIED at 1300, 2900, 3200, 3850 | Yes: go_on read while held fails R13.5; go_on on every card fails R13.7; each exit 1 (`evidence/step-2b-mutations/`) |
| R14 the stretch's level flow (falls, waystone, circle, replay; a defeat by a scorpion) | `test_scorpion_r14_flow.tscn` | 2a, at `032df244` + 2a; R14.6 in 4a | 60 | R14.1-R14.6 PASS, exit 0, 839 frames (`logs/game_test_scorpion_r14_flow_60fps.log`); R14.6: defeated after 3 hits by A (which had chased to x 965 in 4a, and to its territory's edge, x 1000, since R15), Rudy back at the start with 3 hearts, all four scorpions BURIED at their places | Yes: with Main ignoring `level_path` (a scratch copy), R14.1 FAILs with the level it found, and the test stops there, exit 1 (`evidence/step-2a-mutation/`) |
| R15 territory: never beyond its start x ± 300; at the edge it waits, CHASING, facing Rudy; each scorpion's own | `test_scorpion_r15_territory.tscn` | R15, after the 4a playtest | 60 | R15.1-R15.3 PASS, exit 0, 396 frames (`logs/game_test_scorpion_r15_territory_60fps.log`): A's lowest x 1000.00 with Rudy at 650.0; A waits at 1000 for 60 of 60 ticks, CHASING, facing him, 350.0 px away; B stops at 3200.00 and C at 3500.00, 300.0 px apart, 60 of 60 ticks, Rudy at 3574.7, D still BURIED. Fixture: Rudy placed between B and C | Yes: no territory fails R15.1-R15.3 (m10); the edge checked before the step fails R15.1-R15.3 (m11); each exit 1 (`evidence/r15-territory/`) |

**What went wrong first (2a).** The first mutated run of R14 failed R14.1 and R14.2 as it should, then hit `SCRIPT ERROR: Invalid access to property or key 'spawn_point' on a base object of type 'Nil'`: the test looked up `Dunes/Waystone` by name, which Level 1 does not have, and the error stopped the test's coroutine, so it never quit and ran into the 120 s timeout. Claude changed the test to stop with a setup FAIL once R14.1 shows the stretch is not running, and to find the waystone through the level Main runs. The rerun on the mutated copy exits 1 after two frames; on the real game R14 still passes.

After step 2a, both pins and the 14 baseline runs were rerun: every run exited 0 at its count (pins 4 and 5). `checks.tscn`'s `res://` path check now counts 106 paths (the stretch and the R14 test add three); it passes.

**Human check for 2a:** none yet. The stretch cannot be reached in play until step 2b adds `go_on`.

**Step 2b** (`go_on`, the end card's line, `toggle_ai_debug` and `go_on` in the input map). After it, every test was rerun:
- the pins fail exactly as the plan expects: `test_input_map_pin.gd` P2, P3, P4 FAIL, P1 PASS; `test_level_flow_pin.tscn` L1, L2 FAIL, L4, L5 PASS (L3 is not reached once L2 has replaced the scene). Step 3 re-pins those five, and only those;
- R13 8 PASS, R14 5 PASS;
- the 14 baseline runs exit 0 at their counts.

**What went wrong first (2b).**
- R13's first run failed R13.6 and R13.8: Rudy stood at x 306.2, not at the stretch's start, 300. The test's tap held → for 3 frames, the stretch loaded after the first, and → (also `move_right`) was still down for two ticks in it. The game was right; the test's input was not. The test now releases the key on the frame the stretch loads (`press_once`, from probe fact 6), and checks the start to within 1 px as before. A player who keeps → down will run off from the start, which is harmless.
- R13 crashed on both mutations instead of failing (`evidence/step-2b-mutations/README.md`). Fixed as described there.

**Human check for 2b (HUMAN CHECK).** Done by me on 2026-12-10, about 18:28-18:32, in a window (`godot --path game`, three runs; the console printed no error lines, only macOS input-method notices), on step 2b's working tree on top of `e007b36e`, before its commit. Claude asked me to look at four things: whether the line "Press → to go on to the dunes" reads (the default font, Open Sans SemiBold, has no → glyph, so in a window Godot must take it from a system font), whether → and D go on, whether Enter still replays, and whether D in play does nothing to the level.

My words (2026-12-10):
> 我试玩过了，你让我看的这几点，我都看了，没有发现问题。只不过有一点，就是正常来说，按 Enter 键应该是进入下一关吧。就我认为，一般游戏按 Enter 都是进入下一关，而不是重新玩当前关卡。当然，这个可以放到 Final Project 里面再改。

*Claude's translation:* "I played it. I looked at each of the points you asked me to check and found no problems. There's just one thing: normally, pressing Enter should take you to the next level, shouldn't it? In my view, in most games Enter goes on to the next level rather than replaying the current one. Of course, this can be changed later in the Final Project."

**Enter: left for the Final Project, as I said.** Nothing changes in this assignment. *Claude's note:* Enter replaying Level 1 is pinned by an earlier test (`checks.gd:425`) and by L3, the assignment keeps earlier tests unchanged, and the brief kept Enter as it was (R13). Making Enter go on to the next level changes `checks.gd:425`, L3 and R13.4 on purpose, so in the Final Project it needs its own pin, change and re-pin.

**Step 3, the re-pin** (2026-12-10, at `28495071` plus the re-pin). Only the five checks 2b made fail were changed: P2, P3 and P4 now expect `toggle_ai_debug` on F3 and `go_on` on D and →; L1 expects the card's three lines; L2 now asserts that D on Level 1's card goes on to the stretch, and runs after L3 on a second card. P1, L3, L4 and L5 keep their assertions (`evidence/step-3-repin/repin.diff`). After it, every test was rerun at 60 fps (edges also at 30, tint at 30, 60 and 144, dust also realtime):
- `test_input_map_pin.gd` 4 PASS and `test_level_flow_pin.tscn` 5 PASS, exit 0;
- R13 8 PASS, R14 5 PASS;
- the 14 baseline runs exit 0 at their counts. Only lines outside the counts differ from 2b's logs: the camera-shake offset in `checks` (random, and any value passes) and the leak lines printed at exit.

The re-pinned pins were also run on the game as it was before 2b (`e007b36e`): they fail on exactly P2, P3, P4, L1 and L2, and P1, L3, L4 and L5 pass, so the new expectations still test the 2b change (`evidence/step-3-repin/README.md`). Nothing went wrong first in this step.

**Human check for step 3:** none needed. It changes only two tests.

**Step 4a, the machine, part 1** (2026-12-10, at `4a6b0770` plus 4a). New: `game/content/scorpion/scorpion.gd` and `scorpion.tscn` (greybox), scorpions A-D placed in `dunes.tscn` as the brief's layout says, seven rule tests (`test_scorpion_r01_buried` to `r11_pause`), R13.9 and R14.6, and helpers in `scorpion_rule_test.gd`. Every transition is in `_decide()`; CHASING does not give up yet (4b). After it, every test was rerun:
- the seven rule tests, R13 (9) and R14 (6) PASS, exit 0;
- both pins PASS (4, 5);
- the 14 baseline runs exit 0 at their counts. `checks`' res:// path check now counts 116 paths (the new files) and passes.

Every 4a rule test also fails on a scorpion broken on purpose (nine mutations, each exit 1 on an assertion, `evidence/step-4a-mutations/README.md`).

**What went wrong first (4a).**
- **A knockback could stomp the scorpion (a game fault, found by R14.6).** R14.6's first run never got its defeat: after the first hit, scorpion A was DEFEATED by a stomp. A trace in a scratch copy showed why. The hit's knockback lifts Rudy 23 px, so his soles reach y 816.6, 12.6 px below A's top (804); A follows him, and as he comes down inside its box, the goblin's stomp test (soles at most 14 px below the top before his last move) called it a stomp. On the 118 px goblin a 14 px margin is small; on the 36 px scorpion it let every hit give Rudy a free kill. Claude set the scorpion's `STOMP_MARGIN` to 4 px (the goblin is unchanged) and added R4.6, which watches the hop land and fails with 14 px (`m7`). R14.6 then passed.
- **Tests that read their expected values from the code (Claude's mistake, found by a mutation).** In the first mutation round, `m3` (EMERGE_TICKS 23) passed R3 and R11, because those tests compared with `Scorpion.EMERGE_TICKS`; R2, R4, R9 and R11 read `SENSE_RADIUS`, `SPEED` and `SQUASH_TICKS` the same way. The tests now hold the brief's numbers themselves, and the box's size comes from the scene. Details in `evidence/step-4a-mutations/README.md`.
- R5 reported a scorpion that never stopped as a "setup" line, not as its assertion. It now fails R5.1 and R5.2 with how far the front went.

**Differences from the plan, for my decision.**
- The plan had no touch query outside CHASING (`sessions/session-2-answer.md` 2.1). Here the scorpion senses the touch on every tick, and only CHASING acts on it (`_decide()` for a stomp, `_act()` for a hit). This keeps every transition, the stomp's included, in `_decide()`. R1, R3, R9 and the mutations `m4` and `m8` check the guard.
- The brief's shape (4.1) has `_enter()` set `monitorable`. The scorpion leaves it alone: probe fact 3 showed that an area query finds an area whether or not it is monitorable, and no node in the game detects enemies by overlap.
- BURROWING is in the machine (its timer and its way back to BURIED), but nothing reaches it until 4b adds giving up. `defeat(&"slash")` records a cut, which counts at its next decision if it is still CHASING; nothing calls it until step 5.

**Human check for 4a (HUMAN CHECK).** Done by me on 2026-12-11, about 15:19, in a window (`godot --path game`, then → on Level 1's card). The terminal shows only the macOS input-method lines, no errors. What I wrote afterwards, word for word:

> 试玩过了，沙面波纹能让人看出"下面埋着东西"，现身来得及当作预警；
> 追击公平、能逃掉，但是我认为角色也能用剑攻击沙蝎，而不是只能通过踩来攻击沙蝎，你觉得呢？
> 沙蝎的确都停在坑边了，但是几只沙蝎都重叠在一起了，之后我再跳回去后，这几只沙蝎就一直重叠在一起行动，我觉得这不合理，我认为需要限制每只沙蝎能行动的范围，就是以他的初始位置为原点，在距离原点一定范围内，那只沙蝎会追着主角，超出范围他就掉头了，你觉得呢？
> 灰盒图形在沙漠段里看起来还行，能看出是在沙漠，能识别出不同对象。

*Claude's translation:* "I played it. The ripple in the sand shows that something is buried there, and the emerge comes in time to work as a warning. The chase is fair and I can escape it, but I think Rudy should also be able to attack a scorpion with the sword, not only by stomping on it; what do you think? The scorpions did all stop at the gap's edge, but several of them overlapped, and after I jumped back they kept moving together, overlapped. I don't think that is reasonable. I think each scorpion's range should be limited: with its starting position as the origin, within a certain distance of it the scorpion chases Rudy, and beyond that it turns back. What do you think? The greybox shapes look fine in the stretch: you can tell it is a desert and tell the objects apart."

| Point | Result |
|---|---|
| The ripple reads as "something is buried here"; the emerge is a tell in time (R1, R3) | Yes |
| The chase is fair and escapable (R4) | Yes |
| The sword | It passes through a scorpion in 4a: only a goblin is cut (`rudy.gd:253`). The cut is R4's and step 5's (`sessions/plan-2-review.md`) |
| D at the gap's edge (R5) | Every scorpion stopped there, but **B, C and D stacked into one at the edge and then moved together, overlapped**. An observation, not a rule failure: no rule keeps scorpions apart. It leads to a revision (below) |
| The greybox | Fine: the desert and each object can be told apart |

*Claude's note on the stacking.* B, C and D each woke as Rudy ran past and chased him at the same 260 px/s. All three stop where their front reaches the edge (R5), so they end at the same x. From there they share an x and a speed, so they move as one. The give-up of 4b would not separate them: each would burrow where it is (R8), all at the same spot, and wake together again.

**R15, the territory: the observation-driven revision** (2026-12-11, at `847bf5c8` plus R15). The inspect-and-revise cycle the assignment asks for, driven by my 4a playtest:
1. *Observation.* B, C and D stacked at the gap's edge and moved as one (above).
2. *Decision.* I proposed limiting each scorpion's range around its start. Claude proposed stopping at the territory's edge, as at a ledge, rather than turning home, which needs a sixth state; I accepted it with 300 px ("按你的建议做"). Written up as `CHANGE-BRIEF.md` Revision 3, rule R15.
3. *Change.* `scorpion.gd`: `TERRITORY := 300.0`, and `_chase()` clamps the step's target to start x ± 300 before the ground probe. Nothing else in the scorpion changed.
4. *Checks.* A new test, `test_scorpion_r15_territory.tscn` (R15.1-R15.3 PASS). R4's part 1 could no longer reach R4.3: Rudy ran left before he stopped, and A, held at x 1000, never caught him (the committed R4 fails R4.3 and R4.6 on the territory scorpion). R4.2 now runs in a part of its own; no assertion changed. Every test was rerun: the ten rule tests (R1-R5, R9, R11, R13, R14, R15) PASS, both pins PASS (4, 5), the 14 baseline runs exit 0 at their counts; `checks`' res:// path check counts 117 paths and passes.
5. *Can it fail?* With no territory (m10) and with the edge checked before the step (brief F11, m11), R15 fails all three assertions, exit 1; R4 and R5 pass on m10, so R15 is the test that guards the territory. `m5` and `m7` from 4a still fail the reworked R4 and R14 (`evidence/r15-territory/README.md`).

**What went wrong first (R15).**
- Claude also rewrote R14.6 before running anything, expecting the territory to stop A from defeating Rudy. The committed R14.6 passes on the territory scorpion (A hits him three times from x 1000), so the rewrite was reverted and R14.6 is unchanged.
- The first rerun of `m5` and `m7` applied their diffs with the wrong `patch -p` level, skipped the hunks, and ran unmutated copies that "passed". Claude saw the "patch failed" lines, deleted those logs and reran with the changes checked by `diff`.
- F11 predicted a scorpion would creep past its edge by a step on every tick; m11 shows one step past it, then a stop. R15.1 catches it either way.

**Human check for R15 (HUMAN CHECK).** Done by me on 2026-12-11, about 15:47, in a window (`godot --path game` at `8dd6508a`, then → on Level 1's card). The terminal shows only the macOS input-method lines (one of them "error messaging the mach port for IMKCFRunLoopWakeUpReliable", from the input method, not the game), no Godot errors. I replayed my 4a case: past B, C and D to the gap, over it and back. What I wrote afterwards, word for word:

> 玩过了，没问题，开始4b

*Claude's translation:* "I played it, no problems. Start 4b."

*Claude's reading:* my 4a case, replayed, showed no problem; the stacking I reported for 4a did not come back. The exact stopping points (D at the edge, B at 3200, C at 3500) are R15's headless measurement, not something judged by eye.

**Step 4b, the machine, part 2** (2026-12-11, at `8dd6508a` plus 4b). `scorpion.gd` gains the end of a chase: `LOSE_RADIUS` 450; on each entry to CHASING it draws `give_up_ticks = ceil((1.0 + randf_range(0, 0.5)) * 60)` from its own `RandomNumberGenerator`, seeded from an exported `rng_seed` in `_ready()` and in `reset()`; in CHASING, `_decide()` counts `out_ticks` while Rudy is beyond 450 px, sets it back to zero when he is within, and enters BURROWING when it reaches `give_up_ticks`. BURROWING was already in the machine. `dunes.tscn` gives each scorpion its start x as its seed (1300, 2900, 3200, 3850; first draws 76, 90, 70, 71). Four new rule tests: R6, R7, R8, R10; the base gained the brief's numbers for them and `expected_give_up(seed, k)`, which works the draw out from the seed itself. After it, every test was rerun:
- the fourteen rule tests (R1-R11, R13-R15) PASS, exit 0; the ten from before keep their results;
- both pins PASS (4, 5); the 14 baseline runs exit 0 at their counts; `checks`' res:// path check counts 121 paths and passes;
- R7 three times, in three processes: identical `TICKS:` lines;
- nine mutations, each failing its rule's test on assertions, exit 1 (`evidence/step-4b-give-up/README.md`).

**What went wrong first (4b).** All three were the tests', not the scorpion's (details in `evidence/step-4b-give-up/README.md`):
- R7.3 first sent Rudy right past D, which surfaced under him and hit him; the assertion still passed. He now escapes left, over B while it emerges, and the test aborts if he is hit.
- R7.3 then failed (C on t0 + 91, not + 70): mid-jump Rudy was beyond 450 px of C and back within it on landing, and C rightly started its count again. The test's t0 is now the first tick of the unbroken stretch out.
- R8.1 placed Rudy straight above a scorpion stopped at its territory's edge, where one that kept chasing would not have moved either. He is placed 30 px inside now, and the "keeps chasing" mutation fails.

**Differences from the plan, for my decision.**
- R6.1: the plan parked Rudy across the gap from D. Here A chases, and Rudy keeps it 322 to 378 px away by running and stopping, which needs no jump. A reaches its territory's edge 30 ticks into the 120, so most of the window is a scorpion waiting, not moving.
- R7's second part runs on a fresh stretch, not "after a reset": the reseed after a death is R10's own check.
- The seeds are the scorpions' start x, proposed by Claude: B's and C's first draws are 20 ticks apart (the plan asked for at least 2), and A's first two differ (76, 90), which R10.2 needs.
- `give_up_ticks` and `out_ticks` are public variables for the debug view (step 6); no test reads them.

**Human check for 4b (HUMAN CHECK).** Done by me on 2026-12-11, about 16:02, in a window (`godot --path game` at `8dd6508a` plus the uncommitted 4b work, then → on Level 1's card). The terminal shows only the macOS input-method lines, no Godot errors. The two points Claude asked me to look at: does a scorpion's giving up look right (it burrows where it is, and its ripple shows it there), and does the give-up time, 1 to 1.5 s, feel fair when Rudy runs away? What I wrote afterwards, word for word:

> 试玩过了，你让我看的两点看过了，没问题。

*Claude's translation:* "I played it. I looked at the two points you asked me to, and there is no problem."

| Point | Result |
|---|---|
| A scorpion that gives up burrows where it is, and its ripple shows it there (R8) | Yes |
| The give-up time, 1 to 1.5 s beyond 450 px, feels fair when Rudy runs away (R7) | Yes |

**Step 5, the sword** (2026-12-11, at `265438bb` plus step 5). Two changes and three new assertions (`evidence/step-5-sword/README.md`):
- `rudy.gd`, `_swing()`: an `elif` beside the goblin's line, so a live swing calls `defeat(&"slash")` on a `Scorpion` too. This is the one edit to Rudy the brief allows (section 4.3).
- `scorpion.tscn`: a second shape, `CutShape`, 72 x 66 at (0, -33), which only the sword sees; see "What went wrong first (5)".
- R4.7 (a cut defeats a chasing B), R8.4 (a cut does nothing to a burrowing B) and R9.3 (a second cut does nothing to a defeated B). Each new part starts on a fresh stretch: Rudy is placed left of the sword (a fixture), picks it up and wakes B by walking.

Then, after a headless import:
- the fourteen rule tests (R1-R11, R13-R15) PASS, exit 0; R4 has 7 checks, R8 4 and R9 3, and the eleven others keep their results;
- both pins PASS (4, 5); the 14 baseline runs exit 0 at their counts (clips 51, states 99, edges 108 and 66, pin 20, checks 141, tint 15 at 30, 60 and 144 fps, sparks 108 + summary and 14, dust 61 + summary twice and 14); `checks`' res:// path check counts 121 paths and passes;
- four mutations, each failing the cut assertion it targets, exit 1, no `SCRIPT ERROR` (`evidence/step-5-sword/summary.txt`).

Across the baseline and the earlier scorpion logs, the only lines that changed are the leak warnings at exit and `checks`' random shake offset. The leak warnings come and go between runs: this time `r05`, `r06` gained the ObjectDB and resources lines, `r11` and the 30 fps tint run lost them, and other logs changed only their counts. The wrapper does not match those lines.

**What went wrong first (5).** The `elif` alone was not enough. The first R4.7 failed: "B CHASING still not after 30 ticks after the press, slash +1, stomp +0, hurt +1, hearts 3 -> 3, gear NONE". The swing played, but B was not cut, reached Rudy and took his sword (`evidence/step-5-sword/logs/first_r04_elif_only_60fps.log`). The cause is in the scenes: Rudy's sword box spans 41 to 111 px above his feet, and the scorpion's body box only 0 to 36, so on the same ground a swing passes 5 px over it. The goblin's box is 118 px tall, so it never showed. Changing Rudy's hitbox is out of bounds, and a taller body would move where a touch and a stomp are judged; so the body stays, and a separate `CutShape`, as tall as the drawn tail, is what the sword finds. The only query in the game that masks the enemy layer is the sword's (`rudy.gd:104`).

**Differences from the plan, for my decision.**
- The plan's step 5 was the `elif` alone. It needed `CutShape` as well (above). The greybox art did not change, so the cut box's top front is empty air in the drawing: the tail is at the back.
- R4.7, R8.4 and R9.3 each use scorpion B, the first one Rudy meets with the sword, and each starts with Rudy placed left of the sword (a printed fixture).
- R8.4 alone cannot tell "a cut is ignored while burrowing" from "a cut never lands": both pass it (m21, m22). R4.7 tells them apart.

**Human check for step 5 (HUMAN CHECK).** Done by me on 2026-12-11, about 16:17, in a window (`godot --path game` at `265438bb` plus the uncommitted step 5, then → on Level 1's card). The terminal shows only the macOS input-method lines, no Godot errors. Claude had asked me to look at two things: whether a cut on a chasing scorpion, from the front and close, lands where it looks as though it should, now that the sword reaches the height of the tail; and whether a swing at a burrowing or squashed scorpion does nothing visible. My words, given with "commit":

> 试玩过了，提交

*Claude's translation:* "I played it. Commit."

*Claude's reading:* I played step 5 and reported no problem with the cut. I did not comment on each point separately, so this records that I played it and accepted it, not a finding on each point. The two differences from the plan above (`CutShape`, and B with a placed Rudy in the three new parts) were accepted with the commit.

**Step 6, the debug view** (2026-12-11, at `ed00bb74` plus step 6). `game/content/scorpion/scorpion_debug.gd` on a new `AiDebug` node in `scorpion.tscn`, off at start, flipped by `toggle_ai_debug` (F3), running while paused. It draws the state's name (with 1/24 to 24/24 for the timed states), Rudy's distance and whether he is in play, the 250 px and 450 px circles (the one that matters bright), the territory bar, and in CHASING the line to Rudy, the give-up count and this tick's ground ray (green on ground, red over a gap). `scorpion.gd` gains five read-only fields for it (`start_x`, `rudy_in_play`, `ticks_in_state`, `sensed_rudy_at`, `probe_fresh`); nothing it decides reads them. Details in `evidence/step-6-debug-view/README.md`.

Then, after a headless import:
- the fifteen rule tests (R1-R15) PASS, exit 0; the fourteen from before keep their results;
- with every view on (a scratch copy), the fourteen pass with the same measured lines as with them off;
- both pins PASS (4, 5); the 14 baseline runs exit 0 at their counts; `checks`' res:// path check counts 123 paths (the view's script and the R12 test add two) and passes;
- five mutations, each failing its R12 assertion, exit 1, no `SCRIPT ERROR`.

**What went wrong first (6).**
- The first view counted a timed state's ticks from 0, `EMERGING 0/24` to `23/24`: the off-by-one of the brief's learner challenge 1, in the tool meant to help with it. It now counts 1 to 24, as the scorpion's emerge animation does.
- The first R12 aborted the view-on run when it did not reach the gap, so m25 (a view that resets the give-up count) stopped at a setup line instead of failing R12.2. Now only the view-off reference run may abort, and m25 fails R12.2 with the first differing tick.

**Differences from the plan, for my decision.**
- The plan's getters were `give_up_ticks_left`, `probe_from`, `probe_to` and `probe_hit`. The view reads `give_up_ticks` and `out_ticks` (public since 4b) and the probe fields, plus the five above; `probe_fresh` is new, so a ray that was not cast this tick is not drawn.
- Not in the plan, added for learner challenges 1 and 4: the tick count of the timed states, and the territory bar (Revision 3 asked for the territory).
- R12.2's scripted run is one run through S1 and S2 (A's chase and give-up, then D at the gap), not the plan's "R2/R3/R4's sequence and R5's sequence"; and the brief's "the rule tests pass with the view on" is met by the view-on copy rather than by a flag in each test.
- A defeated scorpion's view hides when the scorpion hides after its squash.

**Human check for step 6 (HUMAN CHECK).** Done by me on 2026-12-11, in a window started about 17:45 (`godot --path game` at `ed00bb74` plus the uncommitted step 6, then → on Level 1's card and F3). The terminal shows only the macOS input-method lines, no Godot errors. Claude had asked me to look at: on A, the wake circle bright while buried, `EMERGING 1/24` to `24/24`, the lose circle and the count rising beyond 450 px and back to 0 when Rudy returns, then BURROWING where it gave up; on D, the ray red at the gap's edge; on B or C, the territory bar where it stops; whether the view is readable over the game; and F3 while paused. My words, given with "commit":

> 看过了，提交

*Claude's translation:* "I've looked at it. Commit."

*Claude's reading:* I looked at the view in play and reported no problem. I did not comment on each point separately, so this records that I looked and accepted it, not a finding on each point. The differences from the plan above were accepted with the commit.

## Price

Measured in step 7 (2026-12-11, at `5754d322` plus step 7) with `game/tests/cost_scorpions.gd`, the Assignment 6 cost-script method: an empty-scene baseline; 60 warm-up frames, then 300 timed whole frames per case; 5 rounds per process; three fresh processes, all at `--fixed-fps 60`, headless (dummy renderer), Apple M3. The arena (`game/tests/cost_scorpions_arena.tscn`) holds the most scorpions the design allows in one level, 8, all CHASING within 450 px of Rudy and stopped at pit edges, so each runs its touch query and its ground ray on every tick; the debug views are off. Details: `evidence/step-7-cost/README.md`.

| Process | Empty scene (ms/frame) | Arena, no scorpions | Arena, 8 scorpions CHASING | Per scorpion (mean) | Upper bound from round means | Budget 0.05 ms |
|---|---|---|---|---|---|---|
| 1 | 0.0036 | 0.0423 | 0.0771 | 0.0044 | 0.0047 | PASS |
| 2 | 0.0034 | 0.0443 | 0.0779 | 0.0042 | 0.0046 | PASS |
| 3 | 0.0035 | 0.0437 | 0.0775 | 0.0042 | 0.0047 | PASS |

- Logs: `evidence/step-7-cost/processes/process_1.log` to `process_3.log`; the wrapper's own log, `logs/game_cost_scorpions_60fps.log`, is process 3.
- Worst case held in all three: CHASING on 12000 of 12000 scorpion-frames, ground ray cast on 12000 of 12000, Rudy in play with 3 hearts on 1500 of 1500 frames.
- In all three the arena_0 − empty and arena_8 − arena_0 round-mean ranges are apart; the empty scene (0.0034-0.0036 ms) matches Assignment 6's 0.0038 ms on this machine.
- **Result:** about 0.0043 ms per scorpion per frame, at most 0.0047, under a tenth of the budget. All 8 cost about 0.034 ms, 0.2 % of a 16.67 ms frame.
- **Can it fail?** With the arena's scorpions left BURIED the script prints `FAIL worst case not held`, exit 1 (m30). A 3000-step loop in `_decide()` raises it to 0.0424 ms and still passes (m31); 5000 steps give 0.0688 ms and `FAIL budget`, exit 1 (m32).
- **Not measured:** drawing (headless, view off), other machines, more than 8 scorpions.
- **What went wrong first:** the script's first run stopped on a parse error (`Array.max()` returns a Variant, so `:=` could not infer `worst`); typed as `float`.

After adding the arena and the script, all 31 test runs were rerun: every one exits 0 at its count; `checks`' res:// path check counts 124 paths (the cost script names the arena, one new path) and passes.

## Exercise checks

Run in Step 3 (2026-12-11, at `e620d571` plus Step 3) on both teaching projects, at `--fixed-fps 60`. The checks are the same files in `teach/solution/tests/` and `teach/starter/tests/`. Details, the stubs and the mutations: `evidence/step-3-exercises/README.md`.

```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60   # likewise test_e2_give_up.tscn, test_e3_ledge.tscn
GODOT_PROJECT=teach/starter  scripts/run-test.sh test_e1_emerge.tscn 60
```

| Check (objective) | Solution | Starter | Starter fails on |
|---|---|---|---|
| E1 `test_e1_emerge.tscn` (O1) | PASS 3/3, exit 0 (`logs/solution_test_e1_emerge_60fps.log`) | FAIL 2 of 3, exit 1 (`logs/starter_test_e1_emerge_60fps.log`) | E1.2: Rudy within 250 px on tick 96 (246.0 px), the scorpion still BURIED; my plan's message. E1.3 not measurable (never EMERGING). E1.1 passes |
| E2 `test_e2_give_up.tscn` (O2) | PASS 3/3, exit 0 (`logs/solution_test_e2_give_up_60fps.log`) | FAIL 1 of 3, exit 1 (`logs/starter_test_e2_give_up_60fps.log`) | E2.3: still CHASING after 118 ticks in a row beyond 450 px; the seed (600) gives 88. E2.1 and E2.2 pass, as my plan says |
| E3 `test_e3_ledge.tscn` (O3) | PASS 3/3, exit 0 (`logs/solution_test_e3_ledge_60fps.log`) | FAIL 2 of 3, exit 1 (`logs/starter_test_e3_ledge_60fps.log`) | E3.2: the front 3.3 px past the edge on tick 34, on to x 1324.0; my plan's message. E3.3: it ended 324.00 px past the edge. E3.1 passes |

- No log has an error or warning line, so every starter failure is an assertion, not a script error.
- What the solution measured: E1 EMERGING on the first tick in range, for 24 ticks, then CHASING; E2 BURROWING on the 88th tick in a row beyond 450 px, as the seed predicts; E3 the front stops 1.00 px before the edge, still CHASING and facing Rudy across the gap.
- **Can they fail for the right reason?** Twelve one-fault copies of the solution (m40-m51), including one for each of my four predicted learner challenges (m42, m45, m44, m48), all exit 1 on the assertion that covers the fault, with no error line.
- **What went wrong first:** the first mutation run showed four problems in what the checks print (a double RESULT line and a confusing abort after E1.1 failed; "inf px" for a stage not reached; "1 ticks"; a wrong E3.3 hint when the scorpion never moved). All four were fixed, and both projects were rerun with the same results (`evidence/step-3-exercises/first-mutation-run/`).
- The starter and the solution differ only in `project.godot`'s name and description and in `scorpion/scorpion.gd`; no line of the solution's learner code is in the starter.
- Not yet checked: the fresh-clone walkthrough of the tutorial, and the tryout.

**Human check of the two projects (2026-12-11).** I ran each project in a window from the terminal: `godot --path teach/solution` at about 19:11 and `godot --path teach/starter` at about 19:12. Each opens on its main scene, `scenes/e1_wake.tscn`. The terminal shows Godot's start lines and the macOS input-method lines, and no Godot error. What I wrote afterwards, in Chinese:

> 看过了，提交

*Claude's translation:* "I've looked at them. Commit."

*Claude's reading:* I looked at both projects and reported no problem. I did not comment on each point separately, so this records that I looked and accepted them, not a finding on each point. The terminal shows only the two runs of the E1 scene; whether I also opened the E2 and E3 scenes in the editor is not recorded. The design choices listed in `evidence/step-3-exercises/README.md` (the starter's TODO wording, Rudy before the scorpion in the teaching scenes, E3 in three assertions, E2's 30 ticks out and seed 600, which hints are my plan's words) were accepted with the commit.

## Fresh-clone walkthrough (HUMAN CHECK)

Done by me on 2026-12-11, after the branch was pushed (GitHub's tip `4411fc90`): I followed `teach/TUTORIAL.md`, as committed in `17c5b42d`, from a fresh clone. What I reported, in Chinese:

> TUTORIAL.md第 162 行，我走一遍后发现：重跑会覆盖同名日志，而三份 starter 日志已被 Git 跟踪。想保留修改前的失败证据，需要先复制日志。
> 第 168–173 行，我走一遍后发现：F3 能看状态、距离和计时，但不显示蝎子的世界坐标。

*Claude's translation:* "Line 162 of TUTORIAL.md: walking through it, I found that rerunning overwrites the log of the same name, and the three starter logs are already tracked by Git. To keep the failure evidence from before an edit, you have to copy the log first. Lines 168-173: walking through it, I found that F3 shows the state, the distance and the timing, but does not show the scorpion's world coordinates."

**Where it broke.**
1. **Line 162** ("The wrapper saves its output under `logs/`"). *Claude's check*, in a fresh sparse clone made with the tutorial's own commands on 2026-12-11 at about 20:55: `logs/` is not checked out; the first run of E1 on the starter creates `logs/starter_test_e1_emerge_60fps.log`, which matches the committed log, so `git status` shows no change; every later run writes the same file again (`scripts/run-test.sh:66`, `tee "$log"`). After an edit, the starter's failing log is replaced by the new run's, and only Git's copy of it is left.
2. **Lines 168-173** (the challenge: "check their positions in the running scene", "Their origins should stop at x = 1000 and x = 1300"). *Claude's check:* the F3 view's text is the state, Rudy's distance and, while chasing, the give-up time (`label()` in `teach/*/scorpion/scorpion_debug.gd`); it shows no x. The same gap affects line 156, which asks the learner to "inspect the ray's x position".

**Changes made in response** (2026-12-11; Claude Code made them after I said "按你的修法改", "change it the way you proposed"):
1. *Line 162.* A Claude note in the tutorial, placed before E1, where the loop of running, editing and rerunning starts (by line 162 the edits are done): copy the starter's log after the first run and before the edit (`mkdir -p logs/before`, `cp logs/starter_test_e1_emerge_60fps.log logs/before/`), and the committed copy stays in Git (`git show HEAD:./logs/starter_test_e1_emerge_60fps.log`). Both commands were tried in the fresh clone. The tutorial's own words did not change: outside the notes, its 1548 words are my draft's, in the same order.
2. *Lines 168-173, and line 156.* The F3 view in both teaching projects now shows `x …, front …` in every state and, in CHASING, `ray x …, ground` or `gap` (`teach/*/scorpion/scorpion_debug.gd`, still one identical file in both). A headless probe of the gap scene, with Rudy placed across the gap at x 1500 (a fixture), printed at tick 50 on the solution `CHASING | Rudy 537 px | x 963.0, front 999.0 | out 0.82 / 1.40 s | ray x 1003.3, gap`, and on the starter `x 1032.3, front 1068.3`, with no ray line. No check reads the view: all six exercise runs were repeated (the solution 3/3 PASS each; the starter E1 2, E2 1 and E3 2 FAIL, exit 1), and their six logs are byte for byte the committed ones. The game's own view did not change.

**The new text, seen in a window (HUMAN CHECK).** The terminal shows that I opened the starter's gap scene in a window at about 21:12 (`godot --path teach/starter res://scenes/e3_gap.tscn`), after the view gained these lines (`b224093e`, about 21:04), with no Godot error. What I wrote afterwards, in Chinese:

> F3 坐标文字。我试完之后看过了，没有问题。

*Claude's translation:* "The F3 coordinate text: I looked at it after trying it out; no problem." I did not say which lines I read, so this records the view as looked at and accepted, not judged line by line.

## Tryout (HUMAN CHECK)

As I reported it on 2026-12-11, in Chinese:

> 日期：2026 年 12 月 11 日
> 练习：E1 — Wake and emerge
>
> 卡住的地方：没卡住，E1 的代码说明足够清楚，我按教程填了TODO。
>
> 测试打印了什么：命令打印蝎子在第 96 tick 进入 EMERGING，第 120 tick 进入 CHASING，末行是 RESULT PASS: 3 checks, 0 failed。

*Claude's translation:* "Date: 11 December 2026. Exercise: E1 — Wake and emerge. Where they got stuck: they did not get stuck; E1's explanation of the code was clear enough, and I filled in the TODO following the tutorial. What the check printed: the command printed that the scorpion entered EMERGING on tick 96 and CHASING on tick 120, and the last line was RESULT PASS: 3 checks, 0 failed."

*Claude's note:* those ticks and that last line are what the solution's E1 check prints (`logs/solution_test_e1_emerge_60fps.log:17-19`).

**Who, and whose words** (my answer of 2026-12-11, in Chinese: "试做的人是我同学；是我的转述。", *Claude's translation:* "The person who tried it is my classmate; it is my paraphrase."):
- The person is a classmate of mine.
- "没卡住，E1 的代码说明足够清楚，我按教程填了TODO" is my paraphrase of what happened, not my classmate's own words.

**My classmate's own words**, as I relayed them later on 2026-12-11, in Chinese:

> 同学说的原话就是没发现问题，代码清晰，按教程可以一步步完成。

*Claude's translation:* "My classmate's actual words were: no problems found; the code is clear; following the tutorial, it can be done step by step."

**Change made in response** (2026-12-11). My classmate found no problem and said the tutorial could be followed step by step. E1 spells out each step, so the off-by-one of my predicted learner challenge 1 had no chance to show, and the tryout did not test it. So I added one prediction question to E1, between its table and its check command (`teach/TUTORIAL.md:108`). I wrote it in English, and Claude Code put it into the file word for word at my request:

> **Predict before running the check.** If the scorpion enters `EMERGING` on tick 96 and you write `_ticks_in_state > EMERGE_TICKS` instead of `_ticks_in_state >= EMERGE_TICKS`, on which tick will it first enter `CHASING`?

*Claude's note:* its answer is tick 121. That wrong comparison, run on purpose as m41, printed "EMERGING on ticks 96-120 (25 ticks), then CHASING on tick 121" (`evidence/step-3-exercises/mutations/m41_test_e1_emerge_60fps.log`; `teach/DEBUGGING.md`, B1). Nobody has answered the question yet. The other tutorial changes of 2026-12-11 answer my fresh-clone walkthrough (above), not the tryout.

## In play, every scenario (HUMAN CHECK)

Done by me on 2026-12-11. What I wrote afterwards, in Chinese:

> 我人工跑了几遍游戏，玩了一会儿没有发现问题，所以那个人工检查我已经完成了。

*Claude's translation:* "I ran the game by hand several times and played for a while without finding a problem, so I have done that human check."

- **The runs.** The terminal shows the game started in a window (`godot --path game`) at about 15:19, 15:47, 16:02, 16:17 and 17:45, each recorded with its step above, and once more at about 21:38. Nothing the game runs has changed since `5754d322` (step 6; step 7 only added the cost script and its arena to `game/tests/`), so every run from 17:45 on played the game as submitted. No run printed a Godot error; the only other lines are macOS's input-method messages.
- **What it covers.** I reported no problem. I did not record which scenarios each run covered or what I looked at in each, so this record does not say S1 to S4 were each played several times; the step checks above say what I looked at then.

## Human checks

| Check | Result |
|---|---|
| Debug visualization, toggled in play | Looked at by me in a window on 2026-12-11 (step 6, above): no problem reported; not judged point by point |
| In play, every scenario, several times | Done by me on 2026-12-11 (above): several runs, no problem reported; which scenarios each run covered is not recorded |
| Fresh-clone walkthrough of the tutorial | Done by me on 2026-12-11 (above): two places where it broke, lines 162 and 168-173; both changed the same day; the view's new text looked at by me in a window afterwards, no problem reported |
| Tryout | 2026-12-11, a classmate, E1 from the starter (above): not stuck, check PASS 3/3; their words, as I relayed them: no problems found, the code is clear, it can be done step by step; in response, a prediction question in E1 (`teach/TUTORIAL.md:108`) |
