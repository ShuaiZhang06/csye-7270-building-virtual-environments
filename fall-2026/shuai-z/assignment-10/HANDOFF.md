# HANDOFF — Run 3b: the end-card chain (D4, M6)

Written by Claude Code (Claude Opus 5.5) at the end of Run 3b, 2026-12-14. The task is `CHANGE-BRIEF.md` section 9, Run 3, part 3b under Revision 2 (decisions D, E and F). The author's words were "跑 Run 3b" ("run Run 3b"), after Run 3a was committed in `a42c423b`. Run 3a's handoff is in git: `git show a42c423b:fall-2026/shuai-z/assignment-10/HANDOFF.md`. **Nothing was committed, and Run 4 was not started.**

**No earlier test file changed in 3b.** The failing set is exactly both of R2.3's tables, with one note on how `checks.gd` stops: see "One difference in wording" below.

## The start of the run
Everything 3a's "What 3b may rely on" lists was rerun before any edit, inside the real-folder bracket:
- `test_real_folder_before` (plain form);
- the suites (scratch form);
- the plain-form `test_user_dir_probe.gd 60`;
- `test_no_progress_anywhere`;
- `test_real_folder_after` (plain form).

The results were these:

- **Exactly the four tests under 3a's "Tests that fail on purpose" failed,** each as written there:
  - `checks` failed with 129 PASS and 12 FAIL, the same 12 lines;
  - invulnerable tint failed with `FAIL  setup: Enter starts play` at 30, 60 and 144 fps, 5 PASS each;
  - run dust state failed with D2–D11, D13 and D14, while D1 and D12 passed;
  - R1 failed with R1.1–R1.3.
- **Everything else passed with 3a's counts:**
  - clips 51, states 99, edges 108 and 66, pin 20;
  - slash sparks `0 failure(s)` and 14, run dust config `0 failure(s)` (60 and realtime);
  - input map 4, level flow 5, R2–R15 as before;
  - the audit `3793a39b…`;
  - the save tests 5, 20, 3, 6 and 3, the round trip 1 then 2, the guard 4;
  - the 2b tests 4, 2, 5 and 2;
  - the probe 8, menu title 9, menu pause 7;
  - `test_user_dir_probe` 3 in each form, NP2, RF3 and RF4;
  - cost: scorpions 0.0044 ms (at most 0.0047); effects A +0.0062 ms and B +0.0018/+0.0017 ms.

Those logs were overwritten by the final rerun. The counts above are as read with Grep at the time.

## Files changed

| File | Change |
|---|---|
| `game/app/main.gd` | See below |
| `game/ui/hud.gd` | `_go_on` is replaced by `_time` (`EndCard/Lines/Time`) and `_enter_hint` (`EndCard/Lines/Hint`). `show_end_card(duration, lines: PackedStringArray, save_warning := "")` sets Time from `lines[0]` and Hint from `lines[1]`. The S7 line is handled as before |
| `game/ui/hud.tscn` | Decision E. `EndCard/Lines` is now `Title`, `Time` (new Label, 36 px, outline 10), `Hint` and `SaveWarning`, still last. `Hint`'s default text is now "Press Enter to go on". `GoOn` is removed |
| `game/tests/test_menu_end_card.{gd,tscn}` | **New.** EC1–EC6, extending `menu_test.gd` |
| `game/tests/test_menu_end_card.gd.uid` | **Created by the import**; it should be committed |

**`main.gd`:**
- **Enter on a card** (`restart`, read only while `_end_card_shown`, as before) now calls `_go_on_from_card()`:
  - `next := Levels.next_path(level_path)`;
  - when `next` is `""`, it sets `title_shown = false` and `level_path = ""`, the same path as the pause menu's Title;
  - otherwise it sets `level_path = next`;
  - then it calls `_restart()`.
- **`go_on`** is unchanged: still only on Level 1's card (`level_path == ""`), with its destination from `Levels.next_path`.
- **Decision D.** `_on_portal_reached()` keeps `var result := Progress.record(id, _play_ticks)` and builds `_card_lines = _end_card_lines(id, _play_ticks, result)`.
- **Decision F**, in `_end_card_lines()`:
  - the time line is `"Time %.2f s" % (ticks / 60)`;
  - `" · Best %.2f s"` is added with `Progress.best_seconds(id)`, read after the save, only when `result` is WRITTEN, NOT_BETTER or FAILED and the level has a best;
  - `" · New best"` is added only for WRITTEN;
  - the Enter line is "Press Enter to return to the title" when `Levels.next_path(level_path) == ""`, else "Press Enter to go on".

  So a run with no save path (DISABLED), a newer file (BLOCKED) or no load (NOT_LOADED) shows the time alone.
- The class's doc comment says the same.

`Progress`, `Levels`, `SystemKeys`, the input map, Rudy, the scorpion, the dunes and every earlier test file are unchanged.

**`git status --short` after the import:**
```
 M game/app/main.gd
 M game/ui/hud.gd
 M game/ui/hud.tscn
?? game/tests/test_menu_end_card.gd
?? game/tests/test_menu_end_card.gd.uid
?? game/tests/test_menu_end_card.tscn
?? logs/
?? sessions/approval-run3b.txt
?? ../scratch-home/
```

## The new test

`test_menu_end_card` follows the test contract:
- its key events carry both codes;
- it checks the focus before every Enter: `(none)` on a card, `New journey` on the title; it never activates Quit;
- every save path is under `scratch-home/save-tests/menu-end-card*` and printed as a `FIXTURE:`;
- its expected strings are copied from decision F, and every time comes from ticks the test counts itself.

**One fix during the run, in the new test only.** The first run failed EC4: the test counted 27 ticks and the card showed 0.52 s, which is 31 ticks.
- **The cause.** `save_game_test.gd` counts ticks on `main`. After Enter reloads the scene, `main` still points to the old Main until `follow_reload()` hands over the new one, so the new Main's first ticks in play went uncounted.
- **The fix.** The new test overrides `_physics_process` to count on the current scene's Main, falling back to `main`.
- After the fix, EC4's count is 31 and the card shows 0.52 s. No game code changed for it.

`HOME=…scratch-home ./scripts/run-test.sh test_menu_end_card.tscn 60` (final; `…` is `/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home`)
```
PASS  EC2 a first completion of Level 1 shows Level complete, its time and best with New best, and Press Enter to go on  (28 ticks; card ["Level complete", "Time 0.47 s · Best 0.47 s · New best", "Press Enter to go on"]; file best 0.46666666666667)
PASS  EC1 Enter on Level 1's card goes on to the dunes, in play: no title, 3 hearts, no gear, four BURIED scorpions  (level res://content/dunes/dunes.tscn, state PLAYING, Rudy PLAY, title false, hearts 3, gear NONE; all four BURIED at their starts)
PASS  EC4 the dunes' card says Press Enter to return to the title, and Enter there gives the title over Level 1 with New journey focused  (31 ticks; card ["Level complete", "Time 0.52 s · Best 0.52 s · New best", "Press Enter to return to the title"]; then level res://content/level_1/level_1.tscn (level_path "", title_shown false), state TITLE, focus New journey)
PASS  EC3 a slower second run of Level 1 shows its time and the first best, with no New best; the file keeps the first best  (113 ticks after 28; card ["Level complete", "Time 1.88 s · Best 0.47 s", "Press Enter to go on"]; file best 0.46666666666667)
PASS  EC5 → (go_on) on Level 1's card still goes on to the dunes, in play  (level res://content/dunes/dunes.tscn, state PLAYING, title false, hearts 3)
PASS  EC6.1 with no save path, the card's time line is the time alone  (no path, 27 ticks: ["Level complete", "Time 0.45 s", "Press Enter to go on"])
PASS  EC6.2 with a newer file, the time line is the time alone, and the file is unchanged  (newer, 28 ticks: ["Level complete", "Time 0.47 s", "Press Enter to go on"], sha256 3bd12c6b…dddd68 -> 3bd12c6b…dddd68)
PASS  EC6.3 a failed write over an older best shows the time and the older best, no New best, and S7's line last  (failed over a best, 28 ticks: ["Level complete", "Time 0.47 s · Best 12.65 s", "Press Enter to go on", "Progress could not be saved."], sha256 1e4f4bde…886684 -> 1e4f4bde…886684)
PASS  EC6.4 a failed write with no best shows the time alone, and S7's line last  (failed with no best, 28 ticks: ["Level complete", "Time 0.47 s", "Press Enter to go on", "Progress could not be saved."])
RESULT PASS: 9 checks, 0 failed, 1307 frames
```
It ran twice in the final rerun, once in each HOME form: scratch first, then plain inside the bracket. Each gave `RESULT PASS: 9 checks, 0 failed, 1307 frames`.
- **EC6.1** runs first, before any `use_path()`. The log shows `FIXTURE: no save path set; Progress.saving_enabled() false`.
- **EC6.3's failure is forced by a fixture:** a folder named `progress.json.tmp` beside a valid save holding `level_1: 12.65`, so the temporary file cannot be opened. The save is unchanged byte for byte.
- **EC6.4** uses a folder that does not exist, as GU1 does.

## The final rerun

**The order:**
1. `./scripts/run-test.sh test_real_folder_before.tscn 60`.
2. Every suite in the scratch-HOME form, plus `test_menu_end_card` in that form.
3. The two cost scripts, each alone.
4. `test_user_dir_probe` (scratch), then `test_no_progress_anywhere` (scratch).
5. `./scripts/run-test.sh test_menu_end_card.tscn 60`, plain form.
6. `./scripts/run-test.sh test_real_folder_after.tscn 60`.
7. `./scripts/run-test.sh test_user_dir_probe.gd 60`, plain form.

A Grep of `logs/game_*.log` for `SHADER ERROR|Failed loading resource|couldn't resolve track|run-test.sh: FAILED` found **no match**. `SCRIPT ERROR` appears in exactly two logs, `checks` and R14, both of which R2.3 predicts.

### Tests that pass

| Test | Result |
|---|---|
| `test_real_folder_before` | `RESULT PASS: 3 checks, 0 failed` |
| clips / states / edges 60 / edges 30 / pin | 51 / 99 / 108 / 66 / 20, each `RESULT PASS` |
| slash sparks config / state | `0 failure(s)` / `all checks passed`, 14 |
| run dust config at 60 and realtime | `0 failure(s)` each |
| input map | `RESULT PASS: 4 checks, 0 failed` |
| R2–R12, R15 | 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 3: each `RESULT PASS` with Run 2b's frame counts |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` |
| levels list / read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3 |
| round trip write, then read | 1, then 2 |
| guard | 4 |
| 2b: best / pause / title | 4 / 2 / 5 |
| probe / menu title / menu pause | 8 / 9 / 7 |
| `test_menu_end_card`, both forms | `RESULT PASS: 9 checks, 0 failed, 1307 frames` |
| `test_user_dir_probe.gd`, scratch then plain | `RESULT PASS: 3 checks, 0 failed` each (plain: `FORM: real HOME; this run writes nothing`) |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0045) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0066 ms; effect_b − game_off_running +0.0014 ms; effect_b − game_off +0.0007 ms |
| `test_no_progress_anywhere` | `PASS  NP2 … (found [])`, `RESULT PASS: 2 checks, 0 failed` |
| `test_real_folder_after` | `PASS  RF3 … (0 files; changes [])`, `PASS  RF4 … ([])`, `RESULT PASS: 3 checks, 0 failed` |

### Tests that fail on purpose, by R2.3's tables

#### Table "After 3a" (unchanged from Run 3a, except in `checks.gd`)

**`checks.tscn 60 300`.** Now 59 PASS and 1 FAIL, ending `1 check(s) FAILED`. After the SCRIPT ERROR at `:140`, two of 3a's twelve rows ran and ten did not:

| 3a row | In 3b |
|---|---|
| `:1168`, `:1173` (new input) | **did not run.** `_run_2d` stops at `SCRIPT ERROR: Invalid access to property or key 'global_position' on a base object of type 'previously freed'.  at: _run_2d (res://tests/checks.gd:1149)`, after `_start_level` failed at `:140` |
| `:1222` (new input) | **ran and failed:** `FAIL  Enter starts play under the same music: it does not start again  (starts 1)` |
| `:1241`, `:1256`, `:1260`, `:1280`, `:1301` ×2, `:1313`, `:1319`, `:1325` (follows) | **did not run.** `_run_3` stops at `SCRIPT ERROR: Cannot call method 'get_node' on a null value.  at: _run_3 (res://tests/checks.gd:1229)` |

**`invulnerable_tint_checks.tscn` at 30, 60 and 144.**
- Each log fails with `FAIL  setup: Enter starts play` (the assertion at `:194`; new input).
- A1, A2, A14, A3 and A4 pass, 5 PASS each.

**`test_run_dust_state.tscn 60`: 2 PASS (D1, D12) and 12 FAIL.**
- **D2** (new input): `FAIL  D2 play started, standing 30 ticks: condition and emitting false every tick  (30 ticks, condition 0, emitting 0, state TITLE)`.
- **D3, D7, D5, D6, D8, D9, D10, D13, D14, D4 and D11** (follows) fail exactly as in Run 3a's handoff, each because Rudy stays `WAITING`.

**`test_scorpion_r01_buried.tscn 60`** (new input): `RESULT FAIL: 3 checks, 3 failed, 133 frames`.
- `FAIL  R1.1 … (BURIED on 23 of 120 ticks, title false, Rudy HURT 8.0 px away, hearts 3 -> 1, hurt +2, stomp +0, Space and J pressed)`
- `FAIL  R1.2 … (ripple shown on 47, body hidden on 23 of 120 ticks)`
- `FAIL  R1.3 … (Rudy in play from sample -1 after Enter; A then )`

#### Table "After 3b"

**`checks.gd:425` (re-pinned): passes, as R2.3 expects.** `PASS  Enter on the end card plays the level again  (restart requests 1)`. It counts restart requests only, so Run 4 must make it check where Enter leads.

**`checks.gd` from `:431` on (follows): SCRIPT ERROR.**
- The log shows `ERROR: Node not found: "Level1/Waystone"`, then `SCRIPT ERROR: Invalid access to property or key 'activated' on a base object of type 'Nil'.  at: _start_level (res://tests/checks.gd:140)`, called from `_run_1b` at `:431`.
- `_start_level` builds a dunes Main from the static `Main.level_path`.
- The same error repeats from each later `_start_level` call (`_run_1c :465`, `_run_1d :691`, `_run_2b :892`, `_run_2c :1018`, `_run_2d :1144`, `_run_3 :1212`, `_run_5 :1348`). Each part then stops at its next access to `Level1`, at `:435`, `:469`, `:694`, `:865`, `:901`, `:1029`, `:1149` and `:1229`. In all there are 9 SCRIPT ERRORs at `:140` and 9 at other lines, counting `:1578` and `:1708`.

**`test_level_flow_pin.tscn 60`: `RESULT FAIL: 4 checks, 3 failed, 434 frames`.** L5 and L4 pass.

| Row | Kind | What the log shows |
|---|---|---|
| L1 | re-pinned | `FAIL  L1 Level 1's end card shows exactly its three lines  (lines ["Level complete", "Time 1.72 s", "Press Enter to go on"])` |
| L3 | re-pinned | `FAIL  L3 Enter on the card plays Level 1 again  (new Main, Level 1 false, state PLAYING, title false, Rudy PLAY, hearts 3, gear NONE)` |
| L2 | follows | stops early: `FAIL  setup: Rudy did not reach the teleport circle (x 5080.0)`, at the dunes' right bound |

**`test_scorpion_r13_go_on.tscn 60`: `RESULT FAIL: 4 checks, 3 failed, 782 frames`.** R13.1 and R13.2 pass.

| Row | Kind | What the log shows |
|---|---|---|
| R13.3 | re-pinned | `FAIL  R13.3 Level 1's end card shows the go_on line under its two lines  (lines ["Level complete", "Time 2.55 s", "Press Enter to go on"])` |
| R13.4 | re-pinned | `FAIL  R13.4 Enter on Level 1's card still plays Level 1 again  (level res://content/dunes/dunes.tscn, state PLAYING, title false, hearts 3)` |
| R13.5, R13.6, R13.8, R13.9 | follows | stop early: `FAIL  setup: the end card did not show (state PLAYING)` |
| R13.7 | re-pinned | does not run, for the same reason |

**`test_scorpion_r14_flow.tscn 60`: `RESULT FAIL: 5 checks, 3 failed, 679 frames`.** R14.1–R14.3 pass.

| Row | Kind | What the log shows |
|---|---|---|
| R14.4 | re-pinned | `FAIL  R14.4 the teleport circle shows the end card, with its two lines  (state COMPLETE, Rudy CELEBRATING, lines ["Level complete", "Time 4.77 s", "Press Enter to return to the title"])` |
| R14.5 | re-pinned | `FAIL  R14.5 Enter on the card plays the stretch again, from its start  (level res://content/level_1/level_1.tscn, state TITLE, title true, Rudy at (300.0, 840.0), hearts 3, gear NONE, checkpoint start)` |
| R14.6 | follows | **SCRIPT ERROR:** `Invalid access to property or key 'state' on a base object of type 'null instance'.  at: s_name (res://tests/scorpion_rule_test.gd:126)`. `scorpion("ScorpionA")` returns null on Level 1. The error repeats on every polled frame, 242 times, then `FAIL  setup: A did not wake while Rudy walked right (state )` |

**`test_save_game_unwritable.tscn 60`: `RESULT FAIL: 2 checks, 1 failed, 176 frames`.** GU1 passes, with the card `["Level complete", "Time 0.45 s", "Press Enter to go on", "Progress could not be saved."]`.

| Row | Kind | What the log shows |
|---|---|---|
| GU2 | re-pinned | `FAIL  GU2 S8: the game stays playable: Enter on the card plays Level 1 again, in play  (state PLAYING, Rudy PLAY, hearts 3, level res://content/dunes/dunes.tscn)` |

**R2.3's "still passing" list holds:**
- `checks.gd:72-73` ("hud.tscn has its nodes" passes);
- TT5;
- GU1, SG1 and TT4;
- L4, L5, R11, R12, `test_rudy_edges`, `test_slash_sparks_state` and the costs.

**The next run's start must check:**
- the nine tests above fail exactly as written here: `checks`, tint ×3, run dust state, R1, level flow, R13, R14 and save game unwritable;
- every other test passes.

### One difference in wording, for the author to judge
R2.3's row for `checks.gd` from `:431` says "Nothing after it runs". In fact the checks driver goes on to each later part. Each part fails at its own `_start_level`, but assertions that do not need `Level1` still run, and they all pass:
- `every frame in frames.json is in Rudy's look…`;
- the four Music and SFX checks at the start of `_run_3`;
- `the music starts from the top under the title`;
- `Esc does nothing on the title`;
- `the game opens with the debug line hidden`;
- `every file the scenes, resources and scripts name by a res:// path is in the project`.

One 3a row also still runs: `:1222`, which fails exactly as in 3a.

So the count is 59 PASS and 1 FAIL, not a run that stops at `:431`. No assertion outside R2.3's tables fails, and `:1222` fails as its 3a row says. This handoff reports the difference rather than treating it as a different row.

## `ERROR:` lines, and what they mean
- **`ERROR: N resources still in use at exit`**, with the ObjectDB leak warning, as at every earlier gate.
- **`ERROR: Progress.record: level_9 is not in the level list`** (WR6, on purpose).
- **`ERROR: Node not found: "Level1/Waystone"` / `"Level1"` / `"Level1/Hazards"`** in `checks`. These are the `get_node` errors behind the expected SCRIPT ERRORs above.
- **In the new test:** Progress's `push_warning`s for the newer file, the failed writes, and the cannot-open of `progress.json.tmp`. All three are expected.

## What Run 4 may rely on
- **Main's flow.** Enter on a card goes to `Levels.next_path(level_path)`. After the last level it goes to the title over Level 1, with `title_shown = false` and `level_path = ""`. `go_on` is unchanged.
- **Decision F's lines,** as the new test pins them:
  - `Time %.2f s`;
  - ` · Best %.2f s` and ` · New best` per F;
  - `Press Enter to go on` and `Press Enter to return to the title`;
  - S7's line last.

  With no save path, as in L1, R13.3, R13.7 and R14.4, the card is `["Level complete", "Time <t> s", <Enter line>]`.
- **Run 4's re-pins** are exactly R2.3's "What Run 4 does" column:
  - `checks.gd:425`: Enter goes to the dunes, with `Main.level_path` now the dunes' scene;
  - `_start_level()` sets `Main.level_path = ""`, printed as a fixture;
  - L1, L3; the L2 fixture;
  - R13.3, R13.4, R13.7; the R13.5 fixture;
  - R14.4, R14.5; the R14.6 fixture;
  - GU2;
  - the Enter-key taps in `checks.gd:1163` and `:1220`, `invulnerable_tint_checks.gd:192` and `test_run_dust_state.gd:100`;
  - R1's W in place of Space.

  For the card-line pins, the time can come from the test's own tick count. The new test's `_physics_process` shows how to count across a reload.
- **Tests to rerun at Run 4's start:** everything in "The final rerun" above, in the same bracket, including `test_menu_end_card` in both forms.

## What is unverified
- **A real launch.** None of these has been seen on screen or with a real save at launch:
  - the card's look, with the new 36 px `Time` line;
  - the chain through a real `user://progress.json`;
  - "New best" against a save loaded at launch.

  The author's human check: `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --path game`.
- **No mutation runs of EC1–EC6.** For example, nobody has checked that EC3 fails when "New best" is shown on NOT_BETTER, or EC6.3 when Best is dropped on FAILED.
- **A death inside a timed run** is still not timed by any test.
- **The cost scripts** ran once each, not in three fresh processes.
- **The teaching projects** (`teach/solution`, `teach/starter`) were not run. Nothing in `teach/` changed.
- **Quit, and Web-only behaviour** (F10), remain untested.
