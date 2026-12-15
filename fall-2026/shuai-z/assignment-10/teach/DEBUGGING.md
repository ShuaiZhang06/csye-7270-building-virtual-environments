# Debugging the sand scorpion

*Claude Code drafted this guide on 2026-12-11 at my request, from the project's record: [`TEST-REPORT.md`](../TEST-REPORT.md), the evidence folders under [`evidence/`](../evidence/) and the brief. I review it. Every entry in part A happened while the game and the teaching projects were built. Part B shows what the exercise checks print for wrong answers written on purpose. Part C is what the fresh-clone walkthrough and the tryout turned up.*

Find the symptom that looks like yours. Each entry gives the symptom, what showed it (a check's output or an observation, and where it is recorded), the cause and the fix. "Game" means the full game in `game/`; "teach" means the projects in `teach/`. The links point outside `teach/`, so open them on GitHub: the tutorial's sparse checkout holds only `teach/` and `scripts/`.

## A. Failures that happened

### Ticks and timers

**A1. The debug view was one tick off** (game, step 6)
- **Symptom.** The overlay counted a timed state from 0: `EMERGING 0/24` up to `23/24`, though the state lasts 24 ticks.
- **What showed it.** The first version of the view ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (6)").
- **Cause.** `_ticks_in_state` is 0 on the tick a state is entered, and the view printed it as it was.
- **Fix.** The view adds 1, so EMERGING reads 1/24 to 24/24, as the emerge animation counts.
- **For the exercises.** E1's table uses these labels. Being one tick off is the brief's predicted learner challenge 1; here it happened in the tool meant to help with it.

**A2. A jump restarted the count beyond 450 px** (game, step 4b)
- **Symptom.** R7.3 expected scorpion C to burrow 70 ticks after Rudy first went beyond 450 px. It burrowed after 91 ("C on t0 + 91, not + 70").
- **What showed it.** R7.3's FAIL ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (4b)"; [`evidence/step-4b-give-up/README.md`](../evidence/step-4b-give-up/README.md)).
- **Cause.** In mid-jump Rudy was beyond 450 px of C, and back within it when he landed. C was right to start counting again: the give-up time is time beyond 450 px *in a row*. The test was wrong: it counted from the first tick out, not from the start of the last unbroken stretch out.
- **Fix.** The test's t0 is now the first tick of the unbroken stretch beyond 450 px.
- **For the exercises.** E2.2. One tick back within 450 px sets the count to zero, even in the middle of a jump.

**A3. A held key moved Rudy after the scene changed** (game, step 2b)
- **Symptom.** R13.6 and R13.8 failed: Rudy stood at x 306.2 in the desert stretch, not at its start, 300.
- **What showed it.** R13's first run ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (2b)").
- **Cause.** The test held → for 3 frames. The stretch loaded after the first, and → is also `move_right`, so Rudy walked for two ticks. The game was right; the test's input was not.
- **Fix.** The test releases the key on the frame the stretch loads. A probe had shown that a key sent with `Input.parse_input_event` shows as just pressed on the next frame, and only then ([`evidence/step-0-probe/README.md`](../evidence/step-0-probe/README.md), fact 6).
- **For the exercises.** If you write a check for the challenge, release keys when you mean to, and look for a press one frame after you send it.

### Areas, shapes and queries

**A4. Turning off `monitorable` does not hide an `Area2D` from a query** (game, step 0)
- **Symptom.** The plan expected a buried scorpion with `monitorable = false` to be out of reach of Rudy's sword query. It was not.
- **What showed it.** A probe run before any scorpion code ([`evidence/step-0-probe/README.md`](../evidence/step-0-probe/README.md), fact 3): an `intersect_shape` query that collides with areas found the area in all three cases, with `monitorable` on from the start, off from the start, and switched off with `set_deferred`.
- **Cause.** On Godot 4.7.2 that query finds the area whatever `monitorable` is.
- **Fix.** The scorpion's state decides instead. `defeat()` only records a cut, and only a chasing scorpion hurts Rudy on a touch or is defeated by a stomp or a cut (`game/content/scorpion/scorpion.gd:211-215`, `:257-260`; [`CHANGE-BRIEF.md`](../CHANGE-BRIEF.md), Revision 3, "Shape changes from step 4a").
- **For the exercises.** The teaching scorpion has no touch, but the lesson holds for any `Area2D` enemy: let the state decide what it can do, not a physics flag.

**A5. The sword swung over the scorpion** (game, step 5)
- **Symptom.** Rudy's swing played, but a chasing scorpion was not cut; it reached him and took his sword.
- **What showed it.** The first R4.7 FAIL: "B CHASING still not after 30 ticks after the press, slash +1, stomp +0, hurt +1, hearts 3 -> 3, gear NONE" ([`evidence/step-5-sword/logs/first_r04_elif_only_60fps.log`](../evidence/step-5-sword/logs/first_r04_elif_only_60fps.log)).
- **Cause.** The sword's box spans 41 to 111 px above Rudy's feet, and the scorpion's body box only 0 to 36 px, so on the same ground the swing passed 5 px over it. The goblin's box is 118 px tall, so this never showed before.
- **Fix.** A second shape on the scorpion, `CutShape`, 72 × 66 px, as tall as the drawn tail, which only the sword's query sees. Rudy's sword box and the scorpion's body box, which decides touches and stomps, did not change.
- **For the exercises.** When a query misses, compare both boxes before you change the logic.

**A6. A knockback counted as a stomp** (game, step 4a)
- **Symptom.** After the scorpion's first hit on Rudy, the scorpion was DEFEATED by a stomp, so R14.6 never saw Rudy defeated.
- **What showed it.** R14.6's first run, then a trace in a scratch copy ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (4a)").
- **Cause.** The hit's knockback lifts Rudy 23 px, and his soles came down 12.6 px below the scorpion's top. The goblin's stomp test allows 14 px: small on a 118 px goblin, but on the 36 px scorpion it gave every hit a free kill.
- **Fix.** The scorpion's `STOMP_MARGIN` is 4 px, and the goblin's is unchanged. R4.6 now watches the hop land; it fails with 14 px (mutation m7).

### GDScript

**A7. A write to a read-only property is lost without a word** (game and teach, step 0)
- **Symptom.** After `o.state = 5` and `o.set("state", 7)` on a property with a getter and no setter, `state` still read 1, and nothing was printed.
- **What showed it.** Probe fact 2 ([`evidence/step-0-probe/README.md`](../evidence/step-0-probe/README.md)).
- **Cause.** Godot 4.7.2 ignores the write and says nothing.
- **Fix.** Both scorpions give `state` a setter that ignores the write and prints an error. In the teaching projects it prints `Scorpion.state is read-only; only _enter() changes it` (`teach/*/scorpion/scorpion.gd:55-56`).
- **For the exercises.** Change state only with `_enter()`. B2 shows what you see if you write `state` instead.

**A8. `:=` cannot infer the type of `Array.max()`** (game, step 7)
- **Symptom.** The cost script stopped on a parse error on its first run.
- **What showed it.** That run's output. Its log was overwritten by the next run, so only the record remains ([`TEST-REPORT.md`](../TEST-REPORT.md), "Price"; [`evidence/step-7-cost/README.md`](../evidence/step-7-cost/README.md)).
- **Cause.** `Array.max()` returns a Variant, so `var worst := ….max()` has no type to infer.
- **Fix.** Give the type: `var worst: float = ….max()`.

### Behaviour seen in play

**A9. Scorpions stacked into one** (game, step 4a; seen by me in play)
- **Symptom.** Scorpions B, C and D all chased Rudy to the gap's edge and stopped there on top of one another. After he jumped back, they moved together as one.
- **What showed it.** My playtest in a window on 2026-12-11 ([`TEST-REPORT.md`](../TEST-REPORT.md), "Human check for 4a"). No test caught it, because no rule kept scorpions apart.
- **Cause.** They share a speed, and the ledge rule stops each one where its front reaches the edge, so they end at the same x and then stay in step.
- **Fix.** Rule R15: a territory 300 px either side of each scorpion's start, at whose edge it waits facing Rudy ([`CHANGE-BRIEF.md`](../CHANGE-BRIEF.md), Revision 3; `game/tests/test_scorpion_r15_territory.tscn`). B's and C's territories still overlap between x 2900 and 3200, and while Rudy is there they can still overlap.
- **For the exercises.** This is the tutorial's challenge.

### Mistakes in the checks themselves

**A10. Tests that read their expected value from the code they test** (game, step 4a; Claude's mistake)
- **Symptom.** A scorpion broken on purpose to emerge in 23 ticks (mutation m3) passed R3 and R11, the tests meant to catch it.
- **What showed it.** The first mutation round ([`evidence/step-4a-mutations/README.md`](../evidence/step-4a-mutations/README.md)).
- **Cause.** Those tests compared the count with `Scorpion.EMERGE_TICKS`, so when the mutation set it to 23, the expected value followed. R2, R4, R9 and R11 read `SENSE_RADIUS`, `SPEED` and `SQUASH_TICKS` the same way.
- **Fix.** The tests hold the brief's numbers themselves, and none reads a constant from `scorpion.gd`. The exercise checks do the same.

**A11. A test that passed while Rudy was hit** (game, step 4b)
- **Symptom.** R7.3 passed, though on its route Rudy ran past scorpion D, which surfaced under him and hit him.
- **What showed it.** Reading the run, not just its PASS ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (4b)").
- **Fix.** Rudy escapes the other way, over B while it emerges, and the test aborts if he is hit.

**A12. A test placed where the fault could not show** (game, step 4b)
- **Symptom.** R8.1 was meant to catch a scorpion that keeps chasing while it burrows, and did not.
- **Cause.** It placed Rudy straight above a scorpion stopped at its territory's edge, where one that kept chasing would not have moved either.
- **Fix.** Rudy is placed 30 px inside, and the "keeps chasing" mutation now fails ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (4b)").

**A13. An abort that hid the fault** (game, step 6)
- **Symptom.** A debug view broken on purpose to reset the give-up count (m25) stopped R12 at a setup line instead of failing R12.2, the assertion that compares runs with the view on and off.
- **Cause.** R12 aborted the view-on run when it did not reach the gap, and the broken view was exactly what kept it from getting there.
- **Fix.** Only the view-off reference run may abort. m25 now fails R12.2 with the first tick where the two runs differ ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (6)").

**A14. A SCRIPT ERROR that hung the test until the timeout** (game, steps 2a and 2b)
- **Symptom.** On a broken copy, a test printed a SCRIPT ERROR instead of failing, then sat until the wrapper's timeout.
- **What showed it.** Step 2a: `SCRIPT ERROR: Invalid access to property or key 'spawn_point' on a base object of type 'Nil'`, then the 120 s timeout ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (2a)"). Step 2b: `SCRIPT ERROR: Cannot call method 'get_node' on a previously freed instance.`, then the 110 s timeout, exit 124 ([`evidence/step-2b-mutations/README.md`](../evidence/step-2b-mutations/README.md)).
- **Cause.** The error stopped the test's coroutine, so it never reached `quit()`. In 2a the test looked up `Dunes/Waystone` by name in a level that was not the stretch; in 2b it kept reading the HUD of a Main the mutation had replaced.
- **Fix.** Each test now checks what it depends on first and FAILs with what it measured: in 2a once R14.1 shows the wrong level, in 2b once the scene has been replaced.
- **For the exercises.** A SCRIPT ERROR is the wrong reason for a check to fail. The wrapper fails any run that prints one, and exit status 124 means a run hung.

**A15. Check messages that misled** (teach, Step 3)
- **Symptom.** The first runs on broken copies printed: a second RESULT line and a confusing abort after E1.1 failed; "back within 450 px for 0 ticks, down to inf px" for a stage the run never reached; "1 ticks"; an E3.3 hint blaming a probe that looked too far ahead, when the scorpion had never moved. Before that, E3.3 printed "-324.00 px from the edge" for a front past it.
- **What showed it.** [`evidence/step-3-exercises/first-mutation-run/`](../evidence/step-3-exercises/first-mutation-run/) and "What went wrong first" in [`evidence/step-3-exercises/README.md`](../evidence/step-3-exercises/README.md).
- **Fix.** One RESULT line per run; only the stages reached are listed; "1 tick"; E3.3 says the scorpion never moved and points to E3.1; "324.00 px past the edge". Both projects were rerun with the same results.
- **For the exercises.** If a message still seems not to fit what you see, report it: that is how these were found.

**A16. Broken copies that were not broken** (game, R15; Claude's mistake)
- **Symptom.** Reruns of two mutations, m5 and m7, "passed" tests they should fail.
- **What showed it.** "patch failed" lines in the output, seen before the result was reported ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (R15)").
- **Cause.** The changes were applied with the wrong `patch -p` level, so the copies ran unchanged.
- **Fix.** Those logs were deleted, and the mutations rerun with each change confirmed by `diff`.
- **For the exercises.** When a check passes on code you meant to break, first make sure the code is broken.

**A17. A test changed before it was run** (game, R15; Claude's mistake)
- **Symptom.** R14.6 was rewritten on the expectation that the new territory would stop scorpion A from defeating Rudy.
- **What showed it.** The committed R14.6, run on the territory scorpion, passed: A hits him three times from x 1000 ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first (R15)").
- **Fix.** The rewrite was reverted; R14.6 is unchanged.
- **For the exercises.** Run a check before you decide it needs changing.

## B. What the checks print for wrong answers written on purpose

None of these happened to a learner. Claude Code wrote each fault into a copy of `teach/solution/` so that every check could be seen to fail on an assertion that names the mistake ([`evidence/step-3-exercises/README.md`](../evidence/step-3-exercises/README.md); m52 in [`evidence/debugging-guide/`](../evidence/debugging-guide/README.md)). They show what a check prints for a typical wrong answer. Four of them are the brief's predicted learner challenges.

**B1. One fault each, m40-m51** (Step 3, 2026-12-10)

| Fault | Fails | What the check prints |
|---|---|---|
| m40, E1: wakes without checking that Rudy is in play | E1.1 (E1.2 and E1.3 not measured) | woke on the title "with Rudy 200 px away and not in play" |
| m41, E1: `>` instead of `>=` | E1.3 | "EMERGING on ticks 96-120 (25 ticks), then CHASING on tick 121" |
| m42, E1: emerges one tick short (predicted challenge 1) | E1.3 | "EMERGING on ticks 96-118 (23 ticks), then CHASING on tick 119" |
| m43, E1: wakes at 200 px | E1.2 | "BURIED on that tick; still BURIED on tick 186, 90 ticks later, with Rudy 222.7 px away" |
| m44, E2: the count is paused, not reset, when Rudy comes back (predicted challenge 3) | E2.2 | BURROWING "after 40 ticks in a row beyond 450 px; the seed gives 88" |
| m45, E2: gives up at 250 px (predicted challenge 2) | E2.1 | "BURROWING on tick 88, Rudy 337.0 px away" |
| m46, E2: `>` instead of `>=` | E2.3 | "BURROWING ... after 89 ticks in a row"; "1 tick later" |
| m47, E2: compares the count with `GIVE_UP_BASE`, a number of seconds | E2.2 | "after only 1 tick in a row beyond 450 px; the seed gives 88" |
| m48, E3: the probe under the body (predicted challenge 4) | E3.2, E3.3 | front "3.3 px past the edge; it went on to x 1033.7" |
| m49, E3: the probe at the front, before the step | E3.2, E3.3 | front "3.3 px past the edge", and it stops there |
| m50, E3: the ray on the Player layer | E3.1, E3.3 | "moved +0.0 px in 30 ticks"; E3.3 "never moved ... see E3.1" |
| m51, E3: the probe behind the scorpion | E3.2, E3.3 | the front ended "68.33 px past the edge" |

Each row's log is in [`evidence/step-3-exercises/mutations/`](../evidence/step-3-exercises/mutations/), with the FAIL line and its HINT in full.

**B2. Writing `state` instead of calling `_enter()`, m52** (run for this guide, 2026-12-11)
- **The fault.** In the BURIED branch of `_decide()`, `state = State.EMERGING` in place of `_enter(State.EMERGING)`.
- **What E1 prints.** E1.1 PASS. E1.2 FAIL: "Rudy first within 250 px on tick 96 (246.0 px); the scorpion BURIED on that tick; still BURIED on tick 186, 90 ticks later", with its usual hint about the player's mode and the wake distance. E1.3 FAIL, "never EMERGING". Exit 1, no SCRIPT ERROR ([`evidence/debugging-guide/m52_test_e1_emerge_60fps.log`](../evidence/debugging-guide/m52_test_e1_emerge_60fps.log)).
- **What to look for.** The hint points at the wake condition, but the cause is the write. Above the PASS and FAIL lines, the log has 91 lines `ERROR: Scorpion.state is read-only; only _enter() changes it`, each with a backtrace that names the line, `_decide (res://scorpion/scorpion.gd:118)`. When a check fails, read the lines above its verdict too.

## C. From the tryout and the fresh-clone walkthrough

**C1. A rerun replaced the failing log** (teach, my fresh-clone walkthrough, 2026-12-11)
- **Symptom.** After an edit, the rerun of a check wrote over the starter's failing log of the same name, and the repository tracks the three starter logs.
- **What showed it.** My walkthrough of the tutorial from a fresh clone ([`TEST-REPORT.md`](../TEST-REPORT.md), "Fresh-clone walkthrough"). Claude reproduced it in a fresh sparse clone: `logs/` is not checked out, the first run creates the log, and every later run writes the same file (`scripts/run-test.sh:66`).
- **Fix.** A note before E1 in the tutorial: copy the log after the first run and before the edit. The committed copy also stays in Git.

**C2. The F3 view showed no position** (teach, my fresh-clone walkthrough, 2026-12-11)
- **Symptom.** The challenge asks where the scorpions stop (x = 1000 and x = 1300), and E3 asks to inspect the ray's x, but the view showed only the state, Rudy's distance and the give-up time.
- **What showed it.** My walkthrough ([`TEST-REPORT.md`](../TEST-REPORT.md), "Fresh-clone walkthrough"); the view's `label()` had no x.
- **Fix.** The view shows `x …, front …` in every state and, in CHASING, `ray x …, ground` or `gap`, in both projects (`teach/*/scorpion/scorpion_debug.gd`). Over the gap on the solution it reads `x 963.0, front 999.0` and `ray x 1003.3, gap`. The six exercise logs did not change.

**The tryout** (a classmate, E1, 2026-12-11) turned up no failure: my classmate was not stuck ("no problems found; the code is clear; following the tutorial, it can be done step by step", in their words as I relayed them), and E1 passed 3 of 3 ([`TEST-REPORT.md`](../TEST-REPORT.md), "Tryout").
