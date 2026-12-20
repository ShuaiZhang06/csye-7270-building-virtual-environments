Run 8 is built and the final rerun is clean: every test you listed exited 0 with `HANDOFF.md`'s counts. The only exception is the three starter exercises, which failed on their assertions as designed. Nothing is committed.

**Build steps, in the approved order**
1. **Tool and game file:** I wrote `tools/prepare_sfx.py` word for word from the probe copy and ran it from this folder. `SFX-HEAL.wav` has R22.1's SHA-256, `d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006`, and `--check` says `check: PASS`.
2. **First import:** clean. `SFX-HEAL.wav.import` exists, and its importer, type and `[params]` match `SFX-PICKUP.wav.import` line for line. Its uid is `uid://b811i3qmy2awo`, the same as in the probe copy; I don't know why.
3. **Wiring:** `sfx.gd` and `health_pack.gd`, then the second import, also clean.
4. **Check before the re-pins:** it failed exactly as in the probe and nothing else.
   - `checks.tscn`: 140 PASS, with only the six-sounds check failing.
   - `test_level_2`: `RESULT FAIL: 17 checks, 1 failed`, with only HP2 failing (`pickup sounds +0`).
5. **Re-pins, `.gitignore`, one more import:** clean.

**Re-pins**
- **`checks.gd`:** the six-sounds check now expects seven. It passed: `(7 sounds; wrong: )`.
- **HP2:** now expects one heal sound and no pickup sound. It passed: `heal sounds +1, pickup sounds +0`.
- **HP1:** still checks for no pickup sound at full hearts, and now also for no heal sound.
- **HP4:** the same as HP1, through `_pack_kept()`. Its body has the four baseline lines you accepted; `HANDOFF.md` gives their old and new wording and says they are within "HP4, through `_pack_kept()`".

**Final rerun, inside the real-folder bracket**
- `checks` 141, and `test_level_2` 17 in both the scratch and plain forms. Every other suite kept its count, frame counts included.
- The walk test passed 31 twice, with the same `COUNTED` lines both times: 734, 931, 1329, 1206, 1214 and 3511.
- The audit digest is unchanged (`3793a39b…`). The scorpions cost 0.0046 ms each (at most 0.0047).
- Your real save was 168 bytes, `99dac845…389402`, at both ends.
- The teaching solution passed 3/3 on each exercise. The starter failed 2, 1 and 2, on assertions.
- The two self-tests, the five `--check` commands and `prepare_sfx.py --check` all passed.
- No `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` anywhere. The only other `ERROR:` lines are the usual "N resources still in use at exit" noise and the deliberate `level_9` line from WR6.

**Effects cost, as measured:** effect A was +0.0061 ms against its control, ranges apart. Effect B was again not told apart from its control: +0.0016 ms against the running control and +0.0026 ms against the idle one, ranges overlapping in both. `HANDOFF.md` records these numbers as measured.

**Git status**
- Changed: `.gitignore`, `HANDOFF.md`, `health_pack.gd`, `sfx.gd`, `checks.gd` and `test_level_2.gd`.
- New: `SFX-HEAL.wav` and its `.import`, and `tools/prepare_sfx.py`.
- `git status --short` still shows `generated/` as one folder. `-uall` lists all five files under it: the log and the four takes. `git check-ignore -v` shows the new `!generated/raw/*.wav` rule (`.gitignore:11`) un-ignores the takes.
- `design/`, `generated/`, `CHANGE-BRIEF.md` and `CLAUDE.md` are untouched.

**`HANDOFF.md`** also has:
- the predicted results of mutations q1–q5 for your gate. Under q4, HP2 still passes, because `Sfx.play` counts a sound even when it has no player; `checks.gd` is what catches q4. Under q5, only the tool's check fails;
- a "Stale in `CLAUDE.md`" list for the main session;
- what is unverified: how the sound reads in play and its level in the mix, for you to judge by ear (under `../play-home`, the pack at 2 hearts, then at 3, where nothing should play), and whether a browser plays it before a key press.