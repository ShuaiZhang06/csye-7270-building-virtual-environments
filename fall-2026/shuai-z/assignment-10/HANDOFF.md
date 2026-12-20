# HANDOFF — Run 7, the controls line on the pause screen (brief Revision 21)

Claude Code (Claude Opus 5.5) wrote this at the end of Run 7, on 2026-12-20, in the main checkout on branch `shuai-z/assignment-10`, from `21b293db` (`CHANGE-BRIEF.md` Revision 21). The previous handoff, Level 6's with the main session's check, is in git: `git show 95315833:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Its Level 6 sections (Level 6 as built, the X28 gate, `test_level_6` and its mutations y1–y28, the re-pins of R19.5, Revision 20, how to play Level 6) are not repeated here; look there. The sections a later run still needs are carried forward below: "How a level session uses the contract", "What a later level would need", "For the sound work" and "What is unverified", with Run 7's additions.

**The task.** On 2026-12-19 the author asked for a controls guide, shown at the start and viewable while paused. On 2026-12-20 they narrowed it: the guide at the start is the title's controls line as it is (K1), and the pause screen gets one line of text like it, naming every key, M, N, F1, F3 and F9 included. Revision 21 records this (K1–K5, PC1–PC5, mutations k1–k6). Run 7's plan session probed first, proposed the plan, and the author approved it on 2026-12-20: "批准，开放编辑" ("approved, open editing").

**Committed, not pushed.** This run used no git command that writes. After the main session's gate (below), the author said "提交" ("commit"), and the main session committed this run as `149ebc55` (9 files). Nothing is pushed or tagged.

## The probe, before the plan

The author made a copy of this folder at `21b293db`, outside the repository (`/private/tmp/claude-501/s/888745002329/scratchpad/run7probe/…`), differing only by the `Paused/Controls` Label in `hud.tscn`. The plan session read the node (it matched K2 and K3), imported the copy (exit 0), and ran every game suite in `CLAUDE.md`'s list on it under the copy's own scratch `HOME`, skipping the real-folder pair, the plain runs and the teaching projects. **Every suite exited 0 with this handoff's counts**, frame counts and `COUNTED` lines included (the walk test twice: 31 PASS, 9802 frames, 734 / 931 / 1329 / 1206 / 1214 / 3511), the audit's digest `3793a39b…`, and no forbidden line. So nothing earlier reads the new Label, as R21.1 predicted. The plan session's answer is `sessions/session-run7-plan-answer.md` (untracked).

The plan session could not measure PC3's numbers then (it could not write into the copy, and Godot was refused in a scratch project), so it reasoned them from R21.1. The test's first run measured them (below), and they match.

## Files changed

From `git status --short`:
```
 M game/ui/hud.tscn                       one node, Paused/Controls, before Fade (19 lines added, none removed)
?? game/tests/test_pause_controls.gd      the new test, PC1-PC5
?? game/tests/test_pause_controls.gd.uid  made by the import; commit it with the test
?? game/tests/test_pause_controls.tscn    one Node with the script, like test_menu_pause.tscn
 M HANDOFF.md                             this file, rewritten for Run 7
?? logs/, sessions/…, ../scratch-home/    untracked as before; never committed
```
Nothing else changed: not `hud.gd`, `main.gd`, the input map, `menu_test.gd` or any other test or helper, `CHANGE-BRIEF.md` or `CLAUDE.md`.

**The node** (`game/ui/hud.tscn`), as the probe copy had it, K2 and K3:
- `Controls`, a `Label`, child of `Paused` beside `Lines`, so it shows exactly while the pause screen shows and the menu does not move;
- anchors left 0, top 1, right 1, bottom 1; offsets top −150, bottom −50 (y 930–1030, full width); `grow_horizontal = 2`, `grow_vertical = 0`;
- the title line's style: font size 28, colour `Color(1, 0.96, 0.86)`, outline `Color(0.16, 0.06, 0.05)` of size 10; centred both ways;
- text, two rows joined by one line break:
  - `←/→ or A/D move · Space, W or ↑ jump · J or X slash · hold K or C block · Esc pause · ↑/↓ and Enter choose`
  - `M music on/off · N sound effects on/off · F1 debug line · F3 scorpion debug view · F9 vsync on/off`
- no `focus_mode` or `mouse_filter` line: a Label's defaults are no focus (PC2 checks it) and, by Godot 4's Label default, mouse ignore (not measured).

`hud.gd` did not change (K5): `show_paused()` shows `Paused`, and the Label with it.

## `test_pause_controls`

`game/tests/test_pause_controls.tscn` and `.gd`, extending `menu_test.gd`. It runs the real Main at 60 fps and drives it only with key events carrying both `keycode` and `physical_keycode` (through the inherited `key()`, `press_once()` and `accept()`, which sends nothing unless the named button has the focus and never on Quit). Expected values come from Revision 21, never from `hud.tscn`: `CONTROLS_ROWS` is K3's two rows written in the test, `MAX_ROW_W` is R21.4's 1840 px, and `NAMES` is R21.1's table. It uses an empty save folder, `../scratch-home/save-tests/pause-controls/` (printed as a FIXTURE), reaches no teleport circle and so saves nothing. It runs under the scratch `HOME` and plain, inside the bracket.

| ID | Checks |
|---|---|
| PC1 | Main started with the title over Level 1: `Hud/Paused/Controls` exists (read with `get_node_or_null`, so a missing node fails the check, not the script), is a `Label`, not visible in the tree. Enter on New journey; in play, Rudy on the floor: still hidden |
| PC2 | Esc: waits until paused and the Label visible, then 2 frames. Text exactly `CONTROLS_ROWS`; `focus_mode` none; focus on Resume |
| PC3 | Each row measured with the Label's own `get_theme_font("font")`, `get_theme_font_size("font_size")`, plus `get_theme_constant("outline_size")`, at most 1840 px; the Label's global rect inside the visible rect; both the Label's and `Paused/Lines/Menu`'s rects of non-zero size (so a layout that never ran cannot pass); the two rects do not intersect. Every number is printed |
| PC4 | Every key event of every action in `InputMap.get_actions()` except the built-in `ui_*` ones, plus F9 (`vsync_debug.gd`), by `physical_keycode` (or `keycode` if 0), looked up in `NAMES` and found as a whole word of the line (split on spaces, `/` and `,`). A code not in `NAMES` prints `UNNAMED:` and fails; a name not on the line prints `MISSING:` and fails |
| PC5 | Esc again: not paused; the Label hidden |

**PC4 differs from R21.4's words, by the author's acceptance.** R21.4 says "every key bound to the input map's twelve actions". The test reads every project action, that is every action except Godot's built-in `ui_*` ones, so a thirteenth action added later is caught too. It is a superset of R21.4's check; P2 (`test_input_map_pin`) already pins that there are exactly twelve. The author accepted this difference in the approval.

**What it measured** (both runs, scratch and plain, identical):
```
PASS  PC1 … (title: Label, visible in tree false; in play (state PLAYING): Label, visible in tree false)
PASS  PC2 … (paused true; Label, visible in tree true; text "←/→ or A/D move · Space, W or ↑ jump · J or X slash · hold K or C block · Esc pause · ↑/↓ and Enter choose\nM music on/off · N sound effects on/off · F1 debug line · F3 scorpion debug view · F9 vsync on/off"; focus_mode 0; focus Resume)
PASS  PC3 … (font Open Sans SemiBold, size 28, outline 10; rows 1414.0, 1302.0 px (each with the outline added); Label rect [P: (0.0, 930.0), S: (1920.0, 100.0)]; Menu rect [P: (750.0, 494.0), S: (420.0, 292.0)]; view [P: (0.0, 0.0), S: (1920.0, 1080.0)]; inside true)
PASS  PC4 … (21 keys; named move_left A, move_left ←, move_right D, move_right →, jump Space, jump W, jump ↑, toggle_debug F1, restart Enter, restart Enter, slash J, slash X, pause Esc, mute_music M, mute_sfx N, toggle_ai_debug F3, go_on D, go_on →, block K, block C, (code) vsync_debug.gd F9; unnamed []; missing [])
PASS  PC5 … (paused false; Label, visible in tree false)
RESULT PASS: 5 checks, 0 failed, 17 frames
```
- The rows are 1404 and 1292 px without the outline, as R21.1 measured with the fallback font; the font the game resolves is Open Sans SemiBold. With the outline, 1414 and 1302, against 1840.
- The Label sits at y 930–1030; the menu at x 750–1170, y 494–786. The gap is 144 px.
- A headless run lays out the rects without drawing; the test reads them 2 frames after the pause shows, after the containers have sorted.

**Mutations k1–k6** are the author's, at their gate, in a copy outside the repository; this run did not run them. What the plan predicts:

| # | Mutation | Fails | On what |
|---|---|---|---|
| k1 | the Label a child of `Hud`, not `Paused` | PC1 (and PC2–PC5) | no node at `Hud/Paused/Controls` |
| k2 | row 2 without "F3 scorpion debug view" | PC2, PC4 | text differs; `MISSING: toggle_ai_debug F3` |
| k3 | font size 40 | PC3 | row 1 about 2006 px (1404 × 40/28, plus 10) > 1840 |
| k4 | the Label centred on the view, over the menu | PC3 | the rects intersect |
| k5 | Z added to `jump` in `project.godot` | PC4 | `UNNAMED: jump Z (90)` |
| k6 | `show_paused()` gives the Label the focus | PC2 | `focus_mode` not 0; focus not Resume |

## The final rerun

After the edits: one import, `godot --headless --path game --import`, exit 0, no `ERROR` line; `git status --short` showed only the files above. Then, from this folder, each run's output saved to the session's scratchpad (`/private/tmp/claude-501/s/260387809860/scratchpad/out/`, not committed, may be cleared), in this order:

1. `./scripts/run-test.sh test_real_folder_before.tscn 60` (plain) — the bracket opens;
2. under `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home`, each as `HOME=… ./scripts/run-test.sh <test> 60 [300]`: the walk test (`60 300`) twice; clips; states; edges at 60 and 30; pin; `checks.tscn 60 300`; invulnerable tint at 30, 60 and 144; slash sparks config and state; run dust config at 60 and state; input map; level flow; `audit_scorpion_after_hit.tscn 60 300`; levels list; `test_pause_controls`; R1–R15; save read, newer, write, unwritable; round trip write, then read; game best, pause, title, unwritable; `probe_menu_input`; menu title; menu pause; end card; `test_level_2`; `test_giant_wood`, `test_level_4`, `test_level_5`, `test_level_6` (each `60 300`); `test_rudy_block`; `test_save_guard`; `test_user_dir_probe.gd`;
3. alone, under the scratch `HOME`: `test_run_dust_config.gd realtime`; `cost_scorpions.gd 60 300`; `cost_effects.gd 60 300`; then `test_no_progress_anywhere.tscn 60`, after every scratch suite;
4. plain: `test_menu_end_card`, `test_giant_wood 60 300`, `test_level_4 60 300`, `test_rudy_block`, `test_level_5 60 300`, `test_level_6 60 300`, `test_pause_controls`;
5. `./scripts/run-test.sh test_real_folder_after.tscn 60` (plain) — the bracket closes;
6. after it: `./scripts/run-test.sh test_user_dir_probe.gd 60` (plain); `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_emerge.tscn 60`, likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`, and the same three with `GODOT_PROJECT=teach/starter`; `python3 -I tools/make_placeholders.py --self-test`; `python3 -I tools/draw_stand_ins.py --self-test`; `python3 -I tools/draw_stand_ins.py --check <id>` for `level_2`, `giant_wood`, `level_4`, `level_5`, `level_6`.

**What it showed:**
- **Exit status.** Every run exited 0 except the three starter checks, which exited 1 as designed, each on its assertions.
- **Forbidden lines.** None: no `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` in any output.
- **Counts.** Every suite kept this handoff's count, frame counts included; `test_menu_pause` 7 (203 frames) and `test_menu_title` 9 (123 frames). `test_pause_controls` gave 5 PASS in both forms.
- **RF0–RF4** passed; the author's real save was 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`, at both ends.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 31 checks, 0 failed, 9802 frames` each; `COUNTED` level_1 734, level_2 931, giant_wood 1329, level_4 1206, level_5 1214, level_6 3511 on both runs |
| **`test_pause_controls.tscn 60`, scratch then plain** | **`RESULT PASS: 5 checks, 0 failed, 17 frames` each** |
| `test_level_6.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 8029 frames` each |
| `test_level_5.tscn 60 300`, scratch then plain | `RESULT PASS: 18 checks, 0 failed, 4226 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 25 checks, 0 failed, 4532 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 3882 frames` each |
| `test_rudy_block.tscn 60`, scratch then plain | `RESULT PASS: 12 checks, 0 failed, 792 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 17 checks, 0 failed, 1479 frames` |
| clips / states / edges 60 / edges 30 / pin | 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks), `RESULT PASS` |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | 108 + summary, `0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | 61 + summary, `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6 (842 frames), 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` (scratch only) | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1488 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` (scratch only, last) | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0044 ms per scorpion per frame (at most 0.0046) <= 0.05 ms` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0064 ms (ranges apart); effect_b − game_off_running +0.0022 ms (ranges apart this time); effect_b − game_off +0.0019 ms (overlap). Run-to-run spread; neither script loads the HUD's pause screen |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 (E1.2, E1.3) / 1 (E2.3) / 2 (E3.2, E3.3) failed, on assertions, as designed |
| `make_placeholders.py --self-test` / `draw_stand_ins.py --self-test` | `self-test: PASS` each |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` / `level_5` / `level_6` | `counts: 11 stand-in` / `15` / `20` / `16` / `19`, exit 0 each |

### `ERROR:` lines, and what they mean
- **`ERROR: N resources still in use at exit`** (N from 2 to 8), with ObjectDB leak warnings, in most game outputs, `test_pause_controls` included (2). Exit-time noise, as at every gate; the wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`: WR6 checks it on purpose.
- No other `ERROR:` line. The import had none.

## The main session's gate, 2026-12-20

Claude Code, in the main session, gated this run before the commit. Its script and summary are in that session's scratchpad (`gate_run7.sh`, `gate_run7_summary.txt`; `mutate_run7.py`, `mutate_run7_summary.txt`), not committed.

- **Imports.** `game`, `teach/solution` and `teach/starter`: each exit 0, no `ERROR` line. `git status --short` then showed only this run's files and the untracked `design/`, `logs/` and `../scratch-home/`.
- **Every suite**, inside the real-folder bracket under the scratch `HOME`, as this handoff's final rerun lists, and `test_pause_controls` also plain: every count as in "Every test, with its result". The audit's digest `3793a39b…`; the scorpions 0.0044 ms each (at most 0.0046); Assignment 6's effects A +0.0050 ms and B +0.0017 ms; the walk test 31 PASS three times, `COUNTED:` 734, 931, 1329, 1206, 1214 and 3511 each time; the teaching projects as before (the solution 3/3 each, the starter failing 2, 1 and 2 on assertions).
- **Lines.** No `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track`. The only `ERROR:` lines are "N resources still in use at exit" and WR6's `level_9`, as before.
- **The real save:** 168 bytes, `99dac845…389402`, at both ends.
- **Mutations k0–k6**, each on a copy outside the repository, each running `test_pause_controls` only:

  | # | Mutation | Result |
  |---|---|---|
  | k0 | none | 5 PASS |
  | k1 | the Label under `Hud`, not `Paused` | 5 FAIL: no node at `Hud/Paused/Controls`; PC4 lists all 21 keys missing |
  | k2 | the F3 phrase removed | PC2 and PC4 fail: `MISSING: toggle_ai_debug F3` |
  | k3 | font size 40 | PC3 fails: rows 2015 and 1857 px against 1840 |
  | k4 | the Label centred over the menu | PC3 fails: the Label at y 490–590 overlaps the menu at 494–786 |
  | k5 | Z added to `jump` | PC4 fails: `UNNAMED: jump Z (90)` |
  | k6 | `show_paused` gives the Label focus | PC2 fails: `focus_mode` 2, the focus on `Controls`, not Resume |

  Each failed exactly where Revision 21 predicted.
- **The author's look.** On 2026-12-20 the author paused the game under `../play-home` (Godot 4.7.2, Compatibility, Apple M3, the 1280 × 720 window) and found no problem: "看过了，没问题" ("looked at it, no problem").

## What the next run may rely on

- **The pause screen's controls line,** `Hud/Paused/Controls`, a `Label` with K3's two rows, shown exactly while `Paused` is (K2), taking no focus (K5). The title's controls line (K1) is unchanged; TM2 still pins it.
- **`test_pause_controls`:** 5 PASS, 17 frames, scratch and plain. It reads only the Label, the pause menu's rect, the focus owner, `get_tree().paused`, `Main.state` and the input map, as R21.3 allows.
- **PC4 is a guard on the input map:** any key bound to a project action, now or later, must be named in `NAMES` and on the line, or PC4 fails. A new key therefore needs the line, the test's `NAMES` and a dated revision together.
- **Every documented test passes** in its bracket and forms (the final rerun), and the author's real save was unchanged at both ends.
- Everything Level 6's handoff lists under "What the next run may rely on" still holds (`git show 95315833:…/HANDOFF.md`).

## Stale in `CLAUDE.md`, for the main session to fix

The main session applied this list on 2026-12-20 (`CLAUDE.md`'s history paragraph for Run 7).

- **The history paragraph:** a line for Run 7 (Revision 21; the controls line on the pause screen; the new test).
- **"Every run":** unchanged, but "its lists of what Levels 2–6 … learned" now live in this file's carried-forward section.
- **"What this assignment added to Main"** or a new HUD bullet in "Project context": `Hud/Paused/Controls`, K2's place and K3's two rows; `hud.gd` did not change.
- **"Input map":** a new key now also needs the pause line and `test_pause_controls`'s `NAMES` (PC4).
- **The test list ("this assignment's tests"):** `test_pause_controls.tscn 60`, 5 PASS: PC1–PC5 (Revision 21), 17 frames, in the bracket under the scratch `HOME` and plain. Note PC4 reads every non-`ui_*` action, not only twelve.
- **"Out of scope":** "The HUD (`game/ui/`), until a dated revision: the controls guide … is the next change" is done; the HUD is out of scope again until a further revision.
- **"Godot 4 names"** (optional): a headless run lays out Control rects without drawing; read them a frame or two after a container shows, once it has sorted.
- **"Unconfirmed":** the line's look in play (below).

## How a level session uses the contract

This is the earlier handoffs' section, still true. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11, 14, 15, 16, 19 and 21 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions, at the real camera positions, for the author to look at before playing (Level 6's `logs/level6-build/mock/mock_frames.py` in `level-6-98476b`; Level 5's `logs/level5-build/mock/mock.py` in `level-5-05cecb`; both untracked. Both worktrees were removed on 2026-12-20, on the author's word, without keeping their logs, so these files are gone).
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`. A level may also hold `Bounds/ArenaLeft` (X28): past its x, Main's camera holds `limit_left` there.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death. A fight that cannot be scripted by x conditions can be recorded from a bot as `{"until": {"ticks": N}}` steps (Y10).
5. **Every suite in the bracket,** with the walk test twice.

**A new shot** (from Revision 15): a projectile that the shield should stop calls `rudy.block_shot(travel)` first, with its direction of travel, and `take_hit()` only if that returns false, as `spore.gd:91`, `arrow.gd:94`, `amber_bolt.gd` and `amber_beam.gd` do. A hazard that the shield should not stop calls `take_hit()` alone, as `amber_shard.gd` and `crystal_spikes.gd` do. Either is the level's own file; `rudy.gd` does not change for it.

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
- **H6: once a level is a middle level, keep it a middle level.** The last card's rule lives in LW4 and LW5, which follow the list.
- **A "follows" row can fail on its setup, not its own assertion.** The probe must read the abort line, not only the failed check IDs.
- **Main's single `Portal` can still be gated.** A subclass of `Portal` in the level's own folder holds the circle shut without touching Main (R11.1, P3).
- **One-way terrain and projectiles.** `intersect_shape()` returns one-way shapes too. To let a projectile pass them, find the shape's `CollisionShape2D` with `shape_find_owner()` and `shape_owner_get_owner()`, and read its `one_way_collision`.
- **A test that ends the level cannot check what comes after in the same Main.**
- **A guard on the setup turns a mutation's abort into a named failure.**
- **`make_placeholders.py` wants an origin strictly inside the canvas.**
- **Tune a route with a scratch walker and a step language,** and pick the middle of the window that works.
- **A second pickup needs no change to Main.** Remember that `level_4_fresh()`-style helpers count the nodes under `Enemies`.
- **"I got up at the start" is usually M-11, not a bug.** Probe it before changing anything.
- **Aim a projectile at the player only within a range of angles** (Revision 13).
- **Run a pickup's own checks before any fixture that uses that pickup.** Find a node by name when a mutation may move it.

**What Revision 14 learned:**
- **A level can grow without a new scene system.** Moving a frozen scene's stretch into another scene, node for node, keeps its rules; DS1 ties the copy to the original.
- **Removing an id from the list is a bigger change than adding one.** It reaches the save tests (SG4, WR1, NW2) and fixtures whose only completed level was that id (TM8).
- **A test that passes can stop testing anything.** Only reading found NW2's case.
- **A scene outside the list ends as the last level** (`next_path()` gives `""`).
- **Keep an id the tools know** (J2).
- **A ray that starts inside a `WorldBoundaryShape2D`'s half-plane does not hit it** (`hit_from_inside` is false).
- **A still quicksand pit reads as ground to the scorpion's ray.**
- **Rename a variable with care in a long test.**
- **Look at the art where the camera stops.**

**What Revision 15 learned:**
- **A new move can leave every old suite's count alone.** Put a new move's tests in a new suite.
- **A state inside PLAY is cheaper than a new `Mode`.**
- **A query that changes nothing keeps one writer.** `block_shot()` only answers.
- **GDScript lambdas capture locals by value.** Record into a `Dictionary` declared outside.
- **`until()` checks its condition before its first wait.** After pressing a key, `await wait(1)` before anything that reads its effect.
- **A pickup's signal fires before Rudy's tick.**
- **Know a goblin's patrol before standing in its way.**
- **Do not name a variable `floor`.**

**What Level 5 learned:**
- **The prediction held exactly** (LV1, LV4, TM7).
- **Every level starts without gear.**
- **A hazard that follows the player can live in the level.**
- **A lead keeps a chase on screen** (R16.1).
- **The level is processed before Rudy.** Compare positions from the same instant.
- **An enemy marches while Rudy gets up.** Read "back at its start" on the tick the reset brings it back.
- **The lambda trap still catches.**
- **A setup step inside one check's part should fail that check, not the run.**
- **Mock frames found three problems before any play.**
- **`level_5_fresh()` counts the nodes under `Enemies`** (10).
- **(Revision 17)** A goal the player cannot see needs saying early; ground a hazard took must come back when the hazard goes; every new name in a long test function must be new to the whole function; a scene's default can make a mutation test the wrong thing.
- **(Revision 18)** Check that every stompable enemy can be stomped by input; moving one enemy moves its fixtures into other enemies' reach; a mutation's premise is a prediction too; compare saved floats with a tolerance; when a route is hit, print every tick in a copy.

Level 5's handoff gives each in full (`git show e9a55cad:fall-2026/shuai-z/assignment-10/HANDOFF.md`).

**What Level 6 learned** (in full in `git show 95315833:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
- **The prediction held exactly, a third time** (LV1, LV4, TM7, with a Level 6 branch in `_continue_to()`).
- **A Main change can be gated first, on its own,** behind something a level must opt into (`Bounds/ArenaLeft`).
- **Measure a settle time before writing it into the brief** (Revision 20).
- **`reset_smoothing()` during a physics step leaves the camera's screen centre stale until it is drawn.** Read a camera after `await get_tree().physics_frame`.
- **A pickup's signal arrives before its own tick.** Record `Engine.get_physics_frames()` at the take, and skip that frame.
- **A reader that must see a writer's change in the same tick needs a higher `process_physics_priority`.**
- **Change collision shapes with `set_deferred()` inside physics callbacks.**
- **A reset can be followed at once by the next step.**
- **A state can outlive what shows** (BEAM).
- **One recorder for every frame** (`test_level_6`'s `step()`).
- **An `and` chain with a short-circuited `await` can skip a whole phase.** Do the awaited work first, then check.
- **`:=` cannot infer a type from an `and` chain of Variant values;** write `var ok: bool = …`.
- **Order the parts of a long test so that each mutation fails its own check.**
- **A fight can be routed by ticks** (Y10). The bot was `logs/level6-build/bot/probe_l6_bot.gd` in `level-6-98476b`, not committed, and is gone with that worktree (removed on 2026-12-20).

**What Run 7 learned:**
- **A probe copy proves a scene change inert before any edit.** With the Label alone in a copy, every suite kept its count, so the gate after the change could blame only the new test for any difference.
- **A headless run lays out Control rects without drawing.** Anchored rects are ready at once; a container's children are placed when it sorts, at the end of a frame. Read rects two frames after a container shows, and require a non-zero size so an unsorted layout cannot pass a "no overlap" check.
- **Match a key's name as a whole word,** not as a substring: a single letter like "C" or "D" would otherwise match inside other words.
- **The game's Labels resolve to Open Sans SemiBold** at runtime (PC3's print), with the same widths R21.1 measured with `ThemeDB.fallback_font`.
- **A ternary of an enum and an int needs a typed variable** (`var fmode: int = …`).

## What a later level would need

All six levels in the GDD are built. The list is `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5`, `level_6`. No seventh level is planned. A later level, or any change that moves the end of the list, would need:
- **a dated revision first,** with a probe on a copy, as for every level;
- **the re-pins** LV1, LV4 and TM7, with a branch for it in `test_menu_title.gd`'s `_continue_to()`. Level 6 would become a middle level; LW4 and LW5 follow by themselves; `test_level_6` never presses Enter on Level 6's card;
- **CM2 and the camera:** Main reads `_arena_left` per level in `_ready()`, so a level without `Bounds/ArenaLeft` keeps the old camera;
- **the credits** (S-06), if they come back: Main's and the HUD's, an X item. Today Enter on the last card returns to the title (D4);
- **a new key,** if the level needs one: an input action, a name on the pause line, and an entry in `test_pause_controls`'s `NAMES` (PC4), all by a dated revision.

## For the sound work

- **The author's decision (2026-12-20):** only one new sound is made, SFX-HEAL, for the health pack. The author generated four takes in ElevenLabs from Claude's prompt and chose take 3 (`design/generation-prompts.md`, `generated/raw/`, `generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md`, untracked until Revision 22 commits them). It is wired in only after a dated revision, Revision 22. Every other sound below is not made.

- **Designed for Level 6 and not built:** SFX-VOSS-CHARGE, SFX-VOSS-SHARD, SFX-VOSS-BEAM and SFX-VOSS-LAND (D6: no new sound). Their visual twins are built. A refused cut (the ward) has no sound either. `test_level_6` counts only `hurt` and `stomp` sounds.
- **Designed for Level 5 and not built:** the avalanche's rumble, and a shield clank for a refused cut.
- **A block sound,** SFX-BLOCK (`../assignment-8/pitch/GDD.md:343`), designed and not built (B6, D6). The place for it is the shot's branch where `block_shot()` returned true, in `spore.gd`, `arrow.gd`, `amber_bolt.gd` and `amber_beam.gd`. That needs a dated revision first.
- **A heal sound** (from Level 2). `health_pack.gd` plays `pickup` today. Read again on 2026-12-20 by the main session: HP1, HP2 and HP4 count `pickup` sounds at the pack (HP4 through `_pack_kept()`); HP5 and HP6 count none, and nor do GP1, FP1 and LP1. Revision 22's probe settles which of them fail and are re-pinned.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Level 3 and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second stand.
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`).
- The pause line names M and N as "music on/off" and "sound effects on/off"; a sound change does not touch it.

## What is unverified

- **Checked by the author in play, 2026-12-20:** how the two rows read on the dimmed game, under `../play-home`; no problem found. Which levels were paused was not recorded. What follows is the question as this run left it: how the two rows read on the dimmed game, at the 1280 × 720 window (the 1920 × 1080 view scaled by about 0.67, so 28 px text draws at about 19 px), over each level's colours, and whether they sit well under the pause menu. A headless run draws nothing; only the author's play can judge it. Pause any level in play and look.
- **Whether a browser takes F1, F3 or F9 before the game sees them** (F1 is help in some browsers, F3 find). It cannot be checked without the Web templates (D2, F10). Quit, also named nowhere on the line, is hidden on the Web as before.
- **The mouse filter** of the new Label is Godot 4's Label default (ignore), inferred, not measured; it cannot block the pause buttons in a keyboard-only game, but a mouse click on the bottom band was not tried.
- **Mutations k1–k6** were not run by this run. The main session ran them at its gate, and each failed as predicted (above).
- **Level 6 in play,** CM1's margin (1.9 px against 2), the route that replays only at a fixed tick, paths not reached by a check, the cost scripts not loading Levels 5 and 6, and the same bytes on another machine: as Level 6's handoff says (`git show 95315833:…/HANDOFF.md`, "What is unverified"). Run 7 changed none of them.
