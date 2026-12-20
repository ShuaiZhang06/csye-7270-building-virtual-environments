# Run 8 (the heal sound): start rerun and proposed plan

The start rerun is green, and R22.1's probe gave the results Revision 22 expects. Nothing is edited yet. This needs your approval before I change anything.

## 1. The probe copy, rerun through its own wrapper and scratch `HOME`

- **The four files match Revision 22.** I read them in the copy and compared them with this folder by hand, because the sandbox refused `diff` across folders:
  - `sfx.gd`: `heal` is added after `pickup` in `STREAMS` and in `TRIM`, and nothing else changed (its comment still says six).
  - `health_pack.gd`: only line 71 changed, to `Sfx.play(&"heal")`.
  - `SFX-HEAL.wav.import` has the same `[params]` as `SFX-PICKUP.wav.import`, line for line.
  - `tools/prepare_sfx.py` is new.
- **`prepare_sfx.py --check`:** `same SFX-HEAL.wav 820 ms, mono, 48000 Hz, 16-bit, peak -1.00 dBFS, loudest 100 ms -13.9 dBFS RMS, from generated/raw/SFX-HEAL-03.wav 60-880 ms, sha256 d21cef4b…7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`, then `check: PASS`. That is R22.1's SHA-256.
- **`checks.tscn 60 300`:** 140 PASS and 1 FAIL, `Sfx.play starts each of the six sounds from its own file, on the SFX bus`. The next check passed: `every sound the game's scripts play has a file… (no file: []; never played: [])`.
- **`test_level_2.tscn 60`:** `RESULT FAIL: 17 checks, 1 failed, 1479 frames`. The one failure is `FAIL HP2 … (hearts 2 -> 3, taken true, visible false, pickup sounds +0)`.
- **Error lines:** none forbidden. The only `ERROR:` lines are "N resources still in use at exit".

## 2. The start rerun in this folder

I ran every test `HANDOFF.md` lists, in its bracket and forms. Every game test exited 0 with `HANDOFF.md`'s counts.

| Test | Result |
|---|---|
| RF before / after | 3 PASS each; the real save is 168 bytes, `99dac845…389402`, at both ends |
| Walk test, twice | 31 PASS, 9802 frames; `COUNTED` 734 / 931 / 1329 / 1206 / 1214 / 3511 on both runs |
| `checks` | 141 PASS, "all checks passed" |
| `test_level_2` | 17 PASS |
| `test_giant_wood`, scratch and plain | 22 PASS each |
| `test_level_4`, scratch and plain | 25 PASS each |
| `test_level_5`, scratch and plain | 18 PASS each |
| `test_level_6`, scratch and plain | 22 PASS each, 8029 frames |
| `test_rudy_block`, scratch and plain | 12 PASS each |
| `test_pause_controls`, scratch and plain | 5 PASS each |
| `test_menu_end_card`, scratch and plain | 9 PASS each |
| Clips / states / edges 60 / edges 30 / pin | 51 / 99 / 108 / 66 / 20 |
| Tint at 30, 60 and 144 | 15 PASS each |
| Sparks, dust (also realtime), input map, level flow | all PASS at their counts |
| R1–R15 | all PASS at their counts |
| Save tests, round trip, game save tests, guard, user-dir probe ×2, no-progress | all PASS at their counts |
| Menu probe / menu title / menu pause | 8 / 9 / 7 |
| Audit | digest `3793a39b…`, unchanged |
| Scorpion cost | 0.0045 ms per scorpion (at most 0.0047) |
| Effects cost | A +0.0073 ms; B not told apart from its control |
| Teaching projects | solution 3/3 on each exercise; starter fails 2 / 1 / 2 on assertions (E1.2, E1.3 / E2.3 / E3.2, E3.3), as designed |
| Python tools | both self-tests PASS; `--check` gives 11 / 15 / 20 / 16 / 19 stand-ins |

- **Forbidden lines:** no `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` in any output.
- **Other `ERROR:` lines:** only "N resources still in use at exit" (exit-time noise) and WR6's deliberate `Progress.record: level_9 is not in the level list`.

## 3. The plan

### Order inside the run

1. **Write the tool and the game file.**
   - Write `tools/prepare_sfx.py`, copied word for word from the copy, then run `python3 -I tools/prepare_sfx.py`.
   - It writes `game/systems/audio/sfx/SFX-HEAL.wav`, which must have SHA-256 `d21cef4b…727e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`.
   - Then `--check` must say PASS.
2. **First import.** Then I check:
   - `SFX-HEAL.wav.import` exists;
   - its `[params]` block and `importer`/`type` match `SFX-PICKUP.wav.import`, line for line. Only the uid and the paths may differ. Godot makes a new uid, not the copy's `b811i3qmy2awo`; either works;
   - there is no `ERROR` line;
   - `git status --short` shows nothing new except the WAV and its `.import`.
3. **Wire it in** (`sfx.gd`, `health_pack.gd`), then a second import, which must be clean.
4. **A short check before the re-pins:** `checks.tscn` and `test_level_2` only. They must fail exactly as the probe did: the six-sounds check, and HP2 with `pickup sounds +0`.
5. **The re-pins** (`checks.gd`, `test_level_2.gd`) and `.gitignore`. Then one import, `git status`, the full final rerun, and `HANDOFF.md`.

### Edits, by file

**`game/systems/audio/sfx.gd`** (Q2, Q5)
- `:19–20`: `&"heal": preload("res://systems/audio/sfx/SFX-HEAL.wav"),` after `pickup`.
- `:29–30`: `&"heal": 0.0,` after `pickup`.
- `:7`: "Each of the six sounds (CHANGE-BRIEF.md revision, six sounds)" becomes "Each of the seven sounds (Assignment 2's six, and Revision 22's heal for the health pack)".
- The `TRIM` comment's "within 4.3 dB" stays, because it is still true with seven (R22.1).

**`game/content/level_2/health_pack.gd`** (Q3, Q5)
- `:71`: `Sfx.play(&"pickup")` becomes `Sfx.play(&"heal")`.
- `:7`: "pickup sound" becomes "heal sound (SFX-HEAL; Revision 22)".

**`game/tests/checks.gd`**
- `:38`: "each of the six sounds" becomes "each of the seven sounds (Assignment 2's six and Revision 22's heal)".
- `:1194`: the comment "# The six sounds" becomes "# The seven sounds".
- `:1201–1202`: re-pinned (below).
- A header line saying what Revision 22 changed.

**`game/tests/test_level_2.gd`**
- HP1 at `:267` and `:270–272`, HP2 at `:281` and `:285–287`, re-pinned (below).
- HP4 at `:302`, `:315`, `:329` and `:335`: it also captures `heals := sfx(&"heal")` and passes it to `_pack_kept()`. The detail line adds `heal sounds +%d`.
- `_pack_kept()` at `:387–388`: it gains a `heals: int` parameter, and its condition adds `and sfx(&"heal") == heals`.
- Header: HP2's line says "one heal sound, no pickup sound"; HP4's says "no pickup or heal sound"; a new Revision 22 line says what changed.

**`.gitignore`** (Q6)
- "The game's six sound effects" becomes "seven".
- Add these lines:
  ```
  # The ElevenLabs takes for SFX-HEAL are source material, committed as
  # Assignment 2 committed its takes (Revision 22, Q6)
  !generated/raw/*.wav
  ```

**Where I differ from R22.6's list, and why.** HP4's body changes in four lines, beyond `_pack_kept()` itself. `_pack_kept()` needs a `heal` baseline taken at HP4's own start, and there is no other way to give it one without reading a stored member. Revision 22 names HP4 "through `_pack_kept()`", so I read this as within its scope. You decide.

### The re-pins (expected values from R22.4, not from the code)

| Check | Old | New |
|---|---|---|
| `checks.gd:1201–1202` | "Sfx.play starts each of the six sounds from its own file, on the SFX bus", with `Sfx.STREAMS.size() == 6` | "… each of the seven sounds …", with `== 7`. The detail line becomes `"%d sounds; wrong: %s"`, so q4's failure names the count |
| HP2 | "… one pickup sound": `sfx(&"pickup") == pickups + 1` | "… one heal sound and no pickup sound": `sfx(&"heal") == heals + 1 and sfx(&"pickup") == pickups`. The detail line shows both counts |
| HP1 | "changes nothing": hearts 3, not taken, visible, pickup +0 | the same, plus `sfx(&"heal") == heals`; the detail line shows heal +N |
| HP4, through `_pack_kept()` | no pickup sound on any tick | no pickup and no heal sound on any tick |

### Mutations q1–q5, predicted

| # | Fails | On |
|---|---|---|
| q1 (the pack plays `pickup`) | HP2 | heal +0, pickup +1 |
| q2 (also plays `heal` at full hearts) | HP1, HP4 | heal +1 in HP1's 10 ticks; `_pack_kept()` false from the touch tick on |
| q3 (plays both) | HP2 | heal +1, pickup +1 |
| q4 (`heal` out of the tables) | `checks`' seven-sounds check, and "every sound … has a file" | 6 sounds; `no file: [heal]` |
| q5 (the WAV has `SFX-PICKUP.wav`'s bytes) | `prepare_sfx.py --check` | `DIFFERS … check: FAIL (1)`, exit 1 |

Every mutation should fail its check, so none needs a fix to a check. Under q4, HP2 still passes, because `Sfx.play` counts a sound before it looks for its player. That is correct: `checks.gd` is the check that catches q4.

### What must not change

- Everything you listed:
  - section 8;
  - the scorpion and the audit;
  - the save module;
  - the menus, the HUD and the pause line;
  - every level and every other scene, Rudy and Main;
  - `sword_pickup.gd`, which keeps `pickup` (Q4);
  - Music;
  - Assignment 2's six WAVs and their `.import` files;
  - the input map and the export preset;
  - the shared tools;
  - every other test;
  - the wrapper, `game/shaders/` and `teach/`;
  - `design/`, `generated/`, `CHANGE-BRIEF.md` and `CLAUDE.md`.
- The tool only reads the take. `capture.gd` counts sounds generically and does not change.

### At the end

- **Final rerun:** everything above, in the same bracket and forms, plus `prepare_sfx.py --check`. Expected: `checks` 141, `test_level_2` 17, every other suite unchanged, and the walk test 31 with the same `COUNTED` lines.
- **`git status --short` will still show `?? generated/` as one folder.** Git collapses untracked folders, so the takes are not listed on their own. To show that Q6 un-ignores them, I'll add `git status --short -uall generated/`, which should list the four takes and the log, and `git check-ignore -v generated/raw/SFX-HEAL-03.wav`, which should name the `!` rule.
- **No test runs in realtime for this change.** The sound check counts plays at a fixed tick; only the existing dust check runs in realtime.

### Notes

- R22.5 is already answered in the generation log, line 9: you used the main prompt. I will not touch the brief or the log; the main session can close R22.5.
- Run 8 needs file-editing tools. This session has only Bash, Read and Grep, so the resumed run needs Write and Edit allowed.