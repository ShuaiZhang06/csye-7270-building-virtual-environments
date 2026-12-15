# Run 3 plan: the menus (3a) and the end-card chain (3b)

Nothing is edited yet. The start gate passed, and the list of assertions that will fail is longer than section 7's, so it needs your brief revision before 3a starts.

## 0. The start gate (done)

I imported once (`git status --short` showed nothing new) and reran every test `HANDOFF.md` lists. Every run exited 0.

| Test | Result |
|---|---|
| `test_real_folder_before` (real HOME) | 3 PASS, 0 files |
| Levels list, save read, newer, write, unwritable | 5, 20, 3, 6, 3 |
| Round trip: write, then read | 1, then 2 |
| Save guard | 4 |
| HOME probe, real and scratch HOME | 3 each |
| Input-map pin | 4 |
| Level-flow pin | 5 |
| `checks.tscn 60 300` | 141 PASS, "all checks passed" |
| The four 2b tests (best, pause, title, unwritable) | 4, 2, 5, 2 |
| `test_no_progress_anywhere` | 2 |
| R1–R15 | 57 |
| The audit | digest `3793a39b6d0533e388e9a8d72abb973856f16193` |
| `test_real_folder_after` (real HOME) | 3 PASS: RF3 0 files, 0 changes; RF4 passed |

- No log in `logs/` has a `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource`, `couldn't resolve track` or `run-test.sh: FAILED` line.
- The only `ERROR:` lines are "N resources still in use at exit" and WR6's own `push_error`, as in Run 2b.
- Two Bash forms were refused, so I won't use them: a `$pipestatus` check, and `setopt`. To keep long logs out of the reply, I used `… > /dev/null 2>&1 && echo "exit 0" || echo "NONZERO EXIT"`, then read the log's RESULT and FAIL lines.

## 1. The five facts

**I could not settle any of them by reading.** This folder has neither the engine source nor the class reference. The closest evidence I could read is indirect:
- R12 passes, so a key event sent with `Input.parse_input_event` does reach `_unhandled_input` in a headless run (`scorpion_debug.gd:34`).
- `system_keys.gd:8-9` says SystemKeys reads key state "so the checks can press them with `Input.action_press`".

Neither shows how a Button behaves. So, before any change to Main or the HUD, 3a adds one probe, `game/tests/probe_menu_input.{gd,tscn}`. It builds its own Buttons and observes their `pressed` signal through a counter it connects; it never emits a signal. It checks:

| # | Fact | What the probe does |
|---|---|---|
| P0 | (context) | Prints the default events of `ui_accept`, `ui_up`, `ui_down`, `ui_left`, `ui_right`, `ui_cancel` and `ui_focus_next` |
| P1 | 1 | Focuses a Button, then sends `Input.action_press("ui_accept")` and `("restart")` and releases them. Expects 0 presses |
| P2 | 2 | Sends Enter, then Space, as `InputEventKey` through `parse_input_event`. Expects 1 press each |
| P3 | 3 | Sends a press, waits 3 frames, sends the release. Records whether `pressed` comes on the press frame or the release frame |
| P4 | 4 | With the tree paused: a Button with `process_mode` ALWAYS, focused by `grab_focus.call_deferred()`, gets Enter. A Button that inherits its process mode, as control, does not |
| P5 | 5 | `ClassDB.class_has_property("Control", "accessibility_name")`; sets it and reads it back |
| P6 | (safety) | On a vertical stack of three equal-width Buttons, → and ← leave the focus where it is. R13.1 sends → on the title, and a jump to Quit followed by Enter would close the game |
| P7 | (safety) | Hiding a focused Button's container clears `gui_get_focus_owner()` |

**What stops the run:**
- If P2 or P4 fails, I stop and report.
- If P5 fails, I stop before M7 and report.
- If P3 shows that a Button acts on the **press**:
  - F6 would break. Space would unpause during the input flush, before that frame's physics tick, so `is_action_just_pressed("jump")` would be true on Rudy's next tick.
  - New journey started with Space would also make Rudy jump.
  - The fallback, for you to approve now or refuse: the HUD waits until `ui_accept` is no longer held before it acts.
  - If it acts on the **release**, no fallback is needed, and play starts one frame later than Enter does now. No test counts that frame: TT2 counts only ticks in PLAYING.

## 2. Design decisions

**How Enter reaches the menus.** I agree with your reading:
- The title starts play only through the focused button's `ui_accept`.
- `main.gd:143`, the line that reads `restart` on the title, is deleted.
- No code path keeps `Input.action_press("restart")` working on the title. If Main still read it there, Enter with Quit focused would start play and also quit.

**How the pause menu gets input while the tree is paused:**
- `Hud/Paused` gets `process_mode = ALWAYS` in `hud.tscn` (P4 checks this).
- SystemKeys does not change. Esc still calls `Main.toggle_pause()`, so Esc again resumes.
- Resume calls the same `toggle_pause()`, so there is one resume path.
- Esc is also `ui_cancel`, which a Button ignores.

**When Continue's visibility is decided.** In the same deferred call as the load warning: `_show_load_warning()` becomes `_show_title_menu()`, which sets the warning and Continue's visibility. This avoids Run 2b's trap. New journey comes first and is always visible, so the focus does not depend on that timing. That this order holds at a real launch stays unverified (your human check, as in Run 2b).

**The rest:**

| Topic | Plan |
|---|---|
| Focus (F7) | `show_title()` focuses New journey and `show_paused(true)` focuses Resume, both with `grab_focus.call_deferred()`. On activation the HUD releases focus, so Space during the title's 0.35 s fade cannot press New journey again. Every handler acts only in its own state (New journey and Continue only in TITLE) |
| Continue (M3) | Visible only when some level **in the list** is completed. It starts the first id in `Levels.ids()` with no best time, or the last level if all have one, with `title_shown = true`. Level 1 maps to `level_path = ""` |
| Restart level and Title (M5) | Each first calls `toggle_pause()` if the tree is paused. Restart level then calls `_restart()`. Title sets `title_shown = false` and `level_path = ""`, then calls `_restart()`. When Main is not the current scene, as in `checks.tscn`, `_restart()` emits `restart_requested` as it does today, with the statics already set and the tree unpaused. No test presses either button there |
| Music | Restart level and Title leave the music playing; `_exit_tree()` ends the pause dip, as now |
| Quit | `get_tree().quit()`. It is hidden on both menus when `OS.has_feature("web")`. **No test activates it.** Every new test checks the focus owner before each Enter or Space, and aborts without sending the key if Quit has focus. Quitting by keyboard and the Web hiding are your human check and unverified |
| Labels and `accessibility_name` (M7) | Set in `hud.tscn` on each Button, equal to its text. Every menu line stays a `Label` |

**For you to decide:**

| # | Decision | My proposal |
|---|---|---|
| A | The title's controls line | Reuse `Title/Hint` (now "Press Enter to start") with the text `"←/→ or A/D move · Space jump · J slash · Esc pause · ↑/↓ and Enter choose"`. The buttons go in `Title/Menu`. This keeps `checks.gd:72` and TT5 passing. The other way, a new `Title/Controls` node, fails `checks.gd:72` |
| B | A save whose only completed id is not in the level list (written by a later build) | Continue is hidden |
| C | Focus at the ends of a menu | No wrap: ↑ on the first button and ↓ on the last do nothing |
| D | (3b) Main needs to know whether the save wrote | Main keeps `Progress.record()`'s return value, to know when it is a new best |
| E | (3b) The end card's nodes | `EndCard/Lines` becomes `Title`, `Time` (new), `Hint` (reused, so `checks.gd:73` still passes) and `SaveWarning` (still last). `GoOn` is removed. The `go_on` code stays: still only on Level 1's card, with the destination from the level list |
| F | (3b) M6's exact strings | See below |

**F, M6's strings:**
- Line 1: `Level complete`.
- Line 2: `Time 0.95 s · Best 0.95 s · New best`.
  - The time is `"%.2f" % (ticks / 60.0)`; the best is `Progress.best_seconds(id)` read after `record()`.
  - "New best" is appended to line 2, and only when `record()` returned WRITTEN.
- Line 3: `Press Enter to go on`, or on the last level `Press Enter to return to the title`.
- Line 4 (last), only when the write failed: S7's line, `Progress could not be saved.`

When Progress saved nothing:

| Case | Line 2 |
|---|---|
| No path (a test with no save path, S9) | `Time X s` only: no Best and no New best |
| Newer file (S6) | `Time X s` only. S6's line on the title already said this session will not be saved |
| Failed write (S7) | `Time X s · Best Y s` if an older best exists, else `Time X s`. Never New best. S7's line comes last |

## 3. Files

**3a:**
- **Change** `game/app/main.gd`:
  - delete `:143`;
  - connect the HUD's six menu signals;
  - add the handlers above;
  - turn `_show_load_warning()` into `_show_title_menu()`.
- **Change** `game/ui/hud.gd`: the Button references and signals, focus in `show_title()` and `show_paused()`, `set_continue_visible()`, focus released on activation, Quit hidden on the Web.
- **Change** `game/ui/hud.tscn`:
  - add `Title/Menu` with `NewJourney`, `Continue` and `Quit`;
  - give `Title/Hint` the controls line;
  - set `Paused` to `process_mode` ALWAYS;
  - add `Paused/Lines/Menu` with `Resume`, `RestartLevel`, `Title` and `Quit`;
  - set every Button's `accessibility_name`;
  - widen the offsets so the new rows fit.
- **New** `game/tests/probe_menu_input.{gd,tscn}`, `menu_test.gd` (a base extending `save_game_test.gd`), `test_menu_title.{gd,tscn}`, `test_menu_pause.{gd,tscn}`, and their `.uid` files from the import.

**3b:**
- **Change** `main.gd`:
  - Enter on any card goes to `Levels.next_path(level_path)`;
  - when that is `""`, it sets `title_shown = false` and `level_path = ""` (the title over Level 1);
  - it builds M6's lines.
- **Change** `hud.gd` (`show_end_card` takes the lines) and `hud.tscn` (decision E).
- **New** `test_menu_end_card.{gd,tscn}`.

**Unchanged:**
- `system_keys.gd`, `progress.gd` and `levels.gd`;
- Rudy, the scorpion, the dunes, the effects, `game/shaders/`, the wrapper and `teach/`;
- the input map;
- every existing test file.

## 4. The new tests

**The contract they keep:**
- Input only through `Input.parse_input_event`.
- They read only the observable state you named: the visible menu, `gui_get_focus_owner()`, each Button's `text`, `accessibility_name` and `visible`, `Main.state`, `get_tree().paused` and the level's file.
- Also, where a check needs it, Rudy's y, mode and hearts, the scorpions' states and x, and Music's level.
- Expected strings and numbers are copied from the brief, never from the code.
- Save fixtures go under `../scratch-home/save-tests/menu-*` and are printed with `FIXTURE:`.

**`test_menu_title`:**
- **TM1 (no save path).** Continue is hidden when no save path is set. It runs first, before any `use_path()`.
- **TM2 (F7, M7).** On the title's first frame, New journey has focus. Every Button's `accessibility_name` equals its text, and every line is a `Label`.
- **TM3 (M2).** ↓ moves to Quit, then ↑ moves back. Rudy stays `WAITING`, with y unchanged.
- **TM4 (M3, M2).** Enter on New journey starts Level 1 on the same Main, in play.
- **TM5.** Space on New journey starts play, and Rudy's y is unchanged for 30 ticks.
- **TM6.** With an empty or corrupt fixture, Continue is hidden.
- **TM7.** With a `level_1` fixture: Continue shows; ↓ and Enter start the dunes in play, with no title and 3 hearts.
- **TM8.** With `level_1` and `dunes` completed, Continue starts the dunes. With only `dunes` completed, it starts Level 1. With only `level_9`, Continue is hidden (decision B).

**`test_menu_pause`:**
- **TP1 (M4, F7).** Esc shows the pause menu with Resume focused on its first frame; the music sits 12 dB down.
- **TP2.** Esc again resumes.
- **TP3.** Enter on Resume resumes.
- **TP4 (F6).** Space on Resume resumes, and Rudy's y is unchanged for 30 ticks afterwards.
- **TP5 (M7).** The pause menu passes the same `accessibility_name` and `Label` check as the title.
- **TP6 (R11 with the menu up).** Scorpion A is woken into EMERGING, then paused for 60 frames while ↑ and ↓ move the focus. A's state and position hold still, and EMERGING still totals exactly 24 unpaused ticks.
- **TP7 (M5).** In the dunes, with A CHASING and Rudy hit once, Restart level gives:
  - a new Main in the dunes, in play, with no title;
  - 3 hearts, and the tree not paused;
  - all four scorpions BURIED at 1300, 2900, 3200 and 3850.
- **TP8 (M5, F5).** Pause in the dunes, then Title gives the title over Level 1, with New journey focused. New journey then gives Level 1 in play.
- Quit is checked for `visible` and its `accessibility_name`, never activated.

**`test_menu_end_card` (3b):**
- **EC1.** Enter on Level 1's card arrives as R13.6 and R13.9 do: the dunes in play, 3 hearts, no gear, four BURIED scorpions.
- **EC2.** The card's lines are M6's. The time is the test's own counted ticks / 60 with two decimals, and "New best" shows on the first completion.
- **EC3.** A slower second run shows no "New best", and Best is the first time.
- **EC4.** Enter on the dunes' card gives the title over Level 1, with New journey focused.
- **EC5.** `go_on` with → still works on Level 1's card.
- **EC6.** The three no-save cases (decision F).

## 5. The assertions that will fail

"Read" means I read the code path to the failing comparison; "inferred" means I worked out a cascade I did not run. Everything below assumes P1 and P2 hold and decisions A and E are taken. The gate after each part checks that **exactly** these fail; if anything differs, I stop.

### After 3a

| # | File:line | Assertion | How it fails | Then not run | In §7? | Once re-pinned, under the brief | |
|---|---|---|---|---|---|---|---|
| 1 | `checks.gd:1168` (tap at `:1163`) | "Enter starts play on the same screen…" | assertion | — | yes | the Enter key activates New journey | read |
| 2 | `checks.gd:1173` | "then he is the player's at once…" | assertion (Rudy WAITING, `title_shown` false) | — | yes (`:1162-1175`) | the same, once #1 is re-pinned | read |
| 3 | `checks.gd:1222` (tap at `:1220`) | "Enter starts play under the same music" | assertion | — | yes | the Enter key | read |
| 4 | `checks.gd:1241`, `:1256`, `:1260`, `:1280`, `:1301` (×2), `:1313`, `:1319`, `:1325` | hit dip; Esc pauses; music while paused; Esc resumes; two falls; fade on the circle; silent end card; music from the top | assertion: Main stays on TITLE for the rest of `_run_3`'s first part. `:1325` fails because `Music.start()` does not restart music already playing (`music.gd:52-54`) | — | **no** | pass again unchanged once #3 is re-pinned | inferred |
| — | `checks.gd` overall | — | **129 of 141** pass, 12 FAIL, exit 1, no SCRIPT ERROR. `:1219`, `:1273`, `:1342`, `:1350` and `:1356` still pass | — | — | — | inferred |
| 5 | `invulnerable_tint_checks.gd:194` (tap at `:192`), at 30, 60 and 144 fps | `setup: Enter starts play` | **setup failure**: `_run_play` returns | A5–A13 and the second A4 (`:415`). Only A1, A2, A14, A3 and A4 pass (5 PASS + 1 FAIL at each fps) | **no** | Enter sent as a key event | read; counts inferred |
| 6 | `test_run_dust_state.gd:104` (tap at `:100`) | D2 | assertion | — | **no** | Enter as a key event | read |
| 7 | the same test, D3, D7, D5, D6, D8, D9, D10, D13, D14, D4, D11 | — | assertion: Rudy stays WAITING, so he never runs, jumps, turns, pauses, falls or gets hit. D1 and D12 still pass (2 PASS, 12 FAIL) | — | **no** | pass again once D2 is re-pinned | inferred |
| 8 | `test_scorpion_r01_buried.gd:40`, R1.1 | "A stays BURIED…" | assertion. **This one is not on your list.** Space on the title (`:29`, tick 20) is `ui_accept` and presses New journey, so play starts with Rudy on A's spot | — | **no** (and section 1 freezes R1–R15) | Send W, which is jump but not a `ui_*` key, in place of Space, or rewrite R1's setup. Your call | read |
| 9 | R1.2 (`:46`), R1.3 (`:63`) | ripple; wakes on the first tick | assertion | — | **no** | as #8 | inferred |

**Your list, item by item, for 3a:**

| Item on your list | Verdict |
|---|---|
| `checks.gd:1163` and `:1220` | Confirmed |
| `invulnerable_tint_checks.gd:192` | Confirmed: a setup stop, at every fps |
| `test_run_dust_state.gd:100` | Confirmed, plus its cascade |
| `checks.gd:72-73` | **Refuted under decision A**: the `Hint` nodes stay |
| TT5 | **Refuted**: the Buttons sit in `Title/Menu`, which is not a `Label`, so TT5 still sees 3 lines. TT2 and TT4 press Enter, which activates New journey |

**Keys sent while a menu is up**, checked in every test:
- **The title:** D in L5 and R13.1 (not a `ui_*` key); → in R13.1 (no focus move, P6); Space in R1 (#8); Enter in L3's setup, R13, TT2, TT4 and R1.3. Tab is never sent.
- **The pause menu:** only Esc (R11, R12, PA, edges E6) and F3 (R12; a Button doesn't accept it, so it reaches `_unhandled_input`). No test sends ↑, ↓ or Space while paused.
- **Unaffected:** `test_level_flow_pin`, R11, R12, R13, `test_save_game_*`, `test_rudy_edges`, `test_slash_sparks_state` (S1 sends `slash` by action) and the costs all pass after 3a.

### After 3b (in addition to everything above)

| # | File:line | Assertion | How it fails | Then not run | In §7? | Once re-pinned | |
|---|---|---|---|---|---|---|---|
| 10 | `checks.gd:425` | "Enter on the end card plays the level again" | **still passes** (1 restart request). But D4 sets the static `Main.level_path` to the dunes first, so `_start_level()` at `:431` builds a dunes Main, and `:140` `get_node("Level1/Waystone")` fails | **SCRIPT ERROR** at `:140`; every check from `:435` to the end reads a dunes Main or a freed Rudy | listed (`:425`), but not the cascade | `:425` re-pinned, and `_start_level()` must reset `Main.level_path = ""`, a change to a test helper | read / cascade inferred |
| 11 | `test_level_flow_pin` L1 | lines | assertion | — | yes | M6's lines | read |
| 12 | L3 (`:105`) | Enter plays Level 1 again | assertion: the dunes run instead | — | yes | Enter goes on to the dunes | read |
| 13 | L2 | — | **setup abort**: the fixture (6900, 840) lies past the dunes' right bound (5100) | L2 | **no** | a Level 1 card reached again by other means | inferred |
| 14 | R13.3 (`:55`) | Level 1's card | assertion | — | yes | M6's lines | read |
| 15 | R13.4 (`:65`) | Enter plays Level 1 again | assertion | — | yes | arrives as R13.6 and R13.9 | read |
| 16 | R13.5–R13.9 | — | **abort**: R13.5 places Rudy at 6900 in the dunes, so no card shows | R13.5, R13.6, R13.9, R13.7, R13.8 | **no** | R13.7's `DUNES_CARD` (`:19`) would also fail under M6 | inferred; `:19` read |
| 17 | R14.4 (`:73`) | the dunes' card has two lines | assertion | — | **no** | M6's last-level lines | read |
| 18 | R14.5 (`:88`) | Enter plays the dunes again | assertion: the title over Level 1 shows | — | **no** | Enter returns to the title over Level 1 | read |
| 19 | R14.6 (`:98`) | — | **SCRIPT ERROR**: `scorpion("ScorpionA")` runs on Level 1 | R14.6 | **no** | runs after a fresh dunes Main | inferred |
| 20 | GU2 (`test_save_game_unwritable.gd:34`) | Enter plays Level 1 again | assertion: the dunes run instead | — | **no** | the game stays playable: Enter goes on to the dunes | read |

**Your list, item by item, for 3b:**

| Item on your list | Verdict |
|---|---|
| `checks.gd:423-425` | Confirmed, including the trap (#10) |
| L1 and L3 | Confirmed, plus L2 |
| R13.3, R13.4 and R13.7's lines | Confirmed, plus the abort |
| R14.4 and R14.5 | Confirmed, plus R14.6 |
| GU2 | Confirmed |
| GU1 | Still passes: S7's line stays last |
| SG1 and TT4 | Still pass: they only check that S7's line is absent |

**What has to happen next:** section 7 lists six assertions; this list adds the rows marked "no" above. Your dated revision would add #4–#10, #13 and #16–#20, including R1 and R14, which section 1 freezes.

## 6. At the end of each part

**Reruns:**
- every suite `HANDOFF.md` lists, the audit, and `cost_scorpions` / `cost_effects` at `60 300`, all in the scratch-HOME form, between a `test_real_folder_before` and `_after` in the plain form;
- the new tests;
- the probe.

**Not run:** `teach/` needs the `GODOT_PROJECT=` form, which this session may not use. It is unchanged, and I'll say so in `HANDOFF.md`.

**`HANDOFF.md`** will list:
- the tests that fail on purpose until Run 4, each with its failing ids;
- the tests that pass, separately;
- the real output, pasted;
- every `ERROR:` line, explained;
- what is unverified: a real launch, the Web, and quitting by keyboard.

Nothing is committed.

**For you to decide before I start 3a:** decisions A–F; the fallback if P3 shows on-press activation; and the brief revision for the longer list.