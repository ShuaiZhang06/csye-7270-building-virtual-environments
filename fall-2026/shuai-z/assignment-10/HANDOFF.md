# HANDOFF — Run 6b: the level-walk test

Claude Code (Claude Opus 5.5) wrote this at the end of Run 6b, on 2026-12-15.

**The task.** `CHANGE-BRIEF.md` section 9, "The level contract": the test that walks any level in the list, built as Revision 5, R5.3 and R5.4 say. Run 6a, the placeholder-art script, was committed as `a38c3847`; its handoff is in git: `git show a38c3847:fall-2026/shuai-z/assignment-10/HANDOFF.md`.

**The author's words:** "跑 Run 6b" ("run Run 6b"). The walk requires no death, and hits are only printed (R5.3, the author's choice).

**Nothing was committed.**

**The count fix, after the author's gate** ("先修计数", "fix the count first"). The section "The count fix" below gives the cause, the change and its runs; the rest of this file is updated for it.

**Every test passes** with Run 6a's counts, plus the new walk test's 11 checks. No test fails on purpose. The starter's teaching checks fail by design.

## The start of the run

Everything in Run 6a's "The final rerun" was rerun before any edit, in its bracket and forms, with 6a's self-test once:
- every game test exited 0 with Run 6a's counts and frame counts;
- RF1–RF4 passed on the author's `progress.json` (`168 99dac845…389402`);
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, on assertions;
- the self-test exited 0;
- no current log had a forbidden line. The only match under `logs/` was in `gamemut_test_menu_title_60fps.log`, the author's own mutation log from an earlier gate, not one of this run's.

## Files changed

`git status --short` after `godot --headless --path game --import > logs/run6b_import.log 2>&1` (exit 0, no `ERROR:` or `WARNING:` line):
```
?? game/tests/level_routes/
?? game/tests/test_level_walk.gd
?? game/tests/test_level_walk.gd.uid
?? game/tests/test_level_walk.tscn
?? logs/
?? sessions/approval-run6b.txt
?? ../scratch-home/
```
- **`game/tests/test_level_walk.gd`**, new: the walk test. It extends `res://tests/menu_test.gd`. Its header comment is the reference for what each check reads.
- **`game/tests/test_level_walk.tscn`**, new: one `Node`, `TestLevelWalk`, with that script.
- **`game/tests/test_level_walk.gd.uid`**, new: made by the import.
- **`game/tests/level_routes/level_1.json`** and **`dunes.json`**, new: the two routes.
- **`HANDOFF.md`**: this file.
- **Outside the repository:** `../scratch-home/save-tests/level-walk/`, which the test empties at the start of every run and saves into.
- **Logs** (untracked): `logs/run6b_import.log`, `logs/run6b_selftest.txt`, `logs/run6b_probe_scratch.txt`, `logs/run6b_probe_plain.txt` and `logs/run6b_starter_e*.txt` (the wrapper's console output for those runs).

No game file, existing test, setting, input-map entry, shader, wrapper, `teach/` file, `tools/` file, `export_presets.cfg`, `CHANGE-BRIEF.md` or `CLAUDE.md` changed. `sessions/approval-run6b.txt` is the author's.

## What the walk test does, as built

```
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300
```
One process, under the scratch `HOME`, inside the real-folder bracket.

1. **Its save.** It empties `../scratch-home/save-tests/level-walk/` and sets the save path there with `Progress.use_path()`, printing both as `FIXTURE:` lines. It checks that `load_progress()` returns MISSING.
2. **LW0, one check:** `Levels.ids()` is not empty, and every id has a valid route file, `res://tests/level_routes/<id>.json`. A missing file fails, naming the id; it is never skipped.
3. **LW1.\<id\>:** each scene in the list is instanced off-tree and freed. It must have `StartPoint` (Marker2D), `Bounds/Right` (Node2D), `Enemies` (a Node whose every child has `reset()`), `Waystone`, `Portal` and `SwordPickup`, of the classes Main casts them to.
4. **The real chain:** a Main on the title over Level 1 (`Main.level_path ""`, `title_shown false`, printed as a `FIXTURE:`). Enter is sent only after it checks that New journey has the focus.
5. **For each id, in list order:**
   - **LW2:** the route is played from the level's opening. It fails on a death (Main DYING), on a step's `limit`, or on the route's `max_ticks`. Every step prints a `STEP` line: Rudy's x and y, hearts, mode, `on_floor`, Main's state, and each enemy's x (with a scorpion's state). Then a `HITS:` line gives the hurt sounds and the hearts at the circle. **Hits are not asserted.**
   - **LW3:** the save file's `best_seconds` equals the test's own count of ticks in play for that Main ÷ 60. The card's time line must be `Time X s · Best X s · New best`, with X = ticks ÷ 60 at two decimals.
     - **How it counts:** per Main instance, as R14 does, on every physics tick that Main is PLAYING or DYING (S10).
     - **Which Mains it counts:** every `Main` among the root's children, not only `current_scene`. So a fresh Main is counted from its first tick in play, as a Main reached by the chain is.
     - **What it prints:** `COUNTED: <id>: <n> ticks in play`, then `EARLY: <id>: <k> of them before this Main was current_scene`. Here k is 0 after a reload, and normally 1 on a fresh Main that starts in play.
   - **LW4:** the card's lines are exactly `Level complete`, that line, and `Press Enter to go on`, or `Press Enter to return to the title` on the last id.
   - **LW5:** Enter on the card leads to the next id's scene, in PLAYING, with 3 hearts and no title. After the last id, it leads to the title over Level 1 with New journey focused.
   - **A level that fails** (LW1, its route or LW2) gets "not reached" on its remaining checks. The next id then starts on a fresh Main, printed as a `FIXTURE:`, so each level gets its own verdict.
6. **Its count** is 1 + 5 per level: today 11.

**What it reads:** section 2's rows, plus Rudy's `is_on_floor()` (R5.3). It never calls a handler, never emits `pressed`, and never reads a member whose name starts with `_`. Every key event carries both `keycode` and `physical_keycode` (the base's `key()`).

### The routes

A route is `{"level", "about", "max_ticks", "steps"}`. Every key is required and no other key is allowed. Each step is `{"keys": [...], "until": {...}, "limit": n}`; `limit` may be left out, and is then 600.

| Field | Rule |
|---|---|
| `level` | the file's own id |
| `about` | one sentence: what the route does, for the next reader |
| `max_ticks` | a whole number > 0, the most frames the whole route may take |
| `keys` | any of `A`, `D`, `W`, `SPACE`, `J`, `X`, `LEFT`, `RIGHT`, `UP`; may be empty. Never Esc, Enter or an F-key |
| `until` | one or more of `x_at_least`, `x_at_most` (Rudy's x), `ticks` (frames since the step began), `on_floor` (`true` or `false`), `complete` (`true`: Main COMPLETE). Every condition given must hold |

- **Holding.** A step holds exactly its keys: it presses keys that were not held and releases keys that it drops. A key held from one step into the next is **not pressed again**, so a second jump needs a step without SPACE in between (the routes use `D` alone until `on_floor`).
- **Success.** The walk succeeds the moment Main is COMPLETE, whatever step it is on.
- **The two routes:**
  - **`level_1.json`**, `max_ticks` 1800, 22 steps. Hold D. Jump (D+SPACE for 3 frames, then D until `on_floor`) at x ≥ 905, 1560, 3200, 4190, 5030, 5550 and 6290. Then D until `complete`.
  - **`dunes.json`**, `max_ticks` 1200, 14 steps. Jump over scorpion A at x ≥ 1120. Jump over B at x ≥ 2720, then again at once over C. Jump over D at x ≥ 3660, then again at once over the gap. Then D until `complete`.
- **Both routes passed on their first run.** Neither needed a death or a change to the game, the scorpion or the conditions.

## The walk test: both runs

These two runs are from before the count fix, so they print no `EARLY:` line. The two runs after it are in "The count fix".

Both runs used the command above, inside the bracket. **Both printed the same ticks for each level:** Level 1 734 and the dunes 481, both times. The second run's log is `logs/game_test_level_walk_60fps.log` (the first run's log was overwritten by it, and its lines below are copied from the earlier read):

| Run | Level 1 | Dunes | Result |
|---|---|---|---|
| 1 | `COUNTED: level_1: 734 ticks in play`; LW2 after 734 frames of the route, 0 hits | `COUNTED: dunes: 481 ticks in play`; LW2 after 476 frames of the route, 0 hits | `RESULT PASS: 11 checks, 0 failed, 1514 frames` |
| 2 | the same | the same | `RESULT PASS: 11 checks, 0 failed, 1514 frames` |

**The dunes' 5 extra ticks** are the ticks in play after the reload into the dunes and before the route's first frame. S10 counts from the first tick in play, so they belong in the level's time.

The second run's checks:
```
PASS  LW0 the level list is not empty, and every id has a valid route file  (ids ["level_1", "dunes"]; problems [])
PASS  LW1.level_1 level_1's scene has StartPoint, Bounds/Right, Enemies, Waystone, Portal and SwordPickup, of the types Main casts them to  (res://content/level_1/level_1.tscn: all present)
PASS  LW1.dunes dunes's scene has StartPoint, Bounds/Right, Enemies, Waystone, Portal and SwordPickup, of the types Main casts them to  (res://content/dunes/dunes.tscn: all present)
FIXTURE: Main on the title over Level 1 (Main.level_path "", title_shown false)
HITS: level_1: 0 hurt sounds; hearts at the circle 3
PASS  LW2.level_1 level_1: the route reaches the teleport circle from the opening with 3 hearts, with no death  (COMPLETE after 734 frames of the route (max 1800), on step 21 of 22; 0 hits, hearts 3)
PASS  LW3.level_1 level_1: the saved best equals this test's ticks / 60, and the card's time line is Time X s · Best X s · New best  (734 ticks; file best 12.2333333333333, ticks / 60 = 12.2333333333333; time line Time 12.23 s · Best 12.23 s · New best, expected Time 12.23 s · Best 12.23 s · New best)
PASS  LW4.level_1 level_1: the card's lines are Level complete, the time line, and the go-on line  (lines ["Level complete", "Time 12.23 s · Best 12.23 s · New best", "Press Enter to go on"]; expected ["Level complete", "Time 12.23 s · Best 12.23 s · New best", "Press Enter to go on"])
PASS  LW5.level_1 level_1: Enter on its card leads to dunes, in play, with 3 hearts and no title  (level res://content/dunes/dunes.tscn (expected res://content/dunes/dunes.tscn), state PLAYING, title false, hearts 3)
HITS: dunes: 0 hurt sounds; hearts at the circle 3
PASS  LW2.dunes dunes: the route reaches the teleport circle from the opening with 3 hearts, with no death  (COMPLETE after 476 frames of the route (max 1200), on step 13 of 14; 0 hits, hearts 3)
PASS  LW3.dunes dunes: the saved best equals this test's ticks / 60, and the card's time line is Time X s · Best X s · New best  (481 ticks; file best 8.01666666666667, ticks / 60 = 8.01666666666667; time line Time 8.02 s · Best 8.02 s · New best, expected Time 8.02 s · Best 8.02 s · New best)
PASS  LW4.dunes dunes: the card's lines are Level complete, the time line, and the return-to-title line  (lines ["Level complete", "Time 8.02 s · Best 8.02 s · New best", "Press Enter to return to the title"]; expected ["Level complete", "Time 8.02 s · Best 8.02 s · New best", "Press Enter to return to the title"])
PASS  LW5.dunes dunes, the last level: Enter on its card returns to the title over Level 1, New journey focused  (level res://content/level_1/level_1.tscn, state TITLE, title true, focus New journey)
RESULT PASS: 11 checks, 0 failed, 1514 frames
```

**Mutations were not run in this session.** R5.5 gives them to the author's gate, in a copy outside the repository:
- the dunes without `Portal`;
- the dunes' route without its jump;
- Enter on a card replaying the level;
- a third list entry with no route file;
- the two Enter lines swapped.

## The count fix

**What the gate found.** The author broke Level 1's route in a copy outside the repository, so Rudy died at x 4502. The dunes then ran on a fresh Main and walked with 0 hits, but failed LW3 and LW4:
- the test printed `COUNTED: dunes: 477 ticks in play`;
- Main had saved 478 ticks (`file best 7.96666666666667`).

The same happened when Enter replayed Level 1. Reached by the chain, both sides gave 481.

**Why the first tick was missed.** Only `game/tests/test_level_walk.gd` was read for this; no shared helper changed.
- `fresh_main()` calls `start_main()` (`scorpion_rule_test.gd:56-63`). That queues the new Main with `get_tree().root.add_child.call_deferred(main)`, awaits `process_frame`, and only then sets `get_tree().current_scene = main`.
- With `title_shown` true, Main is PLAYING from its `_ready()`. Main's `_physics_process` counts `PLAYING or DYING` from its first physics tick in the tree (`main.gd:167-169`).
- Godot runs a frame's physics ticks before its process step. So Main's first tick in the tree came before the `process_frame` after which the helper set `current_scene`.
- The walk test's counter counted only `get_tree().current_scene`. On that tick, `current_scene` was still the test node, so the tick was lost: one short.
- A reload (`follow_reload`, after Enter on a card) sets `current_scene` as it adds the new Main, so nothing was lost there.
- The order of the two physics callbacks is not the cause. The test node is the root's child before any Main, so its `_physics_process` runs first in every tick, and both reach the same verdict on that tick's state.
- **This is a reading of the code, not a measurement on the failing case.** No run in this session reached a fresh Main in play, because both routes pass. The new `EARLY:` line is there so the author's mutation can show it: it should print `EARLY: dunes: 1 …`, and LW3 should pass with the saved count.

**The change, in `test_level_walk.gd` only:**
- `_physics_process` now loops over `get_tree().root.get_children()` and counts every `Main` that is in the tree, ready, and PLAYING or DYING, under its own instance id.
- A second dictionary, `_early_of`, counts the ticks on which that Main was not yet `current_scene`. They are printed as the `EARLY:` line after `COUNTED:`.
- LW3's expected value and its exact comparison (`best == t / 60.0` and the time line) are unchanged.
- No member whose name starts with `_` is read on Main; only `Main.state`, the tree and instance ids.

**Its runs** (under the scratch `HOME`, inside the bracket):
```
./scripts/run-test.sh test_real_folder_before.tscn 60                                                                 # exit 0, RESULT PASS: 3 checks, 0 failed
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300   # twice, exit 0 both
./scripts/run-test.sh test_real_folder_after.tscn 60                                                                  # exit 0, RESULT PASS: 3 checks, 0 failed
```
Each walk run printed:
```
COUNTED: level_1: 734 ticks in play
EARLY: level_1: 0 of them before this Main was current_scene
COUNTED: dunes: 481 ticks in play
EARLY: dunes: 0 of them before this Main was current_scene
RESULT PASS: 11 checks, 0 failed, 1514 frames
```
- **Against the earlier runs:** the same COUNTED lines.
  - Level 1's 0 is expected: its Main started on the title, and was `current_scene` long before New journey put it in play.
  - The dunes' 0 is expected: their Main came by a reload.
- **The bracket:** RF1, RF3 and RF4 passed on the author's `progress.json`, `168 99dac845…389402`, before and after.
- **Error lines:** no forbidden line in either walk log. Their only `ERROR:`/`WARNING:` lines are `5 resources still in use at exit` and `15`, then `18`, `ObjectDB instances were leaked at exit`.
- **Not rerun:** the other suites. The fix touches only this test.

## The final rerun

This section is from before the count fix; only the walk test was rerun after it (above).

**The order:**
1. Import (exit 0) and `git status --short` (above).
2. `./scripts/run-test.sh test_real_folder_before.tscn 60`.
3. The walk test, twice, in the scratch form (above).
4. Every suite and the audit as `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60` (the audit and `checks.tscn` with `300`), as parallel calls. Run dust config also ran at `realtime`, and round trip write then read ran in one call, in that order.
5. `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone, scratch form.
6. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
7. Plain `./scripts/run-test.sh test_menu_end_card.tscn 60`, then `./scripts/run-test.sh test_real_folder_after.tscn 60`, then `./scripts/run-test.sh test_user_dir_probe.gd 60`.
8. `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_emerge.tscn 60`, likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`; then the same three with `GODOT_PROJECT=teach/starter`.
9. `python3 -I tools/make_placeholders.py --self-test > logs/run6b_selftest.txt 2>&1`, once.

**Exit status:**
- every game test exited 0;
- the three solution checks exited 0, and the three starter checks exited non-zero, as designed;
- the self-test exited 0.

**Forbidden lines:** a grep of every current `logs/game_*`, `solution_*` and `starter_*` log, and of `run6b_import.log`, for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**. The only files under `logs/` that match are older ones:
- the author's `gamemut_test_menu_title_60fps.log`;
- the two kept Run 3b gate logs in `logs/gate-run3b/`, from before Run 4's re-pin.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
...
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
```

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| **`test_level_walk.tscn 60 300`** (new), twice | `RESULT PASS: 11 checks, 0 failed, 1514 frames` each; Level 1 734 ticks, dunes 481, both runs |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS, `all checks passed` |
| run dust config at 60 and realtime | `PASS  test_run_dust_config: 0 failure(s)` each |
| run dust state | 14 PASS, `all checks passed` |
| input map | `RESULT PASS: 4 checks, 0 failed` |
| level flow | `RESULT PASS: 5 checks, 0 failed, 496 frames` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3, each `RESULT PASS`; frames 125, 89, 110, 808, 136, 395, 777, 518, 412, 652, 241, 1822, 972, 842, 396 |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` (unchanged) |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | `RESULT PASS: 1 checks`, then `RESULT PASS: 2 checks` |
| guard | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), each `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), each `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1307 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | `FORM: scratch HOME`, then `FORM: real HOME; this run writes nothing`; `RESULT PASS: 3 checks, 0 failed` each |
| `test_no_progress_anywhere` | `PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])`, `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0046 ms per scorpion per frame (at most 0.0049) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0075 ms; effect_b − game_off_running +0.0041 ms; effect_b − game_off +0.0043 ms; each "round-mean ranges overlap: not told apart" |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL: 3 checks, 2 failed` (E1.2, E1.3) / `1 failed` (E2.3) / `2 failed` (E3.2, E3.3), each on an assertion, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS`, 24 `PASS` lines, the same six sample SHA-256s as Run 6a; `game/ listed after: 472 files; changed, added or removed: []` |

**Against Run 6a:**
- **Counts:** every count and frame count matches.
- **The self-test's listing of `game/`:** 472 files, against 6a's 467. The 5 new files are this run's: the test's `.gd`, `.tscn` and `.uid`, and the two routes. 6a's handoff said its runs printed "25 PASS lines"; its own pasted output, like this run's, has 24 lines that start with `PASS`, followed by `self-test: PASS`.
- **The costs move between runs, as at every gate:**
  - the scorpions' 0.0046 ms is still under a tenth of the 0.05 ms budget;
  - effect A's ranges overlapped this time, where Run 6a's were apart. This is one run, not three fresh processes.

## `ERROR:` and `WARNING:` lines, and what they mean

- **`ERROR: N resources still in use at exit`** (N from 2 to 8), with `WARNING: N ObjectDB instances were leaked at exit`: exit-time noise, as at every earlier gate. The wrapper does not match it. The walk test's log has `5 resources` and `15 ObjectDB instances`, and no other `ERROR:` or `WARNING:` line.
- **`ERROR: Progress.record: level_9 is not in the level list`**, in `test_save_write`: WR6 checks it on purpose.
- **`WARNING: Progress: …`**, in the save tests: the save module's warnings for the corrupt, newer and unwritable fixtures those tests set up (S5–S8).
- **`WARNING: Exponent too high`**, in `test_save_read`: RD2.16's out-of-range number fixture, as at every gate since Run 2a.
- **`logs/run6b_import.log`** has no `ERROR:` line.

No other `ERROR:` line appears in any current log.

## How a level session uses the contract

For a session building one level, `<id>`, in its own worktree (brief D6; R5.4). A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`;
- its route, `game/tests/level_routes/<id>.json`.

It touches no other level's files and does not change the walk test or `tools/`.

**The placeholder art (from Run 6a):**
1. **Put the level in the list.** Add `<id>` to `game/app/levels.gd`'s `LIST`, where the brief's order says (R5.4, decision 7). The script refuses a manifest whose `level` is not in the list.
2. **Write the manifest**, `game/content/<id>/art/placeholders.json`:
   ```json
   {"format": "walker-rudy.placeholders", "version": 1, "level": "<id>",
    "assets": [{"name": "ENEMY-BEETLE-WALK-A", "kind": "ENEMY", "game_size": [179, 141],
                "density": 2, "origin": [179, 269], "shape": "ellipse"}]}
   ```
   - **One row per image.** Its `name` is the file name your real image will have.
   - **Size:** start from the nearest Level 1 asset (brief R5.1):

     | Like | Texture px | Density |
     |---|---|---|
     | goblin | 358×282 | 2 |
     | Rudy | 410×386 | 2 |
     | waystone | 212×248 | 2 |
     | portal | 624×196 | 2 |
     | pickup | 184×186 | 2 |
     | spikes | 236×152 | 2 |
     | a full-screen backdrop | 1920 or 2046 × 1080 | 1 |

     `game_size` is texture px ÷ density.
   - **Ground tiles:** a tile's texture width must be a multiple of 32 px, for example 448×676 at density 2, not Level 1's 440.
   - **Another size:** give the one-line reason in your own `HANDOFF.md`, since the manifest takes no extra keys.
   - **`origin`:** the point your `Sprite2D`'s offset is set from: the soles for a character or enemy, the middle for a pickup. Set the offset from it once; it stays right when the real image arrives.
3. **Run the script** from the assignment folder:
   `python3 tools/make_placeholders.py game/content/<id>/art/placeholders.json`. It must exit 0, with every row `written`.
   - Keep its printed table, with the versions and each file's SHA-256, for your `HANDOFF.md`.
   - Running it again is safe: unchanged files stay as they are, and it never overwrites a file that differs from its placeholder.
4. **Import once:** `godot --headless --path game --import`.
5. **Mipmaps** (R5.2, the author's choice). Set `mipmaps/generate=true` in the `.import` file of every placeholder of kind ENEMY, PROP, CHAR, or ENV other than a `backdrop`; leave backdrops false. Then import once more.
   - This matches Level 1's sprites and ground tile; its full-screen pictures leave mipmaps off.
   - Check it with `grep -L "mipmaps/generate=true" game/content/<id>/art/*.png.import`: the list should hold only the backdrops.
6. **Use the PNGs in your scene** by path, as Level 1 uses its art.
7. **What to commit:** the manifest, the PNGs and their `.png.import` files. Then `git status --short` must show nothing else new from the art. The script, `tools/`, is not yours to change; a new shape, kind or rule needs a dated revision of the brief first.

**When the author's real image arrives:**
1. Save it as PNG, RGBA, at exactly the placeholder's texture size, under the same name, over the placeholder. A JPEG must be converted first.
2. Run `python3 tools/make_placeholders.py --check game/content/<id>/art/placeholders.json`. It must exit 0, with that row `replaced`. It fails, naming the asset, on the wrong size, RGB, a JPEG or a missing file.
3. Import once. The `.import` file should stay as it is, uid and mipmaps included; that is unverified until the first replacement, so read `git diff` on it then.
4. Rerunning the generator afterwards reports `replaced, kept` and leaves the image alone.

**The walk test (from Run 6b):**
1. **The list entry and the route file go together.** Once `<id>` is in `game/app/levels.gd`'s list, the walk test fails LW0, naming `<id>`, until `game/tests/level_routes/<id>.json` exists and is valid. The test never skips a level.
2. **The six nodes LW1 needs**, at the root of your level scene, with these names and classes (Main reads them, `main.gd:95-97`, `:117-120`, `:264`, `:281`):

   | Node | Class |
   |---|---|
   | `StartPoint` | `Marker2D`: Rudy's opening position |
   | `Bounds/Right` | `Node2D`: the level's right bound, as in Level 1 and the dunes |
   | `Enemies` | any `Node`; every child must have `reset()`, which Main calls after a death |
   | `Waystone` | `Waystone`, as Level 1 and the dunes have it |
   | `Portal` | `Portal`: the teleport circle; reaching it completes the level |
   | `SwordPickup` | `SwordPickup` |

   Copy these nodes from `dunes.tscn`, which already passes LW1.

3. **Write the route**, `game/tests/level_routes/<id>.json`, by the rules in "The routes" above. Copy the shape of `dunes.json`:
   - `level` is `<id>`;
   - `about` says in one sentence what the route does: where it jumps, and why;
   - `max_ticks` leaves room above what the route needs: today 1800 for Level 1's 734 and 1200 for the dunes' 476;
   - the steps hold D, jump with `{"keys": ["D", "SPACE"], "until": {"ticks": 3}}`, then `{"keys": ["D"], "until": {"on_floor": true}, "limit": 90}`, and end with `{"keys": ["D"], "until": {"complete": true}, "limit": 300}`.

   The keys and conditions in "The routes" are all there are. A new key, a new condition kind, or any change to `test_level_walk.gd` needs a dated revision of the brief first (R5.3, decision 5).
4. **Tune it from the log.** Run the walk test (step 5) and read its `STEP` lines in `logs/game_test_level_walk_60fps.log`. Each prints Rudy's x and y, hearts, mode, `on_floor`, Main's state and the enemies' x. When a step fails, the failure names the step, its frame count and where Rudy was. Move the jump's `x_at_least` earlier or later, or add a second jump at once after landing, as the dunes' route does over scorpion C and the gap.
   - **The route must reach the circle with no death.** Hits are printed (`HITS:`) and not asserted; whether they are fair is judged in play.
   - **If your level cannot be walked without a death** using these keys and conditions, stop and report it. Do not change the walk test, the conditions, another level, or the scorpion to get through.
5. **Run it** inside the real-folder bracket, under the scratch `HOME`:
   ```
   ./scripts/run-test.sh test_real_folder_before.tscn 60
   HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300
   ...every other suite, as listed above...
   ./scripts/run-test.sh test_real_folder_after.tscn 60
   ```
   - Run it twice. The `COUNTED:` lines must give the same ticks for every level both times. An `EARLY:` count above 0 is normal only on a level that started on a fresh Main (a `FIXTURE:` line says so).
   - The test walks the whole list from the title, so a list of three levels takes Level 1, your level and the dunes in turn. Its count becomes 1 + 5 × (number of levels).
6. **Done means:**
   - LW0–LW5 pass for every id, with `RESULT PASS: <1 + 5n> checks, 0 failed`;
   - every other suite keeps its count, with no forbidden line;
   - RF1–RF4 pass on the author's save, unchanged.

   **If your level goes right after Level 1**, Level 1's card now leads to it. R13.6, R13.9, L2, `checks.gd:425`, L3 and R13.4 then fail on purpose. Re-pin them only after a dated revision of the brief says so, and never delete them (section 9; R5.4). LW5 follows the list and needs no re-pin.

## What the next run may rely on

- **The walk test** (`test_level_walk.tscn`), as above: 11 PASS today, the same ticks on every run (Level 1 734, dunes 481). It runs in the scratch form with a 300 s timeout, inside the bracket.
- **The two routes** reach both circles with 0 hits and 3 hearts.
- **The tool:** `tools/make_placeholders.py`, unchanged since `a38c3847`. Its self-test exits 0 and leaves `game/` unchanged (now 472 files, by SHA-256).
- **The game is as Run 5 left it:** every documented test passes in its bracket with Run 6a's counts, and the author's save is unchanged (`99dac845…389402`).
- **The level contract is complete** (section 9; Revision 5): the level list, the save keyed by id, the end-card chain, the placeholder script and the walk test. Level sessions may start once the author commits this run.

## What is unverified

- **The walk test's mutations.** It was not run against a broken level, route or chain in this session; R5.5 leaves that to the author's gate. That it catches each case is so far only an expectation.
- **The count fix on a fresh Main.** The fallback path, a fresh Main after a failed level, is not reached while both routes pass, so this session never ran it after the fix. That the dunes now count 478 there, matching Main's save and printing `EARLY: dunes: 1`, is reasoned from the code (see "The count fix"). It is not measured until the author's mutation reruns it.
- **A third level.** The walk was run only on today's two-level list. Its handling of a middle level ran only as code paths that today's passing walk does not reach.
- **How the routes play.** No one has watched them; a route that passes with 0 hits says nothing about fun or fairness (the author's HUMAN CHECK).
- **Same bytes on another machine, a real image over a placeholder, mipmaps in play, placeholders in the game:** as in Run 6a, all still unverified.
- **The cost scripts** ran once each, not in three fresh processes.
