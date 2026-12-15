# HANDOFF — Run 3a: the menus (M1–M5, M7)

Written by Claude Code (Claude Opus 5.5) at the end of Run 3a, 2026-12-14. The task is `CHANGE-BRIEF.md` section 9, Run 3, part 3a under Revision 2 (decisions A–C) and Revision 3. The author approved it twice: first "跑 Run 3a" ("run Run 3a"); then, after the probe stopped the run and Revision 3 was accepted (`92c603d7`), "接着跑 3a" ("go on with 3a"). Run 2b's handoff is in git: `git show 24a210e6:fall-2026/shuai-z/assignment-10/HANDOFF.md`. **Nothing was committed, and 3b was not started.**

The run went in the order the author set:
1. **The key helpers.** The five helpers also set `keycode`. Then every suite was rerun, and every count equalled Run 2b's.
2. **The probe.** Its check for events that carry only `physical_keycode` now asserts what it observed. The probe passes.
3. **The menus.** Then the final rerun. Exactly R2.3's rows "After 3a" fail, each as its row says, and nothing else fails.

## Files changed

| File | Change |
|---|---|
| `game/tests/scorpion_rule_test.gd`, `test_level_flow_pin.gd`, `test_rudy_pin.gd`, `test_rudy_states.gd`, `test_rudy_edges.gd` | **Step 1 (Revision 3, R3.2).** One line in each key helper, `e.keycode = code`, after `e.physical_keycode = code`. Nothing else in these files changed |
| `game/tests/probe_menu_input.{gd,tscn}` | **New** (made before Revision 3, finished in step 2). P0–P7, on Buttons the probe builds itself. P2's form with `physical_keycode` only now asserts that such events activate no Button and move no focus. Its form with both codes is unchanged, and so are the other checks |
| `game/ui/hud.tscn` | `Title/Hint`'s text is decision A's controls line (font 32 → 28). New `Title/Menu` (VBox) with Buttons `NewJourney`, `Continue` (hidden by default) and `Quit`. `Title`'s `offset_bottom` 470 → 830. `Paused` gets `process_mode = 3` (ALWAYS). New `Paused/Lines/Menu` with `Resume`, `RestartLevel`, `Title` and `Quit`. `Paused/Lines` offsets ±110 → ±260. Every Button has `accessibility_name` equal to its text, a 420×64 minimum size and a 34 px font. `Title/Warning`, `Paused/Lines/Title` and `Hint`, and the end card are unchanged |
| `game/ui/hud.gd` | Six signals: `new_journey_chosen`, `continue_chosen`, `resume_chosen`, `restart_level_chosen`, `title_chosen`, `quit_chosen`. `_ready()` hides both Quits on the Web (`OS.has_feature("web")`) and connects each Button's `pressed` to release the focus, then emit its signal. `_chain_focus()` sets each menu's neighbours so ↑/↓ stop at either end (decision C), with left/right staying put. `show_title()` focuses the first visible button with `grab_focus.call_deferred()`. New `set_continue_shown(bool)`. `hide_title()` releases the focus first. `show_paused(true)` focuses Resume, deferred; `show_paused(false)` releases the focus |
| `game/app/main.gd` | See below |
| `game/tests/menu_test.gd` | **New.** The base of the menu tests; it extends `save_game_test.gd`. It reads the focus owner, the visible buttons and `accessibility_name`. `accept(key, expected)` sends Enter or Space only if the focus is on `expected` and not Quit. `step()` taps ↑ or ↓. `save_with()` writes save fixtures. `scorpions_fresh()` checks the four scorpions. The expected texts are copied from the brief |
| `game/tests/test_menu_title.{gd,tscn}` | **New.** TM1–TM9 |
| `game/tests/test_menu_pause.{gd,tscn}` | **New.** TP1–TP7 |
| `menu_test.gd.uid`, `probe_menu_input.gd.uid`, `test_menu_pause.gd.uid`, `test_menu_title.gd.uid` | **Created by the import.** They should be committed |

**`main.gd`:**
- `main.gd:143`, `if state == State.TITLE and Input.is_action_just_pressed(&"restart"): _start_play()`, is deleted. Main no longer reads `restart` on the title (R2.2).
- `_ready()` connects the HUD's six signals. `_show_load_warning()` becomes `_show_title_menu()`, still deferred and still only in `TITLE`. It sets the warning line, as before, and Continue's visibility.
- `_continue_id()`: `""` when no id in `Levels.ids()` is completed (decision B). Otherwise the first id with no best, or the last id when all have one.
- The handlers each act only in their own state:
  - `_on_new_journey` (TITLE) → the old `_start_play()`.
  - `_on_continue` (TITLE) sets `level_path` (`""` for Level 1) and `title_shown = true`, then calls `_restart()`.
  - `_on_resume` (paused) calls `toggle_pause()`.
  - `_on_restart_level` (paused) calls `toggle_pause()`, then `_restart()`.
  - `_on_title` (paused) calls `toggle_pause()`, sets `title_shown = false` and `level_path = ""` (F5), then calls `_restart()`.
  - `_on_quit` (TITLE or paused) calls `get_tree().quit()`.
- The doc comment says the same.
- `SystemKeys` is unchanged: Esc still pauses and resumes.

**`git status --short` after the import:**
```
 M game/app/main.gd
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_level_flow_pin.gd
 M game/tests/test_rudy_edges.gd
 M game/tests/test_rudy_pin.gd
 M game/tests/test_rudy_states.gd
 M game/ui/hud.gd
 M game/ui/hud.tscn
?? game/tests/menu_test.gd
?? game/tests/menu_test.gd.uid
?? game/tests/probe_menu_input.gd
?? game/tests/probe_menu_input.gd.uid
?? game/tests/probe_menu_input.tscn
?? game/tests/test_menu_pause.gd
?? game/tests/test_menu_pause.gd.uid
?? game/tests/test_menu_pause.tscn
?? game/tests/test_menu_title.gd
?? game/tests/test_menu_title.gd.uid
?? game/tests/test_menu_title.tscn
?? logs/
?? sessions/approval-run3a-2.txt
?? sessions/approval-run3a-3.txt
?? sessions/session-run3a-2-answer.md
?? ../scratch-home/
```
The import changed no other tracked file. `logs/`, the `sessions/` files (the author's) and `../scratch-home/` are not for committing by an agent.

## Step 1: the helpers, and the rerun before the probe

After the five one-line changes, everything Run 2b's handoff lists was rerun:
- the real-folder pair, in the plain form, around everything else;
- everything else in the scratch-HOME form;
- the audit and both cost scripts.

Every run exited 0. **The step 1 logs were overwritten by the final rerun**, which wrote to the same file names. I tried to copy them first, but a glob `cp` is refused in this session. So these counts are as I read them with Grep after step 1, before the probe was touched:

| Suite | Step 1 | Run 2b |
|---|---|---|
| clips / states / edges 60 / edges 30 / pin | 51 / 99 / 108 / 66 / 20 | the same |
| `checks.tscn 60 300` | `all checks passed`, 141 PASS lines | the same |
| invulnerable tint at 30, 60 and 144 | `all checks passed` each | the same |
| slash sparks config / state | `0 failure(s)` (109 PASS lines) / 14 | the same |
| run dust config at 60 and realtime / state | `0 failure(s)` (62 PASS lines) each / 14 | the same |
| input map / level flow / levels list | 4 / 5 / 5 | the same |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 = 57 | the same |
| save read / newer / write / unwritable / round trip write, read / guard | 20 / 3 / 6 / 3 / 1, 2 / 4 | the same |
| 2b: best / pause / title / unwritable | 4 / 2 / 5 / 2 | the same |
| `test_user_dir_probe.gd`, scratch then plain form | 3, 3 | the same |
| `test_no_progress_anywhere` | NP2 PASS, `found []` | the same |
| real folder after | RF3 PASS (0 files; changes []), RF4 PASS | the same |
| audit | digest `3793a39b6d0533e388e9a8d72abb973856f16193` | the same |
| `cost_scorpions.gd 60 300` | 0.0045 ms per scorpion per frame (at most 0.0046) | 0.0044 (at most 0.0048) |
| `cost_effects.gd 60 300` | A +0.0070 ms, B +0.0019 ms | A +0.0064, B +0.0010/+0.0008 |

As R3.2 predicted, **every count equals Run 2b's**. The cost figures are timings, which vary from run to run. Both stay well within their budgets.

## Step 2: the probe

`HOME=…scratch-home ./scripts/run-test.sh probe_menu_input.tscn 60` (final rerun; `…` is `/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home`)
```
PASS  P1 F4: a focused Button receives neither ui_accept nor restart sent with Input.action_press  (presses 0 -> 0, focus Plain/A)
PASS  P2 (physical_keycode only) Enter and Space carrying physical_keycode only activate no Button; Down and Up move no focus  (presses 0 -> 0 after Enter, 0 after Space; focus Plain/A after Down, Plain/A after Up)
PASS  P2 (keycode and physical_keycode) Enter and Space sent as key events each activate the focused Button once; Down and Up move the focus  (presses 0 -> 1 after Enter, 2 after Space; focus Plain/B after Down, Plain/A after Up)
PASS  P3 a Button acts on the release of ui_accept: nothing while Enter is held for 4 frames, one press on the frame its release is read  (action_mode 1; presses while held 0; press seen 1 frame(s) after the release was sent)
PASS  P5 Control has accessibility_name on 4.7.2: set and read back  ("accessibility_name" in Button: true; read back New journey)
PASS  P6 on a vertical stack of equal-width Buttons, Right and Left leave the focus where it is  (focus after Right Plain/B, after Left Plain/B; sizes (400.0, 60.0), (400.0, 60.0), (400.0, 60.0))
PASS  P7 hiding a focused Button's container leaves nothing focused  (focus Plain/A before, (none) after the hide)
PASS  P4 paused: a pausable Button gets no Enter; ALWAYS and WHEN_PAUSED Buttons take focus from grab_focus.call_deferred() and one press each  (pausable: focus Pausable/P, presses 0; ALWAYS: focus Always/Q, presses 1; WHEN_PAUSED: focus WhenPaused/W, presses 1)
RESULT PASS: 8 checks, 0 failed
```
**R2.1, checked again inside the game's project:**
- Facts 1, 3, 4 and 5 hold.
- Fact 2 holds as Revision 3 corrects it.

## Step 3: the new tests

`HOME=…scratch-home ./scripts/run-test.sh test_menu_title.tscn 60`
```
PASS  TM1 the game opens on the title over Level 1 with Rudy WAITING, and New journey has the focus from Main's first frame  (state TITLE, level res://content/level_1/level_1.tscn, Rudy WAITING; frames 0: ready true, focus New journey, 1: ready true, focus New journey, 2: ready true, focus New journey, 3: ready true, focus New journey)
PASS  TM2 with no save file the title shows New journey and Quit, not Continue, under the name, the level and the controls line; every button's accessibility_name is its text  (buttons ["New journey", "Quit"]; lines ["Walker Rudy", "Level 1 · Harvest Fields", "←/→ or A/D move · Space jump · J slash · Esc pause · ↑/↓ and Enter choose"]; mismatched names [])
PASS  TM3 ↓ and ↑ move the focus and stop at either end; Rudy stays WAITING on the title  (focus after ↓ Quit, ↓ Quit, ↑ New journey, ↑ New journey; state TITLE, Rudy WAITING)
PASS  TM4 Space on New journey starts Level 1 on the same screen, in play, and Rudy does not jump  (state PLAYING, Rudy PLAY, same Main true, level res://content/level_1/level_1.tscn; y moved at most 0.00 px over 30 ticks; jump sounds +0; focus (none))
PASS  TM5 with Level 1 completed, Continue shows between New journey and Quit, and New journey has the focus  (buttons ["New journey", "Continue", "Quit"]; focus New journey)
PASS  TM6 Continue runs the dunes, the first level with no best time, in play with no title: 3 hearts, no gear  (level res://content/dunes/dunes.tscn (level_path "res://content/dunes/dunes.tscn"), state PLAYING, Rudy PLAY, title showing false, hearts 3, gear NONE; all four BURIED at their starts)
PASS  TM7 Continue runs the last level, the dunes, since every level has a best time, in play with no title: 3 hearts, no gear  (level res://content/dunes/dunes.tscn (level_path "res://content/dunes/dunes.tscn"), state PLAYING, Rudy PLAY, title showing false, hearts 3, gear NONE; all four BURIED at their starts)
PASS  TM8 Continue runs Level 1, the first level with no best time, in play with no title: 3 hearts, no gear  (level res://content/level_1/level_1.tscn (level_path ""), state PLAYING, Rudy PLAY, title showing false, hearts 3, gear NONE; (no scorpions on Level 1))
PASS  TM9 a save whose only level is not in the level list hides Continue  (Progress has level_9 true; buttons ["New journey", "Quit"])
RESULT PASS: 9 checks, 0 failed, 123 frames
```
`HOME=…scratch-home ./scripts/run-test.sh test_menu_pause.tscn 60`
```
PASS  TP1 Esc in play pauses and shows Resume, Restart level, Title and Quit, Resume focused from the first paused frame; every accessibility_name is its button's text  (buttons ["Resume", "Restart level", "Title", "Quit"]; mismatched names []; Paused process_mode 3; frames 0: paused false, focus (none), 1: paused true, focus Resume, 2: paused true, focus Resume, 3: paused true, focus Resume)
PASS  TP2 while paused, ↓ and ↑ move the focus through the four buttons and stop at either end; Rudy stays where he was  (focus after ↓↓↓↓↑↑↑↑: Restart level, Title, Quit, Quit, Title, Restart level, Resume, Resume; paused true; Rudy moved 0.00 px)
PASS  TP3 Space on Resume resumes play, and Rudy does not jump; nothing is left focused  (paused false, menu showing false; y moved at most 0.00 px over 30 ticks; jump sounds +0; focus (none))
PASS  TP4 Esc pauses, with Resume focused, and Esc again resumes  (paused with Resume focused true; then paused false, focus (none))
SEEN: Rudy hit, 2 hearts; scorpion A CHASING
PASS  TP5 after a hit in the dunes, Restart level runs the dunes again from the opening, in play, with 3 hearts and four BURIED scorpions  (before: 2 hearts, A CHASING; after: level res://content/dunes/dunes.tscn, state PLAYING, Rudy PLAY at x 300.0 (start 300.0), hearts 3, gear NONE, paused false; all four BURIED at their starts)
PASS  TP6 Title from the dunes goes back to the title over Level 1, with both static variables reset and New journey focused  (level res://content/level_1/level_1.tscn (level_path "", title_shown false), state TITLE, Rudy WAITING, focus New journey, paused false)
PASS  TP7 New journey then starts Level 1, in play, on the same screen  (state PLAYING, Rudy PLAY, same Main true, level res://content/level_1/level_1.tscn)
RESULT PASS: 7 checks, 0 failed, 203 frames
```
What they cover:

| Rule | Covered by |
|---|---|
| M1 | TM1, TM2, TM5, TM9 |
| M2 | TM3, TP2 |
| M3 | TM4, TM6–TM8 |
| M4 | TP1, TP3, TP4 |
| M5 | TP5, TP6 |
| M7 | TM2, TP1 |
| F5 | TP6, TP7 |
| F6 | TM4, TP3 |
| F7 | TM1, TP1 |
| Decision B | TM2, TM5, TM9 |
| Decision C | TM3, TP2 |
| Section 1, Continue into the dunes | TM6, TM7: four BURIED scorpions at their starts |
| Section 1, Restart level in the dunes | TP5 |

**How the tests send input.** Every key event carries both codes. Each test checks the focus before every Enter or Space, and none activates Quit; Quit gets the focus only in TM3 and TP2, and nothing is sent there. Every save path is a printed fixture under `../scratch-home/save-tests/menu-*`.

## The final rerun

**The commands, in order:**
1. `./scripts/run-test.sh test_real_folder_before.tscn 60`, plain form.
2. Every suite below, in the scratch-HOME form. The cost scripts each ran alone.
3. `test_no_progress_anywhere`, scratch form.
4. `./scripts/run-test.sh test_real_folder_after.tscn 60`, plain form.

Nothing was rerun after the final logs were read. The results below are each log's own RESULT line, or the PASS and FAIL lines counted with Grep.

### Tests that pass

| Test | Result |
|---|---|
| `test_real_folder_before.tscn` | `RESULT PASS: 3 checks, 0 failed` |
| `test_rudy_clips.tscn 60` | `RESULT PASS: 51 checks, 0 failed` |
| `test_rudy_states.tscn 60` | `RESULT PASS: 99 checks, 0 failed, 6933 ticks` |
| `test_rudy_edges.tscn 60` / `30` | `RESULT PASS: 108 checks, 0 failed, 6517 ticks, 60 fps` / `RESULT PASS: 66 checks, 0 failed, 642 ticks, 30 fps` |
| `test_rudy_pin.tscn 60` | `RESULT PASS: 20 checks, 0 failed, 953 ticks` |
| `test_slash_sparks_config.gd 60` | `PASS  test_slash_sparks_config: 0 failure(s)` |
| `test_slash_sparks_state.tscn 60` | `all checks passed`, 14 PASS |
| `test_run_dust_config.gd 60` and `realtime` | `PASS  test_run_dust_config: 0 failure(s)` each |
| `test_input_map_pin.gd 60` | `RESULT PASS: 4 checks, 0 failed` |
| `test_level_flow_pin.tscn 60` | `RESULT PASS: 5 checks, 0 failed, 492 frames` |
| R2–R15 | 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3, each `RESULT PASS`, with the same frame counts as Run 2b |
| `audit_scorpion_after_hit.tscn 60 300` | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` |
| `test_levels_list.tscn` | 5 PASS |
| `test_save_read` | 20 PASS |
| `test_save_newer` | 3 PASS |
| `test_save_write` | 6 PASS |
| `test_save_unwritable` | 3 PASS |
| round trip, write then read | 1, then 2 |
| `test_save_guard` | 4 PASS |
| `test_save_game_best` | 4 PASS |
| `test_save_game_pause` | 2 PASS |
| `test_save_game_title` | 5 PASS (TT1–TT5; New journey now starts play on Enter) |
| `test_save_game_unwritable` | 2 PASS |
| `test_user_dir_probe.gd 60`, scratch form | `RESULT PASS: 3 checks, 0 failed` (H3: the file lands under scratch-home) |
| `probe_menu_input.tscn` | `RESULT PASS: 8 checks, 0 failed` |
| `test_menu_title.tscn` | `RESULT PASS: 9 checks, 0 failed, 123 frames` |
| `test_menu_pause.tscn` | `RESULT PASS: 7 checks, 0 failed, 203 frames` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0045 ms per scorpion per frame (at most 0.0047) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0046 ms; effect_b − game_off_running +0.0007 ms; effect_b − game_off −0.0003 ms |
| `test_no_progress_anywhere.tscn` | `PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])`; `RESULT PASS: 2 checks, 0 failed` |
| `test_real_folder_after.tscn` | `PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (0 files; changes [])`; `RESULT PASS: 3 checks, 0 failed` |

### Tests that fail on purpose: exactly R2.3's "After 3a"

Each exits non-zero, as R2.3 says. In each, the failing assertions are exactly the rows below, and nothing else fails.

**`checks.tscn 60 300`: 129 PASS, 12 FAIL.** This is the plan's inferred count. The FAIL lines, with their assertion lines in `checks.gd`:

| Line | Kind | FAIL line |
|---|---|---|
| `:1168` | new input | `Enter starts play on the same screen, fading the title out and the hearts in  (playing false, fading false, hearts alpha 0.00)` |
| `:1173` | new input | `then he is the player's at once, and the title will not show again this run  (moved 0 px)` |
| `:1222` | new input | `Enter starts play under the same music: it does not start again  (starts 1)` |
| `:1241` | follows | `a hit dips the music 6 dB for 0.6 s …  (0.0 dB; back at full level after 0.18 s)` |
| `:1256` | follows | `Esc in play pauses the game and shows "Paused" …  (paused false; …)` |
| `:1260` | follows | `while paused the music plays on 12 dB down …  (0.0 dB)` |
| `:1280` | follows | `Esc again resumes …  (moved 0.0 px, 0.0 dB)` |
| `:1301` | follows | `a fall dips the music 9 dB …  (levels while dying []; Esc paused it false; starts 1)` |
| `:1301` | follows | `a fall that starts the level over dips the music 9 dB …` (the same assertion, second time through) |
| `:1313` | follows | `on the teleport circle the music fades out over 1.5 s and stops  (stopped after 3.00 s)` |
| `:1319` | follows | `the end card is silent, and Esc does nothing there` |
| `:1325` | follows | `playing again starts the music from the top, at full level  (starts 1)` |

The causes:
- **New input:** `:1163` and `:1220` tap `restart` with `Input.action_press`, which no Button receives (F4).
- **Follows:** Main is still on the title.

**`invulnerable_tint_checks.tscn` at 30, 60 and 144.**
- Each log: `FAIL  setup: Enter starts play` (the assertion at `:194`, after the tap at `:192`).
- Kind: new input.
- A1, A2, A14, A3 and A4 pass, 5 PASS each. The rest of `_run_play` does not run.

**`test_run_dust_state.tscn 60`: 2 PASS (D1, D12), 12 FAIL.**
- **D2** fails because the tap at `:100` sends the `restart` action. Kind: new input. Its line: `(30 ticks, condition 0, emitting 0, state TITLE)`.
- **D3–D11, D13 and D14** fail because Rudy stays `WAITING`. Kind: follows.

**`test_scorpion_r01_buried.tscn 60`: `RESULT FAIL: 3 checks, 3 failed, 133 frames`.** Kind: new input; Run 4 sends W in place of Space.
- `FAIL  R1.1 … (BURIED on 23 of 120 ticks, title false, Rudy HURT 8.0 px away, hearts 3 -> 1, hurt +2, stomp +0, Space and J pressed)`
- `FAIL  R1.2 … (ripple shown on 47, body hidden on 23 of 120 ticks)`
- `FAIL  R1.3 … (Rudy in play from sample -1 after Enter; A then )`

Space at tick 20 now presses New journey, so play starts with Rudy on A's spot. This is the failure R2.3 predicts once the keys carry `keycode`.

**What the next run's start must check:** these four tests fail exactly as above, and every other test passes.

### Every log, searched
A Grep of `logs/game_*.log` for `SCRIPT ERROR|SHADER ERROR|Failed loading resource|couldn't resolve track|run-test.sh: FAILED` found **no match**.

## `ERROR:` lines, and what they mean
- **`ERROR: N resources still in use at exit`** (N from 2 to 7) appears in most scene tests, with `WARNING: N ObjectDB instances were leaked at exit`. Godot prints these at shutdown when a scene test quits with nodes still referenced, and the counts move between runs, as at the baseline. They are not failures.
- **`ERROR: Progress.record: level_9 is not in the level list`** (`test_save_write`, WR6) is the module's own `push_error`, triggered on purpose.

The `WARNING:` lines are Progress's `push_warning`s from S5–S7.

**Clean by `CLAUDE.md`'s rule:**
- every test that should pass exited 0;
- the four that exit non-zero fail only on R2.3's assertions;
- no log has a forbidden line.

## What 3b may rely on
- **The menus work by key events with both codes.** The title starts play only through New journey or Continue. `main.gd` reads `restart` only on the end card, as before, and `go_on` is unchanged.
- **The HUD's API:**
  - `show_title()` focuses New journey;
  - `set_continue_shown(bool)`;
  - `show_paused(bool)` focuses or releases Resume;
  - the six `*_chosen` signals;
  - `show_end_card(duration, offer_go_on, save_warning)` is unchanged, for 3b to change under decisions E and F.
- **Main's helpers:**
  - `_continue_id()` gives the level Continue runs;
  - Title's path (unpause, `title_shown = false`, `level_path = ""`, `_restart()`) is the model for D4's "return to the title" after the last card;
  - `Levels.next_path()` still gives `""` after the dunes.
- **The test helpers:**
  - `menu_test.gd`: `focus_text()`, `shown_buttons()`, `name_mismatches()`, `accept()`, `step()`, `save_with()`, `scorpions_fresh()`;
  - `scorpion_rule_test.gd`'s `key()` now sends both codes.
- **Tests to rerun at the start of 3b:** everything in "The final rerun" above, in the same bracket, with the plain-form `test_user_dir_probe.gd 60` added. 3b's start checks that exactly the four tests under "Tests that fail on purpose" fail, each as written.

## What is unverified
- **A real launch.** No test here runs the game as its main scene. That leaves several things unchecked:
  - the focus on New journey at launch;
  - Continue's visibility after `Progress` loads in its own deferred call (it relies on deferred calls running in queue order, as Run 2b's title warning does);
  - mouse clicks on the buttons;
  - how the menus look on screen. The layout offsets were chosen by reading the scene, never seen. The default Button theme is unstyled.

  The author's human check covers all of these: `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --path game`. That opens a window, which this run may not do.
- **Quit.** No test activates it, by rule. Whether it closes the game is unverified, and so is its hiding on the Web (`OS.has_feature("web")` is false here, so only the shown branch ran).
- **No mutation runs of the new tests.** TM1–TM9 and TP1–TP7 have not been shown to fail on a broken game. Example breaks: focus wrapping (TM3, TP2), Continue shown with no level completed (TM2, TM9), Title leaving `level_path` set (TP6).
- **The plain-form `test_user_dir_probe.gd`** ran in step 1 (3 PASS) but not in the final rerun. Its log holds the scratch-form run.
- **TM1's "first frame".** Each check reads the focus after the test's own `await process_frame`. It shows focus on New journey on the first frame the test saw with Main ready, not at any finer moment.
- **The cost scripts** ran once each, not in three fresh processes.
- **The teaching projects** (`teach/solution`, `teach/starter`) were not run. Nothing in `teach/` changed.
- **Web-only behaviour** (F10) is untested.
