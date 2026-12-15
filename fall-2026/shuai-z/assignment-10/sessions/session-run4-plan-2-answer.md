I reran the start and read every file the task touches. Nothing is edited. The rerun matched Revision 4, R4.4, exactly, so here is Run 4's plan.

## 1. The start rerun: as R4.4 expects

Same bracket and forms as HANDOFF.md:
1. `test_real_folder_before` (plain).
2. Every suite with `HOME=…/scratch-home`, plus `test_menu_end_card`.
3. The two cost scripts, each alone.
4. The scratch `test_user_dir_probe` and `test_no_progress_anywhere`.
5. Plain `test_menu_end_card`, then `test_real_folder_after`, then the plain probe.

**What failed, all as written in HANDOFF.md or R4.4:**

| Test | Result |
|---|---|
| `test_real_folder_before` | `FAIL  RF1 … (["progress.json"])`, RF0 and RF2 pass. The listing holds only `progress.json` (168 bytes, sha256 `99dac845…389402`) |
| `checks.tscn 60 300` | 59 PASS and `1 check(s) FAILED`. The one FAIL is `:1222`, `(starts 1)`. `:425` passes with `(restart requests 1)`. 18 SCRIPT ERRORs: 9 at `:140`, 9 at the later `Level1` accesses |
| tint at 30, 60 and 144 | `FAIL  setup: Enter starts play`, 5 PASS each |
| run dust state | D1 and D12 pass; D2–D11, D13 and D14 fail, 12 FAILED, with the same messages |
| R1 | `RESULT FAIL: 3 checks, 3 failed, 133 frames` |
| level flow | `RESULT FAIL: 4 checks, 3 failed, 434 frames`: L1, L3, and L2's setup stops at x 5080.0 |
| R13 | `RESULT FAIL: 4 checks, 3 failed, 782 frames`: R13.3, R13.4, and `setup: the end card did not show` |
| R14 | `RESULT FAIL: 5 checks, 3 failed, 679 frames`: R14.4, R14.5, and R14.6's SCRIPT ERROR at `scorpion_rule_test.gd:126`, then `setup: A did not wake` |
| `test_save_game_unwritable` | `RESULT FAIL: 2 checks, 1 failed, 176 frames`; GU2 fails with level dunes |
| `test_real_folder_after` | RF3 `PASS … (1 files; changes [])`, then `FAIL  RF4 … (["progress.json"])` |

**What passed, with the handoff's counts:**
- clips 51, states 99, edges 108 and 66, pin 20;
- slash sparks `0 failure(s)` and `all checks passed`; run dust config `0 failure(s)` at 60 and in realtime;
- input map 4, levels list 5;
- R2–R12 and R15 with Run 2b's counts and frame counts;
- audit `3793a39b…`;
- save read 20, newer 3, write 6, unwritable 3, round trip 1 then 2, guard 4;
- 2b's best 4, pause 2, title 5; probe 8, menu title 9, menu pause 7;
- `test_menu_end_card` 9 in both forms, the same strings;
- the probe 3 in both forms (plain: `FORM: real HOME`), NP2 `(found [])`;
- cost: `0.0043 ms per scorpion per frame (at most 0.0047)`; effects A +0.0066 ms and B +0.0022/+0.0022 ms.

**Forbidden lines.** Only `checks` and R14 have any, both expected. One more log matches, `logs/gamemut_test_menu_title_60fps.log`, but it is an old mutation log that this rerun did not write.

## 2. The plan

### Files and changes

**`game/app/main.gd:75-76`: the comment only.** "It survives a restart, so Enter on the end card plays it again." becomes "It survives a reload. Enter on an end card sets it to the next level in the level list, or back to Level 1's own after the last level, before the reload (D4)."

**Key helpers.** `checks.gd`, `invulnerable_tint_checks.gd` and `test_run_dust_state.gd` have none, so each gets one small helper, `_tap_key(code: Key)`. It does what `_tap` does (press, 2 physics frames, release), but with an `InputEventKey` that sets both `keycode` and `physical_keycode`, sent with `Input.parse_input_event`.

**A tick counter, for exact times.** `test_level_flow_pin.gd`, `test_scorpion_r13_go_on.gd` and `test_scorpion_r14_flow.gd` each get one `_physics_process` that reads only. It adds 1 to `_ticks_of[current_scene.get_instance_id()]` on every tick where the current scene is a ready `Main` in PLAYING or DYING. This is `test_menu_end_card`'s rule (S10), kept per Main instance, so a reload in the middle cannot mix two levels' counts (the cause of EC4's first failure) and no line of a "follows" step has to change. Each expected time line is `"Time %.2f s" % (ticks / 60.0)`, read from the card's own Main.

**Doc comments.** The header comments of the touched tests now describe the new pins. They are comments, not assertions.

### Every row, old and new side by side

| File:line | Id | Old message / expected | New message / expected | Kind |
|---|---|---|---|---|
| `checks.gd:425` | — | "Enter on the end card plays the level again" / `_restart_requests == 1` | "Enter on Level 1's end card goes on to the dunes: one restart request, and Main.level_path is now the dunes' scene" / `_restart_requests == 1 and Main.level_path == "res://content/dunes/dunes.tscn"` (brief section 1). The old behaviour leaves `level_path` at `""`, so the check fails on it | re-pinned |
| `checks.gd:135-137` | `_start_level()` | — | sets `Main.level_path = ""` before `MAIN.instantiate()` and prints `FIXTURE: Main.level_path set to "" before Main is instanced, as a new start of the game would` | fixture |
| `checks.gd:1163` | `:1168`, `:1173` | `_tap(&"restart")` | `_tap_key(KEY_ENTER)`. Messages and expected values unchanged | new input |
| `checks.gd:1220` | `:1222` | `_tap(&"restart")` | `_tap_key(KEY_ENTER)`, unchanged otherwise | new input |
| `invulnerable_tint_checks.gd:192` | setup "Enter starts play" | `_tap(&"restart")` | `_tap_key(KEY_ENTER)` | new input |
| `test_run_dust_state.gd:100` | D2 | `_tap(&"restart")` | `_tap_key(KEY_ENTER)` | new input |
| `test_scorpion_r01_buried.gd:27-31`, `:42` | R1.1–R1.3 | Space at tick 20; measured text "Space and J pressed" | `KEY_W` at ticks 20 and 23; measured text "W and J pressed". Expected values unchanged | new input |
| `test_level_flow_pin.gd:37`, `:91` | L1 | "Level 1's end card shows exactly its three lines" / `["Level complete", "Press Enter to play again", "Press → to go on to the dunes"]` | "Level 1's end card shows exactly its lines under decision F, with no save path" / `["Level complete", "Time <t> s", "Press Enter to go on"]`, where t is the counted ticks | re-pinned |
| `:105` | L3 | "Enter on the card plays Level 1 again" / Level 1, PLAYING, no title, Rudy PLAY, hearts 3, gear NONE | "Enter on Level 1's card goes on to the dunes" / the dunes' scene, PLAYING, no title, Rudy PLAY, hearts 3, gear NONE | re-pinned |
| before `:114` | L2 | — | `Main.level_path = ""`, then `get_tree().reload_current_scene()`, printed as a `FIXTURE:`, as R13.8's fixture does. Then the second Level 1 card. L2's assertion is unchanged | fixture |
| `test_scorpion_r13_go_on.gd:18`, `:55` | R13.3 | "Level 1's end card shows the go_on line under its two lines" / `LEVEL_1_CARD` (3 old lines) | "Level 1's end card shows its lines under decision F" / `["Level complete", "Time <t> s", "Press Enter to go on"]` | re-pinned |
| `:65` | R13.4 | "Enter on Level 1's card still plays Level 1 again" / Level 1, PLAYING, no title, hearts 3 | "Enter on Level 1's card goes on to the dunes, arriving as go_on does" / what R13.6 and R13.9 assert: the dunes, PLAYING, no title, Rudy PLAY within 1 px of (300, 840), hearts 3, gear NONE, and four scorpions, each BURIED, visible, at its x from `SCORPION_STARTS` on y 840. **Still one check**, built by new helpers; `_check_arrival` and R13.9's code stay as they are | re-pinned |
| before `:72` | R13.5 | — | the same `level_path = ""` and reload fixture as L2, printed | fixture |
| `:19`, `:127` | R13.7 | `DUNES_CARD` = `["Level complete", "Press Enter to play again"]` | `["Level complete", "Time <t> s", "Press Enter to return to the title"]`, with t from the dunes Main's own count. The rest of R13.7 (go_on does nothing there) is unchanged | re-pinned |
| `test_scorpion_r14_flow.gd:18`, `:73` | R14.4 | "…the end card, with its two lines" / `TWO_LINES` | "…the end card, with the last level's lines under decision F" / COMPLETE, CELEBRATING, `["Level complete", "Time <t> s", "Press Enter to return to the title"]` | re-pinned |
| `:88` | R14.5 | "Enter on the card plays the stretch again, from its start" / dunes, PLAYING, Rudy at the start, hearts 3, gear NONE, checkpoint start | "Enter on the dunes' card returns to the title over Level 1, New journey focused" / a new Main, Level 1's scene, state TITLE, title showing, `gui_get_focus_owner()` is the Button with text "New journey", Rudy WAITING, hearts 3, gear NONE, checkpoint start | re-pinned |
| before `:98` | R14.6 | — | `await fresh_main(DUNES, false)` and a `FIXTURE:` line. Its assertion is unchanged | fixture |
| `test_save_game_unwritable.gd:34` | GU2 | "S8: the game stays playable: Enter on the card plays Level 1 again, in play" / PLAYING, PLAY, hearts 3, no card, Level 1 | "S8: the game stays playable: Enter on the card goes on to the dunes, in play" / the same, with the dunes' scene | re-pinned |
| `test_real_folder_before.gd:16` | RF1 | "the real folder has no progress.json or progress.json.tmp" / neither key | "the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read" / no `.tmp` key. The measured text shows the `progress.json` entry or "none" | re-pinned (Rev 4) |
| `test_real_folder_after.gd:27` | RF4 | the same as RF1 | "the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before" / no `.tmp`, and `listing.has("progress.json") == stored.has("progress.json")` | re-pinned (Rev 4) |

RF3 and the "follows" rows are not touched.

### The time line: every test can count its own ticks
- **L1 and R13.3.** One Main, from New journey to the circle. The count covers PLAYING only, so the title is excluded.
- **R13.7.** The dunes Main that `go_on` made, counted under its own instance id.
- **R14.4.** It covers **two falls in the gap with respawns** (R14.2 and R14.3). So it is the first test to time a run that has deaths in it, which HANDOFF.md lists as unverified. The counter includes DYING, as S10 says ("Deaths and respawns count").
  - If Main's count disagrees across a death, R14.4 fails. I would then stop and report a finding, not loosen the check.
  - The other choice, your decision: time R14.4 from a run with no death. That would need a fresh Main before R14.4, which R2.3 does not name.
  - I recommend the exact form.

### `checks.gd`: the `_start_level()` fixture fixes every stop
`checks.gd:137` is the only `MAIN.instantiate()` in the file, and every later part makes its Main through `_start_level()`: `:431`, `:448`, `:465`, `:691`, `:892`, `:1018`, `:1144`, `:1212`, `:1323`, `:1335` and `:1348`. Each of the 18 SCRIPT ERRORs follows from that:
- 9 are at `:140`, `Level1/Waystone` on a Main built from the dunes;
- the others are each part's first `Level1` access: `:435`, `:469`, `:694`/`:865`, `:901`, `:1029`, `:1149`, `:1229`, `:1578` and `:1708`.

With `level_path = ""` set there, `_take_level()` keeps the scene's own `Level1` (`main.gd:104-105`), so every one of those accesses has its node.

### Counts I expect after Run 4
These are your numbers before Run 3, with no difference:
- checks 141;
- tint 15 at each of 30, 60 and 144;
- run dust state 14; R1 3; level flow 5; R13 9; R14 6;
- `test_save_game_unwritable` 2;
- RF before 3 and after 3.

Frame counts change, because of the reload fixtures. Everything else keeps the counts above.

### Where R2.3 is incomplete
None of these needs a revision, unless you want one:
1. **L2 and R13.5.** Setting `Main.level_path = ""` does nothing to a running dunes Main. Each fixture needs a reload as well, exactly as R13.8's existing fixture does (`:137-140`).
2. **R14.5's old fresh-start conditions** (hearts 3, gear NONE, checkpoint start) are kept, with Rudy WAITING on the title (M2), so the row is not weaker. The dunes' (300, 840) is dropped, because it is not Level 1's start in the brief.
3. **R1.1's measured text** names W instead of Space. That is wording, not an expected value.

### What must not change, and how it is checked
- **Must not change:** every other line of the game; `Progress`, `Levels`, the HUD, the menus and the end card; the input map, `scripts/run-test.sh`, `game/shaders/` and `teach/`; every other test; RF3 and every "follows" row.
- **How it is checked:** `git status --short` after the import must list only the eleven files above, which are main.gd and ten tests.
- **The rerun:** everything in HANDOFF.md, in the same bracket, plus the audit, both cost scripts, and the six teaching checks in the plain form. Every game test must exit 0 with no forbidden line. The solution must give 3/3 three times; the starter must fail on assertions, 2, 1 and 2.
- **Where I stop:**
  - a "follows" row that does not pass unchanged;
  - R1.3 failing on the button's timing;
  - New journey not reacting while Main is a child rather than the current scene (as in `checks`, tint and run dust);
  - R14.4's time disagreeing.

  The last two have not been tested inside those suites.

**`HANDOFF.md`** will be written as Run 3b's, with the table above as "every row changed". "Tests that fail on purpose" will say it is empty.

`git status --short` is unchanged: `?? logs/`, `?? sessions/prompt-run4.txt`, `?? ../scratch-home/`.

**Decision needed:** approve the plan, and say whether R14.4 should keep the exact time with its two deaths in it (my recommendation) or be timed from a run with no death.