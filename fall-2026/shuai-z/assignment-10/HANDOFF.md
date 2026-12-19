# HANDOFF — Rudy's shield block (brief Revision 15)

Claude Code (Claude Opus 5.5) wrote this at the end of the shield session, on 2026-12-19. The session ran in the worktree `modest-ptolemy-6e4dbe`, on branch `claude/modest-ptolemy-6e4dbe`. On the author's word, that branch was fast-forwarded from `495c6916` to `c9dee6b3` (Level 3 as one level, merged) before anything was edited. Level 3 as one level's handoff is in git: `git show c9dee6b3:fall-2026/shuai-z/assignment-10/HANDOFF.md`. The sections a later level session needs are carried forward below, with what this session learned added: "How a level session uses the contract" and "For the sound work". After the merge, on 2026-12-19, Claude Code in the main session corrected "Committed and merged", added its check of `a7994213` on a clean copy, the main checkout's play command, and a note on the list for `CLAUDE.md`.

**The task.** On 2026-12-18 the author asked for Rudy to have a shield that blocks ranged attacks, from Level 3 on ("给 Rudy 加一个盾牌格挡远程攻击，从第三关开始"). The Level 4 session started this one and asked it to probe, draft a dated revision of `CHANGE-BRIEF.md` that overrides Revision 10's L2 ("Rudy's new moves: None"), and edit nothing in the repository until the author accepted it. The author accepted Revision 15 on 2026-12-19, taking Claude's recommendation for each of B1–B9 ("接受，按照你说的建议做", "accept, do it as you recommended"). In the same message the author told Claude to move this worktree onto the right branch ("换到正确的 worktree 分支里").

**Committed and merged.** The author committed this work on this branch as `a7994213` on 2026-12-19 ("玩过了，可以提交", "played it, it can be committed"), after playing it. The same day, on the author's word in the Level 4 session ("该合并的合并，该交接的交接", "merge what should be merged, hand over what should be handed over"), that session fast-forwarded `shuai-z/assignment-10` to it, after `c90413de` (Level 4) and `c9dee6b3` (Level 3 as one level). The main session then checked `a7994213` on a clean copy ("The main session's check", below). Nothing was pushed or tagged. (This paragraph said "Nothing was merged" until the main session corrected it after the merge.) The only other git command that wrote anything was the author's fast-forward, `git merge --ff-only shuai-z/assignment-10`, run here because the author said to (R15.8, step 2).

**Where it stands:**
- **The block is built** as R15.3 says: with the sword and shield, on the ground and in play, holding K or C raises the shield toward the way Rudy faces. He walks at half speed (280 px/s), cannot start a swing, and cannot raise it during one. A jump lowers it. It is a state inside PLAY, so `enum Mode`, `can_be_touched()` and everything that reads them are unchanged.
- **Spores and arrows** ask `rudy.block_shot(travel)` before `take_hit()`. One that comes toward his front bursts and does not hit him. One from behind hits him as before. A touch is never blocked.
- **`test_rudy_block`**, the new suite, passes 12 checks (BL1–BL12) in 792 frames, in the scratch form and plain.
- **`test_giant_wood`** passes 22 checks (MU11 and MU12 added) and **`test_level_4`** 21 (AR14 and AR15 added), scratch and plain.
- **The re-pins** are R15.6's four rows: P2, clips checks 7 and 11, and `menu_test.gd`'s `CONTROLS_LINE` (TM2).
- **Every earlier Rudy suite keeps its count:** clips 51, states 99, edges 108 / 66, pin 20, checks 141. That is how B9 shows nothing else of Rudy changed.
- **The walk test** passes 21 checks twice, with the same `COUNTED:` lines as before: 734, 931, 1329, 1205. No route presses K or C.
- **Mutations m0–m19** were run on copies of this worktree's code. Each of m1–m19 failed its named checks; m0 passed everything.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **Played once.** The author played under this worktree's `../play-home` after the final rerun and found no problem.

## The start of the run

Before building, the session reran every test in Level 3 as one level's handoff, in its bracket and forms, on `c9dee6b3` after the fast-forward (`logs/shield-start/rerun/`, summary `logs/shield-start/summary.txt`). The script is `logs/shield-gate/run_all_r15.sh`: the Level 3 session's `run_all.sh`, with `test_rudy_block` added once it exists (scratch in the batch, plain after the bracket). The results:
- the three imports exited 0, with no `ERROR:` line;
- every game test exited 0 with that handoff's counts, line for line: the walk test 21 PASS twice (734 / 931 / 1329 / 1205), `test_giant_wood` 20 in 3430 frames, `test_level_4` 19 in 3051, clips 51, states 99, edges 108 and 66, pin 20, checks 141, R13 9 in 1150, the end card 9 in 1488;
- the audit's digest was `3793a39b…`, unchanged;
- RF0–RF4 passed on the author's `progress.json`: 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests, and `--check` for `level_2` (11), `giant_wood` (15) and `level_4` (20), exited 0.

**The probe,** on throwaway copies outside the repository, is R15.1 in the brief (`logs/shield-probe/`). In short: the base copy matched the handoff; the candidate failed exactly clips 7, 11 and its control line, P2 and TM2; with the new checks and the re-pins, everything passed; each of m1–m19 was caught.

## Files changed

`git status --short .`, run from this folder after the final rerun. `HANDOFF.md` is listed because this file is it:
```
 M CHANGE-BRIEF.md
 M HANDOFF.md
 M game/animations/rudy_animations.tres
 M game/content/giant_wood/spore.gd
 M game/content/level_4/arrow.gd
 M game/content/rudy/rudy.gd
 M game/content/rudy/rudy_look.gd
 M game/project.godot
 M game/tests/menu_test.gd
 M game/tests/test_giant_wood.gd
 M game/tests/test_input_map_pin.gd
 M game/tests/test_level_4.gd
 M game/tests/test_rudy_clips.gd
 M game/ui/hud.tscn
?? game/tests/test_rudy_block.gd
?? game/tests/test_rudy_block.gd.uid
?? game/tests/test_rudy_block.tscn
?? logs/
```
`logs/` and `../scratch-home/` are untracked, as in the main checkout, and are not for committing. The new test script has its `.uid`, so a fresh clone's import should create nothing outside `.godot/` (P3).

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revision 15 appended, as drafted, with its status line saying it was accepted, the table's column reading "Recommended, and chosen", and R15.8's step 2 recording the fast-forward |
| `game/content/rudy/rudy.gd` | X13: the header's Block paragraph; `@export_group("Block")` with `block_speed_scale := 0.5` (`:80-81`); `_blocking` (`:107`); `is_blocking()` (`:138`) and `block_shot()` (`:145`); `_blocking = false` in `take_hit()`, `fall_out()`, `respawn_at()` and `celebrate()`; in `_physics_process()`, the shield decided after the turn and before the speed (`:258-259`), the half speed (`:262`), the jump lowering it (`:272`) and the swing refused while it is up (`:274`); `_pick_clip()` returns `block` after `slash` (`:356-357`) |
| `game/content/rudy/rudy_look.gd` | X13: a comment only (`:13`): CHAR-SWORD-BLOCK is the block clip's frame, cell 11 |
| `game/animations/rudy_animations.tres` | X14: the `block` clip, `sword_idle`'s three tracks with cell 11 (1.0 s, looping, step 1/60), and its entry in `_data` |
| `game/project.godot` | X15: `block` on physical K (75) and C (67), after `go_on` (`:96-100`); no earlier line moved |
| `game/ui/hud.tscn` | X16: the controls line (`:73`) gains "K block" after "J slash" |
| `game/content/giant_wood/spore.gd`, `game/content/level_4/arrow.gd` | X17: one header bullet each, and the `block_shot()` call before `take_hit()` (`spore.gd:91`, `arrow.gd:94`) |
| `game/tests/test_rudy_block.tscn`, `.gd`, `.gd.uid` | X18: new, BL1–BL12 |
| `game/tests/test_giant_wood.gd` | X18: MU11 and MU12, after MU6; the header says so |
| `game/tests/test_level_4.gd` | X18: AR14 and AR15, after AR6; the header says so |
| `game/tests/test_input_map_pin.gd`, `test_rudy_clips.gd`, `menu_test.gd` | X19: R15.6's re-pins, below. Each file's header says what Revision 15 changed |

Nothing else changed. In particular, none of these:
- `rudy.tscn`, the sheet or any frame;
- Main, the HUD's script, the save module or its format, the level list;
- `mushroom.gd`, `archer.gd`, `goblin.gd`, the scorpion or `dunes.tscn`;
- every level scene and route, and the walk test;
- `checks.gd` (its comment at `:885`, "which waits for step 4", is now stale and left as it is, as R15.4 says), and every other Rudy suite;
- `game/shaders/`, the wrapper or `teach/`.

## The block as built

As R15.3, line for line. Each row of its tick table was measured in the probe and is checked by BL1–BL12, MU11, MU12, AR14 or AR15.

- **When it is up.** On a tick when he is in PLAY, has the sword and shield, is on the floor, is not swinging, and `block` is held. It is decided after the turn and before his speed is set, so the tick that reads K is the tick it rises.
- **While it is up:** target speed 280 px/s at `run_accel` (93.33, 186.67, then 280); a fresh J starts no swing; a direction key still turns him, with M-01's hold, and the shield turns with him.
- **Ties.** K and J read on one tick from standing: the shield wins. K released and J read on one tick: the swing starts on that tick.
- **During a swing** it cannot rise; it rises on swing tick 18 if K is held (the slash pose on ticks 0–16, sword idle on 17).
- **A jump** lowers it on the takeoff tick. It never rises in the air, and rises on the tick after landing if K is still held (Q-07: no block in the air).
- **A hit, a fall, a respawn or the circle** lowers it. A hit takes the gear, so after one it cannot rise again until he has the sword.
- **The clip** is `block`, cell 11, CHAR-SWORD-BLOCK. Walking with the shield up shows the same frame.
- **`block_shot(travel)`** returns `_blocking and travel.x * facing < 0.0`. It changes nothing. The spore passes `Vector2(_direction, 0)`; the arrow its unit `_direction`. Either way the shot bursts.

## The gate, after the build and before the re-pins

`bash logs/shield-gate/run_all_r15.sh logs/shield-gate/build`, the whole bracket, after X13–X17 and one import (exit 0, no `ERROR:` or `WARNING:` line, `logs/shield-build/import_build.log`). `test_rudy_block` did not exist yet, so it did not run. It failed exactly as R15.1 says, and nothing else failed:
- `test_rudy_clips`: `RESULT FAIL: 51 checks, 3 failed`: check 7 (`extra block`), check 11 (`block has no frame rate in Revision 5's step table`) and the control line;
- `test_input_map_pin`: `RESULT FAIL: 4 checks, 1 failed`: P2 (`12 actions, not pinned: block`);
- `test_menu_title`: `RESULT FAIL: 9 checks, 1 failed, 123 frames`: TM2, whose lines show the new controls line;
- the starter: 2, 1 and 2, as designed.

Compared with the start rerun's summary, every other line was the same apart from the cost scripts' timings. That includes the pin (20 PASS, 953 ticks), states 99, edges 108 / 66, checks 141, `test_giant_wood` 20 and `test_level_4` 19 scratch and plain, and the walk test's lines on both runs. No forbidden line appeared. RF1–RF4 passed.

## The new checks and their mutations

After the gate, the staged test files (X18, X19) were copied in from the probe's candidate copy, where they had been written and run, and one import followed (exit 0, no `ERROR:` or `WARNING:` line, `logs/shield-build/import_final.log`). The worktree's `game/` then matched the candidate's file for file, `.godot/` aside.

**`test_rudy_block`** (`HOME=<this worktree's ../scratch-home> scripts/run-test.sh test_rudy_block.tscn 60`): `RESULT PASS: 12 checks, 0 failed, 792 frames`, the same plain. It runs on one Level 1 Main, BL1 to BL12 in order. Measured values it reads:
- **BL2:** the shield rises on the tick the sword is his, not the tick after: the pickup's signal fires before Rudy's tick.
- **BL8:** slashing on ticks 0–16, first up on tick 18.
- **BL9:** landed on tick 41, up on 42. **BL10:** landed on tick 37, up on 38.
- **BL11:** Rudy stands 20 px right of goblin A's turn (x 1920), facing it, with the shield up. Its touch comes within 600 ticks and is not blocked.

**MU11 and MU12** read MU3's fixture: the spore is hidden on tick 88 after launch, MU3's reach, in both. **AR14 and AR15** read AR3's place: the arrow travels along (−0.893, 0.451) and is hidden at about (4331.8, 759.9) on tick 67.

**Mutations,** each in its own copy of this worktree's `game/` and `scripts/` outside the repository (`/private/tmp/claude-501/s/217778646319/scratchpad/shield-mut-real/`), made by `logs/shield-gate/mutate.py` and run by `logs/shield-gate/run_mutation_r15.sh`, which runs the five suites that hold Revision 15's checks: `test_rudy_block`, `test_giant_wood`, `test_level_4`, `test_rudy_clips` and `test_input_map_pin`.

m0, the unchanged copy, passed all five (12, 22, 21, 51 and 4 PASS). Each of m1–m19 exited 1 on the checks R15.7 names, and on no other. The outputs are kept in `logs/shield-gate/mutations/m0`–`m19/`:

| # | Mutation | Failed |
|---|---|---|
| m1 | the block needs no gear | BL1, BL2, BL12 |
| m2 | full speed while blocking | BL2, BL4, BL5 |
| m3 | it rises only on a fresh press, not while held | BL2–BL11, then the abort for BL12; MU11, MU12, AR14, AR15 |
| m4 | `block` on K only | BL3, P2 |
| m5 | a swing can start while blocking | BL6, BL7 |
| m6 | a block can start during a swing | BL8 |
| m7 | a jump does not lower it on the takeoff tick | BL9 |
| m8 | blocking in the air | BL9, BL10 |
| m9 | a touch is blocked too (`take_hit()` ignored while blocking) | BL11 (no hurt in 600 ticks), then the abort for BL12; MU12, AR15 |
| m10 | no turn while blocking | BL5 |
| m11 | `block_shot()` ignores facing | MU12, AR15 |
| m12 | `block_shot()` never stops a shot | MU11, AR14 |
| m13 | `block_shot()`'s facing reversed | MU11, MU12, AR14, AR15 |
| m14 | the spore ignores `block_shot()` | MU11 |
| m15 | the arrow ignores `block_shot()` | AR14 |
| m16 | a blocked spore flies on instead of bursting | MU11 |
| m17 | the clip shows cell 9, not 11 | BL3–BL7; clips check 4 and the control line |
| m18 | `_pick_clip()` never returns `block` | BL3–BL7; clips check 7 and the control line |
| m19 | a blocked arrow flies on instead of bursting | AR14 |

The abort under m3 and m9 prints as `FAIL  setup: BL12 needs the touch BL11 waited for`: BL11 failed by name first. BL12 fails only under m1, because only the gear keeps the shield from rising again after a hit.

## The re-pins (R15.6), file by file

None is deleted, and no expected value is weakened.

| File | Row | What changed | Result alone, scratch `HOME` |
|---|---|---|---|
| `test_input_map_pin.gd` | P2 | `ADDED` gains `block` on K and C: twelve actions. P1, P3 and P4 are unchanged | 4 PASS |
| `test_rudy_clips.gd` | checks 7 and 11 | `CLIPS` gains `block`'s row (1.0 s, looping, one key at 0.0 to cell 11), so checks 2–4 also read its length, loop mode, key and visibility keys; `STEP_FPS` gains `block: 60`. Check 7 now names 14 clips, check 11 eleven one-key clips. The NEGATIVE lines still fail as designed | 51 PASS |
| `menu_test.gd` | `CONTROLS_LINE` (TM2) | "←/→ or A/D move · Space jump · J slash · K block · Esc pause · ↑/↓ and Enter choose" | 9 PASS, 123 frames |

## The final rerun

After the re-pins and the new checks (R15.8, step 8), on 2026-12-19. Before it, one import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line, `logs/shield-build/import_final.log`). Then, from this folder:
```bash
A10="$PWD" bash logs/shield-gate/run_all_r15.sh logs/shield-gate/final
bash logs/shield-gate/summarize.sh logs/shield-gate/final > logs/shield-gate/final_summary.txt
```
The order is the Level 3 session's:
- the real-folder pair brackets everything;
- the walk test runs twice under the scratch `HOME`;
- every other suite runs in the scratch form, `test_rudy_block` among them;
- the round trip, the dust config at `realtime` and the two cost scripts run alone;
- the scratch probe and `test_no_progress_anywhere`;
- then plain: `test_menu_end_card`, `test_real_folder_after`, the plain probe, `test_giant_wood`, `test_level_4` and `test_rudy_block`;
- the teaching projects;
- the tool checks.

The bracket opened at 00:11:31 and closed at 00:11:50, the times of `real_folder_before.txt` and `real_folder_after.txt`. Outputs, `status.txt` and both walk logs are in `logs/shield-gate/final/`, the summary in `logs/shield-gate/final_summary.txt`.

**What it showed:**
- **Exit status.** Every game test exited 0. The three solution checks exited 0. The three starter checks exited 1, as designed, each on its assertions: E1.2 and E1.3; E2.3; E3.2 and E3.3. Both self-tests and the three `--check`s exited 0.
- **Forbidden lines.** A grep of every output for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** I compared the summary line by line with the start rerun's (`logs/shield-start/summary.txt`). Every line is the same except the ones below, each as Revision 15 says, and the cost scripts' timings:

  | Output | Start (`c9dee6b3`) | Final |
  |---|---|---|
  | `test_giant_wood`, scratch and plain | 20 checks, 3430 frames | 22 checks, 3882 frames |
  | `test_level_4`, scratch and plain | 19 checks, 3051 frames | 21 checks, 3401 frames |
  | `test_rudy_block`, scratch and plain | — | 12 checks, 792 frames |

  The clips test (51), the input map (4) and the menu title (9 checks, 123 frames) are back at their start counts, now passing with the re-pins.
- **RF0–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends, and still is after the run.
- **GD4 and NP2.** GD4 found only `home_probe.txt`, and NP2 found nothing.

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play                          (both runs)
COUNTED: level_2: 931 ticks in play                          (both runs)
COUNTED: giant_wood: 1329 ticks in play                      (both runs)
COUNTED: level_4: 1205 ticks in play                         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 21 checks, 0 failed, 4787 frames                (both runs)
```
Every `COUNTED`, `EARLY`, `HITS` and `RESULT` line appears exactly twice, once per run, and each is the same as at the start.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
```

### The cost scripts

Both exited 0 in the bracket:
```
PASS  budget: 0.0044 ms per scorpion per frame (at most 0.0049) <= 0.05 ms, at 8 scorpions CHASING, view off
  effect_a           - game_off           +0.0067 ms  (round-mean ranges apart)
  effect_b           - game_off_running   -0.0003 ms  (round-mean ranges overlap: not told apart)
```
- Effect A is told apart from its control, +0.0067 ms, the same as at the start rerun.
- Effect B is not told apart from its running control. It goes both ways from run to run, as it did across the level sessions.
- Neither script loads a level, and neither has a blocking Rudy.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 21 checks, 0 failed, 4787 frames` each |
| `test_rudy_block.tscn 60`, scratch then plain | `RESULT PASS: 12 checks, 0 failed, 792 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 3882 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 21 checks, 0 failed, 3401 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 17 checks, 0 failed, 1479 frames` |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6 (842 frames), 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1488 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | budget PASS, 0.0044 ms per scorpion per frame (at most 0.0049) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0067 ms (ranges apart); effect_b − game_off_running −0.0003 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` | `counts: 11 stand-in` / `counts: 15 stand-in` / `counts: 20 stand-in`, exit 0 each |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/shield-gate/final/`):
- **`ERROR: N resources still in use at exit`**, 38 lines, with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it. The count moves from run to run: 42 at the start rerun and at the gate, with the same suite (`tint144`, `level_4`) showing it in one run and not the next. Both `test_rudy_block` runs show it, as most game tests do.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`. WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests (their fixtures' unreadable, newer and unwritable files), and **`WARNING: Exponent too high`** in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` line appears. The imports in `logs/shield-build/` have no `ERROR:`, `WARNING:` or forbidden line.

## How to play it

The author plays by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/modest-ptolemy-6e4dbe/fall-2026/shuai-z/play-home godot --path game
```
- **This worktree's `../play-home` was empty before the author's play**, so the title showed no Continue. New journey runs Level 1; Enter on each card goes on: Level 2, Level 3 (Giant Wood to the dunes), then Level 4.
- **The title's controls line** now reads "… J slash · K block · Esc pause …".

What to look at:
- **Level 1:** take the sword at x 2500 and hold K or C. The shield frame, the half-speed walk, a turn, a jump that lowers it, and J doing nothing while it is up.
- **Level 3, from the pickup at x 2300 to Mushroom B at 3100**, where the GDD teaches the block: face the mushroom with K held, and its spore bursts on the shield. With his back to it, it hits as before and the sword flies off.
- **Level 4's archers:** an arrow from the front bursts on the shield; from behind, it hits.
- **A goblin's touch** still hits through the shield.
- **The feel:** whether 280 px/s reads as half speed, and whether the frame reads as a block while walking (there is no stepping cycle, B7).

**In the main checkout, after the merge** (added by the main session), the same command uses that checkout's own folder, which does not exist yet and so holds no save:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home godot --path game
```

## How a level session uses the contract

This is the earlier handoffs' section, still true, with what this session learned added. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11, 14 and 15 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions for the author to look at before playing (Level 3 as one level's is `logs/l3one-build/mock_frames.py` in its worktree, `recursing-fermi-cc2587`; Level 4's is `logs/level4-mock/mock_frames.py` in `level-4-1fa5d7`; both untracked, like every log).
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death.
5. **Every suite in the bracket,** with the walk test twice.

**A new shot** (from Revision 15): a projectile that the shield should stop calls `rudy.block_shot(travel)` first, with its direction of travel, and `take_hit()` only if that returns false, as `spore.gd:91` and `arrow.gd:94` do. A hazard that the shield should not stop calls `take_hit()` alone. Either is the level's own file; `rudy.gd` does not change for it.

**What Level 2 learned:**
- **Probe before planning.** Run every suite on a throwaway copy with a stand-in level in the list (R6.1).
- **Give the probe's stand-in level at least one enemy that is not a scorpion,** such as a goblin.
- **Each worktree has its own scratch folder,** `../scratch-home`, beside its `assignment-10/`.
- **New things can reuse existing classes.** A subclass of `Goblin` is defeated by Rudy's sword with no change to Rudy. Main resets `Enemies`' children after a death, so a pickup that must come back belongs there.
- **Rudy's hearts have one writer.** `heal()` is the public way to add one.
- **Grey placeholders give no feel of play.** Draw the stand-ins before the author's first play (Revision 7).
- **Never give the author a play command under the tests' `../scratch-home`.** Use `../play-home`.
- **A rule that does nothing needs a sign** (Revision 8).
- **The stand-in self-test uses Level 2's module and manifest as its sample**, so it keeps working after the author's images replace Level 2's PNGs.

**What Level 3 learned:**
- **Level 2's prediction held exactly.** A level between two others re-pins the list rows (LV1, LV4) and TM7's "every level" fixture. Each fixture that crosses the cards it sits between needs one more card (R13.9's path, EC4's fixture).
- **Facts about Godot 4.7.2 found in that session:**
  1. **A `top_level` child is hidden when its parent is hidden.** `top_level` frees the transform, not the visibility.
  2. **On an `AnimatableBody2D` with `sync_to_physics`, set `position` and `rotation` in one assignment** (`transform = …`), or set only one.
  3. **Right after a test places Rudy, `is_on_floor()` still reports the tick before.** Wait one frame before waiting for him to land.
  4. **The waystone respawns Rudy at its `SpawnPoint`, 120 px right of the stone.**
- **Moving floors need no change to Rudy.** An `AnimatableBody2D` moved in `_physics_process` carries him through his own `move_and_slide()`.
- **Read a mutation's numbers, not only CAUGHT or MISSED.**

**What Level 4 learned:**
- **R10.3's prediction held, with one correction.** Appending a level after the last one re-pins the list rows, TM7, and every row that read the old last level's card or where its Enter led (R13.7, R14.4, R14.5, EC4). Checks that ran after such a row and started from the title it gave (EC3, EC5, EC6.1–EC6.4) need a printed fixture that starts a fresh Main on the title.
- **H6: once a level is a middle level, keep it a middle level.** The last card's rule lives in LW4 and LW5, which follow the list, so the next level appended does not re-pin those rows again.
- **A "follows" row can fail on its setup, not its own assertion.** The probe must read the abort line, not only the failed check IDs.
- **Main's single `Portal` can still be gated.** A subclass of `Portal` in the level's own folder holds the circle shut without touching Main (R11.1, P3).
- **One-way terrain and projectiles.** `intersect_shape()` returns one-way shapes too. To let a projectile pass them, find the shape's `CollisionShape2D` with `shape_find_owner()` and `shape_owner_get_owner()`, and read its `one_way_collision`.
- **A test that ends the level cannot check what comes after in the same Main.** COMPLETE ends play, so a rule after "the circle opens" needs its own fresh Main.
- **A guard on the setup turns a mutation's abort into a named failure.**
- **`make_placeholders.py` wants an origin strictly inside the canvas.**
- **Tune a route with a scratch walker and a step language,** and pick the middle of the window that works.
- **A second pickup needs no change to Main.** A second instance of `sword_pickup.tscn` under `Enemies` gives the sword by itself and comes back after a death through Main's reset of `Enemies` (Revision 12). Remember that `level_4_fresh()`-style helpers count the nodes under `Enemies`.
- **"I got up at the start" is usually M-11, not a bug.** Probe it before changing anything.
- **Aim a projectile at the player only within a range of angles** (Revision 13).
- **Run a pickup's own checks before any fixture that uses that pickup.** Find a node by name when a mutation may move it.

**What Revision 14 learned:**
- **A level can grow without a new scene system.** Moving a frozen scene's stretch into another scene, node for node, keeps its rules: the scorpion's code and the dunes stayed frozen, and DS1 ties the copy to the original by its seeds, places and ground. The frozen scene stays useful as a test stage, loaded by path.
- **Removing an id from the list is a bigger change than adding one.** Besides the list rows and the cards, it reaches the save tests (SG4, WR1, NW2), whose ids must be in the list to be written, and fixtures whose only completed level was that id (TM8, which then hid Continue).
- **A test that passes can stop testing anything.** NW2 still passed with `dunes`, because a record of an id outside the list is refused anyway; only reading found it.
- **A scene outside the list ends as the last level** (`next_path()` gives `""`), so rows that run on a stage read the last card's lines. That makes R14.4 and R14.5 independent of the list from now on.
- **Keep an id the tools know.** Renaming `giant_wood` would have made both art tools refuse its manifest, whose `level` must be in the list (J2).
- **A ray that starts inside a `WorldBoundaryShape2D`'s half-plane does not hit it** (`hit_from_inside` is false). DS1 can load the dunes and Giant Wood side by side, 4000 px apart in y, and cast the scorpion's own ray in each without either seeing the other's boundary.
- **A still quicksand pit reads as ground to the scorpion's ray.** DS1 compares the ground, so it also counts the pits and keeps them out of every territory.
- **Rename a variable with care in a long test.** A regex rename of `stand` to `second_stand` also changed two message strings and a comment; they were put back by hand.
- **Look at the art where the camera stops.** The camera stops at the bound, so art placed near it is cut; mock frames at the real camera positions show it.

**What Revision 15 learned:**
- **A new move can leave every old suite's count alone.** None of the earlier Rudy suites, routes or level checks presses K or C, so they pass unchanged and their counts are the evidence that nothing else of Rudy changed (B9). Put a new move's tests in a new suite, and add only the checks that need a level to that level's suite.
- **A state inside PLAY is cheaper than a new `Mode`.** Everything that reads `mode` or `can_be_touched()` (Main, goblins, scorpions, every test's `mode == PLAY` wait) treats a blocking Rudy as before (B3).
- **A query that changes nothing keeps one writer.** `block_shot()` only answers; `take_hit()` stays the one writer of hearts and gear, so a touch can never be blocked by accident (B5).
- **GDScript lambdas capture locals by value.** A lambda passed to `until()` cannot set an outer local: it sets its own copy. Put what it records in a `Dictionary` declared outside and set its entries.
- **`until()` checks its condition before its first wait.** After pressing a key, `await wait(1)` before anything that reads its effect, or the condition is read on the tick before the key was.
- **A pickup's signal fires before Rudy's tick.** On the tick he touches the sword, `equip_sword()` has already run when his `_physics_process()` decides the shield, so it rises on the tick the sword is his (BL2).
- **Know a goblin's patrol before standing in its way.** Goblin A on Level 1 patrols x 1500–1900; a touch test placed at 1955 waited forever. BL11 stands at its turn + 20, x 1920.
- **A guard still turns an abort into a named failure** (Level 4's lesson). Under m9, BL11 first aborted; it now fails by name and then aborts for BL12, which needs its touch.
- **Do not name a variable `floor`.** It shadows the built-in function, and Godot warns.

## Level 5, predicted

Not probed; its session's probe decides. With `level_5` appended after `level_4`:
- **re-pinned:** LV1 and LV4 (the list), and TM7: its fixture's "every level" gains `level_5`, and Continue then runs the last level, Level 5, so its expected value and its arrival check (`level_4_fresh()` today) change to Level 5's;
- **unchanged:** R13.7 and EC4, which read Level 3's card and lead to Level 4; R14.4 and R14.5, which read the stage, a scene outside the list, and end as the last level does whatever the list holds; `test_level_4`, which never presses Enter on Level 4's card; every row that reads Level 1's or Level 2's card; SG4, WR1 and NW2;
- **follows the list, no re-pin:** LW4 and LW5. The walk test then has 26 checks;
- **unchanged by the block:** `test_rudy_block` plays on Level 1 and never reaches a circle; the controls line names no level;
- **Rudy can block from Level 5's first tick,** since he carries the sword in from the pickup. Level 5's shield guards are unchanged (R10.2). A shot Level 5 adds is blockable only if it calls `block_shot()` (above);
- **unknown until probed:** whether Level 5 needs an X item for Main, as R10.3 warns (the avalanche's scrolling screen, a vertical follow on the slope).

## The main session's check, 2026-12-19

Claude Code wrote this section in the main session, after the author asked it to check the merged commit and draft the updates ("检查并起草", "check and draft"). The Level 4 session had merged it, and checked each of the three commits before its merge with its own rerun scripts (its hand-over note, and the untracked logs in its worktree). This is the main session's own check of the result. Its scripts and logs are outside the repository and are not committed.

**Scope.** Every file the three commits change falls under the revision that names it:
- `CHANGE-BRIEF.md` only gains Revisions 11–15 at its end; no earlier line changes;
- `game/shaders/`, `teach/`, `scripts/`, the scorpion's files, `dunes.tscn`, Main, `hud.gd`, the save module, Level 1, Level 2, the goblin, both tools and the walk test are unchanged;
- `rudy.gd`, `rudy_look.gd`, `rudy_animations.tres`, `project.godot`, `hud.tscn`, `spore.gd` and `arrow.gd` change only in `a7994213`, which changes exactly the 17 files of R15.4's X13–X19. In `rudy.gd` only two existing lines change, the walk speed and the swing's condition, and each reads as before while `_blocking` is false;
- outside their own folders and tests, `c90413de` and `c9dee6b3` change only `levels.gd`.

**A clean copy.** `git archive a7994213` of this folder was unpacked into a scratch folder, so no uncommitted file from any worktree could help it, and put in a throwaway git repository to show what an import adds:

| Check | Result |
|---|---|
| Import of `game`, `teach/solution`, `teach/starter` | exit 0 each, no `ERROR`; `git status --short` shows nothing outside `logs/` and `../scratch-home/`, before and after every suite |
| The walk test, twice under the copy's scratch `HOME` and once plain | `RESULT PASS: 21 checks, 0 failed, 4787 frames` each; `COUNTED:` 734, 931, 1329, 1205 each time |
| `test_rudy_block`, scratch and plain | `RESULT PASS: 12 checks, 0 failed, 792 frames` each |
| `test_giant_wood`, scratch and plain | `RESULT PASS: 22 checks, 0 failed, 3882 frames` each |
| `test_level_4`, scratch and plain | `RESULT PASS: 21 checks, 0 failed, 3401 frames` each |
| `test_level_2`, scratch and plain | `RESULT PASS: 17 checks, 0 failed, 1479 frames` each |
| Every other suite in `CLAUDE.md`'s list, in the bracket | the counts of "Every test, with its result" above: clips 51, states 99, edges 108 and 66, pin 20, checks 141, input map 4, R13 9 PASS in 1150 frames, R14 6 in 842, the end card 9 in 1488; the audit's digest `3793a39b…` |
| The teaching projects | solution 3 of 3 on each exercise; starter fails 2, 1 and 2, on assertions |
| `make_placeholders.py --self-test`; `draw_stand_ins.py --self-test`; `draw_stand_ins.py --check` on `level_2`, `giant_wood` and `level_4`; `make_placeholders.py --check` on all three manifests | all exit 0; `counts: 11 stand-in`, `counts: 15 stand-in` and `counts: 20 stand-in` |
| Forbidden lines | none. The `ERROR:` lines are only "resources still in use at exit" (54) and WR6's `level_9` line (2) |
| Costs | scorpions 0.0049 ms (at most 0.0061) against 0.05; effect A +0.0071 ms, ranges apart; effect B +0.0011 ms, ranges overlap |
| The author's real save | unchanged at both ends, `99dac845…389402` |

**The merge** was the Level 4 session's, on the author's word, before this check. This check found nothing to undo.

## What the next run may rely on

- **The block**, as "The block as built" says, with `is_blocking()` and `block_shot(travel)` as Rudy's public reads. `enum Mode`, `can_be_touched()` and `take_hit()` are unchanged.
- **`test_rudy_block`**: 12 PASS, 792 frames, scratch and plain. **`test_giant_wood`**: 22 PASS, 3882 frames. **`test_level_4`**: 21 PASS, 3401 frames. Each of m1–m19 fails its named checks.
- **Every earlier Rudy suite** at its old count: clips 51, states 99 (6933 ticks), edges 108 (6517) and 66 (642), pin 20 (953), checks 141.
- **The walk test**: 21 PASS, with Level 1 734, Level 2 931, Giant Wood 1329 and Level 4 1205 on both runs.
- **The input map**: twelve actions, `block` last, on K and C.
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it). The main session updated `CLAUDE.md` for this list, and for the two older lists it chains to, after its check (its history line says so). Level 3 as one level's handoff (`git show c9dee6b3:fall-2026/shuai-z/assignment-10/HANDOFF.md`) lists what was already stale; this adds:
- **"Input map"** (`CLAUDE.md:63-69`): add `block` K/C; "pins all eleven" becomes twelve; "No action is added" becomes "One action is added, `block` (Revision 15)". The `project.godot` range becomes `:31-100`.
- **Every `rudy.gd` line number in `CLAUDE.md` has moved,** because the header gained the Block paragraph. At `c9dee6b3` → now: `enum Mode` `:41` → `:50`; `var mode` `:83` → `:95`; `can_be_touched()` `:113` → `:126`; `heal()` `:133` → `:157`; `take_hit()` `:144` → `:168`; `bounce()` `:175` → `:200`; `play_clip()` `:109` → `:122` and `:252` → `:286`; `_swing()` `:258` → `:292`; `_pick_clip()` `:310` → `:344`. New: `is_blocking()` `:138`, `block_shot()` `:145`. "One authority"'s rows for facing, the flash and the hitbox cite lines that moved the same way; read them again.
- **"Rudy's state machine"** (`:70`): the block, a state inside PLAY (`_blocking`, `is_blocking()`), and `_pick_clip()`'s `block`.
- **"Rudy's public API"** (`:71`): add `is_blocking()` and `block_shot(travel)`.
- **"`heal()`"** (`:72`): "the only change to `rudy.gd` since Assignment 7" is no longer true: the block is the second (Revision 15).
- **Giant Wood's spore bullet** (`:93`): a spore asks `block_shot()` first. The same for Level 4's arrow, wherever its bullet goes.
- **"Clips"** (`:107`): "Unchanged" becomes "one clip added, `block` (Revision 15)", 14 in all.
- **"One authority":** a row for "whether the shield is up": `Rudy`, in `_physics_process()`; shots read it only through `block_shot()`.
- **The test list:** `test_rudy_block.tscn 60`, 12 PASS, in the bracket under the scratch `HOME` and plain after; `test_giant_wood` 22 (MU11, MU12 added); `test_level_4` 21 (AR14, AR15 added).
- **The re-pin blocks:** add "Revision 15's re-pins": P2, clips checks 7 and 11, and `CONTROLS_LINE` (TM2).
- **"Out of scope":** "how Rudy moves …" and "the effects, clips and animations" stay, with "except the block (Revision 15)"; "The input map" becomes "The input map, except `block` (Revision 15)".
- **"Unconfirmed":** the block in play, as below.
- **The play command** for this worktree is the one above. The main checkout's stays as `CLAUDE.md` gives it.

**Not in this session's footprint, for later documents:** R15.0 changes pitch ledger item 6 from dropped to changed, with a `FRICTIONAL.md` entry. Neither file was touched here; that is for the main session's final documents.

## For the sound work

- **A block sound,** SFX-BLOCK (`../assignment-8/pitch/GDD.md:343`), designed and not built (B6, D6). The place for it is the shot's branch where `block_shot()` returned true, in `spore.gd` and `arrow.gd`, or one `Sfx.play(&"block")` inside Rudy if `block_shot()` were allowed to change something, which it is not today. Either needs a dated revision first. MU11 and AR14 count hurt sounds, not other sounds, so they would not re-pin.
- **A heal sound** (from Level 2). The GDD's sound table (`../assignment-8/pitch/GDD.md:336-355`) needs a row for it, say SFX-HEAL, and `game/systems/audio/sfx.gd` an entry. Then `health_pack.gd` plays it in place of `Sfx.play(&"pickup")`. That change re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1 does not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Level 3 and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second stand; a new pickup sound would re-pin it too.
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`). A sound on SHOOTING's first tick, when the arrow leaves, would be the place for it.

## What is unverified

- **The block in play.** The author played it once and found no problem. No window was opened in this session, and no test judges these; they rest on that play:
  - whether the frame reads as a block, standing and walking;
  - whether 280 px/s feels like half speed, and whether the turn feels right with the shield up;
  - whether K and C are comfortable beside J and X;
  - whether a spore or an arrow bursting at the shield reads as "blocked" with no sound (B6).
- **Walking off a ledge with the shield up** and **walking into the circle with it up** are not reached by a check (R15.3): the first rests on the on-the-floor condition BL9 and BL10 check, the second on `celebrate()` lowering it.
- **The controls line's width** was measured once in the probe (1112 px, 1132 with the outline, of 1920), not in a window.
- **Level 6's bolts and beam** may use `block_shot()` (R15.0); nothing is built for them.
- **The cost scripts** ran once each in the bracket. Neither loads a level with a blocking Rudy.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
- **Level 5's prediction,** above, is not probed.
