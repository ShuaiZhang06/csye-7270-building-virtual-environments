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

Each observable rule's test, in the mode it ran in (`CHANGE-BRIEF.md` 4.2, 4.4). The scorpion does not exist yet; the rows fill in step by step.

| Rule | Test | Step | Mode | Result | Can it fail? |
|---|---|---|---|---|---|
| R13 go_on: on Level 1's card only, on a fresh press; Enter unchanged | `test_scorpion_r13_go_on.tscn` | 2b | 60 | R13.1-R13.8 PASS, exit 0, 969 frames (`logs/game_test_scorpion_r13_go_on_60fps.log`) | Yes: go_on read while held fails R13.5; go_on on every card fails R13.7; each exit 1 (`evidence/step-2b-mutations/`) |
| R14 the stretch's level flow (falls, waystone, circle, replay) | `test_scorpion_r14_flow.tscn` | 2a, at `032df244` + 2a | 60 | R14.1-R14.5 PASS, exit 0, 439 frames (`logs/game_test_scorpion_r14_flow_60fps.log`) | Yes: with Main ignoring `level_path` (a scratch copy), R14.1 FAILs with the level it found, and the test stops there, exit 1 (`evidence/step-2a-mutation/`) |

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

## Price

Not measured yet.

## Exercise checks

Not run yet: `teach/` does not exist.

## Human checks

| Check | Result |
|---|---|
| Debug visualization, toggled in play | not done yet |
| In play, every scenario, several times | not done yet |
| Fresh-clone walkthrough of the tutorial | not done yet |
| Tryout | not done yet |
