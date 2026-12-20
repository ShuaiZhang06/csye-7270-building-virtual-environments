# HANDOFF — Run 8, the heal sound (brief Revision 22)

Claude Code (Claude Opus 5.5) wrote this at the end of Run 8, on 2026-12-20, in the main checkout on branch `shuai-z/assignment-10`, from `a2faec7b` (`CHANGE-BRIEF.md` Revision 22).

**Where the previous handoff is.** It is Run 7's, with the main session's gate, in git: `git show 62ac8878:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Its Run 7 sections are not repeated here; look there. They cover the pause line's node, `test_pause_controls` and its mutations k1–k6, and Run 7's final rerun.

**What is carried forward.** The sections a later run still needs are below, with Run 8's additions:
- "How a level session uses the contract";
- "What a later level would need";
- "For the sound work";
- "What is unverified".

**The task.** On 2026-12-20 the author decided that only one new sound is made, for drinking the health pack. They generated four takes in ElevenLabs from the main line of Claude's prompt and chose take 3. Revision 22 records:
- the take and the game file made from it;
- a probe;
- decisions Q1–Q6;
- the re-pins (R22.4);
- the mutations q1–q5.

Run 8's plan session ran the start rerun, confirmed the probe, and proposed the plan. The author approved it on 2026-12-20: "批准，开放编辑" ("approved, open editing"). In the same approval they accepted the one place the plan differs from R22.6's list: HP4's heal baseline (below).

**Committed, not pushed.** This run used no git command that writes. After the main session's gate (below), and after the author listened to the sound in play, it was committed in the main session as `5da58145` (19 files), on the author's word on 2026-12-20: "试玩过了，声音没有问题，可以提交" ("I played it, the sound is fine, it can be committed"). The commit holds Q6's files too: `design/generation-prompts.md`, `generated/raw/SFX-HEAL-01.wav` to `-04.wav` and the generation log. Nothing is pushed or tagged.

## The main session's gate, 2026-12-20

Claude Code checked this run in the main session before the commit, as the assignment's gate says.

**The session.** Run 8's implementation (resumed session `7c4fd20c-fe5f-4020-9979-a272d85dd124`) ended in 135 turns, with no permission denial. Its diff touched exactly the plan's files: six changed (`.gitignore`, `HANDOFF.md`, `sfx.gd`, `health_pack.gd`, `checks.gd`, `test_level_2.gd`) and three new (`SFX-HEAL.wav`, its `.import`, `tools/prepare_sfx.py`). `design/` and `generated/` were byte for byte as before it. `SFX-HEAL.wav`'s SHA-256 is `d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`, as R22.1 says; the tool is the probe copy's, line for line; the `.import` file's parameters are SFX-PICKUP's. HP4's four baseline lines are the ones the author approved.

**The rerun.** The three projects imported with no `ERROR:` line, and `git status` then showed only the run's files. Every suite ran inside the real-folder bracket, at its count:
- `checks.tscn` 141 PASS, with "Sfx.play starts each of the seven sounds";
- `test_level_2` 17 PASS (1479 frames), under the scratch `HOME` and plain;
- `test_giant_wood` 22, `test_level_4` 25, `test_level_5` 18, `test_level_6` 22 (8029 frames), `test_rudy_block` 12 and `test_pause_controls` 5, each in both forms;
- the menus, the save tests and R1–R15 at their counts (R13 9 checks, 1150 frames); clips 51, states 99, edges 108 and 66, pin 20, the tint 15 at 30, 60 and 144 fps;
- the walk test 31 PASS three times, with `COUNTED:` 734, 931, 1329, 1206, 1214 and 3511 every time;
- the audit's digest `3793a39b…`; the scorpion cost 0.0043 ms (at most 0.0049);
- the teaching projects: the solution 3 of 3 on each exercise, the starter failing on assertions, 2, 1 and 2;
- both tools' self-tests, the five `draw_stand_ins.py --check` and `make_placeholders.py --check` runs, and `python3 -I tools/prepare_sfx.py --check`: `check: PASS`;
- `test_save_guard` 4 and `test_no_progress_anywhere` 2, last, under the scratch `HOME`.

The author's save was `99dac845…389402` at both ends, and the real folder was otherwise unchanged. The only `ERROR:` lines were "N resources still in use at exit" and WR6's `level_9`. The effects cost in this rerun: A +0.0053 ms (ranges apart), B +0.0014 ms against the running control and +0.0004 ms against `game_off` (both overlapping: not told apart). Neither script loads the pack.

**The mutations** q0–q5, in copies outside the repository, each running `checks.tscn`, `test_level_2.tscn` and `prepare_sfx.py --check`:

| # | Mutation | What failed |
|---|---|---|
| q0 | none | nothing: 141, 17, `check: PASS` |
| q1 | the pack plays `pickup` again | HP2 (`heal sounds +0, pickup sounds +1`), and also `checks`' "every sound … has a file, and every file is played somewhere" (`never played: [&"heal"]`), which the prediction below did not name |
| q2 | the pack also plays `heal` at full hearts | HP1 and HP4 (`heal sounds +1`) |
| q3 | the pack plays both sounds when it heals | HP2 (`heal sounds +1, pickup sounds +1`) |
| q4 | `heal` taken out of `STREAMS` and `TRIM` | both `checks` rows (`6 sounds; wrong: `; `no file: [&"heal"]`); `test_level_2` passed, as predicted |
| q5 | `SFX-HEAL.wav` given SFX-PICKUP's bytes | only `prepare_sfx.py --check`: `DIFFERS …`, `check: FAIL (1)`, exit 1 |

Every mutation failed where the prediction said, and q1 in one more place.

**The author's listen.** Before the commit, the author played under `../play-home` (the terminal shows the launch at 01:31 on 2026-12-20) and found the sound fine. Which levels, and whether the 3-heart touch was tried, were not recorded.

## The probe and the start rerun, before the plan

**The probe copy.** The main session made a copy of this folder at `62ac8878`, outside the repository (`/private/tmp/claude-501/s/888745002329/scratchpad/r22probe/…`). The plan session ran these through the copy's own wrapper and scratch `HOME`:
- **`prepare_sfx.py --check`:** `check: PASS`, SHA-256 `d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`;
- **`checks.tscn`:** 140 PASS and 1 FAIL, the six-sounds check;
- **`test_level_2`:** `RESULT FAIL: 17 checks, 1 failed, 1479 frames`, with `FAIL HP2 … pickup sounds +0`.

That is exactly what R22.1 predicts.

**The start rerun.** Every test the previous handoff lists was run in this folder, in its bracket and forms. Every game test exited 0 with that handoff's counts, and no forbidden line appeared. The plan session's answer is `sessions/session-run8-plan-answer.md` (untracked).

## Files changed

From `git status --short` after the last import:
```
 M .gitignore
 M game/content/level_2/health_pack.gd
 M game/systems/audio/sfx.gd
 M game/tests/checks.gd
 M game/tests/test_level_2.gd
?? game/systems/audio/sfx/SFX-HEAL.wav
?? game/systems/audio/sfx/SFX-HEAL.wav.import
?? tools/prepare_sfx.py
?? design/  generated/  logs/  sessions/approval-run8.txt  sessions/prompt-run8.txt  sessions/session-run8-plan-answer.md  ../play-home/  ../scratch-home/   (untracked as before; not this run's)
```

`HANDOFF.md` is also modified: this file, rewritten for Run 8.

**Unchanged:** `design/`, `generated/`, `CHANGE-BRIEF.md`, `CLAUDE.md`, the sword pickup, Rudy, Main, the HUD, Music, Assignment 2's six WAVs and their `.import` files, the input map, the export preset, the shared tools, every other test, the wrapper, `game/shaders/` and `teach/`.

### What each file got

**`tools/prepare_sfx.py`** (new, Q1)
- Copied word for word from the probe copy, so its comments are unchanged too.
- It cuts take 3 at 60–880 ms, fades in over 5 ms and out over 200 ms, mixes to mono, normalizes the peak to −1 dBFS, and writes a 16-bit WAV at 48 kHz.
- It refuses to write one of Assignment 2's six sounds.
- `--check` rebuilds the file in memory and compares it byte for byte with the game file.
- Run from this folder, it printed: `wrote SFX-HEAL.wav 820 ms, mono, 48000 Hz, 16-bit, peak -1.00 dBFS, loudest 100 ms -13.9 dBFS RMS, from generated/raw/SFX-HEAL-03.wav 60-880 ms, sha256 d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`. That is R22.1's SHA-256.

**`game/systems/audio/sfx/SFX-HEAL.wav` and `.wav.import`** (new)
- The `.import` file was made by the first import, before any script named the WAV (R22.1's order).
- Its `importer`/`type` and its `[params]` block (lines 13–24) are the same as `SFX-PICKUP.wav.import`'s, line for line.
- Its uid is `uid://b811i3qmy2awo`, the same as the probe copy's.

**`game/systems/audio/sfx.gd`** (Q2, Q5)
- `&"heal": preload("res://systems/audio/sfx/SFX-HEAL.wav")` added after `pickup` in `STREAMS`.
- `&"heal": 0.0` added after `pickup` in `TRIM`.
- The doc comment "Each of the six sounds (CHANGE-BRIEF.md revision, six sounds)" became "Each of the seven sounds (Assignment 2's six, and Revision 22's heal for the health pack)".
- `TRIM`'s comment ("within 4.3 dB of each other") stays as it is: it is still true with seven (R22.1).

**`game/content/level_2/health_pack.gd`** (Q3, Q5)
- `:71` `Sfx.play(&"pickup")` became `Sfx.play(&"heal")`.
- `:7` "pickup sound" became "heal sound (SFX-HEAL; Revision 22)".
- At full hearts it still plays nothing. One scene serves Levels 2, 3, 5 and 6, so all four changed at once.

**`game/tests/checks.gd`**
- The header's "each of the six sounds" became "each of the seven sounds (Assignment 2's six and Revision 22's heal)".
- A header note says what Revision 22 re-pinned.
- The comment "# The six sounds" became "# The seven sounds".
- The re-pinned check is below.

**`game/tests/test_level_2.gd`**
- HP1, HP2 and HP4's wording in the header.
- A Revision 22 note in the header.
- HP1, HP2, HP4 and `_pack_kept()`, below.

**`.gitignore`** (Q6)
- "The game's six sound effects" became "seven".
- Added, with a comment: `!generated/raw/*.wav`.
- `git status --short` still shows `?? generated/` as one folder, because git collapses an untracked folder.
- `git status --short -uall generated/` lists all five files:
  ```
  ?? generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md
  ?? generated/raw/SFX-HEAL-01.wav
  ?? generated/raw/SFX-HEAL-02.wav
  ?? generated/raw/SFX-HEAL-03.wav
  ?? generated/raw/SFX-HEAL-04.wav
  ```
- `git check-ignore -v --no-index generated/raw/SFX-HEAL-03.wav` names the new rule, which un-ignores it:
  ```
  fall-2026/shuai-z/assignment-10/.gitignore:11:!generated/raw/*.wav	generated/raw/SFX-HEAL-03.wav
  ```

## The re-pins (R22.4), old and new wording

Expected values are from Revision 22, not read from the code. None is deleted, and no expected value is weakened.

| Check | Old | New |
|---|---|---|
| `checks.gd` (the check after "# The seven sounds") | "Sfx.play starts each of the six sounds from its own file, on the SFX bus", with `Sfx.STREAMS.size() == 6 and wrong.is_empty()`; detail `", ".join(wrong)` | "Sfx.play starts each of the seven sounds from its own file, on the SFX bus", with `Sfx.STREAMS.size() == 7 and wrong.is_empty()`; detail `"%d sounds; wrong: %s"`. The rest of the check is unchanged: each id plays `SFX-<ID>.wav` on the SFX bus |
| HP2 | "at 2 hearts, touching the health pack gives one back, and it is taken": hearts 2 → 3, taken, hidden, `sfx(&"pickup") == pickups + 1` | "… and it is taken, with one heal sound": hearts 2 → 3, taken, hidden, `sfx(&"heal") == heals + 1 and sfx(&"pickup") == pickups` |
| HP1 ("passes, but stops testing what it says") | "at 3 hearts, touching the health pack changes nothing": hearts 3, not taken, visible, `sfx(&"pickup") == pickups` | the same, and `sfx(&"heal") == heals`; the detail line adds `heal sounds +%d` |
| HP4, through `_pack_kept()` | `_pack_kept(pack, pickups)`: hearts 3, not taken, visible, `sfx(&"pickup") == pickups`, on every tick of the line and after it | `_pack_kept(pack, pickups, heals)`: the same, and `sfx(&"heal") == heals` |

**HP4's heal baseline, which differs from R22.6's list. The author accepted it in the approval.** R22.6 names "HP1, HP2, `_pack_kept()` and its header" in `test_level_2.gd`. Giving `_pack_kept()` a heal baseline needs four lines in HP4's body. They are within Revision 22's "HP4, through `_pack_kept()`".

| Line | Old | New |
|---|---|---|
| after `pickups = sfx(&"pickup")` in HP4 | none | `heals = sfx(&"heal")` |
| the `kept` comment | `# hearts 3, not taken, visible, no pickup sound, on every tick` | `# hearts 3, not taken, visible, no pickup or heal sound, on every tick` |
| both calls in HP4 | `_pack_kept(pack, pickups)` | `_pack_kept(pack, pickups, heals)` |
| HP4's detail line | `… visible %s, pickup sounds +%d` | `… visible %s, pickup sounds +%d, heal sounds +%d` |

`heals` is declared once, in HP1 (`var heals := sfx(&"heal")`), and set again before HP2 and HP4, as `pickups` is.

## The short check, before the re-pins

After the wiring and the second import, these were run under the scratch `HOME`:
- `checks.tscn 60 300`: exit 1, 140 PASS, one failure.
  ```
  FAIL  Sfx.play starts each of the six sounds from its own file, on the SFX bus
  PASS  every sound the game's scripts play has a file, and every file is played somewhere  (no file: []; never played: [])
  1 check(s) FAILED
  ```
- `test_level_2.tscn 60`: exit 1.
  ```
  FAIL  HP2 at 2 hearts, touching the health pack gives one back, and it is taken  (hearts 2 -> 3, taken true, visible false, pickup sounds +0) - R6.2, S-02: one heart
  RESULT FAIL: 17 checks, 1 failed, 1479 frames
  ```

Nothing else failed, and the two checks failed exactly as in the probe. So the re-pins went ahead.

## The final rerun

**The imports.** `godot --headless --path game --import` ran three times: after the WAV, after the wiring, and after the re-pins. Each exited 0, with no `ERROR` or `WARNING` line.

**Where the output is.** Each run's output was saved to this session's scratchpad (`/private/tmp/claude-501/s/571189851939/scratchpad/f_*.txt`, `g_*.txt`, `u_*.txt` and `q_*.txt`). These are not committed and may be cleared.

**The order:**
1. `./scripts/run-test.sh test_real_folder_before.tscn 60`, plain: the bracket opens.
2. Under `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home`, each as `HOME=… ./scripts/run-test.sh <test> 60 [300]`:
   - the walk test (`60 300`), twice;
   - clips, states, edges at 60 and 30, pin;
   - `checks.tscn 60 300`;
   - invulnerable tint at 30, 60 and 144;
   - slash sparks config and state; run dust config at 60, and state;
   - input map; level flow;
   - `audit_scorpion_after_hit.tscn 60 300`;
   - levels list; `test_pause_controls`;
   - R1–R15;
   - save read, newer, write, unwritable;
   - round trip write, then read;
   - game best, pause, title, unwritable;
   - `probe_menu_input`; menu title; menu pause; end card;
   - `test_level_2`; `test_giant_wood`, `test_level_4`, `test_level_5` and `test_level_6` (each `60 300`);
   - `test_rudy_block`; `test_save_guard`; `test_user_dir_probe.gd`.
3. Alone, under the scratch `HOME`, in this order:
   - `test_run_dust_config.gd realtime`;
   - `cost_scorpions.gd 60 300`;
   - `cost_effects.gd 60 300`;
   - `test_no_progress_anywhere.tscn 60`, after every scratch suite.
4. Plain:
   - `test_menu_end_card`;
   - `test_giant_wood 60 300`, `test_level_4 60 300`;
   - `test_rudy_block`;
   - `test_level_5 60 300`, `test_level_6 60 300`;
   - `test_pause_controls`;
   - `test_level_2`, which is new to the plain list this run because it changed.
5. `./scripts/run-test.sh test_real_folder_after.tscn 60`, plain: the bracket closes.
6. After the bracket:
   - `./scripts/run-test.sh test_user_dir_probe.gd 60`, plain;
   - `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_emerge.tscn 60`, likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`, and the same three with `GODOT_PROJECT=teach/starter`;
   - `python3 -I tools/make_placeholders.py --self-test`;
   - `python3 -I tools/draw_stand_ins.py --self-test`;
   - `python3 -I tools/draw_stand_ins.py --check <id>` for `level_2`, `giant_wood`, `level_4`, `level_5` and `level_6`;
   - `python3 -I tools/prepare_sfx.py --check`.

**What it showed:**
- **Exit status.** Every run exited 0, except the three starter checks, which exited 1 as designed, each on its assertions.
- **Forbidden lines.** None: no `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` in any output.
- **Counts.** Every suite kept the previous handoff's count, frame counts included: `checks` 141, `test_level_2` 17.
- **The real save.** RF1–RF4 passed. The author's real save was 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`, at both ends.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 31 checks, 0 failed, 9802 frames` each; `COUNTED` level_1 734, level_2 931, giant_wood 1329, level_4 1206, level_5 1214, level_6 3511 on both runs |
| **`checks.tscn 60 300`** | **141 PASS, `all checks passed`**, including `PASS Sfx.play starts each of the seven sounds from its own file, on the SFX bus (7 sounds; wrong: )` and `PASS every sound the game's scripts play has a file, and every file is played somewhere (no file: []; never played: [])` |
| **`test_level_2.tscn 60`, scratch then plain** | **`RESULT PASS: 17 checks, 0 failed, 1479 frames` each**; HP1 `pickup sounds +0, heal sounds +0`; HP2 `hearts 2 -> 3, … heal sounds +1, pickup sounds +0`; HP4 `… pickup sounds +0, heal sounds +0` |
| `test_level_6.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 8029 frames` each |
| `test_level_5.tscn 60 300`, scratch then plain | `RESULT PASS: 18 checks, 0 failed, 4226 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 25 checks, 0 failed, 4532 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 3882 frames` each |
| `test_rudy_block.tscn 60`, scratch then plain | `RESULT PASS: 12 checks, 0 failed, 792 frames` each |
| `test_pause_controls.tscn 60`, scratch then plain | `RESULT PASS: 5 checks, 0 failed, 17 frames` each |
| clips / states / edges 60 / edges 30 / pin | 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks), `RESULT PASS` |
| invulnerable tint at 30 / 60 / 144 | `all checks passed` each |
| slash sparks config / state | `0 failure(s)` / `all checks passed` |
| run dust config at 60 and realtime / state | `0 failure(s)` each / `all checks passed` |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6 (842 frames), 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` (scratch only) | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1488 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | `RESULT PASS: 3 checks, 0 failed` each |
| `test_no_progress_anywhere` (scratch only, last) | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0046 ms per scorpion per frame (at most 0.0047) <= 0.05 ms` |
| `cost_effects.gd 60 300` | see "The effects cost" below |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 (E1.2, E1.3) / 1 (E2.3) / 2 (E3.2, E3.3) failed, on assertions, as designed |
| `make_placeholders.py --self-test` / `draw_stand_ins.py --self-test` | `self-test: PASS` each |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` / `level_5` / `level_6` | `counts: 11 stand-in` / `15` / `20` / `16` / `19`, exit 0 each |
| **`prepare_sfx.py --check`** | **`same SFX-HEAL.wav 820 ms, mono, 48000 Hz, 16-bit, peak -1.00 dBFS, loudest 100 ms -13.9 dBFS RMS, … sha256 d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`, `check: PASS`, exit 0** |

### The effects cost

As measured, in this run's final rerun:
```
  effect_a           - game_off           +0.0061 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0016 ms  (round-mean ranges overlap: not told apart)
  game_off_running   - game_off           +0.0010 ms  (round-mean ranges overlap: not told apart)
  effect_b           - game_off           +0.0026 ms  (round-mean ranges overlap: not told apart)
```

**Effect B was not told apart from its control again,** in this run's final rerun and in its start rerun. The start rerun measured +0.0000 ms against the running control (ranges overlap) and +0.0025 ms against `game_off` (ranges apart). In Run 7's rerun, B against the running control was +0.0022 ms, ranges apart. This is the run-to-run spread seen at earlier gates. Neither script loads the health pack or plays a sound.

### `ERROR:` lines, and what they mean

- **`ERROR: N resources still in use at exit`** appears, with ObjectDB leak warnings, in most game outputs (N from 2 to 9; `checks` 9, `test_level_2` 4). It is exit-time noise, as at every gate; the wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`** appears once, in `test_save_write`. WR6 checks it on purpose.
- There is no other `ERROR:` line. The three imports had none.

## Mutations q1–q5: predicted, for the author's gate

These are the predictions this run wrote before the gate. The main session ran them at its gate; the results are in "The main session's gate" above.

| # | Mutation | Fails | On |
|---|---|---|---|
| q1 | the pack plays `pickup` again | HP2 | `heal sounds +0, pickup sounds +1` |
| q2 | the pack also plays `heal` on a touch at full hearts | HP1, HP4 | HP1 `heal sounds +1`. HP4's `_pack_kept()` is false from the touch tick on, so its detail shows `heal sounds +1` |
| q3 | the pack plays both `heal` and `pickup` when it heals | HP2 | `heal sounds +1, pickup sounds +1` |
| q4 | `heal` removed from `Sfx.STREAMS` and `TRIM`, while the pack still plays it | `checks`' seven-sounds check, and "every sound … has a file" | `6 sounds; wrong: `; `no file: [&"heal"]` |
| q5 | `SFX-HEAL.wav` replaced by `SFX-PICKUP.wav`'s bytes | `python3 -I tools/prepare_sfx.py --check` | `DIFFERS …`, `check: FAIL (1)`, exit 1 |

**Under q4, HP2 still passes.** `Sfx.play` counts a play before it looks for a player, so the count still rises and only a `push_warning` ("Sfx: no sound for heal") shows the problem. `checks.gd` is the check that catches q4.

**Under q5, no Godot test fails.** `checks.gd` reads the file's name, not its bytes (R22.4).

## What the next run may rely on

- **The heal sound.**
  - `Sfx.STREAMS` and `Sfx.TRIM` hold seven ids. `heal` plays `SFX-HEAL.wav` on the SFX bus, with trim 0.0 dB.
  - The health pack plays `heal` exactly once, on the tick it heals, and nothing at full hearts. This holds in Levels 2, 3, 5 and 6.
  - The sword pickups still play `pickup` (Q4).
- **The game file is reproducible.**
  - `python3 -I tools/prepare_sfx.py --check` rebuilds it from `generated/raw/SFX-HEAL-03.wav` and must say `check: PASS`, with SHA-256 `d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`.
  - The same bytes are promised only with the same numpy (2.1.3 in R22.1).
  - The check needs the take, which is committed once Q6's files are.
- **`checks.gd` pins the table.** Its seven-sounds check and "every sound … has a file" check pin the table against the scripts. A new sound needs a dated revision and a re-pin of the count.
- **`test_level_2`'s pack checks** (HP1, HP2 and HP4) count both `pickup` and `heal`.
- **Every documented test passes** in its bracket and forms (the final rerun). The author's real save was unchanged at both ends.
- **Everything the previous handoffs list** under "What the next run may rely on" still holds (`git show 62ac8878:…/HANDOFF.md`, and Level 6's in `95315833`).

## Stale in `CLAUDE.md`, for the main session to fix

The main session applied this list to `CLAUDE.md` after the commit, on 2026-12-20.

- **The history paragraph:** a line for Run 8 (Revision 22; the heal sound; the tool; the two re-pins).
- **"Project context":**
  - Level 2's bullet says the health pack "still plays the `pickup` sound", and that SFX-HEAL "is wired in only after a dated revision (Revision 22)". It now plays `heal` (Revision 22, Run 8), in every level that holds the pack.
  - A line for `tools/prepare_sfx.py` and its `--check`, which is outside `game/` and needs numpy.
- **The test list:**
  - `checks.tscn`'s line could note that its sound check now counts seven;
  - `test_level_2`'s line: 17 PASS, and now also run plain;
  - add `python3 -I tools/prepare_sfx.py --check`, exit 0, `check: PASS`, beside the other tool checks.
- **"Out of scope":** the sound sentence. SFX-HEAL is wired in (Run 8), and no other sound is made.
- **"Assertions changed on purpose":** a "Revision 22's re-pins" paragraph, pointing at this handoff's table:
  - `checks.gd`'s six to seven sounds;
  - HP2;
  - HP1 and HP4, through `_pack_kept()`, with HP4's four baseline lines.
- **"Ownership" / "Unconfirmed":** the heal sound's level in the mix and its feel in play (below), and `TRIM`'s `heal` set by ear without a new revision (Q2).

## How a level session uses the contract

This is the earlier handoffs' section, still true. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11, 14, 15, 16, 19, 21 and 22 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions, at the real camera positions, for the author to look at before playing. Levels 5's and 6's mock scripts lived in worktrees that were removed on 2026-12-20, so they are gone.
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`. A level may also hold `Bounds/ArenaLeft` (X28): past its x, Main's camera holds `limit_left` there.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death. A fight that cannot be scripted by x conditions can be recorded from a bot as `{"until": {"ticks": N}}` steps (Y10).
5. **Every suite in the bracket,** with the walk test twice.

**A new shot** (from Revision 15): a projectile that the shield should stop calls `rudy.block_shot(travel)` first, with its direction of travel, and `take_hit()` only if that returns false, as `spore.gd:91`, `arrow.gd:94`, `amber_bolt.gd` and `amber_beam.gd` do. A hazard that the shield should not stop calls `take_hit()` alone, as `amber_shard.gd` and `crystal_spikes.gd` do. Either is the level's own file; `rudy.gd` does not change for it.

**A health pack in a new level** is Level 2's `health_pack.tscn` under `Enemies`. It now plays `heal`, and a level's own test that counts sounds at it should count `heal`, not `pickup`.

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
- **A fight can be routed by ticks** (Y10). The bot is gone with its worktree (removed on 2026-12-20).

**What Run 7 learned** (in full in `git show 62ac8878:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
- **A probe copy proves a scene change inert before any edit.**
- **A headless run lays out Control rects without drawing.** Read rects two frames after a container shows, and require a non-zero size.
- **Match a key's name as a whole word,** not as a substring.
- **The game's Labels resolve to Open Sans SemiBold** at runtime.
- **A ternary of an enum and an int needs a typed variable.**

**What Run 8 learned:**
- **Import a new asset before any script names it.** A `preload()` of a file with no `.import` yet fails the autoload's compile (R22.1). Godot imported the WAV cleanly on its own; the second import, with the wiring, was clean too.
- **A count check that passes for the wrong reason needs the new id too.** HP1 and HP4 still passed after the pack's sound moved to `heal`, because they counted only `pickup`. Adding `heal` to them restores what they say.
- **A `Sfx.play()` of an id with no player still counts it.** So a count test cannot catch a missing stream; `checks.gd`'s table checks do.
- **The same WAV imported in two places got the same uid** (`uid://b811i3qmy2awo`, in the probe copy and here). Why is not read in the engine's source; do not rely on it.
- **`git status --short` collapses an untracked folder.** To show which files a new `!` rule lets through, use `-uall` on that folder and `git check-ignore -v --no-index`.

## What a later level would need

All six levels in the GDD are built. The list is `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5`, `level_6`, and no seventh level is planned. A later level, or any change that moves the end of the list, would need:
- **a dated revision first,** with a probe on a copy, as for every level;
- **the re-pins** LV1, LV4 and TM7, with a branch for it in `test_menu_title.gd`'s `_continue_to()`. Level 6 would become a middle level; LW4 and LW5 follow by themselves; `test_level_6` never presses Enter on Level 6's card;
- **CM2 and the camera:** Main reads `_arena_left` per level in `_ready()`, so a level without `Bounds/ArenaLeft` keeps the old camera;
- **the credits** (S-06), if they come back: Main's and the HUD's, an X item. Today Enter on the last card returns to the title (D4);
- **a new key,** if the level needs one: an input action, a name on the pause line, and an entry in `test_pause_controls`'s `NAMES` (PC4), all by a dated revision;
- **a new sound,** if the level needs one: a dated revision, a row in `tools/prepare_sfx.py`'s `CUTS`, a line in each of `Sfx.STREAMS` and `TRIM`, and a re-pin of `checks.gd`'s count (now seven).

## For the sound work

**Done in Run 8:** SFX-HEAL, the one new sound the author decided to make (2026-12-20).
- **The source:** take 3 of four, from ElevenLabs, made from the prompt's main line (`design/generation-prompts.md`; `generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md`, whose line 9 answers R22.5).
- **The game file:** `game/systems/audio/sfx/SFX-HEAL.wav`, made by `tools/prepare_sfx.py`. It is 820 ms, mono, peak −1 dBFS, loudest 100 ms −13.9 dBFS RMS. Assignment 2's six measure −9.7 to −14.0 the same way, and SFX-PICKUP −12.6.
- **Wiring:** the health pack plays it, at trim 0.0 dB. The author listened in play on 2026-12-20 and found it fine, so the trim stays. Changing `heal`'s trim alone, by ear, needs no new revision (Q2); record it in the next handoff.
- **Committed with this run** (Q6), in `5da58145`: `design/generation-prompts.md`, `generated/raw/SFX-HEAL-01.wav` to `-04.wav`, and the log.

**Not made, by the author's decision of 2026-12-20.** Each would need a dated revision first.
- **Level 6:** SFX-VOSS-CHARGE, SFX-VOSS-SHARD, SFX-VOSS-BEAM and SFX-VOSS-LAND. Their visual twins are built, and a refused cut (the ward) has no sound either. `test_level_6` counts only `hurt` and `stomp` sounds.
- **Level 5:** the avalanche's rumble, and a shield clank for a refused cut.
- **The shield:** SFX-BLOCK (`../assignment-8/pitch/GDD.md:343`; B6, D6). Its place is the shot's branch where `block_shot()` returned true, in `spore.gd`, `arrow.gd`, `amber_bolt.gd` and `amber_beam.gd`.
- **Level 2:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Level 3:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second sword stand, which is unchanged.
- **Level 4:** SFX-ARROW (`GDD.md:346`).

The pause line names M and N as "music on/off" and "sound effects on/off"; a sound change does not touch it.

## What is unverified

- **How the heal sound reads in play.** The author listened under `../play-home` on 2026-12-20, at trim 0.0 dB, and found no problem. Which levels, and whether the 3-heart touch (where nothing should play) was tried, were not recorded. That one listen is all that judges whether it is heard as drinking, how its level sits beside the music and Assignment 2's six, and whether 820 ms feels long. A headless run's audio driver never mixes, so the tests check only which file plays, on which bus, and how many times.
- **Whether a browser plays it before a key press.** It cannot be checked without the Web templates (D2, F10). In practice the pack is always reached after key presses, so the browser rule matters less here than for the title music.
- **Mutations q1–q5** were run at the main session's gate, not by this run; each failed where predicted (above).
- **The same bytes on another machine** are promised only with the same numpy (and Python's `wave` module). The tool prints the SHA-256 so a difference shows at once.
- **Why the uid matched the probe copy's** (above) is not known.
- **From Run 7:**
  - how the pause line's two rows read on each level was checked by the author in play on 2026-12-20, without recording which levels;
  - whether a browser takes F1, F3 or F9 first is unknown;
  - the Label's mouse filter is inferred, not measured.
- **Level 6 in play,** CM1's margin (1.9 px against 2), the route that replays only at a fixed tick, the paths no check reaches, and the cost scripts not loading Levels 5 and 6: as Level 6's handoff says (`git show 95315833:…/HANDOFF.md`, "What is unverified"). Run 8 changed none of them.
